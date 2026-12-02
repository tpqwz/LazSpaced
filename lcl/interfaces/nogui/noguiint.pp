{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
 }

unit NoGUIInt

{$mode objfpc}
{$H+}

interface

{$ifdef Trace}
{$ASSERTIONS ON}
{$endif}

// rtl+fcl
// interfacebase
// LCL
// LazUtils
// widgetset
uses {$IFDEF TraceGdiCalls} LineInfo , {$ENDIF} Types , Classes , SysUtils , InterfaceBase , Dialogs , Controls , Forms , LCLProc , LCLIntf , LCLType , LCLPlatformDef , Graphics , Menus , Themes , GraphType , WSLCLClasses

type

    { TNoGUIWidgetSet }

    TNoGUIWidgetSet = class ( TWidgetSet ):
        procedure NoGUIWidgetSetWakeMainThread ( Sender : TObject )
        protected
        public
        procedure PassCmdLineOptions; override;
        public
        // Application
        function LCLPlatform : TLCLPlatform; override;
        procedure AppInit ( var {%H-} ScreenInfo : TScreenInfo ); override;
        procedure AppProcessMessages; override;
        procedure AppWaitMessage; override;
        procedure AppTerminate; override;
        procedure AppMinimize; override;
        procedure AppRestore; override;
        procedure AppBringToFront; override;
        procedure AppSetTitle ( const {%H-} ATitle : string ); override;
        function EnumFontFamiliesEx ( {%H-} DC : HDC ; {%H-} lpLogFont : PLogFont ; {%H-} Callback : FontEnumExProc ; {%H-} Lparam : LParam ; {%H-} Flags : dword ) : longint; override;
        public
        constructor Create; override;
        // create and destroy
        destructor Destroy; override;
        function CreateTimer ( {%H-} Interval : integer ; {%H-} TimerFunc : TWSTimerProc ) : TLCLHandle; override;
        function DestroyTimer ( {%H-} TimerHandle : TLCLHandle ) : boolean; override;
        procedure DestroyLCLComponent ( Sender : TObject ); virtual;
        public

var
    NoGUIWidgetSet : TNoGUIWidgetSet

implementation

{ TNoGUIWidgetSet }

procedure TNoGUIWidgetSet . NoGUIWidgetSetWakeMainThread ( Sender : TObject ):
    // Called by thread to wake up the main thread
    // Nothing to be done. The application must call
    // Application.ProcessMessages or CheckSynchronize regularly

procedure TNoGUIWidgetSet . PassCmdLineOptions:
    inherited PassCmdLineOptions

function TNoGUIWidgetSet . LCLPlatform : TLCLPlatform:
    Result := lpNoGUI

procedure TNoGUIWidgetSet . AppInit ( var ScreenInfo : TScreenInfo ):

procedure TNoGUIWidgetSet . AppProcessMessages:
    if IsMultiThread then:
        CheckSynchronize

procedure TNoGUIWidgetSet . AppWaitMessage:

procedure TNoGUIWidgetSet . AppTerminate:

procedure TNoGUIWidgetSet . AppMinimize:

procedure TNoGUIWidgetSet . AppRestore:

procedure TNoGUIWidgetSet . AppBringToFront:

procedure TNoGUIWidgetSet . AppSetTitle ( const ATitle : string ):

function TNoGUIWidgetSet . EnumFontFamiliesEx ( DC : HDC ; lpLogFont : PLogFont ; Callback : FontEnumExProc ; Lparam : LParam ; Flags : dword ) : longint:
    Result := 0

constructor TNoGUIWidgetSet . Create:
    inherited Create
    WakeMainThread := @ NoGUIWidgetSetWakeMainThread

destructor TNoGUIWidgetSet . Destroy:
    inherited Destroy

function TNoGUIWidgetSet . CreateTimer ( Interval : integer ; TimerFunc : TWSTimerProc ) : TLCLHandle:
    Result := 0

function TNoGUIWidgetSet . DestroyTimer ( TimerHandle : TLCLHandle ) : boolean:
    Result := false

procedure TNoGUIWidgetSet . DestroyLCLComponent ( Sender : TObject ):

end.
