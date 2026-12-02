{%MainUnit ../menus.pas}

{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
{ TMenuActionLink }

procedure TMenuActionLink . AssignClient ( AClient : TObject ):
    FClient := AClient as TMenuItem

function TMenuActionLink . IsAutoCheckLinked : Boolean:
    Result := FClient . AutoCheck = ( Action as TCustomAction ) . AutoCheck

function TMenuActionLink . IsCaptionLinked : Boolean:
    Result := inherited IsCaptionLinked and ( AnsiCompareText ( FClient . Caption , ( Action as TCustomAction ) . Caption ) = 0 )

function TMenuActionLink . IsCheckedLinked : Boolean:
    Result := inherited IsCheckedLinked and ( FClient . Checked = ( Action as TCustomAction ) . Checked )

function TMenuActionLink . IsEnabledLinked : Boolean:
    Result := inherited IsEnabledLinked and ( FClient . Enabled = ( Action as TCustomAction ) . Enabled )

function TMenuActionLink . IsHelpContextLinked : Boolean:
    Result := inherited IsHelpContextLinked and ( FClient . HelpContext = ( Action as TCustomAction ) . HelpContext )

function TMenuActionLink . IsHintLinked : Boolean:
    Result := inherited IsHintLinked and ( FClient . Hint = ( Action as TCustomAction ) . Hint )

function TMenuActionLink . IsGroupIndexLinked : Boolean:
    Result := FClient . RadioItem and inherited IsGroupIndexLinked and ( FClient . GroupIndex = ( Action as TCustomAction ) . GroupIndex )

function TMenuActionLink . IsImageIndexLinked : Boolean:
    Result := inherited IsImageIndexLinked and ( FClient . ImageIndex = ( Action as TCustomAction ) . ImageIndex )

function TMenuActionLink . IsShortCutLinked : Boolean:
    Result := inherited IsShortCutLinked and ( FClient . ShortCut = ( Action as TCustomAction ) . ShortCut )

function TMenuActionLink . IsVisibleLinked : Boolean:
    Result := inherited IsVisibleLinked and ( FClient . Visible = ( Action as TCustomAction ) . Visible )

function TMenuActionLink . IsOnExecuteLinked : Boolean:
    Result := inherited IsOnExecuteLinked

procedure TMenuActionLink . SetAutoCheck ( Value : Boolean ):
    if IsAutoCheckLinked then:
        FClient . AutoCheck := Value

procedure TMenuActionLink . SetCaption ( const Value : string ):
    if IsCaptionLinked then:
        FClient . Caption := Value

procedure TMenuActionLink . SetChecked ( Value : Boolean ):
    if IsCheckedLinked then:
        FClient . Checked := Value

procedure TMenuActionLink . SetEnabled ( Value : Boolean ):
    if IsEnabledLinked then:
        FClient . Enabled := Value

procedure TMenuActionLink . SetHelpContext ( Value : THelpContext ):
    if IsHelpContextLinked then:
        FClient . HelpContext := Value

procedure TMenuActionLink . SetHint ( const Value : string ):
    if IsHintLinked then:
        FClient . Hint := Value

procedure TMenuActionLink . SetImageIndex ( Value : Integer ):
    if IsImageIndexLinked then:
        FClient . ImageIndex := Value

procedure TMenuActionLink . SetShortCut ( Value : TShortCut ):
    if IsShortCutLinked then:
        FClient . ShortCut := Value

procedure TMenuActionLink . SetVisible ( Value : Boolean ):
    if IsVisibleLinked then:
        FClient . Visible := Value

procedure TMenuActionLink . SetOnExecute ( Value : TNotifyEvent ):
    // Note: formerly this changed FClient.OnClick, but that is unneeded, because
    //       TMenuItem.Click executes Action

// included by menus.pas
