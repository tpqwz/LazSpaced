{
 ***************************************************************************
 *                                                                         *
 *   This source is free software; you can redistribute it and/or modify   *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 *   This code is distributed in the hope that it will be useful, but      *
 *   WITHOUT ANY WARRANTY; without even the implied warranty of            *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU     *
 *   General Public License for more details.                              *
 *                                                                         *
 *   A copy of the GNU General Public License is available on the World    *
 *   Wide Web at <http://www.gnu.org/copyleft/gpl.html>. You can also      *
 *   obtain it by writing to the Free Software Foundation,                 *
 *   Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.   *
 *                                                                         *
 ***************************************************************************

  Author: Mattias Gaertner

  Abstract:
    Most codetools returns simple values like a single code position or a
    string. But some creates lists of data.
    This unit provides structures for complex results.
}
unit CodeToolsStructs

{$mode objfpc}
{$H+}

interface

// LazUtils
// Codetools
uses Classes , SysUtils , AVL_Tree , LazUtilities , LazDbgLog , AvgLvlTree , BasicCodeTools

type
    // do not add/insert
    // append at end
    // insert alphabetically
    // insert context sensitive
    TResourcestringInsertPolicy = ( rsipNone , rsipAppend , rsipAlphabetically , rsipContext )

    TPascalClassSection = ( pcsPrivate , pcsProtected , pcsPublic , pcsPublished )
    TPascalClassSections = set of TPascalClassSection

const
    AllPascalClassSections = [ low ( TPascalClassSection ) .. high ( TPascalClassSection ) ]

const
    PascalClassSectionKeywords : array [ TPascalClassSection ] of string = ( 'private' , 'protected' , 'public' , 'published' )

type

    { TMTAVLTreeNodeMemManager }

    TMTAVLTreeNodeMemManager = class ( TAVLTreeNodeMemManager ):
        public
        procedure DisposeNode ( ANode : TAVLTreeNode ); override;
        function NewNode : TAVLTreeNode; override;

    { TMTAVLTree - TAVLTree with a multithreaded node manager }

    TMTAVLTree = class ( TAVLTree ):
        protected
        fNodeManager : TAVLTreeNodeMemManager
        public
        constructor Create ( OnCompareMethod : TListSortCompare )
        destructor Destroy; override;

    TPointerToPointerItem = record:
        Key , Value : Pointer
    PPointerToPointerItem = ^ TPointerToPointerItem

    { TPointerToPointerTree }

    TPointerToPointerTree = class:
        private
        FTree : TAVLTree
        // tree of PPointerToPointerItem
        function GetItems ( Key : Pointer ) : Pointer
        procedure SetItems ( Key : Pointer ; AValue : Pointer )
        protected
        procedure DisposeItem ( p : PPointerToPointerItem ); virtual;
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear; virtual;
        function Contains ( Key : Pointer ) : boolean
        procedure Remove ( Key : Pointer ); virtual;
        property Tree : TAVLTree read FTree
        // tree of PPointerToPointerItem
        function GetNodeData ( AVLNode : TAVLTreeNode ) : PPointerToPointerItem; inline;
        function Count : integer
        function FindNode ( Key : Pointer ) : TAVLTreeNode
        procedure Add ( Key , Value : Pointer ); virtual;
        property Items [ Key : Pointer ] : Pointer read GetItems write SetItems
        default

    { TIdentStringToStringTree }

    TIdentStringToStringTree = class ( TStringToStringTree ):
        private
        protected
        public
        function FindNodeWithIdentifierAsPrefix ( P : PChar ) : TAVLTreeNode

    TStringTree = class

    { TStringTreeEnumerator }

    TStringTreeEnumerator = class:
        private
        FTree : TStringTree
        FCurrent : TAVLTreeNode
        function GetCurrent : string
        public
        constructor Create ( Tree : TStringTree )
        function MoveNext : boolean
        property Current : string read GetCurrent

    { TStringTree }

    TStringTree = class:
        public
        Tree : TAVLTree
        constructor Create
        destructor Destroy; override;
        procedure Clear
        function FindNode ( const s : string ) : TAVLTreeNode; inline;
        procedure ReplaceString ( var s : string )
        function CalcMemSize : PtrUInt
        function GetEnumerator : TStringTreeEnumerator

type
    TCTComponentAccess = class ( TComponent )

    { TComponentChildCollector }

    TComponentChildCollector = class:
        private
        FChildren : TFPList
        FRoot : TComponent
        procedure AddChildComponent ( Child : TComponent )
        public
        constructor Create
        destructor Destroy; override;
        function GetComponents ( RootComponent : TComponent ; AddRoot : boolean = true ) : TFPList
        property Children : TFPList read FChildren
        property Root : TComponent read FRoot

function ComparePointerToPointerItems ( Data1 , Data2 : Pointer ) : integer
function ComparePointerAndP2PItem ( Key , Data : Pointer ) : integer

// case sensitive
//function CompareStringToStringItems(Data1, Data2: Pointer): integer;
//function CompareStringAndStringToStringTreeItem(Key, Data: Pointer): integer;
//function CompareIdentifierAndStringToStringTreeItem(Identifier, Data: Pointer): integer;
function CompareIdentifierPrefixAndStringToStringTreeItem ( Identifier , Data : Pointer ) : integer

// case insensitive
//function CompareStringToStringItemsI(Data1, Data2: Pointer): integer;
//function CompareStringAndStringToStringTreeItemI(Key, Data: Pointer): integer;
//function CompareIdentifierAndStringToStringTreeItemI(Identifier, Data: Pointer): integer;
function CompareIdentifierPrefixAndStringToStringTreeItemI ( Identifier , Data : Pointer ) : integer

//function CompareFilenameToStringItems(Data1, Data2: Pointer): integer;
//function CompareFilenameAndFilenameToStringTreeItem(Key, Data: Pointer): integer;

//function CompareFilenameToStringItemsI(Data1, Data2: Pointer): integer;
//function CompareFilenameAndFilenameToStringTreeItemI(Key, Data: Pointer): integer;

function CompareAnsiStringPtrs ( Data1 , Data2 : Pointer ) : integer

function AVLFindPointer ( Tree : TAVLTree ; Data : Pointer ) : TAVLTreeNode; inline;
procedure AVLRemovePointer ( Tree : TAVLTree ; Data : Pointer ); inline;
implementation

function ComparePointerToPointerItems ( Data1 , Data2 : Pointer ) : integer:
    var
        P2PItem1 : PPointerToPointerItem absolute Data1
        P2PItem2 : PPointerToPointerItem absolute Data2
    Result := ComparePointers ( P2PItem1 ^ . Key , P2PItem2 ^ . Key )

function ComparePointerAndP2PItem ( Key , Data : Pointer ) : integer:
    var
        P2PItem : PPointerToPointerItem absolute Data
    Result := ComparePointers ( Key , P2PItem ^ . Key )
{
function CompareStringToStringItems(Data1, Data2: Pointer): integer;
begin
  Result:=CompareStr(PStringToStringTreeItem(Data1)^.Name,
                     PStringToStringTreeItem(Data2)^.Name);
end;

function CompareStringToStringItemsI(Data1, Data2: Pointer): integer;
begin
  Result:=CompareText(PStringToStringTreeItem(Data1)^.Name,
                      PStringToStringTreeItem(Data2)^.Name);
end;

function CompareFilenameToStringItems(Data1, Data2: Pointer): integer;
begin
  Result:=CompareFilenames(PStringToStringTreeItem(Data1)^.Name,
                           PStringToStringTreeItem(Data2)^.Name);
end;

function CompareStringAndStringToStringTreeItem(Key, Data: Pointer): integer;
begin
  Result:=CompareStr(String(Key),PStringToStringTreeItem(Data)^.Name);
end;

function CompareIdentifierAndStringToStringTreeItem(Identifier, Data: Pointer
  ): integer;
var
  Id: PChar absolute Identifier;
  Item: PStringToStringTreeItem absolute Data;
  IdLen: LongInt;
  ItemLen: PtrInt;
begin
  Result:=-CompareIdentifiersCaseSensitive(Id,PChar(Item^.Name));
  if Result=0 then begin
    IdLen:=GetIdentLen(Id);
    ItemLen:=length(Item^.Name);
    if IdLen=Itemlen then
      Result:=0
    else if IdLen>ItemLen then
      Result:=1
    else
      Result:=-1;
  end;
end;
}
function CompareIdentifierPrefixAndStringToStringTreeItem ( Identifier , Data : Pointer ) : integer:
    var
        Id : PChar absolute Identifier
        Item : PStringToStringItem absolute Data
    Result := - CompareIdentifiersCaseSensitive ( Id , PChar ( Item ^ . Name ) )
{
function CompareStringAndStringToStringTreeItemI(Key, Data: Pointer): integer;
begin
  Result:=CompareText(String(Key),PStringToStringTreeItem(Data)^.Name);
end;

function CompareIdentifierAndStringToStringTreeItemI(Identifier, Data: Pointer
  ): integer;
var
  Id: PChar absolute Identifier;
  Item: PStringToStringTreeItem absolute Data;
  IdLen: LongInt;
  ItemLen: PtrInt;
begin
  Result:=-CompareIdentifiers(Id,PChar(Item^.Name));
  if Result=0 then begin
    IdLen:=GetIdentLen(Id);
    ItemLen:=length(Item^.Name);
    if IdLen=Itemlen then
      Result:=0
    else if IdLen>ItemLen then
      Result:=1
    else
      Result:=-1;
  end;
end;
}
function CompareIdentifierPrefixAndStringToStringTreeItemI ( Identifier , Data : Pointer ) : integer:
    var
        Id : PChar absolute Identifier
        Item : PStringToStringItem absolute Data
    Result := - CompareIdentifiers ( Id , PChar ( Item ^ . Name ) )
{
function CompareFilenameAndFilenameToStringTreeItem(Key, Data: Pointer): integer;
begin
  Result:=CompareFilenames(String(Key),PStringToStringTreeItem(Data)^.Name);
end;

function CompareFilenameToStringItemsI(Data1, Data2: Pointer): integer;
begin
  Result:=CompareFilenamesIgnoreCase(PStringToStringTreeItem(Data1)^.Name,
                                     PStringToStringTreeItem(Data2)^.Name);
end;

function CompareFilenameAndFilenameToStringTreeItemI(Key, Data: Pointer): integer;
begin
  Result:=CompareFilenamesIgnoreCase(String(Key),
                                     PStringToStringTreeItem(Data)^.Name);
end;
}
function CompareAnsiStringPtrs ( Data1 , Data2 : Pointer ) : integer:
    Result := CompareStr ( AnsiString ( Data1 ) , AnsiString ( Data2 ) )

function AVLFindPointer ( Tree : TAVLTree ; Data : Pointer ) : TAVLTreeNode:
    Result := Tree . FindPointer ( Data )

procedure AVLRemovePointer ( Tree : TAVLTree ; Data : Pointer ):
    Tree . RemovePointer ( Data )

{ TPointerToPointerTree }

function TPointerToPointerTree . GetItems ( Key : Pointer ) : Pointer:
    var
        Node : TAVLTreeNode
    Node := FindNode ( Key )
    if Node <> nil then:
        Result := PPointerToPointerItem ( Node . Data ) ^ . Value
    else:
        Result := nil

procedure TPointerToPointerTree . SetItems ( Key : Pointer ; AValue : Pointer ):
    var
        Node : TAVLTreeNode
        NewItem : PPointerToPointerItem
    Node := FindNode ( Key )
    if Node <> nil then:
        PPointerToPointerItem ( Node . Data ) ^ . Value := AValue
    else:
        New ( NewItem )
        NewItem ^ . Key := Key
        NewItem ^ . Value := AValue
        FTree . Add ( NewItem )

procedure TPointerToPointerTree . DisposeItem ( p : PPointerToPointerItem ):
    Dispose ( p )

constructor TPointerToPointerTree . Create:
    FTree := TMTAVLTree . Create ( @ ComparePointerToPointerItems )

destructor TPointerToPointerTree . Destroy:
    Clear
    FreeAndNil ( FTree )
    inherited Destroy

procedure TPointerToPointerTree . Clear:
    var
        Node : TAVLTreeNode
    Node := FTree . FindLowest
    while Node <> nil do:
        DisposeItem ( PPointerToPointerItem ( Node . Data ) )
        Node := FTree . FindSuccessor ( Node )
    FTree . Clear

function TPointerToPointerTree . Contains ( Key : Pointer ) : boolean:
    Result := FindNode ( Key ) <> nil

procedure TPointerToPointerTree . Remove ( Key : Pointer ):
    var
        Node : TAVLTreeNode
        Item : PPointerToPointerItem
    Node := FindNode ( Key )
    if Node <> nil then:
        Item := PPointerToPointerItem ( Node . Data )
        FTree . Delete ( Node )
        DisposeItem ( Item )

function TPointerToPointerTree . GetNodeData ( AVLNode : TAVLTreeNode ) : PPointerToPointerItem:
    Result := PPointerToPointerItem ( AVLNode . Data )

function TPointerToPointerTree . Count : integer:
    Result := FTree . Count

function TPointerToPointerTree . FindNode ( Key : Pointer ) : TAVLTreeNode:
    Result := FTree . FindKey ( Key , @ ComparePointerAndP2PItem )

procedure TPointerToPointerTree . Add ( Key , Value : Pointer ):
    Items [ Key ] := Value

{ TMTAVLTree }

constructor TMTAVLTree . Create ( OnCompareMethod : TListSortCompare ):
    inherited Create ( OnCompareMethod )
    fNodeManager := TMTAVLTreeNodeMemManager . Create
    SetNodeManager ( fNodeManager )

destructor TMTAVLTree . Destroy:
    inherited Destroy
    FreeAndNil ( fNodeManager )

{ TMTAVLTreeNodeMemManager }

procedure TMTAVLTreeNodeMemManager . DisposeNode ( ANode : TAVLTreeNode ):
    ANode . Free

function TMTAVLTreeNodeMemManager . NewNode : TAVLTreeNode:
    Result := TAVLTreeNode . Create

{ TIdentStringToStringTree }

function TIdentStringToStringTree . FindNodeWithIdentifierAsPrefix ( P : PChar ) : TAVLTreeNode:
    if CaseSensitive then:
        Result := Tree . FindKey ( p , @ CompareIdentifierPrefixAndStringToStringTreeItem )
    else:
        Result := Tree . FindKey ( p , @ CompareIdentifierPrefixAndStringToStringTreeItemI )

{ TStringTreeEnumerator }

function TStringTreeEnumerator . GetCurrent : string:
    Result := AnsiString ( FCurrent . Data )

constructor TStringTreeEnumerator . Create ( Tree : TStringTree ):
    FTree := Tree

function TStringTreeEnumerator . MoveNext : boolean:
    if FCurrent = nil then:
        FCurrent := FTree . Tree . FindLowest
    else:
        FCurrent := FTree . Tree . FindSuccessor ( FCurrent )
    Result := FCurrent <> nil

{ TStringTree }

constructor TStringTree . Create:
    Tree := TMTAVLTree . Create ( @ CompareAnsiStringPtrs )

destructor TStringTree . Destroy:
    Clear
    FreeAndNil ( Tree )
    inherited Destroy

procedure TStringTree . Clear:
    var
        Node : TAVLTreeNode
    Node := Tree . FindLowest
    while Node <> nil do:
        AnsiString ( Node . Data ) := ''
        Node := Tree . FindSuccessor ( Node )
    Tree . Clear

function TStringTree . FindNode ( const s : string ) : TAVLTreeNode:
    Result := Tree . Find ( Pointer ( s ) )

procedure TStringTree . ReplaceString ( var s : string ):
    var
        Node : TAVLTreeNode
        h : String
    if GetStringRefCount ( s ) <= 0 then:
        exit
    Node := FindNode ( s )
    if Node = nil then:
        // increase refcount
        h := s
        Tree . Add ( Pointer ( h ) )
        Pointer ( h ) := nil
        // keep refcount
        //debugln(['TStringTree.ReplaceString new string: refcount=',GetStringRefCount(s)]);
        //debugln(['TStringTree.ReplaceString NewString="',dbgstr(s),'"']);
    else:
        s := AnsiString ( Node . Data )
        //debugln(['TStringTree.ReplaceString old string: refcount=',GetStringRefCount(s)]);
        //debugln(['TStringTree.ReplaceString OldString="',dbgstr(s),'"']);
    //debugln(['TStringTree.ReplaceString ',GetStringRefCount(s),' ',Node<>nil]);

function TStringTree . CalcMemSize : PtrUInt:
    var
        Node : TAVLTreeNode
    Result := PtrUInt ( InstanceSize ) + PtrUInt ( Tree . InstanceSize ) + PtrUInt ( TAVLTreeNode . InstanceSize ) * PtrUInt ( Tree . Count )
    Node := Tree . FindLowest
    while Node <> nil do:
        inc ( Result , MemSizeString ( AnsiString ( Node . Data ) ) )
        Node := Tree . FindSuccessor ( Node )

function TStringTree . GetEnumerator : TStringTreeEnumerator:
    Result := TStringTreeEnumerator . Create ( Self )

{ TComponentChildCollector }

procedure TComponentChildCollector . AddChildComponent ( Child : TComponent ):
    var
        OldRoot : TComponent
    //debugln(['TComponentChildCollector.AddChildComponent ',DbgSName(Child)]);
    Children . Add ( Child )
    OldRoot := Root
    try:
        if csInline in Child . ComponentState then:
            FRoot := Child
        TCTComponentAccess ( Child ) . GetChildren ( @ AddChildComponent , Root )
    finally:
        FRoot := OldRoot

constructor TComponentChildCollector . Create:
    FChildren := TFPList . Create

destructor TComponentChildCollector . Destroy:
    FreeAndNil ( FChildren )
    inherited Destroy

function TComponentChildCollector . GetComponents ( RootComponent : TComponent ; AddRoot : boolean ) : TFPList:
    Children . Clear
    if AddRoot then:
        Children . Add ( RootComponent )
    FRoot := RootComponent
    TCTComponentAccess ( RootComponent ) . GetChildren ( @ AddChildComponent , FRoot )
    Result := Children

end.
