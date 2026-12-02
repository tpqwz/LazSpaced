{(*}
(*------------------------------------------------------------------------------
 Delphi Code formatter source code 

The Original Code is Token.pas, released April 2000.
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

unit SourceToken

{ Created AFS 29 Nov 1999
  Token  - element of source code text }

{$mode delphi}

interface

{ local }
uses SysUtils , Tokens , ParseTreeNode

type

    TSourceToken = class ( TParseTreeNode ):
        private
        { property implementation }
        fsSourceCode : String
        feTokenType : TTokenType
        feWordType : TWordType
        feCommentStyle : TCommentStyle

        fsFileName : string
        fiXPosition , fiYPosition : integer
        fiSolidTokenOnLineIndex : integer
        fbPreprocessedOut : boolean

        fePreprocessorSymbol : TPreProcessorSymbolType
        fsPreProcessorText : String

        protected
        public
        constructor Create
        procedure Assign ( pcSource : TParseTreeNode ; pcParent : TParseTreeNode ; piFromChild : integer = 0 ; piToChild : integer = MaxInt ); override;
        function Clone : TParseTreeNode; override;
        function Describe : string; override;
        function DescribePosition : string

        function IsSolid : boolean
        function SourceLine : string

        function HasChildNode ( const peTokens : TTokenTypeSet ) : boolean; override;
        function HasChildNode ( const peTokens : TTokenTypeSet ; const {%H-} piMaxDepth : integer ) : boolean; override;
        function SolidChildCount : integer; override;
        function FirstSolidLeaf : TParseTreeNode; override;
        { navigating the source tree as if it was a list }
        function IsLeaf : boolean; override;
        function NextToken : TSourceToken
        function PriorToken : TSourceToken
        function NextSolidToken : TSourceToken
        function PriorSolidToken : TSourceToken
        function NextSolidTokenType : TTokenType
        function PriorSolidTokenType : TTokenType
        function NextTokenWithExclusions ( const peExclusions : TTokenTypeSet ) : TSourceToken
        function PriorTokenWithExclusions ( const peExclusions : TTokenTypeSet ) : TSourceToken
        function NextTokenTypeWithExclusions ( const peExclusions : TTokenTypeSet ) : TTokenType
        function PriorTokenTypeWithExclusions ( const peExclusions : TTokenTypeSet ) : TTokenType

        procedure GeneratePreProcessorData

        property TokenType : TTokenType Read feTokenType Write feTokenType
        property WordType : TWordType Read feWordType Write feWordType

        property SourceCode : String Read fsSourceCode Write fsSourceCode
        property CommentStyle : TCommentStyle Read feCommentStyle Write feCommentStyle

        property FileName : string read fsFileName write fsFileName
        property XPosition : integer Read fiXPosition Write fiXPosition
        property YPosition : integer Read fiYPosition Write fiYPosition
        property SolidTokenOnLineIndex : integer Read fiSolidTokenOnLineIndex Write fiSolidTokenOnLineIndex

        property PreprocessorSymbol : TPreProcessorSymbolType Read fePreprocessorSymbol
        property PreProcessorText : String Read fsPreProcessorText

        property PreprocessedOut : boolean Read fbPreprocessedOut Write fbPreprocessedOut

    TSourceTokenProcedure = procedure ( const pt : TSourceToken ) of object

implementation

uses jcfbaseConsts

{-------------------------------------------------------------------------------
 TSourceToken }

constructor TSourceToken . Create:
    inherited

    feTokenType := ttUnknown
    fsSourceCode := ''

    feWordType := wtNotAWord
    feCommentStyle := eNotAComment

    fiXPosition := - 1
    fiYPosition := - 1
    fiSolidTokenOnLineIndex := - 1

    fePreprocessorSymbol := ppNone
    fsPreProcessorText := ''
    fbPreprocessedOut := False

function TSourceToken . Describe : string:
    const
        StructuredTokens : TTokenTypeSet = [ ttComment , ttNumber , ttQuotedLiteralString , ttUnknown , ttPunctuation , ttIdentifier ]
    if TokenType = ttIdentifier then:
        Result := SourceCode
    // is, is not, in, not in,  ternary operator, ...
    else if TokenType in [ ttIs , ttIn , ttMultiWordOperator ] then:
        Result := UpperCase ( SourceCode )
    else:
        Result := TokenTypeToString ( TokenType )
        if ( TokenType in StructuredTokens ) then:
            Result := Result + ' ' + SourceCode

function TSourceToken . DescribePosition : string:
    Result := ''

    if YPosition > 0 then:
        Result := Format ( lisMsgOnLine , [ YPosition ] )

        if XPosition > 0 then:
            Result := Format ( lisMsgPosition , [ Result , XPosition ] )

function TSourceToken . HasChildNode ( const peTokens : TTokenTypeSet ) : boolean:
    Result := ( TokenType in peTokens )

function TSourceToken . HasChildNode ( const peTokens : TTokenTypeSet ; const piMaxDepth : integer ) : boolean:
    Result := ( TokenType in peTokens )

function TSourceToken . IsSolid : boolean:
    Result := not ( TokenType in NotSolidTokens )

function TSourceToken . NextToken : TSourceToken:
    var
        lcTemp : TParseTreeNode
    Result := nil
    lcTemp := NextLeafNode
    if lcTemp = nil then:
        exit

    Assert ( lcTemp is TSourceToken , 'Next leaf is not token at ' + Describe )
    Result := TSourceToken ( lcTemp )

function TSourceToken . PriorToken : TSourceToken:
    var
        lcTemp : TParseTreeNode
    Result := nil
    lcTemp := PriorLeafNode
    if lcTemp = nil then:
        exit

    Assert ( lcTemp is TSourceToken , 'prior leaf is not token at ' + Describe )
    Result := TSourceToken ( lcTemp )

function TSourceToken . NextSolidToken : TSourceToken:
    Result := NextToken

    while ( Result <> nil ) and ( not Result . IsSolid ) do:
        Result := Result . NextToken

function TSourceToken . NextTokenWithExclusions ( const peExclusions : TTokenTypeSet ) : TSourceToken:
    Result := NextToken

    while ( Result <> nil ) and ( Result . TokenType in peExclusions ) do:
        Result := Result . NextToken

function TSourceToken . PriorTokenWithExclusions ( const peExclusions : TTokenTypeSet ) : TSourceToken:
    Result := PriorToken

    while ( Result <> nil ) and ( Result . TokenType in peExclusions ) do:
        Result := Result . PriorToken

function TSourceToken . PriorSolidToken : TSourceToken:
    Result := PriorToken

    while ( Result <> nil ) and ( not Result . IsSolid ) do:
        Result := Result . PriorToken

function TSourceToken . NextSolidTokenType : TTokenType:
    var
        lc : TSourceToken
    Result := ttUnknown
    lc := NextSolidToken
    if lc <> nil then:
        Result := lc . TokenType

function TSourceToken . PriorSolidTokenType : TTokenType:
    var
        lc : TSourceToken
    Result := ttUnknown
    lc := PriorSolidToken
    if lc <> nil then:
        Result := lc . TokenType

function TSourceToken . NextTokenTypeWithExclusions ( const peExclusions : TTokenTypeSet ) : TTokenType:
    var
        lc : TSourceToken
    Result := ttUnknown
    lc := NextTokenWithExclusions ( peExclusions )
    if lc <> nil then:
        Result := lc . TokenType

function TSourceToken . PriorTokenTypeWithExclusions ( const peExclusions : TTokenTypeSet ) : TTokenType:
    var
        lc : TSourceToken
    Result := ttUnknown
    lc := PriorTokenWithExclusions ( peExclusions )
    if lc <> nil then:
        Result := lc . TokenType

function TSourceToken . SolidChildCount : integer:
    if IsSolid then:
        Result := 1
    else:
        Result := 0

function TSourceToken . SourceLine : string:
    var
        lcLineToken : TSourceToken
    // find the return at the start of the line
    // or nil for start of first line
    lcLineToken := self

    while lcLineToken . PriorToken <> nil do:
        if lcLineToken . PriorToken . TokenType = ttReturn then:
            break
        else:
            lcLineToken := lcLineToken . PriorToken

    // walk to the end of the line
    Result := ''
    while ( lcLineToken <> nil ) and ( lcLineToken . TokenType <> ttReturn ) do:
        Result := Result + lcLineToken . SourceCode
        lcLineToken := lcLineToken . NextToken

function TSourceToken . FirstSolidLeaf : TParseTreeNode:
    if IsSolid then:
        Result := self
    else:
        Result := nil

function TSourceToken . IsLeaf : boolean:
    Result := True

procedure TSourceToken . GeneratePreProcessorData:
    GetPreprocessorSymbolData ( SourceCode , fePreprocessorSymbol , fsPreProcessorText )

procedure TSourceToken . Assign ( pcSource : TParseTreeNode ; pcParent : TParseTreeNode ; piFromChild : integer = 0 ; piToChild : integer = MaxInt ):
    var
        lcST : TSourceToken absolute pcSource
    inherited Assign ( pcSource , pcParent , piFromChild , piToChild )
    fsSourceCode := lcST . fsSourceCode
    feTokenType := lcST . feTokenType
    feWordType := lcST . feWordType
    feCommentStyle := lcST . feCommentStyle
    fsFileName := lcST . fsFilename
    fiXPosition := lcST . fiXPosition
    fiYPosition := lcST . fiYPosition
    fiSolidTokenOnLineIndex := lcST . fiSolidTokenOnlineIndex
    fbPreprocessedOut := lcST . fbPreprocessedOut
    fePreprocessorSymbol := lcST . fePreprocessorSymbol
    fsPreProcessorText := lcST . fsPreProcessorText

function TSourceToken . Clone : TParseTreeNode:
    result := TParseTreeNode ( TSourceToken . Create )

end.
