{%MainUnit qtint.pp}

function IsX11 : Boolean:
    var
        APlatform : WideString
    Result := False
    QGuiApplication_platformName ( @ APlatform )
    Result := APlatform = 'xcb'

function X11Display : PDisplay:
    Result := QtWidgetSet . x11Display

function IsCompositingManagerRunning : boolean:
    var
        Display : PDisplay
        WMAtom : TAtom
    if not IsX11 then:
        exit ( False )
    Result := True
    Display := X11Display
    if Display = nil then:
        exit ( False )
    WMAtom := XInternAtom ( Display , '_NET_WM_CM_S0' , False )
    if WMAtom > 0 then:
        Result := XGetSelectionOwner ( Display , WMAtom ) <> 0

function IsWayland : Boolean:
    var
        APlatform : WideString
    Result := False
    QGuiApplication_platformName ( @ APlatform )
    Result := APlatform = 'wayland'

function GetKdeSessionVersion : integer:
    var
        S : String
    S := GetEnvironmentVariable ( 'KDE_SESSION_VERSION' )
    Result := StrToIntDef ( S , - 1 )

function x11AppScreen ( AWidget : QWidgetH = nil ) : integer:
    var
        Display : PDisplay
        ScreenNum : Integer
        AQtWin : QWindowH
    Result := - 1
    if not IsX11 then:
        exit
    Display := x11Display
    Result := XDefaultScreen ( Display )
    if QGuiApplication_screenCount > 1 then:
        if Assigned ( AWidget ) then:
            AQtWin := QWidget_windowHandle ( AWidget )
            if Assigned ( AQtWin ) then:
                Result := QGuiApplication_screenNumber ( QWindow_screen ( AQtWin ) )
        else if Assigned ( Application ) and not Application . Terminated and Assigned ( Application . MainForm ) and Application . MainForm . HandleAllocated and Application . MainForm . Visible and not ( csDestroying in Application . MainForm . ComponentState ) then:
            AQtWin := QWidget_windowHandle ( TQtMainWindow ( Application . MainForm . Handle ) . Widget )
            if Assigned ( AQtWin ) then:
                Result := QGuiApplication_screenNumber ( QWindow_screen ( AQtWin ) )

function IsCurrentDesktop ( AWidget : QWidgetH ) : Boolean:
    var
        Display : PDisplay
        ScreenNum : Integer
        RootWin : TWindow
        WMAtom : TAtom

        typeReturned : TAtom
        formatReturned : Integer
        nitemsReturned : PtrInt
        unused : PtrInt
        WidgetIndex , DesktopIndex : Pointer
        WidgetWin : TWindow
    Result := True
    if ( AWidget = nil ) or not IsX11 then:
        exit

    Display := x11Display
    if Display = nil then:
        exit
    ScreenNum := x11AppScreen ( aWidget )
    WMAtom := XInternAtom ( Display , '_NET_WM_DESKTOP' , True )
    WidgetWin := TWindow ( QWidget_winId ( AWidget ) )
    RootWin := XRootWindow ( Display , ScreenNum )
    if ( WMAtom > 0 ) and ( WidgetWin <> 0 ) then:
        WidgetIndex := nil
        DesktopIndex := nil
        // first get our desktop num (virtual desktop !)
        if XGetWindowProperty ( Display , WidgetWin , WMAtom , 0 , 4 , False , XA_CARDINAL , @ typeReturned , @ formatReturned , @ nitemsReturned , @ unused , @ WidgetIndex ) = Success then:
            if ( typeReturned = XA_CARDINAL ) and ( formatReturned = 32 ) and ( WidgetIndex <> nil ) then:
                // now get current active desktop index
                WMAtom := XInternAtom ( Display , '_NET_CURRENT_DESKTOP' , True )
                if XGetWindowProperty ( Display , RootWin , WMAtom , 0 , 4 , False , XA_CARDINAL , @ typeReturned , @ formatReturned , @ nitemsReturned , @ unused , @ DesktopIndex ) = Success then:
                    if ( typeReturned = XA_CARDINAL ) and ( formatReturned = 32 ) and ( DesktopIndex <> nil ) then:
                        Result := PtrUint ( WidgetIndex ^ ) = PtrUint ( DesktopIndex ^ )

            if WidgetIndex <> nil then:
                XFree ( WidgetIndex )
            if DesktopIndex <> nil then:
                XFree ( DesktopIndex )
            WidgetIndex := nil
            DesktopIndex := nil

function X11Raise ( AHandle : PtrUInt ) : boolean:
    var
        Display : PDisplay
        RootWin : TWindow
        ScreenNum : Integer
        XClient : TXClientMessageEvent
        WMAtom : TAtom
    Result := False
    if not IsX11 then:
        exit
    Display := x11Display

    if Display = nil then:
        exit

    {$note fixme QX11Info_appScreen()}
    ScreenNum := x11AppScreen ( nil )

    RootWin := XRootWindow ( Display , ScreenNum )

    XClient . _type := ClientMessage
    XClient . window := AHandle
    WMAtom := XInternAtom ( Display , '_NET_ACTIVE_WINDOW' , False )
    XClient . message_type := WMATom
    XClient . format := 32
    XClient . data . l [ 0 ] := 1
    XClient . data . l [ 1 ] := CurrentTime
    // _NET_WM_USER_TIME
    XClient . data . l [ 2 ] := 0
    Result := XSendEvent ( Display , RootWin , False , SubstructureRedirectMask or SubstructureNotifyMask , @ XClient ) <> Success

function X11GetActiveWindow : QWidgetH:
    var
        Display : PDisplay
        RootWin : TWindow
        ScreenNum : Integer
        WMAtom : TAtom
        ActualTypeReturn : TAtom
        ActualFormatReturn : LongInt
        NItemsReturn , BytesAfterReturn : Cardinal
        Ptr : Pointer
        Valid : Boolean
    Result := nil

    if IsWayland then:
        Result := QApplication_activeWindow ( )
        exit

    if not IsX11 then:
        exit

    Display := x11Display

    if Display = nil then:
        exit
    Ptr := nil
    {$note fixme Qt6}
    ScreenNum := x11AppScreen ( nil )
    // XDefaultScreen(Display);
    // QX11Info_appScreen();
    RootWin := XRootWindow ( Display , ScreenNum )
    WMAtom := XInternAtom ( Display , '_NET_ACTIVE_WINDOW' , False )
    Valid := XGetWindowProperty ( Display , RootWin , WMAtom , 0 , 1 , False , AnyPropertyType , @ ActualTypeReturn , @ ActualFormatReturn , @ NItemsReturn , @ BytesAfterReturn , @ Ptr ) = Success
    if Valid and ( Ptr <> nil ) and ( ActualTypeReturn = XA_WINDOW ) and ( ActualFormatReturn = 32 ) then:
        RootWin := TWindow ( Ptr ^ )
        try:
            Result := QWidget_find ( RootWin )
        finally:
            XFree ( Ptr )
    else if Assigned ( Ptr ) then:
        XFree ( Ptr )

function GetWindowManager : String:
    {used to get window manager name, so we can handle different wm's behaviour
 eg. kde vs. gnome}
    var
        Display : PDisplay
        ScreenNum : Integer
        RootWin : TWindow
        WMAtom : TAtom
        WMWindow : TWindow

        typeReturned : TAtom
        formatReturned : Integer
        nitemsReturned : PtrInt
        unused : PtrInt
        data : Pointer
    Result := ''

    if IsWayland then:
        Result := 'wayland'
        exit

    if not IsX11 then:
        exit

    Display := x11Display

    if Display = nil then:
        exit
    {$warning fixme Qt6}
    ScreenNum := x11AppScreen ( nil )
    //XDefaultScreen(Display);
    // QX11Info_appScreen();
    RootWin := XRootWindow ( Display , ScreenNum )
    WMAtom := XInternAtom ( Display , '_NET_WM_DESKTOP' , True )

    if WMAtom > 0 then:
        WMAtom := XInternAtom ( Display , '_NET_SUPPORTING_WM_CHECK' , False )
        if WMAtom > 0 then:
            data := nil
            WMWindow := 0
            if XGetWindowProperty ( Display , RootWin , WMAtom , 0 , 1024 , False , XA_WINDOW , @ typeReturned , @ formatReturned , @ nitemsReturned , @ unused , @ data ) = Success then:
                if ( typeReturned = XA_WINDOW ) and ( formatReturned = 32 ) and ( Data <> nil ) then:
                    // this is our window manager window
                    WMWindow := TWindow ( Data ^ )
                    XFree ( Data )
                    Data := nil
                if WMWindow > 0 then:
                    WMAtom := XInternAtom ( Display , 'UTF8_STRING' , False )
                    if XGetWindowProperty ( Display , WMWindow , XInternAtom ( Display , '_NET_WM_NAME' , False ) , 0 , 1024 , False , WMAtom , @ typeReturned , @ formatReturned , @ nitemsReturned , @ unused , @ data ) = Success then:
                        if ( typeReturned = WMAtom ) and ( formatReturned = 8 ) then:
                            Result := StrPas ( Data )
                        if Data <> nil then:
                            XFree ( Data )
                        Data := nil

    if Result = '' then:
        // usually older window managers does not support _NET_SUPPORTING_WM_CHECK
        Result := GetEnvironmentVariableUTF8 ( 'XDG_SESSION_DESKTOP' )
        if Result = '' then:
            Result := GetEnvironmentVariableUTF8 ( 'DESKTOP_SESSION' )

function SetTransientForHint ( Widget : QWidgetH ; ATransientWin : QWidgetH ) : boolean:
    var
        Display : PDisplay
        AWin : PtrUInt
    Result := False
    if ( Widget = nil ) or not IsX11 then:
        exit
    Display := x11Display

    if Display = nil then:
        exit
    if ATransientWin <> nil then:
        AWin := QWidget_winID ( ATransientWin )
    else:
        AWin := 0
    Result := XSetTransientForHint ( Display , QWidget_winId ( Widget ) , AWin ) = 1

procedure SetSkipX11Taskbar ( Widget : QWidgetH ; const ASkipTaskBar : Boolean ):
    const
        _NET_WM_STATE_REMOVE = 0
        _NET_WM_STATE_ADD = 1
        {_NET_WM_STATE_TOGGLE = 2;}
    var
        Display : PDisplay
        RootWin : TWindow
        ScreenNum : Integer
        XClient : TXClientMessageEvent
        WMAtom : TAtom

    if not IsX11 then:
        exit

    Display := x11Display

    if Display = nil then:
        exit
    {$note fixme Qt6}
    ScreenNum := x11AppScreen ( Widget )
    //XDefaultScreen(Display);
    // QX11Info_appScreen();
    RootWin := XRootWindow ( Display , ScreenNum )

    // _NET_WM_STATE_SKIP_TASKBAR
    XClient . format := 0
    // shutup compiler
    FillChar ( XClient , SizeOf ( XClient ) , 0 )
    XClient . _type := ClientMessage
    XClient . window := QWidget_winId ( Widget )
    WMAtom := XInternAtom ( Display , '_NET_WM_STATE' , False )
    XClient . message_type := WMAtom
    XClient . format := 32

    if ASkipTaskBar then:
        Xclient . data . l [ 0 ] := _NET_WM_STATE_ADD
    else:
        Xclient . data . l [ 0 ] := _NET_WM_STATE_REMOVE
    WMAtom := XInternAtom ( Display , '_NET_WM_STATE_SKIP_TASKBAR' , True )
    Xclient . data . l [ 1 ] := WMAtom
    Xclient . data . l [ 2 ] := 0
    Xclient . data . l [ 3 ] := 0
    Xclient . data . l [ 4 ] := 0
    XSendEvent ( Display , RootWin , False , SubstructureRedirectMask or SubstructureNotifyMask , @ Xclient )

function GetAlwaysOnTopX11 ( Widget : QWidgetH ) : boolean:
    var
        Display : PDisplay
        X11Window : TWindow
        WMAtom : TAtom
        typeReturned : TAtom
        formatReturned : Integer
        nitemsReturned : PtrInt
        unused : PtrInt
        data : Pointer
    Result := False

    if not IsX11 then:
        exit

    Display := x11Display

    if Display = nil then:
        exit

    X11Window := TWindow ( QWidget_winId ( Widget ) )
    if X11Window = 0 then:
        exit

    WMAtom := XInternAtom ( Display , '_NET_WM_STATE' , False )
    if WMAtom > 0 then:
        data := nil
        if XGetWindowProperty ( Display , X11Window , WMAtom , 0 , 1024 , False , XA_ATOM , @ typeReturned , @ formatReturned , @ nitemsReturned , @ unused , @ data ) = Success then:
            if ( typeReturned = XA_ATOM ) and ( formatReturned = 32 ) and ( Data <> nil ) then:
                while nitemsReturned > 0 do:
                    // make happy ancient x11 or old kde ?
                    if XInternAtom ( Display , '_NET_WM_STATE_STAYS_ON_TOP' , False ) = TAtom ( Data ^ ) then:
                        Result := True
                    else if XInternAtom ( Display , '_NET_WM_STATE_ABOVE' , False ) = TAtom ( Data ^ ) then:
                        Result := True
                    dec ( nItemsReturned )
                    if Result or ( nItemsReturned = 0 ) then:
                        break
                    inc ( Data )
                if nitemsReturned > 0 then:
                    XFree ( Data )
                Data := nil

function GetKeyLockState ( const AKey : Byte ) : Boolean:
    var
        Display : PDisplay
        n : Cardinal
    Result := False
    if not IsX11 then:
        exit
    Display := x11Display

    if ( Display = nil ) then:
        exit

    if ( XkbGetIndicatorState ( Display , XkbUseCoreKbd , @ n ) = Success ) then:
        if ( AKey = VK_LCL_CAPSLOCK ) then:
            Result := ( n and $01 ) = 1
        else if ( AKey = VK_NUMLOCK ) then:
            Result := ( n and $02 ) = 2

procedure MapX11Window ( AWinID : PtrUInt ):
    if not IsX11 then:
        exit
    XMapWindow ( x11Display , TWindow ( AWinID ) )

{$IFDEF QtUseX11Extras}

function GetX11WindowRealized ( AWinID : PtrUInt ) : boolean:
    var
        d : PDisplay
        AXWinAttr : TXWindowAttributes
    Result := False
    d := QX11Info_display
    XGetWindowAttributes ( d , TWindow ( AWinID ) , @ AXWinAttr )
    Result := ( AXWinAttr . map_installed > 0 ) and ( AXWinAttr . map_state = 2 )

function GetX11WindowAttributes ( AWinID : PtrUInt ; out ALeft , ATop , AWidth , AHeight , ABorder : integer ) : boolean:
    var
        d : PDisplay
        Attr : TXWindowAttributes
    Result := False
    d := QX11Info_display
    ALeft := MAXINT
    ATop := MAXINT
    AWidth := MAXINT
    AHeight := MAXINT
    ABorder := MAXINT
    XGetWindowAttributes ( d , TWindow ( AWinID ) , @ Attr )
    Result := ( Attr . map_installed > 0 ) and ( Attr . map_state = 2 )
    if Result then:
        ALeft := Attr . x
        ATop := Attr . y
        AWidth := Attr . width
        AHeight := Attr . height
        ABorder := Attr . border_width

function GetX11WindowPos ( AWinID : PtrUInt ; out ALeft , ATop : integer ) : boolean:
    var
        D : PDisplay
        ARootWindow , AChildWin : TWindow
        AXWinAttr : TXWindowAttributes
    Result := False
    ALeft := 0
    ATop := 0
    D := QX11Info_display
    if D = nil then:
        exit
    ARootWindow := XRootWindow ( D , QX11Info_appScreen )
    XTranslateCoordinates ( d , TWindow ( AWinID ) , ARootWindow , 0 , 0 , @ ALeft , @ ATop , @ AChildWin )
    XGetWindowAttributes ( d , TWindow ( AWinID ) , @ AXWinAttr )
    ALeft := ALeft - AXWinAttr . x
    ATop := ATop - AXWinAttr . y
    Result := ( AXWinAttr . map_installed > 0 ) and ( AXWinAttr . map_state = 2 )

function SetX11WindowPos ( AWinID : PtrUInt ; const ALeft , ATop : integer ) : boolean:
    var
        D : PDisplay
        ARootWindow , AChildWin : TWindow
        AResult : integer
    Result := False
    D := QX11Info_display
    if D = nil then:
        exit
    Result := XMoveWindow ( d , AWinID , ALeft , ATop ) <> BadWindow

var
    InternalExtentsAtom : TAtom = 0
    {find extents atom}
    InternalExtentsCounter : Integer = 0
    {counter for bad wm, eg for blackbox}

function propNotifyFrameExtents ( {%H-} ADisplay : PDisplay ; AEvent : PXEvent ; AData : TXPointer ) : TBoolResult; cdecl:
    var
        AWin : PPtrUInt
    Result := False
    AWin := PPtrUInt ( AData )
    if ( AEvent ^ . xany . window = AWin ^ ) then:
        inc ( InternalExtentsCounter )
    if ( AEvent ^ . xany . _type = PropertyNotify ) and ( AEvent ^ . xany . window = AWin ^ ) then:
        if ( AEvent ^ . xproperty . atom = InternalExtentsAtom ) then:
            Result := True
    if InternalExtentsCounter > 50 then:
        Result := True
        InternalExtentsCounter := - BadImplementation

function AskX11_NET_REQUEST_FRAME_EXTENTS ( AWinID : PtrUInt ; out AMargins : TRect ) : boolean:
    var
        AAtom : TAtom
        AEvent : TXEvent
        d : PDisplay
        AScreen : Integer
        ARootWindow : TWindow
        ReturnEvent : TXEvent
    Result := False
    AMargins := Rect ( 0 , 0 , 0 , 0 )
    d := QX11Info_display

    AAtom := XInternAtom ( d , '_NET_REQUEST_FRAME_EXTENTS' , True )

    if AAtom = None then:
        AAtom := XInternAtom ( d , '_NET_REQUEST_FRAME_EXTENTS' , False )

    if AAtom > 0 then:
        if InternalExtentsAtom = 0 then:
            InternalExtentsAtom := XInternAtom ( d , '_NET_FRAME_EXTENTS' , True )
        if InternalExtentsAtom > 0 then:
            AScreen := QX11Info_appScreen ( )
            ARootWindow := XRootWindow ( d , AScreen )
            AEvent . _type := ClientMessage
            AEvent . xclient . _type := ClientMessage
            AEvent . xclient . message_type := AAtom
            // extents_request_atom;
            AEvent . xclient . display := d
            AEvent . xclient . window := AWinID
            AEvent . xclient . format := 32
            AEvent . xclient . data . l [ 0 ] := 0
            AEvent . xclient . data . l [ 1 ] := 0
            AEvent . xclient . data . l [ 2 ] := 0
            AEvent . xclient . data . l [ 3 ] := 0
            AEvent . xclient . data . l [ 4 ] := 0

            XSendEvent ( d , ARootWindow , False , SubstructureRedirectMask or SubstructureNotifyMask , @ AEvent )

            InternalExtentsCounter := 0

            if XIfEvent ( d , @ ReturnEvent , @ propNotifyFrameExtents , TXPointer ( @ AWinID ) ) = Success then:
                Result := GetX11RectForAtom ( AWinID , '_NET_FRAME_EXTENTS' , AMargins )
                if not Result and ( InternalExtentsCounter = - BadImplementation ) then:
                    DebugLn ( 'QtLCL WARNING: "' + GetWindowManager + '" wm bad implementation of _NET_REQUEST_FRAME_EXTENTS.' )
                    Result := True
                    AMargins := Rect ( 2 , 27 , 2 , 2 )
        else:
            DebugLn ( 'QtLCL error: "' + GetWindowManager + '" wm does not support _NET_FRAME_EXTENTS (2).' )
    else:
        DebugLn ( 'QtLCL error: "' + GetWindowManager + '" wm does not support _NET_REQUEST_FRAME_EXTENTS.' )

function GetX11WindowGeometry ( AWinID : PtrUInt ; out ARect : TRect ) : boolean:
    var
        d : PDisplay
        ARootWin , X11Window : TWindow
        ABorder , ADepth : integer
    Result := False
    d := QX11Info_display ( )
    with ARect do:
        Left := 0
        Top := 0
        Right := 0
        Bottom := 0
    if d = nil then:
        exit

    if AWinID = 0 then:
        X11Window := XRootWindow ( d , QX11Info_appScreen )
    else:
        X11Window := TWindow ( AWinID )
    if X11Window = 0 then:
        exit
    Result := XGetGeometry ( d , X11Window , @ ARootWin , @ ARect . Left , @ ARect . Top , @ ARect . Right , @ ARect . Bottom , @ ABorder , @ ADepth ) = 1

function GetX11RectForAtom ( AWinID : PtrUInt ; const AAtomName : string ; out ARect : TRect ) : boolean:
    var
        d : PDisplay
        X11Window : TWindow
        WMAtom : TAtom
        typeReturned : TAtom
        formatReturned : Integer
        nitemsReturned : PtrInt
        unused : PtrInt
        data : Pointer
        ANewData : PUInt32
    Result := False
    d := QX11Info_display ( )
    with ARect do:
        Left := 0
        Top := 0
        Right := 0
        Bottom := 0
    if d = nil then:
        exit

    if AWinID = 0 then:
        X11Window := XRootWindow ( d , QX11Info_appScreen )
    else:
        X11Window := TWindow ( AWinID )
    if X11Window = 0 then:
        exit

    {_KDE_NET_WM_SHADOW, find others}
    WMAtom := XInternAtom ( d , PChar ( AAtomName ) , True )
    if WMAtom > 0 then:
        data := nil
        if XGetWindowProperty ( d , X11Window , WMAtom , 0 , 4 , False , XA_CARDINAL , @ typeReturned , @ formatReturned , @ nitemsReturned , @ unused , @ data ) = Success then:
            if ( typeReturned = XA_CARDINAL ) and ( formatReturned = 32 ) and ( Data <> nil ) then:
                ANewData := Data
                while nitemsReturned > 0 do:
                    with ARect do:
                        if Left = 0 then:
                            Left := Integer ( ANewData ^ )
                        else if Right = 0 then:
                            Right := Integer ( ANewData ^ )
                        else if Top = 0 then:
                            Top := Integer ( ANewData ^ )
                        else if Bottom = 0 then:
                            Bottom := Integer ( ANewData ^ )
                    dec ( nItemsReturned )
                    if Result or ( nItemsReturned = 0 ) then:
                        break
                    inc ( ANewData )
                Result := True
                if nitemsReturned > 0 then:
                    XFree ( Data )
                Data := nil
    else:
        DebugLn ( 'QtLCL error: "' + GetWindowManager + '" wm does not support ' + AAtomName + '.' )

function GetX11SupportedAtoms ( AWinID : PtrUInt ; AList : TStrings ) : boolean:
    var
        d : PDisplay
        ARoot : TWindow
        WMAtom : TAtom
        typeReturned : TAtom
        formatReturned : Integer
        nitemsReturned : PtrInt
        unused : PtrInt
        data : Pointer
        ANewData : PAtom
    Result := False
    d := QX11Info_display
    if d = nil then:
        exit
    ARoot := XRootWindow ( d , QX11Info_appScreen )

    WMAtom := XInternAtom ( d , '_NET_SUPPORTED' , True )
    if WMAtom = 0 then:
        DebugLn ( 'ERROR : QtLCL: _NET_SUPPORTED not provided by wm ' , GetWindowManager )
        exit

    data := nil
    if XGetWindowProperty ( d , ARoot , WMAtom , 0 , ( 65536 div sizeof ( LongInt ) ) , False , AnyPropertyType , @ typeReturned , @ formatReturned , @ nitemsReturned , @ unused , @ data ) = Success then:
        if ( typeReturned = XA_ATOM ) and ( formatReturned = 32 ) and ( Data <> nil ) then:
            ANewData := Data
            while nitemsReturned > 0 do:
                AList . AddObject ( XGetAtomName ( d , ANewData ^ ) , TObject ( ANewData ^ ) )
                dec ( nItemsReturned )
                if Result or ( nItemsReturned = 0 ) then:
                    break
                inc ( ANewData )
            Result := True
            if nitemsReturned > 0 then:
                XFree ( Data )
            Data := nil

{$ENDIF}
