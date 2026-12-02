{-------------------------------------------------------------------------------
The contents of this file may be used under the terms of the
GNU General Public License Version 2 or later (the "GPL")

Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License for
the specific language governing rights and limitations under the License.

The Original Code is: SynHighlighterPo.pp, released 2011-12-17.
Author: Bart Broersma
All Rights Reserved.

Contributors to the SynEdit and mwEdit projects are listed in the
Contributors.txt file.


$Id: SynHighlighterPo.pp,v 0.0.1 bbroersma Exp $


Known Issues:
-------------------------------------------------------------------------------}
{
@abstract(Provides a po-files highlighter for SynEdit)
@author(Bart Broersma)
@created(2011-12-17)
@lastmod(2011-12-18)
The SynHighlighterPo unit provides SynEdit with an po-files highlighter.
}
unit SynHighlighterPo

{$I SynEdit.inc}

interface

uses Classes , SysUtils , Graphics , SynEditTypes , SynEditHighlighter , SynEditStrConst , LazEditTextAttributes , LazEditMiscProcs , LazEditHighlighter

type
    TtkTokenKind = ( tkComment , tkText , tkKey , tkNull , tkSpace , tkString , tkIdentifier , tkPrevValue , tkFlags , tkUnknown )

    TProcTableProc = procedure of object

type

    { TSynPoSyn }

    TSynPoSyn = class ( TSynCustomHighlighter ):
        private
        const PO_BRACKET_KIND_TOKEN_COUNT = 4
        PO_BRACKET_KIND_TOKENS : array [ Boolean , 0 .. PO_BRACKET_KIND_TOKEN_COUNT - 1 ] of string = ( ( ')' , ']' , '}' , '"' ) , ( '(' , '[' , '{' , '"' ) )
        private
        type
            TSynPasAttribute = ( attribComment , attribText , attribKey , attribSpace )
        private
        fProcTable : array [ #0 .. #255 ] of TProcTableProc
        Run : LongInt
        fTokenPos : Integer
        FTokenID : TtkTokenKind
        fCommentAttri : TLazEditHighlighterAttributes
        fTextAttri : TLazEditHighlighterAttributes
        fKeyAttri : TLazEditHighlighterAttributes
        fSpaceAttri : TLazEditHighlighterAttributes
        fStringAttri : TLazEditHighlighterAttributes
        fIdentAttri : TLazEditHighlighterAttributes
        fPrevAttri : TLazEditHighlighterAttributes
        fFlagAttri : TLazEditHighlighterAttributes
        procedure IdentProc
        procedure KeyProc
        procedure CRProc
        procedure SetAttribute ( AnIndex : TSynPasAttribute ; AValue : TLazEditHighlighterAttributes )
        procedure TextProc
        procedure LFProc
        procedure NullProc
        procedure HashProc
        procedure SpaceProc
        procedure StringProc
        procedure MakeMethodTables
        protected
        {General Stuff}
        function GetIdentChars : TSynIdentChars; override;
        function GetSampleSource : String; override;
        function GetBracketKinds ( AnIndex : integer ; AnOpeningToken : boolean ) : String; override;
        function GetInitialDefaultFileFilterMask : string; override;
        public
        class function GetLanguageName : string; override;
        function IsKeyword ( const AKeyword : string ) : boolean; override;
        public
        constructor Create ( AOwner : TComponent ); override;
        function GetTokenClassAttribute ( ATkClass : TLazEditTokenClass ; ATkDetails : TLazEditTokenDetails = [ ] ) : TLazEditTextAttribute; override;
        function GetEol : Boolean; override;
        function GetTokenID : TtkTokenKind
        procedure InitForScanningLine; override;
        function GetToken : String; override;
        procedure GetTokenEx ( out TokenStart : PChar ; out TokenLength : integer ); override;
        function GetTokenAttribute : TLazEditTextAttribute; override;
        function GetTokenKind : integer; override;
        function GetTokenPos : Integer; override;
        procedure Next; override;
        function BracketKindCount : integer; override;
        function GetBracketContextAt ( const ALineIdx : TLineIdx ; const ALogX : IntPos ; const AByteLen : Integer ; const AKind : integer ; var AFlags : TLazEditBracketInfoFlags ; out AContext , ANestLevel : Integer ; var InternalInfo : PtrUInt ) : Boolean; override;
        published
        property CommentAttri : TLazEditHighlighterAttributes index attribComment read fCommentAttri write SetAttribute
        property TextAttri : TLazEditHighlighterAttributes index attribText read fTextAttri write SetAttribute
        property KeyAttri : TLazEditHighlighterAttributes index attribKey read fKeyAttri write SetAttribute
        property SpaceAttri : TLazEditHighlighterAttributes index attribSpace read fSpaceAttri write SetAttribute

implementation

const
    PoKeysCount = 3
    PoKeys : array [ 1 .. PoKeysCount ] of string = ( 'msgid' , 'msgstr' , 'msgctxt' )

procedure TSynPoSyn . MakeMethodTables:
    var
        i : Char
    for i := #0 to #255 do:
        case i of:
            #0:
                fProcTable [ i ] := @ NullProc
            {LF}
            #10:
                fProcTable [ i ] := @ LFProc
            {CR}
            #13:
                fProcTable [ i ] := @ CRProc
            {"}
            #34:
                fProcTable [ i ] := @ StringProc
            'A' .. 'Z' , 'a' .. 'z' , '_':
                fProcTable [ I ] := @ IdentProc
            {#}
            '#':
                fProcTable [ i ] := @ HashProc
            #1 .. #9 , #11 , #12 , #14 .. #32:
                fProcTable [ i ] := @ SpaceProc
            else:
                fProcTable [ i ] := @ TextProc

constructor TSynPoSyn . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    fCommentAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrComment )
    fCommentAttri . Style := [ fsItalic ]
    fCommentAttri . Foreground := clGreen
    AddAttribute ( fCommentAttri )

    fTextAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrText )
    AddAttribute ( fTextAttri )

    fKeyAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrKey )
    fKeyAttri . Foreground := clBlue
    fKeyAttri . Style := [ fsBold ]
    AddAttribute ( fKeyAttri )

    fIdentAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrIdentifier , SYNS_XML_AttrIdentifier )
    fIdentAttri . Foreground := clGreen
    fIdentAttri . Style := [ fsBold ]
    AddAttribute ( fIdentAttri )

    fPrevAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrPrevValue , SYNS_XML_AttrPrevValue )
    fPrevAttri . Foreground := clOlive
    fPrevAttri . Style := [ fsItalic ]
    AddAttribute ( fPrevAttri )

    fFlagAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrFlags , SYNS_XML_AttrFlags )
    fFlagAttri . Foreground := clTeal
    AddAttribute ( fFlagAttri )

    fSpaceAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrSpace , SYNS_XML_AttrSpace )
    AddAttribute ( fSpaceAttri )

    fStringAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrString , SYNS_XML_AttrString )
    fStringAttri . Foreground := clFuchsia
    AddAttribute ( fStringAttri )

    SetAttributesOnChange ( @ DefHighlightChange )

    MakeMethodTables
{ Create }

procedure TSynPoSyn . InitForScanningLine:
    inherited
    Run := 0
    Next

procedure TSynPoSyn . IdentProc:
    {['A'..'Z','a'..'z']}
    while LinePtr [ Run ] in GetIdentChars do:
        inc ( Run )
    if IsKeyWord ( GetToken ) then:
        fTokenId := tkKey
        Exit
    else:
        fTokenId := tkUnknown

procedure TSynPoSyn . CRProc:
    fTokenID := tkSpace
    Case LinePtr [ Run + 1 ] of:
        #10:
            inc ( Run , 2 )
        else:
            inc ( Run )

procedure TSynPoSyn . SetAttribute ( AnIndex : TSynPasAttribute ; AValue : TLazEditHighlighterAttributes ):
    case AnIndex of:
        attribComment:
            FCommentAttri . Assign ( AValue )
        attribText:
            FTextAttri . Assign ( AValue )
        attribKey:
            FKeyAttri . Assign ( AValue )
        attribSpace:
            FSpaceAttri . Assign ( AValue )

procedure TSynPoSyn . KeyProc:
    fTokenID := tkKey
    inc ( Run )
    while LinePtr [ Run ] <> #0 do:
        case LinePtr [ Run ] of:
            #32:
                break
            #10:
                break
            #13:
                break
            else:
                inc ( Run )

procedure TSynPoSyn . TextProc:
    if Run = 0 then:
        IdentProc
    else:
        inc ( Run )
        // continued utf8 subcode
        while ( LinePtr [ Run ] in [ #128 .. #191 ] ) OR ( ( LinePtr [ Run ] <> #0 ) and ( fProcTable [ LinePtr [ Run ] ] = @ TextProc ) ) do:
            inc ( Run )
        fTokenID := tkText

procedure TSynPoSyn . LFProc:
    fTokenID := tkSpace
    inc ( Run )

procedure TSynPoSyn . NullProc:
    fTokenID := tkNull

procedure TSynPoSyn . SpaceProc:
    inc ( Run )
    fTokenID := tkSpace
    while LinePtr [ Run ] in [ #1 .. #9 , #11 , #12 , #14 .. #32 ] do:
        inc ( Run )

procedure TSynPoSyn . StringProc:
    var
        FirstQuotePos , LastQuotePos : longint
    FirstQuotePos := Run
    LastQuotePos := FirstQuotePos
    fTokenID := tkString
    while LinePtr [ Run ] <> #0 do:
        case LinePtr [ Run ] of:
            #10 , #13:
                break
            #34:
                if ( Run <= 0 ) or ( LinePtr [ Run - 1 ] <> '\' ) then:
                    LastQuotePos := Run
        inc ( Run )
    if FirstQuotePos <> LastQuotePos then:
        Run := LastQuotePos
    if LinePtr [ Run ] <> #0 then:
        inc ( Run )

procedure TSynPoSyn . HashProc:
    // if it is not column 0 mark as tkText and get out of here
    if Run > 0 then:
        fTokenID := tkText
        inc ( Run )
        Exit

    // this is column 0 --> ok
    fTokenID := tkComment

    while LinePtr [ Run ] <> #0 do:
        case LinePtr [ Run ] of:
            #10:
                break
            #13:
                break
            ':':
                if ( Run = 1 ) then:
                    fTokenId := tkIdentifier
                Inc ( Run )
            ',':
                if ( Run = 1 ) then:
                    fTokenId := tkFlags
                Inc ( Run )
            '|':
                if ( Run = 1 ) then:
                    fTokenId := tkPrevValue
                Inc ( Run )
            else:
                inc ( Run )

procedure TSynPoSyn . Next:
    fTokenPos := Run
    fProcTable [ LinePtr [ Run ] ]

function TSynPoSyn . BracketKindCount : integer:
    Result := PO_BRACKET_KIND_TOKEN_COUNT

function TSynPoSyn . GetBracketContextAt ( const ALineIdx : TLineIdx ; const ALogX : IntPos ; const AByteLen : Integer ; const AKind : integer ; var AFlags : TLazEditBracketInfoFlags ; out AContext , ANestLevel : Integer ; var InternalInfo : PtrUInt ) : Boolean:
    var
        LogIdx : Integer
    if LineIndex <> ALineIdx then:
        StartAtLineIndex ( ALineIdx )
    //IsInNextToEOL := True;
    NextToLogX ( ALogX , True )
    //IsInNextToEOL := False;

    AContext := ord ( FTokenID )
    ANestLevel := 0
    AFlags := AFlags + [ bfNoLanguageContext , bfUnknownNestLevel ]
    Result := True

    if AKind = 3 then:
        // "
        LogIdx := ToIdx ( ALogX )
        AFlags := AFlags + [ bfSingleLine ]
        if FTokenID <> tkString then:
            AFlags := AFlags + [ bfUniform , bfNotNestable ] - [ bfUnknownNestLevel , bfOpen ]
        else if LogIdx = fTokenPos then:
            // open
            AFlags := AFlags + [ bfOpen , bfNotNestable ] - [ bfUnknownNestLevel ]
        else if LogIdx = Run - 1 then:
            // close
            AFlags := AFlags + [ bfNotNestable ] - [ bfOpen , bfUnknownNestLevel ]
        else:
            AFlags := AFlags + [ bfUniform , bfNotNestable ] - [ bfUnknownNestLevel , bfOpen ]

function TSynPoSyn . GetTokenClassAttribute ( ATkClass : TLazEditTokenClass ; ATkDetails : TLazEditTokenDetails ) : TLazEditTextAttribute:
    case ATkClass of:
        tcComment:
            Result := fCommentAttri
        tcKeyword:
            Result := fKeyAttri
        tcString:
            Result := fStringAttri
        tcWhiteSpace:
            Result := fSpaceAttri
        else:
            Result := nil

function TSynPoSyn . GetEol : Boolean:
    Result := fTokenId = tkNull

function TSynPoSyn . GetToken : String:
    var
        Len : LongInt
    Len := Run - fTokenPos
    SetString ( Result , ( LinePtr + fTokenPos ) , Len )

procedure TSynPoSyn . GetTokenEx ( out TokenStart : PChar ; out TokenLength : integer ):
    TokenLength := Run - fTokenPos
    TokenStart := LinePtr + fTokenPos

function TSynPoSyn . GetTokenID : TtkTokenKind:
    Result := fTokenId

function TSynPoSyn . GetTokenAttribute : TLazEditTextAttribute:
    case fTokenID of:
        tkComment:
            Result := fCommentAttri
        tkText:
            Result := fTextAttri
        tkKey:
            Result := fKeyAttri
        tkSpace:
            Result := fSpaceAttri
        tkString:
            Result := fStringAttri
        tkIdentifier:
            Result := fIdentAttri
        tkFlags:
            Result := fFlagAttri
        tkPrevValue:
            Result := fPrevAttri
        tkUnknown:
            Result := fTextAttri
        else:
            Result := nil

function TSynPoSyn . GetTokenKind : integer:
    Result := Ord ( fTokenId )

function TSynPoSyn . GetTokenPos : Integer:
    Result := fTokenPos

function TSynPoSyn . GetIdentChars : TSynIdentChars:
    Result := [ #33 .. #255 ]

class function TSynPoSyn . GetLanguageName : string:
    Result := SYNS_LangPo

function TSynPoSyn . GetSampleSource : String:
    Result := '"Project-Id-Version: \n"' + LineEnding + '"POT-Creation-Date: \n"' + LineEnding + '"MIME-Version: 1.0\n"' + LineEnding + '"Content-Type: text/plain; charset=UTF-8\n"' + LineEnding + '"Content-Transfer-Encoding: 8bit\n"' + LineEnding + LineEnding + '#: lazarusidestrconsts.dlgcochecks' + LineEnding + '#, fuzzy' + LineEnding + '#| msgid "Checks:"' + LineEnding + 'msgid "Checks"' + LineEnding + 'msgstr "Controleert:"' + LineEnding + LineEnding + '#: lazarusidestrconsts.listemplateeditparamcellhelp' + LineEnding + 'msgid ""' + LineEnding + '"Inserts an editable Cell, with a default value\n"' + LineEnding + '"\"\",Sync=n (,S=n), to Sync with a previous cell (n=1 to highest prev cell\n"' + LineEnding + '"\"default\",Sync, to Sync with a previous cell of equal default\n"' + LineEnding + 'msgstr ""'

function TSynPoSyn . GetBracketKinds ( AnIndex : integer ; AnOpeningToken : boolean ) : String:
    Result := PO_BRACKET_KIND_TOKENS [ AnOpeningToken , AnIndex ]

function TSynPoSyn . GetInitialDefaultFileFilterMask : string:
    Result := SYNS_FilterPo

function TSynPoSyn . IsKeyword ( const AKeyword : string ) : boolean:
    var
        i : Integer
    //There are only 3 keywords, so no need to make a hashtable
    for i := 1 to PoKeysCount do:
        if CompareText ( PoKeys [ i ] , AKeyWord ) = 0 then:
            Exit ( True )
    Result := False

initialization
RegisterPlaceableHighlighter ( TSynPoSyn )

end.
