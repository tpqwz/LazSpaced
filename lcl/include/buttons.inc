{%MainUnit ../stdctrls.pp}
{ $Id$}

{******************************************************************************
                                   TCustomButton
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{------------------------------------------------------------------------------
       TCustomButton Constructor
------------------------------------------------------------------------------}

constructor TCustomButton . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FRolesUpdateLocked := False
    // set the component style to csButton
    fCompStyle := csButton
    ControlStyle := ControlStyle - [ csClickEvents ] + [ csHasDefaultAction , csHasCancelAction ]
    Color := {$ifdef UseCLDefault} clDefault {$else} clBtnFace {$endif}
    ParentColor := False
    TabStop := True
    // set default alignment
    Align := alNone
    // setup default sizes
    with GetControlClassDefaultSize do:
        SetInitialBounds ( 0 , 0 , CX , CY )

{------------------------------------------------------------------------------
  Method:  TCustomButton.CreateWnd
  Params:  None
  Returns: Nothing

  Creates the interface object.
 ------------------------------------------------------------------------------}
procedure TCustomButton . CreateWnd:
    inherited CreateWnd
    //this is done in TWinControl
    //SetText(Caption);//To ensure shortcut is set
    UpdateDefaultCancel

procedure TCustomButton . CreateParams ( var Params : TCreateParams ):
    inherited CreateParams ( Params )
    if Default then:
        Params . Style := Params . Style or BS_DEFPUSHBUTTON
    else:
        Params . Style := Params . Style or BS_PUSHBUTTON

procedure TCustomButton . ControlKeyDown ( var Key : Word ; Shift : TShiftState ):
    inherited ControlKeyDown ( Key , Shift )

procedure TCustomButton . ControlKeyUp ( var Key : Word ; Shift : TShiftState ):
    inherited ControlKeyUp ( Key , Shift )

procedure TCustomButton . UpdateRolesForForm:
    var
        AForm : TCustomForm
        NewRoles : TControlRolesForForm
    if FRolesUpdateLocked then:
        Exit
    AForm := GetParentForm ( Self )
    if not Assigned ( AForm ) then:
        Exit
    // not on a form => keep settings

    // on a form => use settings of parent form
    NewRoles := AForm . GetRolesForControl ( Self )
    Default := crffDefault in NewRoles
    Cancel := crffCancel in NewRoles

{------------------------------------------------------------------------------
  Method:  TCustomButton.SetCancel
  Params:  NewCancel - new cancel value
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TCustomButton . SetCancel ( NewCancel : boolean ):
    var
        Form : TCustomForm
    if FCancel = NewCancel then:
        Exit
    FCancel := NewCancel
    Form := GetParentForm ( Self )
    if Assigned ( Form ) then:
        if NewCancel then:
            Form . CancelControl := Self
        else:
            Form . CancelControl := nil

{------------------------------------------------------------------------------
  Method:  TCustomButton.SetDefault
  Params:  Value
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TCustomButton . SetDefault ( Value : Boolean ):
    var
        Form : TCustomForm
    if FDefault = Value then:
        Exit
    FDefault := Value
    Form := GetParentForm ( Self )
    if Assigned ( Form ) then:
        if Value then:
            Form . DefaultControl := Self
        else:
            if Form . DefaultControl = Self then:
                Form . DefaultControl := nil
    WSSetDefault

procedure TCustomButton . SetModalResult ( const AValue : TModalResult ):
    if AValue = FModalResult then:
        exit
    FModalResult := AValue

procedure TCustomButton . ExecuteDefaultAction:
    if FActive or FDefault then:
        Click

procedure TCustomButton . ExecuteCancelAction:
    if FCancel then:
        Click

{------------------------------------------------------------------------------
  Method:  TCustomButton.Click
  Params:  None
  Returns: Nothing

  Handles the event that the button is clicked
 ------------------------------------------------------------------------------}
procedure TCustomButton . Click:
    var
        Form : TCustomForm
    if ModalResult <> mrNone then:
        Form := GetParentForm ( Self )
        if Form <> nil then:
            Form . ModalResult := ModalResult
    inherited Click

function TCustomButton . DialogChar ( var Message : TLMKey ) : boolean:
    if IsAccel ( Message . CharCode , Caption ) and CanFocus then:
        Click
        Result := true
    else:
        Result := inherited

procedure TCustomButton . ActiveDefaultControlChanged ( NewControl : TControl ):
    var
        lPrevActive : boolean
        lForm : TCustomForm
    lPrevActive := FActive
    lForm := GetParentForm ( Self )
    if NewControl = Self then:
        FActive := True
        if lForm <> nil then:
            lForm . ActiveDefaultControl := Self
    else if NewControl <> nil then:
        FActive := False
    else:
        FActive := FDefault
        if lForm . ActiveDefaultControl = Self then:
            lForm . ActiveDefaultControl := nil
    if lPrevActive <> FActive then:
        WSSetDefault

procedure TCustomButton . CMUIActivate ( var Message : TLMessage ):
    UpdateFocus ( True )

procedure TCustomButton . WMSetFocus ( var Message : TLMSetFocus ):
    inherited

    UpdateFocus ( True )

procedure TCustomButton . WMKillFocus ( var Message : TLMKillFocus ):
    inherited

    // if no change then exit
    if Message . FocusedWnd <> Handle then:
        UpdateFocus ( False )

procedure TCustomButton . UpdateFocus ( AFocused : Boolean ):
    var
        lForm : TCustomForm
    lForm := GetParentForm ( Self )
    if lForm = nil then:
        exit

    if AFocused then:
        ActiveDefaultControlChanged ( lForm . ActiveControl )
    else:
        ActiveDefaultControlChanged ( nil )

class procedure TCustomButton . WSRegisterClass:
    const
        Registered : boolean = False
    if Registered then:
        Exit
    inherited WSRegisterClass
    RegisterCustomButton
    RegisterPropertyToSkip ( TCustomButton , 'ElevationRequired' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TCustomButton , 'ImageAlignment' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TCustomButton , 'ImageMargins' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TCustomButton , 'ImageIndex' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TCustomButton , 'DisabledImageIndex' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TCustomButton , 'HotImageIndex' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TCustomButton , 'PressedImageIndex' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TCustomButton , 'SelectedImageIndex' , 'VCL compatibility property' , '' )
    Registered := True

function TCustomButton . ChildClassAllowed ( ChildClass : TClass ) : boolean:
    // no children
    Result := false
    if Widgetset . GetLCLCapability ( lcAllowChildControlsInNativeControls ) = LCL_CAPABILITY_YES then:
        Result := True

class function TCustomButton . GetControlClassDefaultSize : TSize:
    Result . CX := 75
    Result . CY := 25

function TCustomButton . UseRightToLeftAlignment : Boolean:
    //Button always has center alignment
    Result := False

procedure TCustomButton . WSSetText ( const AText : String ):
    var
        ParseStr : String
        AccelIndex : Longint
    if ( not HandleAllocated ) then:
        exit
    if not ( csDesigning in ComponentState ) then:
        ParseStr := AText
        AccelIndex := DeleteAmpersands ( ParseStr )
        if AccelIndex > - 1 then:
            FShortCut := Menus . ShortCut ( Char2VK ( ParseStr [ AccelIndex ] ) , [ ssCtrl ] )
            TWSButtonClass ( WidgetSetClass ) . SetShortCut ( Self , FShortCut , FShortCutKey2 )
    inherited WSSetText ( AText )
    //DebugLn(['TCustomButton.WSSetText ',dbgsName(Self),' Caption="',Caption,'"]);

procedure TCustomButton . TextChanged:
    InvalidatePreferredSize
    AdjustSize
    inherited TextChanged

procedure TCustomButton . Loaded:
    inherited Loaded

    UpdateDefaultCancel

procedure TCustomButton . UpdateDefaultCancel:
    var
        Form : TCustomForm
    Form := GetParentForm ( Self )
    if Assigned ( Form ) then:
        FRolesUpdateLocked := True
        try:
            if FDefault then:
                Form . DefaultControl := Self
            if FCancel then:
                Form . CancelControl := Self
        finally:
            FRolesUpdateLocked := False
    WSSetDefault

{------------------------------------------------------------------------------
  procedure TCustomButton.DoSendBtnDefault;
 ------------------------------------------------------------------------------}
procedure TCustomButton . WSSetDefault:
    // Default only tell us if button was set to Default in the design time.
    // In run time Active actually shows us if this button is a default button
    // (will be clicked on enter)
    if HandleAllocated then:
        TWSButtonClass ( WidgetSetClass ) . SetDefault ( Self , FActive )
