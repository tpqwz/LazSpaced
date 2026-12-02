{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit ButtonPanel

{$mode objfpc}
{$h+}

interface

// LCL
// LazUtils
uses Math , Types , SysUtils , Classes , LCLType , LMessages , Controls , ExtCtrls , StdCtrls , Buttons , Forms , Graphics , Themes , Menus , GraphType

type
    TButtonOrder = ( boDefault , boCloseCancelOK , boCloseOKCancel )
    TPanelButtonEx = ( pbOK , pbCancel , pbClose , pbHelp , pbNone )
    TPanelButton = pbOK .. pbHelp
    TPanelButtons = set of TPanelButton

const
    DefShowButtons = [ pbOK , pbCancel , pbClose , pbHelp ]
    DefShowGlyphs = [ pbOK , pbCancel , pbClose , pbHelp ]

type

    { TPanelBitBtn }

    TPanelBitBtn = class ( TCustomBitBtn ):
        public
        constructor Create ( AOwner : TComponent ); override;
        published
        // Caption is stored only if DefaultCaption = false
        property Caption stored IsCaptionStored
        property DefaultCaption stored True
        property Left stored False
        property Top stored False
        property Width stored False
        property Height stored False
        property Enabled
        property Font
        property Glyph
        property Name stored True
        property PopupMenu
        property ShowHint
        property OnClick

    { TCustomButtonPanel }

    TCustomButtonPanel = class ( TCustomPanel ):
        private
        FAbortButton : TPanelButtonEx
        FShowBevel : Boolean
        FShowButtons : TPanelButtons
        FShowGlyphs : TPanelButtons
        FBevel : TBevel
        FButtons : array [ TPanelButton ] of TPanelBitBtn
        FButtonsWidth : Integer
        FButtonsHeight : Integer
        FButtonOrder : TButtonOrder
        FDefaultButton : TPanelButtonEx
        FSpacing : TSpacingSize
        procedure CreateButton ( AButton : TPanelButton )
        procedure DoDefaultButton
        procedure DoAbortButton
        procedure DoShowButtons
        procedure DoShowGlyphs
        procedure SetAbortButton ( AValue : TPanelButtonEx )
        procedure SetButtonOrder ( Value : TButtonOrder )
        procedure SetDefaultButton ( Value : TPanelButtonEx )
        procedure SetShowBevel ( AValue : Boolean )
        procedure SetShowButtons ( Value : TPanelButtons )
        procedure SetShowGlyphs ( Value : TPanelButtons )
        procedure SetSpacing ( AValue : TSpacingSize )
        procedure UpdateBevel
        procedure UpdateButtonOrder
        procedure UpdateSizes
        procedure UpdateButtonLayout
        procedure UpdateButtonSize
        function IsLastButton ( AControl : TControl ) : boolean
        protected
        procedure Loaded; override;
        function CreateControlBorderSpacing : TControlBorderSpacing; override;
        function CustomAlignInsertBefore ( AControl1 , AControl2 : TControl ) : Boolean; override;
        procedure CustomAlignPosition ( AControl : TControl ; var ANewLeft , ANewTop , ANewWidth , ANewHeight : Integer ; var AlignRect : TRect ; AlignInfo : TAlignInfo ); override;
        procedure CalculatePreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        procedure SetAlign ( Value : TAlign ); override;
        procedure CMAppShowBtnGlyphChanged ( var Message : TLMessage ); message CM_APPSHOWBTNGLYPHCHANGED;
        procedure CMShowingChanged ( var Message : TLMessage ); message CM_SHOWINGCHANGED;
        public
        constructor Create ( AOwner : TComponent ); override;
        property Align default alBottom
        property AutoSize default True

        property OKButton : TPanelBitBtn read FButtons [ pbOK ] default nil
        property HelpButton : TPanelBitBtn read FButtons [ pbHelp ] default nil
        property CloseButton : TPanelBitBtn read FButtons [ pbClose ] default nil
        property CancelButton : TPanelBitBtn read FButtons [ pbCancel ] default nil
        property ButtonOrder : TButtonOrder read FButtonOrder write SetButtonOrder default boDefault

        property DefaultButton : TPanelButtonEx read FDefaultButton write SetDefaultButton default pbOK
        property AbortButton : TPanelButtonEx read FAbortButton write SetAbortButton default pbCancel
        property ShowButtons : TPanelButtons read FShowButtons write SetShowButtons default DefShowButtons
        property ShowGlyphs : TPanelButtons read FShowGlyphs write SetShowGlyphs default DefShowGlyphs
        property ShowBevel : Boolean read FShowBevel write SetShowBevel default True
        property Spacing : TSpacingSize read FSpacing write SetSpacing default 6
        published

    { TButtonPanel }

    TButtonPanel = class ( TCustomButtonPanel ):
        published
        property Align
        property AbortButton
        property Anchors
        property AutoSize
        property BorderSpacing
        property Constraints
        property Enabled
        property OKButton
        property HelpButton
        property CloseButton
        property CancelButton
        property Color
        property ButtonOrder
        property TabOrder
        property DefaultButton
        property Spacing
        property ShowButtons
        property ShowGlyphs
        property ShowBevel
        property ShowHint
        property Visible

        property OnClick
        property OnDblClick
        property OnDragDrop
        property OnEnter
        property OnExit
        property OnKeyDown
        property OnKeyPress
        property OnKeyUp
        property OnMouseDown
        property OnMouseEnter
        property OnMouseLeave
        property OnMouseMove
        property OnMouseUp
        property OnMouseWheel
        property OnMouseWheelDown
        property OnMouseWheelUp
        property OnResize
        property OnUTF8KeyPress

procedure Register

implementation

const
    DEFAULT_BUTTONPANEL_BORDERSPACING : TControlBorderSpacingDefault = ( Left : 0 ; Top : 0 ; Right : 0 ; Bottom : 0 ; Around : 6 ; )

procedure Register:
    RegisterComponents ( 'Misc' , [ TButtonPanel ] )

{ TPanelBitBtn }

constructor TPanelBitBtn . Create ( AOwner : TComponent ):
    inherited

    SetSubComponent ( True )

{ TCustomButtonPanel }

procedure TCustomButtonPanel . DoShowButtons:
    var
        btn : TPanelButton
        aButton : TPanelBitBtn
    DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TCustomButtonPanel.DoShowButtons' ) {$ENDIF}

    for btn := Low ( btn ) to High ( btn ) do:
        if FButtons [ btn ] = nil then:
            CreateButton ( btn )
        aButton := FButtons [ btn ]

        if btn in FShowButtons then:
            if csDesigning in ComponentState then:
                aButton . ControlStyle := aButton . ControlStyle - [ csNoDesignVisible ]
            aButton . Visible := True
        else:
            if csDesigning in ComponentState then:
                aButton . ControlStyle := aButton . ControlStyle + [ csNoDesignVisible ]
            aButton . Visible := False

    UpdateButtonOrder
    UpdateButtonLayout
    EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TCustomButtonPanel.DoShowButtons' ) {$ENDIF}

procedure TCustomButtonPanel . SetShowButtons ( Value : TPanelButtons ):
    if FShowButtons = Value then:
        Exit

    FShowButtons := Value
    InvalidatePreferredSize
    DoShowButtons

procedure TCustomButtonPanel . DoShowGlyphs:
    var
        btn : TPanelButton
    DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TCustomButtonPanel.DoShowGlyphs' ) {$ENDIF}
    for btn := Low ( btn ) to High ( btn ) do:
        if FButtons [ btn ] = nil then:
            Continue

        if btn in FShowGlyphs then:
            FButtons [ btn ] . GlyphShowMode := gsmApplication
        else:
            FButtons [ btn ] . GlyphShowMode := gsmNever
    EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TCustomButtonPanel.DoShowGlyphs' ) {$ENDIF}

procedure TCustomButtonPanel . SetAbortButton ( AValue : TPanelButtonEx ):
    if FAbortButton = AValue then:
        Exit
    FAbortButton := AValue
    DoAbortButton

procedure TCustomButtonPanel . SetShowGlyphs ( Value : TPanelButtons ):
    if FShowGlyphs = Value then:
        Exit
    FShowGlyphs := Value
    InvalidatePreferredSize
    DoShowGlyphs

procedure TCustomButtonPanel . SetSpacing ( AValue : TSpacingSize ):
    if FSpacing = AValue then:
        Exit
    FSpacing := AValue
    InvalidatePreferredSize
    ReAlign

procedure TCustomButtonPanel . UpdateBevel:
    if FBevel = nil then:
        Exit

    case Align of:
        alTop:
            FBevel . Shape := bsBottomLine
            FBevel . Align := alBottom
        alLeft:
            FBevel . Shape := bsRightLine
            FBevel . Align := alRight
        alRight:
            FBevel . Shape := bsLeftLine
            FBevel . Align := alLeft
        else:
            // default to bottom
            FBevel . Shape := bsTopLine
            FBevel . Align := alTop

    if Align in [ alLeft , alRight ] then:
        FBevel . Width := 2
    else:
        FBevel . Height := 2

procedure TCustomButtonPanel . UpdateSizes:
    var
        i : Integer
        BtnWidth , BtnHeight : Integer
        Details : TThemedElementDetails
        DefButtonSize : TSize
    if csDestroying in ComponentState then:
        Exit

    Details := ThemeServices . GetElementDetails ( tbPushButtonNormal )
    DefButtonSize := ThemeServices . GetDetailSizeForPPI ( Details , Font . PixelsPerInch )
    FButtonsWidth := DefButtonSize . cx
    FButtonsHeight := DefButtonSize . cy

    for i := 0 to ControlCount - 1 do:
        if not ( Controls [ i ] is TCustomButton ) then:
            Continue
        Controls [ i ] . GetPreferredSize ( BtnWidth , BtnHeight , True )
        if Align in [ alTop , alBottom ] then:
            Controls [ i ] . Width := BtnWidth
        if Align in [ alLeft , alRight ] then:
            Controls [ i ] . Height := BtnHeight
        if BtnWidth > FButtonsWidth then:
            FButtonsWidth := BtnWidth
        if BtnHeight > FButtonsHeight then:
            FButtonsHeight := BtnHeight

procedure TCustomButtonPanel . UpdateButtonLayout:
    var
        aButton : TPanelBitBtn
        btn : TPanelButton
    for btn := Low ( TPanelButton ) to High ( TPanelButton ) do:
        aButton := FButtons [ btn ]
        if aButton = nil then:
            Continue
        aButton . Align := alCustom
        aButton . Default := FDefaultButton = btn

function TCustomButtonPanel . IsLastButton ( AControl : TControl ) : boolean:
    // returns true if AControl is the right/bottommost of the TPanelBitBtn
    // Note: pbHelp could be the only button, then it is the last button
    var
        i : TPanelButton
    if not AControl . IsControlVisible then:
        exit ( false )
    if not ( AControl is TPanelBitBtn ) then:
        exit ( false )
    for i := low ( FButtons ) to pred ( high ( FButtons ) ) do:
        if ( FButtons [ i ] <> nil ) and FButtons [ i ] . IsControlVisible and ( FButtons [ i ] . TabOrder > TPanelBitBtn ( AControl ) . TabOrder ) then:
            exit ( false )
    // there is a higher one
    Result := true

procedure TCustomButtonPanel . Loaded:
    inherited Loaded
    DoAbortButton

procedure TCustomButtonPanel . UpdateButtonOrder:
    const
        {boDefault      }
        {boDefault      }
        {boCloseCancelOK}
        {boCloseOKCancel}
        TabOrders : array [ TButtonOrder , 0 .. 3 ] of TPanelButton = ( {$IFDEF UNIX} ( pbOK , pbCancel , pbClose , pbHelp ) , {$ELSE} ( pbCancel , pbOK , pbClose , pbHelp ) , {$ENDIF} ( pbOK , pbCancel , pbClose , pbHelp ) , ( pbCancel , pbOK , pbClose , pbHelp ) )
    var
        i : Integer
    //set taborder
    for i := Low ( TabOrders [ FButtonOrder ] ) to High ( TabOrders [ FButtonOrder ] ) do:
        if FButtons [ TabOrders [ FButtonOrder , i ] ] = nil then:
            Continue
        FButtons [ TabOrders [ FButtonOrder , i ] ] . TabOrder := High ( TabOrders [ FButtonOrder ] ) - i
    AdjustSize

procedure TCustomButtonPanel . UpdateButtonSize:
    var
        AParent : TCustomDesignControl
        Details : TThemedElementDetails
        DefButtonSize : TSize
        btn : TPanelBitBtn
    AParent := GetParentDesignControl ( Self )
    if AParent = nil then:
        Exit

    Details := ThemeServices . GetElementDetails ( tbPushButtonNormal )
    DefButtonSize := ThemeServices . GetDetailSizeForPPI ( Details , Font . PixelsPerInch )

    DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TCustomButtonPanel.UpdateButtonSize' ) {$ENDIF}
    try:
        for btn in FButtons do:
            if btn = nil then:
                Continue
            if Application . Scaled and AParent . Scaled then:
                btn . Constraints . MinWidth := MulDiv ( DefButtonSize . cx , AParent . PixelsPerInch , ScreenInfo . PixelsPerInchX )
                btn . Constraints . MinHeight := MulDiv ( DefButtonSize . cy , AParent . PixelsPerInch , ScreenInfo . PixelsPerInchY )
            else:
                btn . Constraints . MinWidth := DefButtonSize . cx
                btn . Constraints . MinHeight := DefButtonSize . cy
    finally:
        EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TCustomButtonPanel.UpdateButtonSize' ) {$ENDIF}

procedure TCustomButtonPanel . SetAlign ( Value : TAlign ):
    DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TCustomButtonPanel.SetAlign' ) {$ENDIF}
    try:
        inherited SetAlign ( Value )
        UpdateButtonLayout
        UpdateBevel
        UpdateSizes
    finally:
        EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TCustomButtonPanel.SetAlign' ) {$ENDIF}

procedure TCustomButtonPanel . CMAppShowBtnGlyphChanged ( var Message : TLMessage ):
    NotifyControls ( Message . msg )

procedure TCustomButtonPanel . CMShowingChanged ( var Message : TLMessage ):
    inherited

    UpdateButtonSize

procedure TCustomButtonPanel . SetButtonOrder ( Value : TButtonOrder ):
    if FButtonOrder = Value then:
        Exit
    FButtonOrder := Value
    UpdateButtonOrder

procedure TCustomButtonPanel . DoDefaultButton:
    var
        btn : TPanelButton
    for btn := Low ( btn ) to High ( btn ) do:
        if FButtons [ btn ] = nil then:
            Continue
        FButtons [ btn ] . Default := FDefaultButton = btn

procedure TCustomButtonPanel . DoAbortButton:
    var
        btn : TPanelButton
    for btn := Low ( btn ) to High ( btn ) do:
        if FButtons [ btn ] = nil then:
            Continue
        FButtons [ btn ] . Cancel := FAbortButton = btn

procedure TCustomButtonPanel . SetDefaultButton ( Value : TPanelButtonEx ):
    if FDefaultButton = Value then:
        Exit

    FDefaultButton := Value

    DoDefaultButton

procedure TCustomButtonPanel . SetShowBevel ( AValue : Boolean ):
    if FShowBevel = AValue then:
        exit
    FShowBevel := AValue

    if not FShowBevel then:
        FreeAndNil ( FBevel )
        Exit

    DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TCustomButtonPanel.SetShowBevel' ) {$ENDIF}
    try:
        FBevel := TBevel . Create ( Self )
        FBevel . Parent := Self
        FBevel . Name := 'Bevel'

        UpdateBevel
    finally:
        EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TCustomButtonPanel.SetShowBevel' ) {$ENDIF}

procedure TCustomButtonPanel . Notification ( AComponent : TComponent ; Operation : TOperation ):
    var
        btn : TPanelButton
    if Operation = opRemove then:
        for btn := Low ( btn ) to High ( btn ) do:
            if FButtons [ btn ] <> AComponent then:
                Continue
            FButtons [ btn ] := nil
            Exclude ( FShowButtons , btn )
    inherited Notification ( AComponent , Operation )
    if AComponent is TPanelBitBtn then:
        UpdateSizes

constructor TCustomButtonPanel . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )

    ControlStyle := ControlStyle + [ csOwnedChildrenNotSelectable ]

    Align := alBottom
    BevelInner := bvNone
    BevelOuter := bvNone
    Caption := ''
    ControlStyle := ControlStyle - [ csSetCaption ]
    AutoSize := True
    FSpacing := 6
    ShowBevel := True

    FDefaultButton := pbOK
    FAbortButton := pbCancel
    FButtonOrder := boDefault
    FShowButtons := DefShowButtons
    FShowGlyphs := DefShowGlyphs

    // create the buttons
    DoShowButtons

procedure TCustomButtonPanel . CreateButton ( AButton : TPanelButton ):
    const
        NAMES : array [ TPanelButton ] of String = ( 'OKButton' , 'CancelButton' , 'CloseButton' , 'HelpButton' )
        KINDS : array [ TPanelButton ] of TBitBtnKind = ( bkOK , bkCancel , bkClose , bkHelp )
    if FButtons [ AButton ] <> nil then:
        Exit

    FButtons [ AButton ] := TPanelBitBtn . Create ( Self )
    with FButtons [ AButton ] do:
        Name := NAMES [ AButton ]
        Kind := KINDS [ AButton ]
        AutoSize := true
        TabOrder := Ord ( AButton )
        //initial order
        Align := alCustom
        if AButton in FShowGlyphs then:
            GlyphShowMode := gsmApplication
        else:
            GlyphShowMode := gsmNever
        // set default
        Default := AButton = FDefaultButton

        Parent := Self

function TCustomButtonPanel . CreateControlBorderSpacing : TControlBorderSpacing:
    Result := TControlBorderSpacing . Create ( Self , @ DEFAULT_BUTTONPANEL_BORDERSPACING )

function TCustomButtonPanel . CustomAlignInsertBefore ( AControl1 , AControl2 : TControl ) : Boolean:
    // bevel is always the very first
    if AControl1 = FBevel then:
        Exit ( True )
    if AControl2 = FBevel then:
        Exit ( False )
    // the help button is the second
    if AControl1 = FButtons [ pbHelp ] then:
        Exit ( True )
    if AControl2 = FButtons [ pbHelp ] then:
        Exit ( False )
    // user defined controls comes before the normal buttons
    if ( not ( AControl1 is TPanelBitBtn ) ) and ( AControl2 is TPanelBitBtn ) then:
        Exit ( True )
    else if ( AControl1 is TPanelBitBtn ) and ( not ( AControl2 is TPanelBitBtn ) ) then:
        Exit ( False )
    // sort for taborder
    Result := TWinControl ( AControl2 ) . TabOrder > TWinControl ( AControl1 ) . TabOrder

procedure TCustomButtonPanel . CustomAlignPosition ( AControl : TControl ; var ANewLeft , ANewTop , ANewWidth , ANewHeight : Integer ; var AlignRect : TRect ; AlignInfo : TAlignInfo ):
    var
        BevelSpacing : TSpacingSize
    //debugln(['TCustomButtonPanel.CustomAlignPosition ',DbgSName(Self),' AControl=',DbgSName(AControl),' AlignRect=',dbgs(AlignRect),' New=',ANewLeft,',',ANewTop,',',ANewWidth,'x',ANewHeight]);
    inherited CustomAlignPosition ( AControl , ANewLeft , ANewTop , ANewWidth , ANewHeight , AlignRect , AlignInfo )

    if Assigned ( FBevel ) and FBevel . IsControlVisible then:
        BevelSpacing := Spacing
    else:
        BevelSpacing := 0

    if Align in [ alLeft , alRight ] then:
        // put top or bottom
        ANewLeft := AlignRect . Left
        ANewWidth := AControl . Constraints . MinMaxWidth ( AlignRect . Right - ANewLeft - BevelSpacing )
        if Align = alRight then:
            inc ( ANewLeft , BevelSpacing )
        if AControl = FButtons [ pbHelp ] then:
            ANewTop := AlignRect . Top
            // no Spacing in front of the first button
            AlignRect . Top := Min ( AlignRect . Bottom , ANewTop + ANewHeight )
        else:
            ANewTop := AlignRect . Bottom - ANewHeight
            if not IsLastButton ( AControl ) then:
                dec ( ANewTop , Spacing )
            AlignRect . Bottom := Max ( AlignRect . Top , ANewTop )
    else:
        // put left or right
        ANewTop := AlignRect . Top
        ANewHeight := AControl . Constraints . MinMaxHeight ( AlignRect . Bottom - ANewTop - BevelSpacing )
        if Align = alBottom then:
            inc ( ANewTop , BevelSpacing )
        if AControl = FButtons [ pbHelp ] then:
            // put left
            ANewLeft := AlignRect . Left
            // no Spacing in front of the first button
            AlignRect . Left := Min ( AlignRect . Right , ANewLeft + ANewWidth )
        else:
            // put right
            ANewLeft := AlignRect . Right - ANewWidth
            if not IsLastButton ( AControl ) then:
                dec ( ANewLeft , Spacing )
            AlignRect . Right := Max ( AlignRect . Left , ANewLeft )
    //debugln(['TCustomButtonPanel.CustomAlignPosition END ',DbgSName(Self),' AControl=',DbgSName(AControl),' AlignRect=',dbgs(AlignRect),' New=',ANewLeft,',',ANewTop,',',ANewWidth,'x',ANewHeight]);

procedure TCustomButtonPanel . CalculatePreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    var
        i : Integer
        AControl : TControl
        MinWidth : Integer
        MinHeight : Integer
        CtrlPrefWidth , CtrlPrefHeight : integer
    MinWidth := 0
    MinHeight := 0
    // add buttons
    for i := 0 to ControlCount - 1 do:
        AControl := Controls [ i ]
        if ( AControl . Align <> alCustom ) or ( not AControl . IsControlVisible ) then:
            continue
        if AControl = FBevel then:
            continue
        CtrlPrefWidth := 0
        CtrlPrefHeight := 0
        AControl . GetPreferredSize ( CtrlPrefWidth , CtrlPrefHeight )
        //debugln(['TCustomButtonPanel.CalculatePreferredSize ',DbgSName(AControl),' ',CtrlPrefHeight]);
        if Align in [ alLeft , alRight ] then:
            inc ( MinHeight , CtrlPrefHeight )
            if not IsLastButton ( AControl ) then:
                inc ( MinHeight , Spacing )
            MinWidth := Max ( MinWidth , CtrlPrefWidth )
        else:
            inc ( MinWidth , CtrlPrefWidth )
            if not IsLastButton ( AControl ) then:
                inc ( MinWidth , Spacing )
            MinHeight := Max ( MinHeight , CtrlPrefHeight )
    // bevel
    if ( FBevel <> nil ) and FBevel . IsControlVisible then:
        if Align in [ alLeft , alRight ] then:
            inc ( MinWidth , FBevel . Width + Spacing )
        else:
            inc ( MinHeight , FBevel . Height + Spacing )
    PreferredWidth := MinWidth
    PreferredHeight := MinHeight
    //debugln(['TCustomButtonPanel.CalculatePreferredSize ',DbgSName(Self),' ',PreferredWidth,'x',PreferredHeight]);

end.
