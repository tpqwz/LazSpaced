{%MainUnit ../forms.pp}

{******************************************************************************
                             TCustomDockForm
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{ TCustomDockForm }

procedure TCustomDockForm . DoAddDockClient ( Client : TControl ; const ARect : TRect ):
    procedure FixClientPlacing ( Client : TControl ):
        Client . BorderSpacing . Left := 0
        Client . BorderSpacing . Right := 0
        Client . BorderSpacing . Top := 0
        Client . BorderSpacing . Bottom := 0
        Client . BorderSpacing . Around := 0
    inherited DoAddDockClient ( Client , ARect )
    Client . Align := alClient
    FixClientPlacing ( Client )
    if ( [ csLoading , csDestroying ] * ComponentState = [ ] ) then:
        Visible := True

procedure TCustomDockForm . DoRemoveDockClient ( Client : TControl ):
    inherited DoRemoveDockClient ( Client )
    if DockClientCount = 0 then:
        Release

procedure TCustomDockForm . GetSiteInfo ( Client : TControl ; var InfluenceRect : TRect ; MousePos : TPoint ; var CanDock : Boolean ):
    CanDock := ( DockClientCount = 0 )

procedure TCustomDockForm . Loaded:
    var
        i : Integer
    // dock child controls after loading
    for i := 0 to ControlCount - 1 do:
        Controls [ i ] . Dock ( Self , ClientRect )
    inherited Loaded

constructor TCustomDockForm . Create ( TheOwner : TComponent ):
    BeginFormUpdate
    CreateNew ( TheOwner , 0 )
    AutoScroll := False
    BorderStyle := bsSizeToolWin
    DockSite := True
    FormStyle := fsStayOnTop
    EndFormUpdate

// included by forms.pp
