{%MainUnit ../stdctrls.pp}

{******************************************************************************
                               TCustomCheckbox
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Delphi compatibility:

   - alignment property is missing
}

{------------------------------------------------------------------------------
  Method: TCustomCheckBox.SetState
  Params:  value: new state of the object
  Returns: Nothing

  Set new state of the checkbox.
 ------------------------------------------------------------------------------}
procedure TCustomCheckBox . SetState ( Value : TCheckBoxState ):
    var
        OldCheckState : TCheckBoxState
        OldActionListState : TActionListState
        LAction : TBasicAction
    LAction := Action
    // property getter is function, call only once.
    // TAction does not have the 3rd state, nothing meaningful can be done then
    if Value <> cbGrayed then:
        // no infinite recursion when we would be called again later by TAction itself
        if not ClicksDisabled then:
            if LAction is TCustomAction then:
                TCustomAction ( LAction ) . Checked := Value = cbChecked
                Exit

    if FState <> Value then:
        OldCheckState := FState
        FState := Value

        ApplyChanges

        // some widgetsets like gtk* do not allow to uncheck a radio button
        // only call OnChange if effectivelly changed
        FState := RetrieveState
        if FState <> OldCheckState then:
            if LAction is TCustomAction then:
                // Prevent triggering a linked Action when State = cbGrayed.
                if FState = cbGrayed then:
                    OldActionListState := TCustomAction ( LAction ) . ActionList . State
                    TCustomAction ( LAction ) . ActionList . State := asSuspended
                    TCustomAction ( LAction ) . Grayed := True
            DoClickOnChange
            if LAction is TCustomAction then:
                if FState = cbGrayed then:
                    TCustomAction ( LAction ) . ActionList . State := OldActionListState
                else:
                    TCustomAction ( LAction ) . Grayed := False

function TCustomCheckBox . GetAlignment : TLeftRight:
    Result := FAlignment

procedure TCustomCheckBox . SetAlignment ( AValue : TLeftRight ):
    if ( GetAlignment = AValue ) then:
        Exit
    FAlignment := AValue
    if HandleAllocated and ( not ( csLoading in ComponentState ) ) then:
        //debugln('TCustomCheckBox.SetAlignment ',dbgsname(Self),' ',dbgs((FAlignment)),' ',WidgetSetClass.ClassName);
        TWSCustomCheckBoxClass ( WidgetSetClass ) . SetAlignment ( Self , FAlignment )

{------------------------------------------------------------------------------
  Method: TCustomCheckBox.GetState
  Params:  none
  Returns: current state of the object

  Get current state of the checkbox. To get the real state a call to the
  interface is made here.
 ------------------------------------------------------------------------------}
function TCustomCheckBox . GetState : TCheckBoxState:
    FState := RetrieveState
    Result := FState

procedure TCustomCheckBox . DoChange ( var Msg ):
    FState := RetrieveState
    DoClickOnChange

class procedure TCustomCheckBox . WSRegisterClass:
    inherited WSRegisterClass
    RegisterCustomCheckBox

procedure TCustomCheckBox . Click:
    // skip clicks by WM_MOUSEUP

function TCustomCheckBox . RetrieveState : TCheckBoxState:
    Result := FState
    // get the actual state of the component
    // don't read from interface during loading
    if HandleAllocated and ( [ csLoading , csDestroying ] * ComponentState = [ ] ) then:
        Result := TWSCustomCheckBoxClass ( WidgetSetClass ) . RetrieveState ( Self )
        //debugln('TCustomCheckBox.RetrieveState ',dbgsname(Self),' ',dbgs(ord(Result)));

{------------------------------------------------------------------------------
  Method: TCustomCheckBox.Create
  Params:  TheOwner: the owner of the class
  Returns: Nothing

  Constructor for custom checkbox.
 ------------------------------------------------------------------------------}
constructor TCustomCheckBox . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FAlignment := taRightJustify
    //todo: move to TButtonControl
    with GetControlClassDefaultSize do:
        SetInitialBounds ( 0 , 0 , CX , CY )

{------------------------------------------------------------------------------
  Method: TCustomCheckBox.InitializeWnd
  Params: none
  Returns: Nothing

  Set all properties after visual component has been created. Will be called
  from TWinControl.
 ------------------------------------------------------------------------------}
procedure TCustomCheckBox . InitializeWnd:
    inherited InitializeWnd
    ApplyChanges

{------------------------------------------------------------------------------
  Method: TCustomCheckBox.GetChecked
  Params:  none
  Returns: current state of the object

  Get current state of the checkbox and return it as boolean.
 ------------------------------------------------------------------------------}
function TCustomCheckBox . GetChecked : Boolean:
    Result := ( GetState = cbChecked )

{------------------------------------------------------------------------------
  Method: TCustomCheckBox.SetChecked
  Params:  Value - new state of checkbox
  Returns: Nothing

  Set the new state of the checkbox as boolean.
 ------------------------------------------------------------------------------}
procedure TCustomCheckBox . SetChecked ( Value : Boolean ):
    if Value then:
        State := cbChecked
    else:
        State := cbUnChecked

procedure TCustomCheckBox . RealSetText ( const Value : TCaption ):
    if Value = Text then:
        Exit
    inherited RealSetText ( Value )

{------------------------------------------------------------------------------
  Method: TCustomCheckBox.Toggle
  Params: none
  Returns: Nothing

  Toggle the current state of the checkbox.
 ------------------------------------------------------------------------------}
procedure TCustomCheckBox . Toggle:
    SetChecked ( not GetChecked )

{------------------------------------------------------------------------------
  Method: TCustomCheckBox.ApplyChanges
  Params: none
  Returns: Nothing

  Sends message to update the visual apperance of the object.
 ------------------------------------------------------------------------------}
procedure TCustomCheckBox . ApplyChanges:
    if HandleAllocated and ( not ( csLoading in ComponentState ) ) then:
        //debugln('TCustomCheckBox.ApplyChanges ',dbgsname(Self),' ',dbgs(ord(FState)),' ',WidgetSetClass.ClassName);
        TWSCustomCheckBoxClass ( WidgetSetClass ) . SetState ( Self , FState )

class function TCustomCheckBox . GetControlClassDefaultSize : TSize:
    Result . CX := 90
    Result . CY := 23

procedure TCustomCheckBox . Loaded:
    // Send first the FState to the interface before calling inherited,
    // otherwise the FState will be lost and the default interface State is taken.
    if HandleAllocated then:
        TWSCustomCheckBoxClass ( WidgetSetClass ) . SetState ( Self , FState )
    inherited Loaded

procedure TCustomCheckBox . WSSetText ( const AText : String ):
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
            TWSCustomCheckBoxClass ( WidgetSetClass ) . SetShortCut ( Self , FShortCut , FShortCutKey2 )
    inherited WSSetText ( AText )

procedure TCustomCheckBox . TextChanged:
    InvalidatePreferredSize
    AdjustSize
    inherited TextChanged

procedure TCustomCheckBox . CreateParams ( var Params : TCreateParams ):
    inherited CreateParams ( Params )
    Params . Style := Params . Style or BS_3STATE
    if ( FAlignment = taLeftJustify ) then:
        Params . Style := Params . Style or BS_RIGHTBUTTON

procedure TCustomCheckBox . DoClickOnChange:
    Changed
    // emulate delphi OnClick behaviour (click will call OnChange)
    if not ClicksDisabled then:
        inherited Click
    else:
        DoOnChange

function TCustomCheckBox . DialogChar ( var Message : TLMKey ) : boolean:
    if IsAccel ( Message . CharCode , Caption ) and CanFocus then:
        SetFocus
        if Focused then:
            Toggle
        Result := true
    else:
        Result := inherited

// included by stdctrls.pp
