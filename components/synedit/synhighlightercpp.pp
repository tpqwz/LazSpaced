{-------------------------------------------------------------------------------
The contents of this file are subject to the Mozilla Public License
Version 1.1 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at
http://www.mozilla.org/MPL/

Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License for
the specific language governing rights and limitations under the License.

The Original Code is: SynHighlighterCpp.pas, released 2000-04-10.
The Original Code is based on the dcjCppSyn.pas file from the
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
  - strings on multiple lines are not supported 
-------------------------------------------------------------------------------}
{
@abstract(Provides a C++ syntax highlighter for SynEdit)
@author(Michael Trier)
@created(1998)
@lastmod(2000-05-05)
The SynHighlighterCpp unit provides SynEdit with a C++ syntax highlighter.
Thanks to Martin Waldenburg.
}
unit SynHighlighterCpp

{$I synedit.inc}

interface

uses SysUtils , LCLIntf , Classes , Registry , Controls , Graphics , SynEditTypes , SynEditHighlighter , SynEditStrConst , LazEditTextAttributes , LazEditHighlighter

type
    TtkTokenKind = ( tkAsm , tkComment , tkDirective , tkIdentifier , tkKey , tkNull , tkNumber , tkSpace , tkString , tkSymbol , tkUnknown )

    TxtkTokenKind = ( xtkAdd , xtkAddAssign , xtkAnd , xtkAndAssign , xtkArrow , xtkAssign , xtkBitComplement , xtkBraceClose , xtkBraceOpen , xtkColon , xtkComma , xtkDecrement , xtkDivide , xtkDivideAssign , xtkEllipse , xtkGreaterThan , xtkGreaterThanEqual , xtkIncOr , xtkIncOrAssign , xtkIncrement , xtkLessThan , xtkLessThanEqual , xtkLogAnd , xtkLogComplement , xtkLogEqual , xtkLogOr , xtkMod , xtkModAssign , xtkMultiplyAssign , xtkNotEqual , xtkPoint , xtkQuestion , xtkRoundClose , xtkRoundOpen , xtkScopeResolution , xtkSemiColon , xtkShiftLeft , xtkShiftLeftAssign , xtkShiftRight , xtkShiftRightAssign , xtkSquareClose , xtkSquareOpen , xtkStar , xtkSubtract , xtkSubtractAssign , xtkXor , xtkXorAssign )

    {rsString34, rsString39,}
    TRangeState = ( rsUnknown , rsAnsiC , rsAnsiCAsm , rsAnsiCAsmBlock , rsAsm , rsAsmBlock , rsDirective , rsDirectiveComment , rsAsmBlockString , rsAsmString , rsDirectiveString , rsString )

const
    // map the range into a stringtype range (comments are never mapped into string)
    // keep the range, if it already is a string-range
    SynCppRangeToStringRange : Array [ TRangeState ] of TRangeState = ( rsString , rsString , rsString , rsString , rsAsmString , rsAsmBlockString , rsDirectiveString , rsString , rsAsmBlockString , rsAsmString , rsDirectiveString , rsString )
    // map the string-range back into the correct range
    // non string ranges are kept as they were
    SynCppStringRangeToRange : Array [ TRangeState ] of TRangeState = ( rsUnknown , rsAnsiC , rsAnsiCAsm , rsAnsiCAsmBlock , rsAsm , rsAsmBlock , rsDirective , rsDirectiveComment , rsAsmBlock , rsAsm , rsDirective , rsUnknown )

type

    TProcTableProc = procedure of object

    PIdentFuncTableFunc = ^ TIdentFuncTableFunc
    TIdentFuncTableFunc = function : TtkTokenKind of object

    { TSynCppSyn }

    TSynCppSyn = class ( TSynCustomHighlighter ):
        private
        type
            TSynPasAttribute = ( attribAsm , attribComment , attribDirec , attribIdentifier , attribInvalid , attribKey , attribNumber , attribSpace , attribString , attribSymbol )
        private
        fAsmStart : Boolean
        fRange : TRangeState
        fProcTable : array [ #0 .. #255 ] of TProcTableProc
        Run : LongInt
        fStringLen : Integer
        fToIdent : PChar
        fTokenPos : Integer
        FTokenID : TtkTokenKind
        FExtTokenID : TxtkTokenKind
        fIdentFuncTable : array [ 0 .. 206 ] of TIdentFuncTableFunc
        fAsmAttri : TLazEditHighlighterAttributes
        fCommentAttri : TLazEditHighlighterAttributes
        fDirecAttri : TLazEditHighlighterAttributes
        fIdentifierAttri : TLazEditHighlighterAttributes
        fInvalidAttri : TLazEditHighlighterAttributes
        fKeyAttri : TLazEditHighlighterAttributes
        fNumberAttri : TLazEditHighlighterAttributes
        fSpaceAttri : TLazEditHighlighterAttributes
        fStringAttri : TLazEditHighlighterAttributes
        fSymbolAttri : TLazEditHighlighterAttributes
        function KeyHash ( ToHash : PChar ) : Integer
        function KeyComp ( const aKey : String ) : Boolean
        function Func17 : TtkTokenKind
        function Func21 : TtkTokenKind
        function Func32 : TtkTokenKind
        function Func34 : TtkTokenKind
        function Func36 : TtkTokenKind
        function Func40 : TtkTokenKind
        function Func42 : TtkTokenKind
        function Func45 : TtkTokenKind
        function Func46 : TtkTokenKind
        function Func48 : TtkTokenKind
        function Func52 : TtkTokenKind
        function Func54 : TtkTokenKind
        function Func57 : TtkTokenKind
        function Func58 : TtkTokenKind
        function Func59 : TtkTokenKind
        function Func60 : TtkTokenKind
        function Func61 : TtkTokenKind
        function Func62 : TtkTokenKind
        function Func64 : TtkTokenKind
        function Func65 : TtkTokenKind
        function Func66 : TtkTokenKind
        function Func67 : TtkTokenKind
        function Func68 : TtkTokenKind
        function Func69 : TtkTokenKind
        function Func71 : TtkTokenKind
        function Func74 : TtkTokenKind
        function Func75 : TtkTokenKind
        function Func76 : TtkTokenKind
        function Func78 : TtkTokenKind
        function Func79 : TtkTokenKind
        function Func81 : TtkTokenKind
        function Func82 : TtkTokenKind
        function Func85 : TtkTokenKind
        function Func86 : TtkTokenKind
        function Func88 : TtkTokenKind
        function Func89 : TtkTokenKind
        function Func92 : TtkTokenKind
        function Func97 : TtkTokenKind
        function Func98 : TtkTokenKind
        function Func100 : TtkTokenKind
        function Func101 : TtkTokenKind
        function Func102 : TtkTokenKind
        function Func104 : TtkTokenKind
        function Func105 : TtkTokenKind
        function Func106 : TtkTokenKind
        function Func107 : TtkTokenKind
        function Func109 : TtkTokenKind
        function Func110 : TtkTokenKind
        function Func115 : TtkTokenKind
        function Func116 : TtkTokenKind
        function Func121 : TtkTokenKind
        function Func123 : TtkTokenKind
        function Func125 : TtkTokenKind
        function Func141 : TtkTokenKind
        function Func206 : TtkTokenKind
        procedure AnsiCProc
        procedure AndSymbolProc
        procedure AsciiCharProc
        procedure AtSymbolProc
        procedure BraceCloseProc
        procedure BraceOpenProc
        procedure CRProc
        procedure ColonProc
        procedure CommaProc
        procedure DirectiveProc
        procedure EqualProc
        procedure GreaterProc
        procedure IdentProc
        procedure LFProc
        procedure LowerProc
        procedure MinusProc
        procedure ModSymbolProc
        procedure NotSymbolProc
        procedure NullProc
        procedure NumberProc
        procedure OrSymbolProc
        procedure PlusProc
        procedure PointProc
        procedure QuestionProc
        procedure RoundCloseProc
        procedure RoundOpenProc
        procedure SemiColonProc
        procedure SetAttribute ( AnIndex : TSynPasAttribute ; AValue : TLazEditHighlighterAttributes )
        procedure SlashProc
        procedure SpaceProc
        procedure SquareCloseProc
        procedure SquareOpenProc
        procedure StarProc
        procedure StringProc
        procedure TildeProc
        procedure XOrSymbolProc
        procedure UnknownProc
        function AltFunc : TtkTokenKind
        procedure InitIdent
        function IdentKind ( MayBe : PChar ) : TtkTokenKind
        procedure MakeMethodTables
        protected
        function GetIdentChars : TSynIdentChars; override;
        function GetExtTokenID : TxtkTokenKind
        function GetInitialDefaultFileFilterMask : string; override;
        public
        class function GetCapabilities : TSynHighlighterCapabilities; override;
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
        function UseUserSettings ( settingIndex : integer ) : boolean; override;
        procedure EnumUserSettings ( settings : TStrings ); override;
        property ExtTokenID : TxtkTokenKind read GetExtTokenID
        published
        property AsmAttri : TLazEditHighlighterAttributes index attribAsm read fAsmAttri write SetAttribute
        property CommentAttri : TLazEditHighlighterAttributes index attribComment read fCommentAttri write SetAttribute
        property DirecAttri : TLazEditHighlighterAttributes index attribDirec read fDirecAttri write SetAttribute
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
        Case I of:
            '_' , '0' .. '9' , 'a' .. 'z' , 'A' .. 'Z':
                Identifiers [ I ] := True
            else:
                Identifiers [ I ] := False
        Case I in [ 'a' .. 'z' , 'A' .. 'Z' ] of:
            { Bug fix: mHashTable['_'] was uninitialised. [Kit] }
            True:
                if ( I > #64 ) and ( I < #91 ) then:
                    mHashTable [ I ] := Ord ( I ) - 64
                else:
                    mHashTable [ I ] := Ord ( I ) - 95
            else:
                mHashTable [ I ] := 0

procedure TSynCppSyn . InitIdent:
    var
        I : Integer
        pF : PIdentFuncTableFunc
    pF := PIdentFuncTableFunc ( @ fIdentFuncTable )
    for I := Low ( fIdentFuncTable ) to High ( fIdentFuncTable ) do:
        pF ^ := @ AltFunc
        Inc ( pF )
    fIdentFuncTable [ 17 ] := @ Func17
    fIdentFuncTable [ 21 ] := @ Func21
    fIdentFuncTable [ 32 ] := @ Func32
    fIdentFuncTable [ 34 ] := @ Func34
    fIdentFuncTable [ 36 ] := @ Func36
    fIdentFuncTable [ 40 ] := @ Func40
    fIdentFuncTable [ 42 ] := @ Func42
    fIdentFuncTable [ 45 ] := @ Func45
    fIdentFuncTable [ 46 ] := @ Func46
    fIdentFuncTable [ 48 ] := @ Func48
    fIdentFuncTable [ 52 ] := @ Func52
    fIdentFuncTable [ 54 ] := @ Func54
    fIdentFuncTable [ 57 ] := @ Func57
    fIdentFuncTable [ 58 ] := @ Func58
    fIdentFuncTable [ 59 ] := @ Func59
    fIdentFuncTable [ 60 ] := @ Func60
    fIdentFuncTable [ 61 ] := @ Func61
    fIdentFuncTable [ 62 ] := @ Func62
    fIdentFuncTable [ 64 ] := @ Func64
    fIdentFuncTable [ 65 ] := @ Func65
    fIdentFuncTable [ 66 ] := @ Func66
    fIdentFuncTable [ 67 ] := @ Func67
    fIdentFuncTable [ 68 ] := @ Func68
    fIdentFuncTable [ 69 ] := @ Func69
    fIdentFuncTable [ 71 ] := @ Func71
    fIdentFuncTable [ 74 ] := @ Func74
    fIdentFuncTable [ 75 ] := @ Func75
    fIdentFuncTable [ 76 ] := @ Func76
    fIdentFuncTable [ 78 ] := @ Func78
    fIdentFuncTable [ 79 ] := @ Func79
    fIdentFuncTable [ 81 ] := @ Func81
    fIdentFuncTable [ 82 ] := @ Func82
    fIdentFuncTable [ 85 ] := @ Func85
    fIdentFuncTable [ 86 ] := @ Func86
    fIdentFuncTable [ 88 ] := @ Func88
    fIdentFuncTable [ 89 ] := @ Func89
    fIdentFuncTable [ 92 ] := @ Func92
    fIdentFuncTable [ 97 ] := @ Func97
    fIdentFuncTable [ 98 ] := @ Func98
    fIdentFuncTable [ 100 ] := @ Func100
    fIdentFuncTable [ 101 ] := @ Func101
    fIdentFuncTable [ 102 ] := @ Func102
    fIdentFuncTable [ 104 ] := @ Func104
    fIdentFuncTable [ 105 ] := @ Func105
    fIdentFuncTable [ 106 ] := @ Func106
    fIdentFuncTable [ 107 ] := @ Func107
    fIdentFuncTable [ 109 ] := @ Func109
    fIdentFuncTable [ 110 ] := @ Func110
    fIdentFuncTable [ 115 ] := @ Func115
    fIdentFuncTable [ 116 ] := @ Func116
    fIdentFuncTable [ 121 ] := @ Func121
    fIdentFuncTable [ 123 ] := @ Func123
    fIdentFuncTable [ 125 ] := @ Func125
    fIdentFuncTable [ 141 ] := @ Func141
    fIdentFuncTable [ 206 ] := @ Func206

function TSynCppSyn . KeyHash ( ToHash : PChar ) : Integer:
    Result := 0
    while ToHash ^ in [ '_' , '0' .. '9' , 'a' .. 'z' , 'A' .. 'Z' ] do:
        inc ( Result , mHashTable [ ToHash ^ ] )
        inc ( ToHash )
    fStringLen := ToHash - fToIdent
{ KeyHash }

function TSynCppSyn . KeyComp ( const aKey : String ) : Boolean:
    var
        I : Integer
        Temp : PChar
    Temp := fToIdent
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

function TSynCppSyn . Func17 : TtkTokenKind:
    if KeyComp ( 'if' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func21 : TtkTokenKind:
    if KeyComp ( 'do' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func32 : TtkTokenKind:
    if KeyComp ( 'cdecl' ) then:
        Result := tkKey
    else if KeyComp ( 'case' ) then:
        Result := tkKey
    else if KeyComp ( '_cdecl' ) then:
        Result := tkKey
    else if KeyComp ( '__cdecl' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func34 : TtkTokenKind:
    if KeyComp ( 'char' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func36 : TtkTokenKind:
    if KeyComp ( 'asm' ) or KeyComp ( '_asm' ) or KeyComp ( '__asm' ) then:
        Result := tkKey
        fRange := rsAsm
        fAsmStart := True
    else:
        Result := tkIdentifier

function TSynCppSyn . Func40 : TtkTokenKind:
    if KeyComp ( 'catch' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func42 : TtkTokenKind:
    if KeyComp ( 'for' ) then:
        Result := tkKey
    else if KeyComp ( 'break' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func45 : TtkTokenKind:
    if KeyComp ( 'else' ) then:
        Result := tkKey
    else if KeyComp ( 'new' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func46 : TtkTokenKind:
    if KeyComp ( '__int8' ) then:
        Result := tkKey
    else if KeyComp ( '__int16' ) then:
        Result := tkKey
    else if KeyComp ( 'int' ) then:
        Result := tkKey
    else if KeyComp ( '__int32' ) then:
        Result := tkKey
    else if KeyComp ( '__int64' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func48 : TtkTokenKind:
    if KeyComp ( 'false' ) then:
        Result := tkKey
    else if KeyComp ( 'bool' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func52 : TtkTokenKind:
    if KeyComp ( 'long' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func54 : TtkTokenKind:
    if KeyComp ( 'void' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func57 : TtkTokenKind:
    if KeyComp ( 'enum' ) then:
        Result := tkKey
    else if KeyComp ( 'delete' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func58 : TtkTokenKind:
    if KeyComp ( '_pascal' ) then:
        Result := tkKey
    else if KeyComp ( '__pascal' ) then:
        Result := tkKey
    else if KeyComp ( 'pascal' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func59 : TtkTokenKind:
    if KeyComp ( 'class' ) then:
        Result := tkKey
    else if KeyComp ( 'float' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func60 : TtkTokenKind:
    if KeyComp ( 'this' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func61 : TtkTokenKind:
    if KeyComp ( 'goto' ) then:
        Result := tkKey
    else if KeyComp ( 'auto' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func62 : TtkTokenKind:
    if KeyComp ( '__thread' ) then:
        Result := tkKey
    else if KeyComp ( 'while' ) then:
        Result := tkKey
    else if KeyComp ( 'friend' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func64 : TtkTokenKind:
    if KeyComp ( 'signed' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func65 : TtkTokenKind:
    if KeyComp ( 'double' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func66 : TtkTokenKind:
    if KeyComp ( '__try' ) then:
        Result := tkKey
    else if KeyComp ( 'try' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func67 : TtkTokenKind:
    if KeyComp ( '__dispid' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func68 : TtkTokenKind:
    if KeyComp ( 'true' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func69 : TtkTokenKind:
    if KeyComp ( 'public' ) then:
        Result := tkKey
    else if KeyComp ( 'inline' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func71 : TtkTokenKind:
    if KeyComp ( '__rtti' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func74 : TtkTokenKind:
    if KeyComp ( '__classid' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func75 : TtkTokenKind:
    if KeyComp ( '__declspec' ) then:
        Result := tkKey
    else if KeyComp ( 'using' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func76 : TtkTokenKind:
    if KeyComp ( 'const' ) then:
        Result := tkKey
    else if KeyComp ( 'default' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func78 : TtkTokenKind:
    if KeyComp ( '_stdcall' ) then:
        Result := tkKey
    else if KeyComp ( 'union' ) then:
        Result := tkKey
    else if KeyComp ( '__stdcall' ) then:
        Result := tkKey
    else if KeyComp ( 'static' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func79 : TtkTokenKind:
    if KeyComp ( '__except' ) then:
        Result := tkKey
    else if KeyComp ( 'wchar_t' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func81 : TtkTokenKind:
    if KeyComp ( 'mutable' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func82 : TtkTokenKind:
    if KeyComp ( '_fastcall' ) then:
        Result := tkKey
    else if KeyComp ( '__fastcall' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func85 : TtkTokenKind:
    if KeyComp ( 'short' ) then:
        Result := tkKey
    else if KeyComp ( 'typeid' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func86 : TtkTokenKind:
    if KeyComp ( 'sizeof' ) then:
        Result := tkKey
    else if KeyComp ( '__finally' ) then:
        Result := tkKey
    else if KeyComp ( 'namespace' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func88 : TtkTokenKind:
    if KeyComp ( 'switch' ) then:
        Result := tkKey
    else if KeyComp ( 'typedef' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func89 : TtkTokenKind:
    if KeyComp ( 'throw' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func92 : TtkTokenKind:
    if KeyComp ( 'extern' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func97 : TtkTokenKind:
    if KeyComp ( '__import' ) then:
        Result := tkKey
    else if KeyComp ( '_import' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func98 : TtkTokenKind:
    if KeyComp ( 'private' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func100 : TtkTokenKind:
    if KeyComp ( 'template' ) then:
        Result := tkKey
    else if KeyComp ( '__closure' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func101 : TtkTokenKind:
    if KeyComp ( 'unsigned' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func102 : TtkTokenKind:
    if KeyComp ( 'return' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func104 : TtkTokenKind:
    if KeyComp ( 'volatile' ) then:
        Result := tkKey
    else if KeyComp ( '_export' ) then:
        Result := tkKey
    else if KeyComp ( '__export' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func105 : TtkTokenKind:
    if KeyComp ( '__published' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func106 : TtkTokenKind:
    if KeyComp ( 'explicit' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func107 : TtkTokenKind:
    if KeyComp ( 'typename' ) then:
        Result := tkKey
    else if KeyComp ( 'struct' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func109 : TtkTokenKind:
    if KeyComp ( 'register' ) then:
        Result := tkKey
    else if KeyComp ( 'continue' ) then:
        Result := tkKey
    else if KeyComp ( '__automated' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func110 : TtkTokenKind:
    if KeyComp ( 'virtual' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func115 : TtkTokenKind:
    if KeyComp ( 'protected' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func116 : TtkTokenKind:
    if KeyComp ( 'operator' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func121 : TtkTokenKind:
    if KeyComp ( '_vectorcall' ) then:
        Result := tkKey
    else if KeyComp ( '__vectorcall' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func123 : TtkTokenKind:
    if KeyComp ( 'dynamic_cast' ) then:
        Result := tkKey
    else if KeyComp ( 'const_cast' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func125 : TtkTokenKind:
    if KeyComp ( 'static_cast' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func141 : TtkTokenKind:
    if KeyComp ( '__property' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . Func206 : TtkTokenKind:
    if KeyComp ( 'reinterpret_cast' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynCppSyn . AltFunc : TtkTokenKind:
    Result := tkIdentifier

function TSynCppSyn . IdentKind ( MayBe : PChar ) : TtkTokenKind:
    var
        HashKey : Integer
    fToIdent := MayBe
    HashKey := KeyHash ( MayBe )
    if HashKey < 207 then:
        Result := fIdentFuncTable [ HashKey ] ( )
    else:
        Result := tkIdentifier

procedure TSynCppSyn . MakeMethodTables:
    var
        I : Char
    for I := #0 to #255 do:
        case I of:
            '&':
                fProcTable [ I ] := @ AndSymbolProc
            #39:
                fProcTable [ I ] := @ AsciiCharProc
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
            '#':
                fProcTable [ I ] := @ DirectiveProc
            '=':
                fProcTable [ I ] := @ EqualProc
            '>':
                fProcTable [ I ] := @ GreaterProc
            '?':
                fProcTable [ I ] := @ QuestionProc
            'A' .. 'Z' , 'a' .. 'z' , '_':
                fProcTable [ I ] := @ IdentProc
            #10:
                fProcTable [ I ] := @ LFProc
            '<':
                fProcTable [ I ] := @ LowerProc
            '-':
                fProcTable [ I ] := @ MinusProc
            '%':
                fProcTable [ I ] := @ ModSymbolProc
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
            '*':
                fProcTable [ I ] := @ StarProc
            #34:
                fProcTable [ I ] := @ StringProc
            '~':
                fProcTable [ I ] := @ TildeProc
            '^':
                fProcTable [ I ] := @ XOrSymbolProc
            else:
                fProcTable [ I ] := @ UnknownProc

constructor TSynCppSyn . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    fAsmAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrAssembler , SYNS_XML_AttrAssembler )
    AddAttribute ( fAsmAttri )
    fCommentAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrComment , SYNS_XML_AttrComment )
    fCommentAttri . Style := [ fsItalic ]
    AddAttribute ( fCommentAttri )
    fIdentifierAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrIdentifier , SYNS_XML_AttrIdentifier )
    AddAttribute ( fIdentifierAttri )
    fInvalidAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrIllegalChar , SYNS_XML_AttrIllegalChar )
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
    fDirecAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrPreprocessor , SYNS_XML_AttrPreprocessor )
    AddAttribute ( fDirecAttri )
    SetAttributesOnChange ( @ DefHighlightChange )
    InitIdent
    MakeMethodTables
    fRange := rsUnknown
    fAsmStart := False
{ Create }

procedure TSynCppSyn . InitForScanningLine:
    inherited
    Run := 0
    Next

procedure TSynCppSyn . AnsiCProc:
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
                    if fRange = rsAnsiCAsm then:
                        fRange := rsAsm
                    else if fRange = rsAnsiCAsmBlock then:
                        fRange := rsAsmBlock
                    else if fRange = rsDirectiveComment then:
                        fRange := rsDirective
                    else:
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

procedure TSynCppSyn . AndSymbolProc:
    fTokenID := tkSymbol
    case LinePtr [ Run + 1 ] of:
        '=':
            {and assign}
            inc ( Run , 2 )
            FExtTokenID := xtkAndAssign
        '&':
            {logical and}
            inc ( Run , 2 )
            FExtTokenID := xtkLogAnd
        else:
            {and}
            inc ( Run )
            FExtTokenID := xtkAnd

procedure TSynCppSyn . AsciiCharProc:
    fTokenID := tkString
    repeat:
        if LinePtr [ Run ] = '\' then:
            if LinePtr [ Run + 1 ] in [ #39 , '\' ] then:
                //ek 2000-04-26
                inc ( Run )
        inc ( Run )
    until LinePtr [ Run ] in [ #0 , #10 , #13 , #39 ]
    if LinePtr [ Run ] = #39 then:
        inc ( Run )

procedure TSynCppSyn . AtSymbolProc:
    fTokenID := tkUnknown
    inc ( Run )

procedure TSynCppSyn . BraceCloseProc:
    inc ( Run )
    fTokenId := tkSymbol
    FExtTokenID := xtkBraceClose
    if fRange = rsAsmBlock then:
        fRange := rsUnknown

procedure TSynCppSyn . BraceOpenProc:
    inc ( Run )
    fTokenId := tkSymbol
    FExtTokenID := xtkBraceOpen
    if fRange = rsAsm then:
        fRange := rsAsmBlock
        fAsmStart := True

procedure TSynCppSyn . CRProc:
    fTokenID := tkSpace
    Inc ( Run )
    if LinePtr [ Run + 1 ] = #10 then:
        Inc ( Run )

procedure TSynCppSyn . ColonProc:
    fTokenID := tkSymbol
    Case LinePtr [ Run + 1 ] of:
        ':':
            {scope resolution operator}
            inc ( Run , 2 )
            FExtTokenID := xtkScopeResolution
        else:
            {colon}
            inc ( Run )
            FExtTokenID := xtkColon

procedure TSynCppSyn . CommaProc:
    inc ( Run )
    fTokenID := tkSymbol
    FExtTokenID := xtkComma

procedure TSynCppSyn . DirectiveProc:
    if LinePtr [ Run ] in [ #0 , #10 , #13 ] then:
        if ( Run <= 0 ) or ( LinePtr [ Run - 1 ] <> '\' ) then:
            fRange := rsUnknown
        fProcTable [ LinePtr [ Run ] ]
    else:
        fTokenID := tkDirective
        while TRUE do:
            case LinePtr [ Run ] of:
                '/':
                    // comment?
                    if LinePtr [ Run + 1 ] = '/' then:
                        // is end of directive as well
                        fRange := rsUnknown
                        //ek 2000-04-25
                        break
                    else if LinePtr [ Run + 1 ] = '*' then:
                        // might be embedded only
                        fRange := rsDirectiveComment
                        break
                    else:
                        Inc ( Run )
                '\':
                    // directive continued on next line?
                    Inc ( Run )
                    if LinePtr [ Run ] in [ #0 , #10 , #13 ] then:
                        fRange := rsDirective
                        break
                #0 , #10 , #13:
                    fRange := rsUnknown
                    break
                else:
                    Inc ( Run )

procedure TSynCppSyn . EqualProc:
    fTokenID := tkSymbol
    case LinePtr [ Run + 1 ] of:
        '=':
            {logical equal}
            inc ( Run , 2 )
            FExtTokenID := xtkLogEqual
        else:
            {assign}
            inc ( Run )
            FExtTokenID := xtkAssign

procedure TSynCppSyn . GreaterProc:
    fTokenID := tkSymbol
    Case LinePtr [ Run + 1 ] of:
        '=':
            {greater than or equal to}
            inc ( Run , 2 )
            FExtTokenID := xtkGreaterThanEqual
        '>':
            if LinePtr [ Run + 2 ] = '=' then:
                {shift right assign}
                inc ( Run , 3 )
                FExtTokenID := xtkShiftRightAssign
            else:
                {shift right}
                inc ( Run , 2 )
                FExtTokenID := xtkShiftRight
        else:
            {greater than}
            inc ( Run )
            FExtTokenID := xtkGreaterThan

procedure TSynCppSyn . QuestionProc:
    fTokenID := tkSymbol
    {conditional}
    FExtTokenID := xtkQuestion
    inc ( Run )

procedure TSynCppSyn . IdentProc:
    fTokenID := IdentKind ( ( LinePtr + Run ) )
    inc ( Run , fStringLen )
    while Identifiers [ LinePtr [ Run ] ] do:
        inc ( Run )

procedure TSynCppSyn . LFProc:
    fTokenID := tkSpace
    inc ( Run )

procedure TSynCppSyn . LowerProc:
    fTokenID := tkSymbol
    case LinePtr [ Run + 1 ] of:
        '=':
            {less than or equal to}
            inc ( Run , 2 )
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
        else:
            {less than}
            inc ( Run )
            FExtTokenID := xtkLessThan

procedure TSynCppSyn . MinusProc:
    fTokenID := tkSymbol
    case LinePtr [ Run + 1 ] of:
        '=':
            {subtract assign}
            inc ( Run , 2 )
            FExtTokenID := xtkSubtractAssign
        '-':
            {decrement}
            inc ( Run , 2 )
            FExtTokenID := xtkDecrement
        '>':
            {arrow}
            inc ( Run , 2 )
            FExtTokenID := xtkArrow
        else:
            {subtract}
            inc ( Run )
            FExtTokenID := xtkSubtract

procedure TSynCppSyn . ModSymbolProc:
    fTokenID := tkSymbol
    case LinePtr [ Run + 1 ] of:
        '=':
            {mod assign}
            inc ( Run , 2 )
            FExtTokenID := xtkModAssign
        else:
            {mod}
            inc ( Run )
            FExtTokenID := xtkMod

procedure TSynCppSyn . NotSymbolProc:
    fTokenID := tkSymbol
    case LinePtr [ Run + 1 ] of:
        '=':
            {not equal}
            inc ( Run , 2 )
            FExtTokenID := xtkNotEqual
        else:
            {not}
            inc ( Run )
            FExtTokenID := xtkLogComplement

procedure TSynCppSyn . NullProc:
    fTokenID := tkNull

procedure TSynCppSyn . NumberProc:
    fTokenID := tkNumber

    if ( LinePtr [ Run ] = '0' ) and ( LinePtr [ Run + 1 ] in [ 'x' , 'X' ] ) then:
        inc ( Run , 2 )
        while LinePtr [ Run ] in [ '0' .. '9' , 'A' .. 'F' , 'a' .. 'f' ] do:
            inc ( Run )
        if LinePtr [ Run ] in [ 'u' , 'U' , 'l' , 'L' ] then:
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
    if LinePtr [ Run ] in [ 'u' , 'U' , 'l' , 'L' ] then:
        inc ( Run )

procedure TSynCppSyn . OrSymbolProc:
    fTokenID := tkSymbol
    case LinePtr [ Run + 1 ] of:
        '=':
            {or assign}
            inc ( Run , 2 )
            FExtTokenID := xtkIncOrAssign
        '|':
            {logical or}
            inc ( Run , 2 )
            FExtTokenID := xtkLogOr
        else:
            {or}
            inc ( Run )
            FExtTokenID := xtkIncOr

procedure TSynCppSyn . PlusProc:
    fTokenID := tkSymbol
    case LinePtr [ Run + 1 ] of:
        '=':
            {add assign}
            inc ( Run , 2 )
            FExtTokenID := xtkAddAssign
        '+':
            {increment}
            inc ( Run , 2 )
            FExtTokenID := xtkIncrement
        else:
            {add}
            inc ( Run )
            FExtTokenID := xtkAdd

procedure TSynCppSyn . PointProc:
    fTokenID := tkSymbol
    if ( LinePtr [ Run + 1 ] = '.' ) and ( LinePtr [ Run + 2 ] = '.' ) then:
        {ellipse}
        inc ( Run , 3 )
        FExtTokenID := xtkEllipse
    else:
        {point}
        inc ( Run )
        FExtTokenID := xtkPoint

procedure TSynCppSyn . RoundCloseProc:
    inc ( Run )
    fTokenID := tkSymbol
    FExtTokenID := xtkRoundClose

procedure TSynCppSyn . RoundOpenProc:
    inc ( Run )
    FTokenID := tkSymbol
    FExtTokenID := xtkRoundOpen

procedure TSynCppSyn . SemiColonProc:
    inc ( Run )
    fTokenID := tkSymbol
    FExtTokenID := xtkSemiColon
    if fRange = rsAsm then:
        fRange := rsUnknown

procedure TSynCppSyn . SetAttribute ( AnIndex : TSynPasAttribute ; AValue : TLazEditHighlighterAttributes ):
    case AnIndex of:
        attribAsm:
            FAsmAttri . Assign ( AValue )
        attribComment:
            FCommentAttri . Assign ( AValue )
        attribDirec:
            FDirecAttri . Assign ( AValue )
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

procedure TSynCppSyn . SlashProc:
    case LinePtr [ Run + 1 ] of:
        '/':
            {c++ style comments}
            fTokenID := tkComment
            inc ( Run , 2 )
            while not ( LinePtr [ Run ] in [ #0 , #10 , #13 ] ) do:
                Inc ( Run )
        '*':
            {c style comments}
            fTokenID := tkComment
            if fRange = rsAsm then:
                fRange := rsAnsiCAsm
            else if fRange = rsAsmBlock then:
                fRange := rsAnsiCAsmBlock
            else if fRange <> rsDirectiveComment then:
                fRange := rsAnsiC
            inc ( Run , 2 )
            while LinePtr [ Run ] <> #0 do:
                case LinePtr [ Run ] of:
                    '*':
                        if LinePtr [ Run + 1 ] = '/' then:
                            inc ( Run , 2 )
                            if fRange = rsDirectiveComment then:
                                fRange := rsDirective
                            else if fRange = rsAnsiCAsm then:
                                fRange := rsAsm
                            else:
                                if fRange = rsAnsiCAsmBlock then:
                                    fRange := rsAsmBlock
                                else:
                                    fRange := rsUnKnown
                            break
                        else:
                            inc ( Run )
                    #10 , #13:
                        if fRange = rsDirectiveComment then:
                            fRange := rsAnsiC
                        break
                    else:
                        inc ( Run )
        '=':
            {divide assign}
            inc ( Run , 2 )
            fTokenID := tkSymbol
            FExtTokenID := xtkDivideAssign
        else:
            {divide}
            inc ( Run )
            fTokenID := tkSymbol
            FExtTokenID := xtkDivide

procedure TSynCppSyn . SpaceProc:
    inc ( Run )
    fTokenID := tkSpace
    while LinePtr [ Run ] in [ #1 .. #9 , #11 , #12 , #14 .. #32 ] do:
        inc ( Run )

procedure TSynCppSyn . SquareCloseProc:
    inc ( Run )
    fTokenID := tkSymbol
    FExtTokenID := xtkSquareClose

procedure TSynCppSyn . SquareOpenProc:
    inc ( Run )
    fTokenID := tkSymbol
    FExtTokenID := xtkSquareOpen

procedure TSynCppSyn . StarProc:
    fTokenID := tkSymbol
    case LinePtr [ Run + 1 ] of:
        '=':
            {multiply assign}
            inc ( Run , 2 )
            FExtTokenID := xtkMultiplyAssign
        else:
            {star}
            inc ( Run )
            FExtTokenID := xtkStar

procedure TSynCppSyn . StringProc:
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
    fTokenID := tkString
    if not ( ( fRange in [ rsAsmBlockString , rsAsmString , rsDirectiveString , rsString ] ) and ( Run = 0 ) and ( LinePtr [ Run ] = #34 ) ) then:
        repeat:
            if LinePtr [ Run ] = '\' then:
                if LinePtr [ Run + 1 ] in [ #34 , '\' ] then:
                    //ek 2000-04-26
                    Inc ( Run )
            inc ( Run )
        until LinePtr [ Run ] in [ #0 , #10 , #13 , #34 ]
    if LinePtr [ Run ] = #34 then:
        inc ( Run )
        fRange := SynCppStringRangeToRange [ fRange ]
    else:
        // string continues in next line
        fRange := SynCppRangeToStringRange [ fRange ]

procedure TSynCppSyn . TildeProc:
    inc ( Run )
    {bitwise complement}
    fTokenId := tkSymbol
    FExtTokenID := xtkBitComplement

procedure TSynCppSyn . XOrSymbolProc:
    fTokenID := tkSymbol
    Case LinePtr [ Run + 1 ] of:
        '=':
            {xor assign}
            inc ( Run , 2 )
            FExtTokenID := xtkXorAssign
        else:
            {xor}
            inc ( Run )
            FExtTokenID := xtkXor

procedure TSynCppSyn . UnknownProc:
    inc ( Run )
    // continued utf8 subcode
    while ( LinePtr [ Run ] in [ #128 .. #191 ] ) OR ( ( LinePtr [ Run ] <> #0 ) and ( fProcTable [ LinePtr [ Run ] ] = @ UnknownProc ) ) do:
        inc ( Run )
    fTokenID := tkUnknown

procedure TSynCppSyn . Next:
    fAsmStart := False
    fTokenPos := Run
    case fRange of:
        rsAnsiC , rsAnsiCAsm , rsAnsiCAsmBlock , rsDirectiveComment:
            AnsiCProc
        rsAsmBlockString , rsAsmString , rsDirectiveString , rsString:
            StringProc
        rsDirective:
            DirectiveProc
        else:
            fRange := rsUnknown
            fProcTable [ LinePtr [ Run ] ]

function TSynCppSyn . GetTokenClassAttribute ( ATkClass : TLazEditTokenClass ; ATkDetails : TLazEditTokenDetails ) : TLazEditTextAttribute:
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
        tcNumber:
            Result := fNumberAttri
        tcDirective:
            Result := fDirecAttri
        tcEmbedded:
            Result := fAsmAttri
        else:
            Result := nil

function TSynCppSyn . GetEol : Boolean:
    Result := fTokenID = tkNull

function TSynCppSyn . GetRange : Pointer:
    Result := Pointer ( PtrInt ( fRange ) )

function TSynCppSyn . GetToken : String:
    var
        Len : LongInt
    Result := ''
    Len := Run - fTokenPos
    SetString ( Result , ( LinePtr + fTokenPos ) , Len )

procedure TSynCppSyn . GetTokenEx ( out TokenStart : PChar ; out TokenLength : integer ):
    TokenLength := Run - fTokenPos
    TokenStart := LinePtr + fTokenPos

function TSynCppSyn . GetTokenID : TtkTokenKind:
    Result := fTokenId
    if ( ( fRange = rsAsm ) or ( fRange = rsAsmBlock ) ) and not fAsmStart and not ( fTokenId in [ tkComment , tkSpace , tkNull ] ) then:
        Result := tkAsm

function TSynCppSyn . GetExtTokenID : TxtkTokenKind:
    Result := FExtTokenID

function TSynCppSyn . GetInitialDefaultFileFilterMask : string:
    Result := SYNS_FilterCPP

function TSynCppSyn . GetTokenAttribute : TLazEditTextAttribute:
    case fTokenID of:
        tkAsm:
            Result := fAsmAttri
        tkComment:
            Result := fCommentAttri
        tkDirective:
            Result := fDirecAttri
        tkIdentifier:
            Result := fIdentifierAttri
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

function TSynCppSyn . GetTokenKind : integer:
    Result := Ord ( GetTokenID )

function TSynCppSyn . GetTokenPos : Integer:
    Result := fTokenPos

procedure TSynCppSyn . ResetRange:
    fRange := rsUnknown

procedure TSynCppSyn . SetRange ( Value : Pointer ):
    fRange := TRangeState ( PtrUInt ( Value ) )

procedure TSynCppSyn . EnumUserSettings ( settings : TStrings ):
    { returns the user settings that exist in the registry }
    with TRegistry . Create do:
        try:
            RootKey := HKEY_LOCAL_MACHINE
            {$IFNDEF SYN_LAZARUS}
            if OpenKeyReadOnly ( '\SOFTWARE\Borland\C++Builder' ) then:
                try:
                    GetKeyNames ( settings )
                finally:
                    CloseKey
        {$ENDIF}
        finally:
            Free

function TSynCppSyn . UseUserSettings ( settingIndex : integer ) : boolean:
    // Possible parameter values:
    //   index into TStrings returned by EnumUserSettings
    // Possible return values:
    //   true : settings were read and used
    //   false: problem reading settings or invalid version specified - old settings
    //          were preserved

    function ReadCPPBSettings ( settingIndex : integer ) : boolean:

        function ReadCPPBSetting ( settingTag : string ; attri : TLazEditHighlighterAttributes ; key : string ) : boolean:

            function ReadCPPB1 ( settingTag : string ; attri : TLazEditHighlighterAttributes ; name : string ) : boolean:
                var
                    i : integer
                for i := 1 to Length ( name ) do:
                    if name [ i ] = ' ' then:
                        name [ i ] := '_'
                Result := attri . LoadFromBorlandRegistry ( HKEY_CURRENT_USER , '\SOFTWARE\Borland\C++Builder\' + settingTag + '\Highlight' , name , true )
            { ReadCPPB1 }

            function ReadCPPB3OrMore ( settingTag : string ; attri : TLazEditHighlighterAttributes ; key : string ) : boolean:
                Result := attri . LoadFromBorlandRegistry ( HKEY_CURRENT_USER , '\Software\Borland\C++Builder\' + settingTag + '\Editor\Highlight' , key , false )
            { ReadCPPB3OrMore }

            { ReadCPPBSetting }
            try:
                if ( settingTag [ 1 ] = '1' ) then:
                    Result := ReadCPPB1 ( settingTag , attri , key )
                else:
                    Result := ReadCPPB3OrMore ( settingTag , attri , key )
            except:
                Result := false
        { ReadCPPBSetting }

        var
            tmpStringAttri : TLazEditHighlighterAttributes
            tmpNumberAttri : TLazEditHighlighterAttributes
            tmpKeyAttri : TLazEditHighlighterAttributes
            tmpSymbolAttri : TLazEditHighlighterAttributes
            tmpAsmAttri : TLazEditHighlighterAttributes
            tmpCommentAttri : TLazEditHighlighterAttributes
            tmpIdentifierAttri : TLazEditHighlighterAttributes
            tmpInvalidAttri : TLazEditHighlighterAttributes
            tmpSpaceAttri : TLazEditHighlighterAttributes
            tmpDirecAttri : TLazEditHighlighterAttributes
            s : TStringList

        { ReadCPPBSettings }
        s := TStringList . Create
        try:
            EnumUserSettings ( s )
            if settingIndex >= s . Count then:
                Result := false
            else:
                tmpStringAttri := TLazEditHighlighterAttributes . Create ( nil )
                tmpNumberAttri := TLazEditHighlighterAttributes . Create ( nil )
                tmpKeyAttri := TLazEditHighlighterAttributes . Create ( nil )
                tmpSymbolAttri := TLazEditHighlighterAttributes . Create ( nil )
                tmpAsmAttri := TLazEditHighlighterAttributes . Create ( nil )
                tmpCommentAttri := TLazEditHighlighterAttributes . Create ( nil )
                tmpIdentifierAttri := TLazEditHighlighterAttributes . Create ( nil )
                tmpInvalidAttri := TLazEditHighlighterAttributes . Create ( nil )
                tmpSpaceAttri := TLazEditHighlighterAttributes . Create ( nil )
                tmpDirecAttri := TLazEditHighlighterAttributes . Create ( nil )
                tmpStringAttri . Assign ( fStringAttri )
                tmpNumberAttri . Assign ( fNumberAttri )
                tmpKeyAttri . Assign ( fKeyAttri )
                tmpSymbolAttri . Assign ( fSymbolAttri )
                tmpAsmAttri . Assign ( fAsmAttri )
                tmpCommentAttri . Assign ( fCommentAttri )
                tmpIdentifierAttri . Assign ( fIdentifierAttri )
                tmpInvalidAttri . Assign ( fInvalidAttri )
                tmpSpaceAttri . Assign ( fSpaceAttri )
                tmpDirecAttri . Assign ( fDirecAttri )
                if s [ settingIndex ] [ 1 ] = '1' then:
                    Result := ReadCPPBSetting ( s [ settingIndex ] , fAsmAttri , 'Plain text' )
                else:
                    Result := ReadCPPBSetting ( s [ settingIndex ] , fAsmAttri , 'Assembler' )
                Result := Result and ReadCPPBSetting ( s [ settingIndex ] , fCommentAttri , 'Comment' ) and ReadCPPBSetting ( s [ settingIndex ] , fIdentifierAttri , 'Identifier' ) and ReadCPPBSetting ( s [ settingIndex ] , fInvalidAttri , 'Illegal Char' ) and ReadCPPBSetting ( s [ settingIndex ] , fKeyAttri , 'Reserved word' ) and ReadCPPBSetting ( s [ settingIndex ] , fNumberAttri , 'Integer' ) and ReadCPPBSetting ( s [ settingIndex ] , fSpaceAttri , 'Whitespace' ) and ReadCPPBSetting ( s [ settingIndex ] , fStringAttri , 'String' ) and ReadCPPBSetting ( s [ settingIndex ] , fSymbolAttri , 'Symbol' ) and ReadCPPBSetting ( s [ settingIndex ] , fDirecAttri , 'Preprocessor' )
                if not Result then:
                    fStringAttri . Assign ( tmpStringAttri )
                    fNumberAttri . Assign ( tmpNumberAttri )
                    fKeyAttri . Assign ( tmpKeyAttri )
                    fSymbolAttri . Assign ( tmpSymbolAttri )
                    fAsmAttri . Assign ( tmpAsmAttri )
                    fCommentAttri . Assign ( tmpCommentAttri )
                    fIdentifierAttri . Assign ( tmpIdentifierAttri )
                    fInvalidAttri . Assign ( tmpInvalidAttri )
                    fSpaceAttri . Assign ( tmpSpaceAttri )
                    fDirecAttri . Assign ( tmpDirecAttri )
                tmpStringAttri . Free
                tmpNumberAttri . Free
                tmpKeyAttri . Free
                tmpSymbolAttri . Free
                tmpAsmAttri . Free
                tmpCommentAttri . Free
                tmpIdentifierAttri . Free
                tmpInvalidAttri . Free
                tmpSpaceAttri . Free
                tmpDirecAttri . Free
        finally:
            s . Free
    { ReadCPPBSettings }

    Result := ReadCPPBSettings ( settingIndex )
{ TSynCppSyn.UseUserSettings }

function TSynCppSyn . GetIdentChars : TSynIdentChars:
    Result := [ '_' , '0' .. '9' , 'a' .. 'z' , 'A' .. 'Z' ]

class function TSynCppSyn . GetLanguageName : string:
    Result := SYNS_LangCPP

class function TSynCppSyn . GetCapabilities : TSynHighlighterCapabilities:
    Result := inherited GetCapabilities + [ hcUserSettings ]

initialization
MakeIdentTable
RegisterPlaceableHighlighter ( TSynCppSyn )

end.
