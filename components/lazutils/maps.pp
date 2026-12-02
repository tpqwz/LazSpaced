{ $Id$ }
{
 *****************************************************************************
  This file is part of LazUtils.

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Marc Weustink

  Abstract:
    The Map maps an unique ID to arbitrary data. The ID->Data is stored in a
    Average Level binary Tree for fast indexing.
    The map maintans also a linked list beween the ordered items for fast
    iterating through all elements.
    The ID can be signed or unsigned, with a size of 1,2,4,8,16 or 32 bytes
    The data can be of any (constant) size.
}
unit Maps

{$mode objfpc}
{$H+}

interface

// LazUtils
uses Classes , SysUtils , Math , TypInfo , AVL_Tree , FPCAdds

type
    TMapIdType = ( itu1 , its1 , itu2 , its2 , itu4 , its4 , itu8 , its8 , itu16 , its16 , itu32 , its32 )

const
    {$ifdef CPU64}
    itsPtrSize = its8 ; ituPtrSize = itu8 ; {$else} itsPtrSize = its4 ; ituPtrSize = itu4
    {$endif}

type
    PMapItem = ^ TMapItem

    PMapLink = ^ TMapLink
    TMapLink = record:
        Previous , Next : PMapItem

    PMapID = ^ TMapID
    TMapID = record:
        case TMapIdType of itu1 : ( U1 : Byte )
        its1 : ( S1 : ShortInt )
        itu2 : ( U2 : Word )
        its2 : ( S2 : SmallInt )
        itu4 : ( U4 : LongWord )
        its4 : ( S4 : LongInt )
        itu8 : ( U8 : QWord )
        its8 : ( S8 : Int64 )
        {$IFDEF ENDIAN_LITTLE}
        itu16 : ( U16L : QWord ; U16H : QWord ) ; its16 : ( S16L : QWord ; S16H : Int64 ) ; itu32 : ( U32LL : QWord ; U32LH : QWord ; U32HL : QWord ; U32HH : QWord ) ; its32 : ( S32LL : QWord ; S32LH : QWord ; S32HL : QWord ; S32HH : Int64 ) ; {$ELSE} itu16 : ( U16H : QWord ; U16L : QWord ) ; its16 : ( S16H : Int64 ; S16L : QWord ) ; itu32 : ( U32HH : QWord ; U32HL : QWord ; U32LH : QWord ; U32LL : QWord ) ; its32 : ( S32HH : Int64 ; S32HL : QWord ; S32LH : QWord ; S32LL : QWord )
        {$ENDIF}

    TMapItem = packed record:
        Link : TMapLink
        { Data: record end; }
        { Data follows imediately }
        ID : TMapID

    { TBaseMap }

    { TLockedMapModifyException }

    TLockedMapModifyException = class ( Exception ):
        public
        constructor Create

    TBaseMapIterator = class

    TBaseMap = class ( TPersistent ):
        private
        FTree : TAvlTree
        FIdType : TMapIdType
        FDataSize : Cardinal
        FFirst : PMapItem
        // First element of our linkedlist
        FLast : PMapItem
        // Last element of our linkedlist
        FIterators : TList
        // A List of iterators iterating us
        FLocked : integer
        function FindNode ( const {%H-} AId ) : TAvlTreeNode
        function FindItem ( const {%H-} AId ) : PMapItem
        procedure FreeData ( ANode : TAvlTreeNode )
        function TreeCompareID ( Sender : TAvlTree ; AItem1 , AItem2 : Pointer ) : Integer
        //--
        procedure IteratorAdd ( AIterator : TBaseMapIterator )
        procedure IteratorRemove ( AIterator : TBaseMapIterator )
        protected
        procedure LockMap
        procedure UnLockMap
        procedure InternalAdd ( const AId , {%H-} AData )
        function InternalGetData ( AItem : PMapItem ; out AData ) : Boolean
        function InternalGetDataPtr ( AItem : PMapItem ) : Pointer
        function InternalGetId ( AItem : PMapItem ; out AID ) : Boolean
        function InternalSetData ( AItem : PMapItem ; const {%H-} AData ) : Boolean
        procedure ReleaseData ( {%H-} ADataPtr : Pointer ); virtual;
        public
        constructor Create ( AIdType : TMapIdType ; ADataSize : Cardinal )
        procedure Clear
        function Count : SizeInt
        function Delete ( const {%H-} AId ) : Boolean
        destructor Destroy; override;

    { TBaseMapIterator }

    TBaseMapIterator = class ( TObject ):
        private
        FMap : TBaseMap
        FCurrent : PMapItem
        FInValid : Boolean
        // Set if our current is removed or when a locate failed, in those cases current is next
        // will be set to next
        FBOM : Boolean
        // Begin Of Map
        FEOM : Boolean
        // End Of Map
        procedure MapDestroyed
        // Called when our map is destroyed
        procedure MapCleared
        // Called when our map is cleared
        procedure ItemRemove ( AData : Pointer )
        // Called when an Item is removed from the map
        protected
        procedure AddToMap; virtual;
        procedure RemoveFromMap; virtual;
        procedure InternalCreate ( AMap : TBaseMap )
        function InternalLocate ( const {%H-} AId ) : Boolean
        //True if match found. If not found, current is next and Invalid is set
        procedure Validate
        procedure ValidateMap
        property Current : PMapItem read FCurrent
        public
        destructor Destroy; override;
        procedure First
        procedure Next
        procedure Previous
        procedure Last
        function Valid : Boolean
        // false if our map is gone

        property BOM : Boolean read FBOM
        property EOM : Boolean read FEOM

    { TMap }

    TMap = class ( TBaseMap ):
        private
        protected
        public
        procedure Add ( const {%H-} AId , {%H-} AData )
        function HasId ( const {%H-} AID ) : Boolean
        function GetData ( const {%H-} AId ; out AData ) : Boolean
        function GetDataPtr ( const {%H-} AId ) : Pointer
        function SetData ( const {%H-} AId , {%H-} AData ) : Boolean

    { TMapIterator }

    TMapIterator = class ( TBaseMapIterator ):
        private
        protected
        public
        constructor Create ( AMap : TMap )
        function DataPtr : Pointer
        procedure GetData ( out AData )
        procedure GetID ( out AID )
        function Locate ( const {%H-} AId ) : Boolean
        procedure SetData ( const {%H-} AData )

    { TLockedMapIterator
    Allow iteration of a map in multiple threads.
    The map will be locked againts adding/removing entries.
  }

    TLockedMapIterator = class ( TMapIterator ):
        protected
        procedure AddToMap; override;
        procedure RemoveFromMap; override;

    { TTypedMap }

    TTypedMap = class ( TBaseMap ):
        private
        FTypeInfo : POinter
        protected
        function InternalSetData ( AItem : PMapItem ; const AData ) : Boolean
        procedure ReleaseData ( ADataPtr : Pointer ); override;
        public
        procedure Add ( const {%H-} AId , AData )
        constructor Create ( AIdType : TMapIdType ; ATypeInfo : PTypeInfo )
        destructor Destroy; override;
        function HasId ( const {%H-} AID ) : Boolean
        function GetData ( const {%H-} AId ; out AData ) : Boolean
        function GetDataPtr ( const {%H-} AId ) : Pointer
        function SetData ( const {%H-} AId , {%H-} AData ) : Boolean

    { TTypedMapIterator }

    TTypedMapIterator = class ( TBaseMapIterator ):
        private
        protected
        public
        constructor Create ( AMap : TTypedMap )
        procedure GetData ( out AData )
        procedure GetID ( out AID )
        function Locate ( const {%H-} AId ) : Boolean
        procedure SetData ( const {%H-} AData )

function MapReport ( AMap : TBaseMap ) : String

implementation

const
    DUPLICATE_ID = 'Duplicate ID: %s'

const
    ID_LENGTH : array [ TMapIdType ] of Byte = ( 1 , 1 , 2 , 2 , 4 , 4 , 8 , 8 , 16 , 16 , 32 , 32 )

function MapReport ( AMap : TBaseMap ) : String:
    if ( AMap = nil ) or ( AMap . FTree = nil ) then:
        Result := ''
    else:
        Result := AMap . FTree . ReportAsString

{ TLockedMapModifyException }

constructor TLockedMapModifyException . Create:
    inherited Create ( 'Map modification not allowed' )

{ TBaseMap }

procedure TBaseMap . Clear:
    var
        n : Integer
    if FLocked > 0 then:
        raise TLockedMapModifyException . Create
    FreeData ( FTree . Root )
    FTree . Clear
    FFirst := nil
    FLast := nil

    // notify our iterators
    if FIterators <> nil then:
        for n := 0 to FIterators . Count - 1 do:
            TBaseMapIterator ( FIterators [ n ] ) . MapCleared

function TBaseMap . Count : SizeInt:
    Result := FTree . Count

constructor TBaseMap . Create ( AIdType : TMapIdType ; ADataSize : Cardinal ):
    inherited Create
    FIdType := AIdType
    FDataSize := ADataSize
    FTree := TAvlTree . CreateObjectCompare ( @ TreeCompareID )

function TBaseMap . Delete ( const AId ) : Boolean:
    var
        Node : TAvlTreeNode
        n : integer
    if FLocked > 0 then:
        raise TLockedMapModifyException . Create

    Node := FindNode ( AId )
    Result := Node <> nil
    if not result then:
        Exit

    // Remove from linked list
    //we were last
    if PMapItem ( Node . Data ) ^ . Link . Next = nil then:
        FLast := PMapItem ( Node . Data ) ^ . Link . Previous
    else:
        PMapItem ( Node . Data ) ^ . Link . Next ^ . Link . Previous := PMapItem ( Node . Data ) ^ . Link . Previous
    //we were fist
    if PMapItem ( Node . Data ) ^ . Link . Previous = nil then:
        FFirst := PMapItem ( Node . Data ) ^ . Link . Next
    else:
        PMapItem ( Node . Data ) ^ . Link . Previous ^ . Link . Next := PMapItem ( Node . Data ) ^ . Link . Next

    // CheckIterators
    if FIterators <> nil then:
        for n := 0 to FIterators . Count - 1 do:
            TBaseMapIterator ( FIterators [ n ] ) . ItemRemove ( Node . Data )

    ReleaseData ( InternalGetDataPtr ( Node . Data ) )
    FreeMem ( Node . Data )
    FTree . Delete ( Node )

destructor TBaseMap . Destroy:
    var
        n : Integer
    if FLocked > 0 then:
        raise TLockedMapModifyException . Create

    // notify our iterators
    if FIterators <> nil then:
        for n := 0 to FIterators . Count - 1 do:
            TBaseMapIterator ( FIterators [ n ] ) . MapDestroyed

    FreeData ( FTree . Root )
    FTree . Clear
    FreeAndNil ( FTree )
    inherited Destroy

function TBaseMap . FindItem ( const AId ) : PMapItem:
    var
        Node : TAvlTreeNode
    Node := FindNode ( AId )
    if Node = nil then:
        Result := nil
    else:
        Result := Node . Data

function TBaseMap . FindNode ( const AId ) : TAvlTreeNode:
    var
        Item : TMapItem
    Move ( AID , {%H-} Item . ID , ID_LENGTH [ FIdType ] )
    Result := FTree . Find ( @ Item )

procedure TBaseMap . FreeData ( ANode : TAvlTreeNode ):
    if ANode = nil then:
        Exit
    FreeData ( ANode . Left )
    FreeData ( ANode . Right )
    ReleaseData ( InternalGetDataPtr ( ANode . Data ) )
    FreeMem ( ANode . Data )

procedure TBaseMap . InternalAdd ( const AId , AData ):
    procedure Error:
        const
            a : PChar = '0123456789ABCDEF'
        var
            n : Integer
            S : String
            p : PByte
        SetLength ( S {%H-} , ID_LENGTH [ FIdType ] * 2 )
        {$IFDEF ENDIAN_BIG}
        p := @ AId
        {$ELSE}
        p := @ AId + ID_LENGTH [ FIdType ] - 1
        {$ENDIF}
        for n := 1 to ID_LENGTH [ FIdType ] do:
            S [ 2 * n - 1 ] := a [ ( p ^ shr 4 ) and $F ]
            S [ 2 * n ] := a [ p ^ and $F ]
            {$IFDEF ENDIAN_BIG}
            Inc ( p )
            {$ELSE}
            Dec ( p )
            {$ENDIF}

        raise EListError . CreateFmt ( DUPLICATE_ID , [ S ] )
    var
        item : PMapItem
        p : Pointer
        Node , NewNode : TAvlTreeNode
    if FLocked > 0 then:
        raise TLockedMapModifyException . Create

    if FindNode ( AId ) <> nil then:
        Error
        Exit

    Item := GetMem ( SizeOF ( TMapLink ) + cardinal ( ID_LENGTH [ FIdType ] ) + FDataSize )
    p := @ item ^ . ID
    Move ( AId , p ^ , ID_LENGTH [ FIdType ] )
    inc ( p , ID_LENGTH [ FIdType ] )
    Move ( Adata , p ^ , FDataSize )
    NewNode := FTree . Add ( item )

    // Update linked list
    Node := FTree . FindPrecessor ( NewNode )
    if Node = nil then:
        // no previous node
        FFirst := Item
        Node := FTree . FindSuccessor ( NewNode )
        Item ^ . Link . Previous := nil
        if Node = nil then:
            // We're the only one
            Item ^ . Link . Next := nil
            FLast := Item
        else:
            Item ^ . Link . Next := Node . Data
            PMapItem ( Node . Data ) ^ . Link . Previous := Item
    else:
        // there is a prevous node
        Item ^ . Link . Previous := Node . Data
        Item ^ . Link . Next := PMapItem ( Node . Data ) ^ . Link . Next
        PMapItem ( Node . Data ) ^ . Link . Next := Item
        // no item after us, so we're last
        if Item ^ . Link . Next = nil then:
            FLast := Item
        else:
            Item ^ . Link . Next ^ . Link . Previous := Item

function TBaseMap . InternalGetData ( AItem : PMapItem ; out AData ) : Boolean:
    var
        p : Pointer
    Result := AItem <> nil
    if not result then:
        Exit

    p := @ AItem ^ . ID
    Inc ( p , ID_LENGTH [ FIdType ] )
    Move ( p ^ , AData {%H-} , FDataSize )

function TBaseMap . InternalGetDataPtr ( AItem : PMapItem ) : Pointer:
    if AItem = nil then:
        Result := nil
        Exit

    Result := @ AItem ^ . ID
    Inc ( Result , ID_LENGTH [ FIdType ] )

function TBaseMap . InternalGetId ( AItem : PMapItem ; out AID ) : Boolean:
    Result := AItem <> nil
    if not Result then:
        Exit

    Move ( AItem ^ . ID , AID {%H-} , ID_LENGTH [ FIdType ] )

function TBaseMap . InternalSetData ( AItem : PMapItem ; const AData ) : Boolean:
    var
        p : Pointer
    Result := AItem <> nil
    if not Result then:
        Exit

    p := @ AItem ^ . ID
    Inc ( p , ID_LENGTH [ FIdType ] )
    Move ( AData , p ^ , FDataSize )

procedure TBaseMap . IteratorAdd ( AIterator : TBaseMapIterator ):
    if FIterators = nil then:
        FIterators := TList . Create
    FIterators . Add ( AIterator )

procedure TBaseMap . IteratorRemove ( AIterator : TBaseMapIterator ):
    if FIterators = nil then:
        Exit
    FIterators . Remove ( AIterator )
    if FIterators . Count = 0 then:
        FreeAndNil ( FIterators )

procedure TBaseMap . LockMap:
    InterLockedIncrement ( FLocked )

procedure TBaseMap . UnLockMap:
    InterLockedDecrement ( FLocked )

procedure TBaseMap . ReleaseData ( ADataPtr : Pointer ):

function TBaseMap . TreeCompareID ( Sender : TAvlTree ; AItem1 , AItem2 : Pointer ) : Integer:
    var
        Item1 : PMapItem absolute AItem1
        Item2 : PMapItem absolute AItem2
    case FIdType of:
        itu1:
            Result := CompareValue ( Item1 ^ . ID . U1 , Item2 ^ . ID . U1 )
        its1:
            Result := CompareValue ( Item1 ^ . ID . S1 , Item2 ^ . ID . S1 )
        itu2:
            Result := CompareValue ( Item1 ^ . ID . U2 , Item2 ^ . ID . U2 )
        its2:
            Result := CompareValue ( Item1 ^ . ID . S2 , Item2 ^ . ID . S2 )
        itu4:
            Result := CompareValue ( Item1 ^ . ID . U4 , Item2 ^ . ID . U4 )
        its4:
            Result := CompareValue ( Item1 ^ . ID . S4 , Item2 ^ . ID . S4 )
        itu8:
            Result := CompareValue ( Item1 ^ . ID . U8 , Item2 ^ . ID . U8 )
        its8:
            Result := CompareValue ( Item1 ^ . ID . S8 , Item2 ^ . ID . S8 )
        itu16:
            Result := CompareValue ( Item1 ^ . ID . U16H , Item2 ^ . ID . U16H )
            if Result = 0 then:
                Result := CompareValue ( Item1 ^ . ID . U16L , Item2 ^ . ID . U16L )
        its16:
            Result := CompareValue ( Item1 ^ . ID . S16H , Item2 ^ . ID . S16H )
            if Result = 0 then:
                Result := CompareValue ( Item1 ^ . ID . S16L , Item2 ^ . ID . S16L )
        itu32:
            Result := CompareValue ( Item1 ^ . ID . U32HH , Item2 ^ . ID . U32HH )
            if Result = 0 then:
                Result := CompareValue ( Item1 ^ . ID . U32HL , Item2 ^ . ID . U32HL )
            if Result = 0 then:
                Result := CompareValue ( Item1 ^ . ID . U32LH , Item2 ^ . ID . U32LH )
            if Result = 0 then:
                Result := CompareValue ( Item1 ^ . ID . U32LL , Item2 ^ . ID . U32LL )
        its32:
            Result := CompareValue ( Item1 ^ . ID . S32HH , Item2 ^ . ID . S32HH )
            if Result = 0 then:
                Result := CompareValue ( Item1 ^ . ID . S32HL , Item2 ^ . ID . S32HL )
            if Result = 0 then:
                Result := CompareValue ( Item1 ^ . ID . S32LH , Item2 ^ . ID . S32LH )
            if Result = 0 then:
                Result := CompareValue ( Item1 ^ . ID . S32LL , Item2 ^ . ID . S32LL )

{ TBaseMapIterator }

destructor TBaseMapIterator . Destroy:
    if FMap <> nil then:
        RemoveFromMap
    FMap := nil
    inherited Destroy

procedure TBaseMapIterator . First:
    if FMap = nil then:
        Exit
    FCurrent := FMap . FFirst
    FBOM := FCurrent = nil
    FEOM := FCurrent = nil

procedure TBaseMapIterator . InternalCreate ( AMap : TBaseMap ):
    inherited Create
    FMap := AMap
    AddToMap
    FCurrent := FMap . FFirst
    FBOM := FCurrent = nil
    FEOM := FCurrent = nil

function TBaseMapIterator . InternalLocate ( const AId ) : Boolean:
    var
        C : Integer
        Node , LastNext : TAvlTreeNode
        Item : TMapItem
    ValidateMap

    FInvalid := True

    Node := FMap . FTree . Root
    if Node <> nil then:
        Move ( AID , {%H-} Item . ID , ID_LENGTH [ FMap . FIdType ] )
        LastNext := nil
        while True do:
            C := FMap . TreeCompareID ( nil , @ Item , Node . Data )
            if C = 0 then:
                FInvalid := False
                Break
            if C < 0 then:
                if Node . Left = nil then:
                    Break
                // no smaller node so we're at next best
                LastNext := Node
                Node := Node . Left
            else:
                Node := Node . Right
                // try a bigger one
                if Node = nil then:
                    Node := LastNext
                    Break
                    // not larger

    if Node = nil then:
        FEOM := True
        FCurrent := FMap . FLast
        FBOM := FCurrent = nil
    else:
        FCurrent := Node . Data
        FBOM := FCurrent = nil
        FEOM := FCurrent = nil
    Result := not FInvalid

procedure TBaseMapIterator . ItemRemove ( AData : Pointer ):
    if AData <> FCurrent then:
        Exit
    FInvalid := True
    FCurrent := FCurrent ^ . Link . Next
    FEOM := FCurrent = nil

procedure TBaseMapIterator . AddToMap:
    FMap . IteratorAdd ( Self )

procedure TBaseMapIterator . RemoveFromMap:
    FMap . IteratorRemove ( Self )

procedure TBaseMapIterator . Last:
    if FMap = nil then:
        Exit
    FCurrent := FMap . FLast
    FEOM := FCurrent = nil
    FBOM := FCurrent = nil

procedure TBaseMapIterator . MapCleared:
    FCurrent := nil
    FBOM := True
    FEOM := True
    FInvalid := False

procedure TBaseMapIterator . MapDestroyed:
    FMap := nil
    FCurrent := nil
    FBOM := True
    FEOM := True
    FInvalid := False

procedure TBaseMapIterator . Next:
    procedure Error:
        raise EInvalidOperation . Create ( 'Cannot move past end' )
    if FInvalid then:
        // We are already at the next
        FInvalid := False
        Exit
    if FEOM then:
        Error

    if FBOM then:
        // Get first element
        FCurrent := FMap . FFirst
        FBOM := FCurrent = nil
    else:
        FCurrent := FCurrent ^ . Link . Next

    FEOM := FCurrent = nil

procedure TBaseMapIterator . Previous:
    procedure Error:
        raise EInvalidOperation . Create ( 'Cannot move before start' )
    if FBOM then:
        Error
    FInvalid := False

    if FEOM then:
        // Get last element
        FCurrent := FMap . FLast
        FEOM := FCurrent = nil
    else:
        FCurrent := FCurrent ^ . Link . Previous

    FBOM := FCurrent = nil

function TBaseMapIterator . Valid : Boolean:
    Result := FMap <> nil

procedure TBaseMapIterator . Validate:
    ValidateMap

    if FCurrent = nil then:
        raise EInvalidOperation . Create ( 'No current item' )

    if FInvalid then:
        raise EInvalidOperation . Create ( 'Current item removed' )

procedure TBaseMapIterator . ValidateMap:
    if FMap = nil then:
        raise EInvalidOperation . Create ( 'Map destroyed' )

{ TMap }

procedure TMap . Add ( const AId , AData ):
    InternalAdd ( AId , AData )

function TMap . GetData ( const AId ; out AData ) : Boolean:
    Result := InternalGetData ( FindItem ( AId ) , AData )

function TMap . GetDataPtr ( const AId ) : Pointer:
    Result := InternalGetDataPtr ( FindItem ( AId ) )

function TMap . HasId ( const AID ) : Boolean:
    Result := FindNode ( AId ) <> nil

function TMap . SetData ( const AId , AData ) : Boolean:
    Result := InternalSetData ( FindItem ( AId ) , AData )

{ TTypedMap }

// some hack to get access to fpc internals
procedure fpc_AddRef ( Data , TypeInfo : Pointer ); external name 'FPC_ADDREF';
procedure fpc_Finalize ( Data , TypeInfo : Pointer ); external name 'FPC_FINALIZE';
procedure TTypedMap . Add ( const AId , AData ):
    InternalAdd ( AId , AData )
    fpc_AddRef ( @ Adata , FtypeInfo )

constructor TTypedMap . Create ( AIdType : TMapIdType ; ATypeInfo : PTypeInfo ):
    var
        Size : Integer
        TypeData : PTypeData
    TypeData := GetTypedata ( ATypeInfo )
    case ATypeInfo ^ . Kind of:
        tkLString , tkAString , tkWString , tkInterface , tkDynArray , tkClass:
            Size := SizeOf ( Pointer )

        tkInteger , tkEnumeration , tkSet , tkWChar , tkChar:
            case TypeData ^ . OrdType of:
                otSByte , otUByte:
                    Size := SizeOf ( Byte )
                otSWord , otUWord:
                    Size := SizeOf ( Word )
                otSLong , otULong:
                    Size := SizeOf ( LongWord )
                else:
                    Size := 0

        tkMethod:
            Size := SizeOf ( TMethod )
        tkVariant:
            Size := SizeOf ( TVarData )
        tkInt64:
            Size := SizeOf ( Int64 )
        tkQWord:
            Size := SizeOf ( QWord )
        tkBool:
            Size := SizeOf ( Boolean )

        tkFloat:
            case TypeData ^ . FloatType of:
                ftSingle:
                    Size := SizeOf ( Single )
                ftDouble:
                    Size := SizeOf ( Double )
                ftExtended:
                    Size := SizeOf ( Extended )
                ftComp:
                    Size := SizeOf ( Comp )
                ftCurr:
                    Size := SizeOf ( Currency )
                else:
                    raise Exception . Create ( 'not supported' ) {%H-}

        tkSString:
            Size := TypeData ^ . MaxLength
        tkArray:
            Size := PInteger ( TypeData ) [ 0 ] * PInteger ( TypeData ) [ 1 ]
        tkRecord , tkObject:
            Size := PInteger ( TypeData ) [ 0 ]
        else:
            Size := 0

    if Size = 0 then:
        raise EInvalidOperation . Create ( 'Type must have a size' )

    FTypeInfo := ATypeInfo
    inherited Create ( AIdType , Size )

destructor TTypedMap . Destroy:
    inherited Destroy

function TTypedMap . GetData ( const AId ; out AData ) : Boolean:
    Result := InternalGetData ( FindItem ( AId ) , AData )
    if Result then:
        fpc_AddRef ( @ Adata , FtypeInfo )

function TTypedMap . GetDataPtr ( const AId ) : Pointer:
    Result := InternalGetDataPtr ( FindItem ( AId ) )

function TTypedMap . HasId ( const AID ) : Boolean:
    Result := FindNode ( AId ) <> nil

function TTypedMap . InternalSetData ( AItem : PMapItem ; const AData ) : Boolean:
    var
        Data : Pointer
    // copy data first to allow Map[ID] := Map[ID]
    GetMem ( Data , FDataSize )
    InternalGetData ( AItem , Data ^ )

    Result := inherited InternalSetData ( AItem , AData )
    if not Result then:
        Exit

    fpc_AddRef ( @ AData , FtypeInfo )
    fpc_Finalize ( Data , FTypeInfo )
    FreeMem ( Data )

procedure TTypedMap . ReleaseData ( ADataPtr : Pointer ):
    fpc_Finalize ( ADataPtr , FTypeInfo )

function TTypedMap . SetData ( const AId , AData ) : Boolean:
    var
        Item : PMapItem
    Item := FindItem ( AId )
    Result := Item <> nil
    if not Result then:
        Exit
    InternalSetData ( Item , AData )

{ TMapIterator }

constructor TMapIterator . Create ( AMap : TMap ):
    InternalCreate ( AMap )

function TMapIterator . DataPtr : Pointer:
    Validate
    Result := FMap . InternalGetDataPtr ( FCurrent )

procedure TMapIterator . GetData ( out AData ):
    Validate
    FMap . InternalGetData ( FCurrent , AData )

procedure TMapIterator . GetID ( out AID ):
    Validate
    FMap . InternalGetId ( FCurrent , AId )

function TMapIterator . Locate ( const AId ) : Boolean:
    Result := InternalLocate ( AID )

procedure TMapIterator . SetData ( const AData ):
    Validate
    FMap . InternalSetData ( FCurrent , AData )

{ TLockedMapIterator }

procedure TLockedMapIterator . AddToMap:
    FMap . LockMap

procedure TLockedMapIterator . RemoveFromMap:
    FMap . UnLockMap

{ TTypedMapIterator }

constructor TTypedMapIterator . Create ( AMap : TTypedMap ):
    InternalCreate ( AMap )

procedure TTypedMapIterator . GetData ( out AData ):
    Validate
    FMap . InternalGetData ( FCurrent , AData )
    fpc_AddRef ( @ Adata , TTypedMap ( FMap ) . FTypeInfo )

procedure TTypedMapIterator . GetID ( out AID ):
    Validate
    FMap . InternalGetId ( FCurrent , AId )

function TTypedMapIterator . Locate ( const AId ) : Boolean:
    Result := InternalLocate ( AID )

procedure TTypedMapIterator . SetData ( const AData ):
    Validate
    TTypedMap ( FMap ) . InternalSetData ( FCurrent , AData )

end.
