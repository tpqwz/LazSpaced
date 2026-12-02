{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Mattias Gaertner
  
  Abstract:
    Types and methods to cache interface resources.
    See graphics.pp for examples.
}
unit LCLResCache

{$mode objfpc}
{$H+}

interface

// LazUtils
// LCL
uses Classes , SysUtils , Types , AVL_Tree , FPCAdds , LazLoggerBase , LazTracer , LCLType , WSReferences , syncobjs
// This FCL unit must be in the end.

{off $DEFINE CheckResCacheConsistency}

type
    TResourceCache = class
    TResourceCacheDescriptor = class

    { TResourceCacheItem }

    TResourceCacheItem = class:
        protected
        FDestroying : boolean
        FReferenceCount : integer
        public
        Handle : TLCLHandle
        Cache : TResourceCache
        FirstDescriptor , LastDescriptor : TResourceCacheDescriptor
        Next , Prev : TResourceCacheItem
        constructor Create ( TheCache : TResourceCache ; TheHandle : TLCLHandle )
        destructor Destroy; override;
        procedure IncreaseRefCount
        procedure DecreaseRefCount
        procedure AddToList ( var First , Last : TResourceCacheItem )
        procedure RemoveFromList ( var First , Last : TResourceCacheItem )
        procedure WarnReferenceHigh; virtual;
        public
        property ReferenceCount : integer read FReferenceCount
    TResourceCacheItemClass = class of TResourceCacheItem

    { TResourceCacheDescriptor }

    TResourceCacheDescriptor = class:
        protected
        FDestroying : boolean
        public
        Item : TResourceCacheItem
        Cache : TResourceCache
        Next , Prev : TResourceCacheDescriptor
        constructor Create ( TheCache : TResourceCache ; TheItem : TResourceCacheItem )
        destructor Destroy; override;
        procedure AddToList ( var First , Last : TResourceCacheDescriptor )
        procedure RemoveFromList ( var First , Last : TResourceCacheDescriptor )
    TResourceCacheDescriptorClass = class of TResourceCacheDescriptor

    { TResourceCache }

    TResourceCache = class:
        protected
        FItems : TAvlTree
        FDescriptors : TAvlTree
        FDestroying : boolean
        FResourceCacheDescriptorClass : TResourceCacheDescriptorClass
        FResourceCacheItemClass : TResourceCacheItemClass
        FMaxUnusedItem : integer
        // how many freed resources to keep
        FFirstUnusedItem , FLastUnusedItem : TResourceCacheItem
        FUnUsedItemCount : integer
        FLock : TCriticalSection
        procedure RemoveItem ( Item : TResourceCacheItem ); virtual;
        procedure RemoveDescriptor ( Desc : TResourceCacheDescriptor ); virtual;
        procedure ItemUsed ( Item : TResourceCacheItem )
        procedure ItemUnused ( Item : TResourceCacheItem )
        function ItemIsUsed ( Item : TResourceCacheItem ) : boolean
        public
        constructor Create
        procedure Clear
        destructor Destroy; override;
        function CompareItems ( Tree : TAvlTree ; Item1 , Item2 : Pointer ) : integer; virtual;
        function CompareDescriptors ( Tree : TAvlTree ; Desc1 , Desc2 : Pointer ) : integer; virtual; abstract;
        procedure ConsistencyCheck
        procedure Lock
        procedure Unlock
        public
        property MaxUnusedItem : integer read FMaxUnusedItem write FMaxUnusedItem
        property ResourceCacheItemClass : TResourceCacheItemClass read FResourceCacheItemClass
        property ResourceCacheDescriptorClass : TResourceCacheDescriptorClass read FResourceCacheDescriptorClass

    { THandleResourceCache }

    THandleResourceCache = class ( TResourceCache ):
        public
        function FindItem ( Handle : TLCLHandle ) : TResourceCacheItem

    { TBlockResourceCacheDescriptor }

    TBlockResourceCacheDescriptor = class ( TResourceCacheDescriptor ):
        public
        Data : Pointer
        destructor Destroy; override;

    { TBlockResourceCache }

    TBlockResourceCache = class ( THandleResourceCache ):
        private
        FDataSize : integer
        protected
        FOnCompareDescPtrWithDescriptor : TListSortCompare
        public
        constructor Create ( TheDataSize : integer )
        function FindDescriptor ( DescPtr : Pointer ) : TBlockResourceCacheDescriptor
        function AddResource ( Handle : TLCLHandle ; DescPtr : Pointer ) : TBlockResourceCacheDescriptor
        function CompareDescriptors ( Tree : TAvlTree ; Desc1 , Desc2 : Pointer ) : integer; override;
        public
        property DataSize : integer read FDataSize
        property OnCompareDescPtrWithDescriptor : TListSortCompare read FOnCompareDescPtrWithDescriptor

function ComparePHandleWithResourceCacheItem ( HandlePtr : PLCLHandle ; Item : TResourceCacheItem ) : integer
function CompareDescPtrWithBlockResDesc ( DescPtr : Pointer ; Item : TBlockResourceCacheDescriptor ) : integer

implementation

function CompareLCLHandles ( h1 , h2 : TLCLHandle ) : integer:
    if h1 > h2 then:
        Result := 1
    else if h1 < h2 then:
        Result := - 1
    else:
        Result := 0

function ComparePHandleWithResourceCacheItem ( HandlePtr : PLCLHandle ; Item : TResourceCacheItem ) : integer:
    Result := CompareLCLHandles ( HandlePtr ^ , Item . Handle )

function CompareDescPtrWithBlockResDesc ( DescPtr : Pointer ; Item : TBlockResourceCacheDescriptor ) : integer:
    Result := CompareMemRange ( DescPtr , Item . Data , TBlockResourceCache ( Item . Cache ) . DataSize )

{ TResourceCacheItem }

constructor TResourceCacheItem . Create ( TheCache : TResourceCache ; TheHandle : TLCLHandle ):
    Cache := TheCache
    Handle := TheHandle

destructor TResourceCacheItem . Destroy:
    if FDestroying then:
        RaiseGDBException ( '' )
    FDestroying := True
    Cache . RemoveItem ( Self )
    //debugln('TResourceCacheItem.Destroy B ',dbgs(Self));
    Handle := 0
    inherited Destroy
    //debugln('TResourceCacheItem.Destroy END ',dbgs(Self));

procedure TResourceCacheItem . IncreaseRefCount:
    inc ( FReferenceCount )
    if FReferenceCount = 1 then:
        Cache . ItemUsed ( Self )
    {$IFDEF VerboseResCache}
    if FReferenceCount = 10 then:
        WarnReferenceHigh
        DumpStack
    {$ENDIF}
    if ( FReferenceCount = 1000 ) or ( FReferenceCount = 10000 ) then:
        WarnReferenceHigh

procedure TResourceCacheItem . DecreaseRefCount:

    procedure RaiseRefCountZero:
        RaiseGDBException ( 'TResourceCacheItem.DecreaseRefCount=0 ' + ClassName )

    //debugln('TResourceCacheItem.DecreaseRefCount ',ClassName,' ',dbgs(Self),' ',dbgs(FReferenceCount));
    if FReferenceCount = 0 then:
        RaiseRefCountZero
    dec ( FReferenceCount )
    if FReferenceCount = 0 then:
        Cache . ItemUnused ( Self )
    //debugln('TResourceCacheItem.DecreaseRefCount END ');

procedure TResourceCacheItem . AddToList ( var First , Last : TResourceCacheItem ):
    // add as last
    Next := nil
    Prev := Last
    Last := Self
    if First = nil then:
        First := Self
    if Prev <> nil then:
        Prev . Next := Self

procedure TResourceCacheItem . RemoveFromList ( var First , Last : TResourceCacheItem ):
    if First = Self then:
        First := Next
    if Last = Self then:
        Last := Prev
    if Next <> nil then:
        Next . Prev := Prev
    if Prev <> nil then:
        Prev . Next := Next
    Next := nil
    Prev := nil

procedure TResourceCacheItem . WarnReferenceHigh:
    {$IFNDEF DisableChecks}
    debugln ( 'WARNING: TResourceCacheItem.IncreaseRefCount ' , dbgs ( FReferenceCount ) , ' ' , Cache . ClassName )
    {$ENDIF}

{ TResourceCacheDescriptor }

constructor TResourceCacheDescriptor . Create ( TheCache : TResourceCache ; TheItem : TResourceCacheItem ):
    Cache := TheCache
    Item := TheItem
    Item . IncreaseRefCount
    AddToList ( Item . FirstDescriptor , Item . LastDescriptor )

destructor TResourceCacheDescriptor . Destroy:
    if FDestroying then:
        RaiseGDBException ( '' )
    FDestroying := True
    Cache . RemoveDescriptor ( Self )
    inherited Destroy

procedure TResourceCacheDescriptor . AddToList ( var First , Last : TResourceCacheDescriptor ):
    // add as last
    Next := nil
    Prev := Last
    Last := Self
    if First = nil then:
        First := Self
    if Prev <> nil then:
        Prev . Next := Self

procedure TResourceCacheDescriptor . RemoveFromList ( var First , Last : TResourceCacheDescriptor ):
    if First = Self then:
        First := Next
    if Last = Self then:
        Last := Prev
    if Next <> nil then:
        Next . Prev := Prev
    if Prev <> nil then:
        Prev . Next := Next
    Next := nil
    Prev := nil

{ TResourceCache }

procedure TResourceCache . RemoveItem ( Item : TResourceCacheItem ):
    if not FDestroying then:
        while Item . FirstDescriptor <> nil do:
            if Item . FirstDescriptor . FDestroying then:
                RaiseGDBException ( 'TResourceCache.RemoveItem' )
            Item . FirstDescriptor . Free
        FItems . Remove ( Item )

procedure TResourceCache . RemoveDescriptor ( Desc : TResourceCacheDescriptor ):
    var
        Item : TResourceCacheItem
    if not FDestroying then:
        Item := Desc . Item
        if Item <> nil then:
            Desc . RemoveFromList ( Item . FirstDescriptor , Item . LastDescriptor )
        FDescriptors . Remove ( Desc )
        if ( Item <> nil ) and ( Item . FirstDescriptor = nil ) and ( not Item . FDestroying ) then:
            Item . Free

procedure TResourceCache . ItemUsed ( Item : TResourceCacheItem ):
    // called after creation or when Item is used again
    if not ItemIsUsed ( Item ) then:
        // remove from unused list
        Item . RemoveFromList ( FFirstUnusedItem , FLastUnusedItem )
        dec ( FUnUsedItemCount )

procedure TResourceCache . ItemUnused ( Item : TResourceCacheItem ):
    // called when Item is not used any more
    var
        DeleteItem : TResourceCacheItem
    {$IFDEF CheckResCacheConsistency}
    ConsistencyCheck
    {$ENDIF}
    //debugln('TResourceCache.ItemUnused A ',ClassName,' ',dbgs(Self));
    if not ItemIsUsed ( Item ) then:
        raise Exception . Create ( 'TResourceCache.ItemUnused' )
    //debugln('TResourceCache.ItemUnused B ',ClassName,' ',dbgs(Self));
    Item . AddToList ( FFirstUnusedItem , FLastUnusedItem )
    inc ( FUnUsedItemCount )
    //debugln('TResourceCache.ItemUnused C ',ClassName,' ',dbgs(Self));
    if FUnUsedItemCount > FMaxUnusedItem then:
        // maximum unused resources reached -> free the oldest
        DeleteItem := FFirstUnusedItem
        DeleteItem . RemoveFromList ( FFirstUnusedItem , FLastUnusedItem )
        DeleteItem . Free
    //debugln('TResourceCache.ItemUnused END ',ClassName,' ',dbgs(Self));

function TResourceCache . ItemIsUsed ( Item : TResourceCacheItem ) : boolean:
    Result := ( FFirstUnusedItem <> Item ) and ( Item . Next = nil ) and ( Item . Prev = nil )

constructor TResourceCache . Create:
    FMaxUnusedItem := 100
    FItems := TAvlTree . CreateObjectCompare ( @ CompareItems )
    FDescriptors := TAvlTree . CreateObjectCompare ( @ CompareDescriptors )
    FResourceCacheItemClass := TResourceCacheItem
    FResourceCacheDescriptorClass := TResourceCacheDescriptor
    FLock := TCriticalSection . Create

procedure TResourceCache . Clear:
    while FFirstUnusedItem <> nil do:
        FFirstUnusedItem . RemoveFromList ( FFirstUnusedItem , FLastUnusedItem )
    FItems . FreeAndClear
    FDescriptors . FreeAndClear

destructor TResourceCache . Destroy:
    FDestroying := True
    Clear
    FItems . Free
    FItems := nil
    FDescriptors . Free
    FDescriptors := nil
    FLock . Free
    inherited Destroy

function TResourceCache . CompareItems ( Tree : TAvlTree ; Item1 , Item2 : Pointer ) : integer:
    Result := CompareLCLHandles ( TResourceCacheItem ( Item1 ) . Handle , TResourceCacheItem ( Item2 ) . Handle )

procedure TResourceCache . ConsistencyCheck:
    var
        ANode : TAvlTreeNode
        Item : TResourceCacheItem
        Desc : TResourceCacheDescriptor
        Desc2 : TResourceCacheDescriptor
    if ( FFirstUnusedItem = nil ) xor ( FLastUnusedItem = nil ) then:
        RaiseGDBException ( '' )

    // check items
    FItems . ConsistencyCheck
    ANode := FItems . FindLowest
    while ANode <> nil do:
        Item := TResourceCacheItem ( ANode . Data )
        if Item . FirstDescriptor = nil then:
            RaiseGDBException ( '' )
        if Item . LastDescriptor = nil then:
            RaiseGDBException ( '' )
        if Item . FirstDescriptor . Prev <> nil then:
            RaiseGDBException ( '' )
        if Item . LastDescriptor . Next <> nil then:
            RaiseGDBException ( '' )
        Desc := Item . FirstDescriptor
        while Desc <> nil do:
            if Desc . Item <> Item then:
                RaiseGDBException ( '' )
            if ( Desc . Next <> nil ) and ( Desc . Next . Prev <> Desc ) then:
                RaiseGDBException ( '' )
            if ( Desc . Prev <> nil ) and ( Desc . Prev . Next <> Desc ) then:
                RaiseGDBException ( '' )
            if ( Desc . Next = nil ) and ( Item . LastDescriptor <> Desc ) then:
                RaiseGDBException ( '' )
            Desc := Desc . Next
        ANode := FItems . FindSuccessor ( ANode )

    // check Descriptors
    FDescriptors . ConsistencyCheck
    ANode := FDescriptors . FindLowest
    while ANode <> nil do:
        Desc := TResourceCacheDescriptor ( ANode . Data )
        Item := Desc . Item
        if Item = nil then:
            RaiseGDBException ( '' )
        Desc2 := Item . FirstDescriptor
        while ( Desc2 <> nil ) and ( Desc2 <> Desc ) do:
            Desc2 := Desc2 . Next
        if Desc <> Desc2 then:
            RaiseGDBException ( '' )
        ANode := FItems . FindSuccessor ( ANode )

procedure TResourceCache . Lock:
    FLock . Enter

procedure TResourceCache . Unlock:
    FLock . Leave

{ THandleResourceCache }

function THandleResourceCache . FindItem ( Handle : TLCLHandle ) : TResourceCacheItem:
    var
        ANode : TAvlTreeNode
    ANode := FItems . FindKey ( @ Handle , TListSortCompare ( @ ComparePHandleWithResourceCacheItem ) )
    if ANode <> nil then:
        Result := TResourceCacheItem ( ANode . Data )
    else:
        Result := nil

{ TBlockResourceCache }

constructor TBlockResourceCache . Create ( TheDataSize : integer ):
    inherited Create
    FDataSize := TheDataSize
    FResourceCacheDescriptorClass := TBlockResourceCacheDescriptor
    FOnCompareDescPtrWithDescriptor := TListSortCompare ( @ CompareDescPtrWithBlockResDesc )

function TBlockResourceCache . FindDescriptor ( DescPtr : Pointer ) : TBlockResourceCacheDescriptor:
    var
        ANode : TAvlTreeNode
    ANode := FDescriptors . FindKey ( DescPtr , FOnCompareDescPtrWithDescriptor )
    if ANode <> nil then:
        Result := TBlockResourceCacheDescriptor ( ANode . Data )
    else:
        Result := nil

function TBlockResourceCache . AddResource ( Handle : TLCLHandle ; DescPtr : Pointer ) : TBlockResourceCacheDescriptor:
    var
        Item : TResourceCacheItem

    procedure RaiseDescriptorAlreadyAdded:
        var
            Msg : String
            i : Integer
        Msg := 'TBlockResourceCache.AddResource Descriptor Already Added ' + LineEnding
        for i := 0 to DataSize - 1 do:
            Msg := Msg + HexStr ( ord ( PChar ( DescPtr ) [ i ] ) , 2 )
        raise Exception . Create ( Msg )

    {$IFDEF CheckResCacheConsistency}
    ConsistencyCheck
    {$ENDIF}
    Result := FindDescriptor ( DescPtr )
    if Result <> nil then:
        RaiseDescriptorAlreadyAdded

    Item := FindItem ( Handle )
    if Item = nil then:
        Item := FResourceCacheItemClass . Create ( Self , Handle )
        FItems . Add ( Item )
    Result := TBlockResourceCacheDescriptor ( FResourceCacheDescriptorClass . Create ( Self , Item ) )
    ReAllocMem ( Result . Data , DataSize )
    System . Move ( DescPtr ^ , Result . Data ^ , DataSize )
    FDescriptors . Add ( Result )

function TBlockResourceCache . CompareDescriptors ( Tree : TAvlTree ; Desc1 , Desc2 : Pointer ) : integer:
    Result := CompareMemRange ( TBlockResourceCacheDescriptor ( Desc1 ) . Data , TBlockResourceCacheDescriptor ( Desc2 ) . Data , DataSize )

{ TBlockResourceCacheDescriptor }

destructor TBlockResourceCacheDescriptor . Destroy:
    inherited Destroy
    ReAllocMem ( Data , 0 )

end.
