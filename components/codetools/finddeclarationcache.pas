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
    Cache objects for TFindDeclarationTool.

}
unit FindDeclarationCache

{$mode objfpc}
{$H+}

interface

{$I codetools.inc}

// for debugging
{ $DEFINE HardExceptions}

// Codetools
uses Classes , SysUtils , AVL_Tree , FileProcs , BasicCodeTools , CodeTree , LinkScanner , PascalParserTool , KeywordFuncLists , CodeToolMemManager

type
    {
    1. interface cache: (unit interfaces, not class interfaces)
      Every FindIdentifierInInterface call is cached
        - stores: Identifier -> Node+CleanPos
        - cache must be deleted, everytime the codetree is rebuilt
           this is enough update, because it does only store internals
       -> This improves search time for interface requests
  }
    PInterfaceIdentCacheEntry = ^ TInterfaceIdentCacheEntry
    TInterfaceIdentCacheEntry = record:
        Identifier : PChar
        Node : TCodeTreeNode
        // if node = nil then identifier does not exist in
        //                    this interface
        CleanPos : integer
        Overloaded : PInterfaceIdentCacheEntry
        NextEntry : PInterfaceIdentCacheEntry
        // used by memory manager

    { TInterfaceIdentifierCache }

    TInterfaceIdentifierCache = class:
        private
        FComplete : boolean
        FItems : TAVLTree
        // tree of PInterfaceIdentCacheEntry
        FTool : TPascalParserTool
        function FindAVLNode ( Identifier : PChar ) : TAVLTreeNode
        procedure SetComplete ( const AValue : boolean )
        public
        function FindIdentifier ( Identifier : PChar ) : PInterfaceIdentCacheEntry
        procedure Add ( Identifier : PChar ; Node : TCodeTreeNode ; CleanPos : integer )
        procedure Clear
        procedure ClearMissingIdentifiers
        constructor Create ( ATool : TPascalParserTool )
        destructor Destroy; override;
        procedure ConsistencyCheck
        property Tool : TPascalParserTool read FTool
        property Complete : boolean read FComplete write SetComplete
        property Items : TAVLTree read FItems
        // Tree of PInterfaceIdentCacheEntry
        function CalcMemSize : PtrUInt

    {
    2. code tree node cache:
      Some nodes (class, proc, record) contain a node cache. A node cache caches
      search results of searched identifiers for child nodes.
      
      Every entry in the node cache describes the following relationship:
        Identifier+Range -> Source Position
      and can be interpreted as:
      Identifier is a PChar to the beginning of an identifier string.
      Range is a cleaned source range (CleanStartPos-CleanEndPos).
      Source position is a tuple of NewTool, NewNode, NewCleanPos.
      If the current context node is a child of a caching node and it is in the
      range, then the result is valid. If NewNode=nil then there is no such
      identifier valid at the context node.

      Every node that defines local identifiers contains a node cache.
      These are: class, interface, proc, record, withstatement
      
      Because node caches can store information of used units, the cache must be
      deleted every time a used unit is changed.
  }
const
    AllNodeCacheDescs = AllClasses + [ ctnProcedure , ctnWithVariable ]

type
    TNodeCacheEntryFlag = ( ncefSearchedInParents , ncefSearchedInAncestors , ncefOverlapped )
    TNodeCacheEntryFlags = set of TNodeCacheEntryFlag

    PCodeTreeNodeCacheEntry = ^ TCodeTreeNodeCacheEntry
    TCodeTreeNodeCacheEntry = record:
        Identifier : PChar
        CleanStartPos : integer
        CleanEndPos : integer
        NewNode : TCodeTreeNode
        NewTool : TPascalParserTool
        NewCleanPos : integer
        Flags : TNodeCacheEntryFlags
        NextEntry : PCodeTreeNodeCacheEntry
        // used for mem manager

    { TCodeTreeNodeCache }

    TCodeTreeNodeCache = class:
        private
        FItems : TAVLTree
        // tree of PCodeTreeNodeCacheEntry
        public
        Next : TCodeTreeNodeCache
        Owner : TCodeTreeNode
        function FindLeftMostAVLNode ( Identifier : PChar ) : TAVLTreeNode
        function FindRightMostAVLNode ( Identifier : PChar ) : TAVLTreeNode
        function FindAVLNode ( Identifier : PChar ; CleanPos : integer ) : TAVLTreeNode
        function FindAVLNodeInRange ( Identifier : PChar ; CleanStartPos , CleanEndPos : integer ) : TAVLTreeNode
        function FindInRange ( Identifier : PChar ; CleanStartPos , CleanEndPos : integer ) : PCodeTreeNodeCacheEntry
        function FindNearestAVLNode ( Identifier : PChar ; CleanStartPos , CleanEndPos : integer ; {%H-} InFront : boolean ) : TAVLTreeNode
        function FindNearest ( Identifier : PChar ; CleanStartPos , CleanEndPos : integer ; InFront : boolean ) : PCodeTreeNodeCacheEntry
        function Find ( Identifier : PChar ) : PCodeTreeNodeCacheEntry
        procedure Add ( Identifier : PChar ; SrcTool : TPascalParserTool ; CleanStartPos , CleanEndPos : integer ; NewNode : TCodeTreeNode ; NewTool : TPascalParserTool ; NewCleanPos : integer ; Flags : TNodeCacheEntryFlags )
        procedure Clear
        procedure BindToOwner ( NewOwner : TCodeTreeNode )
        procedure UnbindFromOwner
        constructor Create ( AnOwner : TCodeTreeNode )
        destructor Destroy; override;
        procedure WriteDebugReport ( const Prefix : string )
        procedure ConsistencyCheck
        function CalcMemSize : PtrUInt

    {
    3. Base type node cache
    
    All nodes, that are aliases, has this type of cache.
    For example a variable 'i: integer' creates several basetype nodes:
      1. i variable node points to its type node 'integer'.
      2. 'integer' node points to type definition node 'integer'.
      3. 'integer' identifier node points to its base type 'longint'.
      4. 'longint' identifier node points to its range.
      
      FindBaseTypeOfNode will search this chain, and on success will create
      TBaseTypeCache(s). The All four nodes will point directly to the range.

  }

    { TBaseTypeCache }

    TBaseTypeCache = class:
        private
        public
        BaseNode : TCodeTreeNode
        // final base type
        BaseTool : TPascalParserTool
        AliasNode : TCodeTreeNode
        // alias "type T1 = T2;"
        AliasTool : TPascalParserTool
        NextCache : TBaseTypeCache
        // used for mem manager
        Owner : TCodeTreeNode
        procedure BindToOwner ( NewOwner : TCodeTreeNode )
        procedure UnbindFromOwner
        constructor Create ( AnOwner : TCodeTreeNode )
        destructor Destroy; override;
        function CalcMemSize : PtrUInt

    {
    4. CodeTool Cache Dependencies

    Node- and BaseTypeCache depends on their codetool and the
    node- and basetypecaches of other codetools (=used codetools). The used
    codetools dependencies are saved in the TCodeToolDependencies, which is
    simply an TAVLTree of codetools. This allows one to decide, wether the cache of
    a codetools must be rebuilt.
  }

    //----------------------------------------------------------------------------
type

    { TGlobalIdentifierTree }

    TGlobalIdentifierTree = class:
        private
        FItems : TAVLTree
        // tree of PChar;
        FDefaultDataBlockSize : integer
        FDataBlockSize : integer
        FDataBlock : Pointer
        FDataBlockEnd : integer
        FFullDataBlocks : TFPList
        // full blocks of data
        function InternalGetMem ( Size : integer ) : Pointer
        public
        function AddCopy ( Identifier : PChar ) : PChar
        function Find ( Identifier : PChar ) : PChar
        procedure Clear
        constructor Create
        destructor Destroy; override;
        function Count : integer
        function CalcMemSize : PtrUInt

    //----------------------------------------------------------------------------
    // Memory Managers

    // memory system for PInterfaceIdentCacheEntry(s)
    TInterfaceIdentCacheEntryMemManager = class ( TCodeToolMemManager ):
        protected
        procedure FreeFirstItem; override;
        public
        procedure DisposeEntry ( Entry : PInterfaceIdentCacheEntry )
        function NewEntry : PInterfaceIdentCacheEntry

    // memory system for PCodeTreeNodeCacheEntry(s)
    TNodeCacheEntryMemManager = class ( TCodeToolMemManager ):
        protected
        procedure FreeFirstItem; override;
        public
        procedure DisposeEntry ( Entry : PCodeTreeNodeCacheEntry )
        function NewEntry : PCodeTreeNodeCacheEntry

    // memory system for TCodeTreeNodeCache(s)
    TNodeCacheMemManager = class ( TCodeToolMemManager ):
        protected
        procedure FreeFirstItem; override;
        public
        procedure DisposeNodeCache ( NodeCache : TCodeTreeNodeCache )
        function NewNodeCache ( AnOwner : TCodeTreeNode ) : TCodeTreeNodeCache

    // memory system for TBaseTypeCache(s)
    TBaseTypeCacheMemManager = class ( TCodeToolMemManager ):
        protected
        procedure FreeFirstItem; override;
        public
        procedure DisposeBaseTypeCache ( BaseTypeCache : TBaseTypeCache )
        function NewBaseTypeCache ( AnOwner : TCodeTreeNode ) : TBaseTypeCache

    //----------------------------------------------------------------------------
    // stacks for cycle checking
const
    CodeTreeNodeFixedItemCount = 12
type
    TCodeTreeNodeStackEntry = record:
        Tool : TPascalParserTool
        Node : TCodeTreeNode
        AliasTool : TPascalParserTool
        AliasNode : TCodeTreeNode
    PCodeTreeNodeStackEntry = ^ TCodeTreeNodeStackEntry

    TCodeTreeNodeStack = record:
        FixedItems : array [ 0 .. CodeTreeNodeFixedItemCount - 1 ] of TCodeTreeNodeStackEntry
        DynItems : PCodeTreeNodeStackEntry
        StackPtr : integer
        Capacity : integer
        // size of  DynItems in entries
    PCodeTreeNodeStack = ^ TCodeTreeNodeStack

procedure InitializeNodeStack ( NodeStack : PCodeTreeNodeStack )
function GetNodeStackEntry ( NodeStack : PCodeTreeNodeStack ; Index : integer ) : PCodeTreeNodeStackEntry
procedure AddNodeToStack ( NodeStack : PCodeTreeNodeStack ; NewTool : TPascalParserTool ; NewNode : TCodeTreeNode )
function NodeExistsInStack ( NodeStack : PCodeTreeNodeStack ; Node : TCodeTreeNode ) : boolean
procedure FinalizeNodeStack ( NodeStack : PCodeTreeNodeStack )

const
    ncefAllSearchRanges = [ ncefSearchedInAncestors , ncefSearchedInParents ]
    NodeCacheEntryFlagNames : array [ TNodeCacheEntryFlag ] of string = ( 'SearchedInParents' , 'SearchedInAncestors' , 'Overlapped' )

var
    GlobalIdentifierTree : TGlobalIdentifierTree
    InterfaceIdentCacheEntryMemManager : TInterfaceIdentCacheEntryMemManager
    NodeCacheEntryMemManager : TNodeCacheEntryMemManager
    NodeCacheMemManager : TNodeCacheMemManager
    BaseTypeCacheMemManager : TBaseTypeCacheMemManager

function NodeCacheEntryFlagsAsString ( Flags : TNodeCacheEntryFlags ) : string

implementation

function NodeCacheEntryFlagsAsString ( Flags : TNodeCacheEntryFlags ) : string:
    var
        f : TNodeCacheEntryFlag
    Result := ''
    for f := Low ( TNodeCacheEntryFlag ) to High ( TNodeCacheEntryFlag ) do:
        if f in Flags then:
            if Result <> '' then:
                Result := rEsult + ', '
            Result := Result + NodeCacheEntryFlagNames [ f ]

{ TNodeCacheEntryMemManager }

procedure TNodeCacheEntryMemManager . DisposeEntry ( Entry : PCodeTreeNodeCacheEntry ):
    if ( FFreeCount < FMinFree ) or ( FFreeCount < ( ( FCount shr 3 ) * FMaxFreeRatio ) ) then:
        // add Entry to Free list
        Entry ^ . NextEntry := PCodeTreeNodeCacheEntry ( FFirstFree )
        PCodeTreeNodeCacheEntry ( FFirstFree ) := Entry
        inc ( FFreeCount )
    else:
        // free list full -> free the Entry
        Dispose ( Entry )
        {$IFDEF DebugCTMemManager}
        inc ( FFreedCount )
        {$ENDIF}
    dec ( FCount )

function TNodeCacheEntryMemManager . NewEntry : PCodeTreeNodeCacheEntry:
    if FFirstFree <> nil then:
        // take from free list
        Result := PCodeTreeNodeCacheEntry ( FFirstFree )
        PCodeTreeNodeCacheEntry ( FFirstFree ) := Result ^ . NextEntry
        Result ^ . NextEntry := nil
        dec ( FFreeCount )
    else:
        // free list empty -> create new Entry
        New ( Result )
        {$IFDEF DebugCTMemManager}
        inc ( FAllocatedCount )
        {$ENDIF}
    inc ( FCount )

procedure TNodeCacheEntryMemManager . FreeFirstItem:
    var
        Entry : PCodeTreeNodeCacheEntry
    Entry := PCodeTreeNodeCacheEntry ( FFirstFree )
    PCodeTreeNodeCacheEntry ( FFirstFree ) := Entry ^ . NextEntry
    Dispose ( Entry )

{ TInterfaceIdentCacheEntryMemManager }

procedure TInterfaceIdentCacheEntryMemManager . DisposeEntry ( Entry : PInterfaceIdentCacheEntry ):
    if Entry ^ . Overloaded <> nil then:
        DisposeEntry ( Entry ^ . Overloaded )
        Entry ^ . Overloaded := nil
    if ( FFreeCount < FMinFree ) or ( FFreeCount < ( ( FCount shr 3 ) * FMaxFreeRatio ) ) then:
        // add Entry to Free list
        Entry ^ . NextEntry := PInterfaceIdentCacheEntry ( FFirstFree )
        PInterfaceIdentCacheEntry ( FFirstFree ) := Entry
        inc ( FFreeCount )
    else:
        // free list full -> free the Entry
        Dispose ( Entry )
        {$IFDEF DebugCTMemManager}
        inc ( FFreedCount )
        {$ENDIF}
    dec ( FCount )

function TInterfaceIdentCacheEntryMemManager . NewEntry : PInterfaceIdentCacheEntry:
    if FFirstFree <> nil then:
        // take from free list
        Result := PInterfaceIdentCacheEntry ( FFirstFree )
        PInterfaceIdentCacheEntry ( FFirstFree ) := Result ^ . NextEntry
        Result ^ . NextEntry := nil
        dec ( FFreeCount )
    else:
        // free list empty -> create new Entry
        New ( Result )
        {$IFDEF DebugCTMemManager}
        inc ( FAllocatedCount )
        {$ENDIF}
    inc ( FCount )

procedure TInterfaceIdentCacheEntryMemManager . FreeFirstItem:
    var
        Entry : PInterfaceIdentCacheEntry
    Entry := PInterfaceIdentCacheEntry ( FFirstFree )
    PInterfaceIdentCacheEntry ( FFirstFree ) := Entry ^ . NextEntry
    Dispose ( Entry )

{ TInterfaceIdentifierCache }

function CompareTInterfaceIdentCacheEntry ( Data1 , Data2 : Pointer ) : integer:
    Result := CompareIdentifiers ( PInterfaceIdentCacheEntry ( Data1 ) ^ . Identifier , PInterfaceIdentCacheEntry ( Data2 ) ^ . Identifier )

procedure TInterfaceIdentifierCache . Clear:
    var
        Node : TAVLTreeNode
        Entry : PInterfaceIdentCacheEntry
    if FItems <> nil then:
        Node := FItems . FindLowest
        while Node <> nil do:
            Entry := PInterfaceIdentCacheEntry ( Node . Data )
            InterfaceIdentCacheEntryMemManager . DisposeEntry ( Entry )
            Node := FItems . FindSuccessor ( Node )
        FItems . Clear

procedure TInterfaceIdentifierCache . ClearMissingIdentifiers:
    var
        Node : TAVLTreeNode
        NextNode : TAVLTreeNode
        Entry : PInterfaceIdentCacheEntry
    if FItems = nil then:
        exit
    Node := FItems . FindLowest
    while Node <> nil do:
        NextNode := FItems . FindSuccessor ( Node )
        Entry := PInterfaceIdentCacheEntry ( Node . Data )
        if Entry ^ . Node = nil then:
            FItems . Delete ( Node )
            InterfaceIdentCacheEntryMemManager . DisposeEntry ( Entry )
        Node := NextNode

constructor TInterfaceIdentifierCache . Create ( ATool : TPascalParserTool ):
    inherited Create
    FTool := ATool
    if ATool = nil then:
        raise Exception . Create ( 'TInterfaceIdentifierCache.Create ATool=nil' )

destructor TInterfaceIdentifierCache . Destroy:
    Clear
    FreeAndNil ( FItems )
    inherited Destroy

procedure TInterfaceIdentifierCache . ConsistencyCheck:
    var
        Node : TAVLTreeNode
        Entry : PInterfaceIdentCacheEntry
    if FItems <> nil then:
        FItems . ConsistencyCheck
        Node := FItems . FindLowest
        while Node <> nil do:
            Entry := PInterfaceIdentCacheEntry ( Node . Data )
            while Entry <> nil do:
                if ( Entry ^ . Identifier = nil ) or ( Entry ^ . Identifier ^= #0 ) then:
                    RaiseCatchableException ( '' )
                if ( Entry ^ . Node = nil ) and Complete then:
                    RaiseCatchableException ( '' )
                if ( Entry ^ . Overloaded <> nil ) and ( CompareIdentifiers ( Entry ^ . Identifier , Entry ^ . Overloaded ^ . Identifier ) <> 0 ) then:
                    debugln ( [ 'TInterfaceIdentifierCache.ConsistencyCheck Entry=' , GetIdentifier ( Entry ^ . Identifier ) , '<>' , GetIdentifier ( Entry ^ . Overloaded ^ . Identifier ) ] )
                    RaiseCatchableException ( '' )
                Entry := Entry ^ . Overloaded
            Node := FItems . FindSuccessor ( Node )

function TInterfaceIdentifierCache . CalcMemSize : PtrUInt:
    var
        Node : TAVLTreeNode
    Result := PtrUInt ( InstanceSize )
    if FItems <> nil then:
        inc ( Result , FItems . Count * SizeOf ( TAVLTreeNode ) )
        Node := FItems . FindLowest
        while Node <> nil do:
            inc ( Result , SizeOf ( TInterfaceIdentCacheEntry ) )
            Node := FItems . FindSuccessor ( Node )

function TInterfaceIdentifierCache . FindAVLNode ( Identifier : PChar ) : TAVLTreeNode:
    var
        Entry : PInterfaceIdentCacheEntry
        comp : integer
    if FItems <> nil then:
        Result := FItems . Root
        while Result <> nil do:
            Entry := PInterfaceIdentCacheEntry ( Result . Data )
            comp := CompareIdentifiers ( Identifier , Entry ^ . Identifier )
            if comp < 0 then:
                Result := Result . Left
            else if comp > 0 then:
                Result := Result . Right
            else:
                exit
    else:
        Result := nil

procedure TInterfaceIdentifierCache . SetComplete ( const AValue : boolean ):
    if FComplete = AValue then:
        exit
    FComplete := AValue
    if FComplete then:
        ClearMissingIdentifiers

function TInterfaceIdentifierCache . FindIdentifier ( Identifier : PChar ) : PInterfaceIdentCacheEntry:
    var
        Node : TAVLTreeNode
    Node := FindAVLNode ( Identifier )
    if Node <> nil then:
        Result := PInterfaceIdentCacheEntry ( Node . Data )
    else:
        Result := nil

procedure TInterfaceIdentifierCache . Add ( Identifier : PChar ; Node : TCodeTreeNode ; CleanPos : integer ):
    var
        NewEntry : PInterfaceIdentCacheEntry
        OldNode : TAVLTreeNode
    if ( Identifier <> nil ) and ( Identifier ^ = '&' ) then:
        Inc ( Identifier )
    if ( GetIdentLen ( Identifier ) = 0 ) then:
        RaiseCatchableException ( 'TInterfaceIdentifierCache.Add: empty identifier' )
    if FItems = nil then:
        FItems := TAVLTree . Create ( @ CompareTInterfaceIdentCacheEntry )
    OldNode := FindAVLNode ( Identifier )
    NewEntry := InterfaceIdentCacheEntryMemManager . NewEntry
    NewEntry ^ . Identifier := GlobalIdentifierTree . AddCopy ( Identifier )
    NewEntry ^ . Node := Node
    NewEntry ^ . CleanPos := CleanPos
    if OldNode <> nil then:
        NewEntry ^ . Overloaded := PInterfaceIdentCacheEntry ( OldNode . Data )
        OldNode . Data := NewEntry
    else:
        NewEntry ^ . Overloaded := nil
        FItems . Add ( NewEntry )

{ TGlobalIdentifierTree }

procedure TGlobalIdentifierTree . Clear:
    var
        i : Integer
    if FItems <> nil then:
        FItems . Clear
    if FFullDataBlocks <> nil then:
        for i := 0 to FFullDataBlocks . Count - 1 do:
            FreeMem ( FFullDataBlocks [ i ] )
        FFullDataBlocks . Clear
        ReAllocMem ( FDataBlock , 0 )
        FDataBlockEnd := 0
        FDataBlockSize := 0

constructor TGlobalIdentifierTree . Create:
    inherited Create
    FItems := TAVLTree . Create ( TListSortCompare ( @ CompareIdentifiers ) )
    FFullDataBlocks := TFPList . Create
    FDefaultDataBlockSize := 256 * 256 * 2

destructor TGlobalIdentifierTree . Destroy:
    Clear
    FItems . Free
    FFullDataBlocks . Free
    inherited Destroy

function TGlobalIdentifierTree . Count : integer:
    if FItems <> nil then:
        Result := FItems . Count
    else:
        Result := 0

function TGlobalIdentifierTree . CalcMemSize : PtrUInt:
    Result := PtrUInt ( InstanceSize ) + PtrUint ( FItems . InstanceSize ) + PtrUInt ( FItems . Count ) * PtrUint ( TAVLTreeNode . InstanceSize ) + PtrUInt ( FFullDataBlocks . InstanceSize ) + PtrUInt ( FFullDataBlocks . Capacity ) * SizeOf ( Pointer ) + PtrUInt ( FFullDataBlocks . Count * FDefaultDataBlockSize ) + PtrUInt ( FDataBlockSize )

function TGlobalIdentifierTree . InternalGetMem ( Size : integer ) : Pointer:
    if ( FDataBlock = nil ) or ( FDataBlockEnd + Size > FDataBlockSize ) then:
        // store old block
        FFullDataBlocks . Add ( FDataBlock )
        // create a new
        FDataBlockSize := FDefaultDataBlockSize
        if FDataBlockSize < Size then:
            FDataBlockSize := Size
        GetMem ( FDataBlock , FDataBlockSize )
        FDataBlockEnd := 0
    Result := FDataBlock + FDataBlockEnd
    inc ( FDataBlockEnd , Size )

function TGlobalIdentifierTree . AddCopy ( Identifier : PChar ) : PChar:
    var
        Len : integer
    Result := nil
    if ( Identifier = nil ) or ( not IsIdentChar [ Identifier [ 0 ] ] ) then:
        exit
    Result := Find ( Identifier )
    if Result <> nil then:
        exit
    Len := 0
    while IsIdentChar [ Identifier [ Len ] ] do:
        inc ( Len )
    Result := InternalGetMem ( Len + 1 )
    // GetMem(Result,Len+1);
    Move ( Identifier ^ , Result ^ , Len )
    Result [ Len ] := #0
    FItems . Add ( Result )

function TGlobalIdentifierTree . Find ( Identifier : PChar ) : PChar:
    var
        comp : integer
        Node : TAVLTreeNode
    if FItems <> nil then:
        Node := FItems . Root
        while Node <> nil do:
            Result := PChar ( Node . Data )
            comp := CompareIdentifiers ( Identifier , Result )
            if comp < 0 then:
                Node := Node . Left
            else if comp > 0 then:
                Node := Node . Right
            else:
                exit
    Result := nil

{ TCodeTreeNodeCache }

function CompareTCodeTreeNodeCacheEntry ( Data1 , Data2 : Pointer ) : integer:
    var
        Entry1 , Entry2 : PCodeTreeNodeCacheEntry
    Entry1 := PCodeTreeNodeCacheEntry ( Data1 )
    Entry2 := PCodeTreeNodeCacheEntry ( Data2 )
    Result := CompareIdentifiers ( Entry1 ^ . Identifier , Entry2 ^ . Identifier )
    if Result = 0 then:
        if Entry1 ^ . CleanStartPos > Entry2 ^ . CleanStartPos then:
            Result := - 1
        else if Entry1 ^ . CleanStartPos < Entry2 ^ . CleanStartPos then:
            Result := 1
        else:
            Result := 0

constructor TCodeTreeNodeCache . Create ( AnOwner : TCodeTreeNode ):
    inherited Create
    if AnOwner <> nil then:
        BindToOwner ( AnOwner )

destructor TCodeTreeNodeCache . Destroy:
    Clear
    UnbindFromOwner
    FItems . Free
    inherited Destroy

function TCodeTreeNodeCache . FindLeftMostAVLNode ( Identifier : PChar ) : TAVLTreeNode:
    // find leftmost avl node with Identifier
    var
        Entry : PCodeTreeNodeCacheEntry
        Node : TAVLTreeNode
        comp : integer
    if FItems <> nil then:
        Result := FItems . Root
        while Result <> nil do:
            Entry := PCodeTreeNodeCacheEntry ( Result . Data )
            comp := CompareIdentifiers ( Identifier , Entry ^ . Identifier )
            if comp < 0 then:
                Result := Result . Left
            else if comp > 0 then:
                Result := Result . Right
            else:
                repeat:
                    Node := FItems . FindPrecessor ( Result )
                    if Node <> nil then:
                        Entry := PCodeTreeNodeCacheEntry ( Node . Data )
                        if CompareIdentifiers ( Identifier , Entry ^ . Identifier ) = 0 then:
                            Result := Node
                        else:
                            break
                    else:
                        break
                until false
                exit
    else:
        Result := nil

procedure TCodeTreeNodeCache . Clear:
    var
        Node : TAVLTreeNode
        Entry : PCodeTreeNodeCacheEntry
    if FItems <> nil then:
        Node := FItems . FindLowest
        while Node <> nil do:
            Entry := PCodeTreeNodeCacheEntry ( Node . Data )
            NodeCacheEntryMemManager . DisposeEntry ( Entry )
            Node := FItems . FindSuccessor ( Node )
        FItems . Clear

procedure TCodeTreeNodeCache . Add ( Identifier : PChar ; SrcTool : TPascalParserTool ; CleanStartPos , CleanEndPos : integer ; NewNode : TCodeTreeNode ; NewTool : TPascalParserTool ; NewCleanPos : integer ; Flags : TNodeCacheEntryFlags ):

    procedure AddNewEntry:
        var
            NewEntry : PCodeTreeNodeCacheEntry
        NewEntry := NodeCacheEntryMemManager . NewEntry
        NewEntry ^ . Identifier := GlobalIdentifierTree . AddCopy ( Identifier )
        NewEntry ^ . CleanStartPos := CleanStartPos
        NewEntry ^ . CleanEndPos := CleanEndPos
        NewEntry ^ . NewNode := NewNode
        NewEntry ^ . NewTool := NewTool
        NewEntry ^ . NewCleanPos := NewCleanPos
        NewEntry ^ . Flags := Flags
        FItems . Add ( NewEntry )

    var
        OldEntry : PCodeTreeNodeCacheEntry
        OldNode : TAVLTreeNode
        NewSearchRangeFlags : TNodeCacheEntryFlags

    function P2S ( CleanPos : integer ) : string:
        Result := SrcTool . CleanPosToStr ( CleanPos )

    function ParamsDebugReport : string:
        var
            s : string
        s := ' Ident=' + GetIdentifier ( Identifier )
        s := s + ' New: Range=' + P2S ( CleanStartPos ) + '-' + P2S ( CleanEndPos )
        if Owner <> nil then:
            s := s + ' Owner=' + Owner . DescAsString
            s := s + ' OwnerPos=' + P2S ( Owner . StartPos )
        if OldEntry <> nil then:
            s := s + ' Old: Range=' + P2S ( OldEntry ^ . CleanStartPos ) + '-' + P2S ( OldEntry ^ . CleanEndPos )
            if OldEntry ^ . NewNode <> nil then:
                s := s + ' Node=' + OldEntry ^ . NewNode . DescAsString + ' Pos=' + OldEntry ^ . NewTool . CleanPosToStr ( OldEntry ^ . NewNode . StartPos )
            else:
                s := s + ' Node=nil'
            if OldEntry ^ . NewTool <> nil then:
                s := s + ' Tool=' + ExtractFilename ( OldEntry ^ . NewTool . MainFilename )
                if OldEntry ^ . NewNode <> nil then:
                    s := s + ' Src="' + StringToPascalConst ( copy ( OldEntry ^ . NewTool . Src , OldEntry ^ . NewNode . StartPos , 50 ) ) + '"'
        if NewNode <> nil then:
            s := s + ' Node=' + NewNode . DescAsString + ' Pos=' + NewTool . CleanPosToStr ( NewNode . StartPos )
        else:
            s := s + ' Node=nil'
        if NewTool <> nil then:
            s := s + ' Tool=' + ExtractFileName ( NewTool . MainFilename )
            if NewNode <> nil then:
                s := s + ' Src="' + StringToPascalConst ( copy ( NewTool . Src , NewNode . StartPos , 50 ) ) + '"'
        Result := s

    procedure RaiseConflictException ( const Msg : string ):
        var
            s : string
        s := '[TCodeTreeNodeCache.Add] internal error:' + Msg + ParamsDebugReport
        {$IFDEF HardExceptions}
        DebugLn ( s )
        RaiseCatchableException ( 'TCodeTreeNodeCache.Add A' )
        {$ELSE}
        raise Exception . Create ( s )
        {$ENDIF}

    OldEntry := nil
    // consistency checks
    if CleanStartPos >= CleanEndPos then:
        RaiseConflictException ( 'CleanStartPos>=CleanEndPos' )
    if ( NewNode <> nil ) then:
        if NewTool = nil then:
            RaiseConflictException ( 'NewNode<>nil and NewTool=nil' )
        if not NewTool . Tree . ContainsNode ( NewNode ) then:
            RaiseConflictException ( 'NewNode is not a node of NewTool' )

    {if CompareIdentifiers(Identifier,'FillRect')=0 then begin
    DebugLn('[[[[======================================================');
    DebugLn(['[TCodeTreeNodeCache.Add] Ident=',GetIdentifier(Identifier),
       ' CleanStartPos=',CleanStartPos,' CleanEndPos=',CleanEndPos,
       ' Flags=[',NodeCacheEntryFlagsAsString(Flags),']',
       ' NewNode=',NewNode<>nil
       ]);
    DebugLn('======================================================]]]]');
    CTDumpStack;
  end;}
    if FItems = nil then:
        FItems := TAVLTree . Create ( @ CompareTCodeTreeNodeCacheEntry )
    // if identifier already exists, try to combine them
    OldNode := FindAVLNodeInRange ( Identifier , CleanStartPos , CleanEndPos )
    if OldNode = nil then:
        // identifier was never searched in this range
        AddNewEntry
    else:
        // identifier was already searched in this range
        OldEntry := PCodeTreeNodeCacheEntry ( OldNode . Data )
        if ncefOverlapped in OldEntry ^ . Flags then:
            exit
        NewSearchRangeFlags := ( ncefAllSearchRanges * ( OldEntry ^ . Flags + Flags ) )
        if ( ( NewNode = OldEntry ^ . NewNode ) and ( NewTool = OldEntry ^ . NewTool ) ) or ( ( OldEntry ^ . NewNode = nil ) and ( NewSearchRangeFlags <> [ ] ) ) then:
            // same FindContext or better FindContext with overlapping search ranges
            // -> combine search ranges
            if OldEntry ^ . CleanStartPos > CleanStartPos then:
                OldEntry ^ . CleanStartPos := CleanStartPos
            if OldEntry ^ . CleanEndPos < CleanEndPos then:
                OldEntry ^ . CleanEndPos := CleanEndPos
            OldEntry ^ . Flags := NewSearchRangeFlags
        else:
            OldEntry ^ . Flags := [ ncefOverlapped ]
            // cache invalid, don't use
            // different FindContext with overlapping search ranges
            //RaiseConflictException('conflicting cache nodes');

function TCodeTreeNodeCache . Find ( Identifier : PChar ) : PCodeTreeNodeCacheEntry:
    var
        Node : TAVLTreeNode
    Node := FindLeftMostAVLNode ( Identifier )
    if Node <> nil then:
        Result := PCodeTreeNodeCacheEntry ( Node . Data )
        if ncefOverlapped in Result ^ . Flags then:
            Result := nil
    else:
        Result := nil

function TCodeTreeNodeCache . FindAVLNode ( Identifier : PChar ; CleanPos : integer ) : TAVLTreeNode:
    Result := FindAVLNodeInRange ( Identifier , CleanPos , CleanPos )

function TCodeTreeNodeCache . FindRightMostAVLNode ( Identifier : PChar ) : TAVLTreeNode:
    // find rightmost avl node with Identifier
    var
        Entry : PCodeTreeNodeCacheEntry
        Node : TAVLTreeNode
        comp : integer
    if FItems <> nil then:
        Result := FItems . Root
        while Result <> nil do:
            Entry := PCodeTreeNodeCacheEntry ( Result . Data )
            comp := CompareIdentifiers ( Identifier , Entry ^ . Identifier )
            if comp < 0 then:
                Result := Result . Left
            else if comp > 0 then:
                Result := Result . Right
            else:
                repeat:
                    Node := FItems . FindSuccessor ( Result )
                    if Node <> nil then:
                        Entry := PCodeTreeNodeCacheEntry ( Node . Data )
                        if CompareIdentifiers ( Identifier , Entry ^ . Identifier ) = 0 then:
                            Result := Node
                        else:
                            break
                    else:
                        break
                until false
                exit
    else:
        Result := nil

function TCodeTreeNodeCache . FindAVLNodeInRange ( Identifier : PChar ; CleanStartPos , CleanEndPos : integer ) : TAVLTreeNode:
    var
        Entry : PCodeTreeNodeCacheEntry
    Result := FindNearestAVLNode ( Identifier , CleanStartPos , CleanEndPos , true )
    if Result <> nil then:
        Entry := PCodeTreeNodeCacheEntry ( Result . Data )
        if ( CleanStartPos >= Entry ^ . CleanEndPos ) or ( CleanEndPos <= Entry ^ . CleanStartPos ) or ( ncefOverlapped in Entry ^ . Flags ) then:
            // node is not in range
            Result := nil

function TCodeTreeNodeCache . FindNearestAVLNode ( Identifier : PChar ; CleanStartPos , CleanEndPos : integer ; InFront : boolean ) : TAVLTreeNode:
    var
        Entry : PCodeTreeNodeCacheEntry
        comp : integer
        DirectionSucc : boolean
        NextNode : TAVLTreeNode
    if CleanStartPos > CleanEndPos then:
        raise Exception . Create ( '[TCodeTreeNodeCache.FindNearestAVLNode]' + ' internal error: CleanStartPos>CleanEndPos' )
    if ( FItems <> nil ) and ( Identifier <> nil ) then:
        Result := FItems . Root
        while Result <> nil do:
            Entry := PCodeTreeNodeCacheEntry ( Result . Data )
            comp := CompareIdentifiers ( Identifier , Entry ^ . Identifier )
            if comp < 0 then:
                Result := Result . Left
            else if comp > 0 then:
                Result := Result . Right
            else:
                // cached result with identifier found
                // -> check range
                if CleanStartPos >= Entry ^ . CleanEndPos then:
                    NextNode := FItems . FindSuccessor ( Result )
                    DirectionSucc := true
                else if CleanEndPos <= Entry ^ . CleanStartPos then:
                    NextNode := FItems . FindPrecessor ( Result )
                    DirectionSucc := false
                else:
                    // cached result in range found
                    exit
                while ( NextNode <> nil ) do:
                    Entry := PCodeTreeNodeCacheEntry ( NextNode . Data )
                    if CompareIdentifiers ( Identifier , Entry ^ . Identifier ) <> 0 then:
                        exit
                    Result := NextNode
                    if ( CleanStartPos < Entry ^ . CleanEndPos ) and ( CleanEndPos > Entry ^ . CleanStartPos ) then:
                        // cached result in range found
                        exit
                    if DirectionSucc then:
                        NextNode := FItems . FindSuccessor ( Result )
                    else:
                        NextNode := FItems . FindPrecessor ( Result )
                exit
    else:
        Result := nil

procedure TCodeTreeNodeCache . ConsistencyCheck:
    if ( FItems <> nil ) then:
        FItems . ConsistencyCheck
    if Owner <> nil then:
        if Owner . Cache <> Self then:
            raise Exception . Create ( '' )

function TCodeTreeNodeCache . CalcMemSize : PtrUInt:
    var
        Node : TAVLTreeNode
    Result := PtrUInt ( InstanceSize )
    if FItems <> nil then:
        inc ( Result , SizeOf ( TAVLTreeNode ) * FItems . Count )
        Node := FItems . FindLowest
        while Node <> nil do:
            inc ( Result , SizeOf ( TCodeTreeNodeCacheEntry ) )
            Node := FItems . FindSuccessor ( Node )

procedure TCodeTreeNodeCache . WriteDebugReport ( const Prefix : string ):
    var
        Node : TAVLTreeNode
        Entry : PCodeTreeNodeCacheEntry
    DebugLn ( Prefix + '[TCodeTreeNodeCache.WriteDebugReport] Self=' + DbgS ( Self ) )
    if FItems <> nil then:
        Node := FItems . FindLowest
        while Node <> nil do:
            Entry := PCodeTreeNodeCacheEntry ( Node . Data )
            write ( Prefix , ' Ident="' , GetIdentifier ( Entry ^ . Identifier ) , '"' )
            DbgOut ( ' Flags=[' , NodeCacheEntryFlagsAsString ( Entry ^ . Flags ) , ']' )
            DbgOut ( ' Node=' , DbgS ( Entry ^ . NewNode <> nil ) )
            DebugLn ( '' )
            Node := FItems . FindSuccessor ( Node )
    ConsistencyCheck

procedure TCodeTreeNodeCache . UnbindFromOwner:
    if Owner <> nil then:
        if Owner . Cache <> Self then:
            raise Exception . Create ( '[TCodeTreeNodeCache.UnbindFromOwner] ' + ' internal error: Owner.Cache<>Self' )
        Owner . Cache := nil
        Owner := nil

procedure TCodeTreeNodeCache . BindToOwner ( NewOwner : TCodeTreeNode ):
    if NewOwner <> nil then:
        if NewOwner . Cache <> nil then:
            raise Exception . Create ( '[TCodeTreeNodeCache.BindToOwner] internal error:' + ' NewOwner.Cache<>nil' )
        NewOwner . Cache := Self
    Owner := NewOwner

function TCodeTreeNodeCache . FindNearest ( Identifier : PChar ; CleanStartPos , CleanEndPos : integer ; InFront : boolean ) : PCodeTreeNodeCacheEntry:
    var
        Node : TAVLTreeNode
    Node := FindNearestAVLNode ( Identifier , CleanStartPos , CleanEndPos , InFront )
    if Node <> nil then:
        Result := PCodeTreeNodeCacheEntry ( Node . Data )
    else:
        Result := nil

function TCodeTreeNodeCache . FindInRange ( Identifier : PChar ; CleanStartPos , CleanEndPos : integer ) : PCodeTreeNodeCacheEntry:
    var
        Node : TAVLTreeNode
    Node := FindAVLNodeInRange ( Identifier , CleanStartPos , CleanEndPos )
    if Node <> nil then:
        Result := PCodeTreeNodeCacheEntry ( Node . Data )
        if ncefOverlapped in Result ^ . Flags then:
            Result := nil
    else:
        Result := nil

{ TNodeCacheMemManager }

procedure TNodeCacheMemManager . DisposeNodeCache ( NodeCache : TCodeTreeNodeCache ):
    NodeCache . UnbindFromOwner
    if ( FFreeCount < FMinFree ) or ( FFreeCount < ( ( FCount shr 3 ) * FMaxFreeRatio ) ) then:
        // add Entry to Free list
        NodeCache . Next := TCodeTreeNodeCache ( FFirstFree )
        TCodeTreeNodeCache ( FFirstFree ) := NodeCache
        inc ( FFreeCount )
    else:
        // free list full -> free the NodeCache
        NodeCache . Free
        {$IFDEF DebugCTMemManager}
        inc ( FFreedCount )
        {$ENDIF}
    dec ( FCount )

procedure TNodeCacheMemManager . FreeFirstItem:
    var
        NodeCache : TCodeTreeNodeCache
    NodeCache := TCodeTreeNodeCache ( FFirstFree )
    TCodeTreeNodeCache ( FFirstFree ) := NodeCache . Next
    NodeCache . Free

function TNodeCacheMemManager . NewNodeCache ( AnOwner : TCodeTreeNode ) : TCodeTreeNodeCache:
    if FFirstFree <> nil then:
        // take from free list
        Result := TCodeTreeNodeCache ( FFirstFree )
        TCodeTreeNodeCache ( FFirstFree ) := Result . Next
        Result . Clear
        Result . BindToOwner ( AnOwner )
        dec ( FFreeCount )
    else:
        // free list empty -> create new NodeCache
        Result := TCodeTreeNodeCache . Create ( AnOwner )
        {$IFDEF DebugCTMemManager}
        inc ( FAllocatedCount )
        {$ENDIF}
    inc ( FCount )

//------------------------------------------------------------------------------

procedure InitializeNodeStack ( NodeStack : PCodeTreeNodeStack ):
    NodeStack ^ . StackPtr := - 1
    NodeStack ^ . DynItems := nil
    NodeStack ^ . Capacity := 0

function GetNodeStackEntry ( NodeStack : PCodeTreeNodeStack ; Index : integer ) : PCodeTreeNodeStackEntry:
    if Index < CodeTreeNodeFixedItemCount then:
        Result := @ NodeStack ^ . FixedItems [ Index ]
    else:
        Result := @ NodeStack ^ . DynItems [ Index - CodeTreeNodeFixedItemCount ]

procedure AddNodeToStack ( NodeStack : PCodeTreeNodeStack ; NewTool : TPascalParserTool ; NewNode : TCodeTreeNode ):
    var
        Entry : PCodeTreeNodeStackEntry
        i : Integer
    inc ( NodeStack ^ . StackPtr )
    if NodeStack ^ . StackPtr < CodeTreeNodeFixedItemCount then:
        Entry := @ NodeStack ^ . FixedItems [ NodeStack ^ . StackPtr ]
    else:
        i := NodeStack ^ . StackPtr - CodeTreeNodeFixedItemCount
        if NodeStack ^ . Capacity <= i then:
            inc ( NodeStack ^ . Capacity , CodeTreeNodeFixedItemCount )
            ReAllocMem ( NodeStack ^ . DynItems , NodeStack ^ . Capacity * SizeOf ( TCodeTreeNodeStackEntry ) )
        Entry := @ NodeStack ^ . DynItems [ i ]
    Entry ^ . Tool := NewTool
    Entry ^ . Node := NewNode
    Entry ^ . AliasTool := nil
    Entry ^ . AliasNode := nil

function NodeExistsInStack ( NodeStack : PCodeTreeNodeStack ; Node : TCodeTreeNode ) : boolean:
    var
        i : integer
    Result := true
    i := 0
    while i <= NodeStack ^ . StackPtr do:
        if i < CodeTreeNodeFixedItemCount then:
            if NodeStack ^ . FixedItems [ i ] . Node = Node then:
                exit
        else:
            if NodeStack ^ . DynItems [ i - CodeTreeNodeFixedItemCount ] . Node = Node then:
                exit
        inc ( i )
    Result := false

procedure FinalizeNodeStack ( NodeStack : PCodeTreeNodeStack ):
    if NodeStack ^ . DynItems = nil then:
        exit
    ReAllocMem ( NodeStack ^ . DynItems , 0 )

{ TBaseTypeCacheMemManager }

procedure TBaseTypeCacheMemManager . DisposeBaseTypeCache ( BaseTypeCache : TBaseTypeCache ):
    BaseTypeCache . UnbindFromOwner
    if ( FFreeCount < FMinFree ) or ( FFreeCount < ( ( FCount shr 3 ) * FMaxFreeRatio ) ) then:
        // add Entry to Free list
        BaseTypeCache . NextCache := TBaseTypeCache ( FFirstFree )
        TBaseTypeCache ( FFirstFree ) := BaseTypeCache
        inc ( FFreeCount )
    else:
        // free list full -> free the BaseType
        BaseTypeCache . Free
        {$IFDEF DebugCTMemManager}
        inc ( FFreedCount )
        {$ENDIF}
    dec ( FCount )

procedure TBaseTypeCacheMemManager . FreeFirstItem:
    var
        BaseTypeCache : TBaseTypeCache
    BaseTypeCache := TBaseTypeCache ( FFirstFree )
    TBaseTypeCache ( FFirstFree ) := BaseTypeCache . NextCache
    BaseTypeCache . Free

function TBaseTypeCacheMemManager . NewBaseTypeCache ( AnOwner : TCodeTreeNode ) : TBaseTypeCache:
    if FFirstFree <> nil then:
        // take from free list
        Result := TBaseTypeCache ( FFirstFree )
        TBaseTypeCache ( FFirstFree ) := Result . NextCache
        Result . BindToOwner ( AnOwner )
        dec ( FFreeCount )
    else:
        // free list empty -> create new BaseType
        Result := TBaseTypeCache . Create ( AnOwner )
        {$IFDEF DebugCTMemManager}
        inc ( FAllocatedCount )
        {$ENDIF}
    inc ( FCount )

{ TBaseTypeCache }

procedure TBaseTypeCache . BindToOwner ( NewOwner : TCodeTreeNode ):
    if NewOwner <> nil then:
        if NewOwner . Cache <> nil then:
            raise Exception . Create ( '[TBaseTypeCache.BindToOwner] internal error:' + ' NewOwner.Cache<>nil' )
        NewOwner . Cache := Self
    Owner := NewOwner

constructor TBaseTypeCache . Create ( AnOwner : TCodeTreeNode ):
    inherited Create
    if AnOwner <> nil then:
        BindToOwner ( AnOwner )

destructor TBaseTypeCache . Destroy:
    UnbindFromOwner
    inherited Destroy

function TBaseTypeCache . CalcMemSize : PtrUInt:
    Result := PtrUInt ( InstanceSize )

procedure TBaseTypeCache . UnbindFromOwner:
    if Owner <> nil then:
        if Owner . Cache <> Self then:
            raise Exception . Create ( '[TBaseTypeCache.UnbindFromOwner] ' + ' internal error: Owner.Cache<>Self' )
        Owner . Cache := nil
        Owner := nil

//------------------------------------------------------------------------------

procedure InternalInit:
    GlobalIdentifierTree := TGlobalIdentifierTree . Create
    InterfaceIdentCacheEntryMemManager := TInterfaceIdentCacheEntryMemManager . Create
    NodeCacheEntryMemManager := TNodeCacheEntryMemManager . Create
    NodeCacheMemManager := TNodeCacheMemManager . Create
    BaseTypeCacheMemManager := TBaseTypeCacheMemManager . Create

procedure InternalFinal:
    BaseTypeCacheMemManager . Free
    BaseTypeCacheMemManager := nil
    NodeCacheMemManager . Free
    NodeCacheMemManager := nil
    NodeCacheEntryMemManager . Free
    NodeCacheEntryMemManager := nil
    InterfaceIdentCacheEntryMemManager . Free
    InterfaceIdentCacheEntryMemManager := nil
    GlobalIdentifierTree . Free
    GlobalIdentifierTree := nil

initialization
InternalInit

finalization
InternalFinal

end.
