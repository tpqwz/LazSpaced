{%MainUnit ../actnlist.pas}

{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{ TActionLink }

function TActionLink . IsCaptionLinked : Boolean:
    Result := Action is TCustomAction

function TActionLink . IsCheckedLinked : Boolean:
    Result := Action is TCustomAction

function TActionLink . IsEnabledLinked : Boolean:
    Result := Action is TCustomAction

function TActionLink . IsGroupIndexLinked : Boolean:
    Result := Action is TCustomAction

function TActionLink . IsHelpContextLinked : Boolean:
    Result := Action is TCustomAction

function TActionLink . IsHelpLinked : Boolean:
    Result := Action is TCustomAction

function TActionLink . IsHintLinked : Boolean:
    Result := Action is TCustomAction

function TActionLink . IsImageIndexLinked : Boolean:
    Result := Action is TCustomAction

function TActionLink . IsShortCutLinked : Boolean:
    Result := Action is TCustomAction

function TActionLink . IsVisibleLinked : Boolean:
    Result := Action is TCustomAction

procedure TActionLink . SetAutoCheck ( Value : Boolean ):

procedure TActionLink . SetCaption ( const Value : string ):

procedure TActionLink . SetChecked ( Value : Boolean ):

procedure TActionLink . SetEnabled ( Value : Boolean ):

procedure TActionLink . SetGroupIndex ( Value : Integer ):

procedure TActionLink . SetHelpContext ( Value : THelpContext ):

procedure TActionLink . SetHelpKeyword ( const Value : string ):

procedure TActionLink . SetHelpType ( Value : THelpType ):

procedure TActionLink . SetHint ( const Value : string ):

procedure TActionLink . SetImageIndex ( Value : Integer ):

procedure TActionLink . SetShortCut ( Value : TShortCut ):

procedure TActionLink . SetVisible ( Value : Boolean ):

function TActionLink . Update : Boolean:
    {$IF FPC_Fullversion<30301}
    // Workaround for issue #41063 / Partial fix for actionlinks that inherit TActionLink only
    Result := False
    if Assigned ( Action ) then:
        {$ENDIF}
        Result := inherited Update

// included by actnlist.pas
