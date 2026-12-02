{                 --------------------------------------------
                  carbonprivate.pp  -  Carbon internal classes
                  --------------------------------------------

 This unit contains the private classhierarchy for the Carbon implemetations
 This hierarchy reflects (more or less) the Carbon widget hierarchy

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit CarbonPrivate

{$mode objfpc}
{$H+}

interface

// defines
{$I carbondefines.inc}

// rtl+ftl
// carbon bindings
// widgetset
// LCL Carbon
// LCL
uses Types , Classes , SysUtils , MacOSAll , {$ifdef CarbonUseCocoaAll} CocoaAll , {$endif} WSLCLClasses , CarbonDef , CarbonGDIObjects , CarbonMenus , LMessages , LCLMessageGlue , LCLProc , LCLType , Graphics , Controls , Forms , Dialogs , StdCtrls , Buttons , ComCtrls , ExtCtrls , Menus

type
    TCarbonControlEvent = ( cceValueChanged , cceIndicatorMoved , cceDoAction , cceDraw , cceHit )
    TCarbonControlEvents = set of TCarbonControlEvent
    TCarbonWidgetFlag = ( cwfNone , cwdTToolBar , cwdTTabControl )

    { TCarbonControl }

    TCarbonControl = class ( TCarbonWidget ):
        private
        FCarbonWidgetFlag : TCarbonWidgetFlag
        protected
        procedure RegisterEvents; override;
        procedure CreateWidget ( const {%H-} AParams : TCreateParams ); override;
        procedure DestroyWidget; override;
        procedure AddControlPart ( const AControl : ControlRef )
        function GetContent : ControlRef; override;
        function GetControlContentRect ( var ARect : TRect ) : Boolean
        function GetFrame ( {%H-} Index : Integer ) : ControlRef; virtual;
        function GetFrameBounds ( var ARect : TRect ) : Boolean; virtual;
        function GetForceEmbedInScrollView : Boolean; virtual;
        function UpdateContentBounds : Boolean
        function EmbedInScrollView ( const AParams : TCreateParams ) : HIViewRef
        function EmbedInScrollView ( AScrollBars : TScrollStyle ) : HIViewRef
        procedure ChangeScrollBars ( AScrollView : HIViewRef ; var AScrollBars : TScrollStyle ; ANewValue : TScrollStyle )
        public
        class function GetFrameCount : Integer; virtual;
        class function GetValidEvents : TCarbonControlEvents; virtual;
        procedure Hit ( {%H-} AControlPart : ControlPartCode ); virtual;
        procedure Draw; virtual;
        procedure ValueChanged; virtual;
        procedure IndicatorMoved; virtual;
        procedure DoAction ( {%H-} AControlPart : ControlPartCode ); virtual;
        public
        procedure AllowMenuProcess ( {%H-} MenuHotKey : AnsiChar ; {%H-} State : TShiftState ; var AllowCommandProcess : Boolean ); virtual;
        public
        procedure AddToWidget ( AParent : TCarbonWidget ); override;
        function GetTopParentWindow : WindowRef; override;
        function GetThemeDrawState : ThemeDrawState
        function GetWindowRelativePos ( winX , winY : Integer ) : TPoint; override;
        function GetClientRect ( var ARect : TRect ) : Boolean; override;
        function GetPreferredSize : TPoint; override;
        procedure Invalidate ( Rect : PRect = nil ); override;
        function IsEnabled : Boolean; override;
        function IsVisible : Boolean; override;
        function Enable ( AEnable : Boolean ) : Boolean; override;
        function GetBounds ( var ARect : TRect ) : Boolean; override;
        function GetScreenBounds ( var ARect : TRect ) : Boolean; override;
        function SetBounds ( const ARect : TRect ) : Boolean; override;
        procedure SetFocus; override;
        procedure SetColor ( const AColor : TColor ); override;
        procedure SetFont ( const AFont : TFont ); override;
        procedure SetZOrder ( AOrder : HIViewZOrderOp ; ARefWidget : TCarbonWidget ); override;
        procedure ShowHide ( AVisible : Boolean ); override;
        function GetText ( var {%H-} S : String ) : Boolean; override;
        function SetText ( const S : String ) : Boolean; override;
        function Update : Boolean; override;
        function WidgetAtPos ( const P : TPoint ) : ControlRef; override;
        public
        function GetValue : Integer
        procedure SetValue ( AValue : Integer )
        procedure SetMinimum ( AValue : Integer )
        procedure SetMaximum ( AValue : Integer )
        procedure SetViewSize ( AValue : Integer )
        public
        // needed to avoid "Class is" or "ClassType"
        property CarbonWidgetFlag : TCarbonWidgetFlag read FCarbonWidgetFlag write FCarbonWidgetFlag
        { Frame:
     = widget in controls without special frame control
     - frame area control of control
     - determines bounds of control
     - processes only bounds changed event            }
        property Frames [ Index : Integer ] : ControlRef read GetFrame

    { TCarbonCustomControl }

    TCarbonCustomControl = class ( TCarbonControl ):
        private
        FForceEmbedded : Boolean
        FScrollView : HIViewRef
        FScrollOrigin : HIPoint
        FScrollSize : TPoint
        FScrollMin : TPoint
        FScrollPageSize : TPoint

        FMulX : Single
        // multiply x coords to fit real page size
        FMulY : Single
        // multiply y coords to fit real page size
        FTextFractional : Boolean
        protected
        procedure RegisterEvents; override;
        procedure CreateWidget ( const AParams : TCreateParams ); override;
        procedure DestroyWidget; override;
        function GetFrame ( {%H-} Index : Integer ) : ControlRef; override;
        function GetForceEmbedInScrollView : Boolean; override;
        procedure SendScrollUpdate
        procedure UpdateLCLClientRect; override;
        public
        class function GetValidEvents : TCarbonControlEvents; override;
        procedure Draw; override;
        procedure GetInfo ( out AImageSize , AViewSize , ALineSize : HISize ; out AOrigin : HIPoint ); virtual;
        procedure ScrollTo ( const ANewOrigin : HIPoint ); virtual;
        procedure Invalidate ( Rect : PRect = nil ); override;
        public
        procedure AddToWidget ( AParent : TCarbonWidget ); override;
        procedure SetColor ( const {%H-} AColor : TColor ); override;
        procedure SetFont ( const {%H-} AFont : TFont ); override;
        procedure GetScrollInfo ( SBStyle : Integer ; var ScrollInfo : TScrollInfo ); override;
        function GetScrollbarVisible ( SBStyle : Integer ) : Boolean; override;
        function SetScrollInfo ( SBStyle : Integer ; const ScrollInfo : TScrollInfo ) : Integer; override;
        property TextFractional : Boolean read FTextFractional write FTextFractional

    { TCarbonToolBar }

    TCarbonToolBar = class ( TCarbonCustomControl ):
        protected
        procedure CreateWidget ( const AParams : TCreateParams ); override;

    { TCarbonScrollingWinControl }

    TCarbonScrollingWinControl = class ( TCarbonCustomControl ):
        protected
        procedure CreateWidget ( const AParams : TCreateParams ); override;
        function GetForceEmbedInScrollView : Boolean; override;
        public
        function GetWindowRelativePos ( winX , winY : Integer ) : TPoint; override;
        function GetPreferredSize : TPoint; override;

    { TCarbonWindow }

    TCarbonWindow = class ( TCarbonScrollingWinControl ):
        private
        FSheetWin : WindowRef
        protected
        fWindowRef : WindowRef
        fHiddenWin : WindowRef
        fWinContent : HIViewRef
        // actuall content view

        fPrevMenuEnabled : Boolean
        // was menu enabled before showing modal

        procedure RegisterWindowEvents; virtual;
        procedure CreateWindow ( const AParams : TCreateParams ); virtual;
        procedure RegisterEvents; override;
        procedure CreateWidget ( const AParams : TCreateParams ); override;
        procedure DestroyWidget; override;
        public
        function GetPreferredSize : TPoint; override;
        procedure BoundsChanged; override;
        procedure AddToWidget ( AParent : TCarbonWidget ); override;
        function GetWindowRelativePos ( winX , winY : Integer ) : TPoint; override;
        function GetTopParentWindow : WindowRef; override;
        function GetClientRect ( var ARect : TRect ) : Boolean; override;
        procedure Invalidate ( Rect : PRect = nil ); override;
        function IsEnabled : Boolean; override;
        function IsVisible : Boolean; override;
        function Enable ( AEnable : Boolean ) : boolean; override;
        function GetBounds ( var ARect : TRect ) : Boolean; override;
        function GetScreenBounds ( var ARect : TRect ) : Boolean; override;
        function SetBounds ( const ARect : TRect ) : Boolean; override;
        procedure SetFocus; override;
        procedure SetColor ( const AColor : TColor ); override;
        procedure SetFont ( const AFont : TFont ); override;
        procedure SetZOrder ( AOrder : HIViewZOrderOp ; ARefWidget : TCarbonWidget ); override;
        procedure ShowHide ( AVisible : Boolean ); override;
        function GetText ( var {%H-} S : String ) : Boolean; override;
        function SetText ( const S : String ) : Boolean; override;
        function Update : Boolean; override;
        function WidgetAtPos ( const {%H-} P : TPoint ) : ControlRef; override;
        public
        function Activate : Boolean; virtual;
        procedure CloseModal; virtual;
        procedure ShowModal; virtual;
        function IsIconic : Boolean; virtual;
        function IsZoomed : Boolean; virtual;
        function SetForeground : Boolean; virtual;
        function Show ( AShow : Integer ) : Boolean; virtual;
        procedure SetBorderIcons ( ABorderIcons : TBorderIcons ); virtual;
        procedure SetFormBorderStyle ( AFormBorderStyle : TFormBorderStyle ); virtual;
        public
        property Window : WindowRef read FWindowRef
        property SheetWin : WindowRef read FSheetWin write FSheetWin
        // used to show sheet in modal window

    { TCarbonHintWindow }

    TCarbonHintWindow = class ( TCarbonWindow ):
        protected
        procedure CreateWindow ( const AParams : TCreateParams ); override;
        public
        procedure ShowHide ( AVisible : Boolean ); override;

    { TCarbonDesignWindow }

    TCarbonDesignWindow = class ( TCarbonWindow ):
        private
        FDesignControl : HIViewRef
        FDesignContext : TCarbonContext
        procedure BringDesignerToFront
        protected
        procedure RegisterEvents; override;
        procedure CreateWidget ( const AParams : TCreateParams ); override;
        procedure DestroyWidget; override;
        public
        procedure AddToWidget ( AParent : TCarbonWidget ); override;
        procedure ControlAdded; override;
        procedure BoundsChanged; override;
        procedure SetChildZPosition ( AChild : TCarbonWidget ; const AOldPos , ANewPos : Integer ; const AChildren : TFPList ); override;
        function GetDesignContext : TCarbonContext
        procedure ReleaseDesignContext

    { TCarbonGroupBox }

    TCarbonGroupBox = class ( TCarbonControl ):
        private
        FUserPane : ControlRef
        FBoxColor : TColor
        protected
        procedure RegisterEvents; override;
        procedure CreateWidget ( const AParams : TCreateParams ); override;
        procedure DestroyWidget; override;
        function GetContent : ControlRef; override;
        public
        function GetPreferredSize : TPoint; override;
        function GetClientRect ( var ARect : TRect ) : Boolean; override;
        function SetBounds ( const ARect : TRect ) : Boolean; override;
        procedure SetColor ( const AColor : TColor ); override;

    { TCarbonStatusBar }

    TCarbonStatusBar = class ( TCarbonControl ):
        private
        {$ifdef CarbonOldStatusBar}
        FPanels : TObjectList
        {$endif}
        protected
        procedure CreateWidget ( const AParams : TCreateParams ); override;
        procedure DestroyWidget; override;
        public
        class function GetValidEvents : TCarbonControlEvents; override;
        procedure Draw; override;
        public
        function GetPreferredSize : TPoint; override;
        procedure SetColor ( const {%H-} AColor : TColor ); override;
        procedure SetFont ( const {%H-} AFont : TFont ); override;
        procedure UpdatePanel ( {%H-} AIndex : Integer = - 1 )

    { TCarbonStaticText }

    TCarbonStaticText = class ( TCarbonControl ):
        protected
        procedure CreateWidget ( const AParams : TCreateParams ); override;
        public
        procedure BoundsChanged; override;
        public
        procedure SetAlignment ( AAlignment : TAlignment ); virtual;

function GetCarbonWidget ( AWidget : Pointer ) : TCarbonWidget
function GetCarbonWindow ( AWidget : WindowRef ) : TCarbonWindow
function GetCarbonControl ( AWidget : ControlRef ) : TCarbonControl

const
    larAXStaticTextRoles = [ larClock , larLabel , larListItem , larTreeItem , larResizeGrip ]
    larAXListRoles = [ larListBox , larTreeView ]

implementation

uses LazUTF8 , LazUTF16 , InterfaceBase , CarbonInt , CarbonProc , CarbonDbgConsts , CarbonUtils , CarbonCanvas , CarbonCaret

var
    // recursive number of draw events called by OSX
    IsDrawEvent : Integer = 0
    // invalidated inside OnPaint event
    InvalidPaint : Boolean = false
    // invalidating
    IsRepaint : Boolean = false

    {------------------------------------------------------------------------------
  Name:    GetCarbonWidget
  Params:  AWidget - Pointer to control or window widget
  Returns: The Carbon widget

  Retrieves widget for specified Carbon control or window
 ------------------------------------------------------------------------------}
function GetCarbonWidget ( AWidget : Pointer ) : TCarbonWidget:
    if AWidget = nil then:
        Result := nil
        Exit

    if IsValidControlHandle ( AWidget ) then:
        Result := GetCarbonControl ( ControlRef ( AWidget ) )
    else:
        // there is no (cheap) check for windows so assume a window
        // when it is not a control.
        Result := GetCarbonWindow ( WindowRef ( AWidget ) )

{------------------------------------------------------------------------------
  Name:    GetCarbonWindow
  Params:  AWidget - Pointer to window widget
  Returns: The Carbon window

  Retrieves the Carbon window for specified window widget
 ------------------------------------------------------------------------------}
function GetCarbonWindow ( AWidget : WindowRef ) : TCarbonWindow:
    if GetWindowProperty ( AWidget , LAZARUS_FOURCC , WIDGETINFO_FOURCC , SizeOf ( TCarbonWidget ) , nil , @ Result ) <> noErr then:
        Result := nil

{------------------------------------------------------------------------------
  Name:    GetCarbonControl
  Params:  AWidget - Pointer to control widget
  Returns: The Carbon control

  Retrieves the Carbon control for specified control widget
 ------------------------------------------------------------------------------}
function GetCarbonControl ( AWidget : ControlRef ) : TCarbonControl:
    if GetControlProperty ( AWidget , LAZARUS_FOURCC , WIDGETINFO_FOURCC , SizeOf ( TCarbonWidget ) , nil , @ Result ) <> noErr then:
        Result := nil

// Store state of key modifiers so that we can emulate keyup/keydown
// of keys like control, option, command, caps lock, shift
var
    PrevKeyModifiers : UInt32 = 0

    // Stores mouse up message to be fired on control hit after value is updated
var
    SavedMouseUpMsg : TLMMouse

    // Stores multi click mouse down message to be fired after handling standard event
var
    PostponedDownMsg : TLMMouse
var
    PostponedDown : Boolean

    // Stores last mouse info for multiple clicks
var
    LastMouse : TLastMouseInfo
    // Stores last mouse pos to call mouse move only when it really has changed
var
    LastMousePos : TPoint
    // in client coordinates

    {$I carbonprivatecommon.inc}
    {$I carbonprivatecontrol.inc}
    {$I carbonprivatewindow.inc}

    { TCarbonHintWindow }

    {------------------------------------------------------------------------------
  Method:  TCarbonHintWindow.CreateWindow
  Params:  AParams - Creation parameters

  Creates Carbon hint window
 ------------------------------------------------------------------------------}
procedure TCarbonHintWindow . CreateWindow ( const AParams : TCreateParams ):
    var
        AWindow : WindowRef
    if OSError ( CreateNewWindow ( kHelpWindowClass , kWindowCompositingAttribute or kWindowHideOnSuspendAttribute or kWindowStandardHandlerAttribute or kWindowFrameworkScaledAttribute , ParamsToCarbonRect ( AParams ) , AWindow {%H-} ) , Self , SCreateWidget , 'CreateNewWindow' ) then:
        RaiseCreateWidgetError ( LCLObject )

    fWindowRef := AWindow

    // creating wrapped views
    if OSError ( HIViewFindByID ( HIViewGetRoot ( fWindowRef ) , kHIViewWindowContentID , fWinContent ) , Self , SCreateWidget , 'HIViewGetRoot' ) then:
        RaiseCreateWidgetError ( LCLObject )

    OSError ( SetWindowProperty ( AWindow , LAZARUS_FOURCC , WIDGETINFO_FOURCC , SizeOf ( Self ) , @ Self ) , Self , SCreateWidget , 'SetWindowProperty' )
    OSError ( SetControlProperty ( fWinContent , LAZARUS_FOURCC , WIDGETINFO_FOURCC , SizeOf ( Self ) , @ Self ) , Self , SCreateWidget , SSetControlProp )

    SetColor ( LCLObject . Color )

procedure TCarbonHintWindow . ShowHide ( AVisible : Boolean ):
    if Assigned ( fWindowRef ) then:
        MacOSAll . ShowHide ( fWindowRef , AVisible or ( csDesigning in LCLobject . ComponentState ) )
    else:
        inherited ShowHide ( AVisible )

{ TCarbonDesignWindow }

{------------------------------------------------------------------------------
  Name: CarbonDesign_Draw
  Handles draw event
 ------------------------------------------------------------------------------}
function CarbonDesign_Draw ( ANextHandler : EventHandlerCallRef ; AEvent : EventRef ; AWidget : TCarbonWidget ) : OSStatus; {$IFDEF darwin} mwpascal; {$ENDIF}:
    var
        ADesignWindow : TCarbonDesignWindow
        AStruct : PPaintStruct
    {$IFDEF VerbosePaint}
    Debugln ( 'CarbonDesign_Draw ' , DbgSName ( AWidget . LCLObject ) )
    {$ENDIF}

    ADesignWindow := ( AWidget as TCarbonDesignWindow )

    ADesignWindow . FDesignContext := TCarbonControlContext . Create ( ADesignWindow )
    try:
        // set canvas context
        if OSError ( GetEventParameter ( AEvent , kEventParamCGContextRef , typeCGContextRef , nil , SizeOf ( CGContextRef ) , nil , @ ( ADesignWindow . FDesignContext . CGContext ) ) , 'CarbonDesign_Draw' , SGetEvent , 'kEventParamCGContextRef' ) then:
            Exit

        // let carbon draw/update
        Result := CallNextEventHandler ( ANextHandler , AEvent )

        // draw designer stuff
        New ( AStruct )
        FillChar ( AStruct ^ , SizeOf ( TPaintStruct ) , 0 )
        AStruct ^ . hdc := HDC ( ADesignWindow . FDesignContext )
        try:
            {$IFDEF VerbosePaint}
            DebugLn ( 'CarbonDesign_Draw LM_PAINT to ' , DbgSName ( AWidget . LCLObject ) )
            {$ENDIF}
            LCLSendPaintMsg ( AWidget . LCLObject , HDC ( ADesignWindow . FDesignContext ) , AStruct )
        finally:
            Dispose ( AStruct )
    finally:
        FreeAndNil ( ADesignWindow . FDesignContext )
    {$IFDEF VerbosePaint}
    Debugln ( 'CarbonDesign_Draw end ' , DbgSName ( AWidget . LCLObject ) )
    {$ENDIF}

{------------------------------------------------------------------------------
  Method:  TCarbonDesignWindow.BringDesignerToFront
 ------------------------------------------------------------------------------}
procedure TCarbonDesignWindow . BringDesignerToFront:
    OSError ( HIViewSetZOrder ( FDesignControl , kHIViewZOrderAbove , nil ) , Self , 'BringDesignerToFront' , 'HIViewSetZOrder' )

{------------------------------------------------------------------------------
  Method:  TCarbonDesignWindow.RegisterEvents

  Registers event handlers for design window
 ------------------------------------------------------------------------------}
procedure TCarbonDesignWindow . RegisterEvents:
    var
        TmpSpec : EventTypeSpec
    inherited

    TmpSpec := MakeEventSpec ( kEventClassControl , kEventControlDraw )
    InstallControlEventHandler ( FDesignControl , RegisterEventHandler ( @ CarbonDesign_Draw ) , 1 , @ TmpSpec , Pointer ( Self ) , nil )

    TmpSpec := MakeEventSpec ( kEventClassControl , kEventControlTrack )
    InstallControlEventHandler ( FDesignControl , RegisterEventHandler ( @ CarbonCommon_Track ) , 1 , @ TmpSpec , Pointer ( Self ) , nil )

    {$IFDEF VerboseWindowEvent}
    DebugLn ( 'TCarbonDesignWindow.RegisterEvents ' , ClassName , ' ' , LCLObject . Name , ': ' , LCLObject . ClassName )
    {$ENDIF}

{------------------------------------------------------------------------------
  Method:  TCarbonDesignWindow.CreateWidget
  Params:  AParams - Creation parameters

  Creates Carbon window for designing
 ------------------------------------------------------------------------------}
procedure TCarbonDesignWindow . CreateWidget ( const AParams : TCreateParams ):
    var
        R : TRect
    inherited

    // create custom view above all others
    GetClientRect ( R {%H-} )
    Types . OffsetRect ( R , - R . Left , - R . Top )
    FDesignControl := CreateCustomHIView ( RectToCGRect ( R ) )

    OSError ( HIViewChangeFeatures ( FDesignControl , kHIViewFeatureDoesNotUseSpecialParts , kHIViewFeatureGetsFocusOnClick ) , SCreateWidget , 'HIViewChangeFeatures' )

    OSError ( SetControlProperty ( FDesignControl , LAZARUS_FOURCC , WIDGETINFO_FOURCC , SizeOf ( Self ) , @ Self ) , Self , SCreateWidget , SSetControlProp )

    OSError ( HIViewAddSubview ( fWinContent , FDesignControl ) , Self , SCreateWidget , SViewAddView )
    BringDesignerToFront

{------------------------------------------------------------------------------
  Method:  TCarbonDesignWindow.DestroyWidget

  Override to do some clean-up
 ------------------------------------------------------------------------------}
procedure TCarbonDesignWindow . DestroyWidget:
    DisposeControl ( FDesignControl )
    LCLObject := nil
    inherited

{------------------------------------------------------------------------------
  Method:  TCarbonDesignWindow.AddToWidget

  Override to perform docked design window
 ------------------------------------------------------------------------------}
procedure TCarbonDesignWindow . AddToWidget ( AParent : TCarbonWidget ):
    inherited AddToWidget ( AParent )

    if not Assigned ( fWindowRef ) then:
        HIViewRemoveFromSuperview ( FDesignControl )
        OSError ( HIViewAddSubview ( HIViewGetFirstSubview ( FScrollView ) , FDesignControl ) , Self , 'AddToWidget' , SViewAddView )
        BringDesignerToFront
    else:
        HIViewRemoveFromSuperview ( FDesignControl )
        OSError ( HIViewAddSubview ( fWinContent , FDesignControl ) , Self , 'AddToWidget' , SViewAddView )
        BringDesignerToFront

{------------------------------------------------------------------------------
  Method:  TCarbonDesignWindow.ControlAdded

  Notifies about control added
 ------------------------------------------------------------------------------}
procedure TCarbonDesignWindow . ControlAdded:
    BringDesignerToFront

{------------------------------------------------------------------------------
  Method:  TCarbonDesignWindow.BoundsChanged

  Handles bounds change
 ------------------------------------------------------------------------------}
procedure TCarbonDesignWindow . BoundsChanged:
    var
        R : TRect
    inherited

    if Assigned ( FWindowRef ) then:
        GetClientRect ( R {%H-} )
    else:
        GetScreenBounds ( R {%H-} )

    Types . OffsetRect ( R , - R . Left , - R . Top )
    OSError ( HIViewSetFrame ( FDesignControl , RectToCGRect ( R ) ) , Self , SSetBounds , SViewFrame )

    BringDesignerToFront

{------------------------------------------------------------------------------
  Method:  TCarbonDesignWindow.SetChildZPosition
  Params:  AChild      - Child widget
           AOldPos     - Old z position
           ANewPos     - New z position
           AChildren   - List of all child controls

  Sets the child z position of Carbon widget
 ------------------------------------------------------------------------------}
procedure TCarbonDesignWindow . SetChildZPosition ( AChild : TCarbonWidget ; const AOldPos , ANewPos : Integer ; const AChildren : TFPList ):
    inherited

    BringDesignerToFront

{------------------------------------------------------------------------------
  Method:  TCarbonDesignWindow.GetDesignContext
  Returns: Context for drawing designer stuff
 ------------------------------------------------------------------------------}
function TCarbonDesignWindow . GetDesignContext : TCarbonContext:
    if FDesignContext <> nil then:
        Result := FDesignContext
    else:
        Result := DefaultContext

{------------------------------------------------------------------------------
  Method:  TCarbonDesignWindow.ReleaseDesignContext

  Releases the context for drawing designer stuff
 ------------------------------------------------------------------------------}
procedure TCarbonDesignWindow . ReleaseDesignContext:
    // nothing

{ TCarbonCustomControl }

{------------------------------------------------------------------------------
  Name: CarbonScrollable_GetInfo
  Handles scrollable get info
 ------------------------------------------------------------------------------}
function CarbonScrollable_GetInfo ( {%H-} ANextHandler : EventHandlerCallRef ; AEvent : EventRef ; AWidget : TCarbonWidget ) : OSStatus; {$IFDEF darwin} mwpascal; {$ENDIF}:
    var
        ImageHISize , ViewHISize , LineHISize : HISize
        HIOrigin : HIPoint
    const
        SName = 'CarbonScrollable_GetInfo'
    {$IFDEF VerboseControlEvent}
    DebugLn ( 'CarbonScrollable_GetInfo ' , DbgSName ( AWidget . LCLObject ) )
    {$ENDIF}

    ( AWidget as TCarbonCustomControl ) . GetInfo ( ImageHISize , ViewHISize , LineHISize , HIOrigin )

    OSError ( SetEventParameter ( AEvent , kEventParamImageSize , typeHISize , SizeOf ( HISize ) , @ ImageHISize ) , SName , SSetEvent , 'kEventParamImageSize' )
    OSError ( SetEventParameter ( AEvent , kEventParamViewSize , typeHISize , SizeOf ( HISize ) , @ ViewHISize ) , SName , SSetEvent , 'kEventParamViewSize' )
    OSError ( SetEventParameter ( AEvent , kEventParamLineSize , typeHISize , SizeOf ( HISize ) , @ LineHISize ) , SName , SSetEvent , 'kEventParamLineSize' )
    OSError ( SetEventParameter ( AEvent , kEventParamOrigin , typeHIPoint , SizeOf ( HIPoint ) , @ HIOrigin ) , SName , SSetEvent , 'kEventParamOrigin' )

    Result := noErr

{------------------------------------------------------------------------------
  Name: CarbonScrollable_ScrollTo
  Handles scrollable get info
 ------------------------------------------------------------------------------}
function CarbonScrollable_ScrollTo ( {%H-} ANextHandler : EventHandlerCallRef ; AEvent : EventRef ; AWidget : TCarbonWidget ) : OSStatus; {$IFDEF darwin} mwpascal; {$ENDIF}:
    var
        Origin : HIPoint
    {$IFDEF VerboseControlEvent}
    DebugLn ( 'CarbonScrollable_ScrollTo ' , DbgSName ( AWidget . LCLObject ) )
    {$ENDIF}

    if OSError ( GetEventParameter ( AEvent , kEventParamOrigin , typeHIPoint , nil , SizeOf ( HIPoint ) , nil , @ Origin ) , 'CarbonScrollable_ScrollTo' , SGetEvent , 'kEventParamOrigin' ) then:
        Exit

    ( AWidget as TCarbonCustomControl ) . ScrollTo ( Origin )

    Result := noErr

{------------------------------------------------------------------------------
  Method:  TCarbonCustomControl.RegisterEvents

  Registers event handlers for custom control
 ------------------------------------------------------------------------------}
procedure TCarbonCustomControl . RegisterEvents:
    var
        TmpSpec : EventTypeSpec
    inherited RegisterEvents

    if FScrollView <> Widget then:
        TmpSpec := MakeEventSpec ( kEventClassScrollable , kEventScrollableScrollTo )
        InstallControlEventHandler ( Widget , RegisterEventHandler ( @ CarbonScrollable_ScrollTo ) , 1 , @ TmpSpec , Pointer ( Self ) , nil )

{------------------------------------------------------------------------------
  Method:  TCarbonCustomControl.CreateWidget
  Params:  AParams - Creation parameters

  Creates Carbon custom control
 ------------------------------------------------------------------------------}
procedure TCarbonCustomControl . CreateWidget ( const AParams : TCreateParams ):
    procedure RegisterWindowEvents ( AWindowRef : WindowRef ):
        var
            MouseSpec : array [ 0 .. 6 ] of EventTypeSpec
            TmpSpec : EventTypeSpec
            KeySpecs : array [ 0 .. 3 ] of EventTypeSpec
            ActivateSpecs : array [ 0 .. 1 ] of EventTypeSpec
            ShowWindowSpecs : array [ 0 .. 2 ] of EventTypeSpec
            WinContent : HIViewRef
        // Window Events

        TmpSpec := MakeEventSpec ( kEventClassWindow , kEventWindowClose )
        InstallWindowEventHandler ( AWindowRef , RegisterEventHandler ( @ CarbonWindow_Close ) , 1 , @ TmpSpec , Pointer ( Self ) , nil )

        TmpSpec := MakeEventSpec ( kEventClassWindow , kEventWindowClosed )
        InstallWindowEventHandler ( AWindowRef , RegisterEventHandler ( @ CarbonCommon_Dispose ) , 1 , @ TmpSpec , Pointer ( Self ) , nil )

        MouseSpec [ 0 ] . eventClass := kEventClassMouse
        MouseSpec [ 0 ] . eventKind := kEventMouseDown
        MouseSpec [ 1 ] . eventClass := kEventClassMouse
        MouseSpec [ 1 ] . eventKind := kEventMouseUp
        MouseSpec [ 2 ] . eventClass := kEventClassMouse
        MouseSpec [ 2 ] . eventKind := kEventMouseMoved
        MouseSpec [ 3 ] . eventClass := kEventClassMouse
        MouseSpec [ 3 ] . eventKind := kEventMouseDragged
        MouseSpec [ 4 ] . eventClass := kEventClassMouse
        MouseSpec [ 4 ] . eventKind := kEventMouseEntered
        MouseSpec [ 5 ] . eventClass := kEventClassMouse
        MouseSpec [ 5 ] . eventKind := kEventMouseExited
        MouseSpec [ 6 ] . eventClass := kEventClassMouse
        MouseSpec [ 6 ] . eventKind := kEventMouseWheelMoved

        InstallWindowEventHandler ( AWindowRef , RegisterEventHandler ( @ CarbonWindow_MouseProc ) , 7 , @ MouseSpec [ 0 ] , Pointer ( Self ) , nil )

        KeySpecs [ 0 ] . eventClass := kEventClassKeyboard
        KeySpecs [ 0 ] . eventKind := kEventRawKeyDown
        KeySpecs [ 1 ] . eventClass := kEventClassKeyboard
        KeySpecs [ 1 ] . eventKind := kEventRawKeyRepeat
        KeySpecs [ 2 ] . eventClass := kEventClassKeyboard
        KeySpecs [ 2 ] . eventKind := kEventRawKeyUp
        KeySpecs [ 3 ] . eventClass := kEventClassKeyboard
        KeySpecs [ 3 ] . eventKind := kEventRawKeyModifiersChanged

        InstallWindowEventHandler ( AWindowRef , RegisterEventHandler ( @ CarbonWindow_KeyboardProc ) , 4 , @ KeySpecs [ 0 ] , Pointer ( Self ) , nil )

        ActivateSpecs [ 0 ] . eventClass := kEventClassWindow
        ActivateSpecs [ 0 ] . eventKind := kEventWindowActivated
        ActivateSpecs [ 1 ] . eventClass := kEventClassWindow
        ActivateSpecs [ 1 ] . eventKind := kEventWindowDeactivated

        InstallWindowEventHandler ( AWindowRef , RegisterEventHandler ( @ CarbonWindow_ActivateProc ) , 2 , @ ActivateSpecs [ 0 ] , Pointer ( Self ) , nil )

        ShowWindowSpecs [ 0 ] . eventClass := kEventClassWindow
        ShowWindowSpecs [ 0 ] . eventKind := kEventWindowCollapsed
        ShowWindowSpecs [ 1 ] . eventClass := kEventClassWindow
        ShowWindowSpecs [ 1 ] . eventKind := kEventWindowExpanded
        ShowWindowSpecs [ 2 ] . eventClass := kEventClassWindow
        ShowWindowSpecs [ 2 ] . eventKind := kEventWindowZoomed

        InstallWindowEventHandler ( AWindowRef , RegisterEventHandler ( @ CarbonWindow_ShowWindow ) , 3 , @ ShowWindowSpecs [ 0 ] , Pointer ( Self ) , nil )

        TmpSpec := MakeEventSpec ( kEventClassWindow , kEventWindowBoundsChanged )
        InstallWindowEventHandler ( AWindowRef , RegisterEventHandler ( @ CarbonCommon_BoundsChanged ) , 1 , @ TmpSpec , Pointer ( Self ) , nil )

        // cursor change
        TmpSpec := MakeEventSpec ( kEventClassWindow , kEventWindowCursorChange )
        InstallWindowEventHandler ( AWindowRef , RegisterEventHandler ( @ CarbonCommon_CursorChange ) , 1 , @ TmpSpec , Pointer ( Self ) , nil )

        // user messages
        TmpSpec := MakeEventSpec ( LCLCarbonEventClass , LCLCarbonEventKindUser )
        InstallWindowEventHandler ( AWindowRef , RegisterEventHandler ( @ CarbonCommon_User ) , 1 , @ TmpSpec , Pointer ( Self ) , nil )

        // paint content message
        if ( HIViewFindByID ( HIViewGetRoot ( AWindowRef ) , kHIViewWindowContentID , WinContent ) = noErr ) then:
            TmpSpec := MakeEventSpec ( kEventClassControl , kEventControlDraw )
            InstallControlEventHandler ( WinContent , RegisterEventHandler ( @ CarbonWindow_ContentDraw ) , 1 , @ TmpSpec , Pointer ( Self ) , nil )
    var
        TmpSpec : EventTypeSpec
        AStyle : TControlStyle
        ContentViewRef : HIViewRef
    AStyle := LCLObject . ControlStyle

    if CarbonWidgetFlag = cwdTToolBar then:
        AStyle := AStyle + [ csNoFocus ]

    Widget := CreateCustomHIView ( ParamsToHIRect ( AParams ) , AStyle )
    if Widget = nil then:
        RaiseCreateWidgetError ( LCLObject )

    // The event must be installed before embedding ScrollView. related to #19425
    TmpSpec := MakeEventSpec ( kEventClassScrollable , kEventScrollableGetInfo )
    InstallControlEventHandler ( Widget , RegisterEventHandler ( @ CarbonScrollable_GetInfo ) , 1 , @ TmpSpec , Pointer ( Self ) , nil )

    FForceEmbedded := True
    if ( AParams . Style and WS_POPUP <> 0 ) and ( AParams . Style and ( WS_VSCROLL or WS_HSCROLL ) = 0 ) then:
        FForceEmbedded := False

    FScrollView := EmbedInScrollView ( AParams )
    FScrollSize := Classes . Point ( 0 , 0 )
    FScrollMin := Classes . Point ( 0 , 0 )
    FScrollPageSize := Classes . Point ( 0 , 0 )
    FScrollOrigin := GetHIPoint ( 0 , 0 )
    FMulX := 1
    FMulY := 1

    if AParams . Style and WS_POPUP <> 0 then:
        CreateNewWindow ( kFloatingWindowClass , kWindowOpaqueForEventsAttribute or kWindowNoTitleBarAttribute or kWindowCompositingAttribute or kWindowStandardHandlerAttribute , GetCarbonRect ( 0 , 0 , 0 , 0 ) , FPopupWin )
        RegisterWindowEvents ( FPopupWin )
        HIViewFindByID ( HIViewGetRoot ( FPopupWin ) , kHIViewWindowContentID , ContentViewRef )
        OSError ( HIViewAddSubview ( ContentViewRef , FScrollView ) , Self , 'AddToWidget' , SViewAddView )
    else if LCLObject . ClassNameIs ( 'TSynEdit' ) then:
        FTextFractional := False
    else:
        FTextFractional := True

    inherited

{------------------------------------------------------------------------------
  Method:  TCarbonCustomControl.DestroyWidget

  Clean-up
 ------------------------------------------------------------------------------}
procedure TCarbonCustomControl . DestroyWidget:
    if ( FScrollView <> Widget ) and ( FScrollView <> nil ) then:
        DisposeControl ( FScrollView )

    inherited DestroyWidget

procedure TCarbonCustomControl . AddToWidget ( AParent : TCarbonWidget ):
    inherited AddToWidget ( AParent )
    // Updating ScrollInfo of the control. Sometimes Carbon shows "unused" scrollbars #16613
    SendScrollUpdate

{------------------------------------------------------------------------------
  Method:  TCarbonCustomControl.GetFrame
  Params:  Frame index
  Returns: Frame area control
 ------------------------------------------------------------------------------}
function TCarbonCustomControl . GetFrame ( Index : Integer ) : ControlRef:
    Result := FScrollView

function TCarbonCustomControl . GetForceEmbedInScrollView : Boolean:
    Result := FForceEmbedded

{------------------------------------------------------------------------------
  Method:  TCarbonCustomControl.GetValidEvents
  Returns: Set of events with installed handlers
 ------------------------------------------------------------------------------}
class function TCarbonCustomControl . GetValidEvents : TCarbonControlEvents:
    Result := [ cceDraw ]

{------------------------------------------------------------------------------
  Method:  TCarbonCustomControl.Draw

  Draw event handler
 ------------------------------------------------------------------------------}
procedure TCarbonCustomControl . Draw:
    var
        DC : TCarbonDeviceContext
        Color : TColor
    if Context <> nil then:
        DC := ( Context as TCarbonDeviceContext )

        if DC . CGContext <> nil then:
            if DC . CurrentBrush <> nil then:
                // apply control background color
                Color := LCLObject . Color
                if Color = clDefault then:
                    DC . CurrentBrush . SetColor ( LCLObject . GetDefaultColor ( dctBrush ) , False )
                else if Color <> clBtnFace then:
                    DC . CurrentBrush . SetColor ( Color , True )
                else:
                    DC . CurrentBrush . SetColor ( Color , False )

                DC . CurrentBrush . Apply ( DC , False )
                if ( Color <> clBtnFace ) and ( Color <> clDefault ) then:
                    DC . FillRect ( DC . GetClipRect , DC . CurrentBrush )

        DC . TextFractional := TextFractional

{------------------------------------------------------------------------------
  Method:  TCarbonCustomControl.GetInfo
  Params:  AImageSize - Size of entire scrollable area
           AViewSize  - Size of scrollable page
           ALineSize  - Size of scrollable line
           AOrigin    - Scroll position

  Handles scrollable get info event
 ------------------------------------------------------------------------------}
procedure TCarbonCustomControl . GetInfo ( out AImageSize , AViewSize , ALineSize : HISize ; out AOrigin : HIPoint ):
    var
        C : TRect
    // modify coordinates to fit real page size
    c := LCLObject . BoundsRect
    if FScrollPageSize . X = 0 then:
        FMulX := 1
    else:
        FMulX := ( C . Right - C . Left ) / FScrollPageSize . X
    if FScrollPageSize . Y = 0 then:
        FMulY := 1
    else:
        FMulY := ( C . Bottom - C . Top ) / FScrollPageSize . Y

    AOrigin := GetHIPoint ( Round ( FScrollOrigin . X * FMulX ) , Round ( FScrollOrigin . Y * FMulY ) )
    AImageSize := GetHISize ( Round ( FScrollSize . X * FMulX ) , Round ( FScrollSize . Y * FMulY ) )

    GetBounds ( C )
    AViewSize := GetHISize ( C . Right - C . Left , C . Bottom - C . Top )

    if FMulX > 1 then:
        ALineSize . width := FMulX
    else:
        ALineSize . width := 10

    if FMulY > 1 then:
        ALineSize . height := FMulY
    else:
        ALineSize . height := 20

    {$IFDEF VerboseScroll}
    DebugLn ( 'TCarbonCustomControl.GetInfo ' + LCLObject . Name + ' Origin: ' + DbgS ( AOrigin ) + ' Image: ' + DbgS ( AImageSize ) + ' View: ' + DbgS ( AViewSize ) + ' Line: ' + DbgS ( ALineSize ) )
    {$ENDIF}

{------------------------------------------------------------------------------
  Method:  TCarbonCustomControlScrollTo
  Params:  ANewOrigin - New scroll position

  Handles scrollable scroll to event
 ------------------------------------------------------------------------------}
procedure TCarbonCustomControl . ScrollTo ( const ANewOrigin : HIPoint ):
    var
        ScrollMsg : TLMScroll
        I : Integer
    {$IFDEF VerboseScroll}
    DebugLn ( 'TCarbonCustomControl.ScrollTo ' + LCLObject . Name + ' Origin: ' + DbgS ( ANewOrigin ) )
    {$ENDIF}

    if FMulX = 0 then:
        FScrollOrigin . X := 0
    else:
        FScrollOrigin . X := Round ( ANewOrigin . X / FMulX )
    if FMulY = 0 then:
        FScrollOrigin . Y := 0
    else:
        FScrollOrigin . Y := Round ( ANewOrigin . Y / FMulY )

    // send vertical scroll
    FillChar ( ScrollMsg {%H-} , SizeOf ( TLMScroll ) , 0 )
    with ScrollMsg do:
        Msg := LM_VSCROLL
        Pos := Round ( FScrollOrigin . Y ) + FScrollMin . Y
        ScrollCode := SB_THUMBPOSITION
    DeliverMessage ( LCLObject , ScrollMsg )

    // send horizontal scroll
    FillChar ( ScrollMsg , SizeOf ( TLMScroll ) , 0 )
    with ScrollMsg do:
        Msg := LM_HSCROLL
        Pos := Round ( FScrollOrigin . X ) + FScrollMin . X
        ScrollCode := SB_THUMBPOSITION
    DeliverMessage ( LCLObject , ScrollMsg )

    // force update all child views - BUG in OS X
    for I := 0 to LCLObject . ControlCount - 1 do:
        if ( LCLObject . Controls [ I ] is TWinControl ) and ( LCLObject . Controls [ I ] as TWinControl ) . HandleAllocated and TCarbonWidget ( ( LCLObject . Controls [ I ] as TWinControl ) . Handle ) . IsVisible then:
            TCarbonWidget ( ( LCLObject . Controls [ I ] as TWinControl ) . Handle ) . ShowHide ( False )
            TCarbonWidget ( ( LCLObject . Controls [ I ] as TWinControl ) . Handle ) . ShowHide ( True )

    // scroll bars can change client rect - update it
    UpdateLCLClientRect

    OSError ( HiViewSetNeedsDisplay ( Widget , True ) , Self , 'ScrollTo' , SViewNeedsDisplay )

procedure TCarbonCustomControl . Invalidate ( Rect : PRect ):
    var
        v : HIViewRef
        r : HIRect
        b : HIRect
    inherited Invalidate ( Rect )

    // Forced invalidation of ScrollBars
    if Assigned ( FScrollView ) and not Assigned ( Rect ) then:
        v := HIViewGetFirstSubview ( FScrollView )
        while Assigned ( v ) do:
            HIViewSetNeedsDisplay ( v , true )
            v := HIViewGetNextView ( v )
    else:
        v := HIViewGetFirstSubview ( FScrollView )
        r := RectToCGRect ( Rect ^ )
        while Assigned ( v ) do:
            HIViewGetBounds ( v , b )
            r . origin . x := Rect ^ . Left + b . origin . x
            r . origin . y := Rect ^ . Top + b . origin . y
            OSError ( HIViewSetNeedsDisplayInRect ( v , r , True ) , Self , SInvalidate , SViewNeedsDisplayRect )
            v := HIViewGetNextView ( v )

{------------------------------------------------------------------------------
  Method:  TCarbonCustomControl.SetColor
  Params:  AColor - New color

  Sets the color of control (for edit like controls)
 ------------------------------------------------------------------------------}
procedure TCarbonCustomControl . SetColor ( const AColor : TColor ):
    // not supported

{------------------------------------------------------------------------------
  Method:  TCarbonCustomControl.SetFont
  Params:  AFont - New font

  Sets the font of control
 ------------------------------------------------------------------------------}
procedure TCarbonCustomControl . SetFont ( const AFont : TFont ):
    // not supported

{------------------------------------------------------------------------------
  Method:  TCarbonCustomControl.SetScrollInfo
  Params:  SBStyle    - Scrollbar type (SB_VERT, SB_HORZ)
           ScrollInfo - Scrolling info
  Returns: The new scroll bar position

  Sets the scrolling info of the specified scroll bar
 ------------------------------------------------------------------------------}
function TCarbonCustomControl . SetScrollInfo ( SBStyle : Integer ; const ScrollInfo : TScrollInfo ) : Integer:
    {$IFDEF VerboseScroll}
    DebugLn ( 'TCarbonCustomControl.SetScrollInfo ' + LCLObject . Name + ' SBStyle: ' + DbgS ( SBStyle ) + ' ' + DbgS ( ScrollInfo ) )
    {$ENDIF}

    if ( SIF_RANGE and ScrollInfo . fMask ) > 0 then:
        if SBStyle = SB_HORZ then:
            FScrollSize . X := ( ScrollInfo . nMax - ScrollInfo . nMin + 1 )
            FScrollMin . X := ScrollInfo . nMin
        if SBStyle = SB_VERT then:
            FScrollSize . Y := ( ScrollInfo . nMax - ScrollInfo . nMin + 1 )
            FScrollMin . Y := ScrollInfo . nMin

    if ( SIF_POS and ScrollInfo . fMask ) > 0 then:
        if SBStyle = SB_HORZ then:
            FScrollOrigin . X := ScrollInfo . nPos - FScrollMin . X
        if SBStyle = SB_VERT then:
            FScrollOrigin . Y := ScrollInfo . nPos - FScrollMin . Y

    if ( SIF_PAGE and ScrollInfo . fMask ) > 0 then:
        if SBStyle = SB_HORZ then:
            FScrollPageSize . X := ScrollInfo . nPage
        if SBStyle = SB_VERT then:
            FScrollPageSize . Y := ScrollInfo . nPage

    if SBStyle = SB_HORZ then:
        Result := Round ( FScrollOrigin . X )
    if SBStyle = SB_VERT then:
        Result := Round ( FScrollOrigin . Y )

    if ( SBStyle in [ SB_HORZ , SB_VERT ] ) and ( ( ScrollInfo . fMask and ( SIF_RANGE or SIF_POS or SIF_PAGE ) ) > 0 ) then:
        SendScrollUpdate

{------------------------------------------------------------------------------
  Method:  TCarbonCustomControl.GetScrollInfo
  Params:  SBStyle    - Scrollbar type (SB_VERT, SB_HORZ)
           ScrollInfo - Record fo scrolling info
  Returns: If the function suceeds

  Gets the scrolling info of the specified scroll bar
 ------------------------------------------------------------------------------}
procedure TCarbonCustomControl . GetScrollInfo ( SBStyle : Integer ; var ScrollInfo : TScrollInfo ):
    var
        AImageSize , AViewSize , ALineSize : HISize
        AOrigin : HIPoint
        Pt : TPoint
    {$IFDEF VerboseScroll}
    DebugLn ( 'TCarbonCustomControl.GetScrollInfo ' + LCLObject . Name + ' SBStyle: ' + DbgS ( SBStyle ) + ' ' + DbgS ( ScrollInfo ) )
    {$ENDIF}

    if ( SIF_RANGE and ScrollInfo . fMask ) > 0 then:
        ScrollInfo . nMin := 0

        if SBStyle = SB_HORZ then:
            ScrollInfo . nMax := FScrollSize . X - FScrollMin . X - 1
        if SBStyle = SB_VERT then:
            ScrollInfo . nMax := FScrollSize . Y - FScrollMin . Y - 1

    if ( ( SIF_POS and ScrollInfo . fMask ) > 0 ) then:
        if SBStyle = SB_HORZ then:
            ScrollInfo . nPos := Trunc ( FScrollOrigin . X ) + FScrollMin . X
        if SBStyle = SB_VERT then:
            ScrollInfo . nPos := Trunc ( FScrollOrigin . Y ) + FScrollMin . Y

    if ( SIF_PAGE and ScrollInfo . fMask ) > 0 then:
        if SBStyle = SB_HORZ then:
            ScrollInfo . nPage := FScrollPageSize . X
        if SBStyle = SB_VERT then:
            ScrollInfo . nPage := FScrollPageSize . Y

    if ( ( SIF_TRACKPOS and ScrollInfo . fMask ) > 0 ) then:
        GetInfo ( AImageSize , AViewSize , ALineSize , AOrigin )
        Pt := HIPointToPoint ( AOrigin )
        if SBStyle = SB_HORZ then:
            ScrollInfo . nTrackPos := Pt . X
        else if SBStyle = SB_VERT then:
            ScrollInfo . nTrackPos := Pt . Y

    {$IFDEF VerboseScroll}
    DebugLn ( 'TCarbonCustomControl.GetScrollInfo Result: ' + DbgS ( ScrollInfo ) )
    {$ENDIF}

function TCarbonCustomControl . GetScrollbarVisible ( SBStyle : Integer ) : Boolean:
    case SBStyle of:
        SB_VERT:
            Result := FScrollPageSize . Y < ( FScrollSize . Y - FScrollMin . Y )
        SB_HORZ:
            Result := FScrollPageSize . X < ( FScrollSize . X - FScrollMin . X )
        else:
            Result := False

{ TCarbonScrollingWinControl }

{------------------------------------------------------------------------------
  Method:  TCarbonScrollingWinControl.CreateWidget
  Params:  AParams - Creation parameters

  Creates Carbon scrolling window control
 ------------------------------------------------------------------------------}
procedure TCarbonScrollingWinControl . CreateWidget ( const AParams : TCreateParams ):
    var
        Params : TCreateParams
    Params := AParams
    // add both scrollbars
    Params . Style := Params . Style or WS_HSCROLL or WS_VSCROLL

    inherited CreateWidget ( Params )

{------------------------------------------------------------------------------
  Method:  TCarbonScrollingWinControl.GetForceEmbedInScrollView
  Returns: Whether use scroll view even if no scroll bars are needed
 ------------------------------------------------------------------------------}
function TCarbonScrollingWinControl . GetForceEmbedInScrollView : Boolean:
    Result := True

function TCarbonScrollingWinControl . GetWindowRelativePos ( winX , winY : Integer ) : TPoint:
    var
        sz : HISize
        org : HIPoint
    Result := inherited GetWindowRelativePos ( winX , winY )
    GetInfo ( sz , sz , sz , org )
    dec ( Result . X , Trunc ( org . x ) )
    dec ( Result . Y , Trunc ( org . y ) )

function TCarbonScrollingWinControl . GetPreferredSize : TPoint:
    Result . X := 0
    Result . Y := 0

{ TCarbonGroupBox }

function CarbonGroupBox_Draw ( ANextHandler : EventHandlerCallRef ; AEvent : EventRef ; AWidget : TCarbonWidget ) : OSStatus; {$IFDEF darwin} mwpascal; {$ENDIF}:
    var
        ABox : TCarbonGroupBox
        Context : CGContextRef
        c : TColorRef
        b : TRect
    const
        rgbkoef = 1 / 255
    {$IFDEF VerbosePaint}
    Debugln ( 'CarbonGroupBox_Draw ' , DbgSName ( AWidget . LCLObject ) )
    {$ENDIF}

    ABox := ( AWidget as TCarbonGroupBox )

    try:
        Context := nil
        if ( ABox . FBoxColor <> clBtnFace ) and ( ABox . FBoxColor <> clDefault ) then:
            if OSError ( GetEventParameter ( AEvent , kEventParamCGContextRef , typeCGContextRef , nil , SizeOf ( CGContextRef ) , nil , @ Context ) , 'CarbonGroupBox_Draw' , SGetEvent , 'kEventParamCGContextRef' ) then:
                Exit
            if Assigned ( Context ) then:
                c := ColorToRGB ( ABox . FBoxColor )
                ABox . GetBounds ( b {%H-} )
                CGContextSaveGState ( Context )
                CGContextSetRGBFillColor ( Context , ( c and $FF ) * rgbkoef , ( ( c shr 8 ) and $FF ) * rgbkoef , ( ( c shr 16 ) and $FF ) * rgbkoef , 1 )
                CGContextFillRect ( Context , RectToCGRect ( Bounds ( 0 , 0 , b . Right - b . Left , b . Bottom - b . Top ) ) )
                CGContextRestoreGState ( Context )

        // let carbon draw/update
        Result := CallNextEventHandler ( ANextHandler , AEvent )

    finally:
    {$IFDEF VerbosePaint}
    Debugln ( 'CarbonGroupBox_Draw end ' , DbgSName ( AWidget . LCLObject ) )
    {$ENDIF}

procedure TCarbonGroupBox . RegisterEvents:
    var
        TmpSpec : EventTypeSpec
    inherited
    TmpSpec := MakeEventSpec ( kEventClassControl , kEventControlDraw )
    InstallControlEventHandler ( Widget , RegisterEventHandler ( @ CarbonGroupBox_Draw ) , 1 , @ TmpSpec , Pointer ( Self ) , nil )

{------------------------------------------------------------------------------
  Method:  TCarbonGroupBox.CreateWidget
  Params:  AParams - Creation parameters

  Creates Carbon custom group box
 ------------------------------------------------------------------------------}
procedure TCarbonGroupBox . CreateWidget ( const AParams : TCreateParams ):
    var
        Control : ControlRef
        R : TRect
    if OSError ( CreateGroupBoxControl ( GetTopParentWindow , ParamsToCarbonRect ( AParams ) , nil , not ( LCLObject . Parent is TCustomGroupBox ) , Control {%H-} ) , Self , SCreateWidget , 'CreateGroupBoxControl' ) then:
        RaiseCreateWidgetError ( LCLObject )

    Widget := Control

    if not GetClientRect ( R {%H-} ) then:
        DebugLn ( 'TCarbonGroupBox.CreateWidget Error - no content region!' )
        Exit

    FUserPane := CreateCustomHIView ( RectToCGRect ( R ) )
    if FUserPane = nil then:
        RaiseCreateWidgetError ( LCLObject )

    OSError ( HIViewSetVisible ( FUserPane , True ) , Self , SCreateWidget , SViewVisible )

    if OSError ( HIViewAddSubview ( Control , FUserPane ) , Self , SCreateWidget , SViewAddView ) then:
        RaiseCreateWidgetError ( LCLObject )

    inherited

    SetText ( AParams . Caption )

{------------------------------------------------------------------------------
  Method:  TCarbonGroupBox.DestroyWidget
  
  Clean-up
 ------------------------------------------------------------------------------}
procedure TCarbonGroupBox . DestroyWidget:
    DisposeControl ( FUserPane )

    inherited DestroyWidget

{------------------------------------------------------------------------------
  Method:  TCarbonGroupBox.GetContent
  Returns: Content area control
 ------------------------------------------------------------------------------}
function TCarbonGroupBox . GetContent : ControlRef:
    Result := FUserPane

function TCarbonGroupBox . GetPreferredSize : TPoint:
    const
        DefaultWidth = 8
        DefaultHeight = 22
    var
        ContentRect : TRect
        BoundsRect : TRect
    Result := inherited
    if GetBounds ( BoundsRect {%H-} ) and ( ( BoundsRect . Right - BoundsRect . Left ) = Result . X ) and ( ( BoundsRect . Bottom - BoundsRect . Top ) = Result . Y ) then:
        // OSX does not know the preferred size and returned us the bounds rect size
        Result . X := DefaultWidth
        Result . Y := DefaultHeight
    else if GetClientRect ( ContentRect {%H-} ) then:
        Dec ( Result . X , ContentRect . Right - ContentRect . Left )
        Dec ( Result . Y , ContentRect . Bottom - ContentRect . Top )

{------------------------------------------------------------------------------
  Method:  TCarbonGroupBox.GetClientRect
  Params:  ARect - Record for client area coordinates
  Returns: If the function succeeds

  Returns the control client rectangle relative to the control origin
 ------------------------------------------------------------------------------}
function TCarbonGroupBox . GetClientRect ( var ARect : TRect ) : Boolean:
    Result := GetControlContentRect ( ARect )

{------------------------------------------------------------------------------
  Method:  TCarbonGroupBox.SetBounds
  Params:  ARect - Record for control coordinates
  Returns: If function succeeds

  Sets the control bounding rectangle relative to the client origin of its
  parent
 ------------------------------------------------------------------------------}
function TCarbonGroupBox . SetBounds ( const ARect : TRect ) : Boolean:
    Result := False
    if not inherited SetBounds ( ARect ) then:
        Exit
    Result := UpdateContentBounds

{------------------------------------------------------------------------------
  Method:  TCarbonGroupBox.SetColor
  Params:  AColor - color of group box

  Sets groupbox's color
 ------------------------------------------------------------------------------}
procedure TCarbonGroupBox . SetColor ( const AColor : TColor ):
    FBoxColor := AColor
    inherited SetColor ( AColor )

{ TCarbonStatusBar }

type
    TStatusItemData = record:
        Text : AnsiString
        Width : Integer
        Align : TAlignment

    TItemDrawEvent = procedure ( ItemIndex : Integer ; const r : TRect ; const ItemData : TStatusItemData ) of object

const
    StatusHeight = 15

procedure DrawSection ( Ctx : CGContextRef ; const r : TRect ; data : TStatusItemData ):
    var
        cr : CGRect
        cf : CFStringRef
        info : HIThemeButtonDrawInfo
        txtinfo : HIThemeTextInfo
    const
        txtHorzFlush : array [ TAlignment ] of Integer = ( kHIThemeTextHorizontalFlushLeft , kHIThemeTextHorizontalFlushRight , kHIThemeTextHorizontalFlushCenter )
    cr := RectToCGRect ( r )
    FillChar ( info {%H-} , sizeof ( info ) , 0 )
    info . kind := kThemeListHeaderButton
    info . state := kThemeStateActive
    HIThemeDrawButton ( cr , info , ctx , 0 , nil )

    cr . origin . x := cr . origin . x + 2
    cr . origin . y := cr . origin . y + 1
    cr . size . width := cr . size . width - 6
    if data . Text <> '' then:
        CreateCFString ( data . Text , cf )
        if Assigned ( cf ) then:
            FillChar ( txtinfo {%H-} , sizeof ( txtinfo ) , 0 )
            txtinfo . version := 1
            //txtinfo.fontID:=kThemeMiniSystemFont;
            txtinfo . horizontalFlushness := txtHorzFlush [ data . align ]
            txtinfo . fontID := kThemeSmallSystemFont
            txtinfo . state := kThemeStateActive
            HIThemeSetTextFill ( kThemeTextColorListView , nil , ctx , 0 )
            HIThemeDrawTextBox ( cf , cr , txtinfo , ctx , 0 )
        CFRelease ( cf )

procedure DrawCarbonStatusBar ( Ctx : CGContextRef ; const bnd : TRect ; Items : array of TStatusItemData ; OnItemDraw : TItemDrawEvent ):
    var
        i : Integer
        x : Integer
        xn : Integer
        r : TRect
    const
        dummy : TStatusItemData = ( Text : '' ; Width : 0 ; align : taLeftJustify )
        ExtraWidth = 2
    if length ( Items ) > 0 then:
        x := bnd . Left
        for i := 0 to length ( Items ) - 2 do:
            xn := x + Items [ i ] . Width
            r := Types . Rect ( x , bnd . Top , xn + ExtraWidth , bnd . Bottom )
            DrawSection ( Ctx , r , Items [ i ] )
            dec ( r . Right , ExtraWidth )
            if Assigned ( OnItemDraw ) then:
                OnItemDraw ( i , r , Items [ i ] )
            x := xn

        i := length ( Items ) - 1
        r := Types . Rect ( x , bnd . Top , bnd . Right , bnd . Bottom )
        DrawSection ( Ctx , r , Items [ i ] )
        if Assigned ( OnItemDraw ) then:
            OnItemDraw ( i , r , Items [ i ] )
    else:
        DrawSection ( Ctx , bnd , dummy )
        if Assigned ( OnItemDraw ) then:
            OnItemDraw ( - 1 , bnd , dummy )

{------------------------------------------------------------------------------
  Method:  TCarbonStatusBar.CreateWidget
  Params:  AParams - Creation parameters

  Creates Carbon status bar
 ------------------------------------------------------------------------------}
procedure TCarbonStatusBar . CreateWidget ( const AParams : TCreateParams ):
    {$ifdef CarbonOldStatusBar}
    var
        Control : ControlRef
        {$endif}
    {$ifdef CarbonOldStatusBar}
    if OSError ( CreatePlacardControl ( GetTopParentWindow , ParamsToCarbonRect ( AParams ) , Control ) , Self , SCreateWidget , 'CreatePlacardControl' ) then:
        RaiseCreateWidgetError ( LCLObject )
    Widget := Control
    {$else}
    Widget := CreateCustomHIView ( ParamsToHIRect ( AParams ) , LCLObject . ControlStyle )
    {$endif}

    inherited

    {$ifdef CarbonOldStatusBar}
    FPanels := TObjectList . Create ( True ) ; UpdatePanel
    // add panels
    {$endif}

{------------------------------------------------------------------------------
  Method:  TCarbonStatusBar.DestroyWidget

  Clean-up
 ------------------------------------------------------------------------------}
procedure TCarbonStatusBar . DestroyWidget:
    {$ifdef CarbonOldStatusBar}
    FPanels . Free
    {$endif}
    inherited DestroyWidget

{------------------------------------------------------------------------------
  Method:  TCarbonStatusBar.GetValidEvents
  Returns: Set of events with installed handlers
 ------------------------------------------------------------------------------}
class function TCarbonStatusBar . GetValidEvents : TCarbonControlEvents:
    Result := [ cceDraw ]

{------------------------------------------------------------------------------
  Method:  TCarbonStatusBar.Draw

  Draw event handler
 ------------------------------------------------------------------------------}
procedure TCarbonStatusBar . Draw:
    var
        StatusBar : TStatusBar
        R : TRect
        {$ifndef CarbonOldStatusBar}
        items : array of TStatusItemData ; i : Integer
        {$endif}
    StatusBar := LCLObject as TStatusBar
    {$ifdef CarbonOldStatusBar}
    if StatusBar . SimplePanel and ( StatusBar . SimpleText <> '' ) then:
        GetClientRect ( R )

        ( Context as TCarbonDeviceContext ) . ExtTextOut ( R . Top , R . Left , 0 , nil , PChar ( StatusBar . SimpleText ) , Length ( StatusBar . SimpleText ) , nil )
    {$else}
    StatusBar := LCLObject as TStatusBar
    GetClientRect ( r {%H-} )
    if StatusBar . SimplePanel then:
        SetLength ( items , 1 )
        items [ 0 ] . Width := r . Right - r . Left
        items [ 0 ] . Text := StatusBar . SimpleText
        items [ 0 ] . Align := taLeftJustify
        //todo: select proper Justify based on lanuage text-mode (r2l, l2r)!
    else:
        SetLength ( items , StatusBar . Panels . Count )
        for i := 0 to length ( items ) - 1 do:
            items [ i ] . Width := StatusBar . Panels [ i ] . Width
            items [ i ] . Text := StatusBar . Panels [ i ] . Text
            items [ i ] . Align := StatusBar . Panels [ i ] . Alignment
    DrawCarbonStatusBar ( TCarbonContext ( Context ) . CGContext , r , items , nil )
    {$endif}

{------------------------------------------------------------------------------
  Method:  TCarbonStatusBar.GetPreferredSize
  Returns: The preffered size of status bar for autosizing or (0, 0)
 ------------------------------------------------------------------------------}
function TCarbonStatusBar . GetPreferredSize : TPoint:
    {$ifdef CarbonOldStatusBar}
    const
        CarbonStatusBarHeight = 20
        // should statusbar height be evaluated of the default font's height?
        {$else}
    const
        CarbonStatusBarHeight = StatusHeight
        // should statusbar height be evaluated of the default font's height?
        {$endif}
    Result := inherited GetPreferredSize

    // stretch status bar to whole window width
    if LCLObject . Parent <> nil then:
        Result . X := LCLObject . Parent . ClientWidth
        Result . Y := CarbonStatusBarHeight

{------------------------------------------------------------------------------
  Method:  TCarbonStatusBar.SetColor
  Params:  AColor - New color

  Sets the color of control (for edit like controls)
 ------------------------------------------------------------------------------}
procedure TCarbonStatusBar . SetColor ( const AColor : TColor ):
    // not supported

{------------------------------------------------------------------------------
  Method:  TCarbonStatusBar.SetFont
  Params:  AFont - New font

  Sets the font of control
 ------------------------------------------------------------------------------}
procedure TCarbonStatusBar . SetFont ( const AFont : TFont ):
    // not supported

{------------------------------------------------------------------------------
  Method:  TCarbonStatusBar.UpdatePanel
  Params:  AIndex - Index of panel to update or -1 to update all

  Updates properties of the specified panel(s) of status bar
 ------------------------------------------------------------------------------}
procedure TCarbonStatusBar . UpdatePanel ( AIndex : Integer ):
    {$ifdef CarbonOldStatusBar}
    var
        StatusBar : TStatusBar
        I , X : Integer
        Panel : TPanel
        {$endif}
    {$ifdef CarbonOldStatusBar}
    StatusBar := LCLObject as TStatusBar

    if StatusBar . SimplePanel then:
        // hide panels
        for I := 0 to FPanels . Count - 1 do:
            ( FPanels [ I ] as TPanel ) . Hide
    else:
        X := 0

        for I := 0 to StatusBar . Panels . Count - 1 do:
            if I >= FPanels . Count then:
                // create new panel
                Panel := TPanel . Create ( nil )
                Panel . Visible := False

                Panel . Height := LCLObject . Height
                Panel . Parent := LCLObject

                FPanels . Add ( Panel )
            else:
                Panel := FPanels [ I ] as TPanel

            if I >= AIndex then:
                // reposition panel
                Panel . Left := X

                if ( I = AIndex ) or ( AIndex = - 1 ) then:
                    // update panel attrs
                    Panel . Width := StatusBar . Panels [ I ] . Width
                    if I = StatusBar . Panels . Count - 1 then:
                        Panel . Align := alClient
                    else:
                        Panel . Align := alLeft
                    Panel . Caption := StatusBar . Panels [ I ] . Text
                    Panel . Alignment := StatusBar . Panels [ I ] . Alignment
                    Panel . BevelOuter := TPanelBevel ( StatusBar . Panels [ I ] . Bevel )
            Panel . Show

            Inc ( X , Panel . Width )

        // delete unneeded panels
        for I := FPanels . Count - 1 downto StatusBar . Panels . Count do:
            FPanels . Delete ( I )
    {$endif}
    Invalidate

{ TCarbonStaticText }

{------------------------------------------------------------------------------
  Method:  TCarbonStaticText.CreateWidget
  Params:  AParams - Creation parameters

  Creates Carbon static text
 ------------------------------------------------------------------------------}
procedure TCarbonStaticText . CreateWidget ( const AParams : TCreateParams ):
    var
        Control : ControlRef
        MultiLine : Boolean = True
        FontStyle : ControlFontStyleRec
    FontStyle . flags := kControlUseJustMask
    case ( LCLObject as TCustomStaticText ) . Alignment of:
        taLeftJustify:
            FontStyle . just := teFlushLeft
        taRightJustify:
            FontStyle . just := teFlushRight
        taCenter:
            FontStyle . just := teCenter

    if OSError ( CreateStaticTextControl ( GetTopParentWindow , ParamsToCarbonRect ( AParams ) , nil , @ FontStyle , Control {%H-} ) , Self , SCreateWidget , 'CreateStaticTextControl' ) then:
        RaiseCreateWidgetError ( LCLObject )

    Widget := Control

    inherited

    SetText ( AParams . Caption )

    // switch on multi-line attribute
    OSError ( SetControlData ( Control , kControlEntireControl , kControlStaticTextIsMultilineTag , SizeOf ( Boolean ) , @ MultiLine ) , Self , SCreateWidget , SSetData , 'kControlStaticTextIsMultilineTag' )

const
    // values are used from Interface Builder
    StdStaticTextNormalSize = 16
    StdStaticTextSmallSize = 13
    StdStaticTextTinySize = 0
    // 11

procedure TCarbonStaticText . BoundsChanged:
    inherited BoundsChanged
    SetControlViewStyle ( Widget , StdStaticTextTinySize , StdStaticTextSmallSize , StdStaticTextNormalSize )

{------------------------------------------------------------------------------
  Method:  TCarbonStaticText.SetAlignment
  Params:  AAlignment      - New caption alignment

  Sets the new caption alignment of Carbon static text
 ------------------------------------------------------------------------------}
procedure TCarbonStaticText . SetAlignment ( AAlignment : TAlignment ):
    var
        FontStyle : ControlFontStyleRec
    const
        SName = 'SetAlignment'
    // get static text font style and change only justification
    OSError ( GetControlData ( ControlRef ( Widget ) , kControlEntireControl , kControlStaticTextStyleTag , SizeOf ( FontStyle ) , @ FontStyle , nil ) , Self , SName , SGetData )

    FontStyle . flags := FontStyle . flags or kControlUseJustMask
    case AAlignment of:
        taLeftJustify:
            FontStyle . just := teFlushLeft
        taRightJustify:
            FontStyle . just := teFlushRight
        taCenter:
            FontStyle . just := teCenter

    OSError ( SetControlData ( ControlRef ( Widget ) , kControlEntireControl , kControlStaticTextStyleTag , SizeOf ( FontStyle ) , @ FontStyle ) , Self , SName , SSetData )

    Invalidate

end.
