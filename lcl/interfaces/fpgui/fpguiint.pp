{
 /*************************************************************************** 
                         FpGui.pp  -  FpGuiInterface Object

 ***************************************************************************/
 
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

unit fpguiint

{$mode objfpc}
{$H+}

interface

{$ifdef Trace}
{$ASSERTIONS ON}
{$endif}

// FCL
// LCL
// LazUtils
// Bindings
// fpg_stylemanager, fpg_style_win8,
// Widgetset
uses Classes , Types , SysUtils , Math , LCLPlatformDef , InterfaceBase , LCLProc , LCLType , LMessages , Controls , ExtCtrls , Forms , Dialogs , StdCtrls , Comctrls , LCLIntf , Themes , GraphType , fpg_main , fpg_form , fpguiproc , fpg_base , fpg_dialogs , fpguicrosshelpers , FPGUIWSPrivate , fpguiobjects , fpguithemes

type

    { TFpGuiWidgetSet }

    TFpGuiWidgetSet = Class ( TWidgetSet ):
        private
        protected
        function CreateThemeServices : TThemeServices; override;
        public
        // Application
        procedure AppInit ( var ScreenInfo : TScreenInfo ); override;
        procedure AppRun ( const ALoop : TApplicationMainLoop ); override;
        procedure AppWaitMessage; override;
        procedure AppProcessMessages; override;
        procedure AppTerminate; override;
        procedure AppMinimize; override;
        procedure AppRestore; override;
        //    procedure AppSetTitle(const ATitle: string); override;
        procedure AppBringToFront; override;
        function LCLPlatform : TLCLPlatform; override;
        public
        constructor Create; override;
        //Graphic procedures
        destructor Destroy; override;
        function DrawFrameControl ( DC : HDC ; const Rect : TRect ; uType , uState : Cardinal ) : Boolean; override;
        function DCGetPixel ( CanvasHandle : HDC ; X , Y : integer ) : TGraphicsColor; override;
        procedure DCSetPixel ( CanvasHandle : HDC ; X , Y : integer ; AColor : TGraphicsColor ); override;
        procedure DCRedraw ( CanvasHandle : HDC ); override;
        //Critical sections... Are really needed ?
        procedure SetDesigning ( AComponent : TComponent ); override;
        procedure InitializeCriticalSection ( var CritSection : TCriticalSection ); override;
        procedure DeleteCriticalSection ( var CritSection : TCriticalSection ); override;
        procedure EnterCriticalSection ( var CritSection : TCriticalSection ); override;
        // create and destroy
        procedure LeaveCriticalSection ( var CritSection : TCriticalSection ); override;
        function CreateTimer ( Interval : integer ; TimerFunc : TWSTimerProc ) : TLCLHandle; override;
        // device contexts
        function DestroyTimer ( TimerHandle : TLCLHandle ) : boolean; override;
        function IsValidDC ( const DC : HDC ) : Boolean; virtual;
        function IsValidGDIObject ( const GDIObject : HGDIOBJ ) : Boolean; virtual;
        public
        {$I fpguiwinapih.inc}
        {$I fpguilclintfh.inc}

var
    FpGuiWidgetSet : TFpGuiWidgetSet

implementation

// todo: remove unneeded here and move RegisterWSXXX to FpGuiWSFactory unit
////////////////////////////////////////////////////
uses FpGuiWSFactory , FpGuiWSButtons , FpGuiWSControls , FpGuiWSExtCtrls , FpGuiWSForms , FpGuiWSMenus , FpGuiWSStdCtrls , FpGuiWSComCtrls , Graphics , buttons , Menus

{$I fpguiobject.inc}
{$I fpguiwinapi.inc}
{$I fpguilclintf.inc}
{.$I fpguicallback.inc}

initialization

finalization

end.
