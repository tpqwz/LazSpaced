{-------------------------------------------------------------------------------
The contents of this file are subject to the Mozilla Public License
Version 1.1 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at
http://www.mozilla.org/MPL/

Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License for
the specific language governing rights and limitations under the License.

The Original Code is: SynHighlighterHTML.pas, released 2000-04-10.
The Original Code is based on the hkHTMLSyn.pas file from the
mwEdit component suite by Martin Waldenburg and other developers, the Initial
Author of this file is Hideo Koiso.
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
@abstract(Provides an HTML highlighter for SynEdit)
@author(Hideo Koiso, converted to SynEdit by Michael Hieke)
@created(1999-11-02, converted to SynEdit 2000-04-10)
@lastmod(2000-06-23)
The SynHighlighterHTML unit provides SynEdit with an HTML highlighter.
}
unit SynHighlighterHTML

{$I synedit.inc}

interface

uses SysUtils , Classes , Math , Graphics , SynEditTypes , SynEditHighlighter , SynEditHighlighterXMLBase , SynEditHighlighterFoldBase , SynEditStrConst , LazEditTextAttributes , LazEditHighlighter , LazEditFoldHighlighter , LazEditMiscProcs

const
    MAX_ESCAPEAMPS = 109

    {   &   }
    {   >   }
    {   <   }
    {   "   }
    {      }
    { space }
    {   ©   }
    {   ®   }
    {   À   }
    {   Á   }
    {   Â   }
    {   Ã   }
    {   Ä   }
    {   Å   }
    {   Æ   }
    {   Ç   }
    {   È   }
    {   É   }
    {   Ê   }
    {   Ë   }
    {   Ì   }
    {   Í   }
    {   Î   }
    {   Ï   }
    {   Ð   }
    {   Ñ   }
    {   Ò   }
    {   Ó   }
    {   Ô   }
    {   Õ   }
    {   Ö   }
    {   Ø   }
    {   Ù   }
    {   Ú   }
    {   Û   }
    {   Ü   }
    {   Ý   }
    {   Þ   }
    {   ß   }
    {   à   }
    {   á   }
    {   â   }
    {   ã   }
    {   ä   }
    {   å   }
    {   æ   }
    {   ç   }
    {   è   }
    {   é   }
    {   ê   }
    {   ë   }
    {   ì   }
    {   í   }
    {   î   }
    {   ï   }
    {   ð   }
    {   ñ   }
    {   ò   }
    {   ó   }
    {   ô   }
    {   õ   }
    {   ö   }
    {   ø   }
    {   ù   }
    {   ú   }
    {   û   }
    {   ü   }
    {   ý   }
    {   þ   }
    {   ÿ   }
    {   ¡   }
    {   ¢   }
    {   £   }
    {   ¤   }
    {   ¥   }
    {   ¦   }
    {   §   }
    {   ¨   }
    {   ª   }
    {   «   }
    {   ¬   }
    {   ¯   }
    {   °   }
    {   ±   }
    {   ²   }
    {   ³   }
    {   ´   }
    {   µ   }
    {   ·   }
    {   ¸   }
    {   ¹   }
    {   º   }
    {   »   }
    {   ¼   }
    {   ½   }
    {   ¾   }
    {   ¿   }
    {   ×   }
    {   ÷   }
    {      }
    EscapeAmps : array [ 0 .. MAX_ESCAPEAMPS - 1 ] of PChar = ( ( '&amp;' ) , ( '&lt;' ) , ( '&gt;' ) , ( '&quot;' ) , ( '&trade;' ) , ( '&nbsp;' ) , ( '&copy;' ) , ( '&reg;' ) , ( '&Agrave;' ) , ( '&Aacute;' ) , ( '&Acirc;' ) , ( '&Atilde;' ) , ( '&Auml;' ) , ( '&Aring;' ) , ( '&AElig;' ) , ( '&Ccedil;' ) , ( '&Egrave;' ) , ( '&Eacute;' ) , ( '&Ecirc;' ) , ( '&Euml;' ) , ( '&Igrave;' ) , ( '&Iacute;' ) , ( '&Icirc;' ) , ( '&Iuml;' ) , ( '&ETH;' ) , ( '&Ntilde;' ) , ( '&Ograve;' ) , ( '&Oacute;' ) , ( '&Ocirc;' ) , ( '&Otilde;' ) , ( '&Ouml;' ) , ( '&Oslash;' ) , ( '&Ugrave;' ) , ( '&Uacute;' ) , ( '&Ucirc;' ) , ( '&Uuml;' ) , ( '&Yacute;' ) , ( '&THORN;' ) , ( '&szlig;' ) , ( '&agrave;' ) , ( '&aacute;' ) , ( '&acirc;' ) , ( '&atilde;' ) , ( '&auml;' ) , ( '&aring;' ) , ( '&aelig;' ) , ( '&ccedil;' ) , ( '&egrave;' ) , ( '&eacute;' ) , ( '&ecirc;' ) , ( '&euml;' ) , ( '&igrave;' ) , ( '&iacute;' ) , ( '&icirc;' ) , ( '&iuml;' ) , ( '&eth;' ) , ( '&ntilde;' ) , ( '&ograve;' ) , ( '&oacute;' ) , ( '&ocirc;' ) , ( '&otilde;' ) , ( '&ouml;' ) , ( '&oslash;' ) , ( '&ugrave;' ) , ( '&uacute;' ) , ( '&ucirc;' ) , ( '&uuml;' ) , ( '&yacute;' ) , ( '&thorn;' ) , ( '&yuml;' ) , ( '&iexcl;' ) , ( '&cent;' ) , ( '&pound;' ) , ( '&curren;' ) , ( '&yen;' ) , ( '&brvbar;' ) , ( '&sect;' ) , ( '&uml;' ) , ( '&ordf;' ) , ( '&laquo;' ) , ( '&shy;' ) , ( '&macr;' ) , ( '&deg;' ) , ( '&plusmn;' ) , ( '&sup2;' ) , ( '&sup3;' ) , ( '&acute;' ) , ( '&micro;' ) , ( '&middot;' ) , ( '&cedil;' ) , ( '&sup1;' ) , ( '&ordm;' ) , ( '&raquo;' ) , ( '&frac14;' ) , ( '&frac12;' ) , ( '&frac34;' ) , ( '&iquest;' ) , ( '&times;' ) , ( '&divide' ) , ( '&euro;' ) , ( '&permil;' ) , ( '&bdquo;' ) , ( '&rdquo;' ) , ( '&lsquo;' ) , ( '&rsquo;' ) , ( '&ndash;' ) , ( '&mdash;' ) , ( '&bull;' ) , ( '&ldots;' ) )

type
    TtkTokenKind = ( tkAmpersand , tkASP , tkCDATA , tkComment , tkIdentifier , tkKey , tkNull , tkSpace , tkString , tkSymbol , tkText , tkUndefKey , tkValue , tkDOCTYPE )

    TRangeState = ( rsAmpersand , rsASP , rsCDATA , rsComment , rsKey , rsParam , rsQuotedParam , rsText , rsUnKnown , rsValue , rsDOCTYPE )

    // <foo>...</node>
    // <!-- -->
    // <% asp  %>
    // <![CDATA[ data ]]>
    // <!DOCTYPE data>
    // internal types / not configurable
    THtmlCodeFoldBlockType = ( cfbtHtmlNode , cfbtHtmlComment , cfbtHtmlAsp , cfbtHtmlCDATA , cfbtHtmlDOCTYPE , cfbtHtmlNone )

    TProcTableProc = procedure of object
    TIdentFuncTableFunc = function : TtkTokenKind of object

    TSynHTMLSynMode = ( shmHtml , shmXHtml )

    { TSynHTMLSyn }

    TSynHTMLSyn = class ( TSynCustomXmlHighlighter ):
        private
        type
            TSynPasAttribute = ( attribAnd , attribASP , attribCDATA , attribDOCTYPE , attribDOCTYPEHeader , attribComment , attribIdentifier , attribKey , attribSpace , attribSymbol , attribText , attribUndefKey , attribValue )
        private
        FMode : TSynHTMLSynMode
        fSimpleTag : Boolean
        fAndCode : Integer
        fRange : TRangeState
        fLineLen : integer
        fProcTable : array [ #0 .. #255 ] of TProcTableProc
        Run : Longint
        Temp : PChar
        fStringLen : Integer
        fToIdent : PChar
        fIdentFuncTable : array [ 0 .. 255 ] of TIdentFuncTableFunc
        fTokenPos : Integer
        fTokenID : TtkTokenKind
        fAndAttri : TLazEditHighlighterAttributes
        fASPAttri : TLazEditHighlighterAttributes
        fCDATAAttri : TLazEditHighlighterAttributes
        fDOCTYPEAttri : TLazEditHighlighterAttributes
        fCommentAttri : TLazEditHighlighterAttributes
        fIdentifierAttri : TLazEditHighlighterAttributes
        fKeyAttri : TLazEditHighlighterAttributes
        fSpaceAttri : TLazEditHighlighterAttributes
        fSymbolAttri : TLazEditHighlighterAttributes
        fTextAttri : TLazEditHighlighterAttributes
        fUndefKeyAttri : TLazEditHighlighterAttributes
        fValueAttri : TLazEditHighlighterAttributes

        function KeyHash ( ToHash : PChar ) : Integer
        function KeyComp ( const aKey : string ) : Boolean
        function Func1 : TtkTokenKind
        function Func2 : TtkTokenKind
        function Func8 : TtkTokenKind
        function Func9 : TtkTokenKind
        function Func10 : TtkTokenKind
        function Func11 : TtkTokenKind
        function Func12 : TtkTokenKind
        function Func13 : TtkTokenKind
        function Func14 : TtkTokenKind
        function Func15 : TtkTokenKind
        function Func16 : TtkTokenKind
        function Func17 : TtkTokenKind
        function Func18 : TtkTokenKind
        function Func19 : TtkTokenKind
        function Func20 : TtkTokenKind
        function Func21 : TtkTokenKind
        function Func23 : TtkTokenKind
        function Func24 : TtkTokenKind
        function Func25 : TtkTokenKind
        function Func26 : TtkTokenKind
        function Func27 : TtkTokenKind
        function Func28 : TtkTokenKind
        function Func29 : TtkTokenKind
        function Func30 : TtkTokenKind
        function Func31 : TtkTokenKind
        function Func32 : TtkTokenKind
        function Func33 : TtkTokenKind
        function Func34 : TtkTokenKind
        function Func35 : TtkTokenKind
        function Func37 : TtkTokenKind
        function Func38 : TtkTokenKind
        function Func39 : TtkTokenKind
        function Func40 : TtkTokenKind
        function Func41 : TtkTokenKind
        function Func42 : TtkTokenKind
        function Func43 : TtkTokenKind
        function Func46 : TtkTokenKind
        function Func47 : TtkTokenKind
        function Func48 : TtkTokenKind
        function Func49 : TtkTokenKind
        function Func50 : TtkTokenKind
        function Func52 : TtkTokenKind
        function Func53 : TtkTokenKind
        function Func55 : TtkTokenKind
        function Func56 : TtkTokenKind
        function Func57 : TtkTokenKind
        function Func58 : TtkTokenKind
        function Func60 : TtkTokenKind
        function Func61 : TtkTokenKind
        function Func62 : TtkTokenKind
        function Func63 : TtkTokenKind
        function Func64 : TtkTokenKind
        function Func65 : TtkTokenKind
        function Func66 : TtkTokenKind
        function Func67 : TtkTokenKind
        function Func68 : TtkTokenKind
        function Func70 : TtkTokenKind
        function Func76 : TtkTokenKind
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
        function Func100 : TtkTokenKind
        function Func105 : TtkTokenKind
        function Func107 : TtkTokenKind
        function Func110 : TtkTokenKind
        function Func113 : TtkTokenKind
        function Func114 : TtkTokenKind
        function Func117 : TtkTokenKind
        function Func121 : TtkTokenKind
        function Func128 : TtkTokenKind
        function AltFunc : TtkTokenKind
        function IdentKind ( MayBe : PChar ) : TtkTokenKind
        procedure InitIdent
        procedure MakeMethodTables
        procedure ASPProc
        procedure CDATAProc
        procedure DOCTYPEProc
        procedure SetAttribute ( AnIndex : TSynPasAttribute ; AValue : TLazEditHighlighterAttributes )
        procedure SetMode ( const AValue : TSynHTMLSynMode )
        procedure TextProc
        procedure CommentProc
        procedure SlashProc
        procedure BraceCloseProc
        procedure BraceOpenProc
        procedure CRProc
        procedure EqualProc
        procedure IdentProc
        procedure LFProc
        procedure NullProc
        procedure SpaceProc
        procedure StringProc
        procedure AmpersandProc
        protected
        function GetIdentChars : TSynIdentChars; override;
        protected
        // folding
        procedure CreateRootCodeFoldBlock; override;
        function GetFoldConfigInstance ( Index : Integer ) : TSynCustomFoldConfig; override;
        function StartHtmlCodeFoldBlock ( ABlockType : THtmlCodeFoldBlockType ) : Boolean
        function StartHtmlNodeCodeFoldBlock ( ABlockType : THtmlCodeFoldBlockType ; OpenPos : Integer ; AName : String ) : Boolean
        procedure EndHtmlNodeCodeFoldBlock ( ClosePos : Integer = - 1 ; AName : String = '' )
        function TopHtmlCodeFoldBlockType ( DownIndex : Integer = 0 ) : THtmlCodeFoldBlockType

        function GetFoldConfigCount : Integer; override;
        function GetFoldConfigInternalCount : Integer; override;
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
        function GetToken : string; override;
        procedure GetTokenEx ( out TokenStart : PChar ; out TokenLength : integer ); override;
        function GetTokenAttribute : TLazEditTextAttribute; override;
        function GetTokenKind : integer; override;
        function GetTokenPos : Integer; override;
        procedure Next; override;
        procedure SetRange ( Value : Pointer ); override;
        procedure ReSetRange; override;
        function GetBracketContextAt ( const ALineIdx : TLineIdx ; const ALogX : IntPos ; const AByteLen : Integer ; const AKind : integer ; var AFlags : TLazEditBracketInfoFlags ; out AContext , ANestLevel : Integer ; var InternalInfo : PtrUInt ) : Boolean; override;
        property IdentChars
        published
        property AndAttri : TLazEditHighlighterAttributes index attribAnd read fAndAttri write SetAttribute
        property ASPAttri : TLazEditHighlighterAttributes index attribASP read fASPAttri write SetAttribute
        property CDATAAttri : TLazEditHighlighterAttributes index attribCDATA read fCDATAAttri write SetAttribute
        property DOCTYPEAttri : TLazEditHighlighterAttributes index attribDOCTYPE read fDOCTYPEAttri write SetAttribute
        property CommentAttri : TLazEditHighlighterAttributes index attribComment read fCommentAttri write SetAttribute
        property IdentifierAttri : TLazEditHighlighterAttributes index attribIdentifier read fIdentifierAttri write SetAttribute
        property KeyAttri : TLazEditHighlighterAttributes index attribKey read fKeyAttri write SetAttribute
        property SpaceAttri : TLazEditHighlighterAttributes index attribSpace read fSpaceAttri write SetAttribute
        property SymbolAttri : TLazEditHighlighterAttributes index attribSymbol read fSymbolAttri write SetAttribute
        property TextAttri : TLazEditHighlighterAttributes index attribText read fTextAttri write SetAttribute
        property UndefKeyAttri : TLazEditHighlighterAttributes index attribUndefKey read fUndefKeyAttri write SetAttribute
        property ValueAttri : TLazEditHighlighterAttributes index attribValue read fValueAttri write SetAttribute
        property Mode : TSynHTMLSynMode read FMode write SetMode default shmHtml

implementation

var
    mHashTable : array [ #0 .. #255 ] of Integer

procedure MakeIdentTable:
    var
        i : Char
    for i := #0 to #255 do:
        case i of:
            'a' .. 'z' , 'A' .. 'Z':
                mHashTable [ i ] := ( Ord ( UpCase ( i ) ) - 64 )
            '!':
                mHashTable [ i ] := $7B
            else:
                mHashTable [ Char ( i ) ] := 0

procedure TSynHTMLSyn . InitIdent:
    var
        i : Integer
    for i := 0 to 255 do:
        case i of:
            1:
                fIdentFuncTable [ i ] := @ Func1
            2:
                fIdentFuncTable [ i ] := @ Func2
            8:
                fIdentFuncTable [ i ] := @ Func8
            9:
                fIdentFuncTable [ i ] := @ Func9
            10:
                fIdentFuncTable [ i ] := @ Func10
            11:
                fIdentFuncTable [ i ] := @ Func11
            12:
                fIdentFuncTable [ i ] := @ Func12
            13:
                fIdentFuncTable [ i ] := @ Func13
            14:
                fIdentFuncTable [ i ] := @ Func14
            15:
                fIdentFuncTable [ i ] := @ Func15
            16:
                fIdentFuncTable [ i ] := @ Func16
            17:
                fIdentFuncTable [ i ] := @ Func17
            18:
                fIdentFuncTable [ i ] := @ Func18
            19:
                fIdentFuncTable [ i ] := @ Func19
            20:
                fIdentFuncTable [ i ] := @ Func20
            21:
                fIdentFuncTable [ i ] := @ Func21
            23:
                fIdentFuncTable [ i ] := @ Func23
            24:
                fIdentFuncTable [ i ] := @ Func24
            25:
                fIdentFuncTable [ i ] := @ Func25
            26:
                fIdentFuncTable [ i ] := @ Func26
            27:
                fIdentFuncTable [ i ] := @ Func27
            28:
                fIdentFuncTable [ i ] := @ Func28
            29:
                fIdentFuncTable [ i ] := @ Func29
            30:
                fIdentFuncTable [ i ] := @ Func30
            31:
                fIdentFuncTable [ i ] := @ Func31
            32:
                fIdentFuncTable [ i ] := @ Func32
            33:
                fIdentFuncTable [ i ] := @ Func33
            34:
                fIdentFuncTable [ i ] := @ Func34
            35:
                fIdentFuncTable [ i ] := @ Func35
            37:
                fIdentFuncTable [ i ] := @ Func37
            38:
                fIdentFuncTable [ i ] := @ Func38
            39:
                fIdentFuncTable [ i ] := @ Func39
            40:
                fIdentFuncTable [ i ] := @ Func40
            41:
                fIdentFuncTable [ i ] := @ Func41
            42:
                fIdentFuncTable [ i ] := @ Func42
            43:
                fIdentFuncTable [ i ] := @ Func43
            46:
                fIdentFuncTable [ i ] := @ Func46
            47:
                fIdentFuncTable [ i ] := @ Func47
            48:
                fIdentFuncTable [ i ] := @ Func48
            49:
                fIdentFuncTable [ i ] := @ Func49
            50:
                fIdentFuncTable [ i ] := @ Func50
            52:
                fIdentFuncTable [ i ] := @ Func52
            53:
                fIdentFuncTable [ i ] := @ Func53
            55:
                fIdentFuncTable [ i ] := @ Func55
            56:
                fIdentFuncTable [ i ] := @ Func56
            57:
                fIdentFuncTable [ i ] := @ Func57
            58:
                fIdentFuncTable [ i ] := @ Func58
            60:
                fIdentFuncTable [ i ] := @ Func60
            61:
                fIdentFuncTable [ i ] := @ Func61
            62:
                fIdentFuncTable [ i ] := @ Func62
            63:
                fIdentFuncTable [ i ] := @ Func63
            64:
                fIdentFuncTable [ i ] := @ Func64
            65:
                fIdentFuncTable [ i ] := @ Func65
            66:
                fIdentFuncTable [ i ] := @ Func66
            67:
                fIdentFuncTable [ i ] := @ Func67
            68:
                fIdentFuncTable [ i ] := @ Func68
            70:
                fIdentFuncTable [ i ] := @ Func70
            76:
                fIdentFuncTable [ i ] := @ Func76
            78:
                fIdentFuncTable [ i ] := @ Func78
            79:
                fIdentFuncTable [ i ] := @ Func79
            80:
                fIdentFuncTable [ i ] := @ Func80
            81:
                fIdentFuncTable [ i ] := @ Func81
            82:
                fIdentFuncTable [ i ] := @ Func82
            83:
                fIdentFuncTable [ i ] := @ Func83
            84:
                fIdentFuncTable [ i ] := @ Func84
            85:
                fIdentFuncTable [ i ] := @ Func85
            86:
                fIdentFuncTable [ i ] := @ Func86
            87:
                fIdentFuncTable [ i ] := @ Func87
            88:
                fIdentFuncTable [ i ] := @ Func88
            89:
                fIdentFuncTable [ i ] := @ Func89
            90:
                fIdentFuncTable [ i ] := @ Func90
            91:
                fIdentFuncTable [ i ] := @ Func91
            92:
                fIdentFuncTable [ i ] := @ Func92
            93:
                fIdentFuncTable [ i ] := @ Func93
            94:
                fIdentFuncTable [ i ] := @ Func94
            100:
                fIdentFuncTable [ i ] := @ Func100
            105:
                fIdentFuncTable [ i ] := @ Func105
            107:
                fIdentFuncTable [ i ] := @ Func107
            110:
                fIdentFuncTable [ i ] := @ Func110
            113:
                fIdentFuncTable [ i ] := @ Func113
            114:
                fIdentFuncTable [ i ] := @ Func114
            117:
                fIdentFuncTable [ i ] := @ Func117
            121:
                fIdentFuncTable [ i ] := @ Func121
            128:
                fIdentFuncTable [ i ] := @ Func128
            else:
                fIdentFuncTable [ i ] := @ AltFunc

function TSynHTMLSyn . KeyHash ( ToHash : PChar ) : Integer:
    Result := 0
    While ( ToHash ^ In [ 'a' .. 'z' , 'A' .. 'Z' ] ) do:
        Inc ( Result , mHashTable [ ToHash ^ ] )
        Inc ( ToHash )
    While ( ToHash ^ In [ '0' .. '9' ] ) do:
        Inc ( Result , ( Ord ( ToHash ^ ) - Ord ( '0' ) ) )
        Inc ( ToHash )
    fStringLen := ( ToHash - fToIdent )

function TSynHTMLSyn . KeyComp ( const aKey : string ) : Boolean:
    var
        i : Integer
    Temp := fToIdent
    if ( Length ( aKey ) = fStringLen ) then:
        Result := True
        For i := 1 To fStringLen do:
            if ( mHashTable [ Temp ^ ] <> mHashTable [ aKey [ i ] ] ) then:
                Result := False
                Break
            Inc ( Temp )
    else:
        Result := False

function TSynHTMLSyn . Func1 : TtkTokenKind:
    if KeyComp ( 'A' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func2 : TtkTokenKind:
    if KeyComp ( 'B' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func8 : TtkTokenKind:
    if KeyComp ( 'DD' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func9 : TtkTokenKind:
    if KeyComp ( 'I' ) Or KeyComp ( 'H1' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func10 : TtkTokenKind:
    if KeyComp ( 'H2' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func11 : TtkTokenKind:
    if KeyComp ( 'H3' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func12 : TtkTokenKind:
    if KeyComp ( 'H4' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func13 : TtkTokenKind:
    if KeyComp ( 'H5' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func14 : TtkTokenKind:
    if KeyComp ( 'H6' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func15 : TtkTokenKind:
    if KeyComp ( 'BDI' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func16 : TtkTokenKind:
    if KeyComp ( 'DL' ) Or KeyComp ( 'P' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func17 : TtkTokenKind:
    if KeyComp ( 'KBD' ) Or KeyComp ( 'Q' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func18 : TtkTokenKind:
    if KeyComp ( 'BIG' ) Or KeyComp ( 'EM' ) Or KeyComp ( 'HEAD' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func19 : TtkTokenKind:
    if KeyComp ( 'S' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func20 : TtkTokenKind:
    if KeyComp ( 'BR' ) then:
        Result := tkKey
        fSimpleTag := True
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func21 : TtkTokenKind:
    if KeyComp ( 'DEL' ) Or KeyComp ( 'LI' ) Or KeyComp ( 'U' ) Or KeyComp ( 'BDO' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func23 : TtkTokenKind:
    if KeyComp ( 'ABBR' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func24 : TtkTokenKind:
    if KeyComp ( 'DFN' ) Or KeyComp ( 'DT' ) Or KeyComp ( 'TD' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func25 : TtkTokenKind:
    if KeyComp ( 'AREA' ) then:
        Result := tkKey
        fSimpleTag := True
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func26 : TtkTokenKind:
    if KeyComp ( 'HR' ) then:
        Result := tkKey
        fSimpleTag := True
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func27 : TtkTokenKind:
    if KeyComp ( 'BASE' ) then:
        Result := tkKey
        fSimpleTag := True
    else if KeyComp ( 'CODE' ) Or KeyComp ( 'OL' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func28 : TtkTokenKind:
    if KeyComp ( 'TH' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func29 : TtkTokenKind:
    if KeyComp ( 'IMG' ) or KeyComp ( 'EMBED' ) then:
        Result := tkKey
        fSimpleTag := True
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func30 : TtkTokenKind:
    if KeyComp ( 'COL' ) then:
        Result := tkKey
        fSimpleTag := True
    else if KeyComp ( 'MAP' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func31 : TtkTokenKind:
    if KeyComp ( 'DIR' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func32 : TtkTokenKind:
    if KeyComp ( 'LABEL' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func33 : TtkTokenKind:
    if KeyComp ( 'UL' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func34 : TtkTokenKind:
    if KeyComp ( 'RP' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func35 : TtkTokenKind:
    if KeyComp ( 'DIV' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func37 : TtkTokenKind:
    if KeyComp ( 'CITE' ) Or KeyComp ( 'NAV' ) Or KeyComp ( 'MAIN' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func38 : TtkTokenKind:
    if KeyComp ( 'THEAD' ) Or KeyComp ( 'TR' ) Or KeyComp ( 'ASIDE' ) Or KeyComp ( 'RT' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func39 : TtkTokenKind:
    if KeyComp ( 'META' ) then:
        Result := tkKey
        fSimpleTag := True
    else if KeyComp ( 'PRE' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func40 : TtkTokenKind:
    if KeyComp ( 'TABLE' ) Or KeyComp ( 'TT' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func41 : TtkTokenKind:
    if KeyComp ( 'VAR' ) Or KeyComp ( 'HEADER' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func42 : TtkTokenKind:
    if KeyComp ( 'INS' ) Or KeyComp ( 'SUB' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func43 : TtkTokenKind:
    if KeyComp ( 'FRAME' ) then:
        Result := tkKey
        fSimpleTag := True
    else if KeyComp ( 'WBR' ) then:
        Result := tkKey
        fSimpleTag := True
    else if KeyComp ( 'MARK' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func46 : TtkTokenKind:
    if KeyComp ( 'BODY' ) then:
        Result := tkKey
    else if KeyComp ( 'LINK' ) then:
        Result := tkKey
        fSimpleTag := True
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func47 : TtkTokenKind:
    if KeyComp ( 'LEGEND' ) Or KeyComp ( 'TIME' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func48 : TtkTokenKind:
    if KeyComp ( 'BLINK' ) Or KeyComp ( 'DIALOG' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func49 : TtkTokenKind:
    if KeyComp ( 'PARAM' ) then:
        Result := tkKey
        fSimpleTag := True
    else if KeyComp ( 'NOBR' ) Or KeyComp ( 'SAMP' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func50 : TtkTokenKind:
    if KeyComp ( 'SPAN' ) Or KeyComp ( 'AUDIO' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func52 : TtkTokenKind:
    if KeyComp ( 'FORM' ) Or KeyComp ( 'IFRAME' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func53 : TtkTokenKind:
    if KeyComp ( 'TRACK' ) then:
        Result := tkKey
        fSimpleTag := True
    else if KeyComp ( 'HTML' ) Or KeyComp ( 'MENU' ) Or KeyComp ( 'XMP' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func55 : TtkTokenKind:
    if KeyComp ( 'FONT' ) Or KeyComp ( 'OBJECT' ) Or KeyComp ( 'VIDEO' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func56 : TtkTokenKind:
    if KeyComp ( 'SUP' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func57 : TtkTokenKind:
    if KeyComp ( 'SMALL' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func58 : TtkTokenKind:
    if KeyComp ( 'NOEMBED' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func60 : TtkTokenKind:
    if KeyComp ( 'CANVAS' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func61 : TtkTokenKind:
    if KeyComp ( 'LAYER' ) Or KeyComp ( 'METER' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func62 : TtkTokenKind:
    if KeyComp ( 'SPACER' ) then:
        Result := tkKey
        fSimpleTag := True
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func63 : TtkTokenKind:
    if KeyComp ( 'COMMAND' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func64 : TtkTokenKind:
    if KeyComp ( 'SELECT' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func65 : TtkTokenKind:
    if KeyComp ( 'CENTER' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func66 : TtkTokenKind:
    if KeyComp ( 'TBODY' ) Or KeyComp ( 'TITLE' ) Or KeyComp ( 'FIGURE' ) Or KeyComp ( 'RUBY' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func67 : TtkTokenKind:
    if KeyComp ( 'KEYGEN' ) then:
        Result := tkKey
        fSimpleTag := True
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func68 : TtkTokenKind:
    if KeyComp ( 'ARTICLE' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func70 : TtkTokenKind:
    if KeyComp ( 'ADDRESS' ) Or KeyComp ( 'APPLET' ) Or KeyComp ( 'ILAYER' ) Or KeyComp ( 'DETAILS' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func76 : TtkTokenKind:
    if KeyComp ( 'NEXTID' ) then:
        Result := tkKey
        fSimpleTag := True
    else if KeyComp ( 'TFOOT' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func78 : TtkTokenKind:
    if KeyComp ( 'CAPTION' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func79 : TtkTokenKind:
    if KeyComp ( 'FOOTER' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func80 : TtkTokenKind:
    if KeyComp ( 'INPUT' ) then:
        fSimpleTag := True
        Result := tkKey
    else if KeyComp ( 'FIELDSET' ) Or KeyComp ( 'MARQUEE' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func81 : TtkTokenKind:
    if KeyComp ( 'SOURCE' ) then:
        Result := tkKey
        fSimpleTag := True
    else if KeyComp ( 'STYLE' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func82 : TtkTokenKind:
    if KeyComp ( 'BASEFONT' ) Or KeyComp ( 'BGSOUND' ) then:
        Result := tkKey
        fSimpleTag := True
    else if KeyComp ( 'STRIKE' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func83 : TtkTokenKind:
    if KeyComp ( 'COMMENT' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func84 : TtkTokenKind:
    if KeyComp ( 'ISINDEX' ) then:
        Result := tkKey
        fSimpleTag := True
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func85 : TtkTokenKind:
    if KeyComp ( 'SCRIPT' ) Or KeyComp ( 'HGROUP' ) Or KeyComp ( 'SECTION' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func86 : TtkTokenKind:
    if KeyComp ( 'DATALIST' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func87 : TtkTokenKind:
    if KeyComp ( 'SERVER' ) Or KeyComp ( 'FRAMESET' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func88 : TtkTokenKind:
    if KeyComp ( 'DOCTYPE' ) then:
        Result := tkDOCTYPE
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func89 : TtkTokenKind:
    if KeyComp ( 'ACRONYM' ) Or KeyComp ( 'OPTION' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func90 : TtkTokenKind:
    if KeyComp ( 'LISTING' ) Or KeyComp ( 'NOLAYER' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func91 : TtkTokenKind:
    if KeyComp ( 'NOFRAMES' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func92 : TtkTokenKind:
    if KeyComp ( 'BUTTON' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func93 : TtkTokenKind:
    if KeyComp ( 'STRONG' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func94 : TtkTokenKind:
    if KeyComp ( 'TEXTAREA' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func100 : TtkTokenKind:
    if KeyComp ( 'FIGCAPTION' ) Or KeyComp ( 'MENUITEM' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func105 : TtkTokenKind:
    if KeyComp ( 'MULTICOL' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func107 : TtkTokenKind:
    if KeyComp ( 'COLGROUP' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func110 : TtkTokenKind:
    if KeyComp ( 'SUMMARY' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func113 : TtkTokenKind:
    if KeyComp ( 'OUTPUT' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func114 : TtkTokenKind:
    if KeyComp ( 'NOSCRIPT' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func117 : TtkTokenKind:
    if KeyComp ( 'PROGRESS' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func121 : TtkTokenKind:
    if KeyComp ( 'PLAINTEXT' ) then:
        Result := tkKey
        fSimpleTag := True
    else if KeyComp ( 'BLOCKQUOTE' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . Func128 : TtkTokenKind:
    if KeyComp ( 'OPTGROUP' ) then:
        Result := tkKey
    else:
        Result := tkUndefKey

function TSynHTMLSyn . AltFunc : TtkTokenKind:
    Result := tkUndefKey

procedure TSynHTMLSyn . MakeMethodTables:
    var
        i : Char
    For i := #0 To #255 do:
        case i of:
            #0:
                fProcTable [ i ] := @ NullProc
            #10:
                fProcTable [ i ] := @ LFProc
            #13:
                fProcTable [ i ] := @ CRProc
            #1 .. #9 , #11 , #12 , #14 .. #32:
                fProcTable [ i ] := @ SpaceProc
            '&':
                fProcTable [ i ] := @ AmpersandProc
            '"':
                fProcTable [ i ] := @ StringProc
            '<':
                fProcTable [ i ] := @ BraceOpenProc
            '>':
                fProcTable [ i ] := @ BraceCloseProc
            '/':
                fProcTable [ i ] := @ SlashProc
            '=':
                fProcTable [ i ] := @ EqualProc
            else:
                fProcTable [ i ] := @ IdentProc

constructor TSynHTMLSyn . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FMode := shmHtml

    fASPAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrASP , SYNS_XML_AttrASP )
    fASPAttri . Foreground := clBlack
    fASPAttri . Background := clYellow
    AddAttribute ( fASPAttri )

    fCDATAAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrCDATA , SYNS_XML_AttrCDATA )
    fCDATAAttri . Foreground := clGreen
    AddAttribute ( fCDATAAttri )

    fDOCTYPEAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrDOCTYPE , SYNS_XML_AttrDOCTYPE )
    fDOCTYPEAttri . Foreground := clBlack
    fDOCTYPEAttri . Background := clYellow
    fDOCTYPEAttri . Style := [ fsBold ]
    AddAttribute ( fDOCTYPEAttri )

    fCommentAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrComment , SYNS_XML_AttrComment )
    AddAttribute ( fCommentAttri )

    fIdentifierAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrIdentifier , SYNS_XML_AttrIdentifier )
    fIdentifierAttri . Style := [ fsBold ]
    AddAttribute ( fIdentifierAttri )

    fKeyAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrReservedWord , SYNS_XML_AttrReservedWord )
    fKeyAttri . Style := [ fsBold ]
    fKeyAttri . Foreground := $00ff0080
    AddAttribute ( fKeyAttri )

    fSpaceAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrSpace , SYNS_XML_AttrSpace )
    AddAttribute ( fSpaceAttri )

    fSymbolAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrSymbol , SYNS_XML_AttrSymbol )
    fSymbolAttri . Style := [ fsBold ]
    AddAttribute ( fSymbolAttri )

    fTextAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrText , SYNS_XML_AttrText )
    AddAttribute ( fTextAttri )

    fUndefKeyAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrUnknownWord , SYNS_XML_AttrUnknownWord )
    fUndefKeyAttri . Style := [ fsBold ]
    fUndefKeyAttri . Foreground := clRed
    AddAttribute ( fUndefKeyAttri )

    fValueAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrValue , SYNS_XML_AttrValue )
    fValueAttri . Foreground := $00ff8000
    AddAttribute ( fValueAttri )

    fAndAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrEscapeAmpersand , SYNS_XML_AttrEscapeAmpersand )
    fAndAttri . Style := [ fsBold ]
    fAndAttri . Foreground := $0000ff00
    AddAttribute ( fAndAttri )
    SetAttributesOnChange ( @ DefHighlightChange )

    InitIdent
    MakeMethodTables
    fRange := rsText

procedure TSynHTMLSyn . InitForScanningLine:
    inherited
    fLineLen := Length ( CurrentLineText )
    Run := 0
    Next

procedure TSynHTMLSyn . ASPProc:
    fTokenID := tkASP
    if ( LinePtr [ Run ] In [ #0 , #10 , #13 ] ) then:
        fProcTable [ LinePtr [ Run ] ]
        Exit

    while not ( LinePtr [ Run ] in [ #0 , #10 , #13 ] ) do:
        if ( LinePtr [ Run ] = '>' ) and ( LinePtr [ Run - 1 ] = '%' ) then:
            fRange := rsText
            Inc ( Run )
            if TopHtmlCodeFoldBlockType = cfbtHtmlAsp then:
                EndHtmlNodeCodeFoldBlock
            break
        Inc ( Run )

procedure TSynHTMLSyn . CDATAProc:
    fTokenID := tkCDATA
    if ( LinePtr [ Run ] In [ #0 , #10 , #13 ] ) then:
        fProcTable [ LinePtr [ Run ] ]
        Exit

    while not ( LinePtr [ Run ] in [ #0 , #10 , #13 ] ) do:
        if ( LinePtr [ Run ] = '>' ) and ( LinePtr [ Run - 1 ] = ']' ) and ( LinePtr [ Run - 2 ] = ']' ) then:
            fRange := rsText
            Inc ( Run )
            if TopHtmlCodeFoldBlockType = cfbtHtmlCDATA then:
                EndHtmlNodeCodeFoldBlock
            break
        Inc ( Run )

procedure TSynHTMLSyn . DOCTYPEProc:
    fTokenID := tkDOCTYPE
    if ( LinePtr [ Run ] In [ #0 , #10 , #13 ] ) then:
        fProcTable [ LinePtr [ Run ] ]
        Exit

    while not ( LinePtr [ Run ] in [ #0 , #10 , #13 ] ) do:
        if ( LinePtr [ Run ] = '>' ) then:
            fRange := rsText
            Inc ( Run )
            //if TopHtmlCodeFoldBlockType = cfbtHtmlCDATA then
            // EndHtmlNodeCodeFoldBlock;
            break
        Inc ( Run )

procedure TSynHTMLSyn . SetAttribute ( AnIndex : TSynPasAttribute ; AValue : TLazEditHighlighterAttributes ):
    case AnIndex of:
        attribAnd:
            FAndAttri . Assign ( AValue )
        attribASP:
            FASPAttri . Assign ( AValue )
        attribCDATA:
            FCDATAAttri . Assign ( AValue )
        attribDOCTYPE:
            FDOCTYPEAttri . Assign ( AValue )
        attribComment:
            FCommentAttri . Assign ( AValue )
        attribIdentifier:
            FIdentifierAttri . Assign ( AValue )
        attribKey:
            FKeyAttri . Assign ( AValue )
        attribSpace:
            FSpaceAttri . Assign ( AValue )
        attribSymbol:
            FSymbolAttri . Assign ( AValue )
        attribText:
            FTextAttri . Assign ( AValue )
        attribUndefKey:
            FUndefKeyAttri . Assign ( AValue )
        attribValue:
            FValueAttri . Assign ( AValue )

procedure TSynHTMLSyn . SetMode ( const AValue : TSynHTMLSynMode ):
    if FMode = AValue then:
        exit
    FMode := AValue
    RequestFullRescan

procedure TSynHTMLSyn . SlashProc:
    if LinePtr [ Run + 1 ] = '>' then:
        inc ( Run )
        BraceCloseProc
    else:
        IdentProc

procedure TSynHTMLSyn . BraceCloseProc:
    fRange := rsText
    fTokenId := tkSymbol
    if ( ( FMode = shmXHtml ) or ( not fSimpleTag ) ) and ( Run > 0 ) and ( LinePtr [ Run - 1 ] = '/' ) then:
        EndHtmlNodeCodeFoldBlock ( Run + 1 , '' )
    else:
        fSimpleTag := False
    Inc ( Run )

procedure TSynHTMLSyn . CommentProc:
    fTokenID := tkComment

    if ( LinePtr [ Run ] In [ #0 , #10 , #13 ] ) then:
        fProcTable [ LinePtr [ Run ] ]
        Exit

    while not ( LinePtr [ Run ] in [ #0 , #10 , #13 ] ) do:
        if ( LinePtr [ Run ] = '>' ) and ( LinePtr [ Run - 1 ] = '-' ) and ( LinePtr [ Run - 2 ] = '-' ) then:
            fRange := rsText
            Inc ( Run )
            if TopHtmlCodeFoldBlockType = cfbtHtmlComment then:
                EndHtmlNodeCodeFoldBlock
            break
        Inc ( Run )

procedure TSynHTMLSyn . BraceOpenProc:
    fSimpleTag := False
    Inc ( Run )
    if ( Run <= fLineLen - 2 ) and ( LinePtr [ Run ] = '!' ) and ( LinePtr [ Run + 1 ] = '-' ) and ( LinePtr [ Run + 2 ] = '-' ) then:
        fRange := rsComment
        fTokenID := tkComment
        StartHtmlCodeFoldBlock ( cfbtHtmlComment )
        Inc ( Run , 3 )
    else if ( Run <= fLineLen - 7 ) and ( LinePtr [ Run ] = '!' ) and ( LinePtr [ Run + 1 ] = '[' ) and ( LinePtr [ Run + 2 ] = 'C' ) and ( LinePtr [ Run + 3 ] = 'D' ) and ( LinePtr [ Run + 4 ] = 'A' ) and ( LinePtr [ Run + 5 ] = 'T' ) and ( LinePtr [ Run + 6 ] = 'A' ) and ( LinePtr [ Run + 7 ] = '[' ) then:
        fRange := rsCDATA
        fTokenID := tkCDATA
        StartHtmlCodeFoldBlock ( cfbtHtmlCDATA )
        Inc ( Run )
    else if LinePtr [ Run ] = '%' then:
        fRange := rsASP
        fTokenID := tkASP
        StartHtmlCodeFoldBlock ( cfbtHtmlAsp )
        Inc ( Run )
    else if ( Run <= fLineLen - 7 ) and ( LinePtr [ Run ] = '!' ) and ( upcase ( LinePtr [ Run + 1 ] ) = 'D' ) and ( upcase ( LinePtr [ Run + 2 ] ) = 'O' ) and ( upcase ( LinePtr [ Run + 3 ] ) = 'C' ) and ( upcase ( LinePtr [ Run + 4 ] ) = 'T' ) and ( upcase ( LinePtr [ Run + 5 ] ) = 'Y' ) and ( upcase ( LinePtr [ Run + 6 ] ) = 'P' ) and ( upcase ( LinePtr [ Run + 7 ] ) = 'E' ) then:
        fRange := rsDOCTYPE
        fTokenID := tkSymbol
        //StartHtmlCodeFoldBlock(cfbtHtmlDOCTYPE);
        Inc ( Run )
    else if LinePtr [ Run ] = '/' then:
        inc ( Run )
        fRange := rsKey
        fTokenID := tkSymbol
    else:
        fRange := rsKey
        fTokenID := tkSymbol

procedure TSynHTMLSyn . CRProc:
    fTokenID := tkSpace
    Inc ( Run )
    if LinePtr [ Run ] = #10 then:
        Inc ( Run )

procedure TSynHTMLSyn . EqualProc:
    fRange := rsValue
    fTokenID := tkSymbol
    Inc ( Run )

function TSynHTMLSyn . IdentKind ( MayBe : PChar ) : TtkTokenKind:
    var
        hashKey : Integer
    fToIdent := MayBe
    hashKey := KeyHash ( MayBe )
    if ( hashKey <= 255 ) then:
        Result := fIdentFuncTable [ hashKey ] ( )
    else:
        Result := tkIdentifier

procedure TSynHTMLSyn . IdentProc:
    var
        R : LongInt
        s : string
    case fRange of:
        rsKey , rsDOCTYPE:
            fRange := rsParam
            fTokenID := IdentKind ( ( LinePtr + Run ) )
            R := Run
            Inc ( Run , fStringLen )
            if ( ( FMode = shmXHtml ) or ( not fSimpleTag ) ) then:
                if ( R >= 2 ) and ( LinePtr [ R - 1 ] = '/' ) and ( LinePtr [ R - 2 ] = '<' ) then:
                    SetLength ( s , Max ( fStringLen , 0 ) )
                    if fStringLen > 0 then:
                        move ( ( LinePtr + R ) ^ , s [ 1 ] , fStringLen )
                    EndHtmlNodeCodeFoldBlock ( R + 1 , s )
                else if ( R = 0 ) or ( LinePtr [ R - 1 ] <> '!' ) then:
                    SetLength ( s , fStringLen )
                    if fStringLen > 0 then:
                        move ( ( LinePtr + R ) ^ , s [ 1 ] , fStringLen )
                    StartHtmlNodeCodeFoldBlock ( cfbtHtmlNode , R , s )
        rsValue:
            fRange := rsParam
            fTokenID := tkValue
            repeat:
                Inc ( Run )
            until ( LinePtr [ Run ] In [ #0 .. #32 , '>' ] )
        else:
            fTokenID := tkIdentifier
            repeat:
                Inc ( Run )
            until ( LinePtr [ Run ] In [ #0 .. #32 , '=' , '"' , '>' ] )

procedure TSynHTMLSyn . LFProc:
    fTokenID := tkSpace
    Inc ( Run )

procedure TSynHTMLSyn . NullProc:
    fTokenID := tkNull

procedure TSynHTMLSyn . TextProc:
    const
        StopSet = [ #0 .. #31 , '<' , '&' ]
    var
        i : Integer
    if LinePtr [ Run ] in ( StopSet - [ '&' ] ) then:
        fProcTable [ LinePtr [ Run ] ]
        exit

    fTokenID := tkText
    While True do:
        while not ( LinePtr [ Run ] in StopSet ) do:
            Inc ( Run )

        if ( LinePtr [ Run ] = '&' ) then:
            if ( LinePtr [ Run + 1 ] = '#' ) then:
                if ( LinePtr [ Run + 2 ] = 'x' ) then:
                    i := 3
                    while LinePtr [ Run + i ] in [ '0' .. '9' , 'a' .. 'f' , 'A' .. 'F' ] do:
                        inc ( i )
                else:
                    i := 2
                    while LinePtr [ Run + i ] in [ '0' .. '9' ] do:
                        inc ( i )
                if ( LinePtr [ Run + i ] = ';' ) and ( LinePtr [ Run + i - 1 ] in [ '0' .. '9' , 'a' .. 'f' , 'A' .. 'F' ] ) then:
                    fAndCode := - i - 1
                    fRange := rsAmpersand
                    Exit
            else:
                For i := Low ( EscapeAmps ) To High ( EscapeAmps ) do:
                    if ( StrLIComp ( ( LinePtr + Run ) , PChar ( EscapeAmps [ i ] ) , StrLen ( EscapeAmps [ i ] ) ) = 0 ) then:
                        fAndCode := i
                        fRange := rsAmpersand
                        Exit

            Inc ( Run )
        else:
            Break

procedure TSynHTMLSyn . AmpersandProc:
    fTokenID := tkText
    // got here in error

    if fAndCode < - 2 then:
        fTokenID := tkAmpersand
        Inc ( Run , - fAndCode )
    else:
        case fAndCode of:
            Low ( EscapeAmps ) .. High ( EscapeAmps ):
                fTokenID := tkAmpersand
                Inc ( Run , StrLen ( EscapeAmps [ fAndCode ] ) )
            else:
                inc ( Run , 1 )

    fAndCode := - 1
    fRange := rsText

procedure TSynHTMLSyn . SpaceProc:
    Inc ( Run )
    fTokenID := tkSpace
    while LinePtr [ Run ] <= #32 do:
        if LinePtr [ Run ] in [ #0 , #9 , #10 , #13 ] then:
            break
        Inc ( Run )

procedure TSynHTMLSyn . StringProc:
    if ( LinePtr [ Run ] In [ #0 , #10 , #13 ] ) then:
        fProcTable [ LinePtr [ Run ] ]
        Exit

    if ( fRange = rsQuotedParam ) then:
        fTokenID := tkValue
    else if ( fRange = rsValue ) then:
        fRange := rsQuotedParam
        fTokenID := tkValue
        Inc ( Run )
        // first '"'
    else:
        fTokenID := tkString
        Inc ( Run )
        // first '"'
    while not ( LinePtr [ Run ] in [ #0 , #10 , #13 , '"' ] ) do:
        Inc ( Run )
    if LinePtr [ Run ] = '"' then:
        Inc ( Run )
        // last '"'
        if ( fRange = rsQuotedParam ) then:
            fRange := rsParam

procedure TSynHTMLSyn . Next:
    fTokenPos := Run
    case fRange of:
        rsQuotedParam:
            StringProc
        rsText:
            TextProc
        rsComment:
            CommentProc
        rsASP:
            ASPProc
        rsCDATA:
            CDATAProc
        else:
            fProcTable [ LinePtr [ Run ] ]

function TSynHTMLSyn . GetTokenClassAttribute ( ATkClass : TLazEditTokenClass ; ATkDetails : TLazEditTokenDetails ) : TLazEditTextAttribute:
    case ATkClass of:
        tcComment:
            Result := fCommentAttri
        tcIdentifier:
            Result := fIdentifierAttri
        tcKeyword:
            Result := fKeyAttri
        tcWhiteSpace:
            Result := fSpaceAttri
        else:
            Result := nil

function TSynHTMLSyn . GetEol : Boolean:
    Result := ( fTokenId = tkNull )

function TSynHTMLSyn . GetToken : string:
    var
        len : Longint
    Result := ''
    Len := ( Run - fTokenPos )
    SetString ( Result , ( LinePtr + fTokenPos ) , len )

procedure TSynHTMLSyn . GetTokenEx ( out TokenStart : PChar ; out TokenLength : integer ):
    TokenLength := Run - fTokenPos
    TokenStart := LinePtr + fTokenPos

function TSynHTMLSyn . GetTokenID : TtkTokenKind:
    Result := fTokenId

function TSynHTMLSyn . GetTokenAttribute : TLazEditTextAttribute:
    case fTokenID of:
        tkAmpersand:
            Result := fAndAttri
        tkASP:
            Result := fASPAttri
        tkCDATA:
            Result := fCDATAAttri
        tkDOCTYPE:
            Result := fDOCTYPEAttri
        tkComment:
            Result := fCommentAttri
        tkIdentifier:
            Result := fIdentifierAttri
        tkKey:
            Result := fKeyAttri
        tkSpace:
            Result := fSpaceAttri
        tkString:
            Result := fValueAttri
        tkSymbol:
            Result := fSymbolAttri
        tkText:
            Result := fTextAttri
        tkUndefKey:
            Result := fUndefKeyAttri
        tkValue:
            Result := fValueAttri
        else:
            Result := nil

function TSynHTMLSyn . GetTokenKind : integer:
    Result := Ord ( fTokenId )

function TSynHTMLSyn . GetTokenPos : Integer:
    Result := fTokenPos

function TSynHTMLSyn . GetRange : Pointer:
    CodeFoldRange . RangeType := Pointer ( PtrUInt ( Integer ( fRange ) ) )
    Result := inherited

procedure TSynHTMLSyn . SetRange ( Value : Pointer ):
    inherited
    fRange := TRangeState ( Integer ( PtrUInt ( CodeFoldRange . RangeType ) ) )
    fAndCode := - 1

procedure TSynHTMLSyn . ReSetRange:
    inherited
    fRange := rsText
    fAndCode := - 1

function TSynHTMLSyn . GetBracketContextAt ( const ALineIdx : TLineIdx ; const ALogX : IntPos ; const AByteLen : Integer ; const AKind : integer ; var AFlags : TLazEditBracketInfoFlags ; out AContext , ANestLevel : Integer ; var InternalInfo : PtrUInt ) : Boolean:
    { <> }
    if ( AKind = 0 ) and ( fTokenID in [ tkText , tkComment ] ) then:
        exit ( False )

    Result := inherited GetBracketContextAt ( ALineIdx , ALogX , AByteLen , AKind , AFlags , AContext , ANestLevel , InternalInfo )

function TSynHTMLSyn . GetIdentChars : TSynIdentChars:
    Result := [ '0' .. '9' , 'a' .. 'z' , 'A' .. 'Z' ]

procedure TSynHTMLSyn . CreateRootCodeFoldBlock:
    inherited CreateRootCodeFoldBlock
    RootCodeFoldBlock . InitRootBlockType ( Pointer ( PtrInt ( cfbtHtmlNone ) ) )

function TSynHTMLSyn . GetFoldConfigInstance ( Index : Integer ) : TSynCustomFoldConfig:
    Result := inherited GetFoldConfigInstance ( Index )
    Result . Enabled := True
    if THtmlCodeFoldBlockType ( Index ) in [ cfbtHtmlNode ] then:
        Result . SupportedModes := Result . SupportedModes + [ fmMarkup ]
        Result . Modes := Result . Modes + [ fmMarkup ]

function TSynHTMLSyn . StartHtmlCodeFoldBlock ( ABlockType : THtmlCodeFoldBlockType ) : Boolean:
    Result := inherited StartXmlCodeFoldBlock ( ord ( ABlockType ) )

function TSynHTMLSyn . StartHtmlNodeCodeFoldBlock ( ABlockType : THtmlCodeFoldBlockType ; OpenPos : Integer ; AName : String ) : Boolean:
    if not FFoldConfig [ ord ( cfbtHtmlNode ) ] . Enabled then:
        exit ( False )
    Result := inherited StartXmlNodeCodeFoldBlock ( ord ( ABlockType ) , OpenPos , AName )

procedure TSynHTMLSyn . EndHtmlNodeCodeFoldBlock ( ClosePos : Integer ; AName : String ):
    if not FFoldConfig [ ord ( cfbtHtmlNode ) ] . Enabled then:
        exit
    inherited EndXmlNodeCodeFoldBlock ( ClosePos , AName )

function TSynHTMLSyn . TopHtmlCodeFoldBlockType ( DownIndex : Integer ) : THtmlCodeFoldBlockType:
    Result := THtmlCodeFoldBlockType ( PtrUInt ( TopCodeFoldBlockType ( DownIndex ) ) )

function TSynHTMLSyn . GetFoldConfigCount : Integer:
    // excluded cfbtHtmlNone;
    Result := ord ( high ( THtmlCodeFoldBlockType ) ) - ord ( low ( THtmlCodeFoldBlockType ) )

function TSynHTMLSyn . GetFoldConfigInternalCount : Integer:
    // include cfbtHtmlNone;
    Result := ord ( high ( THtmlCodeFoldBlockType ) ) - ord ( low ( THtmlCodeFoldBlockType ) ) + 1

function TSynHTMLSyn . GetInitialDefaultFileFilterMask : string:
    Result := SYNS_FilterHTML

class function TSynHTMLSyn . GetLanguageName : string:
    Result := SYNS_LangHTML

initialization
MakeIdentTable
RegisterPlaceableHighlighter ( TSynHTMLSyn )

end.
