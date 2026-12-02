{%MainUnit ../controls.pp}

{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{ TControlActionLink }

procedure TControlActionLink . AssignClient ( AClient : TObject ):
    FClient := AClient as TControl

function TControlActionLink . DoShowHint ( var HintStr : string ) : Boolean:
    Result := True
    if Action is TCustomAction then:
        if TCustomAction ( Action ) . DoHint ( HintStr ) and Application . HintShortCuts and ( TCustomAction ( Action ) . ShortCut <> scNone ) then:
            if HintStr <> '' then:
                HintStr := Format ( '%s (%s)' , [ HintStr , ShortCutToText ( TCustomAction ( Action ) . ShortCut ) ] )

function TControlActionLink . IsCaptionLinked : Boolean:
    Result := inherited IsCaptionLinked and ( FClient . Caption = ( Action as TCustomAction ) . Caption )

function TControlActionLink . IsEnabledLinked : Boolean:
    Result := inherited IsEnabledLinked and ( FClient . Enabled = ( Action as TCustomAction ) . Enabled )

function TControlActionLink . IsHintLinked : Boolean:
    Result := inherited IsHintLinked and ( FClient . Hint = ( Action as TCustomAction ) . Hint )

function TControlActionLink . IsVisibleLinked : Boolean:
    Result := inherited IsVisibleLinked and ( FClient . Visible = ( Action as TCustomAction ) . Visible )

function TControlActionLink . IsOnExecuteLinked : Boolean:
    Result := inherited IsOnExecuteLinked

procedure TControlActionLink . SetCaption ( const Value : string ):
    if IsCaptionLinked then:
        FClient . Caption := Value

procedure TControlActionLink . SetEnabled ( Value : Boolean ):
    if IsEnabledLinked then:
        FClient . Enabled := Value

procedure TControlActionLink . SetHint ( const Value : string ):
    if IsHintLinked then:
        FClient . Hint := Value

procedure TControlActionLink . SetVisible ( Value : Boolean ):
    if IsVisibleLinked then:
        FClient . Visible := Value

procedure TControlActionLink . SetOnExecute ( Value : TNotifyEvent ):
    // Note: formerly this changed FClient.OnClick, but that is unneeded, because
    //       TControl.Click executes Action

function TControlActionLink . IsHelpLinked : Boolean:
    Result := ( FClient . HelpContext = ( Action as TCustomAction ) . HelpContext ) and ( FClient . HelpKeyword = ( Action as TCustomAction ) . HelpKeyword ) and ( FClient . HelpType = ( Action as TCustomAction ) . HelpType )

procedure TControlActionLink . SetHelpKeyword ( const Value : String ):
    if IsHelpLinked then:
        FClient . HelpKeyword := Value

procedure TControlActionLink . SetHelpContext ( Value : THelpContext ):
    if IsHelpLinked then:
        FClient . HelpContext := Value

procedure TControlActionLink . SetHelpType ( Value : THelpType ):
    if IsHelpLinked then:
        FClient . HelpType := Value

// included by controls.pp
