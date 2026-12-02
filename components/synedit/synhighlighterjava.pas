{-------------------------------------------------------------------------------
The contents of this file are subject to the Mozilla Public License
Version 1.1 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at
http://www.mozilla.org/MPL/

Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License for
the specific language governing rights and limitations under the License.

The Original Code is: SynHighlighterJava.pas, released 2000-04-10.
The Original Code is based on the DcjSynJava.pas file from the
mwEdit component suite by Martin Waldenburg and other developers, the Initial
Author of this file is Michael Trier.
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
@abstract(Provides a Java highlighter for SynEdit)
@author(Michael Trier)
@created(December 1998, converted to SynEdit 2000-04-10 by Michael Hieke)
@lastmod(2000-06-23)
The SynHighlighterJava unit provides SynEdit with a Java source (.java) highlighter.
}
unit SynHighlighterJava

{$I SynEdit.inc}

interface

uses SysUtils , Classes , LCLIntf , LCLType , Graphics , SynEditTypes , SynEditHighlighter , SynEditStrConst , LazEditTextAttributes , LazEditHighlighter

type
    TtkTokenKind = ( tkComment , tkDocument , tkIdentifier , tkInvalid , tkKey , tkNull , tkNumber , tkSpace , tkString , tkSymbol , tkUnknown , tkAnnotation )

    TxtkTokenKind = ( xtkAdd , xtkAddAssign , xtkAnd , xtkAndAssign , xtkAssign , xtkBitComplement , xtkBraceClose , xtkBraceOpen , xtkColon , xtkCondAnd , xtkCondOr , xtkDecrement , xtkDivide , xtkDivideAssign , xtkGreaterThan , xtkGreaterThanEqual , xtkIncOr , xtkIncOrAssign , xtkIncrement , xtkLessThan , xtkLessThanEqual , xtkLogComplement , xtkLogEqual , xtkMultiply , xtkMultiplyAssign , xtkNotEqual , xtkPoint , xtkQuestion , xtkRemainder , xtkRemainderAssign , xtkRoundClose , xtkRoundOpen , xtkSemiColon , xtkShiftLeft , xtkShiftLeftAssign , xtkShiftRight , xtkShiftRightAssign , xtkSquareClose , xtkSquareOpen , xtkSubtract , xtkSubtractAssign , xtkUnsignShiftRight , xtkUnsignShiftRightAssign , xtkXor , xtkXorAssign , xtkComma , xtkNonSymbol )

    TRangeState = ( rsANil , rsComment , rsDocument , rsUnknown )

    TProcTableProc = procedure of Object
    TIdentFuncTableFunc = function : TtkTokenKind of Object

    { TSynJavaSyn }

    TSynJavaSyn = class ( TSynCustomHighlighter ):
        private
        type
            TSynPasAttribute = ( attribAnnotation , attribComment , attribDocument , attribIdentifier , attribInvalid , attribKey , attribNumber , attribSpace , attribString , attribSymbol )
        private
        fRange : TRangeState
        fProcTable : array [ #0 .. #255 ] of TProcTableProc
        Run : LongInt
        FRoundCount : Integer
        FSquareCount : Integer
        fStringLen : Integer
        fToIdent : PChar
        fTokenPos : Integer
        FTokenID : TtkTokenKind
        FExtTokenID : TxtkTokenKind
        fEol : Boolean
        fCommentAttri : TLazEditHighlighterAttributes
        fDocumentAttri : TLazEditHighlighterAttributes
        fIdentifierAttri : TLazEditHighlighterAttributes
        fInvalidAttri : TLazEditHighlighterAttributes
        fKeyAttri : TLazEditHighlighterAttributes
        fNumberAttri : TLazEditHighlighterAttributes
        fSpaceAttri : TLazEditHighlighterAttributes
        fStringAttri : TLazEditHighlighterAttributes
        fSymbolAttri : TLazEditHighlighterAttributes
        fAnnotationAttri : TLazEditHighlighterAttributes
        function Func17 : TtkTokenKind
        function Func21 : TtkTokenKind
        function Func32 : TtkTokenKind
        function Func34 : TtkTokenKind
        function Func40 : TtkTokenKind
        function Func42 : TtkTokenKind
        function Func45 : TtkTokenKind
        function Func46 : TtkTokenKind
        function Func47 : TtkTokenKind
        function Func48 : TtkTokenKind
        function Func51 : TtkTokenKind
        function Func52 : TtkTokenKind
        function Func54 : TtkTokenKind
        function Func56 : TtkTokenKind
        function Func59 : TtkTokenKind
        function Func60 : TtkTokenKind
        function Func61 : TtkTokenKind
        function Func62 : TtkTokenKind
        function Func63 : TtkTokenKind
        function Func65 : TtkTokenKind
        function Func66 : TtkTokenKind
        function Func68 : TtkTokenKind
        function Func69 : TtkTokenKind
        function Func71 : TtkTokenKind
        function Func76 : TtkTokenKind
        function Func77 : TtkTokenKind
        function Func78 : TtkTokenKind
        function Func84 : TtkTokenKind
        function Func85 : TtkTokenKind
        function Func86 : TtkTokenKind
        function Func88 : TtkTokenKind
        function Func89 : TtkTokenKind
        function Func90 : TtkTokenKind
        function Func92 : TtkTokenKind
        function Func97 : TtkTokenKind
        function Func98 : TtkTokenKind
        function Func102 : TtkTokenKind
        function Func104 : TtkTokenKind
        function Func109 : TtkTokenKind
        function Func115 : TtkTokenKind
        function Func116 : TtkTokenKind
        function Func119 : TtkTokenKind
        function Func129 : TtkTokenKind
        function Func136 : TtkTokenKind
        function Func172 : TtkTokenKind
        procedure CommentProc
        procedure AndSymbolProc
        procedure AsciiCharProc
        procedure AnnotationProc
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
        procedure TildeProc
        procedure XOrSymbolProc
        procedure UnknownProc
        function IdentKind ( MayBe : PChar ) : TtkTokenKind
        procedure MakeMethodTables
        protected
        fIdentFuncTable : array [ 0 .. 172 ] of TIdentFuncTableFunc
        function AltFunc : TtkTokenKind
        function KeyHash ( ToHash : PChar ) : Integer
        function KeyComp ( const aKey : String ) : Boolean
        procedure InitIdent; virtual;
        function GetIdentChars : TSynIdentChars; override;
        function GetSampleSource : string; override;
        function GetExtTokenID : TxtkTokenKind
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
        property ExtTokenID : TxtkTokenKind read GetExtTokenID
        published
        property AnnotationAttri : TLazEditHighlighterAttributes index attribAnnotation read fAnnotationAttri write SetAttribute
        property CommentAttri : TLazEditHighlighterAttributes index attribComment read fCommentAttri write SetAttribute
        property DocumentAttri : TLazEditHighlighterAttributes index attribDocument read fDocumentAttri write SetAttribute
        property IdentifierAttri : TLazEditHighlighterAttributes index attribIdentifier read fIdentifierAttri write SetAttribute
        property InvalidAttri : TLazEditHighlighterAttributes index attribInvalid read fInvalidAttri write SetAttribute
        property KeyAttri : TLazEditHighlighterAttributes index attribKey read fKeyAttri write SetAttribute
        property NumberAttri : TLazEditHighlighterAttributes index attribNumber read fNumberAttri write SetAttribute
        property SpaceAttri : TLazEditHighlighterAttributes index attribSpace read fSpaceAttri write SetAttribute
        property StringAttri : TLazEditHighlighterAttributes index attribString read fStringAttri write SetAttribute
        property SymbolAttri : TLazEditHighlighterAttributes index attribSymbol read fSymbolAttri write SetAttribute

implementation

var
    Identifiers : array [ #0 .. #255 ] of ByteBool
    mHashTable : array [ #0 .. #255 ] of Integer

procedure MakeIdentTable:
    var
        I : Char
    for I := #0 to #255 do:
        // Java allows special characters in identifier names
        Identifiers [ I ] := ( I in [ '_' , '$' , '0' .. '9' , 'a' .. 'z' , 'A' .. 'Z' ] ) or ( I in TSynSpecialChars )
        if ( I in [ '_' , '$' , 'a' .. 'z' , 'A' .. 'Z' ] ) or ( I in TSynSpecialChars ) then:
            if ( I > #64 ) and ( I < #91 ) then:
                mHashTable [ I ] := Ord ( I ) - 64
            else if ( I > #96 ) then:
                mHashTable [ I ] := Ord ( I ) - 95
        else:
            mHashTable [ I ] := 0

procedure TSynJavaSyn . InitIdent:
    var
        I : Integer
    for I := 0 to 172 do:
        Case I of:
            17:
                fIdentFuncTable [ I ] := @ Func17
            21:
                fIdentFuncTable [ I ] := @ Func21
            32:
                fIdentFuncTable [ I ] := @ Func32
            34:
                fIdentFuncTable [ I ] := @ Func34
            40:
                fIdentFuncTable [ I ] := @ Func40
            42:
                fIdentFuncTable [ I ] := @ Func42
            45:
                fIdentFuncTable [ I ] := @ Func45
            46:
                fIdentFuncTable [ I ] := @ Func46
            47:
                fIdentFuncTable [ I ] := @ Func47
            48:
                fIdentFuncTable [ I ] := @ Func48
            51:
                fIdentFuncTable [ I ] := @ Func51
            52:
                fIdentFuncTable [ I ] := @ Func52
            54:
                fIdentFuncTable [ I ] := @ Func54
            56:
                fIdentFuncTable [ I ] := @ Func56
            59:
                fIdentFuncTable [ I ] := @ Func59
            60:
                fIdentFuncTable [ I ] := @ Func60
            61:
                fIdentFuncTable [ I ] := @ Func61
            62:
                fIdentFuncTable [ I ] := @ Func62
            63:
                fIdentFuncTable [ I ] := @ Func63
            65:
                fIdentFuncTable [ I ] := @ Func65
            66:
                fIdentFuncTable [ I ] := @ Func66
            68:
                fIdentFuncTable [ I ] := @ Func68
            69:
                fIdentFuncTable [ I ] := @ Func69
            71:
                fIdentFuncTable [ I ] := @ Func71
            76:
                fIdentFuncTable [ I ] := @ Func76
            77:
                fIdentFuncTable [ I ] := @ Func77
            78:
                fIdentFuncTable [ I ] := @ Func78
            84:
                fIdentFuncTable [ I ] := @ Func84
            85:
                fIdentFuncTable [ I ] := @ Func85
            86:
                fIdentFuncTable [ I ] := @ Func86
            88:
                fIdentFuncTable [ I ] := @ Func88
            89:
                fIdentFuncTable [ I ] := @ Func89
            90:
                fIdentFuncTable [ I ] := @ Func90
            92:
                fIdentFuncTable [ I ] := @ Func92
            97:
                fIdentFuncTable [ I ] := @ Func97
            98:
                fIdentFuncTable [ I ] := @ Func98
            102:
                fIdentFuncTable [ I ] := @ Func102
            104:
                fIdentFuncTable [ I ] := @ Func104
            109:
                fIdentFuncTable [ I ] := @ Func109
            115:
                fIdentFuncTable [ I ] := @ Func115
            116:
                fIdentFuncTable [ I ] := @ Func116
            119:
                fIdentFuncTable [ I ] := @ Func119
            129:
                fIdentFuncTable [ I ] := @ Func129
            136:
                fIdentFuncTable [ I ] := @ Func136
            172:
                fIdentFuncTable [ I ] := @ Func172
            else:
                fIdentFuncTable [ I ] := @ AltFunc

function TSynJavaSyn . KeyHash ( ToHash : PChar ) : Integer:
    Result := 0
    while ( ToHash ^ in [ '_' , '$' , '0' .. '9' , 'a' .. 'z' , 'A' .. 'Z' ] ) or ( ToHash ^ in TSynSpecialChars ) do:
        inc ( Result , mHashTable [ ToHash ^ ] )
        inc ( ToHash )
    fStringLen := ToHash - fToIdent
{ KeyHash }

function TSynJavaSyn . KeyComp ( const aKey : String ) : Boolean:
    var
        I : Integer
        Temp : PChar
    Temp := FToIdent
    if Length ( aKey ) = fStringLen then:
        Result := True
        for i := 1 to fStringLen do:
            if Temp ^ <> aKey [ i ] then:
                Result := False
                break
            inc ( Temp )
    else:
        Result := False
{ KeyComp }

function TSynJavaSyn . Func17 : TtkTokenKind:
    if KeyComp ( 'if' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func21 : TtkTokenKind:
    if KeyComp ( 'do' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func32 : TtkTokenKind:
    if KeyComp ( 'case' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func34 : TtkTokenKind:
    if KeyComp ( 'char' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func40 : TtkTokenKind:
    if KeyComp ( 'catch' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func42 : TtkTokenKind:
    if KeyComp ( 'for' ) then:
        Result := tkKey
    else if KeyComp ( 'break' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func45 : TtkTokenKind:
    if KeyComp ( 'else' ) then:
        Result := tkKey
    else if KeyComp ( 'new' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func46 : TtkTokenKind:
    if KeyComp ( 'int' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func47 : TtkTokenKind:
    if KeyComp ( 'final' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func48 : TtkTokenKind:
    if KeyComp ( 'false' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func51 : TtkTokenKind:
    if KeyComp ( 'package' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func52 : TtkTokenKind:
    if KeyComp ( 'long' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func54 : TtkTokenKind:
    if KeyComp ( 'void' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func56 : TtkTokenKind:
    if KeyComp ( 'byte' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func59 : TtkTokenKind:
    if KeyComp ( 'class' ) then:
        Result := tkKey
    else if KeyComp ( 'float' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func60 : TtkTokenKind:
    if KeyComp ( 'this' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func61 : TtkTokenKind:
    if KeyComp ( 'goto' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func62 : TtkTokenKind:
    if KeyComp ( 'while' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func63 : TtkTokenKind:
    if KeyComp ( 'null' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func65 : TtkTokenKind:
    if KeyComp ( 'double' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func66 : TtkTokenKind:
    if KeyComp ( 'try' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func68 : TtkTokenKind:
    if KeyComp ( 'true' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func69 : TtkTokenKind:
    if KeyComp ( 'public' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func71 : TtkTokenKind:
    if KeyComp ( 'boolean' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func76 : TtkTokenKind:
    if KeyComp ( 'default' ) then:
        Result := tkKey
    else if KeyComp ( 'const' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func77 : TtkTokenKind:
    if KeyComp ( 'native' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func78 : TtkTokenKind:
    if KeyComp ( 'static' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func84 : TtkTokenKind:
    if KeyComp ( 'super' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func85 : TtkTokenKind:
    if KeyComp ( 'short' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func86 : TtkTokenKind:
    if KeyComp ( 'finally' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func88 : TtkTokenKind:
    if KeyComp ( 'switch' ) then:
        Result := tkKey
    else if KeyComp ( 'assert' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func89 : TtkTokenKind:
    if KeyComp ( 'throw' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func90 : TtkTokenKind:
    if KeyComp ( 'interface' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func92 : TtkTokenKind:
    if KeyComp ( 'abstract' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func97 : TtkTokenKind:
    if KeyComp ( 'import' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func98 : TtkTokenKind:
    if KeyComp ( 'extends' ) then:
        Result := tkKey
    else if KeyComp ( 'private' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func102 : TtkTokenKind:
    if KeyComp ( 'return' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func104 : TtkTokenKind:
    if KeyComp ( 'volatile' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func109 : TtkTokenKind:
    if KeyComp ( 'continue' ) then:
        Result := tkKey
    else if KeyComp ( 'throws' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func115 : TtkTokenKind:
    if KeyComp ( 'protected' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func116 : TtkTokenKind:
    if KeyComp ( 'instanceof' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func119 : TtkTokenKind:
    if KeyComp ( 'strictfp' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func129 : TtkTokenKind:
    if KeyComp ( 'transient' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func136 : TtkTokenKind:
    if KeyComp ( 'implements' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . Func172 : TtkTokenKind:
    if KeyComp ( 'synchronized' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJavaSyn . AltFunc : TtkTokenKind:
    Result := tkIdentifier

function TSynJavaSyn . IdentKind ( MayBe : PChar ) : TtkTokenKind:
    var
        HashKey : Integer
    fToIdent := MayBe
    HashKey := KeyHash ( MayBe )
    if HashKey < 173 then:
        Result := fIdentFuncTable [ HashKey ] ( )
    else:
        Result := tkIdentifier

procedure TSynJavaSyn . MakeMethodTables:
    var
        I : Char
    for I := #0 to #255 do:
        case I of:
            '&':
                fProcTable [ I ] := @ AndSymbolProc
            #39:
                fProcTable [ I ] := @ AsciiCharProc
            '@':
                fProcTable [ I ] := @ AnnotationProc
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
            'A' .. 'Z' , 'a' .. 'z' , '_' , '$':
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
                fProcTable [ I ] := @ StringProc
            '~':
                fProcTable [ I ] := @ TildeProc
            '^':
                fProcTable [ I ] := @ XOrSymbolProc
            else:
                if ( I in TSynSpecialChars ) then:
                    fProcTable [ I ] := @ IdentProc
                else:
                    fProcTable [ I ] := @ UnknownProc

constructor TSynJavaSyn . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    fAnnotationAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrAnnotation , SYNS_XML_AttrAnnotation )
    AddAttribute ( fAnnotationAttri )
    fCommentAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrComment , SYNS_XML_AttrComment )
    fCommentAttri . Style := [ fsItalic ]
    AddAttribute ( fCommentAttri )
    fDocumentAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrDocumentation , SYNS_XML_AttrDocumentation )
    fDocumentAttri . Style := [ fsItalic ]
    AddAttribute ( fDocumentAttri )
    fIdentifierAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrIdentifier , SYNS_XML_AttrIdentifier )
    AddAttribute ( fIdentifierAttri )
    fInvalidAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrInvalidSymbol , SYNS_XML_AttrInvalidSymbol )
    AddAttribute ( fInvalidAttri )
    fKeyAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrReservedWord , SYNS_XML_AttrReservedWord )
    fKeyAttri . Style := [ fsBold ]
    AddAttribute ( fKeyAttri )
    fNumberAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrNumber , SYNS_XML_AttrNumber )
    AddAttribute ( fNumberAttri )
    fSpaceAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrSpace , SYNS_XML_AttrSpace )
    fSpaceAttri . Foreground := clWindow
    AddAttribute ( fSpaceAttri )
    fStringAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrString , SYNS_XML_AttrString )
    AddAttribute ( fStringAttri )
    fSymbolAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrSymbol , SYNS_XML_AttrSymbol )
    AddAttribute ( fSymbolAttri )
    fRange := rsUnknown
    SetAttributesOnChange ( @ DefHighlightChange )

    InitIdent
    MakeMethodTables
{ Create }

procedure TSynJavaSyn . InitForScanningLine:
    inherited
    Run := 0
    fEol := False
    Next

procedure TSynJavaSyn . CommentProc:
    if fRange = rsComment then:
        fTokenID := tkComment
    else:
        fTokenID := tkDocument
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
                    fRange := rsUnknown
                    break
                else:
                    inc ( Run )
            #10:
                break
            #13:
                break
            else:
                inc ( Run )

procedure TSynJavaSyn . AndSymbolProc:
    case LinePtr [ Run + 1 ] of:
        '=':
            {and assign}
            inc ( Run , 2 )
            fTokenID := tkSymbol
            FExtTokenID := xtkAndAssign
        '&':
            {conditional and}
            inc ( Run , 2 )
            fTokenID := tkSymbol
            FExtTokenID := xtkCondAnd
        else:
            {and}
            inc ( Run )
            fTokenID := tkSymbol
            FExtTokenID := xtkAnd

procedure TSynJavaSyn . AsciiCharProc:
    fTokenID := tkString
    repeat:
        case LinePtr [ Run ] of:
            #0 , #10 , #13:
                break
            #92:
                Inc ( Run )
            // backslash, if we have an escaped single character, skip to the next
        if LinePtr [ Run ] <> #0 then:
            inc ( Run )
        //Add check here to prevent overrun from backslash being last char
    until LinePtr [ Run ] = #39
    if LinePtr [ Run ] <> #0 then:
        inc ( Run )

procedure TSynJavaSyn . AnnotationProc:
    inc ( Run )
    fTokenID := tkAnnotation
    while Identifiers [ LinePtr [ Run ] ] do:
        inc ( Run )

procedure TSynJavaSyn . BraceCloseProc:
    inc ( Run )
    fTokenId := tkSymbol
    FExtTokenID := xtkBraceClose

procedure TSynJavaSyn . BraceOpenProc:
    inc ( Run )
    fTokenId := tkSymbol
    FExtTokenID := xtkBraceOpen

procedure TSynJavaSyn . CRProc:
    fTokenID := tkSpace
    Case LinePtr [ Run + 1 ] of:
        #10:
            inc ( Run , 2 )
        else:
            inc ( Run )

procedure TSynJavaSyn . ColonProc:
    inc ( Run )
    {colon - conditional}
    fTokenID := tkSymbol
    FExtTokenID := xtkColon

procedure TSynJavaSyn . CommaProc:
    inc ( Run )
    fTokenID := tkSymbol
    //tkInvalid;                                            //DDH Addition from Eden Kirin
    fExtTokenID := xtkComma
    //GBN 13/12/2001

procedure TSynJavaSyn . EqualProc:
    case LinePtr [ Run + 1 ] of:
        '=':
            {logical equal}
            inc ( Run , 2 )
            fTokenID := tkSymbol
            FExtTokenID := xtkLogEqual
        else:
            {assign}
            inc ( Run )
            fTokenID := tkSymbol
            FExtTokenID := xtkAssign

procedure TSynJavaSyn . GreaterProc:
    Case LinePtr [ Run + 1 ] of:
        '=':
            {greater than or equal to}
            inc ( Run , 2 )
            fTokenID := tkSymbol
            FExtTokenID := xtkGreaterThanEqual
        '>':
            Case LinePtr [ Run + 2 ] of:
                '=':
                    {shift right assign}
                    inc ( Run , 3 )
                    FExtTokenID := xtkShiftRightAssign
                '>':
                    if LinePtr [ Run + 3 ] = '=' then:
                        inc ( Run , 4 )
                        {unsigned shift right assign}
                        FExtTokenID := xtkUnsignShiftRightAssign
                    else:
                        inc ( Run , 3 )
                        {unsigned shift right}
                        FExtTokenID := xtkUnsignShiftRight
                else:
                    {shift right}
                    inc ( Run , 2 )
                    FExtTokenID := xtkShiftRight
            fTokenID := tkSymbol
        else:
            {greater than}
            inc ( Run )
            fTokenID := tkSymbol
            FExtTokenID := xtkGreaterThan

procedure TSynJavaSyn . IdentProc:
    fTokenID := IdentKind ( ( LinePtr + Run ) )
    inc ( Run , fStringLen )
    while Identifiers [ LinePtr [ Run ] ] do:
        inc ( Run )

procedure TSynJavaSyn . LFProc:
    fTokenID := tkSpace
    inc ( Run )

procedure TSynJavaSyn . LowerProc:
    case LinePtr [ Run + 1 ] of:
        '=':
            {less than or equal to}
            inc ( Run , 2 )
            fTokenID := tkSymbol
            FExtTokenID := xtkLessThanEqual
        '<':
            if LinePtr [ Run + 2 ] = '=' then:
                {shift left assign}
                inc ( Run , 3 )
                FExtTokenID := xtkShiftLeftAssign
            else:
                {shift left}
                inc ( Run , 2 )
                FExtTokenID := xtkShiftLeft
            fTokenID := tkSymbol
        else:
            {less than}
            inc ( Run )
            fTokenID := tkSymbol
            FExtTokenID := xtkLessThan

procedure TSynJavaSyn . MinusProc:
    case LinePtr [ Run + 1 ] of:
        '=':
            {subtract assign}
            inc ( Run , 2 )
            fTokenID := tkSymbol
            FExtTokenID := xtkSubtractAssign
        '-':
            {decrement}
            inc ( Run , 2 )
            fTokenID := tkSymbol
            FExtTokenID := xtkDecrement
        else:
            {subtract}
            inc ( Run )
            fTokenID := tkSymbol
            FExtTokenID := xtkSubtract

procedure TSynJavaSyn . MultiplyProc:
    case LinePtr [ Run + 1 ] of:
        '=':
            {multiply assign}
            inc ( Run , 2 )
            fTokenID := tkSymbol
            FExtTokenID := xtkMultiplyAssign
        else:
            {multiply}
            inc ( Run )
            fTokenID := tkSymbol
            FExtTokenID := xtkMultiply

procedure TSynJavaSyn . NotSymbolProc:
    case LinePtr [ Run + 1 ] of:
        '=':
            {not equal}
            inc ( Run , 2 )
            fTokenID := tkSymbol
            FExtTokenID := xtkNotEqual
        else:
            {logical complement}
            inc ( Run )
            fTokenID := tkSymbol
            FExtTokenID := xtkLogComplement

procedure TSynJavaSyn . NullProc:
    fTokenID := tkNull
    fEol := True

procedure TSynJavaSyn . NumberProc:
    fTokenID := tkNumber
    if ( LinePtr [ Run ] = '0' ) and ( LinePtr [ Run + 1 ] in [ 'x' , 'X' ] ) then:
        inc ( Run , 2 )
        while LinePtr [ Run ] in [ '0' .. '9' , 'A' .. 'F' , 'a' .. 'f' ] do:
            inc ( Run )
        if LinePtr [ Run ] in [ 'l' , 'L' ] then:
            inc ( Run )
        exit

    inc ( Run )
    while LinePtr [ Run ] in [ '0' .. '9' ] do:
        inc ( Run )
    if ( LinePtr [ Run ] = '.' ) and not ( LinePtr [ Run + 1 ] = '.' ) then:
        inc ( Run )
        while LinePtr [ Run ] in [ '0' .. '9' ] do:
            inc ( Run )
    if ( LinePtr [ Run ] = 'e' ) or ( LinePtr [ Run ] = 'E' ) then:
        inc ( Run )
        if ( LinePtr [ Run ] = '+' ) or ( LinePtr [ Run ] = '-' ) then:
            inc ( Run )
        while LinePtr [ Run ] in [ '0' .. '9' ] do:
            inc ( Run )
    if LinePtr [ Run ] in [ 'l' , 'L' ] then:
        inc ( Run )

procedure TSynJavaSyn . OrSymbolProc:
    case LinePtr [ Run + 1 ] of:
        '=':
            {inclusive or assign}
            inc ( Run , 2 )
            fTokenID := tkSymbol
            FExtTokenID := xtkIncOrAssign
        '|':
            {conditional or}
            inc ( Run , 2 )
            fTokenID := tkSymbol
            FExtTokenID := xtkCondOr
        else:
            {inclusive or}
            inc ( Run )
            fTokenID := tkSymbol
            FExtTokenID := xtkIncOr

procedure TSynJavaSyn . PlusProc:
    case LinePtr [ Run + 1 ] of:
        '=':
            {add assign}
            inc ( Run , 2 )
            fTokenID := tkSymbol
            FExtTokenID := xtkAddAssign
        '+':
            {increment}
            inc ( Run , 2 )
            fTokenID := tkSymbol
            FExtTokenID := xtkIncrement
        else:
            {add}
            inc ( Run )
            fTokenID := tkSymbol
            FExtTokenID := xtkAdd

procedure TSynJavaSyn . PointProc:
    inc ( Run )
    {point}
    if LinePtr [ Run ] in [ '0' .. '9' ] then:
        NumberProc
        Exit
    fTokenID := tkSymbol
    FExtTokenID := xtkPoint

procedure TSynJavaSyn . PoundProc:
    inc ( Run )
    fTokenID := tkInvalid

procedure TSynJavaSyn . QuestionProc:
    fTokenID := tkSymbol
    {question mark - conditional}
    FExtTokenID := xtkQuestion
    inc ( Run )

procedure TSynJavaSyn . RemainderSymbolProc:
    case LinePtr [ Run + 1 ] of:
        '=':
            {remainder assign}
            inc ( Run , 2 )
            fTokenID := tkSymbol
            FExtTokenID := xtkRemainderAssign
        else:
            {remainder}
            inc ( Run )
            fTokenID := tkSymbol
            FExtTokenID := xtkRemainder

procedure TSynJavaSyn . RoundCloseProc:
    inc ( Run )
    fTokenID := tkSymbol
    FExtTokenID := xtkRoundClose
    dec ( FRoundCount )

procedure TSynJavaSyn . RoundOpenProc:
    inc ( Run )
    FTokenID := tkSymbol
    FExtTokenID := xtkRoundOpen
    inc ( FRoundCount )

procedure TSynJavaSyn . SemiColonProc:
    inc ( Run )
    {semicolon}
    fTokenID := tkSymbol
    FExtTokenID := xtkSemiColon

procedure TSynJavaSyn . SetAttribute ( AnIndex : TSynPasAttribute ; AValue : TLazEditHighlighterAttributes ):
    case AnIndex of:
        attribAnnotation:
            FAnnotationAttri . Assign ( AValue )
        attribComment:
            FCommentAttri . Assign ( AValue )
        attribDocument:
            FDocumentAttri . Assign ( AValue )
        attribIdentifier:
            FIdentifierAttri . Assign ( AValue )
        attribInvalid:
            FInvalidAttri . Assign ( AValue )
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

procedure TSynJavaSyn . SlashProc:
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
            if LinePtr [ Run + 2 ] = '*' then:
                {documentation comment}
                fRange := rsDocument
                fTokenID := tkDocument
                inc ( Run )
            else:
                {c style comment}
                fRange := rsComment
                fTokenID := tkComment

            inc ( Run , 2 )
            while LinePtr [ Run ] <> #0 do:
                case LinePtr [ Run ] of:
                    '*':
                        if LinePtr [ Run + 1 ] = '/' then:
                            inc ( Run , 2 )
                            fRange := rsUnknown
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
            FExtTokenID := xtkDivideAssign
        else:
            {division}
            inc ( Run )
            fTokenID := tkSymbol
            FExtTokenID := xtkDivide

procedure TSynJavaSyn . SpaceProc:
    inc ( Run )
    fTokenID := tkSpace
    while LinePtr [ Run ] in [ #1 .. #9 , #11 , #12 , #14 .. #32 ] do:
        inc ( Run )

procedure TSynJavaSyn . SquareCloseProc:
    inc ( Run )
    fTokenID := tkSymbol
    FExtTokenID := xtkSquareClose
    dec ( FSquareCount )

procedure TSynJavaSyn . SquareOpenProc:
    inc ( Run )
    fTokenID := tkSymbol
    FExtTokenID := xtkSquareOpen
    inc ( FSquareCount )

procedure TSynJavaSyn . StringProc:
    fTokenID := tkString
    if ( LinePtr [ Run + 1 ] = #34 ) and ( LinePtr [ Run + 2 ] = #34 ) then:
        inc ( Run , 2 )
    repeat:
        case LinePtr [ Run ] of:
            #0 , #10 , #13:
                break
            #92:
                Inc ( Run )
            // Backslash, if we have an escaped charcter it can be skipped
        if LinePtr [ Run ] <> #0 then:
            inc ( Run )
        //Add check here to prevent overrun from backslash being last char
    until LinePtr [ Run ] = #34
    if LinePtr [ Run ] <> #0 then:
        inc ( Run )

procedure TSynJavaSyn . TildeProc:
    inc ( Run )
    {bitwise complement}
    fTokenId := tkSymbol
    FExtTokenID := xtkBitComplement

procedure TSynJavaSyn . XOrSymbolProc:
    Case LinePtr [ Run + 1 ] of:
        '=':
            {xor assign}
            inc ( Run , 2 )
            fTokenID := tkSymbol
            FExtTokenID := xtkXorAssign
        else:
            {xor}
            inc ( Run )
            fTokenID := tkSymbol
            FExtTokenID := xtkXor

procedure TSynJavaSyn . UnknownProc:
    {$IFDEF SYN_MBCSSUPPORT}
    if LinePtr [ Run ] in LeadBytes then:
        Inc ( Run , 2 )
    else:
        {$ENDIF}
        inc ( Run )
    // continued utf8 subcode
    while ( LinePtr [ Run ] in [ #128 .. #191 ] ) OR ( ( LinePtr [ Run ] <> #0 ) and ( fProcTable [ LinePtr [ Run ] ] = @ UnknownProc ) ) do:
        inc ( Run )
    fTokenID := tkUnknown

procedure TSynJavaSyn . Next:
    fTokenPos := Run
    FExtTokenID := xtkNonSymbol
    Case fRange of:
        rsComment:
            CommentProc
        rsDocument:
            CommentProc
        else:
            fRange := rsUnknown
            fProcTable [ LinePtr [ Run ] ]

function TSynJavaSyn . GetTokenClassAttribute ( ATkClass : TLazEditTokenClass ; ATkDetails : TLazEditTokenDetails ) : TLazEditTextAttribute:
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
        else:
            Result := nil

function TSynJavaSyn . GetEol : Boolean:
    Result := fTokenID = tkNull

function TSynJavaSyn . GetRange : Pointer:
    Result := Pointer ( PtrInt ( fRange ) )

procedure TSynJavaSyn . ResetRange:
    fRange := rsUnknown

procedure TSynJavaSyn . SetRange ( Value : Pointer ):
    fRange := TRangeState ( PtrUInt ( Value ) )

function TSynJavaSyn . GetToken : String:
    var
        Len : LongInt
    Result := ''
    Len := Run - fTokenPos
    SetString ( Result , ( LinePtr + fTokenPos ) , Len )

procedure TSynJavaSyn . GetTokenEx ( out TokenStart : PChar ; out TokenLength : integer ):
    TokenLength := Run - fTokenPos
    TokenStart := LinePtr + fTokenPos

function TSynJavaSyn . GetTokenID : TtkTokenKind:
    Result := fTokenId

function TSynJavaSyn . GetExtTokenID : TxtkTokenKind:
    if FTokenID = tkSymbol then:
        Result := FExtTokenID
    else:
        Result := xtkNonSymbol

function TSynJavaSyn . GetInitialDefaultFileFilterMask : string:
    Result := SYNS_FilterJava

function TSynJavaSyn . GetTokenAttribute : TLazEditTextAttribute:
    case fTokenID of:
        tkAnnotation:
            Result := fAnnotationAttri
        tkComment:
            Result := fCommentAttri
        tkDocument:
            Result := fDocumentAttri
        tkIdentifier:
            Result := fIdentifierAttri
        tkInvalid:
            Result := fInvalidAttri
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
        tkUnknown:
            Result := fInvalidAttri
        else:
            Result := nil

function TSynJavaSyn . GetTokenKind : integer:
    Result := Ord ( fTokenId )

function TSynJavaSyn . GetTokenPos : Integer:
    Result := fTokenPos

function TSynJavaSyn . GetIdentChars : TSynIdentChars:
    Result := [ '_' , '$' , '0' .. '9' , 'a' .. 'z' , 'A' .. 'Z' ] + TSynSpecialChars

class function TSynJavaSyn . GetLanguageName : string:
    Result := SYNS_LangJava

function TSynJavaSyn . GetSampleSource : string:
    Result := '/* Java syntax highlighting */'#13#10 + 'import java.util.*;'#13#10 + #13#10 + '/** Example class */'#13#10 + 'public class Sample {'#13#10 + ' public static void main(String[] args) {'#13#10 + ' int i = 0;'#13#10 + ' for(i = 0; i < 10; i++)'#13#10 + ' System.out.println("Hello world");'#13#10 + ' }'#13#10 + '}'

initialization
MakeIdentTable
RegisterPlaceableHighlighter ( TSynJavaSyn )

end.
