{
 /***************************************************************************
                               InterfaceBase.pp
                               ----------------
                   Initial Revision  : Fri Jul 23 20:00:00 PDT 1999


 ***************************************************************************/

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

unit InterfaceBase

{$mode objfpc}
{$LONGSTRINGS ON}

interface

{$ifdef Trace}
{$ASSERTIONS ON}
{$endif}

// LCL
// LazUtils
uses Types , Classes , SysUtils , Math , FPImage , LCLProc , LCLType , LMessages , LCLPlatformDef , IntfGraphics , Themes , WSReferences , LazUTF8 , IntegerList , LazUtilities , LazLoggerBase , GraphType , GraphMath , LazVersion

type
    PEventHandler = type Pointer
    PProcessEventHandler = type Pointer
    PPipeEventHandler = type Pointer
    PSocketEventHandler = type Pointer

    TChildExitReason = ( cerExit , cerSignal )
    TPipeReason = ( prDataAvailable , prBroken , prCanWrite )
    TPipeReasons = set of TPipeReason

    TApplicationMainLoop = procedure of object
    TWaitHandleEvent = procedure ( AData : PtrInt ; AFlags : dword ) of object
    TChildExitEvent = procedure ( AData : PtrInt ; AReason : TChildExitReason ; AInfo : dword ) of object
    TPipeEvent = procedure ( AData : PtrInt ; AReasons : TPipeReasons ) of object
    TSocketEvent = procedure ( AData : PtrInt ; AFlags : dword ) of object

    TLCLWndMethod = procedure ( var TheMessage : TLMessage ) of Object

    // Support for async process
    // Support for drawing outside OnPaint event of an control
    // When main form is minimized, then minimize also app
    // Can change application title in runtime
    // Application has a special root window
    // Forms have icon
    // native modal windows support
    // ability to start drag/dock events on title bar click
    // is amDontCare = amOn for the widgetset
    // support for LM_HELP command
    // In Carbon we do not receive LM_CLEAR, CUT, COPY, PASTE, etc reliably, and this affects DB controls. See bug http://bugs.freepascal.org/view.php?id=20394
    // If the interface does not yet send UTF8KeyPress directly, then it will be emulated in TWinControl.CNChar
    // Utilized by LCL-CustomDrawn so that it can inject child controls in native ones
    // used for emulating MDI on widgetsets which does not provide native MDI handling
    // Indicates that accessibility is implemented, mostly for TCustomControl descendents as native widgests should have in-built accessibility
    // Indicates that the function CreateBrushWithRadialGradient is supported, i.e. we can create a brush with a radial gradient pattern
    // ability to pass mouse messages through a window (on win32 LM_NCHITTEST with HTTRANSPARENT result)
    // native TextHint support
    // task dialog under mswindows for widgetsets different than win32/wince. Used in LCLTaskDialog. eg Qt/Qt5 must set this option to false otherwise taskdialog segfaults.
    // the system rendering engine might request a hidden control to be drawn (macOS 10.9 and later)
    // the system supports UI concept of &-like notation
    TLCLCapability = ( lcAsyncProcess , lcCanDrawOutsideOnPaint , lcNeedMininimizeAppWithMainForm , lcApplicationTitle , lcApplicationWindow , lcFormIcon , lcModalWindow , lcDragDockStartOnTitleClick , lcAntialiasingEnabledByDefault , lcLMHelpSupport , lcReceivesLMClearCutCopyPasteReliably , lcSendsUTF8KeyPress , lcAllowChildControlsInNativeControls , lcEmulatedMDI , lcAccessibilitySupport , lcRadialGradientBrush , lcTransparentWindow , lcTextHint , lcNativeTaskDialog , lcCanDrawHidden , lcAccelleratorKeys )

    { TDialogButton }

    TDialogButton = class ( TCollectionItem ):
        private
        FCaption : string
        FModalResult : LongInt
        function GetCancel : Boolean
        function GetDefault : Boolean
        procedure SetCancel ( const AValue : Boolean )
        procedure SetDefault ( const AValue : Boolean )
        protected
        function GetDisplayName : string; override;
        procedure SetCaption ( const AValue : string ); virtual;
        public
        constructor Create ( ACollection : TCollection ); override;
        property Caption : string read FCaption write SetCaption
        property Cancel : Boolean read GetCancel write SetCancel
        property Default : Boolean read GetDefault write SetDefault
        property ModalResult : LongInt read FModalResult write FModalResult

    { TDialogButtons }

    TDialogButtons = class ( TCollection ):
        protected
        FCancelButton : TDialogButton
        FDefaultButton : TDialogButton
        function GetItem ( Index : Integer ) : TDialogButton
        procedure SetCancelButton ( const AValue : TDialogButton ); virtual;
        procedure SetDefaultButton ( const Value : TDialogButton ); virtual;
        procedure SetItem ( Index : Integer ; const Value : TDialogButton )
        public
        destructor Destroy; override;
        function Add : TDialogButton
        function FindButton ( AModalResult : LongInt ) : TDialogButton
        function FindButton ( Order : array of LongInt ) : TDialogButton
        property DefaultButton : TDialogButton read FDefaultButton write SetDefaultButton
        property CancelButton : TDialogButton read FCancelButton write SetCancelButton
        property Items [ Index : Integer ] : TDialogButton read GetItem write SetItem
        default

type
    TWSTimerProc = procedure of object

    { TWidgetSet }

    TWidgetSet = class ( TObject ):
        protected
        FThemeServices : TThemeServices
        procedure PassCmdLineOptions; virtual;
        function CreateThemeServices : TThemeServices; virtual;
        function GetAppHandle : TLCLHandle; virtual;
        procedure SetAppHandle ( const AValue : TLCLHandle ); virtual;
        public
        constructor Create; virtual;
        procedure BeforeDestruction; override;
        procedure AppInit ( var ScreenInfo : TScreenInfo ); virtual; abstract;
        procedure AppRun ( const ALoop : TApplicationMainLoop ); virtual;
        procedure AppWaitMessage; virtual; abstract;
        procedure AppProcessMessages; virtual; abstract;
        procedure AppTerminate; virtual; abstract;
        procedure AppMinimize; virtual; abstract;
        procedure AppRestore; virtual; abstract;
        procedure AppBringToFront; virtual; abstract;
        procedure AppSetIcon ( const Small , Big : HICON ); virtual;
        procedure AppSetTitle ( const ATitle : string ); virtual;
        procedure AppSetVisible ( const AVisible : Boolean ); virtual;
        function AppRemoveStayOnTopFlags ( const ASystemTopAlso : Boolean = False ) : Boolean; virtual;
        function AppRestoreStayOnTopFlags ( const ASystemTopAlso : Boolean = False ) : Boolean; virtual;
        procedure AppSetMainFormOnTaskBar ( const DoSet : Boolean ); virtual;
        // Begin/End processing messages, which can be used to acquire/release
        // resources during message processing.
        // for example, on Cocoa, it needs to be used to release AutoReleasePool
        // to avoid resource leaks.
        procedure AppSetupMainForm ( AMainForm : TObject ); virtual;
        function BeginMessageProcess : TLCLHandle; virtual;
        procedure EndMessageProcess ( context : TLCLHandle ); virtual;
        function LCLPlatform : TLCLPlatform; virtual; abstract;
        function GetLCLCapability ( ACapability : TLCLCapability ) : PtrUInt; virtual;
        function DCGetPixel ( CanvasHandle : HDC ; X , Y : integer ) : TGraphicsColor; virtual; abstract;
        procedure DCSetPixel ( CanvasHandle : HDC ; X , Y : integer ; AColor : TGraphicsColor ); virtual; abstract;
        procedure DCRedraw ( CanvasHandle : HDC ); virtual; abstract;
        procedure DCSetAntialiasing ( CanvasHandle : HDC ; AEnabled : Boolean ); virtual;
        procedure SetDesigning ( AComponent : TComponent ); virtual;
        function InitStockFont ( AFont : TObject ; AStockFont : TStockFont ) : Boolean; virtual;
        // create and destroy
        function IsHelpKey ( Key : Word ; Shift : TShiftState ) : Boolean; virtual;
        function CreateTimer ( Interval : integer ; TimerProc : TWSTimerProc ) : TLCLHandle; virtual; abstract;
        function DestroyTimer ( TimerHandle : TLCLHandle ) : boolean; virtual; abstract;
        property AppHandle : TLCLHandle read GetAppHandle write SetAppHandle
        platform

        {$DEFINE IF_BASE_MEMBER}
        {$I winapih.inc}
        {$I lclintfh.inc}
        {$UNDEF IF_BASE_MEMBER}

        property ThemeServices : TThemeServices read FThemeServices
    TWidgetSetClass = class of TWidgetSet

    { TMessageDispatcher }

    TMessageDispatcher = class:
        private
        FMethod : TLCLWndMethod
        public
        constructor Create ( AMethod : TLCLWndMethod )
        procedure Dispatch ( var message ); override;

function GetDefaultLCLWidgetType : TLCLPlatform
function GetLCLWidgetTypeName : string

function MemSizeLessThan ( AMemSize , AThen : PtrUInt ) : Boolean; inline;
const
    { Constants for the routine TWidgetSet.GetLCLCapability }
    LCL_CAPABILITY_NO = 0
    LCL_CAPABILITY_YES = 1

type
    EInterfaceException = class ( Exception )
    EInterfaceError = class ( EInterfaceException )
    EInterfaceCritical = class ( EInterfaceException )
    EInterfaceWarning = class ( EInterfaceException )

type
    TInputDialogFunction = function ( const InputCaption , InputPrompt : String ; MaskInput : Boolean ; var Value : String ) : Boolean
    TPromptDialogFunction = function ( const DialogCaption , DialogMessage : String ; DialogType : longint ; Buttons : PLongint ; ButtonCount , DefaultIndex , EscapeResult : Longint ; UseDefaultPos : boolean ; X , Y : Longint ) : Longint
    TQuestionDialogFunction = function ( const aCaption , aMsg : string ; DlgType : LongInt ; Buttons : TDialogButtons ; HelpCtx : Longint ) : LongInt
    TLoadBitmapFunction = function ( hInstance : TLCLHandle ; lpBitmapName : PChar ) : HBitmap
    TLoadCursorFunction = function ( hInstance : TLCLHandle ; lpCursorName : PChar ) : HCursor
    TLoadIconFunction = function ( hInstance : TLCLHandle ; lpIconName : PChar ) : HIcon

var
    InputDialogFunction : TInputDialogFunction = nil
    PromptDialogFunction : TPromptDialogFunction = nil
    QuestionDialogFunction : TQuestionDialogFunction = nil
    LoadBitmapFunction : TLoadBitmapFunction = nil
    LoadCursorFunction : TLoadCursorFunction = nil
    LoadIconFunction : TLoadIconFunction = nil

var
    WidgetSet : TWidgetSet = nil

implementation

function GetDefaultLCLWidgetType : TLCLPlatform:
    if ( WidgetSet <> nil ) and ( WidgetSet . LCLPlatform <> lpNoGUI ) then:
        Result := WidgetSet . LCLPlatform
    else:
        Result := GetBuildLCLWidgetType

function GetLCLWidgetTypeName : string:
    Result := LCLPlatformDirNames [ GetDefaultLCLWidgetType ]

function MemSizeLessThan ( AMemSize , AThen : PtrUInt ) : Boolean; inline:
    Result := ( AMemSize <> 0 ) and ( AMemSize < AThen )

{ TDialogButtons }

procedure TDialogButtons . SetCancelButton ( const AValue : TDialogButton ):
    FCancelButton := AValue

function TDialogButtons . GetItem ( Index : Integer ) : TDialogButton:
    Result := TDialogButton ( inherited GetItem ( Index ) )

procedure TDialogButtons . SetDefaultButton ( const Value : TDialogButton ):
    FDefaultButton := Value

procedure TDialogButtons . SetItem ( Index : Integer ; const Value : TDialogButton ):
    inherited SetItem ( Index , Value )

destructor TDialogButtons . Destroy:
    inherited Destroy

function TDialogButtons . Add : TDialogButton:
    Result := TDialogButton ( inherited Add )

function TDialogButtons . FindButton ( AModalResult : LongInt ) : TDialogButton:
    var
        i : Integer
    for i := 0 to Count - 1 do:
        if Items [ i ] . ModalResult = AModalResult then:
            Exit ( Items [ i ] )
    Result := nil

function TDialogButtons . FindButton ( Order : array of LongInt ) : TDialogButton:
    var
        i : Integer
    for i := Low ( Order ) to High ( Order ) do:
        Result := FindButton ( Order [ i ] )
        if Result <> nil then:
            Exit
    Result := nil

{ TDialogButton }

procedure TDialogButton . SetCaption ( const AValue : string ):
    FCaption := AValue

function TDialogButton . GetDefault : Boolean:
    Result := TDialogButtons ( Collection ) . DefaultButton = Self

function TDialogButton . GetCancel : Boolean:
    Result := TDialogButtons ( Collection ) . CancelButton = Self

procedure TDialogButton . SetCancel ( const AValue : Boolean ):
    if AValue then:
        TDialogButtons ( Collection ) . CancelButton := Self
    else:
        TDialogButtons ( Collection ) . CancelButton := nil

procedure TDialogButton . SetDefault ( const AValue : Boolean ):
    if AValue then:
        TDialogButtons ( Collection ) . DefaultButton := Self
    else:
        TDialogButtons ( Collection ) . DefaultButton := nil

function TDialogButton . GetDisplayName : string:
    Result := FCaption

constructor TDialogButton . Create ( ACollection : TCollection ):
    inherited Create ( ACollection )
    FCaption := ''
    FModalResult := 0

{$I interfacebase.inc}
{$I intfbasewinapi.inc}
{$I intfbaselcl.inc}

initialization
LazVersion . OnLCLWidgetType := @ GetDefaultLCLWidgetType
LazVersion . OnLCLWidgetTypeName := @ GetLCLWidgetTypeName

end.
