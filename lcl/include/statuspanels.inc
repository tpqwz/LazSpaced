{%MainUnit ../comctrls.pp}

{ TStatusPanels

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

}

constructor TStatusPanels . Create ( AStatusBar : TStatusBar ):
    inherited Create ( AStatusBar . GetPanelClass )
    FStatusBar := AStatusBar

function TStatusPanels . Add : TStatusPanel:
    Result := TStatusPanel ( inherited Add )
    StatusBar . UpdateHandleObject ( - 1 , AllPanelsParts )

function TStatusPanels . GetItem ( Index : Integer ) : TStatusPanel:
    Result := TStatusPanel ( inherited GetItem ( Index ) )

function TStatusPanels . GetOwner : TPersistent:
    Result := FStatusBar

procedure TStatusPanels . SetItem ( Index : Integer ; Value : TStatusPanel ):
    inherited SetItem ( Index , Value )

procedure TStatusPanels . Update ( Item : TCollectionItem ):
    // Don't invalidate the whole statusbar. There is an improved TStatusBar.InvalidatePanel.
    //FStatusBar.Invalidate;

// included by comctrls.pp
