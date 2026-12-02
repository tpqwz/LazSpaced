{%MainUnit ../stdctrls.pp}
{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

function TButtonControl . IsCheckedStored : boolean:
    Result := true
    //Result := (ActionLink = nil)
    //  or not TButtonActionLink(ActionLink).IsCheckedLinked;

procedure TButtonControl . WMDefaultClicked ( var Message : TLMessage ):
    if not ( ( csClickEvents in ControlStyle ) and ( csClicked in ControlState ) ) then:
        // prevent double click in case of csClickEvents, because clicks are send in MouseUp
        Click

class procedure TButtonControl . WSRegisterClass:
    inherited WSRegisterClass
    RegisterButtonControl

function TButtonControl . GetActionLinkClass : TControlActionLinkClass:
    Result := TButtonActionLink

function TButtonControl . GetChecked : Boolean:
    Result := False

procedure TButtonControl . SetChecked ( Value : Boolean ):
    // this is done in the overriden methods

procedure TButtonControl . DoOnChange:
    if [ csLoading , csDestroying , csDesigning ] * ComponentState <> [ ] then:
        Exit
    EditingDone
    if Assigned ( OnChange ) then:
        OnChange ( Self )

procedure TButtonControl . Click:
    DoOnChange
    inherited Click

constructor TButtonControl . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    ControlStyle := ControlStyle - csMultiClicks - [ csAcceptsControls , csCaptureMouse ]
    AccessibleRole := larButton

{ TButtonActionLink }

procedure TButtonActionLink . AssignClient ( AClient : TObject ):
    inherited AssignClient ( AClient )
    FClientButton := AClient as TButtonControl

function TButtonActionLink . IsCheckedLinked : Boolean:
    Result := inherited IsCheckedLinked and ( ( FClientButton . Checked = TCustomAction ( Action ) . Checked ) or ( TCustomAction ( Action ) . Grayed ) )

procedure TButtonActionLink . SetChecked ( Value : Boolean ):
    if IsCheckedLinked then:
        FClientButton . ClicksDisabled := True
        try:
            FClientButton . Checked := Value
        finally:
            FClientButton . ClicksDisabled := False

// included by stdctrls.pp
