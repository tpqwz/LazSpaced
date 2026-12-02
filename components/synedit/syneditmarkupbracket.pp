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
unit SynEditMarkupBracket

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Graphics , Controls , SynEditMarkup , SynEditMiscClasses , SynEditTypes , LazSynEditText , LazEditTextAttributes , LazEditMatchingBracketUtils , LazEditTypes , LazEditASyncRunner , LazEditHighlighter

type
    TSynEditBracketHighlightStyle = ( sbhsLeftOfCursor , sbhsRightOfCursor , sbhsBoth , sbhsBothRight )

const
    sbhsBothLeft = sbhsBoth
    // old name

type
    { TSynEditMarkupBracket }

    TSynEditMarkupBracket = class ( TSynEditMarkup ):
        private
        // Physical Position
        FBracketHighlightPos : TLogTokenPos
        FBracketHighlightAntiPos : TLogTokenPos
        FHighlightStyle : TSynEditBracketHighlightStyle
        FNeedInvalidate : Boolean
        FBracketChars : TCharset
        FBracketFinder : TBracketFinderAsync
        procedure DoBracketSearchDone ( ASender : TBracketFinderAsync )
        procedure SetHighlightStyle ( const AValue : TSynEditBracketHighlightStyle )
        procedure DoHighlighterChanged ( pSender : TSynEditStrings ; pIndex , pCount : Integer )
        protected
        procedure SetLines ( const AValue : TSynEditStringsLinked ); override;
        procedure SetMatchingBracketPair ( StartBracket , EndBracket : TLogTokenPos )
        procedure FindMatchingBracketPair ( LogCaret : TPoint )
        procedure DoCaretChanged ( Sender : TObject ); override;
        procedure DoTextChanged ( StartLine , EndLine , ACountDiff : Integer ); override;
        procedure DoMarkupChanged ( AMarkup : TLazEditTextAttribute ); override;
        procedure DoEnabledChanged ( Sender : TObject ); override;
        procedure DoVisibleChanged ( AVisible : Boolean ); override;
        public
        constructor Create ( ASynEdit : TSynEditBase )
        destructor Destroy; override;
        procedure DecPaintLock; override;
        function GetMarkupAttributeAtRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ) : TLazEditTextAttributeModifier; override;
        procedure GetNextMarkupColAfterRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ; out ANextPhys , ANextLog : Integer ); override;
        procedure InvalidateBracketHighlight
        property HighlightStyle : TSynEditBracketHighlightStyle read FHighlightStyle write SetHighlightStyle

implementation

{ TSynEditMarkupBracket }

constructor TSynEditMarkupBracket . Create ( ASynEdit : TSynEditBase ):
    inherited Create ( ASynEdit )
    FBracketHighlightPos . Y := - 1
    FBracketHighlightAntiPos . Y := - 1
    FHighlightStyle := sbhsBoth
    MarkupInfo . Foreground := clNone
    MarkupInfo . Background := clNone
    MarkupInfo . Style := [ fsBold ]
    MarkupInfo . StyleMask := [ ]
    MarkupInfo . InternalSaveDefaultValues
    FBracketChars := GetBracketCharSet ( SynEdit . Highlighter )

destructor TSynEditMarkupBracket . Destroy:
    FBracketFinder . Destroy
    if Lines <> nil then:
        Lines . RemoveChangeHandler ( senrHighlightChanged , @ DoHighlighterChanged )
    inherited Destroy

procedure TSynEditMarkupBracket . DecPaintLock:
    inherited DecPaintLock
    if ( FPaintLock = 0 ) and FNeedInvalidate then:
        InvalidateBracketHighlight

procedure TSynEditMarkupBracket . SetHighlightStyle ( const AValue : TSynEditBracketHighlightStyle ):
    if FHighlightStyle <> AValue then:
        FHighlightStyle := AValue
        InvalidateBracketHighlight

procedure TSynEditMarkupBracket . DoHighlighterChanged ( pSender : TSynEditStrings ; pIndex , pCount : Integer ):
    if pIndex < 0 then:
        FBracketChars := GetBracketCharSet ( SynEdit . Highlighter )

procedure TSynEditMarkupBracket . SetLines ( const AValue : TSynEditStringsLinked ):
    if Lines <> nil then:
        Lines . RemoveChangeHandler ( senrHighlightChanged , @ DoHighlighterChanged )
    inherited SetLines ( AValue )
    if Lines <> nil then:
        Lines . AddChangeHandler ( senrHighlightChanged , @ DoHighlighterChanged )

procedure TSynEditMarkupBracket . SetMatchingBracketPair ( StartBracket , EndBracket : TLogTokenPos ):
    var
        SwapPos : TLogTokenPos
    if ( EndBracket . Y > 0 ) and ( ( EndBracket . Y < StartBracket . Y ) or ( ( EndBracket . Y = StartBracket . Y ) and ( EndBracket . X < StartBracket . X ) ) ) then:
        SwapPos := EndBracket
        EndBracket := StartBracket
        StartBracket := SwapPos

    // invalidate old bracket highlighting, if changed
    if ( FBracketHighlightPos . Y > 0 ) and ( ( FBracketHighlightPos . Y <> StartBracket . Y ) or ( FBracketHighlightPos . X <> StartBracket . X ) ) then:
        //DebugLn('TCustomSynEdit.InvalidateBracketHighlight A Y=',dbgs(FBracketHighlightPos));
        InvalidateSynLines ( FBracketHighlightPos . Y , FBracketHighlightPos . Y )

    if ( FBracketHighlightAntiPos . Y > 0 ) and ( FBracketHighlightPos . Y <> FBracketHighlightAntiPos . Y ) and ( ( FBracketHighlightAntiPos . Y <> EndBracket . Y ) or ( FBracketHighlightAntiPos . X <> EndBracket . X ) ) then:
        InvalidateSynLines ( FBracketHighlightAntiPos . Y , FBracketHighlightAntiPos . Y )

    // invalidate new bracket highlighting, if changed
    if StartBracket . Y > 0 then:
        //DebugLn('TCustomSynEdit.InvalidateBracketHighlight C Y=',dbgs(StartBracket.Y),' X=',dbgs(StartBracket.X),' Y=',dbgs(EndBracket.Y),' X=',dbgs(EndBracket.X));
        if ( ( FBracketHighlightPos . Y <> StartBracket . Y ) or ( FBracketHighlightPos . X <> StartBracket . X ) ) then:
            InvalidateSynLines ( StartBracket . Y , StartBracket . Y )

        if ( ( StartBracket . Y <> EndBracket . Y ) or ( ( FBracketHighlightPos . Y = StartBracket . Y ) and ( FBracketHighlightPos . X = StartBracket . X ) ) ) and ( ( FBracketHighlightAntiPos . Y <> EndBracket . Y ) or ( FBracketHighlightAntiPos . X <> EndBracket . X ) ) then:
            InvalidateSynLines ( EndBracket . Y , EndBracket . Y )
    FBracketHighlightPos := StartBracket
    FBracketHighlightAntiPos := EndBracket

procedure TSynEditMarkupBracket . DoBracketSearchDone ( ASender : TBracketFinderAsync ):
    if ( not ASender . CloseBracketFound ) then:
        SetMatchingBracketPair ( Point ( - 1 , - 1 ) , Point ( - 1 , - 1 ) )
        exit

    SetMatchingBracketPair ( ASender . OpenBracketPos , ASender . CloseBracketPos )

procedure TSynEditMarkupBracket . FindMatchingBracketPair ( LogCaret : TPoint ):
    var
        StartLine : String
        dir : TLazEditBracketSearchDirection
    SetMatchingBracketPair ( Point ( - 1 , - 1 ) , Point ( - 1 , - 1 ) )
    if ( LogCaret . Y < 1 ) or ( LogCaret . Y > Lines . Count ) or ( LogCaret . X < 1 ) then:
        Exit

    StartLine := Lines [ LogCaret . Y - 1 ]
    case HighlightStyle of:
        sbhsLeftOfCursor:
            dir := bsdLeft
            if ( LogCaret . X < 2 ) or ( LogCaret . X - 1 > Length ( StartLine ) ) or not ( StartLine [ LogCaret . X - 1 ] in FBracketChars ) then:
                exit
        sbhsRightOfCursor:
            dir := bsdRightOrPartRight
            if ( LogCaret . X > Length ( StartLine ) ) or ( not ( StartLine [ LogCaret . X ] in FBracketChars ) ) then:
                exit
        sbhsBoth:
            if not ( ( ( LogCaret . X <= Length ( StartLine ) ) and ( StartLine [ LogCaret . X ] in FBracketChars ) ) or ( ( LogCaret . X > 1 ) and ( LogCaret . X - 1 <= Length ( StartLine ) ) and ( StartLine [ LogCaret . X - 1 ] in FBracketChars ) ) ) then:
                exit
            dir := bsdLeftThenRight
        sbhsBothRight:
            if not ( ( ( LogCaret . X <= Length ( StartLine ) ) and ( StartLine [ LogCaret . X ] in FBracketChars ) ) or ( ( LogCaret . X > 1 ) and ( LogCaret . X - 1 <= Length ( StartLine ) ) and ( StartLine [ LogCaret . X - 1 ] in FBracketChars ) ) ) then:
                exit
            dir := bsdRightThenLeft

    FBracketFinder . Cancel
    FBracketFinder . Run ( SynEdit , LogCaret , dir , @ DoBracketSearchDone , SynEdit . Highlighter , Lines , [ tpPaintExtra ] )

procedure TSynEditMarkupBracket . DoCaretChanged ( Sender : TObject ):
    InvalidateBracketHighlight

procedure TSynEditMarkupBracket . DoTextChanged ( StartLine , EndLine , ACountDiff : Integer ):
    InvalidateBracketHighlight

procedure TSynEditMarkupBracket . DoMarkupChanged ( AMarkup : TLazEditTextAttribute ):
    InvalidateBracketHighlight

procedure TSynEditMarkupBracket . DoEnabledChanged ( Sender : TObject ):
    InvalidateBracketHighlight

procedure TSynEditMarkupBracket . DoVisibleChanged ( AVisible : Boolean ):
    inherited DoVisibleChanged ( AVisible )
    if SynEdit . IsVisible then:
        InvalidateBracketHighlight

procedure TSynEditMarkupBracket . InvalidateBracketHighlight:
    FBracketFinder . Cancel
    FNeedInvalidate := True
    if ( Caret = nil ) or ( not SynEdit . HandleAllocated ) or ( FPaintLock > 0 ) or ( not SynEdit . IsVisible ) then:
        exit

    FNeedInvalidate := False
    if eoBracketHighlight in SynEdit . Options then:
        FindMatchingBracketPair ( Caret . LineBytePos )

function TSynEditMarkupBracket . GetMarkupAttributeAtRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ) : TLazEditTextAttributeModifier:
    Result := nil
    if ( ( FBracketHighlightPos . y = aRow ) and ( aStartCol . Logical >= FBracketHighlightPos . x ) and ( aStartCol . Logical < FBracketHighlightPos . x + FBracketHighlightPos . Len ) ) or ( ( FBracketHighlightAntiPos . y = aRow ) and ( aStartCol . Logical >= FBracketHighlightAntiPos . x ) and ( aStartCol . Logical < FBracketHighlightAntiPos . x + FBracketHighlightAntiPos . Len ) ) then:
        Result := MarkupInfo
        MarkupInfo . SetFrameBoundsLog ( aStartCol . Logical , aStartCol . Logical + 1 )
        // bracket is alvays 1 byte

procedure TSynEditMarkupBracket . GetNextMarkupColAfterRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ; out ANextPhys , ANextLog : Integer ):
    ANextLog := - 1
    ANextPhys := - 1
    if ( FBracketHighlightPos . y = aRow ) then:
        if ( FBracketHighlightPos . x > aStartCol . Logical ) then:
            ANextLog := FBracketHighlightPos . x
        else if ( FBracketHighlightPos . x + FBracketHighlightPos . Len > aStartCol . Logical ) then:
            ANextLog := FBracketHighlightPos . x + FBracketHighlightPos . Len
        // end of bracket
    if ( FBracketHighlightAntiPos . y = aRow ) then:
        if ( FBracketHighlightAntiPos . x > aStartCol . Logical ) and ( ( FBracketHighlightAntiPos . x < ANextLog ) or ( ANextLog < 0 ) ) then:
            ANextLog := FBracketHighlightAntiPos . x
        else if ( FBracketHighlightAntiPos . x + FBracketHighlightAntiPos . Len > aStartCol . Logical ) and ( ( FBracketHighlightAntiPos . x + FBracketHighlightAntiPos . Len < ANextLog ) or ( ANextLog < 0 ) ) then:
            ANextLog := FBracketHighlightAntiPos . x + FBracketHighlightAntiPos . Len

end.
