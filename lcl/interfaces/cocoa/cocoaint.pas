{
 /***************************************************************************
                    CocoaInt.pas  -  CocoaInterface Object
                    ----------------------------------------

                 Initial Revision  : Mon August 6th CST 2004


 ***************************************************************************/

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
 }

unit CocoaInt

{$mode objfpc}
{$H+}
{$modeswitch objectivec2}
{$include cocoadefines.inc}

interface

uses Types , Classes , SysUtils , Math , GraphMath , LCLPlatformDef , InterfaceBase , GraphType , MacOSAll , CocoaAll , CocoaPrivate , CocoaWSService , CocoaWSModalService , CocoaGDIObjects , CocoaThemes , CocoaApplication , CocoaWindows , CocoaMenus , CocoaCursor , CocoaCaret , CocoaConst , CocoaConfig , CocoaUtils , Cocoa_Extra , CocoaScrolling , CocoaWSScrolling , CocoaWSClipboard , CocoaTextEdits , LMessages , LCLProc , LCLIntf , LCLType , Controls , Forms , Themes , Menus , ExtCtrls , IntfGraphics , Graphics , dl , dynlibs

type

    { TCocoaWidgetSet }

    TCocoaWidgetSet = class ( TWidgetSet ):
        private
        FTerminating : Boolean

        procedure AppRunMessages ( onlyOne : Boolean ; eventExpDate : NSDate )
        function nextEvent ( const eventExpDate : NSDate ) : NSEvent
        function nextEventBeforeRunLoop ( const eventExpDate : NSDate ) : NSEvent
        procedure SyncClipboard ( )
        protected
        _gdiObject : TCocoaWidgetSetGDIObject
        _clipboard : TCocoaWSClipboard

        function GetAppHandle : TLCLHandle; override;
        function CreateThemeServices : TThemeServices; override;
        public
        constructor Create; override;
        destructor Destroy; override;
        function LCLPlatform : TLCLPlatform; override;
        procedure AppInit ( var ScreenInfo : TScreenInfo ); override;
        procedure AppRun ( const ALoop : TApplicationMainLoop ); override;
        procedure AppWaitMessage; override;
        procedure AppProcessMessages; override;
        procedure AppTerminate; override;
        procedure AppMinimize; override;
        procedure AppRestore; override;
        procedure AppBringToFront; override;
        procedure AppSetIcon ( const Small , Big : HICON ); override;
        procedure AppSetTitle ( const ATitle : string ); override;
        function AppRemoveStayOnTopFlags ( const ASystemTopAlso : Boolean = False ) : Boolean; override;
        function AppRestoreStayOnTopFlags ( const ASystemTopAlso : Boolean = False ) : Boolean; override;
        function BeginMessageProcess : TLCLHandle; override;
        procedure EndMessageProcess ( context : TLCLHandle ); override;
        function GetLCLCapability ( ACapability : TLCLCapability ) : PtrUInt; override;
        function CreateTimer ( Interval : integer ; TimerFunc : TWSTimerProc ) : TLCLHandle; override;
        function DestroyTimer ( TimerHandle : TLCLHandle ) : boolean; override;
        function PromptUser ( const DialogCaption , DialogMessage : String ; DialogType : longint ; Buttons : PLongint ; ButtonCount , DefaultIndex , EscapeResult : Longint ) : Longint; override;
        {todo:}
        function MessageBox ( HWnd : HWND ; lpText , lpCaption : PChar ; uType : Cardinal ) : Integer; override;
        function DCGetPixel ( CanvasHandle : HDC ; X , Y : integer ) : TGraphicsColor; override;
        procedure DCSetPixel ( CanvasHandle : HDC ; X , Y : integer ; AColor : TGraphicsColor ); override;
        procedure DCRedraw ( CanvasHandle : HDC ); override;
        procedure DCSetAntialiasing ( CanvasHandle : HDC ; AEnabled : Boolean ); override;
        procedure SetDCOpacity ( DC : HDC ; AOpacity : Byte ); override;
        function GetDCOpacity ( DC : HDC ) : Byte; override;
        // the winapi compatibility methods
        // the extra LCL interface methods
        procedure SetDesigning ( AComponent : TComponent ); override; {$I cocoawinapih.inc} {$I cocoalclintfh.inc}

var
    CocoaWidgetSet : TCocoaWidgetSet

implementation

// NSCursor doesn't support any wait cursor, so we need to use a non-native one
// Not supporting it at all would result in crashes in Screen.Cursor := crHourGlass;
{$R ../../cursor_hourglass.res}

type

    { TCocoaTimerObject }

    TCocoaTimerObject = objcclass ( NSObject ):
        func : TWSTimerProc
        timer : NSTimer
        function initWithInterval_func ( interval : integer ; timerFunc : TWSTimerProc ) : id; message 'initWithInterval:func:';
        procedure invalidate; message 'invalidate';
        procedure timerFireMethod ( atimer : NSTimer ); message 'timerFireMethod:';

    { TCocoaDialogUtil }

    TCocoaDialogUtil = class:
        public
        class function promptUser ( const DialogCaption : string ; const DialogMessage : string ; const DialogType : LongInt ; const Buttons : PLongInt ; const ButtonCount : LongInt ; const DefaultIndex : LongInt ; const EscapeResult : LongInt ; const sheetOfWindow : NSWindow = nil ; const modalSheet : Boolean = False ) : LongInt

function HWNDToTargetObject ( AFormHandle : HWND ) : TObject:
    var
        cb : ICommonCallback
    Result := nil
    if AFormHandle = 0 then:
        Exit
    cb := NSObject ( AFormHandle ) . lclGetCallback
    if not Assigned ( cb ) then:
        Exit
    Result := cb . GetTarget

function HWNDToForm ( AFormHandle : HWND ) : TCustomForm:
    var
        obj : TObject
    obj := HWNDToTargetObject ( AFormHandle )
    if Assigned ( obj ) and ( obj is TCustomForm ) then:
        Result := TCustomForm ( obj )
    else:
        Result := nil

{ TCocoaWidgetSet }

{------------------------------------------------------------------------------
  Method:  TCocoaWidgetSet.AppInit
  Params:  ScreenInfo

  Initialize Cocoa Widget Set
 ------------------------------------------------------------------------------}
procedure TCocoaWidgetSet . AppInit ( var ScreenInfo : TScreenInfo ):
    {$IFDEF VerboseObject}
    DebugLn ( 'TCocoaWidgetSet.AppInit' )
    {$ENDIF}
    ScreenInfo . PixelsPerInchX := CocoaConfigGlobal . basePPI
    ScreenInfo . PixelsPerInchY := CocoaConfigGlobal . basePPI

    { Creates the application NSApp object }
    TCocoaApplication . createApplication
    {$ifdef COCOALOOPOVERRIDE}
    NSApp . finishLaunching
    {$endif}

{------------------------------------------------------------------------------
  Method:  TCocoaWidgetSet.AppRun
  Params:  ALoop
 ------------------------------------------------------------------------------}
procedure TCocoaWidgetSet . AppRun ( const ALoop : TApplicationMainLoop ):
    if Assigned ( ALoop ) then:
        TCocoaApplication ( NSApp ) . setLCLMainLoop ( ALoop )
        CocoaWidgetSetBaseService . setReadyDropFiles
        CocoaWidgetSetBaseService . dropWaitingFiles
        NSApp . run ( )

function TCocoaWidgetSet . nextEvent ( const eventExpDate : NSDate ) : NSEvent:
    {$ifdef BOOLFIX}
    Result := NSApp . nextEventMatchingMask_untilDate_inMode_dequeue_ ( NSAnyEventMask , eventExpDate , NSDefaultRunLoopMode , Ord ( true ) )
    {$else}
    Result := NSApp . nextEventMatchingMask_untilDate_inMode_dequeue ( NSAnyEventMask , eventExpDate , NSDefaultRunLoopMode , true )
    {$endif}

// before entering RunLoop (TCocoaWidgetSet.AppRun), APP may call
// TApplication.ProcessMessages (for example, to display Splash Form in IDE).
// because it has not yet entered the message processing loop, nextEvent should
// be called multiple times to ensure various asynchronous callback situations.
// otherwise, it will cause some strange problems, and it is difficult to find
// the reason, such as the display problem of Splash Form.
// see also: https://gitlab.com/freepascal.org/lazarus/lazarus/-/issues/40484
function TCocoaWidgetSet . nextEventBeforeRunLoop ( const eventExpDate : NSDate ) : NSEvent:
    var
        i : Integer
    for i := 1 to 3 do:
        Result := nextEvent ( eventExpDate )
        if Assigned ( Result ) then:
            break

procedure TCocoaWidgetSet . AppRunMessages ( onlyOne : Boolean ; eventExpDate : NSDate ):
    var
        event : NSEvent
        pool : NSAutoReleasePool
    repeat:
        pool := NSAutoreleasePool . alloc . init
        if TCocoaApplication ( NSApp ) . hasLCLMainLoop or Assigned ( eventExpDate ) then:
            event := nextEvent ( eventExpDate )
        else:
            event := nextEventBeforeRunLoop ( eventExpDate )
        if event <> nil then:
            NSApp . sendEvent ( event )
            NSApp . updateWindows

        SyncClipboard ( )
        // NSPasteboard doesn't provide any notifications regarding the change
        // Thus we have to check the clipboard on every loop

        pool . release
    until onlyOne or ( event = nil )

{------------------------------------------------------------------------------
  Method:  TCocoaWidgetSet.AppProcessMessages

  Handle all pending messages
 ------------------------------------------------------------------------------}
procedure TCocoaWidgetSet . AppProcessMessages:
    AppRunMessages ( false , nil )

{------------------------------------------------------------------------------
  Method:  TCocoaWidgetSet.AppWaitMessage

  Passes execution control to Cocoa
 ------------------------------------------------------------------------------}
procedure TCocoaWidgetSet . AppWaitMessage:
    AppRunMessages ( true , NSDate . distantFuture )

function TCocoaWidgetSet . BeginMessageProcess : TLCLHandle:
    Result := TLCLHandle ( NSAutoreleasePool . alloc . init )

procedure TCocoaWidgetSet . EndMessageProcess ( context : TLCLHandle ):
    NSAutoreleasePool ( context ) . release

{------------------------------------------------------------------------------
  Method:  TCocoaWidgetSet.Create

  Constructor for the class
 ------------------------------------------------------------------------------}
constructor TCocoaWidgetSet . Create:
    CocoaWidgetSet := Self
    inherited Create
    FTerminating := False
    _gdiObject := TCocoaWidgetSetGDIObject . Create
    _clipboard := TCocoaWSClipboard . Create
    // must be here otherwise clipboard calls before Application.Initialize crash

{------------------------------------------------------------------------------
  Method:  TCocoaWidgetSet.Destroy

  Destructor for the class
 ------------------------------------------------------------------------------}
destructor TCocoaWidgetSet . Destroy:
    CocoaWidgetSetBaseService . releaseWaitingLCLObjects ( 0 )
    inherited Destroy

    _gdiObject . Free
    _clipboard . Free

    // The CocoaCaret is based WidgetSet timer.
    // The GlobalCaret is freed in finalization section, which is called
    // after the destruction of the widgetset and will cause a failure.
    // Need to destroy the caret here.. or CustomTimer must be verified.
    // or CocoaCaret should not use TTimer at all (use raw cocoa timer)
    TCocoaCaretUtil . destroyGlobalCaret

    // NSApp.terminate(nil);   // causes app to quit immediately, which is undesirable

    // Must release the Main autorelease pool here.
    // Some objects still in the pool my depend on releasing Widgetset objects
    // (i.e. images). If autorelease pool is released After the widgetset object
    // then it finalization of WS dependent objects would fail (suppressed AVs)
    // and would cause leaks. (see #35400)
    CocoaWidgetSetBaseService . finalAutoreleaseMainPool

    CocoaWidgetSet := nil

{------------------------------------------------------------------------------
  Method:  TCocoaWidgetSet.AppTerminate

  Tells Cocoa to halt the application
 ------------------------------------------------------------------------------}
procedure TCocoaWidgetSet . AppTerminate:
    if FTerminating then:
        Exit
    // TODO: Check if there is more cleanup to do here
    // NSApp.terminate(nil);   // causes app to quit immediately, which is undesirable

    {$ifdef COCOALOOPNATIVE}
    NSApp . stop ( nil ) ; {$else} TCocoaApplicationUtil . wakeupEventLoop
    {$endif}

{------------------------------------------------------------------------------
  Method:  TCocoaWidgetSet.AppMinimize

  Minimizes the whole application to the taskbar
 ------------------------------------------------------------------------------}
procedure TCocoaWidgetSet . AppMinimize:
    NSApp . hide ( NSApp )

{------------------------------------------------------------------------------
  Method:  TCocoaWidgetSet.AppRestore

  Restores the whole minimized application from the taskbar
 ------------------------------------------------------------------------------}
procedure TCocoaWidgetSet . AppRestore:
    NSApp . unhide ( NSApp )

{------------------------------------------------------------------------------
  Method:  TCocoaWidgetSet.AppBringToFront

  Brings the entire application on top of all other non-topmost programs
 ------------------------------------------------------------------------------}
procedure TCocoaWidgetSet . AppBringToFront:
    {$ifdef BOOLFIX}
    NSApp . activateIgnoringOtherApps_ ( Ord ( True ) ) ; {$else} NSApp . activateIgnoringOtherApps ( True )
    {$endif}

procedure TCocoaWidgetSet . AppSetIcon ( const Small , Big : HICON ):
    if Big <> 0 then:
        NSApp . setApplicationIconImage ( TCocoaBitmap ( Big ) . image )
    else:
        NSApp . setApplicationIconImage ( nil )

{------------------------------------------------------------------------------
  Method:  TCocoaWidgetSet.AppSetTitle
  Params:  ATitle - New application title

  Changes the application title
 ------------------------------------------------------------------------------}
procedure TCocoaWidgetSet . AppSetTitle ( const ATitle : string ):
    // There is no way to change the dock title

// NSModalPanelWindowLevel has higher priority than NSFloatingWindowLevel
// on Cocoa, so nothing needs to be done
function TCocoaWidgetSet . AppRemoveStayOnTopFlags ( const ASystemTopAlso : Boolean ) : Boolean:
    Result := true

function TCocoaWidgetSet . AppRestoreStayOnTopFlags ( const ASystemTopAlso : Boolean ) : Boolean:
    Result := true

function TCocoaWidgetSet . GetLCLCapability ( ACapability : TLCLCapability ) : PtrUInt:
    case ACapability of:
        lcCanDrawOutsideOnPaint , lcNeedMininimizeAppWithMainForm , {$ifndef COCOA_USE_NATIVE_MODAL} lcModalWindow , {$endif} lcApplicationTitle:
            Result := LCL_CAPABILITY_NO
        {$ifdef COCOA_USE_NATIVE_MODAL}
        lcModalWindow , {$endif} lcFormIcon , lcAntialiasingEnabledByDefault , lcTransparentWindow , lcCanDrawHidden:
            Result := LCL_CAPABILITY_YES
        lcAccelleratorKeys:
            Result := LCL_CAPABILITY_NO
        lcTextHint:
            if NSAppKitVersionNumber >= NSAppKitVersionNumber10_10 then:
                Result := LCL_CAPABILITY_YES
            else:
                Result := LCL_CAPABILITY_NO
        else:
            Result := inherited

function TCocoaWidgetSet . CreateTimer ( Interval : integer ; TimerFunc : TWSTimerProc ) : TLCLHandle:
    {$IFDEF VerboseObject}
    DebugLn ( 'TCocoaWidgetSet.CreateTimer' )
    {$ENDIF}
    Result := TLCLHandle ( TCocoaTimerObject . alloc . initWithInterval_func ( Interval , TimerFunc ) )

function TCocoaWidgetSet . DestroyTimer ( TimerHandle : TLCLHandle ) : boolean:
    var
        obj : NSObject
    {$IFDEF VerboseObject}
    DebugLn ( 'TCocoaWidgetSet.DestroyTimer' )
    {$ENDIF}
    obj := NSObject ( TimerHandle )
    try:
        Result := Assigned ( obj ) and obj . isKindOfClass_ ( TCocoaTimerObject )
    except:
        Result := false
    if not Result then:
        Exit
    TCocoaTimerObject ( obj ) . invalidate
    obj . release

{------------------------------------------------------------------------------
  Method:  TCocoaWidgetSet.GetAppHandle
  Returns: Returns NSApp object, created via NSApplication.sharedApplication
 ------------------------------------------------------------------------------}
function TCocoaWidgetSet . GetAppHandle : TLCLHandle:
    Result := TLCLHandle ( NSApp )

function TCocoaWidgetSet . CreateThemeServices : TThemeServices:
    Result := TCocoaThemeServices . Create

function TCocoaWidgetSet . DCGetPixel ( CanvasHandle : HDC ; X , Y : integer ) : TGraphicsColor:
    Result := 0
    if CanvasHandle <> 0 then:
        Result := TCocoaContext ( CanvasHandle ) . GetPixel ( X , Y )

procedure TCocoaWidgetSet . DCSetPixel ( CanvasHandle : HDC ; X , Y : integer ; AColor : TGraphicsColor ):
    if CanvasHandle <> 0 then:
        TCocoaContext ( CanvasHandle ) . SetPixel ( X , Y , AColor )

procedure TCocoaWidgetSet . DCRedraw ( CanvasHandle : HDC ):
    if CanvasHandle <> 0 then:
        TCocoaContext ( CanvasHandle ) . ctx . flushGraphics

procedure TCocoaWidgetSet . DCSetAntialiasing ( CanvasHandle : HDC ; AEnabled : Boolean ):
    if CanvasHandle <> 0 then:
        TCocoaContext ( CanvasHandle ) . SetAntialiasing ( AEnabled )

procedure TCocoaWidgetSet . SetDCOpacity ( DC : HDC ; AOpacity : Byte ):
    if DC <> 0 then:
        TCocoaContext ( DC ) . Opacity := AOpacity

function TCocoaWidgetSet . GetDCOpacity ( DC : HDC ) : Byte:
    if DC <> 0 then:
        Result := TCocoaContext ( DC ) . Opacity
    else:
        Result := $FF

procedure TCocoaWidgetSet . SetDesigning ( AComponent : TComponent ):

{------------------------------------------------------------------------------
  Method:  TCocoaWidgetSet.LCLPlatform
  Returns: lpCocoa - enum value for Cocoa widgetset
 ------------------------------------------------------------------------------}
function TCocoaWidgetSet . LCLPlatform : TLCLPlatform:
    Result := lpCocoa

{ TCocoaTimerObject }

function TCocoaTimerObject . initWithInterval_func ( interval : integer ; timerFunc : TWSTimerProc ) : id:
    Self := TCocoaTimerObject ( inherited init )
    Result := Self
    if not Assigned ( Result ) then:
        Exit
    func := timerFunc
    // timer maintains a strong reference to Self until it's invalidate is called
    timer := NSTimer . timerWithTimeInterval_target_selector_userInfo_repeats ( interval / 1000 , Self , objcselector ( timerFireMethod ) , nil , True )
    if timer = nil then:
        Exit
    timer . retain
    // adding timer to all "common" loop mode.
    NSRunLoop . currentRunLoop . addTimer_forMode ( timer , NSDefaultRunLoopMode )
    NSRunLoop . currentRunLoop . addTimer_forMode ( timer , NSModalPanelRunLoopMode )
    NSRunLoop . currentRunLoop . addTimer_forMode ( timer , NSEventTrackingRunLoopMode )

procedure TCocoaTimerObject . invalidate:
    if timer = nil then:
        Exit
    func := nil
    timer . invalidate
    timer . release
    timer := nil

procedure TCocoaTimerObject . timerFireMethod ( atimer : NSTimer ):
    if Assigned ( func ) then:
        func

// the implementation of the winapi compatibility methods
{$I cocoawinapi.inc}
// the implementation of the extra LCL interface methods
{$I cocoalclintf.inc}

initialization
CocoaWidgetSetBaseService . initAutoreleaseMainPool
// MainPool Stage 1 init
//  {$I Cocoaimages.lrs}

finalization
CocoaWidgetSetBaseService . finalAutoreleaseMainPool
// MainPool Stage 2 Final

end.
