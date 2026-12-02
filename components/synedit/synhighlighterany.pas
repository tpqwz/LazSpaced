{-------------------------------------------------------------------------------
The contents of this file are subject to the Mozilla Public License
Version 1.1 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at
http://www.mozilla.org/MPL/

Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License for
the specific language governing rights and limitations under the License.

The Original Code is: SynHighlighterGeneral.pas, released 2000-04-07.
The Original Code is based on the mwGeneralSyn.pas file from the
mwEdit component suite by Martin Waldenburg and other developers, the Initial
Author of this file is Martin Waldenburg.
Portions written by Martin Waldenburg are copyright 1999 Martin Waldenburg.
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

$Id: SynHighlighterGeneral.pas,v 1.3 2000/11/08 22:09:59 mghie Exp $

You may retrieve the latest version of this file at the SynEdit home page,
located at http://SynEdit.SourceForge.net

Known Issues:
-------------------------------------------------------------------------------

@abstract(Provides a customizable highlighter for SynEdit)
@author(Martin Waldenburg, converted to SynEdit by Michael Hieke)
@created(1999)
@lastmod(2000-06-23)
The SynHighlighterGeneral unit provides a customizable highlighter for SynEdit.

Notes: March 21, 2006

 -SynHighlighterAny.pas converted for use with Lazarus by Lars (L505)

}

unit SynHighlighterAny

{$I SynEdit.inc}

interface

uses SysUtils , Classes , LazUTF8 , LazFileUtils , Controls , Graphics , Registry , SynEditTypes , SynEditHighlighter , SynEditStrConst , LazEditTextAttributes , LazEditHighlighter

type
    TtkTokenKind = ( tkComment , tkIdentifier , tkKey , tkNull , tkNumber , tkPreprocessor , tkSpace , tkString , tkSymbol , tkUnknown , tkConstant , tkObject , tkEntity , tkDollarVariable , tkDot )

    TCommentStyle = ( csAnsiStyle , csPasStyle , csCStyle , csAsmStyle , csBasStyle , csVBStyle )
    CommentStyles = set of TCommentStyle

    TRangeState = ( rsANil , rsAnsi , rsPasStyle , rsCStyle , rsUnKnown )

    TStringDelim = ( sdSingleQuote , sdDoubleQuote )

    TProcTableProc = procedure of object

type
    TIniList = class ( TStringList ):
        private
        function GetKeyIndex ( asection , akey : string ) : integer
        function GetKeyValue ( asection , akey : string ) : string
        public
        function ReadString ( asection , akey , adefault : string ) : string
        function ReadInteger ( asection , akey : string ; adefault : integer ) : integer
        function ReadBool ( asection , akey : string ; adefault : boolean ) : boolean
        procedure ReadSectionNames ( asection : string ; alist : TStrings )

    { TSynAnySyn }

    TSynAnySyn = class ( TSynCustomHighlighter ):
        private
        type
            TSynPasAttribute = ( attribComment , attribIdentifier , attribKey , attribConstant , attribObject , attribEntity , attribVariable , attribNumber , attribDot , attribPreprocessor , attribSpace , attribString , attribSymbol )
        private
        fUserData : TIniList
        fMarkupOn : boolean
        fRange : TRangeState
        fProcTable : array [ #0 .. #255 ] of TProcTableProc
        Run : LongInt
        fTokenPos : Integer
        fTokenID : TtkTokenKind
        fCommentAttri : TLazEditHighlighterAttributes
        fIdentifierAttri : TLazEditHighlighterAttributes
        fKeyAttri : TLazEditHighlighterAttributes
        fConstantAttri : TLazEditHighlighterAttributes
        fObjectAttri : TLazEditHighlighterAttributes
        fNumberAttri : TLazEditHighlighterAttributes
        fPreprocessorAttri : TLazEditHighlighterAttributes
        fSpaceAttri : TLazEditHighlighterAttributes
        fStringAttri : TLazEditHighlighterAttributes
        fSymbolAttri : TLazEditHighlighterAttributes
        fKeyWords : TStrings
        fConstants : TStrings
        fObjects : TStrings
        fComments : CommentStyles
        fStringDelimCh : char
        fIdentChars : TSynIdentChars
        fDetectPreprocessor : boolean
        FMarkup : boolean
        FEntity : boolean
        fEntityAttri : TLazEditHighlighterAttributes
        FDollarVariables : boolean
        fVariableAttri : TLazEditHighlighterAttributes
        FActiveDot : boolean
        FDotAttri : TLazEditHighlighterAttributes
        procedure ApostropheProc
        procedure AmpersandProc
        procedure AsciiCharProc
        procedure BraceOpenProc
        procedure BraceCloseProc
        procedure PointCommaProc
        procedure CRProc
        procedure DotProc
        procedure IdentProc
        procedure IntegerProc
        procedure DollarProc
        procedure LFProc
        procedure NullProc
        procedure NumberProc
        procedure RoundOpenProc
        procedure RoundCloseProc
        procedure SetAttribute ( AIndex : TSynPasAttribute ; AValue : TLazEditHighlighterAttributes )
        procedure SlashProc
        procedure SpaceProc
        procedure StringProc
        procedure UnknownProc
        procedure GreaterThan
        procedure SmallerThan
        procedure MakeMethodTables
        procedure AnsiProc
        procedure PasStyleProc
        procedure CStyleProc
        procedure SetComments ( Value : CommentStyles )
        function GetStringDelim : TStringDelim
        procedure SetStringDelim ( const Value : TStringDelim )
        function GetIdentifierChars : string
        procedure SetIdentifierChars ( const Value : string )
        procedure SetDetectPreprocessor ( Value : boolean )
        procedure SetKeyWords ( const Value : TStrings )
        procedure SetConstants ( const Value : TStrings )
        procedure SetObjects ( const Value : TStrings )
        function IsObject ( const AObject : string ) : boolean
        procedure SetMarkup ( const Value : boolean )
        procedure SetEntity ( const Value : boolean )
        procedure SetDollarVariables ( const Value : boolean )
        procedure SetActiveDot ( const Value : boolean )
        protected
        function GetIdentChars : TSynIdentChars; override;
        public
        class function GetLanguageName : string; override;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        function GetTokenClassAttribute ( ATkClass : TLazEditTokenClass ; ATkDetails : TLazEditTokenDetails = [ ] ) : TLazEditTextAttribute; override;
        function GetEol : Boolean; override;
        function GetRange : Pointer; override;
        function GetTokenID : TtkTokenKind
        function GetToken : String; override;
        procedure GetTokenEx ( out TokenStart : PChar ; out TokenLength : integer ); override;
        function GetTokenAttribute : TLazEditTextAttribute; override;
        function GetTokenKind : integer; override;
        function GetTokenPos : Integer; override;
        //mh 2000-11-08
        function IsKeyword ( const AKeyword : string ) : boolean; override;
        function IsConstant ( const AConstant : string ) : boolean
        procedure Next; override;
        procedure ResetRange; override;
        procedure SetRange ( Value : Pointer ); override;
        procedure InitForScanningLine; override;
        function SaveToRegistry ( RootKey : HKEY ; Key : string ) : boolean; override;
        function LoadFromRegistry ( RootKey : HKEY ; Key : string ) : boolean; override;
        procedure LoadHighLighter ( aFile : string )
        published
        property CommentAttri : TLazEditHighlighterAttributes index attribComment read fCommentAttri write SetAttribute
        property Comments : CommentStyles read fComments write SetComments
        property DetectPreprocessor : boolean read fDetectPreprocessor write SetDetectPreprocessor
        property IdentifierAttri : TLazEditHighlighterAttributes index attribIdentifier read fIdentifierAttri write SetAttribute
        property IdentifierChars : string read GetIdentifierChars write SetIdentifierChars
        property KeyAttri : TLazEditHighlighterAttributes index attribKey read fKeyAttri write SetAttribute
        property ConstantAttri : TLazEditHighlighterAttributes index attribConstant read fConstantAttri write SetAttribute
        property ObjectAttri : TLazEditHighlighterAttributes index attribObject read fObjectAttri write SetAttribute
        property EntityAttri : TLazEditHighlighterAttributes index attribEntity read fEntityAttri write SetAttribute
        property VariableAttri : TLazEditHighlighterAttributes index attribVariable read fVariableAttri write SetAttribute
        property DotAttri : TLazEditHighlighterAttributes index attribDot read FDotAttri write SetAttribute
        property KeyWords : TStrings read fKeyWords write SetKeyWords
        property Constants : TStrings read fConstants write SetConstants
        property Objects : TStrings read fObjects write SetObjects
        property NumberAttri : TLazEditHighlighterAttributes index attribNumber read fNumberAttri write SetAttribute
        property PreprocessorAttri : TLazEditHighlighterAttributes index attribPreprocessor read fPreprocessorAttri write SetAttribute
        property SpaceAttri : TLazEditHighlighterAttributes index attribSpace read fSpaceAttri write SetAttribute
        property StringAttri : TLazEditHighlighterAttributes index attribString read fStringAttri write SetAttribute
        property SymbolAttri : TLazEditHighlighterAttributes index attribSymbol read fSymbolAttri write SetAttribute
        property StringDelim : TStringDelim read GetStringDelim write SetStringDelim default sdSingleQuote
        property Markup : boolean read FMarkup write SetMarkup
        property Entity : boolean read FEntity write SetEntity
        property DollarVariables : boolean read FDollarVariables write SetDollarVariables
        property ActiveDot : boolean read FActiveDot write SetActiveDot

implementation

var
    Identifiers : array [ #0 .. #255 ] of ByteBool

procedure MakeIdentTable:
    var
        I : Char
        idents : string
    idents := '_0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ-?!'
    for I := #0 to #255 do:
        if pos ( i , idents ) > 0 then:
            identifiers [ i ] := true
        else:
            identifiers [ i ] := false
        //    case I in ['_', '0'..'9', 'a'..'z', 'A'..'Z','-','?','!'] of true: Identifiers[I] := True;
        //    else Identifiers[I] := False;
        //    end;

function TSynAnySyn . IsKeyword ( const AKeyword : string ) : boolean:
    var
        I : Integer
    Result := TStringList ( fKeywords ) . Find ( AKeyword , I )
    {  First := 0;
  Last := fKeywords.Count - 1;
  Result := False;
  while First <= Last do
  begin
    I := (First + Last) shr 1;
    Compare := UTF8CompareLatinTextFast(fKeywords[i], AKeyword);
    if Compare = 0 then
    begin
      Result := True;
      break;
    end else
      if Compare < 0 then First := I + 1 else Last := I - 1;
  end;  }
{ IsKeyWord }

function TSynAnySyn . IsConstant ( const AConstant : string ) : boolean:
    var
        I : Integer
    Result := TStringList ( fConstants ) . Find ( AConstant , I )
    {  First := 0;
  Last := fConstants.Count - 1;
  Result := False;
  while First <= Last do
  begin
    I := (First + Last) shr 1;
    Compare := UTF8CompareLatinTextFast(fConstants[i], AConstant);
    if Compare = 0 then
    begin
      Result := True;
      break;
    end else
      if Compare < 0 then First := I + 1 else Last := I - 1;
  end;  }
{ IsConstant }

function TSynAnySyn . IsObject ( const AObject : string ) : boolean:
    var
        I : Integer
    Result := TStringList ( fObjects ) . Find ( AObject , I )
    {  First := 0;
  Last := fObjects.Count - 1;
  Result := False;
  while First <= Last do
  begin
    I := (First + Last) shr 1;
    Compare := UTF8CompareLatinTextFast(fObjects[i], AObject);
    if Compare = 0 then
    begin
      Result := True;
      break;
    end else
      if Compare < 0 then First := I + 1 else Last := I - 1;
  end; }
{ IsObject }

procedure TSynAnySyn . MakeMethodTables:
    var
        I : Char
    for I := #0 to #255 do:
        case I of:
            #39:
                if csVBStyle in comments then:
                    fProcTable [ I ] := @ ApostropheProc
                    fStringDelimch := #34
                else:
                    fProcTable [ I ] := @ UnknownProc
            '<':
                if markup then:
                    fProcTable [ i ] := @ SmallerThan
                else:
                    fProcTable [ I ] := @ UnknownProc
            '>':
                if markup then:
                    fProcTable [ i ] := @ GreaterThan
                else:
                    fProcTable [ I ] := @ UnknownProc
            '&':
                if Entity then:
                    fProcTable [ i ] := @ AmpersandProc
                else:
                    fProcTable [ I ] := @ UnknownProc
            '#':
                fProcTable [ I ] := @ AsciiCharProc
            '{':
                fProcTable [ I ] := @ BraceOpenProc
            '}':
                fProcTable [ I ] := @ BraceCloseProc
            ';':
                fProcTable [ I ] := @ PointCommaProc
            #13:
                fProcTable [ I ] := @ CRProc
            'A' .. 'Z' , 'a' .. 'z' , '_':
                fProcTable [ I ] := @ IdentProc
            '$':
                if dollarvariables then:
                    fProcTable [ I ] := @ DollarProc
                else:
                    fProcTable [ I ] := @ IntegerProc
            '.':
                fProcTable [ i ] := @ DotProc
            #10:
                fProcTable [ I ] := @ LFProc
            #0:
                fProcTable [ I ] := @ NullProc
            '0' .. '9':
                fProcTable [ I ] := @ NumberProc
            '(':
                fProcTable [ I ] := @ RoundOpenProc
            ')':
                fProcTable [ I ] := @ RoundCloseProc
            '/':
                fProcTable [ I ] := @ SlashProc
            #1 .. #9 , #11 , #12 , #14 .. #32:
                fProcTable [ I ] := @ SpaceProc
            else:
                fProcTable [ I ] := @ UnknownProc
    fProcTable [ fStringDelimCh ] := @ StringProc

constructor TSynAnySyn . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    fUserData := TIniList . Create
    fKeyWords := TStringListUTF8Fast . Create
    TStringList ( fKeyWords ) . Sorted := True
    TStringList ( fKeyWords ) . Duplicates := dupIgnore
    fConstants := TStringListUTF8Fast . Create
    TStringList ( fConstants ) . Sorted := True
    TStringList ( fConstants ) . Duplicates := dupIgnore
    fObjects := TStringListUTF8Fast . Create
    TStringList ( fObjects ) . Sorted := True
    TStringList ( fObjects ) . Duplicates := dupIgnore
    fCommentAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrComment , SYNS_XML_AttrComment )
    fCommentAttri . Style := [ fsItalic ]
    AddAttribute ( fCommentAttri )
    fIdentifierAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrIdentifier , SYNS_XML_AttrIdentifier )
    AddAttribute ( fIdentifierAttri )
    fKeyAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrReservedWord , SYNS_XML_AttrReservedWord )
    fKeyAttri . Style := [ fsBold ]
    AddAttribute ( fKeyAttri )
    fConstantAttri := TLazEditHighlighterAttributes . Create ( 'jan_constant' )
    fConstantAttri . Style := [ fsBold ]
    fConstantAttri . Foreground := clfuchsia
    AddAttribute ( fConstantAttri )
    fObjectAttri := TLazEditHighlighterAttributes . Create ( 'jan_object' )
    fObjectAttri . Style := [ fsBold ]
    fObjectAttri . Foreground := clmaroon
    AddAttribute ( fObjectAttri )
    fEntityAttri := TLazEditHighlighterAttributes . Create ( 'jan_entity' )
    fEntityAttri . Style := [ fsBold ]
    fEntityAttri . Foreground := cllime
    AddAttribute ( fEntityAttri )
    fDotAttri := TLazEditHighlighterAttributes . Create ( 'jan_dot' )
    fDotAttri . Style := [ fsBold ]
    fDotAttri . Foreground := clgreen
    AddAttribute ( fDotAttri )
    fNumberAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrNumber , SYNS_XML_AttrNumber )
    AddAttribute ( fNumberAttri )
    fSpaceAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrSpace , SYNS_XML_AttrSpace )
    AddAttribute ( fSpaceAttri )
    fStringAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrString , SYNS_XML_AttrString )
    AddAttribute ( fStringAttri )
    fSymbolAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrSymbol , SYNS_XML_AttrSymbol )
    AddAttribute ( fSymbolAttri )
    fVariableAttri := TLazEditHighlighterAttributes . Create ( 'jan_Variable' )
    fVariableAttri . Style := [ fsBold ]
    fVariableAttri . Foreground := clpurple
    AddAttribute ( fVariableAttri )
    fPreprocessorAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrPreprocessor , SYNS_XML_AttrPreprocessor )
    AddAttribute ( fPreprocessorAttri )
    SetAttributesOnChange ( @ DefHighlightChange )

    fStringDelimCh := ''''
    fIdentChars := inherited GetIdentChars
    MakeMethodTables
    fRange := rsUnknown
{ Create }

destructor TSynAnySyn . Destroy:
    fUserData . free
    fKeyWords . Free
    FConstants . Free
    FObjects . Free
    inherited Destroy
{ Destroy }

procedure TSynAnySyn . InitForScanningLine:
    inherited
    Run := 0
    Next

procedure TSynAnySyn . AnsiProc:
    case LinePtr [ Run ] of:
        #0:
            NullProc
        #10:
            LFProc
        #13:
            CRProc
        else:
            fTokenID := tkComment
            repeat:
                if ( LinePtr [ Run ] = '*' ) and ( LinePtr [ Run + 1 ] = ')' ) then:
                    fRange := rsUnKnown
                    Inc ( Run , 2 )
                    break
                Inc ( Run )
            until LinePtr [ Run ] in [ #0 , #10 , #13 ]

procedure TSynAnySyn . PasStyleProc:
    case LinePtr [ Run ] of:
        #0:
            NullProc
        #10:
            LFProc
        #13:
            CRProc
        else:
            fTokenID := tkComment
            repeat:
                if LinePtr [ Run ] = '}' then:
                    fRange := rsUnKnown
                    Inc ( Run )
                    break
                Inc ( Run )
            until LinePtr [ Run ] in [ #0 , #10 , #13 ]

procedure TSynAnySyn . CStyleProc:
    case LinePtr [ Run ] of:
        #0:
            NullProc
        #10:
            LFProc
        #13:
            CRProc
        else:
            fTokenID := tkComment
            repeat:
                if ( LinePtr [ Run ] = '*' ) and ( LinePtr [ Run + 1 ] = '/' ) then:
                    fRange := rsUnKnown
                    Inc ( Run , 2 )
                    break
                Inc ( Run )
            until LinePtr [ Run ] in [ #0 , #10 , #13 ]

procedure TSynAnySyn . AsciiCharProc:
    if fDetectPreprocessor then:
        fTokenID := tkPreprocessor
        repeat:
            inc ( Run )
        until LinePtr [ Run ] in [ #0 , #10 , #13 ]
    else:
        fTokenID := tkString
        repeat:
            inc ( Run )
        until not ( LinePtr [ Run ] in [ '0' .. '9' ] )

procedure TSynAnySyn . BraceOpenProc:
    if csPasStyle in fComments then:
        fTokenID := tkComment
        fRange := rsPasStyle
        inc ( Run )
        while LinePtr [ Run ] <> #0 do:
            case LinePtr [ Run ] of:
                '}':
                    fRange := rsUnKnown
                    inc ( Run )
                    break
                #10:
                    break

                #13:
                    break
                else:
                    inc ( Run )
    else:
        inc ( Run )
        fTokenID := tkSymbol

procedure TSynAnySyn . BraceCloseProc:
    inc ( Run )
    FTokenID := tkSymbol

procedure TSynAnySyn . PointCommaProc:
    if ( csASmStyle in fComments ) or ( csBasStyle in fComments ) then:
        fTokenID := tkComment
        fRange := rsUnknown
        inc ( Run )
        while LinePtr [ Run ] <> #0 do:
            fTokenID := tkComment
            inc ( Run )
    else:
        inc ( Run )
        fTokenID := tkSymbol

procedure TSynAnySyn . CRProc:
    fTokenID := tkSpace
    Inc ( Run )
    if LinePtr [ Run ] = #10 then:
        Inc ( Run )

procedure TSynAnySyn . IdentProc:
    var
        aToken : string
    while Identifiers [ LinePtr [ Run ] ] do:
        inc ( Run )
    aToken := GetToken
    if IsKeyWord ( aToken ) then:
        if not Markup then:
            fTokenId := tkKey
        else:
            if fMarkupOn then:
                fTokenId := tkKey
            else:
                fTokenId := tkIdentifier
    else if IsConstant ( aToken ) then:
        fTokenId := tkConstant
    else if IsObject ( aToken ) then:
        fTokenId := tkObject
    else:
        fTokenId := tkIdentifier

procedure TSynAnySyn . IntegerProc:
    inc ( Run )
    fTokenID := tkNumber
    while LinePtr [ Run ] in [ '0' .. '9' , 'A' .. 'F' , 'a' .. 'f' ] do:
        inc ( Run )

procedure TSynAnySyn . LFProc:
    fTokenID := tkSpace
    inc ( Run )

procedure TSynAnySyn . NullProc:
    fTokenID := tkNull

procedure TSynAnySyn . NumberProc:
    inc ( Run )
    fTokenID := tkNumber
    while LinePtr [ Run ] in [ '0' .. '9' , '.' , 'e' , 'E' , 'x' ] do:
        case LinePtr [ Run ] of:
            'x':
                // handle C style hex numbers
                IntegerProc
                break
            '.':
                if LinePtr [ Run + 1 ] = '.' then:
                    break
        inc ( Run )

procedure TSynAnySyn . RoundOpenProc:
    inc ( Run )
    if csAnsiStyle in fComments then:
        case LinePtr [ Run ] of:
            '*':
                fTokenID := tkComment
                fRange := rsAnsi
                inc ( Run )
                while LinePtr [ Run ] <> #0 do:
                    case LinePtr [ Run ] of:
                        '*':
                            if LinePtr [ Run + 1 ] = ')' then:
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
            '.':
                inc ( Run )
                fTokenID := tkSymbol
            else:
                FTokenID := tkSymbol
    else:
        fTokenId := tkSymbol

procedure TSynAnySyn . RoundCloseProc:
    inc ( Run )
    FTokenID := tkSymbol

procedure TSynAnySyn . SetAttribute ( AIndex : TSynPasAttribute ; AValue : TLazEditHighlighterAttributes ):
    case AIndex of:
        attribComment:
            FCommentAttri . Assign ( AValue )
        attribIdentifier:
            FIdentifierAttri . Assign ( AValue )
        attribKey:
            FKeyAttri . Assign ( AValue )
        attribConstant:
            FConstantAttri . Assign ( AValue )
        attribObject:
            FObjectAttri . Assign ( AValue )
        attribEntity:
            FEntityAttri . Assign ( AValue )
        attribVariable:
            FVariableAttri . Assign ( AValue )
        attribNumber:
            FNumberAttri . Assign ( AValue )
        attribDot:
            FDotAttri . Assign ( AValue )
        attribPreprocessor:
            FPreprocessorAttri . Assign ( AValue )
        attribSpace:
            FSpaceAttri . Assign ( AValue )
        attribString:
            FStringAttri . Assign ( AValue )
        attribSymbol:
            FSymbolAttri . Assign ( AValue )

procedure TSynAnySyn . SlashProc:
    case LinePtr [ Run + 1 ] of:
        '/':
            inc ( Run , 2 )
            fTokenID := tkComment
            while LinePtr [ Run ] <> #0 do:
                case LinePtr [ Run ] of:
                    #10 , #13:
                        break
                inc ( Run )
        '*':
            if csCStyle in fComments then:
                fTokenID := tkComment
                fRange := rsCStyle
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
            else:
                inc ( Run )
                fTokenId := tkSymbol
        else:
            inc ( Run )
            if markup and fmarkupon then:
                fTokenID := tkKey
            else:
                fTokenID := tkSymbol

procedure TSynAnySyn . SpaceProc:
    inc ( Run )
    fTokenID := tkSpace
    while LinePtr [ Run ] in [ #1 .. #9 , #11 , #12 , #14 .. #32 ] do:
        inc ( Run )

procedure TSynAnySyn . StringProc:
    fTokenID := tkString
    if ( LinePtr [ Run + 1 ] = fStringDelimCh ) and ( LinePtr [ Run + 2 ] = fStringDelimCh ) then:
        Inc ( Run , 2 )
    repeat:
        case LinePtr [ Run ] of:
            #0 , #10 , #13:
                break
        inc ( Run )
    until LinePtr [ Run ] = fStringDelimCh
    if LinePtr [ Run ] <> #0 then:
        inc ( Run )

procedure TSynAnySyn . UnknownProc:
    inc ( Run )
    // continued utf8 subcode
    while ( LinePtr [ Run ] in [ #128 .. #191 ] ) OR ( ( LinePtr [ Run ] <> #0 ) and ( fProcTable [ LinePtr [ Run ] ] = @ UnknownProc ) ) do:
        inc ( Run )
    fTokenID := tkUnKnown

procedure TSynAnySyn . Next:
    fTokenPos := Run
    case fRange of:
        rsAnsi:
            AnsiProc
        rsPasStyle:
            PasStyleProc
        rsCStyle:
            CStyleProc
        else:
            fProcTable [ LinePtr [ Run ] ]

function TSynAnySyn . GetTokenClassAttribute ( ATkClass : TLazEditTokenClass ; ATkDetails : TLazEditTokenDetails ) : TLazEditTextAttribute:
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
        tcDirective:
            Result := fPreprocessorAttri
        else:
            Result := nil

function TSynAnySyn . GetEol : Boolean:
    Result := fTokenId = tkNull

function TSynAnySyn . GetRange : Pointer:
    Result := Pointer ( PtrUInt ( fRange ) )

function TSynAnySyn . GetToken : String:
    var
        Len : LongInt
    Len := Run - fTokenPos
    Result := ''
    SetString ( Result , ( LinePtr + fTokenPos ) , Len )

procedure TSynAnySyn . GetTokenEx ( out TokenStart : PChar ; out TokenLength : integer ):
    TokenLength := Run - fTokenPos
    TokenStart := LinePtr + fTokenPos

function TSynAnySyn . GetTokenID : TtkTokenKind:
    Result := fTokenId

function TSynAnySyn . GetTokenAttribute : TLazEditTextAttribute:
    case fTokenID of:
        tkComment:
            Result := fCommentAttri
        tkIdentifier:
            Result := fIdentifierAttri
        tkEntity:
            result := fEntityAttri
        tkKey:
            Result := fKeyAttri
        tkConstant:
            Result := fConstantAttri
        tkObject:
            Result := fObjectAttri
        tkNumber:
            Result := fNumberAttri
        tkPreprocessor:
            Result := fPreprocessorAttri
        tkSpace:
            Result := fSpaceAttri
        tkString:
            Result := fStringAttri
        tkSymbol:
            Result := fSymbolAttri
        tkDollarVariable:
            Result := fVariableAttri
        tkDot:
            result := fDotAttri
        tkUnknown:
            Result := fSymbolAttri
        else:
            Result := nil

function TSynAnySyn . GetTokenKind : integer:
    Result := Ord ( fTokenId )

function TSynAnySyn . GetTokenPos : Integer:
    Result := fTokenPos

procedure TSynAnySyn . ResetRange:
    fRange := rsUnknown

procedure TSynAnySyn . SetRange ( Value : Pointer ):
    fRange := TRangeState ( PtrUInt ( Value ) )

procedure TSynAnySyn . SetComments ( Value : CommentStyles ):
    if fComments = Value then:
        exit
    fComments := Value
    MakeMethodTables
    DefHighLightChange ( nil )

class function TSynAnySyn . GetLanguageName : string:
    Result := SYNS_LangGeneral

function TSynAnySyn . LoadFromRegistry ( RootKey : HKEY ; Key : string ) : boolean:
    var
        r : TRegistry
    r := TRegistry . Create
    try:
        r . RootKey := RootKey
        if r . OpenKeyReadOnly ( Key ) then:
            if r . ValueExists ( 'KeyWords' ) then:
                KeyWords . Text := r . ReadString ( 'KeyWords' )
            Result := inherited LoadFromRegistry ( RootKey , Key )
        else:
            Result := false
    finally:
        r . Free

function TSynAnySyn . SaveToRegistry ( RootKey : HKEY ; Key : string ) : boolean:
    var
        r : TRegistry
    r := TRegistry . Create
    try:
        r . RootKey := RootKey
        if r . OpenKey ( Key , true ) then:
            Result := true
            r . WriteString ( 'KeyWords' , KeyWords . Text )
            Result := inherited SaveToRegistry ( RootKey , Key )
        else:
            Result := false
    finally:
        r . Free

function TSynAnySyn . GetStringDelim : TStringDelim:
    if fStringDelimCh = '''' then:
        Result := sdSingleQuote
    else:
        Result := sdDoubleQuote

procedure TSynAnySyn . SetStringDelim ( const Value : TStringDelim ):
    var
        newCh : char
    case Value of:
        sdSingleQuote:
            newCh := ''''
        else:
            newCh := '"'
    //case
    if newCh <> fStringDelimCh then:
        fStringDelimCh := newCh
        MakeMethodTables

function TSynAnySyn . GetIdentifierChars : string:
    var
        ch : char
        s : shortstring
    s := ''
    for ch := #0 to #255 do:
        if ch in fIdentChars then:
            s := s + ch
    Result := s

procedure TSynAnySyn . SetIdentifierChars ( const Value : string ):
    var
        i : integer
    fIdentChars := [ ]
    for i := 1 to Length ( Value ) do:
        fIdentChars := fIdentChars + [ Value [ i ] ]
    //for

function TSynAnySyn . GetIdentChars : TSynIdentChars:
    Result := fIdentChars

procedure TSynAnySyn . SetDetectPreprocessor ( Value : boolean ):
    if Value <> fDetectPreprocessor then:
        fDetectPreprocessor := Value
        DefHighlightChange ( Self )

procedure TSynAnySyn . ApostropheProc:
    fTokenID := tkComment
    repeat:
        inc ( Run )
    until LinePtr [ Run ] in [ #0 , #10 , #13 ]

procedure TSynAnySyn . SetKeyWords ( const Value : TStrings ):
    var
        i : Integer
    if Value <> nil then:
        Value . BeginUpdate
        for i := 0 to Value . Count - 1 do:
            Value [ i ] := UpperCase ( Value [ i ] )
        Value . EndUpdate
    fKeyWords . Assign ( Value )
    DefHighLightChange ( nil )

procedure TSynAnySyn . SetConstants ( const Value : TStrings ):
    var
        i : Integer
    if Value <> nil then:
        Value . BeginUpdate
        for i := 0 to Value . Count - 1 do:
            Value [ i ] := UpperCase ( Value [ i ] )
        Value . EndUpdate
    fConstants . Assign ( Value )
    DefHighLightChange ( nil )

procedure TSynAnySyn . SetObjects ( const Value : TStrings ):
    var
        i : Integer
    if Value <> nil then:
        Value . BeginUpdate
        for i := 0 to Value . Count - 1 do:
            Value [ i ] := UpperCase ( Value [ i ] )
        Value . EndUpdate
    fObjects . Assign ( Value )
    DefHighLightChange ( nil )

procedure TSynAnySyn . SetMarkup ( const Value : boolean ):
    if value <> FMarkup then:
        FMarkup := Value
        DefHighLightChange ( nil )

procedure TSynAnySyn . GreaterThan:
    inc ( Run )
    if markup then:
        fMarkupOn := false
        fTokenId := tkKey
    else:
        fTokenID := tkUnKnown

procedure TSynAnySyn . SmallerThan:
    inc ( Run )
    if markup then:
        fMarkupOn := true
        fTokenId := tkKey
    else:
        fTokenID := tkUnKnown

procedure TSynAnySyn . LoadHighLighter ( aFile : string ):
    var
        hini : TIniList
        s : string
        b : boolean
        HL : TSynAnySyn
        i : integer
        genlist : TStringlist

    function StyleToStr ( aStyle : TFontStyles ) : string:
        Result := ''
        if ( fsbold in aStyle ) then:
            result := result + 'bold,'
        if ( fsitalic in aStyle ) then:
            result := result + 'italic,'
        if ( fsunderline in aStyle ) then:
            result := result + 'underline'

    procedure ReadAttribute ( attr : TLazEditHighlighterAttributes ; attrname : string ):
        s := ''
        if ( fsbold in attr . Style ) then:
            s := 'bold,'
        if ( fsitalic in attr . Style ) then:
            s := s + 'italic,'
        if ( fsunderline in attr . Style ) then:
            s := s + 'underline'
        s := hini . ReadString ( AttrName , 'Style' , s )
        if ( s = 'normal' ) or ( s = '' ) then:
            attr . style := [ ]
        else:
            if pos ( 'bold' , s ) > 0 then:
                attr . style := attr . style + [ fsbold ]
            else:
                attr . style := attr . style - [ fsbold ]
            if pos ( 'italic' , s ) > 0 then:
                attr . style := attr . style + [ fsitalic ]
            else:
                attr . style := attr . style - [ fsitalic ]
            if pos ( 'underline' , s ) > 0 then:
                attr . style := attr . style + [ fsunderline ]
            else:
                attr . style := attr . style - [ fsunderline ]
        s := colortostring ( Attr . Background )
        s := hini . ReadString ( AttrName , 'Background' , s )
        Attr . Background := stringtocolor ( s )
        s := colortostring ( Attr . Foreground )
        s := hini . ReadString ( AttrName , 'Foreground' , s )
        Attr . Foreground := stringtocolor ( s )

    if FileExistsUTF8 ( aFile ) then:
        HL := self
        fUserData . LoadFromFile ( UTF8ToSys ( aFile ) )
        hini := fUserData
        // attributes
        ReadAttribute ( HL . Commentattri , 'Comment' )
        ReadAttribute ( HL . Identifierattri , 'Identifier' )
        ReadAttribute ( HL . Keyattri , 'Key' )
        ReadAttribute ( HL . Constantattri , 'Constant' )
        ReadAttribute ( HL . Objectattri , 'Object' )
        ReadAttribute ( HL . Numberattri , 'Number' )
        ReadAttribute ( HL . Spaceattri , 'Space' )
        ReadAttribute ( HL . Stringattri , 'String' )
        ReadAttribute ( HL . Symbolattri , 'Symbol' )
        ReadAttribute ( HL . Entityattri , 'Entity' )
        ReadAttribute ( HL . Variableattri , 'Variables' )
        ReadAttribute ( HL . DotAttri , 'Dot' )
        // comment style
        HL . Comments := [ ]
        if hini . ReadBool ( 'CommentStyle' , 'ansi' , false ) then:
            HL . comments := HL . Comments + [ csAnsiStyle ]
        if hini . ReadBool ( 'CommentStyle' , 'pas' , false ) then:
            HL . comments := HL . Comments + [ csPasStyle ]
        if hini . ReadBool ( 'CommentStyle' , 'c' , false ) then:
            HL . comments := HL . Comments + [ csCStyle ]
        if hini . ReadBool ( 'CommentStyle' , 'asm' , false ) then:
            HL . comments := HL . Comments + [ csAsmStyle ]
        if hini . ReadBool ( 'CommentStyle' , 'bas' , false ) then:
            HL . comments := HL . Comments + [ csBasStyle ]
        if hini . ReadBool ( 'CommentStyle' , 'vb' , false ) then:
            HL . comments := HL . Comments + [ csVBStyle ]
        // markup switch for html, xml, xsl etc.
        HL . markup := hini . ReadBool ( 'Switches' , 'markup' , false )
        // entity switch for html, xml, xsl etc.
        HL . entity := hini . ReadBool ( 'Switches' , 'entity' , false )
        // $variable switch for languages like perl and php
        HL . dollarvariables := hini . ReadBool ( 'Switches' , 'dollarvariables' , false )
        // .dot switch for object methods and properties
        HL . ActiveDot := hini . ReadBool ( 'Switches' , 'activedot' , false )
        // string delimiter
        b := hini . ReadBool ( 'String Delimiter' , 'Double Quotes' , false )
        if b then:
            HL . StringDelim := sdDoubleQuote
        else:
            HL . StringDelim := sdSingleQuote
        genlist := TStringList . create
        genlist . UseLocale := false
        // read keywords
        hini . ReadSectionNames ( 'Keywords' , genlist )
        if genlist . count > 0 then:
            for i := 0 to genlist . count - 1 do:
                genlist [ i ] := uppercase ( genlist [ i ] )
        HL . KeyWords . assign ( genlist )

        hini . ReadSectionNames ( 'Constants' , genlist )
        if genlist . count > 0 then:
            for i := 0 to genlist . count - 1 do:
                genlist [ i ] := uppercase ( genlist [ i ] )
        HL . Constants . assign ( genlist )

        hini . ReadSectionNames ( 'Objects' , genlist )
        if genlist . count > 0 then:
            for i := 0 to genlist . count - 1 do:
                genlist [ i ] := uppercase ( genlist [ i ] )
        HL . Objects . assign ( genlist )

        genlist . free
        makemethodtables

{ TIniList }

function TIniList . GetKeyIndex ( asection , akey : string ) : integer:
    var
        i , c : integer
    result := - 1
    i := self . IndexOf ( '[' + asection + ']' )
    if i = - 1 then:
        exit
    c := self . Count
    inc ( i )
    while ( i < c ) and ( pos ( '=' , strings [ i ] ) <> 0 ) do:
        if comparetext ( names [ i ] , akey ) = 0 then:
            result := i
            exit
        inc ( i )

function TIniList . GetKeyValue ( asection , akey : string ) : string:
    var
        i , p : integer
    result := ''
    i := getkeyindex ( asection , akey )
    if i = - 1 then:
        exit
    p := pos ( '=' , strings [ i ] )
    result := copy ( strings [ i ] , p + 1 , maxint )

function TIniList . ReadBool ( asection , akey : string ; adefault : boolean ) : boolean:
    var
        keyvalue : string
    result := adefault
    keyvalue := GetKeyValue ( asection , akey )
    result := comparetext ( 'true' , keyvalue ) = 0

function TIniList . ReadInteger ( asection , akey : string ; adefault : integer ) : integer:
    var
        keyvalue : string
    result := adefault
    keyvalue := GetKeyValue ( asection , akey )
    try:
        result := strtoint ( keyvalue )
    except:

procedure TIniList . ReadSectionNames ( asection : string ; alist : TStrings ):
    var
        i , c , p : integer
        s : string
    alist . Clear
    i := self . IndexOf ( '[' + asection + ']' )
    if i = - 1 then:
        exit
    inc ( i )
    c := count
    while ( i < c ) and ( pos ( '[' , strings [ i ] ) = 0 ) and ( strings [ i ] <> '' ) do:
        s := strings [ i ]
        p := pos ( '=' , s )
        if p = 0 then:
            alist . Append ( s )
        else:
            alist . append ( copy ( s , 1 , p - 1 ) )
        inc ( i )

function TIniList . ReadString ( asection , akey , adefault : string ) : string:
    var
        keyvalue : string
    result := adefault
    keyvalue := GetKeyValue ( asection , akey )
    if keyvalue <> '' then:
        result := keyvalue

procedure TSynAnySyn . SetEntity ( const Value : boolean ):
    if value <> FEntity then:
        FEntity := Value
        DefHighLightChange ( nil )

procedure TSynAnySyn . AmpersandProc:
    function testentity : boolean:
        var
            i : integer
        result := false
        i := run
        inc ( i )
        while LinePtr [ i ] <> #0 do:
            case LinePtr [ i ] of:
                ';':
                    fRange := rsUnKnown
                    inc ( i )
                    result := true
                    break
                #10:
                    break
                ' ':
                    break
                #13:
                    break
                else:
                    inc ( i )
        if result then:
            run := i
    if Entity then:
        if testentity then:
            fTokenID := tkEntity
        else:
            inc ( Run )
            fTokenID := tkSymbol
    else:
        inc ( Run )
        fTokenID := tkSymbol

procedure TSynAnySyn . SetDollarVariables ( const Value : boolean ):
    if Value <> FDollarVariables then:
        FDollarVariables := Value
        MakeMethodTables
        DefHighLightChange ( nil )

procedure TSynAnySyn . DollarProc:
    inc ( Run )
    fTokenID := tkDollarVariable
    while LinePtr [ Run ] in [ '0' .. '9' , 'A' .. 'Z' , 'a' .. 'z' , '_' ] do:
        inc ( Run )

procedure TSynAnySyn . DotProc:
    function testdot : boolean:
        var
            i : integer
        result := false
        i := run
        inc ( i )
        while ( LinePtr [ i ] in [ 'a' .. 'z' , 'A' .. 'Z' ] ) do:
            inc ( i )
        if i > ( run + 1 ) then:
            result := true
        if result then:
            run := i
    if not FActiveDot then:
        inc ( Run )
        fTokenID := tkSymbol
    else if testDot then:
        fTokenID := tkDot
    else:
        inc ( Run )
        fTokenID := tkSymbol

procedure TSynAnySyn . SetActiveDot ( const Value : boolean ):
    FActiveDot := Value

initialization
MakeIdentTable
end.
