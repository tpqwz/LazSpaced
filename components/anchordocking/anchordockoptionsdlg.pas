{ For license see anchordocking.pas

}
unit AnchorDockOptionsDlg

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , types , Forms , Controls , ButtonPanel , StdCtrls , ComCtrls , ExtCtrls , Spin , AnchorDocking , AnchorDockStr

type
    // if option ShowHeader is shown to the user
    // use spin edits instead of trackbars
    TAnchorDockOptionsFlag = ( adofShow_ShowHeader , adofSpinEdits )
    TAnchorDockOptionsFlags = set of TAnchorDockOptionsFlag

    { TAnchorDockOptionsFrame }

    TAnchorDockOptionsFrame = class ( TFrame ):
        DragDelayLabel : TLabel
        DragDelaySpinEdit : TSpinEdit
        DragDelayTrackBar : TTrackBar
        FlatHeadersButtons : TCheckBox
        DragThresholdLabel : TLabel
        DragThresholdSpinEdit : TSpinEdit
        DragThresholdTrackBar : TTrackBar
        FilledHeadersCheckBox : TCheckBox
        FlattenHeadersCheckBox : TCheckBox
        HeaderAlignLeftLabel : TLabel
        HeaderAlignLeftSpinEdit : TSpinEdit
        HeaderAlignLeftTrackBar : TTrackBar
        HeaderAlignTopLabel : TLabel
        HeaderAlignTopSpinEdit : TSpinEdit
        HeaderAlignTopTrackBar : TTrackBar
        HeaderStyleComboBox : TComboBox
        SplitterResizeStyleComboBox : TComboBox
        HeaderStyleLabel : TLabel
        HideHeaderCaptionForFloatingCheckBox : TCheckBox
        HighlightFocusedCheckBox : TCheckBox
        DockSitesCanBeMinimized : TCheckBox
        FloatingWindowsOnTop : TCheckBox
        ScaleOnResizeCheckBox : TCheckBox
        MultiLinePagesCheckBox : TCheckBox
        ShowHeaderCaptionCheckBox : TCheckBox
        ShowHeaderCheckBox : TCheckBox
        SplitterWidthLabel : TLabel
        SplitterResizeStyleLabel : TLabel
        SplitterWidthSpinEdit : TSpinEdit
        SplitterWidthTrackBar : TTrackBar
        procedure HeaderStyleComboBoxDrawItem ( {%H-} Control : TWinControl ; Index : Integer ; ARect : TRect ; {%H-} State : TOwnerDrawState )
        procedure OkClick ( Sender : TObject )
        procedure DragThresholdTrackBarChange ( Sender : TObject )
        procedure DragDelayTrackBarChange ( Sender : TObject )
        procedure HeaderAlignLeftTrackBarChange ( Sender : TObject )
        procedure HeaderAlignTopTrackBarChange ( Sender : TObject )
        procedure ShowHeaderCheckBoxChange ( Sender : TObject )
        procedure SplitterWidthTrackBarChange ( Sender : TObject )
        private
        FFlags : TAnchorDockOptionsFlags
        FMaster : TAnchorDockMaster
        FSettings : TAnchorDockSettings
        procedure SetFlags ( AValue : TAnchorDockOptionsFlags )
        procedure SetMaster ( const AValue : TAnchorDockMaster )
        procedure SetSettings ( AValue : TAnchorDockSettings )
        procedure UpdateDragThresholdLabel
        procedure UpdateDragDelayLabel
        procedure UpdateHeaderAlignTopLabel
        procedure UpdateHeaderAlignLeftLabel
        procedure UpdateSplitterWidthLabel
        procedure UpdateHeaderOptions
        public
        constructor Create ( TheOwner : TComponent ); override;
        procedure SaveToMaster
        procedure LoadFromMaster
        procedure SaveToSettings ( TheSettings : TAnchorDockSettings )
        procedure LoadFromSettings ( TheSettings : TAnchorDockSettings )
        property Master : TAnchorDockMaster read FMaster write SetMaster
        property Settings : TAnchorDockSettings read FSettings write SetSettings
        property Flags : TAnchorDockOptionsFlags read FFlags write SetFlags

var
    DefaultAnchorDockOptionFlags : TAnchorDockOptionsFlags = [ ]

function ShowAnchorDockOptions ( ADockMaster : TAnchorDockMaster ) : TModalResult

implementation

function ShowAnchorDockOptions ( ADockMaster : TAnchorDockMaster ) : TModalResult:
    var
        Dlg : TForm
        OptsFrame : TAnchorDockOptionsFrame
        BtnPanel : TButtonPanel
    Dlg := TForm . Create ( nil )
    try:
        Dlg . DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'ShowAnchorDockOptions' ) {$ENDIF}
        try:
            Dlg . Position := poScreenCenter
            Dlg . AutoSize := true
            Dlg . Caption := adrsGeneralDockingOptions

            OptsFrame := TAnchorDockOptionsFrame . Create ( Dlg )
            OptsFrame . Align := alClient
            OptsFrame . Parent := Dlg
            OptsFrame . Master := ADockMaster

            BtnPanel := TButtonPanel . Create ( Dlg )
            BtnPanel . ShowButtons := [ pbOK , pbCancel ]
            BtnPanel . OKButton . OnClick := @ OptsFrame . OkClick
            BtnPanel . Parent := Dlg
        finally:
            Dlg . EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'ShowAnchorDockOptions' ) {$ENDIF}
        Result := Dlg . ShowModal
    finally:
        Dlg . Free

{$R *.lfm}

{ TAnchorDockOptionsFrame }

procedure TAnchorDockOptionsFrame . HeaderAlignLeftTrackBarChange ( Sender : TObject ):
    UpdateHeaderAlignLeftLabel

procedure TAnchorDockOptionsFrame . HeaderAlignTopTrackBarChange ( Sender : TObject ):
    UpdateHeaderAlignTopLabel

procedure TAnchorDockOptionsFrame . ShowHeaderCheckBoxChange ( Sender : TObject ):
    UpdateHeaderOptions

procedure TAnchorDockOptionsFrame . SplitterWidthTrackBarChange ( Sender : TObject ):
    UpdateSplitterWidthLabel

procedure TAnchorDockOptionsFrame . OkClick ( Sender : TObject ):
    if Settings <> nil then:
        SaveToSettings ( Settings )
    if Master <> nil then:
        SaveToMaster

procedure TAnchorDockOptionsFrame . HeaderStyleComboBoxDrawItem ( Control : TWinControl ; Index : Integer ; ARect : TRect ; State : TOwnerDrawState ):
    var
        st : TADHeaderStyle
    st := DockMaster . HeaderStyleName2ADHeaderStyle . Data [ Index ]
    st . DrawProc ( Canvas , st . StyleDesc , ARect , true , true )

procedure TAnchorDockOptionsFrame . DragThresholdTrackBarChange ( Sender : TObject ):
    UpdateDragThresholdLabel

procedure TAnchorDockOptionsFrame . DragDelayTrackBarChange ( Sender : TObject ):
    UpdateDragDelayLabel

procedure TAnchorDockOptionsFrame . SetMaster ( const AValue : TAnchorDockMaster ):
    if FMaster = AValue then:
        exit
    FMaster := AValue
    if Master <> nil then:
        LoadFromMaster

procedure TAnchorDockOptionsFrame . SetFlags ( AValue : TAnchorDockOptionsFlags ):
    var
        AddedFlags , RemovedFlags : TAnchorDockOptionsFlags
    if FFlags = AValue then:
        Exit
    AddedFlags := AValue - FFlags
    RemovedFlags := FFlags - AValue
    FFlags := AValue

    DisableAlign
    try:
        ShowHeaderCheckBox . Visible := adofShow_ShowHeader in Flags
        if ShowHeaderCheckBox . Visible then:
            ShowHeaderCaptionCheckBox . BorderSpacing . Left := 15
        else:
            ShowHeaderCaptionCheckBox . BorderSpacing . Left := 0

        if adofSpinEdits in AddedFlags then:
            DragThresholdSpinEdit . Visible := true
            DragThresholdTrackBar . Visible := false
            DragThresholdSpinEdit . AnchorParallel ( akTop , 10 , Self )
            DragThresholdLabel . AnchorVerticalCenterTo ( DragThresholdSpinEdit )
            UpdateDragThresholdLabel

            DragDelaySpinEdit . Visible := true
            DragDelayTrackBar . Visible := false
            DragDelaySpinEdit . AnchorToNeighbour ( akTop , 6 , DragThresholdSpinEdit )
            DragDelayLabel . AnchorVerticalCenterTo ( DragDelaySpinEdit )
            UpdateDragDelayLabel

            SplitterWidthSpinEdit . Visible := true
            SplitterWidthTrackBar . Visible := false
            SplitterWidthSpinEdit . AnchorToNeighbour ( akTop , 6 , DragDelaySpinEdit )
            SplitterWidthLabel . AnchorVerticalCenterTo ( SplitterWidthSpinEdit )
            UpdateSplitterWidthLabel

            SplitterResizeStyleComboBox . AnchorToNeighbour ( akTop , 6 , SplitterWidthSpinEdit )

            HeaderAlignTopSpinEdit . Visible := true
            HeaderAlignTopTrackBar . Visible := false
            HeaderAlignTopSpinEdit . AnchorToNeighbour ( akTop , 6 , FlatHeadersButtons )
            HeaderAlignTopLabel . AnchorVerticalCenterTo ( HeaderAlignTopSpinEdit )
            UpdateHeaderAlignTopLabel

            HeaderAlignLeftSpinEdit . Visible := true
            HeaderAlignLeftTrackBar . Visible := false
            HeaderAlignLeftSpinEdit . AnchorToNeighbour ( akTop , 6 , HeaderAlignTopSpinEdit )
            HeaderAlignLeftLabel . AnchorVerticalCenterTo ( HeaderAlignLeftSpinEdit )
            UpdateHeaderAlignLeftLabel
        if adofSpinEdits in RemovedFlags then:
            DragThresholdSpinEdit . Visible := false
            DragThresholdTrackBar . Visible := true
            DragThresholdLabel . AnchorParallel ( akTop , 10 , Self )
            UpdateDragThresholdLabel

            DragDelaySpinEdit . Visible := false
            DragDelayTrackBar . Visible := true
            DragDelayLabel . AnchorToNeighbour ( akTop , 6 , DragThresholdTrackBar )
            UpdateDragDelayLabel

            SplitterWidthSpinEdit . Visible := false
            SplitterWidthTrackBar . Visible := true
            SplitterWidthLabel . AnchorToNeighbour ( akTop , 6 , DragDelayTrackBar )
            UpdateSplitterWidthLabel

            HeaderAlignTopSpinEdit . Visible := false
            HeaderAlignTopTrackBar . Visible := true
            HeaderAlignTopLabel . AnchorToNeighbour ( akTop , 6 , SplitterWidthTrackBar )
            UpdateHeaderAlignTopLabel

            HeaderAlignLeftSpinEdit . Visible := false
            HeaderAlignLeftTrackBar . Visible := true
            HeaderAlignLeftLabel . AnchorToNeighbour ( akTop , 6 , HeaderAlignTopTrackBar )
            UpdateHeaderAlignLeftLabel
        FlatHeadersButtons . Enabled := {$IF DEFINED(MSWINDOWS)} True {$ELSE} False {$ENDIF}
        UpdateHeaderOptions
    finally:
        EnableAlign

procedure TAnchorDockOptionsFrame . SetSettings ( AValue : TAnchorDockSettings ):
    if FSettings = AValue then:
        Exit
    FSettings := AValue
    if Settings <> nil then:
        LoadFromSettings ( Settings )

procedure TAnchorDockOptionsFrame . UpdateDragThresholdLabel:
    var
        s : String
    s := adrsDragThreshold
    if not ( adofSpinEdits in Flags ) then:
        s += ' (' + IntToStr ( DragThresholdTrackBar . Position ) + ')'
    DragThresholdLabel . Caption := s

procedure TAnchorDockOptionsFrame . UpdateDragDelayLabel:
    var
        s : String
    s := adrsDragDelay
    if not ( adofSpinEdits in Flags ) then:
        s += ' (' + IntToStr ( DragDelayTrackBar . Position * 50 ) + ')'
    DragDelayLabel . Caption := s

procedure TAnchorDockOptionsFrame . UpdateHeaderAlignTopLabel:
    var
        s : String
    s := adrsHeaderAlignTop
    if not ( adofSpinEdits in Flags ) then:
        s += ' (' + IntToStr ( HeaderAlignTopTrackBar . Position ) + ')'
    HeaderAlignTopLabel . Caption := s

procedure TAnchorDockOptionsFrame . UpdateHeaderAlignLeftLabel:
    var
        s : String
    s := adrsHeaderAlignLeft
    if not ( adofSpinEdits in Flags ) then:
        s += ' (' + IntToStr ( HeaderAlignLeftTrackBar . Position ) + ')'
    HeaderAlignLeftLabel . Caption := s

procedure TAnchorDockOptionsFrame . UpdateSplitterWidthLabel:
    var
        s : String
    s := adrsSplitterWidth
    if not ( adofSpinEdits in Flags ) then:
        s += ' (' + IntToStr ( SplitterWidthTrackBar . Position ) + ')'
    SplitterWidthLabel . Caption := s

procedure TAnchorDockOptionsFrame . UpdateHeaderOptions:
    var
        HasHeaders : Boolean
    HasHeaders := ShowHeaderCheckBox . Checked
    ShowHeaderCaptionCheckBox . Enabled := HasHeaders
    HideHeaderCaptionForFloatingCheckBox . Enabled := HasHeaders
    FlattenHeadersCheckBox . Enabled := HasHeaders
    FilledHeadersCheckBox . Enabled := HasHeaders
    HeaderStyleLabel . Enabled := HasHeaders
    HeaderStyleComboBox . Enabled := HasHeaders
    HighlightFocusedCheckBox . Enabled := HasHeaders
    DockSitesCanBeMinimized . Enabled := HasHeaders
    FlatHeadersButtons . Enabled := HasHeaders

constructor TAnchorDockOptionsFrame . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    Flags := DefaultAnchorDockOptionFlags

procedure TAnchorDockOptionsFrame . SaveToMaster:
    var
        CurSettings : TAnchorDockSettings
    CurSettings := TAnchorDockSettings . Create
    try:
        Master . SaveSettings ( CurSettings )
        SaveToSettings ( CurSettings )
        Master . LoadSettings ( CurSettings )
    finally:
        CurSettings . Free

procedure TAnchorDockOptionsFrame . LoadFromMaster:
    var
        CurSettings : TAnchorDockSettings
    CurSettings := TAnchorDockSettings . Create
    try:
        Master . SaveSettings ( CurSettings )
        LoadFromSettings ( CurSettings )
    finally:
        CurSettings . Free

procedure TAnchorDockOptionsFrame . SaveToSettings ( TheSettings : TAnchorDockSettings ):
    if adofSpinEdits in Flags then:
        TheSettings . DragTreshold := DragThresholdSpinEdit . Value
        TheSettings . DragDelay := DragDelaySpinEdit . Value
        TheSettings . HeaderAlignTop := HeaderAlignTopSpinEdit . Value
        TheSettings . HeaderAlignLeft := HeaderAlignLeftSpinEdit . Value
        TheSettings . SplitterWidth := SplitterWidthSpinEdit . Value
    else:
        TheSettings . DragTreshold := DragThresholdTrackBar . Position
        TheSettings . DragDelay := DragDelayTrackBar . Position * 50
        TheSettings . HeaderAlignTop := HeaderAlignTopTrackBar . Position
        TheSettings . HeaderAlignLeft := HeaderAlignLeftTrackBar . Position
        TheSettings . SplitterWidth := SplitterWidthTrackBar . Position
    TheSettings . DockSitesCanBeMinimized := DockSitesCanBeMinimized . Checked
    TheSettings . FlatHeadersButtons := FlatHeadersButtons . Checked
    TheSettings . FloatingWindowsOnTop := FloatingWindowsOnTop . Checked
    TheSettings . HeaderFilled := FilledHeadersCheckBox . Checked
    TheSettings . HeaderFlatten := FlattenHeadersCheckBox . Checked
    TheSettings . HeaderHighlightFocused := HighlightFocusedCheckBox . Checked
    TheSettings . HeaderStyle := DockMaster . HeaderStyleName2ADHeaderStyle . Data [ HeaderStyleComboBox . ItemIndex ] . StyleDesc . Name
    TheSettings . HideHeaderCaptionFloatingControl := HideHeaderCaptionForFloatingCheckBox . Checked
    TheSettings . MultiLinePages := MultiLinePagesCheckBox . Checked
    TheSettings . ScaleOnResize := ScaleOnResizeCheckBox . Checked
    TheSettings . ShowHeader := ShowHeaderCheckBox . Checked
    TheSettings . ShowHeaderCaption := ShowHeaderCaptionCheckBox . Checked
    TheSettings . SplitterResizeStyle := TResizeStyle ( SplitterResizeStyleComboBox . ItemIndex )

procedure TAnchorDockOptionsFrame . LoadFromSettings ( TheSettings : TAnchorDockSettings ):
    var
        StyleIndex , CurrentStyleIndex : Integer
        ResizeStyle : TResizeStyle
        sl : TStringList
    DragThresholdTrackBar . Hint := adrsAmountOfPixelTheMouseHasToDragBeforeDragStarts
    DragThresholdSpinEdit . Hint := DragThresholdTrackBar . Hint
    DragThresholdTrackBar . Position := TheSettings . DragTreshold
    DragThresholdSpinEdit . Value := TheSettings . DragTreshold
    UpdateDragThresholdLabel

    DragDelayTrackBar . Hint := adrsAmountOfMillisecondsBeforeDragStarts
    DragDelaySpinEdit . Hint := DragDelayTrackBar . Hint
    DragDelayTrackBar . Position := TheSettings . DragDelay div 50
    DragDelaySpinEdit . Value := TheSettings . DragDelay
    UpdateDragDelayLabel

    HeaderAlignTopTrackBar . Hint := adrsMoveHeaderToTopWhenWidthHeight100HeaderAlignTop
    HeaderAlignTopSpinEdit . Hint := HeaderAlignTopTrackBar . Hint
    HeaderAlignTopTrackBar . Position := TheSettings . HeaderAlignTop
    HeaderAlignTopSpinEdit . Value := TheSettings . HeaderAlignTop
    UpdateHeaderAlignTopLabel

    HeaderAlignLeftTrackBar . Hint := adrsMoveHeaderToLeftWhenWidthHeight100HeaderAlignLeft
    HeaderAlignLeftSpinEdit . Hint := HeaderAlignLeftTrackBar . Hint
    HeaderAlignLeftTrackBar . Position := TheSettings . HeaderAlignLeft
    HeaderAlignLeftSpinEdit . Value := TheSettings . HeaderAlignLeft
    UpdateHeaderAlignLeftLabel

    SplitterWidthTrackBar . Hint := adrsSplitterThickness
    SplitterWidthSpinEdit . Hint := SplitterWidthTrackBar . Hint
    SplitterWidthTrackBar . Position := TheSettings . SplitterWidth
    SplitterWidthSpinEdit . Value := TheSettings . SplitterWidth
    UpdateSplitterWidthLabel

    SplitterResizeStyleLabel . Caption := adrsSplitterResizeStyle

    SplitterResizeStyleComboBox . Clear
    for ResizeStyle := low ( ResizeStyle2Str ) to high ( ResizeStyle2Str ) do:
        SplitterResizeStyleComboBox . AddItem ( ResizeStyle2Str [ ResizeStyle ] , nil )
        if DockMaster . SplitterResizeStyle = ResizeStyle then:
            SplitterResizeStyleComboBox . ItemIndex := ord ( ResizeStyle )

    ScaleOnResizeCheckBox . Caption := adrsScaleOnResize
    ScaleOnResizeCheckBox . Hint := adrsScaleSubSitesWhenASiteIsResized
    ScaleOnResizeCheckBox . Checked := TheSettings . ScaleOnResize

    ShowHeaderCheckBox . Caption := adrsShowHeaders
    ShowHeaderCheckBox . Hint := adrsEachDockedWindowHasAHeaderThatAllowsDraggingHasACo
    ShowHeaderCheckBox . Checked := TheSettings . ShowHeader
    UpdateHeaderOptions

    ShowHeaderCaptionCheckBox . Caption := adrsShowHeaderCaptions
    ShowHeaderCaptionCheckBox . Hint := adrsShowCaptionsOfDockedControlsInTheHeader
    ShowHeaderCaptionCheckBox . Checked := TheSettings . ShowHeaderCaption

    HideHeaderCaptionForFloatingCheckBox . Caption := adrsNoCaptionsForFloatingSites
    HideHeaderCaptionForFloatingCheckBox . Hint := adrsHideHeaderCaptionsForSitesWithOnlyOneDockedControl
    HideHeaderCaptionForFloatingCheckBox . Checked := TheSettings . HideHeaderCaptionFloatingControl

    FlattenHeadersCheckBox . Checked := TheSettings . HeaderFlatten
    FlattenHeadersCheckBox . Caption := adrsFlattenHeaders
    FlattenHeadersCheckBox . Hint := adrsFlattenHeadersHint

    FilledHeadersCheckBox . Checked := TheSettings . HeaderFilled
    FilledHeadersCheckBox . Caption := adrsFilledHeaders
    FilledHeadersCheckBox . Hint := adrsFilledHeadersHint

    sl := TStringList . Create
    try:
        for StyleIndex := 0 to DockMaster . HeaderStyleName2ADHeaderStyle . Count - 1 do:
            sl . Add ( DockMaster . HeaderStyleName2ADHeaderStyle . Data [ StyleIndex ] . StyleDesc . Name )
            if DockMaster . HeaderStyleName2ADHeaderStyle . Data [ StyleIndex ] . StyleDesc . Name = TheSettings . HeaderStyle then:
                CurrentStyleIndex := StyleIndex
        HeaderStyleComboBox . Items . Assign ( sl )
    finally:
        sl . Free
    HeaderStyleLabel . Caption := adrsHeaderStyle
    HeaderStyleComboBox . ItemIndex := CurrentStyleIndex

    HighlightFocusedCheckBox . Checked := TheSettings . HeaderHighlightFocused
    HighlightFocusedCheckBox . Caption := adrsHighlightFocused
    HighlightFocusedCheckBox . Hint := adrsHighlightFocusedHint

    DockSitesCanBeMinimized . Checked := TheSettings . DockSitesCanBeMinimized
    DockSitesCanBeMinimized . Caption := adrsAllowDockSitesToBeMinimized
    DockSitesCanBeMinimized . Hint := adrsAllowDockSitesToBeMinimized

    FlatHeadersButtons . Checked := TheSettings . FlatHeadersButtons
    FlatHeadersButtons . Caption := adrsFlatHeadersButtons
    FlatHeadersButtons . Hint := adrsFlatHeadersButtonsHint

    MultiLinePagesCheckBox . Caption := adrsMultiLinePages
    MultiLinePagesCheckBox . Hint := adrsMultiLinePagesHint
    MultiLinePagesCheckBox . Checked := TheSettings . MultiLinePages

    FloatingWindowsOnTop . Caption := adrsFloatingWindowsOnTop
    FloatingWindowsOnTop . Hint := adrsFloatingWindowsOnTopHint
    FloatingWindowsOnTop . Checked := TheSettings . FloatingWindowsOnTop

end.
