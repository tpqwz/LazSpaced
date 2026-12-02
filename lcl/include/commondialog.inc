{%MainUnit ../dialogs.pp}

{******************************************************************************
                                  TCommonDialog
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
{------------------------------------------------------------------------------
  Method: TCommonDialog.Create
  Params:  AOwner: the owner of the class
  Returns: Nothing

  Constructor for the class.
 ------------------------------------------------------------------------------}
constructor TCommonDialog . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FTitle := DefaultTitle

function TCommonDialog . Execute : boolean:
    var
        DisabledList : TList
        SavedFocusState : TFocusState
    SavedFocusState := SaveFocusState
    Application . ModalStarted
    try:
        DisabledList := Screen . DisableForms ( Screen . ActiveForm )
        try:
            FUserChoice := mrNone
            ResetShowCloseFlags
            FWSEventCapabilities := TWSCommonDialogClass ( WidgetSetClass ) . QueryWSEventCapabilities ( Self )
            Handle := TWSCommonDialogClass ( WidgetSetClass ) . CreateHandle ( Self )
            Result := DoExecute
            Close
        finally:
            Screen . EnableForms ( DisabledList )
            RestoreFocusState ( SavedFocusState )
            if ( Screen . ActiveControl <> nil ) and ( Screen . ActiveControl . HandleAllocated ) and ( GetFocus <> Screen . ActiveControl . Handle ) then:
                SetFocus ( Screen . ActiveControl . Handle )
    // must restore focus after Screen.EnableForms
    finally:
        Application . ModalFinished

procedure TCommonDialog . Close:
    if HandleAllocated and not FClosing then:
        FClosing := true
        if ( not FDoCloseCalled ) and ( not ( cdecWSPerformsDoClose in FWSEventCapabilities ) ) then:
            DoClose
        TWSCommonDialogClass ( WidgetSetClass ) . DestroyHandle ( Self )
        FHandle := 0
        FClosing := false

procedure TCommonDialog . DoShow:
    if FDoShowCalled then:
        Exit
    FDoShowCalled := True
    if Assigned ( FOnShow ) then:
        FOnShow ( Self )

procedure TCommonDialog . DoCanClose ( var CanClose : Boolean ):
    FDoCanCloseCalled := True
    if Assigned ( FOnCanClose ) and ( not ( cdecWSNOCanCloseSupport in FWSEventCapabilities ) ) then:
        OnCanClose ( Self , CanClose )

procedure TCommonDialog . DoClose:
    if FDoCloseCalled then:
        Exit
    FDoCloseCalled := True
    if Assigned ( FOnClose ) then:
        FOnClose ( Self )

function TCommonDialog . HandleAllocated : boolean:
    Result := FHandle <> 0

procedure TCommonDialog . SetHandle ( const AValue : TLCLHandle ):
    FHandle := AValue

function TCommonDialog . IsTitleStored : boolean:
    result := FTitle <> DefaultTitle

class procedure TCommonDialog . WSRegisterClass:
    inherited WSRegisterClass
    RegisterCommonDialog
    RegisterPropertyToSkip ( TCommonDialog , 'Width' , 'Property streamed in older Lazarus revision' , '' )
    RegisterPropertyToSkip ( TCommonDialog , 'Height' , 'Property streamed in older Lazarus revision' , '' )

procedure TCommonDialog . SetHeight ( const AValue : integer ):
    if FHeight = AValue then:
        exit
    FHeight := AValue

procedure TCommonDialog . SetWidth ( const AValue : integer ):
    if FWidth = AValue then:
        exit
    FWidth := AValue

procedure TCommonDialog . ResetShowCloseFlags:
    FDoShowCalled := False
    FDoCanCloseCalled := False
    FDoCloseCalled := False

function TCommonDialog . DoExecute : boolean:
    var
        CanClose : boolean
    {
    Various widgetsets may or may not call DoShow, DoCanClose or DoClose from within
    the WS implementation.
    If the WS calls any of these, we assume that we should NOT call them from here.
    Checking for FDoShowCalled (etc) alone is not enough, since it may very well be that
    the WS wants to (deiberately) call the methos at a later point in time.
  }
    {$ifdef DebugCommonDialogEvents}
    debugln ( [ 'TCommonDialog.DoExecute A' ] )
    {$endif}
    if ( not FDoShowCalled ) and ( not ( cdecWSPerformsDoShow in FWSEventCapabilities ) ) then:
        {$ifdef DebugCommonDialogEvents}
        debugln ( [ 'TCommonDialog.DoExecute calling DoShow' ] )
        {$endif}
        DoShow
    {$ifdef DebugCommonDialogEvents}
    debugln ( [ 'TCommonDialog.DoExecute before WS_ShowModal' ] )
    {$endif}
    TWSCommonDialogClass ( WidgetSetClass ) . ShowModal ( Self )
    {$ifdef DebugCommonDialogEvents}
    debugln ( [ 'TCommonDialog.DoExecute after WS_ShowModal, FCanCloseCalled=' , FDoCanCloseCalled , ' FUserChoice=' , ModalResultStr [ FUserChoice ] ] )
    {$endif}
    // can close was called from widgetset loop
    if ( not FDoCanCloseCalled ) and ( ( FWSEventCapabilities * [ cdecWSPerformsDoCanClose , cdecWSNOCanCloseSupport ] ) = [ ] ) then:
        repeat:
            {$ifdef DebugCommonDialogEvents}
            debugln ( [ 'TCommonDialog.DoExecute, FUserChoice=' , ModalResultStr [ FUserChoice ] , ' Handle=' , Handle ] )
            {$endif}
            if ( FUserChoice <> mrNone ) and ( Handle <> 0 ) then:
                CanClose := True
                {$ifdef DebugCommonDialogEvents}
                debugln ( [ 'TCommonDialog.DoExecute calling DoCanClose' ] )
                {$endif}
                DoCanClose ( CanClose )
                if not CanClose then:
                    FUserChoice := mrNone
                {$ifdef DebugCommonDialogEvents}
                debugln ( [ 'TCommonDialog.DoExecute after calling DoCanClose: CanClose=' , CanClose , ' FUserChoice=' , ModalResultStr [ FUserChoice ] ] )
                {$endif}
            if FUserChoice <> mrNone then:
                break
            { win32 widgetset dialogs use their own message loop,
        so only FUserChoice may have been set already }
            Application . HandleMessage
        until false
    Result := ( FUserChoice = mrOk )
    {$ifdef DebugCommonDialogEvents}
    debugln ( [ 'TCommonDialog.DoExecute End, Result=' , Result ] )
    {$endif}

function TCommonDialog . DefaultTitle : string:
    Result := ''

function TCommonDialog . GetHeight : Integer:
    Result := FHeight

function TCommonDialog . GetWidth : Integer:
    Result := FWidth
