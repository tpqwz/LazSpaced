{------------------------------------------------------------------------------
The contents of this file are subject to the Mozilla Public License
Version 1.1 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at
http://www.mozilla.org/MPL/

Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License for
the specific language governing rights and limitations under the License.

The Original Code is: SynHighlighterTex.pas, released 2002-09-18.
Author of this file is Soeren Sproessig.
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

You may retrieve the latest version of this file from sproessig@bs-webdesign.de

The unit SynHighlighterTeX provides SynEdit with a TeX highlighter.

Known Issues:
-------------------------------------------------------------------------------}

unit SynHighlighterTeX

{$I SynEdit.inc}

interface

uses SysUtils , Classes , LCLIntf , LCLType , LazUTF8 , Controls , Graphics , SynEditTypes , SynEditHighlighter , SynEditStrConst , LazEditTextAttributes , LazEditHighlighter

type
    TtkTokenKind = ( tkBrace , tkBracket , tkNull , tkSpace , tkText , tkComment , tkControlSequence , tkMathMode )

    TProcTableProc = procedure of object

type

    { TSynTeXSyn }

    TSynTeXSyn = class ( TSynCustomHighlighter ):
        private
        type
            TSynPasAttribute = ( attribComment , attribText , attribControlSequence , attribMathmode , attribSpace , attribBrace , attribBracket )
        private
        fProcTable : array [ #0 .. #255 ] of TProcTableProc
        Run : LongInt
        fTokenPos : Integer
        fTokenID : TtkTokenKind
        fTextAttri : TLazEditHighlighterAttributes
        fControlSequenceAttri : TLazEditHighlighterAttributes
        fMathmodeAttri : TLazEditHighlighterAttributes
        fCommentAttri : TLazEditHighlighterAttributes
        fSpaceAttri : TLazEditHighlighterAttributes
        fBracketAttri : TLazEditHighlighterAttributes
        fBraceAttri : TLazEditHighlighterAttributes

        function CreateHighlighterAttributes ( AName : PString ; Foreground , Background : TColor ; FontStyles : TFontStyles ) : TLazEditHighlighterAttributes
        //Procedures
        procedure MakeMethodTables
        procedure CRProc
        procedure SetAttribute ( AnIndex : TSynPasAttribute ; AValue : TLazEditHighlighterAttributes )
        procedure TextProc
        procedure LFProc
        procedure NullProc
        procedure CommentProc
        procedure SpaceProc
        procedure ControlSequenceProc
        procedure BraceOpenProc
        procedure BraceCloseProc
        procedure BracketOpenProc
        procedure BracketCloseProc
        procedure MathmodeProc
        protected
        function GetIdentChars : TSynIdentChars; override;
        function GetSampleSource : String; override;
        function GetInitialDefaultFileFilterMask : string; override;
        public
        class function GetLanguageName : string; override;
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
        published
        property CommentAttri : TLazEditHighlighterAttributes index attribComment read fCommentAttri write SetAttribute
        property TextAttri : TLazEditHighlighterAttributes index attribText read fTextAttri write SetAttribute
        property ControlSequenceAttri : TLazEditHighlighterAttributes index attribControlSequence read fControlSequenceAttri write SetAttribute
        property MathmodeAttri : TLazEditHighlighterAttributes index attribMathmode read fMathmodeAttri write SetAttribute
        property SpaceAttri : TLazEditHighlighterAttributes index attribSpace read fSpaceAttri write SetAttribute
        property BraceAttri : TLazEditHighlighterAttributes index attribBrace read fBraceAttri write SetAttribute
        property BracketAttri : TLazEditHighlighterAttributes index attribBracket read fBracketAttri write SetAttribute

implementation

procedure TSynTeXSyn . MakeMethodTables:
    var
        i : Char
    for i := #0 to #255 do:
        case i of:
            #0:
                fProcTable [ I ] := @ NullProc
            #10:
                fProcTable [ I ] := @ LFProc
            #13:
                fProcTable [ I ] := @ CRProc
            #37:
                fProcTable [ I ] := @ CommentProc
            #92:
                fProcTable [ I ] := @ ControlSequenceProc
            #123:
                fProcTable [ I ] := @ BraceOpenProc
            #125:
                fProcTable [ I ] := @ BraceCloseProc
            #91:
                fProcTable [ I ] := @ BracketOpenProc
            #93:
                fProcTable [ I ] := @ BracketCloseProc
            #1 .. #9 , #11 , #12 , #14 .. #32:
                fProcTable [ I ] := @ SpaceProc
            #36:
                fProcTable [ I ] := @ MathmodeProc
            else:
                fProcTable [ I ] := @ TextProc

constructor TSynTeXSyn . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )

    fCommentAttri := CreateHighlighterAttributes ( @ SYNS_AttrComment , clTeal , clNone , [ ] )
    AddAttribute ( fCommentAttri )

    fTextAttri := CreateHighlighterAttributes ( @ SYNS_AttrText , clBlack , clNone , [ ] )
    AddAttribute ( fTextAttri )

    fMathmodeAttri := CreateHighlighterAttributes ( @ SYNS_AttrMathmode , clOlive , clNone , [ fsbold ] )
    AddAttribute ( fMathmodeAttri )

    fSpaceAttri := CreateHighlighterAttributes ( @ SYNS_AttrSpace , clNone , clWhite , [ ] )
    AddAttribute ( fSpaceAttri )

    fControlSequenceAttri := CreateHighlighterAttributes ( @ SYNS_AttrTexCommand , clBlue , clWhite , [ fsBold ] )
    AddAttribute ( fControlSequenceAttri )

    fBracketAttri := CreateHighlighterAttributes ( @ SYNS_AttrSquareBracket , clPurple , clNone , [ ] )
    AddAttribute ( fBracketAttri )

    fBraceAttri := CreateHighlighterAttributes ( @ SYNS_AttrRoundBracket , clRed , clNone , [ fsBold ] )
    AddAttribute ( fBraceAttri )

    //*************************
    SetAttributesOnChange ( @ DefHighlightChange )
    MakeMethodTables
{ Create }

procedure TSynTeXSyn . InitForScanningLine:
    inherited
    Run := 0
    Next
{ SetLine }

procedure TSynTeXSyn . CRProc:
    fTokenID := tkSpace
    Case LinePtr [ Run + 1 ] of:
        #10:
            inc ( Run , 2 )
        else:
            inc ( Run )
{ CRProc }

procedure TSynTeXSyn . SetAttribute ( AnIndex : TSynPasAttribute ; AValue : TLazEditHighlighterAttributes ):
    case AnIndex of:
        attribComment:
            FCommentAttri . Assign ( AValue )
        attribText:
            FTextAttri . Assign ( AValue )
        attribControlSequence:
            FControlSequenceAttri . Assign ( AValue )
        attribMathmode:
            FMathmodeAttri . Assign ( AValue )
        attribSpace:
            FSpaceAttri . Assign ( AValue )
        attribBrace:
            FBraceAttri . Assign ( AValue )
        attribBracket:
            FBracketAttri . Assign ( AValue )

procedure TSynTeXSyn . SpaceProc:
    fTokenID := tkSpace
    inc ( Run )
    while LinePtr [ Run ] in [ #1 .. #9 , #11 , #12 , #14 .. #32 ] do:
        inc ( Run )
{ SpaceProc }

procedure TSynTeXSyn . TextProc:
    fTokenID := tkText
    inc ( Run , UTF8CodepointSize ( @ LinePtr [ Run ] ) )
{ TextProc }

procedure TSynTeXSyn . LFProc:
    fTokenID := tkSpace
    inc ( Run )
{ SpaceProc }

procedure TSynTeXSyn . BraceOpenProc:
    fTokenID := tkBrace
    inc ( Run )
{ BraceOpen }

procedure TSynTeXSyn . BraceCloseProc:
    fTokenID := tkBrace
    inc ( Run )
{ BraceClose }

procedure TSynTeXSyn . BracketOpenProc:
    fTokenID := tkBracket
    inc ( Run )
{ BracketOpen }

procedure TSynTeXSyn . BracketCloseProc:
    fTokenID := tkBracket
    inc ( Run )
{ BracketClose }

procedure TSynTeXSyn . NullProc:
    fTokenID := tkNull
{ NullProc }

procedure TSynTeXSyn . CommentProc:
    fTokenID := tkComment
    repeat:
        case LinePtr [ Run ] of:
            #0 , #10:
                Break
        inc ( Run )
    until LinePtr [ Run ] = #13
    Exit
{ CommentProc }

procedure TSynTeXSyn . MathmodeProc:
    fTokenID := tkMathMode
    Inc ( Run )
{ MathModeProc }

procedure TSynTeXSyn . ControlSequenceProc:
    fTokenID := tkControlSequence
    repeat:
        case LinePtr [ Run ] of:
            #0 .. #31:
                Break
            //No Control Chars !
            #48 .. #57:
                Break
            //No Numbers !
            //Just the Characters that
            //only can follow to '\'
            #33 .. #47 , #58 .. #64 , #91 , #93 , #94 , #123 , #125 , #126:
                if ( LinePtr [ Run - 1 ] = '\' ) then:
                    Inc ( Run , 1 )
                Break
        Inc ( Run )
    until LinePtr [ Run ] = #32
    exit
{ ControlSequenceProc }

procedure TSynTeXSyn . Next:
    fTokenPos := Run
    fProcTable [ LinePtr [ Run ] ] ( )
{ Next }

function TSynTeXSyn . GetTokenClassAttribute ( ATkClass : TLazEditTokenClass ; ATkDetails : TLazEditTokenDetails ) : TLazEditTextAttribute:
    case ATkClass of:
        tcComment:
            Result := fCommentAttri
        tcWhiteSpace:
            Result := fSpaceAttri
        else:
            Result := nil

function TSynTeXSyn . GetEol : Boolean:
    Result := fTokenId = tkNull

function TSynTeXSyn . GetToken : String:
    var
        Len : LongInt
    Result := ''
    Len := Run - fTokenPos
    SetString ( Result , ( LinePtr + fTokenPos ) , Len )
{ GetToken }

procedure TSynTeXSyn . GetTokenEx ( out TokenStart : PChar ; out TokenLength : integer ):
    TokenLength := Run - fTokenPos
    TokenStart := LinePtr + fTokenPos

function TSynTeXSyn . GetTokenID : TtkTokenKind:
    Result := fTokenId
{ GetTokenID }

function TSynTeXSyn . GetTokenAttribute : TLazEditTextAttribute:
    case fTokenID of:
        tkComment:
            Result := fCommentAttri
        tkText:
            Result := fTextAttri
        tkControlSequence:
            Result := fControlSequenceAttri
        tkMathMode:
            Result := fMathmodeAttri
        tkSpace:
            Result := fSpaceAttri
        tkBrace:
            Result := fBraceAttri
        tkBracket:
            Result := fBracketAttri
        else:
            Result := nil
{ GetTokenAttribute }

function TSynTeXSyn . GetTokenKind : integer:
    Result := Ord ( fTokenId )
{ GetTokenKind }

function TSynTeXSyn . GetTokenPos : Integer:
    Result := fTokenPos
{ GetTokenPos }

function TSynTeXSyn . GetIdentChars : TSynIdentChars:
    Result := [ '_' , '0' .. '9' , 'a' .. 'z' , 'A' .. 'Z' ]
{ GetIdentChars }

class function TSynTeXSyn . GetLanguageName : string:
    Result := SYNS_LangTeX
{ GetLanguageName }

function TSynTeXSyn . CreateHighlighterAttributes ( AName : PString ; Foreground , Background : TColor ; FontStyles : TFontStyles ) : TLazEditHighlighterAttributes:
    Result := TLazEditHighlighterAttributes . Create ( AName )
    if Foreground <> clNone then:
        Result . Foreground := ForeGround
    if Background <> clNone then:
        Result . Background := Background
    Result . Style := FontStyles

function TSynTeXSyn . GetSampleSource : String:
    Result := '\documentclass[a4paper]{article}' + #13#10 + '% LaTeX sample source' + #13#10 + '\begin{document}' + #13#10 + 'Here is a formula: $ (2x + 3)*5y $' + #13#10 + '\end{document}'

function TSynTeXSyn . GetInitialDefaultFileFilterMask : string:
    Result := SYNS_FilterTeX

initialization
RegisterPlaceableHighlighter ( TSynTeXSyn )

end.
