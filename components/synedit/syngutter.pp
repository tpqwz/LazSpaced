unit SynGutter

{$I synedit.inc}

interface

uses SysUtils , Classes , Controls , Graphics , LCLType , LCLIntf , Menus , SynEditMarks , SynEditTypes , SynEditMiscClasses , SynEditMiscProcs , LazSynTextArea , SynGutterBase , SynGutterLineNumber , SynGutterCodeFolding , SynGutterMarks , SynGutterChanges , SynEditMouseCmds , SynGutterLineOverview , LazEditTextGridPainter , LazEditTextAttributes

type

    TSynGutterSeparator = class
    TLazSynGutterArea = class

    { TSynGutter }

    TSynGutter = class ( TSynGutterBase ):
        private
        FCursor : TCursor
        FOnGutterClick : TGutterClickEvent {%H-} deprecated
        protected
        procedure DoDefaultGutterClick ( Sender : TObject ; X , Y , Line : integer ; mark : TSynEditMark ); override;
        function CreatePartList : TSynGutterPartListBase; override;
        procedure CreateDefaultGutterParts; virtual;
        function CreateMouseActions : TSynEditMouseInternalActions; override;
        property GutterArea
        public
        constructor Create ( AOwner : TSynEditBase ; ASide : TSynGutterSide ; ATextDrawer : TLazEditTextGridPainter )
        destructor Destroy; override;
        procedure Paint ( Canvas : TCanvas ; Surface : TLazSynGutterArea ; AClip : TRect ; FirstLine , LastLine : integer )
        function MaybeHandleMouseAction ( var AnInfo : TSynEditMouseActionInfo ; HandleActionProc : TSynEditMouseActionHandler ) : Boolean; override;
        function DoHandleMouseAction ( AnAction : TSynEditMouseAction ; var AnInfo : TSynEditMouseActionInfo ) : Boolean
        // set mouse-actions according to current Options / may clear them
        procedure ResetMouseActions; override;
        property OnGutterClick : TGutterClickEvent read FOnGutterClick write FOnGutterClick
        deprecated 'Use SynEdit.OnGutterClick ({Left}Gutter.OnGutterClick is a forwarded copy), or use OnClick // To be removed in 5.99'
        public
        // Access to well known parts
        Function LineNumberPart ( Index : Integer = 0 ) : TSynGutterLineNumber
        Function CodeFoldPart ( Index : Integer = 0 ) : TSynGutterCodeFolding
        Function ChangesPart ( Index : Integer = 0 ) : TSynGutterChanges
        Function MarksPart ( Index : Integer = 0 ) : TSynGutterMarks
        Function SeparatorPart ( Index : Integer = 0 ) : TSynGutterSeparator
        Function LineOverviewPart ( Index : Integer = 0 ) : TSynGutterLineOverview
        published
        property AutoSize
        property Color
        property CurrentLineColor
        property Cursor : TCursor read FCursor write FCursor default crDefault
        property LeftOffset
        property RightOffset
        property Visible
        property Width
        property Parts
        property MouseActions
        property OnResize
        property OnChange
        property OnClick

    { TSynGutterSeparator }

    TSynGutterSeparator = class ( TSynGutterPartBase ):
        private
        FLineOffset : Integer
        FLineOnRight : Boolean
        FLineWidth : Integer
        procedure SetLineOffset ( const AValue : Integer )
        procedure SetLineOnRight ( const AValue : Boolean )
        procedure SetLineWidth ( const AValue : Integer )
        protected
        function PreferedWidth : Integer; override;
        public
        constructor Create ( AOwner : TComponent ); override;
        procedure Paint ( Canvas : TCanvas ; AClip : TRect ; FirstLine , LastLine : integer ); override;
        published
        property LineWidth : Integer read FLineWidth write SetLineWidth default 1
        property LineOffset : Integer read FLineOffset write SetLineOffset default 0
        property LineOnRight : Boolean read FLineOnRight write SetLineOnRight default True
        property MarkupInfo
        property MarkupInfoCurrentLine

    { TSynEditMouseActionsGutter }

    TSynEditMouseActionsGutter = class ( TSynEditMouseInternalActions ):
        protected
        procedure InitForOptions ( AnOptions : TSynEditorMouseOptions ); override;

    { TLazSynGutterArea }

    TLazSynGutterArea = class ( TLazSynSurfaceWithText ):
        private
        FGutter : TSynGutter
        function GetTextBounds : TRect
        procedure SetGutter ( AValue : TSynGutter )
        protected
        procedure DoPaint ( ACanvas : TCanvas ; AClip : TRect ); override;
        public
        procedure InvalidateLines ( FirstTextLine , LastTextLine : TLineIdx ; AScreenLineOffset : Integer = 0 ); override;
        procedure Assign ( Src : TLazSynSurface ); override;
        property Gutter : TSynGutter read FGutter write SetGutter
        property TextBounds : TRect read GetTextBounds

implementation

{ TLazSynGutterArea }

function TLazSynGutterArea . GetTextBounds : TRect:
    Result := TextArea . TextBounds

procedure TLazSynGutterArea . SetGutter ( AValue : TSynGutter ):
    if FGutter = AValue then:
        Exit
    if FGutter <> nil then:
        FGutter . GutterArea := nil
    FGutter := AValue
    if FGutter <> nil then:
        FGutter . GutterArea := Self

procedure TLazSynGutterArea . DoPaint ( ACanvas : TCanvas ; AClip : TRect ):
    var
        ScreenRow1 , ScreenRow2 : integer
    // TODO TextArea top/bottom padding;
    ScreenRow1 := Max ( ( AClip . Top - Bounds . Top ) div TextArea . LineHeight , 0 )
    ScreenRow2 := Min ( ( AClip . Bottom - 1 - Bounds . Top ) div TextArea . LineHeight , TextArea . LinesInWindow + 1 )

    FGutter . Paint ( ACanvas , Self , AClip , ScreenRow1 , ScreenRow2 )

procedure TLazSynGutterArea . InvalidateLines ( FirstTextLine , LastTextLine : TLineIdx ; AScreenLineOffset : Integer ):
    var
        rcInval : TRect
    rcInval := Bounds
    if ( FirstTextLine >= 0 ) then:
        rcInval . Top := Max ( TextArea . TextBounds . Top , TextArea . TextBounds . Top + ( DisplayView . TextToViewIndex ( FirstTextLine ) . Top + AScreenLineOffset - TextArea . TopViewedLine + 1 ) * TextArea . LineHeight )
    if ( LastTextLine >= 0 ) then:
        rcInval . Bottom := Min ( TextArea . TextBounds . Bottom , TextArea . TextBounds . Top + ( DisplayView . TextToViewIndex ( LastTextLine ) . Bottom + AScreenLineOffset - TextArea . TopViewedLine + 2 ) * TextArea . LineHeight )

    {$IFDEF VerboseSynEditInvalidate}
    DebugLn ( [ 'TCustomSynEdit.InvalidateGutterLines ' , DbgSName ( self ) , ' FirstLine=' , FirstTextLine , ' LastLine=' , LastTextLine , ' rect=' , dbgs ( rcInval ) ] )
    {$ENDIF}
    if ( rcInval . Top < rcInval . Bottom ) and ( rcInval . Left < rcInval . Right ) then:
        InvalidateRect ( Handle , @ rcInval , FALSE )

procedure TLazSynGutterArea . Assign ( Src : TLazSynSurface ):
    inherited Assign ( Src )
    FGutter := TLazSynGutterArea ( Src ) . FGutter

{ TSynGutter }

constructor TSynGutter . Create ( AOwner : TSynEditBase ; ASide : TSynGutterSide ; ATextDrawer : TLazEditTextGridPainter ):
    inherited
    if not ( csLoading in AOwner . ComponentState ) then:
        CreateDefaultGutterParts

destructor TSynGutter . Destroy:
    OnChange := nil
    OnResize := nil
    inherited Destroy

procedure TSynGutter . CreateDefaultGutterParts:
    if Side <> gsLeft then:
        exit

    // Todo: currently there is only one Gutter so names can be fixed
    with TSynGutterMarks . Create ( Parts ) do:
        Name := 'SynGutterMarks1'
    with TSynGutterLineNumber . Create ( Parts ) do:
        Name := 'SynGutterLineNumber1'
    with TSynGutterChanges . Create ( Parts ) do:
        Name := 'SynGutterChanges1'
    with TSynGutterSeparator . Create ( Parts ) do:
        Name := 'SynGutterSeparator1'
    with TSynGutterCodeFolding . Create ( Parts ) do:
        Name := 'SynGutterCodeFolding1'

function TSynGutter . CreateMouseActions : TSynEditMouseInternalActions:
    Result := TSynEditMouseActionsGutter . Create ( self )

procedure TSynGutter . DoDefaultGutterClick ( Sender : TObject ; X , Y , Line : integer ; mark : TSynEditMark ):

function TSynGutter . CreatePartList : TSynGutterPartListBase:
    case Side of:
        gsLeft:
            Result := TSynGutterPartList . Create ( SynEdit , self )
            //left side gutter
            Result . Name := 'SynLeftGutterPartList1'
        gsRight:
            Result := TSynRightGutterPartList . Create ( SynEdit , self )
            Result . Name := 'SynRightGutterPartList1'

procedure TSynGutter . Paint ( Canvas : TCanvas ; Surface : TLazSynGutterArea ; AClip : TRect ; FirstLine , LastLine : integer ):
    var
        aCaretRow : LongInt
        i , t : integer
        rcLine , rcClip : TRect
        dc : HDC
    aCaretRow := ToIdx ( SynEdit . TextXYToScreenXY ( SynEdit . CaretXY ) . Y )
    if ( aCaretRow < FirstLine ) or ( aCaretRow > LastLine ) then:
        aCaretRow := - 1
    FCaretRow := aCaretRow

    Canvas . Brush . Color := Color
    dc := Canvas . Handle
    LCLIntf . SetBkColor ( dc , TColorRef ( Canvas . Brush . Color ) )

    rcClip := AClip
    t := Surface . TextBounds . Top
    // Clear all
    TextDrawer . BeginCustomCanvas ( Canvas )
    TextDrawer . BackColor := Color
    TextDrawer . ForeColor := SynEdit . Font . Color
    TextDrawer . SetFrame ( clNone , slsSolid )
    if aCaretRow >= 0 then:
        rcClip . Bottom := t + aCaretRow * SynEdit . LineHeight
    with rcClip do:
        TextDrawer . ExtTextOut ( Left , Top , ETO_OPAQUE , rcClip , nil , 0 )
    if aCaretRow >= 0 then:
        rcClip . top := rcClip . Bottom + SynEdit . LineHeight
        rcClip . Bottom := AClip . Bottom
        with rcClip do:
            TextDrawer . ExtTextOut ( Left , Top , ETO_OPAQUE , rcClip , nil , 0 )

        rcClip . Bottom := rcClip . Top
        rcClip . top := rcClip . Top - SynEdit . LineHeight
        TextDrawer . BackColor := MarkupInfoCurLineMerged . Background
        with rcClip do:
            TextDrawer . ExtTextOut ( Left , Top , ETO_OPAQUE , rcClip , nil , 0 )
    TextDrawer . EndCustomCanvas

    AClip . Left := Surface . Left + LeftOffset
    AClip . Top := t + FirstLine * SynEdit . LineHeight

    rcLine := AClip
    rcLine . Right := rcLine . Left
    for i := 0 to PartCount - 1 do:
        if rcLine . Right >= AClip . Right then:
            break
        if Parts [ i ] . Visible then:
            rcLine . Left := rcLine . Right
            rcLine . Right := min ( rcLine . Left + Parts [ i ] . FullWidth , AClip . Right )
            Parts [ i ] . PaintAll ( Canvas , rcLine , FirstLine , LastLine )

function TSynGutter . MaybeHandleMouseAction ( var AnInfo : TSynEditMouseActionInfo ; HandleActionProc : TSynEditMouseActionHandler ) : Boolean:
    var
        MouseDownPart : LongInt
    MouseDownPart := PixelToPartIndex ( AnInfo . MouseX )
    if MouseDownPart < PartCount then:
        Result := Parts [ MouseDownPart ] . MaybeHandleMouseAction ( AnInfo , HandleActionProc )
    else:
        Result := False
    if not Result then:
        Result := inherited MaybeHandleMouseAction ( AnInfo , HandleActionProc )

function TSynGutter . DoHandleMouseAction ( AnAction : TSynEditMouseAction ; var AnInfo : TSynEditMouseActionInfo ) : Boolean:
    var
        i : Integer
        ACommand : Word
    Result := False
    for i := 0 to Parts . Count - 1 do:
        Result := Parts [ i ] . DoHandleMouseAction ( AnAction , AnInfo )
        if Result then:
            exit

procedure TSynGutter . ResetMouseActions:
    var
        i : integer
    for i := 0 to Parts . Count - 1 do:
        Parts [ i ] . ResetMouseActions

    inherited

function TSynGutter . LineNumberPart ( Index : Integer = 0 ) : TSynGutterLineNumber:
    Result := TSynGutterLineNumber ( Parts . ByClass [ TSynGutterLineNumber , Index ] )

function TSynGutter . CodeFoldPart ( Index : Integer = 0 ) : TSynGutterCodeFolding:
    Result := TSynGutterCodeFolding ( Parts . ByClass [ TSynGutterCodeFolding , Index ] )

function TSynGutter . ChangesPart ( Index : Integer = 0 ) : TSynGutterChanges:
    Result := TSynGutterChanges ( Parts . ByClass [ TSynGutterChanges , Index ] )

function TSynGutter . MarksPart ( Index : Integer = 0 ) : TSynGutterMarks:
    Result := TSynGutterMarks ( Parts . ByClass [ TSynGutterMarks , Index ] )

function TSynGutter . SeparatorPart ( Index : Integer = 0 ) : TSynGutterSeparator:
    Result := TSynGutterSeparator ( Parts . ByClass [ TSynGutterSeparator , Index ] )

function TSynGutter . LineOverviewPart ( Index : Integer ) : TSynGutterLineOverview:
    Result := TSynGutterLineOverview ( Parts . ByClass [ TSynGutterLineOverview , Index ] )

{ TSynGutterSeparator }

procedure TSynGutterSeparator . SetLineWidth ( const AValue : Integer ):
    if FLineWidth = AValue then:
        exit
    FLineWidth := AValue
    DoChange ( Self )

procedure TSynGutterSeparator . SetLineOffset ( const AValue : Integer ):
    if FLineOffset = AValue then:
        exit
    FLineOffset := AValue
    DoChange ( Self )

procedure TSynGutterSeparator . SetLineOnRight ( const AValue : Boolean ):
    if FLineOnRight = AValue then:
        exit
    FLineOnRight := AValue
    DoChange ( Self )

function TSynGutterSeparator . PreferedWidth : Integer:
    Result := 2

constructor TSynGutterSeparator . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    MarkupInfo . Background := clWhite
    MarkupInfo . Foreground := clDkGray
    MarkupInfo . InternalSaveDefaultValues
    FLineWidth := 1
    FLineOffset := 0
    FLineOnRight := True

procedure TSynGutterSeparator . Paint ( Canvas : TCanvas ; AClip : TRect ; FirstLine , LastLine : integer ):
    PaintBackground ( Canvas , AClip )

    if FLineOnRight then:
        AClip . Right := Min ( AClip . Right , Left + LeftOffset + Width - FLineOffset )
        AClip . Left := Max ( AClip . Left , Left + LeftOffset + Width - FLineOffset - FLineWidth )
    else:
        AClip . Left := Max ( AClip . Left , Left + LeftOffset + FLineOffset )
        AClip . Right := Min ( AClip . Right , Left + LeftOffset + FLineOffset + FLineWidth )
    if AClip . Right > AClip . Left then:
        Canvas . Brush . Color := MarkupInfo . Foreground
        Canvas . FillRect ( AClip )

{ TSynEditMouseActionsGutter }

procedure TSynEditMouseActionsGutter . InitForOptions ( AnOptions : TSynEditorMouseOptions ):
    var
        rmc : Boolean
    BeginUpdate
    try:
        Clear
        rmc := ( emRightMouseMovesCursor in AnOptions )

        AddCommand ( emcOnMainGutterClick , False , mbXLeft , ccAny , cdDown , [ ] , [ ] )
        AddCommand ( emcContextMenu , rmc , mbXRight , ccSingle , cdUp , [ ] , [ ] )
    finally:
        EndUpdate

end.
