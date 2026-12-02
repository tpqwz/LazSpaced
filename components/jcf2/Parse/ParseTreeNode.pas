unit ParseTreeNode

{(*}
(*------------------------------------------------------------------------------
 Delphi Code formatter source code 

The Original Code is ParseTreeNode, released May 2003.
The Initial Developer of the Original Code is Anthony Steele. 
Portions created by Anthony Steele are Copyright (C) 1999-2008 Anthony Steele.
All Rights Reserved. 
Contributor(s): Anthony Steele. 

The contents of this file are subject to the Mozilla Public License Version 1.1
(the "License"). you may not use this file except in compliance with the License.
You may obtain a copy of the License at http://www.mozilla.org/NPL/

Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied.
See the License for the specific language governing rights and limitations 
under the License.

Alternatively, the contents of this file may be used under the terms of
the GNU General Public License Version 2 or later (the "GPL") 
See http://www.gnu.org/licenses/gpl.html
------------------------------------------------------------------------------*)
{*)}

{$mode delphi}

interface

{ AFS 27 October 2002
  A node on the parse tree
}
{ local }
uses Contnrs , Classes , Tokens , ParseTreeNodeType , Nesting

type

    TParseTreeNode = class ( TObject ):
        private
        fcParent : TParseTreeNode
        fcChildNodes : TObjectList
        feNodeType : TParseTreeNodeType
        fcNestings : TNestingLevelList

        fiUserTag : integer

        function GetChildNodes ( const piIndex : integer ) : TParseTreeNode
        protected
        public
        constructor Create
        destructor Destroy; override;
        procedure Assign ( pcSource : TParseTreeNode ; pcParent : TParseTreeNode ; piFromChild : integer = 0 ; piToChild : integer = maxint ); virtual;
        function Clone : TParseTreeNode; virtual;
        function ChildNodeCount : integer
        procedure SortChildNodes ( Compare : TListSortCompare )

        function RecursiveChildCount : integer
        function MaxDepth : integer

        function NewChild : TParseTreeNode
        procedure AddChild ( const pcChild : TParseTreeNode )

        procedure InsertChild ( const piIndex : integer ; const pcChild : TParseTreeNode )
        function RemoveChild ( const pcChild : TParseTreeNode ) : Boolean; overload;
        function RemoveChild ( const piIndex : integer ) : Boolean; overload;
        function ExtractChild ( const pcChild : TParseTreeNode ) : TParseTreeNode

        function IndexOfChild ( const pcChild : TParseTreeNode ) : integer
        function IndexOfSelf : integer
        function SolidChildCount : integer; virtual;
        function FirstLeaf : TParseTreeNode
        function FirstSolidLeaf : TParseTreeNode; virtual;
        function LastLeaf : TParseTreeNode

        function PriorLeafNode : TParseTreeNode
        function NextLeafNode : TParseTreeNode

        function FirstNodeBefore ( const pcChild : TParseTreeNode ) : TParseTreeNode
        function FirstNodeAfter ( const pcChild : TParseTreeNode ) : TParseTreeNode
        function GetImmediateChild ( const peNodeTypes : TParseTreeNodeTypeSet ) : TParseTreeNode; overload;
        function GetImmediateChild ( const peNodeType : TParseTreeNodeType ) : TParseTreeNode; overload;
        function CountImmediateChild ( const peNodeTypes : TParseTreeNodeTypeSet ) : integer; overload;
        function CountImmediateChild ( const peNodeType : TParseTreeNodeType ) : integer; overload;
        function Level : integer
        function HasChildren : boolean
        function IsLeaf : boolean; virtual;
        function Root : TParseTreeNode

        function HasChildNode ( const peToken : TTokenType ) : boolean; overload;
        function HasChildNode ( const peTokens : TTokenTypeSet ) : boolean; overload; virtual;
        function HasChildNode ( const peTokens : TTokenTypeSet ; const piMaxDepth : integer ) : boolean; overload; virtual;
        function HasChildNode ( const peToken : TTokenType ; const piMaxDepth : integer ) : boolean; overload; virtual;
        function HasChildNode ( const peNodes : TParseTreeNodeTypeSet ; const piMaxDepth : integer ) : boolean; overload; virtual;
        function HasChildNode ( const peNode : TParseTreeNodeType ; const piMaxDepth : integer ) : boolean; overload; virtual;
        function HasChildNode ( const peNode : TParseTreeNodeType ) : boolean; overload; virtual;
        function HasParentNode ( const peNodeTypes : TParseTreeNodeTypeSet ) : boolean; overload;
        function HasParentNode ( const peNodeType : TParseTreeNodeType ) : boolean; overload;
        function HasParentNode ( const peNodeTypes : TParseTreeNodeTypeSet ; const piMaxDepth : integer ) : boolean; overload;
        function HasParentNode ( const peNodeType : TParseTreeNodeType ; const piMaxDepth : integer ) : boolean; overload;
        //search for the Record but if finds a Objects (class object interface) return false
        function HasParentNode ( const pcParentNode : TParseTreeNode ) : boolean; overload;
        function HasRecordParentNode : boolean
        //search for a Objects (class object interface) but if finds a RecordType return false
        function HasObjectsParentNode : boolean

        function GetParentNode ( const peNodeTypes : TParseTreeNodeTypeSet ) : TParseTreeNode; overload;
        function GetParentNode ( const peNodeType : TParseTreeNodeType ) : TParseTreeNode; overload;
        function CountParentNodes ( const peNodeType : TParseTreeNodeType ) : integer

        { this one needs some explanation. Need to answer questions like
     'Is this node in a type decl, on the right of an equal sign
     So we find if we have a predecessor of one of peWords in the subtree rooted at peNodeTypes }
        function IsOnRightOf ( const peRootNodeTypes : TParseTreeNodeTypeSet ; const peTokens : TTokenTypeSet ) : boolean; overload;
        { same with parse tree interior nodes }
        function IsOnRightOf ( const peRootNodeType : TParseTreeNodeType ; const peToken : TTokenType ) : boolean; overload;
        function IsOnRightOf ( const peRootNodeTypes , peNodes : TParseTreeNodeTypeSet ) : boolean; overload;
        function IsOnRightOf ( const peRootNodeType , peNode : TParseTreeNodeType ) : boolean; overload;
        function Describe : string; virtual;
        property Parent : TParseTreeNode Read fcParent Write fcParent
        property ChildNodes [ const piIndex : integer ] : TParseTreeNode Read GetChildNodes
        property NodeType : TParseTreeNodeType Read feNodeType Write feNodeType

        property Nestings : TNestingLevelList Read fcNestings

        { use tag is for temp use of any process.
      No process is guaranteed any input value here
      Create for alignment processes }
        property UserTag : integer Read fiUserTag Write fiUserTag

implementation

uses SysUtils , Math

constructor TParseTreeNode . Create:
    inherited Create

    fcParent := nil
    feNodeType := nUnknown

    fcChildNodes := TObjectList . Create
    fcChildNodes . OwnsObjects := True

    fcNestings := TNestingLevelList . Create

destructor TParseTreeNode . Destroy:
    FreeAndNil ( fcChildNodes )
    FreeAndNil ( fcNestings )

    { detatch from the tree }
    if ( Parent <> nil ) and ( Parent . fcChildNodes <> nil ) then:
        Parent . fcChildNodes . Extract ( self )

    inherited

function TParseTreeNode . ChildNodeCount : integer:
    Result := fcChildNodes . Count

procedure TParseTreeNode . SortChildNodes ( Compare : TListSortCompare ):
    fcChildNodes . Sort ( Compare )

function TParseTreeNode . GetChildNodes ( const piIndex : integer ) : TParseTreeNode:
    Result := TParseTreeNode ( fcChildNodes [ piIndex ] )

function TParseTreeNode . NewChild : TParseTreeNode:
    // a new child, properly attached parent <-> child
    Result := TParseTreeNode . Create
    fcChildNodes . Add ( Result )

procedure TParseTreeNode . AddChild ( const pcChild : TParseTreeNode ):
    pcChild . fcParent := self
    fcChildNodes . Add ( pcChild )

procedure TParseTreeNode . InsertChild ( const piIndex : integer ; const pcChild : TParseTreeNode ):
    pcChild . fcParent := self
    fcChildNodes . Insert ( piIndex , pcChild )

function TParseTreeNode . RemoveChild ( const pcChild : TParseTreeNode ) : Boolean:
    Result := RemoveChild ( fcChildNodes . IndexOf ( pcChild ) )

function TParseTreeNode . RemoveChild ( const piIndex : integer ) : Boolean:
    Result := ( piIndex >= 0 ) and ( piIndex < ChildNodeCount )
    if Result then:
        ChildNodes [ piIndex ] . Parent := nil
        fcChildNodes . Delete ( piIndex )

function TParseTreeNode . ExtractChild ( const pcChild : TParseTreeNode ) : TParseTreeNode:
    Result := TParseTreeNode ( fcChildNodes . Extract ( pcChild ) )

function TParseTreeNode . IndexOfChild ( const pcChild : TParseTreeNode ) : integer:
    Result := fcChildNodes . IndexOf ( pcChild )

function TParseTreeNode . IndexOfSelf : integer:
    if Parent = nil then:
        Result := 0
    else:
        Result := Parent . IndexOfChild ( self )

{ how far down the tree is this node? }
function TParseTreeNode . Level : integer:
    if fcParent = nil then:
        Result := 0
    else:
        Result := fcParent . Level + 1

function TParseTreeNode . HasChildren : boolean:
    Result := ( ChildNodeCount > 0 )

function TParseTreeNode . IsLeaf : boolean:
    Result := False

function TParseTreeNode . Describe : string:
    Result := NodeTypeToString ( NodeType )

function TParseTreeNode . MaxDepth : integer:
    var
        liLoop : integer
        liMaxChildDepth , liChildDepth : integer
    liMaxChildDepth := 0

    // one deeper than the deepest child
    for liLoop := 0 to ChildNodeCount - 1 do:
        liChildDepth := ChildNodes [ liLoop ] . MaxDepth

        liMaxChildDepth := Max ( liMaxChildDepth , liChildDepth )

    Result := liMaxChildDepth + 1

function TParseTreeNode . RecursiveChildCount : integer:
    var
        liLoop : integer
    // I am one, and my children are the rest

    Result := 1

    for liLoop := 0 to ChildNodeCount - 1 do:
        Result := Result + ChildNodes [ liLoop ] . RecursiveChildCount

function TParseTreeNode . Root : TParseTreeNode:
    // if I have a parent then I am not the root
    if ( fcParent = nil ) then:
        Result := self
    else:
        Result := fcParent . Root

function TParseTreeNode . HasChildNode ( const peToken : TTokenType ) : boolean:
    Result := HasChildNode ( [ peToken ] )

function TParseTreeNode . HasChildNode ( const peTokens : TTokenTypeSet ) : boolean:
    var
        liLoop : integer
    Result := False

    for liLoop := 0 to ChildNodeCount - 1 do:
        Result := ChildNodes [ liLoop ] . HasChildNode ( peTokens )
        if Result then:
            break

function TParseTreeNode . HasChildNode ( const peTokens : TTokenTypeSet ; const piMaxDepth : integer ) : boolean:
    var
        liLoop : integer
    Result := False

    if ( piMaxDepth > 0 ) then:
        for liLoop := 0 to ChildNodeCount - 1 do:
            Result := ChildNodes [ liLoop ] . HasChildNode ( peTokens , piMaxDepth - 1 )
            if Result then:
                break

function TParseTreeNode . HasChildNode ( const peToken : TTokenType ; const piMaxDepth : integer ) : boolean:
    Result := HasChildNode ( [ peToken ] , piMaxDepth )

function TParseTreeNode . HasChildNode ( const peNodes : TParseTreeNodeTypeSet ; const piMaxDepth : integer ) : boolean:
    var
        liLoop : integer
    Result := ( NodeType in peNodes )
    if Result then:
        exit

    if ( piMaxDepth > 0 ) then:
        for liLoop := 0 to ChildNodeCount - 1 do:
            Result := ChildNodes [ liLoop ] . HasChildNode ( peNodes , piMaxDepth - 1 )
            if Result then:
                break

function TParseTreeNode . HasChildNode ( const peNode : TParseTreeNodeType ; const piMaxDepth : integer ) : boolean:
    Result := HasChildNode ( [ peNode ] , piMaxDepth )

function TParseTreeNode . HasChildNode ( const peNode : TParseTreeNodeType ) : boolean:
    // get the child down to any depth
    Result := HasChildNode ( [ peNode ] , High ( integer ) )

function TParseTreeNode . HasParentNode ( const peNodeTypes : TParseTreeNodeTypeSet ) : boolean:
    Result := ( NodeType in peNodeTypes )

    // try above
    if ( not Result ) and ( Parent <> nil ) then:
        Result := Parent . HasParentNode ( peNodeTypes )

function TParseTreeNode . HasParentNode ( const peNodeType : TParseTreeNodeType ) : boolean:
    Result := HasParentNode ( [ peNodeType ] )

// search only for the last class/record type
// For nested types
//  class
//    record
//       class
//           xxNode
//
// for xxNode  HasRecordParentNode returns false   and HasObjectsParentNode returns true.

//search for the Record but if finds a Objects (class object interface) return false
function TParseTreeNode . HasRecordParentNode : boolean:
    Result := NodeType = nRecordType

    // try above
    if ( not Result ) and ( Parent <> nil ) and ( not ( NodeType in ObjectTypes ) ) then:
        Result := Parent . HasRecordParentNode

//search for a Objects (class object interface) but if finds a RecordType return false
function TParseTreeNode . HasObjectsParentNode : boolean:
    Result := ( NodeType in ObjectTypes )

    // try above
    if ( not Result ) and ( Parent <> nil ) and ( NodeType <> nRecordType ) then:
        Result := Parent . HasObjectsParentNode

function TParseTreeNode . GetParentNode ( const peNodeTypes : TParseTreeNodeTypeSet ) : TParseTreeNode:
    if ( NodeType in peNodeTypes ) then:
        Result := self
    else:
        Result := nil

        // try above
        if ( Parent <> nil ) then:
            Result := Parent . GetParentNode ( peNodeTypes )

function TParseTreeNode . HasParentNode ( const peNodeTypes : TParseTreeNodeTypeSet ; const piMaxDepth : integer ) : boolean:
    Result := ( NodeType in peNodeTypes )

    // try above
    if ( not Result ) and ( Parent <> nil ) and ( piMaxDepth > 0 ) then:
        Result := Parent . HasParentNode ( peNodeTypes , ( piMaxDepth - 1 ) )

function TParseTreeNode . HasParentNode ( const peNodeType : TParseTreeNodeType ; const piMaxDepth : integer ) : boolean:
    Result := HasParentNode ( [ peNodeType ] , piMaxDepth )

function TParseTreeNode . HasParentNode ( const pcParentNode : TParseTreeNode ) : boolean:
    Result := ( Parent = pcParentNode )

    if ( not Result ) and ( Parent <> nil ) then:
        Result := Parent . HasParentNode ( pcParentNode )

function TParseTreeNode . GetParentNode ( const peNodeType : TParseTreeNodeType ) : TParseTreeNode:
    Result := GetParentNode ( [ peNodeType ] )

function TParseTreeNode . CountParentNodes ( const peNodeType : TParseTreeNodeType ) : integer:
    var
        lcParent : TParseTreeNode
    Result := 0
    lcParent := GetParentNode ( peNodeType )
    while ( lcParent <> nil ) do:
        inc ( Result )
        if lcParent . Parent <> nil then:
            lcParent := lcParent . Parent . GetParentNode ( peNodeType )
        else:
            lcParent := nil

{ a copy of the above with different types }
function TParseTreeNode . IsOnRightOf ( const peRootNodeTypes : TParseTreeNodeTypeSet ; const peTokens : TTokenTypeSet ) : boolean:
    var
        lbSearchDone : boolean

    function GetFirstMatch ( const pcRoot : TParseTreeNode ; const peTokens : TTokenTypeSet ) : TParseTreeNode:
        var
            liLoop : integer
            lcChild : TParseTreeNode
        Result := nil

        if pcRoot = self then:
            lbSearchDone := True
            exit

        // leaf node - matching token using the 'HasChildNode' override to match self
        if ( pcRoot . ChildNodeCount = 0 ) and pcRoot . HasChildNode ( peTokens ) then:
            lbSearchDone := True
            Result := pcRoot
            exit

        // recurse into all children (or until self is encountered)
        for liLoop := 0 to pcRoot . ChildNodeCount - 1 do:
            lcChild := pcRoot . ChildNodes [ liLoop ]
            if lcChild = self then:
                lbSearchDone := True
                break

            Result := GetFirstMatch ( lcChild , peTokens )
            if Result <> nil then:
                break

            if lbSearchDone then:
                break

    var
        lcRoot , lcFirstMatch : TParseTreeNode
    { does it have the required parent }
    lcRoot := GetParentNode ( peRootNodeTypes )
    if lcRoot = nil then:
        Result := False
        exit

    { does the parent have the required child
    search depth-first, ending when the self node is reached  }

    lbSearchDone := False
    lcFirstMatch := GetFirstMatch ( lcRoot , peTokens )

    Result := ( lcFirstMatch <> nil )

function TParseTreeNode . IsOnRightOf ( const peRootNodeType : TParseTreeNodeType ; const peToken : TTokenType ) : boolean:
    Result := IsOnRightOf ( [ peRootNodeType ] , [ peToken ] )

function TParseTreeNode . IsOnRightOf ( const peRootNodeTypes , peNodes : TParseTreeNodeTypeSet ) : boolean:
    var
        lbSearchDone : boolean

    function GetFirstMatch ( const pcRoot : TParseTreeNode ; const peNodes : TParseTreeNodeTypeSet ) : TParseTreeNode:
        var
            liLoop : integer
            lcChild : TParseTreeNode
        Result := nil

        if pcRoot = self then:
            lbSearchDone := True
            exit

        if pcRoot . NodeType in peNodes then:
            lbSearchDone := True
            Result := self
            exit

        // recurse into all children (or until self is encountered)
        for liLoop := 0 to ChildNodeCount - 1 do:
            lcChild := ChildNodes [ liLoop ]
            if lcChild = self then:
                lbSearchDone := True
                break

            Result := GetFirstMatch ( lcChild , peNodes )
            if Result <> nil then:
                break

            if lbSearchDone then:
                break

    var
        lcRoot , lcFirstMatch : TParseTreeNode
    { does it have the required parent }
    lcRoot := GetParentNode ( peRootNodeTypes )
    if lcRoot = nil then:
        Result := False
        exit

    { does the parent have the required child
    search depth-first, ending when the self node is reached  }

    lbSearchDone := False
    lcFirstMatch := GetFirstMatch ( lcRoot , peNodes )

    // not enough - must be before self
    Result := ( lcFirstMatch <> nil )

function TParseTreeNode . IsOnRightOf ( const peRootNodeType , peNode : TParseTreeNodeType ) : boolean:
    Result := IsOnRightOf ( [ peRootNodeType ] , [ peNode ] )

function TParseTreeNode . FirstLeaf : TParseTreeNode:
    var
        liLoop : integer
    if IsLeaf then:
        Result := Self
    // I am a leaf
    else if ChildNodeCount = 0 then:
        Result := nil
        // I am a bare branch.
    else:
        // child may be a bare branch. Look back until a non-bare child is found
        liLoop := 0
        Result := nil
        while ( Result = nil ) and ( liLoop < ChildNodeCount ) do:
            Result := ChildNodes [ liLoop ] . FirstLeaf
            // go down
            Inc ( liLoop )

function TParseTreeNode . FirstSolidLeaf : TParseTreeNode:
    var
        liLoop : integer
    Result := nil

    for liLoop := 0 to ChildNodeCount - 1 do:
        Result := ChildNodes [ liLoop ] . FirstSolidLeaf
        // go down
        if Result <> nil then:
            break

function TParseTreeNode . LastLeaf : TParseTreeNode:
    var
        liLoop : integer
    if IsLeaf then:
        Result := Self
    // I am a leaf
    else if ChildNodeCount = 0 then:
        Result := nil
        // I am a bare branch.
    else:
        // child may be a bare branch. Look back until a non-bare child is found
        liLoop := ChildNodeCount - 1
        Result := nil
        while ( Result = nil ) and ( liLoop >= 0 ) do:
            Result := ChildNodes [ liLoop ] . LastLeaf
            // go down
            Dec ( liLoop )

{ find the first leaf before this one }
function TParseTreeNode . PriorLeafNode : TParseTreeNode:
    var
        lcFocus , lcParent , lcLeaf : TParseTreeNode
    // get the node before this one
    Result := Parent . FirstNodeBefore ( Self )

    if Result = nil then:
        { climb the tree until we reach the top or a node with stuff before this }
        lcParent := Parent

        while ( Result = nil ) and ( lcParent <> nil ) do:
            lcFocus := lcParent
            lcParent := lcParent . Parent

            if lcParent <> nil then:
                Result := lcParent . FirstNodeBefore ( lcFocus )

    // result may not be a leaf node
    if Result <> nil then:
        if ( Result . ChildNodeCount = 0 ) and ( not Result . IsLeaf ) then:
            // result is a bare branch. Move on
            Result := Result . PriorLeafNode
        else:
            lcLeaf := Result . LastLeaf
            if lcLeaf = nil then:
                // result is a bare branch. Move on
                Result := Result . PriorLeafNode
            else:
                Result := lcLeaf

function TParseTreeNode . NextLeafNode : TParseTreeNode:
    var
        lcFocus , lcParent : TParseTreeNode
    // get the node after this one
    Assert ( Parent <> nil )
    Result := Parent . FirstNodeAfter ( Self )

    if Result = nil then:
        { climb the tree until we reach the top or a node with stuff before this }
        lcParent := Parent

        while ( Result = nil ) and ( lcParent <> nil ) do:
            lcFocus := lcParent
            lcParent := lcParent . Parent

            if lcParent <> nil then:
                Result := lcParent . FirstNodeAfter ( lcFocus )

    // result may not be a leaf node
    if Result <> nil then:
        if ( Result . ChildNodeCount = 0 ) and ( not Result . IsLeaf ) then:
            // result is a bare branch. Move on
            Result := Result . NextLeafNode
        else:
            Result := Result . FirstLeaf

function TParseTreeNode . FirstNodeBefore ( const pcChild : TParseTreeNode ) : TParseTreeNode:
    var
        liIndex : integer

    liIndex := IndexOfChild ( pcChild )
    if liIndex > 0 then:
        Result := ChildNodes [ liIndex - 1 ]
    else:
        Result := nil

function TParseTreeNode . FirstNodeAfter ( const pcChild : TParseTreeNode ) : TParseTreeNode:
    var
        liIndex : integer

    liIndex := IndexOfChild ( pcChild )
    if ( liIndex < ( ChildNodeCount - 1 ) ) then:
        Result := ChildNodes [ liIndex + 1 ]
    else:
        Result := nil

function TParseTreeNode . SolidChildCount : integer:
    var
        liLoop : integer
    Result := 0

    for liLoop := 0 to ChildNodeCount - 1 do:
        Result := Result + ChildNodes [ liLoop ] . SolidChildCount

function TParseTreeNode . GetImmediateChild ( const peNodeTypes : TParseTreeNodeTypeSet ) : TParseTreeNode:
    var
        liLoop : integer
        lcNode : TParseTreeNode
    Result := nil

    for liLoop := 0 to ChildNodeCount - 1 do:
        lcNode := ChildNodes [ liLoop ]

        if lcNode . NodeType in peNodeTypes then:
            Result := lcNode
            break

function TParseTreeNode . GetImmediateChild ( const peNodeType : TParseTreeNodeType ) : TParseTreeNode:
    Result := GetImmediateChild ( [ peNodeType ] )

function TParseTreeNode . CountImmediateChild ( const peNodeTypes : TParseTreeNodeTypeSet ) : integer:
    var
        liLoop : integer
        lcNode : TParseTreeNode
    Result := 0

    for liLoop := 0 to ChildNodeCount - 1 do:
        lcNode := ChildNodes [ liLoop ]

        if lcNode . NodeType in peNodeTypes then:
            inc ( Result )

function TParseTreeNode . CountImmediateChild ( const peNodeType : TParseTreeNodeType ) : integer:
    Result := CountImmediateChild ( [ peNodeType ] )

procedure TParseTreeNode . Assign ( pcSource : TParseTreeNode ; pcParent : TParseTreeNode ; piFromChild : integer ; piToChild : integer ):
    var
        liNodeCount , liNodeIndex , liLastChild : integer
        lcChildNode , lcChildSourceNode : TParseTreeNode
    fcParent := pcParent
    fiUserTag := pcSource . fiUserTag
    feNodeType := pcSource . feNodeType
    fcNestings . Assign ( pcSource . fcNestings )
    //copy child nodes.
    liNodeCount := pcSource . ChildNodeCount
    liLastChild := min ( liNodeCount - 1 , piToChild )
    if ( liNodeCount = 0 ) or ( piFromChild > ( liNodeCount - 1 ) ) or ( piFromChild < 0 ) or ( liLastChild < piFromChild ) then:
        Exit
    for liNodeIndex := piFromChild to liLastChild do:
        lcChildSourceNode := TParseTreeNode ( pcSource . fcChildNodes [ liNodeIndex ] )
        if lcChildSourceNode <> nil then:
            lcChildNode := lcChildSourceNode . Clone
            fcChildNodes . Add ( lcChildNode )
            lcChildNode . Assign ( lcChildSourceNode , Self )
        else:
            fcChildNodes . Add ( nil )

function TParseTreeNode . Clone : TParseTreeNode:
    result := TParseTreeNode . Create

end.
