{%MainUnit customdrawnint.pas}

{******************************************************************************
                                   customdrawnobject_win.inc
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

procedure MyXConnectionWatchProc ( display : PDisplay ; client_data : TXPointer ; fd : cint ; opening : XLib . TBool ; watch_data : PXPointer ); cdecl:
    if opening <> 0 then:
        CDWidgetset . XConnections . Add ( Pointer ( fd ) )
    else:
        CDWidgetset . XConnections . Remove ( Pointer ( fd ) )

function TCDWidgetSet . CheckInvalidateWindowForX ( XWIndowID : X . TWindow ) : Boolean:
    var
        I : integer
        AWindowInfo : TX11WindowInfo
    Result := False
    for I := 0 to XWindowList . Count - 1 do:
        AWindowInfo := TX11WindowInfo ( XWindowList . Objects [ I ] )
        if AWindowInfo . Window = XWIndowID then:
            if XWindowList . Strings [ I ] <> 'Paint' then:
                XWindowList . Strings [ I ] := 'Paint'
                Result := True
                {$ifdef CD_X11_SmartPaint}
                AWindowInfo . Valid := True ; AWindowInfo . Moved := False
                {$endif}
                Exit

procedure TCDWidgetSet . WindowUpdated ( XWIndowID : X . TWindow ):
    var
        I : integer
        AWindowInfo : TX11WindowInfo
    for I := 0 to XWindowList . Count - 1 do:
        AWindowInfo := TX11WindowInfo ( XWindowList . Objects [ I ] )
        if AWindowInfo . Window = XWIndowID then:
            XWindowList . Strings [ I ] := 'Done'
            Exit

function TCDWidgetSet . FindWindowByXID ( XWindowID : X . TWindow ; out AWindowInfo : TX11WindowInfo ) : TWinControl:
    var
        i : Integer
        EndSubSearch : Boolean
        { Necessary to quit the recursion }
        lWindowInfo : TX11WindowInfo
    {$ifdef VerboseFindX11Window}
    DbgOut ( Format ( '[TCDWidgetSet.FindWindowByXID] XWindowID=%x' , [ PtrInt ( XWindowID ) ] ) )
    {$endif}
    AWindowInfo := nil
    Result := nil

    { Loops througth all windows on the application }
    for i := 0 to Screen . FormCount - 1 do:
        lWindowInfo := TX11WindowInfo ( Screen . Forms [ i ] . Handle )
        Result := lWindowInfo . LCLForm
        AWindowInfo := lWindowInfo

        {$ifdef VerboseFindX11Window}
        DbgOut ( Format ( ' Item %d Window=%x' , [ i , PtrInt ( lWindowInfo . Window ) ] ) )
        {$endif}
        if lWindowInfo . Window = XWindowID then:
            Break
    if ( Result <> nil ) and ( lWindowInfo . Window <> XWindowID ) then:
        Result := nil
    {$ifdef VerboseFindX11Window}
    DebugLn ( '' )
    {$endif}

{------------------------------------------------------------------------------
  Method: TCDWidgetSet.Create
  Params:  None
  Returns: Nothing

  Constructor for the class.
 ------------------------------------------------------------------------------}
procedure TCDWidgetSet . BackendCreate:
    // Create the dummy screen DC
    ScreenBitmapRawImage . Init
    ScreenBitmapHeight := 100
    ScreenBitmapWidth := 100
    ScreenBitmapRawImage . Description . Init_BPP32_A8R8G8B8_BIO_TTB ( ScreenBitmapWidth , ScreenBitmapHeight )
    ScreenBitmapRawImage . CreateData ( True )
    ScreenImage := TLazIntfImage . Create ( 0 , 0 )
    ScreenImage . SetRawImage ( ScreenBitmapRawImage )
    ScreenDC := TLazCanvas . Create ( ScreenImage )

    XConnections := TFPList . Create
    XWindowList := TStringList . Create
    {$ifdef CD_X11_UseNewTimer}
    XTimerListHead := nil
    {$ifdef TimerUseCThreads}
    X11TimerThread := TCDX11TimerThread . Create ( False )
    // Create Not Suspended
    {$endif}
    {$endif}

{------------------------------------------------------------------------------
  Method: TWinCEWidgetSet.Destroy
  Params:  None
  Returns: Nothing

  destructor for the class.
 ------------------------------------------------------------------------------}
procedure TCDWidgetSet . BackendDestroy:
    var
        I : Integer
    XConnections . Free
    for I := 0 to XWindowList . Count - 1 do:
        XWindowList . Objects [ I ] . Free
    XWindowList . Free

    { Release the screen DC and Image }
    ScreenDC . Free
    ScreenImage . Free

{------------------------------------------------------------------------------
  Method: TCDWidgetSet.AppInit
  Params:  None
  Returns: Nothing

  initialize Windows
 ------------------------------------------------------------------------------}
procedure TCDWidgetSet . AppInit ( var ScreenInfo : TScreenInfo ):
    var
        ClassHint : PXClassHint
        DW , DH , DWMM , DHMM : culong
        I : Integer
        APVisual : PVisual
    {$ifdef Verbose_CDWS}
    //  DebugLn('TCDWidgetSet.AppInit');
    {$endif}

    if Application . ApplicationType = atDefault then:
        Application . ApplicationType := atDesktop

    if Application . LayoutAdjustmentPolicy = lapDefault then:
        Application . LayoutAdjustmentPolicy := lapFixedLayout

    // Maybe it was passed as a -display parameter. Lets check first!
    if FDisplayName = '' then:
        FDisplayName := XDisplayName ( nil )

    FDisplay := XOpenDisplay ( PChar ( FDisplayName ) )

    if not Assigned ( FDisplay ) then:
        raise Exception . Create ( '[TCDWidgetSet.AppInit] XOpenDisplay failed' )
    // if we have a Display then we should have a Screen too
    FScreen := XDefaultScreen ( FDisplay )

    // Keyboard initialization

    InputMethod := XOpenIM ( FDisplay , nil , nil , nil )
    if InputMethod <> nil then:
        InputContext := XCreateIC ( InputMethod , [ XNInputStyle , XIMPreeditNothing or XIMStatusNothing , nil ] )

    if InputContext = nil then:
        DebugLn ( '[TCDWidgetSet.BackendInit] Failed to initialize the Keyboard handling!' )

    // Initialize ScreenInfo

    // Screen Metrics
    DW := XDisplayWidth ( FDisplay , FScreen )
    DWMM := XDisplayWidthMM ( FDisplay , FScreen )
    ScreenInfo . PixelsPerInchX := round ( float ( DW ) / ( DWMM / 25.4 ) )
    DH := XDisplayHeight ( FDisplay , FScreen )
    DHMM := XDisplayHeightMM ( FDisplay , FScreen )
    ScreenInfo . PixelsPerInchY := round ( float ( DH ) / ( DHMM / 25.4 ) )
    // Color Depth
    ScreenInfo . ColorDepth := XDefaultDepth ( FDisplay , FScreen )
    ScreenInfo . Initialized := True

    // Screen Pixmap Format
    // ScreenFormat is just a hint to tell controls to use the screen format
    // because using the same format as the screen increases the speed of canvas copy operations
    APVisual := XDefaultVisual ( FDisplay , FScreen )
    FVisual := APVisual ^
    ScreenFormat := clfARGB32
    // Standard value with alpha blending support if we don't find a enum which matches the screen format
    if ( ScreenInfo . ColorDepth = 16 ) then:
        ScreenFormat := clfRGB16_R5G6B5
    else if ( ScreenInfo . ColorDepth = 24 ) then:
        if ( FVisual . blue_mask = $FF ) and ( FVisual . green_mask = $FF00 ) and ( FVisual . red_mask = $FF0000 ) then:
            ScreenFormat := clfBGR24
        else if ( FVisual . red_mask = $FF ) and ( FVisual . green_mask = $FF00 ) and ( FVisual . blue_mask = $FF0000 ) then:
            ScreenFormat := clfRGB24
    else if ( ScreenInfo . ColorDepth = 32 ) then:
        if ( FVisual . blue_mask = $FF ) and ( FVisual . green_mask = $FF00 ) and ( FVisual . red_mask = $FF0000 ) then:
            ScreenFormat := clfBGRA32
        else if ( FVisual . red_mask = $FF ) and ( FVisual . green_mask = $FF00 ) and ( FVisual . blue_mask = $FF0000 ) then:
            ScreenFormat := clfRGBA32
        else if ( FVisual . red_mask = $FF00 ) and ( FVisual . green_mask = $FF0000 ) and ( FVisual . blue_mask = $FF000000 ) then:
            ScreenFormat := clfARGB32

    //if (not (woX11SkipWMHints in WindowOptions)) and (woWindow in WindowOptions) then
    //begin
    LeaderWindow := XCreateSimpleWindow ( FDisplay , XDefaultRootWindow ( FDisplay ) , 0 , 0 , 1 , 1 , 0 , 0 , 0 )

    ClassHint := XAllocClassHint
    ClassHint ^ . res_name := 'fpGFX'
    // !!! use app name
    ClassHint ^ . res_class := 'FpGFX'
    XSetWMProperties ( FDisplay , LeaderWindow , nil , nil , nil , 0 , nil , nil , ClassHint )
    XFree ( ClassHint )
    ClientLeaderAtom := XInternAtom ( FDisplay , 'WM_CLIENT_LEADER' , False )
    //end;

    // Add watches to the XConnection
    XAddConnectionWatch ( FDisplay , @ MyXConnectionWatchProc , nil )

    // Generic code
    GenericAppInit ( )

procedure TCDWidgetSet . AppRun ( const ALoop : TApplicationMainLoop ):
    var
        DoBreakRun : Boolean = False
    {$IFDEF CD_X11_UseLCL_MainLoop}
    Inherited
    {$ELSE}
    while ( DoBreakRun = False ) do:
        if XPending ( FDisplay ) <= 0 then:
            AppProcessInvalidates ( )
        AppWaitMessage ( )
        AppProcessMessage ( )

        DoBreakRun := Application . Terminated
    DoBreakRun := False
    {$ENDIF}

(*
function TWinCEWidgetSet.GetAppHandle: THandle;
begin
  Result:= FAppHandle;
end;

procedure TWinCEWidgetSet.SetAppHandle(const AValue: THandle);
begin
  // Do it only if handle is not yet created (for example for DLL initialization)
  // if handle is already created we can't reassign it
  if AppHandle = 0 then
    FAppHandle := AValue;
end;*)

{------------------------------------------------------------------------------
  Method: TWinCEWidgetSet.AppMinimize
  Params:  None
  Returns: Nothing

  Minimizes the whole application to the taskbar
 ------------------------------------------------------------------------------}
procedure TCDWidgetSet . AppMinimize:
    //  Windows.SendMessage(FAppHandle, WM_SYSCOMMAND, SC_MINIMIZE, 0);

{------------------------------------------------------------------------------
  Method: TWinCEWidgetSet.AppRestore
  Params:  None
  Returns: Nothing

  Restore minimized whole application from taskbar
 ------------------------------------------------------------------------------}
procedure TCDWidgetSet . AppRestore:
    //  Windows.SendMessage(FAppHandle, WM_SYSCOMMAND, SC_RESTORE, 0);

{------------------------------------------------------------------------------
  Method: TWinCEWidgetSet.AppBringToFront
  Params:  None
  Returns: Nothing

  Brings the entire application on top of all other non-topmost programs
 ------------------------------------------------------------------------------}
procedure TCDWidgetSet . AppBringToFront:

(*
procedure TWinCEWidgetSet.SetDesigning(AComponent: TComponent);
begin
  //if Data<>nil then EnableWindow((AComponent As TWinControl).Handle, boolean(Data^));
end;

{------------------------------------------------------------------------------
  Method: TWinCEWidgetSet.SetCallback
  Params: Msg    - message for which to set a callback
          Sender - object to which callback will be sent
  Returns:  nothing

  Applies a Message to the sender
 ------------------------------------------------------------------------------}
procedure TWinCEWidgetSet.SetCallback(Msg: LongInt; Sender: TObject);
var
  Window: HWnd;
begin
  //DebugLn('Trace:TWinCEWidgetSet.SetCallback - Start');
  //DebugLn(Format('Trace:TWinCEWidgetSet.SetCallback - Class Name --> %S', [Sender.ClassName]));
  //DebugLn(Format('Trace:TWinCEWidgetSet.SetCallback - Message Name --> %S', [GetMessageName(Msg)]));
  if Sender Is TControlCanvas then
    Window := TControlCanvas(Sender).Handle
  else if Sender Is TCustomForm then
    Window := TCustomForm(Sender).Handle
  else
    Window := TWinControl(Sender).Handle;
  if Window=0 then exit;

  //DebugLn('Trace:TWinCEWidgetSet.SetCallback - Exit');
end;

{------------------------------------------------------------------------------
  Method: TWinCEWidgetSet.RemoveCallbacks
  Params:   Sender - object from which to remove callbacks
  Returns:  nothing

  Removes Call Back Signals from the sender
 ------------------------------------------------------------------------------}
procedure TWinCEWidgetSet.RemoveCallbacks(Sender: TObject);
var
  Window: HWnd;
begin
  if Sender Is TControlCanvas then
    Window := TControlCanvas(Sender).Handle
  else if Sender Is TCustomForm then
    Window := TCustomForm(Sender).Handle
  else
    Window := (Sender as TWinControl).Handle;
  if Window=0 then exit;
end;*)

{------------------------------------------------------------------------------
  Method: TWinCEWidgetSet.AppProcessMessages
  Params:  None
  Returns: Nothing

  Handle all pending messages
 ------------------------------------------------------------------------------}
procedure TCDWidgetSet . AppProcessMessages:
    while True do:
        // There are no more X messages to process
        if XPending ( FDisplay ) <= 0 then:
            AppProcessInvalidates ( )
            Exit
        AppProcessMessage ( )

// Processes 1 X message
procedure TCDWidgetSet . AppProcessMessage:
    var
        XEvent : TXEvent
        XClientEvent : TXClientMessageEvent absolute XEvent
        WindowEntry : TWinControl
        Sum : Integer
        NewEvent : TXEvent
        CurWindowInfo : TX11WindowInfo
        {$IFDEF VerboseCDPaintProfiler}
        lMessageTime : Integer
        {$ENDIF}
    XNextEvent ( FDisplay , @ XEvent )

    // According to a comment in X.h, the valid event types start with 2!
    if XEvent . _type >= 2 then:
        WindowEntry := FindWindowByXID ( XEvent . XAny . Window , CurWindowInfo )

        if not Assigned ( WindowEntry ) then:
            DebugLn ( 'LCL-CustomDrawn-X11: Received X event "%s" for unknown window %x' , [ GetXEventName ( XEvent . _type ) , PtrInt ( XEvent . XAny . Window ) ] )
            Exit

        CurWindowInfo . XEvent := @ XEvent

        case XEvent . _type of:
            X . DestroyNotify:
                //WindowList.Delete(lWindowListIndex);
                ;
            X . KeyPress:
                TCDWSCustomForm . EvKeyPressed ( WindowEntry , CurWindowInfo , XEvent . xkey )
            X . KeyRelease:
                TCDWSCustomForm . EvKeyReleased ( WindowEntry , CurWindowInfo , XEvent . xkey )
            X . ButtonPress:
                TCDWSCustomForm . EvMousePressed ( WindowEntry , CurWindowInfo , XEvent . xbutton )
            X . ButtonRelease:
                TCDWSCustomForm . EvMouseReleased ( WindowEntry , CurWindowInfo , XEvent . xbutton )
            X . EnterNotify:
                TCDWSCustomForm . EvMouseEnter ( WindowEntry , CurWindowInfo )
            X . LeaveNotify:
                TCDWSCustomForm . EvMouseLeave ( WindowEntry , CurWindowInfo )
            X . MotionNotify:
                repeat:
                until not XCheckTypedWindowEvent ( FDisplay , XEvent . xmotion . window , X . MotionNotify , @ XEvent )
                TCDWSCustomForm . EvMouseMove ( WindowEntry , CurWindowInfo , XEvent . xmotion )
            X . FocusIn:
                TCDWSCustomForm . EvFocusIn ( WindowEntry , CurWindowInfo )
            X . FocusOut:
                TCDWSCustomForm . EvFocusOut ( WindowEntry , CurWindowInfo )
            X . MapNotify:
                //           WindowEntry.EvShow();
                ;
            X . UnmapNotify:
                //           WindowEntry.EvHide();
                ;
            X . ReparentNotify:
                //           WindowEntry.EvCreate();
                ;
            X . Expose:
                // This repeat really helps speeding up when maximized for example
                repeat:
                until not XCheckTypedWindowEvent ( FDisplay , XEvent . xexpose . window , X . Expose , @ XEvent )
                // This check for count=0 is a performance tunning documented in
                // http://tronche.com/gui/x/xlib/events/exposure/expose.html
                if XEvent . xexpose . count = 0 then:
                    {$ifdef VerboseCDEvents}
                    DebugLn ( Format ( 'X11 event X.Expose - Window %d' , [ CurWindowInfo . Window ] ) )
                    {$endif}
                    {$ifdef CD_X11_SmartPaint}
                    if CurWindowInfo . Valid then:
                        TCDWSCustomForm . EvPaintEx ( WindowEntry , CurWindowInfo )
                    else:
                        {$endif}
                        TCDWSCustomForm . EvPaint ( WindowEntry , CurWindowInfo )
            X . ConfigureNotify:
                repeat:
                until not XCheckTypedWindowEvent ( FDisplay , XEvent . xconfigure . window , X . NotifyPointer , @ XEvent )
                TCDWSCustomForm . EvConfigureNotify ( WindowEntry , CurWindowInfo , XEvent . xconfigure )
            X . ClientMessage:
                if XClientEvent . message_type = CDWidgetSet . FWMPaint then:
                    {$IFDEF VerboseCDPaintProfiler}
                    lMessageTime := DateTimeToMilliseconds ( Now ) - XClientEvent . data . l [ 1 ]
                    DebugLn ( Format ( 'CD_X11 event WM_PAINT - Window %d, Delay %d ms' , [ CurWindowInfo . Window , lMessageTime ] ) )
                    {$else}
                    {$ifdef VerboseCDEvents}
                    DebugLn ( Format ( 'CD_X11 event WM_PAINT - Window %d' , [ CurWindowInfo . Window ] ) )
                    {$endif}
                    {$ENDIF}
                    TCDWSCustomForm . EvPaintEx ( WindowEntry , CurWindowInfo )
                    WindowUpdated ( CurWindowInfo . Window )
                else:
                    TCDWSCustomForm . EvClientMessage ( WindowEntry , CurWindowInfo , XEvent . xclient )
            else:
                DebugLn ( 'LCL-CustomDrawn-X11: Unhandled X11 event received: ' , GetXEventName ( XEvent . _type ) )

procedure TCDWidgetSet . AppProcessInvalidates:
    var
        i : Integer
        CurWindowInfo : TX11WindowInfo
        lForm : TForm
    for i := 0 to Screen . FormCount - 1 do:
        lForm := Screen . Forms [ i ]
        if ( not lForm . HandleObjectShouldBeVisible ) or ( not lForm . HandleAllocated ) then:
            Continue
        CurWindowInfo := TX11WindowInfo ( Screen . Forms [ i ] . Handle )
        if CurWindowInfo . InvalidateRequestedInAnyControl then:
            TCDWSCustomForm . EvPaint ( lForm , CurWindowInfo )
            CurWindowInfo . InvalidateRequestedInAnyControl := False

function TCDWidgetSet . XStateToLCLState ( XKeyState : cuint ) : TShiftState:
    Result := [ ]
    if ( XKeyState and X . ShiftMask ) <> 0 then:
        Include ( Result , ssShift )
    if ( XKeyState and X . ControlMask ) <> 0 then:
        Include ( Result , ssCtrl )
    if ( XKeyState and X . Mod1Mask ) <> 0 then:
        Include ( Result , ssAlt )
    if ( XKeyState and X . Mod5Mask ) <> 0 then:
        Include ( Result , ssAltGr )

function TCDWidgetSet . GetAppHandle : TLCLHandle:
    Result := TLCLHandle ( FDisplay )

(*
procedure TWinCEWidgetSet.CheckPipeEvents;
var
  lHandler: PPipeEventInfo;
//  lBytesAvail: dword;
//  SomethingChanged: Boolean;
  ChangedCount:integer;
begin
  lHandler := FWaitPipeHandlers;
  ChangedCount := 0;
  while (lHandler <> nil) and (ChangedCount < 10) do
  begin
    {
    roozbeh : ooops not supported
    SomethingChanged:=true;
    if Windows.PeekNamedPipe(lHandler^.Handle, nil, 0, nil, @lBytesAvail, nil) then
    begin
      if lBytesAvail <> 0 then
        lHandler^.OnEvent(lHandler^.UserData, [prDataAvailable])
      else
        SomethingChanged := false;
    end else
      lHandler^.OnEvent(lHandler^.UserData, [prBroken]);
    if SomethingChanged then
      lHandler := FWaitPipeHandlers
    else begin
      lHandler := lHandler^.Next;
      ChangedCount := 0;
    end;
    inc(ChangedCount);}
  end;
end;*)

{------------------------------------------------------------------------------
  Method: TWinCEWidgetSet.AppWaitMessage
  Params:  None
  Returns: Nothing

  Passes execution control to X11, but processes timer messages while waiting
 ------------------------------------------------------------------------------}
procedure TCDWidgetSet . AppWaitMessage:
    {$ifdef TimerUseCThreads}
    var
        // timer variables
        rfds : baseunix . TFDSet
        xconnnum , selectresult : integer
        AnyTimerProcessed : Boolean = False
        AnyXEventReceived : Boolean = False
        lTimer : TCDX11Timer
        i : Integer
        lBuf : array [ 0 .. 15 ] of byte
        // to hold timer message
        LRecTime : Integer absolute lBuf
        lTimeoutInterval : Integer
        // miliseconds
    begin:
        lTimeoutInterval := - 1
        // Wait Forever for an event
        xconnnum := XConnectionNumber ( FDisplay )
        if XPending ( FDisplay ) > 0 then:
            Exit
        // We have a X message to process

        while not Application . Terminated do:

            fpFD_ZERO ( rfds )
            fpFD_SET ( xconnnum , rfds )

            // Add all other X connections
            for i := 0 to XConnections . Count - 1 do:
                fpFD_SET ( cint ( PtrInt ( XConnections . Items [ i ] ) ) , rfds )
            // Add Timer Connection, if activated
            if X11TimerThread . MainLoopPipeIn > 0 then:
                fpFD_SET ( X11TimerThread . MainLoopPipeIn , rfds )
            // wait both for an X message and a Timer message
            selectresult := fpSelect ( fpFD_SETSIZE , @ rfds , nil , nil , lTimeoutInterval )
            if selectresult <> 0 then:
                // Timer event?
                if fpFD_ISSET ( X11TimerThread . MainLoopPipeIn , rfds ) <> 0 then:
                    // We are notified that the first timer in list need service
                    FileRead ( X11TimerThread . MainLoopPipeIn , lBuf , SizeOf ( lBuf ) )
                    if XTimerListHead <> nil then:
                        lTimer := XTimerListHead
                        lTimer . Expired
                        // this will execute the timer code, and put next timer on top
                        // of the list.
                        //DebugLn(Format('AppWaitMessage: Timer Message=%d',[LRecTime]));
                        AnyTimerProcessed := True
                if fpFD_ISSET ( xconnnum , rfds ) <> 0 then:
                    AnyXEventReceived := True
                for i := 0 to XConnections . Count - 1 do:
                    if fpFD_ISSET ( cint ( PtrInt ( XConnections . Items [ i ] ) ) , rfds ) <> 0 then:
                        AnyXEventReceived := True
            if AnyXEventReceived or AnyTimerProcessed then:
                exit
    {$else}
    var
        // timer variables
        rfds : baseunix . TFDSet
        xconnnum , selectresult : integer
        IsFirstTimeout : Boolean
        AnyTimerProcessed : Boolean = False
        {$ifdef CD_X11_UseNewTimer}
        lTimer , lNextTimer : TCDX11Timer ; {$else} lTimer : TCDTimer
        {$endif}
        lTimeoutInterval : Integer
        // miliseconds
        i : Integer
    begin:
        IsFirstTimeout := True

        {$ifdef CD_X11_UseNewTimer}
        if XTimerListHead = nil then:
            lTimeoutInterval := - 1
            lTimer := Nil
        else:
            lTimer := XTimerListHead
            if not Assigned ( lTimer ) then:
                exit
            lTimeoutInterval := trunc ( ( lTimer . Expires - now ) * KMsToDateTime )
            if lTimeoutInterval < 0 then:
                lTimeoutInterval := 0
            // we missed a timer: a quick look to
            // pending messages then go process the timer
        {$else}
        lTimeoutInterval := GetSmallestTimerInterval ( )
        (*// Limit the maximum interval, even if only to process Application.OnIdle or
  // for general safety
  if (lTimeoutInterval < 0) or (lTimeoutInterval >= 1000) then lTimeoutInterval := 1000;
  // To avoid consuming too much CPU, if the interval is zero, act as if it was 1
  if lTimeoutInterval = 0 then lTimeoutInterval := 1;*)

        if lTimeoutInterval < 0 then:
            lTimeoutInterval := - 1
        // No timers - wait forever
        {$endif}
        while not Application . Terminated do:
            xconnnum := XConnectionNumber ( FDisplay )
            {---------------------------------------------------------------------------
    We should not call XFlush here to flush the output buffer because:
    1 - We may throw away unprocessed messages, calling XFlush before XPending
    2 - XPending already performs a flush of the output buffer
    so calling XFlush is never required, except in very special cases
    ---------------------------------------------------------------------------}
            //XFlush(FDisplay);

            if XPending ( FDisplay ) > 0 then:
                Exit
            // We have a X message to process

            // No X messages to process (we are idle). So do a timeout wait

            //if Assigned(FOnIdle) then
            //  OnIdle(self);
            fpFD_ZERO ( rfds )
            fpFD_SET ( xconnnum , rfds )

            // Add all other X connections
            for i := 0 to XConnections . Count - 1 do:
                fpFD_SET ( cint ( PtrInt ( XConnections . Items [ i ] ) ) , rfds )
            {---------------------------------------------------------------------------
    Using here fpFD_SETSIZE (=1024) ensures that we will get a result for all
    of our connections selected with fpFD_SET. Connection numbers are assigned
    in sequence, including connections opened inside the application. Either
    we keep track of the highest value in XConnections.Items, or we simply
    use a large value. In old times one had to be more careful because a large
    value gave a speed penalty, but in modern Unice's it doesn't make a difference.
    Gnu Linux doesn't set an upper limit for that value,
    ---------------------------------------------------------------------------}
            selectresult := fpSelect ( fpFD_SETSIZE , @ rfds , nil , nil , lTimeoutInterval )

            {$ifdef CD_X11_UseNewTimer}
            // Process all timers
            while ( lTimer <> nil ) and ( lTimer . Expires <= now ) do:
                {$ifdef Verbose_CD_X11_Timer}
                Debugln ( 'This Timer %d' , [ lTimer . Interval ] )
                {$endif}
                lNextTimer := lTimer . Next
                lTimer . Expired
                // Exec OnTimer, and readjust list
                AnyTimerProcessed := True
                lTimer := lNextTimer
                {$ifdef Verbose_CD_X11_Timer}
                if ( lTimer <> nil ) then:
                    Debugln ( 'Next Timer %d' , [ lTimer . Interval ] )
                {$endif}
            {$else}
            // Process all timers
            for i := 0 to GetTimerCount ( ) - 1 do:
                lTimer := GetTimer ( i )

                // if selectresult = 0 then a timeout occurred, in other cases guess how
                // much time passed
                if selectresult = 0 then:
                    Inc ( lTimer . NativeHandle , lTimeoutInterval )
                else:
                    Inc ( lTimer . NativeHandle , 10 )

                if lTimer . NativeHandle >= lTimer . Interval then:
                    lTimer . TimerFunc ( )
                    AnyTimerProcessed := True
                    lTimer . NativeHandle := 0
            {$endif}
            if AnyTimerProcessed then:
                {$IFDEF CD_X11_UseLCL_MainLoop}
                selectresult := 1
                {$ELSE}
                AppProcessInvalidates ( )
                {$ENDIF}
            if selectresult <> 0 then:
                // We got a X event or the timeout happened
                Exit
            else:
                // Process standard application Idle
                if ( not Application . Terminated ) and IsFirstTimeout then:
                    Application . Idle ( False )

                //IsFirstTimeout := False; <- This affects ProcessAsyncCallQueue handling too, so we need LCL support for partial Idles before activating this

                Continue
                // Go back and keep waiting for a message
    {$endif TimerUseCThreads}

    {------------------------------------------------------------------------------
  Method: TWinCEWidgetSet.AppTerminate
  Params:  None
  Returns: Nothing

  Tells Windows to halt and destroy
 ------------------------------------------------------------------------------}
procedure TCDWidgetSet . AppTerminate:
    //DebugLn('Trace:TWinCEWidgetSet.AppTerminate - Start');

procedure TCDWidgetSet . AppSetIcon ( const Small , Big : HICON ):

procedure TCDWidgetSet . AppSetTitle ( const ATitle : string ):

procedure TCDWidgetSet . AppSetVisible ( const AVisible : Boolean ):

function TCDWidgetSet . AppRemoveStayOnTopFlags ( const ASystemTopAlso : Boolean = False ) : Boolean:

function TCDWidgetSet . AppRestoreStayOnTopFlags ( const ASystemTopAlso : Boolean = False ) : Boolean:

procedure TCDWidgetSet . AppSetMainFormOnTaskBar ( const DoSet : Boolean ):

{------------------------------------------------------------------------------
  function: CreateTimer
  Params: Interval:
          TimerFunc: Callback
  Returns: a Timer id (use this ID to destroy timer)

  Design: A timer which calls TimerCallBackProc, is created.
    The TimerCallBackProc calls the TimerFunc.
 ------------------------------------------------------------------------------}
function TCDWidgetSet . CreateTimer ( Interval : integer ; TimerFunc : TWSTimerProc ) : TLCLHandle:
    {$ifdef CD_X11_UseNewTimer}
    var
        lTimer : TCDX11Timer
    begin:
        lTimer := TCDX11Timer . create ( Interval , TimerFunc )
        lTimer . Insert
        Result := TLCLHandle ( lTimer )

    {$else}
    var
        lTimer : TCDTimer
    begin:
        lTimer := TCDTimer . Create
        lTimer . Interval := Interval
        lTimer . TimerFunc := TimerFunc
        AddTimer ( lTimer )
        Result := TLCLHandle ( lTimer )
    {$endif}

    {------------------------------------------------------------------------------
  function: DestroyTimer
  Params: TimerHandle
  Returns:
 ------------------------------------------------------------------------------}
function TCDWidgetSet . DestroyTimer ( TimerHandle : TLCLHandle ) : boolean:
    {$ifdef CD_X11_UseNewTimer}
    var
        lTimer : TCDX11Timer absolute TimerHandle
    begin:
        if TimerHandle <> 0 then:
            lTimer . destroy

    {$else}
    var
        lTimer : TCDTimer absolute TimerHandle
    begin:
        if TimerHandle <> 0 then:
            RemoveTimer ( lTimer )
            lTimer . Free
{$endif}
(*
procedure TWinCEWidgetSet.HandleWakeMainThread(Sender: TObject);
begin
  // wake up GUI thread by sending a message to it
  Windows.PostMessage(AppHandle, WM_NULL, 0, 0);
end;
*)
