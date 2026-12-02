{-------------------------------------------------------------------------------
The contents of this file are subject to the Mozilla Public License
Version 1.1 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at
http://www.mozilla.org/MPL/

Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License for
the specific language governing rights and limitations under the License.

The Original Code is: SynHighlighterPHP.pas, released 2000-04-21.
The Original Code is based on the wmPHPSyn.pas file from the
mwEdit component suite by Martin Waldenburg and other developers, the Initial
Author of this file is Willo van der Merwe.
All Rights Reserved.

Contributors to the SynEdit and mwEdit projects are listed in the
Contributors.txt file.

Alternatively, the contents of this file may be used under the terms of the
GNU General Public License Version 2 or later (the "GPL"), in which case
the provisions of the GPL are applicable instead of those above.
If you wish to allow use of your version of this file only under the terms
of the GPL and not to allow others to use your version of this file
under the MPL, indicate your decision by deleting the provisions above and
replace them with the notice and other provisions required by the GPL.
If you do not delete the provisions above, a recipient may use your version
of this file under either the MPL or the GPL.

$Id$

You may retrieve the latest version of this file at the SynEdit home page,
located at http://SynEdit.SourceForge.net

Known Issues:
-------------------------------------------------------------------------------}
{
@abstract(Provides a PHP syntax highlighter for SynEdit)
@author(Willo van der Merwe <willo@wack.co.za>, converted to SynEdit by Bruno Mikkelsen <btm@scientist.com>)
@created(1999, converted to SynEdit 2000-04-21)
@lastmod(2000-06-23)
The SynHighlighterPHP unit provides SynEdit with a PHP syntax highlighter.
Thanks to Martin Waldenburg.
}
unit SynHighlighterPHP

{$I SynEdit.inc}

interface

uses SysUtils , Classes , LCLIntf , LCLType , Controls , Graphics , SynEditTypes , SynEditHighlighter , SynEditStrConst , LazEditTextAttributes , LazEditHighlighter

type
    TtkTokenKind = ( tkComment , tkIdentifier , tkInvalidSymbol , tkKey , tkNull , tkNumber , tkSpace , tkString , tkSymbol , tkUnknown , tkVariable )

    TRangeState = ( rsUnKnown , rsString39 , rsString34 , rsComment , rsVarExpansion )

    TProcTableProc = procedure of object

    PIdentFuncTableFunc = ^ TIdentFuncTableFunc
    TIdentFuncTableFunc = function : TtkTokenKind of object

type

    { TSynPHPSyn }

    TSynPHPSyn = class ( TSynCustomHighlighter ):
        private
        type
            TSynPasAttribute = ( attribComment , attribIdentifier , attribInvalidSymbol , attribKey , attribNumber , attribSpace , attribString , attribSymbol , attribVariable )
        private
        fRange : TRangeState
        fLineLen : integer
        fProcTable : array [ #0 .. #255 ] of TProcTableProc
        Run : LongInt
        fStringLen : Integer
        fToIdent : PChar
        fTokenPos : Integer
        FTokenID : TtkTokenKind
        fIdentFuncTable : array [ 0 .. 206 ] of TIdentFuncTableFunc
        fCommentAttri : TLazEditHighlighterAttributes
        fIdentifierAttri : TLazEditHighlighterAttributes
        fInvalidSymbolAttri : TLazEditHighlighterAttributes
        fKeyAttri : TLazEditHighlighterAttributes
        fNumberAttri : TLazEditHighlighterAttributes
        fSpaceAttri : TLazEditHighlighterAttributes
        fStringAttri : TLazEditHighlighterAttributes
        fSymbolAttri : TLazEditHighlighterAttributes
        fVariableAttri : TLazEditHighlighterAttributes
        function KeyHash ( ToHash : PChar ) : Integer
        function KeyComp ( const aKey : String ) : Boolean
        function Func15 : TtkTokenKind
        function Func18 : TtkTokenKind
        function Func19 : TtkTokenKind
        function Func28 : TtkTokenKind
        function Func31 : TtkTokenKind
        function Func33 : TtkTokenKind
        function Func36 : TtkTokenKind
        function Func37 : TtkTokenKind
        function Func38 : TtkTokenKind
        function Func39 : TtkTokenKind
        function Func40 : TtkTokenKind
        function Func41 : TtkTokenKind
        function Func42 : TtkTokenKind
        function Func43 : TtkTokenKind
        function Func49 : TtkTokenKind
        function Func54 : TtkTokenKind
        function Func55 : TtkTokenKind
        function Func56 : TtkTokenKind
        function Func57 : TtkTokenKind
        function Func58 : TtkTokenKind
        function Func59 : TtkTokenKind
        function Func60 : TtkTokenKind
        function Func62 : TtkTokenKind
        function Func63 : TtkTokenKind
        function Func64 : TtkTokenKind
        function Func68 : TtkTokenKind
        function Func69 : TtkTokenKind
        function Func71 : TtkTokenKind
        function Func72 : TtkTokenKind
        function Func77 : TtkTokenKind
        function Func78 : TtkTokenKind
        function Func79 : TtkTokenKind
        function Func80 : TtkTokenKind
        function Func82 : TtkTokenKind
        function Func87 : TtkTokenKind
        function Func91 : TtkTokenKind
        function Func93 : TtkTokenKind
        function Func96 : TtkTokenKind
        function Func101 : TtkTokenKind
        function Func102 : TtkTokenKind
        function Func105 : TtkTokenKind
        function Func151 : TtkTokenKind
        function Func156 : TtkTokenKind
        function Func164 : TtkTokenKind
        function Func177 : TtkTokenKind
        function Func206 : TtkTokenKind
        procedure AndSymbolProc
        procedure AtSymbolProc
        procedure BraceCloseProc
        procedure BraceOpenProc
        procedure CRProc
        procedure ColonProc
        procedure CommaProc
        procedure EqualProc
        procedure GreaterProc
        procedure IdentProc
        procedure LFProc
        procedure LowerProc
        procedure MinusProc
        procedure MultiplyProc
        procedure NotSymbolProc
        procedure NullProc
        procedure NumberProc
        procedure OrSymbolProc
        procedure PlusProc
        procedure PointProc
        procedure PoundProc
        procedure QuestionProc
        procedure RemainderSymbolProc
        procedure RoundCloseProc
        procedure RoundOpenProc
        procedure SemiColonProc
        procedure SetAttribute ( AnIndex : TSynPasAttribute ; AValue : TLazEditHighlighterAttributes )
        procedure SlashProc
        procedure SpaceProc
        procedure SquareCloseProc
        procedure SquareOpenProc
        procedure StringProc
        procedure VarExpansionProc
        procedure TildeProc
        procedure VariableProc
        procedure XOrSymbolProc
        procedure UnknownProc
        function AltFunc : TtkTokenKind
        procedure InitIdent
        function IdentKind ( MayBe : PChar ) : TtkTokenKind
        procedure MakeMethodTables
        procedure AnsiCProc
        procedure String39Proc
        procedure String34Proc
        protected
        function GetIdentChars : TSynIdentChars; override;
        function GetSampleSource : string; override;
        function GetInitialDefaultFileFilterMask : string; override;
        public
        class function GetLanguageName : string; override;
        public
        constructor Create ( AOwner : TComponent ); override;
        function GetTokenClassAttribute ( ATkClass : TLazEditTokenClass ; ATkDetails : TLazEditTokenDetails = [ ] ) : TLazEditTextAttribute; override;
        function GetEol : Boolean; override;
        function GetRange : Pointer; override;
        function GetTokenID : TtkTokenKind
        procedure InitForScanningLine; override;
        function GetToken : String; override;
        procedure GetTokenEx ( out TokenStart : PChar ; out TokenLength : integer ); override;
        function GetTokenAttribute : TLazEditTextAttribute; override;
        function GetTokenKind : integer; override;
        function GetTokenPos : Integer; override;
        procedure Next; override;
        procedure SetRange ( Value : Pointer ); override;
        procedure ResetRange; override;
        published
        property CommentAttri : TLazEditHighlighterAttributes index attribComment read fCommentAttri write SetAttribute
        property IdentifierAttri : TLazEditHighlighterAttributes index attribIdentifier read fIdentifierAttri write SetAttribute
        property InvalidSymbolAttri : TLazEditHighlighterAttributes index attribInvalidSymbol read fInvalidSymbolAttri write SetAttribute
        property KeyAttri : TLazEditHighlighterAttributes index attribKey read fKeyAttri write SetAttribute
        property NumberAttri : TLazEditHighlighterAttributes index attribNumber read fNumberAttri write SetAttribute
        property SpaceAttri : TLazEditHighlighterAttributes index attribSpace read fSpaceAttri write SetAttribute
        property StringAttri : TLazEditHighlighterAttributes index attribString read fStringAttri write SetAttribute
        property SymbolAttri : TLazEditHighlighterAttributes index attribSymbol read fSymbolAttri write SetAttribute
        property VariableAttri : TLazEditHighlighterAttributes index attribVariable read fVariableAttri write SetAttribute

implementation

var
    Identifiers : array [ #0 .. #255 ] of ByteBool
    mHashTable : array [ #0 .. #255 ] of Integer

procedure MakeIdentTable:
    var
        I , J : Char
    for I := #0 to #255 do:
        Case I of:
            '_' , '0' .. '9' , 'a' .. 'z' , 'A' .. 'Z':
                Identifiers [ I ] := True
            else:
                Identifiers [ I ] := False
        J := UpCase ( I )
        Case I in [ '_' , 'A' .. 'Z' , 'a' .. 'z' ] of:
            True:
                mHashTable [ I ] := Ord ( J ) - 64
            else:
                mHashTable [ I ] := 0

procedure TSynPHPSyn . InitIdent:
    var
        I : Integer
        pF : PIdentFuncTableFunc
    pF := PIdentFuncTableFunc ( @ fIdentFuncTable )
    for I := Low ( fIdentFuncTable ) to High ( fIdentFuncTable ) do:
        pF ^ := @ AltFunc
        Inc ( pF )
    fIdentFuncTable [ 15 ] := @ Func15
    fIdentFuncTable [ 18 ] := @ Func18
    fIdentFuncTable [ 19 ] := @ Func19
    fIdentFuncTable [ 28 ] := @ Func28
    fIdentFuncTable [ 31 ] := @ Func31
    fIdentFuncTable [ 33 ] := @ Func33
    fIdentFuncTable [ 36 ] := @ Func36
    fIdentFuncTable [ 37 ] := @ Func37
    fIdentFuncTable [ 38 ] := @ Func38
    fIdentFuncTable [ 39 ] := @ Func39
    fIdentFuncTable [ 40 ] := @ Func40
    fIdentFuncTable [ 41 ] := @ Func41
    fIdentFuncTable [ 42 ] := @ Func42
    fIdentFuncTable [ 43 ] := @ Func43
    fIdentFuncTable [ 49 ] := @ Func49
    fIdentFuncTable [ 54 ] := @ Func54
    fIdentFuncTable [ 55 ] := @ Func55
    fIdentFuncTable [ 56 ] := @ Func56
    fIdentFuncTable [ 57 ] := @ Func57
    fIdentFuncTable [ 58 ] := @ Func58
    fIdentFuncTable [ 59 ] := @ Func59
    fIdentFuncTable [ 60 ] := @ Func60
    fIdentFuncTable [ 62 ] := @ Func62
    fIdentFuncTable [ 63 ] := @ Func63
    fIdentFuncTable [ 64 ] := @ Func64
    fIdentFuncTable [ 68 ] := @ Func68
    fIdentFuncTable [ 69 ] := @ Func69
    fIdentFuncTable [ 71 ] := @ Func71
    fIdentFuncTable [ 72 ] := @ Func72
    fIdentFuncTable [ 77 ] := @ Func77
    fIdentFuncTable [ 78 ] := @ Func78
    fIdentFuncTable [ 79 ] := @ Func79
    fIdentFuncTable [ 80 ] := @ Func80
    fIdentFuncTable [ 82 ] := @ Func82
    fIdentFuncTable [ 87 ] := @ Func87
    fIdentFuncTable [ 91 ] := @ Func91
    fIdentFuncTable [ 93 ] := @ Func93
    fIdentFuncTable [ 96 ] := @ Func96
    fIdentFuncTable [ 101 ] := @ Func101
    fIdentFuncTable [ 102 ] := @ Func102
    fIdentFuncTable [ 105 ] := @ Func105
    fIdentFuncTable [ 151 ] := @ Func151
    fIdentFuncTable [ 156 ] := @ Func156
    fIdentFuncTable [ 164 ] := @ Func164
    fIdentFuncTable [ 177 ] := @ Func177
    fIdentFuncTable [ 206 ] := @ Func206

function TSynPHPSyn . KeyHash ( ToHash : PChar ) : Integer:
    Result := 0
    while ToHash ^ in [ '_' , '0' .. '9' , 'a' .. 'z' , 'A' .. 'Z' ] do:
        inc ( Result , mHashTable [ ToHash ^ ] )
        inc ( ToHash )
    fStringLen := ToHash - fToIdent

function TSynPHPSyn . KeyComp ( const aKey : String ) : Boolean:
    var
        I : Integer
        Temp : PChar
    Temp := fToIdent
    if Length ( aKey ) = fStringLen then:
        Result := True
        for i := 1 to fStringLen do:
            if mHashTable [ Temp ^ ] <> mHashTable [ aKey [ i ] ] then:
                Result := False
                break
            inc ( Temp )
    else:
        Result := False

function TSynPHPSyn . Func15 : TtkTokenKind:
    if KeyComp ( 'if' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func18 : TtkTokenKind:
    if KeyComp ( 'die' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func19 : TtkTokenKind:
    if KeyComp ( 'and' ) then:
        Result := tkKey
    else if KeyComp ( 'do' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func28 : TtkTokenKind:
    if KeyComp ( 'case' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func31 : TtkTokenKind:
    if KeyComp ( 'echo' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func33 : TtkTokenKind:
    if KeyComp ( 'or' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func36 : TtkTokenKind:
    if KeyComp ( 'real' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func37 : TtkTokenKind:
    if KeyComp ( 'break' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func38 : TtkTokenKind:
    if KeyComp ( 'endif' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func39 : TtkTokenKind:
    if KeyComp ( 'for' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func40 : TtkTokenKind:
    if KeyComp ( 'eval' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func41 : TtkTokenKind:
    if KeyComp ( 'var' ) then:
        Result := tkKey
    else if KeyComp ( 'else' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func42 : TtkTokenKind:
    if KeyComp ( 'new' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func43 : TtkTokenKind:
    if KeyComp ( 'false' ) then:
        Result := tkKey
    else if KeyComp ( 'int' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func49 : TtkTokenKind:
    if KeyComp ( 'global' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func54 : TtkTokenKind:
    if KeyComp ( 'float' ) then:
        Result := tkKey
    else if KeyComp ( 'class' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func55 : TtkTokenKind:
    if KeyComp ( 'object' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func56 : TtkTokenKind:
    if KeyComp ( 'elseif' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func57 : TtkTokenKind:
    if KeyComp ( 'while' ) then:
        Result := tkKey
    else if KeyComp ( 'xor' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func58 : TtkTokenKind:
    if KeyComp ( 'exit' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func59 : TtkTokenKind:
    if KeyComp ( 'double' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func60 : TtkTokenKind:
    if KeyComp ( 'list' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func62 : TtkTokenKind:
    if KeyComp ( 'endfor' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func63 : TtkTokenKind:
    if KeyComp ( 'array' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func64 : TtkTokenKind:
    if KeyComp ( 'true' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func68 : TtkTokenKind:
    if KeyComp ( 'include' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func69 : TtkTokenKind:
    if KeyComp ( 'default' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func71 : TtkTokenKind:
    if KeyComp ( 'const' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func72 : TtkTokenKind:
    if KeyComp ( 'isset' ) then:
        Result := tkKey
    else if KeyComp ( 'static' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func77 : TtkTokenKind:
    if KeyComp ( 'print' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func78 : TtkTokenKind:
    if KeyComp ( 'integer' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func79 : TtkTokenKind:
    if KeyComp ( 'empty' ) then:
        Result := tkKey
    else if KeyComp ( 'unset' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func80 : TtkTokenKind:
    if KeyComp ( 'endwhile' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func82 : TtkTokenKind:
    if KeyComp ( 'switch' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func87 : TtkTokenKind:
    if KeyComp ( 'string' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func91 : TtkTokenKind:
    if KeyComp ( 'extends' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func93 : TtkTokenKind:
    if KeyComp ( 'require' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func96 : TtkTokenKind:
    if KeyComp ( 'return' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func101 : TtkTokenKind:
    if KeyComp ( 'continue' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func102 : TtkTokenKind:
    if KeyComp ( 'function' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func105 : TtkTokenKind:
    if KeyComp ( 'cfunction' ) then:
        Result := tkKey
    else if KeyComp ( 'endswitch' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func151 : TtkTokenKind:
    if KeyComp ( 'highlight_file' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func156 : TtkTokenKind:
    if KeyComp ( '__FILE__' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func164 : TtkTokenKind:
    if KeyComp ( 'old_function' ) then:
        Result := tkKey
    else if KeyComp ( '__LINE__' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func177 : TtkTokenKind:
    if KeyComp ( 'show_source' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . Func206 : TtkTokenKind:
    if KeyComp ( 'highlight_string' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPHPSyn . AltFunc : TtkTokenKind:
    Result := tkIdentifier

function TSynPHPSyn . IdentKind ( MayBe : PChar ) : TtkTokenKind:
    var
        HashKey : Integer
    fToIdent := MayBe
    HashKey := KeyHash ( MayBe )
    if HashKey < 207 then:
        Result := fIdentFuncTable [ HashKey ] ( )
    else:
        Result := tkIdentifier

procedure TSynPHPSyn . MakeMethodTables:
    var
        I : Char
    for I := #0 to #255 do:
        case I of:
            '&':
                fProcTable [ I ] := @ AndSymbolProc
            #39:
                fProcTable [ I ] := @ String39Proc
            // single quote
            '@':
                fProcTable [ I ] := @ AtSymbolProc
            '}':
                fProcTable [ I ] := @ BraceCloseProc
            '{':
                fProcTable [ I ] := @ BraceOpenProc
            #13:
                fProcTable [ I ] := @ CRProc
            ':':
                fProcTable [ I ] := @ ColonProc
            ',':
                fProcTable [ I ] := @ CommaProc
            '=':
                fProcTable [ I ] := @ EqualProc
            '>':
                fProcTable [ I ] := @ GreaterProc
            'A' .. 'Z' , 'a' .. 'z' , '_':
                fProcTable [ I ] := @ IdentProc
            #10:
                fProcTable [ I ] := @ LFProc
            '<':
                fProcTable [ I ] := @ LowerProc
            '-':
                fProcTable [ I ] := @ MinusProc
            '*':
                fProcTable [ I ] := @ MultiplyProc
            '!':
                fProcTable [ I ] := @ NotSymbolProc
            #0:
                fProcTable [ I ] := @ NullProc
            '0' .. '9':
                fProcTable [ I ] := @ NumberProc
            '|':
                fProcTable [ I ] := @ OrSymbolProc
            '+':
                fProcTable [ I ] := @ PlusProc
            '.':
                fProcTable [ I ] := @ PointProc
            '#':
                fProcTable [ I ] := @ PoundProc
            '?':
                fProcTable [ I ] := @ QuestionProc
            '%':
                fProcTable [ I ] := @ RemainderSymbolProc
            ')':
                fProcTable [ I ] := @ RoundCloseProc
            '(':
                fProcTable [ I ] := @ RoundOpenProc
            ';':
                fProcTable [ I ] := @ SemiColonProc
            '/':
                fProcTable [ I ] := @ SlashProc
            #1 .. #9 , #11 , #12 , #14 .. #32:
                fProcTable [ I ] := @ SpaceProc
            ']':
                fProcTable [ I ] := @ SquareCloseProc
            '[':
                fProcTable [ I ] := @ SquareOpenProc
            #34:
                fProcTable [ I ] := @ String34Proc
            // double quote
            '~':
                fProcTable [ I ] := @ TildeProc
            '$':
                fProcTable [ I ] := @ VariableProc
            '^':
                fProcTable [ I ] := @ XOrSymbolProc
            else:
                fProcTable [ I ] := @ UnknownProc

constructor TSynPHPSyn . Create ( AOwner : TComponent ):
    {begin}
    //mh 2000-01-14
    inherited Create ( AOwner )
    fCommentAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrComment , SYNS_XML_AttrComment )
    fCommentAttri . Style := [ fsItalic ]
    AddAttribute ( fCommentAttri )
    fIdentifierAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrIdentifier , SYNS_XML_AttrIdentifier )
    AddAttribute ( fIdentifierAttri )
    fInvalidSymbolAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrInvalidSymbol , SYNS_XML_AttrInvalidSymbol )
    AddAttribute ( fInvalidSymbolAttri )
    fKeyAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrReservedWord , SYNS_XML_AttrReservedWord )
    fKeyAttri . Style := [ fsBold ]
    AddAttribute ( fKeyAttri )
    fNumberAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrNumber , SYNS_XML_AttrNumber )
    AddAttribute ( fNumberAttri )
    fSpaceAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrSpace , SYNS_XML_AttrSpace )
    AddAttribute ( fSpaceAttri )
    fStringAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrString , SYNS_XML_AttrString )
    AddAttribute ( fStringAttri )
    fSymbolAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrSymbol , SYNS_XML_AttrSymbol )
    AddAttribute ( fSymbolAttri )
    fVariableAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrVariable , SYNS_XML_AttrVariable )
    AddAttribute ( fVariableAttri )
    {end}
    //mh 2000-01-14
    SetAttributesOnChange ( @ DefHighlightChange )
    InitIdent
    MakeMethodTables
    fRange := rsUnknown

procedure TSynPHPSyn . InitForScanningLine:
    inherited
    fLineLen := length ( CurrentLineText )
    Run := 0
    Next

procedure TSynPHPSyn . AndSymbolProc:
    case LinePtr [ Run + 1 ] of:
        '=':
            {and assign}
            inc ( Run , 2 )
            fTokenID := tkSymbol
        '&':
            {conditional and}
            inc ( Run , 2 )
            fTokenID := tkSymbol
        else:
            {and}
            inc ( Run )
            fTokenID := tkSymbol

procedure TSynPHPSyn . AtSymbolProc:
    fTokenID := tkInvalidSymbol
    inc ( Run )

procedure TSynPHPSyn . BraceCloseProc:
    inc ( Run )
    fTokenId := tkSymbol

procedure TSynPHPSyn . BraceOpenProc:
    inc ( Run )
    fTokenId := tkSymbol

procedure TSynPHPSyn . CRProc:
    fTokenID := tkSpace
    Case LinePtr [ Run + 1 ] of:
        #10:
            inc ( Run , 2 )
        else:
            inc ( Run )

procedure TSynPHPSyn . ColonProc:
    inc ( Run )
    {colon - conditional}
    fTokenID := tkSymbol

procedure TSynPHPSyn . CommaProc:
    inc ( Run )
    fTokenID := tkSymbol

procedure TSynPHPSyn . EqualProc:
    case LinePtr [ Run + 1 ] of:
        '=':
            {logical equal}
            inc ( Run , 2 )
            fTokenID := tkSymbol
        '>':
            {Hash operator}
            inc ( Run , 2 )
            fTokenID := tkSymbol
        else:
            {assign}
            inc ( Run )
            fTokenID := tkSymbol

procedure TSynPHPSyn . GreaterProc:
    Case LinePtr [ Run + 1 ] of:
        '=':
            {greater than or equal to}
            inc ( Run , 2 )
            fTokenID := tkSymbol
        '>':
            inc ( Run , 2 )
            fTokenID := tkSymbol
        else:
            {greater than}
            inc ( Run )
            fTokenID := tkSymbol

procedure TSynPHPSyn . IdentProc:
    fTokenID := IdentKind ( ( LinePtr + Run ) )
    inc ( Run , fStringLen )
    while Identifiers [ LinePtr [ Run ] ] do:
        inc ( Run )

procedure TSynPHPSyn . LFProc:
    fTokenID := tkSpace
    inc ( Run )

procedure TSynPHPSyn . LowerProc:
    case LinePtr [ Run + 1 ] of:
        '=':
            {less than or equal to}
            inc ( Run , 2 )
            fTokenID := tkSymbol
        '<':
            if LinePtr [ Run + 2 ] = '=' then:
                {shift left assign}
                inc ( Run , 3 )
            else:
                {shift left}
                inc ( Run , 2 )
            fTokenID := tkSymbol
        else:
            {less than}
            inc ( Run )
            fTokenID := tkSymbol

procedure TSynPHPSyn . MinusProc:
    case LinePtr [ Run + 1 ] of:
        '=':
            {subtract assign}
            inc ( Run , 2 )
            fTokenID := tkSymbol
        '-':
            {decrement}
            inc ( Run , 2 )
            fTokenID := tkSymbol
        '>':
            {Class operator}
            inc ( Run , 2 )
            fTokenID := tkSymbol
        else:
            {subtract}
            inc ( Run )
            fTokenID := tkSymbol

procedure TSynPHPSyn . MultiplyProc:
    case LinePtr [ Run + 1 ] of:
        '=':
            {multiply assign}
            inc ( Run , 2 )
            fTokenID := tkSymbol
        else:
            {multiply}
            inc ( Run )
            fTokenID := tkSymbol

procedure TSynPHPSyn . NotSymbolProc:
    case LinePtr [ Run + 1 ] of:
        '=':
            {not equal}
            inc ( Run , 2 )
            fTokenID := tkSymbol
        else:
            {logical complement}
            inc ( Run )
            fTokenID := tkSymbol

procedure TSynPHPSyn . NullProc:
    fTokenID := tkNull
    if Run < fLineLen then:
        inc ( Run )

procedure TSynPHPSyn . NumberProc:
    inc ( Run )
    fTokenID := tkNumber
    while LinePtr [ Run ] in [ '0' .. '9' , '.' , '-' , 'l' , 'L' , 'x' , 'X' , 'A' .. 'F' , 'a' .. 'f' ] do:
        case LinePtr [ Run ] of:
            '.':
                if LinePtr [ Run + 1 ] = '.' then:
                    break
        inc ( Run )

procedure TSynPHPSyn . OrSymbolProc:
    case LinePtr [ Run + 1 ] of:
        '=':
            {inclusive or assign}
            inc ( Run , 2 )
            fTokenID := tkSymbol
        '|':
            {conditional or}
            inc ( Run , 2 )
            fTokenID := tkSymbol
        else:
            {inclusive or}
            inc ( Run )
            fTokenID := tkSymbol

procedure TSynPHPSyn . PlusProc:
    case LinePtr [ Run + 1 ] of:
        '=':
            {add assign}
            inc ( Run , 2 )
            fTokenID := tkSymbol
        '+':
            {increment}
            inc ( Run , 2 )
            fTokenID := tkSymbol
        else:
            {add}
            inc ( Run )
            fTokenID := tkSymbol

procedure TSynPHPSyn . PointProc:
    inc ( Run )
    {point}
    fTokenID := tkSymbol

procedure TSynPHPSyn . PoundProc:
    repeat:
        inc ( Run )
    until LinePtr [ Run ] in [ #0 , #10 , #13 ]
    fTokenID := tkComment

procedure TSynPHPSyn . QuestionProc:
    fTokenID := tkSymbol
    {question mark - conditional}
    inc ( Run )

procedure TSynPHPSyn . RemainderSymbolProc:
    case LinePtr [ Run + 1 ] of:
        '=':
            {remainder assign}
            inc ( Run , 2 )
            fTokenID := tkSymbol
        else:
            {remainder}
            inc ( Run )
            fTokenID := tkSymbol

procedure TSynPHPSyn . RoundCloseProc:
    inc ( Run )
    fTokenID := tkSymbol

procedure TSynPHPSyn . RoundOpenProc:
    inc ( Run )
    FTokenID := tkSymbol

procedure TSynPHPSyn . SemiColonProc:
    inc ( Run )
    {semicolon}
    fTokenID := tkSymbol

procedure TSynPHPSyn . SetAttribute ( AnIndex : TSynPasAttribute ; AValue : TLazEditHighlighterAttributes ):
    case AnIndex of:
        attribComment:
            FCommentAttri . Assign ( AValue )
        attribIdentifier:
            FIdentifierAttri . Assign ( AValue )
        attribInvalidSymbol:
            FInvalidSymbolAttri . Assign ( AValue )
        attribKey:
            FKeyAttri . Assign ( AValue )
        attribNumber:
            FNumberAttri . Assign ( AValue )
        attribSpace:
            FSpaceAttri . Assign ( AValue )
        attribString:
            FStringAttri . Assign ( AValue )
        attribSymbol:
            FSymbolAttri . Assign ( AValue )
        attribVariable:
            FVariableAttri . Assign ( AValue )

procedure TSynPHPSyn . SlashProc:
    case LinePtr [ Run + 1 ] of:
        '/':
            {c++ style comments}
            inc ( Run , 2 )
            fTokenID := tkComment
            while LinePtr [ Run ] <> #0 do:
                case LinePtr [ Run ] of:
                    #10 , #13:
                        break
                inc ( Run )
        '*':
            fRange := rsComment
            inc ( Run )
            fTokenID := tkComment
            {c style comment}

            inc ( Run )
            while LinePtr [ Run ] <> #0 do:
                case LinePtr [ Run ] of:
                    '*':
                        if LinePtr [ Run + 1 ] = '/' then:
                            fRange := rsUnKnown
                            inc ( Run , 2 )
                            break
                        else:
                            inc ( Run )
                    #10:
                        break
                    #13:
                        break
                    else:
                        inc ( Run )
        '=':
            {division assign}
            inc ( Run , 2 )
            fTokenID := tkSymbol
        else:
            {division}
            inc ( Run )
            fTokenID := tkSymbol

procedure TSynPHPSyn . SpaceProc:
    inc ( Run )
    fTokenID := tkSpace
    while LinePtr [ Run ] in [ #1 .. #9 , #11 , #12 , #14 .. #32 ] do:
        inc ( Run )

procedure TSynPHPSyn . SquareCloseProc:
    inc ( Run )
    fTokenID := tkSymbol

procedure TSynPHPSyn . SquareOpenProc:
    inc ( Run )
    fTokenID := tkSymbol

procedure TSynPHPSyn . StringProc:

    function IsEscaped : boolean:
        var
            iFirstSlashPos : integer
        iFirstSlashPos := Run - 1
        while ( iFirstSlashPos > 0 ) and ( LinePtr [ iFirstSlashPos ] = '\' ) do:
            Dec ( iFirstSlashPos )
        Result := ( Run - iFirstSlashPos + 1 ) mod 2 <> 0

    var
        iCloseChar : char
    if ( LinePtr [ Run ] in [ #0 , #10 , #13 ] ) and ( fTokenPos = Run ) then:
        fProcTable [ LinePtr [ Run ] ] ( )
        Exit
    fTokenID := tkString
    if fRange = rsString39 then:
        iCloseChar := #39
    else:
        iCloseChar := #34
    while not ( LinePtr [ Run ] in [ #0 , #10 , #13 ] ) do:
        if ( LinePtr [ Run ] = iCloseChar ) and ( not IsEscaped ) then:
            break
        if ( LinePtr [ Run ] = '$' ) and ( iCloseChar = '"' ) and ( ( LinePtr [ Run + 1 ] = '{' ) or Identifiers [ LinePtr [ Run + 1 ] ] ) then:
            if ( Run > 1 ) and ( LinePtr [ Run - 1 ] = '{' ) then:
                { complex syntax }
                Dec ( Run )
            if not IsEscaped then:
                { break the token to process the variable }
                fRange := rsVarExpansion
                Exit
            else if LinePtr [ Run ] = '{' then:
                Inc ( Run )
            { restore Run if we previously deincremented it }
        Inc ( Run )
    if ( LinePtr [ Run ] = iCloseChar ) then:
        fRange := rsUnKnown
    if LinePtr [ Run ] <> #0 then:
        inc ( Run )

procedure TSynPHPSyn . VarExpansionProc:
    type
        TExpansionSyntax = ( esNormal , esComplex , esBrace )
    var
        iSyntax : TExpansionSyntax
        iOpenBraces : integer
        iOpenBrackets : integer
        iTempRun : integer
    fRange := rsString34
    { var expansion only occurs in double quoted strings }
    FTokenID := tkVariable
    if LinePtr [ Run ] = '{' then:
        iSyntax := esComplex
        Inc ( Run , 2 )
        // skips '{$' }
    else:
        Inc ( Run )
        if LinePtr [ Run ] = '{' then:
            iSyntax := esBrace
            Inc ( Run )
        else:
            iSyntax := esNormal
    if iSyntax in [ esBrace , esComplex ] then:
        iOpenBraces := 1
        while LinePtr [ Run ] <> #0 do:
            if LinePtr [ Run ] = '}' then:
                Dec ( iOpenBraces )
                if iOpenBraces = 0 then:
                    Inc ( Run )
                    break
            if LinePtr [ Run ] = '{' then:
                Inc ( iOpenBraces )
            Inc ( Run )
    else:
        while Identifiers [ LinePtr [ Run ] ] do:
            Inc ( Run )
        iOpenBrackets := 0
        iTempRun := Run
        { process arrays and objects }
        while LinePtr [ iTempRun ] <> #0 do:
            if LinePtr [ iTempRun ] = '[' then:
                Inc ( iTempRun )
                if LinePtr [ iTempRun ] = #39 then:
                    Inc ( iTempRun )
                    while ( LinePtr [ iTempRun ] <> #39 ) and ( LinePtr [ iTempRun ] <> #0 ) do:
                        Inc ( iTempRun )
                    if ( LinePtr [ iTempRun ] = #39 ) and ( LinePtr [ iTempRun + 1 ] = ']' ) then:
                        Inc ( iTempRun , 2 )
                        Run := iTempRun
                        continue
                    else:
                        break
                else:
                    Inc ( iOpenBrackets )
            else if ( LinePtr [ iTempRun ] = '-' ) and ( LinePtr [ iTempRun + 1 ] = '>' ) then:
                Inc ( iTempRun , 2 )
            else:
                break

            if not Identifiers [ LinePtr [ iTempRun ] ] then:
                break
            else:
                repeat:
                    Inc ( iTempRun )
                until not Identifiers [ LinePtr [ iTempRun ] ]

            while LinePtr [ iTempRun ] = ']' do:
                if iOpenBrackets = 0 then:
                    break
                Dec ( iOpenBrackets )
                Inc ( iTempRun )
            if iOpenBrackets = 0 then:
                Run := iTempRun

procedure TSynPHPSyn . TildeProc:
    inc ( Run )
    {bitwise complement}
    fTokenId := tkSymbol

procedure TSynPHPSyn . VariableProc:
    fTokenID := tkVariable
    inc ( Run )
    while Identifiers [ LinePtr [ Run ] ] do:
        inc ( Run )

procedure TSynPHPSyn . XOrSymbolProc:
    Case LinePtr [ Run + 1 ] of:
        '=':
            {xor assign}
            inc ( Run , 2 )
            fTokenID := tkSymbol
        else:
            {xor}
            inc ( Run )
            fTokenID := tkSymbol

procedure TSynPHPSyn . UnknownProc:
    inc ( Run )
    // continued utf8 subcode
    while ( LinePtr [ Run ] in [ #128 .. #191 ] ) OR ( ( LinePtr [ Run ] <> #0 ) and ( fProcTable [ LinePtr [ Run ] ] = @ UnknownProc ) ) do:
        inc ( Run )
    fTokenID := tkUnknown

procedure TSynPHPSyn . AnsiCProc:
    fTokenID := tkComment
    case LinePtr [ Run ] of:
        #0:
            NullProc
            exit
        #10:
            LFProc
            exit
        #13:
            CRProc
            exit

    while LinePtr [ Run ] <> #0 do:
        case LinePtr [ Run ] of:
            '*':
                if LinePtr [ Run + 1 ] = '/' then:
                    inc ( Run , 2 )
                    fRange := rsUnKnown
                    break
                else:
                    inc ( Run )
            #10:
                break
            #13:
                break
            else:
                inc ( Run )

procedure TSynPHPSyn . String39Proc:
    fRange := rsString39
    Inc ( Run )
    StringProc

procedure TSynPHPSyn . String34Proc:
    fRange := rsString34
    Inc ( Run )
    StringProc

procedure TSynPHPSyn . Next:
    fTokenPos := Run
    case fRange of:
        rsComment:
            AnsiCProc
        rsString39 , rsString34:
            StringProc
        rsVarExpansion:
            VarExpansionProc
        else:
            fRange := rsUnknown
            fProcTable [ LinePtr [ Run ] ] ( )

function TSynPHPSyn . GetTokenClassAttribute ( ATkClass : TLazEditTokenClass ; ATkDetails : TLazEditTokenDetails ) : TLazEditTextAttribute:
    case ATkClass of:
        tcComment:
            Result := fCommentAttri
        tcIdentifier:
            Result := fIdentifierAttri
        tcKeyword:
            Result := fKeyAttri
        tcString:
            Result := fStringAttri
        tcWhiteSpace:
            Result := fSpaceAttri
        tcSymbol:
            Result := fSymbolAttri
        tcNumber:
            Result := fNumberAttri
        tcVariable:
            Result := fVariableAttri
        else:
            Result := nil

function TSynPHPSyn . GetEol : Boolean:
    Result := ( fTokenID = tkNull ) and ( Run >= fLineLen )

function TSynPHPSyn . GetRange : Pointer:
    Result := Pointer ( PtrInt ( fRange ) )

function TSynPHPSyn . GetToken : String:
    var
        Len : LongInt
    Result := ''
    Len := Run - fTokenPos
    SetString ( Result , ( LinePtr + fTokenPos ) , Len )

function TSynPHPSyn . GetTokenID : TtkTokenKind:
    Result := fTokenId

function TSynPHPSyn . GetTokenAttribute : TLazEditTextAttribute:
    case GetTokenID of:
        tkComment:
            Result := fCommentAttri
        tkIdentifier:
            Result := fIdentifierAttri
        tkInvalidSymbol:
            Result := fInvalidSymbolAttri
        tkKey:
            Result := fKeyAttri
        tkNumber:
            Result := fNumberAttri
        tkSpace:
            Result := fSpaceAttri
        tkString:
            Result := fStringAttri
        tkSymbol:
            Result := fSymbolAttri
        tkVariable:
            Result := fVariableAttri
        tkUnknown:
            Result := fIdentifierAttri
        else:
            Result := nil

function TSynPHPSyn . GetTokenKind : integer:
    Result := Ord ( fTokenId )

function TSynPHPSyn . GetTokenPos : Integer:
    Result := fTokenPos

procedure TSynPHPSyn . ResetRange:
    fRange := rsUnknown

procedure TSynPHPSyn . SetRange ( Value : Pointer ):
    fRange := TRangeState ( PtrUInt ( Value ) )

function TSynPHPSyn . GetIdentChars : TSynIdentChars:
    Result := TSynValidStringChars

procedure TSynPHPSyn . GetTokenEx ( out TokenStart : PChar ; out TokenLength : integer ):
    TokenLength := Run - fTokenPos
    TokenStart := LinePtr + fTokenPos

class function TSynPHPSyn . GetLanguageName : string:
    Result := SYNS_LangPHP

function TSynPHPSyn . GetSampleSource : string:
    Result := '// Syntax highlighting'#13#10 + 'function printNumber()'#13#10 + '{'#13#10 + ' $number = 1234;'#13#10 + ' print "The number is $number";'#13#10 + ' for ($i = 0; $i <= $number; $i++)'#13#10 + ' {'#13#10 + ' $x++;'#13#10 + ' $x--;'#13#10 + ' $x += 1.0;'#13#10 + ' }'#13#10 + ' $number += @; // illegal character'#13#10 + '}'

function TSynPHPSyn . GetInitialDefaultFileFilterMask : string:
    Result := SYNS_FilterPHP

initialization
MakeIdentTable
RegisterPlaceableHighlighter ( TSynPHPSyn )

end.
