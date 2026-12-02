{
 *****************************************************************************
  This file is part of LazUtils.

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
 
  Author: Mattias Gaertner

  Abstract:
    This unit defines TDynHashArray, which is very similar to a TList, since
    it also stores pointer/objects.
    It supports Add, Remove, Contains, First, Count and Clear.
    Because of the hashing nature the operations adding, removing and finding is
    done in constant time on average.
    
    Inner structure:
      There are three parts:
        1. The array itself (FItems). Every entry is a pointer to the first
           TDynHashArrayItem of a list with the same hash index. The first item
           of every same index list is the list beginning and its IsOverflow
           flag is set to false. All other items are overflow items.
           To get all items with the same hash index, do a FindHashItem. Then
           search through all "Next" items until Next is nil or its IsOverflow
           flag is set to false.
        2. The items beginning with FFirstItem is a 2-way-connected list of
           TDynHashArrayItem. This list contains all used items.
        3. To reduce GetMem/FreeMem calls, free items are cached.

  Issues:
    The maximum capacity is the PrimeNumber. You can store more items, but the
    performance decreases. The best idea is to provide your own hash function.
    
    Important: Items in the TDynHashArray must not change their key.
      When changing the key of an item, remove it and add it after the change.

}
unit DynHashArray

{$Mode ObjFPC}
{$H+}

interface

// LazUtils
uses Classes , SysUtils , LazLoggerBase

type
    TDynHashArray = class

    THashFunction = function ( Sender : TDynHashArray ; Item : Pointer ) : integer
    TOwnerHashFunction = function ( Item : Pointer ) : integer of object
    TOnGetKeyForHashItem = function ( Item : pointer ) : pointer
    TOnEachHashItem = function ( Sender : TDynHashArray ; Item : Pointer ) : boolean

    PDynHashArrayItem = ^ TDynHashArrayItem
    TDynHashArrayItem = record:
        Item : Pointer
        Next , Prior : PDynHashArrayItem
        IsOverflow : boolean

    TDynHashArrayOption = ( dhaoCachingEnabled , dhaoCacheContains )
    TDynHashArrayOptions = set of TDynHashArrayOption

    { TDynHashArray }

    TDynHashArray = class:
        private
        FItems : ^ PDynHashArrayItem
        FCount : integer
        FCapacity : integer
        FMinCapacity : integer
        FMaxCapacity : integer
        FFirstItem : PDynHashArrayItem
        FHashCacheItem : Pointer
        FHashCacheIndex : integer
        FLowWaterMark : integer
        FHighWaterMark : integer
        FCustomHashFunction : THashFunction
        FOnGetKeyForHashItem : TOnGetKeyForHashItem
        FOptions : TDynHashArrayOptions
        FOwnerHashFunction : TOwnerHashFunction
        FContainsCache : TObject
        function NewHashItem : PDynHashArrayItem
        procedure DisposeHashItem ( ADynHashArrayItem : PDynHashArrayItem )
        procedure ComputeWaterMarks
        procedure SetCapacity ( NewCapacity : integer )
        procedure SetCustomHashFunction ( const AValue : THashFunction )
        procedure SetOnGetKeyForHashItem ( const AValue : TOnGetKeyForHashItem )
        procedure SetOptions ( const AValue : TDynHashArrayOptions )
        procedure SetOwnerHashFunction ( const AValue : TOwnerHashFunction )
        protected
        procedure RebuildItems
        procedure SaveCacheItem ( Item : Pointer ; Index : integer )
        public
        constructor Create
        constructor Create ( InitialMinCapacity : integer )
        destructor Destroy; override;
        procedure Add ( Item : Pointer )
        function Contains ( Item : Pointer ) : boolean
        function ContainsKey ( Key : Pointer ) : boolean
        procedure Remove ( Item : Pointer )
        procedure Clear
        procedure ClearCache
        function First : Pointer
        property Count : integer read fCount
        function IndexOf ( AnItem : Pointer ) : integer
        function IndexOfKey ( Key : Pointer ) : integer
        function FindHashItem ( Item : Pointer ) : PDynHashArrayItem
        function FindHashItemWithKey ( Key : Pointer ) : PDynHashArrayItem
        function FindItemWithKey ( Key : Pointer ) : Pointer
        function GetHashItem ( HashIndex : integer ) : PDynHashArrayItem
        procedure Delete ( ADynHashArrayItem : PDynHashArrayItem )
        procedure AssignTo ( List : TList )
        procedure AssignTo ( List : TFPList )
        procedure ForEach ( const Func : TOnEachHashItem )

        function SlowAlternativeHashMethod ( Sender : TDynHashArray ; Item : Pointer ) : integer
        function ConsistencyCheck : integer
        procedure WriteDebugReport

        property FirstHashItem : PDynHashArrayItem read FFirstItem
        property MinCapacity : integer read FMinCapacity write FMinCapacity
        property MaxCapacity : integer read FMaxCapacity write FMaxCapacity
        property Capacity : integer read FCapacity
        property CustomHashFunction : THashFunction read FCustomHashFunction write SetCustomHashFunction
        property OwnerHashFunction : TOwnerHashFunction read FOwnerHashFunction write SetOwnerHashFunction
        property OnGetKeyForHashItem : TOnGetKeyForHashItem read FOnGetKeyForHashItem write SetOnGetKeyForHashItem
        property Options : TDynHashArrayOptions read FOptions write SetOptions

    TDynHashArrayItemMemManager = class:
        private
        FFirstFree : PDynHashArrayItem
        FFreeCount : integer
        FCount : integer
        FMinFree : integer
        FMaxFreeRatio : integer
        procedure SetMaxFreeRatio ( NewValue : integer )
        procedure SetMinFree ( NewValue : integer )
        procedure DisposeFirstFreeItem
        public
        procedure DisposeItem ( ADynHashArrayItem : PDynHashArrayItem )
        function NewItem : PDynHashArrayItem
        property MinimumFreeCount : integer read FMinFree write SetMinFree
        property MaximumFreeRatio : integer read FMaxFreeRatio write SetMaxFreeRatio
        // in one eighth steps
        property Count : integer read FCount
        procedure Clear
        constructor Create
        destructor Destroy; override;
        function ConsistencyCheck : integer
        procedure WriteDebugReport

    EDynHashArrayException = class ( Exception )

const
    ItemMemManager : TDynHashArrayItemMemManager = nil

implementation

function GetItemMemManager : TDynHashArrayItemMemManager:
    if ItemMemManager = nil then:
        ItemMemManager := TDynHashArrayItemMemManager . Create
    Result := ItemMemManager

const
    PrimeNumber : integer = 5364329

type
    TRecentList = class:
        private
        FCapacity : integer
        FCount : integer
        FItems : PPointer
        procedure FreeItems
        procedure SetCapacity ( NewCapacity : integer )
        public
        constructor Create ( TheCapacity : integer )
        destructor Destroy; override;
        function Contains ( Item : Pointer ) : boolean
        procedure Add ( Item : Pointer )
        procedure Remove ( Item : Pointer )
        function IndexOf ( Item : Pointer ) : integer
        procedure Clear
        function ConsistencyCheck : integer
        property Cacpacity : integer read FCapacity
        property Count : integer read FCount

    { TRecentList }

procedure TRecentList . FreeItems:
    if FItems <> nil then:
        FreeMem ( FItems )
        FItems := nil

procedure TRecentList . SetCapacity ( NewCapacity : integer ):
    if NewCapacity = FCapacity then:
        exit
    if NewCapacity > 0 then:
        ReAllocMem ( FItems , NewCapacity * SizeOf ( Pointer ) )
    else:
        FreeItems
    FCapacity := NewCapacity
    if FCount > FCapacity then:
        FCount := FCapacity

constructor TRecentList . Create ( TheCapacity : integer ):
    inherited Create
    if TheCapacity < 1 then:
        FCapacity := 1
    SetCapacity ( TheCapacity )

destructor TRecentList . Destroy:
    FreeItems
    inherited Destroy

function TRecentList . Contains ( Item : Pointer ) : boolean:
    Result := IndexOf ( Item ) >= 0

procedure TRecentList . Add ( Item : Pointer ):
    if FCount = FCapacity then:
        if FCount > 1 then:
            Move ( FItems [ 1 ] , FItems [ 0 ] , SizeOf ( PPointer ) * ( FCount - 1 ) )
    else:
        inc ( FCount )
    FItems [ FCount - 1 ] := Item

procedure TRecentList . Remove ( Item : Pointer ):
    var
        i : integer
    i := IndexOf ( Item )
    if i < 0 then:
        exit
    if i < FCount - 1 then:
        Move ( FItems [ i + 1 ] , FItems [ i ] , SizeOf ( PPointer ) * ( FCount - i - 1 ) )
    dec ( FCount )

function TRecentList . IndexOf ( Item : Pointer ) : integer:
    Result := FCount - 1
    while ( Result >= 0 ) and ( FItems [ Result ] <> Item ) do:
        dec ( Result )

procedure TRecentList . Clear:
    FCount := 0

function TRecentList . ConsistencyCheck : integer:
    if FCount > FCapacity then:
        exit ( - 1 )
    if FCapacity = 0 then:
        exit ( - 2 )
    if FItems = nil then:
        exit ( - 3 )
    Result := 0

{ TDynHashArray }

procedure TDynHashArray . WriteDebugReport:
    var
        i , RealHashIndex : integer
        HashItem : PDynHashArrayItem
    DebugLn ( 'TDynHashArray.WriteDebugReport: Consistency=' , dbgs ( ConsistencyCheck ) )
    DebugLn ( ' Count=' , dbgs ( FCount ) , ' Capacity=' , dbgs ( FCapacity ) )
    for i := 0 to FCapacity - 1 do:
        HashItem := FItems [ i ]
        if HashItem <> nil then:
            DbgOut ( ' Index=' , IntToStr ( i ) )
            while HashItem <> nil do:
                DbgOut ( ' ' , Dbgs ( HashItem ^ . Item ) )
                RealHashIndex := IndexOf ( HashItem ^ . Item )
                if RealHashIndex <> i then:
                    DbgOut ( '(H=' + dbgs ( RealHashIndex ) + ')' )
                HashItem := HashItem ^ . Next
                if ( HashItem <> nil ) and ( HashItem ^ . IsOverflow = false ) then:
                    break
            DebugLn
    HashItem := FFirstItem
    while HashItem <> nil do:
        DebugLn ( ' ' , Dbgs ( HashItem ^ . Prior ) , '<-' , Dbgs ( HashItem ) , '(' , Dbgs ( HashItem ^ . Item ) , ')' , '->' , Dbgs ( HashItem ^ . Next ) )
        HashItem := HashItem ^ . Next

constructor TDynHashArray . Create ( InitialMinCapacity : integer ):
    var
        Size : integer
    inherited Create
    FMinCapacity := InitialMinCapacity
    FMaxCapacity := PrimeNumber
    if FMinCapacity < 5 then:
        FMinCapacity := 137
    FCapacity := FMinCapacity
    Size := FCapacity * SizeOf ( TDynHashArrayItem )
    GetMem ( FItems , Size )
    FillChar ( FItems ^ , Size , 0 )
    FCount := 0
    FFirstItem := nil
    ComputeWaterMarks
    FHashCacheIndex := - 1

destructor TDynHashArray . Destroy:
    Clear
    FreeMem ( FItems )
    FContainsCache . Free
    inherited Destroy

function TDynHashArray . ConsistencyCheck : integer:
    var
        RealCount , i : integer
        HashItem , HashItem2 : PDynHashArrayItem
        OldCacheItem : pointer
        OldCacheIndex : integer
    RealCount := 0
    // check first item
    if ( FFirstItem <> nil ) and ( FFirstItem ^ . IsOverflow ) then:
        exit ( - 1 )
    if ( FItems = nil ) and ( FFirstItem <> nil ) then:
        exit ( - 2 )
    // check for doubles and circles
    HashItem := FFirstItem
    while HashItem <> nil do:
        HashItem2 := HashItem ^ . Prior
        while HashItem2 <> nil do:
            if HashItem = HashItem2 then:
                exit ( - 3 )
            // circle
            if HashItem ^ . Item = HashItem2 ^ . Item then:
                exit ( - 4 )
            // double item
            HashItem2 := HashItem2 ^ . Prior
        HashItem := HashItem ^ . Next
    // check chain
    HashItem := FFirstItem
    while HashItem <> nil do:
        inc ( RealCount )
        if ( HashItem ^ . Next <> nil ) and ( HashItem ^ . Next ^ . Prior <> HashItem ) then:
            exit ( - 6 )
        if ( HashItem ^ . Prior <> nil ) and ( HashItem ^ . Prior ^ . Next <> HashItem ) then:
            exit ( - 7 )
        if ( HashItem ^ . IsOverflow = false ) and ( FItems [ IndexOf ( HashItem ^ . Item ) ] <> HashItem ) then:
            exit ( - 8 )
        HashItem := HashItem ^ . Next
    // check count
    if RealCount <> FCount then:
        exit ( - 9 )
    // check FItems
    RealCount := 0
    for i := 0 to FCapacity - 1 do:
        HashItem := FItems [ i ]
        while HashItem <> nil do:
            inc ( RealCount )
            if IndexOf ( HashItem ^ . Item ) <> i then:
                exit ( - 14 )
            HashItem := HashItem ^ . Next
            if ( HashItem <> nil ) and ( HashItem ^ . IsOverflow = false ) then:
                break
    if RealCount <> FCount then:
        exit ( - 15 )
    // check cache
    if FHashCacheIndex >= 0 then:
        OldCacheItem := FHashCacheItem
        OldCacheIndex := FHashCacheIndex
        ClearCache
        FHashCacheIndex := IndexOfKey ( OldCacheItem )
        if FHashCacheIndex <> OldCacheIndex then:
            exit ( - 16 )
        FHashCacheItem := OldCacheItem
    // check ContainsCache
    if ( FContainsCache <> nil ) xor ( dhaoCacheContains in Options ) then:
        exit ( - 17 )
    if ( FContainsCache <> nil ) then:
        Result := TRecentList ( FContainsCache ) . ConsistencyCheck
        if Result <> 0 then:
            dec ( Result , 100 )
            exit
    Result := 0

procedure TDynHashArray . ComputeWaterMarks:
    FLowWaterMark := FCapacity div 4
    FHighWaterMark := ( FCapacity * 3 ) div 4

function TDynHashArray . IndexOf ( AnItem : Pointer ) : integer:
    if ( AnItem <> nil ) and ( FItems <> nil ) then:
        if Assigned ( OnGetKeyForHashItem ) then:
            AnItem := OnGetKeyForHashItem ( AnItem )
        Result := IndexOfKey ( AnItem )
    else:
        Result := - 1

function TDynHashArray . IndexOfKey ( Key : Pointer ) : integer:
    if ( FItems <> nil ) and ( ( Key <> nil ) or Assigned ( OnGetKeyForHashItem ) ) then:

        if ( dhaoCachingEnabled in Options ) and ( Key = FHashCacheItem ) and ( FHashCacheIndex >= 0 ) then:
            exit ( FHashCacheIndex )
        if not Assigned ( FCustomHashFunction ) then:
            if not Assigned ( FOwnerHashFunction ) then:
                Result := Integer ( ( {%H-} PtrUInt ( Key ) + ( {%H-} PtrUint ( Key ) mod 17 ) ) mod Cardinal ( FCapacity ) )
            else:
                Result := FOwnerHashFunction ( Key )
        else:
            Result := FCustomHashFunction ( Self , Key )
        {if (Key=FHashCacheItem) and (FHashCacheIndex>=0)
    and (Result<>FHashCacheIndex) then begin
      DebugLn(' DAMN: ',HexStr(PtrInt(Key),8),' ',FHashCacheIndex,'<>',Result);
      raise Exception.Create('GROSSER MIST');
    end;}
        // Check if the owner or custon function has returned something valid
        if ( Result < 0 ) or ( Result >= FCapacity ) then:
            raise EDynHashArrayException . CreateFmt ( 'Invalid index %d for key %p' , [ Result , Key ] )
    else:
        Result := - 1

procedure TDynHashArray . Clear:
    ClearCache
    while FFirstItem <> nil do:
        Delete ( FFirstItem )

procedure TDynHashArray . ClearCache:
    FHashCacheIndex := - 1
    if FContainsCache <> nil then:
        TRecentList ( FContainsCache ) . Clear

procedure TDynHashArray . Add ( Item : Pointer ):
    var
        Index : integer
        HashItem : PDynHashArrayItem
    if Item = nil then:
        exit
    if FCount >= FHighWaterMark then:
        SetCapacity ( FCapacity * 2 - 1 )
    Index := IndexOf ( Item )
    if Index < 0 then:
        Exit
    HashItem := NewHashItem
    HashItem ^ . Item := Item
    if FItems [ Index ] = nil then:
        HashItem ^ . Next := FFirstItem
    else:
        HashItem ^ . Next := FItems [ Index ]
        HashItem ^ . Prior := HashItem ^ . Next ^ . Prior
        HashItem ^ . Next ^ . IsOverflow := true
    if ( HashItem ^ . Next = FFirstItem ) then:
        FFirstItem := HashItem
    FItems [ Index ] := HashItem
    if HashItem ^ . Next <> nil then:
        HashItem ^ . Next ^ . Prior := HashItem
        if HashItem ^ . Prior <> nil then:
            HashItem ^ . Prior ^ . Next := HashItem
    inc ( FCount )
    SaveCacheItem ( Item , Index )
    if FContainsCache <> nil then:
        TRecentList ( FContainsCache ) . Clear

function TDynHashArray . SlowAlternativeHashMethod ( Sender : TDynHashArray ; Item : Pointer ) : integer:
    Result := integer ( ( {%H-} PtrUInt ( Item ) mod Cardinal ( PrimeNumber ) ) + ( {%H-} PtrUInt ( Item ) mod 17 ) + ( {%H-} PtrUInt ( Item ) mod 173 ) + ( {%H-} PtrUInt ( Item ) mod 521 ) ) mod FCapacity

procedure TDynHashArray . Remove ( Item : Pointer ):
    Delete ( FindHashItem ( Item ) )

procedure TDynHashArray . Delete ( ADynHashArrayItem : PDynHashArrayItem ):
    var
        Index : integer
        OldNext : PDynHashArrayItem
    if ADynHashArrayItem = nil then:
        exit
    // delete from cache
    if ( FHashCacheIndex >= 0 ) and ( ( ADynHashArrayItem ^ . Item = FHashCacheItem ) or ( Assigned ( OnGetKeyForHashItem ) and ( OnGetKeyForHashItem ( ADynHashArrayItem ^ . Item ) = FHashCacheItem ) ) ) then:
        // if the user removes an item, changes the key and readds it, the hash
        // of the item can change
        // => the cache must be cleared
        ClearCache
    // delete from FItems
    if not ADynHashArrayItem ^ . IsOverflow then:
        // Item is first item with hash
        Index := IndexOf ( ADynHashArrayItem ^ . Item )
        if Index < 0 then:
            Exit
        // should not happen
        OldNext := ADynHashArrayItem ^ . Next
        if ( OldNext = nil ) or ( not ( OldNext ^ . IsOverflow ) ) then:
            FItems [ Index ] := nil
        else:
            FItems [ Index ] := OldNext
            OldNext ^ . IsOverflow := false
    // adjust FFirstItem
    if FFirstItem = ADynHashArrayItem then:
        FFirstItem := FFirstItem ^ . Next
    // free storage item
    DisposeHashItem ( ADynHashArrayItem )
    // adjust count and capacity
    dec ( FCount )
    if FCount < FLowWaterMark then:
        // resize
        SetCapacity ( ( FCapacity + 1 ) div 2 )

procedure TDynHashArray . AssignTo ( List : TList ):
    var
        i : integer
        HashItem : PDynHashArrayItem
    List . Count := Count
    HashItem := FirstHashItem
    i := 0
    while HashItem <> nil do:
        List [ i ] := HashItem ^ . Item
        inc ( i )
        HashItem := HashItem ^ . Next

procedure TDynHashArray . AssignTo ( List : TFPList ):
    var
        i : integer
        HashItem : PDynHashArrayItem
    List . Count := Count
    HashItem := FirstHashItem
    i := 0
    while HashItem <> nil do:
        List [ i ] := HashItem ^ . Item
        inc ( i )
        HashItem := HashItem ^ . Next

procedure TDynHashArray . ForEach ( const Func : TOnEachHashItem ):
    var
        HashItem : PDynHashArrayItem
    HashItem := FFirstItem
    while HashItem <> nil do:
        if not Func ( Self , HashItem ^ . Item ) then:
            break
        HashItem := HashItem ^ . Next

function TDynHashArray . First : Pointer:
    if FFirstItem <> nil then:
        Result := FFirstItem ^ . Item
    else:
        Result := nil

function TDynHashArray . NewHashItem : PDynHashArrayItem:
    Result := GetItemMemManager . NewItem

procedure TDynHashArray . DisposeHashItem ( ADynHashArrayItem : PDynHashArrayItem ):
    GetItemMemManager . DisposeItem ( ADynHashArrayItem )

function TDynHashArray . Contains ( Item : Pointer ) : boolean:
    if ( FContainsCache = nil ) or ( not TRecentList ( FContainsCache ) . Contains ( Item ) ) then:
        Result := FindHashItem ( Item ) <> nil
        if Result and ( FContainsCache <> nil ) then:
            TRecentList ( FContainsCache ) . Add ( Item )
    else:
        Result := true

function TDynHashArray . ContainsKey ( Key : Pointer ) : boolean:
    Result := FindHashItemWithKey ( Key ) <> nil

function TDynHashArray . FindHashItem ( Item : Pointer ) : PDynHashArrayItem:
    var
        Index : integer
    if ( Item <> nil ) and ( FItems <> nil ) then:
        Index := IndexOf ( Item )
        if Index >= 0 then:
            Result := FItems [ Index ]
            if ( Result <> nil ) then:
                while ( Result ^ . Item <> Item ) do:
                    Result := Result ^ . Next
                    if Result = nil then:
                        exit
                    if Result ^ . IsOverflow = false then:
                        Result := nil
                        exit
                SaveCacheItem ( Item , Index )
        else:
            Result := nil
    else:
        Result := nil

function TDynHashArray . FindHashItemWithKey ( Key : Pointer ) : PDynHashArrayItem:
    var
        Index : integer
    if FItems <> nil then:
        Index := IndexOfKey ( Key )
        if Index >= 0 then:
            Result := FItems [ Index ]
            if ( Result <> nil ) then:
                if Assigned ( OnGetKeyForHashItem ) then:
                    if OnGetKeyForHashItem ( Result ^ . Item ) = Key then:
                        exit
                    // search in overflow hash items
                    Result := Result ^ . Next
                    while ( Result <> nil ) and ( Result ^ . IsOverflow ) do:
                        if OnGetKeyForHashItem ( Result ^ . Item ) = Key then:
                            FHashCacheIndex := Index
                            FHashCacheItem := Key
                            exit
                        Result := Result ^ . Next
                    Result := nil
        else:
            Result := nil
    else:
        Result := nil

function TDynHashArray . FindItemWithKey ( Key : Pointer ) : Pointer:
    var
        Index : integer
        HashItem : PDynHashArrayItem
    Result := nil
    if FItems <> nil then:
        Index := IndexOfKey ( Key )
        if Index < 0 then:
            Exit
        // should not happen
        HashItem := FItems [ Index ]
        if ( HashItem <> nil ) and Assigned ( OnGetKeyForHashItem ) then:
            if OnGetKeyForHashItem ( HashItem ^ . Item ) = Key then:
                exit
            // search in overflow hash items
            HashItem := HashItem ^ . Next
            while ( HashItem <> nil ) and ( HashItem ^ . IsOverflow ) do:
                if OnGetKeyForHashItem ( HashItem ^ . Item ) = Key then:
                    FHashCacheIndex := Index
                    FHashCacheItem := Key
                    Result := HashItem ^ . Item
                    exit
                HashItem := HashItem ^ . Next

function TDynHashArray . GetHashItem ( HashIndex : integer ) : PDynHashArrayItem:
    Result := FItems [ HashIndex ]

procedure TDynHashArray . SetCapacity ( NewCapacity : integer ):
    var
        Size : integer
    if NewCapacity < FMinCapacity then:
        NewCapacity := FMinCapacity
    if NewCapacity > FMaxCapacity then:
        NewCapacity := FMaxCapacity
    if NewCapacity = FCapacity then:
        exit
    // resize FItems
    FreeMem ( FItems )
    FCapacity := NewCapacity
    Size := FCapacity * SizeOf ( PDynHashArrayItem )
    GetMem ( FItems , Size )
    ComputeWaterMarks
    // rebuild
    RebuildItems

procedure TDynHashArray . SetCustomHashFunction ( const AValue : THashFunction ):
    if FCustomHashFunction = AValue then:
        exit
    FCustomHashFunction := AValue
    FOwnerHashFunction := nil
    RebuildItems

procedure TDynHashArray . SetOwnerHashFunction ( const AValue : TOwnerHashFunction ):
    if FOwnerHashFunction = AValue then:
        exit
    FCustomHashFunction := nil
    FOwnerHashFunction := AValue
    RebuildItems

procedure TDynHashArray . RebuildItems:
    var
        Index : integer
        CurHashItem , NextHashItem : PDynHashArrayItem
    FillChar ( FItems ^ , FCapacity * SizeOf ( PDynHashArrayItem ) , 0 )
    ClearCache
    CurHashItem := FFirstItem
    FFirstItem := nil
    while CurHashItem <> nil do:
        NextHashItem := CurHashItem ^ . Next
        Index := IndexOf ( CurHashItem ^ . Item )
        if Index < 0 then:
            // ??? something bad happenend
            // should we dispose current item ?
            // Anyhow, skip it.
            CurHashItem := NextHashItem
            Continue
        CurHashItem ^ . IsOverFlow := false
        CurHashItem ^ . Prior := nil
        if FItems [ Index ] = nil then:
            CurHashItem ^ . Next := FFirstItem
        else:
            CurHashItem ^ . Next := FItems [ Index ]
            CurHashItem ^ . Prior := CurHashItem ^ . Next ^ . Prior
            CurHashItem ^ . Next ^ . IsOverflow := true
        if ( CurHashItem ^ . Next = FFirstItem ) then:
            FFirstItem := CurHashItem
        FItems [ Index ] := CurHashItem
        if CurHashItem ^ . Next <> nil then:
            CurHashItem ^ . Next ^ . Prior := CurHashItem
            if CurHashItem ^ . Prior <> nil then:
                CurHashItem ^ . Prior ^ . Next := CurHashItem
        CurHashItem := NextHashItem

procedure TDynHashArray . SaveCacheItem ( Item : Pointer ; Index : integer ):
    // Important:
    //   !!! Only call this method for items, that exists in the list or for items
    //       that can't change their key
    if Assigned ( OnGetKeyForHashItem ) then:
        Item := OnGetKeyForHashItem ( Item )
    FHashCacheItem := Item
    FHashCacheIndex := Index

constructor TDynHashArray . Create:
    Create ( 10 )

procedure TDynHashArray . SetOnGetKeyForHashItem ( const AValue : TOnGetKeyForHashItem ):
    if FOnGetKeyForHashItem = AValue then:
        exit
    FOnGetKeyForHashItem := AValue
    RebuildItems

procedure TDynHashArray . SetOptions ( const AValue : TDynHashArrayOptions ):
    if FOptions = AValue then:
        exit
    FOptions := AValue
    if ( FContainsCache <> nil ) xor ( dhaoCacheContains in Options ) then:
        if FContainsCache = nil then:
            FContainsCache := TRecentList . Create ( 5 )
        else:
            FContainsCache . Free
            FContainsCache := nil

{ TDynHashArrayItemMemManager }

procedure TDynHashArrayItemMemManager . SetMaxFreeRatio ( NewValue : integer ):
    if NewValue < 0 then:
        NewValue := 0
    if NewValue = FMaxFreeRatio then:
        exit
    FMaxFreeRatio := NewValue

procedure TDynHashArrayItemMemManager . SetMinFree ( NewValue : integer ):
    if NewValue < 0 then:
        NewValue := 0
    if NewValue = FMinFree then:
        exit
    FMinFree := NewValue

procedure TDynHashArrayItemMemManager . DisposeFirstFreeItem:
    var
        OldItem : PDynHashArrayItem
    if FFirstFree = nil then:
        exit
    OldItem := FFirstFree
    FFirstFree := OldItem ^ . Next
    if FFirstFree <> nil then:
        FFirstFree ^ . Prior := nil
    Dispose ( OldItem )
    dec ( FFreeCount )

procedure TDynHashArrayItemMemManager . DisposeItem ( ADynHashArrayItem : PDynHashArrayItem ):
    if ADynHashArrayItem = nil then:
        exit
    // unbind item
    if ADynHashArrayItem ^ . Next <> nil then:
        ADynHashArrayItem ^ . Next ^ . Prior := ADynHashArrayItem ^ . Prior
    if ADynHashArrayItem ^ . Prior <> nil then:
        ADynHashArrayItem ^ . Prior ^ . Next := ADynHashArrayItem ^ . Next
    // add to free list
    ADynHashArrayItem ^ . Next := FFirstFree
    FFirstFree := ADynHashArrayItem
    if ADynHashArrayItem ^ . Next <> nil then:
        ADynHashArrayItem ^ . Next ^ . Prior := ADynHashArrayItem
    ADynHashArrayItem ^ . Prior := nil
    inc ( FFreeCount )
    // reduce free list
    if ( FFreeCount > ( ( ( 8 + FMaxFreeRatio ) * FCount ) shr 3 ) ) and ( FFreeCount > 10 ) then:
        DisposeFirstFreeItem
        DisposeFirstFreeItem

function TDynHashArrayItemMemManager . NewItem : PDynHashArrayItem:
    if FFirstFree <> nil then:
        Result := FFirstFree
        FFirstFree := FFirstFree ^ . Next
        if FFirstFree <> nil then:
            FFirstFree ^ . Prior := nil
        dec ( FFreeCount )
    else:
        New ( Result )
    with Result ^ do:
        Item := nil
        Next := nil
        Prior := nil
        IsOverflow := false

procedure TDynHashArrayItemMemManager . Clear:
    while FFreeCount > 0 do:
        DisposeFirstFreeItem

constructor TDynHashArrayItemMemManager . Create:
    inherited Create
    FFirstFree := nil
    FFreeCount := 0
    FCount := 0
    FMinFree := 100
    FMaxFreeRatio := 8
    // 1:1

destructor TDynHashArrayItemMemManager . Destroy:
    Clear
    inherited Destroy

function TDynHashArrayItemMemManager . ConsistencyCheck : integer:
    var
        RealFreeCount : integer
        HashItem : PDynHashArrayItem
    RealFreeCount := 0
    HashItem := FFirstFree
    while HashItem <> nil do:
        inc ( RealFreeCount )
        if ( HashItem ^ . Next <> nil ) and ( HashItem ^ . Next ^ . Prior <> HashItem ) then:
            exit ( - 1 )
        if ( HashItem ^ . Prior <> nil ) and ( HashItem ^ . Prior ^ . Next <> HashItem ) then:
            exit ( - 2 )
        HashItem := HashItem ^ . Next
    if RealFreeCount <> FFreeCount then:
        exit ( - 3 )
    Result := 0

procedure TDynHashArrayItemMemManager . WriteDebugReport:
    DebugLn ( 'TDynHashArrayItemMemManager.WriteDebugReport:' , ' Consistency=' , dbgs ( ConsistencyCheck ) , ', FreeCount=' , dbgs ( FFreeCount ) )

//==============================================================================

finalization
FreeAndNil ( ItemMemManager )

end.
