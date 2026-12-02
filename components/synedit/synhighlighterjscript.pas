{-------------------------------------------------------------------------------
The contents of this file are subject to the Mozilla Public License
Version 1.1 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at
http://www.mozilla.org/MPL/

Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License for
the specific language governing rights and limitations under the License.

The Original Code is: SynHighlighterJScript.pas, released 2000-04-14.
The Original Code is based on the mwJScript.pas file from the
mwEdit component suite by Martin Waldenburg and other developers, the Initial
Author of this file is Tony de Buys.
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
@abstract(Provides a JavaScript/JScript highlighter for SynEdit)
@author(Tony De Buys [tony@lad.co.za], converted to SynEdit by David Muir <david@loanhead45.freeserve.co.uk>)
@created(December 1999, converted to SynEdit April 14, 2000)
@lastmod(2000-06-23)
The SynHighlighterJScript unit provides SynEdit with a JScript/JavaScript (.js) highlighter.
The highlighter formats JavaScript source code highlighting keywords, strings, numbers and characters.
}

{ Converted for Lazarus on 2007-12-11 by DiBo33 }

unit SynHighlighterJScript

{$I SynEdit.inc}

interface

uses Graphics , SynEditTypes , SynEditHighlighter , SynEditHighlighterFoldBase , SysUtils , Classes , SynEditStrConst , LazEditTextAttributes , LazEditHighlighter , LazEditFoldHighlighter , LazEditHighlighterFoldNodeHighlighter

type
    TtkTokenKind = ( tkComment , tkIdentifier , tkKey , tkNull , tkNumber , tkSpace , tkString , tkSymbol , tkBracket , tkUnknown , tkNonReservedKey , tkEvent )

    TRangeState = ( rsUnknown , rsANSI )
    TJScriptFoldBlockType = ( jsbUnknown , jsbFunction , jsbComment , jsbBracket )

    TProcTableProc = procedure of object

    PIdentFuncTableFunc = ^ TIdentFuncTableFunc
    TIdentFuncTableFunc = function : TtkTokenKind of object

type

    { TSynJScriptSyn }

    {TSynCustomHighLighter}
    TSynJScriptSyn = class ( TSynCustomFoldHighlighter ):
        public
        type
            TSynPasAttribute = ( attribBracket , attribComment , attribIdentifier , attribKey , attribNonReservedKey , attribEvent , attribNumber , attribSpace , attribString , attribSymbol )
        private
        FBracketAttri : TLazEditHighlighterAttributes
        FAtLineStart : Boolean
        fRange : TRangeState
        fProcTable : array [ #0 .. #255 ] of TProcTableProc
        Run : LongInt
        fStringLen : Integer
        fToIdent : PChar
        fTokenPos : Integer
        FTokenID : TtkTokenKind
        fIdentFuncTable : array [ 0 .. 252 ] of TIdentFuncTableFunc
        fCommentAttri : TLazEditHighlighterAttributes
        fIdentifierAttri : TLazEditHighlighterAttributes
        fKeyAttri : TLazEditHighlighterAttributes
        fNonReservedKeyAttri : TLazEditHighlighterAttributes
        fEventAttri : TLazEditHighlighterAttributes
        fNumberAttri : TLazEditHighlighterAttributes
        fSpaceAttri : TLazEditHighlighterAttributes
        fStringAttri : TLazEditHighlighterAttributes
        fSymbolAttri : TLazEditHighlighterAttributes
        function KeyHash ( ToHash : PChar ) : Integer
        function KeyComp ( const aKey : String ) : Boolean
        function Func5 : TtkTokenKind
        function Func15 : TtkTokenKind
        function Func17 : TtkTokenKind
        function Func18 : TtkTokenKind
        function Func19 : TtkTokenKind
        function Func22 : TtkTokenKind
        function Func23 : TtkTokenKind
        function Func25 : TtkTokenKind
        function Func26 : TtkTokenKind
        function Func28 : TtkTokenKind
        function Func29 : TtkTokenKind
        function Func30 : TtkTokenKind
        function Func33 : TtkTokenKind
        function Func34 : TtkTokenKind
        function Func35 : TtkTokenKind
        function Func36 : TtkTokenKind
        function Func37 : TtkTokenKind
        function Func38 : TtkTokenKind
        function Func39 : TtkTokenKind
        function Func40 : TtkTokenKind
        function Func41 : TtkTokenKind
        function Func42 : TtkTokenKind
        function Func43 : TtkTokenKind
        function Func44 : TtkTokenKind
        function Func45 : TtkTokenKind
        function Func46 : TtkTokenKind
        function Func47 : TtkTokenKind
        function Func48 : TtkTokenKind
        function Func49 : TtkTokenKind
        function Func50 : TtkTokenKind
        function Func51 : TtkTokenKind
        function Func52 : TtkTokenKind
        function Func53 : TtkTokenKind
        function Func54 : TtkTokenKind
        function Func55 : TtkTokenKind
        function Func56 : TtkTokenKind
        function Func57 : TtkTokenKind
        function Func58 : TtkTokenKind
        function Func59 : TtkTokenKind
        function Func60 : TtkTokenKind
        function Func61 : TtkTokenKind
        function Func62 : TtkTokenKind
        function Func63 : TtkTokenKind
        function Func64 : TtkTokenKind
        function Func65 : TtkTokenKind
        function Func66 : TtkTokenKind
        function Func67 : TtkTokenKind
        function Func69 : TtkTokenKind
        function Func70 : TtkTokenKind
        function Func71 : TtkTokenKind
        function Func72 : TtkTokenKind
        function Func73 : TtkTokenKind
        function Func74 : TtkTokenKind
        function Func75 : TtkTokenKind
        function Func76 : TtkTokenKind
        function Func77 : TtkTokenKind
        function Func78 : TtkTokenKind
        function Func79 : TtkTokenKind
        function Func80 : TtkTokenKind
        function Func81 : TtkTokenKind
        function Func82 : TtkTokenKind
        function Func83 : TtkTokenKind
        function Func84 : TtkTokenKind
        function Func85 : TtkTokenKind
        function Func86 : TtkTokenKind
        function Func87 : TtkTokenKind
        function Func88 : TtkTokenKind
        function Func89 : TtkTokenKind
        function Func90 : TtkTokenKind
        function Func91 : TtkTokenKind
        function Func92 : TtkTokenKind
        function Func93 : TtkTokenKind
        function Func94 : TtkTokenKind
        function Func95 : TtkTokenKind
        function Func96 : TtkTokenKind
        function Func98 : TtkTokenKind
        function Func99 : TtkTokenKind
        function Func100 : TtkTokenKind
        function Func101 : TtkTokenKind
        function Func102 : TtkTokenKind
        function Func103 : TtkTokenKind
        function Func105 : TtkTokenKind
        function Func106 : TtkTokenKind
        function Func107 : TtkTokenKind
        function Func108 : TtkTokenKind
        function Func109 : TtkTokenKind
        function Func110 : TtkTokenKind
        function Func111 : TtkTokenKind
        function Func113 : TtkTokenKind
        function Func114 : TtkTokenKind
        function Func115 : TtkTokenKind
        function Func116 : TtkTokenKind
        function Func117 : TtkTokenKind
        function Func118 : TtkTokenKind
        function Func119 : TtkTokenKind
        function Func120 : TtkTokenKind
        function Func121 : TtkTokenKind
        function Func122 : TtkTokenKind
        function Func123 : TtkTokenKind
        function Func124 : TtkTokenKind
        function Func125 : TtkTokenKind
        function Func126 : TtkTokenKind
        function Func128 : TtkTokenKind
        function Func129 : TtkTokenKind
        function Func130 : TtkTokenKind
        function Func131 : TtkTokenKind
        function Func132 : TtkTokenKind
        function Func133 : TtkTokenKind
        function Func135 : TtkTokenKind
        function Func136 : TtkTokenKind
        function Func139 : TtkTokenKind
        function Func140 : TtkTokenKind
        function Func142 : TtkTokenKind
        function Func143 : TtkTokenKind
        function Func144 : TtkTokenKind
        function Func145 : TtkTokenKind
        function Func146 : TtkTokenKind
        function Func147 : TtkTokenKind
        function Func150 : TtkTokenKind
        function Func155 : TtkTokenKind
        function Func157 : TtkTokenKind
        function Func158 : TtkTokenKind
        function Func160 : TtkTokenKind
        function Func162 : TtkTokenKind
        function Func166 : TtkTokenKind
        function Func167 : TtkTokenKind
        function Func169 : TtkTokenKind
        function Func170 : TtkTokenKind
        function Func176 : TtkTokenKind
        function Func177 : TtkTokenKind
        function Func178 : TtkTokenKind
        function Func188 : TtkTokenKind
        function Func189 : TtkTokenKind
        function Func210 : TtkTokenKind
        function Func220 : TtkTokenKind
        function Func222 : TtkTokenKind
        function Func252 : TtkTokenKind
        procedure AndSymbolProc
        procedure CommentProc
        procedure CRProc
        procedure IdentProc
        procedure LFProc
        procedure MinusProc
        procedure ModSymbolProc
        procedure NullProc
        procedure NumberProc
        procedure OrSymbolProc
        procedure PlusProc
        procedure PointProc
        procedure SetAttribute ( AnIndex : TSynPasAttribute ; AValue : TLazEditHighlighterAttributes )
        procedure SlashProc
        procedure SpaceProc
        procedure StarProc
        procedure StringProc
        procedure SymbolProc
        procedure UnknownProc
        procedure BracketProc
        function AltFunc : TtkTokenKind
        procedure InitIdent
        function IdentKind ( MayBe : PChar ) : TtkTokenKind
        procedure MakeMethodTables
        protected
        function GetIdentChars : TSynIdentChars; override;
        // Open/Close Folds
        //procedure GetTokenBounds(out LogX1,LogX2: Integer); override;
        function GetSampleSource : String; override;
        function StartJScriptCodeFoldBlock ( ABlockType : TJScriptFoldBlockType ; OnlyEnabled : Boolean = False ) : Boolean
        procedure FinishJScriptCodeFoldBlock ( )
        procedure DoInitNode ( var Node : TLazEditFoldNodeInfo ; FinishingABlock : Boolean ; ABlockType : Pointer ; aActions : TSynFoldActions ; AIsFold : Boolean ); override;
        function CurrentJScriptCodeFoldBlockType : TJScriptFoldBlockType
        function GetInitialDefaultFileFilterMask : string; override;
        public
        class function GetLanguageName : string; override;
        public
        constructor Create ( AOwner : TComponent ); override;
        function GetTokenClassAttribute ( ATkClass : TLazEditTokenClass ; ATkDetails : TLazEditTokenDetails = [ ] ) : TLazEditTextAttribute; override;
        function GetEol : Boolean; override;
        function GetRange : Pointer; override;
        function GetTokenID : TtkTokenKind
        procedure GetTokenEx ( out TokenStart : PChar ; out TokenLength : integer ); override;
        procedure InitForScanningLine; override;
        function GetToken : String; override;
        function GetTokenAttribute : TLazEditTextAttribute; override;
        function GetTokenKind : integer; override;
        function GetTokenPos : Integer; override;
        procedure Next; override;
        procedure SetRange ( Value : Pointer ); override;
        procedure ResetRange; override;
        published
        property BracketAttri : TLazEditHighlighterAttributes index attribBracket read FBracketAttri write SetAttribute
        property CommentAttri : TLazEditHighlighterAttributes index attribComment read fCommentAttri write SetAttribute
        property IdentifierAttri : TLazEditHighlighterAttributes index attribIdentifier read fIdentifierAttri write SetAttribute
        property KeyAttri : TLazEditHighlighterAttributes index attribKey read fKeyAttri write SetAttribute
        property NonReservedKeyAttri : TLazEditHighlighterAttributes index attribNonReservedKey read fNonReservedKeyAttri write SetAttribute
        property EventAttri : TLazEditHighlighterAttributes index attribEvent read fEventAttri write SetAttribute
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

procedure TSynJScriptSyn . InitIdent:
    var
        I : Integer
        pF : PIdentFuncTableFunc
    pF := PIdentFuncTableFunc ( @ fIdentFuncTable )
    for I := Low ( fIdentFuncTable ) to High ( fIdentFuncTable ) do:
        pF ^ := @ AltFunc
        Inc ( pF )
    fIdentFuncTable [ 5 ] := @ Func5
    fIdentFuncTable [ 15 ] := @ Func15
    fIdentFuncTable [ 17 ] := @ Func17
    fIdentFuncTable [ 18 ] := @ Func18
    fIdentFuncTable [ 19 ] := @ Func19
    fIdentFuncTable [ 22 ] := @ Func22
    fIdentFuncTable [ 23 ] := @ Func23
    fIdentFuncTable [ 25 ] := @ Func25
    fIdentFuncTable [ 26 ] := @ Func26
    fIdentFuncTable [ 28 ] := @ Func28
    fIdentFuncTable [ 29 ] := @ Func29
    fIdentFuncTable [ 30 ] := @ Func30
    fIdentFuncTable [ 33 ] := @ Func33
    fIdentFuncTable [ 34 ] := @ Func34
    fIdentFuncTable [ 35 ] := @ Func35
    fIdentFuncTable [ 36 ] := @ Func36
    fIdentFuncTable [ 37 ] := @ Func37
    fIdentFuncTable [ 38 ] := @ Func38
    fIdentFuncTable [ 39 ] := @ Func39
    fIdentFuncTable [ 40 ] := @ Func40
    fIdentFuncTable [ 41 ] := @ Func41
    fIdentFuncTable [ 42 ] := @ Func42
    fIdentFuncTable [ 43 ] := @ Func43
    fIdentFuncTable [ 44 ] := @ Func44
    fIdentFuncTable [ 45 ] := @ Func45
    fIdentFuncTable [ 46 ] := @ Func46
    fIdentFuncTable [ 47 ] := @ Func47
    fIdentFuncTable [ 48 ] := @ Func48
    fIdentFuncTable [ 49 ] := @ Func49
    fIdentFuncTable [ 50 ] := @ Func50
    fIdentFuncTable [ 51 ] := @ Func51
    fIdentFuncTable [ 52 ] := @ Func52
    fIdentFuncTable [ 53 ] := @ Func53
    fIdentFuncTable [ 54 ] := @ Func54
    fIdentFuncTable [ 55 ] := @ Func55
    fIdentFuncTable [ 56 ] := @ Func56
    fIdentFuncTable [ 57 ] := @ Func57
    fIdentFuncTable [ 58 ] := @ Func58
    fIdentFuncTable [ 59 ] := @ Func59
    fIdentFuncTable [ 60 ] := @ Func60
    fIdentFuncTable [ 61 ] := @ Func61
    fIdentFuncTable [ 62 ] := @ Func62
    fIdentFuncTable [ 63 ] := @ Func63
    fIdentFuncTable [ 64 ] := @ Func64
    fIdentFuncTable [ 65 ] := @ Func65
    fIdentFuncTable [ 66 ] := @ Func66
    fIdentFuncTable [ 67 ] := @ Func67
    fIdentFuncTable [ 69 ] := @ Func69
    fIdentFuncTable [ 70 ] := @ Func70
    fIdentFuncTable [ 71 ] := @ Func71
    fIdentFuncTable [ 72 ] := @ Func72
    fIdentFuncTable [ 73 ] := @ Func73
    fIdentFuncTable [ 74 ] := @ Func74
    fIdentFuncTable [ 75 ] := @ Func75
    fIdentFuncTable [ 76 ] := @ Func76
    fIdentFuncTable [ 77 ] := @ Func77
    fIdentFuncTable [ 78 ] := @ Func78
    fIdentFuncTable [ 79 ] := @ Func79
    fIdentFuncTable [ 80 ] := @ Func80
    fIdentFuncTable [ 81 ] := @ Func81
    fIdentFuncTable [ 82 ] := @ Func82
    fIdentFuncTable [ 83 ] := @ Func83
    fIdentFuncTable [ 84 ] := @ Func84
    fIdentFuncTable [ 85 ] := @ Func85
    fIdentFuncTable [ 86 ] := @ Func86
    fIdentFuncTable [ 87 ] := @ Func87
    fIdentFuncTable [ 88 ] := @ Func88
    fIdentFuncTable [ 89 ] := @ Func89
    fIdentFuncTable [ 90 ] := @ Func90
    fIdentFuncTable [ 91 ] := @ Func91
    fIdentFuncTable [ 92 ] := @ Func92
    fIdentFuncTable [ 93 ] := @ Func93
    fIdentFuncTable [ 94 ] := @ Func94
    fIdentFuncTable [ 95 ] := @ Func95
    fIdentFuncTable [ 96 ] := @ Func96
    fIdentFuncTable [ 98 ] := @ Func98
    fIdentFuncTable [ 99 ] := @ Func99
    fIdentFuncTable [ 100 ] := @ Func100
    fIdentFuncTable [ 101 ] := @ Func101
    fIdentFuncTable [ 102 ] := @ Func102
    fIdentFuncTable [ 103 ] := @ Func103
    fIdentFuncTable [ 105 ] := @ Func105
    fIdentFuncTable [ 106 ] := @ Func106
    fIdentFuncTable [ 107 ] := @ Func107
    fIdentFuncTable [ 108 ] := @ Func108
    fIdentFuncTable [ 109 ] := @ Func109
    fIdentFuncTable [ 110 ] := @ Func110
    fIdentFuncTable [ 111 ] := @ Func111
    fIdentFuncTable [ 113 ] := @ Func113
    fIdentFuncTable [ 114 ] := @ Func114
    fIdentFuncTable [ 115 ] := @ Func115
    fIdentFuncTable [ 116 ] := @ Func116
    fIdentFuncTable [ 117 ] := @ Func117
    fIdentFuncTable [ 118 ] := @ Func118
    fIdentFuncTable [ 119 ] := @ Func119
    fIdentFuncTable [ 120 ] := @ Func120
    fIdentFuncTable [ 121 ] := @ Func121
    fIdentFuncTable [ 122 ] := @ Func122
    fIdentFuncTable [ 123 ] := @ Func123
    fIdentFuncTable [ 124 ] := @ Func124
    fIdentFuncTable [ 125 ] := @ Func125
    fIdentFuncTable [ 126 ] := @ Func126
    fIdentFuncTable [ 128 ] := @ Func128
    fIdentFuncTable [ 129 ] := @ Func129
    fIdentFuncTable [ 130 ] := @ Func130
    fIdentFuncTable [ 131 ] := @ Func131
    fIdentFuncTable [ 132 ] := @ Func132
    fIdentFuncTable [ 133 ] := @ Func133
    fIdentFuncTable [ 135 ] := @ Func135
    fIdentFuncTable [ 136 ] := @ Func136
    fIdentFuncTable [ 139 ] := @ Func139
    fIdentFuncTable [ 140 ] := @ Func140
    fIdentFuncTable [ 142 ] := @ Func142
    fIdentFuncTable [ 143 ] := @ Func143
    fIdentFuncTable [ 144 ] := @ Func144
    fIdentFuncTable [ 145 ] := @ Func145
    fIdentFuncTable [ 146 ] := @ Func146
    fIdentFuncTable [ 147 ] := @ Func147
    fIdentFuncTable [ 150 ] := @ Func150
    fIdentFuncTable [ 155 ] := @ Func155
    fIdentFuncTable [ 157 ] := @ Func157
    fIdentFuncTable [ 158 ] := @ Func158
    fIdentFuncTable [ 160 ] := @ Func160
    fIdentFuncTable [ 162 ] := @ Func162
    fIdentFuncTable [ 166 ] := @ Func166
    fIdentFuncTable [ 167 ] := @ Func167
    fIdentFuncTable [ 169 ] := @ Func169
    fIdentFuncTable [ 170 ] := @ Func170
    fIdentFuncTable [ 176 ] := @ Func176
    fIdentFuncTable [ 177 ] := @ Func177
    fIdentFuncTable [ 178 ] := @ Func178
    fIdentFuncTable [ 188 ] := @ Func188
    fIdentFuncTable [ 189 ] := @ Func189
    fIdentFuncTable [ 210 ] := @ Func210
    fIdentFuncTable [ 220 ] := @ Func220
    fIdentFuncTable [ 222 ] := @ Func222
    fIdentFuncTable [ 252 ] := @ Func252

function TSynJScriptSyn . KeyHash ( ToHash : PChar ) : Integer:
    Result := 0
    while ToHash ^ in [ '_' , '0' .. '9' , 'a' .. 'z' , 'A' .. 'Z' ] do:
        inc ( Result , mHashTable [ ToHash ^ ] )
        inc ( ToHash )
    fStringLen := ToHash - fToIdent

function TSynJScriptSyn . KeyComp ( const aKey : String ) : Boolean:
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

function TSynJScriptSyn . Func5 : TtkTokenKind:
    if KeyComp ( 'E' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func15 : TtkTokenKind:
    if KeyComp ( 'if' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func17 : TtkTokenKind:
    if KeyComp ( 'back' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func18 : TtkTokenKind:
    if KeyComp ( 'big' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func19 : TtkTokenKind:
    if KeyComp ( 'do' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func22 : TtkTokenKind:
    if KeyComp ( 'abs' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'go' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func23 : TtkTokenKind:
    if KeyComp ( 'in' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func25 : TtkTokenKind:
    if KeyComp ( 'Area' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'PI' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'All' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'all' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func26 : TtkTokenKind:
    if KeyComp ( 'LN10' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'LN2' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func28 : TtkTokenKind:
    if KeyComp ( 'case' ) then:
        Result := tkKey
    else if KeyComp ( 'call' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func29 : TtkTokenKind:
    if KeyComp ( 'NaN' ) then:
        Result := tkKey
    else if KeyComp ( 'Embed' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'ceil' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func30 : TtkTokenKind:
    if KeyComp ( 'Date' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'char' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func33 : TtkTokenKind:
    if KeyComp ( 'bold' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'name' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'find' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func34 : TtkTokenKind:
    if KeyComp ( 'log' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'java' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func35 : TtkTokenKind:
    if KeyComp ( 'Image' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'tan' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'catch' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func36 : TtkTokenKind:
    if KeyComp ( 'min' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'hash' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'atan2' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'atan' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func37 : TtkTokenKind:
    if KeyComp ( 'break' ) then:
        Result := tkKey
    else if KeyComp ( 'href' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'cos' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func38 : TtkTokenKind:
    if KeyComp ( 'click' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'acos' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'max' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'callee' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func39 : TtkTokenKind:
    if KeyComp ( 'LOG10E' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'LOG2E' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'checked' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'clear' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'for' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func40 : TtkTokenKind:
    if KeyComp ( 'eval' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'src' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func41 : TtkTokenKind:
    if KeyComp ( 'else' ) then:
        Result := tkKey
    else if KeyComp ( 'var' ) then:
        Result := tkKey
    else if KeyComp ( 'home' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func42 : TtkTokenKind:
    if KeyComp ( 'self' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'Math' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'sin' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'new' ) then:
        Result := tkKey
    else if KeyComp ( 'sub' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'final' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func43 : TtkTokenKind:
    if KeyComp ( 'asin' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'Frame' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'false' ) then:
        Result := tkKey
    else if KeyComp ( 'int' ) then:
        Result := tkKey
    else if KeyComp ( 'left' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'align' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func44 : TtkTokenKind:
    if KeyComp ( 'Hidden' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'UTC' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'package' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func45 : TtkTokenKind:
    if KeyComp ( 'exp' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'match' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func46 : TtkTokenKind:
    if KeyComp ( 'Link' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'link' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'body' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func47 : TtkTokenKind:
    if KeyComp ( 'Radio' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'tags' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func48 : TtkTokenKind:
    if KeyComp ( 'join' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'embeds' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'blink' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'fixed' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'slice' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'long' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func49 : TtkTokenKind:
    if KeyComp ( 'escape' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'Global' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func50 : TtkTokenKind:
    if KeyComp ( 'open' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'void' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func51 : TtkTokenKind:
    if KeyComp ( 'charAt' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'top' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'URL' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'caller' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'delete' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func52 : TtkTokenKind:
    if KeyComp ( 'Form' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'form' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'hspace' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'byte' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func53 : TtkTokenKind:
    if KeyComp ( 'blur' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'enum' ) then:
        Result := tkKey
    else if KeyComp ( 'pageX' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func54 : TtkTokenKind:
    if KeyComp ( 'pow' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'close' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'search' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'images' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'class' ) then:
        Result := tkKey
    else if KeyComp ( 'float' ) then:
        Result := tkKey
    else if KeyComp ( 'Float' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'await' ) then:
        Result := tkKey
    else if KeyComp ( 'pageY' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func55 : TtkTokenKind:
    if KeyComp ( 'reload' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'Object' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'watch' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func56 : TtkTokenKind:
    if KeyComp ( 'this' ) then:
        Result := tkKey
    else if KeyComp ( 'alert' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'sup' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'domain' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'index' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'concat' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func57 : TtkTokenKind:
    if KeyComp ( 'isNaN' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'small' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'while' ) then:
        Result := tkKey
    else if KeyComp ( 'height' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'goto' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func58 : TtkTokenKind:
    if KeyComp ( 'cookie' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'closed' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func59 : TtkTokenKind:
    if KeyComp ( 'parse' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'Anchor' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'anchor' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'double' ) then:
        Result := tkKey
    else if KeyComp ( 'Null' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'null' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func60 : TtkTokenKind:
    if KeyComp ( 'with' ) then:
        Result := tkKey
    else if KeyComp ( 'replace' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func61 : TtkTokenKind:
    if KeyComp ( 'onLoad' ) then:
        Result := tkEvent
    else if KeyComp ( 'value' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'Layer' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func62 : TtkTokenKind:
    if KeyComp ( 'action' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'getDate' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'getDay' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'border' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'host' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'frames' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'async' ) then:
        Result := tkKey
    else if KeyComp ( 'right' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func63 : TtkTokenKind:
    if KeyComp ( 'Array' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'next' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'try' ) then:
        Result := tkKey
    else if KeyComp ( 'public' ) then:
        Result := tkKey
    else if KeyComp ( 'Packages' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'logon' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'color' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func64 : TtkTokenKind:
    if KeyComp ( 'Boolean' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'Select' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'select' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'taint' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'focus' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'boolean' ) then:
        Result := tkKey
    else if KeyComp ( 'width' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'true' ) then:
        Result := tkKey
    else if KeyComp ( 'screen' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func65 : TtkTokenKind:
    if KeyComp ( 'filename' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'links' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'method' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'random' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func66 : TtkTokenKind:
    if KeyComp ( 'vspace' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'length' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'title' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'type' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'appName' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'floor' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'event' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func67 : TtkTokenKind:
    if KeyComp ( 'onClick' ) then:
        Result := tkEvent
    else if KeyComp ( 'onChange' ) then:
        Result := tkEvent
    else if KeyComp ( 'reset' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'Reset' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func69 : TtkTokenKind:
    if KeyComp ( 'port' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'Text' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'text' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'default' ) then:
        Result := tkKey
    else if KeyComp ( 'debugger' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func70 : TtkTokenKind:
    if KeyComp ( 'Applet' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'stop' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func71 : TtkTokenKind:
    if KeyComp ( 'target' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'Checkbox' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'encoding' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'forms' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'const' ) then:
        Result := tkKey
    else if KeyComp ( 'native' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func72 : TtkTokenKind:
    if KeyComp ( 'round' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'sort' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'bgColor' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'static' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func73 : TtkTokenKind:
    if KeyComp ( 'italics' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'Number' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'opener' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'selected' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func74 : TtkTokenKind:
    if KeyComp ( 'sqrt' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'SQRT2' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'parent' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'setDate' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'menubar' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func75 : TtkTokenKind:
    if KeyComp ( 'write' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'RegExp' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func76 : TtkTokenKind:
    if KeyComp ( 'fgColor' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'split' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func77 : TtkTokenKind:
    if KeyComp ( 'javaEnabled' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'indexOf' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'print' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func78 : TtkTokenKind:
    if KeyComp ( 'anchors' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'confirm' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'pathname' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'start' ) then:
        Result := tkKey
    else if KeyComp ( 'charCodeAt' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func79 : TtkTokenKind:
    if KeyComp ( 'Plugin' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'getTime' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'refresh' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'scroll' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'finally' ) then:
        Result := tkKey
    else if KeyComp ( 'super' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func80 : TtkTokenKind:
    if KeyComp ( 'short' ) then:
        Result := tkKey
    else if KeyComp ( 'layers' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'input' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func81 : TtkTokenKind:
    if KeyComp ( 'getYear' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'interface' ) then:
        Result := tkKey
    else if KeyComp ( 'style' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func82 : TtkTokenKind:
    if KeyComp ( 'onBlur' ) then:
        Result := tkEvent
    else if KeyComp ( 'strike' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'valueOf' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'moveBy' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'switch' ) then:
        Result := tkKey
    else if KeyComp ( 'zIndex' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'Undefined' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'undefined' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func83 : TtkTokenKind:
    if KeyComp ( 'netscape' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'toolbar' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func84 : TtkTokenKind:
    if KeyComp ( 'Submit' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'submit' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'unescape' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'throw' ) then:
        Result := tkKey
    else if KeyComp ( 'abstract' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func85 : TtkTokenKind:
    if KeyComp ( 'onAbort' ) then:
        Result := tkEvent
    else if KeyComp ( 'forward' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'onDblClick' ) then:
        Result := tkEvent
    else if KeyComp ( 'bottom' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func86 : TtkTokenKind:
    if KeyComp ( 'display' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func87 : TtkTokenKind:
    if KeyComp ( 'String' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'typeof' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func88 : TtkTokenKind:
    if KeyComp ( 'Window' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'window' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func89 : TtkTokenKind:
    if KeyComp ( 'Location' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'location' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'complete' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'applets' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'Option' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func90 : TtkTokenKind:
    if KeyComp ( 'lowsrc' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'moveTo' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'unwatch' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func91 : TtkTokenKind:
    if KeyComp ( 'setTime' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'import' ) then:
        Result := tkKey
    else if KeyComp ( 'extends' ) then:
        Result := tkKey
    else if KeyComp ( 'private' ) then:
        Result := tkKey
    else if KeyComp ( 'isFinite' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func92 : TtkTokenKind:
    if KeyComp ( 'Button' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'reverse' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func93 : TtkTokenKind:
    if KeyComp ( 'appCodeName' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'setYear' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'referrer' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'elements' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'onFocus' ) then:
        Result := tkEvent
    else if KeyComp ( 'onSelect' ) then:
        Result := tkEvent
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func94 : TtkTokenKind:
    if KeyComp ( 'Textarea' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func95 : TtkTokenKind:
    if KeyComp ( 'hostname' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'document' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func96 : TtkTokenKind:
    if KeyComp ( 'onUnload' ) then:
        Result := tkEvent
    else if KeyComp ( 'return' ) then:
        Result := tkKey
    else if KeyComp ( 'onReset' ) then:
        Result := tkEvent
    else if KeyComp ( 'background' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func98 : TtkTokenKind:
    if KeyComp ( 'prompt' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'plugins' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'export' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func99 : TtkTokenKind:
    if KeyComp ( 'current' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'untaint' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'substr' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func100 : TtkTokenKind:
    if KeyComp ( 'status' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func101 : TtkTokenKind:
    if KeyComp ( 'FileUpload' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'writeln' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'continue' ) then:
        Result := tkKey
    else if KeyComp ( 'platform' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func102 : TtkTokenKind:
    var
        LRun : integer
    if KeyComp ( 'getMonth' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'Function' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'function' ) then:
        Result := tkKey
        LRun := Run
        Inc ( Run , fStringLen )
        StartJScriptCodeFoldBlock ( jsbFunction )
        Run := LRun
    else if KeyComp ( 'parseInt' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func103 : TtkTokenKind:
    if KeyComp ( 'onError' ) then:
        Result := tkEvent
    else if KeyComp ( 'throws' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func105 : TtkTokenKind:
    if KeyComp ( 'SQRT1_2' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func106 : TtkTokenKind:
    if KeyComp ( 'MimeType' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'instanceof' ) then:
        Result := tkKey
    else if KeyComp ( 'protected' ) then:
        Result := tkKey
    else if KeyComp ( 'Infinity' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'scrollBy' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'getUTCDate' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'getUTCDay' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func107 : TtkTokenKind:
    if KeyComp ( 'taintEnabled' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'Navigator' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'navigator' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'onKeyUp' ) then:
        Result := tkEvent
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func108 : TtkTokenKind:
    if KeyComp ( 'defaultChecked' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'options' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func109 : TtkTokenKind:
    if KeyComp ( 'suffixes' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'linkColor' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'resizeBy' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'fromCharCode' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func110 : TtkTokenKind:
    if KeyComp ( 'userAgent' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'alinkColor' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'locationbar' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'handleEvent' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func111 : TtkTokenKind:
    if KeyComp ( 'getSeconds' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func113 : TtkTokenKind:
    if KeyComp ( 'onSubmit' ) then:
        Result := tkEvent
    else if KeyComp ( 'parseFloat' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'getHours' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func114 : TtkTokenKind:
    if KeyComp ( 'fontsize' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'History' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'history' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'setMonth' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'protocol' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'scrollTo' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func115 : TtkTokenKind:
    if KeyComp ( 'Password' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func116 : TtkTokenKind:
    if KeyComp ( 'toSource' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func117 : TtkTokenKind:
    if KeyComp ( 'lastModified' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'resizeTo' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'innerHeight' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func118 : TtkTokenKind:
    if KeyComp ( 'fontcolor' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'Arguments' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'arguments' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'setUTCDate' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func119 : TtkTokenKind:
    if KeyComp ( 'scrollbars' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func120 : TtkTokenKind:
    if KeyComp ( 'transient' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func121 : TtkTokenKind:
    if KeyComp ( 'personalbar' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'statusbar' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func122 : TtkTokenKind:
    if KeyComp ( 'toString' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'enabledPlugin' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func123 : TtkTokenKind:
    if KeyComp ( 'setSeconds' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func124 : TtkTokenKind:
    if KeyComp ( 'innerWidth' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'pageXOffset' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func125 : TtkTokenKind:
    if KeyComp ( 'previous' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'setHours' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'mimeTypes' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'pageYOffset' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func126 : TtkTokenKind:
    if KeyComp ( 'implements' ) then:
        Result := tkKey
    else if KeyComp ( 'onKeyDown' ) then:
        Result := tkEvent
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func128 : TtkTokenKind:
    if KeyComp ( 'MIN_VALUE' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func129 : TtkTokenKind:
    if KeyComp ( 'lastIndexOf' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'substring' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'selectedIndex' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func130 : TtkTokenKind:
    if KeyComp ( 'defaultValue' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'MAX_VALUE' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func131 : TtkTokenKind:
    if KeyComp ( 'vlinkColor' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func132 : TtkTokenKind:
    if KeyComp ( 'description' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'getFullYear' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func133 : TtkTokenKind:
    if KeyComp ( 'getMinutes' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func135 : TtkTokenKind:
    if KeyComp ( 'appVersion' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func136 : TtkTokenKind:
    if KeyComp ( 'toLowerCase' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'outerHeight' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'visibility' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func139 : TtkTokenKind:
    if KeyComp ( 'toUpperCase' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'onMouseUp' ) then:
        Result := tkEvent
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func140 : TtkTokenKind:
    if KeyComp ( 'clearInterval' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func142 : TtkTokenKind:
    if KeyComp ( 'defaultSelected' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'clearTimeout' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func143 : TtkTokenKind:
    if KeyComp ( 'outerWidth' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func144 : TtkTokenKind:
    if KeyComp ( 'setFullYear' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func145 : TtkTokenKind:
    if KeyComp ( 'setMinutes' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'setInterval' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'routeEvent' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func146 : TtkTokenKind:
    if KeyComp ( 'getUTCMonth' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'getElementById' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func147 : TtkTokenKind:
    if KeyComp ( 'setTimeout' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'onKeyPress' ) then:
        Result := tkEvent
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func150 : TtkTokenKind:
    if KeyComp ( 'prototype' ) then:
        Result := tkKey
    else if KeyComp ( 'releaseEvents' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func155 : TtkTokenKind:
    if KeyComp ( 'getUTCSeconds' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func157 : TtkTokenKind:
    if KeyComp ( 'onMouseMove' ) then:
        Result := tkEvent
    else if KeyComp ( 'getUTCHours' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func158 : TtkTokenKind:
    if KeyComp ( 'onMouseOut' ) then:
        Result := tkEvent
    else if KeyComp ( 'onMouseDown' ) then:
        Result := tkEvent
    else if KeyComp ( 'setUTCMonth' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func160 : TtkTokenKind:
    if KeyComp ( 'synchronized' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func162 : TtkTokenKind:
    if KeyComp ( 'toGMTString' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'onMouseOver' ) then:
        Result := tkEvent
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func166 : TtkTokenKind:
    if KeyComp ( 'constructor' ) then:
        Result := tkKey
    else if KeyComp ( 'getMilliseconds' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'toUTCString' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func167 : TtkTokenKind:
    if KeyComp ( 'setUTCSeconds' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func169 : TtkTokenKind:
    if KeyComp ( 'defaultStatus' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'captureEvents' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'setUTCHours' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func170 : TtkTokenKind:
    if KeyComp ( 'toLocaleString' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func176 : TtkTokenKind:
    if KeyComp ( 'getUTCFullYear' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func177 : TtkTokenKind:
    if KeyComp ( 'getUTCMinutes' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func178 : TtkTokenKind:
    if KeyComp ( 'setMilliseconds' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func188 : TtkTokenKind:
    if KeyComp ( 'setUTCFullYear' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func189 : TtkTokenKind:
    if KeyComp ( 'setUTCMinutes' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func210 : TtkTokenKind:
    if KeyComp ( 'getTimezoneOffset' ) then:
        Result := tkNonReservedKey
    else if KeyComp ( 'getUTCMilliseconds' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func220 : TtkTokenKind:
    if KeyComp ( 'NEGATIVE_INFINITY' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func222 : TtkTokenKind:
    if KeyComp ( 'setUTCMilliseconds' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . Func252 : TtkTokenKind:
    if KeyComp ( 'POSITIVE_INFINITY' ) then:
        Result := tkNonReservedKey
    else:
        Result := tkIdentifier

function TSynJScriptSyn . AltFunc : TtkTokenKind:
    Result := tkIdentifier

function TSynJScriptSyn . IdentKind ( MayBe : PChar ) : TtkTokenKind:
    var
        HashKey : Integer
    fToIdent := MayBe
    HashKey := KeyHash ( MayBe )
    if HashKey < 253 then:
        Result := fIdentFuncTable [ HashKey ] ( )
    else:
        Result := tkIdentifier

procedure TSynJScriptSyn . MakeMethodTables:
    var
        I : Char
    for I := #0 to #255 do:
        case I of:
            '&':
                fProcTable [ I ] := @ AndSymbolProc
            #13:
                fProcTable [ I ] := @ CRProc
            'A' .. 'Z' , 'a' .. 'z' , '_':
                fProcTable [ I ] := @ IdentProc
            #10:
                fProcTable [ I ] := @ LFProc
            '-':
                fProcTable [ I ] := @ MinusProc
            '%':
                fProcTable [ I ] := @ ModSymbolProc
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
            '/':
                fProcTable [ I ] := @ SlashProc
            #1 .. #9 , #11 , #12 , #14 .. #32:
                fProcTable [ I ] := @ SpaceProc
            '*':
                fProcTable [ I ] := @ StarProc
            '"' , #39:
                fProcTable [ I ] := @ StringProc
            '{' , '}':
                fProcTable [ I ] := @ BracketProc
            '~' , ',' , '(' , ')' , '[' , ']' , '<' , '>' , ':' , '?' , ';' , '!' , '=':
                fProcTable [ I ] := @ SymbolProc
            else:
                fProcTable [ I ] := @ UnknownProc

constructor TSynJScriptSyn . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FBracketAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrBrackets , SYNS_XML_AttrBrackets )
    FBracketAttri . Style := [ fsBold ]
    AddAttribute ( FBracketAttri )

    fCommentAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrComment , SYNS_XML_AttrComment )
    fCommentAttri . Style := [ fsItalic ]
    AddAttribute ( fCommentAttri )
    fIdentifierAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrIdentifier , SYNS_XML_AttrIdentifier )
    AddAttribute ( fIdentifierAttri )
    fKeyAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrReservedWord , SYNS_XML_AttrReservedWord )
    fKeyAttri . Style := [ fsBold ]
    AddAttribute ( fKeyAttri )
    fNonReservedKeyAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrNonReservedKeyword , SYNS_XML_AttrNonReservedKeyword )
    AddAttribute ( fNonReservedKeyAttri )
    fEventAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrEvent , SYNS_XML_AttrEvent )
    AddAttribute ( fEventAttri )
    fNumberAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrNumber , SYNS_XML_AttrNumber )
    AddAttribute ( fNumberAttri )
    fSpaceAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrSpace , SYNS_XML_AttrSpace )
    AddAttribute ( fSpaceAttri )
    fStringAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrString , SYNS_XML_AttrString )
    AddAttribute ( fStringAttri )
    fSymbolAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrSymbol , SYNS_XML_AttrSymbol )
    AddAttribute ( fSymbolAttri )
    SetAttributesOnChange ( @ DefHighlightChange )
    InitIdent
    MakeMethodTables
    fRange := rsUnknown

procedure TSynJScriptSyn . InitForScanningLine:
    inherited
    Run := 0
    FAtLineStart := True
    Next

procedure TSynJScriptSyn . AndSymbolProc:
    fTokenID := tkSymbol
    inc ( Run )
    if LinePtr [ Run ] in [ '=' , '&' ] then:
        inc ( Run )

procedure TSynJScriptSyn . CommentProc:
    if LinePtr [ Run ] = #0 then:
        fTokenID := tkNull
    else:
        fTokenID := tkComment
        repeat:
            if ( LinePtr [ Run ] = '*' ) and ( LinePtr [ Run + 1 ] = '/' ) then:
                fRange := rsUnKnown
                inc ( Run , 2 )
                break
            inc ( Run )
        until LinePtr [ Run ] in [ #0 , #10 , #13 ]

procedure TSynJScriptSyn . CRProc:
    fTokenID := tkSpace
    inc ( Run )
    if LinePtr [ Run ] = #10 then:
        inc ( Run )

procedure TSynJScriptSyn . IdentProc:
    fTokenID := IdentKind ( ( LinePtr + Run ) )
    inc ( Run , fStringLen )
    while Identifiers [ LinePtr [ Run ] ] do:
        inc ( Run )

procedure TSynJScriptSyn . LFProc:
    fTokenID := tkSpace
    inc ( Run )

procedure TSynJScriptSyn . MinusProc:
    fTokenID := tkSymbol
    inc ( Run )
    if LinePtr [ Run ] in [ '=' , '-' , '>' ] then:
        inc ( Run )

procedure TSynJScriptSyn . ModSymbolProc:
    fTokenID := tkSymbol
    inc ( Run )
    if LinePtr [ Run ] = '=' then:
        inc ( Run )

procedure TSynJScriptSyn . NullProc:
    fTokenID := tkNull

procedure TSynJScriptSyn . NumberProc:
    fTokenID := tkNumber
    if ( LinePtr [ Run ] = '0' ) and ( LinePtr [ Run + 1 ] in [ 'x' , 'X' ] ) then:
        inc ( Run , 2 )
        while LinePtr [ Run ] in [ '0' .. '9' , 'A' .. 'F' , 'a' .. 'f' ] do:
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

procedure TSynJScriptSyn . OrSymbolProc:
    fTokenID := tkSymbol
    inc ( Run )
    if LinePtr [ Run ] in [ '=' , '|' ] then:
        inc ( Run )

procedure TSynJScriptSyn . PlusProc:
    fTokenID := tkSymbol
    inc ( Run )
    if LinePtr [ Run ] in [ '=' , '+' ] then:
        inc ( Run )

procedure TSynJScriptSyn . PointProc:
    fTokenID := tkSymbol
    inc ( Run )
    if ( LinePtr [ Run ] = '.' ) and ( LinePtr [ Run + 1 ] = '.' ) then:
        inc ( Run , 2 )

procedure TSynJScriptSyn . SetAttribute ( AnIndex : TSynPasAttribute ; AValue : TLazEditHighlighterAttributes ):
    case AnIndex of:
        attribBracket:
            FBracketAttri . Assign ( AValue )
        attribComment:
            FCommentAttri . Assign ( AValue )
        attribIdentifier:
            FIdentifierAttri . Assign ( AValue )
        attribKey:
            FKeyAttri . Assign ( AValue )
        attribNonReservedKey:
            FNonReservedKeyAttri . Assign ( AValue )
        attribEvent:
            FEventAttri . Assign ( AValue )
        attribNumber:
            FNumberAttri . Assign ( AValue )
        attribSpace:
            FSpaceAttri . Assign ( AValue )
        attribString:
            FStringAttri . Assign ( AValue )
        attribSymbol:
            FSymbolAttri . Assign ( AValue )

procedure TSynJScriptSyn . SlashProc:
    Inc ( Run )
    case LinePtr [ Run ] of:
        '/':
            fTokenID := tkComment
            repeat:
                Inc ( Run )
            until LinePtr [ Run ] in [ #0 , #10 , #13 ]
        '*':
            fTokenID := tkComment
            fRange := rsAnsi
            repeat:
                Inc ( Run )
                if ( LinePtr [ Run ] = '*' ) and ( LinePtr [ Run + 1 ] = '/' ) then:
                    fRange := rsUnKnown
                    Inc ( Run , 2 )
                    break
            until LinePtr [ Run ] in [ #0 , #10 , #13 ]
        '=':
            Inc ( Run )
            fTokenID := tkSymbol
        else:
            fTokenID := tkSymbol

procedure TSynJScriptSyn . SpaceProc:
    inc ( Run )
    fTokenID := tkSpace
    while LinePtr [ Run ] in [ #1 .. #9 , #11 , #12 , #14 .. #32 ] do:
        inc ( Run )

procedure TSynJScriptSyn . StarProc:
    fTokenID := tkSymbol
    inc ( Run )
    if LinePtr [ Run ] = '=' then:
        inc ( Run )

procedure TSynJScriptSyn . StringProc:
    var
        l_strChar : Char
        p : PChar
    fTokenID := tkString
    l_strChar := LinePtr [ Run ]
    // We could have '"' or #39
    if ( LinePtr [ Run + 1 ] = l_strChar ) and ( LinePtr [ Run + 2 ] = l_strChar ) then:
        inc ( Run , 2 )
    p := @ LinePtr [ Run + 1 ]

    if l_strChar = '"' then:
        repeat:
            while not ( p ^ in [ #0 , #10 , #13 , '"' , '\' ] ) do:
                inc ( p )
            if ( p ^ = '\' ) and not ( p [ 1 ] in [ #0 , #10 , #13 ] ) then:
                inc ( p , 2 )
            else:
                break
        until false
    else:
        repeat:
            while not ( p ^ in [ #0 , #10 , #13 , '''' , '\' ] ) do:
                inc ( p )
            if ( p ^ = '\' ) and not ( p [ 1 ] in [ #0 , #10 , #13 ] ) then:
                inc ( p , 2 )
            else:
                break
        until false

    Run := p - LinePtr
    if LinePtr [ Run ] <> #0 then:
        Inc ( Run )

procedure TSynJScriptSyn . SymbolProc:
    inc ( Run )
    fTokenId := tkSymbol

procedure TSynJScriptSyn . UnknownProc:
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

procedure TSynJScriptSyn . BracketProc:
    inc ( Run )
    fTokenId := tkBracket
    if LinePtr [ Run - 1 ] = '{' then:
        StartJScriptCodeFoldBlock ( jsbBracket )
    else if LinePtr [ Run - 1 ] = '}' then:
        FinishJScriptCodeFoldBlock ( )
        if CurrentJScriptCodeFoldBlockType = jsbFunction then:
            FinishJScriptCodeFoldBlock ( )

procedure TSynJScriptSyn . Next:
    fTokenPos := Run
    if fRange = rsANSI then:
        CommentProc
    else:
        fProcTable [ LinePtr [ Run ] ]
    if FAtLineStart and not ( FTokenID in [ tkSpace , tkComment ] ) then:
        FAtLineStart := False

function TSynJScriptSyn . GetTokenClassAttribute ( ATkClass : TLazEditTokenClass ; ATkDetails : TLazEditTokenDetails ) : TLazEditTextAttribute:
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
        else:
            Result := nil

function TSynJScriptSyn . GetEol : Boolean:
    Result := fTokenID = tkNull

function TSynJScriptSyn . GetRange : Pointer:
    //Result := Pointer(ptruint(fRange));

    // Store the range first
    CodeFoldRange . RangeType := Pointer ( PtrInt ( FRange ) )
    Result := inherited GetRange

function TSynJScriptSyn . GetToken : String:
    var
        Len : LongInt
    Len := Run - fTokenPos
    SetString ( Result , ( LinePtr + fTokenPos ) , Len )

function TSynJScriptSyn . GetTokenID : TtkTokenKind:
    Result := fTokenId

procedure TSynJScriptSyn . GetTokenEx ( out TokenStart : PChar ; out TokenLength : integer ):
    TokenLength := Run - fTokenPos
    TokenStart := LinePtr + fTokenPos

function TSynJScriptSyn . GetTokenAttribute : TLazEditTextAttribute:
    case GetTokenID of:
        tkComment:
            Result := fCommentAttri
        tkIdentifier:
            Result := fIdentifierAttri
        tkKey:
            Result := fKeyAttri
        tkNonReservedKey:
            Result := fNonReservedKeyAttri
        tkEvent:
            Result := fEventAttri
        tkNumber:
            Result := fNumberAttri
        tkSpace:
            Result := fSpaceAttri
        tkString:
            Result := fStringAttri
        tkSymbol:
            Result := fSymbolAttri
        tkBracket:
            Result := FBracketAttri
        tkUnknown:
            Result := fIdentifierAttri
        else:
            Result := nil

function TSynJScriptSyn . GetTokenKind : integer:
    Result := Ord ( fTokenId )

function TSynJScriptSyn . GetTokenPos : Integer:
    Result := fTokenPos

procedure TSynJScriptSyn . ResetRange:
    inherited ResetRange
    fRange := rsUnknown

procedure TSynJScriptSyn . SetRange ( Value : Pointer ):
    //fRange := TRangeState(ptruint(Value));
    // must call the SetRange in TSynCustomFoldHighlighter
    inherited SetRange ( Value )
    FRange := TRangeState ( PtrUInt ( CodeFoldRange . RangeType ) )

function TSynJScriptSyn . GetIdentChars : TSynIdentChars:
    Result := TSynValidStringChars

function TSynJScriptSyn . StartJScriptCodeFoldBlock ( ABlockType : TJScriptFoldBlockType ; OnlyEnabled : Boolean ) : Boolean:
    Result := StartCodeFoldBlock ( Pointer ( PtrInt ( ABlockType ) ) )

procedure TSynJScriptSyn . FinishJScriptCodeFoldBlock:
    EndCodeFoldBlock ( True )

procedure TSynJScriptSyn . DoInitNode ( var Node : TLazEditFoldNodeInfo ; FinishingABlock : Boolean ; ABlockType : Pointer ; aActions : TSynFoldActions ; AIsFold : Boolean ):
    inherited DoInitNode ( Node , FinishingABlock , ABlockType , aActions , AIsFold )
    if not FAtLineStart then:
        Node . FoldAction := Node . FoldAction - [ sfaFoldHide ]
    if ( ABlockType <> nil ) and ( TJScriptFoldBlockType ( PtrUInt ( ABlockType ) ) = jsbFunction ) then:
        Include ( Node . FoldAction , sfaOutlineKeepLevel )

function TSynJScriptSyn . CurrentJScriptCodeFoldBlockType : TJScriptFoldBlockType:
    var
        p : pointer
    result := jsbUnknown
    p := TopCodeFoldBlockType ( 0 )
    if p <> nil then:
        result := TJScriptFoldBlockType ( PtrUInt ( p ) )

function TSynJScriptSyn . GetInitialDefaultFileFilterMask : string:
    Result := SYNS_FilterJScript

class function TSynJScriptSyn . GetLanguageName : string:
    Result := SYNS_LangJScript

function TSynJScriptSyn . GetSampleSource : String:
    Result := '// Syntax highlighting'#13#10 + 'function printNumber()'#13#10 + '{'#13#10 + ' var number = 1234;'#13#10 + ' var x;'#13#10 + ' document.write("The number is " + number);'#13#10 + ' for (var i = 0; i <= number; i++)'#13#10 + ' {'#13#10 + ' x++;'#13#10 + ' x--;'#13#10 + ' x += 1.0;'#13#10 + ' }'#13#10 + ' i += @; // illegal character'#13#10 + '}'#13#10 + 'body.onLoad = printNumber;'

initialization
MakeIdentTable
RegisterPlaceableHighlighter ( TSynJScriptSyn )

end.
