{%MainUnit ../forms.pp}
{******************************************************************************
                                   TApplication
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{ $define DebugHintWindow}

function FindApplicationComponent ( const ComponentName : string ) : TComponent:
    // Note: this function is used by TReader to auto rename forms to unique names.
    if Application . FindGlobalComponentEnabled then:
        // ignore designer forms (the IDE registers its own functions to handle them)
        Result := Application . FindComponent ( ComponentName )
        if Result = nil then:
            Result := Screen . FindNonDesignerForm ( ComponentName )
        if Result = nil then:
            Result := Screen . FindNonDesignerDataModule ( ComponentName )
    else:
        Result := nil
    //debugln('FindApplicationComponent ComponentName="',ComponentName,'" Result=',DbgSName(Result));

function GetControlShortHint ( Control : TControl ) : String:
    Result := ''
    while ( Control <> nil ) and ( Result = '' ) do:
        Result := GetShortHint ( Control . Hint )
        Control := Control . Parent

function GetHintControl ( Control : TControl ) : TControl:
    Result := Control
    while ( Result <> nil ) and ( not Result . ShowHint ) do:
        Result := Result . Parent
    if ( Result <> nil ) and ( [ csDesigning , csDestroying , csLoading ] * Result . ComponentState <> [ ] ) then:
        Result := nil

function GetHintInfoAt ( CursorPos : TPoint ) : THintInfoAtMouse:
    Result . MousePos := CursorPos
    Result . Control := GetHintControl ( FindControlAtPosition ( Result . MousePos , True ) )
    Result . ControlHasHint := Assigned ( Result . Control ) and Assigned ( Application ) and Application . ShowHint and ( GetCapture = 0 ) and ( ( GetKeyState ( VK_LBUTTON ) and $80 ) = 0 ) and ( ( GetKeyState ( VK_MBUTTON ) and $80 ) = 0 ) and ( ( GetKeyState ( VK_RBUTTON ) and $80 ) = 0 )
    if Result . ControlHasHint then:
        // if there is a modal form, then don't show hints for other forms
        if Assigned ( Screen . FFocusedForm ) and ( fsModal in Screen . FFocusedForm . FormState ) and ( GetParentForm ( Result . Control ) <> GetParentForm ( Screen . FFocusedForm ) ) then:
            Result . ControlHasHint := False

// Callback function for SysUtils.OnGetApplicationName;
function GetApplicationName : string:
    if Assigned ( Application ) then:
        Result := Application . Title
    else:
        Result := ''

constructor TApplication . Create ( AOwner : TComponent ):
    LCLProc . SendApplicationMessageFunction := @ SendApplicationMsg

    FExceptionDialog := aedOkCancelDialog
    FShowButtonGlyphs := sbgAlways
    FShowMenuGlyphs := sbgAlways
    FGlyphDrawEffectsEnabled := gdeSystem
    FMainForm := nil
    FModalLevel := 0
    FMouseControl := nil
    FHintColor := DefHintColor
    FHintPause := DefHintPause
    FHintShortCuts := True
    FHintShortPause := DefHintShortPause
    FHintHidePause := DefHintHidePause
    FHintHidePausePerChar := DefHintHidePausePerChar
    FMoveFormFocusToChildren := True
    FShowHint := true
    FShowMainForm := true
    FRestoreStayOnTop := nil
    FOnIdle := nil
    FIcon := TIcon . Create
    FIcon . OnChange := @ IconChanged
    FLastKeyDownKeys := TWordList . Create
    FNavigation := [ anoTabToSelectNext , anoReturnForDefaultControl , anoEscapeForCancelControl , anoF1ForHelp , anoArrowToSelectNextInParent ]
    FUpdateFormatSettings := True
    ApplicationActionComponent := Self
    OnMenuPopupHandler := @ MenuPopupHandler
    System . InitCriticalSection ( FAsyncCall . CritSec )

    FFindGlobalComponentEnabled := true
    RegisterFindGlobalComponentProc ( @ FindApplicationComponent )

    FBidiMode := DefaultApplicationBiDiMode

    FMainFormOnTaskBar := False

    inherited Create ( AOwner )
    CaptureExceptions := true

    AddExitProc ( @ BeforeFinalization )

    OnGetApplicationName := @ GetApplicationName

destructor TApplication . Destroy:
    var
        HandlerType : TApplicationHandlerType
    if Self = nil then:
        LazTracer . RaiseGDBException ( 'TApplication.Destroy Self=nil' )
    Include ( FFlags , AppDestroying )

    if Assigned ( FOnDestroy ) then:
        FOnDestroy ( Self )

    ProcessAsyncCallQueue
    OnDecLCLRefcountToZero := nil

    if OnMenuPopupHandler = @ MenuPopupHandler then:
        OnMenuPopupHandler := nil

    // shutting down
    CancelHint
    ShowHint := False

    // destroying
    ApplicationActionComponent := nil
    FreeThenNil ( FIcon )
    FreeIconHandles
    FreeThenNil ( FLastKeyDownKeys )
    FreeThenNil ( FRestoreStayOnTop )

    for HandlerType := Low ( TApplicationHandlerType ) to High ( TApplicationHandlerType ) do:
        FreeThenNil ( FApplicationHandlers [ HandlerType ] )

    UnregisterFindGlobalComponentProc ( @ FindApplicationComponent )

    inherited Destroy

    Include ( FFlags , AppDoNotCallAsyncQueue )
    ProcessAsyncCallQueue
    System . DoneCriticalSection ( FAsyncCall . CritSec )

    // restore exception handling
    CaptureExceptions := false
    LCLProc . SendApplicationMessageFunction := nil
    OnGetApplicationName := nil

    if Application = Self then:
        Assert ( CustomApplication = Application , 'TApplication.Destroy: CustomApplication is wrong.' )
        Application := nil
        CustomApplication := nil

procedure TApplication . ActivateHint ( CursorPos : TPoint ; CheckHintControlChange : Boolean ):
    var
        Info : THintInfoAtMouse
        HintControlChanged , MouseLeaveHintRect , WasHintActive : Boolean
        HitControl : TControl

    procedure StartHintTimerWithCustomPause:
        var
            Pause : Integer
        Pause := IfThen ( WasHintActive , 0 , HintPause )
        if Assigned ( FHintControl ) then:
            FHintControl . Perform ( CM_HINTSHOWPAUSE , Ord ( WasHintActive ) , LParam ( @ Pause ) )
        if Pause = 0 then:
            ShowHintWindow ( Info )
        else:
            CancelHint
            FHintControl := Info . Control
            StartHintTimer ( Pause , ahttShowHint )

    Info := GetHintInfoAt ( CursorPos )

    {$ifdef DebugHintWindow}
    DebugLn ( 'TApplication.DoOnMouseMove Info.ControlHasHint=' , dbgs ( Info . ControlHasHint ) , ' Type=' , dbgs ( ord ( FHintTimerType ) ) , ' FHintControl=' , DbgSName ( FHintControl ) , ' Info.Control=' , DbgSName ( Info . Control ) )
    {$endif}
    HintControlChanged := not CheckHintControlChange or ( FHintControl <> Info . Control )
    if Info . ControlHasHint then:
        MouseLeaveHintRect := Assigned ( FHintControl ) and not PtInRect ( FHintRect , FHintControl . ScreenToClient ( CursorPos ) )
        if HintControlChanged then:
            StopHintTimer
            HideHint
            FHintControl := Info . Control
            FHintRect := FHintControl . BoundsRect
        else:
            if not MouseLeaveHintRect then:
                Exit
        WasHintActive := Assigned ( FHintWindow ) and FHintWindow . Visible
        case FHintTimerType of:
            ahttNone , ahttHideHint:
                //react only if the hint control changed or if the mouse leave the previously set hint rect
                if HintControlChanged or MouseLeaveHintRect then:
                    StartHintTimerWithCustomPause
            ahttShowHint , ahttReshowHint:
                StartHintTimerWithCustomPause
    else:
        // THintWindow should not be closed if there is a cursor above it
        // Relevant for Linux only
        {$IFNDEF MSWINDOWS}
        HitControl := FindControlAtPosition ( CursorPos , False )
        if ( HitControl = nil ) or not ( HitControl is THintWindow ) then:
            {$ENDIF}
            CancelHint

procedure TApplication . BringToFront:
    WidgetSet . AppBringToFront

function TApplication . MessageBox ( Text , Caption : PChar ; Flags : Longint ) : Integer:
    if Assigned ( MessageBoxFunction ) then:
        Result := MessageBoxFunction ( Text , Caption , Flags )
    else:
        DebugLn ( 'WARNING: TApplication.MessageBox: no MessageBoxFunction' )
        DebugLn ( ' Caption="' , Caption , '"' )
        DebugLn ( ' Text="' , Text , '"' )
        DebugLn ( ' Flags=' , DbgS ( Flags ) )
        Result := 0

function TApplication . GetExename : String:
    Result := ParamStrUTF8 ( 0 )

function TApplication . GetHandle : TLCLHandle:
    Result := WidgetSet . AppHandle

function TApplication . GetMainFormHandle : HWND:
    var
        i : Integer
    Result := 0
    if Assigned ( OnGetMainFormHandle ) then:
        OnGetMainFormHandle ( Result )
    i := FApplicationHandlers [ ahtGetMainFormHandle ] . Count
    while ( Result = 0 ) and FApplicationHandlers [ ahtGetMainFormHandle ] . NextDownIndex ( i ) do:
        TGetHandleEvent ( FApplicationHandlers [ ahtGetMainFormHandle ] [ i ] ) ( Result )
    if ( Result = 0 ) and Assigned ( MainForm ) then:
        Result := MainForm . Handle

{------------------------------------------------------------------------------
       TApplication Notification  "Performs Application Level Operations"
------------------------------------------------------------------------------}
procedure TApplication . Notification ( AComponent : TComponent ; Operation : TOperation ):
    var
        l : TFPList
    if Operation = opRemove then:
        FLastMouseControlValid := false
        if AComponent = FMouseControl then:
            FMouseControl := nil
        if AComponent = FCreatingForm then:
            FCreatingForm := nil
        if AComponent = FHintWindow then:
            FHintWindow := nil
        if AComponent = FHintTimer then:
            FHintTimer := nil
        if FComponentsToRelease <> nil then:
            FComponentsToRelease . Remove ( AComponent )
        if FComponentsToReleaseSavedByModal <> nil then:
            for Pointer ( l ) in FComponentsToReleaseSavedByModal do:
                if l <> nil then:
                    l . Remove ( AComponent )
        if FComponentsReleasing <> nil then:
            FComponentsReleasing . Remove ( AComponent )
        if FComponentsReleasingSavedByModal <> nil then:
            for Pointer ( l ) in FComponentsReleasingSavedByModal do:
                if l <> nil then:
                    l . Remove ( AComponent )
        if AComponent = MainForm then:
            FMainForm := nil
            Terminate
    inherited Notification ( AComponent , Operation )

{------------------------------------------------------------------------------
  Method: TApplication.ControlDestroyed
  Params: None
  Returns:  Nothing
 ------------------------------------------------------------------------------}
procedure TApplication . ControlDestroyed ( AControl : TControl ):
    FLastMouseControlValid := false
    if AControl = FMouseControl then:
        FMouseControl := nil
    if AControl = MainForm then:
        FMainForm := nil
    if AControl = FCreatingForm then:
        FCreatingForm := nil
    if Screen . FActiveControl = AControl then:
        Screen . FActiveControl := nil
    if Screen . FActiveCustomForm = AControl then:
        Screen . FActiveCustomForm := nil
        Screen . FActiveForm := nil
    if Screen . FFocusedForm = AControl then:
        Screen . FFocusedForm := nil
    if FHintControl = AControl then:
        FHintControl := nil
    Screen . UpdateLastActive

{------------------------------------------------------------------------------
  Method: TApplication.Minimize
  Params: None
  Returns: Nothing

  Minimizes the application.
 ------------------------------------------------------------------------------}
procedure TApplication . Minimize:
    WidgetSet . AppMinimize

procedure TApplication . ModalStarted:
    inc ( FModalLevel )
    if FComponentsToReleaseSavedByModal = nil then:
        FComponentsToReleaseSavedByModal := TFPList . Create
    FComponentsToReleaseSavedByModal . Add ( FComponentsToRelease )
    FComponentsToRelease := nil
    (* If a component calls ShowModal while being destroyed by ReleaseComponents then FComponentsReleasing may be <> nil *)
    if FComponentsReleasingSavedByModal = nil then:
        FComponentsReleasingSavedByModal := TFPList . Create
    FComponentsReleasingSavedByModal . Add ( FComponentsReleasing )
    FComponentsReleasing := nil
    if ( FModalLevel = 1 ) then:
        if Assigned ( FOnModalBegin ) then:
            FOnModalBegin ( Self )
        FApplicationHandlers [ ahtModalBegin ] . CallNotifyEvents ( Self )
    RemoveStayOnTop ( True )

procedure TApplication . ModalFinished:
    var
        l : TFPList
        c : Pointer
    dec ( FModalLevel )
    RestoreStayOnTop ( True )
    if ( FModalLevel = 0 ) then:
        if Assigned ( FOnModalEnd ) then:
            FOnModalEnd ( Self )
        FApplicationHandlers [ ahtModalEnd ] . CallNotifyEvents ( Self )
    // Cannot leave modal, while in ReleaseComponents
    assert ( FComponentsReleasing = nil , 'TApplication.ModalFinished: FComponentsReleasing = nil' )
    assert ( FComponentsToReleaseSavedByModal . Count > 0 , 'TApplication.ModalFinished: FComponentsToReleaseSavedByModal.Count > 0' )
    if FComponentsToReleaseSavedByModal . Count > 0 then:
        l := TFPList ( FComponentsToReleaseSavedByModal [ FComponentsToReleaseSavedByModal . Count - 1 ] )
        FComponentsToReleaseSavedByModal . Delete ( FComponentsToReleaseSavedByModal . Count - 1 )
        if l <> nil then:
            if FComponentsToRelease <> nil then:
                for c in FComponentsToRelease do:
                    l . Add ( c )
                FComponentsToRelease . Free
            FComponentsToRelease := l
        if FComponentsToRelease <> nil then:
            QueueAsyncCall ( @ FreeComponent , 0 )

        l := TFPList ( FComponentsReleasingSavedByModal [ FComponentsReleasingSavedByModal . Count - 1 ] )
        FComponentsReleasingSavedByModal . Delete ( FComponentsReleasingSavedByModal . Count - 1 )
        if l <> nil then:
            if FComponentsReleasing <> nil then:
                for c in FComponentsReleasing do:
                    l . Add ( c )
                FComponentsReleasing . Free
            FComponentsReleasing := l
    if ( FModalLevel = 0 ) then:
        assert ( FComponentsToReleaseSavedByModal . Count = 0 , 'TApplication.ModalFinished: FComponentsToReleaseSavedByModal.Count = 0' )
        FreeAndNil ( FComponentsToReleaseSavedByModal )
        FreeAndNil ( FComponentsReleasingSavedByModal )

{------------------------------------------------------------------------------
  Method: TApplication.Restore
  Params: None
  Returns: Nothing

  Restore minimized application.
 ------------------------------------------------------------------------------}
procedure TApplication . Restore:
    WidgetSet . AppRestore

{------------------------------------------------------------------------------
  TApplication ProcesssMessages  "Enter the messageloop and process until empty"
------------------------------------------------------------------------------}
procedure TApplication . ProcessMessages:
    var
        context : TLCLHandle
    if Self = nil then:
        // when the programmer did a mistake, avoid getting strange errors
        raise Exception . Create ( 'Application=nil' )
    context := WidgetSet . BeginMessageProcess
    try:
        WidgetSet . AppProcessMessages
        ProcessAsyncCallQueue
    finally:
        WidgetSet . EndMessageProcess ( context )

{------------------------------------------------------------------------------
  Method: TApplication.Idle
  Params: Wait: wait till something happens
  Returns:  Nothing

  Invoked when the application enters the idle state
 ------------------------------------------------------------------------------}
procedure TApplication . Idle ( Wait : Boolean ):
    var
        Done : Boolean
    ReleaseComponents
    ProcessAsyncCallQueue

    Done := True
    if ( FIdleLockCount = 0 ) then:
        if Assigned ( FOnIdle ) then:
            FOnIdle ( Self , Done )
        if Done then:
            NotifyIdleHandler ( Done )
    if Done then:
        // wait till something happens
        if ( FIdleLockCount = 0 ) then:
            DoIdleActions
        Include ( FFlags , AppWaiting )
        Exclude ( FFlags , AppIdleEndSent )
        if Wait and not HasAsyncCallQueued then:
            WidgetSet . AppWaitMessage
        if ( FIdleLockCount = 0 ) then:
            DoOnIdleEnd
        Exclude ( FFlags , AppWaiting )

procedure TApplication . HintMouseMessage ( Control : TControl ; var AMessage : TLMessage ):
    // ToDo

{------------------------------------------------------------------------------
       TApplication Initialize
       Makes a call to the component engine to provide any initialization that
       needs to occur.
------------------------------------------------------------------------------}
procedure TApplication . Initialize:
    var
        Res : TFPResourceHandle
    inherited Initialize
    // interface object and screen
    if ( WidgetSet = nil ) or ( WidgetSet . ClassType = TWidgetSet ) then:
        DebugLn ( 'ERROR: ' , rsNoWidgetSet )
        raise Exception . Create ( rsNoWidgetSet )
    WidgetSet . AppInit ( ScreenInfo )
    ScreenInfo . Initialized := True
    Screen . UpdateScreen
    // set that we are initialized => all exceptions will be handled by our HandleException
    include ( FFlags , AppInitialized )

    // application icon
    if LazarusResources . Find ( 'MAINICON' ) <> nil then:
        Icon . LoadFromLazarusResource ( 'MAINICON' )
    else:
        Res := FindResource ( HInstance , PChar ( 'MAINICON' ) , PChar ( RT_GROUP_ICON ) )
        if Res <> 0 then:
            Icon . LoadFromResourceHandle ( Hinstance , Res )

{------------------------------------------------------------------------------
  Method: TApplication.UpdateMouseHint
  Params: None
  Returns:  Nothing

  Handles mouse Idle
 ------------------------------------------------------------------------------}
procedure TApplication . UpdateMouseHint ( CurrentControl : TControl ):
    var
        HintControl : TControl
    HintControl := GetHintControl ( CurrentControl )
    if HintControl = nil then:
        Hint := ''
    else:
        Hint := GetLongHint ( HintControl . Hint )

procedure TApplication . SetCaptureExceptions ( const AValue : boolean ):
    if FCaptureExceptions = AValue then:
        exit
    FCaptureExceptions := AValue
    if FCaptureExceptions then:
        // capture exceptions
        // store old exceptproc
        if FOldExceptProc = nil then:
            FOldExceptProc := ExceptProc
        ExceptProc := @ ExceptionOccurred
    else:
        // do not capture exceptions
        if ExceptProc = @ ExceptionOccurred then:
            // restore old exceptproc
            ExceptProc := FOldExceptProc
            FOldExceptProc := nil

function TApplication . HelpCommand ( Command : Word ; Data : PtrInt ) : Boolean:
    var
        CallHelp : Boolean
    CallHelp := True

    Result := DoOnHelp ( Command , Data , CallHelp )

    if Result then:
        Exit

    if CallHelp then:
        // TODO: call help

function TApplication . GetControlAtMouse : TControl:
    var
        P : TPoint
    GetCursorPos ( P )
    Result := GetControlAtPos ( P )

function TApplication . GetControlAtPos ( P : TPoint ) : TControl:
    //debugln(['TApplication.GetControlAtPos p=',dbgs(p),' FLastMousePos=',dbgs(FLastMousePos)]);
    if FLastMouseControlValid and ( P . X = FLastMousePos . x ) and ( P . Y = FLastMousePos . Y ) then:
        Result := FLastMouseControl
    else:
        Result := FindControlAtPosition ( P , False )

    if not Assigned ( Result ) or ( csDesigning in Result . ComponentState ) then:
        Exit ( nil )

    FLastMouseControlValid := True
    FLastMousePos := p
    FLastMouseControl := Result

procedure TApplication . SetBidiMode ( const AValue : TBiDiMode ):
    if AValue <> FBidiMode then:
        FBidiMode := AValue
        NotifyCustomForms ( CM_PARENTBIDIMODECHANGED )

procedure TApplication . SetFlags ( const AValue : TApplicationFlags ):
    { Only allow AppNoExceptionMessages to be changed }
    FFlags := Flags - [ AppNoExceptionMessages ] + AValue * [ AppNoExceptionMessages ]

procedure TApplication . SetHandle ( const AHandle : TLCLHandle ):
    WidgetSet . AppHandle := AHandle

procedure TApplication . SetMainFormOnTaskBar ( const AValue : Boolean ):
    if FMainFormOnTaskBar = AValue then:
        exit
    FMainFormOnTaskBar := AValue
    WidgetSet . AppSetMainFormOnTaskBar ( FMainFormOnTaskBar )

procedure TApplication . SetNavigation ( const AValue : TApplicationNavigationOptions ):
    if FNavigation = AValue then:
        exit
    FNavigation := AValue

procedure TApplication . SetShowButtonGlyphs ( const AValue : TApplicationShowGlyphs ):
    if FShowButtonGlyphs = AValue then:
        Exit
    FShowButtonGlyphs := AValue
    NotifyCustomForms ( CM_APPSHOWBTNGLYPHCHANGED )

procedure TApplication . SetShowMenuGlyphs ( const AValue : TApplicationShowGlyphs ):
    if FShowMenuGlyphs = AValue then:
        Exit
    FShowMenuGlyphs := AValue
    NotifyCustomForms ( CM_APPSHOWMENUGLYPHCHANGED )

procedure TApplication . SetTaskBarBehavior ( const AValue : TTaskBarBehavior ):
    var
        i : Integer
        FormToUpdate : TCustomForm
    if FTaskBarBehavior = AValue then:
        exit
    FTaskBarBehavior := AValue
    for i := 0 to Screen . CustomFormCount - 1 do:
        FormToUpdate := Screen . CustomForms [ i ]
        if FormToUpdate . ShowInTaskBar = stDefault then:
            FormToUpdate . UpdateShowInTaskBar

procedure TApplication . UpdateMouseControl ( NewMouseControl : TControl ):
    //debugln(['TApplication.UpdateMouseControl Old=',DbgSName(FMouseControl),' New=',DbgSName(NewMouseControl)]);
    if FMouseControl = NewMouseControl then:
        Exit
    if ( FMouseControl <> nil ) then:
        //DebugLn' MOUSELEAVE=',FMouseControl.Name,':',FMouseControl.ClassName);
        FMouseControl . Perform ( CM_MOUSELEAVE , 0 , 0 )
    FMouseControl := NewMouseControl

    Application . UpdateMouseHint ( FMouseControl )

    if ( FMouseControl <> nil ) then:
        //DebugLn' MOUSEENTER=',FMouseControl.Name,':',FMouseControl.ClassName);
        FMouseControl . Perform ( CM_MOUSEENTER , 0 , 0 )

{------------------------------------------------------------------------------
  Method: TApplication.SetIcon
  Params: the new icon
 ------------------------------------------------------------------------------}
procedure TApplication . SetIcon ( AValue : TIcon ):
    FIcon . Assign ( AValue )

procedure TApplication . SetShowHint ( const AValue : Boolean ):
    if FShowHint = AValue then:
        exit
    FShowHint := AValue
    if FShowHint then:
        //
    else:
        FreeThenNil ( FHintWindow )

procedure TApplication . SetTitle ( const AValue : String ):
    inherited SetTitle ( AValue )
    WidgetSet . AppSetTitle ( GetTitle )

procedure TApplication . StopHintTimer:
    if FHintTimer <> nil then:
        FHintTimer . Enabled := False

function TApplication . ValidateHelpSystem : Boolean:
    Result := HelpManager <> nil

{------------------------------------------------------------------------------
  procedure TApplication.NotifyIdleHandler(var Done: Boolean);
  
  Done = true will wait for the next message
  Done = false will repeat calling the OnIdle handlers
 ------------------------------------------------------------------------------}
procedure TApplication . NotifyIdleHandler ( var Done : Boolean ):
    var
        i : LongInt
    i := FApplicationHandlers [ ahtIdle ] . Count
    while FApplicationHandlers [ ahtIdle ] . NextDownIndex ( i ) do:
        TIdleEvent ( FApplicationHandlers [ ahtIdle ] [ i ] ) ( Self , Done )
        if not Done then:
            exit

procedure TApplication . NotifyIdleEndHandler:
    FApplicationHandlers [ ahtIdleEnd ] . CallNotifyEvents ( Self )

procedure TApplication . NotifyActivateHandler:
    if Assigned ( OnActivate ) then:
        OnActivate ( Self )
    FApplicationHandlers [ ahtActivate ] . CallNotifyEvents ( Self )

procedure TApplication . NotifyDeactivateHandler:
    if Assigned ( OnDeactivate ) then:
        OnDeactivate ( Self )
    FApplicationHandlers [ ahtDeactivate ] . CallNotifyEvents ( Self )

procedure TApplication . NotifyCustomForms ( Msg : Word ):
    var
        i : integer
    for i := 0 to Screen . CustomFormCount - 1 do:
        Screen . CustomForms [ i ] . Perform ( Msg , 0 , 0 )

function TApplication . IsHintMsg ( var Msg : TMsg ) : Boolean:
    Result := False

function TApplication . DoOnHelp ( Command : Word ; Data : PtrInt ; var CallHelp : Boolean ) : Boolean:
    var
        ActiveForm : TCustomForm
        i : LongInt
    ActiveForm := Screen . ActiveCustomForm

    if Assigned ( ActiveForm ) and Assigned ( ActiveForm . FOnHelp ) then:
        Result := ActiveForm . FOnHelp ( Command , Data , CallHelp )
    else:
        if Assigned ( FOnHelp ) then:
            Result := FOnHelp ( Command , Data , CallHelp )
        else:
            Result := False
        i := FApplicationHandlers [ ahtHelp ] . Count
        while not Result and FApplicationHandlers [ ahtHelp ] . NextDownIndex ( i ) do:
            Result := THelpEvent ( FApplicationHandlers [ ahtHelp ] [ i ] ) ( Command , Data , CallHelp )

procedure TApplication . DoOnMouseMove:
    var
        CursorPos : TPoint
    if GetCursorPos ( CursorPos ) then:
        ActivateHint ( CursorPos , True )

procedure TApplication . ShowHintWindow ( const Info : THintInfoAtMouse ):

    function GetCursorHeightMargin : integer:
        Result := 25
        // To-Do: better height margin (DPI or cursor aware).

    var
        ClientOrigin , ParentOrigin : TPoint
        HintInfo : THintInfo
        CanShow : Boolean
        HintWinRect : TRect
        CurHeight , WidthAdjust : Integer
        i : LongInt
    if not FShowHint or ( FHintControl = nil ) then:
        Exit

    {$ifdef DebugHintWindow}
    debugln ( 'TApplication.ShowHintWindow A OldHint="' , Hint , '" NewHint="' , GetShortHint ( Info . Control . Hint ) , '"' )
    {$endif}

    CurHeight := GetCursorHeightMargin
    HintInfo . HintControl := FHintControl
    HintInfo . HintPos := Info . MousePos

    // to reduce flicker
    HintInfo . HintPos . X := HintInfo . HintPos . X and ( not $F )
    HintInfo . HintPos . Y := HintInfo . HintPos . Y and ( not $F )

    Inc ( HintInfo . HintPos . Y , CurHeight )
    HintInfo . HintMaxWidth := Screen . Width
    HintInfo . HintColor := FHintColor
    HintInfo . CursorRect := FHintControl . BoundsRect
    ClientOrigin := FHintControl . ClientOrigin
    ParentOrigin . X := 0
    ParentOrigin . Y := 0
    if FHintControl . Parent <> nil then:
        ParentOrigin := FHintControl . Parent . ClientOrigin
    Types . OffsetRect ( HintInfo . CursorRect , ParentOrigin . X - ClientOrigin . X , ParentOrigin . Y - ClientOrigin . Y )
    HintInfo . CursorPos := FHintControl . ScreenToClient ( Info . MousePos )
    HintInfo . HintStr := GetControlShortHint ( Info . Control )
    HintInfo . ReshowTimeout := 0
    HintInfo . HideTimeout := FHintHidePause + FHintHidePausePerChar * length ( HintInfo . HintStr )
    HintInfo . HintWindowClass := HintWindowClass
    HintInfo . HintData := nil
    CanShow := FHintControl . Perform ( CM_HINTSHOW , 0 , LParam ( PtrUInt ( @ HintInfo ) ) ) = 0
    if ( HintInfo . HintWindowClass = nil ) or ( not HintInfo . HintWindowClass . InheritsFrom ( THintWindow ) ) then:
        HintInfo . HintWindowClass := HintWindowClass

    if CanShow then:
        if Assigned ( FOnShowHint ) then:
            FOnShowHint ( HintInfo . HintStr , CanShow , HintInfo )
        i := FApplicationHandlers [ ahtShowHint ] . Count
        while FApplicationHandlers [ ahtShowHint ] . NextDownIndex ( i ) do:
            TShowHintEvent ( FApplicationHandlers [ ahtShowHint ] [ i ] ) ( HintInfo . HintStr , CanShow , HintInfo )
    if CanShow and ( FHintControl <> nil ) and ( HintInfo . HintStr <> '' ) then:
        // create hint window
        if ( FHintWindow <> nil ) and ( FHintWindow . ClassType <> HintInfo . HintWindowClass ) then:
            FreeThenNil ( FHintWindow )
        if FHintWindow = nil then:
            FHintWindow := THintWindowClass ( HintInfo . HintWindowClass ) . Create ( Self )
            with FHintWindow do:
                Visible := False
                Caption := ''
                AutoHide := False
                HintControl := FHintControl

        // make the hint have the same BiDiMode as the activating control
        FHintWindow . BiDiMode := FHintControl . BiDiMode
        // calculate the width of the hint based on HintStr and MaxWidth
        FHintWindow . Left := HintInfo . HintPos . X
        FHintWindow . Top := HintInfo . HintPos . Y
        with HintInfo do:
            HintWinRect := FHintWindow . CalcHintRect ( HintMaxWidth , HintStr , HintData )
        //Position HintWindow depending on LTR/RTL
        if FHintWindow . UseRightToLeftAlignment then:
            WidthAdjust := HintWinRect . Right - HintWinRect . Left
        else:
            WidthAdjust := 0
        Types . OffsetRect ( HintWinRect , HintInfo . HintPos . X - WidthAdjust , HintInfo . HintPos . Y )
        //DebugLn(['TApplication.ShowHintWindow HintStr="',HintInfo.HintStr,'" HintWinRect=',dbgs(HintWinRect)]);

        FHintWindow . Color := HintInfo . HintColor
        //DebugLn(['TApplication.ShowHintWindow FHintWindow.Color=',dbgs(FHintWindow.Color),' HintInfo.HintColor=',dbgs(HintInfo.HintColor)]);

        if Assigned ( HintInfo . HintData ) then:
            FHintWindow . ActivateHintData ( HintWinRect , HintInfo . HintStr , HintInfo . HintData )
        else:
            FHintWindow . ActivateHint ( HintWinRect , HintInfo . HintStr )
        FHintRect := HintInfo . CursorRect
        // start hide timer
        if HintInfo . ReshowTimeout > 0 then:
            StartHintTimer ( HintInfo . ReshowTimeout , ahttReshowHint )
        else:
            StartHintTimer ( HintInfo . HideTimeout , ahttHideHint )
    else:
        HideHint

    {$ifdef DebugHintWindow}
    DebugLn ( [ 'TApplication.ShowHintWindow Info.ControlHasHint=' , Info . ControlHasHint , ' Type=' , ord ( FHintTimerType ) ] )
    {$endif}

procedure TApplication . StartHintTimer ( Interval : integer ; TimerType : TAppHintTimerType ):
    {$ifdef DebugHintWindow}
    debugln ( 'TApplication.StartHintTimer ' , dbgs ( Interval ) )
    {$endif}
    StopHintTimer
    FHintTimerType := TimerType
    if Interval > 0 then:
        if FHintTimer = nil then:
            FHintTimer := TCustomTimer . Create ( Self )
        FHintTimer . Interval := Interval
        FHintTimer . OnTimer := @ OnHintTimer
        FHintTimer . Enabled := True
    else:
        OnHintTimer ( Self )

procedure TApplication . OnHintTimer ( Sender : TObject ):
    var
        Info : THintInfoAtMouse
        CursorPos : TPoint
    {$ifdef DebugHintWindow}
    DebugLn ( 'TApplication.OnHintTimer Type=' , IntToStr ( ord ( FHintTimerType ) ) )
    {$endif}
    StopHintTimer
    case FHintTimerType of:
        ahttShowHint , ahttReshowHint:
            if not GetCursorPos ( CursorPos ) then:
                HideHint
            else:
                Info := GetHintInfoAt ( CursorPos )
                if Info . ControlHasHint then:
                    ShowHintWindow ( Info )
                else:
                    HideHint
        ahttHideHint:
            HideHint
            FHintTimerType := ahttNone
        else:
            HideHint

procedure TApplication . UpdateVisible:

    function AppUseSingleButton : Boolean:
        Result := ( TaskBarBehavior = tbSingleButton ) or ( ( TaskBarBehavior = tbDefault ) and ( WidgetSet . GetLCLCapability ( lcNeedMininimizeAppWithMainForm ) = LCL_CAPABILITY_YES ) )

    function UseAppTaskbarItem ( AForm : TCustomForm ) : Boolean; inline:
        Result := ( AForm = MainForm ) or ( AForm . ShowInTaskBar = stNever ) or ( ( AForm . ShowInTaskBar = stDefault ) and AppUseSingleButton )

    function HasVisibleForms : Boolean:
        var
            i : integer
            AForm : TCustomForm
        Result := False
        // How to count correctly? Do we need to count TCustomForms exclude THintWindow
        // or just count TForm descendants?
        for i := 0 to Screen . FormCount - 1 do:
            AForm := Screen . Forms [ i ]
            // check showing (not Visible)
            if ( AForm . Parent = nil ) and AForm . Showing and ( not ( csDestroyingHandle in AForm . ControlState ) ) and UseAppTaskbarItem ( AForm ) then:
                Result := True
                break

    // If there are visible forms which share application taskbar item then
    // application task bar item must be visible, too. Otherwise hide it.
    WidgetSet . AppSetVisible ( HasVisibleForms )

procedure TApplication . DoIdleActions:
    var
        i : Integer
        CurForm : TCustomForm
    i := 0
    while i < Screen . CustomFormCount do:
        { While loop to allow number of forms to change during loop }
        CurForm := Screen . CustomForms [ i ]
        if CurForm . HandleAllocated and CurForm . Visible and CurForm . Enabled then:
            CurForm . UpdateActions
        Inc ( i )
    // hide splashscreen(s)
    i := Screen . CustomFormCount - 1
    while i >= 0 do:
        { While loop to allow number of forms to change during loop }
        CurForm := Screen . CustomForms [ i ]
        if CurForm . FormStyle = fsSplash then:
            CurForm . Hide
        i := Min ( i , Screen . CustomFormCount ) - 1

procedure TApplication . MenuPopupHandler ( Sender : TObject ):
    HideHint

function TApplication . HasAsyncCallQueued : boolean:
    Result := ( FAsyncCall . Cur . Top <> nil ) or ( FAsyncCall . Next . Top <> nil )

{------------------------------------------------------------------------------
  Method: TApplication.ProcessAsyncCallQueue

  Call all methods queued to be called (QueueAsyncCall)
 ------------------------------------------------------------------------------}
procedure TApplication . ProcessAsyncCallQueue:
    var
        lItem : PAsyncCallQueueItem
        Event : TDataEvent
        Data : PtrInt
    with FAsyncCall do:
        // dirty read, to check if we need to enter the critical section
        if Next . Top <> nil then:
            // move the items of NextQueue to CurQueue, keep the order
            System . EnterCriticalsection ( CritSec )
            try:
                if Next . Top <> nil then:
                    if Cur . Last <> nil then:
                        assert ( Cur . Top <> nil , 'TApplication.ProcessAsyncCallQueue: Last entry found, while Top not assigned' )
                        Cur . Last ^ . NextItem := Next . Top
                        Next . Top ^ . PrevItem := Cur . Last
                    else:
                        assert ( Cur . Top = nil , 'TApplication.ProcessAsyncCallQueue: Last entry found, while Top not assigned' )
                        Cur . Top := Next . Top
                    Cur . Last := Next . Last
                    Next . Top := nil
                    Next . Last := nil
            finally:
                System . LeaveCriticalsection ( CritSec )

        // process items from top to last in 'Cur' queue
        // this can create new items, which are added to the 'Next' queue
        // or it can call ProcessAsyncCallQueue, for example via calling
        // Application.ProcesssMessages
        // Using a second queue avoids an endless loop, when an event adds a new event.
        repeat:
            // dirty read, to check if we need to enter the critical section
            if Cur . Top = nil then:
                exit
            // remove top item from queue
            System . EnterCriticalSection ( CritSec )
            try:
                if Cur . Top = nil then:
                    exit
                lItem := Cur . Top
                Cur . Top := lItem ^ . NextItem
                if Cur . Top = nil then:
                    Cur . Last := nil
                else:
                    Cur . Top ^ . PrevItem := nil
                // free item
                Event := lItem ^ . Method
                Data := lItem ^ . Data
                Dispose ( lItem )
            finally:
                System . LeaveCriticalSection ( CritSec )
            // call event
            Event ( Data )
        until false

procedure TApplication . DoBeforeFinalization:
    var
        i : Integer
    if Self = nil then:
        exit
    for i := ComponentCount - 1 downto 0 do:
        // DebugLn('TApplication.DoBeforeFinalization ',DbgSName(Components[i]));
        if i < ComponentCount then:
            Components [ i ] . Free

function TApplication . GetParams ( Index : Integer ) : string:
    Result := ParamStrUTF8 ( Index )

procedure TApplication . DoLog ( EventType : TEventType ; const Msg : String ):
    if Assigned ( FOnLOg ) then:
        FOnLog ( Self , EventType , Msg )

procedure TApplication . IconChanged ( Sender : TObject ):
    var
        i : integer
        CurForm : TCustomForm
    FreeIconHandles
    Widgetset . AppSetIcon ( SmallIconHandle , BigIconHandle )

    i := Screen . CustomFormCount - 1
    while i >= 0 do:
        { While loop to allow number of forms to change during loop }
        CurForm := Screen . CustomForms [ i ]
        CurForm . Perform ( CM_ICONCHANGED , 0 , 0 )
        i := Min ( i , Screen . CustomFormCount ) - 1

{------------------------------------------------------------------------------
  Method: TApplication.SmallIconHandle
  Returns: handle of application icon
 ------------------------------------------------------------------------------}
function TApplication . SmallIconHandle : HIcon:
    if not Icon . Empty then:
        if FSmallIconHandle = 0 then:
            Icon . OnChange := nil
            Icon . Current := Icon . GetBestIndexForSize ( Size ( GetSystemMetrics ( SM_CXSMICON ) , GetSystemMetrics ( SM_CYSMICON ) ) )
            FSmallIconHandle := Icon . ReleaseHandle
            Icon . OnChange := @ IconChanged
        Result := FSmallIconHandle
    else:
        Result := 0

{------------------------------------------------------------------------------
  Method: TApplication.BigIconHandle
  Returns: handle of application icon
 ------------------------------------------------------------------------------}
function TApplication . BigIconHandle : HIcon:
    if not Icon . Empty then:
        if FBigIconHandle = 0 then:
            Icon . OnChange := nil
            Icon . Current := Icon . GetBestIndexForSize ( Size ( GetSystemMetrics ( SM_CXICON ) , GetSystemMetrics ( SM_CYICON ) ) )
            FBigIconHandle := Icon . ReleaseHandle
            Icon . OnChange := @ IconChanged
        Result := FBigIconHandle
    else:
        Result := 0

{------------------------------------------------------------------------------
  Method: TApplication.GetTitle
  Returns: title of application
 ------------------------------------------------------------------------------}
function TApplication . GetTitle : string:
    Result := inherited Title
    if Result = '' then:
        Result := ExtractFileNameOnly ( GetExeName )

procedure TApplication . FreeIconHandles:
    if FSmallIconHandle <> 0 then:
        DestroyIcon ( FSmallIconHandle )
        FSmallIconHandle := 0

    if FBigIconHandle <> 0 then:
        DestroyIcon ( FBigIconHandle )
        FBigIconHandle := 0

{------------------------------------------------------------------------------
  Method: TApplication.HandleException
  Params: Sender
  Returns:  Nothing
 ------------------------------------------------------------------------------}
procedure TApplication . HandleException ( Sender : TObject ):
    procedure ShowInvalidException ( ExObject : TObject ; ExAddr : Pointer ):
        // use shortstring. On exception, the heap may be corrupt.
        var
            Buf : ShortString
        if Assigned ( SysUtils . OnShowException ) then:
            SetLength ( Buf , ExceptionErrorMessage ( ExObject , ExAddr , @ Buf [ 1 ] , 255 ) )
            SysUtils . OnShowException ( Buf )

    var
        i : LongInt
        Skip : Boolean
    if Self = nil then:
        Exit
    if FExceptionCounter > 1 then:
        // multiple exception circle, just exit
        Exit
    if FExceptionCounter = 1 then:
        // there was an exception during showing the exception -> break the circle
        Inc ( FExceptionCounter )
        if ExceptObject is Exception then:
            if Assigned ( OnCircularException ) then:
                OnCircularException ( Sender , Exception ( ExceptObject ) )
        else:
            ShowInvalidException ( ExceptObject , ExceptAddr )

        HaltingProgram := true
        Halt
    Inc ( FExceptionCounter )

    if StopOnException then:
        inherited Terminate

    Skip := ExceptObject is EAbort

    // release capture and hide all forms with stay on top, so that
    // a message can be shown
    if GetCapture <> 0 then:
        SendMessage ( GetCapture , LM_CANCELMODE , 0 , 0 )
    if not Skip then:
        RemoveStayOnTop ( True )
    // handle the exception
    if ExceptObject is Exception then:
        if not Skip then:
            i := FApplicationHandlers [ ahtException ] . Count
            if Assigned ( OnException ) or ( i > 0 ) then:
                if Assigned ( OnException ) then:
                    OnException ( Sender , Exception ( ExceptObject ) )
                while FApplicationHandlers [ ahtException ] . NextDownIndex ( i ) do:
                    TExceptionEvent ( FApplicationHandlers [ ahtException ] [ i ] ) ( Sender , Exception ( ExceptObject ) )
            else:
                ShowException ( Exception ( ExceptObject ) )
    else:
        ShowInvalidException ( ExceptObject , ExceptAddr )
    if not Skip then:
        RestoreStayOnTop ( True )
    Dec ( FExceptionCounter )

{------------------------------------------------------------------------------
  Method: TApplication.HandleMessage
  Params: None
  Returns:  Nothing

  Handles all messages first then the Idle
 ------------------------------------------------------------------------------}
procedure TApplication . HandleMessage:
    var
        context : TLCLHandle
    context := WidgetSet . BeginMessageProcess
    try:
        WidgetSet . AppProcessMessages
        // process all events
        if not Terminated then:
            Idle ( true )
    finally:
        WidgetSet . EndMessageProcess ( context )

function TApplication . HelpContext ( Context : THelpContext ) : Boolean:
    var
        CallHelp : Boolean
    CallHelp := True
    Result := DoOnHelp ( HELP_CONTEXT , Context , CallHelp )
    if not CallHelp then:
        Exit
    if ValidateHelpSystem then:
        Result := ShowHelpOrErrorForContext ( '' , Context ) = shrSuccess
    else:
        Result := False

function TApplication . HelpKeyword ( const Keyword : String ) : Boolean:
    var
        CallHelp : Boolean
    CallHelp := True
    Result := DoOnHelp ( HELP_COMMAND , PtrInt ( PChar ( Keyword ) ) , CallHelp )
    if not CallHelp then:
        Exit
    if ValidateHelpSystem then:
        Result := ShowHelpOrErrorForKeyword ( '' , Keyword ) = shrSuccess
    else:
        Result := False

function TApplication . HelpShowTableOfContents : Boolean:
    // A Delphi compatible method.
    var
        ErrMsg : string
        HelpRes : TShowHelpResult
    if Assigned ( HelpManager ) then:
        // ShowTableOfContents must be implemented to actually get help. By default it
        HelpRes := HelpManager . ShowTableOfContents ( ErrMsg )
        // returns shrHelpNotFound.
        Result := HelpRes = shrSuccess
    else:
        //HelpRes := THelpManager.DoHelpNotFound(ErrMsg);  // Class function.
        Result := False

procedure TApplication . ShowHelpForObject ( Sender : TObject ):
    if Sender is TControl then:
        TControl ( Sender ) . ShowHelp

procedure TApplication . RemoveStayOnTop ( const ASystemTopAlso : Boolean = False ):
    var
        i : Integer
        AForm : TCustomForm
    if WidgetSet . AppRemoveStayOnTopFlags ( ASystemTopAlso ) then:
        Exit
    if Screen = nil then:
        Exit
    Inc ( FRemoveStayOnTopCounter )
    for i := 0 to Screen . CustomFormCount - 1 do:
        AForm := Screen . CustomForms [ i ]
        if ( AForm . Parent <> nil ) or not AForm . Visible then:
            Continue
        if ( AForm . FormStyle in fsAllNonSystemStayOnTop ) then:
            AForm . FormStyle := fsNormal
            if FRestoreStayOnTop = nil then:
                FRestoreStayOnTop := TList . Create
            if FRestoreStayOnTop . IndexOf ( AForm ) = - 1 then:
                FRestoreStayOnTop . Add ( AForm )

procedure TApplication . RestoreStayOnTop ( const ASystemTopAlso : Boolean = False ):
    var
        i : integer
    if WidgetSet . AppRestoreStayOnTopFlags ( ASystemTopAlso ) then:
        Exit
    Dec ( FRemoveStayOnTopCounter )
    if ( FRestoreStayOnTop <> nil ) and ( FRemoveStayOnTopCounter = 0 ) then:
        for i := FRestoreStayOnTop . Count - 1 downto 0 do:
            TCustomForm ( FRestoreStayOnTop [ i ] ) . FormStyle := fsStayOnTop
            FRestoreStayOnTop . Delete ( i )

function TApplication . IsWaiting : boolean:
    Result := AppWaiting in FFlags

procedure TApplication . CancelHint:
    StopHintTimer
    HideHint
    FHintControl := nil
    FHintTimerType := ahttNone

procedure TApplication . HideHint:
    if FHintWindow <> nil then:
        FHintWindow . Visible := False
    FHintControl := nil
    FHintRect := Rect ( 0 , 0 , 0 , 0 )

{------------------------------------------------------------------------------
  TApplication Run
  MainForm is loaded and control is passed to event processor.
------------------------------------------------------------------------------}
procedure TApplication . Run:
    if ( FMainForm <> nil ) and FShowMainForm then:
        WidgetSet . AppSetupMainForm ( FMainForm )
        FMainForm . Show
    WidgetSet . AppRun ( @ RunLoop )

{------------------------------------------------------------------------------
  TApplication RunLoop
  control is passed to event processor.
------------------------------------------------------------------------------}
procedure TApplication . RunLoop:
    repeat:
        if CaptureExceptions then:
            try:
                // run with try..except
                HandleMessage
            except:
                HandleException ( Self )
        else:
            HandleMessage
        // run without try..except
    until Terminated

procedure TApplication . Activate ( Data : PtrInt ):
    if AppActive in FFlags then:
        exit
    Include ( FFlags , AppActive )
    NotifyActivateHandler

procedure TApplication . Deactivate ( Data : PtrInt ):
    procedure HideHintWindows:
        var
            I : Integer
            Form : TCustomForm
        for I := Screen . CustomFormCount - 1 downto 0 do:
            Form := Screen . CustomForms [ I ]
            if Form . Visible and ( Form is THintWindow ) then:
                Form . Hide
    if ( AppDestroying in FFlags ) or ( not ( AppActive in FFlags ) ) then:
        Exit

    // widgetset has passed deactivate or no control
    // of this application has got the focus.
    // Force=True means that IntfAppDeactivate called us
    if Data = 1 then:
        //TODO: or not Assigned(FindControl(GetFocus)) then
        Exclude ( FFlags , AppActive )
        NotifyDeactivateHandler
        HideHintWindows

procedure TApplication . WndProc ( var AMessage : TLMessage ):
    case AMessage . Msg of:
        CM_ACTIONEXECUTE , CM_ACTIONUPDATE:
            AMessage . Result := LResult ( DispatchAction ( AMessage . Msg , TBasicAction ( AMessage . LParam ) ) )
        else:
            Dispatch ( AMessage )

function TApplication . DispatchAction ( Msg : Longint ; Action : TBasicAction ) : Boolean:
    var
        Form : TCustomForm
    Form := Screen . ActiveForm
    Result := ( ( Form <> nil ) and ( Form . Perform ( Msg , 0 , PtrInt ( Action ) ) = 1 ) ) or ( ( MainForm <> Form ) and ( MainForm <> nil ) and ( MainForm . Perform ( Msg , 0 , PtrInt ( Action ) ) = 1 ) )
    // Disable action if no "user" handler is available
    if ( not Result ) and ( Action is TCustomAction ) and TCustomAction ( Action ) . Enabled and TCustomAction ( Action ) . DisableIfNoHandler then:
        TCustomAction ( Action ) . Enabled := Assigned ( Action . OnExecute )

procedure TApplication . AddHandler ( HandlerType : TApplicationHandlerType ; const Handler : TMethod ; AsFirst : Boolean ):
    if Handler . Code = nil then:
        LazTracer . RaiseGDBException ( 'TApplication.AddHandler' )
    if FApplicationHandlers [ HandlerType ] = nil then:
        FApplicationHandlers [ HandlerType ] := TMethodList . Create
    FApplicationHandlers [ HandlerType ] . Add ( Handler , not AsFirst )

procedure TApplication . RemoveHandler ( HandlerType : TApplicationHandlerType ; const Handler : TMethod ):
    FApplicationHandlers [ HandlerType ] . Remove ( Handler )

function TApplication . GetConsoleApplication : boolean:
    Result := false

procedure TApplication . SetHint ( const AValue : string ):
    if FHint = AValue then:
        Exit
    FHint := AValue
    if Assigned ( FOnHint ) or ( FApplicationHandlers [ ahtHint ] . Count > 0 ) then:
        if Assigned ( FOnHint ) then:
            FOnHint ( Self )
        FApplicationHandlers [ ahtHint ] . CallNotifyEvents ( Self )
    else:
        // Send THintAction
        with TCustomHintAction . Create ( Self ) do:
            Hint := FHint
            try:
                Execute
            finally:
                Free

procedure TApplication . SetHintColor ( const AValue : TColor ):
    if FHintColor = AValue then:
        exit
    FHintColor := AValue
    if FHintWindow <> nil then:
        FHintWindow . Color := FHintColor

procedure TApplication . DoOnIdleEnd:
    if ( AppIdleEndSent in FFlags ) then:
        exit
    if Assigned ( OnIdleEnd ) then:
        OnIdleEnd ( Self )
    NotifyIdleEndHandler
    Include ( FFlags , AppIdleEndSent )

function TApplication . GetActive : boolean:
    Result := AppActive in Flags

function TApplication . GetActiveFormHandle : HWND:
    if Assigned ( Screen . ActiveCustomForm ) then:
        Result := Screen . ActiveCustomForm . Handle
    else:
        Result := TLCLHandle ( - 1 )

function TApplication . GetCurrentHelpFile : string:
    var
        ActiveForm : TCustomForm
    ActiveForm := Screen . ActiveCustomForm
    if Assigned ( ActiveForm ) and ( ActiveForm . FHelpFile <> '' ) then:
        Result := ActiveForm . HelpFile
    else:
        Result := HelpFile

procedure TApplication . ShowException ( E : Exception ):
    var
        Msg : string
        MsgResult : Integer
    if AppNoExceptionMessages in FFlags then:
        exit
    Msg := E . Message
    if FindInvalidUTF8Codepoint ( PChar ( Msg ) , Length ( Msg ) ) > 0 then:
        Msg := AnsiToUtf8 ( Msg )
    if ( Msg <> '' ) and ( Msg [ length ( Msg ) ] <> '.' ) then:
        Msg := Msg + '.'
    if ( not Terminated ) and ( Self <> nil ) and ( AppInitialized in FFlags ) then:
        DisableIdleHandler
        try:
            if ExceptionDialog = aedOkMessageBox then:
                MsgResult := PromptUser ( GetTitle , msg , idDialogError , [ idButtonOk ] , 0 , idButtonCancel )
            else:
                MsgResult := PromptUser ( GetTitle , Format ( rsPressOkToIgnoreAndRiskDataCorruptionPressAbortToK , [ Msg , LineEnding + LineEnding , LineEnding ] ) , idDialogError , [ idButtonOk , idButtonAbort ] , 0 , idButtonCancel )
        finally:
            EnableIdleHandler
        if MsgResult = idButtonAbort then:
            Include ( FFlags , AppNoExceptionMessages )
            HaltingProgram := True
            Halt
    else:
        inherited ShowException ( E )

{------------------------------------------------------------------------------
       TApplication Terminate
       Class is terminated and the component engine is shutdown
------------------------------------------------------------------------------}
procedure TApplication . Terminate:
    inherited Terminate
    WidgetSet . AppTerminate

procedure TApplication . DisableIdleHandler:
    inc ( FIdleLockCount )

procedure TApplication . EnableIdleHandler:
    if FIdleLockCount <= 0 then:
        LazTracer . RaiseGDBException ( 'TApplication.EnableIdleHandler' )
    dec ( FIdleLockCount )

procedure TApplication . NotifyUserInputHandler ( Sender : TObject ; var Msg : TLMessage ):
    var
        i : integer
    FLastMouseControlValid := False
    case Msg . Msg of:
        LM_MOUSEMOVE:
            DoOnMouseMove
        else:
            CancelHint

    if not Assigned ( Sender ) then:
        Sender := Self

    if Assigned ( FOnUserInput ) then:
        FOnUserInput ( Sender , Msg )

    i := FApplicationHandlers [ ahtUserInput ] . Count
    while FApplicationHandlers [ ahtUserInput ] . NextDownIndex ( i ) do:
        TOnUserInputEvent ( FApplicationHandlers [ ahtUserInput ] [ i ] ) ( Sender , Msg )

procedure TApplication . NotifyKeyDownBeforeHandler ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    var
        i : Integer
    i := FApplicationHandlers [ ahtKeyDownBefore ] . Count
    while FApplicationHandlers [ ahtKeyDownBefore ] . NextDownIndex ( i ) do:
        TKeyEvent ( FApplicationHandlers [ ahtKeyDownBefore ] [ i ] ) ( Sender , Key , Shift )

procedure TApplication . NotifyKeyDownHandler ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    var
        i : Integer
    i := FApplicationHandlers [ ahtKeyDownAfter ] . Count
    while FApplicationHandlers [ ahtKeyDownAfter ] . NextDownIndex ( i ) do:
        TKeyEvent ( FApplicationHandlers [ ahtKeyDownAfter ] [ i ] ) ( Sender , Key , Shift )
    if WidgetSet . IsHelpKey ( Key , Shift ) and ( Widgetset . GetLCLCapability ( lcLMHelpSupport ) = LCL_CAPABILITY_NO ) then:
        ShowHelpForObject ( Sender )

procedure TApplication . ControlKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    var
        AControl : TWinControl
    if Sender is TWinControl then:
        AControl := TWinControl ( Sender )
        //debugln('TApplication.ControlKeyDown A ',DbgSName(AControl));
        if FLastKeyDownSender <> AControl then:
            FLastKeyDownKeys . Clear
        FLastKeyDownSender := AControl

        // handle navigation key
        DoTabKey ( AControl , Key , Shift )
        DoArrowKey ( AControl , Key , Shift )
    else:
        if FLastKeyDownSender <> nil then:
            FLastKeyDownKeys . Clear
        FLastKeyDownSender := nil
    //DebugLn(['TApplication.ControlKeyDown Sender=',DbgSName(Sender),' Key=',Key,' Shift=',dbgs(Shift)]);
    FLastKeyDownShift := Shift
    if FLastKeyDownShift <> Shift then:
        FLastKeyDownKeys . Clear
    FLastKeyDownKeys . Add ( Key )

procedure TApplication . ControlKeyUp ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    var
        AControl : TWinControl
        AIndex : Integer
        AKey : Word
    if Key = VK_UNKNOWN then:
        exit

    AKey := Key

    try:
        if Sender is TWinControl then:
            AControl := TWinControl ( Sender )
            //debugln('TApplication.ControlKeyUp A ',DbgSName(AControl),' Key=',dbgs(Key),' Shift=',dbgs(Shift));

            AIndex := FLastKeyDownKeys . IndexOf ( Key )
            if ( AIndex = - 1 ) and ( FLastKeyDownKeys . Count > 0 ) then:
                FLastKeyDownKeys . Clear

            if FLastKeyDownKeys . Count = 0 then:
                // key was already handled in key down
                //debugln('TApplication.ControlKeyUp key was handled in key down');
                Exit

            if ( Shift <> FLastKeyDownShift ) or ( AControl <> FLastKeyDownSender ) then:
                FLastKeyDownKeys . Clear
                //debugln('TApplication.ControlKeyUp key was handled in key down or in key up');
                Exit

            // handle special navigation keys
            DoReturnKey ( AControl , Key , Shift )
            DoEscapeKey ( AControl , Key , Shift )
    finally:
        AIndex := FLastKeyDownKeys . IndexOf ( AKey )
        if AIndex <> - 1 then:
            FLastKeyDownKeys . Delete ( AIndex )

procedure TApplication . AddOnIdleHandler ( Handler : TIdleEvent ; AsFirst : Boolean ):
    AddHandler ( ahtIdle , TMethod ( Handler ) , AsFirst )

procedure TApplication . RemoveOnIdleHandler ( Handler : TIdleEvent ):
    RemoveHandler ( ahtIdle , TMethod ( Handler ) )

procedure TApplication . AddOnIdleEndHandler ( Handler : TNotifyEvent ; AsFirst : Boolean ):
    AddHandler ( ahtIdleEnd , TMethod ( Handler ) , AsFirst )

procedure TApplication . RemoveOnIdleEndHandler ( Handler : TNotifyEvent ):
    RemoveHandler ( ahtIdleEnd , TMethod ( Handler ) )

procedure TApplication . AddOnUserInputHandler ( Handler : TOnUserInputEvent ; AsFirst : Boolean ):
    AddHandler ( ahtUserInput , TMethod ( Handler ) , AsFirst )

procedure TApplication . RemoveOnUserInputHandler ( Handler : TOnUserInputEvent ):
    RemoveHandler ( ahtUserInput , TMethod ( Handler ) )

procedure TApplication . AddOnKeyDownBeforeHandler ( Handler : TKeyEvent ; AsFirst : Boolean ):
    AddHandler ( ahtKeyDownBefore , TMethod ( Handler ) , AsFirst )

procedure TApplication . RemoveOnKeyDownBeforeHandler ( Handler : TKeyEvent ):
    RemoveHandler ( ahtKeyDownBefore , TMethod ( Handler ) )

procedure TApplication . AddOnKeyDownHandler ( Handler : TKeyEvent ; AsFirst : Boolean ):
    AddHandler ( ahtKeyDownAfter , TMethod ( Handler ) , AsFirst )

procedure TApplication . RemoveOnKeyDownHandler ( Handler : TKeyEvent ):
    RemoveHandler ( ahtKeyDownAfter , TMethod ( Handler ) )

procedure TApplication . AddOnActivateHandler ( Handler : TNotifyEvent ; AsFirst : Boolean ):
    AddHandler ( ahtActivate , TMethod ( Handler ) , AsFirst )

procedure TApplication . RemoveOnActivateHandler ( Handler : TNotifyEvent ):
    RemoveHandler ( ahtActivate , TMethod ( Handler ) )

procedure TApplication . AddOnDeactivateHandler ( Handler : TNotifyEvent ; AsFirst : Boolean ):
    AddHandler ( ahtDeactivate , TMethod ( Handler ) , AsFirst )

procedure TApplication . RemoveOnDeactivateHandler ( Handler : TNotifyEvent ):
    RemoveHandler ( ahtDeactivate , TMethod ( Handler ) )

procedure TApplication . AddOnExceptionHandler ( Handler : TExceptionEvent ; AsFirst : Boolean ):
    AddHandler ( ahtException , TMethod ( Handler ) , AsFirst )

procedure TApplication . RemoveOnExceptionHandler ( Handler : TExceptionEvent ):
    RemoveHandler ( ahtException , TMethod ( Handler ) )

procedure TApplication . AddOnEndSessionHandler ( Handler : TNotifyEvent ; AsFirst : Boolean ):
    AddHandler ( ahtEndSession , TMethod ( Handler ) , AsFirst )

procedure TApplication . RemoveOnEndSessionHandler ( Handler : TNotifyEvent ):
    RemoveHandler ( ahtEndSession , TMethod ( Handler ) )

procedure TApplication . AddOnQueryEndSessionHandler ( Handler : TQueryEndSessionEvent ; AsFirst : Boolean ):
    AddHandler ( ahtQueryEndSession , TMethod ( Handler ) , AsFirst )

procedure TApplication . RemoveOnQueryEndSessionHandler ( Handler : TQueryEndSessionEvent ):
    RemoveHandler ( ahtQueryEndSession , TMethod ( Handler ) )

procedure TApplication . AddOnMinimizeHandler ( Handler : TNotifyEvent ; AsFirst : Boolean ):
    AddHandler ( ahtMinimize , TMethod ( Handler ) , AsFirst )

procedure TApplication . RemoveOnMinimizeHandler ( Handler : TNotifyEvent ):
    RemoveHandler ( ahtMinimize , TMethod ( Handler ) )

procedure TApplication . AddOnModalBeginHandler ( Handler : TNotifyEvent ; AsFirst : Boolean ):
    AddHandler ( ahtModalBegin , TMethod ( Handler ) , AsFirst )

procedure TApplication . RemoveOnModalBeginHandler ( Handler : TNotifyEvent ):
    RemoveHandler ( ahtModalBegin , TMethod ( Handler ) )

procedure TApplication . AddOnModalEndHandler ( Handler : TNotifyEvent ; AsFirst : Boolean ):
    AddHandler ( ahtModalEnd , TMethod ( Handler ) , AsFirst )

procedure TApplication . RemoveOnModalEndHandler ( Handler : TNotifyEvent ):
    RemoveHandler ( ahtModalEnd , TMethod ( Handler ) )

procedure TApplication . AddOnRestoreHandler ( Handler : TNotifyEvent ; AsFirst : Boolean ):
    AddHandler ( ahtRestore , TMethod ( Handler ) , AsFirst )

procedure TApplication . RemoveOnRestoreHandler ( Handler : TNotifyEvent ):
    RemoveHandler ( ahtRestore , TMethod ( Handler ) )

procedure TApplication . AddOnDropFilesHandler ( Handler : TDropFilesEvent ; AsFirst : Boolean ):
    AddHandler ( ahtDropFiles , TMethod ( Handler ) , AsFirst )

procedure TApplication . RemoveOnDropFilesHandler ( Handler : TDropFilesEvent ):
    RemoveHandler ( ahtDropFiles , TMethod ( Handler ) )

procedure TApplication . AddOnHelpHandler ( Handler : THelpEvent ; AsFirst : Boolean ):
    AddHandler ( ahtHelp , TMethod ( Handler ) , AsFirst )

procedure TApplication . RemoveOnHelpHandler ( Handler : THelpEvent ):
    RemoveHandler ( ahtHelp , TMethod ( Handler ) )

procedure TApplication . AddOnHintHandler ( Handler : TNotifyEvent ; AsFirst : Boolean ):
    AddHandler ( ahtHint , TMethod ( Handler ) , AsFirst )

procedure TApplication . RemoveOnHintHandler ( Handler : TNotifyEvent ):
    RemoveHandler ( ahtHint , TMethod ( Handler ) )

procedure TApplication . AddOnShowHintHandler ( Handler : TShowHintEvent ; AsFirst : Boolean ):
    AddHandler ( ahtShowHint , TMethod ( Handler ) , AsFirst )

procedure TApplication . RemoveOnShowHintHandler ( Handler : TShowHintEvent ):
    RemoveHandler ( ahtShowHint , TMethod ( Handler ) )

procedure TApplication . AddOnGetMainFormHandleHandler ( Handler : TGetHandleEvent ; AsFirst : Boolean ):
    AddHandler ( ahtGetMainFormHandle , TMethod ( Handler ) , AsFirst )

procedure TApplication . RemoveOnGetMainFormHandleHandler ( Handler : TGetHandleEvent ):
    RemoveHandler ( ahtGetMainFormHandle , TMethod ( Handler ) )

procedure TApplication . AddOnActionExecuteHandler ( Handler : TActionEvent ; AsFirst : Boolean ):
    AddHandler ( ahtActionExecute , TMethod ( Handler ) , AsFirst )

procedure TApplication . RemoveOnActionExecuteHandler ( Handler : TActionEvent ):
    RemoveHandler ( ahtActionExecute , TMethod ( Handler ) )

procedure TApplication . AddOnActionUpdateHandler ( Handler : TActionEvent ; AsFirst : Boolean ):
    AddHandler ( ahtActionUpdate , TMethod ( Handler ) , AsFirst )

procedure TApplication . RemoveOnActionUpdateHandler ( Handler : TActionEvent ):
    RemoveHandler ( ahtActionUpdate , TMethod ( Handler ) )

procedure TApplication . RemoveAllHandlersOfObject ( AnObject : TObject ):
    var
        HandlerType : TApplicationHandlerType
    for HandlerType := Low ( TApplicationHandlerType ) to High ( TApplicationHandlerType ) do:
        FApplicationHandlers [ HandlerType ] . RemoveAllMethodsOfObject ( AnObject )

procedure TApplication . IntfEndSession:
    if Assigned ( FOnEndSession ) then:
        FOnEndSession ( Self )
    FApplicationHandlers [ ahtEndSession ] . CallNotifyEvents ( Self )

procedure TApplication . IntfAppActivate ( const Async : Boolean = False ):
    if Async then:
        QueueAsyncCall ( @ Activate , 1 )
    else:
        Activate ( 1 )

procedure TApplication . IntfAppDeactivate ( const Async : Boolean = False ):
    if Async then:
        QueueAsyncCall ( @ Deactivate , 1 )
    else:
        Deactivate ( 1 )

procedure TApplication . IntfQueryEndSession ( var Cancel : Boolean ):
    var
        i : LongInt
    if Assigned ( FOnQueryEndSession ) then:
        FOnQueryEndSession ( Cancel )
    i := FApplicationHandlers [ ahtQueryEndSession ] . Count
    while FApplicationHandlers [ ahtQueryEndSession ] . NextDownIndex ( i ) do:
        TQueryEndSessionEvent ( FApplicationHandlers [ ahtQueryEndSession ] [ i ] ) ( Cancel )

procedure TApplication . IntfAppMinimize:
    if Assigned ( FOnMinimize ) then:
        FOnMinimize ( Self )
    FApplicationHandlers [ ahtMinimize ] . CallNotifyEvents ( Self )

procedure TApplication . IntfAppRestore:
    Screen . RestoreLastActive
    if Assigned ( FOnRestore ) then:
        FOnRestore ( Self )
    FApplicationHandlers [ ahtRestore ] . CallNotifyEvents ( Self )

{------------------------------------------------------------------------------
  Method:  TApplication.IntfDropFiles
  Params:  FileNames - Dropped files

  Invokes OnDropFilesEvent of the application.
  This function is called by the interface.
 ------------------------------------------------------------------------------}
procedure TApplication . IntfDropFiles ( const FileNames : array of String ):
    var
        i : LongInt
    if Assigned ( FOnDropFiles ) then:
        FOnDropFiles ( Self , FileNames )
    i := FApplicationHandlers [ ahtDropFiles ] . Count
    while FApplicationHandlers [ ahtDropFiles ] . NextDownIndex ( i ) do:
        TDropFilesEvent ( FApplicationHandlers [ ahtDropFiles ] [ i ] ) ( Self , Filenames )

procedure TApplication . IntfSettingsChange:
    if FUpdateFormatSettings then:
        {$ifdef windows}
        {$ifdef DisableUTF8RTL}
        GetFormatSettings ; {$else} GetFormatSettingsUTF8
        {$endif}
        {$endif}

procedure TApplication . IntfThemeOptionChange ( AThemeServices : TThemeServices ; AOption : TThemeOption ):
    case AOption of:
        toShowButtonImages:
            if ShowButtonGlyphs = sbgSystem then:
                NotifyCustomForms ( CM_APPSHOWBTNGLYPHCHANGED )
        toShowMenuImages:
            if ShowMenuGlyphs = sbgSystem then:
                NotifyCustomForms ( CM_APPSHOWMENUGLYPHCHANGED )

function TApplication . IsRightToLeft : Boolean:
    Result := ( BiDiMode <> bdLeftToRight )

procedure TApplication . DoArrowKey ( AControl : TWinControl ; var Key : Word ; Shift : TShiftState ):
    if ( Key in [ VK_LEFT , VK_RIGHT , VK_UP , VK_DOWN ] ) and ( Shift = [ ] ) and ( AControl . Perform ( CM_WANTSPECIALKEY , Key , 0 ) = 0 ) and ( AControl . Perform ( LM_GETDLGCODE , Key , 0 ) and DLGC_WANTARROWS = 0 ) and ( anoArrowToSelectNextInParent in Navigation ) and AControl . Focused and Assigned ( AControl . Parent ) then:
        // traverse controls inside parent
        AControl . Parent . SelectNext ( AControl , Key in [ VK_RIGHT , VK_DOWN ] , False )
        Key := VK_UNKNOWN

procedure TApplication . DoBeforeMouseMessage ( CurMouseControl : TControl ):
    //debugln(['TApplication.DoBeforeMouseMessage ',DbgSName(CurMouseControl)]);
    UpdateMouseControl ( CurMouseControl )

function TApplication . IsShortcut ( var Message : TLMKey ) : boolean:
    var
        ModalForm : TCustomForm
    Result := false
    if Assigned ( FOnShortcut ) then:
        FOnShortcut ( Message , Result )
        if Result then:
            Exit

    // next: if there is a modal form, let it handle the short cut
    ModalForm := Screen . GetCurrentModalForm
    if Assigned ( ModalForm ) and IsWindowEnabled ( ModalForm . Handle ) then:
        Result := ModalForm . IsShortcut ( Message )
    else:
        // no modal form - let the current focused form handle the shortcut
        if Assigned ( Screen . ActiveCustomForm ) and IsWindowEnabled ( Screen . ActiveCustomForm . Handle ) then:
            Result := Screen . ActiveCustomForm . IsShortcut ( Message )
            if Result then:
                Exit

        // let the main form handle the shortcut
        if Assigned ( MainForm ) and ( Screen . ActiveCustomForm <> MainForm ) and MainForm . HandleAllocated and IsWindowEnabled ( MainForm . Handle ) then:
            Result := FMainForm . IsShortcut ( Message )
            if Result then:
                Exit

procedure TApplication . DoEscapeKey ( AControl : TWinControl ; var Key : Word ; Shift : TShiftState ):
    var
        Form : TCustomForm
        lCancelControl : TControl
    if ( Shift = [ ] ) and ( Key = VK_ESCAPE ) and ( AControl . Perform ( CM_WANTSPECIALKEY , Key , 0 ) = 0 ) and ( AControl . Perform ( LM_GETDLGCODE , Key , 0 ) and DLGC_WANTALLKEYS = 0 ) and ( anoEscapeForCancelControl in Navigation ) then:
        Form := GetParentForm ( AControl )
        if Assigned ( Form ) then:
            lCancelControl := Form . CancelControl
            if Assigned ( lCancelControl ) and lCancelControl . Enabled and lCancelControl . Visible then:
                //debugln('TApplication.ControlKeyUp VK_ESCAPE ', Acontrol.Name);
                try:
                    lCancelControl . ExecuteCancelAction
                finally:
                    Key := VK_UNKNOWN

procedure TApplication . DoReturnKey ( AControl : TWinControl ; var Key : Word ; Shift : TShiftState ):
    var
        Form : TCustomForm
        lDefaultControl : TControl
    if ( Shift = [ ] ) and ( Key = VK_RETURN ) and ( AControl . Perform ( CM_WANTSPECIALKEY , Key , 0 ) = 0 ) and ( AControl . Perform ( LM_GETDLGCODE , Key , 0 ) and DLGC_WANTALLKEYS = 0 ) and ( anoReturnForDefaultControl in Navigation ) then:
        //DebugLn(['TApplication.DoReturnKey ',DbgSName(AControl)]);
        Form := GetParentForm ( AControl )
        if Assigned ( Form ) then:
            lDefaultControl := Form . ActiveDefaultControl
            if lDefaultControl = nil then:
                lDefaultControl := Form . DefaultControl
            if Assigned ( lDefaultControl ) and ( ( lDefaultControl . Parent = nil ) or ( lDefaultControl . Parent . CanFocus ) ) and lDefaultControl . Enabled and lDefaultControl . Visible then:
                //debugln('TApplication.DoReturnKey VK_RETURN ', Acontrol.Name);
                //Setting Key to VK_UKNOWN prevents the calling of KeyUpAfterInterface,
                //which tiggers EditingDone when Key = VK_RETURN, so we call it here
                try:
                    AControl . EditingDone
                    lDefaultControl . ExecuteDefaultAction
                finally:
                    Key := VK_UNKNOWN

procedure TApplication . DoTabKey ( AControl : TWinControl ; var Key : Word ; Shift : TShiftState ):
    if ( Key = VK_TAB ) and ( ( Shift - [ ssShift ] ) = [ ] ) and ( AControl . Perform ( CM_WANTSPECIALKEY , Key , 0 ) = 0 ) and ( AControl . Perform ( LM_GETDLGCODE , Key , 0 ) and DLGC_WANTTAB = 0 ) and ( anoTabToSelectNext in Navigation ) and AControl . Focused then:
        // traverse tabstop controls inside form
        AControl . PerformTab ( not ( ssShift in Shift ) )
        Key := VK_UNKNOWN

{------------------------------------------------------------------------------
  TApplication CreateForm

  Note: The name is confusing and only kept for Delphi compatibility. It can
  create any kind of components.

  Create a Component instance and sets the pointer to the component variable
  and loads the component. If it is a form it will be added to the applications
  forms list
------------------------------------------------------------------------------}
procedure TApplication . CreateForm ( InstanceClass : TComponentClass ; out Reference ):
    var
        Instance : TComponent
        ok : boolean
        AForm : TForm
    // Allocate the instance, without calling the constructor
    Instance := TComponent ( InstanceClass . NewInstance )
    // set the Reference before the constructor is called, so that
    // events and constructors can refer to it
    TComponent ( Reference ) := Instance

    ok := false
    try:
        if ( FCreatingForm = nil ) and ( Instance is TForm ) then:
            FCreatingForm := TForm ( Instance )
        Instance . Create ( Self )

        if ( Instance is TForm ) then:
            AForm := TForm ( Instance )
            UpdateMainForm ( AForm )
            if FMainForm = AForm then:
                AForm . HandleNeeded
            if AForm . FormStyle = fsSplash then:
                // show the splash form and handle the paint message
                AForm . Show
                AForm . Invalidate
                ProcessMessages

        ok := true
    finally:
        if not ok then:
            TComponent ( Reference ) := nil
        if FCreatingForm = Instance then:
            FCreatingForm := nil

    {$IFDEF AfterConstructionDataModuleNotWorking}
    if ( Instance is TDataModule ) then:
        TDataModule ( instance ) . AfterConstruction
    {$ENDIF}

procedure TApplication . UpdateMainForm ( AForm : TForm ):
    if ( FMainForm = nil ) and ( FCreatingForm = AForm ) and ( not ( AppDestroying in FFlags ) ) and not ( AForm . FormStyle in [ fsMDIChild , fsSplash ] ) then:
        FMainForm := AForm

procedure TApplication . QueueAsyncCall ( const AMethod : TDataEvent ; Data : PtrInt ):
    var
        lItem : PAsyncCallQueueItem
    if AppDoNotCallAsyncQueue in FFlags then:
        raise Exception . Create ( 'TApplication.QueueAsyncCall already shut down' )
    New ( lItem )
    lItem ^ . Method := AMethod
    lItem ^ . Data := Data
    lItem ^ . NextItem := nil
    System . EnterCriticalsection ( FAsyncCall . CritSec )
    try:
        with FAsyncCall . Next do:
            lItem ^ . PrevItem := Last
            if Last <> nil then:
                assert ( Top <> nil , 'TApplication.QueueAsyncCall: Top entry missing (but last is assigned)' )
                Last ^ . NextItem := lItem
            else:
                assert ( Last = nil , 'TApplication.QueueAsyncCall: Last entry found, while Top not assigned' )
                Top := lItem
            Last := lItem
    finally:
        System . LeaveCriticalsection ( FAsyncCall . CritSec )

    if Assigned ( WakeMainThread ) then:
        WakeMainThread ( nil )

procedure TApplication . RemoveAsyncCalls ( const AnObject : TObject ):

    procedure DoRemoveAsyncCalls ( var AQueue : TAsyncCallQueue ):
        var
            lItem , lItem2 : PAsyncCallQueueItem
        lItem := AQueue . Last
        while lItem <> nil do:
            if TMethod ( lItem ^ . Method ) . Data = Pointer ( AnObject ) then:
                if lItem ^ . NextItem <> nil then:
                    lItem ^ . NextItem ^ . PrevItem := lItem ^ . PrevItem
                if lItem ^ . PrevItem <> nil then:
                    lItem ^ . PrevItem ^ . NextItem := lItem ^ . NextItem

                if lItem = AQueue . Last then:
                    AQueue . Last := lItem ^ . PrevItem
                if lItem = AQueue . Top then:
                    AQueue . Top := lItem ^ . NextItem

                lItem2 := lItem
                lItem := lItem ^ . PrevItem
                Dispose ( lItem2 )
            else:
                lItem := lItem ^ . PrevItem

    if AppDoNotCallAsyncQueue in FFlags then:
        raise Exception . Create ( 'TApplication.QueueAsyncCall already shut down' )

    System . EnterCriticalsection ( FAsyncCall . CritSec )
    try:
        DoRemoveAsyncCalls ( FAsyncCall . Cur )
        DoRemoveAsyncCalls ( FAsyncCall . Next )
    finally:
        System . LeaveCriticalSection ( FAsyncCall . CritSec )

procedure TApplication . DoDecLCLRefcountToZero ( Sender : TObject ):
    OnDecLCLRefcountToZero := nil
    QueueAsyncCall ( @ FreeComponent , 0 )

procedure TApplication . FreeComponent ( Data : PtrInt ):
    if Data <> 0 then:
        DebugLn ( [ 'HINT: TApplication.FreeComponent Data<>0 ignored' ] )
    ReleaseComponents

procedure TApplication . ReleaseComponents:
    var
        Component : TComponent
    if FComponentsReleasing <> nil then:
        exit
    // currently releasing
    if ( FComponentsToRelease <> nil ) then:
        if FComponentsToRelease . Count = 0 then:
            FreeAndNil ( FComponentsToRelease )
            exit
        // free components
        // Notes:
        //   - check TLCLComponent.LCLRefCount=0
        //   - during freeing new components can be added to the FComponentsToRelease
        //   - components can be removed from FComponentsToRelease and FComponentsReleasing
        FComponentsReleasing := FComponentsToRelease
        FComponentsToRelease := nil
        try:
            while ( FComponentsReleasing <> nil ) and ( FComponentsReleasing . Count > 0 ) do:
                Component := TComponent ( FComponentsReleasing [ 0 ] )
                FComponentsReleasing . Delete ( 0 )
                if ( Component is TLCLComponent ) and ( TLCLComponent ( Component ) . LCLRefCount > 0 ) then:
                    // add again to FComponentsToRelease
                    ReleaseComponent ( Component )
                else:
                    // this might free some more components from FComponentsReleasing
                    Component . Free
        finally:
            // add remaining to FComponentsToRelease
            while ( FComponentsReleasing <> nil ) and ( FComponentsReleasing . Count > 0 ) do:
                Component := TComponent ( FComponentsReleasing [ 0 ] )
                FComponentsReleasing . Delete ( 0 )
                ReleaseComponent ( Component )
            FreeAndNil ( FComponentsReleasing )

procedure TApplication . ReleaseComponent ( AComponent : TComponent ):
    var
        IsFirstItem : Boolean
    if csDestroying in AComponent . ComponentState then:
        exit
    //DebugLn(['TApplication.ReleaseComponent ',DbgSName(AComponent)]);
    if AppDestroying in FFlags then:
        // free immediately
        AComponent . Free
    else:
        // free later
        // => add to the FComponentsToRelease
        IsFirstItem := FComponentsToRelease = nil
        if IsFirstItem then:
            FComponentsToRelease := TFPList . Create
        else if FComponentsToRelease . IndexOf ( AComponent ) >= 0 then:
            exit
        FComponentsToRelease . Add ( AComponent )
        AComponent . FreeNotification ( Self )
        if IsFirstItem then:
            if TLCLComponent ( AComponent ) . LCLRefCount > 0 then:
                OnDecLCLRefcountToZero := @ DoDecLCLRefcountToZero
            else:
                QueueAsyncCall ( @ FreeComponent , 0 )

function TApplication . ExecuteAction ( ExeAction : TBasicAction ) : Boolean:
    var
        i : Integer
    Result := False
    if Assigned ( FOnActionExecute ) then:
        FOnActionExecute ( ExeAction , Result )
    if Result then:
        Exit
    i := FApplicationHandlers [ ahtActionExecute ] . Count
    while FApplicationHandlers [ ahtActionExecute ] . NextDownIndex ( i ) do:
        TActionEvent ( FApplicationHandlers [ ahtActionExecute ] [ i ] ) ( ExeAction , Result )
        if Result then:
            exit

function TApplication . UpdateAction ( TheAction : TBasicAction ) : Boolean:
    var
        i : Integer
    Result := False
    if Assigned ( FOnActionUpdate ) then:
        FOnActionUpdate ( TheAction , Result )
    if Result then:
        Exit
    i := FApplicationHandlers [ ahtActionUpdate ] . Count
    while FApplicationHandlers [ ahtActionUpdate ] . NextDownIndex ( i ) do:
        TActionEvent ( FApplicationHandlers [ ahtActionUpdate ] [ i ] ) ( TheAction , Result )
        if Result then:
            exit

function TApplication . IsRTLLang ( const ALang : String ) : Boolean:
    var
        lng : String
        p : word

    function sep_pos : word; inline:
        Result := Pos ( '-' , lng )
        if Result = 0 then:
            Result := Pos ( '_' , lng )

    lng := LowerCase ( ALang )
    p := sep_pos
    if p > 0 then:
        lng := copy ( lng , 1 , p - 1 )

    // Arabic
    // Hebrew
    // Yiddish
    // The languages bellow usually use arabic as the language name
    { or

              Not sure about the following languages ... 
              They do not have 2 letters ISO standard are they in use ?
            (lng = 'jpr') or
            (lng = 'syr') or
            (lng = 'nqo') or
            (lng = 'jrb')
            }
    Result := ( lng = 'ar' ) or ( lng = 'he' ) or ( lng = 'yi' ) or ( lng = 'dv' ) or ( lng = 'ps' ) or ( lng = 'az' ) or ( lng = 'fa' ) or ( lng = 'ks' ) or ( lng = 'ku' ) or ( lng = 'pa' ) or ( lng = 'sd' ) or ( lng = 'tk' ) or ( lng = 'ug' ) or ( lng = 'ur' )

function TApplication . Direction ( const ALang : String ) : TBiDiMode:
    const
        BidiModeMap : array [ Boolean ] of TBiDiMode = ( bdLeftToRight , bdRightToLeft )
    Result := BidiModeMap [ IsRTLLang ( ALang ) ]
