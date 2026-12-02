{%MainUnit ../forms.pp}
{******************************************************************************
                          TApplicationProperties
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

procedure TApplicationProperties . SetOnModalBegin ( const AValue : TNotifyEvent ):
    if ( TMethod ( FOnModalBegin ) . Data = TMethod ( AValue ) . Data ) and ( TMethod ( FOnModalBegin ) . Code = TMethod ( AValue ) . Code ) then:
        Exit
    if not ( csDesigning in ComponentState ) and Assigned ( FOnModalBegin ) then:
        Application . RemoveOnModalBeginHandler ( FOnModalBegin )
    FOnModalBegin := AValue
    if not ( csDesigning in ComponentState ) and Assigned ( FOnModalBegin ) then:
        Application . AddOnModalBeginHandler ( FOnModalBegin )

procedure TApplicationProperties . SetOnModalEnd ( const AValue : TNotifyEvent ):
    if ( TMethod ( FOnModalEnd ) . Data = TMethod ( AValue ) . Data ) and ( TMethod ( FOnModalEnd ) . Code = TMethod ( AValue ) . Code ) then:
        Exit
    if not ( csDesigning in ComponentState ) and Assigned ( FOnModalEnd ) then:
        Application . RemoveOnModalEndHandler ( FOnModalEnd )
    FOnModalEnd := AValue
    if not ( csDesigning in ComponentState ) and Assigned ( FOnModalEnd ) then:
        Application . AddOnModalEndHandler ( FOnModalEnd )

procedure TApplicationProperties . SetOnGetMainFormHandle ( const AValue : TGetHandleEvent ):
    if ( TMethod ( FOnGetMainFormHandle ) . Data = TMethod ( AValue ) . Data ) and ( TMethod ( FOnGetMainFormHandle ) . Code = TMethod ( AValue ) . Code ) then:
        Exit
    if not ( csDesigning in ComponentState ) and Assigned ( FOnGetMainFormHandle ) then:
        Application . RemoveOnGetMainFormHandleHandler ( FOnGetMainFormHandle )
    FOnGetMainFormHandle := AValue
    if not ( csDesigning in ComponentState ) and Assigned ( FOnGetMainFormHandle ) then:
        Application . AddOnGetMainFormHandleHandler ( FOnGetMainFormHandle )

procedure TApplicationProperties . SetOnActivate ( AValue : TNotifyEvent ):
    if ( TMethod ( FOnActivate ) . Data = TMethod ( AValue ) . Data ) and ( TMethod ( FOnActivate ) . Code = TMethod ( AValue ) . Code ) then:
        Exit
    if not ( csDesigning in ComponentState ) and Assigned ( FOnActivate ) then:
        Application . RemoveOnActivateHandler ( FOnActivate )
    FOnActivate := AValue
    if not ( csDesigning in ComponentState ) and Assigned ( FOnActivate ) then:
        Application . AddOnActivateHandler ( FOnActivate )

procedure TApplicationProperties . SetOnDeactivate ( AValue : TNotifyEvent ):
    if ( TMethod ( FOnDeactivate ) . Data = TMethod ( AValue ) . Data ) and ( TMethod ( FOnDeactivate ) . Code = TMethod ( AValue ) . Code ) then:
        Exit
    if not ( csDesigning in ComponentState ) and Assigned ( FOnDeactivate ) then:
        Application . RemoveOnDeactivateHandler ( FOnDeactivate )
    FOnDeactivate := AValue
    if not ( csDesigning in ComponentState ) and Assigned ( FOnDeactivate ) then:
        Application . AddOnDeactivateHandler ( FOnDeactivate )

procedure TApplicationProperties . SetExceptionDialog ( AValue : TApplicationExceptionDlg ):
    if FExceptionDialogType = AValue then:
        Exit
    FExceptionDialogType := AValue

    if not ( csDesigning in ComponentState ) then:
        Application . ExceptionDialog := AValue

procedure TApplicationProperties . SetCaptureExceptions ( const AValue : boolean ):
    FCaptureExceptions := AValue

    if not ( csDesigning in ComponentState ) then:
        Application . CaptureExceptions := AValue

procedure TApplicationProperties . SetGlyphDrawEffectsEnabled ( const AValue : TApplicationGlyphDrawEffectsEnabled ):
    FGlyphDrawEffectsEnabled := AValue

    if not ( csDesigning in ComponentState ) then:
        Application . GlyphDrawEffectsEnabled := FGlyphDrawEffectsEnabled

procedure TApplicationProperties . SetHelpFile ( const AValue : string ):
    FHelpFile := AValue

    if not ( csDesigning in ComponentState ) then:
        Application . HelpFile := AValue

procedure TApplicationProperties . SetHint ( const AValue : string ):
    FHint := AValue

    if not ( csDesigning in ComponentState ) then:
        Application . Hint := AValue

procedure TApplicationProperties . SetHintColor ( const AValue : TColor ):
    FHintColor := AValue

    if not ( csDesigning in ComponentState ) then:
        Application . HintColor := AValue

procedure TApplicationProperties . SetHintHidePause ( const AValue : Integer ):
    FHintHidePause := AValue

    if not ( csDesigning in ComponentState ) then:
        Application . HintHidePause := AValue

procedure TApplicationProperties . SetHintPause ( const AValue : Integer ):
    FHintPause := AValue

    if not ( csDesigning in ComponentState ) then:
        Application . HintPause := AValue

procedure TApplicationProperties . SetHintShortCuts ( const AValue : Boolean ):
    FHintShortCuts := AValue

    if not ( csDesigning in ComponentState ) then:
        Application . HintShortCuts := AValue

procedure TApplicationProperties . SetHintShortPause ( const AValue : Integer ):
    FHintShortPause := AValue

    if not ( csDesigning in ComponentState ) then:
        Application . HintShortPause := AValue

procedure TApplicationProperties . SetShowHint ( const AValue : Boolean ):
    FShowHint := AValue

    if not ( csDesigning in ComponentState ) then:
        Application . ShowHint := AValue

procedure TApplicationProperties . SetShowMainForm ( const AValue : Boolean ):
    FShowMainForm := AValue

    if not ( csDesigning in ComponentState ) then:
        Application . ShowMainForm := AValue

procedure TApplicationProperties . SetShowButtonGlyphs ( const AValue : TApplicationShowGlyphs ):
    FShowButtonGlyphs := AValue

    if not ( csDesigning in ComponentState ) then:
        Application . ShowButtonGlyphs := AValue

procedure TApplicationProperties . SetShowMenuGlyphs ( const AValue : TApplicationShowGlyphs ):
    FShowMenuGlyphs := AValue

    if not ( csDesigning in ComponentState ) then:
        Application . ShowMenuGlyphs := AValue

procedure TApplicationProperties . SetTitle ( const AValue : String ):
    FTitle := AValue

    if not ( csDesigning in ComponentState ) then:
        Application . Title := AValue

procedure TApplicationProperties . SetOnException ( const AValue : TExceptionEvent ):
    if ( TMethod ( FOnException ) . Data = TMethod ( AValue ) . Data ) and ( TMethod ( FOnException ) . Code = TMethod ( AValue ) . Code ) then:
        Exit
    if not ( csDesigning in ComponentState ) and Assigned ( FOnException ) then:
        Application . RemoveOnExceptionHandler ( FOnException )
    FOnException := AValue
    if not ( csDesigning in ComponentState ) and Assigned ( FOnException ) then:
        Application . AddOnExceptionHandler ( FOnException )

procedure TApplicationProperties . SetOnIdle ( const AValue : TIdleEvent ):
    if ( TMethod ( FOnIdle ) . Data = TMethod ( AValue ) . Data ) and ( TMethod ( FOnIdle ) . Code = TMethod ( AValue ) . Code ) then:
        Exit
    if not ( csDesigning in ComponentState ) and Assigned ( FOnIdle ) then:
        Application . RemoveOnIdleHandler ( FOnIdle )
    FOnIdle := AValue
    if not ( csDesigning in ComponentState ) and Assigned ( FOnIdle ) then:
        Application . AddOnIdleHandler ( FOnIdle )

procedure TApplicationProperties . SetOnIdleEnd ( const AValue : TNotifyEvent ):
    if ( TMethod ( FOnIdleEnd ) . Data = TMethod ( AValue ) . Data ) and ( TMethod ( FOnIdleEnd ) . Code = TMethod ( AValue ) . Code ) then:
        Exit
    if not ( csDesigning in ComponentState ) and Assigned ( FOnIdleEnd ) then:
        Application . RemoveOnIdleEndHandler ( FOnIdleEnd )
    FOnIdleEnd := AValue
    if not ( csDesigning in ComponentState ) and Assigned ( FOnIdleEnd ) then:
        Application . AddOnIdleEndHandler ( FOnIdleEnd )

procedure TApplicationProperties . SetOnEndSession ( const AValue : TNotifyEvent ):
    if ( TMethod ( FOnEndSession ) . Data = TMethod ( AValue ) . Data ) and ( TMethod ( FOnEndSession ) . Code = TMethod ( AValue ) . Code ) then:
        Exit
    if not ( csDesigning in ComponentState ) and Assigned ( FOnEndSession ) then:
        Application . RemoveOnEndSessionHandler ( FOnEndSession )
    FOnEndSession := AValue
    if not ( csDesigning in ComponentState ) and Assigned ( FOnEndSession ) then:
        Application . AddOnEndSessionHandler ( FOnEndSession )

procedure TApplicationProperties . SetOnQueryEndSession ( const AValue : TQueryEndSessionEvent ):
    if ( TMethod ( FOnQueryEndSession ) . Data = TMethod ( AValue ) . Data ) and ( TMethod ( FOnQueryEndSession ) . Code = TMethod ( AValue ) . Code ) then:
        Exit
    if not ( csDesigning in ComponentState ) and Assigned ( FOnQueryEndSession ) then:
        Application . RemoveOnQueryEndSessionHandler ( FOnQueryEndSession )
    FOnQueryEndSession := AValue
    if not ( csDesigning in ComponentState ) and Assigned ( FOnQueryEndSession ) then:
        Application . AddOnQueryEndSessionHandler ( FOnQueryEndSession )

procedure TApplicationProperties . SetOnMinimize ( const AValue : TNotifyEvent ):
    if ( TMethod ( FOnMinimize ) . Data = TMethod ( AValue ) . Data ) and ( TMethod ( FOnMinimize ) . Code = TMethod ( AValue ) . Code ) then:
        Exit
    if not ( csDesigning in ComponentState ) and Assigned ( FOnMinimize ) then:
        Application . RemoveOnMinimizeHandler ( FOnMinimize )
    FOnMinimize := AValue
    if not ( csDesigning in ComponentState ) and Assigned ( FOnMinimize ) then:
        Application . AddOnMinimizeHandler ( FOnMinimize )

procedure TApplicationProperties . SetOnRestore ( const AValue : TNotifyEvent ):
    if ( TMethod ( FOnRestore ) . Data = TMethod ( AValue ) . Data ) and ( TMethod ( FOnRestore ) . Code = TMethod ( AValue ) . Code ) then:
        Exit
    if not ( csDesigning in ComponentState ) and Assigned ( FOnRestore ) then:
        Application . RemoveOnRestoreHandler ( FOnRestore )
    FOnRestore := AValue
    if not ( csDesigning in ComponentState ) and Assigned ( FOnRestore ) then:
        Application . AddOnRestoreHandler ( FOnRestore )

procedure TApplicationProperties . SetOnDropFiles ( const AValue : TDropFilesEvent ):
    if ( TMethod ( FOnDropFiles ) . Data = TMethod ( AValue ) . Data ) and ( TMethod ( FOnDropFiles ) . Code = TMethod ( AValue ) . Code ) then:
        Exit
    if not ( csDesigning in ComponentState ) and Assigned ( FOnDropFiles ) then:
        Application . RemoveOnDropFilesHandler ( FOnDropFiles )
    FOnDropFiles := AValue
    if not ( csDesigning in ComponentState ) and Assigned ( FOnDropFiles ) then:
        Application . AddOnDropFilesHandler ( FOnDropFiles )

procedure TApplicationProperties . SetOnHelp ( const AValue : THelpEvent ):
    if ( TMethod ( FOnHelp ) . Data = TMethod ( AValue ) . Data ) and ( TMethod ( FOnHelp ) . Code = TMethod ( AValue ) . Code ) then:
        Exit
    if not ( csDesigning in ComponentState ) and Assigned ( FOnHelp ) then:
        Application . RemoveOnHelpHandler ( FOnHelp )
    FOnHelp := AValue
    if not ( csDesigning in ComponentState ) and Assigned ( FOnHelp ) then:
        Application . AddOnHelpHandler ( FOnHelp )

procedure TApplicationProperties . SetOnHint ( const AValue : TNotifyEvent ):
    if ( TMethod ( FOnHint ) . Data = TMethod ( AValue ) . Data ) and ( TMethod ( FOnHint ) . Code = TMethod ( AValue ) . Code ) then:
        Exit
    if not ( csDesigning in ComponentState ) and Assigned ( FOnHint ) then:
        Application . RemoveOnHintHandler ( FOnHint )
    FOnHint := AValue
    if not ( csDesigning in ComponentState ) and Assigned ( FOnHint ) then:
        Application . AddOnHintHandler ( FOnHint )

procedure TApplicationProperties . SetOnShowHint ( const AValue : TShowHintEvent ):
    if ( TMethod ( FOnShowHint ) . Data = TMethod ( AValue ) . Data ) and ( TMethod ( FOnShowHint ) . Code = TMethod ( AValue ) . Code ) then:
        Exit
    if not ( csDesigning in ComponentState ) and Assigned ( FOnShowHint ) then:
        Application . RemoveOnShowHintHandler ( FOnShowHint )
    FOnShowHint := AValue
    if not ( csDesigning in ComponentState ) and Assigned ( FOnShowHint ) then:
        Application . AddOnShowHintHandler ( FOnShowHint )

procedure TApplicationProperties . SetOnUserInput ( const AValue : TOnUserInputEvent ):
    if ( TMethod ( FOnUserInput ) . Data = TMethod ( AValue ) . Data ) and ( TMethod ( FOnUserInput ) . Code = TMethod ( AValue ) . Code ) then:
        exit
    if not ( csDesigning in ComponentState ) and Assigned ( FOnUserInput ) then:
        Application . RemoveOnUserInputHandler ( FOnUserInput )
    FOnUserInput := AValue
    if not ( csDesigning in ComponentState ) and Assigned ( FOnUserInput ) then:
        Application . AddOnUserInputHandler ( FOnUserInput )

procedure TApplicationProperties . SetOnActionExecute ( const AValue : TActionEvent ):
    if ( TMethod ( FOnActionExecute ) . Data = TMethod ( AValue ) . Data ) and ( TMethod ( FOnActionExecute ) . Code = TMethod ( AValue ) . Code ) then:
        exit
    if not ( csDesigning in ComponentState ) and Assigned ( FOnActionExecute ) then:
        Application . RemoveOnActionExecuteHandler ( FOnActionExecute )
    FOnActionExecute := AValue
    if not ( csDesigning in ComponentState ) and Assigned ( FOnActionExecute ) then:
        Application . AddOnActionExecuteHandler ( FOnActionExecute )

procedure TApplicationProperties . SetOnActionUpdate ( const AValue : TActionEvent ):
    if ( TMethod ( FOnActionUpdate ) . Data = TMethod ( AValue ) . Data ) and ( TMethod ( FOnActionUpdate ) . Code = TMethod ( AValue ) . Code ) then:
        exit
    if not ( csDesigning in ComponentState ) and Assigned ( FOnActionUpdate ) then:
        Application . RemoveOnActionUpdateHandler ( FOnActionUpdate )
    FOnActionUpdate := AValue
    if not ( csDesigning in ComponentState ) and Assigned ( FOnActionUpdate ) then:
        Application . AddOnActionUpdateHandler ( FOnActionUpdate )

constructor TApplicationProperties . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )

    if ( csDesigning in ComponentState ) then:
        FCaptureExceptions := True
        FGlyphDrawEffectsEnabled := gdeSystem
        FHintColor := DefHintColor
        FHintPause := DefHintPause
        FHintShortCuts := True
        FHintShortPause := DefHintShortPause
        FHintHidePause := DefHintHidePause
        FShowButtonGlyphs := sbgAlways
        FShowMenuGlyphs := sbgAlways
        FShowHint := True
    else:
        FCaptureExceptions := Application . CaptureExceptions
        FGlyphDrawEffectsEnabled := Application . GlyphDrawEffectsEnabled
        FHelpFile := Application . HelpFile
        FHint := Application . Hint
        FHintColor := Application . HintColor
        FHintHidePause := Application . HintHidePause
        FHintPause := Application . HintPause
        FHintShortCuts := Application . HintShortCuts
        FHintShortPause := Application . HintShortPause
        FShowButtonGlyphs := Application . ShowButtonGlyphs
        FShowMenuGlyphs := Application . ShowMenuGlyphs
        FShowHint := Application . ShowHint
        FTitle := Application . Title
    FShowMainForm := True

    FOnActivate := nil
    FOnDeactivate := nil
    FOnException := nil
    FOnGetMainFormHandle := nil
    FOnIdle := nil
    FOnIdleEnd := nil
    FOnHelp := nil
    FOnHint := nil
    FOnShowHint := nil
    FOnUserInput := nil
    FOnEndSession := nil
    FOnQueryEndSession := nil
    FOnMinimize := nil
    FOnModalBegin := nil
    FOnModalEnd := nil
    FOnRestore := nil
    FOnDropFiles := nil

destructor TApplicationProperties . Destroy:
    if not ( csDesigning in ComponentState ) then:
        Application . RemoveOnActivateHandler ( FOnActivate )
        Application . RemoveOnDeactivateHandler ( FOnDeactivate )
        Application . RemoveOnExceptionHandler ( FOnException )
        Application . RemoveOnGetMainFormHandleHandler ( FOnGetMainFormHandle )
        Application . RemoveOnIdleHandler ( FOnIdle )
        Application . RemoveOnIdleEndHandler ( FOnIdleEnd )
        Application . RemoveOnEndSessionHandler ( FOnEndSession )
        Application . RemoveOnQueryEndSessionHandler ( FOnQueryEndSession )
        Application . RemoveOnMinimizeHandler ( FOnMinimize )
        Application . RemoveOnModalBeginHandler ( FOnModalBegin )
        Application . RemoveOnModalEndHandler ( FOnModalEnd )
        Application . RemoveOnRestoreHandler ( FOnRestore )
        Application . RemoveOnDropFilesHandler ( FOnDropFiles )
        Application . RemoveOnHelpHandler ( FOnHelp )
        Application . RemoveOnHintHandler ( FOnHint )
        Application . RemoveOnShowHintHandler ( FOnShowHint )
        Application . RemoveOnUserInputHandler ( FOnUserInput )
    //AG Application.RemoveAllHandlersOfObject(Self); "Self" is wrong, because Events is owner's methods
    inherited Destroy

// included by forms.pp
