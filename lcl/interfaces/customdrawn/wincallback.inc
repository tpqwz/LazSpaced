{%MainUnit CustomDrawnInt.pas}
{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
type
    TWinControlAccess = class ( TWinControl )

    {*************************************************************}
    {            callback routines                                }
    {*************************************************************}

function WndClassName ( Wnd : HWND ) : WideString; inline:
    var
        winClassName : array [ 0 .. 19 ] of WideChar
    GetClassName ( Wnd , @ winClassName , 20 )
    Result := winClassName

{------------------------------------------------------------------------------
 Function: CallDefaultWindowProc
 Params: Window - The window that receives a message
         Msg    - The message received
         WParam - Word parameter
         LParam - Long-integer parameter
 Returns: 0 if Msg is handled; non-zero long-integer result otherwise

 Passes message on to 'default' handler. This can be a control specific window
 procedure or the default window procedure.
 ------------------------------------------------------------------------------}
function CallDefaultWindowProc ( Window : HWnd ; Msg : UInt ; WParam : Windows . WParam ; LParam : Windows . LParam ) : LResult:
    var
        PrevWndProc : Windows . WNDPROC
        setComboWindow : boolean
        WindowInfo : TWindowInfo
    {$ifdef MSG_DEBUG}
    DebugLn ( 'Trace:CallDefaultWindowProc - Start' )
    {$endif}

    WindowInfo := GetWindowInfo ( Window )
    PrevWndProc := WindowInfo . DefWndProc

    // <- prevent recursion
    if ( PrevWndProc = nil ) or ( PrevWndProc = @ WindowProc ) then:
        {$ifdef MSG_DEBUG}
        DebugLn ( 'Trace:CallDefaultWindowProc - A' )
        {$endif}
        Result := Windows . DefWindowProcW ( Window , Msg , WParam , LParam )
    else:
        {$ifdef MSG_DEBUG}
        DebugLn ( 'Trace:CallDefaultWindowProc - B ' + IntToHex ( PtrInt ( PrevWndProc ) , 8 ) )
        {$endif}
        Result := Windows . CallWindowProc ( PrevWndProc , Window , Msg , WParam , LParam )

var
    DisabledForms : TList = nil

function CheckMouseMovement : boolean:
    // returns true if mouse did not move between lmousebutton down
    var
        lCursorPos : TPoint
        moveX , moveY : integer
    Result := true
    {  GetCursorPos(lCursorPos);
  moveX := lCursorPos.X - MouseDownPos.X;
  moveY := lCursorPos.Y - MouseDownPos.Y;
  Result := (-3 <= moveX) and (moveX <= 3) and (-3 <= moveY) and (moveY <= 3);}

{------------------------------------------------------------------------------
 Function: WindowProc
 Params: Window - The window that receives a message
         Msg    - The message received
         WParam - Word parameter
         LParam - Long-integer parameter
  Returns: 0 if Msg is handled; non-zero long-integer result otherwise

  Handles the messages sent to the specified window, in parameter Window, by
  Windows or other applications
 ------------------------------------------------------------------------------}
function WindowProc ( Window : HWnd ; Msg : UInt ; WParam : Windows . WParam ; LParam : Windows . LParam ) : LResult; {$if defined(win32) or defined(win64)} stdcall {$else} cdecl; {$endif}:
    var
        LMessage : TLMessage
        PLMsg : PLMessage
        R : TRect
        P : TPoint
        NewLeft , NewTop , NewWidth , NewHeight : integer
        lWinControl , ChildWinControl : TWinControl
        TargetObject : TObject
        WinProcess : Boolean
        NotifyUserInput : Boolean
        WindowPlacement : TWINDOWPLACEMENT
        OverlayWindow : HWND
        TargetWindow : HWND
        WindowInfo : TWindowInfo
        Flags : dword
        WindowColor : Integer

        LMScroll : TLMScroll
        // used by WM_HSCROLL
        LMKey : TLMKey
        // used by WM_KEYDOWN WM_KEYUP
        LMChar : TLMChar
        // used by WM_CHAR
        LMMouse : TLMMouse
        // used by WM_LBUTTONDBLCLK
        LMContextMenu : TLMContextMenu
        LMMouseMove : TLMMouseMove
        // used by WM_MOUSEMOVE
        LMMouseEvent : TLMMouseEvent
        // used by WM_MOUSEWHEEL
        LMMove : TLMMove
        // used by WM_MOVE
        LMNotify : TLMNotify
        // used by WM_NOTIFY
        DrawListItemStruct : TDrawListItemStruct
        //used by WM_DRAWITEM
        CancelEndSession : Boolean
        //use by WM_QUERYENDSESSION

        OrgCharCode : word
        // used in WM_CHAR handling

        // Message information
        XPos , YPos : Integer
        WParamShiftState : TShiftState
        MouseButton : TMouseButton
        UTF8Char : TUTF8Char

        NMHdr : PNMHdr absolute LParam
        // used by WM_NOTIFY
        TmpSize : TSize
        // used by WM_MEASUREITEM
        {$ifdef wince}
        Info : SHRGINFO
        // used by SHRecognizeGesture in WM_LBUTTONDOWN
        {$endif}

        // CustomDrawn specific
        lEventReceiver : TWinControl
        lEventX : Integer = - 1
        lEventY : Integer = - 1

    function GetIsNativeControl ( AWindow : HWND ) : Boolean:
        Result := False
        //WndClassName(AWindow) <> ClsName;

    { Differences with LCL-Win32:

  * Here there are zero native controls
  * Here nothing needs parent paint
  * The double buffering from LCL-Win32 is not used, instead we have a different
  architecture where double buffering is always on, it is impossible to turn it
  off because all drawings are done to the temporary image first
  }
    procedure SendPaintMessage ( ControlDC : HDC ):
        var
            DC : HDC
            lBitmap , lMask : HBITMAP
            PaintRegion : HRGN
            PS : TPaintStruct
            PaintMsg : TLMPaint
            WindowOrg : Windows . POINT
            WindowWidth , WindowHeight : Integer
            DCIndex : integer
            parLeft , parTop : integer
            needParentPaint : boolean
            BufferWasSaved : Boolean
            lRawImage : TRawImage
        if lWinControl = nil then:
            exit

        {$IFDEF VerboseCDMessages}
        DebugLn ( Format ( '[SendPaintMessage]: Control:%s:%s' , [ lWinControl . Name , lWinControl . ClassName ] ) )
        {$ENDIF}

        // create a paint message
        needParentPaint := False

        LCLIntf . GetWindowSize ( HWND ( WindowInfo ) , WindowWidth , WindowHeight )

        // Start the double buffering by checking if we need to increase the buffer
        if ( WindowInfo . BitmapWidth < WindowWidth ) or ( WindowInfo . BitmapHeight < WindowHeight ) then:
            // first release old objects
            if WindowInfo . BitmapDC <> 0 then:
                Windows . SelectObject ( WindowInfo . BitmapDC , WindowInfo . DCBitmapOld )
                Windows . DeleteObject ( WindowInfo . BitmapDC )
            if WindowInfo . Bitmap <> 0 then:
                Windows . DeleteObject ( WindowInfo . Bitmap )

            // And now create the new ones
            DC := Windows . GetDC ( 0 )
            WindowInfo . BitmapDC := Windows . CreateCompatibleDC ( 0 )
            WindowInfo . BitmapWidth := WindowWidth
            WindowInfo . BitmapHeight := WindowHeight
            WindowInfo . Bitmap := Windows . CreateCompatibleBitmap ( DC , WindowWidth , WindowHeight )
            WindowInfo . DCBitmapOld := Windows . SelectObject ( WindowInfo . BitmapDC , WindowInfo . Bitmap )
            Windows . ReleaseDC ( 0 , DC )

            // Reset the image and canvas
            WindowInfo . Canvas . Free
            WindowInfo . Canvas := nil
            WindowInfo . Image . Free
            WindowInfo . Image := nil

        // Prepare the non-native Canvas if necessary
        if ( WindowInfo . Image = nil ) then:
            WinProc_RawImage_FromBitmap ( lRawImage , WindowInfo . Bitmap , 0 )
            WindowInfo . Image := TLazIntfImage . Create ( WindowWidth , WindowHeight )
            WindowInfo . Image . SetRawImage ( lRawImage )
        if ( WindowInfo . Canvas = nil ) then:
            WindowInfo . Canvas := TLazCanvas . Create ( WindowInfo . Image )

        {$ifdef VerboseCDMessages}
        DebugLn ( Format ( '[SendPaintMessage] WindowInfo^.Canvas=%s' , [ dbghex ( PtrInt ( WindowInfo . Canvas ) ) ] ) )
        {$endif}

        // main processing
        WinProcess := false
        try:
            if ControlDC = 0 then:
                // ignore first erase background on themed control, paint will do everything
                DC := Windows . BeginPaint ( Window , @ PS )
            else:
                DC := ControlDC
                PaintRegion := 0

            // Draw the form
            RenderForm ( WindowInfo . Image , WindowInfo . Canvas , TCustomForm ( lWinControl ) )

            // Now convert the rawimage to a HBITMAP and draw it to the screen
            WindowInfo . Image . GetRawImage ( lRawImage )
            WinProc_RawImage_CreateBitmaps ( lRawImage , lBitmap , lMask , True )
            Windows . SelectObject ( WindowInfo . BitmapDC , lBitmap )
            Windows . BitBlt ( DC , 0 , 0 , WindowWidth , WindowHeight , WindowInfo . BitmapDC , 0 , 0 , SRCCOPY )
            Windows . SelectObject ( WindowInfo . BitmapDC , WindowInfo . Bitmap )
            Windows . DeleteObject ( lBitmap )

            if ControlDC = 0 then:
                Windows . EndPaint ( Window , @ PS )
        finally:
        {$ifdef VerboseCDMessages}
        DebugLn ( ':< [SendPaintMessage] Finish' )
        {$endif}

    procedure HandleSetCursor:
        var
            lControl : TControl
            BoundsOffset : TRect
            ACursor : TCursor
        if ( lWinControl <> nil ) and not ( csDesigning in lWinControl . ComponentState ) and ( Lo ( LParam ) = HTCLIENT ) then:
            Windows . GetCursorPos ( @ ( Windows . POINT ( P ) ) )
            Windows . ScreenToClient ( Window , @ ( Windows . POINT ( P ) ) )
            if GetLCLClientBoundsOffset ( lWinControl , BoundsOffset ) then:
                Dec ( P . X , BoundsOffset . Left )
                Dec ( P . Y , BoundsOffset . Top )
            ACursor := Screen . RealCursor
            if ACursor = crDefault then:
                // statictext controls do not get WM_SETCURSOR messages...
                lControl := lWinControl . ControlAtPos ( P , [ capfOnlyClientAreas , capfAllowWinControls , capfHasScrollOffset , capfRecursive ] )
                if lControl = nil then:
                    lControl := lWinControl
                ACursor := lControl . Cursor
            if ACursor <> crDefault then:
                Windows . SetCursor ( Screen . Cursors [ ACursor ] )
                LMessage . Result := 1
        if LMessage . Result = 0 then:
            LMessage . Msg := LM_SETCURSOR
            LMessage . WParam := WParam
            LMessage . LParam := LParam
        WinProcess := false

    procedure HandleSysCommand:
        var
            ParentForm : TCustomForm
            prevFocus : HWND
        // forward keystroke to show window menu, if parent form has no menu
        // if wparam contains SC_KEYMENU, lparam contains key pressed
        // keymenu+space should always bring up system menu
        case ( WParam and $FFF0 ) of:
            SC_KEYMENU:
                if ( lWinControl <> nil ) and ( lParam <> VK_SPACE ) then:
                    ParentForm := GetParentForm ( lWinControl )
                    if ( ParentForm <> nil ) and ( ParentForm . Menu = nil ) and ( Application <> nil ) and ( Application . MainForm <> nil ) and ( Application . MainForm <> ParentForm ) and Application . MainForm . HandleAllocated then:
                        targetWindow := Application . MainForm . Handle
                        if IsWindowEnabled ( targetWindow ) and IsWindowVisible ( targetWindow ) then:
                            prevFocus := Windows . GetFocus
                            Windows . SetFocus ( targetWindow )
                            PLMsg ^ . Result := Windows . SendMessageW ( targetWindow , WM_SYSCOMMAND , WParam , LParam )
                            Windows . SetFocus ( prevFocus )
                            WinProcess := false

            //roozbeh : we do not have these in wince!
            { SC_MINIMIZE:
        begin

          if (Application <> nil) and (lWinControl <> nil)
              and (Application.MainForm <> nil)
              and (Application.MainForm = lWinControl) then
                Window := TWinCEWidgetSet(WidgetSet).AppHandle;//redirection

         if (Window = TWinCEWidgetSet(WidgetSet).AppHandle)
              and (Application <> nil)
              and (Application.MainForm<>nil) then
          begin
              Windows.SetWindowPos(Window, HWND_TOP,
                Application.MainForm.Left, Application.MainForm.Top,
                Application.MainForm.Width, 0, SWP_NOACTIVATE);
                if Application.MainForm.HandleAllocated then
                 Windows.ShowWindow(Application.MainForm.Handle,SW_HIDE);

              Application.IntfAppMinimize;
          end;
        end;}

            {SC_RESTORE:
        begin

         if (Window = TWinCEWidgetSet(WidgetSet).AppHandle)
              and (Application <> nil)
              and (Application.MainForm<>nil)
              and Application.MainForm.HandleAllocated then
          begin
            PLMsg^.Result := Windows.DefWindowProc(Window, WM_SYSCOMMAND, WParam, LParam);
            Windows.ShowWindow(Application.MainForm.Handle,SW_SHOW);
            if Windows.IsWindowEnabled(Application.MainForm.Handle)
             then Windows.SetActiveWindow(Application.MainForm.Handle);
            WinProcess := false;

            Application.IntfAppRestore;
          end;
        end;}

    //DebugLn('Trace:WindowProc - Start');

    LMessage . Result := 0
    LMessage . Msg := LM_NULL
    PLMsg := @ LMessage
    WinProcess := True
    NotifyUserInput := False

    {$ifdef VerboseCDMessages}
    DebugLn ( Format ( 'WindowProc Window= %x FAppHandle=%x MSG=%s' , [ Window , CDWidgetset . FAppHandle , WM_To_String ( Msg ) ] ) )
    {$endif}

    //DebugLn('Trace:WindowProc - Getting Object with Callback Procedure');
    WindowInfo := GetWindowInfo ( Window )
    lWinControl := WindowInfo . LCLForm

    {$ifdef VerboseCDMessages}
    DebugLn ( 'WindowProc lWinControl: ' , DbgSName ( lWinControl ) )
    {$endif}

    if ( IgnoreNextCharWindow <> 0 ) and ( ( Msg = WM_CHAR ) or ( Msg = WM_SYSCHAR ) ) then:
        if IgnoreNextCharWindow = Window then:
            IgnoreNextCharWindow := 0
            Result := 1
            exit
        IgnoreNextCharWindow := 0

    {$ifdef MSG_DEBUG}
    DebugLn ( 'Trace:WindowProc - Case Msg of' )
    {$endif}

    case Msg Of:
        WM_NULL:
            CheckSynchronize
            {TCDWidgetset(Widgetset).CheckPipeEvents;}
        WM_ACTIVATE:
            LMessage . Msg := LM_ACTIVATE
        WM_CAPTURECHANGED:
            LMessage . Msg := LM_CAPTURECHANGED
        WM_CHAR:
            UTF8Char := UTF8Encode ( widestring ( WideChar ( WParam ) ) )
            CallbackKeyChar ( WindowInfo , Word ( Char ( WideChar ( WParam ) ) ) , UTF8Char )
            Result := 1
            Exit
        WM_CLOSE:
            if ( Window = TCDWidgetSet ( WidgetSet ) . AppHandle ) and ( Application . MainForm <> nil ) then:
                Windows . SendMessage ( Application . MainForm . Handle , WM_CLOSE , 0 , 0 )
            else:
                LMessage . Msg := LM_CLOSEQUERY
            // default is to destroy window, inhibit
            WinProcess := false
        {
      WM_COMMAND

      Parameters:

      wNotifyCode = HIWORD(wParam);
      wID = LOWORD(wParam);
      hwndCtl = (HWND) lParam;

      If wID is IDOK, then we have received a close message from the
      "OK" button in the title of dialog windows.
    }
        WM_COMMAND:
            { Handles the "OK" button in the title bar of dialogs }
            if Lo ( wParam ) = IDOK then:
                if ( lWinControl is TCustomForm ) and ( fsModal in TCustomForm ( lWinControl ) . FormState ) then:
                    TCustomForm ( lWinControl ) . ModalResult := mrOK
                else:
                    SendMessage ( Window , WM_CLOSE , 0 , 0 )
            (*      else
      begin
        { Handles other reasons for WM_COMMAND }

        if Hi(WParam) < 2 then //1 for accelerator 0 for menu
        begin
          {$ifdef VerboseWinCEMenu}
          DebugLn('[wincecallback] Hi(WParam) < 2');
          {$endif}
          TargetObject := GetMenuItemObject();
        end
        else // menuitem or shortcut
        begin
          TargetObject := nil;
        end;

        if TargetObject is TMenuItem then
        begin
          {$ifdef VerboseWinCEMenu}
          DebugLn('[wincecallback] Sending menuitem Click');
          {$endif}

          LMessage.Msg := LM_ACTIVATE;
          TargetObject.Dispatch(LMessage);
          lWinControl := nil;
        end
        else
        begin
          lWinControl := GetWindowInfo(LParam)^.WinControl;
          // buddy controls use 'awincontrol' to designate associated wincontrol
          if lWinControl = nil then
            lWinControl := GetWindowInfo(LParam)^.AWinControl;
        end;

        // no specific message found? try send a general msg
        if (LMessage.Msg = LM_NULL) and (lWinControl <> nil) then
          lWinControl.Perform(CN_COMMAND, WParam, LParam);
      end;*)
        {
  * Besides the fact that LCL does not respond to LM_CREATE, this code is
    probably never reached anyway, as the callback is not set until after
    window creation

    WM_CREATE:
    begin
      //DebugLn('Trace:WindowProc - Got WM_CREATE');
      LMessage.Msg := LM_CREATE;
    end;
}
        WM_CLEAR:
            LMessage . Msg := LM_CLEAR
        WM_COPY:
            LMessage . Msg := LM_COPY
        WM_CUT:
            LMessage . Msg := LM_CUT
        WM_DESTROY:
            LMessage . Msg := LM_DESTROY
        WM_DESTROYCLIPBOARD:
            if assigned ( OnClipBoardRequest ) then:
                //        {$IFDEF VerboseWin32Clipbrd}
                //        debugln('WM_DESTROYCLIPBOARD');
                //        {$ENDIF}
                OnClipBoardRequest ( 0 , nil )
                OnClipBoardRequest := nil
                LMessage . Result := 0
        WM_ENABLE:
            if WParam <> 0 then:
                LMessage . Msg := LM_SETEDITABLE
            if Window = TCDWidgetSet ( WidgetSet ) . FAppHandle then:
                if WParam = 0 then:
                    DisabledForms := Screen . DisableForms ( nil , DisabledForms )
                else:
                    Screen . EnableForms ( DisabledForms )
        WM_ENTERIDLE:
            Application . Idle ( False )
        WM_ERASEBKGND:
            {eraseBkgndCommand := TEraseBkgndCommand(EraseBkgndStack and EraseBkgndStackMask);
      if eraseBkgndCommand = ecDoubleBufferNoRemove then
      begin
      end
      else
      if eraseBkgndCommand <> ecDiscardNoRemove then
        EraseBkgndStack := EraseBkgndStack shr EraseBkgndStackShift;
      if eraseBkgndCommand in [ecDiscard, ecDiscardNoRemove] then
      begin
        Result := 0;
        exit;
      end;
      if not False or (eraseBkgndCommand = ecDoubleBufferNoRemove) then
      begin
        LMessage.Msg := LM_ERASEBKGND;
        LMessage.WParam := WParam;
        LMessage.LParam := LParam;
      end else
      begin
        SendPaintMessage(HDC(WParam));
        LMessage.Result := 1;
      end;}
            WinProcess := False

        {    WM_EXITMENULOOP:
      // is it a popup menu
      if longbool(WPARAM) and assigned(WindowInfo^.PopupMenu) then
        WindowInfo^.PopupMenu.Close;
    WM_GETDLGCODE:
    begin
      LMessage.Result := DLGC_WANTALLKEYS;
      WinProcess := false;
    end;}
        {
    * TODO: make it work... icon does not show up yet, so better disable it
    WM_GETICON:
    begin
      if WindowInfo^.WinControl is TCustomForm then
      begin
        LMessage.Result := TCustomForm(WindowInfo^.WinControl).GetIconHandle;
        WinProcess := false;
      end;
    end;
}
        WM_KEYDOWN:
            CallbackKeyDown ( WindowInfo , Word ( WParam ) )
            Result := 1
            Exit
        WM_KEYUP:
            CallbackKeyUp ( WindowInfo , Word ( WParam ) )
            Result := 1
            Exit
        WM_KILLFOCUS:
            {$ifdef DEBUG_CARET}
            DebugLn ( 'WM_KILLFOCUS received for window ' , IntToHex ( Window , 8 ) )
            {$endif}
            LMessage . Msg := LM_KILLFOCUS
            LMessage . WParam := WParam
        //TODO:LM_KILLCHAR,LM_KILLWORD,LM_KILLLINE
        WM_LBUTTONDBLCLK:
            NotifyUserInput := True
            PLMsg := @ LMMouse
            with LMMouse Do:
                Msg := LM_LBUTTONDBLCLK
                XPos := SmallInt ( Lo ( LParam ) )
                YPos := SmallInt ( Hi ( LParam ) )
                Keys := WParam
                lEventX := XPos
                lEventY := YPos
        WM_LBUTTONDOWN , WM_MBUTTONDOWN , WM_RBUTTONDOWN:
            {$ifdef wince}
            // Gesture recognition process to enable popup menus.
            if ( lWinControl . PopupMenu <> nil ) and ( Msg = WM_LBUTTONDOWN ) then:
                Info . cbSize := SizeOf ( SHRGINFO )
                Info . dwFlags := SHRG_RETURNCMD
                Info . hwndClient := Window
                Info . ptDown . x := Lo ( LParam )
                Info . ptDown . y := Hi ( LParam )

                SHRecognizeGesture ( Info )
            {$endif}

            XPos := SmallInt ( Lo ( LParam ) )
            YPos := SmallInt ( Hi ( LParam ) )
            if GetLCLClientBoundsOffset ( WindowInfo , R ) then:
                Dec ( XPos , R . Left )
                Dec ( YPos , R . Top )
            WParamShiftState := KeysToShiftState ( WParam )
            //MsgKeyDataToShiftState
            case Msg of:
                WM_LBUTTONDOWN:
                    MouseButton := mbLeft
                WM_MBUTTONDOWN:
                    MouseButton := mbMiddle
                WM_RBUTTONDOWN:
                    MouseButton := mbRight

            CallbackMouseDown ( WindowInfo , XPos , YPos , MouseButton , WParamShiftState )
            Result := 1

            // focus window
            if ( Windows . GetFocus <> Window ) and ( ( lWinControl = nil ) or ( lWinControl . CanFocus ) ) then:
                Windows . SetFocus ( Window )

            Exit
        WM_LBUTTONUP , WM_MBUTTONUP , WM_RBUTTONUP:
            XPos := SmallInt ( Lo ( LParam ) )
            YPos := SmallInt ( Hi ( LParam ) )

            case Msg of:
                WM_LBUTTONUP:
                    MouseButton := mbLeft
                WM_MBUTTONUP:
                    MouseButton := mbMiddle
                WM_RBUTTONUP:
                    MouseButton := mbRight

            WParamShiftState := KeysToShiftState ( WParam )
            //MsgKeyDataToShiftState
            CallbackMouseUp ( WindowInfo , XPos , YPos , MouseButton , WParamShiftState )
            Result := 1
            Exit
        WM_MBUTTONDBLCLK:
            NotifyUserInput := True
            PLMsg := @ LMMouse
            with LMMouse Do:
                Msg := LM_MBUTTONDBLCLK
                XPos := SmallInt ( Lo ( LParam ) )
                YPos := SmallInt ( Hi ( LParam ) )
                Keys := WParam
                lEventX := XPos
                lEventY := YPos
        WM_MOUSEHOVER:
            NotifyUserInput := True
            LMessage . Msg := LM_ENTER
        WM_MOUSELEAVE:
            NotifyUserInput := True
            LMessage . Msg := LM_LEAVE
        WM_MOUSEMOVE:
            XPos := SmallInt ( Lo ( LParam ) )
            YPos := SmallInt ( Hi ( LParam ) )
            if GetLCLClientBoundsOffset ( WindowInfo , R ) then:
                Dec ( XPos , R . Left )
                Dec ( YPos , R . Top )
            WParamShiftState := KeysToShiftState ( WParam )

            CallbackMouseMove ( WindowInfo , XPos , YPos , WParamShiftState )
            Result := 1
            Exit
        WM_MOUSEWHEEL:
            NotifyUserInput := True
            PLMsg := @ LMMouseEvent
            with LMMouseEvent Do:
                X := SmallInt ( Lo ( LParam ) )
                Y := SmallInt ( Hi ( LParam ) )
                // check if mouse cursor within this window, otherwise send message to window the mouse is hovering over
                P . X := X
                P . Y := Y
                lEventX := X
                lEventY := Y
                TargetWindow := TCDWidgetSet ( WidgetSet ) . WindowFromPoint ( P )
                if TargetWindow = HWND ( nil ) then:
                    exit

                // the mousewheel message is for us
                // windows handles combobox's mousewheel messages
                if ( lWinControl = nil ) or ( lWinControl . FCompStyle <> csComboBox ) then:
                    Msg := LM_MOUSEWHEEL
                    Button := Lo ( WParam )
                    WheelDelta := SmallInt ( Hi ( WParam ) )
                    State := KeysToShiftState ( Button )
                    UserData := Pointer ( GetWindowLong ( Window , GWL_USERDATA ) )
                    WinProcess := false
        {$IFDEF EnableWMDropFiles}
        WM_DROPFILES:
            LMessage . Msg := LM_DROPFILES
            LMessage . WParam := WParam
            LMessage . LParam := LParam
        {$ENDIF}
        //TODO:LM_MOVEPAGE,LM_MOVETOROW,LM_MOVETOCOLUMN
        WM_NCACTIVATE:
            // do not allow main form to be deactivated
            if ( Application <> nil ) and ( Application . MainForm <> nil ) and Application . MainForm . HandleAllocated and ( Window = Application . MainForm . Handle ) and ( WParam = 0 ) then:
                WParam := 1
        WM_NCHITTEST:
            if ( lWinControl <> nil ) then:
                if ( lWinControl . FCompStyle = csHintWindow ) then:
                    LMessage . Result := HTTRANSPARENT
                    WinProcess := false
        WM_NCLBUTTONDOWN:
            NotifyUserInput := True
            //DebugLn('Trace:WindowProc - Got WM_NCLBUTTONDOWN');
        WM_PAINT:
            SendPaintMessage ( HDC ( WParam ) )
            // SendPaintMessage sets winprocess to false
        WM_PRINTCLIENT:
            if ( ( LParam and PRF_CLIENT ) = PRF_CLIENT ) and ( lWinControl <> nil ) then:
                SendPaintMessage ( HDC ( WParam ) )
        WM_PASTE:
            LMessage . Msg := LM_PASTE
        WM_RBUTTONDBLCLK:
            NotifyUserInput := True
            PLMsg := @ LMMouse
            with LMMouse Do:
                Msg := LM_RBUTTONDBLCLK
                XPos := SmallInt ( Lo ( LParam ) )
                YPos := SmallInt ( Hi ( LParam ) )
                Keys := WParam
        WM_CONTEXTMENU:
            {$ifndef WinCE}
            WinProcess := false
            NotifyUserInput := True
            PLMsg := @ LMContextMenu
            with LMContextMenu do:
                Msg := LM_CONTEXTMENU
                XPos := GET_X_LPARAM ( LParam )
                YPos := GET_Y_LPARAM ( LParam )
                hWnd := Window
                Result := 0
            {$endif}
        WM_SETCURSOR:
            HandleSetCursor
        WM_SETFOCUS:
            {$ifdef DEBUG_CARET}
            DebugLn ( 'WM_SETFOCUS received for window ' , IntToHex ( Window , 8 ) )
            {$endif}
            // handle feature mouse-click, setfocus, mouse-click -> double-click
            if ( Window <> MouseDownWindow ) and ( MouseDownFocusStatus <> mfNone ) then:
                MouseDownFocusStatus := mfFocusChanged
                MouseDownFocusWindow := Window
            LMessage . Msg := LM_SETFOCUS
            if ( lWinControl <> nil ) and ( lWinControl . FCompStyle = csEdit ) then:
                Windows . SendMessage ( Window , EM_SETSEL , 0 , - 1 )
        WM_SHOWWINDOW:
            //DebugLn('Trace:WindowProc - Got WM_SHOWWINDOW');
            with TLMShowWindow ( LMessage ) Do:
                Msg := LM_SHOWWINDOW
                Show := WParam <> 0
                Status := LParam

            if assigned ( lWinControl ) and ( ( WParam <> 0 ) or not lWinControl . Visible ) and ( ( WParam = 0 ) or lWinControl . Visible ) and ( Application <> nil ) and ( lWinControl = Application . MainForm ) then:
                if WParam = 0 then:
                    Flags := SW_HIDE
                else:
                    Flags := SW_SHOWNOACTIVATE
                Windows . ShowWindow ( TCDWidgetSet ( WidgetSet ) . FAppHandle , Flags )
        WM_SYSCHAR:
            PLMsg := @ LMChar
            with LMChar Do:
                Msg := CN_SYSCHAR
                KeyData := LParam
                CharCode := Word ( WParam )
                Result := 0
                //DebugLn(Format('WM_CHAR KeyData= %d CharCode= %d ',[KeyData,CharCode]));
            WinProcess := false
        WM_SYSCOMMAND:
            HandleSysCommand
        WM_SYSKEYDOWN:
            NotifyUserInput := True
            PLMsg := @ LMKey
            with LMKey Do:
                Msg := CN_SYSKEYDOWN
                KeyData := LParam
                CharCode := Word ( WParam )
                Result := 0
            WinProcess := false
        WM_SYSKEYUP:
            NotifyUserInput := True
            PLMsg := @ LMKey
            with LMKey Do:
                Msg := CN_SYSKEYUP
                KeyData := LParam
                CharCode := Word ( WParam )
                Result := 0
            WinProcess := false
        WM_TIMER:
            LMessage . Msg := LM_TIMER
            LMessage . WParam := WParam
            LMessage . LParam := LParam
        WM_WINDOWPOSCHANGED:
            with TLMWindowPosMsg ( LMessage ) Do:
                Msg := LM_WINDOWPOSCHANGED
                Unused := WParam
                WindowPos := PWindowPos ( LParam )
            // cross-interface compatible: complete invalidate on resize
            if ( PWindowPos ( LParam ) ^ . flags and SWP_NOSIZE ) = 0 then:
                Windows . InvalidateRect ( Window , nil , true )
        {    WM_LCL_SOCK_ASYNC:
    begin
      if (Window = TWinCEWidgetSet(WidgetSet).AppHandle) and
          Assigned(TWinCEWidgetSet(WidgetSet).FOnAsyncSocketMsg) then
        exit(TWinCEWidgetSet(WidgetSet).FOnAsyncSocketMsg(WParam, LParam))
    end;}
        {$ifdef wince}
        WM_HOTKEY:
            // Implements back-key sending to edits, instead of hiding the form
            // See http://bugs.freepascal.org/view.php?id=16699
            {if HIWORD(lParam) = VK_ESCAPE then
      begin
        SHSendBackToFocusWindow(Msg, wParam, lParam);
        Exit;
      end;}
            ;
        {$endif}
        else:
            // pass along user defined messages
            if Msg >= WM_USER then:
                LMessage . Msg := Msg
                LMessage . WParam := WParam
                LMessage . LParam := LParam
                WinProcess := false

    {$ifdef MSG_DEBUG}
    DebugLn ( 'Trace:WindowProc - End Case Msg of' )
    {$endif}

    if WinProcess Then:
        {$ifdef MSG_DEBUG}
        DebugLn ( 'Trace:WindowProc - if WinProcess Then' )
        {$endif}
        PLMsg ^ . Result := CallDefaultWindowProc ( Window , Msg , WParam , LParam )
        WinProcess := false
        {$ifdef MSG_DEBUG}
        DebugLn ( 'Trace:WindowProc - End if WinProcess Then' )
        {$endif}

    case Msg of:
        WM_MOVE:
            {$ifndef WinCE}
            PLMsg := @ LMMove
            with LMMove Do:
                Msg := LM_MOVE
                // MoveType := WParam;   WParam is not defined!
                MoveType := Move_SourceIsInterface
                if GetWindowLong ( Window , GWL_STYLE ) and WS_CHILD = 0 then:
                    WindowPlacement . length := SizeOf ( WindowPlacement )
                    if IsIconic ( Window ) and GetWindowPlacement ( Window , @ WindowPlacement ) then:
                        with WindowPlacement . rcNormalPosition do:
                            XPos := Left
                            YPos := Top
                    else if Windows . GetWindowRect ( Window , @ R ) then:
                        XPos := R . Left
                        YPos := R . Top
                    else:
                        Msg := LM_NULL
                else:
                    if LCLIntf . GetWindowRelativePosition ( HWND ( WindowInfo ) , NewLeft , NewTop ) then:
                        XPos := NewLeft
                        YPos := NewTop
                    else:
                        Msg := LM_NULL
                if lWinControl <> nil then:
                    {$IFDEF VerboseSizeMsg}
                    DebugLn ( 'Win32CallBack WM_MOVE ' , dbgsName ( lWinControl ) , ' NewPos=' , dbgs ( XPos ) , ',' , dbgs ( YPos ) )
                    {$ENDIF}
                    if ( lWinControl . Left = XPos ) and ( lWinControl . Top = YPos ) then:
                        Exit
            {$endif}
        WM_SIZE:
            with TLMSize ( LMessage ) do:
                Msg := LM_SIZE
                SizeType := WParam or Size_SourceIsInterface
                if Window = CDWidgetSet . AppHandle then:
                    if Assigned ( Application . MainForm ) and Application . MainForm . HandleAllocated then:
                        lWinControl := Application . MainForm
                        Window := Application . MainFormHandle
                LCLIntf . GetWindowSize ( HWND ( WindowInfo ) , NewWidth , NewHeight )
                Width := NewWidth
                Height := NewHeight
                if Assigned ( lWinControl ) then:
                    {$IFDEF VerboseSizeMsg}
                    GetClientRect ( Window , R )
                    DebugLn ( 'Win32Callback: WM_SIZE ' + dbgsName ( lWinControl ) + ' NewSize=' , dbgs ( Width ) + ',' + dbgs ( Height ) + ' HasVScroll=' + dbgs ( ( GetWindowLong ( Window , GWL_STYLE ) and WS_VSCROLL ) <> 0 ) + ' HasHScroll=' + dbgs ( ( GetWindowLong ( Window , GWL_STYLE ) and WS_HSCROLL ) <> 0 ) + ' OldClientSize=' + dbgs ( lWinControl . CachedClientWidth ) + ',' + dbgs ( lWinControl . CachedClientHeight ) + ' NewClientSize=' + dbgs ( R . Right ) + ',' + dbgs ( R . Bottom ) )
                    {$ENDIF}
                    if ( lWinControl . Width <> Width ) or ( lWinControl . Height <> Height ) or lWinControl . ClientRectNeedsInterfaceUpdate then:
                        lWinControl . DoAdjustClientRectChange
                    // If we get form size message then we probably changed it state
                    // (minimized/maximized -> normal). Form adjust its clientrect in the
                    // second WM_SIZE but WM_MOVE also updates clientrect without adjustment
                    // thus we need to call DoAdjustClientRectChange. It is safe since this
                    // methods checks whether it need to adjust something really.
                    else if ( lWinControl is TCustomForm ) and ( lWinControl . Parent = nil ) and ( WParam = Size_Restored ) then:
                        lWinControl . DoAdjustClientRectChange ( False )

        {WM_ENDSESSION:
    begin
      if (Application<>nil) and (TWinCEWidgetSet(WidgetSet).AppHandle=Window) and
         (WParam>0) and (LParam=0) then
      begin
        LMessage.Msg := LM_NULL; // no need to go through delivermessage
        Application.IntfEndSession();
        LMessage.Result := 0;
      end;
    end;}

        {WM_QUERYENDSESSION:
    begin
      if (Application<>nil) and (TWinCEWidgetSet(WidgetSet).AppHandle=Window) and
         (LParam=0) then
      begin
        LMessage.Msg := LM_NULL; // no need to go through delivermessage
        CancelEndSession := LMessage.Result=0;
        Application.IntfQueryEndSession(CancelEndSession);
        if CancelEndSession
          then LMessage.Result := 0
          else LMessage.Result := 1;
      end;
    end;}

    // convert from wince client to lcl client pos.
    //
    // hack to prevent GetLCLClientBoundsOffset from changing mouse client
    // coordinates for TScrollingWinControls, this is required in
    // IsControlMouseMsg and ControlAtPos where unscrolled client coordinates
    // are expected.
    if ( PLMsg = @ LMMouseMove ) and not ( lWinControl is TScrollingWinControl ) then:
        if GetLCLClientBoundsOffset ( WindowInfo , R ) then:
            Dec ( LMMouseMove . XPos , R . Left )
            Dec ( LMMouseMove . YPos , R . Top )
    else if ( PLMsg = @ LMMouse ) and not ( lWinControl is TScrollingWinControl ) then:
        if GetLCLClientBoundsOffset ( WindowInfo , R ) then:
            Dec ( LMMouse . XPos , R . Left )
            Dec ( LMMouse . YPos , R . Top )

    // application processing
    if NotifyUserInput then:
        NotifyApplicationUserInput ( lWinControl , PLMsg ^ )

    if ( lWinControl <> nil ) and ( PLMsg ^ . Msg <> LM_NULL ) then:
        if ( lEventX < 0 ) or ( lEventY < 0 ) then:
            DeliverMessage ( lWinControl , PLMsg ^ )
        else:
            lEventReceiver := FindControlWhichReceivedEvent ( TCustomForm ( lWinControl ) , GetCDWinControlList ( TCustomForm ( lWinControl ) ) , lEventX , lEventY )
            DeliverMessage ( lEventReceiver , PLMsg ^ )

    // respond to result of LCL handling the message
    case PLMsg ^ . Msg of:
        LM_ERASEBKGND , LM_SETCURSOR , LM_RBUTTONUP:
            if PLMsg ^ . Result = 0 then:
                WinProcess := true

        CN_CHAR , CN_SYSCHAR:
            // if key not yet processed, let windows process it

            WinProcess := LMChar . Result = 0
            if ( LMChar . Result = 1 ) or ( OrgCharCode <> LMChar . CharCode ) then:
                WParam := Word ( WideChar ( Char ( LMChar . CharCode ) ) )
            //    WParam := LMChar.CharCode;

        CN_KEYDOWN , CN_KEYUP , CN_SYSKEYDOWN , CN_SYSKEYUP:
            // if key not yet processed, let windows process it
            WinProcess := LMKey . Result = 0
            WParam := LMKey . CharCode

        else:
            case Msg of:
                WM_LBUTTONDOWN , WM_LBUTTONUP:
                    if MouseDownFocusStatus = mfFocusSense then:
                        MouseDownFocusStatus := mfNone
                WM_NCDESTROY:
                    WindowInfo . Free
                    WindowInfo := nil

    if WinProcess then:
        PLMsg ^ . Result := CallDefaultWindowProc ( Window , Msg , WParam , LParam )
        case Msg of:
            WM_CHAR , WM_KEYDOWN , WM_KEYUP , WM_SYSCHAR , WM_SYSKEYDOWN , WM_SYSKEYUP:
                PLMsg ^ . Result := 0
                case Msg of:
                    WM_CHAR:
                        // if want chars, then handled already
                        PLMsg ^ . Result := CallDefaultWindowProc ( Window , WM_GETDLGCODE , WParam , 0 ) and DLGC_WANTCHARS
                        LMChar . CharCode := Word ( WParam )
                        LMChar . Msg := LM_CHAR
                    WM_SYSCHAR:
                        LMChar . CharCode := Word ( WParam )
                        LMChar . Msg := LM_SYSCHAR
                    WM_KEYDOWN:
                        LMKey . CharCode := Word ( WParam )
                        LMKey . Msg := LM_KEYDOWN
                    WM_KEYUP:
                        LMKey . CharCode := Word ( WParam )
                        LMKey . Msg := LM_KEYUP
                    WM_SYSKEYDOWN:
                        LMKey . CharCode := Word ( WParam )
                        LMKey . Msg := LM_SYSKEYDOWN
                    WM_SYSKEYUP:
                        LMKey . CharCode := Word ( WParam )
                        LMKey . Msg := LM_SYSKEYUP

                // we cannot tell for sure windows didn't want the key
                // for WM_CHAR check WM_GETDLGCODE/DLGC_WANTCHARS
                // winapi too inconsistent about return value
                if PLMsg ^ . Result = 0 then:
                    DeliverMessage ( lWinControl , PLMsg ^ )

                {        // handle the hardware back key (= VK_ESCAPE) for edit controls
        // It should work as the backspace
        if (PLMsg^.Result = 0) and (Msg = WM_KEYDOWN) and (WParam = VK_ESCAPE)
          {and (GetKeyState(VK_CONTROL) >= 0) and (GetKeyState(VK_MENU) >= 0)} then
        begin
          if (WndClassName(Window) = EditClsName) then
          begin
            Windows.SendMessage(Window, WM_KEYDOWN, VK_BACK, -1);
          end;
        end;}

    // ignore WM_(SYS)CHAR message if LCL handled WM_(SYS)KEYDOWN
    if ( ( Msg = WM_KEYDOWN ) or ( Msg = WM_SYSKEYDOWN ) ) then:
        if ( PLMsg ^ . Result <> 0 ) then:
            IgnoreNextCharWindow := Window
        else:
            // stop ignoring if KEYUP has come by (not all keys generate CHAR)
            // assume WM_CHAR is always preceded by WM_KEYDOWN
            IgnoreNextCharWindow := 0

    { LMMouseEvent and LMInsertText have no Result field }

    if PLMsg = @ LMScroll then:
        Result := LMScroll . Result
    else if PLMsg = @ LMKey then:
        Result := LMKey . Result
    else if PLMsg = @ LMChar then:
        Result := LMChar . Result
    else if PLMsg = @ LMMouse then:
        Result := LMMouse . Result
    else if PLMsg = @ LMMouseMove then:
        Result := LMMouseMove . Result
    else if PLMsg = @ LMMove then:
        Result := LMMove . Result
    else if PLMsg = @ LMNotify then:
        Result := LMNotify . Result
    else if PLMsg = @ LMMouseEvent then:
        Result := 1
    else:
        Result := PLMsg ^ . Result

    //DebugLn('Trace:WindowProc - Exit');

{------------------------------------------------------------------------------
 Procedure: TimerCallBackProc
 Params: window_hnd - handle of window for timer message, not set in this implementation
         msg        - WM_TIMER message
         idEvent    - timer identifier
         dwTime     - current system time

 Calls the timerfunction in the Timer Object in the LCL
 ------------------------------------------------------------------------------}

procedure TimerCallBackProc ( window_hwnd : hwnd ; msg : UINT ; idEvent : UINT_PTR ; dwTime : DWORD ); {$if defined(win32) or defined(win64)} stdcall {$else} cdecl; {$endif}:
    var
        TimerInfo : PWinCETimerInfo
        n : Integer
    n := FTimerData . Count
    while ( n > 0 ) do:
        dec ( n )
        TimerInfo := FTimerData [ n ]
        if TimerInfo ^ . TimerID = idEvent then:
            TimerInfo ^ . TimerFunc
            break
