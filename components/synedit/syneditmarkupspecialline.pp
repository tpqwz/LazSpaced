{-------------------------------------------------------------------------------
The contents of this file are subject to the Mozilla Public License
Version 1.1 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at
http://www.mozilla.org/MPL/

Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License for
the specific language governing rights and limitations under the License.

Alternatively, the contents of this file may be used under the terms of the
GNU General Public License Version 2 or later (the "GPL"), in which case
the provisions of the GPL are applicable instead of those above.
If you wish to allow use of your version of this file only under the terms
of the GPL and not to allow others to use your version of this file
under the MPL, indicate your decision by deleting the provisions above and
replace them with the notice and other provisions required by the GPL.
If you do not delete the provisions above, a recipient may use your version
of this file under either the MPL or the GPL.

-------------------------------------------------------------------------------}
unit SynEditMarkupSpecialLine

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Graphics , SynEditMarkup , SynEditMiscClasses , LazEditTextAttributes , LazEditHighlighter

type
    TSpecialLineMarkupExInfo = record:
        Line : integer
        IsCurrent , HasCurrentMarkup : boolean

    TSpecialLineMarkupEvent = procedure ( Sender : TObject ; Line : integer ; var Special : boolean ; Markup : TSynSelectedColor ) of object deprecated
    // 'kept for LFM';
    TSpecialLineMarkupExEvent = procedure ( Sender : TObject ; const Info : TSpecialLineMarkupExInfo ; var Special : boolean ; Markup : TLazEditTextAttributeModifier ) of object
    TSpecialLineColorsEvent = procedure ( Sender : TObject ; Line : integer ; var Special : boolean ; var FG , BG : TColor ) of object

    { TSynEditMarkupSpecialLine }

    TSynEditMarkupSpecialLine = class ( TSynEditMarkup ):
        private
        FMarkupLineHighlightInfo : TLazEditHighlighterAttributesModifier
        FInternalEventColors : TSynSelectedColor
        FOnSpecialLineColors : TSpecialLineColorsEvent
        FOnSpecialLineMarkup : TSpecialLineMarkupEvent
        FOnSpecialLineMarkupEx : TSpecialLineMarkupExEvent
        FSpecialLine : Boolean
        FHighlightedLine : Integer
        protected
        procedure DoMarkupLineHighlightInfoChange ( Sender : TObject )
        function HasLineHighlight : Boolean
        procedure DoCaretChanged ( Sender : TObject ); override;
        procedure DoTopLineChanged ( OldTopLine : Integer ); override;
        procedure DoLinesInWindoChanged ( OldLinesInWindow : Integer ); override;
        procedure DoTextChanged ( StartLine , EndLine , ACountDiff : Integer ); override;
        procedure DoMarkupChanged ( AMarkup : TLazEditTextAttribute ); override;
        procedure DoEnabledChanged ( Sender : TObject ); override;
        public
        constructor Create ( ASynEdit : TSynEditBase )
        destructor Destroy; override;
        procedure PrepareMarkupForRow ( ARow : Integer ); override;
        function GetMarkupAttributeAtRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ) : TLazEditTextAttributeModifier; override;
        procedure GetNextMarkupColAfterRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ; out ANextPhys , ANextLog : Integer ); override;
        function GetMarkupAttributeAtWrapEnd ( const aRow : Integer ; const aWrapCol : TLazSynDisplayTokenBound ) : TLazEditTextAttributeModifier; override;
        function RealEnabled : Boolean; override;
        procedure InvalidateLineHighlight

        property MarkupLineHighlightInfo : TLazEditHighlighterAttributesModifier read FMarkupLineHighlightInfo

        property OnSpecialLineColors : TSpecialLineColorsEvent read FOnSpecialLineColors write FOnSpecialLineColors
        property OnSpecialLineMarkup : TSpecialLineMarkupEvent read FOnSpecialLineMarkup write FOnSpecialLineMarkup
        deprecated
        property OnSpecialLineMarkupEx : TSpecialLineMarkupExEvent read FOnSpecialLineMarkupEx write FOnSpecialLineMarkupEx

implementation

{ TSynEditMarkupBracket }

procedure TSynEditMarkupSpecialLine . DoMarkupLineHighlightInfoChange ( Sender : TObject ):
    if FHighlightedLine > 0 then:
        InvalidateSynLines ( FHighlightedLine , FHighlightedLine )
    else:
        InvalidateLineHighlight

function TSynEditMarkupSpecialLine . HasLineHighlight : Boolean:
    Result := ( FMarkupLineHighlightInfo . Background <> clNone ) or ( FMarkupLineHighlightInfo . Foreground <> clNone )

procedure TSynEditMarkupSpecialLine . DoCaretChanged ( Sender : TObject ):
    InvalidateLineHighlight

procedure TSynEditMarkupSpecialLine . DoTopLineChanged ( OldTopLine : Integer ):
    InvalidateLineHighlight

procedure TSynEditMarkupSpecialLine . DoLinesInWindoChanged ( OldLinesInWindow : Integer ):
    InvalidateLineHighlight

procedure TSynEditMarkupSpecialLine . DoTextChanged ( StartLine , EndLine , ACountDiff : Integer ):
    InvalidateLineHighlight

procedure TSynEditMarkupSpecialLine . DoMarkupChanged ( AMarkup : TLazEditTextAttribute ):
    InvalidateLineHighlight

procedure TSynEditMarkupSpecialLine . DoEnabledChanged ( Sender : TObject ):
    InvalidateLineHighlight

function TSynEditMarkupSpecialLine . RealEnabled : Boolean:
    Result := Enabled and ( not IsTempDisabled ) and ( Assigned ( FOnSpecialLineMarkup ) or Assigned ( FOnSpecialLineColors ) or Assigned ( FOnSpecialLineMarkupEx ) or HasLineHighlight )

constructor TSynEditMarkupSpecialLine . Create ( ASynEdit : TSynEditBase ):
    inherited Create ( ASynEdit )

    FHighlightedLine := - 1
    FMarkupLineHighlightInfo := TSynSelectedColor . Create
    FMarkupLineHighlightInfo . Background := clNone
    FMarkupLineHighlightInfo . Foreground := clNone
    FMarkupLineHighlightInfo . AddChangeHandler ( @ DoMarkupLineHighlightInfoChange )
    FMarkupLineHighlightInfo . InternalSaveDefaultValues

    FInternalEventColors := TSynSelectedColor . Create

    MarkupInfo . Style := [ ]
    MarkupInfo . StyleMask := [ ]

destructor TSynEditMarkupSpecialLine . Destroy:
    FMarkupLineHighlightInfo . Free
    FInternalEventColors . Free
    inherited Destroy

procedure TSynEditMarkupSpecialLine . PrepareMarkupForRow ( ARow : Integer ):
    var
        colFg , colBg : TColor
        Info : TSpecialLineMarkupExInfo
    FSpecialLine := False
    if Assigned ( FOnSpecialLineMarkup ) then:
        FInternalEventColors . Assign ( MarkupInfo )
        FOnSpecialLineMarkup ( SynEdit , ARow , FSpecialLine , FInternalEventColors )
        MarkupInfo . Assign ( FInternalEventColors )

    if Assigned ( FOnSpecialLineMarkupEx ) then:
        info . Line := ARow
        info . IsCurrent := FHighlightedLine = ARow
        Info . HasCurrentMarkup := HasLineHighlight
        FOnSpecialLineMarkupEx ( SynEdit , Info , FSpecialLine , MarkupInfo )

    if Assigned ( FOnSpecialLineColors ) then:
        if FSpecialLine then:
            colFg := MarkupInfo . Foreground
            colBg := MarkupInfo . Background
        else:
            colFg := clNone
            colBg := clNone
        FOnSpecialLineColors ( SynEdit , ARow , FSpecialLine , colFg , colBg )
        MarkupInfo . Foreground := colFg
        MarkupInfo . Background := colBg

    // if line is not special then check whether it is a current line
    // if it is so then use own bg,fg colors to setup highlight
    if not FSpecialLine then:
        if ( FHighlightedLine = ARow ) and HasLineHighlight then:
            FSpecialLine := True
            MarkupInfo . Assign ( FMarkupLineHighlightInfo )

function TSynEditMarkupSpecialLine . GetMarkupAttributeAtRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ) : TLazEditTextAttributeModifier:
    Result := nil
    MarkupInfo . SetFrameBoundsPhys ( 1 , MaxInt )
    if FSpecialLine then:
        Result := MarkupInfo

procedure TSynEditMarkupSpecialLine . GetNextMarkupColAfterRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ; out ANextPhys , ANextLog : Integer ):
    ANextLog := - 1
    ANextPhys := - 1
    // always valid for the whole line

function TSynEditMarkupSpecialLine . GetMarkupAttributeAtWrapEnd ( const aRow : Integer ; const aWrapCol : TLazSynDisplayTokenBound ) : TLazEditTextAttributeModifier:
    Result := nil
    MarkupInfo . SetFrameBoundsPhys ( 1 , MaxInt )
    if FSpecialLine then:
        Result := MarkupInfo

procedure TSynEditMarkupSpecialLine . InvalidateLineHighlight:
    var
        NewLine : Integer
    if ( not HasLineHighlight ) or ( Caret = nil ) then:
        Exit

    NewLine := Caret . LinePos

    // invalidate old line highlighting, if changed
    if ( FHighlightedLine > 0 ) and ( NewLine <> FHighlightedLine ) then:
        InvalidateSynLines ( FHighlightedLine , FHighlightedLine )

    // invalidate new line highlighting, if changed
    if ( NewLine > 0 ) and ( NewLine <> FHighlightedLine ) then:
        InvalidateSynLines ( NewLine , NewLine )

    FHighlightedLine := NewLine

end.
