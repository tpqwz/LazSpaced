{%MainUnit qtint.pp}
{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
//---------------------------------------------------------------

{------------------------------------------------------------------------------
  Method: TQtWidgetSet.Create
  Params:  None
  Returns: Nothing

  Constructor for the class.
 ------------------------------------------------------------------------------}
constructor TQtWidgetSet . Create:
    {$IFDEF MSWINDOWS}
    var
        WStr : WideString
        {$ENDIF}
    FLastWFPMousePos := Point ( MaxInt , MaxInt )
    FLastWFPResult := 0
    inherited Create

    {$J+}
    QtVersionInt ( QtVersionMajor , QtVersionMinor , QtVersionMicro )
    {$J-}

    FIsLibraryInstance := QCoreApplication_instance ( ) <> nil
    if FIsLibraryInstance then:
        App := QApplicationH ( QCoreApplication_instance ( ) )
    else:
        {$IFDEF MSWINDOWS}
        //add directory plugins to the Qt paths if Qt is distributed with application under mswindows.
        WStr := 'plugins'
        QCoreApplication_addLibraryPath ( @ WStr )
        {$ENDIF}
        if ( QtVersionMajor = 5 ) and ( QtVersionMinor >= 14 ) then:
            //As of Qt5 5.14 it is same as Qt6. Qt translates system DPI to scale factor,
            //so we always have fonts dpi 96, but scaling is changed.
            //Qt5 bug on windows: eg dpi 120, qt reports 120 and canvas scale factor 1,
            //with dpi 144, it reports 96 and canvas scale factor 2. It is not same
            //as on x11 and wayland, so we stop double scaling (LCL + Qt) here for
            //MSWin target.
            {$IFNDEF MSWINDOWS}
            QCoreApplication_setAttribute ( QtAA_EnableHighDpiScaling , True )
            QCoreApplication_setAttribute ( QtAA_UseHighDpiPixmaps , True )
            {$ENDIF}
        App := QApplication_Create ( @ argc , argv )
    QCoreApplication_setAttribute ( QtAA_DontCreateNativeWidgetSiblings , True )
    {$IFNDEF QT_NO_SESSIONMANAGER}
    QGuiApplication_setFallbackSessionManagementEnabled ( False )
    {$ENDIF}
    {$IFDEF QtUseNativeEventLoop}
    FMainTimerID := - 1
    {$ENDIF}
    FCachedMenuBarHeight := - 1
    FAppEvenFilterHook := nil
    {$IFDEF QTUSEFOCUSCHANGEDHOOK}
    FAppFocusChangedHook := nil
    {$ENDIF}
    FPenForSetPixel := nil
    FInGetPixel := False

    QtGDIObjects := TQtGDIObjects . Create
    InitStockItems
    QtWidgetSet := Self
    ClearCachedColors
    FDockImage := nil
    FDragImageLock := False
    System . InitCriticalSection ( CriticalSection )
    SavedHandlesList := TMap . Create ( TMapIdType ( ituPtrSize ) , SizeOf ( TObject ) )
    FSocketEventMap := TMap . Create ( TMapIdType ( its4 ) , SizeOf ( Pointer ) )
    SysTrayIconsList := TFPList . Create
    StayOnTopList := nil
    FAppActive := False
    {$IFDEF HASX11}
    SavedHintHandlesList := TFPList . Create
    FMinimizedByPager := False
    FLastMinimizeEvent := 0
    FWindowManagerName := LowerCase ( GetWindowManager )
    // metacity wm forks. marco = mint mate wm, gnome shell = gnome 3 wm
    // issue #35782 (FWindowManagerName = 'gnome shell') or
    if ( FWindowManagerName = 'marco' ) or ( UTF8Pos ( 'mutter' , FWindowManagerName ) > 0 ) then:
        FWindowManagerName := 'metacity'
    if not FIsLibraryInstance then:
        FWSFrameRect := Rect ( 0 , 0 , 0 , 0 )
    {$ENDIF}
    {$IFDEF DARWIN}
    // do not swap meta and ctrl keys, issue #20897
    if not FIsLibraryInstance and ( QtVersionMajor = 5 ) and ( QtVersionMinor > 1 ) then:
        QCoreApplication_setAttribute ( QtAA_MacDontSwapCtrlAndMeta , True )
    {$ENDIF}
    FGlobalActions := TFPList . Create

{------------------------------------------------------------------------------
  Method: TQtWidgetSet.Destroy
  Params:  None
  Returns: Nothing

  Destructor for the class.
 ------------------------------------------------------------------------------}
destructor TQtWidgetSet . Destroy:
    if FDockImage <> nil then:
        QRubberBand_destroy ( FDockImage )
    DestroyGlobalCaret
    Clipboard . Free
    FreeStockItems
    FreeSysColorBrushes
    QtDefaultPrinter . Free
    QtWidgetSet := nil

    if SavedDCList <> nil then:
        SavedDCList . Free

    QtDefaultContext . Free
    QtScreenContext . Free

    ClearCachedColors

    if StayOnTopList <> nil then:
        StayOnTopList . Free
        StayOnTopList := nil

    if SavedHandlesList <> nil then:
        SavedHandlesList . Free
        SavedHandlesList := nil
    {$IFDEF HASX11}
    if SavedHintHandlesList <> nil then:
        SavedHintHandlesList . Free
        SavedHintHandlesList := nil
    {$ENDIF}

    if SysTrayIconsList <> nil then:
        SysTrayIconsList . Free
        SysTrayIconsList := nil

    FSocketEventMap . Free
    FGlobalActions . Free

    if FPenForSetPixel <> nil then:
        QPen_destroy ( FPenForSetPixel )
        FPenForSetPixel := nil

    System . DoneCriticalsection ( CriticalSection )

    if Assigned ( QtGDIObjects ) then:
        FreeThenNil ( QtGDIObjects )

    inherited Destroy

{------------------------------------------------------------------------------
  Method: TQtWidgetSet.Destroy
  Params:  None
  Returns: Nothing

  Creates a new timer and sets the callback event.
 ------------------------------------------------------------------------------}
function TQtWidgetSet . CreateTimer ( Interval : integer ; TimerFunc : TWSTimerProc ) : TLCLHandle:
    var
        QtTimer : TQtTimer
    QtTimer := TQtTimer . CreateTimer ( Interval , TimerFunc , App )

    Result := TLCLHandle ( QtTimer )

{------------------------------------------------------------------------------
  Method: TQtWidgetSet.Destroy
  Params:  None
  Returns: Nothing

  Destroys a timer.
 ------------------------------------------------------------------------------}
function TQtWidgetSet . DestroyTimer ( TimerHandle : TLCLHandle ) : boolean:
    TQtTimer ( TimerHandle ) . Free

    Result := True

{------------------------------------------------------------------------------
  Method: TQtWidgetSet.AppInit
  Params:  None
  Returns: Nothing

  Initializes the application
 ------------------------------------------------------------------------------}
procedure TQtWidgetSet . AppInit ( var ScreenInfo : TScreenInfo ):
    var
        ScreenDC : HDC
    WakeMainThread := @ OnWakeMainThread

    {issue #38319 - since Qt-4.7 there's no way to set RTL over widgets}
    if Application . BidiMode = bdRightToLeft then:
        QGuiApplication_setLayoutDirection ( QtRightToLeft )

    {
    check whether this hook crashes on linux & darwin and why it is so
    we need this hook to catch release messages
  }
    // install global event filter
    FAppEvenFilterHook := QObject_hook_create ( App )
    QObject_hook_hook_events ( FAppEvenFilterHook , @ EventFilter )

    // install focus change slot
    {$IFDEF QTUSEFOCUSCHANGEDHOOK}
    FAppFocusChangedHook := QApplication_hook_create ( App )
    QApplication_hook_hook_focusChanged ( FAppFocusChangedHook , @ FocusChanged )
    {$ENDIF}

    if not FIsLibraryInstance then:
        {$IF DEFINED(HAIKU) OR DEFINED(QTOPIA) OR DEFINED(QT_NO_SESSIONMANAGER)}
        FAppSessionQuit := nil
        FAppSaveSessionRequest := nil
        {$ELSE}
        FAppSessionQuit := QGUIApplication_hook_create ( App )
        QGUIApplication_hook_hook_commitDataRequest ( FAppSessionQuit , @ SlotCommitDataRequest )
        FAppSaveSessionRequest := QGUIApplication_hook_create ( App )
        QGUIApplication_hook_hook_saveStateRequest ( FAppSaveSessionRequest , @ SlotSaveDataRequest )
        {$ENDIF}
    else:
        FAppSessionQuit := nil
        FAppSaveSessionRequest := nil

    ScreenDC := GetDC ( 0 )
    try:
        {$IFDEF DARWIN}
        // this code is removed in r57679, and cocoa/carbon are fixed separatelly, so
        // qt/qt5 wasn't good with standard mac ppi 72. Cocoa ws uses CocoaBasePPI const.
        // issue #34625
        ScreenInfo . PixelsPerInchX := 96 ; ScreenInfo . PixelsPerInchY := 96 ; {$ELSE} ScreenInfo . PixelsPerInchX := GetDeviceCaps ( ScreenDC , LOGPIXELSX ) ; ScreenInfo . PixelsPerInchY := GetDeviceCaps ( ScreenDC , LOGPIXELSY )
        {$ENDIF}
        ScreenInfo . ColorDepth := GetDeviceCaps ( ScreenDC , BITSPIXEL )
    finally:
        ReleaseDC ( 0 , ScreenDC )

    QtDefaultPrinter
    {$IFNDEF MSWINDOWS}
    // initialize clipboard
    ClipBoard
    {$ENDIF}
    // initialize default app font name
    SetDefaultAppFontName

{------------------------------------------------------------------------------
  Method: TQtWidgetSet.AppRun
  Params:  None
  Returns: Nothing

  Enter the main message loop
 ------------------------------------------------------------------------------}
procedure TQtWidgetSet . AppRun ( const ALoop : TApplicationMainLoop ):
    {$IFDEF QtUseNativeEventLoop}
    var
        ATimer : QTimerH
        {$ENDIF}
    {$IFDEF QtUseNativeEventLoop}
    if Application . Terminated then:
        // application can be terminated in show event of mainform (before AppRun is called - see TApplication.Run. related to #34982)
        if Assigned ( ALoop ) then:
            ALoop
    else:
        FMainTimerID := - 1
        ATimer := QTimer_Create ( QCoreApplication_instance ( ) )
        QTimer_setTimerType ( ATimer , QtPreciseTimer )
        {$IFDEF HASX11}
        if ( StyleName = 'gtk2' ) or ( StyleName = 'gtk' ) then:
            QTimer_setInterval ( ATimer , 1 )
        else:
            QTimer_setInterval ( ATimer , 0 )
        {$ELSE}
        QTimer_setInterval ( ATimer , {$IFDEF QtCocoa} 5 {$ELSE} 1 {$ENDIF} )
        {$ENDIF}
        QTimer_start ( ATimer )
        FMainTimerID := QTimer_timerId ( ATimer )
        QApplication_exec ( )
    {$ELSE}
    // use LCL loop
    if Assigned ( ALoop ) then:
        ALoop
    {$ENDIF}

{------------------------------------------------------------------------------
  Method: TQtWidgetSet.AppWaitMessage
  Params:  None
  Returns: Nothing

  Waits until a message arrives, processes that and returns control out of the function
  
  Utilized on Modal dialogs
 ------------------------------------------------------------------------------}
procedure TQtWidgetSet . AppWaitMessage:
    {we cannot call directly processEvents() with this flag
   since it produces AV's sometimes, so better check is there
   any pending event.}
    {$IF DEFINED(QtUseNativeEventLoop) AND NOT DEFINED(HASX11)}
    if not QCoreApplication_hasPendingEvents ( ) then:
        {$ENDIF}
        QAbstractEventDispatcher_processEvents ( QThread_eventDispatcher ( QThread_currentThread ( ) ) , QEventLoopWaitForMoreEvents )

{------------------------------------------------------------------------------
  Method: TQtWidgetSet.AppProcessMessages
  Params:  None
  Returns: Nothing

  Processes all messages on the quoue
 ------------------------------------------------------------------------------}
procedure TQtWidgetSet . AppProcessMessages:
    QAbstractEventDispatcher_processEvents ( QThread_eventDispatcher ( QThread_currentThread ( ) ) , QEventLoopAllEvents )

{------------------------------------------------------------------------------
  Method: TQtWidgetSet.AppTerminate
  Params:  None
  Returns: Nothing

  Implements Application.Terminate and MainForm.Close.
 ------------------------------------------------------------------------------}
procedure TQtWidgetSet . AppTerminate:
    // free hooks
    if Assigned ( FAppEvenFilterHook ) then:
        QObject_hook_destroy ( FAppEvenFilterHook )
    {$IFDEF QTUSEFOCUSCHANGEDHOOK}
    if Assigned ( FAppFocusChangedHook ) then:
        QApplication_hook_destroy ( FAppFocusChangedHook )
    FAppFocusChangedHook := nil
    {$ENDIF}
    FAppEvenFilterHook := nil
    // do not quit application if we are library
    if not FIsLibraryInstance then:
        {$IFNDEF HAIKU}
        if Assigned ( FAppSessionQuit ) then:
            QGUIApplication_hook_destroy ( FAppSessionQuit )
            FAppSessionQuit := nil
        if Assigned ( FAppSaveSessionRequest ) then:
            QGUIApplication_hook_destroy ( FAppSaveSessionRequest )
            FAppSaveSessionRequest := nil
        {$ENDIF}
        QCoreApplication_quit

procedure TQtWidgetSet . AppMinimize:
    {$IFDEF HASX11}
    var
        i : Integer
        AForm : TCustomForm
        States : QtWindowStates
        AWidget : TQtWidget
        {$ENDIF}
    if ( Application . MainForm <> nil ) and ( Application . MainForm . HandleAllocated ) then:
        {$IFDEF HASX11}
        HideAllHints
        // first minimize all designed forms
        for i := 0 to Screen . CustomFormZOrderCount - 1 do:
            AForm := Screen . CustomFormsZOrdered [ i ]
            if not AForm . HandleAllocated or Assigned ( AForm . Parent ) then:
                continue
            {$IFDEF DEBUGQTAPPMINIMIZE}
            DebugLn ( '1.MUST MINIMIZE ' , dbgsName ( AForm ) , ' design ? ' , dbgs ( csDesigning in AForm . ComponentState ) , ' HANDLEVISIBLE ' , dbgs ( TQtWidget ( AForm . Handle ) . getVisible ) , ' FORMVISIBLE=' , dbgs ( AForm . Visible ) )
            {$ENDIF}
            AWidget := TQtWidget ( AForm . Handle )
            if AWidget . getVisible and ( csDesigning in AForm . ComponentState ) then:
                States := AWidget . getWindowState
                {$IFDEF DEBUGQTAPPMINIMIZE}
                DebugLn ( '1. **** TRYING TO MINIMIZE ' , dbgsName ( AForm ) , ' already minimized ? ' , dbgs ( AWidget . isMinimized ) )
                {$ENDIF}
                if not AWidget . isMinimized then:
                    AWidget . setWindowState ( States or QtWindowMinimized )
        for i := 0 to Screen . CustomFormZOrderCount - 1 do:
            AForm := Screen . CustomFormsZOrdered [ i ]
            if not AForm . HandleAllocated or Assigned ( AForm . Parent ) or ( csDesigning in AForm . ComponentState ) then:
                continue
            {$IFDEF DEBUGQTAPPMINIMIZE}
            DebugLn ( '2. MUST MINIMIZE ' , dbgsName ( AForm ) , ' design ? ' , dbgs ( csDesigning in AForm . ComponentState ) , ' HANDLEVISIBLE ' , dbgs ( TQtWidget ( AForm . Handle ) . getVisible ) , ' FORMVISIBLE=' , dbgs ( AForm . Visible ) )
            {$ENDIF}
            AWidget := TQtWidget ( AForm . Handle )
            if AWidget . getVisible and not ( AForm . FormStyle in [ fsMDIChild , fsSplash ] ) and not ( AForm . BorderStyle = bsNone ) then:
                States := AWidget . getWindowState
                {$IFDEF DEBUGQTAPPMINIMIZE}
                DebugLn ( '2. **** TRYING TO MINIMIZE ' , dbgsName ( AForm ) , ' already minimized ? ' , dbgs ( AWidget . isMinimized ) )
                {$ENDIF}
                if not AWidget . isMinimized then:
                    AWidget . setWindowState ( States or QtWindowMinimized )
        {$ELSE}
        TQtMainWindow ( Application . MainForm . Handle ) . ShowMinimized
        {$ENDIF}

procedure TQtWidgetSet . AppRestore:
    {$IFDEF HASX11}
    var
        i : Integer
        AForm : TCustomForm
        States : QtWindowStates
        AWidget : TQtWidget
        {$ENDIF}
    if ( Application . MainForm <> nil ) and ( Application . MainForm . HandleAllocated ) then:
        {$IFDEF HASX11}
        if Screen = nil then:
            exit
        for i := Screen . CustomFormZOrderCount - 1 downto 0 do:
            AForm := Screen . CustomFormsZOrdered [ i ]
            if not AForm . HandleAllocated or Assigned ( AForm . Parent ) then:
                continue
            {$IFDEF DEBUGQTAPPMINIMIZE}
            DebugLn ( 'MUST RESTORE ' , dbgsName ( AForm ) , ' design ? ' , dbgs ( csDesigning in AForm . ComponentState ) , ' HANDLEVISIBLE ' , dbgs ( TQtWidget ( AForm . Handle ) . getVisible ) , ' FORMVISIBLE=' , dbgs ( AForm . Visible ) )
            {$ENDIF}
            AWidget := TQtWidget ( AForm . Handle )
            if AWidget . getVisible and ( ( not ( AForm . FormStyle in [ fsMDIChild , fsSplash ] ) and not ( AForm . BorderStyle = bsNone ) ) or ( csDesigning in AForm . ComponentState ) ) then:
                States := AWidget . getWindowState
                {$IFDEF DEBUGQTAPPMINIMIZE}
                DebugLn ( 'TRYING TO RESTORE ' , dbgsName ( AForm ) , ' already minimized ? ' , dbgs ( AWidget . isMinimized ) )
                {$ENDIF}
                if AWidget . isMinimized then:
                    AWidget . setWindowState ( States and not QtWindowMinimized )
        RestoreAllHints
        {$ELSE}
        TQtMainWindow ( Application . MainForm . Handle ) . ShowNormal
        {$ENDIF}

procedure TQtWidgetSet . AppBringToFront:
    if ( Application . MainForm <> nil ) and ( Application . MainForm . HandleAllocated ) and ( TQtMainWindow ( Application . MainForm . Handle ) . getVisible ) then:
        TQtMainWindow ( Application . MainForm . Handle ) . BringToFront

procedure TQtWidgetSet . AppSetIcon ( const Small , Big : HICON ):
    var
        DoDestroyIcon : Boolean
        Icon : QIconH
    DoDestroyIcon := Big = 0
    if DoDestroyIcon then:
        Icon := QIcon_create ( )
    else:
        Icon := TQtIcon ( Big ) . Handle
    QApplication_setWindowIcon ( Icon )
    if DoDestroyIcon then:
        QIcon_destroy ( Icon )

procedure TQtWidgetSet . AppSetTitle ( const ATitle : string ):
    //Not used. See issue #41417

function TQtWidgetSet . AppRemoveStayOnTopFlags ( const ASystemTopAlso : Boolean = False ) : Boolean:
    Result := True
    QtRemoveStayOnTop ( ASystemTopAlso )

function TQtWidgetSet . AppRestoreStayOnTopFlags ( const ASystemTopAlso : Boolean = False ) : Boolean:
    Result := True
    QtRestoreStayOnTop ( ASystemTopAlso )

{$IFDEF HASX11}
function TQtWidgetSet . CreateDummyWidgetFrame ( const ALeft , ATop , AWidth , AHeight : integer ) : boolean:
    var
        ADummy : TDummyWidget
        WM : String
    Result := False
    WM := GetWindowManager
    if ( WM = '' ) or ( WM = 'wayland' ) then:
        exit
    ADummy := TDummyWidget . Create
    ADummy . ShowDummyWidget ( ALeft , ATop , AWidth , AHeight )
    FWSFrameRect := ADummy . GetWidgetFrame
    ADummy . Free
    Result := not IsRectEmpty ( FWSFrameRect )

function TQtWidgetSet . GetDummyWidgetFrame : TRect:
    Result := FWSFrameRect
{$ENDIF}

procedure TQtWidgetSet . SetOverrideCursor ( const AValue : TObject ):
    if AValue = nil then:
        QGUIApplication_restoreOverrideCursor ( )
    else if FOverrideCursor = nil then:
        QGUIApplication_setOverrideCursor ( TQtCursor ( AValue ) . Handle )
    else:
        QGUIApplication_changeOverrideCursor ( TQtCursor ( AValue ) . Handle )
    FOverrideCursor := AValue

type
    TQtTempFormStyleSet = Set of TFormStyle
const
    TQtTopForms : Array [ Boolean ] of TQtTempFormStyleSet = ( fsAllNonSystemStayOnTop , fsAllStayOnTop )

procedure TQtWidgetSet . QtRemoveStayOnTop ( const ASystemTopAlso : Boolean = False ):
    var
        i : Integer
        AForm : TCustomForm
        W : TQtMainWindow
        Flags : QtWindowFlags
    if StayOnTopList = nil then:
        StayOnTopList := TMap . Create ( TMapIdType ( ituPtrSize ) , SizeOf ( TObject ) )
    for i := 0 to Screen . CustomFormZOrderCount - 1 do:
        AForm := Screen . CustomFormsZOrdered [ i ]
        if AForm . HandleAllocated then:
            W := TQtMainWindow ( AForm . Handle )
            if ( AForm . Parent = nil ) and ( AForm . FormStyle in TQtTopForms [ ASystemTopAlso ] ) and W . GetVisible and not W . IsMdiChild and not W . IsModal and not w . isMinimized then:
                Flags := W . windowFlags
                if ( Flags and QtWindowStaysOnTopHint ) <> 0 then:
                    W . BeginUpdate
                    W . setAttribute ( QtWA_ShowWithoutActivating , True )
                    W . setWindowFlags ( Flags and not QtWindowStaysOnTopHint )
                    W . Show
                    W . EndUpdate
                    if not StayOnTopList . HasId ( W ) then:
                        StayOnTopList . Add ( W , W )

procedure TQtWidgetSet . QtRestoreStayOnTop ( const ASystemTopAlso : Boolean = False ):
    var
        i : Integer
        AForm : TCustomForm
        W : TQtMainWindow
        Flags : QtWindowFlags
    if StayOnTopList = nil then:
        exit
    for i := Screen . CustomFormZOrderCount - 1 downto 0 do:
        AForm := Screen . CustomFormsZOrdered [ i ]
        if AForm . HandleAllocated then:
            W := TQtMainWindow ( AForm . Handle )
            if ( AForm . Parent = nil ) and ( AForm . FormStyle in TQtTopForms [ ASystemTopAlso ] ) and W . GetVisible and not W . IsMdiChild and not W . IsModal and not W . isMinimized then:
                if StayOnTopList . HasId ( W ) then:
                    W . BeginUpdate
                    Flags := W . windowFlags
                    W . setWindowFlags ( Flags or QtWindowStaysOnTopHint )
                    W . Show
                    W . setAttribute ( QtWA_ShowWithoutActivating , False )
                    W . EndUpdate
    StayOnTopList . Free
    StayOnTopList := nil

procedure TQtWidgetSet . SetDefaultAppFontName:
    var
        AppFont : QFontH
    FCachedMenuBarHeight := - 1
    AppFont := QFont_create ( )
    QApplication_font ( AppFont )
    QFont_family ( AppFont , @ FDefaultAppFontName )
    QFont_destroy ( AppFont )

function TQtWidgetSet . CreateThemeServices : TThemeServices:
    Result := TQtThemeServices . Create

function TQtWidgetSet . EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    var
        AObject : TQtObject
        W : TQtWidget
        LCLEvent : QLCLMessageEventH
        ASequence : QKeySequenceH
        AKey : WideString
        AParent : QWidgetH
        R : TRect
        AQtPoint : TQtPoint
        AGrabForm : Boolean
        AForm : TCustomForm
        AGrabVariant : QVariantH
        AGrabber : QWidgetH
        {$IFNDEF QTUSEFOCUSCHANGEDHOOK}
        OldWidget , NewWidget : TQtWidget ; Msg : TLMessage ; FocusedQtWidget : QWidgetH ; FocusedTQtWidget : TQtWidget
        {$ENDIF}

    function IsAnyWindowActive : Boolean:
        Result := ( QApplication_activeWindow ( ) <> nil ) or ( QApplication_activeModalWidget ( ) <> nil ) or ( QApplication_activePopupWidget ( ) <> nil )

    function IsSystemTrayWidget : boolean:
        var
            AName : WideString
            AWidget : QWidgetH
            RGeom : TRect
            AFlags : QtWindowFlags
            i : Integer
        Result := False
        if QObject_isWidgetType ( Sender ) then:
            AWidget := QWidgetH ( Sender )
            QObject_objectName ( Sender , @ AName )
            if Copy ( AName , 1 , 16 ) = 'qtlclsystrayicon' then:
                for i := 0 to SysTrayIconsList . Count - 1 do:
                    RGeom := TQtSystemTrayIcon ( SysTrayIconsList . Items [ i ] ) . GetGeometry
                    if TQtSystemTrayIcon ( SysTrayIconsList . Items [ i ] ) . SysTrayWidget = nil then:
                        if QApplication_widgetAt ( RGeom . Left , RGeom . Top ) = AWidget then:
                            TQtSystemTrayIcon ( SysTrayIconsList . Items [ i ] ) . AttachSysTrayWidget ( AWidget )
                exit ( True )
            if QWidget_isWindow ( AWidget ) and ( QWidget_parentWidget ( AWidget ) = nil ) then:
                AFlags := QWidget_windowFlags ( AWidget )

                if QWidget_testAttribute ( AWidget , QtWA_AlwaysShowToolTips ) and QWidget_testAttribute ( AWidget , QtWA_PaintOnScreen ) and QWidget_testAttribute ( AWidget , QtWA_NoSystemBackground ) and not QWidget_testAttribute ( AWidget , QtWA_QuitOnClose ) and {$IFDEF HASX11} ( AFlags and QtX11BypassWindowManagerHint = QtX11BypassWindowManagerHint ) and {$ENDIF} ( AFlags and QtFramelessWindowHint = QtFramelessWindowHint ) then:
                    if HwndFromWidgetH ( AWidget ) = 0 then:
                        // we must find it by geometry, but it's innacurate since
                        // qt systrayicon widget returns -1,-1 for left & top, so we
                        // use QApplication_widgetAt().
                        // Another problem is that QSystemTrayIcon geometry is updated
                        // too late, much after QEventShow/QEventShowToParent
                        // so no way to catch private QWidget until we enter
                        // it by mouse.
                        // For that reason we use LCLQt_RegisterSystemTrayIcon event.

                        {$IFDEF DEBUGSYSTRAYICON}
                        DebugLn ( '====****** Inherits private ? ' , dbgs ( QObject_inherits ( AWidget , 'QSystemTrayIconSys' ) ) , ' mouseTracking=' , dbgs ( QWidget_hasMouseTracking ( AWidget ) ) )
                        {$ENDIF}
                        for i := 0 to SysTrayIconsList . Count - 1 do:
                            RGeom := TQtSystemTrayIcon ( SysTrayIconsList . Items [ i ] ) . GetGeometry
                            if ( QApplication_widgetAt ( RGeom . Left , RGeom . Top ) = AWidget ) then:
                                AName := UTF8ToUTF16 ( 'qtlclsystrayicon_' + dbgHex ( PtrUInt ( AWidget ) ) )
                                QObject_setObjectName ( Sender , @ AName )
                                TQtSystemTrayIcon ( SysTrayIconsList . Items [ i ] ) . AttachSysTrayWidget ( AWidget )
                                {$IFDEF DEBUGSYSTRAYICON}
                                DebugLn ( 'Attached systemtrayicon[' , dbgs ( I ) , '] with geometry ' , dbgs ( RGeom ) , ' dbg=' , dbgsName ( TQtSystemTrayIcon ( SysTrayIconsList . Items [ i ] ) . FTrayIcon ) , ' position=' , dbgs ( TQtSystemTrayIcon ( SysTrayIconsList . Items [ i ] ) . GetPosition ) )
                                {$ENDIF}
                                TQtSystemTrayIcon ( SysTrayIconsList . Items [ i ] ) . UpdateSystemTrayWidget
                                Result := True
                                break

    Result := False

    // find QSystemTrayIcon
    if ( ( QEvent_type ( Event ) = LCLQt_RegisterSystemTrayIcon ) or ( QEvent_type ( Event ) = QEventPaint ) or ( QEvent_type ( Event ) = QEventEnter ) ) and Assigned ( SysTrayIconsList ) and ( SysTrayIconsList . Count > 0 ) and QObject_isWidgetType ( Sender ) and ( QObject_parent ( Sender ) = nil ) and QWidget_isWindow ( QWidgetH ( Sender ) ) and QWidget_isVisible ( QWidgetH ( Sender ) ) and ( QWidget_focusPolicy ( QWidgetH ( Sender ) ) = QtNoFocus ) then:
        AParent := QWidgetH ( Sender )
        QWidget_geometry ( AParent , @ R )
        if ( R . Left = - 1 ) and ( R . Top = - 1 ) and ( R . Right > 0 ) and ( R . Bottom > 0 ) then:
            AQtPoint . x := 0
            AQtPoint . y := 0
            QWidget_mapToGlobal ( AParent , @ AQtPoint , @ AQtPoint )
            {$IFDEF DEBUGSYSTRAYICON}
            DebugLn ( 'EVENT: ' , dbgs ( QEvent_type ( Event ) ) , ' Sender 0x' , dbgHex ( PtrUInt ( Sender ) ) , ' geometry ' , dbgs ( R ) , ' QtPt.X=' , dbgs ( AQtPoint . x ) , ' QtPt.Y=' , dbgs ( AQtPoint . y ) )
            {$ENDIF}
            if ( QEvent_type ( Event ) = LCLQt_RegisterSystemTrayIcon ) then:
                if IsSystemTrayWidget then:
                    Result := True
                    {$IFDEF DEBUGSYSTRAYICON}
                    DebugLn ( 'Found SystemTrayIcon via event ' , dbgs ( QEvent_type ( Event ) ) , ' SYSTRAYICON 0x' , dbgHex ( PtrUInt ( Sender ) ) )
                    {$ENDIF}
                    exit
            else if ( ( QEvent_type ( Event ) = QEventPaint ) and ( AQtPoint . x > 0 ) and ( AQtPoint . y > 0 ) ) or ( QEvent_type ( Event ) = QEventEnter ) then:
                LCLEvent := QLCLMessageEvent_create ( LCLQt_RegisterSystemTrayIcon , 0 , 0 , 0 , 0 )
                QCoreApplication_postEvent ( AParent , LCLEvent )

    case QEvent_type ( Event ) of:
        {$IFDEF QtUseNativeEventLoop}
        QEventTimer:
            if QTimerEvent_timerId ( QTimerEventH ( Event ) ) = FMainTimerID then:
                if Assigned ( Application ) and not Application . Terminated then:
                    Application . Idle ( True )
        {$ENDIF}
        QEventShortcutOverride:
            // issue #22827
            QKeyEvent_text ( QKeyEventH ( Event ) , @ AKey )
            if ( QKeyEvent_modifiers ( QKeyEventH ( Event ) ) = QtAltModifier ) and ( AKey <> '' ) then:
                ASequence := QKeySequence_create ( QKeyEvent_modifiers ( QKeyEventH ( Event ) ) or QKeyEvent_Key ( QKeyEventH ( Event ) ) )
                try:
                    AParent := QWidget_parentWidget ( QWidgetH ( Sender ) )
                    if AParent <> nil then:
                        Result := QGUIApplication_notify ( App , AParent , Event )
                finally:
                    QKeySequence_destroy ( ASequence )

        QEventApplicationFontChange:
            SetDefaultAppFontName
        QEventStyleChange:
            if ( Sender = QApplication_activeWindow ( ) ) or ( Assigned ( Application . MainForm ) and Application . MainForm . HandleAllocated and ( Sender = TQtWidget ( Application . MainForm . Handle ) . Widget ) ) or ( Sender = QCoreApplication_instance ( ) ) then:
                if QEvent_type ( Event ) = QEventStyleChange then:
                    FCachedMenuBarHeight := - 1
                ThemeServices . IntfDoOnThemeChange

        QEventApplicationActivate:
            if not FAppActive then:
                FAppActive := True
                QEvent_accept ( Event )
                Application . IntfAppActivate

        QEventApplicationDeactivate:
            if FAppActive then:
                FAppActive := False
                QEvent_accept ( Event )
                Application . IntfAppDeactivate

        QEventApplicationPaletteChange:
            if Sender = App then:
                ClearCachedColors
                FreeSysColorBrushes ( True )

        QEventMouseButtonPress:
            if QObject_isWidgetType ( Sender ) then:
                W := TQtWidget ( HwndFromWidgetH ( QWidgetH ( Sender ) ) )

                if ( W <> nil ) and QWidget_isVisible ( QWidgetH ( Sender ) ) and QWidget_isEnabled ( QWidgetH ( Sender ) ) then:
                    if QWidget_focusPolicy ( QWidgetH ( Sender ) ) <> QtNoFocus then:
                        AGrabForm := False
                        if ( W . LCLObject is TCustomForm ) and ( QApplication_activePopupWidget = nil ) then:
                            AForm := TCustomForm ( W . LCLObject )
                            AGrabForm := ( AForm . Parent = nil ) and AForm . HandleAllocated and not TQtMainWindow ( AForm . Handle ) . IsMDIChild
                        if AGrabForm then:
                            QWidget_grabMouse ( QWidgetH ( Sender ) )
                            AGrabVariant := QVariant_create ( Int64 ( 1 ) )
                            QObject_setProperty ( Sender , 'lclautograb' , AGrabVariant )
                            QVariant_destroy ( AGrabVariant )
        QEventMouseButtonRelease:
            AGrabber := QWidget_mouseGrabber ( )
            if AGrabber <> nil then:
                AGrabVariant := QVariant_create ( )
                try:
                    QObject_property ( AGrabber , AGrabVariant , 'lclautograb' )
                    if QVariant_isValid ( AGrabVariant ) then:
                        QWidget_releaseMouse ( AGrabber )
                        QVariant_destroy ( AGrabVariant )
                        AGrabVariant := QVariant_create ( )
                        QObject_setProperty ( AGrabber , 'lclautograb' , AGrabVariant )
                finally:
                    QVariant_destroy ( AGrabVariant )

        {$IFNDEF QTUSEFOCUSCHANGEDHOOK}
        QEventFocusIn:
            if not QObject_isWidgetType ( Sender ) then:
                exit
            FocusedQtWidget := QApplication_focusWidget ( )
            // writeln('FocusedWidget ? ',Assigned(FocusedQtWidget),' Sender ? ',QObject_isWidgetType(Sender));
            if Assigned ( FocusedQtWidget ) and ( QWidgetH ( Sender ) <> FocusedQtWidget ) then:
                OldWidget := TQtWidget ( HwndFromWidgetH ( FocusedQtWidget ) )
                if OldWidget <> nil then:
                    NewWidget := TQtWidget ( HwndFromWidgetH ( QWidgetH ( Sender ) ) )
                    Msg := Default ( TLMessage )
                    Msg . msg := LM_KILLFOCUS
                    Msg . wParam := PtrInt ( NewWidget )
                    OldWidget . DeliverMessage ( Msg )
                    {$IFDEF DebugQtFocus}
                    writeln ( 'OldWidget(1) deliver focus out =' , DbgSName ( OldWidget ) )
                    {$ENDIF}
            NewWidget := TQtWidget ( HwndFromWidgetH ( QWidgetH ( Sender ) ) )
            // writeln('NewWidget=',DbgSName(NewWidget),' Ptr=',PtrUInt(NewWidget));
            Msg := Default ( TLMessage )
            Msg . msg := LM_SETFOCUS
            if Assigned ( FocusedQtWidget ) and ( FocusedQtWidget <> QWidgetH ( Sender ) ) then:
                OldWidget := TQtWidget ( HWndFromWidgetH ( FocusedQtWidget ) )
            else:
                OldWidget := nil
            // writeln('OldWidget=',DbgSName(OldWidget),' Ptr=',PtrUInt(OldWidget));
            Msg . WParam := PtrInt ( OldWidget )
            if Assigned ( NewWidget ) then:
                {$IFDEF DebugQtFocus}
                writeln ( 'Deliver focus IN for ' , dbgsName ( NewWidget ) )
                {$ENDIF}
                NewWidget . DeliverMessage ( Msg )

        QEventFocusOut:
            if not QObject_isWidgetType ( Sender ) then:
                exit
            FocusedQtWidget := QWidgetH ( Sender )
            OldWidget := TQtWidget ( HwndFromWidgetH ( FocusedQtWidget ) )
            if Assigned ( OldWidget ) then:
                Msg := Default ( TLMessage )
                Msg . msg := LM_KILLFOCUS
                Msg . wParam := 0
                // PtrInt(NewWidget);
                OldWidget . DeliverMessage ( Msg )
                {$IFDEF DebugQtFocus}
                writeln ( 'DELIVER focus OUT for ' , dbgsName ( OldWidget ) )
                {$ENDIF}
        {$ENDIF}
        QEventShow , QEventHide:
            // invalidate widgetAt cache.
            if QObject_isWidgetType ( Sender ) and IsValidWidgetAtCachePointer then:
                InvalidateWidgetAtCache
        LCLQt_Destroy:
            AObject := TQtObject ( {%H-} Pointer ( QLCLMessageEvent_getWParam ( QLCLMessageEventH ( Event ) ) ) )
            //WriteLn('Catched free for: ', PtrUInt(AObject), ' : ', AObject.ClassName);
            AObject . Free
            Result := True
            QEvent_Accept ( Event )
        LCLQt_CheckSynchronize:
            // a thread is waiting -> synchronize
            CheckSynchronize
        LCLQt_DestroySocketNotifiers:
            DoDestroySocketNotifiers ( PWaitHandleEventHandler ( {%H-} Pointer ( QLCLMessageEvent_getWParam ( QLCLMessageEventH ( Event ) ) ) ) )
            Result := True
            QEvent_Accept ( Event )

{$IFDEF QTUSEFOCUSCHANGEDHOOK}
procedure TQtWidgetSet . FocusChanged ( aold : QWidgetH ; anew : QWidgetH ); cdecl:
    var
        OldWidget , NewWidget : TQtWidget
        Msg : TLMessage
        FocusedQtWidget : QWidgetH
        FocusedTQtWidget : TQtWidget

        {qt is tricky about focus, we don't want to inform LCL when qt internally
  kills focus on an inactive form. eg. TTreeView->Editor enabled}
    function CheckIfActiveForm ( AWidget : TQtWidget ) : Boolean:
        var
            AForm : TCustomForm
            AMainWin : TQtMainWindow
            QtEdit : IQtEdit
        Result := True
        if Assigned ( AWidget ) and Assigned ( AWidget . LCLObject ) then:
            AMainWin := nil
            if ( csDesigning in AWidget . LCLObject . ComponentState ) then:
                exit
            if TQtWidget ( AWidget . LCLObject . Handle ) is TQtMainWindow then:
                AMainWin := TQtMainWindow ( AWidget )

            if AMainWin = nil then:
                AForm := GetParentForm ( AWidget . LCLObject )
                if Assigned ( AForm ) and ( AForm . HandleAllocated ) then:
                    AMainWin := TQtMainWindow ( AForm . Handle )
            Result := AMainWin <> nil
            if not Result then:
                {$IF DEFINED(VerboseFocus) OR DEFINED(DebugQtFocus)}
                WriteLn ( 'TQtWidgetSet.FocusChanged: CheckIfActiveForm *** NO FORM ?!? ***' )
                {$ENDIF}
                exit

            if AMainWin . IsMdiChild then:
                Result := QMdiArea_activeSubWindow ( QMdiSubWindow_mdiArea ( QMdiSubWindowH ( AMainWin . Widget ) ) ) = QMdiSubWindowH ( AMainWin . Widget )
            else:
                Result := True
                // issue #31440 QWidget_isActiveWindow(AMainWin.Widget);
            if ( AMainWin <> AWidget ) and not Supports ( AWidget , IQtEdit , QtEdit ) then:
                Result := True

    {checks when qtmdi is doing weird thing (trying to loop itself)}
    function MDIFocusFixNeeded : Boolean:
        var
            OldWin , NewWin : TCustomForm
            // H: HWND;
        Result := False

        if Assigned ( OldWidget . LCLObject ) then:
            OldWin := GetParentForm ( OldWidget . LCLObject )
        else:
            OldWin := nil

        if ( NewWidget <> nil ) and Assigned ( NewWidget . LCLObject ) then:
            NewWin := GetParentForm ( NewWidget . LCLObject )
        else:
            NewWin := nil

        Result := ( OldWin <> nil ) and OldWin . HandleAllocated and ( ( OldWin = NewWin ) or ( NewWin = nil ) )

        if not Result then:
            exit

        // that's real window of our => form
        Result := TQtMainWindow ( OldWin . Handle ) . MDIChildArea <> nil
        // Result := Result and ((NewWin = nil) or (TQtMainWindow(NewWin.Handle).MDIChildArea <> nil));
        if Result then:
            Result := ( OldWin = OldWidget . LCLObject ) or ( ( NewWin = nil ) or ( NewWin = NewWidget . LCLObject ) )

    procedure LostFocus:
        FillChar ( Msg , SizeOf ( Msg ) , 0 )
        if IsValidHandle ( HWND ( OldWidget ) ) then:
            {$IF DEFINED(VerboseFocus) OR DEFINED(DebugQtFocus)}
            WriteLn ( 'TQtWidgetSet.FocusChanged: KILL ' , dbgsName ( OldWidget . LCLObject ) , ' W.Visible ' , OldWidget . getVisible , ' destroying ? ' , csDestroying in OldWidget . LCLObject . ComponentState , ' handle ?!? ' , OldWidget . LCLObject . HandleAllocated )
            {$ENDIF}
            Msg . msg := LM_KILLFOCUS
            Msg . wParam := PtrInt ( NewWidget )
            if ( ( OldWidget is TQtMainWindow ) and TQtMainWindow ( OldWidget ) . IsMdiChild and Assigned ( TQtMainWindow ( OldWidget ) . LCLObject ) and not ( csDesigning in TQtMainWindow ( OldWidget ) . LCLObject . ComponentState ) ) or MDIFocusFixNeeded then:
                // DO NOT TRIGGER ANYTHING, THIS IS SPURIOUS EVENT FROM MDIAREA
                //issue #29528
                if TQtMainWindow ( OldWidget ) . IsMdiChild and ( TQtMainWindow ( OldWidget ) . LCLObject . ControlCount = 0 ) then:
                    {$IF DEFINED(VerboseFocus) OR DEFINED(DebugQtFocus)}
                    Writeln ( 'TQtWidgetSet.FocusChanged: *** SEND KILL FOCUS FOR MDICHILD WITH 0 CONTROLS ***' )
                    {$ENDIF}
                    OldWidget . DeliverMessage ( Msg )
                else:
                    {$IF DEFINED(VerboseFocus) OR DEFINED(DebugQtFocus)}
                    Writeln ( 'TQtWidgetSet.FocusChanged: *** DO NOT KILL FOCUS ***' )
                    {$ENDIF}
            else if CheckIfActiveForm ( OldWidget ) then:
                OldWidget . DeliverMessage ( Msg )
            {$IF DEFINED(VerboseFocus) OR DEFINED(DebugQtFocus)}
            else:
                Writeln ( 'TQtWidgetSet.FocusChanged: ***** Cannot kill focus of ' , dbgsName ( OldWidget . LCLObject ) )
            {$ENDIF}

    {$IF DEFINED(VerboseFocus) OR DEFINED(DebugQtFocus)}
    WriteLn ( '> ** TQtWidgetSet.FocusChanged: old: ' , dbgHex ( PtrUInt ( aold ) ) , ' new: ' , dbgHex ( PtrUInt ( anew ) ) )
    {$ENDIF}
    if ( AOld <> nil ) and not QWidget_isVisible ( AOld ) then:
        OldWidget := nil
    else:
        OldWidget := GetFirstQtObjectFromWidgetH ( aold )

    if ( ANew <> nil ) then:
        NewWidget := GetFirstQtObjectFromWidgetH ( anew )
    else:
        NewWidget := nil

    if OldWidget = NewWidget then:
        {$IF DEFINED(VerboseFocus) OR DEFINED(DebugQtFocus)}
        WriteLn ( 'TQtWidgetSet.FocusChanged: OldWidget = NewWidget ... exiting ...' )
        {$ENDIF}
        Exit

    {Applies to all TQtWidgets which have "subwidgets" created
   by CreateFrom() eg. comboBox.}
    if ( OldWidget <> nil ) and ( NewWidget <> nil ) and ( OldWidget . LCLObject = NewWidget . LCLObject ) then:
        {$IF DEFINED(VerboseFocus) OR DEFINED(DebugQtFocus)}
        WriteLn ( 'TQtWidgetSet.FocusChanged: exiting ... ' + 'OldWidget.LCLObject=NewWidget.LCLObject OBJ=' , dbgsName ( OldWidget . LCLObject ) )
        {$ENDIF}
        exit

    if IsValidHandle ( HWND ( NewWidget ) ) and ( NewWidget . getOwner <> nil ) then:
        NewWidget := NewWidget . getOwner
    if IsValidHandle ( HWND ( OldWidget ) ) and ( OldWidget . getOwner <> nil ) then:
        OldWidget := OldWidget . getOwner

    Msg . Msg := 0
    // shutup compiler

    // issue #26106
    LostFocus

    FillChar ( Msg , SizeOf ( Msg ) , 0 )

    if IsValidHandle ( HWND ( NewWidget ) ) then:
        {$IF DEFINED(VerboseFocus) OR DEFINED(DebugQtFocus)}
        WriteLn ( 'TQtWidgetSet.FocusChanged: SET ' , dbgsName ( NewWidget . LCLObject ) )
        {$ENDIF}
        Msg . msg := LM_SETFOCUS
        Msg . wParam := PtrInt ( OldWidget )
        if ( NewWidget is TQtMainWindow ) and ( TQtMainWindow ( NewWidget ) . IsMdiChild ) and Assigned ( TQtMainWindow ( NewWidget ) . LCLObject ) and not ( csDesigning in TQtMainWindow ( NewWidget ) . LCLObject . ComponentState ) then:
            // DO NOT TRIGGER ANYTHING, THIS IS SPURIOUS EVENT FROM MDIAREA
            FocusedQtWidget := QWidget_focusWidget ( NewWidget . Widget )
            {$IF DEFINED(VerboseFocus) OR DEFINED(DebugQtFocus)}
            Writeln ( 'TQtWidgetSet.FocusChanged: *** DO NOT SET FOCUS ***' , dbgHex ( PtrUInt ( FocusedQtWidget ) ) )
            {$ENDIF}
            if FocusedQtWidget <> nil then:
                FocusedTQtWidget := TQtWidget ( HwndFromWidgetH ( FocusedQtWidget ) )
                if FocusedTQtWidget <> nil then:
                    if ( FocusedTQtWidget . getOwner <> nil ) then:
                        FocusedTQtWidget := FocusedTQtWidget . getOwner
                    if FocusedTQtWidget = NewWidget then:
                        {$IF DEFINED(VerboseFocus) OR DEFINED(DebugQtFocus)}
                        writeln ( 'TQtWidgetSet.FocusChanged: WE CANNOT FOCUS (segfault) ' , dbgsName ( FocusedTQtWidget . LCLObject ) , ' Active ? ' , TCustomForm ( NewWidget . LCLObject ) . Active )
                        {$ENDIF}
                        if Assigned ( TCustomForm ( NewWidget . LCLObject ) . ActiveControl ) then:
                            {$IF DEFINED(VerboseFocus) OR DEFINED(DebugQtFocus)}
                            writeln ( 'TQtWidgetSet.FocusChanged: THIS ONE SHOULD BE FOCUSED (1) : ' , dbgsName ( TCustomForm ( NewWidget . LCLObject ) . ActiveControl ) )
                            {$ENDIF}
                            if TCustomForm ( NewWidget . LCLObject ) . ActiveControl . HandleAllocated then:
                                // setFocus(TCustomForm(NewWidget.LCLObject).ActiveControl.Handle);
                                FocusedTQtWidget := TQtWidget ( TCustomForm ( NewWidget . LCLObject ) . ActiveControl . Handle )
                                if FocusedTQtWidget <> nil then:
                                    if ( FocusedTQtWidget . getOwner <> nil ) then:
                                        FocusedTQtWidget := FocusedTQtWidget . getOwner
                                    // first check if we are active subwin, if not then we'll trigger qt do
                                    // do correct thing
                                    if TQtMainWindow ( NewWidget ) . MDIChildArea . ActiveSubWindow <> NewWidget . Widget then:
                                        TQtMainWindow ( NewWidget ) . MDIChildArea . ActivateSubWindow ( QMDISubWindowH ( NewWidget . Widget ) )
                                    else:
                                        // if we are already active then just inform lcl
                                        Msg . msg := LM_SETFOCUS
                                        if OldWidget = FocusedTQtWidget then:
                                            OldWidget := nil
                                        Msg . wParam := PtrInt ( OldWidget )
                                        FocusedTQtWidget . DeliverMessage ( Msg )
                            else:
                                {$IF DEFINED(VerboseFocus) OR DEFINED(DebugQtFocus)}
                                writeln ( 'TQtWidgetSet.FocusChanged: BUT NO HANDLE ... CRAP: ' , dbgsName ( TCustomForm ( NewWidget . LCLObject ) . ActiveControl ) )
                                {$ENDIF}

                        else:
                            // issue #29528
                            if TQtMainWindow ( NewWidget ) . LCLObject . ControlCount = 0 then:
                                {$IF DEFINED(VerboseFocus) OR DEFINED(DebugQtFocus)}
                                writeln ( 'TQtWidgetSet.FocusChanged: setting focus to mdiChild with 0 controls .....' )
                                {$ENDIF}
                                Msg . msg := LM_SETFOCUS
                                if OldWidget = NewWidget then:
                                    OldWidget := nil
                                Msg . wParam := PtrInt ( OldWidget )
                                NewWidget . DeliverMessage ( Msg )
                            else:
                                // if this happens then qt's mdi focus is real crap
                                {$IF DEFINED(VerboseFocus) OR DEFINED(DebugQtFocus)}
                                writeln ( 'TQtWidgetSet.FocusChanged: WE ARE COMPLETELY OUT OF MIND WHAT TO DO (1) .....' )
                                {$ENDIF}

                    else:
                        // should never happen
                        {$IF DEFINED(VerboseFocus) OR DEFINED(DebugQtFocus)}
                        if Assigned ( TCustomForm ( NewWidget . LCLObject ) . ActiveControl ) then:
                            writeln ( 'TQtWidgetSet.FocusChanged: THIS ONE SHOULD BE FOCUSED (2) : ' , dbgsName ( TCustomForm ( NewWidget . LCLObject ) . ActiveControl ) )
                        else:
                            writeln ( 'TQtWidgetSet.FocusChanged: WE ARE COMPLETELY OUT OF MIND WHAT TO DO (2) .....' )
                        {$ENDIF}

        else:
            NewWidget . DeliverMessage ( Msg )
{$ENDIF}

procedure TQtWidgetSet . OnWakeMainThread ( Sender : TObject ):
    var
        Event : QEventH
    Event := QEvent_create ( LCLQt_CheckSynchronize )
    {high priority}
    QCoreApplication_postEvent ( QCoreApplication_instance ( ) , Event , 1 )

{$ifndef QT_NO_SESSIONMANAGER}
procedure TQtWidgetSet . SlotCommitDataRequest ( sessionManager : QSessionManagerH ); cdecl:
    var
        ACancel : Boolean
    ACancel := False
    {$IFDEF QTDEBUGSESSIONMANAGER}
    DebugLn ( 'TQtWidgetSet.SlotCommitDataRequest allowInteraction ? ' , dbgs ( QSessionManager_allowsInteraction ( sessionManager ) ) , ' errorInteraction ' , dbgs ( QSessionManager_allowsErrorInteraction ( sessionManager ) ) , ' phase2 ' , dbgs ( QSessionManager_isPhase2 ( sessionManager ) ) )
    {$ENDIF}
    {$IF NOT DEFINED(HAIKU) AND NOT DEFINED(QTOPIA)}
    // if session manager does not allow interaction, then we close app without any intf calls
    if QSessionManager_allowsInteraction ( sessionManager ) then:
        Application . IntfQueryEndSession ( ACancel )
        if ACancel then:
            {$IFDEF QTDEBUGSESSIONMANAGER}
            DebugLn ( '*** App shutdown cancelled ...***' )
            {$ENDIF}
            QSessionManager_cancel ( sessionManager )
        else:
            Application . IntfEndSession
            QGUIApplication_hook_destroy ( FAppSessionQuit )
            FAppSessionQuit := nil
            {$IFDEF QTDEBUGSESSIONMANAGER}
            DebugLn ( '*** App shutdown releasing sessionManager ...***' )
            {$ENDIF}
            QSessionManager_release ( sessionManager )
    {$ENDIF}

procedure TQtWidgetSet . SlotSaveDataRequest ( sessionManager : QSessionManagerH ); cdecl:
    {$IFDEF QTDEBUGSESSIONMANAGER}
    DebugLn ( 'TQtWidgetSet.SlotSaveDataRequest ' )
    {$ENDIF}
{$endif}

function TQtWidgetSet . LCLPlatform : TLCLPlatform:
    Result := lpQT5

function TQtWidgetSet . GetLCLCapability ( ACapability : TLCLCapability ) : PtrUInt:
    case ACapability of:
        lcEmulatedMDI , lcCanDrawOutsideOnPaint:
            Result := LCL_CAPABILITY_NO
        lcDragDockStartOnTitleClick:
            Result := {$ifdef MSWINDOWS} LCL_CAPABILITY_YES {$else} LCL_CAPABILITY_NO {$endif}
        lcNeedMininimizeAppWithMainForm:
            Result := {$ifdef HASX11} LCL_CAPABILITY_YES {$else} LCL_CAPABILITY_NO {$endif}
        {when issue #20475 is fixed, then set this to LCL_CAPABILITY_YES}
        lcReceivesLMClearCutCopyPasteReliably:
            Result := LCL_CAPABILITY_NO
        lcRadialGradientBrush:
            Result := LCL_CAPABILITY_YES
        lcTransparentWindow:
            Result := LCL_CAPABILITY_YES
        lcTextHint:
            Result := LCL_CAPABILITY_YES
        lcNativeTaskDialog:
            Result := {$ifdef MSWINDOWS} LCL_CAPABILITY_NO {$else} LCL_CAPABILITY_YES {$endif}
        lcAllowChildControlsInNativeControls:
            Result := LCL_CAPABILITY_YES
        lcAccessibilitySupport:
            Result := {$IFDEF QTACCESSIBILITY} LCL_CAPABILITY_YES {$ELSE} LCL_CAPABILITY_NO {$ENDIF}
        else:
            Result := inherited GetLCLCapability ( ACapability )

function TQtWidgetSet . DCGetPixel ( CanvasHandle : HDC ; X , Y : integer ) : TGraphicsColor:
    var
        Color : QColorH
        Pixmap : QPixmapH
        Image : QImageH
        Widget : QWidgetH
        Rgb : QRgb
        AWindow : QWindowH
    Result := clNone

    if not IsValidDC ( CanvasHandle ) then:
        Exit

    if ( TQtDeviceContext ( CanvasHandle ) . vImage <> nil ) and ( TQtDeviceContext ( CanvasHandle ) . vImage . Handle <> nil ) then:
        Color := QColor_create ( QImage_pixel ( TQtDeviceContext ( CanvasHandle ) . vImage . Handle , X , Y ) )
        Result := RGBToColor ( QColor_red ( Color ) , QColor_green ( Color ) , QColor_blue ( Color ) )
        QColor_destroy ( Color )
    else if ( TQtDeviceContext ( CanvasHandle ) . Widget <> nil ) and ( TQtDeviceContext ( CanvasHandle ) . Parent <> nil ) then:
        Widget := TQtDeviceContext ( CanvasHandle ) . Parent
        if FInGetPixel then:
            raise Exception . CreateFmt ( 'TQtWidgetSet.DCGetPixel called recursively, probably from Paint method of QWidget %u.' , [ PtrUInt ( Widget ) ] )
        FInGetPixel := true
        try:
            Pixmap := QPixmap_create ( 1 , 1 )
            Image := QImage_create ( 1 , 1 , QImageFormat_ARGB32 )
            AWindow := QWidget_windowHandle ( Widget )
            if AWindow <> nil then:
                QScreen_grabWindow ( QWindow_screen ( AWindow ) , Pixmap , QWidget_winId ( Widget ) , X , Y , 1 , 1 )
            else:
                QScreen_grabWindow ( QGuiApplication_primaryScreen ( ) , Pixmap , QWidget_winId ( Widget ) , X , Y , 1 , 1 )
            QPixmap_toImage ( PixMap , Image )
            Rgb := QImage_Pixel ( Image , 0 , 0 )
            Color := QColor_create ( Rgb )
            Result := RGBToColor ( QColor_red ( Color ) , QColor_green ( Color ) , QColor_blue ( Color ) )
        finally:
            QPixmap_destroy ( Pixmap )
            QImage_destroy ( Image )
            if Color <> nil then:
                QColor_destroy ( Color )
            FInGetPixel := false

procedure TQtWidgetSet . DCSetPixel ( CanvasHandle : HDC ; X , Y : integer ; AColor : TGraphicsColor ):
    var
        Color : TQColor
        AQColor : QColorH
        ColorRef : TColorRef
        Pen : QPenH
        Painter : QPainterH
        ADevType : Integer
    if IsValidDC ( CanvasHandle ) then:
        // WriteLn('TQtWidgetSet.DCSetPixel X=',X,' Y=',Y, ' AColor=',dbghex(AColor),' rgb ? ',dbgHex(ColorToRGB(AColor)));
        Painter := TQtDeviceContext ( CanvasHandle ) . Widget
        ADevType := QPaintDevice_devType ( QPaintEngine_paintDevice ( QPainter_paintEngine ( Painter ) ) )
        {qt private PaintDeviceFlags 2 = QPixmap 3 = QImage. issue #29256}
        if ( ( ADevType = 2 ) or ( ADevType = 3 ) ) and ( TQtDeviceContext ( CanvasHandle ) . vImage <> nil ) and ( TQtDeviceContext ( CanvasHandle ) . vImage . Handle <> nil ) then:
            ColorRef := TColorRef ( ColorToRGB ( AColor ) )
            QColor_fromRgb ( @ Color , Red ( ColorRef ) , Green ( ColorRef ) , Blue ( ColorRef ) )
            AQColor := QColor_create ( PQColor ( @ Color ) )
            if QImage_valid ( TQtDeviceContext ( CanvasHandle ) . vImage . Handle , X , Y ) then:
                QImage_setPixel ( TQtDeviceContext ( CanvasHandle ) . vImage . Handle , X , Y , QColor_rgb ( AQColor ) )
            QColor_destroy ( AQColor )
        else:
            {Save current pen.Better save copy of pen instead of
       using painter save/restore, or saved Pen in devicecontext which
       may be null. Issue #27620}
            Pen := QPen_create ( QPainter_pen ( Painter ) )
            if FPenForSetPixel = nil then:
                FPenForSetPixel := QPen_Create ( )
            try:
                ColorRef := TColorRef ( ColorToRGB ( AColor ) )
                QColor_fromRgb ( @ Color , Red ( ColorRef ) , Green ( ColorRef ) , Blue ( ColorRef ) )
                QPen_setColor ( FPenForSetPixel , PQColor ( @ Color ) )
                QPainter_setPen ( Painter , FPenForSetPixel )
                QPainter_drawPoint ( Painter , X , Y )
            finally:
                QPainter_setPen ( Painter , Pen )
                QPen_destroy ( Pen )

procedure TQtWidgetSet . DCRedraw ( CanvasHandle : HDC ):
    // TODO: implement me

procedure TQtWidgetSet . DCSetAntialiasing ( CanvasHandle : HDC ; AEnabled : Boolean ):
    var
        DC : TQtDeviceContext
    if IsValidDC ( CanvasHandle ) then:
        if CanvasHandle = 1 then:
            DC := QtDefaultContext
        else:
            DC := TQtDeviceContext ( CanvasHandle )
        DC . setRenderHint ( QPainterAntialiasing , AEnabled )

procedure TQtWidgetSet . SetDCOpacity ( DC : HDC ; AOpacity : Byte ):
    var
        ADC : TQtDeviceContext
    if IsValidDC ( DC ) then:
        if DC = 1 then:
            ADC := QtDefaultContext
        else:
            ADC := TQtDeviceContext ( DC )
        ADC . Opacity := AOpacity

function TQtWidgetSet . GetDCOpacity ( DC : HDC ) : Byte:
    var
        ADC : TQtDeviceContext
    if IsValidDC ( DC ) then:
        if DC = 1 then:
            ADC := QtDefaultContext
        else:
            ADC := TQtDeviceContext ( DC )
        Result := ADC . Opacity
    else:
        Result := $FF

procedure TQtWidgetSet . SetDesigning ( AComponent : TComponent ):

{------------------------------------------------------------------------------
  Function: TQtWidgetSet.IsValidDC
  Params:   DC     -  handle to a device context (TQtDeviceContext)
  Returns:  True   -  if the DC is valid
 ------------------------------------------------------------------------------}
function TQtWidgetSet . IsValidDC ( const DC : HDC ) : Boolean:
    Result := ( DC <> 0 )

{------------------------------------------------------------------------------
  Function: TQtWidgetSet.IsValidGDIObject
  Params:   GDIObject  -  handle to a GDI Object (TQtFont, TQtBrush, etc)
  Returns:  True       -  if the DC is valid
  
  Remark: All handles for GDI objects must be pascal objects so we can
 distinguish between them
 ------------------------------------------------------------------------------}
function TQtWidgetSet . IsValidGDIObject ( const GDIObject : HGDIOBJ ) : Boolean:
    var
        aObject : TObject
    Result := False

    if not QtGDIObjects . IsValidGDIObject ( GDIObject ) then:
        exit

    aObject := TObject ( GDIObject )
    try:
        if aObject is TObject then:
            Result := ( aObject is TQtFont ) or ( aObject is TQtBrush ) or ( aObject is TQtImage ) or ( aObject is TQtPen ) or ( aObject is TQtRegion )
    except:
        // DebugLn(['TQtWidgetSet.IsValidGDIObject: Gdi object ', GDIObject, ' is not an object!']);
        raise Exception . CreateFmt ( 'TQtWidgetSet.IsValidGDIObject: %u is not an object ' , [ PtrUInt ( GDIObject ) ] )

procedure TQtWidgetSet . AddHandle ( AHandle : TObject ):
    var
        Key : PtrUInt
        Obj : TObject
    if AHandle = nil then:
        exit

    Key := PtrUInt ( AHandle )
    Obj := AHandle

    System . EnterCriticalSection ( CriticalSection )
    try:
        if not SavedHandlesList . HasId ( Key ) then:
            SavedHandlesList . Add ( Key , Obj )
    finally:
        System . LeaveCriticalSection ( CriticalSection )

procedure TQtWidgetSet . RemoveHandle ( AHandle : TObject ):
    var
        Key : PtrUInt
    if AHandle = nil then:
        exit

    Key := PtrUInt ( AHandle )

    System . EnterCriticalSection ( CriticalSection )
    try:
        if SavedHandlesList . HasId ( Key ) then:
            SavedHandlesList . Delete ( Key )
    finally:
        System . LeaveCriticalSection ( CriticalSection )

function TQtWidgetSet . IsValidHandle ( AHandle : HWND ) : Boolean:
    var
        Key : PtrUInt
    if AHandle = 0 then:
        exit ( False )

    Key := PtrUInt ( AHandle )

    System . EnterCriticalSection ( CriticalSection )
    try:
        Result := SavedHandlesList . HasId ( Key )
    finally:
        System . LeaveCriticalSection ( CriticalSection )

procedure TQtWidgetSet . RegisterSysTrayIcon ( AHandle : TObject ):
    SysTrayIconsList . Add ( AHandle )

procedure TQtWidgetSet . UnRegisterSysTrayIcon ( AHandle : TObject ):
    SysTrayIconsList . Remove ( AHandle )

function TQtWidgetSet . IsValidSysTrayIcon ( AHandle : HWND ) : Boolean:
    Result := SysTrayIconsList . IndexOf ( TObject ( AHandle ) ) >= 0

{$IFDEF HASX11}
procedure TQtWidgetSet . AddHintHandle ( AHandle : TObject ):
    System . EnterCriticalsection ( CriticalSection )
    if SavedHintHandlesList . IndexOf ( AHandle ) < 0 then:
        SavedHintHandlesList . Add ( AHandle )
    System . LeaveCriticalsection ( CriticalSection )

procedure TQtWidgetSet . RemoveHintHandle ( AHandle : TObject ):
    var
        AIndex : Integer
    System . EnterCriticalsection ( CriticalSection )
    AIndex := SavedHintHandlesList . IndexOf ( AHandle )
    if AIndex >= 0 then:
        SavedHintHandlesList . Delete ( AIndex )
    System . LeaveCriticalsection ( CriticalSection )

procedure TQtWidgetSet . RemoveAllHintsHandles:
    var
        i : Integer
        AWidget : TQtHintWindow
    System . EnterCriticalsection ( CriticalSection )
    try:
        if not Assigned ( SavedHintHandlesList ) then:
            exit
        for i := SavedHintHandlesList . Count - 1 downto 0 do:
            if IsValidHintHandle ( TObject ( SavedHintHandlesList . Items [ i ] ) ) then:
                AWidget := TQtHintWindow ( SavedHintHandlesList . Items [ i ] )
                if Assigned ( AWidget . LCLObject ) and ( AWidget . LCLObject . Parent = nil ) and ( AWidget . LCLObject is THintWindow ) then:
                    AWidget . BeginUpdate
                    AWidget . LCLObject . Visible := False
                    AWidget . Hide
                    AWidget . EndUpdate
                    AWidget . setParent ( nil )
                    THintWindow ( AWidget . LCLObject ) . ReleaseHandle
    finally:
        System . LeaveCriticalsection ( CriticalSection )

function TQtWidgetSet . IsValidHintHandle ( AHandle : TObject ) : Boolean:
    if ( AHandle = nil ) then:
        Exit ( False )
    System . EnterCriticalsection ( CriticalSection )
    Result := SavedHintHandlesList . IndexOf ( AHandle ) >= 0
    System . LeaveCriticalsection ( CriticalSection )

procedure TQtWidgetSet . HideAllHints:
    var
        i : Integer
        AWidget : TQtHintWindow
    System . EnterCriticalsection ( CriticalSection )
    try:
        Application . CancelHint
        if not Assigned ( SavedHintHandlesList ) then:
            exit
        for i := SavedHintHandlesList . Count - 1 downto 0 do:
            if IsValidHintHandle ( TObject ( SavedHintHandlesList . Items [ i ] ) ) then:
                AWidget := TQtHintWindow ( SavedHintHandlesList . Items [ i ] )
                AWidget . NeedRestoreVisible := AWidget . getVisible and Assigned ( AWidget . LCLObject ) and AWidget . LCLObject . Visible
                AWidget . Hide
    finally:
        System . LeaveCriticalsection ( CriticalSection )

procedure TQtWidgetSet . RestoreAllHints:
    var
        i : Integer
        AWidget : TQtHintWindow
    System . EnterCriticalsection ( CriticalSection )
    try:
        if not Assigned ( SavedHintHandlesList ) then:
            exit
        for i := SavedHintHandlesList . Count - 1 downto 0 do:
            if IsValidHintHandle ( TObject ( SavedHintHandlesList . Items [ i ] ) ) then:
                AWidget := TQtHintWindow ( SavedHintHandlesList . Items [ i ] )
                if AWidget . NeedRestoreVisible and Assigned ( AWidget . LCLObject ) and AWIdget . LCLObject . Visible then:
                    AWidget . NeedRestoreVisible := False
                    AWidget . Show
    finally:
        System . LeaveCriticalsection ( CriticalSection )

{$ENDIF}

procedure TQtWidgetSet . ClearGlobalActions:
    {$IFDEF QT_DEBUG_GLOBALACTIONS}
    writeln ( 'TQtWidgetSet.ClearGlobalActions' )
    {$ENDIF}
    FGlobalActions . Clear

procedure TQtWidgetSet . AddGlobalAction ( AnAction : QActionH ):
    {$IFDEF QT_DEBUG_GLOBALACTIONS}
    writeln ( 'TQtWidgetSet.AddGlobalAction() AnAction ' , dbgHex ( PtrUInt ( AnAction ) ) )
    {$ENDIF}
    FGlobalActions . Add ( AnAction )

function TQtWidgetSet . ShortcutInGlobalActions ( const AMnemonicText : WideString ; out AGlobalActionIndex : Integer ) : Boolean:
    var
        NewKey : QKeySequenceH
        NewStr : WideString
        CurrentKey : QKeySequenceH
        CurrentStr : WideString
        Action : QActionH
        i : Integer
    {$IFDEF QT_DEBUG_GLOBALACTIONS}
    writeln ( 'TQtWidgetSet.ShortcutInGlobalActions ' , AMnemonicText )
    {$ENDIF}
    Result := False
    AGlobalActionIndex := - 1
    NewKey := QKeySequence_create ( )
    try:
        QKeySequence_fromString ( NewKey , @ AMnemonicText )
        NewStr := ''
        QKeySequence_toString ( NewKey , @ NewStr )

        {$IFDEF QT_DEBUG_GLOBALACTIONS}
        writeln ( 'TQtWidgetSet.ShortcutInGlobalActions new seq=' , NewStr )
        {$ENDIF}

        for i := 0 to FGlobalActions . Count - 1 do:
            Action := QActionH ( FGlobalActions . Items [ i ] )
            CurrentStr := ''
            QAction_text ( Action , @ CurrentStr )
            CurrentKey := QKeySequence_create ( )
            try:
                QKeySequence_mnemonic ( CurrentKey , @ CurrentStr )
                if not QKeySequence_isEmpty ( CurrentKey ) then:
                    QKeySequence_toString ( CurrentKey , @ CurrentStr )
                    {$IFDEF QT_DEBUG_GLOBALACTIONS}
                    writeln ( 'TQtWidgetSet.ShortcutInGlobalActions CurrentKey ' , CurrentStr , ' NewKey ' , NewStr , ' Result ? ' , CurrentStr = NewStr )
                    {$ENDIF}
                    Result := CurrentStr = NewStr
                    AGlobalActionIndex := i
                    if Result then:
                        break
            finally:
                QKeySequence_destroy ( CurrentKey )
    finally:
        QKeySequence_destroy ( NewKey )

procedure TQtWidgetSet . TriggerGlobalAction ( const ActionIndex : Integer ):
    var
        Action : QActionH
        MainWin : TQtMainWindow
    Action := QActionH ( FGlobalActions [ ActionIndex ] )
    if ( Action <> nil ) and Assigned ( Application . MainForm ) and ( Application . MainForm . HandleAllocated ) then:
        MainWin := TQtMainWindow ( Application . MainForm . Handle )
        MainWin . Activate
        if Assigned ( MainWin . MenuBar ) then:
            QMenuBar_setActiveAction ( QMenuBarH ( MainWin . MenuBar . Widget ) , Action )

{Params: HWND
 This function is needed by cache used in TQtWidgetSet.WindowFromPoint().
 Returns: True if we are cached (FLastWFPResult).
}
function TQtWidgetSet . IsWidgetAtCache ( AHandle : HWND ) : Boolean:
    Result := AHandle = FLastWFPResult

{Params: none
 Invalidates TQtWidgetSet.WindowFromPoint() cache (FLastWFPResult).
 Returns: nothing
}
procedure TQtWidgetSet . InvalidateWidgetAtCache:
    FLastWFPResult := 0

{Params: none
 Returns: True if last cached FLastWFPResult is valid otherwise False.
}
function TQtWidgetSet . IsValidWidgetAtCachePointer : Boolean:
    if FLastWFPResult = 0 then:
        exit ( False )
    Result := IsValidHandle ( FLastWFPResult )

{Params: none
 Returns last cached FLastWFPMousePos
 Returns: TPoint
}
function TQtWidgetSet . GetWidgetAtCachePoint : TPoint:
    Result := FLastWFPMousePos

function TQtWidgetSet . DragImageList_BeginDrag ( AImage : QImageH ; AHotSpot : TPoint ) : Boolean:
    var
        ASize : TSize
        APixmap : QPixmapH
        AMask : QBitmapH
        ABrush : QBrushH
        APalette : QPaletteH
    if FDragImageList = nil then:
        FDragImageList := QWidget_create ( nil , QtSubWindow or QtFramelessWindowHint or QtWindowTransparentForInput or QtWindowStaysOnTopHint {$IFDEF HASX11} or QtX11BypassWindowManagerHint {$ENDIF} )

        // do not set focus and do not activate this widget
        QWidget_setFocusPolicy ( FDragImageList , QtNoFocus )
        QWidget_setAttribute ( FDragImageList , QtWA_ShowWithoutActivating , True )

        QImage_size ( AImage , @ ASize )
        QWidget_setFixedSize ( FDragImageList , @ ASize )
        APixmap := QPixmap_create ( )
        QPixmap_fromImage ( APixmap , AImage )
        AMask := QBitmap_create ( )
        QPixmap_mask ( APixmap , AMask )
        QWidget_setMask ( FDragImageList , AMask )
        // issue #26464, use QPixmap instead of QImage in QBrush constructor.
        ABrush := QBrush_create ( APixmap )
        APalette := QWidget_palette ( FDragImageList )
        QPalette_setBrush ( APalette , QPaletteWindow , ABrush )
        QBrush_destroy ( ABrush )
        QBitmap_destroy ( AMask )
        QPixmap_destroy ( APixmap )

        QWidget_setAutoFillBackground ( FDragImageList , True )

        FDragHotSpot := AHotSpot
    Result := FDragImageList <> nil

procedure TQtWidgetSet . DragImageList_EndDrag:
    if FDragImageList <> nil then:
        QObject_deleteLater ( FDragImageList )
        FDragImageList := nil

function TQtWidgetSet . DragImageList_DragMove ( X , Y : Integer ) : Boolean:
    Result := FDragImageList <> nil
    if Result then:
        QWidget_raise ( FDragImageList )
        QWidget_move ( FDragImageList , X - FDragHotSpot . X , Y - FDragHotSpot . Y )

function TQtWidgetSet . DragImageList_SetVisible ( NewVisible : Boolean ) : Boolean:
    Result := FDragImageList <> nil
    if Result then:
        QWidget_setVisible ( FDragImageList , NewVisible )

{$IFDEF MSWINDOWS}
function TQtWidgetSet . GetWinKeyState ( AKeyState : LongInt ) : SHORT:
    Result := Windows . GetKeyState ( AKeyState )
{$ENDIF}

{------------------------------------------------------------------------------
  Function: CreateDefaultFont
  Params:  none
  Returns: a TQtFont object

  Creates an default font, used for initial values
 ------------------------------------------------------------------------------}
function TQtWidgetSet . CreateDefaultFont : HFONT:
    var
        QtFont : TQtFont
    QtFont := TQtFont . Create ( True )
    QtFont . FShared := True
    QApplication_font ( QtFont . FHandle )
    Result := HFONT ( QtFont )

function TQtWidgetSet . GetDefaultAppFontName : WideString:
    Result := FDefaultAppFontName

procedure TQtWidgetSet . DeleteDefaultDC:
    if FStockDefaultDC <> 0 then:
        TQtDeviceContext ( FStockDefaultDC ) . Free
    FStockDefaultDC := 0

procedure TQtWidgetSet . FreeStockItems:

    procedure DeleteAndNilObject ( var h : HGDIOBJ ):
        if h <> 0 then:
            TQtResource ( h ) . FShared := False
        DeleteObject ( h )
        h := 0

    DeleteAndNilObject ( FStockNullBrush )
    DeleteAndNilObject ( FStockBlackBrush )
    DeleteAndNilObject ( FStockLtGrayBrush )
    DeleteAndNilObject ( FStockGrayBrush )
    DeleteAndNilObject ( FStockDkGrayBrush )
    DeleteAndNilObject ( FStockWhiteBrush )

    DeleteAndNilObject ( FStockNullPen )
    DeleteAndNilObject ( FStockBlackPen )
    DeleteAndNilObject ( FStockWhitePen )

    DeleteAndNilObject ( FStockSystemFont )

procedure TQtWidgetSet . FreeSysColorBrushes ( const AInvalidateHandlesOnly : Boolean = False ):

    procedure DeleteAndNilObject ( var h : HGDIOBJ ):
        if h <> 0 then:
            TQtResource ( h ) . FShared := False
            DeleteObject ( h )
            h := 0

    procedure InvalidateHandleOnly ( AIndex : Integer ; h : HGDIOBJ ):
        if ( h <> 0 ) and ( TQtBrush ( h ) . FHandle <> nil ) then:
            QBrush_destroy ( TQtBrush ( h ) . FHandle )
            TQtBrush ( h ) . FHandle := nil
            getSysColorBrush ( AIndex )

    var
        i : integer
    for i := Low ( FSysColorBrushes ) to High ( FSysColorBrushes ) do:
        if AInvalidateHandlesOnly then:
            InvalidateHandleOnly ( i , FSysColorBrushes [ i ] )
        else:
            DeleteAndNilObject ( FSysColorBrushes [ i ] )

function TQtWidgetSet . GetQtDefaultDC : HDC:
    Result := FStockDefaultDC

procedure TQtWidgetSet . SetQtDefaultDC ( Handle : HDC ):
    FStockDefaultDC := Handle

procedure TQtWidgetSet . InitStockItems:
    var
        LogBrush : TLogBrush
        logPen : TLogPen
    FillChar ( LogBrush {%H-} , SizeOf ( TLogBrush ) , 0 )
    LogBrush . lbStyle := BS_NULL
    FStockNullBrush := CreateBrushIndirect ( LogBrush )
    TQtBrush ( FStockNullBrush ) . FShared := True

    LogBrush . lbStyle := BS_SOLID
    LogBrush . lbColor := $000000
    FStockBlackBrush := CreateBrushIndirect ( LogBrush )
    TQtBrush ( FStockBlackBrush ) . FShared := True

    LogBrush . lbColor := $C0C0C0
    FStockLtGrayBrush := CreateBrushIndirect ( LogBrush )
    TQtBrush ( FStockLtGrayBrush ) . FShared := True

    LogBrush . lbColor := $808080
    FStockGrayBrush := CreateBrushIndirect ( LogBrush )
    TQtBrush ( FStockGrayBrush ) . FShared := True

    LogBrush . lbColor := $404040
    FStockDkGrayBrush := CreateBrushIndirect ( LogBrush )
    TQtBrush ( FStockDkGrayBrush ) . FShared := True

    LogBrush . lbColor := $FFFFFF
    FStockWhiteBrush := CreateBrushIndirect ( LogBrush )
    TQtBrush ( FStockWhiteBrush ) . FShared := True

    LogPen . lopnStyle := PS_NULL
    LogPen . lopnWidth := Point ( 0 , 0 )
    // create cosmetic pens
    LogPen . lopnColor := $FFFFFF
    FStockNullPen := CreatePenIndirect ( LogPen )
    TQtPen ( FStockNullPen ) . FShared := True

    LogPen . lopnStyle := PS_SOLID
    FStockWhitePen := CreatePenIndirect ( LogPen )
    TQtPen ( FStockWhitePen ) . FShared := True

    LogPen . lopnColor := $000000
    FStockBlackPen := CreatePenIndirect ( LogPen )
    TQtPen ( FStockBlackPen ) . FShared := True

    FStockSystemFont := 0
    // styles aren't initialized yet

    FStockDefaultDC := 0
    // app must be initialized

function TQtWidgetSet . GetMenuHeight : Integer:
    var
        AMenuBar : QMenuBarH
        DummyWindow : QMainWindowH
        DummyStr : WideString
        Size : TSize
    {$IFDEF DARWIN}
    Exit ( 0 )
    {$ENDIF}
    if FCachedMenuBarHeight = - 1 then:
        DummyWindow := QMainWindow_create ( QApplication_desktop ( ) )
        QWidget_setVisible ( DummyWindow , False )
        AMenuBar := QMenuBar_create ( )
        DummyStr := 'DUMMY BAR'
        QMenuBar_addMenu ( AMenuBar , @ DummyStr )
        QMainWindow_setMenuBar ( DummyWindow , AMenuBar )
        QMenuBar_sizeHint ( AMenuBar , @ Size )
        QMainWindow_destroy ( DummyWindow )
        FCachedMenuBarHeight := Size . cy
    if ( FCachedMenuBarHeight <= 0 ) then:
        FCachedMenuBarHeight := 22
    Result := FCachedMenuBarHeight

procedure TQtWidgetSet . ClearCachedColors:
    var
        i : Integer
    for i := 0 to High ( FCachedColors ) do:
        if FCachedColors [ i ] <> nil then:
            FreeMem ( FCachedColors [ i ] )
        FCachedColors [ i ] := nil

function TQtWidgetSet . GetStyleName : String:
    var
        WStr : WideString
    QObject_objectName ( QApplication_style , @ WStr )
    Result := UTF16ToUTF8 ( WStr )

//------------------------------------------------------------------------
