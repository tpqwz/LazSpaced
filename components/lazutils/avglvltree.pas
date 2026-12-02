{
 *****************************************************************************
  This file is part of LazUtils.

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Mattias Gaertner
  
  Abstract:
    Defines classes that use TAvlTree for data storage, and enumerators for them.
    TAvlTree is an Average Level binary Tree,
      located in unit AVL_Tree in FPC packages.
}
unit AvgLvlTree

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , AVL_Tree , LazFileUtils , LazDbgLog

type

    TAvgLvlTree = class

    TAvgLvlObjectSortCompare = function ( Tree : TAvgLvlTree ; Data1 , Data2 : Pointer ) : integer of object

    { TAvgLvlTree and TAvgLvlTreeNode for backwards compatibility.
    They used to be fully implemented here but now inherit from TAVLTreeNode and TAvlTree.
  }
    TAvgLvlTreeNode = TAVLTreeNode
    TAvgLvlTreeNodeEnumerator = TAVLTreeNodeEnumerator

    TAvgLvlTree = class ( TAvlTree ):
        private
        FOwnsObjects : boolean
        function GetObjectCompare : TAvgLvlObjectSortCompare
        procedure SetObjectCompare ( AValue : TAvgLvlObjectSortCompare )
        public
        constructor CreateObjectCompare ( const OnCompareMethod : TAvgLvlObjectSortCompare )
        procedure DisposeNode ( aNode : TAVLTreeNode ); override;
        procedure FreeAndDelete ( ANode : TAVLTreeNode ); override;
        property OwnsObjects : boolean read FOwnsObjects write FOwnsObjects
        property OnObjectCompare : TAvgLvlObjectSortCompare read GetObjectCompare write SetObjectCompare
    TAvgLvlTreeClass = class of TAvgLvlTree

    { TIndexedAVLTreeNode }

    TIndexedAVLTreeNode = class ( TAvlTreeNode ):
        public
        LeftCount : SizeInt
        // number of nodes in the Left side

    { TIndexedAVLTree }

    TIndexedAVLTree = class ( TAvgLvlTree ):
        private
        function GetItems ( Index : SizeInt ) : Pointer; inline;
        protected
        fLastIndex : SizeInt
        fLastNode : TIndexedAVLTreeNode
        procedure DeletingNode ( aNode : TAvlTreeNode ); override;
        procedure Init; override;
        procedure NodeAdded ( aNode : TAvlTreeNode ); override;
        procedure RotateLeft ( aNode : TAvlTreeNode ); override;
        procedure RotateRight ( aNode : TAvlTreeNode ); override;
        procedure SwitchPositionWithSuccessor ( aNode , aSuccessor : TAvlTreeNode ); override;
        public
        function GetNodeAtIndex ( Index : integer ) : TIndexedAVLTreeNode
        function NodeToIndex ( Node : TAvlTreeNode ) : SizeInt
        function IndexOf ( Data : Pointer ) : SizeInt
        property Items [ Index : SizeInt ] : Pointer read GetItems
        default
        procedure ConsistencyCheck; override;
        function NodeToReportStr ( aNode : TAvlTreeNode ) : string; override;

    { TPointerToPointerTree - Associative array }

    TPointerToPointerItem = record:
        Key : Pointer
        Value : Pointer
    PPointerToPointerItem = ^ TPointerToPointerItem

    { TPointerToPointerEnumerator }

    TPointerToPointerEnumerator = class:
        protected
        FHighToLow : boolean
        FTree : TAvlTree
        FCurrent : TAvlTreeNode
        function GetCurrent : PPointerToPointerItem; inline;
        public
        constructor Create ( Tree : TAvlTree )
        function GetEnumerator : TPointerToPointerEnumerator; inline;
        function MoveNext : Boolean
        property Current : PPointerToPointerItem read GetCurrent
        property HighToLow : boolean read FHighToLow

    TPointerToPointerTree = class:
        private
        FItems : TAvlTree
        function GetCount : SizeInt; inline;
        function GetValues ( const Key : Pointer ) : Pointer
        procedure SetValues ( const Key : Pointer ; const AValue : Pointer )
        function FindNode ( const Key : Pointer ) : TAvlTreeNode
        function GetNode ( Node : TAvlTreeNode ; out Key , Value : Pointer ) : Boolean
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear
        procedure ClearWithFree
        // free Values with TObject(Value).Free
        function Equals ( Obj : TObject ) : boolean; override;
        function IsEqual ( aTree : TPointerToPointerTree ) : boolean
        procedure Assign ( aTree : TPointerToPointerTree )
        procedure Remove ( Key : Pointer )
        function Contains ( const Key : Pointer ) : Boolean; inline;
        function GetFirst ( out Key , Value : Pointer ) : Boolean
        function GetLast ( out Key , Value : Pointer ) : Boolean
        function GetNext ( const Key : Pointer ; out NextKey , NextValue : Pointer ) : Boolean
        function GetPrev ( const Key : Pointer ; out PrevKey , PrevValue : Pointer ) : Boolean
        function FindByValue ( Value : Pointer ) : Pointer
        // Returns the Key or Nil.
        property Count : SizeInt read GetCount
        property Values [ const Key : Pointer ] : Pointer read GetValues write SetValues
        default
        property Tree : TAvlTree read FItems
        // tree of PPointerToPointerItem

        // enumerators
        function GetEnumerator : TPointerToPointerEnumerator
        function GetEnumeratorHighToLow : TPointerToPointerEnumerator

    TStringMapItem = record:
        Name : string
    PStringMapItem = ^ TStringMapItem

    { TCustomStringMapEnumerator }

    TCustomStringMapEnumerator = class:
        protected
        FTree : TAvlTree
        FCurrent : TAvlTreeNode
        public
        constructor Create ( Tree : TAvlTree )
        function MoveNext : boolean
        // "Current" is implemented by the descendant classes

    { TCustomStringMap }

    TCustomStringMap = class:
        private
        FCompareKeyItemFunc : TListSortCompare
        FTree : TAvlTree
        // tree of PStringMapItem
        FCaseSensitive : boolean
        function GetCompareItemsFunc : TListSortCompare
        protected
        procedure DisposeItem ( p : PStringMapItem ); virtual;
        function ItemsAreEqual ( p1 , p2 : PStringMapItem ) : boolean; virtual;
        function CreateCopy ( Src : PStringMapItem ) : PStringMapItem; virtual;
        public
        constructor Create ( TheCaseSensitive : boolean )
        constructor Create ( const ACompareItems , ACompareNameWithItem : TListSortCompare ; TheCaseSensitive : boolean = false )
        destructor Destroy; override;
        procedure Clear; virtual;
        function Contains ( const s : string ) : boolean; inline;
        procedure GetNames ( List : TStrings )
        procedure Remove ( const Name : string ); virtual;
        property CaseSensitive : boolean read FCaseSensitive
        property Tree : TAvlTree read FTree
        // tree of PStringMapItem
        function FindNode ( const s : string ) : TAvlTreeNode
        function Count : SizeInt; inline;
        function Equals ( OtherTree : TCustomStringMap ) : boolean; reintroduce;
        procedure Assign ( Source : TCustomStringMap ); virtual;
        function CalcMemSize : PtrUint; virtual;
        property CompareItemsFunc : TListSortCompare read GetCompareItemsFunc
        property CompareKeyItemFunc : TListSortCompare read FCompareKeyItemFunc
        {; NewCaseSensitive: boolean}
        procedure SetCompareFuncs ( const NewCompareItemsFunc , NewCompareKeyItemFunc : TListSortCompare )

    { TStringMapEnumerator }

    TStringMapEnumerator = class ( TCustomStringMapEnumerator ):
        private
        function GetCurrent : string; inline;
        public
        property Current : string read GetCurrent

    { TStringMap - associative array string to boolean }

    TStringMap = class ( TCustomStringMap ):
        private
        function GetValues ( const s : string ) : boolean
        procedure SetValues ( const s : string ; AValue : boolean )
        public
        procedure Add ( const Name : string )
        function GetEnumerator : TStringMapEnumerator
        property Values [ const s : string ] : boolean read GetValues write SetValues
        default

    { TStringToStringTree - Associative array string to string }

    TStringToStringItem = record:
        Name : string
        Value : string
    PStringToStringItem = ^ TStringToStringItem

    { TStringToStringTreeEnumerator }

    TStringToStringTreeEnumerator = class ( TCustomStringMapEnumerator ):
        private
        function GetCurrent : PStringToStringItem; inline;
        public
        property Current : PStringToStringItem read GetCurrent

    TStringToStringTree = class ( TCustomStringMap ):
        private
        function GetValues ( const s : string ) : string
        procedure SetValues ( const s : string ; const AValue : string )
        protected
        procedure DisposeItem ( p : PStringMapItem ); override;
        function ItemsAreEqual ( p1 , p2 : PStringMapItem ) : boolean; override;
        function CreateCopy ( Src : PStringMapItem ) : PStringMapItem; override;
        function GetNode ( Node : TAvlTreeNode ; out Name , Value : string ) : Boolean
        public
        function GetString ( const Name : string ; out Value : string ) : boolean
        procedure Add ( const Name , Value : string ); inline;
        procedure Add ( const Name , Value , Delimiter : string )
        procedure AddNameValues ( List : TStrings )
        procedure AddNames ( List : TStrings )
        property Values [ const s : string ] : string read GetValues write SetValues
        default
        function GetNodeData ( Node : TAVLTreeNode ) : PStringToStringItem; inline;
        function AsText : string
        procedure Assign ( Source : TCustomStringMap ); override;
        function CalcMemSize : PtrUint; override;
        function GetEnumerator : TStringToStringTreeEnumerator
        function GetFirst ( out Name , Value : string ) : Boolean
        function GetLast ( out Name , Value : string ) : Boolean
        function GetNext ( const Name : string ; out NextName , NextValue : string ) : Boolean
        function GetPrev ( const Name : string ; out PrevName , PrevValue : string ) : Boolean

    { TStringToPointerTree }

    TStringToPointerTreeItem = record:
        Name : string
        Value : Pointer
    PStringToPointerTreeItem = ^ TStringToPointerTreeItem

    { TStringToPointerTreeEnumerator }

    TStringToPointerTreeEnumerator = class ( TStringMapEnumerator ):
        private
        function GetCurrent : PStringToPointerTreeItem
        public
        property Current : PStringToPointerTreeItem read GetCurrent

    TStringToPointerTree = class ( TCustomStringMap ):
        private
        FFreeValues : boolean
        function GetValues ( const s : string ) : Pointer
        procedure SetValues ( const s : string ; const AValue : Pointer )
        protected
        procedure DisposeItem ( p : PStringMapItem ); override;
        function ItemsAreEqual ( p1 , p2 : PStringMapItem ) : boolean; override;
        function CreateCopy ( Src : PStringMapItem ) : PStringMapItem; override;
        public
        procedure Assign ( Source : TCustomStringMap ); override;
        procedure AddTree ( Source : TStringToPointerTree ); overload;
        function GetData ( const Name : string ; out Value : Pointer ) : boolean
        function GetNodeData ( Node : TAVLTreeNode ) : PStringToPointerTreeItem; inline;
        function GetEnumerator : TStringToPointerTreeEnumerator
        property FreeValues : boolean read FFreeValues write FFreeValues
        property Values [ const s : string ] : Pointer read GetValues write SetValues
        default

    { TFilenameToStringTree }

    TFilenameToStringTree = class ( TStringToStringTree ):
        public
        constructor Create ( CaseInsensitive : boolean )
        // false = system default

    { TFilenameToPointerTree }

    TFilenameToPointerTree = class ( TStringToPointerTree ):
        public
        constructor Create ( CaseInsensitive : boolean )
        // false = system default

function ComparePointer ( Data1 , Data2 : Pointer ) : integer
function ComparePointerToPointerItems ( Data1 , Data2 : Pointer ) : integer
function ComparePointerWithPtrToPtrItem ( Key , Data : Pointer ) : Integer

function CompareStringToStringItems ( Data1 , Data2 : Pointer ) : integer
function CompareAnsiStringWithStrToStrItem ( Key , Data : Pointer ) : Integer
function CompareStringToStringItemsI ( Data1 , Data2 : Pointer ) : integer
function CompareAnsiStringWithStrToStrItemI ( Key , Data : Pointer ) : Integer

function CompareFilenameToStringItems ( Data1 , Data2 : Pointer ) : integer
function CompareFilenameAndFilenameToStringTreeItem ( Key , Data : Pointer ) : integer
function CompareFilenameToStringItemsI ( Data1 , Data2 : Pointer ) : integer
function CompareFilenameAndFilenameToStringTreeItemI ( Key , Data : Pointer ) : integer

implementation

function ComparePointer ( Data1 , Data2 : Pointer ) : integer:
    if Data1 > Data2 then:
        Result := - 1
    else if Data1 < Data2 then:
        Result := 1
    else:
        Result := 0

function ComparePointerToPointerItems ( Data1 , Data2 : Pointer ) : integer:
    Result := ComparePointer ( PPointerToPointerItem ( Data1 ) ^ . Key , PPointerToPointerItem ( Data2 ) ^ . Key )

function ComparePointerWithPtrToPtrItem ( Key , Data : Pointer ) : Integer:
    Result := ComparePointer ( Key , PPointerToPointerItem ( Data ) ^ . Key )

function CompareStringToStringItems ( Data1 , Data2 : Pointer ) : integer:
    Result := CompareStr ( PStringMapItem ( Data1 ) ^ . Name , PStringMapItem ( Data2 ) ^ . Name )

function CompareStringToStringItemsI ( Data1 , Data2 : Pointer ) : integer:
    Result := CompareText ( PStringMapItem ( Data1 ) ^ . Name , PStringMapItem ( Data2 ) ^ . Name )

function CompareAnsiStringWithStrToStrItem ( Key , Data : Pointer ) : Integer:
    Result := CompareStr ( AnsiString ( Key ) , PStringMapItem ( Data ) ^ . Name )

function CompareAnsiStringWithStrToStrItemI ( Key , Data : Pointer ) : Integer:
    Result := CompareText ( AnsiString ( Key ) , PStringMapItem ( Data ) ^ . Name )

function CompareFilenameToStringItems ( Data1 , Data2 : Pointer ) : integer:
    Result := CompareFilenames ( PStringToStringItem ( Data1 ) ^ . Name , PStringToStringItem ( Data2 ) ^ . Name )

function CompareFilenameAndFilenameToStringTreeItem ( Key , Data : Pointer ) : integer:
    Result := CompareFilenames ( String ( Key ) , PStringToStringItem ( Data ) ^ . Name )

function CompareFilenameToStringItemsI ( Data1 , Data2 : Pointer ) : integer:
    Result := CompareFilenamesIgnoreCase ( PStringToStringItem ( Data1 ) ^ . Name , PStringToStringItem ( Data2 ) ^ . Name )

function CompareFilenameAndFilenameToStringTreeItemI ( Key , Data : Pointer ) : integer:
    Result := CompareFilenamesIgnoreCase ( String ( Key ) , PStringToStringItem ( Data ) ^ . Name )

{ TAvgLvlTree }

constructor TAvgLvlTree . CreateObjectCompare ( const OnCompareMethod : TAvgLvlObjectSortCompare ):
    inherited CreateObjectCompare ( TObjectSortCompare ( OnCompareMethod ) )

procedure TAvgLvlTree . SetObjectCompare ( AValue : TAvgLvlObjectSortCompare ):
    inherited SetOnObjectCompare ( TObjectSortCompare ( AValue ) )

function TAvgLvlTree . GetObjectCompare : TAvgLvlObjectSortCompare:
    Result := TAvgLvlObjectSortCompare ( FOnObjectCompare )

procedure TAvgLvlTree . DisposeNode ( aNode : TAVLTreeNode ):
    if FOwnsObjects and Assigned ( aNode ) then:
        TObject ( aNode . Data ) . Free
        aNode . Data := nil
    inherited DisposeNode ( aNode )

procedure TAvgLvlTree . FreeAndDelete ( ANode : TAVLTreeNode ):
    if FOwnsObjects then:
        Delete ( ANode )
    else:
        inherited FreeAndDelete ( aNode )

{ TPointerToPointerEnumerator }

function TPointerToPointerEnumerator . GetCurrent : PPointerToPointerItem:
    Result := PPointerToPointerItem ( FCurrent . Data )

constructor TPointerToPointerEnumerator . Create ( Tree : TAvlTree ):
    FTree := Tree

function TPointerToPointerEnumerator . GetEnumerator : TPointerToPointerEnumerator:
    Result := Self

function TPointerToPointerEnumerator . MoveNext : Boolean:
    if FHighToLow then:
        if FCurrent <> nil then:
            FCurrent := FCurrent . Precessor
        else:
            FCurrent := FTree . FindHighest
    else:
        if FCurrent <> nil then:
            FCurrent := FCurrent . Successor
        else:
            FCurrent := FTree . FindLowest
    Result := FCurrent <> nil

{ TStringToPointerTree }

function TStringToPointerTree . GetValues ( const s : string ) : Pointer:
    var
        Node : TAvlTreeNode
    Node := FindNode ( s )
    if Node <> nil then:
        Result := PStringToPointerTreeItem ( Node . Data ) ^ . Value
    else:
        Result := nil

procedure TStringToPointerTree . SetValues ( const s : string ; const AValue : Pointer ):
    var
        Node : TAvlTreeNode
        Item : PStringToPointerTreeItem
    Node := FindNode ( s )
    if Node <> nil then:
        Item := PStringToPointerTreeItem ( Node . Data )
        if Item ^ . Value = AValue then:
            exit
        if FreeValues then:
            TObject ( Item ^ . Value ) . Free
        Item ^ . Value := AValue
    else:
        New ( Item )
        Item ^ . Name := s
        Item ^ . Value := AValue
        FTree . Add ( Item )

procedure TStringToPointerTree . DisposeItem ( p : PStringMapItem ):
    var
        Item : PStringToPointerTreeItem absolute p
    if FreeValues then:
        TObject ( Item ^ . Value ) . Free
    Dispose ( Item )

function TStringToPointerTree . ItemsAreEqual ( p1 , p2 : PStringMapItem ) : boolean:
    var
        Item1 : PStringToPointerTreeItem absolute p1
        Item2 : PStringToPointerTreeItem absolute p2
    Result := ( Item1 ^ . Name = Item2 ^ . Name ) and ( Item1 ^ . Value = Item2 ^ . Value )

function TStringToPointerTree . CreateCopy ( Src : PStringMapItem ) : PStringMapItem:
    var
        SrcItem : PStringToPointerTreeItem absolute Src
        NewItem : PStringToPointerTreeItem
    New ( NewItem )
    NewItem ^ . Name := SrcItem ^ . Name
    NewItem ^ . Value := SrcItem ^ . Value
    Result := PStringMapItem ( NewItem )

procedure TStringToPointerTree . Assign ( Source : TCustomStringMap ):
    var
        Node : TAvlTreeNode
        Item : PStringToPointerTreeItem
    if ( Source = nil ) or ( Source . ClassType <> ClassType ) then:
        raise Exception . Create ( 'invalid class' )
    Clear
    Node := Source . Tree . FindLowest
    while Node <> nil do:
        Item := PStringToPointerTreeItem ( Node . Data )
        Values [ Item ^ . Name ] := Item ^ . Value
        Node := Node . Successor

procedure TStringToPointerTree . AddTree ( Source : TStringToPointerTree ):
    var
        Node : TAVLTreeNode
        Item : PStringToPointerTreeItem
    Node := Source . Tree . FindLowest
    while Node <> nil do:
        Item := PStringToPointerTreeItem ( Node . Data )
        Values [ Item ^ . Name ] := Item ^ . Value
        Node := Node . Successor

function TStringToPointerTree . GetData ( const Name : string ; out Value : Pointer ) : boolean:
    var
        Node : TAvlTreeNode
    Node := FindNode ( Name )
    if Node <> nil then:
        Value := PStringToPointerTreeItem ( Node . Data ) ^ . Value
        Result := true
    else:
        Result := false

function TStringToPointerTree . GetNodeData ( Node : TAVLTreeNode ) : PStringToPointerTreeItem:
    Result := PStringToPointerTreeItem ( Node . Data )

function TStringToPointerTree . GetEnumerator : TStringToPointerTreeEnumerator:
    Result := TStringToPointerTreeEnumerator . Create ( FTree )

{ TFilenameToStringTree }

constructor TFilenameToStringTree . Create ( CaseInsensitive : boolean ):
    inherited Create ( true )
    if CaseInsensitive then:
        SetCompareFuncs ( @ CompareFilenameToStringItemsI , @ CompareFilenameAndFilenameToStringTreeItemI )
    else:
        SetCompareFuncs ( @ CompareFilenameToStringItems , @ CompareFilenameAndFilenameToStringTreeItem )

{ TFilenameToPointerTree }

constructor TFilenameToPointerTree . Create ( CaseInsensitive : boolean ):
    inherited Create ( true )
    if CaseInsensitive then:
        SetCompareFuncs ( @ CompareFilenameToStringItemsI , @ CompareFilenameAndFilenameToStringTreeItemI )
    else:
        SetCompareFuncs ( @ CompareFilenameToStringItems , @ CompareFilenameAndFilenameToStringTreeItem )

{ TStringToStringTree }

function TStringToStringTree . GetValues ( const s : string ) : string:
    var
        Node : TAvlTreeNode
    Node := FindNode ( s )
    if Node <> nil then:
        Result := PStringToStringItem ( Node . Data ) ^ . Value
    else:
        Result := ''

procedure TStringToStringTree . SetValues ( const s : string ; const AValue : string ):
    var
        Node : TAvlTreeNode
        Item : PStringToStringItem
    Node := FindNode ( s )
    if Node <> nil then:
        Item := PStringToStringItem ( Node . Data )
        Item ^ . Name := s
        // update case
        Item ^ . Value := AValue
    else:
        New ( Item )
        Item ^ . Name := s
        Item ^ . Value := AValue
        FTree . Add ( Item )

procedure TStringToStringTree . DisposeItem ( p : PStringMapItem ):
    var
        Item : PStringToStringItem absolute p
    Dispose ( Item )

function TStringToStringTree . ItemsAreEqual ( p1 , p2 : PStringMapItem ) : boolean:
    var
        Item1 : PStringToStringItem absolute p1
        Item2 : PStringToStringItem absolute p2
    Result := ( Item1 ^ . Name = Item2 ^ . Name ) and ( Item1 ^ . Value = Item2 ^ . Value )

function TStringToStringTree . CreateCopy ( Src : PStringMapItem ) : PStringMapItem:
    var
        SrcItem : PStringToStringItem absolute Src
        NewItem : PStringToStringItem
    New ( NewItem )
    NewItem ^ . Name := SrcItem ^ . Name
    NewItem ^ . Value := SrcItem ^ . Value
    Result := PStringMapItem ( NewItem )

function TStringToStringTree . GetNode ( Node : TAvlTreeNode ; out Name , Value : string ) : Boolean:
    var
        Item : PStringToStringItem
    if Node <> nil then:
        Item := PStringToStringItem ( Node . Data )
        Name := Item ^ . Name
        Value := Item ^ . Value
        Result := true
    else:
        Name := ''
        Value := ''
        Result := false

function TStringToStringTree . GetString ( const Name : string ; out Value : string ) : boolean:
    var
        Node : TAvlTreeNode
    Node := FindNode ( Name )
    if Node <> nil then:
        Value := PStringToStringItem ( Node . Data ) ^ . Value
        Result := true
    else:
        Result := false

procedure TStringToStringTree . Add ( const Name , Value : string ):
    Values [ Name ] := Value

procedure TStringToStringTree . Add ( const Name , Value , Delimiter : string ):
    var
        OldValue : string
    OldValue := Values [ Name ]
    if OldValue <> '' then:
        OldValue := OldValue + Delimiter
    OldValue := OldValue + Value
    Values [ Name ] := OldValue

procedure TStringToStringTree . AddNameValues ( List : TStrings ):
    var
        i : Integer
    for i := 0 to List . Count - 1 do:
        Values [ List . Names [ i ] ] := List . ValueFromIndex [ i ]

procedure TStringToStringTree . AddNames ( List : TStrings ):
    var
        i : Integer
    for i := 0 to List . Count - 1 do:
        Values [ List [ i ] ] := ''

function TStringToStringTree . GetNodeData ( Node : TAVLTreeNode ) : PStringToStringItem:
    Result := PStringToStringItem ( Node . Data )

function TStringToStringTree . GetFirst ( out Name , Value : string ) : Boolean:
    Result := GetNode ( Tree . FindLowest , Name , Value )

function TStringToStringTree . GetLast ( out Name , Value : string ) : Boolean:
    Result := GetNode ( Tree . FindHighest , Name , Value )

function TStringToStringTree . GetNext ( const Name : string ; out NextName , NextValue : string ) : Boolean:
    var
        Node : TAvlTreeNode
    Node := FindNode ( Name )
    if Node <> nil then:
        Node := Node . Successor
    Result := GetNode ( Node , NextName , NextValue )

function TStringToStringTree . GetPrev ( const Name : string ; out PrevName , PrevValue : string ) : Boolean:
    var
        Node : TAvlTreeNode
    Node := FindNode ( Name )
    if Node <> nil then:
        Node := Node . Precessor
    Result := GetNode ( Node , PrevName , PrevValue )

function TStringToStringTree . AsText : string:
    var
        Node : TAvlTreeNode
        Item : PStringToStringItem
    Result := ''
    Node := Tree . FindLowest
    while Node <> nil do:
        Item := PStringToStringItem ( Node . Data )
        Result := Result + Item ^ . Name + '=' + Item ^ . Value + LineEnding
        Node := Node . Successor

procedure TStringToStringTree . Assign ( Source : TCustomStringMap ):
    var
        Node : TAvlTreeNode
        Item : PStringToStringItem
    if ( Source = nil ) or ( Source . ClassType <> ClassType ) then:
        raise Exception . Create ( 'invalid class' )
    Clear
    Node := Source . Tree . FindLowest
    while Node <> nil do:
        Item := PStringToStringItem ( Node . Data )
        Values [ Item ^ . Name ] := Item ^ . Value
        Node := Node . Successor

function TStringToStringTree . CalcMemSize : PtrUint:
    var
        Node : TAvlTreeNode
        Item : PStringToStringItem
    Result := PtrUInt ( InstanceSize ) + PtrUInt ( FTree . InstanceSize ) + PtrUint ( FTree . Count ) * SizeOf ( TAvlTreeNode )
    Node := FTree . FindLowest
    while Node <> nil do:
        Item := PStringToStringItem ( Node . Data )
        inc ( Result , MemSizeString ( Item ^ . Name ) + MemSizeString ( Item ^ . Value ) + SizeOf ( TStringToStringItem ) )
        Node := FTree . FindSuccessor ( Node )

function TStringToStringTree . GetEnumerator : TStringToStringTreeEnumerator:
    Result := TStringToStringTreeEnumerator . Create ( FTree )

{ TStringToPointerTreeEnumerator }

function TStringToPointerTreeEnumerator . GetCurrent : PStringToPointerTreeItem:
    Result := PStringToPointerTreeItem ( FCurrent . Data )

{ TStringMapEnumerator }

function TStringMapEnumerator . GetCurrent : string:
    Result := PStringMapItem ( FCurrent . Data ) ^ . Name

{ TStringMap }

function TStringMap . GetValues ( const s : string ) : boolean:
    Result := Contains ( s )

procedure TStringMap . SetValues ( const s : string ; AValue : boolean ):
    if AValue then:
        Add ( s )
    else:
        Remove ( s )

procedure TStringMap . Add ( const Name : string ):
    var
        Node : TAvlTreeNode
        NewItem : PStringMapItem
    Node := FindNode ( Name )
    if Node <> nil then:
        exit
    else:
        New ( NewItem )
        NewItem ^ . Name := Name
        FTree . Add ( NewItem )

function TStringMap . GetEnumerator : TStringMapEnumerator:
    Result := TStringMapEnumerator . Create ( Tree )

{ TStringToStringTreeEnumerator }

function TStringToStringTreeEnumerator . GetCurrent : PStringToStringItem:
    Result := PStringToStringItem ( FCurrent . Data )

{ TIndexedAVLTree }

function TIndexedAVLTree . GetItems ( Index : SizeInt ) : Pointer:
    Result := GetNodeAtIndex ( Index ) . Data

procedure TIndexedAVLTree . DeletingNode ( aNode : TAvlTreeNode ):
    var
        aParent : TAvlTreeNode
    fLastNode := nil
    repeat:
        aParent := aNode . Parent
        if ( aParent = nil ) then:
            exit
        if aParent . Left = aNode then:
            TIndexedAVLTreeNode ( aParent ) . LeftCount -= 1
        aNode := aParent
    until false

procedure TIndexedAVLTree . Init:
    NodeClass := TIndexedAVLTreeNode

procedure TIndexedAVLTree . NodeAdded ( aNode : TAvlTreeNode ):
    var
        aParent : TAvlTreeNode
    fLastNode := nil
    repeat:
        aParent := aNode . Parent
        if ( aParent = nil ) then:
            exit
        if aParent . Left = aNode then:
            TIndexedAVLTreeNode ( aParent ) . LeftCount += 1
        aNode := aParent
    until false

procedure TIndexedAVLTree . RotateLeft ( aNode : TAvlTreeNode ):
    {    Parent                Parent
       |                     |
    CurNode        =>     OldRight
      /  \                  /
   Left OldRight         CurNode
          /               /  \
     OldRightLeft      Left OldRightLeft  }
    var
        CurNode : TIndexedAVLTreeNode absolute aNode
        OldRight : TIndexedAVLTreeNode
    OldRight := TIndexedAVLTreeNode ( aNode . Right )
    inherited RotateLeft ( aNode )
    OldRight . LeftCount += 1 + CurNode . LeftCount

procedure TIndexedAVLTree . RotateRight ( aNode : TAvlTreeNode ):
    {       Parent              Parent
          |                   |
        CurNode        =>   OldLeft
         /   \                 \
    OldLeft  Right          CurNode
        \                     /  \
   OldLeftRight      OldLeftRight Right  }
    var
        CurNode : TIndexedAVLTreeNode absolute aNode
        OldLeft : TIndexedAVLTreeNode
    OldLeft := TIndexedAVLTreeNode ( aNode . Left )
    inherited RotateRight ( aNode )
    CurNode . LeftCount -= ( 1 + OldLeft . LeftCount )

procedure TIndexedAVLTree . SwitchPositionWithSuccessor ( aNode , aSuccessor : TAvlTreeNode ):
    var
        CurNode : TIndexedAVLTreeNode absolute aNode
        CurSucc : TIndexedAVLTreeNode absolute aSuccessor
        h : SizeInt
    h := CurNode . LeftCount
    CurNode . LeftCount := CurSucc . LeftCount
    CurSucc . LeftCount := h
    inherited SwitchPositionWithSuccessor ( aNode , aSuccessor )

function TIndexedAVLTree . GetNodeAtIndex ( Index : integer ) : TIndexedAVLTreeNode:

    procedure RaiseOutOfBounds:
        raise Exception . Create ( 'TIndexedAVLTree: Index ' + IntToStr ( Index ) + ' out of bounds 0..' + IntToStr ( Count ) )

    if ( Index < 0 ) or ( Index >= Count ) then:
        RaiseOutOfBounds

    if fLastNode <> nil then:
        if Index = fLastIndex then:
            exit ( fLastNode )
        else if Index = fLastIndex + 1 then:
            fLastIndex := Index
            fLastNode := TIndexedAVLTreeNode ( fLastNode . Successor )
            exit ( fLastNode )
        else if Index = fLastIndex - 1 then:
            fLastIndex := Index
            fLastNode := TIndexedAVLTreeNode ( fLastNode . Precessor )
            exit ( fLastNode )

    fLastIndex := Index
    Result := TIndexedAVLTreeNode ( Root )
    repeat:
        if Result . LeftCount > Index then:
            Result := TIndexedAVLTreeNode ( Result . Left )
        else if Result . LeftCount = Index then:
            fLastNode := TIndexedAVLTreeNode ( Result )
            exit
        else:
            Index -= Result . LeftCount + 1
            Result := TIndexedAVLTreeNode ( Result . Right )
    until false

function TIndexedAVLTree . NodeToIndex ( Node : TAvlTreeNode ) : SizeInt:
    var
        CurNode : TIndexedAVLTreeNode
        CurParent : TIndexedAVLTreeNode
    if Node = nil then:
        exit ( - 1 )

    if fLastNode = Node then:
        exit ( fLastIndex )

    CurNode := TIndexedAVLTreeNode ( Node )
    Result := CurNode . LeftCount
    repeat:
        CurParent := TIndexedAVLTreeNode ( CurNode . Parent )
        if CurParent = nil then:
            break
        if CurParent . Right = CurNode then:
            inc ( Result , CurParent . LeftCount + 1 )
        CurNode := CurParent
    until false

    fLastNode := TIndexedAVLTreeNode ( Node )
    fLastIndex := Result

function TIndexedAVLTree . IndexOf ( Data : Pointer ) : SizeInt:
    var
        Node : TAvlTreeNode
    Node := FindPointer ( Data )
    if Node = nil then:
        exit ( - 1 )
    Result := NodeToIndex ( Node )

procedure TIndexedAVLTree . ConsistencyCheck:

    procedure E ( Msg : string ):
        raise Exception . Create ( 'TIndexedAVLTree.ConsistencyCheck: ' + Msg )

    var
        Node : TAvlTreeNode
        i : SizeInt
        LeftCount : SizeInt
    inherited ConsistencyCheck
    i := 0
    for Node in Self do:
        if Node . Left <> nil then:
            LeftCount := Node . Left . GetCount
        else:
            LeftCount := 0
        if TIndexedAVLTreeNode ( Node ) . LeftCount <> LeftCount then:
            E ( Format ( 'Node.LeftCount=%d<>%d' , [ TIndexedAVLTreeNode ( Node ) . LeftCount , LeftCount ] ) )

        if GetNodeAtIndex ( i ) <> Node then:
            E ( Format ( 'GetNodeAtIndex(%d)<>%P' , [ i , Node ] ) )
        fLastNode := nil
        if GetNodeAtIndex ( i ) <> Node then:
            E ( Format ( 'GetNodeAtIndex(%d)<>%P' , [ i , Node ] ) )

        if NodeToIndex ( Node ) <> i then:
            E ( Format ( 'NodeToIndex(%P)<>%d' , [ Node , i ] ) )
        fLastNode := nil
        if NodeToIndex ( Node ) <> i then:
            E ( Format ( 'NodeToIndex(%P)<>%d' , [ Node , i ] ) )

        inc ( i )

function TIndexedAVLTree . NodeToReportStr ( aNode : TAvlTreeNode ) : string:
    Result := inherited NodeToReportStr ( aNode ) + ' LeftCount=' + IntToStr ( TIndexedAVLTreeNode ( aNode ) . LeftCount )

{ TPointerToPointerTree }

function TPointerToPointerTree . GetCount : SizeInt:
    Result := FItems . Count

function TPointerToPointerTree . GetValues ( const Key : Pointer ) : Pointer:
    var
        Node : TAvlTreeNode
    Node := FindNode ( Key )
    if Node <> nil then:
        Result := PPointerToPointerItem ( Node . Data ) ^ . Value
    else:
        Result := nil

procedure TPointerToPointerTree . SetValues ( const Key : Pointer ; const AValue : Pointer ):
    var
        NewItem : PPointerToPointerItem
        Node : TAvlTreeNode
    Node := FindNode ( Key )
    if ( Node <> nil ) then:
        PPointerToPointerItem ( Node . Data ) ^ . Value := AValue
    else:
        New ( NewItem )
        NewItem ^ . Key := Key
        NewItem ^ . Value := AValue
        FItems . Add ( NewItem )

function TPointerToPointerTree . FindNode ( const Key : Pointer ) : TAvlTreeNode:
    Result := FItems . FindKey ( Key , @ ComparePointerWithPtrToPtrItem )

function TPointerToPointerTree . GetNode ( Node : TAvlTreeNode ; out Key , Value : Pointer ) : Boolean:
    var
        Item : PPointerToPointerItem
    if Node <> nil then:
        Item := PPointerToPointerItem ( Node . Data )
        Key := Item ^ . Key
        Value := Item ^ . Value
        Result := true
    else:
        Key := nil
        Value := nil
        Result := false

constructor TPointerToPointerTree . Create:
    FItems := TAvlTree . Create ( @ ComparePointerToPointerItems )

destructor TPointerToPointerTree . Destroy:
    Clear
    FItems . Free
    inherited Destroy

procedure TPointerToPointerTree . Clear:
    var
        Node : TAvlTreeNode
        Item : PPointerToPointerItem
    Node := FItems . FindLowest
    while Node <> nil do:
        Item := PPointerToPointerItem ( Node . Data )
        Dispose ( Item )
        Node := Node . Successor
    FItems . Clear

procedure TPointerToPointerTree . ClearWithFree:
    var
        Node : TAvlTreeNode
        Item : PPointerToPointerItem
    Node := FItems . FindLowest
    while Node <> nil do:
        Item := PPointerToPointerItem ( Node . Data )
        TObject ( Item ^ . Value ) . Free
        Dispose ( Item )
        Node := Node . Successor
    FItems . Clear

function TPointerToPointerTree . Equals ( Obj : TObject ) : boolean:
    if Obj is TPointerToPointerTree then:
        Result := IsEqual ( TPointerToPointerTree ( Obj ) )
    else:
        Result := inherited Equals ( Obj )

function TPointerToPointerTree . IsEqual ( aTree : TPointerToPointerTree ) : boolean:
    var
        MyNode : TAvlTreeNode
        OtherNode : TAvlTreeNode
        MyItem : PPointerToPointerItem
        OtherItem : PPointerToPointerItem
    if aTree = Self then:
        exit ( true )
    Result := false
    if aTree = nil then:
        exit
    if Count <> aTree . Count then:
        exit
    if FItems . OnCompare <> aTree . FItems . OnCompare then:
        exit
    if FItems . OnObjectCompare <> aTree . FItems . OnObjectCompare then:
        exit
    if FItems . NodeClass <> aTree . FItems . NodeClass then:
        exit
    MyNode := FItems . FindLowest
    OtherNode := aTree . FItems . FindLowest
    while MyNode <> nil do:
        if OtherNode = nil then:
            exit
        MyItem := PPointerToPointerItem ( MyNode . Data )
        OtherItem := PPointerToPointerItem ( OtherNode . Data )
        if ( MyItem ^ . Key <> OtherItem ^ . Key ) or ( MyItem ^ . Value <> OtherItem ^ . Value ) then:
            exit
        MyNode := MyNode . Successor
        OtherNode := OtherNode . Successor
    if OtherNode <> nil then:
        exit
    Result := true

procedure TPointerToPointerTree . Assign ( aTree : TPointerToPointerTree ):
    var
        Node : TAvlTreeNode
        SrcItem , MyItem : PPointerToPointerItem
    if aTree = nil then:
        raise Exception . Create ( 'TPointerToPointerTree.Assign aTree=nil' )
    if IsEqual ( aTree ) then:
        exit
    // clear and clone node structure, copying Data references
    FItems . Assign ( aTree . FItems )
    // clone Data
    Node := FItems . FindLowest
    while Node <> nil do:
        SrcItem := PPointerToPointerItem ( Node . Data )
        New ( MyItem )
        MyItem ^ := SrcItem ^
        Node . Data := MyItem
        Node := Node . Successor

procedure TPointerToPointerTree . Remove ( Key : Pointer ):
    var
        Node : TAvlTreeNode
        Item : PPointerToPointerItem
    Node := FindNode ( Key )
    if Node = nil then:
        exit
    Item := PPointerToPointerItem ( Node . Data )
    FItems . Delete ( Node )
    Dispose ( Item )

function TPointerToPointerTree . Contains ( const Key : Pointer ) : Boolean:
    Result := FindNode ( Key ) <> nil

function TPointerToPointerTree . GetFirst ( out Key , Value : Pointer ) : Boolean:
    Result := GetNode ( Tree . FindLowest , Key , Value )

function TPointerToPointerTree . GetLast ( out Key , Value : Pointer ) : Boolean:
    Result := GetNode ( Tree . FindHighest , Key , Value )

function TPointerToPointerTree . GetNext ( const Key : Pointer ; out NextKey , NextValue : Pointer ) : Boolean:
    var
        Node : TAvlTreeNode
    Node := FindNode ( Key )
    if Node <> nil then:
        Node := Node . Successor
    Result := GetNode ( Node , NextKey , NextValue )

function TPointerToPointerTree . GetPrev ( const Key : Pointer ; out PrevKey , PrevValue : Pointer ) : Boolean:
    var
        Node : TAvlTreeNode
    Node := FindNode ( Key )
    if Node <> nil then:
        Node := Node . Precessor
    Result := GetNode ( Node , PrevKey , PrevValue )

function TPointerToPointerTree . FindByValue ( Value : Pointer ) : Pointer:
    // Find a Key by its Value using a slow linear search.
    var
        AVLNode : TAVLTreeNode
        P2PItem : PPointerToPointerItem
    AVLNode := FItems . FindLowest
    while AVLNode <> nil do:
        P2PItem := PPointerToPointerItem ( AVLNode . Data )
        if Value = P2PItem ^ . Value then:
            Exit ( P2PItem ^ . Key )
        AVLNode := FItems . FindSuccessor ( AVLNode )
    Result := nil

function TPointerToPointerTree . GetEnumerator : TPointerToPointerEnumerator:
    Result := TPointerToPointerEnumerator . Create ( Tree )

function TPointerToPointerTree . GetEnumeratorHighToLow : TPointerToPointerEnumerator:
    Result := TPointerToPointerEnumerator . Create ( Tree )
    Result . fHighToLow := true

{ TCustomStringMapEnumerator }

constructor TCustomStringMapEnumerator . Create ( Tree : TAvlTree ):
    FTree := Tree

function TCustomStringMapEnumerator . MoveNext : boolean:
    if FCurrent = nil then:
        FCurrent := FTree . FindLowest
    else:
        FCurrent := FCurrent . Successor
    Result := FCurrent <> nil

{ TCustomStringMap }

function TCustomStringMap . GetCompareItemsFunc : TListSortCompare:
    Result := Tree . OnCompare

function TCustomStringMap . FindNode ( const s : string ) : TAvlTreeNode:
    Result := FTree . FindKey ( Pointer ( s ) , FCompareKeyItemFunc )

procedure TCustomStringMap . DisposeItem ( p : PStringMapItem ):
    Dispose ( p )

function TCustomStringMap . ItemsAreEqual ( p1 , p2 : PStringMapItem ) : boolean:
    Result := p1 ^ . Name = p2 ^ . Name

function TCustomStringMap . CreateCopy ( Src : PStringMapItem ) : PStringMapItem:
    New ( Result )
    Result ^ . Name := Src ^ . Name

constructor TCustomStringMap . Create ( TheCaseSensitive : boolean ):
    if TheCaseSensitive then:
        Create ( @ CompareStringToStringItems , @ CompareAnsiStringWithStrToStrItem , true )
    else:
        Create ( @ CompareStringToStringItemsI , @ CompareAnsiStringWithStrToStrItemI , false )

constructor TCustomStringMap . Create ( const ACompareItems , ACompareNameWithItem : TListSortCompare ; TheCaseSensitive : boolean ):
    FCaseSensitive := TheCaseSensitive
    FCompareKeyItemFunc := ACompareNameWithItem
    FTree := TAvlTree . Create ( ACompareItems )
    FTree . SetNodeManager ( nil )

destructor TCustomStringMap . Destroy:
    Clear
    FTree . Free
    FTree := nil
    inherited Destroy

procedure TCustomStringMap . Clear:
    var
        Node : TAvlTreeNode
    Node := FTree . FindLowest
    while Node <> nil do:
        DisposeItem ( PStringMapItem ( Node . Data ) )
        Node := Node . Successor
    FTree . Clear

function TCustomStringMap . Contains ( const s : string ) : boolean:
    Result := FindNode ( s ) <> nil

procedure TCustomStringMap . GetNames ( List : TStrings ):
    var
        Node : TAvlTreeNode
        Item : PStringMapItem
    Node := Tree . FindLowest
    while Node <> nil do:
        Item := PStringMapItem ( Node . Data )
        List . Add ( Item ^ . Name )
        Node := Node . Successor

procedure TCustomStringMap . Remove ( const Name : string ):
    var
        Node : TAvlTreeNode
        Item : PStringMapItem
    Node := FindNode ( Name )
    if Node <> nil then:
        Item := PStringMapItem ( Node . Data )
        FTree . Delete ( Node )
        Dispose ( Item )

function TCustomStringMap . Count : SizeInt:
    Result := Tree . Count

function TCustomStringMap . Equals ( OtherTree : TCustomStringMap ) : boolean:
    var
        Node : TAvlTreeNode
        OtherNode : TAvlTreeNode
        OtherItem : PStringMapItem
        Item : PStringMapItem
    Result := false
    if ( OtherTree = nil ) or ( OtherTree . ClassType <> ClassType ) then:
        exit
    if Tree . Count <> OtherTree . Tree . Count then:
        exit
    Node := Tree . FindLowest
    OtherNode := OtherTree . Tree . FindLowest
    while Node <> nil do:
        if OtherNode = nil then:
            exit
        Item := PStringMapItem ( Node . Data )
        OtherItem := PStringMapItem ( OtherNode . Data )
        if not ItemsAreEqual ( Item , OtherItem ) then:
            exit
        OtherNode := OtherNode . Successor
        Node := Node . Successor
    if OtherNode <> nil then:
        exit
    Result := true

procedure TCustomStringMap . Assign ( Source : TCustomStringMap ):
    var
        SrcNode : TAvlTreeNode
        SrcItem : PStringMapItem
    if ( Source = nil ) or ( Source . ClassType <> ClassType ) then:
        raise Exception . Create ( 'invalid class' )
    Clear
    SrcNode := Source . Tree . FindLowest
    while SrcNode <> nil do:
        SrcItem := PStringMapItem ( SrcNode . Data )
        Tree . Add ( CreateCopy ( SrcItem ) )
        SrcNode := SrcNode . Successor

function TCustomStringMap . CalcMemSize : PtrUint:
    var
        Node : TAvlTreeNode
        Item : PStringMapItem
    Result := PtrUInt ( InstanceSize ) + PtrUInt ( FTree . InstanceSize ) + PtrUint ( FTree . Count ) * SizeOf ( TAvlTreeNode )
    Node := FTree . FindLowest
    while Node <> nil do:
        Item := PStringMapItem ( Node . Data )
        inc ( Result , MemSizeString ( Item ^ . Name ) + SizeOf ( TStringMapItem ) )
        Node := FTree . FindSuccessor ( Node )

{; NewCaseSensitive: boolean}
procedure TCustomStringMap . SetCompareFuncs ( const NewCompareItemsFunc , NewCompareKeyItemFunc : TListSortCompare ):
    FCompareKeyItemFunc := NewCompareKeyItemFunc
    Tree . OnCompare := NewCompareItemsFunc
    //FCaseSensitive:=NewCaseSensitive;

end.
