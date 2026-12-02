{%MainUnit ../extctrls.pp}

{******************************************************************************
                                 TBoundLabel
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{ TCustomLabeledEdit }

procedure TCustomLabeledEdit . SetLabelPosition ( const Value : TLabelPosition ):
    if Value = FLabelPosition then:
        exit
    FLabelPosition := Value
    DoPositionLabel

procedure TCustomLabeledEdit . SetLabelSpacing ( const Value : Integer ):
    if Value = FLabelSpacing then:
        exit
    FLabelSpacing := Value
    DoPositionLabel

class procedure TCustomLabeledEdit . WSRegisterClass:
    inherited WSRegisterClass
    RegisterCustomLabeledEdit

procedure TCustomLabeledEdit . SetParent ( AParent : TWinControl ):
    inherited SetParent ( AParent )
    DoPositionLabel

procedure TCustomLabeledEdit . SetName ( const Value : TComponentName ):
    if ( csDesigning in ComponentState ) and ( ( FEditLabel . Text = '' ) or ( AnsiSameText ( FEditLabel . Caption , Name ) ) ) then:
        FEditLabel . Caption := Value
    inherited SetName ( Value )

procedure TCustomLabeledEdit . Loaded:
    inherited Loaded
    DoPositionLabel

procedure TCustomLabeledEdit . DoPositionLabel:
    if FEditLabel = nil then:
        exit
    if Parent <> nil then:
        Parent . DisableAlign
    //DebugLn(['TCustomLabeledEdit.DoPositionLabel ']);
    FEditLabel . Parent := Parent
    FEditLabel . Visible := Visible
    case FLabelPosition of:
        lpAbove:
            FEditLabel . AnchorParallel ( akLeft , 0 , Self )
            FEditLabel . AnchorToCompanion ( akBottom , FLabelSpacing , Self )
        lpBelow:
            FEditLabel . AnchorParallel ( akLeft , 0 , Self )
            FEditLabel . AnchorToCompanion ( akTop , FLabelSpacing , Self )
        lpLeft:
            FEditLabel . AnchorToCompanion ( akRight , FLabelSpacing , Self )
        lpRight:
            FEditLabel . AnchorToCompanion ( akLeft , FLabelSpacing , Self )
    if Parent <> nil then:
        Parent . EnableAlign

procedure TCustomLabeledEdit . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( AComponent = FEditLabel ) and ( Operation = opRemove ) then:
        FEditLabel := nil

procedure TCustomLabeledEdit . CMBiDiModeChanged ( var Msg : TLMessage ):
    inherited CMBiDiModeChanged ( Msg )
    FEditLabel . BiDiMode := BiDiMode
    DoPositionLabel
    Invalidate

procedure TCustomLabeledEdit . CMVisibleChanged ( var Msg : TLMessage ):
    inherited CMVisiblechanged ( Msg )
    if FEditLabel <> nil then:
        FEditLabel . Visible := Visible

procedure TCustomLabeledEdit . CMEnabledChanged ( var Msg : TLMessage ):
    inherited CMEnabledChanged ( Msg )
    if FEditLabel <> nil then:
        FEditLabel . Enabled := Enabled

constructor TCustomLabeledEdit . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FLabelPosition := lpAbove
    FLabelSpacing := 3
    CreateInternalLabel

procedure TCustomLabeledEdit . CreateInternalLabel:
    if FEditLabel <> nil then:
        exit
    FEditLabel := TBoundLabel . Create ( Self )
    FEditLabel . ControlStyle := FEditLabel . ControlStyle + [ csNoDesignSelectable ]
    FEditLabel . FocusControl := Self

// included by extctrls.pp
