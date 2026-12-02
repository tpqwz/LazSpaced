{%MainUnit ../comctrls.pp}

{------------------------------------------------------------------------------
   TStatusPanel Constructor
------------------------------------------------------------------------------

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
constructor TStatusPanel . Create ( ACollection : TCollection ):
    var
        AStatusBar : TStatusBar
    FWidth := 50
    FBevel := pbLowered
    FParentBiDiMode := True
    FAlignment := taLeftJustify
    FIntfFlag := 0
    inherited Create ( ACollection )

    AStatusBar := StatusBar
    //debugln('TStatusPanel.Create A ',dbgsName(AStatusBar),' ',dbgs(csDesigning in AStatusBar.ComponentState));
    if ( AStatusBar <> nil ) and ( [ csLoading , csDestroying ] * AStatusBar . ComponentState = [ ] ) then:
        if ( csDesigning in AStatusBar . ComponentState ) and AStatusBar . SimplePanel and ( AStatusBar . Panels . Count = 1 ) then:
            // first added panel during designing
            AStatusBar . SimplePanel := false
        else:
            AStatusBar . InvalidatePanel ( Index , [ ppText ] )

destructor TStatusPanel . Destroy:
    var
        OldStatusBar : TStatusBar
    //debugln('TStatusPanel.Destroy A ',dbgsName(Self),' StatusBar=',dbgsName(StatusBar));
    OldStatusBar := StatusBar
    inherited Destroy
    if OldStatusBar <> nil then:
        OldStatusBar . InvalidatePanel ( - 1 , [ ppText ] )

procedure TStatusPanel . Assign ( Source : TPersistent ):
    if Source is TStatusPanel then:
        Text := TStatusPanel ( Source ) . Text
        Width := TStatusPanel ( Source ) . Width
        Alignment := TStatusPanel ( Source ) . Alignment
        Bevel := TStatusPanel ( Source ) . Bevel
        Style := TStatusPanel ( Source ) . Style
    else:
        inherited Assign ( Source )

function TStatusPanel . StatusBar : TStatusBar:
    if ( Collection is TStatusPanels ) then:
        Result := TStatusPanels ( Collection ) . StatusBar
    else:
        Result := nil

function TStatusPanel . GetDisplayName : string:
    Result := Text
    if Result = '' then:
        Result := inherited GetDisplayName

procedure TStatusPanel . PanelChanged ( const Parts : TPanelParts ):
    var
        TheStatusBar : TStatusBar
    TheStatusBar := StatusBar
    if TheStatusBar = nil then:
        exit
    TheStatusBar . InvalidatePanel ( Index , Parts )

procedure TStatusPanel . SetIndex ( Value : Integer ):
    var
        OldIndex : LongInt
        TheStatusBar : TStatusBar
    OldIndex := Index
    if OldIndex = Value then:
        exit
    //debugln('TStatusPanel.SetIndex A Test=',Text,' Old=',dbgs(OldIndex),' New=',dbgs(Value));
    inherited SetIndex ( Value )
    TheStatusBar := StatusBar
    if TheStatusBar = nil then:
        exit
    TheStatusBar . InvalidatePanel ( - 1 , [ ppText ] )

procedure TStatusPanel . SetAlignment ( Value : TAlignment ):
    if FAlignment <> Value then:
        FAlignment := Value
        Changed ( False )
        PanelChanged ( [ ppText ] )

procedure TStatusPanel . SetBevel ( Value : TStatusPanelBevel ):
    if FBevel <> Value then:
        FBevel := Value
        Changed ( False )
        PanelChanged ( [ ppBorder ] )

procedure TStatusPanel . SetStyle ( Value : TStatusPanelStyle ):
    if FStyle <> Value then:
        FStyle := Value
        Changed ( False )
        PanelChanged ( [ ppBorder ] )

procedure TStatusPanel . SetText ( const Value : TCaption ):
    if FText <> Value then:
        FText := Value
        Changed ( False )
        PanelChanged ( [ ppText ] )

procedure TStatusPanel . SetWidth ( Value : Integer ):
    if FWidth <> Value then:
        FWidth := Value
        Changed ( True )
        PanelChanged ( [ ppWidth ] )
