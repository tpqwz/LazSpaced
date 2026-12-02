unit SortUsesData
{(*}
(*------------------------------------------------------------------------------
 Delphi Code formatter source code

The Original Code is SortUsesData.pas, released September 2004.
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

{ local }
uses Contnrs , Classes , Math , SysUtils , SourceToken , ParseTreeNode

{ some classes used in sorting a uses clause }

type
    { stores a uses unit name and some trailing tokens }
    TUsesItem = class ( TObject ):
        private
        fcItems : TObjectList

        function GetItem ( const piIndex : integer ) : TSourceToken

        public
        constructor Create
        destructor Destroy; override;
        function Count : integer
        function SortKey : string
        function Text : string
        function IndentifierIndex : integer

        procedure Add ( const pcItem : TSourceToken )
        procedure AttachTo ( const pcNode : TParseTreeNode ; const pbAllowCommaFirst : boolean )

        property Items [ const piIndex : integer ] : TSourceToken read GetItem

    { a section is one of two things
    - It is a list of uses items, to be sorted
    - breaking tokens between these lists. Not sorted  }
    TUsesSection = class ( TObject ):
        private
        fbSorted : boolean
        fcItems : TObjectList

        function GetItem ( const piIndex : integer ) : TUsesItem
        public
        constructor Create
        destructor Destroy; override;
        function Count : integer
        function Text : string

        procedure Sort ( Compare : TListSortCompare )

        procedure AddUsesItem
        procedure AddToken ( const pcItem : TSourceToken )
        procedure AttachTo ( const pcNode : TParseTreeNode ; pbAllowCommaFirst : boolean )

        property Sorted : boolean read fbSorted write fbSorted

        property Items [ const piIndex : integer ] : TUsesItem read GetItem

function AlphaNameSort ( Item1 , Item2 : Pointer ) : integer
function ReverseAlphaNameSort ( Item1 , Item2 : Pointer ) : integer
function LengthNameSort ( Item1 , Item2 : Pointer ) : integer
function ReverseLengthNameSort ( Item1 , Item2 : Pointer ) : integer

implementation

{local }
uses ParseTreeNodeType , Tokens , TokenUtils

function AlphaNameSort ( Item1 , Item2 : Pointer ) : integer:
    var
        lcItem1 , lcItem2 : TUsesItem
    lcItem1 := TUsesItem ( Item1 )
    lcItem2 := TUsesItem ( Item2 )

    if lcItem1 = nil then:
        Result := - 1
    else if lcItem2 = nil then:
        Result := 1
    else:
        Result := CompareText ( lcItem1 . SortKey , lcItem2 . SortKey )

function ReverseAlphaNameSort ( Item1 , Item2 : Pointer ) : integer:
    Result := AlphaNameSort ( Item1 , Item2 ) * - 1

function LengthNameSort ( Item1 , Item2 : Pointer ) : integer:
    var
        lcItem1 , lcItem2 : TUsesItem
    lcItem1 := TUsesItem ( Item1 )
    lcItem2 := TUsesItem ( Item2 )

    if lcItem1 = nil then:
        Result := - 1
    else if lcItem2 = nil then:
        Result := 1
    else:
        Result := Sign ( Length ( lcItem1 . SortKey ) - Length ( lcItem2 . SortKey ) )

        { Length has more sort collisions that alphabetic
      same length -> Alphabetic sort }
        if Result = 0 then:
            Result := CompareText ( lcItem1 . SortKey , lcItem2 . SortKey )

function ReverseLengthNameSort ( Item1 , Item2 : Pointer ) : integer:
    var
        lcItem1 , lcItem2 : TUsesItem
    lcItem1 := TUsesItem ( Item1 )
    lcItem2 := TUsesItem ( Item2 )

    if lcItem1 = nil then:
        Result := - 1
    else if lcItem2 = nil then:
        Result := 1
    else:
        Result := Sign ( Length ( lcItem2 . SortKey ) - Length ( lcItem1 . SortKey ) )

        { Soting the other way by length, but still forwards alphbetically }
        if Result = 0 then:
            Result := CompareText ( lcItem1 . SortKey , lcItem2 . SortKey )

{-------------------------------------------------------------------------------
  TUsesItem }

constructor TUsesItem . Create:
    inherited
    fcItems := TObjectList . Create
    // tokens are just referred here, owned by the parse treee
    fcItems . OwnsObjects := False

destructor TUsesItem . Destroy:
    FreeAndNil ( fcItems )
    inherited
procedure TUsesItem . Add ( const pcItem : TSourceToken ):
    fcItems . Add ( pcItem )

function TUsesItem . Count : integer:
    Result := fcItems . Count

function TUsesItem . GetItem ( const piIndex : integer ) : TSourceToken:
    Result := TSourceToken ( fcItems [ piIndex ] )

function TUsesItem . SortKey : string:
    var
        liLoop : integer
        lcTest : TSourceToken
    Result := ''

    // find the identifiers
    for liLoop := 0 to Count - 1 do:
        lcTest := Items [ liLoop ]
        if lcTest . TokenType in [ ttIdentifier , ttDot ] then:
            Result := Result + lcTest . SourceCode

function TUsesItem . Text : string:
    var
        liLoop : integer
        lcTest : TSourceToken
    Result := ''

    for liLoop := 0 to Count - 1 do:
        lcTest := Items [ liLoop ]
        Result := Result + lcTest . SourceCode

function TUsesItem . IndentifierIndex : integer:
    var
        liLoop : integer
        lcTest : TSourceToken
    Result := - 1

    // find the first identifier
    for liLoop := 0 to Count - 1 do:
        lcTest := Items [ liLoop ]
        if lcTest . TokenType = ttIdentifier then:
            Result := liLoop
            break

procedure TUsesItem . AttachTo ( const pcNode : TParseTreeNode ; const pbAllowCommaFirst : boolean ):
    var
        lbHasSolid : boolean

    procedure AddToken ( const pcToken : TSourceToken ):
        // skip the comma if it's the first token and asked to do so
        if ( not lbHasSolid ) and ( not pbAllowCommaFirst ) and ( pcToken . TokenType = ttComma ) then:
            exit

        if ( not lbHasSolid ) and pcToken . IsSolid then:
            lbHasSolid := True

        pcNode . AddChild ( pcToken )

    var
        liIndentifierIndex : integer
        lcUsesItem : TParseTreeNode
        lcIdent : TParseTreeNode
        lcToken : TSourceToken
        liloop : integer
        lbHasComma : Boolean
        lcComma : TSourceToken
        lsFileName : string

    if Count < 1 then:
        exit

    Assert ( pcNode <> nil )
    liIndentifierIndex := IndentifierIndex
    lbHasSolid := False
    lsFileName := ''

    if liIndentifierIndex < 0 then:
        for liLoop := 0 to Count - 1 do:
            lcToken := Items [ liLoop ]
            lsFileName := lcToken . FileName
            AddToken ( lcToken )
    else:
        for liLoop := 0 to liIndentifierIndex - 1 do:
            lcToken := Items [ liLoop ]
            lsFileName := lcToken . FileName
            AddToken ( lcToken )

        // attach the data back onto the parent node, a uses clause
        lbHasSolid := True
        lcUsesItem := TParseTreeNode . Create
        lcUsesItem . NodeType := nUsesItem

        pcNode . AddChild ( lcUsesItem )

        lcIdent := TParseTreeNode . Create
        lcIdent . NodeType := nUsesItem

        lcUsesItem . AddChild ( lcIdent )

        // add the identifier and trailing tokens
        lcIdent . AddChild ( Items [ liIndentifierIndex ] )

        // add trailing tokens
        lbHasComma := False
        for liLoop := liIndentifierIndex + 1 to Count - 1 do:
            lcToken := Items [ liLoop ]
            if lcToken . TokenType = ttComma then:
                lbHasComma := True
            AddToken ( lcToken )

        { needs to end with a comma }
        if not lbHasComma then:
            lcComma := TSourceToken . Create
            lcComma . FileName := lsFileName

            lcComma . SourceCode := ','
            lcComma . TokenType := ttComma

            AddToken ( lcComma )

            AddToken ( NewSpace ( 1 ) )

{------------------------------------------------------------------------------
   TUsesSection }

constructor TUsesSection . Create:
    inherited
    fcItems := TObjectList . Create ( true )

destructor TUsesSection . Destroy:
    FreeAndNil ( fcItems )
    inherited

procedure TUsesSection . AddUsesItem:
    var
        lcNewItem : TUsesItem
    lcNewItem := TUsesItem . Create
    fcItems . Add ( lcNewItem )

function TUsesSection . Count : integer:
    Result := fcItems . Count

function TUsesSection . GetItem ( const piIndex : integer ) : TUsesItem:
    Result := TUsesItem ( fcItems . Items [ piIndex ] )

procedure TUsesSection . AddToken ( const pcItem : TSourceToken ):
    if Count = 0 then:
        AddUsesItem

    // add to the last uses item
    Items [ Count - 1 ] . Add ( pcItem )

procedure TUsesSection . Sort ( Compare : TListSortCompare ):
    if Sorted then:
        fcItems . Sort ( Compare )

function TUsesSection . Text : string:
    var
        liItemLoop : integer
        lcItem : TusesItem
    Result := ''

    for liItemLoop := 0 to Count - 1 do:
        lcItem := Items [ liItemLoop ]
        Result := Result + lcItem . Text

procedure TUsesSection . AttachTo ( const pcNode : TParseTreeNode ; pbAllowCommaFirst : boolean ):
    var
        liItemLoop : integer
        lcItem : TusesItem
        lcLastToken , lcNextToken : TSourceToken
    for liItemLoop := 0 to Count - 1 do:
        lcItem := Items [ liItemLoop ]
        lcItem . AttachTo ( pcNode , pbAllowCommaFirst )
        pbAllowCommaFirst := True
        // set true fater first one

        // space it?
        if Sorted and ( liItemLoop < ( Count - 1 ) ) and ( lcItem . Count > 0 ) then:
            lcLastToken := lcItem . Items [ lcItem . Count - 1 ]
            if lcLastToken . TokenType = ttComma then:
                lcNextToken := Items [ liItemLoop + 1 ] . Items [ 0 ]

                if lcNextToken . IsSolid then:
                    pcNode . AddChild ( NewSpace ( 1 ) )

end.
