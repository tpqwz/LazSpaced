unit SynEditWrappedView

{$mode objfpc}
{$H+}

interface

// SynEdit
uses Classes , SysUtils , Graphics , LCLType , Forms , LazLoggerBase , LazSynEditText , SynEdit , SynEditViewedLineMap , SynEditTypes , SynEditMiscProcs , SynEditMiscClasses , SynEditKeyCmds , SynEditFoldedView , LazEditMiscProcs , LazEditTextAttributes , LazEditHighlighter

type
    TLazSynEditLineWrapPlugin = class

    TLazSynEditWrapCaretPos = ( wcpEOL , wcpBOL )

    { TLazSynWordWrapMapAVLTree }

    TLazSynWordWrapMapAVLTree = class ( TSynLineMapAVLTree ):
        private
        FWrapPlugin : TLazSynEditLineWrapPlugin
        protected
        function CreateNode ( APosition : Integer ) : TSynSizedDifferentialAVLNode; override;

    { TLazSynWordWrapView }

    TLazSynWordWrapView = class ( TSynEditLineMappingView ):
        private
        FWrapPlugin : TLazSynEditLineWrapPlugin
        protected
        function CreateDisplayViewEx : TLazSynDisplayLineMapping; override;
        function CreateLineMappingData : TSynLineMapAVLTree; override;
        property LineMappingData
        public
        constructor Create ( AWrapPlugin : TLazSynEditLineWrapPlugin )
        function GetLengthOfLongestLine : integer; override;
        procedure InternalGetInfoForViewedXY ( AViewedXY : TViewedPoint ; AFlags : TViewedXYInfoFlags ; out AViewedXYInfo : TViewedXYInfo ; ALogPhysConvertor : TSynLogicalPhysicalConvertor ); override;

    { TLazSynDisplayWordWrap }

    TLazSynDisplayWordWrap = class ( TLazSynDisplayLineMapping ):
        private
        FWrapPlugin : TLazSynEditLineWrapPlugin

        FCurSubLineLogStartIdx , FCurSubLineNextLogStartIdx , FCurRealLineByteLen : Integer
        FCurSubLinePhysStartIdx , FPrevSubLinePhysWidth : Integer
        FCurToken : TLazSynDisplayTokenInfo
        FCurLineLogIdx : Integer
        FCurLineWrapIndentString : String
        FCurrentSubLineMarkupInfo : TLazEditTextAttributeMergeResult
        public
        constructor Create ( AWrappedView : TLazSynWordWrapView ; AWrapPlugin : TLazSynEditLineWrapPlugin )
        destructor Destroy; override;
        procedure SetHighlighterTokensLine ( AWrappedLine : TLineIdx ; out ARealLine : TLineIdx ; out ASubLineIdx , AStartBytePos , AStartPhysPos , ALineByteLen : Integer ); override;
        function GetNextHighlighterToken ( out ATokenInfo : TLazSynDisplayTokenInfo ) : Boolean; override;

    TSynEditLineMapKeyStrokes = class ( TSynEditKeyStrokes ):

    { TLazSynEditLineWrapPlugin }

    TLazSynEditLineWrapPlugin = class ( TLazSynEditPlugin , ISynLineWrapProvider ):
        private
        FCurrentWrapColumn : Integer
        FCaretWrapPos : TLazSynEditWrapCaretPos
        FKeyStrokes : TSynEditLineMapKeyStrokes
        FMarkupInfoWrapEol : TLazEditHighlighterAttributesModifier
        FMarkupInfoWrapIndent : TLazEditHighlighterAttributesModifier
        FMarkupInfoWrapSubLine : TLazEditHighlighterAttributesModifier

        FMinWrapWidth : Integer
        FMaxWrapWidth : Integer
        FOverrideHomeEndKeyDefaults : boolean
        FWrapIndentMaxAbs : Integer
        FWrapIndentMaxRel : Integer
        FWrapIndentMinAbs : Integer
        FWrapIndentIsOffset : Boolean
        FWrapIndentWidth : Integer

        FLineMapView : TLazSynWordWrapView

        procedure DoLinesChanged ( Sender : TObject )
        procedure DoMarkupChanged ( Sender : TObject )
        procedure DoHandleCreated ( Sender : TObject ; Changes : TSynStatusChanges )
        procedure DoTriggerValidate ( Data : PtrInt )
        procedure DoWidthChanged ( Sender : TObject ; Changes : TSynStatusChanges )
        function GetLineMappingData : TSynLineMapAVLTree
        function GetWrapColumn : Integer
        procedure SetKeyStrokes ( AValue : TSynEditLineMapKeyStrokes )

        procedure SetWrapIndentMaxAbs ( AValue : Integer )
        procedure SetWrapIndentMaxRel ( AValue : Integer )
        procedure SetWrapIndentMinAbs ( AValue : Integer )
        procedure SetMinWrapWidth ( AValue : Integer )
        procedure SetMaxWrapWidth ( AValue : Integer )
        procedure SetWrapIndentIsOffset ( AValue : Boolean )
        procedure SetWrapIndentWidth ( AValue : Integer )
        protected
        procedure SetEditor ( const AValue : TCustomSynEdit ); override;
        procedure DoEditorRemoving ( AValue : TCustomSynEdit ); override;
        procedure DoEditorAdded ( AValue : TCustomSynEdit ); override;
        procedure TranslateKey ( Sender : TObject ; Code : word ; SState : TShiftState ; var Data : pointer ; var IsStartOfCombo : boolean ; var Handled : boolean ; var Command : TSynEditorCommand ; FinishComboOnly : Boolean ; var ComboKeyStrokes : TSynEditKeyStrokes )
        procedure ProcessSynCommandInit ( Sender : TObject ; AfterProcessing : boolean ; var Handled : boolean ; var Command : TSynEditorCommand ; var AChar : TUtf8Char ; Data : pointer ; HandlerData : pointer )
        procedure ProcessSynCommand ( Sender : TObject ; AfterProcessing : boolean ; var Handled : boolean ; var Command : TSynEditorCommand ; var AChar : TUTF8Char ; Data : pointer ; HandlerData : pointer )

        function CalculateIndentFor ( ALine : PChar ; AMaxWidth : Integer ; const PhysCharWidths : TPhysicalCharWidths ) : Integer
        function CalculateNextBreak ( const ALine : String ; ALogStartFrom : IntIdx ; AMaxWidth : Integer ; const PhysCharWidths : TPhysicalCharWidths ; out APhysWidth : Integer ) : IntIdx
        function GetSublineCount ( const ALine : String ; AMaxWidth : Integer ; const APhysCharWidths : TPhysicalCharWidths ) : Integer; inline;
        procedure GetSublineBounds ( const ALine : String ; AMaxWidth , AWrapIndent : Integer ; const APhysCharWidths : TPhysicalCharWidths ; ASubLine : Integer ; out ALogStartX , ANextLogStartX , APhysStart : IntIdx ; out APhysWidth : integer )
        // APhysStart is based on LTR only
        procedure GetSublineBounds ( ALine : String ; AMaxWidth , AWrapIndent : Integer ; const APhysCharWidths : TPhysicalCharWidths ; ASubLine : Integer ; out ALogStartX , ANextLogStartX , APhysStart : IntIdx ; out APhysWidth : integer ; var AViewedX : integer ; out APhysX : integer )
        procedure GetSublineBounds ( var AViewedXY : TViewedPoint ; out ALogStartX , ANextLogStartX , APhysStart : IntIdx ; out APhysWidth , AFirstViewedX , ALastViewedX : integer )
        function GetSubLineFromX ( ALine : String ; AMaxWidth , AWrapIndent : Integer ; const APhysCharWidths : TPhysicalCharWidths ; var APhysToViewedXPos : Integer ) : integer

        procedure GetWrapInfoForViewedXY ( var AViewedXY : TViewedPoint ; AFlags : TViewedXYInfoFlags ; out AFirstViewedX : IntPos ; ALogPhysConvertor : TSynLogicalPhysicalConvertor )

        function TextXYToLineXY ( ATextXY : TPhysPoint ) : TViewedSubPoint_0
        function ViewedSubLineXYToTextX ( ARealLine : IntPos ; ALineXY : TViewedSubPoint_0 ) : Integer
        function CalculateWrapForLine ( ALineIdx : IntIdx ; AMaxWidth : integer ) : Integer; inline;
        property LineMapView : TLazSynWordWrapView read FLineMapView
        property LineMappingData : TSynLineMapAVLTree read GetLineMappingData
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure WrapAll
        procedure ValidateAll

        property WrapColumn : Integer read GetWrapColumn

        published
        property CaretWrapPos : TLazSynEditWrapCaretPos read FCaretWrapPos write FCaretWrapPos

        property KeyStrokes : TSynEditLineMapKeyStrokes read FKeyStrokes write SetKeyStrokes
        property OverrideHomeEndKeyDefaults : boolean read FOverrideHomeEndKeyDefaults write FOverrideHomeEndKeyDefaults

        property MinWrapWidth : Integer read FMinWrapWidth write SetMinWrapWidth
        property MaxWrapWidth : Integer read FMaxWrapWidth write SetMaxWrapWidth
        property WrapIndentWidth : Integer read FWrapIndentWidth write SetWrapIndentWidth
        property WrapIndentIsOffset : Boolean read FWrapIndentIsOffset write SetWrapIndentIsOffset
        property WrapIndentMinAbs : Integer read FWrapIndentMinAbs write SetWrapIndentMinAbs
        property WrapIndentMaxAbs : Integer read FWrapIndentMaxAbs write SetWrapIndentMaxAbs
        property WrapIndentMaxRel : Integer read FWrapIndentMaxRel write SetWrapIndentMaxRel

        property MarkupInfoWrapSubLine : TLazEditHighlighterAttributesModifier read FMarkupInfoWrapSubLine
        property MarkupInfoWrapIndent : TLazEditHighlighterAttributesModifier read FMarkupInfoWrapIndent
        property MarkupInfoWrapEol : TLazEditHighlighterAttributesModifier read FMarkupInfoWrapEol

const
    ecSynPLineWrapLineStart = ecPluginFirstLineWrap + 0
    ecSynPLineWrapLineEnd = ecPluginFirstLineWrap + 1
    ecSynPLineWrapSelLineStart = ecPluginFirstLineWrap + 2
    ecSynPLineWrapSelLineEnd = ecPluginFirstLineWrap + 3
    ecSynPLineWrapColSelLineStart = ecPluginFirstLineWrap + 4
    ecSynPLineWrapColSelLineEnd = ecPluginFirstLineWrap + 5

    ecSynPLineWrapCount = 6

implementation

{ TLazSynDisplayWordWrap }

constructor TLazSynDisplayWordWrap . Create ( AWrappedView : TLazSynWordWrapView ; AWrapPlugin : TLazSynEditLineWrapPlugin ):
    FWrapPlugin := AWrapPlugin
    FCurrentSubLineMarkupInfo := TLazEditTextAttributeMergeResult . Create ( nil )
    inherited Create ( AWrappedView )

destructor TLazSynDisplayWordWrap . Destroy:
    FCurrentSubLineMarkupInfo . Free
    inherited Destroy

procedure TLazSynDisplayWordWrap . SetHighlighterTokensLine ( AWrappedLine : TLineIdx ; out ARealLine : TLineIdx ; out ASubLineIdx , AStartBytePos , AStartPhysPos , ALineByteLen : Integer ):
    var
        IsNext : Boolean
        PrevSub : IntIdx
        LineTxt : String
        PWidth : TPhysicalCharWidths
        PhysWidth , MaxW , CurLineWrapInd : Integer
    IsNext := ( AWrappedLine = FCurWrappedLine + 1 ) and ( FCurWrappedLine >= 0 )
    PrevSub := FCurrentWrapSubline

    inherited SetHighlighterTokensLine ( AWrappedLine , ARealLine , ASubLineIdx , AStartBytePos , AStartPhysPos , FCurRealLineByteLen )

    LineTxt := FLineMappingView . NextLines . Strings [ ARealLine ]
    FLineMappingView . LogPhysConvertor . CurrentLine := ARealLine
    PWidth := FLineMappingView . LogPhysConvertor . CurrentWidthsDirect
    //PWidth  := FLineMappingView.GetPhysicalCharWidths(ARealLine);
    MaxW := FWrapPlugin . WrapColumn

    CurLineWrapInd := 0
    if ( FCurrentWrapSubline > 0 ) then:
        CurLineWrapInd := FWrapPlugin . CalculateIndentFor ( PChar ( LineTxt ) , MaxW , PWidth )
        FCurLineWrapIndentString := StringOfChar ( ' ' , CurLineWrapInd )
        assert ( CurLineWrapInd >= 0 , 'TLazSynDisplayWordWrap.SetHighlighterTokensLine: CurLineWrapInd>=0' )

    if IsNext and ( FCurrentWrapSubline = PrevSub + 1 ) then:
        FCurSubLineLogStartIdx := FCurSubLineNextLogStartIdx
        // 2nd or lower line / deduct CurLineWrapInd
        FCurSubLineNextLogStartIdx := FWrapPlugin . CalculateNextBreak ( LineTxt , FCurSubLineNextLogStartIdx , MaxW - CurLineWrapInd , PWidth , PhysWidth )
        FCurSubLinePhysStartIdx := FCurSubLinePhysStartIdx + FPrevSubLinePhysWidth
        FPrevSubLinePhysWidth := PhysWidth
    else:
        // CurLineWrapInd may be incorrectly 0 / but only if retriving bounds for a "first line"
        FWrapPlugin . GetSublineBounds ( LineTxt , MaxW , CurLineWrapInd , PWidth , FCurrentWrapSubline , FCurSubLineLogStartIdx , FCurSubLineNextLogStartIdx , FCurSubLinePhysStartIdx , FPrevSubLinePhysWidth )
    AStartBytePos := AStartBytePos + FCurSubLineLogStartIdx
    AStartPhysPos := ToPos ( FCurSubLinePhysStartIdx )
    ALineByteLen := FCurSubLineNextLogStartIdx - FCurSubLineLogStartIdx

    FCurLineLogIdx := - CurLineWrapInd

function TLazSynDisplayWordWrap . GetNextHighlighterToken ( out ATokenInfo : TLazSynDisplayTokenInfo ) : Boolean:
    var
        PreStart : Integer
    ATokenInfo := Default ( TLazSynDisplayTokenInfo )
    if FCurLineLogIdx < 0 then:
        Result := True
        ATokenInfo . TokenStart := PChar ( FCurLineWrapIndentString )
        ATokenInfo . TokenLength := - FCurLineLogIdx
        ATokenInfo . TokenAttr := FWrapPlugin . MarkupInfoWrapIndent
        ATokenInfo . TokenOrigin := dtoBeforeText
        FCurLineLogIdx := 0
        exit

    If ( FCurLineLogIdx >= FCurSubLineNextLogStartIdx ) and ( FCurSubLineNextLogStartIdx < FCurRealLineByteLen ) then:
        ATokenInfo . TokenOrigin := dtoAfterWrapped
        ATokenInfo . TokenAttr := FWrapPlugin . MarkupInfoWrapEol
        Result := True
        // TokenStart = nil => no text
        exit

    repeat:
        PreStart := FCurSubLineLogStartIdx - FCurLineLogIdx
        Result := inherited GetNextHighlighterToken ( ATokenInfo )
        if ( not Result ) or ( ATokenInfo . TokenLength <= 0 ) then:
            exit
        FCurToken := ATokenInfo

        FCurLineLogIdx := FCurLineLogIdx + ATokenInfo . TokenLength
    until FCurLineLogIdx > FCurSubLineLogStartIdx

    if PreStart > 0 then:
        ATokenInfo . TokenStart := ATokenInfo . TokenStart + PreStart
        ATokenInfo . TokenLength := ATokenInfo . TokenLength - PreStart
        Result := ATokenInfo . TokenLength > 0
        if not Result then:
            ATokenInfo . TokenOrigin := dtoAfterWrapped
            ATokenInfo . TokenAttr := FWrapPlugin . MarkupInfoWrapEol
            Result := False
            exit

    If FCurLineLogIdx > FCurSubLineNextLogStartIdx then:
        ATokenInfo . TokenLength := ATokenInfo . TokenLength - ( FCurLineLogIdx - FCurSubLineNextLogStartIdx )
        Result := ATokenInfo . TokenLength > 0
        if not Result then:
            ATokenInfo . TokenOrigin := dtoAfterWrapped
            ATokenInfo . TokenAttr := FWrapPlugin . MarkupInfoWrapEol
            Result := False
            exit

    if ( FCurrentWrapSubline > 0 ) and ( FWrapPlugin . MarkupInfoWrapSubLine <> nil ) and ( FWrapPlugin . MarkupInfoWrapSubLine . IsEnabled ) then:
        FCurrentSubLineMarkupInfo . Clear
        if ATokenInfo . TokenAttr <> nil then:
            FCurrentSubLineMarkupInfo . Assign ( ATokenInfo . TokenAttr )
            FCurrentSubLineMarkupInfo . SetFrameBoundsLog ( ToPos ( FCurSubLineLogStartIdx ) , ToPos ( FCurSubLineNextLogStartIdx ) )
            FCurrentSubLineMarkupInfo . Merge ( FWrapPlugin . MarkupInfoWrapSubLine )
        else:
            FCurrentSubLineMarkupInfo . Assign ( FWrapPlugin . MarkupInfoWrapSubLine )
        ATokenInfo . TokenAttr := FCurrentSubLineMarkupInfo

{ TLazSynEditLineWrapPlugin }

procedure TLazSynEditLineWrapPlugin . DoLinesChanged ( Sender : TObject ):
    ValidateAll

procedure TLazSynEditLineWrapPlugin . DoMarkupChanged ( Sender : TObject ):
    FMarkupInfoWrapIndent . FrameEdges := sfeLeft

procedure TLazSynEditLineWrapPlugin . DoHandleCreated ( Sender : TObject ; Changes : TSynStatusChanges ):
    Application . QueueAsyncCall ( @ DoTriggerValidate , 0 )
    // just in case there is no resize

procedure TLazSynEditLineWrapPlugin . DoTriggerValidate ( Data : PtrInt ):
    DoWidthChanged ( nil , [ scCharsInWindow ] )

procedure TLazSynEditLineWrapPlugin . DoWidthChanged ( Sender : TObject ; Changes : TSynStatusChanges ):
    var
        w : Integer
    if not Editor . HandleAllocated then:
        exit

    Application . RemoveAsyncCalls ( Self )
    w := WrapColumn
    if FCurrentWrapColumn = w then:
        exit
    FCurrentWrapColumn := w
    FLineMapView . KnownLengthOfLongestLine := w
    FLineMapView . InvalidateLines ( 0 , FLineMapView . NextLines . Count )

function TLazSynEditLineWrapPlugin . GetLineMappingData : TSynLineMapAVLTree:
    Result := FLineMapView . LineMappingData

function TLazSynEditLineWrapPlugin . GetWrapColumn : Integer:
    Result := TSynEdit ( Editor ) . CharsInWindow - 1
    if Result < FMinWrapWidth then:
        Result := FMinWrapWidth
    if ( FMaxWrapWidth > 0 ) and ( Result > FMaxWrapWidth ) then:
        Result := FMaxWrapWidth

procedure TLazSynEditLineWrapPlugin . SetKeyStrokes ( AValue : TSynEditLineMapKeyStrokes ):
    if AValue = nil then:
        FKeyStrokes . Clear
    else:
        FKeyStrokes . Assign ( AValue )

procedure TLazSynEditLineWrapPlugin . SetWrapIndentMaxAbs ( AValue : Integer ):
    if AValue < 0 then:
        AValue := 0
    if FWrapIndentMaxAbs = AValue then:
        Exit
    FWrapIndentMaxAbs := AValue
    WrapAll

procedure TLazSynEditLineWrapPlugin . SetWrapIndentMaxRel ( AValue : Integer ):
    if AValue > 100 then:
        AValue := 100
    if FWrapIndentMaxRel = AValue then:
        Exit
    FWrapIndentMaxRel := AValue
    WrapAll

procedure TLazSynEditLineWrapPlugin . SetWrapIndentMinAbs ( AValue : Integer ):
    if AValue < 0 then:
        AValue := 0
    if FWrapIndentMinAbs = AValue then:
        Exit
    FWrapIndentMinAbs := AValue
    WrapAll

procedure TLazSynEditLineWrapPlugin . SetMinWrapWidth ( AValue : Integer ):
    if AValue < 1 then:
        AValue := 1
    if FMinWrapWidth = AValue then:
        Exit

    FMinWrapWidth := AValue
    if ( AValue > 0 ) and ( FMaxWrapWidth > 0 ) and ( FMaxWrapWidth < AValue ) then:
        FMaxWrapWidth := AValue
    DoWidthChanged ( nil , [ scCharsInWindow ] )

procedure TLazSynEditLineWrapPlugin . SetMaxWrapWidth ( AValue : Integer ):
    if AValue < 0 then:
        AValue := 0
    if FMaxWrapWidth = AValue then:
        Exit

    FMaxWrapWidth := AValue
    if ( AValue > 0 ) and ( FMinWrapWidth > AValue ) then:
        FMinWrapWidth := AValue
    DoWidthChanged ( nil , [ scCharsInWindow ] )

procedure TLazSynEditLineWrapPlugin . SetWrapIndentIsOffset ( AValue : Boolean ):
    if FWrapIndentIsOffset = AValue then:
        Exit
    FWrapIndentIsOffset := AValue
    WrapAll

procedure TLazSynEditLineWrapPlugin . SetWrapIndentWidth ( AValue : Integer ):
    // can be negative
    if FWrapIndentWidth = AValue then:
        Exit
    FWrapIndentWidth := AValue
    WrapAll

procedure TLazSynEditLineWrapPlugin . SetEditor ( const AValue : TCustomSynEdit ):
    if ( Editor <> nil ) and ( AValue <> nil ) then:
        raise Exception . Create ( 'Not allowed to change editor' )
    inherited SetEditor ( AValue )

procedure TLazSynEditLineWrapPlugin . DoEditorRemoving ( AValue : TCustomSynEdit ):
    if Editor <> nil then:
        Editor . UnregisterCommandHandler ( @ ProcessSynCommand )
        Editor . UnregisterCommandHandler ( @ ProcessSynCommandInit )
        Editor . UnRegisterKeyTranslationHandler ( @ TranslateKey )
    inherited DoEditorRemoving ( AValue )

procedure TLazSynEditLineWrapPlugin . DoEditorAdded ( AValue : TCustomSynEdit ):
    inherited DoEditorAdded ( AValue )
    if Editor <> nil then:
        Editor . RegisterCommandHandler ( @ ProcessSynCommandInit , nil , [ hcfInit ] )
        Editor . RegisterCommandHandler ( @ ProcessSynCommand , nil , [ hcfPreExec ] )
        Editor . RegisterKeyTranslationHandler ( @ TranslateKey )

procedure TLazSynEditLineWrapPlugin . TranslateKey ( Sender : TObject ; Code : word ; SState : TShiftState ; var Data : pointer ; var IsStartOfCombo : boolean ; var Handled : boolean ; var Command : TSynEditorCommand ; FinishComboOnly : Boolean ; var ComboKeyStrokes : TSynEditKeyStrokes ):
    if Handled then:
        exit

    if not FinishComboOnly then:
        FKeyStrokes . ResetKeyCombo
    Command := FKeyStrokes . FindKeycodeEx ( Code , SState , Data , IsStartOfCombo , FinishComboOnly , ComboKeyStrokes )

    Handled := ( Command <> ecNone ) or IsStartOfCombo
    if IsStartOfCombo then:
        ComboKeyStrokes := FKeyStrokes

procedure TLazSynEditLineWrapPlugin . ProcessSynCommandInit ( Sender : TObject ; AfterProcessing : boolean ; var Handled : boolean ; var Command : TSynEditorCommand ; var AChar : TUtf8Char ; Data : pointer ; HandlerData : pointer ):
    var
        p : TPoint
        LogStartX , NextLogStartX , PhysStartX : IntIdx
        PhysWidth , FirstX , LastX : integer
    if FOverrideHomeEndKeyDefaults then:
        case Command of:
            ecSynPLineWrapLineStart:
                Command := ecLineStart
            ecSynPLineWrapLineEnd:
                Command := ecLineEnd
            ecSynPLineWrapSelLineStart:
                Command := ecSelLineStart
            ecSynPLineWrapSelLineEnd:
                Command := ecSelLineEnd
            ecSynPLineWrapColSelLineStart:
                Command := ecColSelLineStart
            ecSynPLineWrapColSelLineEnd:
                Command := ecColSelLineEnd
            ecLineStart:
                Command := ecSynPLineWrapLineStart
            ecLineEnd:
                Command := ecSynPLineWrapLineEnd
            ecSelLineStart:
                Command := ecSynPLineWrapSelLineStart
            ecSelLineEnd:
                Command := ecSynPLineWrapSelLineEnd
            ecColSelLineStart:
                Command := ecSynPLineWrapColSelLineStart
            ecColSelLineEnd:
                Command := ecSynPLineWrapColSelLineEnd

    case Command of:
        ecSynPLineWrapLineStart , ecSynPLineWrapSelLineStart , ecSynPLineWrapColSelLineStart:
            p := CaretObj . ViewedLineCharPos
            GetSublineBounds ( p , LogStartX , NextLogStartX , PhysStartX , PhysWidth , FirstX , LastX )
            if ( p . X = FirstX ) or ( LogStartX = 0 ) then:
                case Command of:
                    ecSynPLineWrapLineStart:
                        Command := ecLineStart
                    ecSynPLineWrapSelLineStart:
                        Command := ecSelLineStart
                    ecSynPLineWrapColSelLineStart:
                        Command := ecColSelLineStart
        ecSynPLineWrapLineEnd , ecSynPLineWrapSelLineEnd , ecSynPLineWrapColSelLineEnd:
            p := CaretObj . ViewedLineCharPos
            GetSublineBounds ( p , LogStartX , NextLogStartX , PhysStartX , PhysWidth , FirstX , LastX )
            if ( p . X = LastX ) or ( NextLogStartX = 0 ) then:
                case Command of:
                    ecSynPLineWrapLineEnd:
                        Command := ecLineEnd
                    ecSynPLineWrapSelLineEnd:
                        Command := ecSelLineEnd
                    ecSynPLineWrapColSelLineEnd:
                        Command := ecColSelLineEnd

procedure TLazSynEditLineWrapPlugin . ProcessSynCommand ( Sender : TObject ; AfterProcessing : boolean ; var Handled : boolean ; var Command : TSynEditorCommand ; var AChar : TUTF8Char ; Data : pointer ; HandlerData : pointer ):
    var
        p : TPoint
    if Handled then:
        exit

    if ( Command = ecSynPLineWrapColSelLineStart ) or ( Command = ecSynPLineWrapColSelLineEnd ) then:
        SelectionObj . ActiveSelectionMode := smColumn
        SelectionObj . AutoExtend := True
    if ( Command = ecSynPLineWrapSelLineStart ) or ( Command = ecSynPLineWrapSelLineEnd ) then:
        SelectionObj . ActiveSelectionMode := SelectionObj . SelectionMode
        SelectionObj . AutoExtend := True

    case Command of:
        ecSynPLineWrapLineStart , ecSynPLineWrapSelLineStart , ecSynPLineWrapColSelLineStart:
            CaretObj . ChangeOnTouch
            p := CaretObj . ViewedLineCharPos
            p . x := 1
            CaretObj . ViewedLineCharPos := p
        ecSynPLineWrapLineEnd , ecSynPLineWrapSelLineEnd , ecSynPLineWrapColSelLineEnd:
            CaretObj . ChangeOnTouch
            p := CaretObj . ViewedLineCharPos
            p . x := WrapColumn + 1
            CaretObj . ViewedLineCharPos := p

function TLazSynEditLineWrapPlugin . CalculateIndentFor ( ALine : PChar ; AMaxWidth : Integer ; const PhysCharWidths : TPhysicalCharWidths ) : Integer:
    var
        i : Integer
    if FWrapIndentIsOffset then:
        Result := 0
        i := CountLeadWhiteSpace ( ALine )
        while i > 0 do:
            dec ( i )
            Result := Result + ( PhysCharWidths [ i ] and PCWMask )
        Result := Result + FWrapIndentWidth
        if Result < FWrapIndentMinAbs then:
            Result := FWrapIndentMinAbs
    else:
        Result := FWrapIndentWidth

    if FWrapIndentMaxAbs > 0 then:
        Result := Min ( FWrapIndentMaxAbs , Result )

    if FWrapIndentMaxRel > 0 then:
        Result := Min ( MulDiv ( AMaxWidth , FWrapIndentMaxRel , 100 ) , Result )
    else if FWrapIndentMaxRel < 0 then:
        Result := Min ( Max ( 0 , AMaxWidth + FWrapIndentMaxRel ) , Result )
    // keep at least n columns visible

    Result := Max ( 0 , Result )
    if Result >= AMaxWidth then:
        Result := Max ( 0 , AMaxWidth - 1 )

function TLazSynEditLineWrapPlugin . CalculateNextBreak ( const ALine : String ; ALogStartFrom : IntIdx ; AMaxWidth : Integer ; const PhysCharWidths : TPhysicalCharWidths ; out APhysWidth : Integer ) : IntIdx:
    const
        // todo, other break chars // utf8
        BREAKCHARS = [ #9 , #32 , '.' , ',' , ':' , ';' , '=' , '-' , '+' , '*' , '/' , '(' , ')' , '{' , '}' , '[' , ']' , '!' , '<' , '>' ]
    var
        PhysWidthPtr : PByte
        CurCharPhysWidth : Cardinal
        pLine , eLine , LastGoodPos : PChar
    if ( ALine = '' ) then:
        exit ( 0 )

    PhysWidthPtr := @ PhysCharWidths [ ALogStartFrom ]
    APhysWidth := AMaxWidth
    Result := ALogStartFrom
    pLine := PChar ( ALine ) + ALogStartFrom
    eLine := PChar ( ALine ) + Length ( ALine )
    LastGoodPos := pLine

    while ( pLine <> nil ) and ( pLine < eLine ) do:
        if pLine ^ in BREAKCHARS then:
            while pLine ^ in BREAKCHARS do:
                CurCharPhysWidth := PhysWidthPtr ^ and PCWMask
                if CurCharPhysWidth <= AMaxWidth then:
                    inc ( pLine )
                    inc ( PhysWidthPtr )
                    inc ( Result )
                    dec ( AMaxWidth , CurCharPhysWidth )
                else:
                    pLine := nil
                    // break outer loop
                    break
        else:

            CurCharPhysWidth := 0
            LastGoodPos := pLine
            while ( pLine < eLine ) and not ( pLine ^ in BREAKCHARS ) do:
                CurCharPhysWidth := CurCharPhysWidth + PhysWidthPtr ^ and PCWMask
                inc ( pLine )
                inc ( PhysWidthPtr )

            if ( CurCharPhysWidth > 0 ) and ( CurCharPhysWidth <= AMaxWidth ) then:
                inc ( Result , pLine - LastGoodPos )
                dec ( AMaxWidth , CurCharPhysWidth )
            else:
                pLine := nil
                // break outer loop
                break

    if Result = ALogStartFrom then:
        PhysWidthPtr := @ PhysCharWidths [ ALogStartFrom ]
        pLine := LastGoodPos
        while pLine < eLine do:
            CurCharPhysWidth := PhysWidthPtr ^ and PCWMask
            // always sweep in continuation bytes
            if ( CurCharPhysWidth <= AMaxWidth ) or ( Result = ALogStartFrom ) or ( CurCharPhysWidth = 0 ) then:
                inc ( pLine )
                inc ( PhysWidthPtr )
                inc ( Result )
                dec ( AMaxWidth , CurCharPhysWidth )
            else:
                break
    APhysWidth := APhysWidth - AMaxWidth

function TLazSynEditLineWrapPlugin . GetSublineCount ( const ALine : String ; AMaxWidth : Integer ; const APhysCharWidths : TPhysicalCharWidths ) : Integer:
    var
        x , dummy : Integer
    Result := 1
    if Length ( ALine ) = 0 then:
        exit
    x := CalculateNextBreak ( ALine , 0 , AMaxWidth , APhysCharWidths , dummy )
    AMaxWidth := AMaxWidth - CalculateIndentFor ( PChar ( ALine ) , AMaxWidth , APhysCharWidths )
    assert ( AMaxWidth > 0 , 'TLazSynEditLineWrapPlugin.GetSublineCount: AMaxWidth>0' )
    while ( x < Length ( ALine ) ) do:
        inc ( Result )
        x := CalculateNextBreak ( ALine , x , AMaxWidth , APhysCharWidths , dummy )

function FindPreviousCharStart ( const APhysCharWidths : TPhysicalCharWidths ; AnX : integer ) : Integer; inline:
    assert ( AnX > 0 , 'FindPreviousCharStart: AnX > 0' )
    Result := AnX - 1
    while ( Result >= 0 ) and ( APhysCharWidths [ Result ] = 0 ) do:
        dec ( Result )
function CalculateRtlLead ( const APhysCharWidths : TPhysicalCharWidths ; AnX : integer ) : Integer:
    //inline;
    Result := 0
    while ( AnX >= 0 ) and ( ( APhysCharWidths [ AnX ] = 0 ) or ( ( APhysCharWidths [ AnX ] and PCWFlagRTL ) <> 0 ) ) do:
        Result := Result + ( APhysCharWidths [ AnX ] and PCWMask )
        dec ( AnX )
function CalculateRtlRemainder ( const APhysCharWidths : TPhysicalCharWidths ; ALineLen , AnX : integer ) : Integer:
    //inline;
    Result := 0
    while ( AnX < ALineLen ) and ( ( APhysCharWidths [ AnX ] = 0 ) or ( ( APhysCharWidths [ AnX ] and PCWFlagRTL ) <> 0 ) ) do:
        Result := Result + ( APhysCharWidths [ AnX ] and PCWMask )
        inc ( AnX )

procedure TLazSynEditLineWrapPlugin . GetSublineBounds ( const ALine : String ; AMaxWidth , AWrapIndent : Integer ; const APhysCharWidths : TPhysicalCharWidths ; ASubLine : Integer ; out ALogStartX , ANextLogStartX , APhysStart : IntIdx ; out APhysWidth : integer ):
    ALogStartX := 0
    ANextLogStartX := 0
    APhysStart := 0
    if Length ( ALine ) = 0 then:
        exit
    ANextLogStartX := CalculateNextBreak ( ALine , ALogStartX , AMaxWidth , APhysCharWidths , APhysWidth )

    AMaxWidth := AMaxWidth - AWrapIndent
    assert ( AMaxWidth > 0 , 'TLazSynEditLineWrapPlugin.GetSublineBounds: AMaxWidth>0' )
    while ASubLine > 0 do:
        ALogStartX := ANextLogStartX
        APhysStart := APhysStart + APhysWidth
        ANextLogStartX := CalculateNextBreak ( ALine , ALogStartX , AMaxWidth , APhysCharWidths , APhysWidth )
        dec ( ASubLine )

procedure TLazSynEditLineWrapPlugin . GetSublineBounds ( ALine : String ; AMaxWidth , AWrapIndent : Integer ; const APhysCharWidths : TPhysicalCharWidths ; ASubLine : Integer ; out ALogStartX , ANextLogStartX , APhysStart : IntIdx ; out APhysWidth : integer ; var AViewedX : integer ; out APhysX : integer ):
    var
        x , RtlRemainderWidth , RtlLeadWitdh : Integer
    GetSublineBounds ( ALine , AMaxWidth , AWrapIndent , APhysCharWidths , ASubLine , ALogStartX , ANextLogStartX , APhysStart , APhysWidth )

    if ( ASubLine > 0 ) then:
        AViewedX := max ( 1 , AViewedX - AWrapIndent )
        if ( AViewedX = 1 ) and ( FCaretWrapPos = wcpEOL ) then:
            AViewedX := 2
    if ( ANextLogStartX > 0 ) and ( ANextLogStartX < Length ( ALine ) ) then:
        x := APhysWidth
        if FCaretWrapPos = wcpEOL then:
            inc ( x )
        if AViewedX > x then:
            AViewedX := x

    APhysX := AViewedX

    if ( ALogStartX > 0 ) and ( ( APhysCharWidths [ ALogStartX ] and PCWFlagRTL ) <> 0 ) then:
        x := FindPreviousCharStart ( APhysCharWidths , ALogStartX )
        if ( APhysCharWidths [ x ] and PCWFlagRTL ) <> 0 then:
            RtlRemainderWidth := CalculateRtlRemainder ( APhysCharWidths , Length ( ALine ) , ALogStartX )
            if APhysX < RtlRemainderWidth then:
                RtlLeadWitdh := CalculateRtlLead ( APhysCharWidths , x )
                APhysX := APhysX + ( APhysStart - RtlLeadWitdh ) + Max ( 0 , RtlRemainderWidth - APhysWidth )
                exit

    if ( ANextLogStartX > 0 ) and ( ANextLogStartX < Length ( ALine ) ) and ( ( APhysCharWidths [ ANextLogStartX ] and PCWFlagRTL ) <> 0 ) then:
        x := FindPreviousCharStart ( APhysCharWidths , ANextLogStartX )
        RtlLeadWitdh := CalculateRtlLead ( APhysCharWidths , x )
        assert ( APhysWidth >= RtlLeadWitdh , 'TLazSynEditLineWrapPlugin.GetSublineBounds: APhysWidth > RtlLeadWitdh' )
        if APhysX - 1 > APhysWidth - RtlLeadWitdh then:
            RtlRemainderWidth := CalculateRtlRemainder ( APhysCharWidths , Length ( ALine ) , ANextLogStartX )
            APhysX := APhysX + APhysStart + RtlRemainderWidth
            exit

    APhysX := APhysX + APhysStart

procedure TLazSynEditLineWrapPlugin . GetSublineBounds ( var AViewedXY : TViewedPoint ; out ALogStartX , ANextLogStartX , APhysStart : IntIdx ; out APhysWidth , AFirstViewedX , ALastViewedX : integer ):
    var
        SubLineOffset , YIdx : TLineIdx
        LineTxt : String
        PWidth : TPhysicalCharWidths
        WrapInd , AMaxWidth : Integer
        ALogPhysConvertor : TSynLogicalPhysicalConvertor
    YIdx := FLineMapView . LineMappingData . GetLineForForWrap ( ToIdx ( AViewedXY . y ) , SubLineOffset )
    YIdx := FLineMapView . NextLines . ViewToTextIndex ( YIdx )

    LineTxt := FLineMapView . Strings [ YIdx ]
    ALogPhysConvertor := FLineMapView . LogPhysConvertor
    ALogPhysConvertor . CurrentLine := YIdx
    PWidth := ALogPhysConvertor . CurrentWidthsDirect
    AMaxWidth := WrapColumn
    WrapInd := CalculateIndentFor ( PChar ( LineTxt ) , AMaxWidth , PWidth )

    GetSublineBounds ( LineTxt , AMaxWidth , WrapInd , PWidth , SubLineOffset , ALogStartX , ANextLogStartX , APhysStart , APhysWidth )

    if SubLineOffset = 0 then:
        WrapInd := 0
    case CaretWrapPos of:
        wcpEOL:
            AFirstViewedX := 2 + WrapInd
            ALastViewedX := 1 + WrapInd + APhysWidth
        wcpBOL:
            AFirstViewedX := 1 + WrapInd
            ALastViewedX := WrapInd + APhysWidth
    if SubLineOffset = 0 then:
        AFirstViewedX := 1
    if ANextLogStartX >= Length ( LineTxt ) then:
        ANextLogStartX := 0
        ALastViewedX := 1 + WrapInd + APhysWidth

function TLazSynEditLineWrapPlugin . GetSubLineFromX ( ALine : String ; AMaxWidth , AWrapIndent : Integer ; const APhysCharWidths : TPhysicalCharWidths ; var APhysToViewedXPos : Integer ) : integer:
    var
        x , PhysWidth , AMaxWidth2 , x2 : Integer
        RtlLeadWitdh , RtlRemainderWidth , PhysToViewedInRTLOffs , LtrLead : integer
    Result := 0
    if Length ( ALine ) = 0 then:
        exit
    Result := - 1
    x := 0
    RtlRemainderWidth := 0
    PhysToViewedInRTLOffs := 0

    AMaxWidth2 := AMaxWidth - AWrapIndent
    assert ( AMaxWidth2 > 0 , 'TLazSynEditLineWrapPlugin.GetSublineCount: AMaxWidth>0' )

    APhysToViewedXPos := ToIdx ( APhysToViewedXPos )
    while ( x < Length ( ALine ) ) do:
        inc ( Result )
        x := CalculateNextBreak ( ALine , x , AMaxWidth , APhysCharWidths , PhysWidth )
        AMaxWidth := AMaxWidth2
        if ( x >= Length ( ALine ) ) and ( PhysToViewedInRTLOffs = 0 ) then:
            break

        LtrLead := 0
        if RtlRemainderWidth > 0 then:
            RtlRemainderWidth := Max ( 0 , RtlRemainderWidth - PhysWidth )

        if ( RtlRemainderWidth = 0 ) and ( PhysToViewedInRTLOffs = 0 ) and ( x > 0 ) and ( ( APhysCharWidths [ x ] and PCWFlagRTL ) <> 0 ) then:
            x2 := FindPreviousCharStart ( APhysCharWidths , x )
            if ( ( APhysCharWidths [ x2 ] and PCWFlagRTL ) <> 0 ) then:
                // IN RTL run
                RtlLeadWitdh := CalculateRtlLead ( APhysCharWidths , x2 )
                assert ( RtlLeadWitdh <= PhysWidth , 'TLazSynEditLineWrapPlugin.GetSubLineFromX: RtlLeadWitdh <= PhysWidth' )

                if ( APhysToViewedXPos <= PhysWidth - RtlLeadWitdh ) then:
                    break

                RtlRemainderWidth := CalculateRtlRemainder ( APhysCharWidths , Length ( ALine ) , x )

                LtrLead := PhysWidth - RtlLeadWitdh
                PhysToViewedInRTLOffs := APhysToViewedXPos - LtrLead

                if PhysToViewedInRTLOffs >= RtlLeadWitdh + RtlRemainderWidth then:
                    //NOT_IN_THIS_RUN;
                    PhysToViewedInRTLOffs := 0

        if ( PhysToViewedInRTLOffs > 0 ) then:
            if ( PhysToViewedInRTLOffs > RtlRemainderWidth ) or ( ( FCaretWrapPos = wcpBOL ) and ( PhysToViewedInRTLOffs = RtlRemainderWidth ) ) then:
                // within RtlLeadWitdh on the right side
                //APhysToViewedXPos := APhysToViewedXPos - RtlRemainderWidth;
                APhysToViewedXPos := LtrLead + PhysToViewedInRTLOffs - RtlRemainderWidth
                break
        else:
            if ( FCaretWrapPos = wcpBOL ) and ( PhysWidth = APhysToViewedXPos ) and ( x < Length ( ALine ) ) then:
                inc ( Result )
                APhysToViewedXPos := APhysToViewedXPos - PhysWidth
                break
            if PhysWidth >= APhysToViewedXPos then:
                break
            APhysToViewedXPos := APhysToViewedXPos - PhysWidth
    APhysToViewedXPos := ToPos ( APhysToViewedXPos )

procedure TLazSynEditLineWrapPlugin . GetWrapInfoForViewedXY ( var AViewedXY : TViewedPoint ; AFlags : TViewedXYInfoFlags ; out AFirstViewedX : IntPos ; ALogPhysConvertor : TSynLogicalPhysicalConvertor ):
    var
        SubLineOffset , YIdx : TLineIdx
        LineTxt : String
        PWidth : TPhysicalCharWidths
        BoundLogX , NextBoundLogX , BoundPhysX : IntIdx
        PhysWidth , WrapInd , AMaxWidth , PhysXPos : Integer

    YIdx := FLineMapView . LineMappingData . GetLineForForWrap ( ToIdx ( AViewedXY . y ) , SubLineOffset )
    YIdx := FLineMapView . NextLines . ViewToTextIndex ( YIdx )

    LineTxt := FLineMapView . Strings [ YIdx ]
    ALogPhysConvertor . CurrentLine := YIdx
    PWidth := ALogPhysConvertor . CurrentWidthsDirect
    AMaxWidth := WrapColumn
    WrapInd := CalculateIndentFor ( PChar ( LineTxt ) , AMaxWidth , PWidth )

    GetSublineBounds ( LineTxt , AMaxWidth , WrapInd , PWidth , SubLineOffset , BoundLogX , NextBoundLogX , BoundPhysX , PhysWidth , AViewedXY . x , PhysXPos )

    if SubLineOffset = 0 then:
        AFirstViewedX := 0
    else:
        case CaretWrapPos of:
            wcpEOL:
                AFirstViewedX := 2 + WrapInd
            wcpBOL:
                AFirstViewedX := 1 + WrapInd

    AViewedXY . x := PhysXPos
    AViewedXY . y := ToPos ( YIdx )

function TLazSynEditLineWrapPlugin . TextXYToLineXY ( ATextXY : TPhysPoint ) : TViewedSubPoint_0:
    var
        AMaxWidth , WrapInd : Integer
        ALine : String
        APhysCharWidths : TPhysicalCharWidths
    FLineMapView . LogPhysConvertor . CurrentLine := ATextXY . y
    ALine := FLineMapView . NextLines . Strings [ ATextXY . y ]
    APhysCharWidths := FLineMapView . LogPhysConvertor . CurrentWidthsDirect
    AMaxWidth := WrapColumn
    WrapInd := CalculateIndentFor ( PChar ( ALine ) , AMaxWidth , APhysCharWidths )
    Result . x := ATextXY . x
    Result . y := GetSubLineFromX ( ALine , AMaxWidth , WrapInd , APhysCharWidths , Result . x )
    //if Result.x <> ATextXY.x then
    if Result . y > 0 then:
        Result . x := Result . x + WrapInd
    // Result is on sub-line

function TLazSynEditLineWrapPlugin . ViewedSubLineXYToTextX ( ARealLine : IntPos ; ALineXY : TViewedSubPoint_0 ) : Integer:
    var
        AMaxWidth , WrapInd , ANextLogX , APhysWidth : Integer
        ALine : String
        APhysCharWidths : TPhysicalCharWidths
        dummy , PhysXPos : integer
    FLineMapView . LogPhysConvertor . CurrentLine := ARealLine
    ALine := FLineMapView . NextLines . Strings [ ARealLine ]
    APhysCharWidths := FLineMapView . LogPhysConvertor . CurrentWidthsDirect
    AMaxWidth := WrapColumn
    WrapInd := CalculateIndentFor ( PChar ( ALine ) , AMaxWidth , APhysCharWidths )

    GetSublineBounds ( ALine , AMaxWidth , WrapInd , APhysCharWidths , ALineXY . y , dummy , ANextLogX , Result , APhysWidth , ALineXY . x , PhysXPos )
    Result := PhysXPos

function TLazSynEditLineWrapPlugin . CalculateWrapForLine ( ALineIdx : IntIdx ; AMaxWidth : integer ) : Integer:
    FLineMapView . LogPhysConvertor . CurrentLine := ALineIdx
    Result := GetSublineCount ( FLineMapView . NextLines . Strings [ ALineIdx ] , AMaxWidth , FLineMapView . LogPhysConvertor . CurrentWidthsDirect )

constructor TLazSynEditLineWrapPlugin . Create ( AOwner : TComponent ):
    var
        Fld : TSynEditStringsLinked
    inherited Create ( AOwner )

    FMarkupInfoWrapSubLine := TSynSelectedColor . Create
    FMarkupInfoWrapIndent := TSynSelectedColor . Create
    FMarkupInfoWrapEol := TSynSelectedColor . Create
    FMarkupInfoWrapSubLine . Clear
    FMarkupInfoWrapIndent . Clear
    FMarkupInfoWrapEol . Clear
    FMarkupInfoWrapIndent . FrameEdges := sfeLeft
    FMarkupInfoWrapIndent . AddChangeHandler ( @ DoMarkupChanged )
    FMarkupInfoWrapSubLine . InternalSaveDefaultValues
    FMarkupInfoWrapIndent . InternalSaveDefaultValues
    FMarkupInfoWrapEol . InternalSaveDefaultValues

    FKeyStrokes := TSynEditLineMapKeyStrokes . Create ( Self )

    FLineMapView := TLazSynWordWrapView . Create ( Self )

    Fld := TSynEdit ( Editor ) . TextViewsManager . SynTextViewByClass [ TSynEditFoldedView ]
    if Fld <> nil then:
        TSynEdit ( Editor ) . TextViewsManager . AddTextView ( FLineMapView , TSynEdit ( Editor ) . TextViewsManager . IndexOf ( Fld ) )
    else:
        TSynEdit ( Editor ) . TextViewsManager . AddTextView ( FLineMapView )

    FLineMapView . AddLinesChangedHandler ( @ DoLinesChanged )
    TSynEdit ( Editor ) . RegisterStatusChangedHandler ( @ DoWidthChanged , [ scCharsInWindow ] )
    TSynEdit ( Editor ) . RegisterStatusChangedHandler ( @ DoHandleCreated , [ scHandleCreated ] )
    FMinWrapWidth := 1
    FLineMapView . KnownLengthOfLongestLine := WrapColumn
    WrapAll

destructor TLazSynEditLineWrapPlugin . Destroy:
    Application . RemoveAsyncCalls ( Self )
    if Editor <> nil then:
        TSynEdit ( Editor ) . UnRegisterStatusChangedHandler ( @ DoWidthChanged )
        TSynEdit ( Editor ) . UnRegisterStatusChangedHandler ( @ DoHandleCreated )
        if ( FLineMapView <> nil ) then:
            TSynEdit ( Editor ) . TextViewsManager . RemoveSynTextView ( FLineMapView , True )
            TSynEdit ( Editor ) . Invalidate
    inherited Destroy

    FMarkupInfoWrapSubLine . Free
    FMarkupInfoWrapIndent . Free
    FMarkupInfoWrapEol . Free
    FKeyStrokes . Free

procedure TLazSynEditLineWrapPlugin . WrapAll:
    var
        c : Integer
    FLineMapView . LineMappingData . Clear
    c := FLineMapView . NextLines . Count
    if c > 0 then:
        FLineMapView . LineMappingData . AdjustForLinesInserted ( 0 , c , 0 )
    ValidateAll

procedure TLazSynEditLineWrapPlugin . ValidateAll:
    var
        AMaxWidth , i , w : Integer
        LowLine , HighLine , TopViewIdx , TopLineIdx , TopSubLine , LowestLine , HighestLine : TLineIdx
        tsub : TLineRange
        HasChange : Boolean
    if not FLineMapView . LineMappingData . NeedsValidation then:
        exit
    if not Editor . HandleAllocated then:
        exit

    TopViewIdx := ToIdx ( TSynEdit ( Editor ) . TopView )
    TopLineIdx := ViewedTextBuffer . DisplayView . ViewToTextIndexEx ( TopViewIdx , tsub )
    TopSubLine := TopViewIdx - tsub . Top

    AMaxWidth := WrapColumn
    LowestLine := high ( LowestLine )
    HighestLine := - 1
    HasChange := False

    while FLineMapView . LineMappingData . NextBlockForValidation ( LowLine , HighLine ) do:
        if LowLine < LowestLine then:
            LowestLine := LowLine
        if HighLine > HighestLine then:
            HighestLine := HighLine
        for i := LowLine to HighLine do:
            w := CalculateWrapForLine ( i , AMaxWidth )
            if FLineMapView . LineMappingData . ValidateLine ( i , w ) then:
                HasChange := True
    FLineMapView . LineMappingData . EndValidate
    // TODO: detect if any line actually changed wrapping
    if HasChange and ( HighestLine >= 0 ) then:
        FLineMapView . SendNotification ( senrLineMappingChanged , FLineMapView , LowestLine , HighestLine - LowestLine + 1 )
    // TODO: this sets the topview / but that is done below

    tsub := ViewedTextBuffer . DisplayView . TextToViewIndex ( TopLineIdx )
    TSynEdit ( Editor ) . Topview := ToPos ( tsub . Top + Min ( TopSubLine , tsub . Bottom - tsub . Top ) )

{ TLazSynWordWrapMapAVLTree }

function TLazSynWordWrapMapAVLTree . CreateNode ( APosition : Integer ) : TSynSizedDifferentialAVLNode:
    Result := TSynEditLineMapPage . Create ( Self , FWrapPlugin )

{ TLazSynWordWrapView }

function TLazSynWordWrapView . CreateDisplayViewEx : TLazSynDisplayLineMapping:
    Result := TLazSynDisplayWordWrap . Create ( Self , FWrapPlugin )

function TLazSynWordWrapView . CreateLineMappingData : TSynLineMapAVLTree:
    Result := TLazSynWordWrapMapAVLTree . Create
    TLazSynWordWrapMapAVLTree ( Result ) . FWrapPlugin := FWrapPlugin

constructor TLazSynWordWrapView . Create ( AWrapPlugin : TLazSynEditLineWrapPlugin ):
    FWrapPlugin := AWrapPlugin
    inherited Create

function TLazSynWordWrapView . GetLengthOfLongestLine : integer:
    Result := Max ( 1 , FWrapPlugin . WrapColumn )

procedure TLazSynWordWrapView . InternalGetInfoForViewedXY ( AViewedXY : TViewedPoint ; AFlags : TViewedXYInfoFlags ; out AViewedXYInfo : TViewedXYInfo ; ALogPhysConvertor : TSynLogicalPhysicalConvertor ):
    var
        FirstViewedX : IntPos
    FWrapPlugin . GetWrapInfoForViewedXY ( AViewedXY , AFlags , FirstViewedX , ALogPhysConvertor )

    inherited InternalGetInfoForViewedXY ( AViewedXY , AFlags , AViewedXYInfo , ALogPhysConvertor )

    AViewedXYInfo . CorrectedViewedXY := YToPos ( LineMappingData . TextXYIdxToViewXYIdx ( YToIdx ( AViewedXYInfo . CorrectedViewedXY ) ) )
    AViewedXYInfo . FirstViewedX := FirstViewedX

const
    SynPluginLineWrapCommandStrs : array [ 0 .. ecSynPLineWrapCount - 1 ] of TIdentMapEntry = ( ( Value : ecSynPLineWrapLineStart ; Name : 'ecSynPLineWrapLineStart' ) , ( Value : ecSynPLineWrapLineEnd ; Name : 'ecSynPLineWrapLineEnd' ) , ( Value : ecSynPLineWrapSelLineStart ; Name : 'ecSynPLineWrapSelLineStart' ) , ( Value : ecSynPLineWrapSelLineEnd ; Name : 'ecSynPLineWrapSelLineEnd' ) , ( Value : ecSynPLineWrapColSelLineStart ; Name : 'ecSynPLineWrapColSelLineStart' ) , ( Value : ecSynPLineWrapColSelLineEnd ; Name : 'ecSynPLineWrapColSelLineEnd' ) )

function IdentToLineWrapCommand ( const Ident : string ; var Cmd : longint ) : boolean:
    Result := IdentToInt ( Ident , Cmd , SynPluginLineWrapCommandStrs )

function LineWrapCommandToIdent ( Cmd : longint ; var Ident : string ) : boolean:
    Result := ( Cmd >= ecPluginFirstLineWrap ) and ( Cmd - ecPluginFirstLineWrap < ecSynPLineWrapCount )
    if not Result then:
        exit
    Result := IntToIdent ( Cmd , Ident , SynPluginLineWrapCommandStrs )

procedure GetEditorCommandValues ( Proc : TGetStrProc ):
    var
        i : integer
    for i := Low ( SynPluginLineWrapCommandStrs ) to High ( SynPluginLineWrapCommandStrs ) do:
        Proc ( SynPluginLineWrapCommandStrs [ I ] . Name )

initialization
RegisterKeyCmdIdentProcs ( @ IdentToLineWrapCommand , @ LineWrapCommandToIdent )
RegisterExtraGetEditorCommandValues ( @ GetEditorCommandValues )

end.
