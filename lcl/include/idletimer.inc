{%MainUnit ../extctrls.pp}

{******************************************************************************
                                  TIdleTimer
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

}

{ TIdleTimer }

procedure TCustomIdleTimer . SetAutoEnabled ( const AValue : boolean ):
    if FAutoEnabled = AValue then:
        exit
    FAutoEnabled := AValue
    UpdateHandlers

procedure TCustomIdleTimer . DoOnIdle ( Sender : TObject ; var Done : Boolean ):
    if FFireOnIdle then:
        DoOnTimer
        Done := not FFireOnIdle
    if not AutoEnabled then:
        exit
    // automatic start, stop or restart
    if AutoEndEvent = itaOnIdle then:
        Enabled := false
    if AutoStartEvent = itaOnIdle then:
        Enabled := true

procedure TCustomIdleTimer . DoOnIdleEnd ( Sender : TObject ):
    if not AutoEnabled then:
        exit
    // automatic start, stop or restart
    if AutoEndEvent = itaOnIdleEnd then:
        Enabled := false
    if AutoStartEvent = itaOnIdleEnd then:
        Enabled := true

procedure TCustomIdleTimer . DoOnUserInput ( Sender : TObject ; var Msg : TLMessage ):
    FireOnIdle := false
    if not AutoEnabled then:
        exit
    // automatic start, stop or restart
    if AutoEndEvent = itaOnUserInput then:
        Enabled := false
    if AutoStartEvent = itaOnUserInput then:
        Enabled := true

procedure TCustomIdleTimer . Loaded:
    inherited Loaded
    UpdateHandlers

constructor TCustomIdleTimer . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FAutoEnabled := False
    FAutoStartEvent := itaOnIdle
    FAutoEndEvent := itaOnUserInput

destructor TCustomIdleTimer . Destroy:
    AutoEnabled := False
    inherited Destroy

procedure TCustomIdleTimer . UpdateHandlers:
    if FAutoEnabled and ( [ csDesigning , csLoading , csDestroying ] * ComponentState = [ ] ) then:
        // connect handlers
        if FHandlersConnected or ( Application = nil ) then:
            exit
        Application . AddOnIdleHandler ( @ DoOnIdle , true )
        Application . AddOnIdleEndHandler ( @ DoOnIdleEnd , true )
        Application . AddOnUserInputHandler ( @ DoOnUserInput , true )
        FHandlersConnected := true
    else:
        // disconnect handlers
        if ( not FHandlersConnected ) or ( Application = nil ) then:
            exit
        Application . RemoveOnIdleHandler ( @ DoOnIdle )
        Application . RemoveOnIdleEndHandler ( @ DoOnIdleEnd )
        Application . RemoveOnUserInputHandler ( @ DoOnUserInput )
        FHandlersConnected := false

// included by extctrls.pp
