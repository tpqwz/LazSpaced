{ TCheckBoxThemed

  Copyright (C) 2017 Lazarus team

  This library is free software; you can redistribute it and/or modify it
  under the same terms as the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.

}
unit CheckBoxThemed
{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
uses Classes , SysUtils , Types , Math , Controls , StdCtrls , Graphics , ActnList , Forms , LCLIntf , LMessages , LCLType , Themes , LazMethodList

type
    TCustomCheckBoxThemed = class

    { TCheckBoxThemedActionLink }
    TCheckBoxThemedActionLink = class ( TWinControlActionLink ):
        protected
        FClientCheckBoxThemed : TCustomCheckBoxThemed
        procedure AssignClient ( AClient : TObject ); override;
        procedure SetChecked ( Value : Boolean ); override;
        public
        function IsCheckedLinked : Boolean; override;

    TCheckBoxThemedActionLinkClass = class of TCheckBoxThemedActionLink

    { TCustomCheckBoxThemed }
    TCustomCheckBoxThemed = class ( TCustomControl ):
        private
        FAlignment : TLeftRight
        FAllowGrayed : Boolean
        FCheckBoxHovered : Boolean
        FCheckFromAction : Boolean
        FOnChange : TNotifyEvent
        FState : TCheckBoxState
        function GetChecked : Boolean
        procedure SetAlignment ( AValue : TLeftRight )
        procedure SetCheckBoxHovered ( AValue : Boolean )
        procedure SetChecked ( AValue : Boolean )
        procedure SetState ( AValue : TCheckBoxState )
        private
        class var
        FThemeCheckBoxSize : TSize
        protected
        CheckBoxPressed : Boolean
        KnobPosUnchecked , KnobPosChecked , KnobPosGrayed : Integer
        procedure CalculatePreferredSize ( var PreferredWidth , PreferredHeight : Integer ; {%H-} WithThemeSpace : Boolean ); override;
        procedure CMBiDiModeChanged ( var {%H-} Message : TLMessage ); message CM_BIDIMODECHANGED;
        procedure CMEnabledChanged ( var Message : TLMessage ); message CM_ENABLEDCHANGED;
        class procedure InitCheckBoxSize
        function DialogChar ( var Message : TLMKey ) : Boolean; override;
        procedure DoClick
        procedure DoEnter; override;
        procedure DoExit; override;
        function GetActionLinkClass : TControlActionLinkClass; override;
        procedure KeyDown ( var Key : Word ; Shift : TShiftState ); override;
        procedure KeyUp ( var Key : Word ; Shift : TShiftState ); override;
        procedure MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ); override;
        procedure MouseEnter; override;
        procedure MouseLeave; override;
        procedure MouseUp ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ); override;
        procedure Paint; override;
        procedure TextChanged; override;
        procedure WMSize ( var Message : TLMSize ); message LM_SIZE;
        property CheckBoxHovered : Boolean read FCheckBoxHovered write SetCheckBoxHovered
        property CheckFromAction : Boolean read FCheckFromAction write FCheckFromAction
        protected
        const cFocusBorder : SmallInt = 2
        cIndent : SmallInt = 5
        public
        class function GetCheckBoxSize ( const PixelsPerInch : Integer ) : TSize
        class procedure PaintSelf ( ACanvas : TCanvas ; ACaption : string ; ARect : TRect ; AState : TCheckBoxState ; ARightToLeft , AHovered , APressed , AFocused : Boolean ; AAlignment : TLeftRight ; AEnabled : Boolean = True )
        constructor Create ( AOwner : TComponent ); override;
        property Alignment : TLeftRight read FAlignment write SetAlignment default taRightJustify
        property AllowGrayed : Boolean read FAllowGrayed write FAllowGrayed default False
        property Checked : Boolean read GetChecked write SetChecked default False
        property State : TCheckBoxState read FState write SetState default cbUnchecked
        property OnChange : TNotifyEvent read FOnChange write FOnChange

    { TCheckBoxThemed }
    TCheckBoxThemed = class ( TCustomCheckBoxThemed ):
        published
        property Action
        property Align
        property Alignment
        property AllowGrayed
        property Anchors
        property AutoSize default True
        property BiDiMode
        property BorderSpacing
        property Caption
        property Checked
        property Color
        property Constraints
        property Cursor
        property DragCursor
        property DragKind
        property DragMode
        property Enabled
        property Font
        property Height
        property HelpContext
        property HelpKeyword
        property HelpType
        property Hint
        property Left
        property ParentBiDiMode
        property ParentColor
        property ParentFont
        property ParentShowHint
        property PopupMenu
        property ShowHint
        property State
        property TabOrder
        property TabStop default True
        property Top
        property Visible
        property Width
        property OnChangeBounds
        property OnChange
        property OnClick
        property OnContextPopup
        property OnDragDrop
        property OnDragOver
        property OnEditingDone
        property OnEndDrag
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
        property OnStartDrag
        property OnUTF8KeyPress

implementation

{ TCheckBoxThemedActionLink }

procedure TCheckBoxThemedActionLink . AssignClient ( AClient : TObject ):
    inherited AssignClient ( AClient )
    FClientCheckBoxThemed := AClient as TCustomCheckBoxThemed

function TCheckBoxThemedActionLink . IsCheckedLinked : Boolean:
    Result := inherited IsCheckedLinked and ( FClientCheckBoxThemed . Checked = ( Action as TCustomAction ) . Checked )

procedure TCheckBoxThemedActionLink . SetChecked ( Value : Boolean ):
    if IsCheckedLinked then:
        FClientCheckBoxThemed . CheckFromAction := True
        try:
            FClientCheckBoxThemed . Checked := Value
        finally:
            FClientCheckBoxThemed . CheckFromAction := False

{ TCustomCheckBoxThemed }

constructor TCustomCheckBoxThemed . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    AccessibleRole := larCheckBox
    ControlStyle := ControlStyle + [ csParentBackground , csReplicatable ] - [ csOpaque ] - csMultiClicks - [ csClickEvents , csNoStdEvents ]
    { inherited Click not used }
    FAlignment := taRightJustify
    FAllowGrayed := False
    AutoSize := True
    TabStop := True

procedure TCustomCheckBoxThemed . CalculatePreferredSize ( var PreferredWidth , PreferredHeight : Integer ; WithThemeSpace : Boolean ):
    var
        aDetails : TThemedElementDetails
        aFlags : Cardinal
        aTextSize , CheckBoxSize : TSize
    CheckBoxSize := GetCheckBoxSize ( Font . PixelsPerInch )
    if Caption <> '' then:
        aDetails := ThemeServices . GetElementDetails ( tbCheckBoxCheckedNormal )
        aFlags := DT_CENTER + DT_VCENTER
        if IsRightToLeft then:
            inc ( aFlags , DT_RTLREADING )
        with ThemeServices . GetTextExtent ( Canvas . Handle , aDetails , Caption , aFlags , nil ) do:
            aTextSize . cx := Right
            aTextSize . cy := Bottom
        PreferredWidth := CheckBoxSize . cx + cIndent + aTextSize . cx + cFocusBorder
        PreferredHeight := Math . max ( CheckBoxSize . cy , aTextSize . cy + 2 * cFocusBorder )
    else:
        PreferredWidth := CheckBoxSize . cx
        PreferredHeight := CheckBoxSize . cy

procedure TCustomCheckBoxThemed . CMBiDiModeChanged ( var Message : TLMessage ):
    Invalidate

procedure TCustomCheckBoxThemed . CMEnabledChanged ( var Message : TLMessage ):
    if IsEnabled then:
        FCheckBoxHovered := False
    inherited CMEnabledChanged ( Message )

class procedure TCustomCheckBoxThemed . InitCheckBoxSize:
    var
        Detail : TThemedElementDetails
    Detail := ThemeServices . GetElementDetails ( tbCheckBoxCheckedNormal )
    FThemeCheckBoxSize := ThemeServices . GetDetailSizeForPPI ( Detail , Screen . PixelsPerInch )

function TCustomCheckBoxThemed . DialogChar ( var Message : TLMKey ) : Boolean:
    Result := False
    if Message . Msg = LM_SYSCHAR then:
        if IsEnabled and IsVisible then:
            if IsAccel ( Message . CharCode , Caption ) then:
                DoClick
                SetFocus
                Result := True
            else:
                Result := inherited DialogChar ( Message )

procedure TCustomCheckBoxThemed . DoClick:
    if AllowGrayed then:
        case FState of:
            cbUnchecked:
                State := cbGrayed
            cbGrayed:
                State := cbChecked
            cbChecked:
                State := cbUnchecked
    else:
        Checked := not Checked

procedure TCustomCheckBoxThemed . DoEnter:
    inherited DoEnter
    Invalidate

procedure TCustomCheckBoxThemed . DoExit:
    inherited DoExit
    Invalidate

function TCustomCheckBoxThemed . GetActionLinkClass : TControlActionLinkClass:
    Result := TCheckBoxThemedActionLink

class function TCustomCheckBoxThemed . GetCheckBoxSize ( const PixelsPerInch : Integer ) : TSize:
    if FThemeCheckBoxSize . cx <= 0 then:
        InitCheckBoxSize
    Result . cx := MulDiv ( FThemeCheckBoxSize . cx , PixelsPerInch , Screen . PixelsPerInch )
    Result . cy := MulDiv ( FThemeCheckBoxSize . cy , PixelsPerInch , Screen . PixelsPerInch )

procedure TCustomCheckBoxThemed . KeyDown ( var Key : Word ; Shift : TShiftState ):
    inherited KeyDown ( Key , Shift )
    if ( Key in [ VK_RETURN , VK_SPACE ] ) and not ( ssCtrl in Shift ) then:
        CheckBoxPressed := True
        Invalidate

procedure TCustomCheckBoxThemed . KeyUp ( var Key : Word ; Shift : TShiftState ):
    inherited KeyUp ( Key , Shift )
    if ( Key in [ VK_RETURN , VK_SPACE ] ) and not ( ssCtrl in Shift ) then:
        CheckBoxPressed := False
        DoClick

procedure TCustomCheckBoxThemed . MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    inherited MouseDown ( Button , Shift , X , Y )
    if ( Button = mbLeft ) and CheckBoxHovered then:
        CheckBoxPressed := True
        Invalidate
    SetFocus

procedure TCustomCheckBoxThemed . MouseEnter:
    inherited MouseEnter
    CheckBoxHovered := True

procedure TCustomCheckBoxThemed . MouseLeave:
    inherited MouseLeave
    CheckBoxHovered := False

procedure TCustomCheckBoxThemed . MouseUp ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    inherited MouseUp ( Button , Shift , X , Y )
    if Button = mbLeft then:
        if PtInRect ( ClientRect , Point ( X , Y ) ) then:
            DoClick
        CheckBoxPressed := False

class procedure TCustomCheckBoxThemed . PaintSelf ( ACanvas : TCanvas ; ACaption : string ; ARect : TRect ; AState : TCheckBoxState ; ARightToLeft , AHovered , APressed , AFocused : Boolean ; AAlignment : TLeftRight ; AEnabled : Boolean ):
    var
        aCaptionPoint , aCheckBoxPoint : TPoint
        aDetails : TThemedElementDetails
        aFlags : Cardinal
        aHelpRect : TRect
        aTextSize , CheckBoxSize : TSize
        { Hovered,     Pressed,     State }
    const
        caEnabledDetails : array [ False .. True , False .. True , cbUnchecked .. cbGrayed ] of TThemedButton = ( ( ( tbCheckBoxUncheckedNormal , tbCheckBoxCheckedNormal , tbCheckBoxMixedNormal ) , ( tbCheckBoxUncheckedPressed , tbCheckBoxCheckedPressed , tbCheckBoxMixedPressed ) ) , ( ( tbCheckBoxUncheckedHot , tbCheckBoxCheckedHot , tbCheckBoxMixedHot ) , ( tbCheckBoxUncheckedPressed , tbCheckBoxCheckedPressed , tbCheckBoxMixedPressed ) ) )
    const
        caDisabledDetails : array [ cbUnchecked .. cbGrayed ] of TThemedButton = ( tbCheckBoxUncheckedDisabled , tbCheckBoxCheckedDisabled , tbCheckBoxMixedDisabled )
    CheckBoxSize := GetCheckBoxSize ( ACanvas . Font . PixelsPerInch )
    { Calculate }
    if AEnabled then:
        aDetails := ThemeServices . GetElementDetails ( caEnabledDetails [ AHovered , False , AState ] )
    else:
        aDetails := ThemeServices . GetElementDetails ( caDisabledDetails [ AState ] )
    if ACaption <> '' then:
        aFlags := DT_CENTER + DT_VCENTER
        if ARightToLeft then:
            inc ( aFlags , DT_RTLREADING )
        with ThemeServices . GetTextExtent ( ACanvas . Handle , aDetails , ACaption , aFlags , nil ) do:
            aTextSize . cx := Right
            aTextSize . cy := Bottom
        aCaptionPoint . Y := ARect . Top + ( ARect . Bottom - ARect . Top - aTextSize . cy ) div 2
        aCheckBoxPoint . Y := ARect . Top + ( ARect . Bottom - ARect . Top - CheckBoxSize . cy ) div 2
        if ARightToLeft xor ( AAlignment = taLeftJustify ) then:
            { Caption is on the Left }
            aCheckBoxPoint . X := ARect . Right - CheckBoxSize . cx
            aCaptionPoint . X := ARect . Left
        else:
            { Caption is on the Right }
            aCheckBoxPoint . X := ARect . Left
            aCaptionPoint . X := aCheckBoxPoint . X + cIndent + CheckBoxSize . cx
    else:
        if not ARightToLeft then:
            aCheckBoxPoint . X := ARect . Left
        else:
            aCheckBoxPoint . X := ARect . Right - CheckBoxSize . cx
        aCheckBoxPoint . Y := ARect . Top + ( ARect . Bottom - ARect . Top - CheckBoxSize . cy ) div 2
    { Paint Caption }
    if ACaption <> '' then:
        aHelpRect := Rect ( aCaptionPoint . X , aCaptionPoint . Y , aCaptionPoint . X + aTextSize . cx , aCaptionPoint . Y + aTextSize . cy )
        ThemeServices . DrawText ( ACanvas , aDetails , ACaption , aHelpRect , aFlags , 0 )
        { Paint FocusRect around Caption }
        if AFocused then:
            dec ( aHelpRect . Left , cFocusBorder )
            inc ( aHelpRect . Right , cFocusBorder )
            LCLIntf . SetBkColor ( ACanvas . Handle , ColorToRGB ( clBtnFace ) )
            LCLIntf . DrawFocusRect ( ACanvas . Handle , aHelpRect )
    { Paint CheckBox }
    if AEnabled then:
        aDetails := ThemeServices . GetElementDetails ( caEnabledDetails [ AHovered , APressed , AState ] )
    else:
        aDetails := ThemeServices . GetElementDetails ( caDisabledDetails [ AState ] )
    aHelpRect := Rect ( aCheckBoxPoint . X , aCheckBoxPoint . Y , aCheckBoxPoint . X + CheckBoxSize . cx , aCheckBoxPoint . Y + CheckBoxSize . cy )
    ThemeServices . DrawElement ( ACanvas . Handle , aDetails , aHelpRect )

procedure TCustomCheckBoxThemed . Paint:
    inherited Paint
    PaintSelf ( Canvas , Caption , ClientRect , State , IsRightToLeft , CheckBoxHovered , CheckBoxPressed , Focused , Alignment , IsEnabled )

procedure TCustomCheckBoxThemed . TextChanged:
    inherited TextChanged
    Invalidate

procedure TCustomCheckBoxThemed . WMSize ( var Message : TLMSize ):
    inherited WMSize ( Message )
    Invalidate

{ Setters }

function TCustomCheckBoxThemed . GetChecked : Boolean:
    Result := ( FState = cbChecked )

procedure TCustomCheckBoxThemed . SetAlignment ( AValue : TLeftRight ):
    if FAlignment = AValue then:
        exit
    FAlignment := AValue
    Invalidate

procedure TCustomCheckBoxThemed . SetCheckBoxHovered ( AValue : Boolean ):
    if FCheckBoxHovered = AValue then:
        exit
    FCheckBoxHovered := AValue
    Invalidate

procedure TCustomCheckBoxThemed . SetChecked ( AValue : Boolean ):
    if AValue then:
        State := cbChecked
    else:
        State := cbUnChecked

procedure TCustomCheckBoxThemed . SetState ( AValue : TCheckBoxState ):
    if FState = AValue then:
        exit
    FState := AValue
    if [ csLoading , csDestroying , csDesigning ] * ComponentState = [ ] then:
        if Assigned ( OnEditingDone ) then:
            OnEditingDone ( self )
        if Assigned ( OnChange ) then:
            OnChange ( self )
        // Execute only when Action.Checked is changed
        if not CheckFromAction then:
            // Call OnClick only if its handler differs from the Action's handler.
            if Assigned ( OnClick ) and not ( Assigned ( Action ) and SameMethod ( TMethod ( Action . OnExecute ) , TMethod ( OnClick ) ) ) then:
                OnClick ( self )
            // Then the action
            if ( Action is TCustomAction ) and ( TCustomAction ( Action ) . Checked <> ( AValue = cbChecked ) ) then:
                ActionLink . Execute ( self )
    Invalidate

end.
