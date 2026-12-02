{
 *****************************************************************************
 *                              QtWidgets.pas                                *
 *                              --------------                               *
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit qtwidgets

{$mode objfpc}
{$H+}

interface

{$I qtdefines.inc}

// Bindings
// Free Pascal
// LazUtils
// LCL
uses qt5 , qtobjects , qtint , Classes , SysUtils , Types , LazLoggerBase , LazUTF16 , LCLType , LazUTF8 , LazStringUtils , LCLIntf , LMessages , Graphics , Forms , Controls , ComCtrls , ExtCtrls , StdCtrls , Menus , Dialogs , ImgList

type
    // forward declarations
    TQtListWidget = class
    TQtViewPort = class

    TByteSet = set of byte

    {Used to know if our widget is part of some complex widget.
   Only for TQtWidgets created by CreateFrom & attach it's events.
   For now only combobox added for it's lineedit but not for droplist
   which doesn't attach it's event filter.
   We'll need it later for TQtScrollBar and probably TQtTabWidget}
    TChildOfComplexWidget = ( ccwNone , ccwComboBox , ccwTreeWidget , ccwAbstractScrollArea , ccwCustomControl , ccwScrollingWinControl , ccwScrollingWindow , ccwTabWidget , ccwTTabControl )

    TQtGroupBoxType = ( tgbtNormal , tgbtCheckGroup , tgbtRadioGroup )

    {state is setted up only when LCL is doing changes.}
    {mantis #34589 , LM_MOVE from ScrollWindowEx(SW_SCROLLCHILDREN)}
    {issue #27384 - do not lock system with capture}
    TQtWidgetState = ( qtwsColorUpdating , qtwsFontUpdating , qtwsSizeUpdating , qtwsPositionUpdating , qtwsInsideRightMouseButtonPressEvent , qtwsHiddenInsideRightMouseButtonPressEvent , qtwsForceSendMove , qtwsInsideMouseDoubleClickEvent )

    TQtWidgetStates = set of TQtWidgetState

    // records
    TPaintData = record:
        PaintWidget : QWidgetH
        ClipRect : Prect
        ClipRegion : QRegionH

    // interfaces

    { IQtTextEdit }

    { IQtEdit }

    IQtEdit = interface:
        [ '{035CA259-4442-4E82-9E70-96A114DD3BC6}' ] function getCursorPosition : TPoint
        function getMaxLength : Integer
        function getSelectionStart : Integer
        function getSelectionLength : Integer
        function isUndoAvailable : Boolean
        procedure setEchoMode ( const AMode : QLineEditEchoMode )
        procedure setMaxLength ( const ALength : Integer )
        procedure setReadOnly ( const AReadOnly : Boolean )
        procedure setSelection ( const AStart , ALength : Integer )
        procedure setBorder ( const ABorder : Boolean )
        procedure setCursorPosition ( const ACursorPosition : Integer )
        procedure setTextHint ( const ATextHint : string )
        procedure Cut
        procedure Copy
        procedure Paste
        procedure Undo

    // classes

    { TQtWidget }

    TQtWidget = class ( TQtObject , IUnknown ):
        private
        FDefaultFocusReason : QtFocusReason
        FInResizeEvent : boolean
        FWidgetState : TQtWidgetStates
        FWidgetDefaultFont : TQtFont
        FWidgetLCLFont : TQtFont
        FWidgetNeedFontColorInitialization : Boolean
        FChildOfComplexWidget : TChildOfComplexWidget
        FOwnWidget : Boolean
        FProps : TStringList
        FPaintData : TPaintData
        FCentralWidget : QWidgetH
        FContext : HDC
        FParams : TCreateParams
        FDefaultCursor : QCursorH
        FKeysToEat : TByteSet
        FText : WideString
        FHasCaret : Boolean
        FLastCaretPos : TQtPoint
        FHasPaint : Boolean
        FOwner : TQtWidget
        { Input Method }
        FPreEditStr : WideString
        FCommitStr : WideString
        FIMPreedit : Boolean

        FWidgetColorRole : QPaletteColorRole
        FTextColorRole : QPaletteColorRole
        FPalette : TQtWidgetPalette

        {TQtWidget.scroll() info}
        FScrollX : Integer
        FScrollY : Integer

        function GetPalette : TQtWidgetPalette
        function GetProps ( const AnIndex : String ) : pointer
        function getScrolledOffset : TPoint
        function GetStyleSheet : WideString
        function GetWidget : QWidgetH
        function LCLKeyToQtKey ( AKey : Word ) : Integer
        function QtButtonsToLCLButtons ( AButtons : QtMouseButton ) : PtrInt
        function QtKeyModifiersToKeyState ( AModifiers : QtKeyboardModifiers ; const AIsKeyEvent : Boolean ; AEvent : QKeyEventH = nil ) : PtrInt
        function QtKeyToLCLKey ( AKey : Integer ; AText : WideString ; AEvent : QKeyEventH ) : Word
        procedure SetLastCaretPos ( const AValue : TQtPoint )
        procedure SetProps ( const AnIndex : String ; const AValue : pointer )
        procedure SetStyleSheet ( const AValue : WideString )
        procedure SetWidget ( const AValue : QWidgetH )
        function ShiftStateToQtModifiers ( Shift : TShiftState ) : QtModifier
        procedure setInitialColor
        procedure setInitialFontColor
        {$IFDEF LINUX}
        //We use internally this routine to fix QLineEdit, QComboBox and QAbstractSpinBox so code is not duplicated. See issue #41317
        function FixThemePaint ( AEvent : QPaintEventH ; ARealWidget : QWidgetH ; ASender : QWidgetH ; const AHasFrame : boolean ) : boolean
        {$ENDIF}
        protected
        // IUnknown implementation
        function QueryInterface ( constref iid : TGuid ; out obj ) : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}
        function _AddRef : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}
        function _Release : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}
        function GetContext : HDC; virtual;
        function CreateWidget ( const Params : TCreateParams ) : QWidgetH; virtual;
        procedure DestroyWidget; virtual;
        procedure SetHasCaret ( const AValue : Boolean )
        function ProcessArrowKeys : Boolean; virtual;
        class procedure removeProperty ( AObject : QObjectH ; APropName : PAnsiChar )
        class procedure setProperty ( AObject : QObjectH ; APropName : PAnsiChar ; APropValue : Int64 )
        public
        LCLObject : TWinControl
        public
        constructor Create ( const AWinControl : TWinControl ; const AParams : TCreateParams ); virtual; overload;
        constructor CreateFrom ( const AWinControl : TWinControl ; AWidget : QWidgetH ); virtual;
        procedure InitializeAccessibility; virtual;
        procedure InitializeWidget; virtual;
        procedure DeInitializeWidget; virtual;
        procedure RecreateWidget
        procedure DestroyNotify ( AWidget : TQtWidget ); virtual;
        destructor Destroy; override;
        function GetContainerWidget : QWidgetH; virtual;
        procedure Release; override;
        procedure Destroyed; cdecl; override;
        public
        function WinIDNeeded : boolean; virtual;
        function CanAdjustClientRectOnResize : Boolean; virtual;
        function CanChangeFontColor : Boolean; virtual;
        function CanSendLCLMessage : Boolean
        {delays resize event of complex widgets or when LCLObject have caspComputingBounds in AutoSizePhases}
        function CanPaintBackground : Boolean; virtual;
        procedure DelayResizeEvent ( AWidget : QWidgetH ; ANewSize : TSize )
        function DeliverMessage ( var Msg ; const AIsInputEvent : Boolean = False ) : LRESULT; virtual;
        function EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;
        {precise measure of text with widget''s current font when canvas.handle isn''t available}
        function getAcceptDropFiles : Boolean; virtual;
        function measureText ( AText : WideString ; AFlags : cardinal ) : TRect
        procedure SetNoMousePropagation ( Sender : QWidgetH ; const ANoMousePropagation : Boolean ); virtual;
        procedure SetLCLFont ( AFont : TQtFont )
        procedure SlotShow ( vShow : Boolean ); cdecl;
        function SlotClose : Boolean; cdecl; virtual;
        procedure SlotDestroy; cdecl;
        function slotDropFiles ( Sender : QObjectH ; Event : QEventH ) : Boolean
        function SlotHover ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl;
        function SlotKey ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl;
        function SlotInputMethod ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl;
        function SlotInputMethodQuery ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl;
        function SlotMouse ( Sender : QObjectH ; Event : QEventH ) : Boolean; virtual; cdecl;
        procedure SlotNCMouse ( Sender : QObjectH ; Event : QEventH ); cdecl;
        function SlotMouseEnter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl;
        function SlotMouseMove ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl;
        function SlotMouseWheel ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl;
        procedure SlotMove ( Event : QEventH ); cdecl;
        procedure SlotPaintBg ( Sender : QObjectH ; Event : QEventH ); cdecl; virtual;
        procedure SlotPaint ( Sender : QObjectH ; Event : QEventH ); cdecl; virtual;
        procedure SlotResize ( Event : QEventH ); cdecl;
        function SlotContextMenu ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl;
        procedure SlotWhatsThis ( Sender : QObjectH ; Event : QEventH ); cdecl;
        procedure SlotLCLMessage ( Sender : QObjectH ; Event : QEventH ); cdecl;
        public
        procedure Activate; virtual;
        procedure BringToFront
        procedure clearMask
        procedure OffsetMousePos ( APoint : PQtPoint ); virtual;
        procedure Update ( ARect : PRect = nil ); virtual;
        procedure UpdateRegion ( ARgn : QRegionH ); virtual;
        procedure Repaint ( ARect : PRect = nil ); virtual;
        procedure setWindowTitle ( Str : PWideString )
        procedure WindowTitle ( Str : PWideString )
        procedure Hide
        procedure Show
        procedure ShowNormal
        procedure ShowMinimized
        procedure ShowMaximized
        procedure ShowFullScreen
        function getActionByIndex ( AIndex : Integer ; AItem : TMenuItem ) : QActionH
        function getAutoFillBackground : Boolean
        function getClientBounds : TRect; virtual;
        function getClientOffset : TPoint; virtual;
        function getEnabled : Boolean
        function getFont : QFontH
        function getFocusPolicy : QtFocusPolicy
        function getFrameGeometry : TRect; virtual;
        function getGeometry : TRect; virtual;
        function getLayoutDirection : QtLayoutDirection
        function getVisible : Boolean; virtual;
        function getVisibleTo ( AWidget : QWidgetH ) : Boolean; virtual;
        function getOwner : TQtWidget
        function getParent : QWidgetH
        function getPos : TQtPoint
        function getFrameSize : TSize; virtual;
        function getSize : TSize
        function getText : WideString; virtual;
        function getTextStatic : Boolean; virtual;
        function getHeight : Integer
        function getUpdatesEnabled : Boolean
        function getWidth : Integer
        function getWindow : TQtWidget
        function getWindowState : QtWindowStates; {$IFDEF QTSCROLLABLEFORMS} virtual; {$ENDIF}
        procedure grabMouse; virtual;
        function hasFocus : Boolean; virtual;
        function IsActiveWindow : Boolean
        function isMinimized : Boolean
        function isMaximized : Boolean
        function IsFramedWidget : boolean; virtual;
        function isFullScreen : Boolean
        function IsWindow : Boolean
        procedure lowerWidget; virtual;
        function MapToGlobal ( APt : TPoint ; const AWithScrollOffset : Boolean = False ) : TPoint; virtual;
        function MapFromGlobal ( APt : TPoint ; const AWithScrollOffset : Boolean = False ) : TPoint; virtual;
        procedure move ( ANewLeft , ANewTop : Integer ); virtual;
        procedure preferredSize ( var PreferredWidth , PreferredHeight : integer ; {%H-} WithThemeSpace : Boolean ); virtual;
        procedure raiseWidget; virtual;
        procedure stackUnder ( AWidget : QWidgetH ); virtual;
        procedure frame_resize ( ANewWidth , ANewHeight : Integer )
        procedure Resize ( ANewWidth , ANewHeight : Integer ); virtual;
        procedure releaseMouse
        procedure scroll ( dx , dy : integer ; ARect : PRect = nil ); virtual;
        procedure setAutoFillBackground ( const AValue : Boolean )
        procedure setAttribute ( const Attr : QtWidgetAttribute ; const TurnOn : Boolean = True )
        procedure setBackgroundRole ( const ARole : QPaletteColorRole )
        procedure setDefaultColor ( const DefaultColorType : TDefaultColorType )
        procedure setColor ( const Value : PQColor ); virtual;
        function getContextMenuPolicy : QtContextMenuPolicy; virtual;
        procedure setContextMenuPolicy ( const AValue : QtContextMenuPolicy ); virtual;
        procedure setCursor ( const ACursor : QCursorH ); virtual;
        procedure setDefaultColorRoles; virtual;
        procedure setEnabled ( p1 : Boolean )
        procedure setFocus
        procedure setFocusPolicy ( const APolicy : QtFocusPolicy ); virtual;
        procedure setFocusProxy ( const AWidget : QWidgetH )
        procedure setFont ( AFont : QFontH )
        procedure setGeometry ( ARect : TRect ); virtual;
        procedure setLayoutDirection ( ADirection : QtLayoutDirection )
        procedure setMaximumSize ( AWidth , AHeight : Integer )
        procedure setMask ( AMask : QBitmapH ); overload;
        procedure setMask ( AMask : QRegionH ); overload;
        procedure setMinimumSize ( AWidth , AHeight : Integer )
        procedure setParent ( parent : QWidgetH ); virtual;
        procedure setText ( const W : WideString ); virtual;
        procedure setTextColor ( const Value : PQColor ); virtual;
        procedure setVisible ( AVisible : Boolean ); virtual;
        procedure setWindowFlags ( _type : QtWindowFlags )
        procedure setWindowIcon ( AIcon : QIconH )
        procedure setWindowModality ( windowModality : QtWindowModality )
        procedure setWindowOpacity ( opacity : double )
        procedure setWidth ( p1 : Integer )
        procedure setHeight ( p1 : Integer )
        procedure setUpdatesEnabled ( const AEnabled : Boolean )
        procedure setWindowState ( AState : QtWindowStates )
        procedure sizeHint ( size : PSize )
        function testAttribute ( const AAttribute : QtWidgetAttribute ) : boolean
        function windowFlags : QtWindowFlags
        function windowModality : QtWindowModality
        function grabWindow ( const X , Y , Width , Height : integer ; AWidget : QWidgetH = nil ) : QPixmapH
        property ChildOfComplexWidget : TChildOfComplexWidget read FChildOfComplexWidget write FChildOfComplexWidget
        property Context : HDC read GetContext
        property DefaultFocusReason : QtFocusReason read FDefaultFocusReason write FDefaultFocusReason
        property HasCaret : Boolean read FHasCaret write SetHasCaret
        property HasPaint : Boolean read FHasPaint write FHasPaint
        property InResizeEvent : boolean read FInResizeEvent write FInResizeEvent
        property KeysToEat : TByteSet read FKeysToEat write FKeysToEat
        property LastCaretPos : TQtPoint read FLastCaretPos write SetLastCaretPos
        property ScrolledOffset : TPoint read getScrolledOffset
        property StyleSheet : WideString read GetStyleSheet write SetStyleSheet
        property PaintData : TPaintData read FPaintData write FPaintData
        property Palette : TQtWidgetPalette read GetPalette
        property Props [ AnIndex : String ] : pointer read GetProps write SetProps
        property TextColorRole : QPaletteColorRole read FTextColorRole write FTextColorRole
        property Widget : QWidgetH read GetWidget write SetWidget
        property WidgetColorRole : QPaletteColorRole read FWidgetColorRole write FWidgetColorRole
        property WidgetState : TQtWidgetStates read FWidgetState write FWidgetState
        public
        class procedure ConstraintsChange ( const AWinControl : TWinControl )

    { TQtAbstractSlider , inherited by TQtScrollBar, TQtTrackBar }

    TQtAbstractSlider = class ( TQtWidget ):
        private
        FSliderPressed : Boolean
        FSliderReleased : Boolean
        FRangeChangedHook : QAbstractSlider_hookH
        FSliderMovedHook : QAbstractSlider_hookH
        FSliderPressedHook : QAbstractSlider_hookH
        FSliderReleasedHook : QAbstractSlider_hookH
        FValueChangedHook : QAbstractSlider_hookH
        FActionTriggeredHook : QAbstractSlider_hookH
        protected
        function CreateWidget ( const AParams : TCreateParams ) : QWidgetH; override;
        public
        procedure AttachEvents; override;
        procedure DetachEvents; override;
        procedure SlotSliderMoved ( p1 : Integer ); cdecl; virtual;
        procedure SlotValueChanged ( p1 : Integer ); cdecl; virtual;
        procedure SlotActionTriggered ( action : Integer ); cdecl; virtual;
        procedure SlotRangeChanged ( minimum : Integer ; maximum : Integer ); cdecl; virtual;
        procedure SlotSliderPressed; cdecl;
        procedure SlotSliderReleased; cdecl; virtual;
        public
        function CanChangeFontColor : Boolean; override;
        function getInvertedAppereance : Boolean
        function getInvertedControls : Boolean
        function getOrientation : QtOrientation
        function getValue : Integer
        function getPageStep : Integer
        function getMin : Integer
        function getMax : Integer
        function getSingleStep : Integer
        function getSliderDown : Boolean
        function getSliderPosition : Integer
        function getTracking : Boolean

        procedure setInvertedAppereance ( p1 : Boolean ); virtual;
        procedure setInvertedControls ( p1 : Boolean ); virtual;
        procedure setMaximum ( p1 : Integer ); virtual;
        procedure setMinimum ( p1 : Integer ); virtual;
        procedure setOrientation ( p1 : QtOrientation ); virtual;
        procedure setPageStep ( p1 : Integer ); virtual;
        procedure setRange ( minimum : Integer ; maximum : Integer ); virtual;
        procedure setSingleStep ( p1 : Integer ); virtual;
        procedure setSliderDown ( p1 : Boolean ); virtual;
        procedure setSliderPosition ( p1 : Integer ); virtual;
        procedure setTracking ( p1 : Boolean ); virtual;
        procedure setValue ( p1 : Integer ); virtual;
        property SliderPressed : Boolean read FSliderPressed
        property SliderReleased : Boolean read FSliderReleased

    { TQtScrollBar }

    TQtScrollBar = class ( TQtAbstractSlider ):
        private
        FTrackPos : Integer
        protected
        function CreateWidget ( const AParams : TCreateParams ) : QWidgetH; override;
        public
        procedure preferredSize ( var PreferredWidth , PreferredHeight : integer ; {%H-} WithThemeSpace : Boolean ); override;
        procedure setFocusPolicy ( const APolicy : QtFocusPolicy ); override;
        procedure SlotSliderReleased; cdecl; override;
        function EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;
        procedure AttachEvents; override;
        property TrackPos : Integer read FTrackPos write FTrackPos

    { TQtFrame }

    TQtFrame = class ( TQtWidget ):
        private
        protected
        function CreateWidget ( const AParams : TCreateParams ) : QWidgetH; override;
        public
        function CanPaintBackground : Boolean; override;
        procedure SlotPaintBg ( Sender : QObjectH ; Event : QEventH ); cdecl; override;
        procedure setFocusPolicy ( const APolicy : QtFocusPolicy ); override;
        procedure setFrameStyle ( p1 : Integer )
        procedure setFrameShape ( p1 : QFrameShape )
        procedure setFrameShadow ( p1 : QFrameShadow )

    { TQtAbstractScrollArea }

    TQtAbstractScrollArea = class ( TQtFrame ):
        private
        function getScrollBarsPolicy ( AIndex : Boolean ) : QtScrollBarPolicy
        protected
        FHScrollbar : TQtScrollBar
        FVScrollbar : TQtScrollbar
        procedure setScrollBarPolicy ( AIndex : Boolean ; const AValue : QtScrollBarPolicy )
        public
        function EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;
        procedure grabMouse; override;
        function GetContainerWidget : QWidgetH; override;
        function getClientOffset : TPoint; override;
        function getClientBounds : TRect; override;
        function getScrollFrameOffset : Integer
        function getViewOrigin : TPoint
        function viewportWidget : QWidgetH
        function HBarAllocated : boolean
        function VBarAllocated : boolean
        function horizontalScrollBar : TQtScrollBar
        procedure InitializeAccessibility; override;
        function verticalScrollBar : TQtScrollBar
        procedure setFocusPolicy ( const APolicy : QtFocusPolicy ); override;
        procedure setHorizontalScrollBar ( AScrollBar : TQtScrollBar )
        procedure setVerticalScrollBar ( AScrollBar : TQtScrollBar )
        procedure setScrollStyle ( AScrollStyle : TScrollStyle )
        procedure SetNoMousePropagation ( Sender : QWidgetH ; const ANoMousePropagation : Boolean ); override;
        procedure DestroyNotify ( AWidget : TQtWidget ); override;
        destructor Destroy; override;
        procedure Update ( ARect : PRect = nil ); override;
        procedure UpdateRegion ( ARgn : QRegionH ); override;
        procedure Repaint ( ARect : PRect = nil ); override;
        property ScrollBarPolicy [ AIndex : Boolean ] : QtScrollBarPolicy read getScrollBarsPolicy write setScrollBarPolicy

    { TQtCustomControl }

    TQtCustomControl = class ( TQtAbstractScrollArea ):
        private
        FCornerWidget : TQtWidget
        FViewPortWidget : TQtViewPort
        FIMCaretPos : TPoint
        protected
        function CreateWidget ( const AParams : TCreateParams ) : QWidgetH; override;
        function ProcessArrowKeys : Boolean; override;
        public
        destructor Destroy; override;
        function EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;
        procedure ViewPortEventFilter ( event : QEventH ; retval : PBoolean ); cdecl;
        procedure Destroyed; cdecl; override;
        procedure DestroyNotify ( AWidget : TQtWidget ); override;
        public
        function CanAdjustClientRectOnResize : Boolean; override;
        function cornerWidget : TQtWidget
        procedure InitializeAccessibility; override;
        function MapToGlobal ( APt : TPoint ; const AWithScrollOffset : Boolean = False ) : TPoint; override;
        function MapFromGlobal ( APt : TPoint ; const AWithScrollOffset : Boolean = False ) : TPoint; override;
        function viewport : TQtViewPort
        procedure preferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;
        procedure setCornerWidget ( AWidget : TQtWidget )
        procedure setCursor ( const ACursor : QCursorH ); override;
        procedure setViewport ( const AViewPort : QWidgetH )
        procedure setVisible ( AVisible : Boolean ); override;
        procedure viewportNeeded; virtual;
        { Input Method Tweak }
        procedure viewportDelete; virtual;
        property IMCaretPos : TPoint read FIMCaretPos write FIMCaretPos

    { TQtViewPort }

    TQtViewPort = class ( TQtWidget ):
        private
        {when our viewport is invisible then we must keep track of scrolling. issue #29239}
        FInvisibleX : integer
        FInvisibleY : integer
        public
        function CanPaintBackground : Boolean; override;
        function EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;
        procedure InitializeWidget; override;
        procedure scroll ( dx , dy : integer ; ARect : PRect = nil ); override;
        procedure stackUnder ( AWidget : QWidgetH ); override;

    { TQtGraphicView }

    TQtGraphicsView = class ( TQtAbstractScrollArea ):
        protected
        function CreateWidget ( const AParams : TCreateParams ) : QWidgetH; override;

    { TQtArrow }

    TQtArrow = class ( TQtFrame ):
        protected
        function CreateWidget ( const AParams : TCreateParams ) : QWidgetH; override;
        public
        ArrowType : Integer

    { TQtAbstractButton }

    TQtAbstractButton = class ( TQtWidget ):
        protected
        function ProcessArrowKeys : Boolean; override;
        public
        function CanPaintBackground : Boolean; override;
        function getIconSize : TSize; virtual;
        function getText : WideString; override;
        procedure setIcon ( AIcon : QIconH ); virtual;
        procedure setIconSize ( Size : PSize ); virtual;
        procedure setShortcut ( AShortCutK1 , AShortCutK2 : TShortcut )
        procedure setText ( const W : WideString ); override;
        procedure Toggle
        function isChecked : Boolean
        function isDown : Boolean
        procedure setCheckable ( p1 : Boolean )
        procedure setChecked ( p1 : Boolean )
        procedure setDefaultColorRoles; override;
        procedure setDown ( p1 : Boolean )
        procedure SignalPressed; cdecl;
        procedure SignalReleased; cdecl;
        procedure SignalClicked ( {%H-} Checked : Boolean = False ); cdecl;
        procedure SignalClicked2; cdecl;

    { TQtPushButton }

    TQtPushButton = class ( TQtAbstractButton ):
        private
        FClickedHook : QAbstractButton_hookH
        FToggledHook : QAbstractButton_hookH
        procedure PushButtonUnblock ( Data : PtrInt )
        protected
        function CreateWidget ( const AParams : TCreateParams ) : QWidgetH; override;
        public
        procedure preferredSize ( var PreferredWidth , PreferredHeight : integer ; {%H-} WithThemeSpace : Boolean ); override;
        function EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;
        public
        procedure SetDefault ( const ADefault : Boolean )
        procedure AttachEvents; override;
        procedure DetachEvents; override;
        procedure SlotClicked; cdecl; virtual;
        procedure SlotToggled ( {%H-} AChecked : Boolean ); cdecl; virtual;

    { TQtBitBtn }

    TQtBitBtn = class ( TQtPushButton ):
        private
        FGlyphLayout : Integer
        FIcon : QIconH
        FIconSize : TSize
        protected
        function CreateWidget ( const AParams : TCreateParams ) : QWidgetH; override;
        public
        destructor Destroy; override;
        function EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;
        procedure preferredSize ( var PreferredWidth , PreferredHeight : integer ; {%H-} WithThemeSpace : Boolean ); override;
        function getIconSize : TSize; override;
        function getText : WideString; override;
        procedure setIcon ( AIcon : QIconH ); override;
        procedure setIconSize ( Size : PSize ); override;
        procedure setText ( const W : WideString ); override;
        property GlyphLayout : Integer read FGlyphLayout write FGlyphLayout

    { TQtToggleBox }

    TQtToggleBox = class ( TQtPushButton ):
        public
        procedure SlotClicked; cdecl; override;
        procedure SlotToggled ( {%H-} AChecked : Boolean ); cdecl; override;

    { TQtMainWindow }

    TQtMenuBar = class
    TQtToolBar = class
    TQtStatusBar = class

    { TQtMDIArea }

    TQtMDIArea = class ( TQtAbstractScrollArea ):
        private
        FViewPortEventHook : QObject_hookH
        FSubWindowActivationHook : QMdiArea_hookH
        procedure SubWindowActivated ( AWindow : QMDISubWindowH ); cdecl;
        protected
        function ScrollViewEventFilter ( Sender : QObjectH ; Event : QEventH ) : boolean; cdecl;
        public
        constructor Create ( const AParent : QWidgetH ); overload;
        destructor Destroy; override;
        function getClientOffset : TPoint; override;
        function EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;
        procedure AttachEvents; override;
        procedure DetachEvents; override;
        function ActiveSubWindow : QMdiSubWindowH
        procedure ActivateSubWindow ( AMdiWindow : QMdiSubWindowH )

    {$IFDEF QTSCROLLABLEFORMS}
    { TQtWindowArea }

    {Scrollbars on qt forms}
    TQtWindowArea = class ( TQtAbstractScrollArea ):
        private
        FViewPortEventHook : QObject_hookH
        public
        procedure AttachEvents; override;
        function CanAdjustClientRectOnResize : Boolean; override;
        procedure DetachEvents; override;
        function MapToGlobal ( APt : TPoint ; const AWithScrollOffset : Boolean = False ) : TPoint; override;
        {abstractscrollarea events}
        procedure scroll ( dx , dy : integer ; ARect : PRect = nil ); override;
        {viewport events}
        function EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;
        function ScrollViewEventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl;
        function getWindowState : QtWindowStates; override;
    {$ENDIF}

    TQtMainWindow = class ( TQtWidget ):
        private
        FMenuBar : TQtMenuBar
        FBlocked : Boolean
        FFirstPaintEvent : boolean
        FIsFrameWindow : Boolean
        LayoutWidget : QBoxLayoutH
        FCWEventHook : QObject_hookH
        FShowOnTaskBar : Boolean
        FPopupParent : QWidgetH
        FMDIStateHook : QMdiSubWindow_hookH
        protected
        function CreateWidget ( const {%H-} AParams : TCreateParams ) : QWidgetH; override;
        procedure ChangeParent ( NewParent : QWidgetH )
        procedure UpdateParent
        public
        QtFormBorderStyle : Integer
        QtFormStyle : Integer
        IsMainForm : Boolean
        MDIAreaHandle : TQtMDIArea
        // valid only if we are fsMDIForm
        MDIChildArea : TQtMDIArea
        // valid only if we are fsMDIChild
        ToolBar : TQtToolBar
        {$IFDEF QTSCROLLABLEFORMS}
        ScrollArea : TQtWindowArea
        {$ENDIF}
        destructor Destroy; override;
        procedure BeginUpdate; override;
        procedure EndUpdate; override;
        procedure Activate; override;
        function CanAdjustClientRectOnResize : Boolean; override;
        function MenuBarNeeded : TQtMenuBar
        function getAcceptDropFiles : Boolean; override;
        function GetContainerWidget : QWidgetH; override;
        procedure grabMouse; override;
        function getClientBounds : TRect; override;
        function getClientOffset : TPoint; override;
        function getText : WideString; override;
        function getTextStatic : Boolean; override;
        function MapToGlobal ( APt : TPoint ; const AWithScrollOffset : Boolean = False ) : TPoint; override;
        procedure Update ( ARect : PRect = nil ); override;
        procedure UpdateRegion ( ARgn : QRegionH ); override;
        procedure Repaint ( ARect : PRect = nil ); override;
        function GetClientRectFix ( ) : TSize
        procedure Resize ( ANewWidth , ANewHeight : Integer ); override;
        procedure setText ( const W : WideString ); override;
        procedure setMenuBar ( AMenuBar : QMenuBarH )
        function EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;
        procedure MDIChildWindowStateChanged ( AOldState : QtWindowStates ; ANewState : QtWindowStates ); cdecl;
        function IsMdiChild : Boolean
        function IsModal : Boolean
        function MdiChildCount : integer
        procedure OffsetMousePos ( APoint : PQtPoint ); override;
        procedure setAcceptDropFiles ( AValue : Boolean )
        procedure setColor ( const Value : PQColor ); override;
        procedure setFocusPolicy ( const APolicy : QtFocusPolicy ); override;
        procedure SlotActivateWindow ( vActivate : Boolean ); cdecl;
        procedure slotWindowStateChange; cdecl;
        procedure setShowInTaskBar ( AValue : Boolean )
        procedure setRealPopupParent ( NewParent : QWidgetH )
        property Blocked : Boolean read FBlocked write FBlocked
        property IsFrameWindow : Boolean read FIsFrameWindow write FIsFrameWindow
        {check if our LCLObject is TCustomFrame}
        property FirstPaintEvent : boolean read FFirstPaintEvent write FFirstPaintEvent
        {only for x11 - if firstpaintevent arrived we are 100% sure that frame is 100% accurate}
        property MenuBar : TQtMenuBar read FMenuBar
        property PopupParent : QWidgetH read FPopupParent
        property ShowOnTaskBar : Boolean read FShowOnTaskBar
        public
        function WinIDNeeded : boolean; override;
        procedure AttachEvents; override;
        procedure DetachEvents; override;
        function CWEventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl;

    { TQtHintWindow }

    TQtHintWindow = class ( TQtMainWindow ):
        private
        FNeedRestoreVisible : Boolean
        protected
        function CreateWidget ( const AParams : TCreateParams ) : QWidgetH; override;
        public
        function WinIDNeeded : boolean; override;
        procedure InitializeWidget; override;
        procedure DeInitializeWidget; override;
        function CanPaintBackground : Boolean; override;
        procedure SetDefaultColorRoles; override;
        procedure setVisible ( AVisible : Boolean ); override;
        property NeedRestoreVisible : Boolean read FNeedRestoreVisible write FNeedRestoreVisible

    { TQtStaticText }

    TQtStaticText = class ( TQtFrame ):
        private
        function GetWordWrap : Boolean
        procedure SetWordWrap ( AValue : Boolean )
        protected
        function CreateWidget ( const AParams : TCreateParams ) : QWidgetH; override;
        public
        function CanPaintBackground : Boolean; override;
        function getText : WideString; override;
        procedure setText ( const W : WideString ); override;
        procedure setAlignment ( const AAlignment : QtAlignment )
        property WordWrap : Boolean read GetWordWrap write SetWordWrap

    { TQtCheckBox }

    TQtCheckBox = class ( TQtAbstractButton ):
        private
        FStateChangedHook : QCheckBox_hookH
        protected
        function CreateWidget ( const AParams : TCreateParams ) : QWidgetH; override;
        public
        function CheckState : QtCheckState
        procedure setCheckState ( state : QtCheckState )
        procedure setTriState ( AAllowGrayed : Boolean )
        public
        procedure AttachEvents; override;
        procedure DetachEvents; override;
        procedure signalStateChanged ( p1 : Integer ); cdecl;

    { TQtRadioButton }

    TQtRadioButton = class ( TQtAbstractButton ):
        private
        FToggledHook : QAbstractButton_hookH
        protected
        function CreateWidget ( const AParams : TCreateParams ) : QWidgetH; override;
        public
        procedure AttachEvents; override;
        procedure DetachEvents; override;
        procedure SignalToggled ( Checked : Boolean ); cdecl;
        function EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;

    { TQtGroupBox }

    TQtGroupBox = class ( TQtWidget ):
        private
        FGroupBoxType : TQtGroupBoxType
        FCWEventHook : QObject_hookH
        function GetCheckBoxState : boolean
        function GetCheckBoxVisible : boolean
        procedure SetCheckBoxState ( AValue : boolean )
        procedure SetCheckBoxVisible ( AValue : boolean )
        procedure setLayoutThemeMargins ( ALayout : QLayoutH ; AWidget : QWidgetH )
        protected
        function CreateWidget ( const AParams : TCreateParams ) : QWidgetH; override;
        public
        procedure AttachEvents; override;
        procedure DetachEvents; override;
        function CanPaintBackground : Boolean; override;
        function EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;
        function getClientBounds : TRect; override;
        function getText : WideString; override;
        procedure preferredSize ( var PreferredWidth , PreferredHeight : integer ; {%H-} WithThemeSpace : Boolean ); override;
        procedure setText ( const W : WideString ); override;
        procedure setFocusPolicy ( const APolicy : QtFocusPolicy ); override;
        procedure Update ( ARect : PRect = nil ); override;
        procedure UpdateRegion ( ARgn : QRegionH ); override;
        procedure Repaint ( ARect : PRect = nil ); override;
        property GroupBoxType : TQtGroupBoxType read FGroupBoxType write FGroupBoxType
        property CheckBoxState : boolean read GetCheckBoxState write SetCheckBoxState
        property CheckBoxVisible : boolean read GetCheckBoxVisible write SetCheckBoxVisible

    { TQtToolBar }

    TQtToolBar = class ( TQtWidget ):
        private
        protected
        function CreateWidget ( const AParams : TCreateParams ) : QWidgetH; override;

    { TQtToolButton }

    TQtToolButton = class ( TQtAbstractButton ):
        private
        protected
        function CreateWidget ( const AParams : TCreateParams ) : QWidgetH; override;

    { TQtTrackBar }

    TQtTrackBar = class ( TQtAbstractSlider ):
        protected
        function CreateWidget ( const AParams : TCreateParams ) : QWidgetH; override;
        public
        function getTickInterval : Integer
        procedure setTickPosition ( Value : QSliderTickPosition )
        procedure setTickInterval ( Value : Integer )
        public
        procedure AttachEvents; override;
        procedure SlotSliderMoved ( p1 : Integer ); cdecl; override;
        procedure SlotValueChanged ( p1 : Integer ); cdecl; override;

    { TQtLineEdit }

    TQtLineEdit = class ( TQtWidget , IQtEdit ):
        private
        FCachedSelectionLen : integer
        FCachedSelectionStart : integer
        FNumbersOnly : boolean
        FIntValidator : QIntValidatorH
        FTextChanged : QLineEdit_hookH
        function getTextMargins : TRect
        procedure SetNumbersOnly ( AValue : boolean )
        procedure setTextMargins ( ARect : TRect )
        protected
        function CreateWidget ( const AParams : TCreateParams ) : QWidgetH; override;
        procedure setTextHint ( const ATextHint : string )
        public
        function getAlignment : QtAlignment
        function getCursorPosition : TPoint
        function getMaxLength : Integer
        function getSelectedText : WideString
        function getSelectionStart : Integer
        function getSelectionLength : Integer
        function getText : WideString; override;
        function getTextStatic : Boolean; override;
        function isUndoAvailable : Boolean
        function hasSelectedText : Boolean
        procedure selectAll
        procedure setAlignment ( const AAlignment : QtAlignment )
        procedure setBorder ( const ABorder : Boolean )
        procedure setCursorPosition ( const ACursorPosition : Integer )
        procedure setDefaultColorRoles; override;
        procedure setEchoMode ( const AMode : QLineEditEchoMode )
        procedure setInputMask ( const AMask : WideString )
        procedure setMaxLength ( const ALength : Integer )
        procedure setReadOnly ( const AReadOnly : Boolean )
        procedure setSelection ( const AStart , ALength : Integer )
        procedure setText ( const AText : WideString ); override;
        procedure Cut
        procedure Copy
        procedure Paste
        procedure Undo
        public
        destructor Destroy; override;
        procedure AttachEvents; override;
        procedure DetachEvents; override;
        function EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;
        procedure preferredSize ( var PreferredWidth , PreferredHeight : integer ; {%H-} WithThemeSpace : Boolean ); override;
        procedure SignalTextChanged ( p1 : PWideString ); cdecl;
        property CachedSelectionStart : integer read FCachedSelectionStart write FCachedSelectionStart
        property CachedSelectionLen : integer read FCachedSelectionLen write FCachedSelectionLen
        property NumbersOnly : boolean read FNumbersOnly write SetNumbersOnly
        property TextMargins : TRect read GetTextMargins write SetTextMargins

    { TQtTextEdit }

    TQtTextEdit = class ( TQtAbstractScrollArea , IQtEdit ):
        private
        FViewportEventHook : QObject_hookH
        FUndoAvailableHook : QTextEdit_hookH
        FTextChangedHook : QTextEdit_hookH
        FUndoAvailable : Boolean
        function GetAcceptRichText : Boolean
        procedure SetAcceptRichText ( AValue : Boolean )
        protected
        function CreateWidget ( const AParams : TCreateParams ) : QWidgetH; override;
        procedure setTextHint ( const ATextHint : string )
        public
        FList : TStrings
        procedure Append ( const AStr : WideString )
        procedure ClearText
        function getAlignment : QtAlignment
        function getBlockCount : Integer
        function getCursorPosition : TPoint
        function getMaxLength : Integer
        function getText : WideString; override;
        function getTextStatic : Boolean; override;
        function getSelectionStart : Integer
        function getSelectionEnd : Integer
        function getSelectionLength : Integer
        procedure appendLine ( AText : WideString )
        procedure insertLine ( const AIndex : integer ; AText : WideString )
        function isUndoAvailable : Boolean
        procedure removeLine ( const AIndex : integer )
        procedure setAlignment ( const AAlignment : QtAlignment )
        procedure setBorder ( const ABorder : Boolean )
        procedure setCursorPosition ( const ACursorPosition : Integer )
        procedure setCursorPosition ( const APoint : TPoint )
        procedure setDefaultColorRoles; override;
        procedure setEchoMode ( const AMode : QLineEditEchoMode )
        procedure setLineWrapMode ( const AMode : QTextEditLineWrapMode )
        procedure setMaxLength ( const ALength : Integer )
        procedure setLineText ( const AIndex : integer ; AText : WideString )
        procedure setText ( const AText : WideString ); override;
        procedure setReadOnly ( const AReadOnly : Boolean )
        procedure setSelection ( const AStart , ALength : Integer )
        procedure setTabChangesFocus ( const AValue : Boolean )
        procedure Cut
        procedure Copy
        procedure Paste
        procedure Undo
        public
        procedure AttachEvents; override;
        procedure DetachEvents; override;
        function viewportEventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl;
        function getContextMenuPolicy : QtContextMenuPolicy; override;
        procedure setContextMenuPolicy ( const AValue : QtContextMenuPolicy ); override;
        procedure SignalUndoAvailable ( b : Boolean ); cdecl;
        procedure SignalTextChanged ( ); cdecl;
        property AcceptRichText : Boolean read GetAcceptRichText write SetAcceptRichText

    { TQtTabBar }
    TQtTabBar = class ( TQtWidget ):
        private
        FSavedIndexOnPageChanging : Integer
        // used to handle OnPageChanging AllowChange param
        FTabBarChangedHook : QTabBar_hookH
        FTabBarMovedHook : QTabBar_hookH
        public
        procedure AttachEvents; override;
        procedure DetachEvents; override;
        function GetTabRect ( const AIndex : integer ) : TRect
        // under some themes tabs doesn't start at 0,0 (eg. MacOSX)
        function TabBarOffset : TPoint
        procedure SignalTabBarMoved ( fromIndex : integer ; toIndex : Integer ); cdecl;
        procedure SignalTabBarCurrentChanged ( Index : Integer ); cdecl;
        function SlotTabBarMouse ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl;
        function EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;
        procedure SetTabFontColor ( AIndex : Integer ; AColor : TQColor )

    { TQtTabWidget }

    TQtTabWidget = class ( TQtWidget ):
        private
        FCurrentChangedHook : QTabWidget_hookH
        FCloseRequestedHook : QTabWidget_hookH
        FStackedWidgetHook : QObject_hookH
        FSwitchTabsByKeyboard : boolean
        FTabBar : TQtTabBar
        FStackWidget : QWidgetH
        function getShowTabs : Boolean
        function getStackWidget : QWidgetH
        function getTabBar : TQtTabBar
        procedure setShowTabs ( const AValue : Boolean )
        protected
        function CreateWidget ( const AParams : TCreateParams ) : QWidgetH; override;
        public
        destructor Destroy; override;
        procedure DestroyNotify ( AWidget : TQtWidget ); override;
        procedure AttachEvents; override;
        procedure DetachEvents; override;
        function EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;
        procedure SignalCurrentChanged ( Index : Integer ); cdecl;
        procedure SignalCloseRequested ( Index : Integer ); cdecl;
        public
        function indexOf ( const AWidget : QWidgetH ) : integer
        function insertTab ( index : Integer ; page : QWidgetH ; p2 : WideString ) : Integer; overload;
        function insertTab ( index : Integer ; page : QWidgetH ; icon : QIconH ; p2 : WideString ) : Integer; overload;
        function getCount : Integer
        function getClientBounds : TRect; override;
        function getCurrentIndex : Integer
        function GetLCLPageIndex ( AIndex : Integer ) : Integer
        function getTabPosition : QTabWidgetTabPosition
        procedure removeTab ( AIndex : Integer )
        procedure setCurrentIndex ( AIndex : Integer )
        procedure setCurrentWidget ( APage : TQtWidget ; const AIsMoved : Boolean )
        procedure setTabPosition ( ATabPosition : QTabWidgetTabPosition )
        procedure setTabIcon ( index : Integer ; icon : QIconH )
        procedure setTabText ( index : Integer ; p2 : WideString )
        procedure setTabSize ( const AHeight , AWidth : integer )
        procedure setTabsClosable ( AValue : Boolean )
        function tabAt ( APoint : TPoint ) : Integer

        property ShowTabs : Boolean read getShowTabs write setShowTabs
        property TabBar : TQtTabBar read getTabBar
        property StackWidget : QWidgetH read getStackWidget
        property SwitchTabsByKeyboard : boolean read FSwitchTabsByKeyboard write FSwitchTabsByKeyboard

    { TQtComboBox }

    TQtComboBox = class ( TQtWidget , IQtEdit ):
        private
        FKeyEnterFix : boolean
        {issue #31574}
        FMouseFixPos : TQtPoint
        // hooks
        FChangeHook : QComboBox_hookH
        FActivateHook : QComboBox_hookH
        FOwnerDrawn : Boolean
        FSelectHook : QComboBox_hookH
        FDropListEventHook : QObject_hookH
        // parts
        FLineEdit : TQtLineEdit
        FDropList : TQtListWidget
        FDropListVisibleInternal : Boolean
        function GetDropList : TQtListWidget
        function GetLineEdit : TQtLineEdit
        procedure InternalIntfGetItems
        // calls TCustomComboBox(LCLObject).IntfGetItems
        procedure SetOwnerDrawn ( const AValue : Boolean )
        procedure slotPaintCombo ( Sender : QObjectH ; Event : QEventH ); cdecl;
        protected
        // IQtEdit implementation
        function CreateWidget ( const AParams : TCreateParams ) : QWidgetH; override;
        function getCursorPosition : TPoint
        function getMaxLength : Integer
        function getSelectionStart : Integer
        function getSelectionLength : Integer
        function isUndoAvailable : Boolean
        procedure setEchoMode ( const AMode : QLineEditEchoMode )
        procedure setMaxLength ( const ALength : Integer )
        procedure setReadOnly ( const AReadOnly : Boolean )
        procedure setSelection ( const AStart , ALength : Integer )
        procedure setCursorPosition ( const ACursorPosition : Integer )
        procedure setTextHint ( const ATextHint : string )
        procedure Cut
        procedure Copy
        procedure Paste
        procedure Undo
        public
        FList : TStrings
        destructor Destroy; override;
        procedure DestroyNotify ( AWidget : TQtWidget ); override;
        procedure ClearItems
        procedure setBorder ( const ABorder : Boolean )
        function currentIndex : Integer
        function findText ( AText : WideString ) : Integer
        function getDroppedDown : Boolean
        function getEditable : Boolean
        function getItemText ( AIndex : Integer ) : WideString
        function getMaxVisibleItems : Integer
        function getText : WideString; override;
        function getTextStatic : Boolean; override;
        procedure insertItem ( AIndex : Integer ; AText : String ); overload;
        procedure insertItem ( AIndex : Integer ; AText : PWideString ); overload;
        procedure setCurrentIndex ( index : Integer )
        procedure setDefaultColorRoles; override;
        procedure setDroppedDown ( const ADroppedDown : Boolean )
        procedure setMaxVisibleItems ( ACount : Integer )
        procedure setEditable ( const AValue : Boolean )
        procedure setItemText ( AIndex : Integer ; AText : String )
        procedure setText ( const W : WideString ); override;
        procedure removeItem ( AIndex : Integer )

        property DropList : TQtListWidget read GetDropList
        property LineEdit : TQtLineEdit read GetLineEdit
        property OwnerDrawn : Boolean read FOwnerDrawn write SetOwnerDrawn
        public
        procedure AttachEvents; override;
        procedure DetachEvents; override;
        function EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;
        procedure preferredSize ( var PreferredWidth , PreferredHeight : integer ; {%H-} WithThemeSpace : Boolean ); override;
        procedure grabMouse; override;
        procedure SlotActivate ( index : Integer ); cdecl;
        procedure SlotChange ( p1 : PWideString ); cdecl;
        procedure SlotSelect ( index : Integer ); cdecl;
        procedure SlotDropListVisibility ( AVisible : Boolean ); cdecl;
        procedure FixMouseUp
        // qt eats MouseRelease event when popup is shown, so we'll fix it

    { TQtAbstractSpinBox}

    TQtAbstractSpinBox = class ( TQtWidget , IQtEdit ):
        private
        {$IF DEFINED(CPU64) AND NOT DEFINED(WIN64)}
        FParentShowPassed : PtrInt
        {$ENDIF}
        FEditingFinishedHook : QAbstractSpinBox_hookH
        FLineEditHook : QObject_hookH
        FTextChangedHook : QLineEdit_hookH
        // parts
        FLineEdit : QLineEditH
        FTextChangedByValueChanged : Boolean
        FMouseCaptureFix : boolean
        {issue #40725}
        function GetLineEdit : QLineEditH
        function LineEditEventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl;
        protected
        // IQtEdit implementation
        function CreateWidget ( const AParams : TCreateParams ) : QWidgetH; override;
        function getCursorPosition : TPoint
        function getMaxLength : Integer
        function getSelectionStart : Integer
        function getSelectionLength : Integer
        function isUndoAvailable : Boolean
        procedure setEchoMode ( const AMode : QLineEditEchoMode )
        procedure setMaxLength ( const ALength : Integer )
        procedure setSelection ( const AStart , ALength : Integer )
        procedure setCursorPosition ( const ACursorPosition : Integer )
        procedure SignalLineEditTextChanged ( AnonParam1 : PWideString ); virtual; cdecl;
        procedure setTextHint ( const ATextHint : string )
        procedure Cut
        procedure Copy
        procedure Paste
        procedure Undo
        property TextChangedByValueChanged : Boolean read FTextChangedByValueChanged write FTextChangedByValueChanged
        public
        function getValue : Double; virtual; abstract;
        function getReadOnly : Boolean
        function getText : WideString; override;
        function getTextStatic : Boolean; override;
        procedure grabMouse; override;
        procedure setAlignment ( const AAlignment : QtAlignment )
        procedure setBorder ( const ABorder : Boolean )
        procedure setDefaultColorRoles; override;
        procedure setFocusPolicy ( const APolicy : QtFocusPolicy ); override;
        procedure setMinimum ( const v : Double ); virtual; abstract;
        procedure setMaximum ( const v : Double ); virtual; abstract;
        procedure setSingleStep ( const v : Double ); virtual; abstract;
        procedure setReadOnly ( const r : Boolean )
        procedure setValue ( const v : Double ); virtual; abstract;
        procedure setText ( const W : WideString ); override;
        property LineEdit : QLineEditH read GetLineEdit
        public
        procedure AttachEvents; override;
        procedure DetachEvents; override;
        function EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;
        procedure SignalEditingFinished; cdecl;

    { TQtFloatSpinBox }

    TQtFloatSpinBox = class ( TQtAbstractSpinBox ):
        private
        FValue : Double
        FValueChangedHook : QDoubleSpinBox_hookH
        protected
        function CreateWidget ( const AParams : TCreateParams ) : QWidgetH; override;
        public
        function getValue : Double; override;
        procedure setDecimals ( const v : integer )
        procedure setMinimum ( const v : Double ); override;
        procedure setMaximum ( const v : Double ); override;
        procedure setSingleStep ( const v : Double ); override;
        procedure setValue ( const v : Double ); override;
        public
        procedure AttachEvents; override;
        procedure DetachEvents; override;
        procedure SignalValueChanged ( p1 : Double ); cdecl;

    { TQtSpinBox }

    TQtSpinBox = class ( TQtAbstractSpinBox ):
        private
        FValue : Integer
        FValueChangedHook : QSpinBox_hookH
        protected
        function CreateWidget ( const AParams : TCreateParams ) : QWidgetH; override;
        public
        function getValue : Double; override;
        procedure setMinimum ( const v : Double ); override;
        procedure setMaximum ( const v : Double ); override;
        procedure setSingleStep ( const v : Double ); override;
        procedure setValue ( const v : Double ); override;
        public
        procedure AttachEvents; override;
        procedure DetachEvents; override;
        procedure SignalValueChanged ( p1 : Integer ); cdecl;

    { TQtAbstractItemView }

    TQtAbstractItemView = class ( TQtAbstractScrollArea ):
        private
        FAllowGrayed : boolean
        FSavedEvent : QMouseEventH
        FSavedEventTimer : QTimerH
        FSavedEventTimerHook : QTimer_hookH
        FCheckable : boolean
        FHideSelection : Boolean
        FOldDelegate : QAbstractItemDelegateH
        FNewDelegate : QLCLItemDelegateH
        FOwnerData : Boolean
        FSignalActivated : QAbstractItemView_hookH
        FSignalClicked : QAbstractItemView_hookH
        FSignalDoubleClicked : QAbstractItemView_hookH
        FSignalEntered : QAbstractItemView_hookH
        FSignalPressed : QAbstractItemView_hookH
        FSignalViewportEntered : QAbstractItemView_hookH
        FAbstractItemViewportEventHook : QObject_hookH
        FSyncingItems : Boolean
        FViewStyle : Integer
        function getIconSize : TSize
        function GetOwnerDrawn : Boolean
        procedure setIconSize ( const AValue : TSize )
        procedure SetOwnerDrawn ( const AValue : Boolean )
        protected
        function GetItemFlags ( AIndex : Integer ) : QtItemFlags; virtual;
        procedure SetItemFlags ( AIndex : Integer ; AValue : QtItemFlags ); virtual;
        procedure OwnerDataNeeded ( ARect : TRect ); virtual;
        procedure PostponedMouseRelease ( AEvent : QEventH ); virtual;
        procedure PostponedMouseReleaseTimerEvent ( ); cdecl; virtual;
        public
        constructor Create ( const AWinControl : TWinControl ; const AParams : TCreateParams ); override;
        destructor Destroy; override;
        procedure signalActivated ( index : QModelIndexH ); cdecl; virtual;
        procedure signalClicked ( index : QModelIndexH ); cdecl; virtual;
        procedure signalDoubleClicked ( index : QModelIndexH ); cdecl; virtual;
        procedure signalEntered ( index : QModelIndexH ); cdecl; virtual;
        procedure signalPressed ( index : QModelIndexH ); cdecl; virtual;
        procedure signalViewportEntered; cdecl; virtual;
        procedure AttachEvents; override;
        procedure DetachEvents; override;
        function itemViewViewportEventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; virtual;
        procedure setDefaultColorRoles; override;
        public
        procedure clearSelection; virtual;
        function getModel : QAbstractItemModelH
        function getRowHeight ( ARowIndex : integer ) : integer
        function getSelectionMode : QAbstractItemViewSelectionMode
        function getTopItem : integer; virtual;
        function getVisibleRowCount ( const AFirstVisibleOnly : boolean = false ) : integer; virtual;
        procedure modelIndex ( retval : QModelIndexH ; row , column : Integer ; parent : QModelIndexH = nil )
        function visualRect ( Index : QModelIndexH ) : TRect
        procedure setEditTriggers ( ATriggers : QAbstractItemViewEditTriggers )
        procedure setSelectionMode ( AMode : QAbstractItemViewSelectionMode ); virtual;
        procedure setSelectionBehavior ( ABehavior : QAbstractItemViewSelectionBehavior )
        procedure setWordWrap ( const AValue : Boolean ); virtual;
        property AllowGrayed : boolean read FAllowGrayed write FAllowGrayed
        property Checkable : boolean read FCheckable write FCheckable
        property HideSelection : Boolean read FHideSelection write FHideSelection
        property IconSize : TSize read getIconSize write setIconSize
        property ItemFlags [ AIndex : Integer ] : QtItemFlags read GetItemFlags write SetItemFlags
        property OwnerDrawn : Boolean read GetOwnerDrawn write SetOwnerDrawn
        property OwnerData : Boolean read FOwnerData write FOwnerData
        property SyncingItems : Boolean read FSyncingItems write FSyncingItems
        property ViewStyle : Integer read FViewStyle write FViewStyle
        public
        procedure ItemDelegateSizeHint ( option : QStyleOptionViewItemH ; index : QModelIndexH ; Size : PSize ); cdecl; virtual;
        procedure ItemDelegatePaint ( painter : QPainterH ; option : QStyleOptionViewItemH ; index : QModelIndexH ); cdecl; virtual;

    { TQtListView }

    TQtListView = class ( TQtAbstractItemView ):
        private
        function getBatchSize : integer
        function getGridSize : TSize
        function getSpacing : Integer
        procedure setBatchSize ( const AValue : integer )
        procedure setSpacing ( const AValue : integer )
        procedure setGridSize ( const AValue : TSize )
        public
        procedure setLayoutMode ( const ALayoutMode : QListViewLayoutMode )
        procedure setMovement ( const AMovement : QListViewMovement )
        procedure setResizeMode ( const AResizeMode : QListViewResizeMode )
        procedure setUniformItemSizes ( const AEnable : Boolean )
        procedure setViewFlow ( const AFlow : QListViewFlow )
        procedure setViewMode ( const AMode : QListViewViewMode )
        procedure setWordWrap ( const AValue : Boolean ); override;
        procedure setWrapping ( const AWrapping : Boolean )
        procedure LayoutItems
        property BatchSize : integer read getBatchSize write setBatchSize
        property GridSize : TSize read getGridSize write setGridSize
        property Spacing : Integer read getSpacing write setSpacing

    { TQtListWidget }

    TQtListWidget = class ( TQtListView ):
        private
        FCheckBoxClicked : Boolean
        FSavedSelection : TPtrIntArray
        FCurrentItemChangedHook : QListWidget_hookH
        FSelectionChangeHook : QListWidget_hookH
        FItemClickedHook : QListWidget_hookH
        FItemTextChangedHook : QListWidget_hookH
        FDelayedCheckItem : QListWidgetItemH
        FDontPassSelChange : Boolean
        procedure HandleCheckChangedEvent ( const AMousePos : TQtPoint ; AItem : QListWidgetItemH ; AEvent : QEventH )
        function GetItemChecked ( AIndex : Integer ) : Boolean
        function getItemCount : Integer
        function GetItemEnabled ( AIndex : Integer ) : Boolean
        function GetSelected ( AIndex : Integer ) : Boolean
        procedure SetItemChecked ( AIndex : Integer ; AValue : Boolean )
        procedure setItemCount ( const AValue : Integer )
        procedure SetItemEnabled ( AIndex : Integer ; AValue : Boolean )
        procedure SetSelected ( AIndex : Integer ; AValue : Boolean )
        protected
        function CreateWidget ( const AParams : TCreateParams ) : QWidgetH; override;
        procedure OwnerDataNeeded ( ARect : TRect ); override;
        function GetItemFlags ( AIndex : Integer ) : QtItemFlags; override;
        procedure SetItemFlags ( AIndex : Integer ; AValue : QtItemFlags ); override;
        procedure SetItemLastCheckState ( AItem : QListWidgetItemH )
        procedure SetItemLastCheckStateInternal ( AItem : QListWidgetItemH ; AState : QtCheckState )
        procedure SetNextStateMap ( AItem : QListWidgetItemH ); virtual;
        public
        FList : TStrings
        public
        procedure AttachEvents; override;
        procedure DetachEvents; override;
        procedure InitializeWidget; override;
        function EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;
        function itemViewViewportEventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;
        procedure signalCurrentItemChanged ( current : QListWidgetItemH ; previous : QListWidgetItemH ); cdecl; virtual;
        procedure signalItemTextChanged ( ANewText : PWideString ); cdecl; virtual;
        procedure signalItemClicked ( item : QListWidgetItemH ); cdecl; virtual;
        procedure signalSelectionChanged ( ); cdecl; virtual;
        procedure ItemDelegatePaint ( painter : QPainterH ; option : QStyleOptionViewItemH ; index : QModelIndexH ); cdecl; override;
        public
        procedure clearSelection; override;
        procedure ClearItems
        function currentRow : Integer
        function currentItem : QListWidgetItemH
        function GetItemLastCheckState ( AItem : QListWidgetItemH ) : QtCheckState
        function IndexAt ( APoint : PQtPoint ) : Integer
        procedure insertItem ( AIndex : Integer ; AText : String ); overload;
        procedure insertItem ( AIndex : Integer ; AText : PWideString ); overload;
        function itemAt ( APoint : TPoint ) : QListWidgetItemH; overload;
        function itemAt ( x : Integer ; y : Integer ) : QListWidgetItemH; overload;
        function getItem ( AIndex : Integer ) : QListWidgetItemH
        function getItemSelected ( AItem : QListWidgetItemH ) : Boolean
        function getItemVisible ( AItem : QListWidgetItemH ) : Boolean
        function getRow ( AItem : QListWidgetItemH ) : integer
        function getSelCount : Integer
        function getTopItem : integer; override;
        function getVisibleRowCount ( const AFirstVisibleOnly : boolean = false ) : integer; override;
        function getVisualItemRect ( AItem : QListWidgetItemH ) : TRect
        function selectedItems : TPtrIntArray
        procedure setCurrentRow ( row : Integer )
        procedure setCurrentItem ( AItem : QListWidgetItemH ; const AIsSet : Boolean = True )
        procedure setItemText ( AIndex : Integer ; AText : String ); overload;
        procedure setItemText ( AIndex : Integer ; AText : String ; AAlignment : Integer ); overload;
        procedure setItemSelected ( AItem : QListWidgetItemH ; const ASelect : Boolean )
        procedure setItemVisible ( AItem : QListWidgetItemH ; const AVisible : Boolean )
        procedure setSelectionMode ( AMode : QAbstractItemViewSelectionMode ); override;
        procedure scrollToItem ( row : integer ; hint : QAbstractItemViewScrollHint )
        procedure removeItem ( AIndex : Integer )
        function rowCount : integer
        procedure ExchangeItems ( const AIndex1 , AIndex2 : Integer )
        procedure MoveItem ( const AFromIndex , AToIndex : Integer )
        property ItemCount : Integer read getItemCount write setItemCount
        property ItemChecked [ AIndex : Integer ] : Boolean read GetItemChecked write SetItemChecked
        property Enabled [ AIndex : Integer ] : Boolean read GetItemEnabled write SetItemEnabled
        property Selected [ AIndex : Integer ] : Boolean read GetSelected write SetSelected

    { TQtCheckListBox }

    TQtCheckListBox = class ( TQtListWidget ):
        private
        FItemChangedHook : QListWidget_hookH
        function GetItemCheckState ( AIndex : Integer ) : QtCheckState
        procedure SetItemCheckState ( AIndex : Integer ; AValue : QtCheckState )
        protected
        function CreateWidget ( const AParams : TCreateParams ) : QWidgetH; override;
        procedure SetNextStateMap ( AItem : QListWidgetItemH ); override;
        public
        procedure AttachEvents; override;
        procedure DetachEvents; override;
        function EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;
        function itemViewViewportEventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;
        procedure signalCurrentItemChanged ( current : QListWidgetItemH ; previous : QListWidgetItemH ); cdecl; override;
        procedure signalItemClicked ( item : QListWidgetItemH ); cdecl; override;
        procedure signalSelectionChanged ( ); cdecl; override;
        procedure signalItemChanged ( item : QListWidgetItemH ); cdecl;
        property ItemCheckState [ AIndex : Integer ] : QtCheckState read GetItemCheckState write SetItemCheckState

    { TQtHeaderView }

    TQtHeaderView = class ( TQtAbstractItemView ):
        private
        FSectionClicked : QHeaderView_hookH
        function getClickable : Boolean
        function getMinSectionSize : Integer
        procedure setClickable ( const AValue : Boolean )
        procedure setMinSectionSize ( const AValue : Integer )
        protected
        function CreateWidget ( const AParams : TCreateParams ) : QWidgetH; override;
        public
        procedure AttachEvents; override;
        procedure DetachEvents; override;
        function EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;
        function itemViewViewportEventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;
        procedure SignalSectionClicked ( logicalIndex : Integer ); cdecl;
        function getResizeMode ( AIndex : Integer ) : QHeaderViewResizeMode
        procedure setResizeMode ( AResizeMode : QHeaderViewResizeMode ); overload;
        procedure setResizeMode ( AIndex : Integer ; AResizeMode : QHeaderViewResizeMode ); overload;
        function sectionSize ( AIndex : Integer ) : Integer
        function sectionSizeHint ( AIndex : Integer ) : Integer
        procedure moveSection ( AFromIndex : Integer ; AToIndex : Integer )
        procedure resizeSection ( ASection : Integer ; ASize : Integer )
        procedure setHighlightSections ( AValue : Boolean )
        procedure setDefaultSectionSize ( AValue : Integer )
        function SortIndicatorOrder : QtSortOrder
        procedure SetSortIndicator ( const AColumn : Integer ; const AOrder : QtSortOrder )
        procedure SetSortIndicatorVisible ( AVisible : Boolean )
        procedure setStretchLastSection ( AValue : Boolean )
        property Clickable : Boolean read getClickable write setClickable
        property MinSectionSize : Integer read getMinSectionSize write setMinSectionSize

    { TQtTreeView }

    TQtTreeView = class ( TQtAbstractItemView ):
        private
        function getColVisible ( AIndex : Integer ) : Boolean
        function getColWidth ( AIndex : Integer ) : Integer
        function GetUniformRowHeights : Boolean
        procedure setColVisible ( AIndex : Integer ; const AValue : Boolean )
        procedure setColWidth ( AIndex : Integer ; const AValue : Integer )
        procedure SetUniformRowHeights ( const AValue : Boolean )
        protected
        function CreateWidget ( const AParams : TCreateParams ) : QWidgetH; override;
        public
        procedure setAllColumnsShowFocus ( AValue : Boolean )
        procedure setWordWrap ( const AValue : Boolean ); override;
        procedure setRootIsDecorated ( AValue : Boolean )
        property ColWidth [ AIndex : Integer ] : Integer read getColWidth write setColWidth
        property ColVisible [ AIndex : Integer ] : Boolean read getColVisible write setColVisible
        property UniformRowHeights : Boolean read GetUniformRowHeights write SetUniformRowHeights

    { TQtTreeWidget }

    TQtTreeWidget = class ( TQtTreeView ):
        private
        FSelection : TFPList
        FHeader : TQtHeaderView
        {$IFDEF TEST_QT_SORTING}
        // it can sort items only when LCL says so !
        FCanSort : Boolean ; FSorting : Boolean ; FSortChanged : QHeaderView_hookH
        {$ENDIF}
        FItemActivatedHook : QTreeWidget_hookH
        FItemEnteredHook : QTreeWidget_hookH
        FSelectionChangedHook : QTreeWidget_hookH
        FDelayedCheckItem : QTreeWidgetItemH

        procedure HandleCheckChangedEvent ( const AMousePos : TQtPoint ; AItem : QTreeWidgetItemH ; AEvent : QEventH )

        function GetItemLastCheckStateInternal ( AItem : QTreeWidgetItemH ) : QtCheckState
        procedure SetItemLastCheckStateInternal ( AItem : QTreeWidgetItemH ; AState : QtCheckState )

        function getColCount : Integer
        function getHeader : TQtHeaderView
        function GetItemChecked ( AIndex : Integer ) : Boolean
        function getItemCount : Integer
        function getMaxColSize ( ACol : Integer ) : Integer
        function getMinColSize ( ACol : Integer ) : Integer
        function getSortEnabled : Boolean
        procedure setColCount ( const AValue : Integer )
        procedure SetItemChecked ( AIndex : Integer ; AValue : Boolean )
        procedure setItemCount ( const AValue : Integer )
        procedure setMaxColSize ( ACol : Integer ; const AValue : Integer )
        procedure setMinColSize ( ACol : Integer ; const AValue : Integer )
        procedure setSortEnabled ( const AValue : Boolean )
        protected
        function CreateWidget ( const AParams : TCreateParams ) : QWidgetH; override;
        procedure OwnerDataNeeded ( ARect : TRect ); override;
        public
        destructor Destroy; override;
        procedure DestroyNotify ( AWidget : TQtWidget ); override;
        function EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;
        function itemViewViewportEventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;
        procedure ItemDelegatePaint ( painter : QPainterH ; option : QStyleOptionViewItemH ; index : QModelIndexH ); cdecl; override;
        procedure ClearItems
        procedure clearSelection; override;
        procedure DeleteItem ( const AIndex : integer )
        function currentRow : Integer
        procedure setCurrentRow ( row : Integer )
        function currentItem : QTreeWidgetItemH
        procedure setCurrentItem ( AItem : QTreeWidgetItemH )

        function getRow ( AItem : QTreeWidgetItemH ) : integer
        function headerItem : QTreeWidgetItemH
        function itemAt ( APoint : TPoint ) : QTreeWidgetItemH; overload;
        function itemAt ( x : Integer ; y : Integer ) : QTreeWidgetItemH; overload;
        procedure insertTopLevelItem ( AIndex : Integer ; AItem : QTreeWidgetItemH )
        function takeTopLevelItem ( AIndex : Integer ) : QTreeWidgetItemH
        function topLevelItem ( AIndex : Integer ) : QTreeWidgetItemH
        function visualItemRect ( AItem : QTreeWidgetItemH ) : TRect
        function getHeaderHeight ( out AOrientation : QtOrientation ) : Integer
        function getItemVisible ( AItem : QTreeWidgetItemH ) : Boolean
        function getTopItem : integer; override;
        function getVisibleRowCount ( const AFirstVisibleOnly : boolean = false ) : integer; override;
        procedure setItemVisible ( AItem : QTreeWidgetItemH ; Const AVisible : Boolean )
        procedure setItemText ( AItem : QTreeWidgetItemH ; const AColumn : Integer ; const AText : WideString ; const AAlignment : QtAlignment )
        procedure setItemData ( AItem : QTreeWidgetItemH ; const AColumn : Integer ; Data : Pointer ; const ARole : Integer = Ord ( QtUserRole ) )
        function selCount : Integer
        function selectedItems : TPtrIntArray
        procedure setHeaderVisible ( AVisible : Boolean )
        procedure setItemSelected ( AItem : QTreeWidgetItemH ; ASelect : Boolean )
        procedure setStretchLastSection ( AValue : Boolean )
        procedure scrollToItem ( Item : QTreeWidgetItemH ; hint : QAbstractItemViewScrollHint )
        {$IFDEF TEST_QT_SORTING}
        // direct Qt sorting via QtUserData ptr = our TListItem, crashes sometimes - qt bug.
        procedure sortItems ( Acolumn : Integer ; AOrder : QtSortOrder )
        {$ENDIF}
        public
        procedure AttachEvents; override;
        procedure DetachEvents; override;
        procedure ExchangeItems ( const AIndex1 , AIndex2 : Integer )
        procedure MoveItem ( const AFromIndex , AToIndex : Integer )
        function getClientBounds : TRect; override;
        function getClientOffset : TPoint; override;
        procedure setSelectionMode ( AMode : QAbstractItemViewSelectionMode ); override;
        procedure SignalItemActivated ( item : QTreeWidgetItemH ; column : Integer ); cdecl;
        procedure SignalItemEntered ( item : QTreeWidgetItemH ; column : Integer ); cdecl;
        procedure SignalCurrentItemChanged ( current : QTreeWidgetItemH ; previous : QTreeWidgetItemH ); cdecl;
        procedure SignalSelectionChanged ( ); cdecl;
        {$IFDEF TEST_QT_SORTING}
        procedure SignalSortIndicatorChanged ( ALogicalIndex : Integer ; AOrder : QtSortOrder ); cdecl;
        property CanSort : Boolean read FCanSort write FCanSort
        {$ENDIF}
        property ColCount : Integer read getColCount write setColCount
        property Header : TQtHeaderView read getHeader
        property ItemChecked [ AIndex : Integer ] : Boolean read GetItemChecked write SetItemChecked
        property ItemCount : Integer read getItemCount write setItemCount
        property MaxColSize [ ACol : Integer ] : Integer read getMaxColSize write setMaxColSize
        property MinColSize [ ACol : Integer ] : Integer read getMinColSize write setMinColSize
        property SortEnabled : Boolean read getSortEnabled write setSortEnabled
        {$IFDEF TEST_QT_SORTING}
        property Sorting : Boolean read FSorting write FSorting
        {$ENDIF}

    {TQtTableView}

    TQtTableView = class ( TQtAbstractItemView ):
        private
        FVerticalHeader : TQtHeaderView
        FHorizontalHeader : TQtHeaderView
        public
        function verticalHeader : TQtHeaderView
        function horizontalHeader : TQtHeaderView
        function CreateWidget ( const Params : TCreateParams ) : QWidgetH; override;
        function getViewPort : QWidgetH
        function getClientBounds : TRect; override;
        procedure grabMouse; override;
        procedure setVisible ( AVisible : Boolean ); override;
        function getGridStyle : QtPenStyle
        procedure setGridStyle ( ANewStyle : QtPenStyle )
        public
        destructor Destroy; override;

    { TQtMenu }

    TQtMenu = class ( TQtWidget ):
        private
        FLastTick : QWord
        // issue #22872
        FActions : TFPList
        FIcon : QIconH
        FTriggeredHook : QAction_hookH
        FHoveredHook : QAction_hookH
        FAboutToShowHook : QMenu_hookH
        FAboutToHideHook : QMenu_hookH
        FActionEventFilter : QObject_hookH
        FActionHandle : QActionH
        FMenuItem : TMenuItem
        FTrackButton : QtMouseButtons
        FInActionEventFilter : Boolean
        procedure setActionGroups ( AItem : TMenuItem )
        protected
        function CreateWidget ( const AParams : TCreateParams ) : QWidgetH; override;
        procedure DoPopupClose
        public
        constructor Create ( const AMenuItem : TMenuItem ); overload;
        destructor Destroy; override;
        procedure InitializeWidget; override;
        public
        procedure AttachEvents; override;
        procedure DetachEvents; override;
        procedure SlotHovered; cdecl;
        procedure SlotAboutToShow; cdecl;
        procedure SlotAboutToHide; cdecl;
        procedure SlotDestroy; cdecl;
        procedure SlotTriggered ( checked : Boolean = False ); cdecl;
        function ActionEventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl;
        function EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;
        public
        function actionHandle : QActionH
        function addMenu ( AMenu : QMenuH ) : QActionH
        function insertMenu ( AIndex : Integer ; AMenu : QMenuH ; AItem : TMenuItem ) : QActionH
        function getHasSubMenu : boolean
        function getText : WideString; override;
        function getVisible : Boolean; override;
        function MenuItemEnabled : boolean
        procedure PopUp ( pos : PQtPoint ; at : QActionH = nil )
        procedure Exec ( pos : PQtPoint ; at : QActionH = nil )
        procedure removeActionGroup
        procedure setChecked ( p1 : Boolean )
        procedure setCheckable ( p1 : Boolean )
        procedure setHasSubmenu ( AValue : Boolean )
        procedure setIcon ( AIcon : QIconH )
        procedure setImage ( AImage : TQtImage )
        procedure setSeparator ( AValue : Boolean )
        procedure setShortcut ( AShortCutK1 , AShortCutK2 : TShortcut )
        procedure setText ( const W : WideString ); override;
        procedure setVisible ( AVisible : Boolean ); override;
        property trackButton : QtMouseButton read FTrackButton write FTrackButton

    { TQtMenuBar }

    TQtMenuBar = class ( TQtWidget ):
        private
        {$IFNDEF DARWIN}
        {needed during design time}
        FCatchNextResizeEvent : Boolean ; FNumOfActions : PtrInt
        {$ENDIF}
        FVisible : Boolean
        FHeight : Integer
        FIsApplicationMainMenu : Boolean
        public
        constructor Create ( const AParent : QWidgetH ); overload;
        public
        {$IFNDEF DARWIN}
        function GetDesignState : Integer
        function IsDesigning : Boolean
        function ShouldShowMenuBar : Boolean
        {$ENDIF}
        function EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;
        function addMenu ( AMenu : QMenuH ) : QActionH
        function insertMenu ( AIndex : Integer ; AMenu : QMenuH ) : QActionH
        function getGeometry : TRect; override;

    { TQtProgressBar }

    TQtProgressBar = class ( TQtWidget ):
        private
        FValueChangedHook : QProgressBar_hookH
        protected
        function CreateWidget ( const AParams : TCreateParams ) : QWidgetH; override;
        public
        procedure AttachEvents; override;
        procedure DetachEvents; override;
        procedure SignalValueChanged ( Value : Integer ); cdecl;
        procedure setFocusPolicy ( const APolicy : QtFocusPolicy ); override;
        public
        procedure reset
        procedure setRange ( minimum : Integer ; maximum : Integer )
        procedure setTextVisible ( visible : Boolean )
        procedure setAlignment ( const AAlignment : QtAlignment )
        procedure setTextDirection ( textDirection : QProgressBarDirection )
        procedure setValue ( value : Integer )
        procedure setOrientation ( p1 : QtOrientation )
        procedure setInvertedAppearance ( invert : Boolean )

    { TQtStatusBarPanel }

    TQtStatusBarPanel = class ( TQtFrame ):
        private
        FId : Integer
        procedure DrawItem ( Sender : QObjectH ; Event : QEventH )
        protected
        function CreateWidget ( const AParams : TCreateParams ) : QWidgetH; override;
        public
        function EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;
        property ID : Integer read FId write FId

    { TQtStatusBar }

    TQtStatusBar = class ( TQtWidget ):
        protected
        function CreateWidget ( const AParams : TCreateParams ) : QWidgetH; override;
        public
        Panels : array of TQtStatusBarPanel
        procedure setColor ( const Value : PQColor ); override;
        procedure showMessage ( text : PWideString ; timeout : Integer = 0 )
        procedure addWidget ( AWidget : QWidgetH ; AStretch : Integer = 0 )
        procedure removeWidget ( AWidget : QWidgetH )
        function isSizeGripEnabled : Boolean
        procedure setSizeGripEnabled ( const Value : Boolean )
        function SlotMouse ( Sender : QObjectH ; Event : QEventH ) : Boolean; override; cdecl;

    { TQtDialog }

    TQtDialog = class ( TQtWidget ):
        private
        FDialogEventHook : QObject_hookH
        protected
        FDialog : TCommonDialog
        function CreateWidget ( parent : QWidgetH ; f : QtWindowFlags ) : QWidgetH; virtual; overload;
        public
        constructor Create ( ADialog : TCommonDialog ; parent : QWidgetH = nil ; f : QtWindowFlags = 0 ); overload;
        procedure AttachEvents; override;
        procedure DetachEvents; override;
        function DeliverMessage ( var Msg ; const AIsInputEvent : Boolean = False ) : LRESULT; override;
        function SlotClose : Boolean; cdecl; override;
        public
        function EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;
        function exec : Integer
        procedure setSizeGripEnabled ( const AEnabled : Boolean )

    { TQtFileDialog }

    TQtFileDialog = class ( TQtDialog ):
        private
        {$ifndef QT_NATIVE_DIALOGS}
        FBackBtn : QWidgetH ; FForwardBtn : QWidgetH ; FUpBtn : QWidgetH ; FFileNameEdit : QWidgetH ; FComboType : QWidgetH ; FComboHistory : QWidgetH ; FSideView : QWidgetH ; FTreeView : QWidgetH ; FListView : QWidgetH ; FTreeViewEventFilter : QObject_hookH ; FListViewEventFilter : QObject_hookH ; FSideViewEventFilter : QObject_hookH ; FFileNameEditEventFilter : QObject_hookH ; FComboTypeEventFilter : QObject_hookH ; FComboHistoryEventFilter : QObject_hookH
        {$endif}
        FCurrentChangedHook : QFileDialog_hookH
        FDirecotyEnteredHook : QFileDialog_hookH
        FFilterSelectedHook : QFileDialog_hookH
        protected
        function CreateWidget ( parent : QWidgetH ; f : QtWindowFlags ) : QWidgetH; override;
        public
        procedure AttachEvents; override;
        procedure DetachEvents; override;
        {$ifndef QT_NATIVE_DIALOGS}
        function EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override; {$endif}
        procedure CurrentChangedEvent ( path : PWideString ); cdecl; virtual;
        procedure FilterSelectedEvent ( filter : PWideString ); cdecl;
        procedure DirectoryEnteredEvent ( directory : PWideString ); cdecl;
        public
        procedure getFilters ( const retval : QStringListH )
        function selectFile : WideString
        procedure selectedFiles ( retval : QStringListH )
        procedure setAcceptMode ( const AMode : QFileDialogAcceptMode )
        procedure setConfirmOverwrite ( const AValue : Boolean )
        procedure setDirectory ( const ADirectory : WideString )
        procedure setHistory ( AList : TStrings )
        procedure setFileMode ( const AMode : QFileDialogFileMode )
        procedure setFilter ( const AFilter : WideString )
        procedure setLabelText ( const ALabel : QFileDialogDialogLabel ; const AText : WideString )
        procedure setReadOnly ( const AReadOnly : Boolean )
        procedure setSelectedFilter ( const ASelFilter : WideString )
        procedure setViewMode ( const AMode : QFileDialogViewMode )
        {$ifndef QT_NATIVE_DIALOGS}
        procedure setShortcuts ( const AIsOpenDialog : Boolean )
        {$endif}

    { TQtFilePreviewDialog }

    TQtFilePreviewDialog = class ( TQtFileDialog ):
        private
        {$ifndef QT_NATIVE_DIALOGS}
        FTextWidget : QLabelH ; FPreviewWidget : QLabelH
        {$ENDIF}
        protected
        function CreateWidget ( parent : QWidgetH ; f : QtWindowFlags ) : QWidgetH; override;
        public
        {$ifndef QT_NATIVE_DIALOGS}
        procedure initializePreview ( const APreviewControl : TWinControl )
        procedure CurrentChangedEvent ( path : PWideString ); cdecl; override;
        property PreviewWidget : QLabelH read FPreviewWidget
        property TextWidget : QLabelH read FTextWidget
        {$ENDIF}

    { TQtMessageBox }

    TQtMessageBox = class ( TQtWidget ):
        private
        FMBEventHook : QObject_hookH
        FTitle : WideString
        function getDetailText : WideString
        function getMessageStr : WideString
        function getMsgBoxType : QMessageBoxIcon
        function GetTextFormat : QtTextFormat
        procedure setDetailText ( const AValue : WideString )
        procedure setMessageStr ( const AValue : WideString )
        procedure setMsgBoxType ( const AValue : QMessageBoxIcon )
        procedure SetTextFormat ( AValue : QtTextFormat )
        procedure setTitle ( const AValue : WideString )
        protected
        function CreateWidget ( AParent : QWidgetH ) : QWidgetH; overload;
        public
        constructor Create ( AParent : QWidgetH ); overload;
        procedure AttachEvents; override;
        procedure DetachEvents; override;
        function EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;
        public
        function AddButton ( ACaption : WideString ; ABtnType : QMessageBoxStandardButton ; AResult : Int64 ; const ADefaultBtn : Boolean ; const AEscapeBtn : Boolean = False ) : QPushButtonH; overload;
        function AddButton ( ACaption : WideString ; AResult : Int64 ; const ADefaultBtn : Boolean ; const AEscapeBtn : Boolean = False ) : QPushButtonH
        procedure SetButtonProps ( ABtn : QPushButtonH ; AResult : Int64 ; const ADefaultBtn : Boolean ; const AEscapeBtn : Boolean )
        function exec : Int64
        property DetailText : WideString read getDetailText write setDetailText
        property MessageStr : WideString read getMessageStr write setMessageStr
        property MsgBoxType : QMessageBoxIcon read getMsgBoxType write setMsgBoxType
        property Title : WideString read FTitle write setTitle
        property TextFormat : QtTextFormat read GetTextFormat write SetTextFormat

    { TQtCalendar }

    TQtCalendar = class ( TQtWidget ):
        private
        FMouseDoubleClicked : Boolean
        FCalViewportEventHook : QObject_hookH
        FCalViewAreaEventHook : QObject_hookH
        FClickedHook : QCalendarWidget_hookH
        FActivatedHook : QCalendarWidget_hookH
        FSelectionChangedHook : QCalendarWidget_hookH
        FCurrentPageChangedHook : QCalendarWidget_hookH
        function DeliverDayChanged ( ADate : QDateH ) : boolean
        function GetDateTime : TDateTime
        procedure SetDateTime ( const AValue : TDateTime )
        procedure SetSelectedDate ( const AValue : QDateH )
        procedure SetMinDate ( AMinDate : TDateTime )
        procedure SetMaxDate ( AMaxDate : TDateTime )
        protected
        function CreateWidget ( const AParams : TCreateParams ) : QWidgetH; override;
        public
        AYear , AMonth , ADay : Word
        procedure AttachEvents; override;
        procedure DetachEvents; override;
        function EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;
        function AreaViewEventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl;
        function calViewportEventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl;
        function HitTest ( const APoint : TPoint ) : byte
        procedure SetDisplaySettings ( const AHHdrFmt : QCalendarWidgetHorizontalHeaderFormat ; const AVHdrFmt : QCalendarWidgetVerticalHeaderFormat ; const ASelMode : QCalendarWidgetSelectionMode ; const ANavBarVisible : Boolean ; const AGridVisible : Boolean )
        procedure SetFirstDayOfWeek ( const ADayOfWeek : QtDayOfWeek )
        procedure SignalActivated ( ADate : QDateH ); cdecl;
        procedure SignalClicked ( ADate : QDateH ); cdecl;
        procedure SignalSelectionChanged; cdecl;
        procedure SignalCurrentPageChanged ( p1 , p2 : Integer ); cdecl;
        property DateTime : TDateTime read GetDateTime write SetDateTime
        property MinDate : TDateTime write SetMinDate
        property MaxDate : TDateTime write SetMaxDate

    // for page control / notebook

    { TQtPage }

    TQtPage = class ( TQtWidget ):
        protected
        FIcon : QIconH
        function CreateWidget ( const AParams : TCreateParams ) : QWidgetH; override;
        public
        function CanPaintBackground : Boolean; override;
        function EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;
        function getIcon : QIconH
        function getIndex ( const ATextChanging : Boolean = False ) : Integer
        function getTabWidget : QTabWidgetH
        procedure setIcon ( const AIcon : QIconH )
        procedure setText ( const W : WideString ); override;

    { TQtRubberBand }

    TQtRubberBand = class ( TQtWidget ):
        private
        FShape : QRubberBandShape
        protected
        function CreateWidget ( const AParams : TCreateParams ) : QWidgetH; override;
        public
        // QRubberBand have it's own move,resize and setGeometry
        constructor Create ( const AWinControl : TWinControl ; const AParams : TCreateParams ); override;
        procedure move ( ANewLeft , ANewTop : Integer ); override;
        procedure Resize ( ANewWidth , ANewHeight : Integer ); override;
        procedure setGeometry ( ARect : TRect ); override;
        function getShape : QRubberBandShape
        procedure setShape ( AShape : QRubberBandShape )

    { TQtDesignWidget }

    TQtDesignWidget = class ( TQtMainWindow ):
        protected
        FDesignControlEventHook : QObject_hookH
        FDesignControl : QWidgetH
        FDesignContext : HDC
        function CreateWidget ( const AParams : TCreateParams ) : QWidgetH; override;
        procedure DestroyWidget; override;
        procedure SlotDesignControlPaint ( Sender : QObjectH ; Event : QEventH ); cdecl;
        procedure BringDesignerToFront
        procedure ResizeDesigner
        function GetContext : HDC; override;
        public
        function DesignControlEventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl;
        function EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;
        procedure AttachEvents; override;
        procedure DetachEvents; override;
        procedure lowerWidget; override;
        procedure raiseWidget; override;
        public
        property DesignContext : HDC read FDesignContext

const
    {taLeftJustify }
    {taRightJustify}
    {taCenter      }
    AlignmentMap : array [ TAlignment ] of QtAlignment = ( QtAlignLeft , QtAlignRight , QtAlignHCenter )

    QtCheckStateRole = Ord ( QtUserRole ) + 1
    QtListViewOwnerDataRole = Ord ( QtUserRole ) + 2

    {$IFDEF QTACCESSIBILITY}
const
    QtAXObjectName = 'AxObject'
    axActionNamePress = 'Press'
    axActionNameIncrease = 'Increase'
    axActionNameDecrease = 'Decrease'
    axActionNameShowMenu = 'ShowMenu'
    axActionNameSetFocus = 'SetFocus'
    axActionNameToggle = 'Toggle'
    axActionNameScrolLeft = 'Scroll Left'
    axActionNameScrollRight = 'Scroll Right'
    axActionNameScrollUp = 'Scroll Up'
    axActionNameScrollDown = 'Scroll Down'
    axActionNamePreviousPage = 'Previous Page'
    axActionNameNextPage = 'Next Page'

function LazRoleToQtRole ( ALazRole : TLazAccessibilityRole ) : QAccessibleRole
function CreateAccessibleName ( AObject : TLazAccessibleObject ) : String
function QtAxFactory ( name : QStringH ; obj : QObjectH ) : QAccessibleInterfaceH; cdecl;
type
    TQtAccessibleObject = class ( TObject ):
        private
        FLazAxObject : TLazAccessibleObject
        FAxWidget : QWidgetH
        public
        constructor Create ( ALazAxObject : TLazAccessibleObject ; AWidget : QWidgetH )
        destructor Destroy; override;
        procedure actionNamesOverride ( names : PWideString ) cdecl; virtual; abstract;
        procedure childOverride ( index : integer ; out child : QAccessibleInterfaceH ) cdecl; virtual;
        procedure childAtOverride ( x : integer ; y : integer ; out child : QAccessibleInterfaceH ) cdecl; virtual; abstract;
        procedure childCountOverride ( count : PInteger ) cdecl; virtual;
        procedure doActionOverride ( name : PWideString ) cdecl; virtual; abstract;
        procedure indexOfChildOverride ( ) cdecl; virtual; abstract;
        procedure parentOverride ( out parent : QAccessibleInterfaceH ) cdecl; virtual; abstract;
        procedure rectOverride ( left , top , width , height : PInteger ) cdecl; virtual; abstract;
        procedure roleOverride ( out role : QAccessibleRole ) cdecl; virtual;
        procedure stateOverride ( out state : QAccessibleState ) cdecl; virtual; abstract;
        procedure textOverride ( text : QAccessibleText ; retval : PWideString ) cdecl; virtual;
        function isVisible : Boolean; virtual;

    TQtAccessibleTree = class ( TQtAccessibleObject ):
        public
        constructor Create ( ALazAxObject : TLazAccessibleObject ; AWidget : QWidgetH )
        procedure childOverride ( index : integer ; out child : QAccessibleInterfaceH ) cdecl; virtual;
        procedure childCountOverride ( count : PInteger ) cdecl; virtual;

    TQtAccessibleTreeRow = class ( TQtAccessibleObject ):
        public
        constructor Create ( ALazAxObject : TLazAccessibleObject ; AWidget : QWidgetH )
        procedure actionNamesOverride ( names : PWideString ) cdecl; override;
        procedure childCountOverride ( count : PInteger ) cdecl; override;
        procedure doActionOverride ( name : PWideString ) cdecl; override;
        procedure parentOverride ( out parent : QAccessibleInterfaceH ) cdecl; override;
        procedure rectOverride ( left , top , width , height : PInteger ) cdecl; override;
        procedure roleOverride ( out role : QAccessibleRole ) cdecl; override;
        procedure textOverride ( text : QAccessibleText ; retval : PWideString ) cdecl; override;
        function isVisible : Boolean; override;
    {$ENDIF}

implementation

uses Buttons , math , LazUtilities , qtCaret , qtproc , qtprivate , WSControls {$IFDEF HASX11} , keysym {$ENDIF}

const
    Forbid_TCN_SELCHANGE = - 3
    Allow_TCN_SELCHANGE = - 2

type
    TWinControlAccess = class ( TWinControl ):
    TCustomListViewAccess = class ( TCustomListView )

var
    LastMouse : TLastMouseInfo

    { TQtWidget }

    {------------------------------------------------------------------------------
  Function: TQtWidget.Create
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
constructor TQtWidget . Create ( const AWinControl : TWinControl ; const AParams : TCreateParams ):
    inherited Create
    FOwner := nil
    FCentralWidget := nil
    FOwnWidget := True
    // Initializes the properties
    FProps := nil
    LCLObject := AWinControl
    FKeysToEat := [ VK_TAB , VK_RETURN , VK_ESCAPE ]
    FHasPaint := False
    FIMPreedit := False

    FParams := AParams
    InitializeWidget
    InitializeAccessibility

constructor TQtWidget . CreateFrom ( const AWinControl : TWinControl ; AWidget : QWidgetH ):
    inherited Create

    FOwner := nil
    FOwnWidget := False
    FCentralWidget := nil
    // Initializes the properties
    FProps := niL
    LCLObject := AWinControl
    FKeysToEat := [ VK_TAB , VK_RETURN , VK_ESCAPE ]

    // Creates the widget
    Widget := AWidget

    FDefaultCursor := QCursor_create ( )
    QWidget_cursor ( Widget , FDefaultCursor )
    FWidgetLCLFont := nil
    FWidgetDefaultFont := TQtFont . Create ( QWidget_font ( AWidget ) )

    // set Handle->QWidget map
    setProperty ( Widget , 'lclwidget' , Int64 ( PtrUInt ( Self ) ) )
    FillChar ( FPaintData , sizeOf ( FPaintData ) , 0 )

    QtWidgetSet . AddHandle ( Self )
    // set focus policy
    if ( LCLObject <> nil ) and not ( Self is TQtMainWindow ) then:
        setFocusPolicy ( QtClickFocus )

    // Set mouse move messages policy
    QWidget_setMouseTracking ( Widget , True )

    InitializeAccessibility

procedure TQtWidget . InitializeAccessibility:
    {$IFDEF QTACCESSIBILITY}
    var
        WStr : WideString
        LCLAxObject : TLazAccessibleObject
        {$ENDIF}
    {$IFDEF QTACCESSIBILITY}
    if Assigned ( LCLObject ) then:
        LCLAxObject := LCLObject . GetAccessibleObject
        if ( LCLAxObject <> nil ) then:
            WStr := GetUtf8String ( CreateAccessibleName ( LCLAxObject ) )
            QWidget_setAccessibleName ( Widget , @ WStr )
            WStr := GetUtf8String ( LCLAxObject . AccessibleDescription )
            QWidget_setAccessibleDescription ( Widget , @ WStr )
    else:
        WStr := GetUtf8String ( ClassName )
        QWidget_setAccessibleName ( Widget , @ WStr )
    {$ENDIF}

procedure TQtWidget . InitializeWidget:
    FDefaultFocusReason := QtTabFocusReason
    FInResizeEvent := False
    // default states
    FWidgetState := [ ]
    // default color roles
    FWidgetNeedFontColorInitialization := False
    SetDefaultColorRoles
    FPalette := nil
    FHasCaret := False
    FLastCaretPos := QtPoint ( - 1 , - 1 )
    ChildOfComplexWidget := ccwNone
    // creates the widget
    Widget := CreateWidget ( FParams )

    // retrieve default cursor on create
    FDefaultCursor := QCursor_create ( )
    QWidget_cursor ( Widget , FDefaultCursor )

    FWidgetDefaultFont := TQtFont . Create ( QWidget_font ( Widget ) )
    FWidgetLCLFont := nil

    // apply initial position and size
    move ( FParams . X , FParams . Y )
    if GetContainerWidget <> Widget then:
        QWidget_resize ( GetContainerWidget , FParams . Width , FParams . Height )

    Resize ( FParams . Width , FParams . Height )

    FScrollX := 0
    FScrollY := 0

    {$ifdef VerboseQt}
    DebugLn ( 'TQtWidget.InitializeWidget: Self:%x Widget:%x was created for control %s' , [ PtrUInt ( Self ) , PtrUInt ( Widget ) , LCLObject . Name ] )
    {$endif}

    // set Handle->QWidget map
    setProperty ( Widget , 'lclwidget' , Int64 ( PtrUInt ( Self ) ) )
    QtWidgetSet . AddHandle ( Self )

    FillChar ( FPaintData , sizeOf ( FPaintData ) , 0 )

    // Sets it's initial properties

    // set focus policy
    if Assigned ( LCLObject ) then:
        if ( Self is TQtMainWindow ) and ( TQtMainWindow ( Self ) . IsMDIChild or Assigned ( TQtMainWindow ( Self ) . MDIAreaHandle ) or ( csNoFocus in LCLObject . ControlStyle ) ) then:
            if TQtMainWindow ( Self ) . IsMDIChild or Assigned ( TQtMainWindow ( Self ) . MDIAreaHandle ) then:
                QWidget_setFocusPolicy ( FCentralWidget , QtNoFocus )
            else:
                if LCLObject . TabStop then:
                    setFocusPolicy ( QtWheelFocus )
                else:
                    setFocusPolicy ( QtNoFocus )
        else:
            if ( Self is TQtMainWindow ) then:
                setFocusPolicy ( QtTabFocus )
            // issue #28880
            else if ( csNoFocus in LCLObject . ControlStyle ) then:
                if LCLObject . TabStop then:
                    setFocusPolicy ( QtTabFocus )
                else:
                    setFocusPolicy ( QtNoFocus )
            {issue #36006}
            else if ( Self is TQtTabWidget ) or ( Self is TQtCustomControl ) then:
                setFocusPolicy ( QtTabFocus )
            else:
                setFocusPolicy ( QtClickFocus )

        if LCLObject . Perform ( LM_NCHITTEST , 0 , 0 ) = HTTRANSPARENT then:
            setAttribute ( QtWA_TransparentForMouseEvents )
            setWindowFlags ( windowFlags or QtWindowTransparentForInput )

        if ( csDesigning in LCLObject . ComponentState ) and not ( Self is TQtMainWindow ) and HasPaint and getAutoFillBackground or ( ( csDesigning in LCLObject . ComponentState ) and ( ClassType = TQtTabWidget ) ) then:
            setAutoFillBackground ( False )

    // Set mouse move messages policy
    QWidget_setMouseTracking ( Widget , True )

    if Assigned ( LCLObject ) and FWidgetNeedFontColorInitialization then:
        setInitialFontColor
    if ( FParams . Style and WS_VISIBLE ) = 0 then:
        QWidget_hide ( Widget )
    else:
        QWidget_show ( Widget )

procedure TQtWidget . DeInitializeWidget:
    QtWidgetSet . RemoveHandle ( Self )
    DetachEvents

    if Widget <> nil then:
        removeProperty ( Widget , 'lclwidget' )

    QCursor_destroy ( FDefaultCursor )

    if HasCaret then:
        DestroyCaret

    if Assigned ( FWidgetDefaultFont ) then:
        FreeThenNil ( FWidgetDefaultFont )
    if Assigned ( FWidgetLCLFont ) then:
        FreeThenNil ( FWidgetLCLFont )

    if FPalette <> nil then:
        FPalette . Free
        FPalette := nil

    DestroyWidget

procedure TQtWidget . RecreateWidget:
    var
        Parent : QWidgetH
    // update createparams
    with getPos do:
        FParams . X := X
        FParams . Y := Y
    with getSize do:
        FParams . Width := cx
        FParams . Height := cy

    if Widget <> nil then:
        Parent := QWidget_parentWidget ( Widget )
    else:
        Parent := nil
    FParams . WndParent := HwndFromWidgetH ( Parent )
    DeinitializeWidget
    InitializeWidget
    InitializeAccessibility

procedure TQtWidget . DestroyNotify ( AWidget : TQtWidget ):
    if AWidget = FOwner then:
        FOwner := nil

{------------------------------------------------------------------------------
  Function: TQtWidget.Destroy
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
destructor TQtWidget . Destroy:
    DeinitializeWidget

    if FProps <> nil then:
        FProps . Free
        FProps := nil

    if FPaintData . ClipRegion <> nil then:
        QRegion_Destroy ( FPaintData . ClipRegion )
        FPaintData . ClipRegion := nil

    if FOwner <> nil then:
        FOwner . DestroyNotify ( Self )

    inherited Destroy

{------------------------------------------------------------------------------
  Function: TQtWidget.GetContainerWidget
  Params:  None
  Returns: The widget of the control on top of which other controls
           should be placed
 ------------------------------------------------------------------------------}
function TQtWidget . GetContainerWidget : QWidgetH:
    if FCentralWidget <> nil then:
        Result := FCentralWidget
    else:
        Result := Widget

procedure TQtWidget . Release:
    LCLObject := nil
    {always hide widget since we use QObject_deleteLater(). issue #27781}
    if ( Widget <> nil ) then:
        Hide
    inherited Release

procedure TQtWidget . Destroyed; cdecl:
    var
        Msg : TLMessage
    //QEventDestroy does not trigger in Qt5 and Qt6 so we must finish here.
    //see issue #41433.
    if Assigned ( LCLObject ) then:
        FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
        Msg . Msg := LM_DESTROY
        DeliverMessage ( Msg )
    Widget := nil
    Release

function TQtWidget . WinIDNeeded : boolean:
    Result := False

{------------------------------------------------------------------------------
  Function: TQtWidget.CanAdjustClientRectOnResize
  Params:  None
  Returns: Boolean
  Checks if our control can call LCLObject.DoAdjustClientRect from SlotResize.
  This avoids deadlocks with autosizing.
 ------------------------------------------------------------------------------}
function TQtWidget . CanAdjustClientRectOnResize : Boolean:
    Result := True

function TQtWidget . CanChangeFontColor : Boolean:
    Result := True

{------------------------------------------------------------------------------
  Function: TQtWidget.CanSendLCLMessage
  Params:  None
  Returns: Boolean
  If returns FALSE then we should not send any message to LCL since our
  LCLObject is probably being destroyed or it has csDestroying flag on.
  This is very important to know before calling NotifyApplicationUserInput,
  which is often called from mouse & keyboard events.
 ------------------------------------------------------------------------------}
function TQtWidget . CanSendLCLMessage : Boolean:
    Result := ( LCLObject <> nil ) and ( Widget <> nil ) and getVisible and not ( ( csDestroying in LCLObject . ComponentState ) or ( csDestroyingHandle in LCLObject . ControlState ) )

{------------------------------------------------------------------------------
  Function: TQtWidget.CanPaintBackground
  Params:  None
  Returns: Boolean
  Makes decision if control background need to be painted.
  Look at SlotPaintBg().
 ------------------------------------------------------------------------------}
function TQtWidget . CanPaintBackground : Boolean:
    {TODO: we must override this function for some classes
   until clDefault is implemented in LCL.Then we can easy
   ask EqualTQColor() for diff between
   Palette.DefaultColor and current LCLObject.Color}
    Result := False

procedure TQtWidget . DelayResizeEvent ( AWidget : QWidgetH ; ANewSize : TSize ):
    var
        ALCLResizeEvent : QLCLMessageEventH
    ALCLResizeEvent := QLCLMessageEvent_create ( LCLQt_DelayResizeEvent , 0 , PtrUInt ( ANewSize . cx ) , PtrUInt ( ANewSize . cy ) , 0 )
    QCoreApplication_postEvent ( AWidget , ALCLResizeEvent )

{$IF DEFINED(VerboseQt) OR DEFINED(VerboseQtEvents) OR DEFINED(VerboseQtKeys)}
function EventTypeToStr ( Event : QEventH ) : string:
    // Qt 3 events
    const
        QEventChildInsertedRequest = 67
        QEventChildInserted = 70
        QEventLayoutHint = 72
    case QEvent_type ( Event ) of:
        QEventNone:
            result := 'QEventNone'
        QEventTimer:
            result := 'QEventTimer'
        QEventMouseButtonPress:
            result := 'QEventMouseButtonPress'
        QEventMouseButtonRelease:
            result := 'QEventMouseButtonRelease'
        QEventMouseButtonDblClick:
            result := 'QEventMouseButtonDblClick'
        QEventMouseMove:
            result := 'QEventMouseMove'
        QEventKeyPress:
            result := 'QEventKeyPress'
        QEventKeyRelease:
            result := 'QEventKeyRelease'
        QEventFocusIn:
            result := 'QEventFocusIn'
        QEventFocusOut:
            result := 'QEventFocusOut'
        QEventFocusAboutToChange:
            result := 'QEventFocusAboutToChange'
        QEventEnter:
            result := 'QEventEnter'
        QEventLeave:
            result := 'QEventLeave'
        QEventPaint:
            result := 'QEventPaint'
        QEventMove:
            result := 'QEventMove'
        QEventResize:
            result := 'QEventResize'
        QEventCreate:
            result := 'QEventCreate'
        QEventDestroy:
            result := 'QEventDestroy'
        QEventShow:
            result := 'QEventShow'
        QEventHide:
            result := 'QEventHide'
        QEventClose:
            result := 'QEventClose'
        QEventQuit:
            result := 'QEventQuit'
        QEventParentChange:
            result := 'QEventParentChange'
        QEventThreadChange:
            result := 'QEventThreadChange'
        QEventWindowActivate:
            result := 'QEventWindowActivate'
        QEventWindowDeactivate:
            result := 'QEventWindowDeactivate'
        QEventShowToParent:
            result := 'QEventShowToParent'
        QEventHideToParent:
            result := 'QEventHideToParent'
        QEventWheel:
            result := 'QEventWheel'
        QEventWindowTitleChange:
            result := 'QEventWindowTitleChange'
        QEventWindowIconChange:
            result := 'QEventWindowIconChange'
        QEventApplicationWindowIconChange:
            result := 'QEventApplicationWindowIconChange'
        QEventApplicationFontChange:
            result := 'QEventApplicationFontChange'
        QEventApplicationLayoutDirectionChange:
            result := 'QEventApplicationLayoutDirectionChange'
        QEventApplicationPaletteChange:
            result := 'QEventApplicationPaletteChange'
        QEventPaletteChange:
            result := 'QEventPaletteChange'
        QEventClipboard:
            result := 'QEventClipboard'
        QEventSpeech:
            result := 'QEventSpeech'
        QEventMetaCall:
            result := 'QEventMetaCall'
        QEventSockAct:
            result := 'QEventSockAct'
        QEventShortcutOverride:
            result := 'QEventShortcutOverride'
        QEventDeferredDelete:
            result := 'QEventDeferredDelete'
        QEventDragEnter:
            result := 'QEventDragEnter'
        QEventDragMove:
            result := 'QEventDragMove'
        QEventDragLeave:
            result := 'QEventDragLeave'
        QEventDrop:
            result := 'QEventDrop'
        QEventDragResponse:
            result := 'QEventDragResponse'
        //    QEventChildInsertedRequest: result:='(Qt3) QEventChildAdded'; //qt3
        QEventChildAdded:
            result := 'QEventChildAdded'
        QEventChildPolished:
            result := 'QEventChildPolished'
        //    QEventChildInserted: result:='(Qt3) QEventChildAdded'; // qt3
        //    QEventLayoutHint: result:='(Qt3) QEventChildAdded'; // qt3
        QEventChildRemoved:
            result := 'QEventChildRemoved'
        QEventShowWindowRequest:
            result := 'QEventShowWindowRequest'
        QEventPolishRequest:
            result := 'QEventPolishRequest'
        QEventPolish:
            result := 'QEventPolish'
        QEventLayoutRequest:
            result := 'QEventLayoutRequest'
        QEventUpdateRequest:
            result := 'QEventUpdateRequest'
        QEventUpdateLater:
            result := 'QEventUpdateLater'
        QEventEmbeddingControl:
            result := 'QEventEmbeddingControl'
        QEventActivateControl:
            result := 'QEventActivateControl'
        QEventDeactivateControl:
            result := 'QEventDeactivateControl'
        QEventContextMenu:
            result := 'QEventContextMenu'
        QEventInputMethod:
            result := 'QEventInputMethod'
        QEventTabletMove:
            result := 'QEventTabletMove'
        QEventLocaleChange:
            result := 'QEventLocaleChange'
        QEventLanguageChange:
            result := 'QEventLanguageChange'
        QEventLayoutDirectionChange:
            result := 'QEventLayoutDirectionChange'
        QEventStyle:
            result := 'QEventStyle'
        QEventTabletPress:
            result := 'QEventTabletPress'
        QEventTabletRelease:
            result := 'QEventTabletRelease'
        QEventOkRequest:
            result := 'QEventOkRequest'
        QEventHelpRequest:
            result := 'QEventHelpRequest'
        QEventIconDrag:
            result := 'QEventIconDrag'
        QEventFontChange:
            result := 'QEventFontChange'
        QEventEnabledChange:
            result := 'QEventEnabledChange'
        QEventActivationChange:
            result := 'QEventActivationChange'
        QEventStyleChange:
            result := 'QEventStyleChange'
        QEventIconTextChange:
            result := 'QEventIconTextChange'
        QEventModifiedChange:
            result := 'QEventModifiedChange'
        QEventWindowBlocked:
            result := 'QEventWindowBlocked'
        QEventWindowUnblocked:
            result := 'QEventWindowUnblocked'
        QEventWindowStateChange:
            result := 'QEventWindowStateChange'
        QEventMouseTrackingChange:
            result := 'QEventMouseTrackingChange'
        QEventToolTip:
            result := 'QEventToolTip'
        QEventWhatsThis:
            result := 'QEventWhatsThis'
        QEventStatusTip:
            result := 'QEventStatusTip'
        QEventActionChanged:
            result := 'QEventActionChanged'
        QEventActionAdded:
            result := 'QEventActionAdded'
        QEventActionRemoved:
            result := 'QEventActionRemoved'
        QEventFileOpen:
            result := 'QEventFileOpen'
        QEventShortcut:
            result := 'QEventShortcut'
        QEventWhatsThisClicked:
            result := 'QEventWhatsThisClicked'
        QEventToolBarChange:
            result := 'QEventToolBarChange'
        QEventApplicationActivated:
            result := 'QEventApplicationActivated'
        QEventApplicationDeactivated:
            result := 'QEventApplicationDeactivated'
        QEventQueryWhatsThis:
            result := 'QEventQueryWhatsThis'
        QEventEnterWhatsThisMode:
            result := 'QEventEnterWhatsThisMode'
        QEventLeaveWhatsThisMode:
            result := 'QEventLeaveWhatsThisMode'
        QEventZOrderChange:
            result := 'QEventZOrderChange'
        QEventHoverEnter:
            result := 'QEventHoverEnter'
        QEventHoverLeave:
            result := 'QEventHoverLeave'
        QEventHoverMove:
            result := 'QEventHoverMove'
        QEventParentAboutToChange:
            result := 'QEventParentAboutToChange'
        QEventWinEventAct:
            result := 'QEventWinEventAct'
        QEventAcceptDropsChange:
            result := 'QEventAcceptDropsChange'
        QEventZeroTimerEvent:
            result := 'QEventZeroTimerEvent'
        QEventNonClientAreaMouseMove:
            result := 'QEventNonClientAreaMouseMove'
        QEventNonClientAreaMouseButtonPress:
            result := 'QEventNonClientAreaMouseButtonPress'
        QEventNonClientAreaMouseButtonRelease:
            result := 'QEventNonClientAreaMouseButtonRelease'
        QEventNonClientAreaMouseButtonDblClick:
            result := 'QEventNonClientAreaMouseButtonDblClick'
        QEventMacSizeChange:
            result := 'QEventMacSizeChange'
        QEventContentsRectChange:
            result := 'QEventContentsRectChange'
        QEventMacGLWindowChange:
            result := 'QEventMacGLWindowChange'
        QEventFutureCallOut:
            result := 'QEventFutureCallOut'
        QEventGraphicsSceneResize:
            result := 'QEventGraphicsSceneResize'
        QEventGraphicsSceneMove:
            result := 'QEventGraphicsSceneMove'
        QEventCursorChange:
            result := 'QEventCursorChange'
        QEventToolTipChange:
            result := 'QEventToolTipChange'
        QEventNetworkReplyUpdated:
            result := 'QEventNetworkReplyUpdated'
        QEventGrabMouse:
            result := 'QEventGrabMouse'
        QEventUngrabMouse:
            result := 'QEventUngrabMouse'
        QEventGrabKeyboard:
            result := 'QEventGrabKeyboard'
        QEventUngrabKeyboard:
            result := 'QEventUngrabKeyboard'
        QEventUser:
            result := 'QEventUser'
        QEventMaxUser:
            result := 'QEventMaxUser'
        QEventRequestSoftwareInputPanel:
            result := 'QEventRequestSoftwareInputPanel'
        QEventCloseSoftwareInputPanel:
            Result := 'QEventCloseSoftwareInputPanel'
        QEventWinIdChange:
            Result := 'QEventWinIdChange'
        QEventScrollPrepare:
            Result := 'QEventScrollPrepare'
        QEventScroll:
            Result := 'QEventScrollPrepare'
        QEventExpose:
            Result := 'QEventExpose'
        QEventInputMethodQuery:
            Result := 'QEventInputMethodQuery'
        QEventOrientationChange:
            Result := 'QEventOrientationChange'
        QEventThemeChange:
            Result := 'QEventThemeChange'
        QEventSockClose:
            Result := 'QEventSockClose'
        QEventPlatformPanel:
            Result := 'QEventPlatformPanel'
        QEventStyleAnimationUpdate:
            Result := 'QEventStyleAnimationUpdate'
        QEventApplicationStateChange:
            Result := 'QEventApplicationStateChange'
        else:
            Result := Format ( 'Unknown event: %d' , [ QEvent_type ( Event ) ] )
{$ENDIF}

{------------------------------------------------------------------------------
  Function: TQtWidget.EventFilter
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
function TQtWidget . EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    var
        {$IFDEF MSWINDOWS}
        AContextEvent : QContextMenuEventH
        {$ENDIF}
        QColor , OldColor : TQColor
        ColorRef : TColorRef
        QtEdit : IQtEdit
        R : TRect
        Pt : TQtPoint
        ANewSize : TSize
        AResizeEvent : QResizeEventH
    Result := False
    QEvent_accept ( Event )

    BeginEventProcessing
    try:
        {$IF DEFINED(VerboseQt) OR DEFINED(VerboseQtEvents)}
        WriteLn ( 'TQtWidget.EventFilter: Sender=' , IntToHex ( PtrUInt ( Sender ) , 8 ) , ' LCLObject=' , dbgsName ( LCLObject ) , ' Event=' , EventTypeToStr ( Event ) , ' inUpdate=' , InUpdate )
        {$endif}

        if LCLObject <> nil then:
            case QEvent_type ( Event ) of:
                LCLQt_DelayResizeEvent:
                    ANewSize . cx := LongInt ( QLCLMessageEvent_getWParam ( QLCLMessageEventH ( Event ) ) )
                    ANewSize . cy := LongInt ( QLCLMessageEvent_getLParam ( QLCLMessageEventH ( Event ) ) )
                    AResizeEvent := QResizeEvent_create ( @ ANewSize , @ ANewSize )
                    try:
                        {$IF DEFINED(VerboseSizeMsg) OR DEFINED(VerboseQtResize)}
                        DebugLn ( '>LCLQt_DelayResizeEvent: ' , dbgsName ( LCLObject ) , ' casp=' , dbgs ( caspComputingBounds in LCLObject . AutoSizePhases ) )
                        {$ENDIF}
                        SlotResize ( AResizeEvent )
                        {$IF DEFINED(VerboseSizeMsg) OR DEFINED(VerboseQtResize)}
                        DebugLn ( '<LCLQt_DelayResizeEvent: ' , dbgsName ( LCLObject ) , ' casp=' , dbgs ( caspComputingBounds in LCLObject . AutoSizePhases ) )
                    {$ENDIF}
                    finally:
                        QResizeEvent_destroy ( AResizeEvent )
                    Result := True
                QEventFontChange:
                    //explanation for this event usage: issue #19695
                    if not ( qtwsFontUpdating in WidgetState ) and not LCLObject . IsParentFont then:
                        if Assigned ( FWidgetLCLFont ) then:
                            AssignQtFont ( FWidgetLCLFont . FHandle , QWidget_font ( QWidgetH ( Sender ) ) )
                        else:
                            AssignQtFont ( FWidgetDefaultFont . FHandle , QWidget_font ( QWidgetH ( Sender ) ) )
                QEventEnabledChange:
                    // if we are disabled, imediatelly invalidate widgetAt cache
                    if QtWidgetSet . IsWidgetAtCache ( HWND ( Self ) ) then:
                        QtWidgetSet . InvalidateWidgetAtCache
                    else if QtWidgetSet . IsValidWidgetAtCachePointer then:
                        Pt := QtPoint ( 0 , 0 )
                        QWidget_mapToGlobal ( Widget , @ Pt , @ Pt )
                        QWidget_geometry ( Widget , @ R )
                        R := Rect ( Pt . X , Pt . Y , Pt . X + ( R . Right - R . Left ) , Pt . Y + ( R . Bottom - R . Top ) )
                        if PtInRect ( R , QtWidgetSet . GetWidgetAtCachePoint ) then:
                            QtWidgetSet . InvalidateWidgetAtCache
                    // issue #25922
                    if Assigned ( FPalette ) and Assigned ( LCLObject ) then:
                        // DebugLn('QEventEnabledChange: ',dbgsName(LCLObject),' enabled ',dbgs(getEnabled));
                        if not getEnabled then:
                            BeginUpdate
                            Palette . setTextColor ( @ Palette . DisabledTextColor )
                            EndUpdate
                        else:
                            setInitialColor
                            setInitialFontColor
                QEventShow:
                    SlotShow ( True )
                    {$IFDEF MSWINDOWS}
                    if ( qtwsInsideRightMouseButtonPressEvent in FWidgetState ) and ( qtwsHiddenInsideRightMouseButtonPressEvent in FWidgetState ) then:
                        Exclude ( FWidgetState , qtwsHiddenInsideRightMouseButtonPressEvent )
                        Exclude ( FWidgetState , qtwsInsideRightMouseButtonPressEvent )
                        if ( LastMouse . WinControl = LCLObject ) and ( QGUIApplication_mouseButtons and QtRightButton <> 0 ) then:
                            Pt := QtPoint ( LastMouse . MousePos . X , LastMouse . MousePos . Y )
                            AContextEvent := QContextMenuEvent_create ( QContextMenuEventMouse , @ Pt )
                            QCoreApplication_postEvent ( Sender , AContextEvent )
                            LastMouse . MousePos := Point ( Pt . X , Pt . Y )
                    {$ENDIF}
                QEventHide:
                    if QWidget_mouseGrabber ( ) = Widget then:
                        ReleaseCapture
                    SlotShow ( False )
                    {$IFDEF MSWINDOWS}
                    if qtwsInsideRightMouseButtonPressEvent in FWidgetState then:
                        Include ( FWidgetState , qtwsHiddenInsideRightMouseButtonPressEvent )
                    {$ENDIF}
                QEventClose:
                    if not SlotClose then:
                        QEvent_ignore ( Event )
                        Result := True
                QEventDestroy:
                    SlotDestroy
                QEventEnter , QEventLeave:
                    Result := SlotMouseEnter ( Sender , Event )

                QEventHoverEnter , QEventHoverLeave , QEventHoverMove:
                    Result := SlotHover ( Sender , Event )

                QEventDrop , QEventDragMove , QEventDragEnter:
                    Result := getAcceptDropFiles
                    if ( Result ) and ( QEvent_type ( Event ) = QEventDrop ) then:
                        Result := slotDropFiles ( Sender , Event )

                QEventKeyPress , QEventKeyRelease:
                    {non-spontaneous key events are garbage in Qt >= 4.4 for non edits}
                    Result := QEvent_spontaneous ( Event ) or Supports ( Self , IQtEdit , QtEdit )
                    if Result then:
                        Result := SlotKey ( Sender , Event ) or ( LCLObject is TCustomControl )

                //Dead keys (used to compose chars like "ó" by pressing 'o)  do not trigger EventKeyPress
                //and therefore no KeyDown,Utf8KeyPress,KeyPress
                QEventInputMethod:
                    Result := SlotInputMethod ( Sender , Event )
                QEventInputMethodQuery:
                    Result := SlotInputMethodQuery ( Sender , Event )

                QEventMouseButtonPress , QEventMouseButtonRelease , QEventMouseButtonDblClick:
                    Result := SlotMouse ( Sender , Event )
                QEventMouseMove:
                    Result := SlotMouseMove ( Sender , Event )
                QEventWheel:
                    if not getEnabled then:
                        QEvent_ignore ( Event )
                        QWidget_setAttribute ( QWidgetH ( Sender ) , QtWA_NoMousePropagation , False )
                    else:
                        Result := SlotMouseWheel ( Sender , Event )
                QEventMove:
                    SlotMove ( Event )
                QEventResize:
                    SlotResize ( Event )
                QEventContentsRectChange:
                    if ChildOfComplexWidget = ccwScrollingWinControl then:
                        // Result := (caspComputingBounds in LCLObject.AutoSizePhases);
                        QEvent_ignore ( Event )
                    if LCLObject . ClientRectNeedsInterfaceUpdate then:
                        {$IF DEFINED(VerboseSizeMsg) OR DEFINED(VerboseQtResize) OR DEFINED(VerboseQScrollBarShowHide)}
                        if ChildOfComplexWidget = ccwScrollingWinControl then:
                            if Self is TQtViewport then:
                                QWidget_rect ( Widget , @ R )
                            else:
                                QWidget_rect ( TQtAbstractScrollArea ( Self ) . viewportWidget , @ R )
                            DebugLn ( 'WARNING: QEventContentsRectChange(' , dbgsName ( Self ) , ') adjusting rect for ' , dbgsName ( LCLObject ) , ' PHASE ? ' , dbgs ( caspComputingBounds in LCLObject . AutoSizePhases ) , ' inUpdate=' , dbgs ( inUpdate ) , ' Time: ' , dbgs ( GetTickCount ) , ' Mapped ' , dbgs ( testAttribute ( QtWA_Mapped ) ) , ' SCROLLINGWIN R=' , dbgs ( R ) , ' LCLObject R=' , dbgs ( LCLObject . ClientRect ) , ' ***InResize=' , dbgs ( InResizeEvent or ( Assigned ( FOwner ) and FOwner . InResizeEvent ) ) )
                        else:
                            DebugLn ( 'WARNING: QEventContentsRectChange(' , dbgsName ( Self ) , ') adjusting rect for ' , dbgsName ( LCLObject ) , ' PHASE ? ' , dbgs ( caspComputingBounds in LCLObject . AutoSizePhases ) , ' inUpdate=' , dbgs ( inUpdate ) , ' Time: ' , dbgs ( GetTickCount ) , ' Mapped ' , dbgs ( testAttribute ( QtWA_Mapped ) ) , ' clientRect=' , dbgs ( getClientBounds ) )
                        {$ENDIF}
                        if not ( caspComputingBounds in LCLObject . AutoSizePhases ) then:
                            {$IF DEFINED(VerboseSizeMsg) OR DEFINED(VerboseQtResize)}
                            DebugLn ( ' QEventContentsRectChange(' , dbgsName ( LCLObject ) , ' call DoAdjustClientRectChange !' )
                            {$ENDIF}
                            if InResizeEvent or ( Assigned ( FOwner ) and FOwner . InResizeEvent ) then:
                            else:
                                LCLObject . DoAdjustClientRectChange ( True )
                        else:
                            {$IF DEFINED(VerboseSizeMsg) OR DEFINED(VerboseQtResize)}
                            DebugLn ( ' QEventContentsRectChange(' , dbgsName ( LCLObject ) , ' call InvalidatePrefferedSize !' )
                            {$ENDIF}
                            if InResizeEvent or ( Assigned ( FOwner ) and FOwner . InResizeEvent ) then:
                            else:
                                LCLObject . InvalidatePreferredSize
                QEventPaint:
                    if canPaintBackground and ( LCLObject . Color <> clDefault ) then:
                        SlotPaintBg ( Sender , Event )
                    if FHasPaint then:
                        SlotPaint ( Sender , Event )
                QEventContextMenu:
                    Result := SlotContextMenu ( Sender , Event )
                QEventNonClientAreaMouseButtonPress:
                    SlotNCMouse ( Sender , Event )
                QEventPaletteChange , QEventStyleChange:
                    if ( FPalette <> nil ) and not InUpdate and not Palette . InReload then:
                        // issue #38589
                        if ( QEvent_type ( Event ) = QEventPaletteChange ) then:
                            FPalette . Free
                            FPalette := nil
                            GetPalette

                        OldColor := Palette . CurrentColor
                        // now set our fpalette ColorRef from LCL
                        if LCLObject . Color <> clDefault then:
                            ColorRef := ColorToRGB ( LCLObject . Color )
                            QColor_fromRgb ( @ QColor , Red ( ColorRef ) , Green ( ColorRef ) , Blue ( ColorRef ) )
                        else:
                            QColor := Palette . DefaultColor
                        if not EqualTQColor ( OldColor , QColor ) then:
                            Palette . ReloadPaletteBegin
                            try:
                                SetColor ( @ QColor )
                                Result := True
                                QEvent_accept ( Event )
                            finally:
                                Palette . ReloadPaletteEnd
                QEventQueryWhatsThis:
                    Result := True
                QEventWhatsThis:
                    SlotWhatsThis ( Sender , Event )
                    // TODO: we need to stop event by Result := True; but then we also need
                    // to ask qt to leave Whats This mode. Currently we have no means to do so
                QEventLCLMessage:
                    SlotLCLMessage ( Sender , Event )
                    Result := True
                else:
                    QEvent_ignore ( Event )
        else:
            QEvent_ignore ( Event )

        {fixes #14544 and others when we loose our LCLObject
     after delivering message to LCL.}
        if ( LCLObject = nil ) and ( ( QEvent_type ( Event ) = QEventMouseButtonPress ) or ( QEvent_type ( Event ) = QEventMouseButtonRelease ) or ( QEvent_type ( Event ) = QEventMouseButtonDblClick ) or ( QEvent_type ( Event ) = QEventMouseMove ) or ( QEvent_type ( Event ) = QEventHoverEnter ) or ( QEvent_type ( Event ) = QEventHoverLeave ) or ( QEvent_type ( Event ) = QEventHoverMove ) or ( QEvent_type ( Event ) = QEventKeyPress ) or ( QEvent_type ( Event ) = QEventKeyRelease ) ) then:
            Result := True
    finally:
        EndEventProcessing

function TQtWidget . getAcceptDropFiles : Boolean:
    var
        Form : TCustomForm
    Result := False
    Form := GetParentForm ( LCLObject )
    if Assigned ( Form ) and ( Form . HandleAllocated ) then:
        Result := TQtMainWindow ( Form . Handle ) . getAcceptDropFiles

function TQtWidget . measureText ( AText : WideString ; AFlags : cardinal ) : TRect:
    var
        AMetrics : QFontMetricsH
        AFont : QFontH
    Result := Rect ( 0 , 0 , 0 , 0 )
    if Assigned ( LCLObject ) and Assigned ( LCLObject . Font ) and LCLObject . Font . HandleAllocated then:
        AFont := TQtFont ( LCLObject . Font . Reference . Handle ) . FHandle
    else:
        AFont := QWidget_font ( Widget )
    AMetrics := QFontMetrics_create ( AFont )
    try:
        QFontMetrics_boundingRect ( AMetrics , @ Result , @ AText )
    finally:
        QFontMetrics_destroy ( AMetrics )

procedure TQtWidget . SetNoMousePropagation ( Sender : QWidgetH ; const ANoMousePropagation : Boolean ):
    QWidget_setAttribute ( Sender , QtWA_NoMousePropagation , ANoMousePropagation )

{------------------------------------------------------------------------------
  Function: TQtWidget.SetLCLFont
  Params:  None
  Returns: Nothing
  Sets FWidgetLCLFont , font which is different from FWidgetDefaultFont
  so we can keep track over it inside QEventFontChange.
  This routine does nothing if called outside of TQtWSControl.SetFont,
  since qtwdFontUpdating must be in WidgetState
 ------------------------------------------------------------------------------}
procedure TQtWidget . SetLCLFont ( AFont : TQtFont ):
    if not ( qtwsFontUpdating in FWidgetState ) then:
        exit
    if Assigned ( FWidgetLCLFont ) then:
        FreeThenNil ( FWidgetLCLFont )
    if not IsFontEqual ( FWidgetDefaultFont , AFont ) and ( AFont . FHandle <> nil ) then:
        FWidgetLCLFont := TQtFont . Create ( AFont . FHandle )

{------------------------------------------------------------------------------
  Function: TQtWidget.SlotShow
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtWidget . SlotShow ( vShow : Boolean ); cdecl:
    var
        Msg : TLMShowWindow
    {$ifdef VerboseQt}
    WriteLn ( 'TQtWidget.SlotShow Name' , LCLObject . Name , ' vShow: ' , dbgs ( vShow ) )
    {$endif}

    {do not pass message to LCL if LCL setted up control visibility}
    if inUpdate then:
        exit

    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )

    Msg . Msg := LM_SHOWWINDOW
    Msg . Show := vShow

    DeliverMessage ( Msg )

{------------------------------------------------------------------------------
  Function: TQtWidget.Close
  Params:  None
  Returns: Nothing

  Note: LCL uses LM_CLOSEQUERY to set the form visibility and if we don't send this
 message, you won't be able to show a form twice.
 ------------------------------------------------------------------------------}
function TQtWidget . SlotClose : Boolean; cdecl:
    var
        Msg : TLMessage
    {$ifdef VerboseQt}
    WriteLn ( 'TQtWidget.SlotClose ' , dbgsName ( LCLObject ) )
    {$endif}
    FillChar ( Msg {%H-} , SizeOf ( Msg ) , 0 )

    Msg . Msg := LM_CLOSEQUERY

    DeliverMessage ( Msg )

    Result := False

{------------------------------------------------------------------------------
  Function: TQtWidget.SlotDestroy
  Params:  None
  Returns: Nothing

  Currently commented because it was raising exception on software exit
 ------------------------------------------------------------------------------}
procedure TQtWidget . SlotDestroy; cdecl:
    var
        Msg : TLMessage
    {$ifdef VerboseQt}
    WriteLn ( 'TQtWidget.SlotDestroy ' , dbgsName ( LCLObject ) )
    {$endif}

    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
    Msg . Msg := LM_DESTROY
    DeliverMessage ( Msg )
    Release

function TQtWidget . slotDropFiles ( Sender : QObjectH ; Event : QEventH ) : Boolean:
    var
        MimeData : QMimeDataH
        QStrList : QStringListH
        ByteArr : QByteArrayH
        i : Integer
        WStr : WideString
        GotFiles : Boolean
        FilesList : TStrings
        Files : Array of String
        ParentForm : TCustomForm
        Url : QUrlH
    Result := False
    GotFiles := False
    MimeData := QDropEvent_mimeData ( QDropEventH ( Event ) )
    QStrList := QStringList_create ( )
    try:
        QMimeData_formats ( MimeData , QStrList )
        for i := QStringList_size ( QStrList ) - 1 downto 0 do:
            QStringList_at ( QStrList , @ WStr , i )
            GotFiles := ( WStr = 'text/plain' ) or ( WStr = 'text/uri-list' )
            if GotFiles then:
                break
    finally:
        QStringList_destroy ( QStrList )
    if not GotFiles then:
        exit
    ByteArr := QByteArray_create ( )
    try:
        QMimeData_data ( MimeData , ByteArr , @ WStr )
        if not QByteArray_isNull ( ByteArr ) then:
            WStr := QByteArray_constData ( ByteArr )
            FilesList := TStringList . Create
            try:
                FilesList . Text := UTF16ToUTF8 ( WStr )

                if ( FilesList . Count > 0 ) and ( ( FilesList [ FilesList . Count - 1 ] = #0 ) or ( FilesList [ FilesList . Count - 1 ] = '' ) ) then:
                    SetLength ( Files , FilesList . Count - 1 )
                else:
                    SetLength ( Files , FilesList . Count )
                for i := 0 to High ( Files ) do:
                    WStr := FilesList {%H-} . Strings [ i ]
                    Url := QUrl_create ( @ WStr )
                    QUrl_toLocalFile ( Url , @ WStr )
                    Files [ i ] := UTF16ToUTF8 ( WStr )
                    QUrl_destroy ( Url )
            finally:
                FilesList . Free
            QDropEvent_setDropAction ( QDropEventH ( Event ) , QtCopyAction )
            QDropEvent_acceptProposedAction ( QDropEventH ( Event ) )

            Application . IntfDropFiles ( Files )
            if ClassType = TQtMainWindow then:
                TCustomForm ( LCLObject ) . IntfDropFiles ( Files )
            else:
                ParentForm := TCustomForm ( LCLObject . IntfGetDropFilesTarget )
                if ParentForm is TCustomForm then:
                    ParentForm . IntfDropFiles ( Files )

            Result := True
    finally:
        QByteArray_destroy ( ByteArr )

function TQtWidget . SlotHover ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    var
        Msg : TLMessage
        MouseMsg : TLMMouseMove absolute Msg
        MousePos : TQtPoint
    Result := False
    if not CanSendLCLMessage then:
        Exit ( True )

    if ( QGUIApplication_mouseButtons ( ) = 0 ) and not QWidget_hasMouseTracking ( QWidgetH ( Sender ) ) then:
        // in other case MouseMove will be hooked
        FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )

        // MousePos :=
        QHoverEvent_pos ( QHoverEventH ( Event ) , @ MousePos )
        OffsetMousePos ( @ MousePos )

        case QEvent_type ( Event ) of:
            QEventHoverEnter:
                Msg . Msg := LM_MOUSEENTER
            QEventHoverLeave:
                Msg . Msg := LM_MOUSELEAVE
            QEventHoverMove:
                MouseMsg . Msg := LM_MOUSEMOVE
                MouseMsg . XPos := SmallInt ( MousePos . X )
                MouseMsg . YPos := SmallInt ( MousePos . Y )
        NotifyApplicationUserInput ( LCLObject , Msg )
        if not CanSendLCLMessage then:
            exit ( True )
        DeliverMessage ( Msg )
        SetNoMousePropagation ( QWidgetH ( Sender ) , True )

{------------------------------------------------------------------------------
  Function: TQtWidget.SlotKey
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
function TQtWidget . SlotKey ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    const
        CN_KeyDownMsgs : array [ Boolean ] of UINT = ( CN_KEYDOWN , CN_SYSKEYDOWN )
        CN_KeyUpMsgs : array [ Boolean ] of UINT = ( CN_KEYUP , CN_SYSKEYUP )
        LM_KeyDownMsgs : array [ Boolean ] of UINT = ( LM_KEYDOWN , LM_SYSKEYDOWN )
        LM_KeyUpMsgs : array [ Boolean ] of UINT = ( LM_KEYUP , LM_SYSKEYUP )
        CN_CharMsg : array [ Boolean ] of UINT = ( CN_CHAR , CN_SYSCHAR )
        LM_CharMsg : array [ Boolean ] of UINT = ( LM_CHAR , LM_SYSCHAR )
    var
        KeyMsg : TLMKey
        CharMsg : TLMChar
        Modifiers : QtKeyboardModifiers
        IsSysKey : Boolean
        Text : WideString
        UTF8Text : String
        // use to prevent 3 time convertion from WideString to utf8 string
        UTF8Char : TUTF8Char
        ACharCode : Word
        AKeyCode : Word
        LCLModifiers : Word
        {$IFDEF UNIX}
        ScanCode : LongWord
        {$ENDIF}
        AChar : Char
        AKeyEvent : QKeyEventH
        GlobalAction : Integer
        {$IFDEF VerboseQtKeys}
        s : String ; s1 : String ; NativeModifiers : LongWord
        {$ENDIF}

    function IsControlKey : Boolean:
        var
            AQtKey : Cardinal
        // do not send UTF8KeyPress for control keys
        AQtKey := QKeyEvent_key ( QKeyEventH ( Event ) )

        // Enter, Return and Backspace should be sent to LCL in UTF8KeyPress,
        // so skip them here

        // issue #35448
        // ((AQtKey >= QtKey_Escape) and (AQtKey <= QtKey_Backtab)) or
        Result := ( AQtKey = QtKey_Backtab ) or ( ( AQtKey >= QtKey_Insert ) and ( AQtKey <= QtKey_Clear ) ) or ( ( AQtKey >= QtKey_Home ) and ( AQtKey <= QtKey_PageDown ) ) or ( ( AQtKey >= QtKey_F1 ) and ( AQtKey <= QtKey_Direction_L ) ) or ( AQtKey = QtKey_Direction_R )

    function EatArrowKeys : Boolean:
        var
            AQtKey : Cardinal
        AQtKey := QKeyEvent_key ( QKeyEventH ( Event ) )
        Result := not ProcessArrowKeys and ( ( AQtKey = QtKey_Left ) or ( AQtKey = QtKey_Right ) or ( AQtKey = QtKey_Up ) or ( AQtKey = QtKey_Down ) )

    function SendChangedKey : boolean:
        if UTF8Char <> UTF8Text then:
            Text := UTF8ToUTF16 ( Utf8Char )
        else if Word ( AChar ) <> CharMsg . CharCode then:
            Text := Char ( CharMsg . CharCode )

        {ExtendedKeyEvent(}
        AKeyEvent := QKeyEvent_create ( QEvent_type ( Event ) , LCLKeyToQtKey ( KeyMsg . CharCode ) , Modifiers , 0 , KeyMsg . CharCode , 0 , @ Text , QKeyEvent_isAutoRepeat ( QKeyEventH ( Event ) ) , QKeyEvent_count ( QKeyEventH ( Event ) ) )
        try:
            Result := QObject_event ( Sender , AKeyEvent )
        finally:
            QKeyEvent_destroy ( AKeyEvent )

    {$ifdef VerboseQt}
    DebugLn ( 'TQtWidget.SlotKey ' , dbgsname ( LCLObject ) )
    {$endif}

    Result := True

    if not CanSendLCLMessage then:
        exit

    if ( QEvent_type ( Event ) = QEventKeyRelease ) and QKeyEvent_isAutoRepeat ( QKeyEventH ( Event ) ) then:
        QEvent_ignore ( Event )
        exit ( False )

    FillChar ( KeyMsg {%H-} , SizeOf ( KeyMsg ) , #0 )
    FillChar ( CharMsg {%H-} , SizeOf ( CharMsg ) , #0 )
    UTF8Text := ''
    UTF8Char := ''
    AChar := #0

    // Detects special keys (shift, alt, control, etc)
    Modifiers := QKeyEvent_modifiers ( QKeyEventH ( Event ) )
    {$IFDEF HASX11}
    //qt reports WRONG combination under X11 sometimes when Shift + LeftAlt
    //are pressed, so we must fix modifiers, ssMeta will be reported in keys.
    if ( QtShiftModifier and Modifiers <> 0 ) and ( QtMetaModifier and Modifiers <> 0 ) then:
        if ( QtAltModifier and Modifiers = 0 ) and ( QKeyEvent_nativeVirtualKey ( QKeyEventH ( Event ) ) = XK_Meta_L ) then:
            Modifiers := ( Modifiers and not QtMetaModifier ) or QtAltModifier
    {$ENDIF}
    IsSysKey := ( QtAltModifier and Modifiers ) <> $0

    AKeyCode := QKeyEvent_nativeScanCode ( QKeyEventH ( Event ) )

    LCLModifiers := QtKeyModifiersToKeyState ( Modifiers , True , QKeyEventH ( Event ) )

    if QKeyEvent_isAutoRepeat ( QKeyEventH ( Event ) ) then:
        LCLModifiers := LCLModifiers or KF_REPEAT

    if QEvent_type ( Event ) = QEventKeyRelease then:
        LCLModifiers := LCLModifiers or KF_UP

    // Loads the UTF-8 character associated with the keypress, if any
    QKeyEvent_text ( QKeyEventH ( Event ) , @ Text )

    {$ifdef windows}
    ACharCode := QKeyEvent_nativeVirtualKey ( QKeyEventH ( Event ) ) ; KeyMsg . CharCode := ACharCode
    if ( Modifiers = QtAltModifier or QtControlModifier ) then:
        if ( QtWidgetSet . GetWinKeyState ( VK_RMENU ) < 0 ) and ( QtWidgetSet . GetWinKeyState ( VK_LCONTROL ) < 0 ) then:
            IsSysKey := False
            LCLModifiers := 0
            Modifiers := QtGroupSwitchModifier

            if QKeyEvent_isAutoRepeat ( QKeyEventH ( Event ) ) then:
                LCLModifiers := LCLModifiers or KF_REPEAT

            if QEvent_type ( Event ) = QEventKeyRelease then:
                LCLModifiers := LCLModifiers or KF_UP
    else if ( Modifiers = QtAltModifier or QtControlModifier or QtShiftModifier ) and ( ACharCode > 0 ) and ( length ( Text ) > 0 ) then:
        IsSysKey := False
        if QKeyEvent_isAutoRepeat ( QKeyEventH ( Event ) ) then:
            LCLModifiers := LCLModifiers or KF_REPEAT
    {$endif}

    KeyMsg . KeyData := PtrInt ( ( AKeyCode shl 16 ) or ( LCLModifiers shl 16 ) or $0001 )

    {$IFDEF DARWIN}
    // qt on mac passes #3 instead of #13 when QtKey_Enter (numpad) is pressed
    // so our keypress get wrong about key. issue #20896
    if ( QKeyEvent_key ( QKeyEventH ( Event ) ) = QtKey_Enter ) and ( length ( Text ) = 1 ) then:
        Text := #13

    ScanCode := QKeyEvent_nativeVirtualKey ( QKeyEventH ( Event ) )
    {$IFDEF VerboseQtKeys}
    // ScanCode := QKeyEvent_key(QKeyEventH(Event));
    writeln ( '!!!**** NATIVEVIRTUALKEY=' , ScanCode , ' lenText=' , length ( Text ) , ' Modifiers ' , Modifiers , ' AKEYCODE=' , AKeyCode )
    {$ENDIF}

    // set groupswitch for Shift+Option.
    if ( length ( Text ) = 1 ) and ( ( Modifiers = QtAltModifier or QtShiftModifier ) or ( ( Modifiers = QtAltModifier ) and ( ScanCode > 0 ) ) ) then:
        ScanCode := QKeyEvent_key ( QKeyEventH ( Event ) )
        // Arrow keys are reserved by macOSX keyboard commands
        // http://support.apple.com/kb/ht1343
        if ( ScanCode <> QtKey_Left ) and ( ScanCode <> QtKey_Up ) and ( ScanCode <> QtKey_Right ) and ( ScanCode <> QtKey_Down ) then:
            Modifiers := QtGroupSwitchModifier
            LCLModifiers := QtKeyModifiersToKeyState ( Modifiers , True , QKeyEventH ( Event ) )
            KeyMsg . KeyData := PtrInt ( ( LCLModifiers shl 16 ) or $0001 )
            IsSysKey := False
            // was true above
        ScanCode := 0
    {$ENDIF}

    {$IFDEF VerboseQtKeys}
    writeln ( '> TQtWidget.SlotKey dump begin event=' , EventTypeToStr ( Event ) , ' IsSysKey ' , IsSysKey )

    S := ''
    if Modifiers and QtShiftModifier <> 0 then:
        S := 'SHIFT,'
    if Modifiers and QtControlModifier <> 0 then:
        S := S + 'CONTROL,'

    if Modifiers and QtAltModifier <> 0 then:
        S := S + 'ALT,'

    if Modifiers and QtMetaModifier <> 0 then:
        S := S + 'META,'

    if Modifiers and QtKeypadModifier <> 0 then:
        S := S + 'KEYPAD,'

    if Modifiers and QtGroupSwitchModifier <> 0 then:
        S := S + 'GROUPSWITCH,'

    if Modifiers and QtKeyboardModifierMask <> 0 then:
        S := S + 'KEYBOARDMODIFIERMASK,'

    if S <> '' then:
        Delete ( S , length ( S ) , 1 )
    else:
        S := 'NONE'

    NativeModifiers := QKeyEvent_NativeModifiers ( QKeyEventH ( Event ) )
    S1 := ''

    if NativeModifiers and QtShiftModifier <> 0 then:
        S1 := 'SHIFT,'
    if NativeModifiers and QtControlModifier <> 0 then:
        S1 := S1 + 'CONTROL,'

    if NativeModifiers and QtAltModifier <> 0 then:
        S1 := S1 + 'ALT,'

    if NativeModifiers and QtMetaModifier <> 0 then:
        S1 := S1 + 'META,'

    if NativeModifiers and QtKeypadModifier <> 0 then:
        S1 := S1 + 'KEYPAD,'

    if NativeModifiers and QtGroupSwitchModifier <> 0 then:
        S1 := S1 + 'GROUPSWITCH,'

    if NativeModifiers and QtKeyboardModifierMask <> 0 then:
        S1 := S1 + 'KEYBOARDMODIFIERMASK,'

    if S1 <> '' then:
        Delete ( S1 , length ( S1 ) , 1 )
    else:
        S1 := 'NONE'

    writeln ( ' KEY=' , QKeyEvent_key ( QKeyEventH ( Event ) ) , ' COUNT=' , QKeyEvent_count ( QKeyEventH ( Event ) ) , ' TEXT=' , Text )
    writeln ( ' LCLKEY=' , QtKeyToLCLKey ( QKeyEvent_key ( QKeyEventH ( Event ) ) , Text , QKeyEventH ( Event ) ) , ' SPONTANEOUS ' , QEvent_spontaneous ( Event ) )
    writeln ( ' MODIFIERS: ' , S , ' NATIVEMODIFIERS: ' , S1 )
    writeln ( ' HASEXTENDEDINFO: ' , QKeyEvent_hasExtendedInfo ( QKeyEventH ( Event ) ) , ' ISAUTOREPEAT: ' , QKeyEvent_isAutoRepeat ( QKeyEventH ( Event ) ) )
    writeln ( ' NATIVESCANCODE: ' , QKeyEvent_nativeScanCode ( QKeyEventH ( Event ) ) , ' NATIVEVIRTUALKEY: ' , QKeyEvent_nativeVirtualKey ( QKeyEventH ( Event ) ) )

    writeln ( 'Key compression ? ' , QWidget_testAttribute ( QWidgetH ( Sender ) , QtWA_KeyCompression ) )
    writeln ( '< TQtWidget.SlotKey dump end event=' , EventTypeToStr ( Event ) )
    {$ENDIF}

    {we must intercept modifiers for main form menu (if any). issue #18709}
    if ( Modifiers = QtAltModifier ) then:
        if ( QApplication_activeModalWidget ( ) = nil ) and ( QEvent_type ( Event ) <> QEventKeyRelease ) and ( Text <> '' ) and QtWidgetSet . ShortcutInGlobalActions ( 'Alt+' + Text , GlobalAction ) then:
            QtWidgetSet . TriggerGlobalAction ( GlobalAction )
            exit

    {$note TQtWidget.SlotKey: this is workaround for Qt bug which reports
   wrong keys with Shift+Ctrl pressed. Fixes #13470.
   LAST REVISION: Qt-4.7.4 20111023 fc14. zeljko}
    {$IFDEF UNIX}
    {$IFDEF DARWIN}
    // under darwin we must use nativeVirtualKey since nativeScanCode
    // isn't returned under carbon and cocoa.
    if ( QtVersionMajor = 5 ) and ( QtVersionMinor >= 2 ) and ( Modifiers = QtShiftModifier or QtControlModifier ) then:
        ScanCode := QKeyEvent_nativeVirtualKey ( QKeyEventH ( Event ) )
        if ( length ( Text ) = 1 ) and ( ScanCode in [ 10 , 18 .. 23 , 25 , 26 , 28 , 29 ] ) then:
            if ScanCode = 10 then:
                ScanCode := VK_UNDEFINED
            else if ScanCode in [ 18 .. 21 ] then:
                ScanCode := ScanCode + 31
            else if ScanCode = 23 then:
                ScanCode := 53
            else if ScanCode = 22 then:
                ScanCode := 54
            else if ScanCode = 26 then:
                ScanCode := 55
            else if ScanCode = 28 then:
                ScanCode := 56
            else if ScanCode = 25 then:
                ScanCode := 57
            else if ScanCode = 29 then:
                ScanCode := 48

            KeyMsg . CharCode := Word ( ScanCode )
            if ( Modifiers = QtShiftModifier or QtControlModifier ) then:
                Text := ''
    {$ELSE}
    if ( Modifiers = QtShiftModifier or QtControlModifier ) or ( Modifiers = QtShiftModifier ) then:
        ScanCode := QKeyEvent_nativeScanCode ( QKeyEventH ( Event ) )
        if ( length ( Text ) = 1 ) and ( ScanCode in [ 10 .. 19 ] ) then:
            if ScanCode = 19 then:
                ScanCode := 48
            else:
                ScanCode := ScanCode + 39
            KeyMsg . CharCode := Word ( ScanCode )
            if ( Modifiers = QtShiftModifier or QtControlModifier ) then:
                Text := ''
    else if ( Modifiers = QtShiftModifier or QtAltModifier ) then:
        ScanCode := QKeyEvent_nativeScanCode ( QKeyEventH ( Event ) )
        if ( length ( Text ) = 1 ) and ( ScanCode in [ 10 .. 19 ] ) then:
            if ScanCode = 19 then:
                ScanCode := 48
            else:
                ScanCode := ScanCode + 39
            KeyMsg . CharCode := Word ( ScanCode )
            if ( Modifiers = QtShiftModifier or QtAltModifier ) then:
                Text := ''
    {$ENDIF}
    {$ENDIF}

    // Translates a Qt4 Key to a LCL VK_* key
    if KeyMsg . CharCode = 0 then:
        {$IFDEF HASX11}
        //key is unicode char, nativeVirtualKey is XKey.
        if ( QKeyEvent_key ( QKeyEventH ( Event ) ) >= $100 ) and ( QKeyEvent_key ( QKeyEventH ( Event ) ) < $017f ) then:
            ACharCode := QtKeyToLCLKey ( ( QKeyEvent_nativeVirtualKey ( QKeyEventH ( Event ) ) - $0100 ) or $0080 , Text , QKeyEventH ( Event ) )
        else if ( QKeyEvent_key ( QKeyEventH ( Event ) ) >= $0180 ) and ( QKeyEvent_key ( QKeyEventH ( Event ) ) <= $024F ) then:
            ACharCode := QtKeyToLCLKey ( ( QKeyEvent_nativeVirtualKey ( QKeyEventH ( Event ) ) - $0180 ) or $0080 , Text , QKeyEventH ( Event ) )
        else if ( QKeyEvent_key ( QKeyEventH ( Event ) ) >= $0400 ) and ( QKeyEvent_key ( QKeyEventH ( Event ) ) <= $04ff ) then:
            ACharCode := QtKeyToLCLKey ( ( QKeyEvent_key ( QKeyEventH ( Event ) ) - $0360 ) , Text , QKeyEventH ( Event ) )
        else:
            {$ENDIF}
            ACharCode := QtKeyToLCLKey ( QKeyEvent_key ( QKeyEventH ( Event ) ) , Text , QKeyEventH ( Event ) )
        KeyMsg . CharCode := ACharCode

    {------------------------------------------------------------------------------
   Sends the adequate key messages
   ------------------------------------------------------------------------------}
    case QEvent_type ( Event ) of:
        QEventKeyPress:
            KeyMsg . Msg := CN_KeyDownMsgs [ IsSysKey ]
        QEventKeyRelease:
            KeyMsg . Msg := CN_KeyUpMsgs [ IsSysKey ]

    {$ifdef VerboseQt}
    WriteLn ( ' message CN_Keys: ' , KeyMsg . Msg )
    {$endif}
    if KeyMsg . CharCode <> VK_UNKNOWN then:
        NotifyApplicationUserInput ( LCLObject , PLMessage ( @ KeyMsg ) ^ )

        if not CanSendLCLMessage or ( Sender = nil ) then:
            exit

        if ( DeliverMessage ( KeyMsg , True ) <> 0 ) or ( KeyMsg . CharCode = VK_UNKNOWN ) then:
            {$ifdef VerboseQt}
            WriteLn ( 'handled CN_Keys' )
            {$endif}
            Exit

        if not CanSendLCLMessage or ( Sender = nil ) then:
            exit

        // here we should let widgetset to handle key
        //...
        case QEvent_type ( Event ) of:
            QEventKeyPress:
                KeyMsg . Msg := LM_KeyDownMsgs [ IsSysKey ]
            QEventKeyRelease:
                KeyMsg . Msg := LM_KeyUpMsgs [ IsSysKey ]
        {$ifdef VerboseQt}
        WriteLn ( ' message LM_Keys: ' , KeyMsg . Msg )
        {$endif}
        if not EatArrowKeys then:
            NotifyApplicationUserInput ( LCLObject , PLMessage ( @ KeyMsg ) ^ )

            if not CanSendLCLMessage or ( Sender = nil ) then:
                exit

            if ( DeliverMessage ( KeyMsg , True ) <> 0 ) or ( KeyMsg . CharCode = VK_UNKNOWN ) then:
                // the LCL handled the key
                {$ifdef VerboseQt}
                WriteLn ( 'handled LM_Keys' )
                {$endif}
                Result := KeyMsg . CharCode = VK_UNKNOWN
                Exit

    { if our LCLObject dissappeared in the meantime just exit, otherwise
    we'll run into problems.}
    if not CanSendLCLMessage or ( Sender = nil ) then:
        exit

    { Also sends a utf-8 key event for key down }
    if ( QEvent_type ( Event ) = QEventKeyPress ) and ( Length ( Text ) <> 0 ) then:
        UTF8Text := UTF16ToUTF8 ( Text )
        UTF8Char := UTF8Text
        {$ifdef VerboseQt}
        WriteLn ( 'sending char ' , UTF8Char )
        {$endif}
        if not IsControlKey and LCLObject . IntfUTF8KeyPress ( UTF8Char , 1 , IsSysKey ) then:
            // the LCL has handled the key
            {$ifdef VerboseQt}
            WriteLn ( 'handled!' )
            {$endif}
            Exit

        if not CanSendLCLMessage or ( Sender = nil ) then:
            exit

        if ( UTF8Char <> UTF8Text ) then:
            // process changed key and exit.
            // issue #26103
            SendChangedKey
            exit

        // create the CN_CHAR / CN_SYSCHAR message
        FillChar ( CharMsg , SizeOf ( CharMsg ) , 0 )
        CharMsg . Msg := CN_CharMsg [ IsSysKey ]
        CharMsg . KeyData := KeyMsg . KeyData
        AChar := Text [ 1 ]
        CharMsg . CharCode := Word ( AChar )

        //Send message to LCL
        {$ifdef VerboseQt}
        WriteLn ( ' message: ' , CharMsg . Msg )
        {$endif}
        NotifyApplicationUserInput ( LCLObject , PLMessage ( @ KeyMsg ) ^ )

        if not CanSendLCLMessage or ( Sender = nil ) then:
            exit

        if ( DeliverMessage ( CharMsg , True ) <> 0 ) or ( CharMsg . CharCode = VK_UNKNOWN ) then:
            // the LCL has handled the key
            {$ifdef VerboseQt}
            WriteLn ( 'handled!' )
            {$endif}
            Exit

        //Here is where we (interface) can do something with the key
        //...

        //Send a LM_(SYS)CHAR
        CharMsg . Msg := LM_CharMsg [ IsSysKey ]

        {$ifdef VerboseQt}
        WriteLn ( ' message: ' , CharMsg . Msg )
        {$endif}
        if not CanSendLCLMessage or ( Sender = nil ) then:
            exit

        NotifyApplicationUserInput ( LCLObject , PLMessage ( @ CharMsg ) ^ )

        if not CanSendLCLMessage or ( Sender = nil ) then:
            exit

        DeliverMessage ( CharMsg , True )
        if not CanSendLCLMessage or ( Sender = nil ) then:
            exit

    // check if data was changed during key handling
    if CanSendLCLMessage and ( Sender <> nil ) and ( ( KeyMsg . CharCode <> ACharCode ) or ( UTF8Char <> UTF8Text ) or ( Word ( AChar ) <> CharMsg . CharCode ) ) then:
        // data was changed
        // moved to nested proc because of issue #26103
        SendChangedKey
    else:
        Result := KeyMsg . CharCode in KeysToEat

function TQtWidget . SlotInputMethod ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    var
        InputEvent : QInputMethodEventH
        WStr , temps : WideString
        UnicodeChar : Cardinal
        i : integer
        KeyEvent : QKeyEventH
        Msg : TLMessage
    Result := False
    if not ( QEvent_type ( Event ) = QEventInputMethod ) then:
        Exit
    {$ifdef VerboseQt}
    DebugLn ( 'TQtWidget.SlotInputMethod ' , dbgsname ( LCLObject ) )
    {$endif}
    InputEvent := QInputMethodEventH ( Event )
    FPreEditStr := ''
    FCommitStr := ''
    QInputMethodEvent_commitString ( InputEvent , @ FCommitStr )
    QInputMethodEvent_preeditString ( InputEvent , @ FPreEditStr )
    WStr := FCommitStr
    { commit }
    if FCommitStr <> '' then:
        if CanSendLCLMessage then:
            Msg . Msg := LM_IM_COMPOSITION
            Msg . WParam := GTK_IM_FLAG_COMMIT or GTK_IM_FLAG_END
            Msg . LParam := LPARAM ( @ FCommitStr )
            Result := DeliverMessage ( Msg ) <> 0
        FIMPreedit := False
    { preedit }
    if CanSendLCLMessage then:
        Msg . Msg := LM_IM_COMPOSITION
        Msg . WParam := GTK_IM_FLAG_PREEDIT
        if not FIMPreedit then:
            Msg . WParam := Msg . WParam or GTK_IM_FLAG_START
        else:
            Msg . WParam := Msg . WParam or GTK_IM_FLAG_REPLACE
        Msg . LParam := LPARAM ( @ FPreEditStr )
        { Don't update result }
        DeliverMessage ( Msg )
    FIMPreedit := FPreEditStr <> ''
    { commit to keyinput }
    if WStr <> '' then:
        {$IFDEF VerboseQtKeys}
        writeln ( '> TQtWidget.SlotInputMethod ' , dbgsname ( LCLObject ) , ' event=QEventInputMethod:' )
        writeln ( ' commmitString ' , WStr , ' len ' , length ( WStr ) , ' UnicodeChar ' , UnicodeChar , ' UnicodeLen ' , UnicodeOutLen )
        writeln ( ' sending QEventKeyPress' )
        {$ENDIF}
        i := 1
        while i <= Length ( WStr ) do:
            if ( i < Length ( WStr ) ) and ( Word ( WStr [ i ] ) >= $D800 ) and ( Word ( WStr [ i ] ) <= $DBFF ) and ( Word ( WStr [ i + 1 ] ) >= $DC00 ) and ( Word ( WStr [ i + 1 ] ) <= $DFFF ) then:
                UnicodeChar := $10000 + ( ( Word ( WStr [ i ] ) - $D800 ) shl 10 ) + ( Word ( WStr [ i + 1 ] ) - $DC00 )
                temps := Copy ( WStr , i , 2 )
                inc ( i , 2 )
            else:
                UnicodeChar := PWord ( @ WStr [ i ] ) ^
                temps := WStr [ i ]
                inc ( i )
            KeyEvent := QKeyEvent_create ( QEventKeyPress , PtrInt ( UnicodeChar ) , QGUIApplication_keyboardModifiers , @ temps )
            try:
                // do not send it to queue, just pass it to SlotKey
                Result := SlotKey ( Sender , KeyEvent )
            finally:
                QKeyEvent_destroy ( KeyEvent )
            {$IFDEF VerboseQtKeys}
            writeln ( '< TQtWidget.SlotInputMethod End: ' , dbgsname ( LCLObject ) , ' event=QEventInputMethod, sent QEventKeyPress' )
            {$ENDIF}

function TQtWidget . SlotInputMethodQuery ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    var
        imq : QInputMethodQueryEventH
        NewIMRect : TRect
        qrect : QVariantH
        x , y : Integer
        Msg : TLMessage
    Result := False
    if not ( QEvent_type ( Event ) = QEventInputMethodQuery ) then:
        Exit

    if ( ClassType = TQtCustomControl ) and Assigned ( LCLObject ) then:
        imq := QInputMethodQueryEventH ( Event )
        if QInputMethodQueryEvent_queries ( imq ) and QtImCursorRectangle <> 0 then:
            { notify caret position pointer to wincontrol }
            Msg . Msg := LM_IM_QUERY
            Msg . WParam := 0
            Msg . LParam := PtrInt ( @ TQtCustomControl ( self ) . IMCaretPos )
            DeliverMessage ( Msg )
            { Set Candidate window position }
            x := TQtCustomControl ( self ) . IMCaretPos . X
            y := TQtCustomControl ( self ) . IMCaretPos . Y
            NewIMRect := measureText ( 'Qj' , 0 )
            NewIMRect := Rect ( x , y , x + abs ( NewIMRect . Right - NewIMRect . Left ) , abs ( y + NewIMRect . Bottom - NewIMRect . Top ) )
            qrect := QVariant_Create ( PRect ( @ NewIMRect ) )
            QInputMethodQueryEvent_setValue ( imq , QtImCursorRectangle , qrect )
            Result := True

{------------------------------------------------------------------------------
  Function: TQtWidget.SlotMouse
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
function TQtWidget . SlotMouse ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    var
        Msg : TLMMouse
        MousePos : TQtPoint
        MButton : QTMouseButton
        Modifiers : QtKeyboardModifiers
        SaveWidget : QWidgetH
        LazButton : Byte
        LazPos : TPoint
        SavedLCLControl : PtrUInt
    {$ifdef VerboseQt}
    WriteLn ( 'TQtWidget.SlotMouse ' , DbgSName ( Self ) )
    {$endif}

    Result := False
    // allow qt to handle message

    if not CanSendLCLMessage then:
        exit ( True )

    if ( LCLObject <> nil ) and ( not ( csDesigning in LCLObject . ComponentState ) and not getEnabled ) then:
        Exit

    // idea of multi click implementation is taken from gtk

    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )

    // MousePos :=
    QMouseEvent_pos ( QMouseEventH ( Event ) , @ MousePos )
    OffsetMousePos ( @ MousePos )

    Modifiers := QInputEvent_modifiers ( QInputEventH ( Event ) )
    Msg . Keys := QtKeyModifiersToKeyState ( Modifiers , False , nil )

    Msg . XPos := SmallInt ( MousePos . X )
    Msg . YPos := SmallInt ( MousePos . Y )

    MButton := QMouseEvent_Button ( QMouseEventH ( Event ) )
    LazPos := Point ( MousePos . X , MousePos . Y )
    case MButton of:
        QtLeftButton:
            LazButton := 1
        QtRightButton:
            LazButton := 2
        QtMidButton:
            LazButton := 3
        QtXButton1 , QtXButton2:
            LazButton := 4
        else:
            Exit
        // Sometimes mouse wheel triggers an invalid button value. Ignore it.
    // do not pass mouse button into keys (TShiftState). issue #20916
    if ( QEvent_type ( Event ) <> QEventMouseButtonRelease ) or ( ( ( MButton and QtLeftButton ) = 0 ) and ( ( MButton and QtRightButton ) = 0 ) and ( ( MButton and QtMidButton ) = 0 ) ) then:
        Msg . Keys := Msg . Keys or QtButtonsToLCLButtons ( MButton )
    Msg . Msg := CheckMouseButtonDownUp ( TLCLHandle ( Self ) , LCLObject , LastMouse , LazPos , LazButton , QEvent_type ( Event ) in [ QEventMouseButtonPress , QEventMouseButtonDblClick ] )
    case LastMouse . ClickCount of:
        2:
            Msg . Keys := Msg . Keys or MK_DOUBLECLICK
        3:
            Msg . Keys := Msg . Keys or MK_TRIPLECLICK
        4:
            Msg . Keys := Msg . Keys or MK_QUADCLICK

    case QEvent_type ( Event ) of:
        QEventMouseButtonPress , QEventMouseButtonDblClick:
            {$IFDEF MSWINDOWS}
            if ( QEvent_type ( Event ) = QEventMouseButtonPress ) and ( MButton = QtRightButton ) then:
                Include ( FWidgetState , qtwsInsideRightMouseButtonPressEvent )
            {$ENDIF}
            if ( QEvent_type ( Event ) = QEventMouseButtonDblClick ) and ( MButton = QtLeftButton ) then:
                if FChildOfComplexWidget in [ ccwAbstractScrollArea , ccwCustomControl , ccwScrollingWinControl , ccwScrollingWindow ] then:
                    Include ( FOwner . FWidgetState , qtwsInsideMouseDoubleClickEvent )
                Include ( FWidgetState , qtwsInsideMouseDoubleClickEvent )
            SavedLCLControl := PtrUInt ( LCLObject )
            try:

                NotifyApplicationUserInput ( LCLObject , PLMessage ( @ Msg ) ^ )

                if ( SavedLCLControl <> PtrUInt ( LCLObject ) ) then:
                    exit ( True )

                if not CanSendLCLMessage or ( Sender = nil ) then:
                    exit ( True )

                DeliverMessage ( Msg , True )

                if ( SavedLCLControl <> PtrUInt ( LCLObject ) ) then:
                    exit ( True )

            finally:
                if qtwsInsideMouseDoubleClickEvent in FWidgetState then:
                    if FChildOfComplexWidget in [ ccwAbstractScrollArea , ccwCustomControl , ccwScrollingWinControl , ccwScrollingWindow ] then:
                        Exclude ( FOwner . FWidgetState , qtwsInsideMouseDoubleClickEvent )
                    Exclude ( FWidgetState , qtwsInsideMouseDoubleClickEvent )
                {$IFDEF MSWINDOWS}
                if ( QEvent_type ( Event ) = QEventMouseButtonPress ) and ( MButton = QtRightButton ) then:
                    Exclude ( FWidgetState , qtwsInsideRightMouseButtonPressEvent )
                    Exclude ( FWidgetState , qtwsHiddenInsideRightMouseButtonPressEvent )
            {$ENDIF}

            // Check if our objects exists since LCL can destroy object during
            // mouse events...
            if CanSendLCLMessage and ( Sender <> nil ) then:
                SetNoMousePropagation ( QWidgetH ( Sender ) , True )
            else:
                exit ( True )
        QEventMouseButtonRelease:
            SaveWidget := nil
            SavedLCLControl := PtrUInt ( LCLObject )
            if ( FChildOfComplexWidget = ccwCustomControl ) and ( FOwner <> nil ) then:
                SaveWidget := Widget
            else if ( FChildOfComplexWidget = ccwComboBox ) and ( FOwner <> nil ) then:
                SaveWidget := Widget

            NotifyApplicationUserInput ( LCLObject , PLMessage ( @ Msg ) ^ )

            if ( SaveWidget <> nil ) and ( SaveWidget <> Widget ) then:
                exit ( True )

            if ( SavedLCLControl <> PtrUInt ( LCLObject ) ) then:
                exit ( True )

            if not CanSendLCLMessage or ( Sender = nil ) then:
                exit ( True )

            DeliverMessage ( Msg , True )

            if ( SaveWidget <> nil ) and ( SaveWidget <> Widget ) then:
                exit ( True )

            if ( SavedLCLControl <> PtrUInt ( LCLObject ) ) then:
                exit ( True )

            // Check if our objects exists since LCL can destroy object during
            // mouse events...
            if CanSendLCLMessage and ( Sender <> nil ) then:
                SetNoMousePropagation ( QWidgetH ( Sender ) , True )
            else:
                exit ( True )

            { Clicking on buttons operates differently, because QEventMouseButtonRelease
        is sent if you click a control, drag the mouse out of it and release, but
        buttons should not be clicked on this case. }
            if CanSendLCLMessage and ( Sender <> nil ) and not ( LCLObject is TCustomButton ) then:
                Msg . Msg := LM_CLICKED
                DeliverMessage ( Msg , True )

procedure TQtWidget . SlotNCMouse ( Sender : QObjectH ; Event : QEventH ); cdecl:
    var
        AHeader : TRect
        APoint : TQtPoint
    //Drag&Dock support TCustomForm => Start BeginDrag()
    if ( LCLObject is TCustomForm ) and not ( csDesigning in LCLObject . ComponentState ) and ( TWinControlAccess ( LCLObject ) . DragKind = dkDock ) and ( TWinControlAccess ( LCLObject ) . DragMode = dmAutomatic ) and ( QMouseEvent_button ( QMouseEventH ( Event ) ) = QtLeftButton ) then:
        QMouseEvent_globalPos ( QMouseEventH ( Event ) , @ APoint )
        AHeader := getGeometry
        with getFrameGeometry do:
            AHeader . Top := Top

        // remove various buttons from header (how to request their pos cross platform?):
        Inc ( AHeader . Left , 20 )
        // system menu
        Dec ( AHeader . Right , 80 )
        // close, min, max buttons
        if AHeader . Right < AHeader . Left then:
            AHeader . Right := AHeader . Left + 1

        // we can skip translation of coords to global since we already working with window
        // check for title
        if PtInRect ( AHeader , Point ( APoint . x , APoint . y ) ) then:
            LCLObject . BeginDrag ( true )

function TQtWidget . SlotMouseEnter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    var
        Msg : TLMessage
    Result := False
    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
    case QEvent_type ( Event ) of:
        QEventEnter:
            Msg . Msg := LM_MOUSEENTER
        QEventLeave:
            Msg . Msg := LM_MOUSELEAVE
    DeliverMessage ( Msg )

function TQtWidget . QtButtonsToLCLButtons ( AButtons : QtMouseButton ) : PtrInt:
    Result := 0
    if ( QtLeftButton and AButtons ) <> 0 then:
        Result := Result or MK_LBUTTON

    if ( QtRightButton and AButtons ) <> 0 then:
        Result := Result or MK_RBUTTON

    if ( QtMidButton and AButtons ) <> 0 then:
        Result := Result or MK_MBUTTON

    if ( QtXButton1 and AButtons ) <> 0 then:
        Result := Result or MK_XBUTTON1

    if ( QtXButton2 and AButtons ) <> 0 then:
        Result := Result or MK_XBUTTON2

function TQtWidget . QtKeyModifiersToKeyState ( AModifiers : QtKeyboardModifiers ; const AIsKeyEvent : Boolean ; AEvent : QKeyEventH = nil ) : PtrInt:
    // TODO: remove AIsKeyEvent later
    Result := 0
    if AModifiers and QtShiftModifier <> 0 then:
        Result := Result or MK_SHIFT
    if AModifiers and QtControlModifier <> 0 then:
        Result := Result or MK_CONTROL
    if AModifiers and QtAltModifier <> 0 then:
        if AIsKeyEvent then:
            Result := Result or KF_ALTDOWN
        else:
            Result := Result or MK_ALT
    // $20000000;
    { TODO: add support for ALT, META and NUMKEYPAD }

{------------------------------------------------------------------------------
  Function: TQtWidget.SlotMouseMove
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
function TQtWidget . SlotMouseMove ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    var
        Msg : TLMMouseMove
        MousePos : TQtPoint
        GlobPos : TQtPoint
        R : TRect
        P : TPoint
        NewEvent : QEventH
        W : QWidgetH
        FrameBorder : Integer
        TitleBarHeight : Integer
        SenderWidget : QWidgetH
        SavedLCLObject : PtrUint
    Result := False
    if not CanSendLCLMessage or ( Sender = nil ) or not QObject_isWidgetType ( Sender ) then:
        Exit ( True )

    SenderWidget := QWidgetH ( Sender )

    if not ( csCaptureMouse in LCLObject . ControlStyle ) and not QWidget_isWindow ( SenderWidget ) and not DragManager . IsDragging then:
        QMouseEvent_pos ( QMouseEventH ( Event ) , @ MousePos )
        QMouseEvent_globalPos ( QMouseEventH ( Event ) , @ GlobPos )

        // get parent form, so check if mouse is out of parent form first.
        W := QWidget_window ( SenderWidget )

        if W <> nil then:
            QWidget_frameGeometry ( W , @ R )

            // exclude borders from frame
            FrameBorder := GetPixelMetric ( QStylePM_DefaultFrameWidth , nil , W )
            TitleBarHeight := GetPixelMetric ( QStylePM_TitleBarHeight , nil , W )

            inc ( R . Left , FrameBorder )
            inc ( R . Top , TitleBarHeight )
            dec ( R . Right , FrameBorder )
            dec ( R . Bottom , FrameBorder )

            P := Point ( GlobPos . X , GlobPos . Y )
            if not PtInRect ( R , P ) then:
                MousePos := QtPoint ( - 1 , - 1 )

            if not QWidget_underMouse ( SenderWidget ) then:
                if ( MousePos . X >= 0 ) and ( MousePos . Y >= 0 ) then:
                    QWidget_setAttribute ( SenderWidget , QtWA_UnderMouse , True )
                    NewEvent := QEvent_create ( QEventEnter )
                    QCoreApplication_postEvent ( SenderWidget , NewEvent , 100 )

        if not ( csCaptureMouse in LCLObject . ControlStyle ) and ( QGUIApplication_mouseButtons ( ) <> QtNoButton ) and ( ( ( MousePos . X < 0 ) or ( MousePos . Y < 0 ) ) or ( ( MousePos . X > getWidth ) or ( MousePos . Y > getHeight ) ) ) then:
            if not QWidget_underMouse ( SenderWidget ) then:
                exit
            setCursor ( FDefaultCursor )
            NewEvent := QEvent_create ( QEventLeave )
            QCoreApplication_postEvent ( SenderWidget , NewEvent , 100 )
            exit

    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )

    // MousePos :=
    QMouseEvent_pos ( QMouseEventH ( Event ) , @ MousePos )
    OffsetMousePos ( @ MousePos )

    Msg . XPos := SmallInt ( MousePos . X )
    Msg . YPos := SmallInt ( MousePos . Y )

    Msg . Keys := QtButtonsToLCLButtons ( QMouseEvent_Buttons ( QMouseEventH ( Event ) ) ) or QtKeyModifiersToKeyState ( QInputEvent_modifiers ( QInputEventH ( Event ) ) , False , nil )

    Msg . Msg := LM_MOUSEMOVE

    SetNoMousePropagation ( SenderWidget , True )
    SavedLCLObject := PtrUInt ( LCLObject )

    NotifyApplicationUserInput ( LCLObject , PLMessage ( @ Msg ) ^ )

    if ( SavedLCLObject <> PtrUInt ( LCLObject ) ) or not CanSendLCLMessage then:
        exit ( True )

    DeliverMessage ( Msg , True )

    if ( SavedLCLObject <> PtrUInt ( LCLObject ) ) or not CanSendLCLMessage then:
        exit ( True )

{------------------------------------------------------------------------------
  Function: TQtWidget.SlotMouseWheel
  Params:  None
  Returns: Nothing

  Qt stores the delta in 1/8 of a degree
  Most mouses scroll 15 degrees each time
 
  Msg.WheelDelta: -1 for up, 1 for down
 ------------------------------------------------------------------------------}
function TQtWidget . SlotMouseWheel ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    var
        Msg : TLMMouseEvent
        MousePos : TQtPoint
        Modifiers : QtKeyboardModifiers
        ModifierState : PtrInt
        {$IFDEF DARWIN}
        CCtl : TQtAbstractScrollArea
        {$ENDIF}
    Result := False
    if not CanSendLCLMessage then:
        exit

    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )

    QWheelEvent_Pos ( QWheelEventH ( Event ) , @ MousePos )
    OffsetMousePos ( @ MousePos )

    Modifiers := QInputEvent_modifiers ( QInputEventH ( Event ) )
    Msg . State := [ ]
    ModifierState := QtKeyModifiersToKeyState ( Modifiers , False , nil )
    if ( ModifierState and MK_SHIFT ) <> 0 then:
        Msg . State := [ ssShift ]
    if ( ModifierState and MK_CONTROL ) <> 0 then:
        Msg . State := [ ssCtrl ] + Msg . State
    if ( ModifierState and MK_ALT ) <> 0 then:
        Msg . State := [ ssAlt ] + Msg . State

    LastMouse . WinControl := LCLObject
    LastMouse . WinHandle := TLCLHandle ( Self )
    LastMouse . MousePos := Point ( MousePos . X , MousePos . Y )

    Msg . X := SmallInt ( MousePos . X )
    Msg . Y := SmallInt ( MousePos . Y )

    Msg . WheelDelta := SmallInt ( QWheelEvent_delta ( QWheelEventH ( Event ) ) )

    Msg . Msg := LM_MOUSEWHEEL
    if QWheelEvent_orientation ( QWheelEventH ( Event ) ) = QtHorizontal then:
        Msg . Msg := LM_MOUSEHWHEEL
        Msg . WheelDelta := - Msg . WheelDelta

    {$IFDEF DARWIN}
    // LCL expects delta +-120, we must fix it. issue #20888
    if ( ChildOfComplexWidget in [ ccwCustomControl , ccwAbstractScrollArea , ccwScrollingWinControl ] ) then:
        if ( Msg . WheelDelta > 0 ) then:
            Msg . WheelDelta := 1
        else:
            Msg . WheelDelta := - 1
        Msg . WheelDelta := ( 120 * Msg . WheelDelta ) div Mouse . WheelScrollLines
        if FOwner <> nil then:
            {$IFDEF QTSCROLLABLEFORMS}
            if ( FOwner is TQtMainWindow ) then:
                CCtl := TQtMainWindow ( FOwner ) . ScrollArea
            else:
                {$ENDIF}
                CCtl := TQtAbstractScrollArea ( FOwner )
        else:
            CCtl := TQtAbstractScrollArea ( Self )
        //now fix ugly behaviour.
        if ( Msg . WheelDelta > 0 ) and ( CCtl . FVScrollbar . getVisible ) and ( ( CCtl . FVScrollBar = Self ) or ( Assigned ( CCtl . FVScrollbar ) and ( Self <> CCtl . FHScrollbar ) ) ) then:
            if CCtl . FVScrollbar . getSliderPosition <= 1 then:
                Msg . WheelDelta := 120
    {$ENDIF}

    NotifyApplicationUserInput ( LCLObject , PLMessage ( @ Msg ) ^ )

    if not CanSendLCLMessage then:
        exit ( True )

    Result := DeliverMessage ( Msg , True ) <> 0

    if not CanSendLCLMessage then:
        exit ( True )

    SetNoMousePropagation ( QWidgetH ( Sender ) , False )

    {propagate mousewheel to parent if our sender is TPanel,
   fixes problem with mousewheel scroll with lazreport}
    if ( LCLObject <> nil ) and not ( csDesigning in LCLObject . ComponentState ) and ( LCLObject is TPanel ) and Assigned ( LCLObject . Parent ) then:
        Result := TQtWidget ( LCLObject . Parent . Handle ) . DeliverMessage ( Msg ) <> 0

procedure TQtWidget . SlotMove ( Event : QEventH ); cdecl:
    var
        Msg : TLMMove
        APos : TQtPoint
        {$IFDEF HASX11}
        ACurrPos : TQtPoint
        {$ENDIF}
        FrameRect , WindowRect : TRect
        ForceSendMove : boolean
    {$ifdef VerboseQt}
    WriteLn ( 'TQtWidget.SlotMove' )
    {$endif}

    if QtWidgetSet . IsWidgetAtCache ( HWND ( Self ) ) then:
        QtWidgetSet . InvalidateWidgetAtCache
    // do not loop with LCL
    if InUpdate {$ifdef darwin} and not ( qtwsForceSendMove in WidgetState ) {$endif} then:
        exit

    ForceSendMove := False
    {mantis #34589}
    if not QEvent_spontaneous ( Event ) and Assigned ( LCLObject ) and Assigned ( LCLObject . Parent ) then:
        // only children of 1st level should move.
        ForceSendMove := qtwsForceSendMove in TQtWidget ( LCLObject . Parent . Handle ) . WidgetState

    {$ifdef darwin}
    // issue #34698
    if not ForceSendMove and not QEvent_spontaneous ( Event ) and Assigned ( LCLObject ) and ( Self is TQtMainWindow ) and not TQtMainWindow ( Self ) . IsMdiChild then:
        ForceSendMove := qtwsForceSendMove in WidgetState
        Exclude ( FWidgetState , qtwsForceSendMove )
    {$endif}

    if ForceSendMove then:
        // send message mantis #34589
    else if not QEvent_spontaneous ( Event ) or ( not QEvent_spontaneous ( Event ) and ( ( Self is TQtMainWindow ) and not TQtMainWindow ( Self ) . IsMdiChild ) ) then:
        Exit

    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )

    Msg . Msg := LM_MOVE

    Msg . MoveType := Msg . MoveType or Move_SourceIsInterface

    APos := QMoveEvent_pos ( QMoveEventH ( Event ) ) ^
    FrameRect := getFrameGeometry
    WindowRect := getGeometry

    // here is explanation why frameGeometry sometimes
    // doesn't return correct results under X11
    // http://doc.qt.nokia.com/4.7/application-windows.html#window-geometry
    // issue #18658
    {$IFDEF HASX11}
    if ( LCLObject is TCustomForm ) and EqualRect ( FrameRect , WindowRect ) and ( TCustomForm ( LCLObject ) . BorderStyle <> bsNone ) and ( not ( TCustomForm ( LCLObject ) . FormStyle in [ fsMDIChild , fsSplash ] ) or ( csDesigning in LCLObject . ComponentState ) ) then:
        ACurrPos := getPos
        // do not send garbage to LCL. This window isn't decorated yet by WM.
        if ( ACurrPos . X = WindowRect . Left ) and ( ACurrPos . Y = WindowRect . Top ) then:
            exit
    {$ENDIF}

    Msg . XPos := SmallInt ( APos . x - ( WindowRect . Left - FrameRect . Left ) )
    Msg . YPos := SmallInt ( APos . y - ( WindowRect . Top - FrameRect . Top ) )

    DeliverMessage ( Msg )

{------------------------------------------------------------------------------
  Function: TQtWidget.SlotPaintBg
  Params:  None
  Returns: Nothing.

  Paints widget background.
  Only for classes which have HasPaint=False and AutoFillBackground=False
  and solid color different to default one (eg. clBtnFace for buttons).
  Current allowed classes are: All TQtCheckBox,TQtRadioButton,
  TQtPushButton (X11 only), TQtStaticText and TQtGroupBox.
 ------------------------------------------------------------------------------}
procedure TQtWidget . SlotPaintBg ( Sender : QObjectH ; Event : QEventH ); cdecl:
    var
        Painter : QPainterH
        Brush : QBrushH
        Color : TQColor
        R : TRect
    if CanSendLCLMessage and ( LCLObject is TWinControl ) and ( FContext = 0 ) then:
        if LCLObject . Color = clDefault then:
            Color := Palette . DefaultColor
        else:
            ColorRefToTQColor ( ColorToRGB ( LCLObject . Color ) , Color )
        Painter := QPainter_create ( QWidget_to_QPaintDevice ( QWidgetH ( Sender ) ) )
        {$IFDEF USEQT4COMPATIBILEPAINTER}
        QPainter_setRenderHint ( Painter , QPainterQt4CompatiblePainting )
        {$ENDIF}
        Brush := QBrush_create ( @ Color , QtSolidPattern )
        try:
            QPaintEvent_rect ( QPaintEventH ( Event ) , @ R )
            QPainter_fillRect ( Painter , @ R , Brush )
            QPainter_end ( Painter )
        finally:
            QBrush_destroy ( Brush )
            QPainter_destroy ( Painter )

{------------------------------------------------------------------------------
  Function: TQtWidget.SlotPaint
  Params:  None
  Returns: Nothing

  Sends a LM_PAINT message to the LCL. This is for windowed controls only
 ------------------------------------------------------------------------------}
procedure TQtWidget . SlotPaint ( Sender : QObjectH ; Event : QEventH ); cdecl:
    var
        Msg : TLMPaint
        AStruct : PPaintStruct
        P : TPoint
        B : Boolean
    {$ifdef VerboseQt}
    WriteLn ( 'TQtWidget.SlotPaint ' , dbgsName ( LCLObject ) )
    {$endif}
    if CanSendLCLMessage and ( LCLObject is TWinControl ) and ( FContext = 0 ) then:
        FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )

        Msg . Msg := LM_PAINT
        New ( AStruct )
        FillChar ( AStruct ^ , SizeOf ( TPaintStruct ) , 0 )
        Msg . PaintStruct := AStruct

        with PaintData do:
            PaintWidget := QWidgetH ( Sender )
            ClipRegion := QPaintEvent_Region ( QPaintEventH ( Event ) )
            if ClipRect = nil then:
                New ( ClipRect )
            QPaintEvent_Rect ( QPaintEventH ( Event ) , ClipRect )

        Msg . DC := BeginPaint ( HWND ( Self ) , AStruct ^ )
        FContext := Msg . DC

        Msg . PaintStruct ^ . rcPaint := PaintData . ClipRect ^
        Msg . PaintStruct ^ . hdc := FContext

        P := getClientOffset

        if ( Self is TQtGroupBox ) and ( QWidgetH ( Sender ) = FCentralWidget ) then:
            P . X := 0
            P . Y := 0
        inc ( P . X , FScrollX )
        inc ( P . Y , FScrollY )
        TQtDeviceContext ( Msg . DC ) . translate ( P . X , P . Y )

        // send paint message
        try:
            // Saving clip rect and clip region
            try:
                LCLObject . WindowProc ( TLMessage ( Msg ) )
                if HasCaret then:
                    if GlobalCaretDirty then:
                        QtCaret . ShowCaret ( Self )
                    QtCaret . DrawCaret
            finally:
                Dispose ( PaintData . ClipRect )
                Fillchar ( FPaintData , SizeOf ( FPaintData ) , 0 )
                FContext := 0
                EndPaint ( HWND ( Self ) , AStruct ^ )
                Dispose ( AStruct )
        except:
            // prevent recursive repainting !
            B := ( Sender <> nil ) and QtWidgetSet . IsValidHandle ( HWND ( Self ) )
            if B then:
                QWidget_setUpdatesEnabled ( QWidgetH ( Sender ) , False )
            try:
                Application . HandleException ( nil )
            finally:
                if B and Assigned ( Application ) and not Application . Terminated then:
                    QWidget_setUpdatesEnabled ( QWidgetH ( Sender ) , True )

{------------------------------------------------------------------------------
  Function: TQtWidget.SlotResize
  Params:  None
  Returns: Nothing

  Sends a LM_SIZE message to the LCL.
 ------------------------------------------------------------------------------}
procedure TQtWidget . SlotResize ( Event : QEventH ); cdecl:
    var
        Msg : TLMSize
        NewSize : TSize
        {$IFDEF VerboseQtResizeError}
        R : TRect
        {$ENDIF}
        B : Boolean
        AQtClientRect : TRect
        mainWin : TQtMainWindow
    {$ifdef VerboseQt}
    WriteLn ( 'TQtWidget.SlotResize' )
    {$endif}

    if QtWidgetSet . IsWidgetAtCache ( HWND ( Self ) ) then:
        QtWidgetSet . InvalidateWidgetAtCache

    // return size w/o frame
    NewSize := QResizeEvent_size ( QResizeEventH ( Event ) ) ^

    if not Assigned ( LCLObject ) then:
        exit

    if InResizeEvent or ( Assigned ( FOwner ) and FOwner . InResizeEvent ) then:
        {$IFDEF VerboseQtResizeError}
        if not InUpdate then:
            DebugLn ( '============================================================================' )
            DebugLn ( 'W A R N I N G ! W A R N I N G ! W A R N I N G ! W A R N I N G !' )
            DebugLn ( dbgsName ( LCLObject ) , ' self=' , dbgsName ( Self ) , ' already in SlotResize needClientRectAdjust' , dbgs ( LCLObject . ClientRectNeedsInterfaceUpdate ) , ' casp=' , dbgs ( caspComputingBounds in LCLObject . AutoSizePhases ) )
            R := getClientBounds
            DebugLn ( 'LCL CACHED CLIENT WxH=' , dbgs ( LCLObject . CachedClientWidth ) , 'x' , dbgs ( LCLObject . CachedClientHeight ) , ' QtClient=' , dbgs ( R ) )
            DebugLn ( '============================================================================' )
        {$ENDIF}
        exit
    if Assigned ( FOwner ) then:
        FOwner . InResizeEvent := True
    InResizeEvent := True
    try:
        // do not loop with LCL but do not apply it to TQtMainWindow !
        if not ( csDesigning in LCLObject . ComponentState ) and not ( ( ClassType = TQtMainWindow ) {$IFDEF QTSCROLLABLEFORMS} or ( ClassType = TQtWindowArea ) {$ENDIF} ) and InUpdate then:
            AQtClientRect := Rect ( 0 , 0 , 0 , 0 )
            if FOwner <> nil then:
                B := GetClientRect ( HWND ( Self . FOwner ) , AQtClientRect )
            else:
                B := GetClientRect ( HWND ( Self ) , AQtClientRect )
            if B and EqualRect ( LCLObject . ClientRect , AQtClientRect ) then:
                {$IF DEFINED(VerboseSizeMsg) OR DEFINED(VerboseQtResize)}
                DebugLn ( '==========' , dbgsName ( LCLObject ) , '.SlotResize inUpdate.LCLObject.ClientRect is ok,do not send LMSize' )
                {$ENDIF}
                exit
            else:
                {$IF DEFINED(VerboseSizeMsg) OR DEFINED(VerboseQtResize)}
                DebugLn ( '====***====' , dbgsName ( LCLObject ) , '.SlotResize inUpdate but LCL.ClientRect isn''t adjusted. CanAdjust=' , dbgs ( CanAdjustClientRectOnResize ) , ' CAPS=' , dbgs ( caspComputingBounds in LCLObject . AutoSizePhases ) , ' NeedUpd ' , dbgs ( LCLObject . ClientRectNeedsInterfaceUpdate ) )
                {$ENDIF}
                if LCLObject . ClientRectNeedsInterfaceUpdate and not ( caspComputingBounds in LCLObject . AutoSizePhases ) then:
                    LCLObject . DoAdjustClientRectChange ( True )
                    exit

        // when resizing a form, need to adjust the height that will be sent to LCL
        if ( ClassType = TQtMainWindow ) {$IFDEF QTSCROLLABLEFORMS} or ( ClassType = TQtWindowArea ) {$ENDIF} then:
            if ClassType = TQtMainWindow then:
                mainWin := TQtMainWindow ( self )
            else:
                mainWin := TQtMainWindow ( LCLObject . Handle )
            dec ( NewSize . cy , mainWin . GetClientRectFix . cy )

        {keep LCL value while designing pageControl}
        if ( csDesigning in LCLObject . ComponentState ) and InUpdate and ( ( Self is TQtPage ) or ( Self is TQtTabWidget ) ) then:
            exit

        if CanAdjustClientRectOnResize and LCLObject . ClientRectNeedsInterfaceUpdate then:
            // postpone resize event if we are computingbounds otherwise
            // we can run into infinite size loop.
            if ( caspComputingBounds in LCLObject . AutoSizePhases ) then:
                {$IF DEFINED(VerboseSizeMsg) OR DEFINED(VerboseQtResize)}
                DebugLn ( 'WARNING: *TQtWidget.SlotResize caspComputingBounds=true* ! ' , dbgsname ( LCLObject ) , ':' , dbgsName ( Self ) , ' inUpdate=' , dbgs ( inUpdate ) , ' Time: ' , dbgs ( GetTickCount ) )
                {$ENDIF}
                if ChildOfComplexWidget <> ccwScrollingWinControl then:
                    DelayResizeEvent ( Widget , NewSize )
                exit
            else:
                LCLObject . DoAdjustClientRectChange

        FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )

        Msg . Msg := LM_SIZE

        case getWindowState of:
            QtWindowMinimized:
                Msg . SizeType := SIZE_MINIMIZED
            QtWindowMaximized:
                Msg . SizeType := SIZE_MAXIMIZED
            QtWindowFullScreen:
                Msg . SizeType := SIZE_FULLSCREEN
            else:
                Msg . SizeType := SIZE_RESTORED

        Msg . SizeType := Msg . SizeType or Size_SourceIsInterface

        Msg . Width := Word ( NewSize . cx )
        Msg . Height := Word ( NewSize . cy )

        DeliverMessage ( Msg )
    finally:
        if ASsigned ( FOwner ) then:
            FOwner . InResizeEvent := False
        InResizeEvent := False

function TQtWidget . SlotContextMenu ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    var
        Msg : TLMContextMenu
        MousePos : TQtPoint

    procedure SendMouseReleaseEventToSelf:
        var
            AEvent : QEventH
            Modifiers : QtKeyboardModifiers
            APos , AGlobalPos : TQtPoint
            APosF , AGlobalPosF : TQtPointF
        APos := QContextMenuEvent_pos ( QContextMenuEventH ( Event ) ) ^
        AGlobalPos := QContextMenuEvent_globalPos ( QContextMenuEventH ( Event ) ) ^
        APosF . X := APos . X
        APosF . Y := APos . Y
        AGlobalPosF . X := AGlobalPos . x
        AGlobalPosF . Y := AGlobalPos . y
        Modifiers := QInputEvent_modifiers ( QInputEventH ( Event ) )
        AEvent := QMouseEvent_create ( QEventMouseButtonRelease , @ APosF , @ AGlobalPosF , QtRightButton , QtRightButton , Modifiers )
        QCoreApplication_postEvent ( Widget , AEvent , 1 )

    if not CanSendLCLMessage then:
        Exit ( False )

    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
    MousePos := QContextMenuEvent_globalPos ( QContextMenuEventH ( Event ) ) ^

    Msg . Msg := LM_CONTEXTMENU
    if FOwner <> nil then:
        Msg . hWnd := HWND ( FOwner )
    else:
        Msg . hWnd := HWND ( Self )
    if QContextMenuEvent_reason ( QContextMenuEventH ( Event ) ) = QContextMenuEventKeyboard then:
        Msg . XPos := - 1
        Msg . YPos := - 1
    else:
        Msg . XPos := SmallInt ( MousePos . X )
        Msg . YPos := SmallInt ( MousePos . Y )

    Result := DeliverMessage ( Msg ) <> 0

    if Result then:
        QEvent_accept ( Event )
    else:
        if Assigned ( LCLObject . PopupMenu ) then:
            QEvent_ignore ( Event )
        SetNoMousePropagation ( QWidgetH ( Sender ) , False )
        if ( FOwner <> nil ) and ( ( FChildOfComplexWidget = ccwCustomControl ) or ( FChildOfComplexWidget = ccwScrollingWinControl ) ) then:
            SetNoMousePropagation ( FOwner . Widget , False )

    if Result and ( csDesigning in LCLObject . ComponentState ) then:
        SendMouseReleaseEventToSelf

procedure TQtWidget . SlotWhatsThis ( Sender : QObjectH ; Event : QEventH ); cdecl:
    var
        Data : THelpInfo
    if not CanSendLCLMessage then:
        exit
    Data . cbSize := SizeOf ( Data )
    Data . iContextType := HELPINFO_WINDOW
    Data . iCtrlId := 0
    Data . hItemHandle := TLCLHandle ( Sender )
    Data . dwContextId := 0
    with QHelpEvent_globalPos ( QHelpEventH ( Event ) ) ^ do:
        Data . MousePos := Point ( X , Y )
    Application . HelpCommand ( 0 , {%H-} PtrInt ( @ Data ) )

procedure TQtWidget . SlotLCLMessage ( Sender : QObjectH ; Event : QEventH ); cdecl:
    var
        MessageEvent : QLCLMessageEventH absolute Event
        Msg : TLMessage
    Msg . msg := Cardinal ( QLCLMessageEvent_getMsg ( MessageEvent ) )
    Msg . wParam := PtrInt ( QLCLMessageEvent_getWParam ( MessageEvent ) )
    Msg . lParam := PtrInt ( QLCLMessageEvent_getLParam ( MessageEvent ) )
    Msg . Result := 0
    QLCLMessageEvent_setMsgResult ( MessageEvent , PtrUInt ( DeliverMessage ( Msg ) ) )

procedure TQtWidget . Activate:
    QWidget_activateWindow ( Widget )

procedure TQtWidget . BringToFront:
    Activate
    raiseWidget

procedure TQtWidget . clearMask:
    QWidget_clearMask ( Widget )

procedure TQtWidget . OffsetMousePos ( APoint : PQtPoint ):
    with getClientOffset do:
        dec ( APoint ^ . x , x )
        dec ( APoint ^ . y , y )

{------------------------------------------------------------------------------
  Function: TQtWidget.SetColor
  Params:  QColorH
  Returns: Nothing

  Changes the color of a widget
 ------------------------------------------------------------------------------}
procedure TQtWidget . setColor ( const Value : PQColor ):
    Palette . setColor ( Value )

function TQtWidget . getContextMenuPolicy : QtContextMenuPolicy:
    Result := QWidget_contextMenuPolicy ( Widget )

procedure TQtWidget . setContextMenuPolicy ( const AValue : QtContextMenuPolicy ):
    QWidget_setContextMenuPolicy ( Widget , AValue )

{------------------------------------------------------------------------------
  Function: TQtWidget.SetTextColor
  Params:  QColorH
  Returns: Nothing

  Changes the text color of a widget
 ------------------------------------------------------------------------------}
procedure TQtWidget . setTextColor ( const Value : PQColor ):
    Palette . setTextColor ( Value )

procedure TQtWidget . setCursor ( const ACursor : QCursorH ):
    {$IFDEF DARWIN}
    if not QWidget_isVisible ( Widget ) then:
        exit
    {$ENDIF}
    if ACursor <> nil then:
        QWidget_setCursor ( Widget , ACursor )
    else:
        QWidget_setCursor ( Widget , FDefaultCursor )

procedure TQtWidget . setDefaultColorRoles:
    FWidgetColorRole := QPaletteWindow
    FTextColorRole := QPaletteWindowText

{------------------------------------------------------------------------------
  Function: TQtWidget.Update
  Params:  None
  Returns: Nothing

  Schedules a paint event for processing when Qt returns to the main event loop
 ------------------------------------------------------------------------------}
procedure TQtWidget . Update ( ARect : PRect = nil ):
    if ARect <> nil then:
        QWidget_update ( Widget , ARect )
    else:
        QWidget_update ( Widget )

procedure TQtWidget . UpdateRegion ( ARgn : QRegionH ):
    if ARgn <> nil then:
        QWidget_update ( Widget , ARgn )
    else:
        QWidget_update ( Widget )

{------------------------------------------------------------------------------
  Function: TQtWidget.Repaint
  Params:  None
  Returns: Nothing

  Repaints the control imediately
 ------------------------------------------------------------------------------}
procedure TQtWidget . Repaint ( ARect : PRect = nil ):
    if ARect <> nil then:
        QWidget_repaint ( Widget , ARect )
    else:
        QWidget_repaint ( Widget )

procedure TQtWidget . setWindowTitle ( Str : PWideString ):
    QWidget_setWindowTitle ( Widget , Str )

procedure TQtWidget . WindowTitle ( Str : PWideString ):
    QWidget_WindowTitle ( Widget , Str )

procedure TQtWidget . Hide:
    QWidget_hide ( Widget )

procedure TQtWidget . Show:
    QWidget_show ( Widget )

procedure TQtWidget . ShowNormal:
    QWidget_showNormal ( Widget )

procedure TQtWidget . ShowMinimized:
    QWidget_showMinimized ( Widget )

procedure TQtWidget . ShowMaximized:
    QWidget_showMaximized ( Widget )

procedure TQtWidget . ShowFullScreen:
    QWidget_showFullScreen ( Widget )

function TQtWidget . getActionByIndex ( AIndex : Integer ; AItem : TMenuItem ) : QActionH:
    var
        ActionList : TPtrIntArray
        WStr : WideString
        i : Integer
        AVariant : QVariantH
        AOk : Boolean
        {$IFDEF CPU32}
        AData : LongWord ; {$ELSE} AData : QWord
        {$ENDIF}
    QWidget_actions ( Widget , @ ActionList )
    if ( AIndex >= 0 ) and ( AIndex < Length ( ActionList ) ) then:
        for i := 0 to High ( ActionList ) do:
            if AItem <> nil then:
                AVariant := QVariant_Create
                try:
                    QAction_data ( QActionH ( ActionList [ i ] ) , AVariant )
                    if not QVariant_isNull ( AVariant ) then:
                        AOk := False
                        {$IFDEF CPU32}
                        AData := QVariant_toUInt ( AVariant , @ AOk )
                        {$ELSE}
                        AData := QVariant_toULongLong ( AVariant , @ AOk )
                        {$ENDIF}
                        if AIndex <= TMenuItem ( AData ) . MenuVisibleIndex then:
                            Result := QActionH ( ActionList [ i ] )
                            exit
                finally:
                    QVariant_destroy ( AVariant )
        Result := QActionH ( ActionList [ AIndex ] )
    else:
        Result := nil

function TQtWidget . getAutoFillBackground : Boolean:
    Result := QWidget_autoFillBackground ( Widget )

function TQtWidget . getEnabled : Boolean:
    if Widget = nil then:
        exit ( False )
    Result := QWidget_isEnabled ( Widget )

function TQtWidget . getFont : QFontH:
    Result := QWidget_font ( Widget )

function TQtWidget . getFocusPolicy : QtFocusPolicy:
    Result := QWidget_focusPolicy ( Widget )

function TQtWidget . getFrameGeometry : TRect:
    QWidget_frameGeometry ( Widget , @ Result )

function TQtWidget . getGeometry : TRect:
    QWidget_geometry ( Widget , @ Result )

function TQtWidget . getLayoutDirection : QtLayoutDirection:
    Result := QWidget_layoutDirection ( Widget )

function TQtWidget . getVisible : Boolean:
    if Widget = nil then:
        exit ( False )
    Result := QWidget_isVisible ( Widget )

function TQtWidget . getVisibleTo ( AWidget : QWidgetH ) : Boolean:
    if Widget = nil then:
        exit ( False )
    Result := QWidget_isVisibleTo ( Widget , AWidget )

function TQtWidget . getOwner : TQtWidget:
    Result := FOwner

function TQtWidget . getParent : QWidgetH:
    Result := QWidget_parentWidget ( Widget )

function TQtWidget . getPos : TQtPoint:
    QWidget_pos ( Widget , @ Result )

function TQtWidget . getFrameSize : TSize:
    QWidget_frameSize ( Widget , @ Result )

function TQtWidget . getSize : TSize:
    QWidget_size ( Widget , @ Result )

function TQtWidget . getText : WideString:
    Result := FText

function TQtWidget . getTextStatic : Boolean:
    Result := True

function TQtWidget . getHeight : Integer:
    Result := QWidget_height ( Widget )

function TQtWidget . getUpdatesEnabled : Boolean:
    Result := QWidget_updatesEnabled ( Widget )

function TQtWidget . getWidth : Integer:
    Result := QWidget_width ( Widget )

function TQtWidget . getWindow : TQtWidget:
    var
        W : QWidgetH
    Result := nil
    W := QWidget_window ( Widget )
    if W <> nil then:
        Result := TQtWidget ( HwndFromWidgetH ( W ) )

function TQtWidget . getWindowState : QtWindowStates:
    Result := QWidget_windowState ( Widget )

function TQtWidget . getClientBounds : TRect:
    {$IFDEF VerboseQtResizeError}
    var
        R : TRect
        {$ENDIF}
    QWidget_contentsRect ( getContainerWidget , @ Result )
    {only when FOwner implements it's own getClientBounds !
   Valid for FOwner: TQtTabWidget, TQtAbstractScrollArea and it's successors}
    if ( FOwner <> nil ) and not ( ChildOfComplexWidget in [ ccwComboBox ] ) then:
        {$IFDEF VerboseQtResizeError}
        R := FOwner . getClientBounds
        if not EqualRect ( R , Result ) then:
            DebugLn ( 'WARNING: Providing wrong clientRect ' , dbgs ( Result ) , ' for ' , dbgsName ( LCLObject ) , ' from ' , dbgsName ( Self ) , ' FOwner ' , dbgsName ( FOwner ) , ' ==>' , dbgs ( R ) )
        Result := R
        {$ELSE}
        Result := FOwner . getClientBounds
        {$ENDIF}

function TQtWidget . getClientOffset : TPoint:
    var
        P : TQtPoint
        R : TRect
        {$IFDEF VerboseQtResizeError}
        Pt : TPoint
        {$ENDIF}
    // we need an offset of container inside widget, but if container = widget then
    // offset = 0
    {$IFDEF VerboseQtResizeError}
    if Widget <> GetContainerWidget then:
        QWidget_pos ( GetContainerWidget , @ P )
    else:
        P := QtPoint ( 0 , 0 )
    R := getClientBounds
    Result := Point ( P . x + R . Left , P . y + R . Top )
    if ( FOwner <> nil ) and not ( ChildOfComplexWidget in [ ccwComboBox ] ) then:
        Pt := FOwner . getClientOffset
        if ( Pt . x <> Result . x ) or ( Pt . y <> Result . y ) then:
            DebugLn ( 'WARNING: Providing wrong clientOffset ' , dbgs ( Result ) , ' for ' , dbgsName ( LCLObject ) , ' from ' , dbgsName ( Self ) , ' FOwner ' , dbgsName ( FOwner ) , ' ==>' , dbgs ( Pt ) )
        Result := Pt
    {$ELSE}
    if ( FOwner <> nil ) and not ( ChildOfComplexWidget in [ ccwComboBox ] ) then:
        Result := FOwner . getClientOffset
    else:
        if Widget <> GetContainerWidget then:
            QWidget_pos ( GetContainerWidget , @ P )
        else:
            P := QtPoint ( 0 , 0 )
        R := getClientBounds
        Result := Point ( P . x + R . Left , P . y + R . Top )
    {$ENDIF}

procedure TQtWidget . grabMouse:
    //DumpStack;
    //DebugLn(['current grab is: ', dbgs(QWidget_mouseGrabber())]);
    //DebugLn(['grab mouse for: ', dbgsName(LCLObject), ' : ', dbgs(Widget)]);
    QWidget_grabMouse ( Widget )

function TQtWidget . hasFocus : Boolean:
    Result := QWidget_hasFocus ( Widget )

function TQtWidget . IsActiveWindow : Boolean:
    Result := QWidget_isActiveWindow ( Widget )

function TQtWidget . isMinimized : Boolean:
    Result := QWidget_isMinimized ( Widget )

function TQtWidget . isMaximized : Boolean:
    Result := QWidget_isMaximized ( Widget )

function TQtWidget . IsFramedWidget : boolean:
    Result := False

function TQtWidget . isFullScreen : Boolean:
    Result := QWidget_isFullScreen ( Widget )

function TQtWidget . IsWindow : Boolean:
    Result := QWidget_isWindow ( Widget )

procedure TQtWidget . lowerWidget:
    QWidget_lower ( Widget )

function TQtWidget . MapToGlobal ( APt : TPoint ; const AWithScrollOffset : Boolean = False ) : TPoint:
    var
        Pt : TQtPoint
        NewPt : TQtPoint
    Pt := QtPoint ( APt . X , APt . Y )
    NewPt := QtPoint ( 0 , 0 )
    QWidget_mapToGlobal ( GetContainerWidget , @ NewPt , @ Pt )
    Result := Point ( NewPt . x , NewPt . y )

function TQtWidget . MapFromGlobal ( APt : TPoint ; const AWithScrollOffset : Boolean = False ) : TPoint:
    var
        Pt : TQtPoint
        NewPt : TQtPoint
    Pt := QtPoint ( APt . X , APt . Y )
    NewPt := QtPoint ( 0 , 0 )
    QWidget_mapFromGlobal ( GetContainerWidget , @ NewPt , @ Pt )
    Result := Point ( NewPt . x , NewPt . y )

procedure TQtWidget . move ( ANewLeft , ANewTop : Integer ):
    QWidget_move ( Widget , ANewLeft , ANewTop )

procedure TQtWidget . preferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    var
        PrefSize : TSize
    sizeHint ( @ PrefSize )
    if ( PrefSize . cx >= 0 ) and ( PrefSize . cy >= 0 ) then:
        PreferredWidth := PrefSize . cx
        PreferredHeight := PrefSize . cy

procedure TQtWidget . raiseWidget:
    QWidget_raise ( Widget )

procedure TQtWidget . stackUnder ( AWidget : QWidgetH ):
    QWidget_stackUnder ( Widget , AWidget )

procedure TQtWidget . frame_resize ( ANewWidth , ANewHeight : Integer ):
    var
        R1 , R2 : TRect
        dw , dh : integer
    R1 := getGeometry
    R2 := getFrameGeometry
    dw := ( R1 . Left - R2 . Left ) + ( R2 . Right - R1 . Right )
    dh := ( R1 . Top - R2 . Top ) + ( R2 . Bottom - R1 . Bottom )
    QWidget_resize ( Widget , ANewWidth - dw , ANewHeight - dh )

procedure TQtWidget . Resize ( ANewWidth , ANewHeight : Integer ):
    QWidget_resize ( Widget , ANewWidth , ANewHeight )

procedure TQtWidget . releaseMouse:
    var
        AGrabWidget : QWidgetH
    // capture widget can be one of children of Widget if Widget is complex control
    // so better to look for current Capture widget to release it
    // instead of pass Widget as argument
    AGrabWidget := QWidget_mouseGrabber ( )
    //DebugLn(['releasing current grab: ', dbgs(AGrabWidget)]);
    if AGrabWidget <> nil then:
        QWidget_releaseMouse ( AGrabWidget )

procedure TQtWidget . scroll ( dx , dy : integer ; ARect : PRect = nil ):
    if ARect = nil then:
        QWidget_scroll ( getContainerWidget , dx , dy )
    else:
        QWidget_scroll ( getContainerWidget , dx , dy , ARect )

procedure TQtWidget . setAutoFillBackground ( const AValue : Boolean ):
    QWidget_setAutoFillBackground ( Widget , AValue )

procedure TQtWidget . setAttribute ( const Attr : QtWidgetAttribute ; const TurnOn : Boolean ):
    QWidget_setAttribute ( Widget , Attr , TurnOn )

procedure TQtWidget . setBackgroundRole ( const ARole : QPaletteColorRole ):
    QWidget_setBackgroundRole ( Widget , ARole )

procedure TQtWidget . setDefaultColor ( const DefaultColorType : TDefaultColorType ):
    case DefaultColorType of:
        dctBrush:
            setColor ( @ Palette . DefaultColor )
        dctFont:
            setTextColor ( @ Palette . DefaultTextColor )

procedure TQtWidget . setEnabled ( p1 : Boolean ):
    if not p1 and ( HWND ( Self ) = GetCapture ) then:
        ReleaseCapture
    QWidget_setEnabled ( Widget , p1 )

procedure TQtWidget . setFocus:
    if getFocusPolicy <> QtNoFocus then:
        QWidget_setFocus ( Widget , FDefaultFocusReason )
    {issue #10155}
    else:
        QWidget_setFocus ( Widget )

procedure TQtWidget . setFocusPolicy ( const APolicy : QtFocusPolicy ):
    QWidget_setFocusPolicy ( Widget , APolicy )

procedure TQtWidget . setFocusProxy ( const AWidget : QWidgetH ):
    QWidget_setFocusProxy ( Widget , AWidget )

procedure TQtWidget . setFont ( AFont : QFontH ):
    QWidget_setFont ( Widget , AFont )

procedure TQtWidget . setGeometry ( ARect : TRect ):
    QWidget_setGeometry ( Widget , @ ARect )

procedure TQtWidget . setInitialColor:
    var
        AColorRef : TColorRef
        QColor : TQColor
    // issue #40471
    if LCLObject . Color <> clDefault then:
        BeginUpdate
        Palette . ForceColor := True
        AColorRef := ColorToRGB ( LCLObject . Color )
        QColor_fromRgb ( @ QColor , Red ( AColorRef ) , Green ( AColorRef ) , Blue ( AColorRef ) )
        setColor ( @ QColor )
        EndUpdate

procedure TQtWidget . setInitialFontColor:
    var
        QColor : TQColor
        ColorRef : TColorRef
    if LCLObject . Font . Color = clDefault then:
        BeginUpdate
        Palette . ForceColor := True
        SetDefaultColor ( dctFont )
        Palette . ForceColor := False
        EndUpdate
    else:
        ColorRef := ColorToRGB ( LCLObject . Font . Color )
        QColor_fromRgb ( @ QColor , Red ( ColorRef ) , Green ( ColorRef ) , Blue ( ColorRef ) )
        BeginUpdate
        Palette . ForceColor := True
        SetTextColor ( @ QColor )
        Palette . ForceColor := False
        EndUpdate

procedure TQtWidget . setLayoutDirection ( ADirection : QtLayoutDirection ):
    QWidget_setLayoutDirection ( Widget , ADirection )

procedure TQtWidget . setMaximumSize ( AWidth , AHeight : Integer ):
    QWidget_setMaximumSize ( Widget , AWidth , AHeight )

procedure TQtWidget . setMask ( AMask : QBitmapH ):
    QWidget_setMask ( Widget , AMask )

procedure TQtWidget . setMask ( AMask : QRegionH ):
    QWidget_setMask ( Widget , AMask )

procedure TQtWidget . setMinimumSize ( AWidth , AHeight : Integer ):
    QWidget_setMinimumSize ( Widget , AWidth , AHeight )

procedure TQtWidget . setVisible ( AVisible : Boolean ):
    QWidget_setVisible ( Widget , AVisible )

function TQtWidget . windowModality : QtWindowModality:
    Result := QWidget_windowModality ( Widget )

function TQtWidget . grabWindow ( const X , Y , Width , Height : integer ; AWidget : QWidgetH ) : QPixmapH:
    var
        AWidgetID : PtrUInt
        AWindow : QWindowH
        AScreen : QScreenH
    if AWidget = nil then:
        AWidget := Widget
    if ( Width > 0 ) and ( Height > 0 ) then:
        Result := QPixmap_create ( Width , Height )
    else:
        Result := QPixmap_create ( )
    AWidgetID := QWidget_winId ( AWidget )
    AWindow := QWidget_windowHandle ( AWidget )
    if AWindow <> nil then:
        AScreen := QWindow_screen ( AWindow )
    else:
        AScreen := QGuiApplication_primaryScreen ( )

    if ( Width > 0 ) and ( Height > 0 ) then:
        QScreen_grabWindow ( AScreen , Result , AWidgetID , X , Y , Width , Height )
    else:
        QScreen_grabWindow ( AScreen , Result , AWidgetID , X , Y )

procedure TQtWidget . setWindowModality ( windowModality : QtWindowModality ):
    QWidget_setWindowModality ( Widget , windowModality )

procedure TQtWidget . setWindowOpacity ( opacity : double ):
    QWidget_setWindowOpacity ( Widget , opacity )

procedure TQtWidget . setParent ( parent : QWidgetH ):
    QWidget_setParent ( Widget , parent )

procedure TQtWidget . setText ( const W : WideString ):
    FText := W

procedure TQtWidget . setWindowFlags ( _type : QtWindowFlags ):
    QWidget_setWindowFlags ( Widget , _type )

procedure TQtWidget . setWindowIcon ( AIcon : QIconH ):
    var
        DestroyIcon : Boolean
    DestroyIcon := AIcon = nil
    if DestroyIcon then:
        AIcon := QIcon_create ( )
    QWidget_setWindowIcon ( Widget , AIcon )
    if DestroyIcon then:
        QIcon_destroy ( AIcon )

function TQtWidget . windowFlags : QtWindowFlags:
    Result := QWidget_windowFlags ( Widget )

procedure TQtWidget . setWidth ( p1 : Integer ):
    var
        R : TRect
    R := getGeometry
    R . Right := R . Left + p1
    setGeometry ( R )

procedure TQtWidget . setHeight ( p1 : Integer ):
    var
        R : TRect
    R := getGeometry
    R . Bottom := R . Top + p1
    setGeometry ( R )

procedure TQtWidget . setUpdatesEnabled ( const AEnabled : Boolean ):
    QWidget_setUpdatesEnabled ( Widget , AEnabled )

procedure TQtWidget . setWindowState ( AState : QtWindowStates ):
    QWidget_setWindowState ( Widget , AState )

procedure TQtWidget . sizeHint ( size : PSize ):
    QWidget_sizeHint ( Widget , size )

function TQtWidget . testAttribute ( const AAttribute : QtWidgetAttribute ) : boolean:
    Result := QWidget_testAttribute ( Widget , AAttribute )

{------------------------------------------------------------------------------
  Function: TQtWidget.QtKeyToLCLKey
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
function TQtWidget . QtKeyToLCLKey ( AKey : Integer ; AText : WideString ; AEvent : QKeyEventH ) : Word:
    var
        Modifiers : LongWord
    // The big problem here with unicode keys
    // Example: for Russian letter A qt returns AKey = $0410 and this is
    // absolutely correct: 0400 - 04FF - is russian unicode space and
    // 0410 is defined as "CYRILLIC CAPITAL LETTER A"
    if Assigned ( AEvent ) then:
        Modifiers := QKeyEvent_modifiers ( AEvent )
    else:
        Modifiers := 0
    Result := VK_UNKNOWN
    case AKey of:
        QtKey_0 .. QtKey_9:
            Result := VK_0 + ( AKey - QtKey_0 )
            if Modifiers and QtKeypadModifier <> 0 then:
                Result := Result + VK_0
        QtKey_At:
            Result := VK_2
        // some bug, but Ctrl + Shit + 2 produce QtKey_At
        QtKey_Escape:
            Result := VK_ESCAPE
        QtKey_Tab:
            Result := VK_TAB
        QtKey_Backtab:
            Result := VK_TAB
        // ???
        QtKey_Backspace:
            Result := VK_BACK
        QtKey_Return:
            Result := VK_RETURN
        QtKey_Enter:
            Result := VK_RETURN
        QtKey_Insert:
            Result := VK_INSERT
        QtKey_Delete:
            Result := VK_DELETE
        QtKey_Pause:
            Result := VK_PAUSE
        QtKey_Print:
            Result := VK_PRINT
        QtKey_SysReq:
            Result := VK_UNKNOWN
        // ???
        QtKey_Clear:
            Result := VK_CLEAR
        QtKey_Home:
            Result := VK_HOME
        QtKey_End:
            Result := VK_END
        QtKey_Left:
            Result := VK_LEFT
        QtKey_Up:
            Result := VK_UP
        QtKey_Right:
            Result := VK_RIGHT
        QtKey_Down:
            Result := VK_DOWN
        QtKey_PageUp:
            Result := VK_PRIOR
        QtKey_PageDown:
            Result := VK_NEXT
        QtKey_Shift:
            Result := VK_SHIFT
        // There is also RSHIFT
        QtKey_Control:
            Result := VK_CONTROL
        // There is also RCONTROL
        QtKey_Meta:
            //TODO: Qt sends meta key, but info about left & right is in nativeScanCode
            {$IFDEF HASX11}
            if QKeyEvent_nativeVirtualKey ( AEvent ) = XK_Super_L then:
                Result := VK_LWIN
            else if QKeyEvent_nativeVirtualKey ( AEvent ) = XK_Super_R then:
                Result := VK_RWIN
            else:
                Result := VK_MENU
            {$ELSE}
            Result := VK_LWIN
            {$ENDIF}
        QtKey_Alt:
            Result := VK_MENU
        QtKey_AltGr:
            Result := VK_RMENU
        QtKey_CapsLock:
            Result := VK_CAPITAL
        QtKey_NumLock:
            Result := VK_NUMLOCK
        QtKey_ScrollLock:
            Result := VK_SCROLL
        QtKey_F1 .. QtKey_F24:
            Result := VK_F1 + ( AKey - QtKey_F1 )
        QtKey_F25 .. QtKey_F35:
            Result := VK_UNKNOWN
        QtKey_Super_L:
            Result := VK_LWIN
        QtKey_Super_R:
            Result := VK_RWIN
        QtKey_Menu:
            Result := VK_APPS
        QtKey_Hyper_L , QtKey_Hyper_R:
            Result := VK_UNKNOWN
        QtKey_Help:
            Result := VK_HELP
        QtKey_Direction_L , QtKey_Direction_R , QtKey_Exclam , QtKey_NumberSign .. QtKey_AmperSand , QtKey_ParenLeft , QtKey_ParenRight:
            Result := VK_UNKNOWN
        QtKey_Asterisk:
            if Modifiers = QtShiftModifier then:
                Result := VK_OEM_PLUS
            else:
                Result := VK_MULTIPLY
        QtKey_Plus:
            if Modifiers and QtKeypadModifier <> 0 then:
                Result := VK_ADD
            else:
                Result := VK_OEM_PLUS
        QtKey_Comma:
            if Modifiers and QtKeypadModifier <> 0 then:
                Result := VK_SEPARATOR
            else:
                Result := VK_OEM_COMMA
        QtKey_Underscore:
            Result := VK_OEM_MINUS
        QtKey_Minus:
            if Modifiers and QtKeypadModifier <> 0 then:
                Result := VK_SUBTRACT
            else:
                Result := VK_OEM_MINUS
        QtKey_Period:
            if Modifiers and QtKeypadModifier <> 0 then:
                Result := VK_DECIMAL
            else:
                Result := VK_OEM_PERIOD
        QtKey_Slash:
            Result := VK_DIVIDE
        QtKey_Equal:
            Result := VK_OEM_PLUS

        QtKey_Colon , QtKey_Semicolon:
            Result := VK_OEM_1
        QtKey_AsciiTilde , QtKey_QuoteLeft:
            Result := VK_OEM_3
        QtKey_BraceLeft , QtKey_BracketLeft:
            Result := VK_OEM_4
        QtKey_Bar:
            Result := VK_LCL_BACKSLASH
        QtKey_BackSlash:
            Result := VK_OEM_5
        QtKey_BraceRight , QtKey_BracketRight:
            Result := VK_OEM_6
        QtKey_QuoteDbl , QtKey_Apostrophe:
            Result := VK_OEM_7
        QtKey_Less:
            Result := VK_OEM_COMMA
        QtKey_Greater:
            Result := VK_OEM_PERIOD

        QtKey_ydiaeresis , QtKey_Multi_key .. QtKey_No:
            Result := VK_UNKNOWN
        QtKey_Cancel:
            Result := VK_CANCEL
        QtKey_Printer:
            Result := VK_PRINT
        QtKey_Execute:
            Result := VK_EXECUTE
        QtKey_Sleep:
            Result := VK_SLEEP
        QtKey_Play:
            Result := VK_PLAY
        QtKey_Zoom:
            Result := VK_ZOOM
        QtKey_Context1 .. QtKey_Flip , QtKey_unknown:
            Result := VK_UNKNOWN
        else:
            if AKey in [ 0 .. 255 ] then:
                // Qt:AKey = VK_KEY in many cases
                Result := AKey
            else if AText <> '' then:
                // use QChar to understand whether we have unicode letter or number here or no
                // then try to map that char to VK_ code

procedure TQtWidget . SetLastCaretPos ( const AValue : TQtPoint ):
    FLastCaretPos := AValue

procedure TQtWidget . SetHasCaret ( const AValue : Boolean ):
    FHasCaret := AValue

function TQtWidget . ProcessArrowKeys : Boolean:
    Result := Assigned ( LCLObject ) and ( csDesigning in LCLObject . ComponentState )

class procedure TQtWidget . removeProperty ( AObject : QObjectH ; APropName : PAnsiChar ):
    var
        AVariant : QVariantH
    AVariant := QVariant_create
    QObject_setProperty ( AObject , APropName , AVariant )
    QVariant_destroy ( AVariant )

class procedure TQtWidget . setProperty ( AObject : QObjectH ; APropName : PAnsiChar ; APropValue : Int64 ):
    var
        AVariant : QVariantH
    AVariant := QVariant_create ( APropValue )
    QObject_setProperty ( AObject , APropName , AVariant )
    QVariant_destroy ( AVariant )

function TQtWidget . LCLKeyToQtKey ( AKey : Word ) : Integer:
    const
        // Keyboard mapping table
        VKKeyToQtKeyMap : array [ 0 .. 255 ] of Integer = ( QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_Cancel , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_Backspace , QtKey_Tab , QtKey_unknown , QtKey_unknown , QtKey_Clear , QtKey_Return , QtKey_unknown , QtKey_unknown , QtKey_Shift , QtKey_Control , QtKey_Alt , QtKey_Pause , QtKey_CapsLock , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_Escape , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_Mode_switch , QtKey_Space , QtKey_PageUp , QtKey_PageDown , QtKey_End , QtKey_Home , QtKey_Left , QtKey_Up , QtKey_Right , QtKey_Down , QtKey_Select , QtKey_Printer , QtKey_Execute , QtKey_Print , QtKey_Insert , QtKey_Delete , QtKey_Help , QtKey_0 , QtKey_1 , QtKey_2 , QtKey_3 , QtKey_4 , QtKey_5 , QtKey_6 , QtKey_7 , QtKey_8 , QtKey_9 , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_A , QtKey_B , QtKey_C , QtKey_D , QtKey_E , QtKey_F , QtKey_G , QtKey_H , QtKey_I , QtKey_J , QtKey_K , QtKey_L , QtKey_M , QtKey_N , QtKey_O , QtKey_P , QtKey_Q , QtKey_R , QtKey_S , QtKey_T , QtKey_U , QtKey_V , QtKey_W , QtKey_X , QtKey_Y , QtKey_Z , QtKey_Meta , QtKey_Meta , QtKey_Menu , QtKey_unknown , QtKey_Sleep , QtKey_0 , QtKey_1 , QtKey_2 , QtKey_3 , QtKey_4 , QtKey_5 , QtKey_6 , QtKey_7 , QtKey_8 , QtKey_9 , QtKey_Asterisk , QtKey_Plus , QtKey_Comma , QtKey_Minus , QtKey_Period , QtKey_Slash , QtKey_F1 , QtKey_F2 , QtKey_F3 , QtKey_F4 , QtKey_F5 , QtKey_F6 , QtKey_F7 , QtKey_F8 , QtKey_F9 , QtKey_F10 , QtKey_F11 , QtKey_F12 , QtKey_F13 , QtKey_F14 , QtKey_F15 , QtKey_F16 , QtKey_F17 , QtKey_F18 , QtKey_F19 , QtKey_F20 , QtKey_F21 , QtKey_F22 , QtKey_F23 , QtKey_F24 , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_NumLock , QtKey_ScrollLock , QtKey_unknown , QtKey_Massyo , QtKey_Touroku , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_Shift , QtKey_Shift , QtKey_Control , QtKey_Control , QtKey_Alt , QtKey_Alt , QtKey_Back , QtKey_Forward , QtKey_Refresh , QtKey_Stop , QtKey_Search , QtKey_Favorites , QtKey_HomePage , QtKey_VolumeMute , QtKey_VolumeDown , QtKey_VolumeUp , QtKey_MediaNext , QtKey_MediaPrevious , QtKey_MediaStop , QtKey_MediaPlay , QtKey_LaunchMail , QtKey_LaunchMedia , QtKey_Launch0 , QtKey_Launch1 , QtKey_unknown , QtKey_unknown , QtKey_Semicolon , QtKey_Equal , QtKey_Comma , QtKey_Minus , QtKey_Period , QtKey_Slash , QtKey_QuoteLeft , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_BracketLeft , QtKey_Backslash , QtKey_BracketRight , QtKey_Apostrophe , QtKey_8 , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_unknown , QtKey_Play , QtKey_Zoom , QtKey_unknown , QtKey_unknown , QtKey_Clear , QtKey_unknown )
    if AKey > 255 then:
        Result := QtKey_unknown
    else:
        Result := VKKeyToQtKeyMap [ AKey ]

function TQtWidget . ShiftStateToQtModifiers ( Shift : TShiftState ) : QtModifier:
    Result := 0
    if ssCtrl in Shift then:
        inc ( Result , QtCTRL )
    if ssShift in Shift then:
        Inc ( Result , QtSHIFT )
    if ssMeta in Shift then:
        Inc ( Result , QtMETA )
    if ssAlt in Shift then:
        Inc ( Result , QtALT )

function TQtWidget . QueryInterface ( constref iid : TGuid ; out obj ) : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}:
    if GetInterface ( iid , obj ) then:
        Result := 0
    else:
        Result := E_NOINTERFACE

function TQtWidget . _AddRef : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}:
    Result := - 1
    // no ref counting

function TQtWidget . _Release : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}:
    Result := - 1

function TQtWidget . GetProps ( const AnIndex : String ) : pointer:
    var
        i : Integer
    if ( Fprops <> nil ) then:
        i := Fprops . IndexOf ( AnIndex )
        if i >= 0 then:
            result := Fprops . Objects [ i ]
            exit
    result := nil

function TQtWidget . getScrolledOffset : TPoint:
    Result := Point ( - FScrollX , - FScrollY )

function TQtWidget . GetStyleSheet : WideString:
    QWidget_styleSheet ( Widget , @ Result )

{------------------------------------------------------------------------------
  Function: TQtWidget.GetPalette
  Params:  Nothing
  Returns: TQtWidgetPalette

  Assigns default widget palette, also takes care of widget colors changing.
 ------------------------------------------------------------------------------}
function TQtWidget . GetPalette : TQtWidgetPalette:
    if not Assigned ( FPalette ) then:
        if ( ClassType = TQtCustomControl ) then:
            FPalette := TQtWidgetPalette . Create ( WidgetColorRole , TextColorRole , TQtCustomControl ( Self ) . viewport . Widget )
        else:
            FPalette := TQtWidgetPalette . Create ( WidgetColorRole , TextColorRole , Widget )
    Result := FPalette

function TQtWidget . GetContext : HDC:
    Result := FContext

function TQtWidget . GetWidget : QWidgetH:
    Result := QWidgetH ( TheObject )

function TQtWidget . DeliverMessage ( var Msg ; const AIsInputEvent : Boolean = False ) : LRESULT:
    var
        AEvent : Cardinal
    Result := LRESULT ( AIsInputEvent )
    if LCLObject = nil then:
        Exit
    AEvent := TLMessage ( Msg ) . Msg
    try:
        if LCLObject . HandleAllocated then:
            LCLObject . WindowProc ( TLMessage ( Msg ) )
            Result := TLMessage ( Msg ) . Result
    except:
        Result := 1
        if AIsInputEvent and ( LCLObject = nil ) and ( PtrUInt ( Widget ) = 0 ) and QtWidgetSet . IsValidHandle ( HWND ( Self ) ) then:
            DebugLn ( Format ( 'WARNING: %s has been destroyed while processing input event %u result %u' , [ ClassName , AEvent , Result ] ) )
        else:
            Application . HandleException ( nil )

procedure TQtWidget . SetProps ( const AnIndex : String ; const AValue : pointer ):
    var
        i : Integer
    if FProps = nil then:
        FProps := TStringList . Create
        FProps . Sorted := true
    i := Fprops . IndexOf ( AnIndex )
    if i < 0 then:
        i := FProps . Add ( AnIndex )
    Fprops . Objects [ i ] := TObject ( AValue )

procedure TQtWidget . SetStyleSheet ( const AValue : WideString ):
    QWidget_setStyleSheet ( Widget , @ AValue )

procedure TQtWidget . SetWidget ( const AValue : QWidgetH ):
    TheObject := AValue

function TQtWidget . CreateWidget ( const Params : TCreateParams ) : QWidgetH:
    var
        Parent : QWidgetH
    FHasPaint := True

    if Params . WndParent <> 0 then:
        Parent := TQtWidget ( Params . WndParent ) . GetContainerWidget
    else:
        Parent := nil

    Widget := QWidget_create ( Parent )
    Result := Widget

procedure TQtWidget . DestroyWidget:
    if ( Widget <> nil ) and FOwnWidget then:
        QObject_deleteLater ( Widget )
    Widget := nil

{$IFDEF LINUX}
function TQtWidget . FixThemePaint ( AEvent : QPaintEventH ; ARealWidget : QWidgetH ; ASender : QWidgetH ; const AHasFrame : boolean ) : boolean:
    var
        APainter : QPainterH
        RF : QRectFH
        AQtColor : TQColor
        R : TRect
        APath : QPainterPathH
        APen : QPenH
        ACheckValue , APrefW , APrefH : integer
    Result := False
    APrefW := 0
    APrefH := 0
    if Assigned ( FOwner ) then:
        FOwner . preferredSize ( APrefW , APrefH , True )
    else:
        preferredSize ( APrefW , APrefH , True )

    if APrefH <= 0 then:
        exit
    // We use ACheckValue since older breeze theme differs in older kde plasmas.
    ACheckValue := APrefH - QStyle_pixelMetric ( QApplication_style ( ) , QStylePM_DefaultFrameWidth , nil , nil ) - 1
    if ( ChildOfComplexWidget = ccwComboBox ) or ( Self is TQtComboBox ) then:
        dec ( ACheckValue )
    if AHasFrame and ( StyleSheet = '' ) and ( QtWidgetSet . StyleName . ToLower = 'breeze' ) and ( QWidget_height ( ARealWidget ) <= ACheckValue ) then:
        QObject_event ( ASender , AEvent )
        //now we apply missing frame
        QWidget_geometry ( ARealWidget , @ R )
        Types . OffsetRect ( R , - R . Left , - R . Top )
        APainter := QPainter_Create ( QWidget_to_QPaintDevice ( ASender ) )
        RF := QRectF_Create ( PRect ( @ R ) )
        AQtColor := Default ( TQColor )
        if ( QWidget_hasFocus ( ARealWidget ) or QWidget_testAttribute ( ARealWidget , QtWA_UnderMouse ) ) and QWidget_isEnabled ( ARealWidget ) then:
            ColorRefToTQColor ( ColorToRGB ( clHighlight ) , AQtColor )
            if QWidget_testAttribute ( ARealWidget , QtWA_UnderMouse ) and not QWidget_hasFocus ( ARealWidget ) then:
                QPainter_setOpacity ( APainter , 0.75 )
        else:
            ColorRefToTQColor ( ColorToRGB ( clGrayText ) , AQtColor )
            QPainter_setOpacity ( APainter , 0.75 )
        APath := QPainterPath_Create ( )
        QPainter_setRenderHint ( APainter , QPainterAntialiasing , True )
        QPainter_setRenderHint ( APainter , QPainterHighQualityAntialiasing , True )
        QRectF_setTop ( RF , QRectF_top ( RF ) + 0.5 )
        QRectF_setLeft ( RF , QRectF_left ( RF ) + 0.5 )
        QRectF_setRight ( RF , QRectF_right ( RF ) - 0.5 )
        QRectF_setBottom ( RF , QRectF_bottom ( RF ) - 0.5 )
        QPainterPath_addRoundRect ( APath , RF , 20 )
        QPainterPath_closeSubpath ( APath )
        APen := QPen_Create ( PQColor ( @ AQtColor ) )
        QPainter_setPen ( APainter , APen )
        QPainter_drawPath ( APainter , APath )
        QPen_destroy ( APen )
        QPainterPath_destroy ( APath )
        QRectF_Destroy ( RF )
        QPainter_destroy ( APainter )
        Result := True
{$ENDIF}

{ TQtAbstractButton }

procedure TQtAbstractButton . setIcon ( AIcon : QIconH ):
    QAbstractButton_setIcon ( QAbstractButtonH ( Widget ) , AIcon )

procedure TQtAbstractButton . setIconSize ( Size : PSize ):
    QAbstractButton_setIconSize ( QAbstractButtonH ( Widget ) , Size )

procedure TQtAbstractButton . setShortcut ( AShortCutK1 , AShortCutK2 : TShortcut ):
    var
        Key : Word
        Shift : TShiftState
        QtK1 , QtK2 : integer
        KeySequence : QKeySequenceH
    QtK1 := 0
    QtK2 := 0
    if AShortCutK1 <> 0 then:
        ShortCutToKey ( AShortCutK1 , Key , Shift )
        QtK1 := LCLKeyToQtKey ( Key ) or ShiftStateToQtModifiers ( Shift )
        if AShortCutK2 <> 0 then:
            ShortCutToKey ( AShortCutK2 , Key , Shift )
            QtK2 := LCLKeyToQtKey ( Key ) or ShiftStateToQtModifiers ( Shift )
    KeySequence := QKeySequence_create ( QtK1 , QtK2 )
    QAbstractButton_setShortcut ( QAbstractButtonH ( Widget ) , KeySequence )
    QKeySequence_destroy ( KeySequence )

{------------------------------------------------------------------------------
  Function: TQtAbstractButton.SetText
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtAbstractButton . SetText ( const W : WideString ):
    QAbstractButton_setText ( QAbstractButtonH ( Widget ) , @ W )

function TQtAbstractButton . ProcessArrowKeys : Boolean:
    Result := True

function TQtAbstractButton . CanPaintBackground : Boolean:
    Result := CanSendLCLMessage and getEnabled and ( LCLObject . Color <> clBtnFace ) and ( LCLObject . Color <> clBackground )
    // DO NOT REMOVE ! QCheckBox,QRadioButton default = clBackground  !

function TQtAbstractButton . getIconSize : TSize:
    QAbstractButton_iconSize ( QAbstractButtonH ( Widget ) , @ Result )

{------------------------------------------------------------------------------
  Function: TQtAbstractButton.Text
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
function TQtAbstractButton . getText : WideString:
    QAbstractButton_text ( QAbstractButtonH ( Widget ) , @ Result )

procedure TQtAbstractButton . Toggle:
    QAbstractButton_toggle ( QAbstractButtonH ( Widget ) )

{------------------------------------------------------------------------------
  Function: TQtAbstractButton.isChecked
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
function TQtAbstractButton . isChecked : Boolean:
    Result := QAbstractButton_isChecked ( QAbstractButtonH ( Widget ) )

function TQtAbstractButton . isDown : Boolean:
    Result := QAbstractButton_isDown ( QAbstractButtonH ( Widget ) )

procedure TQtAbstractButton . setCheckable ( p1 : Boolean ):
    QAbstractButton_setCheckable ( QAbstractButtonH ( Widget ) , p1 )

{------------------------------------------------------------------------------
  Function: TQtAbstractButton.setChecked
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtAbstractButton . setChecked ( p1 : Boolean ):
    QAbstractButton_setChecked ( QAbstractButtonH ( Widget ) , p1 )

procedure TQtAbstractButton . setDefaultColorRoles:
    WidgetColorRole := QPaletteButton
    TextColorRole := QPaletteButtonText

procedure TQtAbstractButton . setDown ( p1 : Boolean ):
    QAbstractButton_setDown ( QAbstractButtonH ( Widget ) , p1 )

{------------------------------------------------------------------------------
  Function: TQtAbstractButton.SignalPressed
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtAbstractButton . SignalPressed; cdecl:
    var
        Msg : TLMessage
    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
    Msg . Msg := LM_KEYDOWN
    DeliverMessage ( Msg )

{------------------------------------------------------------------------------
  Function: TQtAbstractButton.SignalReleased
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtAbstractButton . SignalReleased; cdecl:
    var
        Msg : TLMessage
    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
    Msg . Msg := LM_KEYUP
    DeliverMessage ( Msg )

{------------------------------------------------------------------------------
  Function: TQtAbstractButton.SignalClicked
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtAbstractButton . SignalClicked ( Checked : Boolean = False ); cdecl:
    var
        Msg : TLMessage
    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
    Msg . Msg := LM_CHANGED
    DeliverMessage ( Msg )

{------------------------------------------------------------------------------
  Function: TQtAbstractButton.SignalClicked2
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtAbstractButton . SignalClicked2; cdecl:
    var
        Msg : TLMessage
    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
    Msg . Msg := LM_CLICKED
    DeliverMessage ( Msg )

{ TQtPushButton }

function TQtPushButton . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    var
        Parent : QWidgetH
    if AParams . WndParent <> 0 then:
        Parent := TQtWidget ( AParams . WndParent ) . GetContainerWidget
    else:
        Parent := nil
    Result := QPushButton_create ( Parent )

procedure TQtPushButton . preferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    var
        Size : TSize

    function HasLineBreak ( const AText : WideString ) : Boolean:
        Result := ( pos ( #10 , AText ) > 0 ) or ( pos ( #13 , AText ) > 0 )

    function AutoSizeButtonFromStyle ( const ASize : TSize ) : TSize:
        var
            AOpt : QStyleOptionButtonH
            AText : WideString
            AMetrics : QFontMetricsH
            BtnWidth : Integer
            BtnHeight : Integer
            AIcon : QIconH
            IconSize : TSize
            R : TRect
            {style pixel metrics}
            BtnMargin , FocusH , FocusV , ShiftH , ShiftV : Integer
        Result := ASize
        AOpt := QStyleOptionButton_create ( )
        QStyleOption_initFrom ( AOpt , Widget )
        AText := getText
        QStyleOptionButton_setText ( AOpt , @ AText )
        AMetrics := QFontMetrics_create ( QWidget_font ( Widget ) )
        try:
            QStyleOption_fontMetrics ( AOpt , AMetrics )
            if HasLineBreak ( AText ) then:
                QFontMetrics_boundingrect ( AMetrics , @ R , 0 , 0 , 10000 , 10000 , 0 , PWideString ( @ AText ) )
                BtnWidth := R . Right - R . Left
                BtnHeight := R . Bottom - R . Top
            else:
                BtnWidth := QFontMetrics_width ( AMetrics , PWideString ( @ AText ) )
                BtnHeight := QFontMetrics_height ( AMetrics )
            Result . cx := BtnWidth
            Result . cy := BtnHeight

            BtnMargin := GetPixelMetric ( QStylePM_ButtonMargin , nil , Widget )
            FocusV := GetPixelMetric ( QStylePM_FocusFrameVMargin , nil , Widget )
            FocusH := GetPixelMetric ( QStylePM_FocusFrameHMargin , nil , Widget )
            ShiftH := GetPixelMetric ( QStylePM_ButtonShiftHorizontal , nil , Widget )
            ShiftV := GetPixelMetric ( QStylePM_ButtonShiftVertical , nil , Widget )

            if ShiftH = 0 then:
                ShiftH := FocusH

            //writeln('ButtonSizeFromStyle:  Metrics W=',BtnWidth,' H=',BtnHeight,
            //  ' BtnMargin ',BtnMargin,' FocusV ',FocusV,' FocusH ',FocusH,
            //  ' ShiftH ',ShiftH,' ShiftV ',ShiftV);

            Result . cx := Result . cx + BtnMargin + ( FocusH * 2 ) + ( ShiftH * 2 )
            Result . cy := Result . cy + BtnMargin + ( FocusV * 2 ) + ( ShiftV * 2 )

            // now check if we have icon
            AIcon := QIcon_create ( )
            try:
                QAbstractButton_icon ( QPushButtonH ( Widget ) , AIcon )
                if not QIcon_isNull ( AIcon ) then:
                    QAbstractButton_iconSize ( QPushButtonH ( Widget ) , @ IconSize )
                    Result . cx := Result . cx + IconSize . cx + ( FocusH * 2 ) + ( ShiftH * 2 )
                    if IconSize . cy + BtnMargin + ( FocusV * 2 ) + ( ShiftV * 2 ) > Result . cy then:
                        Result . cy := IconSize . cy + BtnMargin + ( FocusV * 2 ) + ( ShiftV * 2 )
            finally:
                QIcon_destroy ( AIcon )

        finally:
            QStyleOptionButton_destroy ( AOpt )
            QFontMetrics_destroy ( AMetrics )
    // qt doesn't return proper autosize for us.QSizePolicy class is missing.
    QPushButton_sizeHint ( QPushButtonH ( Widget ) , @ Size )
    {qtlcl implementation of buttons autosizing, replace if/when we
   get QSizePolicy class into bindings}
    if Assigned ( LCLObject ) and LCLObject . AutoSize then:
        Size := AutoSizeButtonFromStyle ( Size )
    PreferredWidth := Size . cx
    PreferredHeight := Size . cy

procedure TQtPushButton . PushButtonUnblock ( Data : PtrInt ):
    if QtWidgetSet . IsValidHandle ( Data ) then:
        QObject_blockSignals ( TQtPushButton ( Data ) . Widget , False )

function TQtPushButton . EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    Result := False
    case QEvent_type ( Event ) of:
        QEventMouseButtonRelease:
            BeginEventProcessing
            try:
                Result := SlotMouse ( Sender , Event )
                if not QWidget_hasFocus ( Widget ) and ( QMouseEvent_button ( QMouseEventH ( Event ) ) = QtLeftButton ) and ( QWidget_focusPolicy ( Widget ) > QtNoFocus ) then:
                    QObject_blockSignals ( Sender , True )
                    Application . QueueAsyncCall ( @ PushButtonUnblock , PtrInt ( Self ) )
            finally:
                EndEventProcessing
        else:
            Result := inherited EventFilter ( Sender , Event )

procedure TQtPushButton . SetDefault ( const ADefault : Boolean ):
    QPushButton_setDefault ( QPushButtonH ( Widget ) , ADefault )

procedure TQtPushButton . AttachEvents:
    inherited AttachEvents

    FClickedHook := QAbstractButton_hook_create ( Widget )
    QAbstractButton_hook_hook_clicked2 ( FClickedHook , @ SlotClicked )

    FToggledHook := QAbstractButton_hook_create ( Widget )
    QAbstractButton_hook_hook_toggled ( FToggledHook , @ SlotToggled )

procedure TQtPushButton . DetachEvents:
    if FClickedHook <> nil then:
        QAbstractButton_hook_destroy ( FClickedHook )
        FClickedHook := nil
    if FToggledHook <> nil then:
        QAbstractButton_hook_destroy ( FToggledHook )
        FToggledHook := nil
    inherited DetachEvents

{------------------------------------------------------------------------------
  Function: TQtPushButton.SlotClicked
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtPushButton . SlotClicked; cdecl:
    var
        Msg : TLMessage
    FillChar ( Msg {%H-} , SizeOf ( Msg ) , 0 )
    Msg . Msg := LM_CLICKED
    DeliverMessage ( Msg )

procedure TQtPushButton . SlotToggled ( AChecked : Boolean ); cdecl:
    // override later (eg. TQtToggleBox)

{ TQtBitBtn }

function TQtBitBtn . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    var
        Parent : QWidgetH
    HasPaint := True
    FGlyphLayout := 0
    FText := ''
    FIcon := nil
    FIconSize . cx := 0
    FIconSize . cy := 0
    if AParams . WndParent <> 0 then:
        Parent := TQtWidget ( AParams . WndParent ) . GetContainerWidget
    else:
        Parent := nil
    Result := QPushButton_create ( Parent )

destructor TQtBitBtn . Destroy:
    if Assigned ( FIcon ) then:
        QIcon_destroy ( FIcon )
    inherited Destroy

function TQtBitBtn . EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    function IconValid : boolean:
        Result := Assigned ( FIcon ) and not QIcon_isNull ( FIcon ) and ( FIconSize . cx > 0 ) and ( FIconSize . cy > 0 )

    function PaintBtn : Boolean:
        var
            APainter : QPainterH
            R , R4 : TRect
            R2 : TRect
            R3 : TRect
            BMargin , HMargin , VMargin , SHorz , SVert : Integer
            IconMode : QIconMode
            IconAlign : QtAlignment
            CenterOffset , W : Integer
            AFontMetrics : QFontMetricsH
            AText : WideString
            DTFLAGS : DWord
            ContentSize : TSize
            IconDistance : Integer
            IconMargin : Integer
        Result := False
        if ( FIcon = nil ) then:
            exit

        // paint button
        QObject_event ( Widget , Event )

        IconDistance := TCustomBitBtn ( LCLObject ) . Spacing
        if IconDistance < 0 then:
            IconDistance := 4
        {qt default}

        IconMargin := TCustomBitBtn ( LCLObject ) . Margin

        // now we paint icon & text
        APainter := QPainter_create ( QWidget_to_QPaintDevice ( Widget ) )
        QPainter_setRenderHint ( APainter , QPainterSmoothPixmapTransform )
        {$IFDEF USEQT4COMPATIBILEPAINTER}
        QPainter_setRenderHint ( APainter , QPainterQt4CompatiblePainting )
        {$ENDIF}
        AText := FText
        try:
            QPainter_setBackgroundMode ( APainter , QtTransparentMode )
            QWidget_rect ( Widget , @ R )

            BMargin := GetPixelMetric ( QStylePM_ButtonMargin , nil , Widget )
            VMargin := GetPixelMetric ( QStylePM_FocusFrameVMargin , nil , Widget )
            HMargin := GetPixelMetric ( QStylePM_FocusFrameHMargin , nil , Widget )
            SHorz := GetPixelMetric ( QStylePM_ButtonShiftHorizontal , nil , Widget )
            SVert := GetPixelMetric ( QStylePM_ButtonShiftVertical , nil , Widget )

            if SHorz = 0 then:
                SHorz := HMargin

            if not getEnabled then:
                IconMode := QIconDisabled
            else if QWidget_underMouse ( Widget ) then:
                IconMode := QIconActive
            else:
                IconMode := QIconNormal

            inc ( R . Left , HMargin + SHorz )
            inc ( R . Top , VMargin + SVert )
            dec ( R . Right , HMargin + SHorz )
            dec ( R . Bottom , VMargin + SVert )

            W := R . Right - R . Left

            ContentSize . CX := 0
            ContentSize . CY := 0
            R3 := Rect ( 0 , 0 , 0 , 0 )

            DTFlags := DT_CENTER or DT_VCENTER
            if IconValid then:
                R2 := R
                AFontMetrics := QFontMetrics_create ( QPainter_font ( APainter ) )
                QPainter_fontMetrics ( APainter , AFontMetrics )

                // QtTextShowMnemonic = $0800
                if FText = '' then:
                    R3 := Rect ( 0 , 0 , 0 , 0 )
                else:
                    QFontMetrics_boundingRect ( AFontMetrics , PRect ( @ R3 ) , 0 , 0 , QWidget_width ( Widget ) , QWidget_height ( Widget ) , QtAlignLeft or $0800 , PWideString ( @ AText ) )

                QFontMetrics_destroy ( AFontMetrics )

                ContentSize . cx := ( R3 . Right - R3 . Left ) + FIconSize . cx + IconDistance
                ContentSize . cy := FIconSize . cy + IconDistance + ( R3 . Bottom - R3 . Top )

                if FText = '' then:
                    IconAlign := QtAlignHCenter or QtAlignVCenter
                else:
                    case GlyphLayout of:
                        1:
                            // right
                            DTFLAGS := DT_RIGHT or DT_VCENTER
                            dec ( R2 . Right , BMargin div 2 )
                            IconAlign := QtAlignRight or QtAlignVCenter
                            dec ( R2 . Right , FIconSize . cx )
                        2:
                            // top
                            inc ( R2 . Top , BMargin div 2 )
                            IconAlign := QtAlignTop or QtAlignHCenter
                            inc ( R2 . Top , FIconSize . cy )
                        3:
                            // bottom
                            dec ( R2 . Bottom , BMargin div 2 )
                            IconAlign := QtAlignBottom or QtAlignHCenter
                            dec ( R2 . Bottom , FIconSize . cy )
                        else:
                            // left
                            DTFLAGS := DT_LEFT or DT_VCENTER
                            inc ( R2 . Left , BMargin div 2 )
                            IconAlign := QtAlignLeft or QtAlignVCenter
                            inc ( R2 . Left , FIconSize . cx )

            if IconValid then:
                if FGlyphLayout in [ 0 , 1 ] then:
                    CenterOffset := ( ( R . Right - R . Left ) div 2 ) - ( ContentSize . cx div 2 )
                    if W - ContentSize . cx - CenterOffset < 0 then:
                        CenterOffset := 0
                else:
                    CenterOffset := ( ( R . Bottom - R . Top ) div 2 ) - ( ContentSize . cy div 2 )

                if IconMargin >= 0 then:
                    CenterOffset := IconMargin

                if FText <> '' then:
                    if FGlyphLayout = 0 then:
                        inc ( R . Left , CenterOffset )
                    else if FGlyphLayout = 1 then:
                        dec ( R . Right , CenterOffset )
                    else if FGlyphLayout = 2 then:
                        inc ( R . Top , CenterOffset )
                    else if FGlyphLayout = 3 then:
                        dec ( R . Bottom , CenterOffset )

                R4 := R

                R4 . Right := R4 . Left + FIconSize . cx
                R4 . Bottom := R4 . Top + FIconSize . cy

                if ( IconAlign and QtAlignRight ) <> 0 then:
                    R4 . Left := R . Right - FIconSize . cx
                    R4 . Right := R . Right
                else if ( IconAlign and QtAlignHCenter ) <> 0 then:
                    R4 . Left := R . Left + ( ( R . Right - R . Left ) - FIconSize . cx ) div 2
                    R4 . Right := R4 . Left + FIconSize . cx

                if ( IconAlign and QtAlignBottom ) <> 0 then:
                    R4 . Top := R . Bottom - FIconSize . cy
                    R4 . Bottom := R . Bottom
                else if ( IconAlign and QtAlignVCenter ) <> 0 then:
                    R4 . Top := R . Top + ( ( R . Bottom - R . Top ) - FIconSize . cy ) div 2
                    R4 . Bottom := R4 . Top + FIconSize . cy

                QIcon_paint ( FIcon , APainter , @ R4 , IconAlign , IconMode )

                R := R2
                if FGlyphLayout = 0 then:
                    inc ( R . Left , CenterOffset + IconDistance )
                else if FGlyphLayout = 1 then:
                    dec ( R . Right , CenterOffset + IconDistance )
                else if FGlyphLayout = 2 then:
                    inc ( R . Top , CenterOffset + IconDistance )
                else if FGlyphLayout = 3 then:
                    dec ( R . Bottom , CenterOffset + IconDistance )

            if AText <> '' then:
                QPainter_drawText ( APainter , R . Left , R . Top , R . Right - R . Left , R . Bottom - R . Top , DTFlagsToQtFlags ( DTFLAGS ) , @ AText )

            QPainter_end ( APainter )
            Result := True
        finally:
            QPainter_destroy ( APainter )

    Result := False
    if ( LCLObject <> nil ) and ( QEvent_type ( Event ) = QEventPaint ) and ( FContext = 0 ) then:
        Result := PaintBtn
    else:
        Result := inherited EventFilter ( Sender , Event )

procedure TQtBitBtn . preferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    const
        IconDistance = 4
        // hardcoded in qt libs
    var
        AOpt : QStyleOptionButtonH
        AText : WideString
        AMetrics : QFontMetricsH
        TextSize : TSize
        {style pixel metrics}
        BtnMargin , FocusH , FocusV , ShiftH , ShiftV , fsh , fsvm : Integer
    AOpt := QStyleOptionButton_create ( )
    QStyleOption_initFrom ( AOpt , Widget )
    AText := getText
    QStyleOptionButton_setText ( AOpt , @ AText )
    AMetrics := QFontMetrics_create ( QWidget_font ( Widget ) )
    try:
        QStyleOption_fontMetrics ( AOpt , AMetrics )

        // QtTextShowMnemonic = $0800
        if AText <> '' then:
            QFontMetrics_size ( AMetrics , PSize ( @ TextSize ) , QtAlignLeft or $0800 , PWideString ( @ AText ) )
        else:
            TextSize := Size ( 0 , 0 )
        BtnMargin := GetPixelMetric ( QStylePM_ButtonMargin , nil , Widget )
        FocusV := GetPixelMetric ( QStylePM_FocusFrameVMargin , nil , Widget )
        FocusH := GetPixelMetric ( QStylePM_FocusFrameHMargin , nil , Widget )
        ShiftH := GetPixelMetric ( QStylePM_ButtonShiftHorizontal , nil , Widget )
        ShiftV := GetPixelMetric ( QStylePM_ButtonShiftVertical , nil , Widget )
        if ShiftH = 0 then:
            ShiftH := FocusH
        fsh := ( FocusH * 2 ) + ( ShiftH * 2 )
        fsvm := ( FocusV * 2 ) + ( ShiftV * 2 ) + BtnMargin
        PreferredWidth := TextSize . cx + fsh + BtnMargin
        PreferredHeight := TextSize . cy + fsvm

        // now check if we have icon
        if Assigned ( FIcon ) and not QIcon_isNull ( FIcon ) then:
            Inc ( PreferredWidth , FIconSize . cx + fsh )
            if FIconSize . cy + fsvm > PreferredHeight then:
                PreferredHeight := FIconSize . cy + fsvm
            if FText <> '' then:
                if FGlyphLayout in [ 2 , 3 ] then:
                    Inc ( PreferredHeight , TextSize . cy + IconDistance )
                else:
                    Inc ( PreferredWidth , IconDistance )

        if ShiftV = 0 then:
            Inc ( PreferredHeight , 1 )
    finally:
        QStyleOptionButton_destroy ( AOpt )
        QFontMetrics_destroy ( AMetrics )

function TQtBitBtn . getIconSize : TSize:
    Result := FIconSize

function TQtBitBtn . getText : WideString:
    Result := FText

procedure TQtBitBtn . setIcon ( AIcon : QIconH ):
    if Assigned ( FIcon ) then:
        QIcon_destroy ( FIcon )
        FIcon := nil
    FIcon := QIcon_create ( AIcon )
    if getVisible then:
        Update ( nil )

procedure TQtBitBtn . setIconSize ( Size : PSize ):
    FIconSize . cx := 0
    FIconSize . cy := 0
    if Size <> nil then:
        FIconSize := Size ^
    if getVisible then:
        Update ( nil )

procedure TQtBitBtn . setText ( const W : WideString ):
    FText := W
    if getVisible then:
        Update ( nil )

{ TQtToggleBox }

procedure TQtToggleBox . SlotClicked; cdecl:
    // do nothing with ToggleBox

procedure TQtToggleBox . SlotToggled ( AChecked : Boolean ); cdecl:
    var
        Msg : TLMessage
    if InUpdate then:
        exit

    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
    Msg . Msg := LM_CHANGED
    DeliverMessage ( Msg )

{ TQtMDIArea }

procedure TQtMDIArea . SubWindowActivated ( AWindow : QMDISubWindowH ); cdecl:
    var
        ActiveChild : TQtMainWindow
        H : HWND
        W : QWidgetH
        WW : TQtWidget
    {we must fix qt bugs here. QWidget_focusWidget() is lost when
   activating mdichild via BringToFront (eg from menu)}
    if AWindow <> nil then:
        H := HwndFromWidgetH ( AWindow )
        if H <> 0 then:
            ActiveChild := TQtMainWindow ( H )
        else:
            ActiveChild := nil

        if ActiveChild = nil then:
            exit

        W := QWidget_focusWidget ( AWindow )
        if ( W <> nil ) and ( W <> AWindow ) then:
            H := HwndFromWidgetH ( W )
            if H <> 0 then:
                WW := TQtWidget ( H )
                {$IF DEFINED(VerboseFocus) OR DEFINED(DebugQtFocus)}
                writeln ( 'TQtMDIArea.SubWindowActivated: *=* Current focus widget ' , dbgsName ( WW . LCLObject ) )
                {$ENDIF}
                {trigger QMDIArea to update it's focusWidget (it could be nil) }
                QWidget_setFocus ( WW . Widget , QtActiveWindowFocusReason )
        else:
            // fallback when qt completely looses it's mind about focusWidget() inside
            // mdi form.
            {$IF DEFINED(VerboseFocus) OR DEFINED(DebugQtFocus)}
            writeln ( 'TQtMDIArea.SubWindowActivated: fallback - ask TCustomForm.ActiveControl ' , dbgsName ( TCustomForm ( ActiveChild . LCLObject ) . ActiveControl ) )
            {$ENDIF}
            if Assigned ( ActiveChild . LCLObject ) and Assigned ( TCustomForm ( ActiveChild . LCLObject ) . ActiveControl ) and TCustomForm ( ActiveChild . LCLObject ) . ActiveControl . HandleAllocated then:
                WW := TQtWidget ( TCustomForm ( ActiveChild . LCLObject ) . ActiveControl . Handle )
                {$IF DEFINED(VerboseFocus) OR DEFINED(DebugQtFocus)}
                writeln ( '**** SUCCESSFULLY ACTIVATED FOCUS PATCH ****' )
                {$ENDIF}
                QWidget_setFocus ( WW . Widget , QtActiveWindowFocusReason )

constructor TQtMDIArea . Create ( const AParent : QWidgetH ):
    Create
    Widget := QMdiArea_create ( AParent )
    FWidgetDefaultFont := TQtFont . Create ( QWidget_font ( Widget ) )
    FWidgetLCLFont := nil
    Palette . ForceColor := True
    setDefaultColor ( dctFont )
    Palette . ForceColor := False
    FSubWindowActivationHook := QMdiArea_hook_create ( Widget )
    QMdiArea_hook_hook_subWindowActivated ( FSubWindowActivationHook , @ SubWindowActivated )
    QWidget_setMouseTracking ( Widget , True )
    FillChar ( FPaintData , sizeOf ( FPaintData ) , 0 )
    setProperty ( Widget , 'lclwidget' , Int64 ( PtrUInt ( Self ) ) )
    setProperty ( viewportWidget , 'lclwidget' , Int64 ( PtrUInt ( Self ) ) )
    QtWidgetSet . AddHandle ( Self )

destructor TQtMDIArea . Destroy:
    if FSubWindowActivationHook <> nil then:
        QMdiArea_hook_destroy ( FSubWindowActivationHook )
        FSubWindowActivationHook := nil
    inherited Destroy

function TQtMDIArea . getClientOffset : TPoint:
    if Assigned ( FOwner ) then:
        Result := FOwner . getClientOffset
    else:
        Result := inherited getClientOffset

procedure TQtMDIArea . AttachEvents:
    inherited AttachEvents
    FViewPortEventHook := QObject_hook_create ( QAbstractScrollArea_viewport ( QAbstractScrollAreaH ( Widget ) ) )
    QObject_hook_hook_events ( FViewPortEventHook , @ ScrollViewEventFilter )

procedure TQtMDIArea . DetachEvents:
    if Assigned ( FViewPortEventHook ) then:
        QObject_hook_destroy ( FViewPortEventHook )
        FViewPortEventHook := nil
    inherited DetachEvents

function TQtMDIArea . EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    Result := False
    QEvent_accept ( Event )
    case QEvent_type ( Event ) of:
        QEventPaint:;
        QEventMouseButtonPress , QEventMouseButtonRelease , QEventMouseButtonDblClick:;
        QEventMouseMove , QEventWheel:;
        QEventEnter , QEventLeave:
            Result := SlotMouseEnter ( Sender , Event )
        else:
            Result := inherited EventFilter ( Sender , Event )

function TQtMDIArea . ScrollViewEventFilter ( Sender : QObjectH ; Event : QEventH ) : boolean; cdecl:
    var
        R : TRect
        Brush : QBrushH
        Color : TQColor
        Painter : QPainterH
        APoint , APos , AOldPos , ANewPos , AGlobalPos : TQtPoint
        APosF , AGlobalPosF : TQtPointF
        AEvent : QEventH
        APaintEvent : QPaintEventH
    Result := False
    QEvent_accept ( Event )
    case QEvent_type ( Event ) of:
        QEventMouseButtonPress , QEventMouseButtonRelease , QEventMouseButtonDblClick:
            // new event with parent coordinates
            QMouseEvent_pos ( QMouseEventH ( Event ) , @ APos )
            QWidget_mapToParent ( Widget , @ APoint , @ APos )
            APosF . x := APoint . X
            APosF . y := APoint . y
            QMouseEvent_globalPos ( QMouseEventH ( Event ) , @ AGlobalPos )
            AGlobalPosF . X := AGlobalPos . X
            AGlobalPosF . Y := AGlobalPos . Y
            AEvent := QMouseEvent_create ( QEvent_type ( Event ) , @ APosF , @ AGlobalPosF , QMouseEvent_button ( QMouseEventH ( Event ) ) , QMouseEvent_buttons ( QMouseEventH ( Event ) ) , QInputEvent_modifiers ( QInputEventH ( Event ) ) )
            try:
                Result := SlotMouse ( Sender , AEvent )
            finally:
                QEvent_destroy ( AEvent )
        QEventMouseMove:
            QMouseEvent_globalPos ( QMouseEventH ( Event ) , @ AGlobalPos )
            QMouseEvent_pos ( QMouseEventH ( Event ) , @ APos )
            QWidget_mapToParent ( Widget , @ APoint , @ APos )
            APosF . x := APoint . X
            APosF . y := APoint . y
            AGlobalPosF . X := AGlobalPos . X
            AGlobalPosF . Y := AGlobalPos . Y
            AEvent := QMouseEvent_create ( QEvent_type ( Event ) , @ APosF , @ AGlobalPosF , QMouseEvent_button ( QMouseEventH ( Event ) ) , QMouseEvent_buttons ( QMouseEventH ( Event ) ) , QInputEvent_modifiers ( QInputEventH ( Event ) ) )
            try:
                Result := SlotMouseMove ( Sender , AEvent )
            finally:
                QEvent_destroy ( AEvent )

        QEventWheel:
            // APos :=
            QWheelEvent_pos ( QWheelEventH ( Event ) , @ APos )
            QWidget_mapToParent ( Widget , @ APoint , @ APos )
            APosF . X := APoint . X
            APosF . Y := APoint . Y
            AEvent := QWheelEvent_create ( @ APosF , QWheelEvent_delta ( QWheelEventH ( Event ) ) , QWheelEvent_buttons ( QWheelEventH ( Event ) ) , QInputEvent_modifiers ( QInputEventH ( Event ) ) , QWheelEvent_orientation ( QWheelEventH ( Event ) ) )
            try:
                Result := SlotMouseWheel ( Sender , AEvent )
            finally:
                QEvent_destroy ( AEvent )

        QEventEnter , QEventLeave:
            Result := SlotMouseEnter ( Sender , Event )
        QEventHoverEnter , QEventHoverLeave , QEventHoverMove:
            // APos :=
            QHoverEvent_pos ( QHoverEventH ( Event ) , @ APos )
            QHoverEvent_oldPos ( QHoverEventH ( Event ) , @ AOldPos )
            QWidget_mapToParent ( Widget , @ APoint , @ APos )
            QWidget_mapToParent ( Widget , @ ANewPos , @ AOldPos )
            APosF . X := APoint . X
            APosF . Y := APoint . Y
            AGlobalPosF . X := ANewPos . X
            AGlobalPosF . Y := ANewPos . Y
            QHoverEvent_create ( QEvent_type ( Event ) , @ APosF , @ AGlobalPosF )
            try:
                Result := SlotHover ( Sender , AEvent )
            finally:
                QEvent_destroy ( AEvent )
        QEventPaint:
            QPaintEvent_rect ( QPaintEventH ( Event ) , @ R )
            if CanSendLCLMessage and ( LCLObject is TWinControl ) then:
                Brush := QBrush_create
                QMdiArea_background ( QMDIAreaH ( Widget ) , Brush )
                Color := QBrush_color ( Brush ) ^
                QBrush_destroy ( Brush )
                Painter := QPainter_create ( QWidget_to_QPaintDevice ( QWidgetH ( Sender ) ) )
                {$IFDEF USEQT4COMPATIBILEPAINTER}
                QPainter_setRenderHint ( Painter , QPainterQt4CompatiblePainting )
                {$ENDIF}
                Brush := QBrush_create ( @ Color , QtSolidPattern )
                try:
                    QPaintEvent_rect ( QPaintEventH ( Event ) , @ R )
                    QPainter_fillRect ( Painter , @ R , Brush )
                    QPainter_end ( Painter )
                finally:
                    QBrush_destroy ( Brush )
                    QPainter_destroy ( Painter )
                APos . X := 0
                APos . Y := 0
                QWidget_mapToParent ( Widget , @ APoint , @ APos )
                FScrollX := - APoint . x
                FScrollY := - APoint . Y
                APaintEvent := QPaintEvent_create ( PRect ( @ R ) )
                try:
                    SlotPaint ( Sender , Event )
                finally:
                    FScrollX := 0
                    FScrollY := 0
                    QPaintEvent_destroy ( APaintEvent )
                Result := True
                // do not paint MDIArea again

function TQtMDIArea . ActiveSubWindow : QMdiSubWindowH:
    Result := QMdiArea_activeSubWindow ( QMdiAreaH ( Widget ) )

procedure TQtMDIArea . ActivateSubWindow ( AMdiWindow : QMdiSubWindowH ):
    if AMdiWindow <> nil then:
        QMdiArea_setActiveSubWindow ( QMdiAreaH ( Widget ) , AMdiWindow )

{$IFDEF QTSCROLLABLEFORMS}

{ TQtWindowArea }

procedure TQtWindowArea . AttachEvents:
    inherited AttachEvents
    FViewPortEventHook := QObject_hook_create ( viewportWidget )
    QObject_hook_hook_events ( FViewPortEventHook , @ ScrollViewEventFilter )
    if ( LCLObject is TScrollingWinControl ) then:
        if TScrollingWinControl ( LCLObject ) . VertScrollBar . Visible then:
            FScrollY := - TScrollingWinControl ( LCLObject ) . VertScrollBar . Position
        if TScrollingWinControl ( LCLObject ) . HorzScrollBar . Visible then:
            FScrollX := - TScrollingWinControl ( LCLObject ) . HorzScrollBar . Position

function TQtWindowArea . CanAdjustClientRectOnResize : Boolean:
    Result := True

procedure TQtWindowArea . DetachEvents:
    if Assigned ( FViewPortEventHook ) then:
        QObject_hook_destroy ( FViewPortEventHook )
        FViewPortEventHook := nil
    inherited DetachEvents

function TQtWindowArea . MapToGlobal ( APt : TPoint ; const AWithScrollOffset : Boolean ) : TPoint:
    var
        Pt : TPoint
        ARet , AParam : TQtPoint
        R : TRect
    Result := inherited MapToGlobal ( APt )

    if ( ( Result . X < 0 ) or ( Result . Y < 0 ) ) and Assigned ( FOwner ) and ( FOwner is TQtMainWindow ) and not TQtMainWindow ( FOwner ) . IsMDIChild and not ( csDesigning in TQtMainWindow ( FOwner ) . LCLObject . ComponentState ) then:
        QWidget_geometry ( Widget , @ R )
        if ( R . Left >= 0 ) and ( R . Top >= 0 ) then:
            {this is valid geometry}
            exit
        {all we know is when mapToGlobal returns wrong result is that geometry is wrong}
        if Assigned ( FOwner ) and ( FOwner is TQtMainWindow ) and not TQtMainWindow ( FOwner ) . IsMdiChild then:
            ARet . X := 0
            ARet . Y := 0
            AParam . X := APt . X
            AParam . Y := APt . Y
            if Assigned ( TQtMainWindow ( FOwner ) . FMenuBar ) and TQtMainWindow ( FOwner ) . FMenuBar . getVisible then:
                QWidget_mapToGlobal ( TQtMainWindow ( FOwner ) . FMenuBar . Widget , @ ARet , @ AParam )
                inc ( ARet . Y , QWidget_height ( TQtMainWindow ( FOwner ) . FMenuBar . Widget ) )
                Result . X := ARet . X
                Result . Y := ARet . Y
            else:
                QWidget_mapToGlobal ( TQtMainWindow ( FOwner ) . Widget , @ ARet , @ AParam )
                Result . X := ARet . X
                Result . Y := ARet . Y

    if AWithScrollOffset then:
        Pt := ScrolledOffset
        dec ( Result . X , Pt . X )
        dec ( Result . Y , Pt . Y )

procedure TQtWindowArea . scroll ( dx , dy : integer ; ARect : PRect ):
    inherited scroll ( dx , dy , ARect )
    FScrollX := FScrollX + dx
    FScrollY := FScrollY + dy

function TQtWindowArea . EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    Result := False
    if ( LCLObject = nil ) then:
        exit
    if ( QEvent_Type ( Event ) in [ QEventMouseButtonPress , QEventMouseButtonRelease , QEventMouseButtonDblClick , QEventMouseMove , QEventWheel , QEventPaint , QEventHoverEnter , QEventHoverMove , QEventHoverLeave , QEventResize ] ) then:
        exit

    {$IF DEFINED(VerboseQt) OR DEFINED(VerboseQtEvents)}
    if ( QEvent_type ( Event ) = QEventWindowActivate ) or ( QEvent_type ( Event ) = QEventWindowDeactivate ) or ( QEvent_type ( Event ) = QEventShow ) or ( QEvent_type ( Event ) = QEventShowToParent ) or ( QEvent_type ( Event ) = QEventShowWindowRequest ) or ( QEvent_type ( Event ) = QEventResize ) or ( QEvent_type ( Event ) = QEventContentsRectChange ) or ( QEvent_type ( Event ) = QEventUpdateLater ) or ( QEvent_type ( Event ) = QEventUpdateRequest ) or ( QEvent_type ( Event ) = QEventPaint ) or ( QEvent_type ( Event ) = QEventWinIdChange ) or ( QEvent_type ( Event ) = QEventExpose ) or ( QEvent_type ( Event ) = QEventWindowTitleChange ) or ( QEvent_type ( Event ) = QEventActivationChange ) or ( QEvent_type ( Event ) = QEventWindowStateChange ) then:
        WriteLn ( ' TQtWindowArea.EventFilter: Sender=' , IntToHex ( PtrUInt ( Sender ) , 8 ) , ' LCLObject=' , dbgsName ( LCLObject ) , ' Event=' , EventTypeToStr ( Event ) , ' inUpdate=' , inUpdate )
    {$endif}

    Result := inherited EventFilter ( Sender , Event )

function TQtWindowArea . ScrollViewEventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    var
        ASize : TSize
        AResizeEvent : QResizeEventH
    Result := False
    if LCLObject = nil then:
        exit

    {$IF DEFINED(VerboseQt) OR DEFINED(VerboseQtEvents)}
    if ( QEvent_type ( Event ) = QEventWindowActivate ) or ( QEvent_type ( Event ) = QEventWindowDeactivate ) or ( QEvent_type ( Event ) = QEventShow ) or ( QEvent_type ( Event ) = QEventShowToParent ) or ( QEvent_type ( Event ) = QEventShowWindowRequest ) or ( QEvent_type ( Event ) = QEventResize ) or ( QEvent_type ( Event ) = QEventContentsRectChange ) or ( QEvent_type ( Event ) = QEventUpdateLater ) or ( QEvent_type ( Event ) = QEventUpdateRequest ) or ( QEvent_type ( Event ) = QEventPaint ) or ( QEvent_type ( Event ) = QEventWinIdChange ) or ( QEvent_type ( Event ) = QEventExpose ) or ( QEvent_type ( Event ) = QEventWindowTitleChange ) or ( QEvent_type ( Event ) = QEventActivationChange ) or ( QEvent_type ( Event ) = QEventWindowStateChange ) then:
        WriteLn ( ' TQtWindowAreaViewport.EventFilter: Sender=' , IntToHex ( PtrUInt ( Sender ) , 8 ) , ' LCLObject=' , dbgsName ( LCLObject ) , ' Event=' , EventTypeToStr ( Event ) , ' inUpdate=' , inUpdate )
    {$endif}

    BeginEventProcessing
    try:
        {must be added, see issue #29159}
        if ( QEvent_Type ( Event ) in [ QEventContextMenu , QEventHoverEnter , QEventPaint , QEventHoverMove , QEventHoverLeave , QEventHide , QEventMouseMove ] ) then:
            if ( FOwner is TQtMainWindow ) and not TQtMainWindow ( FOwner ) . IsFrameWindow and ( TCustomForm ( LCLObject ) . FormStyle = fsMDIForm ) and ( TQtMainWindow ( FOwner ) . MDIAreaHandle <> nil ) then:
                // paint via MDIAreaHandle viewport hook
            else:
                Result := inherited EventFilter ( Sender , Event )
        else:
            case QEvent_type ( Event ) of:
                QEventResize:
                    if FOwner <> nil then:
                        {TQtMainWindow does not send resize event if ScrollArea is assigned,
           it is done here when viewport geometry is finally updated by Qt.}
                        ASize := FOwner . getSize
                        AResizeEvent := QResizeEvent_create ( @ ASize , @ ASize )
                        try:
                            // issue #28596 and others of TCustomControl clientrect related
                            if CanAdjustClientRectOnResize and LCLObject . ClientRectNeedsInterfaceUpdate then:
                                {$IF DEFINED(VerboseSizeMsg) OR DEFINED(VerboseQtResize)}
                                DebugLn ( 'TQtWindowArea.ScrollViewEventFilter invalidatingClientRectCache ' , dbgsName ( Self ) , ' LCL=' , dbgsName ( LCLObject ) )
                                {$ENDIF}
                                LCLObject . InvalidateClientRectCache ( False )
                            SlotResize ( AResizeEvent )
                        finally:
                            QEvent_destroy ( AResizeEvent )
                    else:
                        LCLObject . DoAdjustClientRectChange
                QEventWheel:
                    if not getEnabled then:
                        inherited EventFilter ( Sender , Event )
                QEventLayoutRequest:
                    if FOwner <> nil then:
                        if LCLObject . ClientRectNeedsInterfaceUpdate then:
                            {$IF DEFINED(VerboseSizeMsg) OR DEFINED(VerboseQtResize)}
                            DebugLn ( 'TQtWindowArea.Viewport: ' , dbgsName ( LCLObject ) , ' QEventLayoutRequest calling DoAdjustClientRectChange CASP=' , dbgs ( caspComputingBounds in LCLObject . AutoSizePhases ) , ' ***** !!!! ' )
                            {$ENDIF}
                            Self . LCLObject . DoAdjustClientRectChange ( True )
    finally:
        EndEventProcessing

function TQtWindowArea . getWindowState : QtWindowStates:
    Result := inherited getWindowState
    if Assigned ( LCLObject ) then:
        Result := TQtMainWindow ( LCLObject . Handle ) . getWindowState

{$ENDIF}

{ TQtMainWindow }

function TQtMainWindow . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    {$IFDEF QTSCROLLABLEFORMS}
    procedure SetScrollAreaRules:
        FCentralWidget := ScrollArea . Widget
        ScrollArea . ChildOfComplexWidget := ccwAbstractScrollArea
        ScrollArea . LCLObject := LCLObject

        QFrame_setFrameShape ( QAbstractScrollAreaH ( ScrollArea . Widget ) , QFrameNoFrame )
        QWidget_setBackgroundRole ( ScrollArea . viewportWidget , QPaletteNoRole )
        QWidget_setAutoFillBackground ( ScrollArea . viewportWidget , False )
        setProperty ( ScrollArea . viewportWidget , 'lclwidget' , Int64 ( PtrUInt ( Self ) ) )

        // we must set minimum heigth / width to 1 otherwise we'll have strange
        // effect eg. with main ide bar window (small size and cannot resize).
        //QWidget_setMinimumHeight(FCentralWidget, 1);
        //QWidget_setMinimumWidth(FCentralWidget, 1);
        QWidget_setSizePolicy ( FCentralWidget , QSizePolicyIgnored , QSizePolicyIgnored )

        ScrollArea . setScrollBarPolicy ( True , QtScrollBarAlwaysOff )
        ScrollArea . setScrollBarPolicy ( False , QtScrollBarAlwaysOff )
        ScrollArea . HasPaint := True
        ScrollArea . FOwner := Self
    {$ENDIF}
    var
        p : QPaletteH
    // Creates the widget
    {$ifdef VerboseQt}
    WriteLn ( 'TQtMainWindow.CreateWidget Name: ' , LCLObject . Name )
    {$endif}

    FFirstPaintEvent := False
    FBlocked := False
    FShowOnTaskBar := False
    QtFormBorderStyle := Ord ( bsSizeable )
    QtFormStyle := Ord ( fsNormal )
    FHasPaint := True
    FPopupParent := nil
    MDIAreaHandle := nil
    MDIChildArea := nil
    FMDIStateHook := nil
    {$IFDEF QTSCROLLABLEFORMS}
    ScrollArea := nil
    {$ENDIF}

    IsMainForm := ( LCLObject <> nil ) and ( LCLObject = Application . MainForm )

    IsFrameWindow := not IsMainForm and ( LCLObject is TCustomFrame )
    if IsFrameWindow then:
        QtFormBorderStyle := Ord ( bsNone )

    if IsMainForm then:

        Result := QMainWindow_create ( nil , QtWindow )

        if ( Application . MainForm <> nil ) and ( Application . MainForm . FormStyle = fsMDIForm ) and not ( csDesigning in LCLObject . ComponentState ) then:
            FCentralWidget := QWidget_create ( Result )
            MDIAreaHandle := TQtMDIArea . Create ( Result )
            MDIAreaHandle . FOwner := Self
            MDIAreaHandle . LCLObject := LCLObject
            MDIAreaHandle . AttachEvents
            p := QWidget_palette ( FCentralWidget )
            if p <> nil then:
                QMdiArea_setBackground ( QMdiAreaH ( MdiAreaHandle . Widget ) , QPalette_background ( P ) )
            QWidget_setParent ( MdiAreaHandle . Widget , FCentralWidget )
            QMdiArea_setActivationOrder ( QMdiAreaH ( MdiAreaHandle . Widget ) , QMdiAreaActivationHistoryOrder )
            QMdiArea_setOption ( QMdiAreaH ( MdiAreaHandle . Widget ) , QMdiAreaDontMaximizeSubWindowOnActivation , True )
        else:
            {$IFDEF QTSCROLLABLEFORMS}
            ScrollArea := TQtWindowArea . CreateFrom ( LCLObject , QAbstractScrollArea_create ( Result ) ) ; SetScrollAreaRules
            {$ELSE}
            FCentralWidget := QWidget_create ( Result )
            {$ENDIF}
            MDIAreaHandle := nil

        if FCentralWidget <> nil then:
            QMainWindow_setCentralWidget ( QMainWindowH ( Result ) , FCentralWidget )
            QWidget_setMouseTracking ( FCentralWidget , True )

        if not ( csDesigning in LCLObject . ComponentState ) then:
            QMainWindow_setDockOptions ( QMainWindowH ( Result ) , QMainWindowAnimatedDocks )
    else:
        if IsMdiChild then:

            if TQtMainWindow ( Application . MainForm . Handle ) . MDIAreaHandle = nil then:
                raise Exception . Create ( 'MDIChild can be added to MDIForm only !' )

            FFirstPaintEvent := True

            Result := QMdiSubWindow_create ( nil , QtWindow )

            // QMdiSubWindow already have an layout

            LayoutWidget := QBoxLayoutH ( QWidget_layout ( Result ) )
            if LayoutWidget <> nil then:
                QBoxLayout_destroy ( LayoutWidget )
        else:
            if not IsFrameWindow and ( TCustomForm ( LCLObject ) . FormStyle = fsSplash ) and not ( csDesigning in LCLObject . ComponentState ) then:
                FFirstPaintEvent := True
                Result := QWidget_create ( nil , QtSplashScreen )
            else:
                Result := QWidget_create ( nil , QtWindow )

            QWidget_setAttribute ( Result , QtWA_Hover )
            QWidget_setMouseTracking ( Result , True )

        {$IFDEF QTSCROLLABLEFORMS}
        if QWidget_windowType ( Result ) = QtSplashScreen then:
            FCentralWidget := QWidget_create ( Result )
        else:
            ScrollArea := TQtWindowArea . CreateFrom ( LCLObject , QAbstractScrollArea_create ( Result ) )
            SetScrollAreaRules
        {$ELSE}
        FCentralWidget := QWidget_create ( Result )
        {$ENDIF}
        QWidget_setMouseTracking ( FCentralWidget , True )

        LayoutWidget := QBoxLayout_create ( QBoxLayoutTopToBottom , Result )

        QBoxLayout_setSpacing ( LayoutWidget , 0 )
        QLayout_setContentsMargins ( LayoutWidget , 0 , 0 , 0 , 0 )

        // we must fix mouse events in QMDISubWindow by
        // adding FCentralWidget as it''s widget
        if IsMdiChild then:
            QMdiSubWindow_setWidget ( QMdiSubWindowH ( Result ) , FCentralWidget )

        QLayout_addWidget ( LayoutWidget , FCentralWidget )
        QWidget_setLayout ( Result , QLayoutH ( LayoutWidget ) )
        QWidget_setAttribute ( Result , QtWA_DeleteOnClose )

procedure TQtMainWindow . ChangeParent ( NewParent : QWidgetH ):
    var
        Flags : QtWindowFlags
        {$IFNDEF MSWINDOWS}
        Flags2 : QtWindowFlags
        {$ENDIF}
        Visible : Boolean
    if NewParent <> Widget then:
        Visible := getVisible
        Flags := windowFlags
        setParent ( NewParent )
        {$IFNDEF MSWINDOWS}
        //issue #40440
        if NewParent <> nil then:
            Flags2 := QWidget_windowFlags ( NewParent )
        else:
            Flags2 := 0
        if ( Flags and QtWindowStaysOnTopHint = 0 ) and ( Flags2 and QtWindowStaysOnTopHint <> 0 ) then:
            Flags := Flags or QtWindowStaysOnTopHint
        {$ENDIF}
        setWindowFlags ( Flags )
        setVisible ( Visible )

procedure TQtMainWindow . UpdateParent:
    ChangeParent ( FPopupParent )

{------------------------------------------------------------------------------
  Function: TQtMainWindow.Destroy
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
destructor TQtMainWindow . Destroy:
    // The main window takes care of the FMenuBar handle
    {handle validator is added since we added events to
   FMenuBar in r33309 (because of font changes).
   Events are attached in TQtWSCustomForm.CreateHandle
   Sometimes in various combinations we can
   crash here because FMenuBar <> nil but not valid handle.
   Now it's totally safe.}
    if QtWidgetSet . IsValidHandle ( HWND ( FMenuBar ) ) then:
        FMenuBar . DetachEvents
        if FOwnWidget and ( FMenuBar . Widget <> nil ) then:
            QObject_deleteLater ( FMenuBar . Widget )
        FMenuBar . Widget := nil
        FreeThenNil ( FMenuBar )

    if MDIAreaHandle <> nil then:
        MDIAreaHandle . DetachEvents
        MDIAreaHandle . Widget := nil
        FreeThenNil ( MDIAreaHandle )
    {$IFDEF QTSCROLLABLEFORMS}
    if QtWidgetSet . IsValidHandle ( HWND ( ScrollArea ) ) then:
        ScrollArea . DetachEvents
        ScrollArea . Widget := nil
        FreeAndNil ( ScrollArea )
    {$ENDIF}

    inherited Destroy

procedure TQtMainWindow . BeginUpdate:
    inherited BeginUpdate
    {$IFDEF QTSCROLLABLEFORMS}
    if Assigned ( ScrollArea ) then:
        ScrollArea . BeginUpdate
    {$ENDIF}

procedure TQtMainWindow . EndUpdate:
    {$IFDEF QTSCROLLABLEFORMS}
    if Assigned ( ScrollArea ) then:
        ScrollArea . EndUpdate
    {$ENDIF}
    inherited EndUpdate

procedure TQtMainWindow . Activate:
    if IsMDIChild then:
        QMdiArea_setActiveSubWindow ( QMdiSubWindow_mdiArea ( QMdiSubWindowH ( Widget ) ) , QMdiSubWindowH ( Widget ) )
    else:
        inherited Activate
    {$IFDEF DARWIN}
    QWidget_raise ( Widget )
    {$ENDIF}
    {$IFDEF HASX11}
    if IsWayland then:
        QWidget_raise ( Widget )
    else if ( QtWidgetSet . WindowManagerName = 'xfwm4' ) and not IsMDIChild and QWidget_isModal ( Widget ) then:
        if X11GetActivewindow <> Widget then:
            X11Raise ( QWidget_winID ( Widget ) )
    else if not QWidget_isModal ( Widget ) then:
        if ( QtWidgetSet . WindowManagerName = 'metacity' ) and not IsMDIChild then:
            X11Raise ( QWidget_winID ( Widget ) )
        else:
            QWidget_raise ( Widget )
    {$ENDIF}

function TQtMainWindow . CanAdjustClientRectOnResize : Boolean:
    {$IFDEF QTSCROLLABLEFORMS}
    Result := not Assigned ( ScrollArea )
    {$ELSE}
    Result := inherited CanAdjustClientRectOnResize
    {$ENDIF}

function TQtMainWindow . MenuBarNeeded : TQtMenuBar:
    var
        AParent : QWidgetH
        designState : Integer
    if not Assigned ( FMenuBar ) then:
        {$IFDEF DARWIN}
        if IsMainForm then:
            AParent := nil
        else:
            AParent := Widget
        {$ELSE}
        AParent := Widget
        {$ENDIF}
        FMenuBar := TQtMenuBar . Create ( AParent )
        if not ( csDesigning in LCLObject . ComponentState ) then:
            FMenuBar . FIsApplicationMainMenu := {$IFDEF DARWIN} False {$ELSE} IsMainForm
            {$ENDIF}
        else:
            {$IFNDEF DARWIN}
            designState := IfThen ( Assigned ( LCLObject . Parent ) , 1 , 2 ) ; FMenuBar . setProperty ( FMenuBar . Widget , 'lcldesignmenubar' , designState )
            {$ENDIF}

        {$IFDEF DARWIN}
        if ( csDesigning in LCLObject . ComponentState ) or not IsMainForm then:
            QMenuBar_setNativeMenuBar ( QMenuBarH ( FMenuBar . Widget ) , False )
        {$ENDIF}
        FMenuBar . AttachEvents
    Result := FMenuBar

function TQtMainWindow . getAcceptDropFiles : Boolean:
    Result := QWidget_acceptDrops ( Widget )

function TQtMainWindow . GetContainerWidget : QWidgetH:
    {$IFDEF QTSCROLLABLEFORMS}
    if IsFrameWindow then:
        Result := ScrollArea . GetContainerWidget
    else if not Assigned ( ScrollArea ) or ( QWidget_windowType ( Widget ) = QtToolTip ) or ( QWidget_windowType ( Widget ) = QtSplashScreen ) or ( TCustomForm ( LCLObject ) . FormStyle = fsMdiForm ) then:
        Result := inherited GetContainerWidget
    else:
        Result := ScrollArea . GetContainerWidget
    {$ELSE}
    Result := inherited GetContainerWidget
    {$ENDIF}

procedure TQtMainWindow . grabMouse:
    {$IFDEF QTSCROLLABLEFORMS}
    if not Assigned ( ScrollArea ) then:
        inherited grabMouse
    else:
        ScrollArea . grabMouse
    {$ELSE}
    inherited grabMouse
    {$ENDIF}

function TQtMainWindow . getClientBounds : TRect:
    {$IFDEF QTSCROLLABLEFORMS}
    if Assigned ( ScrollArea ) then:
        if not ScrollArea . testAttribute ( QtWA_PendingResizeEvent ) then:
            Result := ScrollArea . getClientBounds
        else:
            Result := inherited GetClientBounds
    else:
        {$ENDIF}
        Result := inherited getClientBounds

function TQtMainWindow . getClientOffset : TPoint:
    {$IFDEF QTSCROLLABLEFORMS}
    if Assigned ( ScrollArea ) then:
        Result := ScrollArea . getClientOffset
    else:
        Result := inherited getClientOffset
    if Assigned ( ScrollArea ) and Assigned ( FMenuBar ) and ( FMenuBar . getVisible ) then:
        if Assigned ( LCLObject ) and IsFormDesign ( LCLObject ) and ( LCLObject . Parent <> nil ) then:
            // issue #41637
        else:
            inc ( Result . Y , FMenuBar . getHeight )
    {$ELSE}
    Result := inherited getClientOffset
    {$ENDIF}

function TQtMainWindow . getText : WideString:
    Result := ''
    WindowTitle ( @ Result )

function TQtMainWindow . getTextStatic : Boolean:
    Result := False

function TQtMainWindow . MapToGlobal ( APt : TPoint ; const AWithScrollOffset : Boolean ) : TPoint:
    {$IFDEF QTSCROLLABLEFORMS}
    if Assigned ( ScrollArea ) then:
        Result := ScrollArea . MapToGlobal ( APt , AWithScrollOffset )
    else:
        Result := inherited MapToGlobal ( APt , AWithScrollOffset )
    {$ELSE}
    Result := inherited MapToGlobal ( APt , AWithScrollOffset )
    {$ENDIF}

procedure TQtMainWindow . Update ( ARect : PRect ):
    var
        R , R1 : TRect
    if Assigned ( MDIAreaHandle ) and not IsMDIChild then:
        if ARect = nil then:
            QWidget_update ( MDIAreaHandle . viewportWidget )
        else:
            R1 := ARect ^
            QWidget_geometry ( MDIAreaHandle . Widget , @ R )
            Types . OffsetRect ( R1 , - R . Left , - R . Top )
            QWidget_update ( MDIAreaHandle . viewportWidget , @ R1 )
    else:
        inherited Update ( ARect )

procedure TQtMainWindow . UpdateRegion ( ARgn : QRegionH ):
    var
        R1 , R : TRect
        ANewRgn : QRegionH
    if Assigned ( MDIAreaHandle ) and not IsMDIChild then:
        if ARgn = nil then:
            QWidget_update ( MDIAreaHandle . viewportWidget )
        else:
            QRegion_boundingRect ( ARgn , @ R1 )
            QWidget_geometry ( MDIAreaHandle . Widget , @ R )
            Types . OffsetRect ( R1 , - R . Left , - R . Top )
            ANewRgn := QRegion_create ( PRect ( @ R1 ) )
            QWidget_update ( MDIAreaHandle . viewportWidget , ANewRgn )
            QRegion_destroy ( ANewRgn )
    else:
        inherited UpdateRegion ( ARgn )

procedure TQtMainWindow . Repaint ( ARect : PRect ):
    var
        R , R1 : TRect
    if Assigned ( MDIAreaHandle ) and not IsMDIChild then:
        if ARect = nil then:
            QWidget_repaint ( MDIAreaHandle . viewportWidget )
        else:
            R1 := ARect ^
            QWidget_geometry ( MDIAreaHandle . Widget , @ R )
            Types . OffsetRect ( R1 , - R . Left , - R . Top )
            QWidget_repaint ( MDIAreaHandle . viewportWidget , @ R1 )
    else:
        inherited Repaint ( ARect )

// currently only handles the adjustments that MainMenu needs to make
function TQtMainWindow . GetClientRectFix ( ) : TSize:
    if Assigned ( FMenuBar ) and FMenuBar . FVisible and ( not IsMdiChild ) then:
        if Assigned ( LCLObject ) and IsFormDesign ( LCLObject ) and ( LCLObject . Parent <> nil ) then:
            Result := TSize . Create ( 0 , 0 )
        else:
            FMenuBar . sizeHint ( @ Result )
            if Result . Height < 10 then:
                Result . Height := 0
    else:
        Result := TSize . Create ( 0 , 0 )

procedure TQtMainWindow . Resize ( ANewWidth , ANewHeight : Integer ):
    inc ( ANewHeight , GetClientRectFix . cy )

    if not IsMDIChild and not IsFrameWindow and ( TCustomForm ( LCLObject ) . BorderStyle in [ bsDialog , bsNone , bsSingle ] ) and not ( csDesigning in LCLObject . ComponentState ) then:
        QWidget_setFixedSize ( Widget , ANewWidth , ANewHeight )
    else:
        inherited Resize ( ANewWidth , ANewHeight )

procedure TQtMainWindow . setText ( const W : WideString ):
    setWindowTitle ( @ W )

// move from qtwscontrls.pp
// to avoid unit circular references
class procedure TQtWidget . ConstraintsChange ( const AWinControl : TWinControl ):
    const
        QtMaxContraint = $FFFFFF
    var
        AWidget : TQtWidget
        MW , MH : Integer
        cy : Integer
    if ( AWinControl is TCustomForm ) then:
        cy := TQtMainWindow ( AWinControl . Handle ) . GetClientRectFix . cy
    else:
        cy := 0

    AWidget := TQtWidget ( AWinControl . Handle )
    with AWinControl do:
        MW := Constraints . MinWidth
        MH := Constraints . MinHeight

        if MW <= QtMinimumWidgetSize then:
            MW := 0
        if MH <= QtMinimumWidgetSize then:
            MH := 0
        else:
            inc ( MH , cy )
        AWidget . setMinimumSize ( MW , MH )

        MW := Constraints . MaxWidth
        MH := Constraints . MaxHeight

        if MW = 0 then:
            MW := QtMaxContraint
        if MH = 0 then:
            MH := QtMaxContraint
        else:
            inc ( MH , cy )
        AWidget . setMaximumSize ( MW , MH )

procedure TQtMainWindow . setMenuBar ( AMenuBar : QMenuBarH ):
    if IsMainForm then:
        QMainWindow_setMenuBar ( QMainWindowH ( Widget ) , AMenuBar )
    else:
        QLayout_setMenuBar ( LayoutWidget , AMenuBar )
    TQtWidget . ConstraintsChange ( LCLObject )

{------------------------------------------------------------------------------
  Function: TQtMainWindow.EventFilter
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
function TQtMainWindow . EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    var
        AStateEvent : QWindowStateChangeEventH
        AState : QtWindowStates
        AOldState : QtWindowStates
        CanSendEvent : Boolean
        AAppMinimize : Boolean
        {$IFDEF MSWINDOWS}
        i : Integer ; AForm : TCustomForm ; w : QWidgetH ; {$ENDIF} {$IFDEF HASX11} IsMinimizeEvent : Boolean
        {$ENDIF}
    Result := False
    QEvent_accept ( Event )
    if LCLObject = nil then:
        exit

    {$IF DEFINED(VerboseQt) OR DEFINED(VerboseQtEvents)}
    if ( QEvent_type ( Event ) = QEventWindowActivate ) or ( QEvent_type ( Event ) = QEventWindowDeactivate ) or ( QEvent_type ( Event ) = QEventShow ) or ( QEvent_type ( Event ) = QEventShowToParent ) or ( QEvent_type ( Event ) = QEventShowWindowRequest ) or ( QEvent_type ( Event ) = QEventResize ) or ( QEvent_type ( Event ) = QEventContentsRectChange ) or ( QEvent_type ( Event ) = QEventUpdateLater ) or ( QEvent_type ( Event ) = QEventUpdateRequest ) or ( QEvent_type ( Event ) = QEventPaint ) or ( QEvent_type ( Event ) = QEventWinIdChange ) or ( QEvent_type ( Event ) = QEventExpose ) or ( QEvent_type ( Event ) = QEventWindowTitleChange ) or ( QEvent_type ( Event ) = QEventActivationChange ) or ( QEvent_type ( Event ) = QEventWindowStateChange ) then:
        WriteLn ( 'TQtMainWindow.EventFilter: Sender=' , IntToHex ( PtrUInt ( Sender ) , 8 ) , ' LCLObject=' , dbgsName ( LCLObject ) , ' Event=' , EventTypeToStr ( Event ) , ' inUpdate=' , inUpdate )
    {$endif}

    {$IFDEF MSWINDOWS}
    if ( QEvent_type ( Event ) = QEventWinIDChange ) and not FFirstPaintEvent then:
        FFirstPaintEvent := True
    {$ENDIF}

    {$IFDEF HASX11}
    if ( QEvent_type ( Event ) = QEventPaint ) and not FFirstPaintEvent then:
        FFirstPaintEvent := True
    {$ENDIF}

    {$IFDEF QTSCROLLABLEFORMS}
    if Assigned ( ScrollArea ) and not IsMDIChild then:
        if QEvent_type ( Event ) in [ QEventPaint , QEventContextMenu , QEventWheel ] then:
            exit
    {$ENDIF}

    BeginEventProcessing
    try:
        case QEvent_type ( Event ) of:
            QEventHide:
                Result := inherited EventFilter ( Sender , Event )
                {as of r46623 (issue #26893) we use QObject_deleteLater
         instead of QWidget_destroy.
         QMDIArea does not respond after that, so we must activate next mdichild
         according to mdi standards.Looks like Qt4 bug.}
                if not Application . Terminated and IsMDIChild then:
                    if Assigned ( MDIChildArea ) then:
                        if ( MDIChildArea . ActiveSubWindow = nil ) or ( MDIChildArea . ActiveSubWindow = Widget ) then:
                            if not QWidget_isVisibleTo ( Widget , MDIChildArea . Widget ) then:
                                QMdiArea_activatePreviousSubWindow ( QMDIAreaH ( MDIChildArea . Widget ) )
            {$IFDEF QTSCROLLABLEFORMS}
            QEventMouseMove:
                // issue #29159
                if ( Self is TQtHintWindow ) or ( IsMdiChild or ( Assigned ( LCLObject ) and ( csDesigning in LCLObject . ComponentState ) ) ) then:
                    Result := inherited EventFilter ( Sender , Event )
                else:
                    Result := False
            {$ENDIF}
            QEventMouseButtonPress , QEventMouseButtonRelease , QEventMouseButtonDblClick:
                if IsMdiChild then:
                    if QMouseEvent_y ( QMouseEventH ( Event ) ) <= GetPixelMetric ( QStylePM_TitleBarHeight , nil , Widget ) then:
                        QEvent_ignore ( Event )
                    else:
                        Result := SlotMouse ( Sender , Event )
                else:
                    Result := SlotMouse ( Sender , Event )
            QEventWindowUnblocked:
                Blocked := False
            QEventWindowBlocked:
                Blocked := True
            QEventWindowActivate:
                if not IsMDIChild then:
                    {$IFDEF MSWINDOWS}
                    // issues #26463, #29744, must restore app if we activate non modal window from taskbar
                    if ( Application . ModalLevel > 0 ) and ( QApplication_activeModalWidget <> nil ) and QWidget_isMinimized ( QApplication_activeModalWidget ) then:
                        W := QApplication_activeModalWidget
                        // back to tray
                        BeginUpdate
                        ShowMinimized
                        EndUpdate
                        AState := QWidget_windowState ( W )
                        AState := AState and not QtWindowMinimized
                        QWidget_setWindowState ( W , AState )
                    else:
                        {$ENDIF}
                        SlotActivateWindow ( True )
            QEventWindowDeactivate:
                if not IsMDIChild then:
                    SlotActivateWindow ( False )
            QEventShowToParent:;
            // do nothing for TQtMainWindow, but leave it unhandled
            QEventWindowStateChange:
                if IsMDIChild then:
                    //do not process QEventWindowStateChange for MDI children !
                    //we are doing that job in MDIChildWindowStateChanged slot.
                    exit

                CanSendEvent := True
                AAppMinimize := False
                {$IFDEF HASX11}
                // for X11 we must ask state of each modified window.
                AState := getWindowState

                IsMinimizeEvent := AState and QtWindowMinimized <> 0
                if IsMinimizeEvent then:
                    CanSendEvent := IsCurrentDesktop ( Widget )
                    QtWidgetSet . FMinimizedByPager := not CanSendEvent
                    if IsMainForm and QtWidgetSet . FMinimizedByPager then:
                        QtWidgetSet . HideAllHints
                {$ENDIF}
                if IsMainForm and CanSendEvent then:
                    {$IFNDEF HASX11}
                    AState := getWindowState
                    {$ENDIF}
                    AStateEvent := QWindowStateChangeEventH ( Event )
                    AOldState := QWindowStateChangeEvent_oldState ( AStateEvent )
                    if AState and QtWindowMinimized <> 0 then:
                        {$IFDEF MSWINDOWS}
                        for i := 0 to Screen . CustomFormZOrderCount - 1 do:
                            AForm := Screen . CustomFormsZOrdered [ i ]
                            // (AForm.FormStyle in [fsStayOnTop, fsSystemStayOnTop]) and
                            if ( AForm <> Application . MainForm ) and AForm . HandleAllocated and AForm . Visible then:
                                W := TQtWidget ( AForm . Handle ) . Widget
                                if not QWidget_isMinimized ( W ) then:
                                    TQtWidget ( AForm . Handle ) . BeginUpdate
                                    try:
                                        QWidget_showMinimized ( W )
                                    finally:
                                        TQtWidget ( AForm . Handle ) . EndUpdate
                        {$ENDIF}
                        AAppMinimize := True
                    else if ( AOldState and QtWindowMinimized <> 0 ) or ( AOldState and QtWindowMaximized <> 0 ) or ( AOldState and QtWindowFullScreen <> 0 ) then:
                        {$IFDEF MSWINDOWS}
                        for i := 0 to Screen . CustomFormZOrderCount - 1 do:
                            AForm := Screen . CustomFormsZOrdered [ i ]
                            // (AForm.FormStyle in [fsStayOnTop, fsSystemStayOnTop]) and
                            if ( AForm <> Application . MainForm ) and AForm . HandleAllocated and AForm . Visible then:
                                W := TQtWidget ( AForm . Handle ) . Widget
                                if QWidget_isMinimized ( W ) then:
                                    TQtWidget ( AForm . Handle ) . BeginUpdate
                                    try:
                                        QWidget_showNormal ( W )
                                    finally:
                                        TQtWidget ( AForm . Handle ) . EndUpdate
                        Application . IntfAppRestore
                        {$ELSE}

                        {$IFDEF HASX11}
                        // do not activate lazarus app if it wasn't active during
                        // pager switch !
                        if ( AOldState and QtWindowMinimized <> 0 ) and QtWidgetSet . FMinimizedByPager then:
                            QtWidgetSet . FMinimizedByPager := False
                            QtWidgetSet . RestoreAllHints
                        else:
                            {$ENDIF}
                            Application . IntfAppRestore
                        {$ENDIF}
                if CanSendEvent and not IsFrameWindow then:
                    {$IFDEF MSWINDOWS}
                    AForm := TCustomForm ( LCLObject )
                    if ( fsModal in AForm . FormState ) then:
                        AOldState := QWindowStateChangeEvent_oldState ( QWindowStateChangeEventH ( Event ) )
                        AState := GetWindowState
                        SlotWindowStateChange
                        if ( AState and QtWindowMinimized = QtWindowMinimized ) and ( AOldState and QtWindowMinimized = 0 ) then:
                            Application . Minimize
                        else if ( AOldState and QtWindowMinimized = QtWindowMinimized ) and ( AState and QtWindowMinimized = 0 ) then:
                            Application . Restore
                    else if ( AForm . FormStyle in [ fsStayOnTop , fsSystemStayOnTop ] ) and InUpdate then:
                        // do not trigger LCL
                    else:
                        {$ENDIF}
                        SlotWindowStateChange
                if AAppMinimize then:
                    Application . IntfAppMinimize
            QEventDrop , QEventDragMove , QEventDragEnter:
                Result := getAcceptDropFiles
                if ( Result ) and ( QEvent_type ( Event ) = QEventDrop ) then:
                    Result := slotDropFiles ( Sender , Event )
            QEventResize:
                // issue #34698
                {$ifdef darwin}
                if ( QResizeEvent_oldSize ( QResizeEventH ( Event ) ) ^ . cx = - 1 ) and ( QResizeEvent_oldSize ( QResizeEventH ( Event ) ) ^ . cy = - 1 ) then:
                    include ( FWidgetState , qtwsForceSendMove )
                {$endif}
                {$IFDEF QTSCROLLABLEFORMS}
                if not Assigned ( ScrollArea ) then:
                    {$ENDIF}
                    Result := inherited EventFilter ( Sender , Event )
            QEventPaint:
                {do not send paint or resize event to LCL if we are pure TCustomForm,
         CWEvent or ScrollArea.EventFilter will process it.
         So call SlotPaint only if we are eg TQtHintWindow.}
                if ( FCentralWidget = nil ) or ( FCentralWidget = Widget ) then:
                    Result := inherited EventFilter ( Sender , Event )
            else:
                Result := inherited EventFilter ( Sender , Event )
    finally:
        EndEventProcessing

procedure TQtMainWindow . MDIChildWindowStateChanged ( AOldState : QtWindowStates ; ANewState : QtWindowStates ); cdecl:
    var
        AOld , ANew : QtWindowStates
        Arr : TPtrIntArray
        i : Integer
        W : QMDISubWindowH
        B : Boolean
        FoundWin : Boolean
    // check if state is same without active flag, in that case don't inform lcl.
    AOld := AOldState and not QtWindowActive
    ANew := ANewState and not QtWindowActive
    if AOld = ANew then:
        exit

    {inform LCL about change}
    SlotWindowStateChange

    if ( AOldState and QtWindowMinimized <> 0 ) and ( ANewState and QtWindowMinimized = 0 ) and ( ANewState and QtWindowMaximized = 0 ) and LCLObject . ClientRectNeedsInterfaceUpdate then:
        LCLObject . DoAdjustClientRectChange ( True )

    {activate next mdi in chain if we are minimized}
    if Assigned ( MDIChildArea ) and ( ANewState and QtWindowMinimized = QtWindowMinimized ) and ( ANewState and QtWindowActive = QtWindowActive ) then:
        QMdiArea_subWindowList ( QMdiAreaH ( MDIChildArea . Widget ) , @ Arr )
        // activate only if MDIChild is not minimized !
        // we are using *history activation order*,
        // so we must take into account index of
        // current minimized win.
        B := False
        FoundWin := False
        for i := High ( Arr ) downto 0 do:
            W := QMdiSubWindowH ( Arr [ i ] )
            AOld := QWidget_windowState ( W )
            B := W = Widget
            if B and ( W <> Widget ) and ( AOld and QtWindowMinimized = 0 ) then:
                FoundWin := True
                MDIChildArea . ActivateSubWindow ( W )
                break
        // not found lower index window, search for higher one
        if not FoundWin then:
            for i := High ( Arr ) downto 0 do:
                W := QMdiSubWindowH ( Arr [ i ] )
                AOld := QWidget_windowState ( W )
                if ( W <> Widget ) and ( AOld and QtWindowMinimized = 0 ) then:
                    MDIChildArea . ActivateSubWindow ( W )
                    break

function TQtMainWindow . IsMdiChild : Boolean:
    Result := ( LCLObject <> nil ) and not IsFrameWindow and not ( csDesigning in LCLObject . ComponentState ) and ( TCustomForm ( LCLObject ) . FormStyle = fsMDIChild ) and not IsFormDesign ( LCLObject )

function TQtMainWindow . IsModal : Boolean:
    Result := QWidget_isModal ( Widget )

function TQtMainWindow . MdiChildCount : integer:
    var
        Arr : TPtrIntArray
        Area : QMdiAreaH
    Result := 0
    if IsMdiChild then:
        Area := QMdiSubWindow_mdiArea ( QMdiSubWindowH ( Widget ) )
    else:
        Area := QMDIAreaH ( MDIAreaHandle . Widget )
    if Area <> nil then:
        QMdiArea_subWindowList ( Area , @ Arr )
        Result := High ( Arr )

procedure TQtMainWindow . OffsetMousePos ( APoint : PQtPoint ):
    if not IsMdiChild then:
        inherited OffsetMousePos ( APoint )

procedure TQtMainWindow . setAcceptDropFiles ( AValue : Boolean ):
    QWidget_setAcceptDrops ( Widget , AValue )

procedure TQtMainWindow . setColor ( const Value : PQColor ):
    var
        p : QPaletteH
    inherited setColor ( Value )
    if Assigned ( MDIAreaHandle ) and Assigned ( FCentralWidget ) then:
        p := QWidget_palette ( FCentralWidget )
        if p <> nil then:
            QMdiArea_setBackground ( QMdiAreaH ( MdiAreaHandle . Widget ) , QPalette_background ( P ) )

procedure TQtMainWindow . setFocusPolicy ( const APolicy : QtFocusPolicy ):
    {$IFDEF QTSCROLLABLEFORMS}
    if Assigned ( ScrollArea ) then:
        ScrollArea . setFocusPolicy ( APolicy )
    else:
        inherited setFocusPolicy ( APolicy )
    {$ELSE}
    inherited setFocusPolicy ( APolicy )
    {$ENDIF}

procedure TQtMainWindow . SlotActivateWindow ( vActivate : Boolean ); cdecl:
    var
        Msg : TLMActivate
        FIsActivated : Boolean
    {$ifdef VerboseQt}
    WriteLn ( 'TQtWidget.SlotActivateWindow Name' , LCLObject . Name , ' vActivate: ' , dbgs ( vActivate ) )
    {$endif}

    if IsFrameWindow then:
        exit

    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )

    FIsActivated := TCustomForm ( LCLObject ) . Active
    {do not send activate if form is already activated,
   also do not send activate if TCustomForm.Parent is assigned
   since it's form embedded into another control or form}
    if ( vActivate = FIsActivated ) or ( LCLObject . Parent <> nil ) then:
        exit

    Msg . Msg := LM_ACTIVATE
    if vActivate then:
        Msg . Active := WA_ACTIVE
    else:
        Msg . Active := WA_INACTIVE
    Msg . ActiveWindow := LCLObject . Handle

    DeliverMessage ( Msg )

{------------------------------------------------------------------------------
  Function: TQtMainWindow.SlotWindowStateChange
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtMainWindow . slotWindowStateChange; cdecl:
    var
        Msg : TLMSize
    {$ifdef VerboseQt}
    WriteLn ( 'TQtMainWindow.SlotWindowStateChange' )
    {$endif}

    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )

    Msg . Msg := LM_SIZE
    Msg . SizeType := SIZE_RESTORED

    if getWindowState and QtWindowMinimized <> 0 then:
        Msg . SizeType := SIZE_MINIMIZED
    else if ( getWindowState and QtWindowFullScreen <> 0 ) then:
        Msg . SizeType := SIZE_FULLSCREEN
    else if ( getWindowState and QtWindowMaximized <> 0 ) then:
        Msg . SizeType := SIZE_MAXIMIZED

    Msg . SizeType := Msg . SizeType or Size_SourceIsInterface

    {Mdichild sends size of minimized title, and that's bad, after restore client
   rect is mismatched and provokes OnResize events.We are sending
   to the LCL Width and Height of LCLObject so resize event won't trigger.
   issue #27518}
    if IsMDIChild and Assigned ( LCLObject ) and ( getWindowState and QtWindowMinimized <> 0 ) then:
        Msg . Width := Word ( LCLObject . Width )
        Msg . Height := Word ( LCLObject . Height )
    else:
        Msg . Width := Word ( getWidth )
        Msg . Height := Word ( getHeight )
    dec ( Msg . Height , GetClientRectFix . cy )
    DeliverMessage ( Msg )

procedure TQtMainWindow . setShowInTaskBar ( AValue : Boolean ):
    FShowOnTaskBar := AValue
    {$IFNDEF HASX11}
    if not QWidget_isModal ( Widget ) then:
        UpdateParent
    {$ENDIF}

procedure TQtMainWindow . setRealPopupParent ( NewParent : QWidgetH ):
    FPopupParent := NewParent
    UpdateParent

function TQtMainWindow . WinIDNeeded : boolean:
    Result := False
    {$IFDEF HASX11}
    if Assigned ( LCLObject ) and not IsFormDesign ( LCLObject ) and not IsMdiChild and ( LCLObject . Parent = nil ) and not testAttribute ( QtWA_Mapped ) and QWidget_isTopLevel ( Widget ) then:
        Result := True
    {$ENDIF}

procedure TQtMainWindow . AttachEvents:
    inherited AttachEvents
    {$IFDEF QTSCROLLABLEFORMS}
    FCWEventHook := nil
    {$ENDIF}
    if ( FCentralWidget <> nil ) {$IFDEF QTSCROLLABLEFORMS} and not Assigned ( ScrollArea ) {$ENDIF} then:
        FCWEventHook := QObject_hook_create ( FCentralWidget )
        QObject_hook_hook_events ( FCWEventHook , @ CWEventFilter )
    if IsMDIChild then:
        FMDIStateHook := QMdiSubWindow_hook_create ( Widget )
        QMdiSubWindow_hook_hook_windowStateChanged ( FMDIStateHook , @ MDIChildWindowStateChanged )

procedure TQtMainWindow . DetachEvents:
    if FCWEventHook <> nil then:
        QObject_hook_destroy ( FCWEventHook )
        FCWEventHook := nil

    if FMDIStateHook <> nil then:
        QMdiSubWindow_hook_destroy ( FMDIStateHook )
        FMDIStateHook := nil

    inherited DetachEvents

function TQtMainWindow . CWEventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    var
        R : TRect
        R2 : TRect
        i : Integer
    Result := False

    if LCLObject <> nil then:
        case QEvent_type ( Event ) of:
            QEventPaint:
                Result := inherited EventFilter ( Sender , Event )
            QEventResize:
                {mdi area part begins}
                if MdiAreaHandle <> nil then:
                    {first must get contents rect - all except main menu}
                    QWidget_contentsRect ( FCentralWidget , @ R )
                    {TODO: find better way to find out which controls are top,left,right & bottom aligned ...}
                    for i := 0 to LCLObject . ControlCount - 1 do:
                        if ( LCLObject . Controls [ i ] is TWinControl ) and ( TWinControl ( LCLObject . Controls [ i ] ) . Align in [ alTop , alLeft , alRight , alBottom ] ) then:
                            R2 := TWinControl ( LCLObject . Controls [ i ] ) . BoundsRect
                            case TWinControl ( LCLObject . Controls [ i ] ) . Align of:
                                alLeft:
                                    R . Left := R . Left + ( R2 . Right - R2 . Left )
                                alTop:
                                    R . Top := R . Top + ( R2 . Bottom - R2 . Top )
                                alRight:
                                    R . Right := R . Right - ( R2 . Right - R2 . Left )
                                alBottom:
                                    R . Bottom := R . Bottom - ( R2 . Bottom - R2 . Top )
                    {components loop}
                    QWidget_setGeometry ( MDIAreaHandle . Widget , @ R )
                {mdi area part end}

{ TQtStaticText }

function TQtStaticText . GetWordWrap : Boolean:
    Result := QLabel_wordWrap ( QLabelH ( Widget ) )

procedure TQtStaticText . SetWordWrap ( AValue : Boolean ):
    QLabel_setWordWrap ( QLabelH ( Widget ) , AValue )

function TQtStaticText . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    var
        Parent : QWidgetH
    // Creates the widget
    {$ifdef VerboseQt}
    WriteLn ( 'TQtStaticText.Create' )
    {$endif}
    FWidgetNeedFontColorInitialization := True
    if AParams . WndParent <> 0 then:
        Parent := TQtWidget ( AParams . WndParent ) . GetContainerWidget
    else:
        Parent := nil
    Result := QLabel_create ( Parent )

function TQtStaticText . CanPaintBackground : Boolean:
    Result := CanSendLCLMessage and getEnabled and ( LCLObject . Color <> clBtnFace ) and ( LCLObject . Color <> clBackground )

{------------------------------------------------------------------------------
  Function: TQtStaticText.SetText
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtStaticText . SetText ( const W : WideString ):
    var
        AmpersandPos : Integer
        LocalW : WideString
    LocalW := W
    if TCustomStaticText ( LCLObject ) . ShowAccelChar then:
        // replace '&' by underline
        AmpersandPos := Pos ( '&' , W )
        if AmpersandPos > 0 then:
            LocalW := Copy ( W , 1 , AmpersandPos - 1 ) + '<u>'
            if AmpersandPos < Length ( W ) then:
                LocalW := LocalW + W [ AmpersandPos + 1 ]
            LocalW := LocalW + '</u>' + Copy ( W , AmpersandPos + 2 , Length ( W ) )
    QLabel_setText ( QLabelH ( Widget ) , @ LocalW )

procedure TQtStaticText . setAlignment ( const AAlignment : QtAlignment ):
    QLabel_setAlignment ( QLabelH ( Widget ) , AAlignment )

{------------------------------------------------------------------------------
  Function: TQtStaticText.Text
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
function TQtStaticText . getText : WideString:
    QLabel_text ( QLabelH ( Widget ) , @ Result )

{ TQtCheckBox }

function TQtCheckBox . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    var
        Parent : QWidgetH
    // Creates the widget
    {$ifdef VerboseQt}
    WriteLn ( 'TQtCheckBox.Create' )
    {$endif}
    TextColorRole := QPaletteWindowText
    FWidgetNeedFontColorInitialization := True
    if AParams . WndParent <> 0 then:
        Parent := TQtWidget ( AParams . WndParent ) . GetContainerWidget
    else:
        Parent := nil

    Result := QCheckBox_create ( Parent )

{------------------------------------------------------------------------------
  Function: TQtCheckBox.CheckState
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
function TQtCheckBox . CheckState : QtCheckState:
    Result := QCheckBox_checkState ( QCheckBoxH ( Widget ) )

{------------------------------------------------------------------------------
  Function: TQtCheckBox.setCheckState
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtCheckBox . setCheckState ( state : QtCheckState ):
    QCheckBox_setCheckState ( QCheckBoxH ( Widget ) , state )

procedure TQtCheckBox . setTriState ( AAllowGrayed : Boolean ):
    QCheckBox_setTristate ( QCheckBoxH ( Widget ) , AAllowGrayed )

procedure TQtCheckBox . AttachEvents:
    inherited AttachEvents
    FStateChangedHook := QCheckBox_hook_create ( Widget )
    QCheckBox_hook_hook_stateChanged ( FStateChangedHook , @ SignalStateChanged )

procedure TQtCheckBox . DetachEvents:
    if FStateChangedHook <> nil then:
        QCheckBox_hook_destroy ( FStateChangedHook )
        FStateChangedHook := nil
    inherited DetachEvents

{------------------------------------------------------------------------------
  Function: TQtCheckBox.signalStateChanged
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtCheckBox . signalStateChanged ( p1 : Integer ); cdecl:
    var
        Msg : TLMessage
    if not InUpdate then:
        FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
        Msg . Msg := LM_CHANGED
        DeliverMessage ( Msg )

{ TQtRadioButton }

function TQtRadioButton . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    var
        Parent : QWidgetH
    // Creates the widget
    {$ifdef VerboseQt}
    WriteLn ( 'TQtRadioButton.Create' )
    {$endif}
    TextColorRole := QPaletteWindowText
    FWidgetNeedFontColorInitialization := True
    if AParams . WndParent <> 0 then:
        Parent := TQtWidget ( AParams . WndParent ) . GetContainerWidget
    else:
        Parent := nil
    Result := QRadioButton_create ( Parent )
    // hide widget by default
    QWidget_hide ( Result )

procedure TQtRadioButton . AttachEvents:
    inherited AttachEvents
    FToggledHook := QAbstractButton_hook_create ( Widget )
    QAbstractButton_hook_hook_toggled ( FToggledHook , @ SignalToggled )

procedure TQtRadioButton . DetachEvents:
    if FToggledHook <> nil then:
        QAbstractButton_hook_destroy ( FToggledHook )
        FToggledHook := nil
    inherited DetachEvents

procedure TQtRadioButton . SignalToggled ( Checked : Boolean ); cdecl:
    var
        Msg : TLMessage
    if not InUpdate then:
        FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
        Msg . Msg := LM_CHANGED
        DeliverMessage ( Msg )

function TQtRadioButton . EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    Result := inherited EventFilter ( Sender , Event )
    if ( LCLObject <> nil ) and ( ( QEvent_type ( Event ) in [ QEventMouseButtonPress , QEventMouseButtonRelease ] ) or ( ( QEvent_type ( Event ) in [ QEventKeyPress , QEventKeyRelease ] ) and ( QKeyEvent_key ( QKeyEventH ( Event ) ) = QtKey_Space ) and isChecked ) ) then:
        Result := False

{ TQtGroupBox }

procedure TQtGroupBox . setLayoutThemeMargins ( ALayout : QLayoutH ; AWidget : QWidgetH ):
    var
        LeftMargin : Integer
        TopMargin : Integer
        RightMargin : Integer
        BottomMargin : Integer
        AOption : QStyleOptionGroupBoxH
        AContentsRect , AWidgetRect , ALabelRect : TRect
        ATitle : WideString
    if ALayout = nil then:
        exit
    QWidget_getContentsMargins ( AWidget , @ LeftMargin , @ TopMargin , @ RightMargin , @ BottomMargin )

    if ( getText = '' ) then:
        TopMargin := BottomMargin
    else:
        ATitle := getText
        AOption := QStyleOptionGroupBox_create ( )
        try:
            QStyleOption_initFrom ( AOption , AWidget )
            QStyleOptionGroupBox_setText ( AOption , @ ATitle )
            QWidget_rect ( AWidget , @ AWidgetRect )
            AContentsRect := AWidgetRect
            ALabelRect := AWidgetRect
            QStyle_subControlRect ( QApplication_style ( ) , @ AContentsRect , QStyleCC_GroupBox , AOption , QStyleSC_GroupBoxContents , AWidget )
            QStyle_subControlRect ( QApplication_style ( ) , @ ALabelRect , QStyleCC_GroupBox , AOption , QStyleSC_GroupBoxLabel , AWidget )
            if ( ALabelRect . Bottom > 0 ) and ( ALabelRect . Bottom < TopMargin ) then:
                TopMargin := ALabelRect . Bottom
            if AContentsRect . Left > 0 then:
                LeftMargin := AContentsRect . Left
            if AWidgetRect . Right - AContentsRect . Right > 0 then:
                RightMargin := AWidgetRect . Right - AContentsRect . Right
            BottomMargin := AWidgetRect . Bottom - AContentsRect . Bottom
            if BottomMargin < 0 then:
                BottomMargin := 0
            {Fusion adds extra decorative bottom padding. Move content 2 px down
       and clamp bottom to 0 so the visible gap at bottom disappears.}
            if SameText ( QtWidgetSet . StyleName , 'fusion' ) then:
                BottomMargin := 0
                Inc ( TopMargin , 2 )
        finally:
            QStyleOptionGroupBox_destroy ( AOption )

    QLayout_setContentsMargins ( ALayout , LeftMargin , TopMargin , RightMargin , BottomMargin )
    QLayout_setSpacing ( ALayout , 0 )
    QLayout_invalidate ( ALayout )
    QLayout_activate ( ALayout )

    if LCLObject <> nil then:
        LCLObject . InvalidateClientRectCache ( True )

    if ( LCLObject <> nil ) and not ( caspComputingBounds in LCLObject . AutoSizePhases ) then:
        {$IFDEF VerboseQtResize}
        DebugLn ( 'TQtGroupBox.setLayoutThemeMargins: ' , dbgsName ( LCLObject ) , ' casp: ' , dbgs ( caspComputingBounds in LCLObject . AutoSizePhases ) , ' mapped ' , dbgs ( testAttribute ( QtWA_Mapped ) ) )
        {$ENDIF}
        LCLObject . DoAdjustClientRectChange ( False )

function TQtGroupBox . GetCheckBoxVisible : boolean:
    Result := QGroupBox_isCheckable ( QGroupBoxH ( Widget ) )

function TQtGroupBox . GetCheckBoxState : boolean:
    Result := CheckBoxVisible and QGroupBox_isChecked ( QGroupBoxH ( Widget ) )

procedure TQtGroupBox . SetCheckBoxState ( AValue : boolean ):
    if CheckBoxVisible then:
        QGroupBox_setChecked ( QGroupBoxH ( Widget ) , AValue )

procedure TQtGroupBox . SetCheckBoxVisible ( AValue : boolean ):
    QGroupBox_setCheckable ( QGroupBoxH ( Widget ) , AValue )

function TQtGroupBox . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    var
        Layout : QBoxLayoutH
        Parent : QWidgetH
    // Creates the widget
    {$ifdef VerboseQt}
    WriteLn ( 'TQtGroupBox.Create ' )
    {$endif}
    FGroupBoxType := tgbtNormal
    FHasPaint := True
    if AParams . WndParent <> 0 then:
        Parent := TQtWidget ( AParams . WndParent ) . GetContainerWidget
    else:
        Parent := nil
    Result := QGroupBox_create ( Parent )
    FCentralWidget := QStackedWidget_create ( Result )
    QWidget_setMouseTracking ( FCentralWidget , True )
    {we set QtNoFocus by default, since we don't want
  FCentralWidget grabs focus on mouse click}
    QWidget_setFocusPolicy ( FCentralWidget , QtNoFocus )
    QWidget_setContentsMargins ( FCentralWidget , 0 , 0 , 0 , 0 )

    Layout := QVBoxLayout_create ( Result )
    QLayout_addWidget ( Layout , FCentralWidget )
    QLayout_setSpacing ( Layout , 0 )
    QWidget_setLayout ( Result , QLayoutH ( Layout ) )
    QWidget_setAttribute ( Result , QtWA_LayoutOnEntireRect , True )

procedure TQtGroupBox . AttachEvents:
    inherited AttachEvents
    if FCentralWidget <> nil then:
        FCWEventHook := QObject_hook_create ( FCentralWidget )
        QObject_hook_hook_events ( FCWEventHook , @ EventFilter )

procedure TQtGroupBox . DetachEvents:
    if FCWEventHook <> nil then:
        QObject_hook_destroy ( FCWEventHook )
        FCWEventHook := nil
    inherited DetachEvents

function TQtGroupBox . CanPaintBackground : Boolean:
    Result := CanSendLCLMessage and getEnabled and ( LCLObject . Color <> clDefault )

function TQtGroupBox . EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    var
        ResizeEvent : QResizeEventH
        NewSize , OldSize : TSize
    Result := False
    QEvent_accept ( Event )
    if LCLObject = nil then:
        exit

    if ( Sender = FCentralWidget ) then:
        case QEvent_type ( Event ) of:
            QEventPaint:
                Result := inherited EventFilter ( Sender , Event )
        exit
    {For possible problems with Mouse events check issue #29572 and #32186}
    case QEvent_type ( Event ) of:
        QEventPaint:
            Result := False
            // paint complete background, like gtk2 does
            if CanPaintBackground then:
                SlotPaintBg ( Sender , Event )
            // issue #28155, we are painting our FCentralWidget, not QGroupBox
            // Result := inherited EventFilter(Sender, Event);
        QEventFontChange:
            Result := inherited EventFilter ( Sender , Event )
            setLayoutThemeMargins ( QWidget_layout ( Widget ) , Widget )
        QEventStyleChange:
            setLayoutThemeMargins ( QWidget_layout ( Widget ) , Widget )
        QEventContentsRectChange:
            if testAttribute ( QtWA_Mapped ) then:
                Result := inherited EventFilter ( Sender , Event )
        QEventShow:
            {$IFDEF VerboseQtResize}
            DebugLn ( 'TQtGroupBox.QEventShow: ' , dbgsName ( LCLObject ) , ' casp=' , dbgs ( caspComputingBounds in LCLObject . AutoSizePhases ) , ' mapped=' , dbgs ( testAttribute ( QtWA_Mapped ) ) )
            {$ENDIF}
            LCLObject . DoAdjustClientRectChange ( False )
            SlotShow ( True )
            {send dummy LM_SIZE to LCL}
            if ( FGroupBoxType <> tgbtNormal ) and LCLObject . ClientRectNeedsInterfaceUpdate then:
                OldSize . cx := LCLObject . Height
                OldSize . cy := LCLObject . Width
                NewSize := OldSize
                inc ( OldSize . cx )
                inc ( OldSize . cy )
                ResizeEvent := QResizeEvent_create ( @ NewSize , @ OldSize )
                QCoreApplication_postEvent ( Widget , ResizeEvent , - 1 )
        else:
            Result := inherited EventFilter ( Sender , Event )

function TQtGroupBox . getClientBounds : TRect:
    var
        R , R1 : TRect
        L : Integer
        T : Integer
        aRight : Integer
        B : Integer
    QWidget_contentsRect ( Widget , @ R )
    if Assigned ( FCentralWidget ) then:
        QWidget_rect ( FCentralWidget , @ R1 )
    else:
        R1 := Rect ( 0 , 0 , 0 , 0 )
    Result := R
    Types . OffsetRect ( Result , - Result . Left , - Result . Top )
    {$IFNDEF HASX11}
    if testAttribute ( QtWA_Mapped ) and QWidget_testAttribute ( FCentralWidget , QtWA_Mapped ) then:
        QWidget_rect ( FCentralWidget , @ Result )
    else:
        {$ENDIF}
        begin:
            if Assigned ( FCentralWidget ) and not IsRectEmpty ( R1 ) then:
                R := R1
                R1 . Left := 0
                R1 . Top := 0
                R1 . Right := R1 . Right - R . Left
                R1 . Bottom := R1 . Bottom - R . Top
                QWidget_getContentsMargins ( Widget , @ L , @ T , @ aRight , @ B )
                Result := R1
                {$IFDEF VerboseQtResize}
                DebugLn ( '>>>>>>>>>>> TQtGroupBox.getClientBounds(' , dbgsName ( LCLObject ) , ') setting clientBounds was ' , dbgs ( R ) , ' changed to ' , dbgs ( R1 ) , ' from result ' , dbgs ( Result ) )
                DebugLn ( ' MARGINS ARE ' , Format ( 'l %d t %d r %d b %d' , [ L , T , ARight , B ] ) )
                {$ENDIF}
                exit
    {$IFDEF VerboseQtResize}
    DebugLn ( 'TQtGroupBox.getClientBounds(' , dbgsName ( LCLObject ) , ') R=' , dbgs ( R ) , ' Result=' , dbgs ( Result ) , ' CENTRALWIDGET=' , dbgs ( R1 ) , ' mapped ' , dbgs ( testAttribute ( QtWA_Mapped ) ) )
    {$ENDIF}

function TQtGroupBox . getText : WideString:
    QGroupBox_title ( QGroupBoxH ( Widget ) , @ Result )

procedure TQtGroupBox . preferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    var
        AFontH : Integer
        AFontMetrics : QFontMetricsH
    AFontMetrics := QFontMetrics_Create ( QWidget_font ( Widget ) )
    try:
        AFontH := QFontMetrics_height ( AFontMetrics )
    finally:
        QFontMetrics_Destroy ( AFontMetrics )
    PreferredWidth := 0
    PreferredHeight := AFontH + 2

procedure TQtGroupBox . setText ( const W : WideString ):
    QGroupBox_setTitle ( QGroupBoxH ( Widget ) , @ W )
    setLayoutThemeMargins ( QWidget_Layout ( Widget ) , Widget )

procedure TQtGroupBox . setFocusPolicy ( const APolicy : QtFocusPolicy ):
    if Assigned ( LCLObject ) and not LCLObject . TabStop then:
        inherited setFocusPolicy ( QtNoFocus )
    else:
        inherited setFocusPolicy ( APolicy )

procedure TQtGroupBox . Update ( ARect : PRect ):
    var
        P : TPoint
        R : TRect
    if Assigned ( FCentralWidget ) then:
        if ARect <> nil then:
            P := getClientOffset
            R := ARect ^
            Types . OffsetRect ( R , - P . X , - P . Y )
            QWidget_update ( FCentralWidget , @ R )
        else:
            QWidget_update ( FCentralWidget )
    else:
        inherited Update ( ARect )

procedure TQtGroupBox . UpdateRegion ( ARgn : QRegionH ):
    var
        P : TPoint
    if Assigned ( FCentralWidget ) then:
        if ARgn <> nil then:
            P := getClientOffset
            QRegion_translate ( ARgn , - P . X , - P . Y )
            QWidget_update ( FCentralWidget , ARgn )
        else:
            QWidget_update ( FCentralWidget )
    else:
        inherited UpdateRegion ( ARgn )

procedure TQtGroupBox . Repaint ( ARect : PRect ):
    var
        P : TPoint
        R : TRect
    if Assigned ( FCentralWidget ) then:
        if ARect <> nil then:
            P := getClientOffset
            R := ARect ^
            Types . OffsetRect ( R , - P . X , - P . Y )
            QWidget_repaint ( FCentralWidget , @ R )
        else:
            QWidget_repaint ( FCentralWidget )
    else:
        inherited Repaint ( ARect )

{ TQtFrame }

function TQtFrame . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    var
        Parent : QWidgetH
    // Creates the widget
    {$ifdef VerboseQt}
    WriteLn ( 'TQtFrame.Create' )
    {$endif}
    FHasPaint := True
    if AParams . WndParent <> 0 then:
        Parent := TQtWidget ( AParams . WndParent ) . GetContainerWidget
    else:
        Parent := nil
    Result := QFrame_create ( Parent )

function TQtFrame . CanPaintBackground : Boolean:
    {getEnabled and}
    Result := CanSendLCLMessage and ( LCLObject . Color <> clBackground ) and ( LCLObject . Color <> clDefault )

procedure TQtFrame . SlotPaintBg ( Sender : QObjectH ; Event : QEventH ); cdecl:
    var
        Painter : QPainterH
        Brush : QBrushH
        Color : TQColor
        R : TRect
    if CanSendLCLMessage and ( LCLObject is TWinControl ) then:
        if LCLObject . Color = clDefault then:
            Color := Palette . DefaultColor
        else:
            ColorRefToTQColor ( ColorToRGB ( LCLObject . Color ) , Color )
        Painter := QPainter_create ( QWidget_to_QPaintDevice ( QWidgetH ( Sender ) ) )
        Brush := QBrush_create ( @ Color , QtSolidPattern )
        try:
            QPaintEvent_rect ( QPaintEventH ( Event ) , @ R )
            QPainter_fillRect ( Painter , @ R , Brush )
            if ( LCLObject is TCustomPanel ) and ( TCustomPanel ( LCLObject ) . BorderStyle <> bsNone ) then:
                q_DrawShadePanel ( Painter , PRect ( @ R ) , Palette . Handle , True , 2 )
            QPainter_end ( Painter )
        finally:
            QBrush_destroy ( Brush )
            QPainter_destroy ( Painter )

procedure TQtFrame . setFocusPolicy ( const APolicy : QtFocusPolicy ):
    if Assigned ( LCLObject ) and not LCLObject . TabStop then:
        inherited setFocusPolicy ( QtNoFocus )
    else:
        inherited setFocusPolicy ( APolicy )

{------------------------------------------------------------------------------
  Function: TQtFrame.setFrameStyle
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtFrame . setFrameStyle ( p1 : Integer ):
    QFrame_setFrameStyle ( QFrameH ( Widget ) , p1 )

{------------------------------------------------------------------------------
  Function: TQtFrame.setFrameShape
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtFrame . setFrameShape ( p1 : QFrameShape ):
    QFrame_setFrameShape ( QFrameH ( Widget ) , p1 )

{------------------------------------------------------------------------------
  Function: TQtFrame.setFrameShadow
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtFrame . setFrameShadow ( p1 : QFrameShadow ):
    QFrame_setFrameShadow ( QFrameH ( Widget ) , p1 )

{------------------------------------------------------------------------------
  Function: TQtArrow.CreateWidget
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
function TQtArrow . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    var
        Parent : QWidgetH
    // Creates the widget
    {$ifdef VerboseQt}
    WriteLn ( 'TQtArrow.Create' )
    {$endif}
    FHasPaint := True
    if AParams . WndParent <> 0 then:
        Parent := TQtWidget ( AParams . WndParent ) . GetContainerWidget
    else:
        Parent := nil
    Result := QFrame_create ( Parent )

function TQtAbstractSlider . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    var
        Parent : QWidgetH
    // Creates the widget
    {$ifdef VerboseQt}
    WriteLn ( 'TQtAbstractSlider.Create' )
    {$endif}

    FSliderPressed := False
    FSliderReleased := False

    if AParams . WndParent <> 0 then:
        Parent := TQtWidget ( AParams . WndParent ) . GetContainerWidget
    else:
        Parent := nil
    Result := QAbstractSlider_create ( Parent )

procedure TQtAbstractSlider . AttachEvents:
    inherited AttachEvents
    FRangeChangedHook := QAbstractSlider_hook_create ( Widget )
    FSliderMovedHook := QAbstractSlider_hook_create ( Widget )
    FSliderPressedHook := QAbstractSlider_hook_create ( Widget )
    FSliderReleasedHook := QAbstractSlider_hook_create ( Widget )
    FValueChangedHook := QAbstractSlider_hook_create ( Widget )
    FActionTriggeredHook := QAbstractSlider_hook_create ( Widget )

procedure TQtAbstractSlider . DetachEvents:
    if FRangeChangedHook <> nil then:
        QAbstractSlider_hook_destroy ( FRangeChangedHook )
        FRangeChangedHook := nil
    if FSliderMovedHook <> nil then:
        QAbstractSlider_hook_destroy ( FSliderMovedHook )
        FSliderMovedHook := nil
    if FSliderPressedHook <> nil then:
        QAbstractSlider_hook_destroy ( FSliderPressedHook )
        FSliderPressedHook := nil
    if FSliderReleasedHook <> nil then:
        QAbstractSlider_hook_destroy ( FSliderReleasedHook )
        FSliderReleasedHook := nil
    if FValueChangedHook <> nil then:
        QAbstractSlider_hook_destroy ( FValueChangedHook )
        FValueChangedHook := nil
    if FActionTriggeredHook <> nil then:
        QAbstractSlider_hook_destroy ( FActionTriggeredHook )
        FActionTriggeredHook := nil
    inherited DetachEvents

function TQtAbstractSlider . getValue : Integer:
    Result := QAbstractSlider_value ( QAbstractSliderH ( Widget ) )

function TQtAbstractSlider . getPageStep : Integer:
    Result := QAbstractSlider_pageStep ( QAbstractSliderH ( Widget ) )

function TQtAbstractSlider . getMin : Integer:
    Result := QAbstractSlider_minimum ( QAbstractSliderH ( Widget ) )

function TQtAbstractSlider . getMax : Integer:
    Result := QAbstractSlider_maximum ( QAbstractSliderH ( Widget ) )

function TQtAbstractSlider . getSingleStep : Integer:
    Result := QAbstractSlider_singleStep ( QAbstractSliderH ( Widget ) )

function TQtAbstractSlider . getSliderDown : Boolean:
    Result := QAbstractSlider_isSliderDown ( QAbstractSliderH ( Widget ) )

function TQtAbstractSlider . getSliderPosition : Integer:
    Result := QAbstractSlider_sliderPosition ( QAbstractSliderH ( Widget ) )

function TQtAbstractSlider . getTracking : Boolean:
    Result := QAbstractSlider_hasTracking ( QAbstractSliderH ( Widget ) )

{------------------------------------------------------------------------------
  Function: TQtAbstractSlider.rangeChanged
  Params:  minimum,maximum: Integer
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtAbstractSlider . SlotRangeChanged ( minimum : Integer ; maximum : Integer ); cdecl:
    { TODO: find out what needs to be done on rangeChanged event
    Possibilities: repaint or recount pageSize() }
    {$ifdef VerboseQt}
    writeln ( 'TQtAbstractSlider.rangeChanged() to min=' , minimum , ' max=' , maximum )
    {$endif}

{------------------------------------------------------------------------------
  Function: TQtAbstractSlider.setInvertedAppereance
  Params:  p1: Boolean
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtAbstractSlider . setInvertedAppereance ( p1 : Boolean ):
    QAbstractSlider_setInvertedAppearance ( QAbstractSliderH ( Widget ) , p1 )

{------------------------------------------------------------------------------
  Function: TQtAbstractSlider.setInvertedControls
  Params:  p1: Boolean
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtAbstractSlider . setInvertedControls ( p1 : Boolean ):
    QAbstractSlider_setInvertedControls ( QAbstractSliderH ( Widget ) , p1 )

{------------------------------------------------------------------------------
  Function: TQtAbstractSlider.setMaximum
  Params:  p1: Integer
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtAbstractSlider . setMaximum ( p1 : Integer ):
    QAbstractSlider_setMaximum ( QAbstractSliderH ( Widget ) , p1 )

{------------------------------------------------------------------------------
  Function: TQtAbstractSlider.setMinimum
  Params:  p1: Integer
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtAbstractSlider . setMinimum ( p1 : Integer ):
    QAbstractSlider_setMinimum ( QAbstractSliderH ( Widget ) , p1 )

{------------------------------------------------------------------------------
  Function: TQtAbstractSlider.setOrientation
  Params:  p1: QtOrientation (QtHorizontal or QtVertical)
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtAbstractSlider . setOrientation ( p1 : QtOrientation ):
    QAbstractSlider_setOrientation ( QAbstractSliderH ( Widget ) , p1 )

{------------------------------------------------------------------------------
  Function: TQtAbstractSlider.setPageStep
  Params:  p1: Integer
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtAbstractSlider . setPageStep ( p1 : Integer ):
    QAbstractSlider_setPageStep ( QAbstractSliderH ( Widget ) , p1 )

{------------------------------------------------------------------------------
  Function: TQtAbstractSlider.setRange
  Params:  minimum,maximum: Integer
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtAbstractSlider . setRange ( minimum : Integer ; maximum : Integer ):
    QAbstractSlider_setRange ( QAbstractSliderH ( Widget ) , minimum , maximum )

{------------------------------------------------------------------------------
  Function: TQtAbstractSlider.setSingleStep
  Params:  p1: Integer
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtAbstractSlider . setSingleStep ( p1 : Integer ):
    QAbstractSlider_setSingleStep ( QAbstractSliderH ( Widget ) , p1 )

{------------------------------------------------------------------------------
  Function: TQtAbstractSlider.setSliderDown
  Params:  p1: Boolean
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtAbstractSlider . setSliderDown ( p1 : Boolean ):
    QAbstractSlider_setSliderDown ( QAbstractSliderH ( Widget ) , p1 )

{------------------------------------------------------------------------------
  Function: TQtAbstractSlider.setSliderPosition
  Params:  p1: Integer
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtAbstractSlider . setSliderPosition ( p1 : Integer ):
    QAbstractSlider_setSliderPosition ( QAbstractSliderH ( Widget ) , p1 )

{------------------------------------------------------------------------------
  Function: TQtAbstractSlider.setTracking
  Params:  p1: Boolean
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtAbstractSlider . setTracking ( p1 : Boolean ):
    QAbstractSlider_setTracking ( QAbstractSliderH ( Widget ) , p1 )

{-----------------------------------------------------------------------------
  Function: TQtAbstractSlider.setValue
  Params:  p1: Integer
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtAbstractSlider . setValue ( p1 : Integer ):
    QAbstractSlider_setValue ( QAbstractSliderH ( Widget ) , p1 )

procedure TQtAbstractSlider . SlotSliderMoved ( p1 : Integer ); cdecl:
    {$ifdef VerboseQt}
    writeln ( 'TQtAbstractSlider.sliderMoved() to pos=' , p1 )
    {$endif}

    // there's no need to deliver this message
    // since ValueChanged does it's job correct, also for tracking on/off
    // this signal must stay empty because of ttrackbar !

procedure TQtAbstractSlider . SlotSliderPressed; cdecl:
    {$ifdef VerboseQt}
    writeln ( 'TQtAbstractSlider.sliderPressed()' )
    {$endif}
    FSliderPressed := True
    FSliderReleased := False

procedure TQtAbstractSlider . SlotSliderReleased; cdecl:
    {$ifdef VerboseQt}
    writeln ( 'TQtAbstractSlider.sliderReleased()' )
    {$endif}
    FSliderPressed := False
    FSliderReleased := True

function TQtAbstractSlider . CanChangeFontColor : Boolean:
    Result := False

function TQtAbstractSlider . getInvertedAppereance : Boolean:
    Result := QAbstractSlider_invertedAppearance ( QAbstractSliderH ( Widget ) )

function TQtAbstractSlider . getInvertedControls : Boolean:
    Result := QAbstractSlider_invertedControls ( QAbstractSliderH ( Widget ) )

function TQtAbstractSlider . getOrientation : QtOrientation:
    Result := QAbstractSlider_orientation ( QAbstractSliderH ( Widget ) )

procedure TQtAbstractSlider . SlotValueChanged ( p1 : Integer ); cdecl:
    var
        LMScroll : TLMScroll
        b : Boolean
    {$ifdef VerboseQt}
    writeln ( 'TQtAbstractSlider.SlotValueChanged() to value ' , p1 , ' inUpdate ' , inUpdate , ' maxIs ' , getMax , ' FChildOfComplexWidget ' , FChildOfComplexWidget )
    {$endif}

    FillChar ( LMScroll {%H-} , SizeOf ( LMScroll ) , #0 )

    LMScroll . ScrollBar := PtrUInt ( Self )

    if QAbstractSlider_orientation ( QAbstractSliderH ( Widget ) ) = QtHorizontal then:
        LMScroll . Msg := LM_HSCROLL
    else:
        LMScroll . Msg := LM_VSCROLL

    LMScroll . Pos := p1
    if getTracking and getSliderDown then:
        LMScroll . ScrollCode := SB_THUMBTRACK
    else:
        LMScroll . ScrollCode := SB_THUMBPOSITION

    if not InUpdate then:
        DeliverMessage ( LMScroll )

    b := p1 = getMax

    if not InUpdate or ( getVisible and ( ( p1 = getMin ) or b ) ) then:
        if b and ( FChildOfComplexWidget = ccwAbstractScrollArea ) and not InUpdate and getVisible then:
            if p1 = getMin then:
                QAbstractSlider_triggerAction ( QAbstractSliderH ( Widget ) , QAbstractSliderSliderToMinimum )
            else:
                QAbstractSlider_triggerAction ( QAbstractSliderH ( Widget ) , QAbstractSliderSliderToMaximum )

procedure TQtAbstractSlider . SlotActionTriggered ( action : Integer ); cdecl:
    const
        SliderActions : Array [ 0 .. 7 ] of QAbstractSliderSliderAction = ( QAbstractSliderSliderNoAction , QAbstractSliderSliderSingleStepAdd , QAbstractSliderSliderSingleStepSub , QAbstractSliderSliderPageStepAdd , QAbstractSliderSliderPageStepSub , QAbstractSliderSliderToMinimum , QAbstractSliderSliderToMaximum , QAbstractSliderSliderMove )
    var
        LMScroll : TLMScroll
        SliderAction : QAbstractSliderSliderAction

    if InUpdate then:
        exit

    {$ifdef VerboseQt}
    writeln ( 'TQtAbstractSlider.SlotActionTriggered() action = ' , action , ' inUpdate ' , inUpdate )
    {$endif}

    FillChar ( LMScroll {%H-} , SizeOf ( LMScroll ) , #0 )

    LMScroll . ScrollBar := PtrUInt ( Self )

    if QAbstractSlider_orientation ( QAbstractSliderH ( Widget ) ) = QtHorizontal then:
        LMScroll . Msg := LM_HSCROLL
    else:
        LMScroll . Msg := LM_VSCROLL

    if SliderPressed then:
        LMScroll . Pos := getSliderPosition
    else:
        LMScroll . Pos := getValue

    SliderAction := SliderActions [ Action ]

    if not SliderPressed and not SliderReleased and ( SliderAction = QAbstractSliderSliderMove ) then:
        if LMScroll . Pos = getMin then:
            SliderAction := QAbstractSliderSliderToMinimum
        else if LMScroll . Pos = getMax then:
            SliderAction := QAbstractSliderSliderToMaximum

    case SliderAction of:
        QAbstractSliderSliderNoAction:
            exit
            // issue #41566
            // this is called from mouse release while qt still thinks that
            // slider is pressed, we must update position.issue #14728, #21610
            if getSliderDown then:
                LMScroll . ScrollCode := SB_THUMBPOSITION
                DeliverMessage ( LMScroll )

            LMScroll . ScrollCode := SB_ENDSCROLL
        QAbstractSliderSliderSingleStepAdd:
            if LMScroll . Msg = LM_HSCROLL then:
                LMScroll . ScrollCode := SB_LINERIGHT
            else:
                LMScroll . ScrollCode := SB_LINEDOWN
        QAbstractSliderSliderSingleStepSub:
            if LMScroll . Msg = LM_HSCROLL then:
                LMScroll . ScrollCode := SB_LINELEFT
            else:
                LMScroll . ScrollCode := SB_LINEUP
        QAbstractSliderSliderPageStepAdd:
            if LMScroll . Msg = LM_HSCROLL then:
                LMScroll . ScrollCode := SB_PAGERIGHT
            else:
                LMScroll . ScrollCode := SB_PAGEDOWN
        QAbstractSliderSliderPageStepSub:
            if LMScroll . Msg = LM_HSCROLL then:
                LMScroll . ScrollCode := SB_PAGELEFT
            else:
                LMScroll . ScrollCode := SB_PAGEUP
        QAbstractSliderSliderToMinimum:
            // send update for SB_THUMBPOSITION
            if not SliderPressed and not SliderReleased then:
                LMScroll . ScrollCode := SB_THUMBPOSITION
                DeliverMessage ( LMScroll )

            if LMScroll . Msg = LM_HSCROLL then:
                LMScroll . ScrollCode := SB_LEFT
            else:
                LMScroll . ScrollCode := SB_TOP
        QAbstractSliderSliderToMaximum:
            // issue #21610
            // if we are reaching maximum with eg. mouse wheel
            // and our parent is TScrollingWinControl then update thumbposition.
            if not SliderPressed and not SliderReleased then:
                LMScroll . ScrollCode := SB_THUMBPOSITION
                DeliverMessage ( LMScroll )

            if LMScroll . Msg = LM_HSCROLL then:
                LMScroll . ScrollCode := SB_RIGHT
            else:
                LMScroll . ScrollCode := SB_BOTTOM
        QAbstractSliderSliderMove:
            if getTracking and getSliderDown then:
                LMScroll . ScrollCode := SB_THUMBTRACK
            else if not SliderPressed and not SliderReleased then:
                LMScroll . ScrollCode := SB_THUMBPOSITION
            else:
                exit
            //ValueChange will trigger.
    DeliverMessage ( LMScroll )

{ TQtScrollBar }

function TQtScrollBar . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    var
        Parent : QWidgetH
    // Creates the widget
    {$ifdef VerboseQt}
    WriteLn ( 'TQtScrollBar.Create' )
    {$endif}
    if AParams . WndParent <> 0 then:
        Parent := TQtWidget ( AParams . WndParent ) . GetContainerWidget
    else:
        Parent := nil
    FTrackPos := 0
    Result := QScrollBar_create ( Parent )
    QWidget_setFocusPolicy ( Result , QtNoFocus )
    FHasPaint := True

procedure TQtScrollBar . preferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    var
        Size : TSize
    QScrollBar_sizeHint ( QScrollBarH ( Widget ) , @ Size )
    PreferredWidth := Size . cx
    PreferredHeight := Size . cy

procedure TQtScrollBar . setFocusPolicy ( const APolicy : QtFocusPolicy ):
    if FOwnWidget and Assigned ( LCLObject ) and not LCLObject . TabStop then:
        inherited setFocusPolicy ( QtNoFocus )
    else:
        inherited setFocusPolicy ( APolicy )

procedure TQtScrollBar . SlotSliderReleased; cdecl:
    var
        AValue : Integer
        LMScroll : TLMScroll
        SentThumbPosition : boolean
    inherited SlotSliderReleased
    SentThumbPosition := False
    if {$IFDEF QTSCROLLABLEFORMS} ( ( ChildOfComplexWidget = ccwAbstractScrollArea ) and ( FOwner <> nil ) and ( FOwner is TQtWindowArea ) ) or {$ENDIF} ( ( ChildOfComplexWidget = ccwAbstractScrollArea ) and ( FOwner <> nil ) and ( FOwner . ChildOfComplexWidget in [ ccwCustomControl ] ) ) then:
        AValue := getValue
        if AValue <= getMin then:
            QAbstractSlider_triggerAction ( QAbstractSliderH ( Widget ) , QAbstractSliderSliderToMinimum )
        else if AValue >= getMax then:
            QAbstractSlider_triggerAction ( QAbstractSliderH ( Widget ) , QAbstractSliderSliderToMaximum )
        else:
            FillChar ( LMScroll {%H-} , SizeOf ( LMScroll ) , #0 )

            LMScroll . ScrollBar := PtrUInt ( Self )

            if QAbstractSlider_orientation ( QAbstractSliderH ( Widget ) ) = QtHorizontal then:
                LMScroll . Msg := LM_HSCROLL
            else:
                LMScroll . Msg := LM_VSCROLL

            LMScroll . Pos := getSliderPosition
            if not GetTracking then:
                LMScroll . ScrollCode := SB_THUMBPOSITION
            else:
                LMScroll . ScrollCode := SB_THUMBTRACK
            SentThumbPosition := LMScroll . ScrollCode = SB_THUMBPOSITION
            DeliverMessage ( LMScroll )

    // issue #41566 - must send SB_ENDSCROLL
    FillChar ( LMScroll {%H-} , SizeOf ( LMScroll ) , #0 )

    LMScroll . ScrollBar := PtrUInt ( Self )

    if QAbstractSlider_orientation ( QAbstractSliderH ( Widget ) ) = QtHorizontal then:
        LMScroll . Msg := LM_HSCROLL
    else:
        LMScroll . Msg := LM_VSCROLL

    LMScroll . Pos := getSliderPosition

    if not SentThumbPosition then:
        LMScroll . ScrollCode := SB_THUMBPOSITION
        DeliverMessage ( LMScroll )
        LMScroll . Result := 0
    FSliderReleased := False
    LMScroll . ScrollCode := SB_ENDSCROLL
    DeliverMessage ( LMScroll )

function TQtScrollBar . EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    Result := False
    QEvent_accept ( Event )

    if LCLObject = nil then:
        exit

    case QEvent_type ( Event ) of:
        {if any of those events returs TRUE our scrollbar becomes invisible.}
        QEventMouseMove , QEventWheel , QEventPaint , QEventKeyPress , QEventKeyRelease:
            if FOwnWidget and ( FOwner = nil ) and ( ( QEvent_type ( Event ) = QEventKeyPress ) or ( QEvent_type ( Event ) = QEventKeyRelease ) ) then:
                Result := inherited EventFilter ( Sender , Event )
            else if ( QEvent_type ( Event ) = QEventWheel ) and Assigned ( FOwner ) and ( ( FOwner is TQtAbstractScrollArea ) ) then:

                // issue #25992
                if not getVisible then:
                    Result := FOwner . SlotMouseWheel ( FOwner . Widget , Event )
                else:
                    // issue #27675.Do not send wheel event from cbox when dropped down.
                    // LCL thinks that combobox sent that event so we have undesirable effects.
                    if ( FOwner . ChildOfComplexWidget = ccwComboBox ) and getEnabled then:
                        Result := False
                    else:
                        Result := inherited EventFilter ( Sender , Event )
                // do not scroll when disabled or issue #25992
                if not getEnabled then:
                    Result := True
                else if not getVisible then:
                    if {$IFDEF QTSCROLLABLEFORMS} ( FOwner is TQtWindowArea ) or {$ENDIF} ( FOwner . ChildOfComplexWidget in [ ccwScrollingWinControl , ccwScrollingWindow ] ) then:
                        Result := True
            else:
                Result := False
            if ( QEvent_type ( Event ) = QEventKeyRelease ) and not ( QKeyEvent_isAutoRepeat ( QKeyEventH ( event ) ) ) then:
                case QKeyEvent_key ( QKeyEventH ( Event ) ) of:
                    QtKey_Left , QtKey_Up , QtKey_Right , QtKey_Down , QtKey_PageUp , QtKey_PageDown , QtKey_Home , QtKey_End:
                        QAbstractSlider_triggerAction ( QAbstractSliderH ( Widget ) , QAbstractSliderSliderNoAction )

        QEventMouseButtonRelease:
            QAbstractSlider_triggerAction ( QAbstractSliderH ( Widget ) , QAbstractSliderSliderNoAction )
        else:
            if FOwnWidget then:
                Result := inherited EventFilter ( Sender , Event )

procedure TQtScrollBar . AttachEvents:
    inherited AttachEvents
    QAbstractSlider_hook_hook_rangeChanged ( FRangeChangedHook , @ SlotRangeChanged )

    QAbstractSlider_hook_hook_sliderMoved ( FSliderMovedHook , @ SlotSliderMoved )

    QAbstractSlider_hook_hook_sliderPressed ( FSliderPressedHook , @ SlotSliderPressed )

    QAbstractSlider_hook_hook_sliderReleased ( FSliderReleasedHook , @ SlotSliderReleased )

    QAbstractSlider_hook_hook_valueChanged ( FValueChangedHook , @ SlotValueChanged )

    QAbstractSlider_hook_hook_actionTriggered ( FActionTriggeredHook , @ SlotActionTriggered )

{ TQtToolBar }

function TQtToolBar . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    var
        Parent : QWidgetH
    // Creates the widget
    {$ifdef VerboseQt}
    WriteLn ( 'TQtToolBar.Create' )
    {$endif}
    if AParams . WndParent <> 0 then:
        Parent := TQtWidget ( AParams . WndParent ) . GetContainerWidget
    else:
        Parent := nil
    Result := QToolBar_create ( Parent )

{ TQtToolButton }

function TQtToolButton . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    var
        Parent : QWidgetH
    // Creates the widget
    {$ifdef VerboseQt}
    WriteLn ( 'TQtToolButton.Create' )
    {$endif}
    if AParams . WndParent <> 0 then:
        Parent := TQtWidget ( AParams . WndParent ) . GetContainerWidget
    else:
        Parent := nil
    Result := QToolButton_create ( Parent )

{ TQtTrackBar }

function TQtTrackBar . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    var
        Parent : QWidgetH
    // Creates the widget
    {$ifdef VerboseQt}
    WriteLn ( 'TQtTrackBar.Create' )
    {$endif}
    if AParams . WndParent <> 0 then:
        Parent := TQtWidget ( AParams . WndParent ) . GetContainerWidget
    else:
        Parent := nil
    Result := QSlider_create ( Parent )

function TQtTrackBar . getTickInterval : Integer:
    Result := QSlider_tickInterval ( QSliderH ( Widget ) )

{------------------------------------------------------------------------------
  Function: TQtTrackBar.setTickPosition
  Params:  Value: QSliderTickPosition
  Returns: Nothing
 ------------------------------------------------------------------------------ }
procedure TQtTrackBar . setTickPosition ( Value : QSliderTickPosition ):
    QSlider_setTickPosition ( QSliderH ( Widget ) , Value )

{------------------------------------------------------------------------------
  Function: TQtTrackBar.setTickInterval
  Params:  Value: Integer
  Returns: Nothing
 ------------------------------------------------------------------------------ }
procedure TQtTrackBar . SetTickInterval ( Value : Integer ):
    QSlider_setTickInterval ( QSliderH ( Widget ) , Value )

procedure TQtTrackBar . AttachEvents:
    inherited AttachEvents

    QAbstractSlider_hook_hook_sliderMoved ( FSliderMovedHook , @ SlotSliderMoved )

    QAbstractSlider_hook_hook_sliderPressed ( FSliderPressedHook , @ SlotSliderPressed )

    QAbstractSlider_hook_hook_sliderReleased ( FSliderReleasedHook , @ SlotSliderReleased )

    QAbstractSlider_hook_hook_valueChanged ( FValueChangedHook , @ SlotValueChanged )

procedure TQtTrackBar . SlotSliderMoved ( p1 : Integer ); cdecl:
    var
        Msg : TLMessage
    {$ifdef VerboseQt}
    writeln ( 'TQtTrackBar.SlotSliderMoved() p1=' , p1 )
    {$endif}
    if SliderPressed and not InUpdate then:
        Msg . Msg := 0
        // shutup compiler
        FillChar ( Msg , SizeOf ( Msg ) , #0 )
        Msg . Msg := LM_CHANGED
        DeliverMessage ( Msg )

procedure TQtTrackBar . SlotValueChanged ( p1 : Integer ); cdecl:
    var
        Msg : TLMessage
    {$ifdef VerboseQt}
    writeln ( 'TQtTrackBar.SlotValueChanged() p1=' , p1 )
    {$endif}

    if not SliderPressed and not InUpdate then:
        FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
        Msg . Msg := LM_CHANGED
        DeliverMessage ( Msg )

{ TQtLineEdit }

function TQtLineEdit . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    var
        Parent : QWidgetH
    FCachedSelectionStart := - 1
    FCachedSelectionLen := - 1
    FIntValidator := nil
    FNumbersOnly := False
    FDefaultFocusReason := QtOtherFocusReason
    if AParams . WndParent <> 0 then:
        Parent := TQtWidget ( AParams . WndParent ) . GetContainerWidget
    else:
        Parent := nil
    Result := QLineEdit_create ( Parent )

function TQtLineEdit . getAlignment : QtAlignment:
    Result := QLineEdit_alignment ( QLineEditH ( Widget ) )

function TQtLineEdit . getCursorPosition : TPoint:
    Result . Y := 0
    Result . X := QLineEdit_cursorPosition ( QLineEditH ( Widget ) )

function TQtLineEdit . getMaxLength : Integer:
    Result := QLineEdit_maxLength ( QLineEditH ( Widget ) )

function TQtLineEdit . getSelectedText : WideString:
    Result := ''
    QLineEdit_selectedText ( QLineEditH ( Widget ) , @ Result )

function TQtLineEdit . getSelectionStart : Integer:
    if hasSelectedText then:
        Result := QLineEdit_selectionStart ( QLineEditH ( Widget ) )
    else:
        if ( CachedSelectionStart <> - 1 ) and not hasFocus then:
            Result := CachedSelectionStart
        else:
            Result := getCursorPosition . X

function TQtLineEdit . getSelectionLength : Integer:
    var
        W : WideString
    if hasSelectedText then:
        W := getSelectedText
        Result := UTF16Length ( W )
    else:
        if ( CachedSelectionStart <> - 1 ) and ( CachedSelectionLen <> - 1 ) then:
            Result := CachedSelectionLen
        else:
            Result := 0

function TQtLineEdit . getText : WideString:
    Result := ''
    QLineEdit_text ( QLineEditH ( Widget ) , @ Result )

function TQtLineEdit . getTextMargins : TRect:
    var
        L , T , R , B : Integer
    QLineEdit_getTextMargins ( QLineEditH ( Widget ) , @ L , @ T , @ R , @ B )
    Result := Rect ( L , T , R , B )

procedure TQtLineEdit . SetNumbersOnly ( AValue : boolean ):
    if FNumbersOnly = AValue then:
        Exit
    FNumbersOnly := AValue
    if Assigned ( FIntValidator ) then:
        QLineEdit_setValidator ( QLineEditH ( Widget ) , nil )
        QIntValidator_destroy ( FIntValidator )
        FIntValidator := nil
    if FNumbersOnly then:
        FIntValidator := QIntValidator_create ( 0 , MAXINT , Widget )
        QLineEdit_setValidator ( QLineEditH ( Widget ) , FIntValidator )

function TQtLineEdit . getTextStatic : Boolean:
    Result := False

function TQtLineEdit . isUndoAvailable : Boolean:
    Result := QLineEdit_isUndoAvailable ( QLineEditH ( Widget ) )

function TQtLineEdit . hasSelectedText : Boolean:
    Result := QLineEdit_hasSelectedText ( QLineEditH ( Widget ) )

procedure TQtLineEdit . selectAll:
    QLineEdit_selectAll ( QLineEditH ( Widget ) )

procedure TQtLineEdit . setAlignment ( const AAlignment : QtAlignment ):
    QLineEdit_setAlignment ( QLineEditH ( Widget ) , AAlignment )

procedure TQtLineEdit . setBorder ( const ABorder : Boolean ):
    QLineEdit_setFrame ( QLineEditH ( Widget ) , ABorder )

procedure TQtLineEdit . AttachEvents:
    inherited AttachEvents

    FTextChanged := QLineEdit_hook_create ( Widget )
    QLineEdit_hook_hook_textChanged ( FTextChanged , @ SignalTextChanged )

procedure TQtLineEdit . DetachEvents:
    if FTextChanged <> nil then:
        QLineEdit_hook_destroy ( FTextChanged )
        FTextChanged := nil
    inherited DetachEvents

function TQtLineEdit . EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    {$IFDEF LINUX}
    var
        AHasFrame : boolean
        ARealWidget : QWidgetH
        {$ENDIF}
    Result := False
    QEvent_accept ( Event )
    if LCLObject = nil then:
        exit

    if ( QEvent_type ( Event ) = QEventFocusOut ) then:
        CachedSelectionStart := QLineEdit_selectionStart ( QLineEditH ( Widget ) )
        CachedSelectionLen := UTF16Length ( getSelectedText )
    else if ( QEvent_type ( Event ) = QEventFocusIn ) then:
        CachedSelectionStart := - 1
        CachedSelectionLen := - 1

    if ( ChildOfComplexWidget = ccwComboBox ) and ( QEvent_type ( Event ) = QEventMove ) then:
        exit

    if ( ChildOfComplexWidget = ccwComboBox ) and ( QEvent_type ( Event ) = QEventFontChange ) then:
        exit

    {$IFDEF LINUX}
    if QEvent_type ( Event ) = QEventPaint then:
        if ( ChildOfComplexWidget = ccwComboBox ) then:
            AHasFrame := QComboBox_hasFrame ( QComboBoxH ( TQtWidget ( FOwner ) . Widget ) )
            ARealWidget := TQtWidget ( FOwner ) . Widget
        else:
            AHasFrame := QLineEdit_hasFrame ( QLineEditH ( Sender ) )
            ARealWidget := Widget
        Result := FixThemePaint ( QPaintEventH ( Event ) , ARealWidget , QWidgetH ( Sender ) , AHasFrame )
        if not Result then:
            if ( ChildOfComplexWidget = ccwComboBox ) and ( csDesigning in LCLObject . ComponentState ) then:
                QObject_event ( Sender , Event )
            else:
                Result := inherited EventFilter ( Sender , Event )
    {$ENDIF}
    else if ( ChildOfComplexWidget = ccwComboBox ) and ( ( QEvent_type ( Event ) = QEventPaint ) or ( QEvent_type ( Event ) = QEventResize ) ) and ( LCLObject . HandleAllocated ) then:
        Result := TQtComboBox ( LCLObject . Handle ) . InUpdate or ( csDesigning in LCLObject . ComponentState )
        if ( QEvent_type ( Event ) = QEventPaint ) and ( csDesigning in LCLObject . ComponentState ) then:
            QObject_event ( Sender , Event )
        if Result then:
            QEvent_ignore ( Event )
        else:
            // issue #26040
            if ( QEvent_type ( Event ) = QEventResize ) then:
                LCLObject . DoAdjustClientRectChange
            else:
                Result := inherited EventFilter ( Sender , Event )
    else:
        Result := inherited EventFilter ( Sender , Event )

procedure TQtLineEdit . preferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    var
        Size : TSize
    QLineEdit_sizeHint ( QLineEditH ( Widget ) , @ Size )
    PreferredHeight := Size . cy
    PreferredWidth := Size . cx

procedure TQtLineEdit . setCursorPosition ( const ACursorPosition : Integer ):
    QLineEdit_setCursorPosition ( QLineEditH ( Widget ) , ACursorPosition )

procedure TQtLineEdit . setDefaultColorRoles:
    WidgetColorRole := QPaletteBase
    TextColorRole := QPaletteText

procedure TQtLineEdit . setEchoMode ( const AMode : QLineEditEchoMode ):
    QLineEdit_setEchoMode ( QLineEditH ( Widget ) , AMode )

procedure TQtLineEdit . setInputMask ( const AMask : WideString ):
    QLineEdit_setInputMask ( QLineEditH ( Widget ) , @ AMask )

procedure TQtLineEdit . setMaxLength ( const ALength : Integer ):
    QLineEdit_setMaxLength ( QLineEditH ( Widget ) , ALength )

procedure TQtLineEdit . setReadOnly ( const AReadOnly : Boolean ):
    QLineEdit_setReadOnly ( QLineEditH ( Widget ) , AReadOnly )

procedure TQtLineEdit . setSelection ( const AStart , ALength : Integer ):
    if AStart >= 0 then:
        if ALength > 0 then:
            QLineEdit_setSelection ( QLineEditH ( Widget ) , AStart , ALength )
        else:
            setCursorPosition ( AStart )

procedure TQtLineEdit . setText ( const AText : WideString ):
    QLineEdit_setText ( QLineEditH ( Widget ) , @ AText )
    if not getEnabled then:
        setSelection ( 0 , 0 )

procedure TQtLineEdit . setTextHint ( const ATextHint : string ):
    var
        W : WideString
    W := UTF8ToUTF16 ( ATextHint )
    QLineEdit_setPlaceholderText ( QLineEditH ( Widget ) , @ W )

procedure TQtLineEdit . setTextMargins ( ARect : TRect ):
    with ARect do:
        QLineEdit_setTextMargins ( QLineEditH ( Widget ) , Left , Top , Right , Bottom )

procedure TQtLineEdit . Cut:
    QLineEdit_cut ( QLineEditH ( Widget ) )

procedure TQtLineEdit . Copy:
    QLineEdit_copy ( QLineEditH ( Widget ) )

procedure TQtLineEdit . Paste:
    QLineEdit_paste ( QLineEditH ( Widget ) )

procedure TQtLineEdit . Undo:
    QLineEdit_undo ( QLineEditH ( Widget ) )

destructor TQtLineEdit . Destroy:
    if Assigned ( FIntValidator ) then:
        QIntValidator_destroy ( FIntValidator )
        FIntValidator := nil
    inherited Destroy

{------------------------------------------------------------------------------
  Function: TQtLineEdit.SignalTextChanged
  Params:  PWideString
  Returns: Nothing

  Fires OnChange() event of TCustomEdit
 ------------------------------------------------------------------------------}
procedure TQtLineEdit . SignalTextChanged ( p1 : PWideString ); cdecl:
    var
        Msg : TLMessage
    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
    Msg . Msg := CM_TEXTCHANGED
    DeliverMessage ( Msg )

{ TQtTextEdit }

function TQtTextEdit . GetAcceptRichText : Boolean:
    Result := QTextEdit_acceptRichText ( QTextEditH ( Widget ) )

procedure TQtTextEdit . SetAcceptRichText ( AValue : Boolean ):
    QTextEdit_setAcceptRichText ( QTextEditH ( Widget ) , AValue )

function TQtTextEdit . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    var
        Parent : QWidgetH
    // Creates the widget
    {$ifdef VerboseQt}
    WriteLn ( 'TQtTextEdit.Create' )
    {$endif}
    if AParams . WndParent <> 0 then:
        Parent := TQtWidget ( AParams . WndParent ) . GetContainerWidget
    else:
        Parent := nil
    Result := QTextEdit_create ( Parent )
    FKeysToEat := [ ]
    FUndoAvailable := False
    {drops are handled by slotDropFiles()}
    QWidget_setAcceptDrops ( Result , False )

procedure TQtTextEdit . Append ( const AStr : WideString ):
    QTextEdit_append ( QTextEditH ( Widget ) , @ AStr )

procedure TQtTextEdit . ClearText:
    QTextEdit_clear ( QTextEditH ( Widget ) )

function TQtTextEdit . getAlignment : QtAlignment:
    Result := QTextEdit_alignment ( QTextEditH ( Widget ) )

function TQtTextEdit . getBlockCount : Integer:
    Result := QTextDocument_blockCount ( QTextEdit_document ( QTextEditH ( Widget ) ) )

function TQtTextEdit . getCursorPosition : TPoint:
    var
        TextCursor : QTextCursorH
    TextCursor := QTextCursor_create ( )
    QTextEdit_textCursor ( QTextEditH ( Widget ) , TextCursor )
    if QTextCursor_isNull ( TextCursor ) then:
        Result := Point ( 0 , 0 )
    else:
        Result . X := QTextCursor_positionInBlock ( TextCursor )
        Result . Y := QTextCursor_blockNumber ( TextCursor )
    QTextCursor_destroy ( TextCursor )

function TQtTextEdit . getMaxLength : Integer:
    {$note implement TQtTextEdit.getMaxLength}
    Result := 0

function TQtTextEdit . getText : WideString:
    Result := ''
    QTextEdit_toPlainText ( QTextEditH ( Widget ) , @ Result )

function TQtTextEdit . getTextStatic : Boolean:
    Result := False

function TQtTextEdit . getSelectionStart : Integer:
    var
        TextCursor : QTextCursorH
    TextCursor := QTextCursor_create ( )
    QTextEdit_textCursor ( QTextEditH ( Widget ) , TextCursor )
    Result := QTextCursor_selectionStart ( TextCursor )
    QTextCursor_destroy ( TextCursor )

function TQtTextEdit . getSelectionEnd : Integer:
    var
        TextCursor : QTextCursorH
    TextCursor := QTextCursor_create ( )
    QTextEdit_textCursor ( QTextEditH ( Widget ) , TextCursor )
    Result := QTextCursor_selectionEnd ( TextCursor )
    QTextCursor_destroy ( TextCursor )

function TQtTextEdit . getSelectionLength : Integer:
    Result := getSelectionEnd - getSelectionStart

function TQtTextEdit . isUndoAvailable : Boolean:
    Result := QTextEdit_isUndoRedoEnabled ( QTextEditH ( Widget ) ) and FUndoAvailable

procedure TQtTextEdit . setEchoMode ( const AMode : QLineEditEchoMode ):
    {$note implement TQtTextEdit.setEchoMode}

procedure TQtTextEdit . setLineWrapMode ( const AMode : QTextEditLineWrapMode ):
    QTextEdit_setLineWrapMode ( QTextEditH ( Widget ) , AMode )

procedure TQtTextEdit . setMaxLength ( const ALength : Integer ):
    {$note implement TQtTextEdit.setMaxLength}

procedure TQtTextEdit . appendLine ( AText : WideString ):
    var
        QtCursor : QTextCursorH
        WrapMode : QTextEditLineWrapMode
        doc : QTextDocumentH
    doc := QTextEdit_document ( QTextEditH ( Widget ) )
    QtCursor := QTextCursor_Create ( doc )
    QTextCursor_movePosition ( QtCursor , QTextCursorEnd )
    QTextCursor_insertText ( QtCursor , @ AText )
    QTextCursor_destroy ( QtCursor )

procedure TQtTextEdit . insertLine ( const AIndex : integer ; AText : WideString ):
    var
        QtCursor : QTextCursorH
        ATextBlock : QTextBlockH
        doc : QTextDocumentH
    doc := QTextEdit_document ( QTextEditH ( Widget ) )
    ATextBlock := QTextBlock_create
    QTextDocument_findBlockByLineNumber ( doc , ATextBlock , AIndex )
    QtCursor := QTextCursor_Create ( doc )
    if QTextBlock_isValid ( ATextBlock ) then:
        QTextCursor_setPosition ( QtCursor , QTextBlock_position ( ATextBlock ) )
    else:
        QTextCursor_movePosition ( QtCursor , QTextCursorEnd )
    QTextCursor_insertText ( QtCursor , @ AText )
    QTextCursor_destroy ( QtCursor )
    QTextBlock_destroy ( ATextBlock )

procedure TQtTextEdit . removeLine ( const AIndex : integer ):
    var
        doc : QTextDocumentH
        ATextBlock : QTextBlockH
        ACursor : QTextCursorH
    if AIndex < 0 then:
        exit
    doc := QTextEdit_document ( QTextEditH ( Widget ) )
    ATextBlock := QTextBlock_Create
    if AIndex = 0 then:
        QTextDocument_firstBlock ( doc , ATextBlock )
    else:
        QTextDocument_findBlockByLineNumber ( doc , ATextBlock , AIndex )

    if QTextBlock_isValid ( ATextBlock ) then:
        ACursor := QTextCursor_Create ( ATextBlock )
        QTextCursor_select ( ACursor , QTextCursorBlockUnderCursor )
        QTextCursor_removeSelectedText ( ACursor )
        QTextCursor_deleteChar ( ACursor )
        QTextCursor_Destroy ( ACursor )
    QTextBlock_Destroy ( ATextBlock )

procedure TQtTextEdit . setLineText ( const AIndex : integer ; AText : WideString ):
    var
        doc : QTextDocumentH
        ATextBlock : QTextBlockH
        QtCursor : QTextCursorH
    if AIndex < 0 then:
        exit
    doc := QTextEdit_document ( QTextEditH ( Widget ) )
    ATextBlock := QTextBlock_Create
    if AIndex = 0 then:
        QTextDocument_firstBlock ( doc , ATextBlock )
    else:
        QTextDocument_findBlockByLineNumber ( doc , ATextBlock , AIndex )
    if QTextBlock_isValid ( ATextBlock ) then:
        QtCursor := QTextCursor_Create ( ATextBlock )
        QTextCursor_beginEditBlock ( QtCursor )
        QTextCursor_select ( QtCursor , QTextCursorBlockUnderCursor )
        if AIndex > 0 then:
            QTextCursor_removeSelectedText ( QtCursor )
            QTextCursor_insertBlock ( QtCursor )
        QTextCursor_insertText ( QtCursor , @ AText )
        QTextCursor_endEditBlock ( QtCursor )
        QTextCursor_Destroy ( QtCursor )
    QTextBlock_Destroy ( ATextBlock )

procedure TQtTextEdit . setText ( const AText : WideString ):
    QTextEdit_setPlainText ( QTextEditH ( Widget ) , @ AText )

procedure TQtTextEdit . setTextHint ( const ATextHint : string ):
    var
        W : WideString
    W := UTF8ToUTF16 ( ATextHint )
    QTextEdit_setPlaceholderText ( QTextEditH ( Widget ) , @ W )

procedure TQtTextEdit . setReadOnly ( const AReadOnly : Boolean ):
    {$IF DEFINED(DARWIN) OR DEFINED(FREEBSD)}
    // issue #40246
    if AReadOnly <> QTextEdit_isReadOnly ( QTextEditH ( Widget ) ) then:
        {$ENDIF}
        QTextEdit_setReadOnly ( QTextEditH ( Widget ) , AReadOnly )

procedure TQtTextEdit . setSelection ( const AStart , ALength : Integer ):
    var
        TextCursor : QTextCursorH
        maxPosition : Integer
        doc : QTextDocumentH
    if AStart >= 0 then:
        TextCursor := QTextCursor_create ( )
        QTextEdit_textCursor ( QTextEditH ( Widget ) , TextCursor )

        doc := QTextCursor_document ( Textcursor )
        maxPosition := QTextDocument_characterCount ( doc ) - 1

        QTextCursor_clearSelection ( TextCursor )
        QTextCursor_setPosition ( TextCursor , Min ( AStart , maxPosition ) )
        QTextCursor_setPosition ( TextCursor , Min ( AStart + ALength , maxPosition ) , QTextCursorKeepAnchor )

        QTextEdit_setTextCursor ( QTextEditH ( Widget ) , TextCursor )
        QTextCursor_destroy ( TextCursor )

procedure TQtTextEdit . setTabChangesFocus ( const AValue : Boolean ):
    QTextEdit_setTabChangesFocus ( QTextEditH ( Widget ) , AValue )

procedure TQtTextEdit . Cut:
    QTextEdit_cut ( QTextEditH ( Widget ) )

procedure TQtTextEdit . Copy:
    QTextEdit_copy ( QTextEditH ( Widget ) )

procedure TQtTextEdit . Paste:
    QTextEdit_paste ( QTextEditH ( Widget ) )

procedure TQtTextEdit . Undo:
    QTextEdit_undo ( QTextEditH ( Widget ) )

procedure TQtTextEdit . setAlignment ( const AAlignment : QtAlignment ):
    var
        TextCursor : QTextCursorH
    // QTextEdit supports alignment for every paragraph. We need to align all text.
    // So, we should select all text, set format, and clear selection

    // 1. Select all text
    QTextEdit_selectAll ( QTextEditH ( Widget ) )

    // 2. Set format
    QTextEdit_setAlignment ( QTextEditH ( Widget ) , AAlignment )

    // 3. Clear selection. To unselect all document we must create new text cursor,
    // get format from Text Edit, clear selection in cursor and set it back to Text Edit
    TextCursor := QTextCursor_create ( )
    QTextEdit_textCursor ( QTextEditH ( Widget ) , TextCursor )
    QTextCursor_clearSelection ( TextCursor )
    QTextEdit_setTextCursor ( QTextEditH ( Widget ) , TextCursor )
    QTextCursor_destroy ( TextCursor )

procedure TQtTextEdit . setBorder ( const ABorder : Boolean ):
    if ABorder then:
        QFrame_setFrameShape ( QFrameH ( Widget ) , QFrameStyledPanel )
    else:
        QFrame_setFrameShape ( QFrameH ( Widget ) , QFrameNoFrame )

procedure TQtTextEdit . setCursorPosition ( const ACursorPosition : Integer ):
    var
        TextCursor : QTextCursorH
    TextCursor := QTextCursor_create ( )
    QTextEdit_textCursor ( QTextEditH ( Widget ) , TextCursor )
    if not QTextCursor_isNull ( TextCursor ) then:
        QTextCursor_setPosition ( TextCursor , ACursorPosition )
    QTextCursor_destroy ( TextCursor )

procedure TQtTextEdit . setCursorPosition ( const APoint : TPoint ):
    var
        TextCursor : QTextCursorH
        WrapMode : QTextEditLineWrapMode
    {we must remove wrapping to get correct line !}
    WrapMode := QTextEdit_lineWrapMode ( QTextEditH ( Widget ) )
    setLineWrapMode ( QTextEditNoWrap )

    TextCursor := QTextCursor_create ( )
    try:
        QTextEdit_textCursor ( QTextEditH ( Widget ) , TextCursor )
        if not QTextCursor_isNull ( TextCursor ) then:
            QTextCursor_movePosition ( TextCursor , QTextCursorStart , QTextCursorMoveAnchor )
            QTextCursor_movePosition ( TextCursor , QTextCursorDown , QTextCursorMoveAnchor , APoint . Y )
            QTextCursor_movePosition ( TextCursor , QTextCursorRight , QTextCursorMoveAnchor , APoint . X )
        QTextEdit_setTextCursor ( QTextEditH ( Widget ) , TextCursor )
    finally:
        QTextCursor_destroy ( TextCursor )
        setLineWrapMode ( WrapMode )

procedure TQtTextEdit . setDefaultColorRoles:
    WidgetColorRole := QPaletteBase
    TextColorRole := QPaletteText

procedure TQtTextEdit . AttachEvents:
    inherited AttachEvents

    FUndoAvailableHook := QTextEdit_hook_create ( Widget )
    QTextEdit_hook_hook_undoAvailable ( FUndoAvailableHook , @ SignalUndoAvailable )

    FTextChangedHook := QTextEdit_hook_create ( Widget )
    QTextEdit_hook_hook_textChanged ( FTextChangedHook , @ SignalTextChanged )

    FViewportEventHook := QObject_hook_create ( viewportWidget )
    QObject_hook_hook_events ( FViewportEventHook , @ viewportEventFilter )
    // initialize scrollbars
    verticalScrollBar
    horizontalScrollBar
    if csDesigning in LCLObject . ComponentState then:
        QWidget_setAutoFillBackground ( viewportWidget , False )

procedure TQtTextEdit . DetachEvents:
    if FUndoAvailableHook <> nil then:
        QTextEdit_hook_destroy ( FUndoAvailableHook )
        FUndoAvailableHook := nil

    if FTextChangedHook <> nil then:
        QTextEdit_hook_destroy ( FTextChangedHook )
        FTextChangedHook := nil

    if FViewportEventHook <> nil then:
        QObject_hook_destroy ( FViewportEventHook )
        FViewportEventHook := nil
    inherited DetachEvents

function TQtTextEdit . viewportEventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    var
        DC : TQtDeviceContext
        R : TRect
    Result := False
    QEvent_accept ( Event )
    case QEvent_type ( Event ) of:
        QEventContextMenu:
            Result := SlotContextMenu ( Sender , Event )
        QEventMouseButtonPress , QEventMouseButtonRelease , QEventMouseButtonDblClick:
            Result := SlotMouse ( Sender , Event )
        QEventMouseMove:
            Result := SlotMouseMove ( Sender , Event )
        QEventPaint:
            if csDesigning in LCLObject . ComponentState then:
                if LCLObject . Color = clDefault then:
                    QPaintEvent_rect ( QPaintEventH ( Event ) , @ R )
                    DC := TQtDeviceContext . Create ( QWidgetH ( Sender ) , True )
                    try:
                        LCLIntf . SetBkColor ( HDC ( DC ) , ColorToRgb ( clWindow ) )
                        DC . fillRect ( R . Left , R . Top , R . Width , R . Height )
                    finally:
                        DC . Free

function TQtTextEdit . getContextMenuPolicy : QtContextMenuPolicy:
    Result := QWidget_contextMenuPolicy ( viewPortWidget )

procedure TQtTextEdit . setContextMenuPolicy ( const AValue : QtContextMenuPolicy ):
    QWidget_setContextMenuPolicy ( viewportWidget , AValue )

procedure TQtTextEdit . SignalUndoAvailable ( b : Boolean ); cdecl:
    FUndoAvailable := b

procedure TQtTextEdit . SignalTextChanged ( ); cdecl:
    var
        Mess : TLMessage
    if ( LCLObject = nil ) or not GetVisible then:
        exit
    if Assigned ( FList ) then:
        TQtMemoStrings ( FList ) . TextChanged := True
    if not InUpdate then:
        FillChar ( Mess {%H-} , SizeOf ( Mess ) , #0 )
        Mess . Msg := CM_TEXTCHANGED
        DeliverMessage ( Mess )

{ TQtTabBar }

procedure TQtTabBar . AttachEvents:
    inherited AttachEvents
    FTabBarChangedHook := QTabBar_hook_create ( QTabBarH ( Widget ) )
    FTabBarMovedHook := QTabBar_hook_create ( QTabBarH ( Widget ) )
    QTabBar_hook_hook_currentChanged ( FTabBarChangedHook , @ SignalTabBarCurrentChanged )
    QTabBar_hook_hook_tabMoved ( FTabBarMovedHook , @ SignalTabBarMoved )

procedure TQtTabBar . DetachEvents:
    if FTabBarMovedHook <> nil then:
        QTabBar_hook_destroy ( FTabBarMovedHook )
        FTabBarMovedHook := nil
    if FTabBarChangedHook <> nil then:
        QTabBar_hook_destroy ( FTabBarChangedHook )
        FTabBarChangedHook := nil
    inherited DetachEvents

function TQtTabBar . GetTabRect ( const AIndex : integer ) : TRect:
    var
        Pt : TPoint
    QTabBar_tabRect ( QTabBarH ( Widget ) , @ Result , AIndex )
    if Assigned ( FOwner ) then:
        Pt := TabBarOffset
        Types . OffsetRect ( Result , Pt . X , Pt . Y )

function TQtTabBar . TabBarOffset : TPoint:
    var
        R : TRect
    Result := Point ( 0 , 0 )
    if Assigned ( FOwner ) then:
        QWidget_geometry ( Widget , @ R )
        case TQtTabWidget ( FOwner ) . getTabPosition of:
            QTabWidgetNorth , QTabWidgetSouth:
                if R . Left < 0 then:
                    R . Left := 0
                // issue #28591
                if QWidget_layoutDirection ( Widget ) = QtRightToLeft then:
                    Result . X := 0
                else:
                    Result . X := R . Left
            QTabWidgetEast , QTabWidgetWest:
                if R . Top < 0 then:
                    R . Top := 0
                Result . Y := R . Top

procedure TQtTabBar . SignalTabBarMoved ( fromIndex : integer ; toIndex : Integer ); cdecl:
    var
        ANewIndex : Integer
    if LCLObject = nil then:
        Exit
    // DebugLn('TQtTabBar.SignalTabBarMoved From=',dbgs(fromIndex),' to ',dbgs(toIndex),' FSavedIndexOnPageChanging=',dbgs(FSavedIndexOnPageChanging));
    if Assigned ( FOwner ) and not ( FOwner . ChildOfComplexWidget = ccwTTabControl ) then:
        ANewIndex := TQtTabWidget ( FOwner ) . GetLCLPageIndex ( toIndex )
        TQtTabWidget ( FOwner ) . setCurrentWidget ( TQtWidget ( TCustomTabControl ( LCLObject ) . Page [ ANewIndex ] . Handle ) , True )

procedure TQtTabBar . SignalTabBarCurrentChanged ( Index : Integer ); cdecl:
    var
        Msg : TLMNotify
        Hdr : TNmHdr
    if LCLObject = nil then:
        Exit

    if TQtTabWidget ( LCLObject . Handle ) . InUpdate then:
        exit
    FillChar ( Msg {%H-} , SizeOf ( Msg ) , 0 )
    Msg . Msg := LM_NOTIFY
    FillChar ( Hdr {%H-} , SizeOf ( Hdr ) , 0 )

    Hdr . hwndFrom := LCLObject . Handle
    Hdr . Code := TCN_SELCHANGE
    Hdr . idFrom := PtrUInt ( TQtTabWidget ( LCLObject . Handle ) . GetLCLPageIndex ( Index ) )
    Msg . NMHdr := @ Hdr
    Msg . Result := 0
    if FSavedIndexOnPageChanging = Forbid_TCN_SELCHANGE then:
        FSavedIndexOnPageChanging := Allow_TCN_SELCHANGE
    else:
        DeliverMessage ( Msg )

function TQtTabBar . SlotTabBarMouse ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    var
        MousePos , AGlobalPos : TQtPoint
        APosF , AGlobalPosF : TQtPointF
        NewEvent : QMouseEventH
        R : TRect
        R1 : TRect
        BaseHeight : Integer
        ForcedMouseGrab : Boolean
    Result := False

    if not CanSendLCLMessage then:
        exit

    // MousePos :=
    QMouseEvent_pos ( QMouseEventH ( Event ) , @ MousePos )

    if Assigned ( FOwner ) then:
        R := TQtTabWidget ( FOwner ) . getGeometry
        R1 := getGeometry
        BaseHeight := GetPixelMetric ( QStylePM_TabBarBaseHeight , nil , nil )

        case TQtTabWidget ( FOwner ) . getTabPosition of:
            QTabWidgetNorth:
                MousePos . Y := R . Top - ( R1 . Bottom - MousePos . Y )
                MousePos . X := MousePos . X - BaseHeight
            QTabWidgetWest:
                MousePos . x := R . Left - ( R1 . Right - MousePos . X )
                MousePos . y := MousePos . Y - BaseHeight
            QTabWidgetEast:
                MousePos . X := R1 . Left + MousePos . X - BaseHeight
                MousePos . y := MousePos . Y - BaseHeight
            QTabWidgetSouth:
                MousePos . Y := R1 . Top + MousePos . Y - BaseHeight
                MousePos . X := MousePos . X - BaseHeight
        QMouseEvent_globalPos ( QMouseEventH ( Event ) , @ AGlobalPos )
        APosF . X := MousePos . X
        APosF . Y := MousePos . Y
        AGlobalPosF . X := AGlobalPos . X
        AGlobalPosF . Y := AGlobalPos . Y
        NewEvent := QMouseEvent_create ( QEvent_type ( Event ) , @ APosF , @ AGlobalPosF , QMouseEvent_button ( QMouseEventH ( Event ) ) , QMouseEvent_buttons ( QMouseEventH ( Event ) ) , QInputEvent_modifiers ( QInputEventH ( Event ) ) )

        ForcedMouseGrab := False
        if QEvent_type ( Event ) = QEventMouseButtonPress then:
            ForcedMouseGrab := not ( ( QWidget_mouseGrabber = Widget ) or ( Assigned ( FOwner ) and ( QWidget_mouseGrabber = FOwner . Widget ) ) )

        SlotMouse ( Sender , NewEvent )
        QMouseEvent_destroy ( NewEvent )

        ForcedMouseGrab := ForcedMouseGrab and ( Assigned ( FOwner ) and ( QWidget_mouseGrabber = FOwner . Widget ) )

        if ForcedMouseGrab then:
            QWidget_grabMouse ( Widget )

    else:
        SlotMouse ( Sender , Event )

function TQtTabBar . EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    function StopShortcutEvent : boolean:
        Result := Assigned ( FOwner ) and ( FOwner . ChildOfComplexWidget <> ccwTTabControl ) and not TQtTabWidget ( FOwner ) . FSwitchTabsByKeyboard and ( QKeyEvent_matches ( QKeyEventH ( Event ) , QKeySequenceNextChild ) or QKeyEvent_matches ( QKeyEventH ( Event ) , QKeySequencePreviousChild ) )

    {$IFDEF QT_ENABLE_LCL_PAINT_TABS}
    var
        R : TRect
        {$ENDIF}
    Result := False
    QEvent_accept ( Event )
    if LCLObject = nil then:
        exit
    {$IF DEFINED(VerboseQt) OR DEFINED(VerboseQtEvents)}
    WriteLn ( 'TQtTabBar.EventFilter: Sender=' , IntToHex ( PtrUInt ( Sender ) , 8 ) , ' LCLObject=' , dbgsName ( LCLObject ) , ' Event=' , EventTypeToStr ( Event ) , ' inUpdate=' , inUpdate )
    {$endif}

    BeginEventProcessing
    try:
        case QEvent_type ( Event ) of:
            {$IFDEF QT_ENABLE_LCL_PAINT_TABS}
            QEventPaint:
                QPaintEvent_rect ( QPaintEventH ( Event ) , @ R )
                // qt paints tab
                QObject_event ( Sender , Event )
                // LCL can do whatever now
                SlotPaint ( Sender , Event )
                Result := True
                QEvent_ignore ( Event )
            {$ENDIF}
            QEventShortcutOverride:
                Result := StopShortcutEvent
            QEventKeyPress , QEventKeyRelease:
                if ( QEvent_type ( Event ) = QEventKeyPress ) then:
                    FSavedIndexOnPageChanging := QTabBar_currentIndex ( QTabBarH ( Widget ) )
                SlotKey ( Sender , Event )
                if ( LCLObject = nil ) or ( ( LCLObject <> nil ) and not LCLObject . HandleAllocated ) then:
                    Result := True
                if not Result then:
                    Result := StopShortcutEvent
            QEventMouseButtonPress , QEventMouseButtonRelease , QEventMouseButtonDblClick:
                if QMouseEvent_button ( QMouseEventH ( Event ) ) = QtLeftButton then:
                    if ( QEvent_type ( Event ) = QEventMouseButtonPress ) then:
                        FSavedIndexOnPageChanging := QTabBar_currentIndex ( QTabBarH ( Widget ) )
                    Result := SlotTabBarMouse ( Sender , Event )
                    if ( LCLObject = nil ) or ( ( LCLObject <> nil ) and not LCLObject . HandleAllocated ) then:
                        Result := True
                    else:
                        SetNoMousePropagation ( QWidgetH ( Sender ) , False )
            else:
                QEvent_ignore ( Event )
    finally:
        EndEventProcessing

procedure TQtTabBar . SetTabFontColor ( AIndex : Integer ; AColor : TQColor ):
    QTabBar_setTabTextColor ( QTabBarH ( Widget ) , AIndex , @ AColor )

{ TQtTabWidget }

function TQtTabWidget . getTabBar : TQtTabBar:
    if FTabBar = nil then:
        {$note TQtTabWidget.getTabBar: we can remove QLCLTabWidget, and get it like StackWidget,
     objectName is qt_tabwidget_tabbar.}
        FTabBar := TQtTabBar . CreateFrom ( LCLObject , QLCLTabWidget_tabBarHandle ( QTabWidgetH ( Widget ) ) )
        {$IFDEF QT_ENABLE_LCL_PAINT_TABS}
        FTabBar . HasPaint := True
        {$ENDIF}
        FTabBar . FSavedIndexOnPageChanging := Allow_TCN_SELCHANGE
        FTabBar . FOwner := Self
        FTabBar . AttachEvents
    Result := FTabBar

function TQtTabWidget . getShowTabs : Boolean:
    Result := TabBar . getVisible

function TQtTabWidget . getStackWidget : QWidgetH:
    var
        List : TPtrIntArray
        Obj : QObjectH
        i : Integer
        WStr : WideString
    if FStackWidget = nil then:
        QObject_children ( Widget , @ List )
        for i := 0 to High ( List ) do:
            Obj := QObjectH ( List [ i ] )
            QObject_objectName ( Obj , @ WStr )
            {do not localize !}
            if WStr = 'qt_tabwidget_stackedwidget' then:
                FStackWidget := QWidgetH ( List [ i ] )
                break
        FCentralWidget := FStackWidget
    Result := FStackWidget

procedure TQtTabWidget . setShowTabs ( const AValue : Boolean ):
    TabBar . setVisible ( AValue )

function TQtTabWidget . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    var
        Parent : QWidgetH
    // Creates the widget
    {$ifdef VerboseQt}
    WriteLn ( 'TQtTabWidget.Create' )
    {$endif}
    FSwitchTabsByKeyboard := False
    {shortcuts are enabled by default under qt, but not under LCL}
    FWidgetNeedFontColorInitialization := True
    if AParams . WndParent <> 0 then:
        Parent := TQtWidget ( AParams . WndParent ) . GetContainerWidget
    else:
        Parent := nil
    Result := QTabWidget_create ( Parent )

    {note: for some reason tabbar scroll buttons are not enabled as default option
  under mac - but under linux & win are. Qt docs says that this options is enabled
  as default ... possible qt bug}
    {$ifdef darwin}
    QTabWidget_setUsesScrollButtons ( QTabWidgetH ( Result ) , True )
    {$endif}

destructor TQtTabWidget . Destroy:
    FTabBar . Free
    inherited Destroy

procedure TQtTabWidget . DestroyNotify ( AWidget : TQtWidget ):
    if AWidget = FTabBar then:
        FTabBar := nil
    inherited DestroyNotify ( AWidget )

function TQtTabWidget . GetLCLPageIndex ( AIndex : Integer ) : Integer:
    var
        I : Integer
    Result := AIndex
    if ( LCLObject = nil ) or ( csDesigning in LCLObject . ComponentState ) or not ( LCLObject is TCustomTabControl ) then:
        Exit
    I := 0
    while ( I < TCustomTabControl ( LCLObject ) . PageCount ) and ( I <= Result ) do:
        if not TCustomTabControl ( LCLObject ) . Page [ I ] . TabVisible then:
            Inc ( Result )
        Inc ( I )

procedure TQtTabWidget . AttachEvents:
    inherited AttachEvents

    {initialize our tabbar}
    TabBar

    FCurrentChangedHook := QTabWidget_hook_create ( Widget )
    QTabWidget_hook_hook_currentChanged ( FCurrentChangedHook , @ SignalCurrentChanged )

    FCloseRequestedHook := QTabWidget_hook_create ( Widget )
    QTabWidget_hook_hook_tabCloseRequested ( FCloseRequestedHook , @ SignalCloseRequested )

    FStackedWidgetHook := QObject_hook_create ( StackWidget )
    QObject_hook_hook_events ( FStackedWidgetHook , @ EventFilter )

procedure TQtTabWidget . DetachEvents:

    if FStackedWidgetHook <> nil then:
        QObject_hook_destroy ( FStackedWidgetHook )
        FStackedWidgetHook := nil
    if FCurrentChangedHook <> nil then:
        QTabWidget_hook_destroy ( FCurrentChangedHook )
        FCurrentChangedHook := nil
    if FCloseRequestedHook <> nil then:
        QTabWidget_hook_destroy ( FCloseRequestedHook )
        FCloseRequestedHook := nil
    inherited DetachEvents

function TQtTabWidget . EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    var
        {$IFDEF QT_ENABLE_LCL_PAINT_TABS}
        R : TRect ; TabGeom : TRect ; Pt : TPoint
        {$ENDIF}
        ALCLEvent : QLCLMessageEventH
        ANewSize : TSize

    Result := False
    QEvent_accept ( Event )
    if LCLObject = nil then:
        exit

    if ( Sender = FStackWidget ) then:
        {$IF DEFINED(VerboseQt) OR DEFINED(VerboseQtEvents)}
        WriteLn ( 'TQtTabWidget.EventFilter: STACKWIDGET Sender=' , IntToHex ( PtrUInt ( Sender ) , 8 ) , ' LCLObject=' , dbgsName ( LCLObject ) , ' Event=' , EventTypeToStr ( Event ) , ' inUpdate=' , inUpdate )
        {$endif}
        {leave this for debugging purposes}
        exit

    BeginEventProcessing
    try:
        case QEvent_type ( Event ) of:
            QEventResize:
                ANewSize := QResizeEvent_size ( QResizeEventH ( Event ) ) ^
                DelayResizeEvent ( QWidgetH ( Sender ) , ANewSize )
                // delay resize event since we are complex widget
            {$IFDEF QT_ENABLE_LCL_PAINT_TABS}
            QEventPaint:
                {this paint event comes after tabbar paint event,
           so we have to exclude our tabs from painting}
                QPaintEvent_rect ( QPaintEventH ( Event ) , @ R )
                QWidget_geometry ( TabBar . Widget , @ TabGeom )
                Pt . X := R . Left
                Pt . Y := R . Top
                Result := PtInRect ( TabGeom , Pt ) and ( R . Bottom - R . Top = TabGeom . Bottom - TabGeom . Top ) and ( TabAt ( Pt ) >= 0 )
                if Result then:
                    QEvent_ignore ( Event )
            {$ENDIF}
            LCLQt_DelayLayoutRequest:
                if LCLObject . ClientRectNeedsInterfaceUpdate then:
                    {$IF DEFINED(VerboseQtEvents) OR DEFINED(VerboseQtResize)}
                    DebugLn ( '<*><*> TQtTabWidget calling DoAdjustClientRectChange() from LCLQt_DelayLayoutRequest ...' )
                    {$ENDIF}
                    LCLObject . DoAdjustClientRectChange ( True )
                Result := True
            QEventLayoutRequest:
                //behaviour is changed because of issue #21805.
                //we send delayed event so LCL can read clientRect at the right time.
                ALCLEvent := QLCLMessageEvent_create ( LCLQt_DelayLayoutRequest , 0 , 0 , 0 , 0 )
                QCoreApplication_postEvent ( Sender , ALCLEvent )
            QEventKeyPress , QEventKeyRelease:
                QEvent_ignore ( Event )
            QEventWheel:
                if not getEnabled then:
                    inherited EventFilter ( Sender , Event )
                else:
                    QEvent_ignore ( Event )
            else:
                Result := inherited EventFilter ( Sender , Event )
    finally:
        EndEventProcessing

{------------------------------------------------------------------------------
  Function: TQtTabWidget.insertTab
  Params:  index: Integer; page: QWidgetH; p2: PWideString
  Returns: Nothing
 ------------------------------------------------------------------------------}
function TQtTabWidget . insertTab ( index : Integer ; page : QWidgetH ; p2 : WideString ) : Integer; overload:
    Result := insertTab ( index , page , nil , p2 )

{------------------------------------------------------------------------------
  Function: TQtTabWidget.insertTab
  Params:  index: Integer; page: QWidgetH; icon: QIconH; p2: PWideString
  Returns: Nothing
 ------------------------------------------------------------------------------}
function TQtTabWidget . insertTab ( index : Integer ; page : QWidgetH ; icon : QIconH ; p2 : WideString ) : Integer; overload:
    var
        UseAdd : Boolean
    UseAdd := Index > getCount - 1
    if icon <> nil then:
        if UseAdd then:
            Result := QTabWidget_addTab ( QTabWidgetH ( Widget ) , page , icon , @ p2 )
        else:
            Result := QTabWidget_insertTab ( QTabWidgetH ( Widget ) , index , page , icon , @ p2 )
    else:
        if UseAdd then:
            Result := QTabWidget_addTab ( QTabWidgetH ( Widget ) , page , @ p2 )
        else:
            Result := QTabWidget_insertTab ( QTabWidgetH ( Widget ) , index , page , @ p2 )

function TQtTabWidget . getCount : Integer:
    Result := QTabWidget_count ( QTabWidgetH ( Widget ) )

function TQtTabWidget . getClientBounds : TRect:
    QWidget_contentsRect ( StackWidget , @ Result )

function TQtTabWidget . getCurrentIndex : Integer:
    Result := QTabWidget_currentIndex ( QTabWidgetH ( Widget ) )

function TQtTabWidget . getTabPosition : QTabWidgetTabPosition:
    Result := QTabWidget_tabPosition ( QTabWidgetH ( Widget ) )

procedure TQtTabWidget . removeTab ( AIndex : Integer ):
    QTabWidget_removeTab ( QTabWidgetH ( Widget ) , AIndex )

procedure TQtTabWidget . setCurrentIndex ( AIndex : Integer ):
    QTabWidget_setCurrentIndex ( QTabWidgetH ( Widget ) , AIndex )

procedure TQtTabWidget . setCurrentWidget ( APage : TQtWidget ; const AIsMoved : Boolean ):
    QTabWidget_setCurrentWidget ( QTabWidgetH ( Widget ) , APage . Widget )
    if AIsMoved and ( Assigned ( LCLObject ) and not ( csDesigning in LCLObject . ComponentState ) ) then:
        APage . setFocus

{------------------------------------------------------------------------------
  Function: TQtTabWidget.setTabPosition
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtTabWidget . setTabPosition ( ATabPosition : QTabWidgetTabPosition ):
    QTabWidget_setTabPosition ( QTabWidgetH ( Widget ) , ATabPosition )

procedure TQtTabWidget . setTabIcon ( index : Integer ; icon : QIconH ):
    QTabWidget_setTabIcon ( QTabWidgetH ( Widget ) , index , icon )

{------------------------------------------------------------------------------
  Function: TQtTabWidget.SignalCurrentChanged
  Params:  None
  Returns: Nothing
           Changes ActivePage of TPageControl
 ------------------------------------------------------------------------------}
procedure TQtTabWidget . SignalCurrentChanged ( Index : Integer ); cdecl:
    var
        Msg : TLMNotify
        Hdr : TNmHdr
        i : Integer
    if ( LCLObject = nil ) or InUpdate or not GetVisible then:
        if TabBar . FSavedIndexOnPageChanging <> Forbid_TCN_SELCHANGE then:
            TabBar . FSavedIndexOnPageChanging := Allow_TCN_SELCHANGE
        exit

    FillChar ( Msg {%H-} , SizeOf ( Msg ) , 0 )
    Msg . Msg := LM_NOTIFY
    FillChar ( Hdr {%H-} , SizeOf ( Hdr ) , 0 )

    Hdr . hwndFrom := LCLObject . Handle
    Hdr . Code := TCN_SELCHANGING
    Hdr . idFrom := PtrUInt ( GetLCLPageIndex ( Index ) )
    Msg . NMHdr := @ Hdr
    Msg . Result := 0
    if ( DeliverMessage ( Msg ) <> 0 ) and ( Index >= 0 ) and ( TabBar . FSavedIndexOnPageChanging >= 0 ) then:
        BeginUpdate
        try:
            i := TabBar . FSavedIndexOnPageChanging
            FTabBar . FSavedIndexOnPageChanging := Forbid_TCN_SELCHANGE
            setCurrentIndex ( i )
        finally:
            EndUpdate

procedure TQtTabWidget . SignalCloseRequested ( Index : Integer ); cdecl:
    var
        APage : TCustomPage
    APage := TCustomTabControl ( LCLObject ) . Page [ GetLCLPageIndex ( Index ) ]
    if not APage . HandleAllocated then:
        Exit
    TCustomTabControl ( LCLObject ) . DoCloseTabClicked ( APage )

function TQtTabWidget . indexOf ( const AWidget : QWidgetH ) : integer:
    Result := QTabWidget_indexOf ( QTabWidgetH ( Widget ) , AWidget )

procedure TQtTabWidget . setTabText ( index : Integer ; p2 : WideString ):
    QTabWidget_setTabText ( QTabWidgetH ( Widget ) , index , @ p2 )

procedure TQtTabWidget . setTabSize ( const AHeight , AWidth : integer ):
    var
        ANewSize : TSize
        WS : WideString
    ANewSize := Default ( TSize )
    if AWidth > 0 then:
        ANewSize . cx := AWidth
    if AHeight > 0 then:
        ANewSize . cy := AHeight
    if ( AWidth <= 0 ) and ( AHeight <= 0 ) then:
        WS := ''
    else:
        WS := {%H-} Format ( 'QTabBar::tab { height: %dpx; width: %dpx; }' , [ ANewSize . cy , ANewSize . cx ] )
    QWidget_setStyleSheet ( Widget , @ WS )

procedure TQtTabWidget . setTabsClosable ( AValue : Boolean ):
    QTabWidget_setTabsClosable ( QTabWidgetH ( Widget ) , AValue )

function TQtTabWidget . tabAt ( APoint : TPoint ) : Integer:
    var
        AQtPoint : TQtPoint
        R : TRect
    if ( APoint . Y < 0 ) or ( APoint . X < 0 ) then:
        {some themes (eg. MacOSX) moves tab buttons
     into the middle of parent, so we must
     take it's geometry into account.}
        R := TabBar . getGeometry
        QWidget_pos ( getStackWidget , @ AQtPoint )
        AQtPoint . x := AQtPoint . x + APoint . x
        AQtPoint . y := AQtPoint . y + APoint . y

        if R . Left <> 0 then:
            dec ( AQtPoint . x , R . Left )
        if R . Top <> 0 then:
            dec ( AQtPoint . y , R . Top )
    else:
        AQtPoint := QtPoint ( APoint . x , APoint . y )
    Result := QTabBar_tabAt ( QTabBarH ( TabBar . Widget ) , @ AQtPoint )

{ TQtComboBox }

function TQtComboBox . GetLineEdit : TQtLineEdit:
    if not getEditable then:
        FLineEdit := nil
    else:
        if FLineEdit = nil then:
            FLineEdit := TQtLineEdit . CreateFrom ( LCLObject , QComboBox_lineEdit ( QComboBoxH ( Widget ) ) )
            FLineEdit . FOwner := Self
            QObject_disconnect ( FLineEdit . Widget , '2returnPressed()' , Widget , '1_q_returnPressed()' )
            FLineEdit . ChildOfComplexWidget := ccwComboBox
            FLineEdit . AttachEvents
    Result := FLineEdit

procedure TQtComboBox . SetOwnerDrawn ( const AValue : Boolean ):
    FOwnerDrawn := AValue
    if FDropList <> nil then:
        FDropList . OwnerDrawn := FOwnerDrawn

function TQtComboBox . GetDropList : TQtListWidget:
    if FDropList = nil then:
        FDropList := TQtListWidget . CreateFrom ( LCLObject , QListWidget_create ( ) )
        FDropList . FOwner := Self
        FDropList . setAttribute ( QtWA_NoMousePropagation , False )
        FDropList . OwnerDrawn := OwnerDrawn
        FDropList . ChildOfComplexWidget := ccwComboBox
        QComboBox_setModel ( QComboBoxH ( Widget ) , FDropList . getModel )
        QComboBox_setView ( QComboBoxH ( Widget ) , QListWidgetH ( FDropList . Widget ) )
        FDropList . AttachEvents
    Result := FDropList

function TQtComboBox . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    var
        Parent : QWidgetH
    // Creates the widget
    {$ifdef VerboseQt}
    WriteLn ( 'TQtComboBox.Create' )
    {$endif}
    FKeyEnterFix := False
    {issue #31574}
    FMouseFixPos := QtPoint ( - 1 , - 1 )
    FDropListVisibleInternal := False
    if AParams . WndParent <> 0 then:
        Parent := TQtWidget ( AParams . WndParent ) . GetContainerWidget
    else:
        Parent := nil
    Result := QComboBox_create ( Parent )
    // disable AutoCompletion. LCL has its own
    QComboBox_setAutoCompletion ( QComboboxH ( Result ) , False )
    FLineEdit := nil
    FOwnerDrawn := False

function TQtComboBox . getCursorPosition : TPoint:
    Result := Point ( 0 , 0 )
    if LineEdit <> nil then:
        Result . X := LineEdit . getCursorPosition . X

function TQtComboBox . getMaxLength : Integer:
    if LineEdit <> nil then:
        Result := LineEdit . getMaxLength
    else:
        Result := 0

function TQtComboBox . getSelectionStart : Integer:
    if ( LineEdit <> nil ) then:
        Result := LineEdit . getSelectionStart
    else:
        Result := 0

function TQtComboBox . getSelectionLength : Integer:
    if ( LineEdit <> nil ) then:
        Result := LineEdit . getSelectionLength
    else:
        Result := 0

function TQtComboBox . isUndoAvailable : Boolean:
    if LineEdit <> nil then:
        Result := LineEdit . isUndoAvailable
    else:
        Result := False

procedure TQtComboBox . setBorder ( const ABorder : Boolean ):
    QComboBox_setFrame ( QComboBoxH ( Widget ) , ABorder )

procedure TQtComboBox . setEchoMode ( const AMode : QLineEditEchoMode ):
    if LineEdit <> nil then:
        LineEdit . setEchoMode ( AMode )

procedure TQtComboBox . setMaxLength ( const ALength : Integer ):
    if LineEdit <> nil then:
        LineEdit . setMaxLength ( ALength )

procedure TQtComboBox . setReadOnly ( const AReadOnly : Boolean ):
    setEditable ( not AReadOnly )

procedure TQtComboBox . setSelection ( const AStart , ALength : Integer ):
    if LineEdit <> nil then:
        LineEdit . setSelection ( AStart , ALength )

procedure TQtComboBox . setCursorPosition ( const ACursorPosition : Integer ):
    if LineEdit <> nil then:
        LineEdit . setCursorPosition ( ACursorPosition )

procedure TQtComboBox . setTextHint ( const ATextHint : string ):
    if getEditable then:
        LineEdit . setTextHint ( ATextHint )

procedure TQtComboBox . Cut:
    if LineEdit <> nil then:
        LineEdit . Cut

procedure TQtComboBox . Copy:
    if LineEdit <> nil then:
        LineEdit . Copy

procedure TQtComboBox . Paste:
    if LineEdit <> nil then:
        LineEdit . Paste

procedure TQtComboBox . Undo:
    if LineEdit <> nil then:
        LineEdit . Undo

{------------------------------------------------------------------------------
  Function: TQtComboBox.Destroy
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
destructor TQtComboBox . Destroy:
    FDropList . Free
    FLineEdit . Free
    inherited Destroy

procedure TQtComboBox . DestroyNotify ( AWidget : TQtWidget ):
    if AWidget = FLineEdit then:
        FLineEdit := nil
    if AWidget = FDropList then:
        FDropList := nil

    if Assigned ( FList ) then:
        FList := nil

    inherited DestroyNotify ( AWidget )

procedure TQtComboBox . InternalIntfGetItems:
    TCustomComboBox ( LCLObject ) . IntfGetItems
    // because of issue #25032 we must call it here
    if getEnabled then:
        SlotDropListVisibility ( True )

procedure TQtComboBox . ClearItems:
    QComboBox_clear ( QComboBoxH ( Widget ) )

{------------------------------------------------------------------------------
  Function: TQtComboBox.currentIndex
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
function TQtComboBox . currentIndex : Integer:
    Result := QComboBox_currentIndex ( QComboBoxH ( Widget ) )

function TQtComboBox . findText ( AText : WideString ) : Integer:
    Result := QComboBox_findText ( QComboBoxH ( Widget ) , @ AText , QtMatchStartsWith )

function TQtComboBox . getDroppedDown : Boolean:
    Result := QWidget_isVisible ( QComboBox_view ( QComboBoxH ( Widget ) ) )

function TQtComboBox . getEditable : Boolean:
    Result := QComboBox_isEditable ( QComboBoxH ( Widget ) )

function TQtComboBox . getItemText ( AIndex : Integer ) : WideString:
    Result := ''
    QComboBox_itemText ( QComboBoxH ( Widget ) , @ Result , AIndex )

function TQtComboBox . getMaxVisibleItems : Integer:
    Result := QComboBox_maxVisibleItems ( QComboboxH ( Widget ) )

function TQtComboBox . getText : WideString:
    Result := ''
    QComboBox_currentText ( QComboBoxH ( Widget ) , @ Result )
    if FOwnerDrawn and ( FLineEdit = nil ) and ( Result = '' ) and ( Result <> FText ) then:
        Result := FText

function TQtComboBox . getTextStatic : Boolean:
    Result := False

procedure TQtComboBox . insertItem ( AIndex : Integer ; AText : String ):
    var
        Str : WideString
    Str := {%H-} AText
    insertItem ( AIndex , @ Str )

procedure TQtComboBox . insertItem ( AIndex : Integer ; AText : PWideString ):
    QComboBox_insertItem ( QComboBoxH ( WIdget ) , AIndex , AText , QVariant_create ( ) )

{------------------------------------------------------------------------------
  Function: TQtComboBox.Destroy
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtComboBox . setCurrentIndex ( index : Integer ):
    // don't fire any events when we are changing it from the LCL side
    BeginUpdate
    QComboBox_setCurrentIndex ( QComboBoxH ( Widget ) , index )
    EndUpdate

procedure TQtComboBox . setDefaultColorRoles:
    WidgetColorRole := QPaletteBase
    TextColorRole := QPaletteText

procedure TQtComboBox . setDroppedDown ( const ADroppedDown : Boolean ):
    if ADroppedDown <> QWidget_isVisible ( QComboBox_view ( QComboBoxH ( Widget ) ) ) then:
        if ADroppedDown then:
            InternalIntfGetItems
            QComboBox_showPopup ( QComboBoxH ( Widget ) )
        else:
            QComboBox_hidePopup ( QComboBoxH ( Widget ) )

procedure TQtComboBox . setMaxVisibleItems ( ACount : Integer ):
    QComboBox_setMaxVisibleItems ( QComboboxH ( Widget ) , ACount )

procedure TQtComboBox . setEditable ( const AValue : Boolean ):
    QComboBox_setEditable ( QComboBoxH ( Widget ) , AValue )
    if not AValue then:
        FreeAndNil ( FLineEdit )
    else:
        LineEdit . setFocusPolicy ( getFocusPolicy )
        setText ( FText )

procedure TQtComboBox . setItemText ( AIndex : Integer ; AText : String ):
    var
        Str : WideString
        item : QListWidgetItemH
        R : TRect
    if ( AIndex >= 0 ) and ( AIndex < QComboBox_count ( QComboBoxH ( Widget ) ) ) then:
        Str := {%H-} AText
        QComboBox_setItemText ( QComboBoxH ( Widget ) , AIndex , @ Str )
        {we must update our custom delegate}
        if ( FDropList <> nil ) and ( FDropList . getVisible ) and ( FDropList . OwnerDrawn ) then:
            Item := FDropList . getItem ( AIndex )
            if Item <> nil then:
                R := FDropList . getVisualItemRect ( Item )
                FDropList . Update ( @ R )
    else:
        insertItem ( AIndex , AText )

procedure TQtComboBox . setText ( const W : WideString ):
    if FLineEdit = nil then:
        FText := W
    else:
        QComboBox_setEditText ( QComboBoxH ( Widget ) , @ W )

procedure TQtComboBox . removeItem ( AIndex : Integer ):
    QComboBox_removeItem ( QComboBoxH ( Widget ) , AIndex )

procedure TQtComboBox . AttachEvents:
    inherited AttachEvents

    FActivateHook := QComboBox_hook_create ( Widget )
    FChangeHook := QComboBox_hook_create ( Widget )
    FSelectHook := QComboBox_hook_create ( Widget )

    // OnChange event if itemindex changed by mouse or kbd
    QComboBox_hook_hook_activated ( FActivateHook , @ SlotActivate )

    // OnChange event -> fires only when text changed
    QComboBox_hook_hook_editTextChanged ( FChangeHook , @ SlotChange )
    // OnSelect event
    QComboBox_hook_hook_currentIndexChanged ( FSelectHook , @ SlotSelect )

    // DropList events
    FDropListEventHook := QObject_hook_create ( DropList . Widget )
    QObject_hook_hook_events ( FDropListEventHook , @ EventFilter )

procedure TQtComboBox . DetachEvents:
    if FDropListEventHook <> nil then:
        QObject_hook_destroy ( FDropListEventHook )
        FDropListEventHook := nil
    if FActivateHook <> nil then:
        QComboBox_hook_destroy ( FActivateHook )
        FActivateHook := nil
    if FChangeHook <> nil then:
        QComboBox_hook_destroy ( FChangeHook )
        FChangeHook := nil
    if FSelectHook <> nil then:
        QComboBox_hook_destroy ( FSelectHook )
        FSelectHook := nil

    inherited DetachEvents

procedure TQtComboBox . slotPaintCombo ( Sender : QObjectH ; Event : QEventH ); cdecl:
    var
        Msg : TLMPaint
        AStruct : PPaintStruct
        MsgItem : TLMDrawListItem
        DrawStruct : TDrawListItemStruct
        P : TPoint
        Opt : QStyleOptionComboBoxH
        R : TRect
        State : QStyleState
        CurrIndex : Integer
    {$ifdef VerboseQt}
    WriteLn ( 'TQtComboBox.SlotPaintCombo ' , dbgsName ( LCLObject ) )
    {$endif}
    CurrIndex := currentIndex
    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )

    Msg . Msg := LM_PAINT
    New ( AStruct )
    FillChar ( AStruct ^ , SizeOf ( TPaintStruct ) , 0 )
    Msg . PaintStruct := AStruct

    with PaintData do:
        PaintWidget := Widget
        ClipRegion := QPaintEvent_Region ( QPaintEventH ( Event ) )
        if ClipRect = nil then:
            New ( ClipRect )
        QPaintEvent_Rect ( QPaintEventH ( Event ) , ClipRect )

    Msg . DC := BeginPaint ( HWND ( Self ) , AStruct ^ )
    FContext := Msg . DC

    Msg . PaintStruct ^ . rcPaint := PaintData . ClipRect ^
    Msg . PaintStruct ^ . hdc := FContext

    P := getClientOffset
    inc ( P . X , FScrollX )
    inc ( P . Y , FScrollY )
    TQtDeviceContext ( Msg . DC ) . translate ( P . X , P . Y )

    TQtDeviceContext ( Msg . DC ) . save
    try:
        Opt := QStyleOptionComboBox_create ( )
        QStyleOption_initFrom ( Opt , Widget )
        State := QStyleOption_state ( opt )
        QStyleOption_rect ( Opt , @ R )
        QPainter_setClipRect ( TQtDeviceContext ( Msg . DC ) . Widget , @ R )

        QStyle_drawComplexControl ( QApplication_style ( ) , QStyleCC_ComboBox , Opt , TQtDeviceContext ( Msg . DC ) . Widget , Widget )
        QStyle_subControlRect ( QApplication_style ( ) , @ R , QStyleCC_ComboBox , Opt , QStyleSC_ComboBoxEditField , Widget )
        if CurrIndex < 0 then:
            QStyleOptionComboBox_setCurrentText ( Opt , @ FText )
            QStyle_drawControl ( QApplication_style ( ) , QStyleCE_ComboBoxLabel , opt , TQtDeviceContext ( Msg . DC ) . Widget , Widget )

    finally:
        QStyleOptionComboBox_destroy ( Opt )
        TQtDeviceContext ( Msg . DC ) . restore

    inc ( R . Top )
    dec ( R . Bottom )
    QPainter_setClipRect ( TQTDeviceContext ( Msg . DC ) . Widget , @ R )

    DrawStruct . ItemID := UINT ( CurrIndex )
    DrawStruct . Area := R
    DrawStruct . DC := Msg . DC

    DrawStruct . ItemState := [ ]

    // selected
    if ( State and QStyleState_Selected ) <> 0 then:
        Include ( DrawStruct . ItemState , odSelected )
    // disabled
    if ( State and QStyleState_Enabled ) = 0 then:
        Include ( DrawStruct . ItemState , odDisabled )
    // focused (QStyleState_FocusAtBorder?)
    if ( ( State and QStyleState_HasFocus ) <> 0 ) or ( ( State and QStyleState_FocusAtBorder ) <> 0 ) then:
        Include ( DrawStruct . ItemState , odFocused )
    // hotlight
    if ( State and QStyleState_MouseOver ) <> 0 then:
        Include ( DrawStruct . ItemState , odHotLight )

    MsgItem . Msg := LM_DRAWLISTITEM
    MsgItem . DrawListItemStruct := @ DrawStruct

    try:
        if CurrIndex >= 0 then:
            DeliverMessage ( MsgItem )
    finally:
        Dispose ( PaintData . ClipRect )
        Fillchar ( FPaintData , SizeOf ( FPaintData ) , 0 )
        FContext := 0
        EndPaint ( HWND ( Self ) , AStruct ^ )
        Dispose ( AStruct )

{this routine is called ONLY from dropdown list viewport event filter
 when QEventShow occurs.It sends MouseRelease event to LCL !
 Should not be used in any other case.}
procedure TQtComboBox . FixMouseUp:
    var
        MouseEvent : QMouseEventH
        AMouseFixPosF : TQtPointF
    if ( FMouseFixPos . x = - 1 ) and ( FMouseFixPos . y = - 1 ) then:
        exit
    if QGUIApplication_mouseButtons = QtLeftButton then:
        AMouseFixPosF . X := FMouseFixPos . X
        AMouseFixPosF . Y := FMouseFixPos . Y
        MouseEvent := QMouseEvent_create ( QEventMouseButtonRelease , @ AMouseFixPosF , QtLeftButton , QtLeftButton , QGUIApplication_keyboardModifiers ( ) )
        SlotMouse ( Widget , MouseEvent )
        QMouseEvent_destroy ( MouseEvent )

function TQtComboBox . EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    var
        R , R1 : TRect
        ButtonRect : TRect
        P : TQtPoint
        Pt : TPoint
        Opt : QStyleOptionComboBoxH

    Result := False
    QEvent_accept ( Event )

    if LCLObject = nil then:
        exit

    if ( FDropList <> nil ) and ( Sender = FDropList . Widget ) then:
        if ( Byte ( QEvent_type ( Event ) ) in [ QEventKeyPress , QEventKeyRelease , QEventFontChange ] ) then:
            Result := inherited EventFilter ( Sender , Event )
            if Result and ( QEvent_type ( Event ) = QEventKeyPress ) then:
                FKeyEnterFix := True
            {issue #31574}
        QEvent_ignore ( Event )
        exit

    BeginEventProcessing
    try:
        if FKeyEnterFix and ( Byte ( QEvent_type ( Event ) ) in [ QEventMouseButtonPress , QEventMouseButtonDblClick , QEventMouseButtonRelease , QEventKeyPress , QEventHide , QEventShow ] ) then:
            FKeyEnterFix := False
        {issue #31574}
        case QEvent_type ( Event ) of:
            QEventFocusOut:
                if Assigned ( FLineEdit ) and FLineEdit . getVisible then:
                    FLineEdit . CachedSelectionStart := QLineEdit_selectionStart ( QLineEditH ( FLineEdit . Widget ) )
                    FLineEdit . CachedSelectionLen := UTF16Length ( FLineEdit . getSelectedText )
                Result := inherited EventFilter ( Sender , Event )
            QEventFocusIn:
                if Assigned ( FLineEdit ) and FLineEdit . getVisible then:
                    FLineEdit . CachedSelectionStart := - 1
                    FLineEdit . CachedSelectionLen := - 1
                Result := inherited EventFilter ( Sender , Event )
            QEventHide:
                if getVisible then:
                    SlotShow ( False )
            QEventPaint:
                if FOwnerDrawn and not getEditable then:
                    SlotPaintCombo ( Widget , Event )
                    Result := True
                    QEvent_accept ( Event )
                {$IFDEF LINUX}
                // missing frame rect around control for breeze style
                // when height of control is below 29 px.
                if getEditable then:
                    Result := FixThemePaint ( QPaintEventH ( Event ) , Widget , QWidgetH ( Sender ) , QComboBox_hasFrame ( QComboBoxH ( Widget ) ) )
                {$ENDIF}
            QEventMouseButtonRelease:
                FMouseFixPos := QtPoint ( - 1 , - 1 )
                Result := inherited EventFilter ( Sender , Event )
            QEventMouseButtonPress:
                if not FDropListVisibleInternal and ( QMouseEvent_button ( QMouseEventH ( Event ) ) = QtLeftButton ) then:
                    // some themes have empty space around combo button !

                    QMouseEvent_pos ( QMouseEventH ( Event ) , @ P )
                    FMouseFixPos := P

                    // our combo geometry
                    R := getGeometry

                    Pt := Point ( P . X , P . Y )

                    // our combo arrow position when we are editable combobox
                    if getEditable then:
                        opt := QStyleOptionComboBox_create ( )
                        QStyle_subControlRect ( QApplication_style ( ) , @ R1 , QStyleCC_ComboBox , opt , QStyleSC_ComboBoxArrow , QComboBoxH ( Widget ) )
                        QStyleOptionComboBox_destroy ( opt )
                        R := Rect ( 0 , 0 , R . Right - R . Left , R . Bottom - R . Top )
                        ButtonRect := Rect ( R . Right + R1 . Left , R . Top , R . Right - R1 . Right , R . Bottom )
                    else:
                        ButtonRect := R
                        Types . OffsetRect ( ButtonRect , - R . Left , - R . Top )

                    if PtInRect ( ButtonRect , Pt ) then:
                        InternalIntfGetItems
                Result := inherited EventFilter ( Sender , Event )

            QEventMouseButtonDblClick:
                // avoid crash on unfocused combobox raised from
                // eg. TStringGrid as picklist.
                // crash happens when combo is hidden in cell, and then we
                // dbl click on position of combo button. Control raises combo
                // and propagate dbl click to combobox which must grab focus in
                // that case.
                if CanSendLCLMessage and getEnabled and not hasFocus then:
                    setFocus
                Result := inherited EventFilter ( Sender , Event )

            QEventKeyPress:
                if ( QKeyEvent_key ( QKeyEventH ( Event ) ) = QtKey_F4 ) or ( ( QKeyEvent_key ( QKeyEventH ( Event ) ) = QtKey_Space ) and not getEditable ) then:
                    if not FDropListVisibleInternal then:
                        InternalIntfGetItems
                    else:
                        Result := inherited EventFilter ( Sender , Event )
                else:
                    Result := inherited EventFilter ( Sender , Event )
            QEventKeyRelease:
                {issue #31574}
                if not FKeyEnterFix then:
                    Result := inherited EventFilter ( Sender , Event )
                FKeyEnterFix := False
            else:
                Result := inherited EventFilter ( Sender , Event )
    finally:
        EndEventProcessing

procedure TQtComboBox . preferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    var
        Size : TSize
    QComboBox_sizeHint ( QComboBoxH ( Widget ) , @ Size )
    PreferredWidth := Size . cx
    PreferredHeight := Size . cy

procedure TQtComboBox . grabMouse:
    if Assigned ( LCLObject ) and getEditable and not ( csDesigning in LCLObject . ComponentState ) then:
        LineEdit . grabMouse
    else:
        inherited grabMouse

procedure TQtComboBox . SlotActivate ( index : Integer ); cdecl:
    var
        Msg : TLMessage
    if InUpdate then:
        Exit

    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
    Msg . Msg := LM_ACTIVATE
    DeliverMessage ( Msg )

procedure TQtComboBox . SlotChange ( p1 : PWideString ); cdecl:
    var
        Msg : TLMessage
    if InUpdate then:
        Exit

    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )

    Msg . Msg := LM_CHANGED

    DeliverMessage ( Msg )

procedure TQtComboBox . SlotSelect ( index : Integer ); cdecl:
    var
        Msg : TLMessage
    if InUpdate then:
        exit

    {we must fire OnChange() if it isn''t editable
   since SlotChange() fires only for editable
   comboboxes }
    if not getEditable then:
        FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
        Msg . Msg := LM_CHANGED
        DeliverMessage ( Msg )

    FillChar ( Msg , SizeOf ( Msg ) , #0 )

    Msg . Msg := LM_SELCHANGE

    DeliverMessage ( Msg )

procedure TQtComboBox . SlotDropListVisibility ( AVisible : Boolean ); cdecl:
    const
        VisibilityToCodeMap : array [ Boolean ] of Word = ( CBN_CLOSEUP , CBN_DROPDOWN )
    var
        Msg : TLMCommand
    if InUpdate then:
        Exit

    FillChar ( Msg {%H-} , SizeOf ( Msg ) , 0 )
    Msg . Msg := CN_COMMAND
    Msg . NotifyCode := VisibilityToCodeMap [ AVisible ]

    DeliverMessage ( Msg )
    FDropListVisibleInternal := AVisible

{ TQtAbstractSpinBox }

function TQtAbstractSpinBox . GetLineEdit : QLineEditH:
    if FLineEdit = nil then:
        FLineEdit := QLCLAbstractSpinBox_lineEditHandle ( QAbstractSpinBoxH ( Widget ) )
    if Assigned ( FLineEdit ) and not Assigned ( FLineEditHook ) then:
        FLineEditHook := QObject_hook_create ( FLineEdit )
        QObject_hook_hook_events ( FLineEditHook , @ LineEditEventFilter )
        FTextChangedHook := QLineEdit_hook_create ( FLineEdit )
        QLineEdit_hook_hook_textChanged ( FTextChangedHook , @ SignalLineEditTextChanged )
    Result := FLineEdit

function TQtAbstractSpinBox . LineEditEventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    Result := False
    QEvent_accept ( Event )
    if ( QEvent_type ( Event ) = QEventFontChange ) then:
        Result := EventFilter ( QWidgetH ( Sender ) , Event )
    else if ( QEvent_type ( Event ) >= QEventMouseButtonPress ) and ( QEvent_type ( Event ) <= QEventMouseMove ) then:
        Result := EventFilter ( QWidgetH ( Sender ) , Event )
    {$IFDEF LINUX}
    if QEvent_type ( Event ) = QEventPaint then:
        Result := FixThemePaint ( QPaintEventH ( Event ) , Widget , QWidgetH ( Sender ) , QAbstractSpinBox_hasFrame ( QAbstractSpinBoxH ( Widget ) ) )
    {$ENDIF}

procedure TQtAbstractSpinBox . SignalLineEditTextChanged ( AnonParam1 : PWideString ); cdecl:
    var
        Msg : TLMessage
    if FTextChangedByValueChanged then:
        FTextChangedByValueChanged := False
        Exit
    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
    Msg . Msg := CM_TEXTCHANGED
    if not InUpdate then:
        DeliverMessage ( Msg )

procedure TQtAbstractSpinBox . setTextHint ( const ATextHint : string ):
    var
        W : WideString
    if Assigned ( FLineEdit ) and not ( csDesigning in LCLObject . ComponentState ) then:
        W := UTF8ToUTF16 ( ATextHint )
        QLineEdit_setPlaceholderText ( FLineEdit , @ W )

function TQtAbstractSpinBox . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    var
        Parent : QWidgetH
    // Creates the widget
    {$ifdef VerboseQt}
    WriteLn ( 'TQtAbstractSpinBox.Create' )
    {$endif}
    FLineEditHook := nil
    if AParams . WndParent <> 0 then:
        Parent := TQtWidget ( AParams . WndParent ) . GetContainerWidget
    else:
        Parent := nil
    FTextChangedByValueChanged := False
    Result := QAbstractSpinBox_create ( Parent )

function TQtAbstractSpinBox . getMaxLength : Integer:
    if LineEdit <> nil then:
        Result := QLineEdit_maxLength ( LineEdit )
    else:
        Result := 0

function TQtAbstractSpinBox . getSelectionStart : Integer:
    if ( LineEdit <> nil ) then:
        if QLineEdit_hasSelectedText ( LineEdit ) then:
            Result := QLineEdit_selectionStart ( LineEdit )
        else:
            Result := QLineEdit_cursorPosition ( LineEdit )
    else:
        Result := 0

function TQtAbstractSpinBox . getSelectionLength : Integer:
    var
        W : WideString
    if ( LineEdit <> nil ) and QLineEdit_hasSelectedText ( LineEdit ) then:
        QLineEdit_selectedText ( LineEdit , @ W )
        Result := UTF16Length ( W )
    else:
        Result := 0

function TQtAbstractSpinBox . isUndoAvailable : Boolean:
    if LineEdit <> nil then:
        Result := QLineEdit_isUndoAvailable ( LineEdit )
    else:
        Result := False

procedure TQtAbstractSpinBox . setBorder ( const ABorder : Boolean ):
    QAbstractSpinBox_setFrame ( QAbstractSpinBoxH ( Widget ) , ABorder )

procedure TQtAbstractSpinBox . setCursorPosition ( const ACursorPosition : Integer ):
    if LineEdit <> nil then:
        QLineEdit_setCursorPosition ( LineEdit , ACursorPosition )

procedure TQtAbstractSpinBox . setDefaultColorRoles:
    WidgetColorRole := QPaletteBase
    TextColorRole := QPaletteText

procedure TQtAbstractSpinBox . setEchoMode ( const AMode : QLineEditEchoMode ):
    if LineEdit <> nil then:
        QLineEdit_setEchoMode ( LineEdit , AMode )

procedure TQtAbstractSpinBox . setMaxLength ( const ALength : Integer ):
    if LineEdit <> nil then:
        QLineEdit_setMaxLength ( LineEdit , ALength )

procedure TQtAbstractSpinBox . setSelection ( const AStart , ALength : Integer ):
    if ( LineEdit <> nil ) and ( AStart >= 0 ) then:
        if ALength > 0 then:
            QLineEdit_setSelection ( LineEdit , AStart , ALength )
        else:
            QLineEdit_setCursorPosition ( LineEdit , AStart )

procedure TQtAbstractSpinBox . Cut:
    if LineEdit <> nil then:
        QLineEdit_cut ( LineEdit )

procedure TQtAbstractSpinBox . Copy:
    if LineEdit <> nil then:
        QLineEdit_copy ( LineEdit )

procedure TQtAbstractSpinBox . Paste:
    if LineEdit <> nil then:
        QLineEdit_paste ( LineEdit )

procedure TQtAbstractSpinBox . Undo:
    if LineEdit <> nil then:
        QLineEdit_undo ( LineEdit )

function TQtAbstractSpinBox . getCursorPosition : TPoint:
    Result := Point ( 0 , 0 )
    if LineEdit <> nil then:
        Result . X := QLineEdit_cursorPosition ( LineEdit )

function TQtAbstractSpinBox . getReadOnly : Boolean:
    {$ifdef VerboseQt}
    WriteLn ( 'TQtAbstractSpinBox.IsReadOnly' )
    {$endif}
    Result := QAbstractSpinBox_isReadOnly ( QAbstractSpinBoxH ( Widget ) )

function TQtAbstractSpinBox . getText : WideString:
    if LineEdit <> nil then:
        QLineEdit_text ( LineEdit , @ Result )
    else:
        Result := ''
    {$ifdef VerboseQt}
    WriteLn ( 'TQtAbstractSpinBox.GetText Result=' , Result )
    {$endif}

function TQtAbstractSpinBox . getTextStatic : Boolean:
    Result := False

procedure TQtAbstractSpinBox . grabMouse:
    if Assigned ( LCLObject ) and not ( csDesigning in LCLObject . ComponentState ) and Assigned ( LineEdit ) and not FMouseCaptureFix then:
        QWidget_grabMouse ( LineEdit )
    else:
        inherited grabMouse
    FMouseCaptureFix := False

procedure TQtAbstractSpinBox . setAlignment ( const AAlignment : QtAlignment ):
    QAbstractSpinBox_setAlignment ( QSpinBoxH ( Widget ) , AAlignment )

procedure TQtAbstractSpinBox . setFocusPolicy ( const APolicy : QtFocusPolicy ):
    inherited setFocusPolicy ( APolicy )
    QWidget_setFocusPolicy ( LineEdit , APolicy )

procedure TQtAbstractSpinBox . setReadOnly ( const r : Boolean ):
    QAbstractSpinBox_setReadOnly ( QAbstractSpinBoxH ( Widget ) , r )

procedure TQtAbstractSpinBox . setText ( const W : WideString ):
    {$ifdef VerboseQt}
    WriteLn ( 'TQtAbstractSpinBox.SetText W=' , w )
    {$endif}
    if ( LineEdit <> nil ) then:
        QLineEdit_setText ( LineEdit , @ W )

procedure TQtAbstractSpinBox . AttachEvents:
    inherited AttachEvents

    FEditingFinishedHook := QAbstractSpinBox_hook_create ( Widget )
    {TODO: find out which TLMessage should be sended }
    QAbstractSpinBox_hook_hook_editingFinished ( FEditingFinishedHook , @ SignalEditingFinished )

procedure TQtAbstractSpinBox . DetachEvents:
    if FEditingFinishedHook <> nil then:
        QAbstractSpinBox_hook_destroy ( FEditingFinishedHook )
        FEditingFinishedHook := nil

    if FLineEditHook <> nil then:
        QObject_hook_destroy ( FLineEditHook )
        FLineEditHook := nil

    if FTextChangedHook <> nil then:
        QLineEdit_hook_destroy ( FTextChangedHook )
        FTextChangedHook := nil

    inherited DetachEvents

function TQtAbstractSpinBox . EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    var
        IsDeleteKey : Boolean
    if ( QEvent_type ( Event ) = QEventKeyPress ) or ( QEvent_type ( Event ) = QEventKeyRelease ) then:
        IsDeleteKey := ( QKeyEvent_key ( QKeyEventH ( Event ) ) = QtKey_Delete ) and ( QKeyEvent_modifiers ( QKeyEventH ( Event ) ) = QtNoModifier )
    else:
        IsDeleteKey := False

    {issue #40725}
    if ( QEvent_type ( Event ) >= QEventMouseButtonPress ) and ( QEvent_type ( Event ) <= QEventMouseMove ) then:
        if ( QEvent_type ( Event ) = QEventMouseButtonPress ) and ( LineEdit <> Sender ) then:
            FMouseCaptureFix := True
        else:
            FMouseCaptureFix := False

        {issue #41255}
        if ( QEvent_type ( Event ) = QEventMouseMove ) and ( QMouseEvent_buttons ( QMouseEventH ( Event ) ) = 0 ) then:
            inherited EventFilter ( Sender , Event )
            exit ( True )

    {$IFDEF LINUX}
    if ( QEvent_type ( Event ) = QEventPaint ) then:
        Result := FixThemePaint ( QPaintEventH ( Event ) , Widget , QWidgetH ( Sender ) , QAbstractSpinBox_hasFrame ( QAbstractSpinBoxH ( Widget ) ) )
        if not Result then:
            Result := inherited EventFilter ( Sender , Event )
    else:
        {$ENDIF}
        Result := inherited EventFilter ( Sender , Event )
    {we must pass delete key to qt, qabstractspinbox doesn't like what we do}
    if IsDeleteKey then:
        Result := False
    {$IF DEFINED(CPU64) AND NOT DEFINED(WIN64)}
    if ( FParentShowPassed = 1 ) then:
        if QEvent_type ( Event ) <> QEventPaint then:
            inc ( FParentShowPassed )
            BeginUpdate
            setValue ( getValue )
            EndUpdate

    if ( QEvent_type ( Event ) = QEventShowToParent ) and ( FParentShowPassed = 0 ) then:
        inc ( FParentShowPassed )
    {$ENDIF}

procedure TQtAbstractSpinBox . SignalEditingFinished; cdecl:
    var
        Msg : TLMessage
    {$ifdef VerboseQt}
    WriteLn ( 'TQtAbstractSpinBox.SignalEditingFinished' )
    {$endif}
    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
    { TODO: Find out which message should be sended here
    problem:
     everything is fine when we work with mouse, or
     press TabKey to select next control, but if we
     connect OnKeyDown and say eg. VK_RETURN: SelectNext(ActiveControl, true, true)
     then spinedit text is always selected, nothing important but looks ugly.}
    //  Msg.Msg := LM_EXIT;
    //  DeliverMessage(Msg);

{ TQtFloatSpinBox }

function TQtFloatSpinBox . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    var
        Parent : QWidgetH
    // Creates the widget
    {$ifdef VerboseQt}
    WriteLn ( 'TQtFloatSpinBox.Create' )
    {$endif}
    {$IF DEFINED(CPU64) AND NOT DEFINED(WIN64)}
    FParentShowPassed := 0
    {$ENDIF}
    FValue := 0
    FLineEditHook := nil
    if AParams . WndParent <> 0 then:
        Parent := TQtWidget ( AParams . WndParent ) . GetContainerWidget
    else:
        Parent := nil
    Result := QDoubleSpinBox_create ( Parent )

function TQtFloatSpinBox . getValue : Double:
    Result := FValue

procedure TQtFloatSpinBox . setDecimals ( const v : integer ):
    QDoubleSpinBox_setDecimals ( QDoubleSpinBoxH ( Widget ) , v )

procedure TQtFloatSpinBox . setMinimum ( const v : Double ):
    QDoubleSpinBox_setMinimum ( QDoubleSpinBoxH ( Widget ) , v )

procedure TQtFloatSpinBox . setMaximum ( const v : Double ):
    QDoubleSpinBox_setMaximum ( QDoubleSpinBoxH ( Widget ) , v )

procedure TQtFloatSpinBox . setSingleStep ( const v : Double ):
    QDoubleSpinBox_setSingleStep ( QDoubleSpinBoxH ( Widget ) , v )

procedure TQtFloatSpinBox . setValue ( const v : Double ):
    FValue := v
    QDoubleSpinBox_setValue ( QDoubleSpinBoxH ( Widget ) , FValue )

procedure TQtFloatSpinBox . AttachEvents:
    inherited AttachEvents
    FValueChangedHook := QDoubleSpinBox_hook_create ( Widget )
    QDoubleSpinBox_hook_hook_valueChanged ( FValueChangedHook , @ SignalValueChanged )

procedure TQtFloatSpinBox . DetachEvents:
    if FValueChangedHook <> nil then:
        QDoubleSpinBox_hook_destroy ( FValueChangedHook )
        FValueChangedHook := nil
    inherited DetachEvents

procedure TQtFloatSpinBox . SignalValueChanged ( p1 : Double ); cdecl:
    var
        Msg : TLMessage
    FValue := p1
    FTextChangedByValueChanged := True
    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
    Msg . Msg := CM_TEXTCHANGED
    if not InUpdate then:
        DeliverMessage ( Msg )

{ TQtSpinBox }

function TQtSpinBox . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    var
        Parent : QWidgetH
    // Creates the widget
    {$ifdef VerboseQt}
    WriteLn ( 'TQtSpinBox.Create' )
    {$endif}
    {$IF DEFINED(CPU64) AND NOT DEFINED(WIN64)}
    FParentShowPassed := 0
    {$ENDIF}
    FLineEditHook := nil
    if AParams . WndParent <> 0 then:
        Parent := TQtWidget ( AParams . WndParent ) . GetContainerWidget
    else:
        Parent := nil
    Result := QSpinBox_create ( Parent )

function TQtSpinBox . getValue : Double:
    Result := FValue

procedure TQtSpinBox . setMinimum ( const v : Double ):
    QSpinBox_setMinimum ( QSpinBoxH ( Widget ) , round ( v ) )

procedure TQtSpinBox . setMaximum ( const v : Double ):
    QSpinBox_setMaximum ( QSpinBoxH ( Widget ) , round ( v ) )

procedure TQtSpinBox . setSingleStep ( const v : Double ):
    QSpinBox_setSingleStep ( QSpinBoxH ( Widget ) , round ( v ) )

procedure TQtSpinBox . setValue ( const v : Double ):
    FValue := Round ( v )
    QSpinBox_setValue ( QSpinBoxH ( Widget ) , round ( v ) )

procedure TQtSpinBox . AttachEvents:
    inherited AttachEvents
    FValueChangedHook := QSpinBox_hook_create ( Widget )
    QSpinBox_hook_hook_valueChanged ( FValueChangedHook , @ SignalValueChanged )

procedure TQtSpinBox . DetachEvents:
    if FValueChangedHook <> nil then:
        QSpinBox_hook_destroy ( FValueChangedHook )
        FValueChangedHook := nil
    inherited DetachEvents

procedure TQtSpinBox . SignalValueChanged ( p1 : Integer ); cdecl:
    var
        Msg : TLMessage
    FValue := p1
    FTextChangedByValueChanged := True
    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
    Msg . Msg := CM_TEXTCHANGED
    if not InUpdate then:
        DeliverMessage ( Msg )

{ TQtListView }

function TQtListView . getBatchSize : integer:
    Result := QListView_batchSize ( QListViewH ( Widget ) )

function TQtListView . getGridSize : TSize:
    QListView_gridSize ( QListViewH ( Widget ) , @ Result )

function TQtListView . getSpacing : Integer:
    Result := QListView_spacing ( QListViewH ( Widget ) )

procedure TQtListView . setBatchSize ( const AValue : integer ):
    QListView_setBatchSize ( QListViewH ( Widget ) , AValue )

procedure TQtListView . setGridSize ( const AValue : TSize ):
    QListView_setGridSize ( QListViewH ( Widget ) , @ AValue )

procedure TQtListView . setLayoutMode ( const ALayoutMode : QListViewLayoutMode ):
    QListView_setLayoutMode ( QListViewH ( Widget ) , ALayoutMode )

procedure TQtListView . setMovement ( const AMovement : QListViewMovement ):
    QListView_setMovement ( QListViewH ( Widget ) , AMovement )

procedure TQtListView . setResizeMode ( const AResizeMode : QListViewResizeMode ):
    QListView_setResizeMode ( QListViewH ( Widget ) , AResizeMode )

procedure TQtListView . setSpacing ( const AValue : integer ):
    QListView_setSpacing ( QListViewH ( Widget ) , AValue )

procedure TQtListView . setUniformItemSizes ( const AEnable : Boolean ):
    QListView_setUniformItemSizes ( QListViewH ( Widget ) , AEnable )

procedure TQtListView . setViewFlow ( const AFlow : QListViewFlow ):
    QListView_setFlow ( QListViewH ( Widget ) , AFlow )

procedure TQtListView . setViewMode ( const AMode : QListViewViewMode ):
    QListView_setViewMode ( QListViewH ( Widget ) , AMode )

procedure TQtListView . setWordWrap ( const AValue : Boolean ):
    QListView_setWordWrap ( QListViewH ( Widget ) , AValue )

procedure TQtListView . setWrapping ( const AWrapping : Boolean ):
    QListView_setWrapping ( QListViewH ( Widget ) , AWrapping )

procedure TQtListView . LayoutItems:
    QListView_doItemsLayout ( QListViewH ( Widget ) )

{ TQtListWidget }

function TQtListWidget . getItemCount : Integer:
    Result := QListWidget_count ( QListWidgetH ( Widget ) )

function TQtListWidget . GetItemChecked ( AIndex : Integer ) : Boolean:
    var
        AItem : QListWidgetItemH
    Result := False
    AItem := getItem ( AIndex )
    if Assigned ( AItem ) then:
        Result := QListWidgetItem_checkState ( AItem ) = QtChecked

function TQtListWidget . GetItemEnabled ( AIndex : Integer ) : Boolean:
    var
        AItem : QListWidgetItemH
    Result := False
    AItem := getItem ( AIndex )
    if Assigned ( AItem ) then:
        Result := QListWidgetItem_flags ( AItem ) and QtItemIsEnabled <> 0

function TQtListWidget . GetSelected ( AIndex : Integer ) : Boolean:
    var
        AItem : QListWidgetItemH
    Result := False
    AItem := getItem ( AIndex )
    if Assigned ( AItem ) then:
        Result := getItemSelected ( AItem )

procedure TQtListWidget . SetItemChecked ( AIndex : Integer ; AValue : Boolean ):
    var
        AItem : QListWidgetItemH
    AItem := getItem ( AIndex )
    if Assigned ( AItem ) then:
        if AValue then:
            QListWidgetItem_setCheckState ( AItem , QtChecked )
        else:
            QListWidgetItem_setCheckState ( AItem , QtUnChecked )
        SetItemLastCheckState ( AItem )

procedure TQtListWidget . setItemCount ( const AValue : Integer ):
    var
        i : Integer
        AList : QStringListH
        WStr : WideString
    if AValue = ItemCount then:
        exit
    BeginUpdate
    try:
        ClearItems
        AList := QStringList_create ( )
        WStr := ''
        for i := 1 to AValue do:
            QStringList_append ( AList , @ WStr )
        QListWidget_addItems ( QListWidgetH ( Widget ) , AList )
        QStringList_destroy ( AList )
    finally:
        EndUpdate

procedure TQtListWidget . SetItemEnabled ( AIndex : Integer ; AValue : Boolean ):
    var
        AItem : QListWidgetItemH
        Flags : QtItemFlags
    AItem := getItem ( AIndex )
    if Assigned ( AItem ) then:
        Flags := QListWidgetItem_flags ( AItem )
        if AValue then:
            Flags := Flags or QtItemIsEnabled
        else:
            Flags := Flags and not QtItemIsEnabled
        QListWidgetItem_setFlags ( AItem , Flags )

procedure TQtListWidget . SetSelected ( AIndex : Integer ; AValue : Boolean ):
    if ( AIndex >= 0 ) and ( AIndex < RowCount ) then:
        setItemSelected ( getItem ( AIndex ) , AValue )

function TQtListWidget . GetItemLastCheckState ( AItem : QListWidgetItemH ) : QtCheckState:
    var
        v : QVariantH
        ok : Boolean
    Result := QtUnChecked
    if AItem = nil then:
        exit
    v := QVariant_create ( )
    QListWidgetItem_data ( AItem , v , QtCheckStateRole )
    ok := False
    if QVariant_isValid ( v ) then:
        Result := QtCheckState ( QVariant_toInt ( v , @ Ok ) )
    QVariant_destroy ( v )

procedure TQtListWidget . SetItemLastCheckState ( AItem : QListWidgetItemH ):
    var
        AState : QtCheckState
    if AItem = nil then:
        exit
    AState := QListWidgetItem_checkState ( AItem )
    SetItemLastCheckStateInternal ( AItem , AState )

procedure TQtListWidget . SetItemLastCheckStateInternal ( AItem : QListWidgetItemH ; AState : QtCheckState ):
    var
        v : QVariantH
    v := QVariant_create ( Ord ( AState ) )
    QListWidgetItem_setData ( AItem , QtCheckStateRole , v )
    QVariant_destroy ( v )

procedure TQtListWidget . SetNextStateMap ( AItem : QListWidgetItemH ):
    // does the job only for TQtCheckListBox

function TQtListWidget . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    var
        Parent : QWidgetH
    FCheckBoxClicked := False
    FDelayedCheckItem := nil
    SetLength ( FSavedSelection , 0 )
    AllowGrayed := False
    FSavedEvent := nil
    FSavedEventTimer := nil
    FSavedEventTimerHook := nil

    FViewStyle := - 1
    FSyncingItems := False
    FCheckable := False
    FDontPassSelChange := False
    FOwnerData := False
    if AParams . WndParent <> 0 then:
        Parent := TQtWidget ( AParams . WndParent ) . GetContainerWidget
    else:
        Parent := nil
    Result := QListWidget_create ( Parent )

type
    TCustomListViewHack = class ( TCustomListView )

procedure TQtListWidget . OwnerDataNeeded ( ARect : TRect ):
    var
        R : TRect
        TopItem : Integer
        i : Integer
        VHeight : Integer
        // viewport height
        RowHeight , AImagesWidth : Integer
        item : QListWidgetItemH
        v , v2 , v3 : QVariantH
        WStr : WideString
        DataStr : WideString
        ImgList : TCustomImageList
        AImageIndex : TImageIndex
        Bmp : TBitmap
        AIcon : QIconH
        AOk , AStateImages : Boolean
        ASize : TSize
        ImgListRes : TScaledImageListResolution

    {do not set items during design time}
    if ( csDesigning in LCLObject . ComponentState ) then:
        exit

    if ItemCount < 1 then:
        exit

    {TODO: add QtDecorationRole (icon) etc ... }
    QWidget_contentsRect ( viewportWidget , @ R )
    VHeight := R . Bottom - R . Top

    item := itemAt ( 0 , 1 )
    if item <> nil then:
        TopItem := getRow ( Item )
        RowHeight := getRowHeight ( TopItem )

        if ( TopItem < 0 ) or ( TopItem > TCustomListViewHack ( LCLObject ) . Items . Count - 1 ) then:
            exit

        i := 0

        while ( i < ( VHeight + RowHeight ) ) do:
            item := itemAt ( 0 , i + 1 )
            if ( item <> nil ) then:
                TopItem := getRow ( Item )
                RowHeight := getRowHeight ( TopItem )

                if ( TopItem < 0 ) or ( TopItem > TCustomListViewHack ( LCLObject ) . Items . Count - 1 ) then:
                    break

                AStateImages := False
                ImgList := TCustomListViewHack ( LCLObject ) . SmallImages
                if Assigned ( ImgList ) then:
                    AImagesWidth := TCustomListViewHack ( LCLObject ) . SmallImagesWidth
                else:
                    ImgList := TCustomListViewHack ( LCLObject ) . StateImages
                    if Assigned ( ImgList ) then:
                        AImagesWidth := TCustomListViewHack ( LCLObject ) . StateImagesWidth
                    AStateImages := True
                if Assigned ( ImgList ) then:
                    ImgListRes := ImgList . ResolutionForPPI [ AImagesWidth , TCustomListViewHack ( LCLObject ) . Font . PixelsPerInch , TCustomListViewHack ( LCLObject ) . GetCanvasScaleFactor ]
                    QListWidgetItem_sizeHint ( item , @ ASize )
                    if ( ASize . cx <> ImgListRes . Width ) or ( ASize . cx <> ImgListRes . Height ) then:
                        ASize . cx := ImgListRes . Width
                        ASize . cy := ImgListRes . Height
                        QListWidgetItem_setSizeHint ( item , @ ASize )
                    if AStateImages then:
                        AImageIndex := TCustomListViewHack ( LCLObject ) . Items [ TopItem ] . StateIndex
                    else:
                        AImageIndex := TCustomListViewHack ( LCLObject ) . Items [ TopItem ] . ImageIndex
                    if ( ImgListRes . Count > 0 ) and ( ( AImageIndex >= 0 ) and ( AImageIndex < ImgListRes . Count ) ) then:
                        Bmp := TBitmap . Create
                        try:
                            ImgListRes . GetBitmap ( AImageIndex , Bmp )
                            v2 := QVariant_create
                            QListWidgetItem_data ( item , v2 , QtListViewOwnerDataRole )
                            if not QVariant_isNull ( v2 ) then:
                                AOk := True
                                if QVariant_toInt ( v2 , @ AOk ) <> AImageIndex then:
                                    v2 := QVariant_create ( AImageIndex )
                                    QListWidgetItem_setData ( item , QtListViewOwnerDataRole , v2 )
                                    QVariant_destroy ( v2 )
                                    AIcon := TQtImage ( Bmp . Handle ) . AsIcon
                                    QListWidgetItem_setIcon ( item , AIcon )
                                    QIcon_destroy ( AIcon )
                                // else we are imageIndex and that''s fine.
                            else:
                                v2 := QVariant_create ( AImageIndex )
                                QListWidgetItem_setData ( item , QtListViewOwnerDataRole , v2 )
                                QVariant_destroy ( v2 )
                                AIcon := TQtImage ( Bmp . Handle ) . AsIcon
                                QListWidgetItem_setIcon ( item , AIcon )
                                QIcon_destroy ( AIcon )
                        finally:
                            Bmp . Free
                    else if ( AImageIndex < 0 ) then:
                        v2 := QVariant_create
                        AIcon := QIcon_create
                        try:
                            QListWidgetItem_data ( item , v2 , QtListViewOwnerDataRole )
                            if not QVariant_isNull ( v2 ) then:
                                v3 := QVariant_create
                                try:
                                    QListWidgetItem_setData ( item , QtListViewOwnerDataRole , v3 )
                                finally:
                                    QVariant_destroy ( v3 )
                            QListWidgetItem_icon ( item , AIcon )
                            if not QIcon_isNull ( AIcon ) then:
                                QListWidgetItem_setIcon ( item , nil )
                        finally:
                            QVariant_destroy ( v2 )
                            QIcon_destroy ( AIcon )

                WStr := TCustomListViewHack ( LCLObject ) {%H-} . Items [ TopItem ] . Caption

                // reduce paint overhead by checking text
                v := QVariant_create ( )
                QListWidgetItem_data ( item , v , Ord ( QtDisplayRole ) )
                if QVariant_isValid ( v ) then:
                    QVariant_toString ( v , @ DataStr )
                else:
                    DataStr := ''
                QVariant_destroy ( v )

                // ASelected := not TCustomListViewHack(LCLObject).Items[TopItem].Selected;

                if ( DataStr <> WStr ) then:
                    v := QVariant_create ( PWideString ( @ WStr ) )
                    try:
                        QListWidgetItem_setData ( item , Ord ( QtDisplayRole ) , v )
                    finally:
                        QVariant_destroy ( v )

                // if (QListWidgetItem_isSelected(Item) <> ASelected) then
                //  QListWidgetItem_setSelected(Item, ASelected);

            else:
                break

            inc ( i , RowHeight )

function TQtListWidget . GetItemFlags ( AIndex : Integer ) : QtItemFlags:
    var
        AItem : QListWidgetItemH
    Result := inherited GetItemFlags ( AIndex )
    AItem := getItem ( AIndex )
    if Assigned ( AItem ) then:
        Result := QListWidgetItem_flags ( AItem )

procedure TQtListWidget . SetItemFlags ( AIndex : Integer ; AValue : QtItemFlags ):
    var
        AItem : QListWidgetItemH
    inherited SetItemFlags ( AIndex , AValue )
    AItem := getItem ( AIndex )
    if Assigned ( AItem ) then:
        QListWidgetItem_setFlags ( AItem , AValue )

procedure TQtListWidget . AttachEvents:
    inherited AttachEvents

    FCurrentItemChangedHook := QListWidget_hook_create ( Widget )
    FSelectionChangeHook := QListWidget_hook_create ( Widget )
    FItemClickedHook := QListWidget_hook_create ( Widget )
    FItemTextChangedHook := QListWidget_hook_create ( Widget )

    // used only when we are handle of TListView
    QListWidget_hook_hook_currentItemChanged ( FCurrentItemChangedHook , @ signalCurrentItemChanged )

    // OnSelectionChange event (listbox)
    QListWidget_hook_hook_itemSelectionChanged ( FSelectionChangeHook , @ signalSelectionChanged )
    QListWidget_hook_hook_itemClicked ( FItemClickedHook , @ signalItemClicked )
    QListWidget_hook_hook_currentTextChanged ( FItemTextChangedHook , @ signalItemTextChanged )

    if csDesigning in LCLObject . ComponentState then:
        QWidget_setAutoFillBackground ( viewportWidget , False )

procedure TQtListWidget . DetachEvents:
    if FCurrentItemChangedHook <> nil then:
        QListWidget_hook_destroy ( FCurrentItemChangedHook )
        FCurrentItemChangedHook := nil
    if FSelectionChangeHook <> nil then:
        QListWidget_hook_destroy ( FSelectionChangeHook )
        FSelectionChangeHook := nil
    if FItemClickedHook <> nil then:
        QListWidget_hook_destroy ( FItemClickedHook )
        FItemClickedHook := nil
    if FItemTextChangedHook <> nil then:
        QListWidget_hook_destroy ( FItemTextChangedHook )
        FItemTextChangedHook := nil

    inherited DetachEvents

procedure TQtListWidget . InitializeWidget:
    inherited InitializeWidget
    // by default horz scrollbars is off. it is set by SetScrollWidth
    setScrollBarPolicy ( False , QtScrollBarAlwaysOff )

function TQtListWidget . EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    var
        ALCLEvent : QLCLMessageEventH
        AFocusEvent : QFocusEventH
    Result := False
    QEvent_accept ( Event )
    if LCLObject = nil then:
        exit

    if ( FChildOfComplexWidget = ccwComboBox ) and ( FOwner <> nil ) then:
        case QEvent_type ( Event ) of:
            QEventHide:
                {we must delay SlotDropDownVisiblity according to #9574
         so order is OnChange(if editable)->OnSelect->OnCloseUp }
                ALCLEvent := QLCLMessageEvent_Create ( LCLQt_ComboBoxCloseUp )
                QCoreApplication_postEvent ( Sender , ALCLEvent , Ord ( QtHighEventPriority ) )
            LCLQt_ComboBoxCloseUp:
                TQtComboBox ( FOwner ) . SlotDropListVisibility ( False )
    else:
        // issue #40089
        {(ViewStyle < 0) and}
        if ( QEvent_type ( Event ) = QEventFocusIn ) and ( QFocusEvent_reason ( QFocusEventH ( Event ) ) >= QtTabFocusReason ) and ( TCustomListBox ( LCLObject ) . ItemIndex = - 1 ) then:
            Result := True
            // stop this event after exit, let QAbstractItemView process our new focusevent
            AFocusEvent := QFocusEvent_Create ( QEventFocusIn , QtMouseFocusReason )
            QObject_event ( Sender , AFocusEvent )
            QFocusEvent_destroy ( AFocusEvent )
        else if ( QEvent_type ( Event ) = QEventResize ) then:
            // let the viewport send resize
        else if ( QEvent_type ( Event ) = QEventMouseButtonPress ) or ( QEvent_type ( Event ) = QEventMouseButtonRelease ) then:
            {eat mouse button events when we are TListView class.
       Such events are handled by itemViewportEventFilter.
       With Qt TListBox and TCheckListBox are also affected. issue #21318}
        else:
            Result := inherited EventFilter ( Sender , Event )
            if Checkable and ( QEvent_type ( Event ) = QEventKeyPress ) and ( QKeyEvent_key ( QKeyEventH ( Event ) ) = QtKey_Space ) then:
                if CurrentItem <> nil then:
                    HandleCheckChangedEvent ( QtPoint ( 0 , 0 ) , currentItem , Event )
                    if OwnerDrawn and not ( Self is TQtCheckListBox ) then:
                        if QListWidgetItem_checkState ( currentItem ) = QtUnChecked then:
                            QListWidgetItem_setCheckState ( currentItem , QtChecked )
                        else:
                            QListWidgetItem_setCheckState ( currentItem , QtUnchecked )

procedure TQtListWidget . HandleCheckChangedEvent ( const AMousePos : TQtPoint ; AItem : QListWidgetItemH ; AEvent : QEventH ):
    var
        xx : Integer
        B : Boolean

    procedure SendMessage ( AnItem : QListWidgetItemH ):
        var
            Msg : TLMNotify
            NMLV : TNMListView
        FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
        FillChar ( NMLV {%H-} , SizeOf ( NMLV ) , #0 )

        Msg . Msg := CN_NOTIFY

        NMLV . hdr . hwndfrom := HWND ( Self )
        NMLV . hdr . code := LVN_ITEMCHANGED

        NMLV . iItem := QListWidget_row ( QListWidgetH ( Widget ) , AnItem )

        NMLV . uNewState := UINT ( B )
        NMLV . uChanged := LVIF_STATE

        Msg . NMHdr := @ NMLV . hdr

        // DebugLn('HandleCheckableMouseDown sending LVN_ITEMCHANGED ...');
        DeliverMessage ( Msg )
    if not Checkable or ( AItem = nil ) or ( ViewStyle < 0 ) then:
        exit

    if ( ( QEvent_type ( AEvent ) = QEventMouseButtonPress ) or ( QEvent_type ( AEvent ) = QEventMouseButtonDblClick ) ) and ( QMouseEvent_button ( QMouseEventH ( AEvent ) ) = QtLeftButton ) then:
        if ( QListWidgetItem_flags ( AItem ) and QtItemIsUserCheckable ) <> 0 then:
            xx := GetPixelMetric ( QStylePM_IndicatorWidth , nil , Widget )
            if ( ( AMousePos . X > 2 ) and ( AMousePos . X <= ( xx + 2 ) ) ) then:
                B := QListWidgetItem_checkState ( AItem ) = QtUnChecked
                if B then:
                    SetItemLastCheckStateInternal ( AItem , QtChecked )
                else:
                    SetItemLastCheckStateInternal ( AItem , QtUnChecked )

                // if AItem is deleted in mouse event FDelayedCheckItem becomes nil and that's fine. issue #32869
                FDelayedCheckItem := AItem
                SendMessage ( AItem )
    else if QEvent_type ( AEvent ) = LCLQt_ItemViewAfterMouseRelease then:
        if ( FDelayedCheckItem <> nil ) and ( FDelayedCheckItem <> AItem ) then:
            SetItemLastCheckStateInternal ( FDelayedCheckItem , QListWidgetItem_checkState ( FDelayedCheckItem ) )
            SendMessage ( FDelayedCheckItem )
        FDelayedCheckItem := nil
        SetItemLastCheckStateInternal ( AItem , QListWidgetItem_checkState ( AItem ) )
        SendMessage ( AItem )
    else if ( QEvent_type ( AEvent ) = QEventKeyPress ) and ( QKeyEvent_key ( QKeyEventH ( AEvent ) ) = QtKey_Space ) then:
        FDelayedCheckItem := nil
        B := QListWidgetItem_checkState ( AItem ) = QtUnChecked
        if B then:
            SetItemLastCheckStateInternal ( AItem , QtChecked )
        else:
            SetItemLastCheckStateInternal ( AItem , QtUnChecked )

        SendMessage ( AItem )

function TQtListWidget . itemViewViewportEventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    var
        Item , CurrItem : QListWidgetItemH
        MousePos : TQtPoint
        X : Integer
        Arr : TPtrIntArray
        Modifiers : QtKeyboardModifiers
        ItemRow , CurrItemRow : Integer
        ALCLEvent : QLCLMessageEventH
        R : TRect
        DC : TQtDeviceContext
        AMsgData : PtrUInt

    procedure SendEventToParent:
        //issue #21318
        SlotMouse ( Widget , Event )

    Result := False
    QEvent_accept ( Event )

    if ( FChildOfComplexWidget = ccwComboBox ) and ( FOwner <> nil ) then:
        if QEvent_type ( Event ) = QEventShow then:
            TQtComboBox ( FOwner ) . FixMouseUp
        exit

    if ( LCLObject <> nil ) then:
        if ViewStyle >= 0 then:
            if ( QEvent_type ( Event ) = QEventPaint ) and ( Sender = viewportWidget ) then:
                HasPaint := True
                QPaintEvent_rect ( QPaintEventH ( Event ) , @ R )
                if FOwnerData then:
                    OwnerDataNeeded ( R )
                DC := TQtDeviceContext . Create ( QWidgetH ( Sender ) , True )
                try:
                    if csDesigning in LCLObject . ComponentState then:
                        if LCLObject . Color = clDefault then:
                            DC . save
                            LCLIntf . SetBkColor ( HDC ( DC ) , ColorToRgb ( clWindow ) )
                            DC . fillRect ( R . Left , R . Top , R . Width , R . Height )
                            DC . restore
                    TCustomListViewAccess ( LCLObject ) . Canvas . handle := HDC ( DC )
                    TCustomListViewAccess ( LCLObject ) . IntfCustomDraw ( dtControl , cdPrePaint , 0 , 0 , [ ] , @ R )
                finally:
                    TCustomListViewAccess ( LCLObject ) . Canvas . handle := 0
                    DC . Free
            else if getEnabled and ( QEvent_type ( Event ) = LCLQt_ItemViewAfterMouseRelease ) then:
                ALCLEvent := QLCLMessageEventH ( Event )
                Item := QListWidgetItemH ( QLCLMessageEvent_getLParam ( ALCLEvent ) )
                // sync lcl with qt state. This is needed only when mouse is pressed
                // and moved out of item, or pressed on item and released over checkbox
                if ( Item <> nil ) and ( GetItemLastCheckState ( Item ) <> QListWidgetItem_checkState ( Item ) ) then:
                    MousePos := QtPoint ( 0 , 0 )
                    // shutup compiler
                    if QLCLMessageEvent_getMsg ( ALCLEvent ) > 0 then:
                        QListWidgetItem_setCheckState ( Item , GetItemLastCheckState ( Item ) )
                    HandleCheckChangedEvent ( MousePos , Item , Event )
            else if getEnabled and ( QEvent_type ( Event ) = QEventMouseButtonRelease ) then:
                if OwnerDrawn and Checkable then:
                    // MousePos :=
                    QMouseEvent_pos ( QMouseEventH ( Event ) , @ MousePos )
                    Item := itemAt ( MousePos . x , MousePos . y )

                    if ( Item <> nil ) and ( ( QListWidgetItem_flags ( Item ) and QtItemIsUserCheckable ) <> 0 ) then:
                        x := GetPixelMetric ( QStylePM_IndicatorWidth , nil , Widget )
                        if ( ( MousePos . X > 2 ) and ( MousePos . X < ( X + 2 ) ) ) then:
                            if QListWidgetItem_checkState ( Item ) = QtUnchecked then:
                                QListWidgetItem_setCheckState ( Item , QtChecked )
                            else:
                                QListWidgetItem_setCheckState ( Item , QtUnChecked )
                    Result := SlotMouse ( Sender , Event )
                else:
                    PostponedMouseRelease ( Event )
                    if Checkable then:
                        // MousePos :=
                        QMouseEvent_pos ( QMouseEventH ( Event ) , @ MousePos )
                        Item := itemAt ( MousePos . x , MousePos . y )
                        if ( Item <> nil ) then:
                            if Assigned ( LCLObject ) and LCLObject . Dragging then:
                                AMsgData := Ord ( QListWidgetItem_checkState ( Item ) ) + 1
                            else:
                                AMsgData := 0
                            ALCLEvent := QLCLMessageEvent_create ( LCLQt_ItemViewAfterMouseRelease , AMsgData , PtrUInt ( Item ) , PtrUInt ( Item ) , 0 )
                            QCoreApplication_postEvent ( Sender , ALCLEvent )
            else:
                if getEnabled and ( QEvent_type ( Event ) = QEventMouseButtonPress ) then:
                    // MousePos :=
                    QMouseEvent_pos ( QMouseEventH ( Event ) , @ MousePos )
                    Item := itemAt ( MousePos . x , MousePos . y )
                    if Item = nil then:
                        FSavedSelection := selectedItems
                    else:
                        // qt selection in QListWidget is ugly, and LCL needs that info
                        // when mouse button is pressed, not after that, so we
                        // trigger selectionChanged() here
                        // Multiselection needs special handling to get proper
                        // order of OnSelectItem.
                        if ( getSelectionMode > QAbstractItemViewSingleSelection ) or FOwnerData then:
                            Modifiers := QInputEvent_modifiers ( QInputEventH ( Event ) )
                            SlotMouse ( Sender , Event )

                            HandleCheckChangedEvent ( MousePos , Item , Event )

                            if not QListWidgetItem_isSelected ( Item ) then:
                                if Modifiers = 0 then:
                                    QListWidget_setCurrentItem ( QListWidgetH ( Widget ) , Item , QItemSelectionModelClearAndSelect or QItemSelectionModelCurrent )
                                else if ( Modifiers and QtControlModifier <> 0 ) then:
                                    X := getSelCount
                                    // DebugLn('**** Called SELECT IN 1 X=', dbgs(X),' is curr ? ',dbgs(CurrentItem = Item));
                                    if CurrentItem = Item then:
                                        X := 0
                                    QListWidget_setCurrentItem ( QListWidgetH ( Widget ) , Item , QItemSelectionModelSelect )
                                    if ( X <= 1 ) then:
                                        signalCurrentItemChanged ( Item , nil )
                                else if ( Modifiers and QtShiftModifier <> 0 ) then:
                                    // select this and all other's (calculate is it up or down)
                                    X := getSelCount
                                    CurrItem := currentItem
                                    //<-- doesn't smell good with QtShiftModifier
                                    if CurrItem = nil then:
                                        // <-- do not crash
                                        CurrItem := Item
                                    ItemRow := getRow ( Item )
                                    CurrItemRow := getRow ( CurrItem )
                                    if ( ItemRow < CurrItemRow ) and ( ItemRow >= 0 ) then:
                                        for x := CurrItemRow + 1 to rowCount - 1 do:
                                            CurrItem := getItem ( x )
                                            QListWidget_setCurrentItem ( QListWidgetH ( Widget ) , CurrItem , QItemSelectionModelClear or QItemSelectionModelDeselect )
                                        for x := CurrItemRow downto ItemRow do:
                                            CurrItem := getItem ( x )
                                            QListWidget_setCurrentItem ( QListWidgetH ( Widget ) , CurrItem , QItemSelectionModelSelect )
                                    else if ( ItemRow > CurrItemRow ) then:
                                        for x := 0 to CurrItemRow - 1 do:
                                            CurrItem := getItem ( x )
                                            QListWidget_setCurrentItem ( QListWidgetH ( Widget ) , CurrItem , QItemSelectionModelClear or QItemSelectionModelDeselect )
                                        for x := ItemRow downto CurrItemRow do:
                                            CurrItem := getItem ( x )
                                            QListWidget_setCurrentItem ( QListWidgetH ( Widget ) , CurrItem , QItemSelectionModelSelect )
                            else:
                                X := getSelCount
                                if ( Modifiers = 0 ) and ( X > 1 ) then:
                                    Arr := selectedItems
                                    for x := 0 to High ( Arr ) do:
                                        if QListWidgetItemH ( Arr [ x ] ) <> Item then:
                                            QListWidget_setCurrentItem ( QListWidgetH ( Widget ) , QListWidgetItemH ( Arr [ x ] ) , QItemSelectionModelDeSelect )
                                    QListWidget_setCurrentItem ( QListWidgetH ( Widget ) , Item , QItemSelectionModelSelectCurrent )
                                else if ( Modifiers and QtControlModifier <> 0 ) then:
                                    QListWidget_setCurrentItem ( QListWidgetH ( Widget ) , Item , QItemSelectionModelDeSelect )
                                    if ( X = 1 ) or ( currentItem = Item ) then:
                                        signalCurrentItemChanged ( nil , Item )
                            QEvent_ignore ( Event )
                            Result := True
                            exit
                        else:
                            SlotMouse ( Sender , Event )
                            //issue #39852, uncommented works fine with Qt4
                            //HandleCheckChangedEvent(MousePos, Item, Event);
                            if not QListWidgetItem_isSelected ( Item ) then:
                                QListWidget_setCurrentItem ( QListWidgetH ( Widget ) , Item , QItemSelectionModelClearAndSelect )
                                QListWidgetItem_setSelected ( Item , True )
                                //issue #40091
                                if ( ViewStyle >= 0 ) and ( TCustomListView ( LCLObject ) . ItemIndex = - 1 ) then:
                                    signalCurrentItemChanged ( Item , nil )
                            QEvent_accept ( Event )
                            //issue #39852, uncommented works fine with Qt4
                            //Result := True;
                            exit

                if getEnabled and Checkable and ( QEvent_type ( Event ) = QEventMouseButtonDblClick ) then:
                    // MousePos :=
                    QMouseEvent_pos ( QMouseEventH ( Event ) , @ MousePos )
                    Item := itemAt ( MousePos . x , MousePos . y )
                    if Item <> nil then:
                        HandleCheckChangedEvent ( MousePos , Item , Event )

                Result := inherited itemViewViewportEventFilter ( Sender , Event )
        else:
            case QEvent_type ( Event ) of:
                QEventPaint:
                    Result := inherited itemViewViewportEventFilter ( Sender , Event )
                QEventMouseButtonPress , QEventMouseButtonRelease , QEventMouseButtonDblClick:
                    if getEnabled and Checkable and ( QEvent_type ( Event ) <> QEventMouseButtonDblClick ) and ( QMouseEvent_button ( QMouseEventH ( Event ) ) = QtLeftButton ) then:
                        QMouseEvent_pos ( QMouseEventH ( Event ) , @ MousePos )
                        Item := itemAt ( MousePos . x , MousePos . y )
                        if ( Item <> nil ) and ( ( QListWidgetItem_flags ( Item ) and QtItemIsUserCheckable ) <> 0 ) then:
                            x := GetPixelMetric ( QStylePM_IndicatorWidth , nil , Widget )
                            if ( ( MousePos . X > 2 ) and ( MousePos . X < ( X + 2 ) ) ) then:
                                FCheckBoxClicked := True
                                SetItemLastCheckState ( Item )
                                {signalItemClicked() fires !}
                            else:
                                SendEventToParent
                        else:
                            SendEventToParent
                    else:
                        SendEventToParent
                else:
                    Result := inherited itemViewViewportEventFilter ( Sender , Event )

procedure TQtListWidget . signalCurrentItemChanged ( current : QListWidgetItemH ; previous : QListWidgetItemH ); cdecl:
    var
        Msg : TLMNotify
        NMLV : TNMListView
        ASubIndex : Integer
        AIndex : Integer
    // only when TQtListWidget is handle of TListView !
    if ViewStyle = - 1 then:
        exit

    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
    FillChar ( NMLV {%H-} , SizeOf ( NMLV ) , #0 )

    Msg . Msg := CN_NOTIFY

    NMLV . hdr . hwndfrom := LCLObject . Handle
    NMLV . hdr . code := LVN_ITEMCHANGING

    if Current <> nil then:
        AIndex := getRow ( Current )
    else:
        AIndex := - 1

    ASubIndex := 0

    NMLV . iItem := AIndex
    NMLV . iSubItem := ASubIndex
    NMLV . uNewState := LVIS_SELECTED
    NMLV . uChanged := LVIF_STATE

    Msg . NMHdr := @ NMLV . hdr
    DeliverMessage ( Msg )

    // if getSelectionMode > QAbstractItemViewSingleSelection then
    //  DebugLn('*** MultiSelect: SignalCurrentItemChanged Current ',dbgs(Current),' Previous ',dbgs(Previous));

    FSyncingItems := True
    try:
        if Current <> nil then:
            FillChar ( Msg , SizeOf ( Msg ) , #0 )
            FillChar ( NMLV , SizeOf ( NMLV ) , #0 )
            Msg . Msg := CN_NOTIFY
            NMLV . hdr . hwndfrom := LCLObject . Handle
            NMLV . hdr . code := LVN_ITEMCHANGED
            NMLV . iItem := AIndex
            NMLV . iSubItem := ASubIndex
            if QListWidget_isItemSelected ( QListWidgetH ( Widget ) , Current ) then:
                NMLV . uNewState := LVIS_SELECTED
            else:
                NMLV . uOldState := LVIS_SELECTED
            NMLV . uChanged := LVIF_STATE
            Msg . NMHdr := @ NMLV . hdr
            DeliverMessage ( Msg )

            // send focused msg
            NMLV . uOldState := 0
            NMLV . uNewState := LVIS_FOCUSED
            NMLV . uChanged := LVIF_STATE
            Msg . NMHdr := @ NMLV . hdr
            DeliverMessage ( Msg )

        if Previous <> nil then:
            FillChar ( Msg , SizeOf ( Msg ) , #0 )
            FillChar ( NMLV , SizeOf ( NMLV ) , #0 )
            Msg . Msg := CN_NOTIFY
            NMLV . hdr . hwndfrom := LCLObject . Handle
            NMLV . hdr . code := LVN_ITEMCHANGED
            NMLV . iItem := getRow ( Previous )
            ASubIndex := 0
            NMLV . iSubItem := ASubIndex
            if QListWidget_isItemSelected ( QListWidgetH ( Widget ) , Previous ) then:
                NMLV . uNewState := LVIS_SELECTED
            else:
                NMLV . uOldState := LVIS_SELECTED
            NMLV . uChanged := LVIF_STATE
            Msg . NMHdr := @ NMLV . hdr
            DeliverMessage ( Msg )
    finally:
        FSyncingItems := False

{------------------------------------------------------------------------------
  Function: TQtListWidget.SlotSelectionChange
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}

procedure TQtListWidget . signalSelectionChanged ( ); cdecl:
    var
        Msg : TLMessage
        i : Integer
        Item : QListWidgetItemH
    {$ifdef VerboseQt}
    WriteLn ( 'TQtListWidget.signalSelectionChange' )
    {$endif}

    if FDontPassSelChange then:
        FDontPassSelChange := False
        Exit

    if ( ViewStyle >= 0 ) and ( InUpdate or ( not InUpdate and ( length ( FSavedSelection ) = 0 ) ) ) then:
        exit

    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
    Msg . Msg := LM_SELCHANGE
    if ( FChildOfComplexWidget <> ccwComboBox ) then:
        if ( ViewStyle < 0 ) and ( getSelCount > 0 ) then:
            DeliverMessage ( Msg )
        else if ( ViewStyle >= 0 ) then:
            if getSelCount = 0 then:
                for i := 0 to High ( FSavedSelection ) do:
                    Item := QListWidgetItemH ( FSavedSelection [ i ] )
                    if ( Item <> nil ) then:
                        signalCurrentItemChanged ( nil , Item )
            setLength ( FSavedSelection , 0 )

procedure TQtListWidget . signalItemTextChanged ( ANewText : PWideString ); cdecl:
    var
        Msg : TLMessage
    {$ifdef VerboseQt}
    WriteLn ( 'TQtListWidget.signalItemTextChanged' )
    {$endif}
    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
    Msg . Msg := CM_TEXTCHANGED
    DeliverMessage ( Msg )

procedure TQtListWidget . signalItemClicked ( item : QListWidgetItemH ); cdecl:
    var
        Msg : TLMessage
        ItemRow : Integer
        MsgN : TLMNotify
        NMLV : TNMListView
        R : TRect
        Pt : TPoint
    {$ifdef VerboseQt}
    WriteLn ( 'TQtListWidget.signalItemClicked' )
    {$endif}
    if ( ViewStyle >= 0 ) and ( FChildOfComplexWidget <> ccwComboBox ) then:
        FillChar ( MsgN {%H-} , SizeOf ( MsgN ) , #0 )
        FillChar ( NMLV {%H-} , SizeOf ( NMLV ) , #0 )

        MsgN . Msg := LM_CLICKED

        NMLV . hdr . hwndfrom := LCLObject . Handle
        NMLV . hdr . code := NM_CLICK

        NMLV . iItem := getRow ( Item )

        NMLV . iSubItem := 0
        NMLV . uNewState := UINT ( NM_CLICK )
        NMLV . uChanged := LVIS_SELECTED

        QListWidget_visualItemRect ( QListWidgetH ( Widget ) , @ R , Item )

        pt . X := R . Left
        pt . Y := R . Top

        NMLV . ptAction := pt

        MsgN . NMHdr := @ NMLV . hdr

        DeliverMessage ( MsgN )

    if Checkable then:
        FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
        Msg . Msg := LM_CHANGED
        ItemRow := QListWidget_row ( QListWidgetH ( Widget ) , Item )
        Msg . WParam := ItemRow
        DeliverMessage ( Msg )

procedure TQtListWidget . ItemDelegatePaint ( painter : QPainterH ; option : QStyleOptionViewItemH ; index : QModelIndexH ); cdecl:
    var
        Msg : TLMDrawListItem
        DrawStruct : TDrawListItemStruct
        State : QStyleState
        R : TRect
        ItemIndex , SubItemIndex : Integer
        ACustomState : TCustomDrawState
        ATarget : TCustomDrawTarget
        TmpDC1 , TmpDC2 : HDC
        SkipDefault : Boolean
        Item : QListWidgetItemH
        APaintResult : TCustomDrawResult
    if ( ViewStyle >= 0 ) and not ( FChildOfComplexWidget = ccwComboBox ) then:
        State := QStyleOption_state ( option )
        ACustomState := [ cdsDefault ]
        (*
    cdsSelected,
    cdsGrayed,
    cdsDisabled,
    cdsChecked,
    cdsFocused,
    cdsDefault,
    cdsHot,
    cdsMarked,
    cdsIndeterminate
    *)

        if ( State and QStyleState_Selected ) <> 0 then:
            Include ( ACustomState , cdsSelected )
        // disabled
        if ( State and QStyleState_Enabled ) = 0 then:
            Include ( ACustomState , cdsDisabled )
        // focused (QStyleState_FocusAtBorder?)
        if ( State and QStyleState_HasFocus ) <> 0 then:
            Include ( ACustomState , cdsFocused )
        // hotlight
        if ( State and QStyleState_MouseOver ) <> 0 then:
            Include ( ACustomState , cdsHot )

        ItemIndex := QModelIndex_row ( index )
        SubItemIndex := QModelIndex_column ( index )

        // checked does not work under qt for some reason ?!?
        if Checkable then:
            // if (State and QStyleState_On <> 0) then
            //  Include(ACustomState, cdsChecked);
            Item := getItem ( ItemIndex )
            if Assigned ( Item ) and ( QListWidgetItem_checkState ( Item ) = QtChecked ) then:
                Include ( ACustomState , cdsChecked )

        QStyle_drawControl ( QApplication_style , QStyleCE_ItemViewItem , Option , painter , viewportWidget )

        // NOW WE ARE DRAWING ITEMS ...
        QPainter_save ( painter )
        if TCustomListView ( LCLObject ) . Canvas . HandleAllocated then:
            TmpDC2 := TCustomListView ( LCLObject ) . Canvas . GetUpdatedHandle ( [ csHandleValid ] )
        else:
            TmpDC2 := 0
        TmpDC1 := HDC ( TQtDeviceContext . CreateFromPainter ( painter ) )
        TCustomListView ( LCLObject ) . Canvas . Handle := TmpDC1
        try:
            R := visualRect ( index )

            if SubItemIndex <= 0 then:
                ATarget := dtItem
            else:
                ATarget := dtSubItem

            // here we do only OnCustomDrawItem and OnCustomDrawSubItem
            // OnCustomDraw is done inside itemViewportEventFilter.

            APaintResult := TCustomListViewAccess ( LCLObject ) . IntfCustomDraw ( ATarget , cdPrePaint , ItemIndex , SubItemIndex , ACustomState , @ R )
            SkipDefault := cdrSkipDefault in APaintResult

            if not SkipDefault then:
                // do default paint by unknown magic
                QAbstractItemDelegate_paint ( FOldDelegate , painter , Option , index )

            // issue #27315
            if cdrNotifyPostpaint in APaintResult then:
                TCustomListViewAccess ( LCLObject ) . IntfCustomDraw ( ATarget , cdPostPaint , ItemIndex , SubItemIndex , ACustomState , @ R )

        finally:
            TCustomListView ( LCLObject ) . Canvas . Handle := TmpDC2
            TQtDeviceContext ( TmpDC1 ) . Free
            QPainter_restore ( painter )
    else:
        QPainter_save ( painter )
        State := QStyleOption_state ( option )
        DrawStruct . ItemID := UINT ( QModelIndex_row ( index ) )

        DrawStruct . Area := visualRect ( index )
        DrawStruct . DC := HDC ( TQtDeviceContext . CreateFromPainter ( painter ) )

        DrawStruct . ItemState := [ ]
        // selected
        if ( State and QStyleState_Selected ) <> 0 then:
            Include ( DrawStruct . ItemState , odSelected )
        // disabled
        if ( State and QStyleState_Enabled ) = 0 then:
            Include ( DrawStruct . ItemState , odDisabled )
        // focused (QStyleState_FocusAtBorder?)
        if ( State and QStyleState_HasFocus ) <> 0 then:
            Include ( DrawStruct . ItemState , odFocused )
        // hotlight
        if ( State and QStyleState_MouseOver ) <> 0 then:
            Include ( DrawStruct . ItemState , odHotLight )
        // checked
        if Checkable then:
            // if (State and QStyleState_On <> 0) then
            //  Include(ACustomState, cdsChecked);
            Item := getItem ( QModelIndex_row ( index ) )
            if Assigned ( Item ) and ( QListWidgetItem_checkState ( Item ) = QtChecked ) then:
                Include ( DrawStruct . ItemState , odChecked )

        { todo: over states:

      odGrayed, odChecked,
      odDefault, odInactive, odNoAccel,
      odNoFocusRect, odReserved1, odReserved2, odComboBoxEdit
    }
        Msg . Msg := LM_DRAWLISTITEM
        Msg . DrawListItemStruct := @ DrawStruct
        DeliverMessage ( Msg )

        QPainter_restore ( painter )

        TQtDeviceContext ( DrawStruct . DC ) . Free

procedure TQtListWidget . clearSelection:
    inherited clearSelection
    SetLength ( FSavedSelection , 0 )

procedure TQtListWidget . ClearItems:
    SetLength ( FSavedSelection , 0 )
    QListWidget_clear ( QListWidgetH ( Widget ) )

{------------------------------------------------------------------------------
  Function: TQtListWidget.currentRow
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
function TQtListWidget . currentRow : Integer:
    Result := QListWidget_currentRow ( QListWidgetH ( Widget ) )

function TQtListWidget . currentItem : QListWidgetItemH:
    Result := QListWidget_currentItem ( QListWidgetH ( Widget ) )

function TQtListWidget . IndexAt ( APoint : PQtPoint ) : Integer:
    var
        AModelIndex : QModelIndexH
    AModelIndex := QModelIndex_create ( )
    QListView_indexAt ( QListWidgetH ( Widget ) , AModelIndex , APoint )
    Result := QModelIndex_row ( AModelIndex )
    QModelIndex_destroy ( AModelIndex )

procedure TQtListWidget . insertItem ( AIndex : Integer ; AText : String ):
    var
        Str : WideString
    Str := {%H-} AText
    insertItem ( AIndex , @ Str )

procedure TQtListWidget . insertItem ( AIndex : Integer ; AText : PWideString ):
    var
        Item : QListWidgetItemH
    Item := QListWidgetItem_create ( AText , nil , Ord ( QListWidgetItemType ) )
    if Checkable then:
        QListWidgetItem_setCheckState ( Item , QtUnChecked )
    else if not ( FChildOfComplexWidget = ccwComboBox ) then:
        if ( ViewStyle = Ord ( vsIcon ) ) then:
            QListWidgetItem_setTextAlignment ( Item , QtAlignHCenter or QtAlignBottom )
        else:
            QListWidgetItem_setTextAlignment ( Item , QtAlignLeft or QtAlignBottom )
    QListWidget_insertItem ( QListWidgetH ( Widget ) , AIndex , Item )

function TQtListWidget . itemAt ( APoint : TPoint ) : QListWidgetItemH:
    Result := ItemAt ( APoint . X , APoint . Y )

function TQtListWidget . itemAt ( x : Integer ; y : Integer ) : QListWidgetItemH:
    Result := QListWidget_itemAt ( QListWidgetH ( Widget ) , x , y )

function TQtListWidget . getItem ( AIndex : Integer ) : QListWidgetItemH:
    if ( AIndex >= 0 ) and ( AIndex < rowCount ) then:
        Result := QListWidget_item ( QListWidgetH ( Widget ) , AIndex )
    else:
        Result := nil

function TQtListWidget . getItemSelected ( AItem : QListWidgetItemH ) : Boolean:
    if AItem <> nil then:
        Result := QListWidget_isItemSelected ( QListWidgetH ( Widget ) , AItem )
    else:
        Result := False

function TQtListWidget . getItemVisible ( AItem : QListWidgetItemH ) : Boolean:
    if AItem = nil then:
        Result := False
    else:
        Result := not QListWidget_isItemHidden ( QListWidgetH ( Widget ) , AItem )

function TQtListWidget . getRow ( AItem : QListWidgetItemH ) : integer:
    if AItem = nil then:
        Result := - 1
    else:
        Result := QListWidget_row ( QListWidgetH ( Widget ) , AItem )

function TQtListWidget . getSelCount : Integer:
    Result := length ( selectedItems )

function TQtListWidget . getTopItem : integer:
    Result := getVisibleRowCount ( True )

{------------------------------------------------------------------------------
  Function: TQtListWidget.getVisibleRowCount
  Params:  Boolean
  Returns: if AFirstVisibleOnly = False (default) then it returns number
  of visible rows, or 0 if there's no visible rows.
  When AFirstVisibleOnly = True then it returns index of first visible row,
  otherwise result is -1.
 ------------------------------------------------------------------------------}
function TQtListWidget . getVisibleRowCount ( const AFirstVisibleOnly : boolean = false ) : integer:
    var
        R : TRect
        i : integer
        item : QListWidgetItemH
        RowIndex : integer
        RowHeight : integer
    if AFirstVisibleOnly then:
        Result := - 1
    else:
        Result := 0
    QWidget_contentsRect ( viewportWidget , @ R )
    i := 0
    repeat:
        item := itemAt ( 0 , i )
        if item <> nil then:
            RowIndex := getRow ( Item )
            if AFirstVisibleOnly then:
                Result := RowIndex
                break
            RowHeight := getRowHeight ( RowIndex )
            inc ( Result )
            if RowHeight <= 0 then:
                RowHeight := 1
            inc ( i , RowHeight )
        else:
            inc ( i , 1 )
    until i >= R . Bottom

function TQtListWidget . getVisualItemRect ( AItem : QListWidgetItemH ) : TRect:
    Result := Rect ( 0 , 0 , 0 , 0 )
    if AItem <> nil then:
        QListWidget_visualItemRect ( QListWidgetH ( Widget ) , @ Result , AItem )

function TQtListWidget . selectedItems : TPtrIntArray:
    QListWidget_selectedItems ( QListWidgetH ( Widget ) , @ Result )

{------------------------------------------------------------------------------
  Function: TQtListWidget.setCurrentRow
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtListWidget . setCurrentRow ( row : Integer ):
    if ( getSelectionMode <> QAbstractItemViewSingleSelection ) and ( row < 0 ) then:
        row := 0

    if currentRow <> row then:
        FDontPassSelChange := True
        QListWidget_setCurrentRow ( QListWidgetH ( Widget ) , row )

procedure TQtListWidget . setCurrentItem ( AItem : QListWidgetItemH ; const AIsSet : Boolean = True ):
    if AIsSet then:
        QListWidget_setCurrentItem ( QListWidgetH ( Widget ) , AItem )

procedure TQtListWidget . setItemText ( AIndex : Integer ; AText : String ):
    var
        Item : QListWidgetItemH
        Str : WideString
        R : TRect
    Str := {%H-} AText
    if ( AIndex >= 0 ) and ( AIndex < rowCount ) then:
        Item := getItem ( AIndex )
        QListWidgetItem_setText ( Item , @ Str )
        {we must update our custom delegate}
        if OwnerDrawn then:
            R := getVisualItemRect ( Item )
            Update ( @ R )
    else:
        insertItem ( AIndex , @ Str )

procedure TQtListWidget . setItemText ( AIndex : Integer ; AText : String ; AAlignment : Integer ):
    var
        Item : QListWidgetItemH
        Str : WideString
        R : TRect
    Str := {%H-} AText
    if ( AIndex >= 0 ) and ( AIndex < rowCount ) then:
        Item := getItem ( AIndex )
        QListWidgetItem_setText ( Item , @ Str )
        QListWidgetItem_setTextAlignment ( Item , AAlignment )
        {we must update our custom delegate}
        if OwnerDrawn then:
            R := getVisualItemRect ( Item )
            Update ( @ R )
    else:
        insertItem ( AIndex , @ Str )

procedure TQtListWidget . setItemSelected ( AItem : QListWidgetItemH ; const ASelect : Boolean ):
    if AItem <> nil then:
        QListWidget_setItemSelected ( QListWidgetH ( Widget ) , AItem , ASelect )

procedure TQtListWidget . setItemVisible ( AItem : QListWidgetItemH ; const AVisible : Boolean ):
    if AItem <> nil then:
        QListWidget_setItemHidden ( QListWidgetH ( Widget ) , AItem , not AVisible )

procedure TQtListWidget . setSelectionMode ( AMode : QAbstractItemViewSelectionMode ):
    var
        SavedItem : QListWidgetItemH
        Arr : TPtrIntArray
        i : Integer
    SavedItem := nil
    // this code is here due to Qt bug with QListView/QListWidget ..
    // QTreeWidget works correct .. clearSelection does not trigger signals
    // so we must do that manually.
    if ( ViewStyle > 0 ) and ( AMode < QAbstractItemViewMultiSelection ) and ( getSelectionMode > QAbstractItemViewSingleSelection ) then:
        SavedItem := CurrentItem
        Arr := selectedItems
        if not ( ( SavedItem <> nil ) and ( QListWidgetItem_isSelected ( SavedItem ) ) ) then:
            SavedItem := nil
            if length ( Arr ) > 0 then:
                SavedItem := QListWidgetItemH ( Arr [ 0 ] )
        for i := 0 to High ( Arr ) do:
            if QListWidgetItemH ( Arr [ i ] ) <> SavedItem then:
                QListWidgetItem_setSelected ( QListWidgetItemH ( Arr [ i ] ) , False )
                signalCurrentItemChanged ( nil , QListWidgetItemH ( Arr [ i ] ) )
        clearSelection
    inherited setSelectionMode ( AMode )
    if SavedItem <> nil then:
        setItemSelected ( SavedItem , True )

procedure TQtListWidget . scrollToItem ( row : integer ; hint : QAbstractItemViewScrollHint ):
    var
        Item : QListWidgetItemH
    Item := getItem ( Row )
    QListWidget_scrollToItem ( QListWidgetH ( Widget ) , Item , hint )

procedure TQtListWidget . removeItem ( AIndex : Integer ):
    var
        Item : QListWidgetItemH
    if ( currentRow = AIndex ) then:
        if ( getSelectionMode = QAbstractItemViewSingleSelection ) then:
            setCurrentRow ( - 1 )
    Item := QListWidget_takeitem ( QListWidgetH ( Widget ) , AIndex )
    if FDelayedCheckItem = Item then:
        FDelayedCheckItem := nil
    QListWidgetItem_destroy ( Item )

function TQtListWidget . rowCount : integer:
    Result := QListWidget_count ( QListWidgetH ( Widget ) )

procedure TQtListWidget . ExchangeItems ( const AIndex1 , AIndex2 : Integer ):
    var
        ItemTo , ItemFrom : QListWidgetItemH
        R : TRect
    if AIndex1 = AIndex2 then:
        exit

    if AIndex1 < AIndex2 then:
        ItemTo := QListWidget_takeItem ( QListWidgetH ( Widget ) , AIndex2 )
        ItemFrom := QListWidget_takeItem ( QListWidgetH ( Widget ) , AIndex1 )
        QListWidget_insertItem ( QListWidgetH ( Widget ) , AIndex1 , ItemTo )
        QListWidget_insertItem ( QListWidgetH ( Widget ) , AIndex2 , ItemFrom )
    else:
        ItemFrom := QListWidget_takeItem ( QListWidgetH ( Widget ) , AIndex1 )
        ItemTo := QListWidget_takeItem ( QListWidgetH ( Widget ) , AIndex2 )
        QListWidget_insertItem ( QListWidgetH ( Widget ) , AIndex2 , ItemFrom )
        QListWidget_insertItem ( QListWidgetH ( Widget ) , AIndex1 , ItemTo )

    if OwnerDrawn then:
        R := getVisualItemRect ( ItemTo )
        Update ( @ R )
        R := getVisualItemRect ( ItemFrom )
        Update ( @ R )

procedure TQtListWidget . MoveItem ( const AFromIndex , AToIndex : Integer ):
    var
        Item : QListWidgetItemH
        R : TRect
    Item := QListWidget_takeItem ( QListWidgetH ( Widget ) , AFromIndex )
    QListWidget_insertItem ( QListWidgetH ( Widget ) , AToIndex , Item )
    if OwnerDrawn then:
        R := getVisualItemRect ( Item )
        Update ( @ R )

{ TQtCheckListBox }

function TQtCheckListBox . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    var
        Parent : QWidgetH
    FCheckBoxClicked := False
    FDelayedCheckItem := nil
    FSavedEvent := nil
    FSavedEventTimer := nil
    FSavedEventTimerHook := nil

    FViewStyle := - 1
    FSyncingItems := False
    FDontPassSelChange := False
    FOwnerData := False

    FCheckable := True
    if AParams . WndParent <> 0 then:
        Parent := TQtWidget ( AParams . WndParent ) . GetContainerWidget
    else:
        Parent := nil
    Result := QListWidget_create ( Parent )

procedure TQtCheckListBox . SetNextStateMap ( AItem : QListWidgetItemH ):
    var
        ACurrState : QtCheckState
    inherited SetNextStateMap ( AItem )
    if ( AItem = nil ) or not AllowGrayed then:
        exit
    ACurrState := GetItemLastCheckState ( AItem )

    case ACurrState of:
        QtUnchecked:
            ItemCheckState [ GetRow ( AItem ) ] := QtPartiallyChecked
        QtPartiallyChecked:
            ItemCheckState [ GetRow ( AItem ) ] := QtChecked
        QtChecked:
            ItemCheckState [ GetRow ( AItem ) ] := QtUnChecked

procedure TQtCheckListBox . AttachEvents:
    inherited AttachEvents
    FItemChangedHook := QListWidget_hook_create ( Widget )
    QListWidget_hook_hook_itemChanged ( FItemChangedHook , @ signalItemChanged )

procedure TQtCheckListBox . DetachEvents:
    if FItemChangedHook <> nil then:
        QListWidget_hook_destroy ( FItemChangedHook )
        FItemChangedHook := nil
    inherited DetachEvents

function TQtCheckListBox . EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    Result := False
    if ( QEvent_type ( Event ) = QEventKeyPress ) and ( ( QKeyEvent_key ( QKeyEventH ( Event ) ) = QtKey_Up ) or ( QKeyEvent_key ( QKeyEventH ( Event ) ) = QtKey_Down ) ) then:
        {issue #31697}
        Result := inherited EventFilter ( Sender , Event )
        if ItemCount > 0 then:
            if ( getSelCount = 0 ) then:
                Selected [ 0 ] := True
                Result := True
            inherited signalSelectionChanged ( )
    else if ( QEvent_type ( Event ) = QEventKeyPress ) and ( QKeyEvent_key ( QKeyEventH ( Event ) ) = QtKey_Space ) and ( QKeyEvent_modifiers ( QKeyEventH ( Event ) ) and QtControlModifier = 0 ) then:
        inherited EventFilter ( Sender , Event )
        Result := True
    else if ( QEvent_type ( Event ) = QEventMouseButtonDblClick ) then:
        // issue #25089
    else:
        Result := inherited EventFilter ( Sender , Event )

function TQtCheckListBox . itemViewViewportEventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    var
        MousePos : TQtPoint
        Item : QListWidgetItemH
        x : Integer
    Result := False
    QEvent_accept ( Event )
    if ( LCLObject <> nil ) then:
        case QEvent_type ( Event ) of:
            QEventPaint:
                Result := inherited itemViewViewportEventFilter ( Sender , Event )
            QEventMouseButtonRelease , QEventMouseButtonPress , QEventMouseButtonDblClick:
                // issue #21318
                // MousePos :=
                QMouseEvent_pos ( QMouseEventH ( Event ) , @ MousePos )
                Item := itemAt ( MousePos . x , MousePos . y )
                if QEvent_Type ( Event ) = QEventMouseButtonDblClick then:
                    SlotMouse ( Widget , Event )
                    QEvent_ignore ( Event )
                    // qt capture locks for some reason under qt-4.7.4 ?!?
                    // when we dbl click on viewport without checkable items
                    if ( Item = nil ) and ( Sender = QWidget_mouseGrabber ) then:
                        QWidget_releaseMouse ( QWidgetH ( Sender ) )
                else:
                    Result := SlotMouse ( Sender , Event )
                    if ( Item <> nil ) and ( OwnerDrawn ) and ( QEvent_type ( Event ) = QEventMouseButtonRelease ) and ( ( QListWidgetItem_flags ( Item ) and QtItemIsUserCheckable ) <> 0 ) then:
                        x := GetPixelMetric ( QStylePM_IndicatorWidth , nil , Widget )
                        if ( ( MousePos . X > 2 ) and ( MousePos . X < ( X + 2 ) ) ) then:
                            if QListWidgetItem_checkState ( Item ) = QtUnchecked then:
                                QListWidgetItem_setCheckState ( Item , QtChecked )
                            else:
                                QListWidgetItem_setCheckState ( Item , QtUnChecked )

                if ( QEvent_Type ( Event ) = QEventMouseButtonPress ) then:
                    // change current row , this works fine with qt < 4.8
                    if Assigned ( Item ) and ( ( currentItem <> Item ) or not QListWidgetItem_isSelected ( Item ) ) then:
                        // DebugLn('TQtCheckListBox forced item change');
                        {issue #31697}
                        QListWidget_setCurrentItem ( QListWidgetH ( Widget ) , Item , QItemSelectionModelSelectCurrent )
                        inherited signalSelectionChanged ( )
            else:
                {do not change selection if mousepressed and mouse moved}
                Result := ( QEvent_type ( Event ) = QEventMouseMove ) and hasFocus and ( QGUIApplication_mouseButtons ( ) > 0 )
                QEvent_ignore ( Event )

procedure TQtCheckListBox . signalCurrentItemChanged ( current : QListWidgetItemH ; previous : QListWidgetItemH ); cdecl:
    // Do nothing
    // inherited signalCurrentItemChanged(current, previous);

procedure TQtCheckListBox . signalItemClicked ( item : QListWidgetItemH ); cdecl:

    if InUpdate or not GetVisible then:
        exit
    {$note seem that we have qtbug with tristate listwidget items, so
   we must handle statemap somehow}

    //TODO try to fix nextstatemap
    if FCheckBoxClicked then:
        FCheckBoxClicked := False
        SetNextStateMap ( item )

procedure TQtCheckListBox . signalSelectionChanged ( ); cdecl:
    // DO NOTHING
    // inherited signalSelectionChanged;

procedure TQtCheckListBox . signalItemChanged ( item : QListWidgetItemH ); cdecl:
    var
        Msg : TLMessage
    if InUpdate or not GetVisible then:
        exit
    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
    Msg . Msg := LM_CHANGED
    Msg . WParam := PtrInt ( QListWidget_row ( QListWidgetH ( Widget ) , Item ) )
    DeliverMessage ( Msg )

function TQtCheckListBox . GetItemCheckState ( AIndex : Integer ) : QtCheckState:
    var
        AItem : QListWidgetItemH
    Result := QtUnChecked
    if ( AIndex >= 0 ) and ( AIndex < rowCount ) then:
        AItem := QListWidget_item ( QListWidgetH ( Widget ) , AIndex )
        if AItem <> nil then:
            Result := QListWidgetItem_checkState ( AItem )

procedure TQtCheckListBox . SetItemCheckState ( AIndex : Integer ; AValue : QtCheckState ):
    var
        AItem : QListWidgetItemH
    if ( AIndex >= 0 ) and ( AIndex < rowCount ) then:
        AItem := QListWidget_item ( QListWidgetH ( Widget ) , AIndex )
        if AItem <> nil then:
            QListWidgetItem_setCheckState ( AItem , AValue )
            SetItemLastCheckState ( AItem )

{ TQtHeaderView }

function TQtHeaderView . getClickable : Boolean:
    // QHeaderView_sectionsClickable();
    Result := QHeaderView_sectionsClickable ( QHeaderViewH ( Widget ) )

function TQtHeaderView . getMinSectionSize : Integer:
    Result := QHeaderView_minimumSectionSize ( QHeaderViewH ( Widget ) )

function TQtHeaderView . SortIndicatorOrder : QtSortOrder:
    Result := QHeaderView_sortIndicatorOrder ( QHeaderViewH ( Widget ) )

procedure TQtHeaderView . setClickable ( const AValue : Boolean ):
    QHeaderView_setSectionsClickable ( QHeaderViewH ( Widget ) , AValue )
    // QHeaderView_setClickable(QHeaderViewH(Widget), AValue);

procedure TQtHeaderView . setMinSectionSize ( const AValue : Integer ):
    QHeaderView_setMinimumSectionSize ( QHeaderViewH ( Widget ) , AValue )

procedure TQtHeaderView . SetSortIndicator ( const AColumn : Integer ; const AOrder : QtSortOrder ):
    QHeaderView_setSortIndicator ( QHeaderViewH ( Widget ) , AColumn , AOrder )

procedure TQtHeaderView . SetSortIndicatorVisible ( AVisible : Boolean ):
    QHeaderView_setSortIndicatorShown ( QHeaderViewH ( Widget ) , AVisible )

{------------------------------------------------------------------------------
  Function: TQtHeaderView.CreateWidget
  Params:  None
  Returns: Widget (QHeaderViewH)
 ------------------------------------------------------------------------------}
function TQtHeaderView . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    var
        Parent : QWidgetH
    // Creates the widget
    {$ifdef VerboseQt}
    WriteLn ( 'TQtHeaderView.Create' )
    {$endif}
    if AParams . WndParent <> 0 then:
        Parent := TQtWidget ( AParams . WndParent ) . GetContainerWidget
    else:
        Parent := nil

    Result := QHeaderView_create ( QtHorizontal , Parent )

procedure TQtHeaderView . AttachEvents:
    inherited AttachEvents
    FSectionClicked := QHeaderView_hook_create ( Widget )
    QHeaderView_hook_hook_sectionClicked ( FSectionClicked , @ SignalSectionClicked )
    if csDesigning in LCLObject . ComponentState then:
        QWidget_setAutoFillBackground ( viewportWidget , False )

procedure TQtHeaderView . DetachEvents:
    if FSectionClicked <> nil then:
        QHeaderView_hook_destroy ( FSectionClicked )
        FSectionClicked := nil
    inherited DetachEvents

function TQtHeaderView . EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    Result := False
    QEvent_accept ( Event )
    if ( FOwner <> nil ) and ( LCLObject <> nil ) then:
        if ( FChildOfComplexWidget = ccwTreeWidget ) and ( QEvent_type ( Event ) = QEventFocusIn ) then:
            Result := True
            QEvent_ignore ( Event )
            QWidget_setFocus ( FOwner . Widget )

function TQtHeaderView . itemViewViewportEventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    var
        R : TRect
    Result := False
    QEvent_accept ( Event )
    case QEvent_type ( Event ) of:
        QEventMouseButtonPress , QEventMouseButtonRelease , QEventMouseButtonDblClick:;
        {do nothing here - signal is fired}
        else:
            Result := inherited itemViewViewportEventFilter ( Sender , Event )

{------------------------------------------------------------------------------
  Function: TQtHeaderView.SignalSectionClicked
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtHeaderView . SignalSectionClicked ( logicalIndex : Integer ); cdecl:
    var
        Msg : TLMNotify
        NMLV : TNMListView
    {$ifdef VerboseQt}
    writeln ( 'TQtHeaderView.signalSectionClicked index ' , logicalIndex )
    {$endif}

    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
    FillChar ( NMLV {%H-} , SizeOf ( NMLV ) , #0 )

    Msg . Msg := CN_NOTIFY
    NMLV . hdr . hwndfrom := LCLObject . Handle
    NMLV . hdr . code := LVN_COLUMNCLICK
    NMLV . iItem := - 1
    NMLV . iSubItem := logicalIndex

    Msg . NMHdr := @ NMLV . hdr

    DeliverMessage ( Msg )

function TQtHeaderView . getResizeMode ( AIndex : Integer ) : QHeaderViewResizeMode:
    Result := QHeaderView_sectionResizeMode ( QHeaderViewH ( Widget ) , AIndex )
    // Result := QHeaderView_resizeMode(QHeaderViewH(Widget), AIndex);

procedure TQtHeaderView . setResizeMode ( AResizeMode : QHeaderViewResizeMode ):
    QHeaderView_setSectionResizeMode ( QHeaderViewH ( Widget ) , AResizeMode )
    // QHeaderView_setResizeMode(QHeaderViewH(Widget), AResizeMode);

procedure TQtHeaderView . setResizeMode ( AIndex : Integer ; AResizeMode : QHeaderViewResizeMode ):
    QHeaderView_setSectionResizeMode ( QHeaderViewH ( Widget ) , AIndex , AResizeMode )
    // QHeaderView_setResizeMode(QHeaderViewH(Widget), AIndex, AResizeMode);

function TQtHeaderView . sectionSize ( AIndex : Integer ) : Integer:
    Result := QHeaderView_sectionSize ( QHeaderViewH ( Widget ) , AIndex )

function TQtHeaderView . sectionSizeHint ( AIndex : Integer ) : Integer:
    Result := QHeaderView_sectionSizeHint ( QHeaderViewH ( Widget ) , AIndex )

procedure TQtHeaderView . moveSection ( AFromIndex : Integer ; AToIndex : Integer ):
    QHeaderView_moveSection ( QHeaderViewH ( Widget ) , AFromIndex , AToIndex )

procedure TQtHeaderView . resizeSection ( ASection : Integer ; ASize : Integer ):
    QHeaderView_resizeSection ( QHeaderViewH ( Widget ) , ASection , ASize )

procedure TQtHeaderView . setHighlightSections ( AValue : Boolean ):
    QHeaderView_setHighlightSections ( QHeaderViewH ( Widget ) , AValue )

procedure TQtHeaderView . setDefaultSectionSize ( AValue : Integer ):
    QHeaderView_setDefaultSectionSize ( QHeaderViewH ( Widget ) , AValue )

procedure TQtHeaderView . setStretchLastSection ( AValue : Boolean ):
    QHeaderView_setStretchLastSection ( QHeaderViewH ( Widget ) , AValue )

{ TQtTreeView }

function TQtTreeView . getColVisible ( AIndex : Integer ) : Boolean:
    Result := not QTreeView_isColumnHidden ( QTreeViewH ( Widget ) , AIndex )

function TQtTreeView . getColWidth ( AIndex : Integer ) : Integer:
    Result := QTreeView_columnWidth ( QTreeViewH ( Widget ) , AIndex )

function TQtTreeView . GetUniformRowHeights : Boolean:
    Result := QTreeView_uniformRowHeights ( QTreeViewH ( Widget ) )

procedure TQtTreeView . setColVisible ( AIndex : Integer ; const AValue : Boolean ):
    QTreeView_setColumnHidden ( QTreeViewH ( Widget ) , AIndex , not AValue )

procedure TQtTreeView . setColWidth ( AIndex : Integer ; const AValue : Integer ):
    QTreeView_setColumnWidth ( QTreeViewH ( Widget ) , AIndex , AValue )

procedure TQtTreeView . SetUniformRowHeights ( const AValue : Boolean ):
    QTreeView_setUniformRowHeights ( QTreeViewH ( Widget ) , AValue )

procedure TQtTreeView . setWordWrap ( const AValue : Boolean ):
    QTreeView_setWordWrap ( QTreeViewH ( Widget ) , AValue )

procedure TQtTreeView . setRootIsDecorated ( AValue : Boolean ):
    QTreeView_setRootIsDecorated ( QTreeViewH ( Widget ) , AValue )

procedure TQtTreeView . setAllColumnsShowFocus ( AValue : Boolean ):
    QTreeView_setAllColumnsShowFocus ( QTreeViewH ( Widget ) , AValue )

{------------------------------------------------------------------------------
  Function: TQtTreeView.CreateWidget
  Params:  None
  Returns: Widget (QTreeViewH)
 ------------------------------------------------------------------------------}
function TQtTreeView . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    var
        Parent : QWidgetH
    // Creates the widget
    {$ifdef VerboseQt}
    WriteLn ( 'TQtTreeView.Create' )
    {$endif}
    if AParams . WndParent <> 0 then:
        Parent := TQtWidget ( AParams . WndParent ) . GetContainerWidget
    else:
        Parent := nil
    Result := QTreeView_create ( Parent )

{ TQtTreeWidget }

{------------------------------------------------------------------------------
  Function: TQtTreeWidget.CreateWidget
  Params:  None
  Returns: Widget (QTreeWidgetH)
 ------------------------------------------------------------------------------}
function TQtTreeWidget . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    var
        Parent : QWidgetH
    {$ifdef VerboseQt}
    WriteLn ( 'TQtTreeWidget.Create' )
    {$endif}
    FDelayedCheckItem := nil
    AllowGrayed := False
    FSelection := TFPList . Create
    FSavedEvent := nil
    FSavedEventTimer := nil
    FSavedEventTimerHook := nil
    FViewStyle := - 1
    FCheckable := False
    FHideSelection := False
    FOwnerData := False
    FSyncingItems := False
    {$IFDEF TEST_QT_SORTING}
    FCanSort := False
    FSorting := False
    {$ENDIF}
    if AParams . WndParent <> 0 then:
        Parent := TQtWidget ( AParams . WndParent ) . GetContainerWidget
    else:
        Parent := nil
    Result := QTreeWidget_create ( Parent )
    FHeader := nil

{------------------------------------------------------------------------------
  Function: TQtTreeWidget.Destroy
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
destructor TQtTreeWidget . Destroy:
    {$ifdef VerboseQt}
    WriteLn ( 'TQtTreeWidget.Destroy' )
    {$endif}
    FSelection . Free
    if Assigned ( FHeader ) then:
        FHeader . Free

    inherited Destroy

procedure TQtTreeWidget . DestroyNotify ( AWidget : TQtWidget ):
    if AWidget = FHeader then:
        FHeader := nil
    inherited DestroyNotify ( AWidget )

function TQtTreeWidget . EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    var
        item : QTreeWidgetItemH
    Result := False
    QEvent_accept ( Event )
    if LCLObject = nil then:
        exit
    if QEvent_Type ( Event ) = QEventResize then:
        // let the viewport send resize
    else if Checkable then:
        if ( QEvent_type ( Event ) = QEventKeyPress ) and ( QKeyEvent_key ( QKeyEventH ( Event ) ) = QtKey_Space ) and ( QKeyEvent_modifiers ( QKeyEventH ( Event ) ) and QtControlModifier = 0 ) then:
            Result := inherited EventFilter ( Sender , Event )
            if not Result then:
                Item := currentItem
                if Item <> nil then:
                    Item := topLevelItem ( getRow ( Item ) )
                    if ( Item <> nil ) and ( ( QTreeWidget_currentColumn ( QTreeWidgetH ( Widget ) ) = 0 ) or TCustomListView ( LCLObject ) . RowSelect ) then:
                        HandleCheckChangedEvent ( QtPoint ( 0 , 0 ) , Item , Event )
                    if OwnerDrawn then:
                        if QTreeWidgetItem_checkState ( Item , 0 ) = QtUnChecked then:
                            QTreeWidgetItem_setCheckState ( Item , 0 , QtChecked )
                        else:
                            QTreeWidgetItem_setCheckState ( Item , 0 , QtUnchecked )
            else:
                QEvent_ignore ( Event )
        else:
            Result := inherited EventFilter ( Sender , Event )
    else if ( ( QEvent_type ( Event ) = QEventMouseButtonPress ) or ( QEvent_type ( Event ) = QEventMouseButtonRelease ) ) and ( QMouseEvent_button ( QMouseEventH ( Event ) ) = QtLeftButton ) then:
        {eat mouse button events -> signalItemClicked is fired}
    else:
        Result := inherited EventFilter ( Sender , Event )

procedure TQtTreeWidget . SetItemLastCheckStateInternal ( AItem : QTreeWidgetItemH ; AState : QtCheckState ):
    var
        v : QVariantH
    v := QVariant_create ( Ord ( AState ) )
    QTreeWidgetItem_setData ( AItem , 0 , QtCheckStateRole , v )
    QVariant_destroy ( v )

procedure TQtTreeWidget . HandleCheckChangedEvent ( const AMousePos : TQtPoint ; AItem : QTreeWidgetItemH ; AEvent : QEventH ):
    var
        xx : Integer
        B : Boolean
        R : TRect

    procedure SendMessage ( AnItem : QTreeWidgetItemH ):
        var
            Msg : TLMNotify
            NMLV : TNMListView

        FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
        FillChar ( NMLV {%H-} , SizeOf ( NMLV ) , #0 )

        Msg . Msg := CN_NOTIFY

        NMLV . hdr . hwndfrom := LCLObject . Handle
        NMLV . hdr . code := LVN_ITEMCHANGED

        NMLV . iItem := GetRow ( AnItem )

        NMLV . uOldState := UINT ( Ord ( not B ) )
        NMLV . uNewState := UINT ( Ord ( B ) )
        NMLV . uChanged := LVIF_STATE

        Msg . NMHdr := @ NMLV . hdr
        {$IFDEF QT_DEBUGTQTTREEWIDGET}
        DebugLn ( 'TQtTreeWidget.HandleCheckableMouseDown sending LVN_ITEMCHANGED Checked ' , dbgs ( B ) )
        {$ENDIF}
        DeliverMessage ( Msg )

    if not Checkable or ( AItem = nil ) or ( ViewStyle < 0 ) then:
        exit

    if ( ( QEvent_type ( AEvent ) = QEventMouseButtonPress ) or ( QEvent_type ( AEvent ) = QEventMouseButtonDblClick ) ) and ( QMouseEvent_button ( QMouseEventH ( AEvent ) ) = QtLeftButton ) then:
        if ( QTreeWidgetItem_flags ( AItem ) and QtItemIsUserCheckable ) <> 0 then:
            xx := GetPixelMetric ( QStylePM_IndicatorWidth , nil , Widget )
            R := visualItemRect ( AItem )
            if ( ( AMousePos . X > 2 ) and ( AMousePos . X <= ( xx + 2 ) ) ) and ( AMousePos . Y > R . Top + 1 ) and ( AMousePos . Y < ( R . Bottom - 2 ) ) then:
                B := QTreeWidgetItem_checkState ( AItem , 0 ) = QtUnChecked
                if B then:
                    SetItemLastCheckStateInternal ( AItem , QtChecked )
                else:
                    SetItemLastCheckStateInternal ( AItem , QtUnChecked )

                // if AItem is deleted in mouse event FDelayedCheckItem becomes nil and that's fine. issue #32869
                FDelayedCheckItem := AItem
                SendMessage ( AItem )
    else if ( QEvent_type ( AEvent ) = LCLQt_ItemViewAfterMouseRelease ) then:
        if ( FDelayedCheckItem <> nil ) and ( FDelayedCheckItem <> AItem ) then:
            SetItemLastCheckStateInternal ( FDelayedCheckItem , QTreeWidgetItem_checkState ( FDelayedCheckItem , 0 ) )
            SendMessage ( FDelayedCheckItem )
        FDelayedCheckItem := nil
        SetItemLastCheckStateInternal ( AItem , QTreeWidgetItem_checkState ( AItem , 0 ) )
        SendMessage ( AItem )
    else if ( QEvent_type ( AEvent ) = QEventKeyPress ) and ( QKeyEvent_key ( QKeyEventH ( AEvent ) ) = QtKey_Space ) then:
        FDelayedCheckItem := nil
        B := QTreeWidgetItem_checkState ( AItem , 0 ) = QtUnChecked
        if B then:
            SetItemLastCheckStateInternal ( AItem , QtChecked )
        else:
            SetItemLastCheckStateInternal ( AItem , QtUnChecked )

        SendMessage ( AItem )

function TQtTreeWidget . GetItemLastCheckStateInternal ( AItem : QTreeWidgetItemH ) : QtCheckState:
    var
        v : QVariantH
        ok : Boolean
    Result := QtUnChecked
    if AItem = nil then:
        exit
    v := QVariant_create ( )
    QTreeWidgetItem_data ( AItem , v , 0 , QtCheckStateRole )
    ok := False
    if QVariant_isValid ( v ) then:
        Result := QtCheckState ( QVariant_toInt ( v , @ Ok ) )
    QVariant_destroy ( v )

function TQtTreeWidget . itemViewViewportEventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    var
        MousePos : TQtPoint
        Item : QTreeWidgetItemH
        ALCLEvent : QLCLMessageEventH
        W : QHeaderViewH
        R : TRect
        DC : TQtDeviceContext
        x : Integer
        AMsgData : PtrUInt
    Result := False
    QEvent_accept ( Event )
    if LCLObject = nil then:
        exit
    BeginEventProcessing
    try:
        if ( QEvent_type ( Event ) = QEventPaint ) and not Self . FOwnerData and ( Sender = viewportWidget ) then:
            HasPaint := True
            QPaintEvent_rect ( QPaintEventH ( Event ) , @ R )
            DC := TQtDeviceContext . Create ( QWidgetH ( Sender ) , True )
            try:
                if csDesigning in LCLObject . ComponentState then:
                    if LCLObject . Color = clDefault then:
                        DC . save
                        LCLIntf . SetBkColor ( HDC ( DC ) , ColorToRgb ( clWindow ) )
                        DC . fillRect ( R . Left , R . Top , R . Width , R . Height )
                        DC . restore
                TCustomListViewAccess ( LCLObject ) . Canvas . handle := HDC ( DC )
                TCustomListViewAccess ( LCLObject ) . IntfCustomDraw ( dtControl , cdPrePaint , 0 , 0 , [ ] , @ R )
            finally:
                TCustomListViewAccess ( LCLObject ) . Canvas . handle := 0
                DC . Free
        else if ( ViewStyle = Ord ( vsReport ) ) and Checkable and getEnabled then:
            if QEvent_type ( Event ) = LCLQt_ItemViewAfterMouseRelease then:
                ALCLEvent := QLCLMessageEventH ( Event )
                Item := QTreeWidgetItemH ( QLCLMessageEvent_getLParam ( ALCLEvent ) )
                // sync lcl with qt state. This is needed only when mouse is pressed
                // and moved out of item, or pressed on item and released over checkbox
                if ( Item <> nil ) and ( GetItemLastCheckStateInternal ( Item ) <> QTreeWidgetItem_checkState ( Item , 0 ) ) then:
                    MousePos := QtPoint ( 0 , 0 )
                    // shutup compiler
                    if QLCLMessageEvent_getMsg ( ALCLEvent ) > 0 then:
                        QTreeWidgetItem_setCheckState ( Item , 0 , GetItemLastCheckStateInternal ( Item ) )
                    HandleCheckChangedEvent ( MousePos , Item , Event )
            else if ( ( QEvent_type ( Event ) = QEventMouseButtonPress ) or ( QEvent_type ( Event ) = QEventMouseButtonDblClick ) ) then:
                // MousePos :=
                QMouseEvent_pos ( QMouseEventH ( Event ) , @ MousePos )
                Item := itemAt ( MousePos . x , MousePos . y )
                Result := inherited itemViewViewportEventFilter ( Sender , Event )

                if Item <> nil then:
                    HandleCheckChangedEvent ( MousePos , Item , Event )
            else if ( QEvent_type ( Event ) = QEventMouseButtonRelease ) then:
                if OwnerDrawn and Checkable then:
                    // MousePos :=
                    QMouseEvent_pos ( QMouseEventH ( Event ) , @ MousePos )
                    Item := itemAt ( MousePos . x , MousePos . y )
                    if ( Item <> nil ) and ( ( QTreeWidgetItem_flags ( Item ) and QtItemIsUserCheckable ) <> 0 ) then:
                        x := GetPixelMetric ( QStylePM_IndicatorWidth , nil , Widget )
                        if ( ( MousePos . X > 2 ) and ( MousePos . X < ( X + 2 ) ) ) then:
                            if QTreeWidgetItem_checkState ( Item , 0 ) = QtUnchecked then:
                                QTreeWidgetItem_setCheckState ( Item , 0 , QtChecked )
                            else:
                                QTreeWidgetItem_setCheckState ( Item , 0 , QtUnChecked )
                    Result := SlotMouse ( Sender , Event )
                else:
                    if Checkable then:
                        // MousePos :=
                        QMouseEvent_pos ( QMouseEventH ( Event ) , @ MousePos )
                        Item := itemAt ( MousePos . x , MousePos . y )
                        if Item <> nil then:
                            Item := topLevelItem ( GetRow ( Item ) )
                            if Assigned ( LCLObject ) and LCLObject . Dragging then:
                                AMsgData := Ord ( QTreeWidgetItem_checkState ( Item , 0 ) ) + 1
                            else:
                                AMsgData := 0
                            ALCLEvent := QLCLMessageEvent_create ( LCLQt_ItemViewAfterMouseRelease , AMsgData , PtrUInt ( Item ) , PtrUInt ( Item ) , 0 )
                            QCoreApplication_postEvent ( Sender , ALCLEvent )
                    Result := inherited itemViewViewportEventFilter ( Sender , Event )
            else if ( QEvent_type ( Event ) = QEventMouseMove ) and ( LCLObject <> nil ) then:
                W := QTreeView_header ( QTreeViewH ( Widget ) )
                if QWidget_isVisible ( W ) and QWidget_isVisibleTo ( W , Widget ) then:
                    BeginEventProcessing
                    try:
                        Result := SlotMouseMove ( Sender , Event )
                        // allow dnd inside listview (vsReport and vsList only).
                        if not Result and Assigned ( LCLObject ) and LCLObject . Dragging then:
                            Result := True
                    finally:
                        EndEventProcessing
                else:
                    Result := inherited itemViewViewportEventFilter ( Sender , Event )
        else:
            if ( QEvent_type ( Event ) = QEventMouseMove ) and ( LCLObject <> nil ) then:
                W := QTreeView_header ( QTreeViewH ( Widget ) )
                if QWidget_isVisible ( W ) and QWidget_isVisibleTo ( W , Widget ) then:
                    BeginEventProcessing
                    try:
                        Result := SlotMouseMove ( Sender , Event )
                        // allow dnd inside listview (vsReport and vsList only).
                        if not Result and Assigned ( LCLObject ) and LCLObject . Dragging then:
                            Result := True
                    finally:
                        EndEventProcessing
                else:
                    Result := inherited itemViewViewportEventFilter ( Sender , Event )
            else:
                Result := inherited itemViewViewportEventFilter ( Sender , Event )
    finally:
        EndEventProcessing

procedure TQtTreeWidget . OwnerDataNeeded ( ARect : TRect ):
    var
        R : TRect
        TopItem : Integer
        i : Integer
        j : Integer
        ChildCount : Integer
        VHeight : Integer
        // viewport height
        RowHeight , AImagesWidth : Integer
        item : QTreeWidgetItemH
        itemChild : QTreeWidgetItemH
        v , v2 , v3 : QVariantH
        WStr , TempStr : WideString
        ASelected : Boolean
        ImgList : TCustomImageList
        AImageIndex : TImageIndex
        Bmp : TBitmap
        AOk , AStateImages : Boolean
        AIcon : QIconH
        ASize : TSize
        ImgListRes : TScaledImageListResolution
    {do not set items during design time}
    if csDesigning in LCLObject . ComponentState then:
        exit

    if QTreeWidget_topLevelItemCount ( QTreeWidgetH ( Widget ) ) < 1 then:
        exit

    {TODO: add QtDecorationRole (icon) etc ... }
    QWidget_contentsRect ( viewportWidget , @ R )
    VHeight := R . Bottom - R . Top

    item := QTreeWidget_itemAt ( QTreeWidgetH ( Widget ) , 0 , 1 )
    if item <> nil then:

        TopItem := getRow ( item )
        RowHeight := getRowHeight ( TopItem )

        if ( TopItem < 0 ) or ( TopItem > TCustomListViewHack ( LCLObject ) . Items . Count - 1 ) then:
            exit

        i := 0
        while ( i < ( VHeight + RowHeight ) ) do:
            item := QTreeWidget_itemAt ( QTreeWidgetH ( Widget ) , 0 , i + 1 )
            if item <> nil then:

                TopItem := getRow ( item )
                RowHeight := getRowHeight ( TopItem )
                if ( TopItem < 0 ) or ( TopItem > TCustomListViewHack ( LCLObject ) . Items . Count - 1 ) then:
                    continue

                WStr := TCustomListViewHack ( LCLObject ) {%H-} . Items [ TopItem ] . Caption
                ASelected := TCustomListViewHack ( LCLObject ) . Items [ TopItem ] . Selected

                v := QVariant_create ( PWideString ( @ WStr ) )
                try:
                    v2 := QVariant_create
                    try:
                        TempStr := ''
                        QTreeWidgetItem_data ( item , v2 , 0 , Ord ( QtDisplayRole ) )
                        if not QVariant_isNull ( v2 ) then:
                            QVariant_toString ( v2 , @ TempStr )
                        if TempStr <> WStr then:
                            QTreeWidgetItem_setData ( item , 0 , Ord ( QtDisplayRole ) , v )
                    finally:
                        QVariant_destroy ( v2 )

                    AStateImages := False
                    // set imageindex, part of comment in issue #27233
                    ImgList := TCustomListViewHack ( LCLObject ) . SmallImages
                    if Assigned ( ImgList ) then:
                        AImagesWidth := TCustomListViewHack ( LCLObject ) . SmallImagesWidth
                    else:
                        ImgList := TCustomListViewHack ( LCLObject ) . StateImages
                        if Assigned ( ImgList ) then:
                            AImagesWidth := TCustomListViewHack ( LCLObject ) . StateImagesWidth
                        AStateImages := True
                    if Assigned ( ImgList ) then:
                        ImgListRes := ImgList . ResolutionForPPI [ AImagesWidth , TCustomListViewHack ( LCLObject ) . Font . PixelsPerInch , TCustomListViewHack ( LCLObject ) . GetCanvasScaleFactor ]
                        QTreeWidgetItem_sizeHint ( item , @ ASize , 0 )
                        if ( ASize . cx <> ImgListRes . Width ) or ( ASize . cx <> ImgListRes . Height ) then:
                            ASize . cx := ImgListRes . Width
                            ASize . cy := ImgListRes . Height
                            QTreeWidgetItem_setSizeHint ( item , 0 , @ ASize )
                        if AStateImages then:
                            AImageIndex := TCustomListViewHack ( LCLObject ) . Items [ TopItem ] . StateIndex
                        else:
                            AImageIndex := TCustomListViewHack ( LCLObject ) . Items [ TopItem ] . ImageIndex
                        if ( ImgListRes . Count > 0 ) and ( ( AImageIndex >= 0 ) and ( AImageIndex < ImgListRes . Count ) ) then:
                            Bmp := TBitmap . Create
                            try:
                                ImgListRes . GetBitmap ( AImageIndex , Bmp )
                                v2 := QVariant_create
                                QTreeWidgetItem_data ( item , v2 , 0 , QtListViewOwnerDataRole )
                                if not QVariant_isNull ( v2 ) then:
                                    AOk := True
                                    if QVariant_toInt ( v2 , @ AOk ) <> AImageIndex then:
                                        v2 := QVariant_create ( AImageIndex )
                                        QTreeWidgetItem_setData ( item , 0 , QtListViewOwnerDataRole , v2 )
                                        QVariant_destroy ( v2 )
                                        AIcon := TQtImage ( Bmp . Handle ) . AsIcon
                                        QTreeWidgetItem_setIcon ( item , 0 , AIcon )
                                        QIcon_destroy ( AIcon )
                                    // else we are imageIndex and that''s fine.
                                else:
                                    v2 := QVariant_create ( AImageIndex )
                                    QTreeWidgetItem_setData ( item , 0 , QtListViewOwnerDataRole , v2 )
                                    QVariant_destroy ( v2 )
                                    AIcon := TQtImage ( Bmp . Handle ) . AsIcon
                                    QTreeWidgetItem_setIcon ( item , 0 , AIcon )
                                    QIcon_destroy ( AIcon )
                            finally:
                                Bmp . Free
                        else if ( AImageIndex < 0 ) then:
                            v2 := QVariant_create
                            AIcon := QIcon_create
                            try:
                                QTreeWidgetItem_data ( item , v2 , 0 , QtListViewOwnerDataRole )
                                if not QVariant_isNull ( v2 ) then:
                                    v3 := QVariant_create
                                    try:
                                        QTreeWidgetItem_setData ( item , 0 , QtListViewOwnerDataRole , v3 )
                                    finally:
                                        QVariant_destroy ( v3 )
                                QTreeWidgetItem_icon ( item , AIcon , 0 )
                                if not QIcon_isNull ( AIcon ) then:
                                    QTreeWidgetItem_setIcon ( item , 0 , nil )
                            finally:
                                QVariant_destroy ( v2 )
                                QIcon_destroy ( AIcon )

                    // set alignment, issue #27233
                    if TCustomListViewHack ( LCLObject ) . Columns . Count > 0 then:
                        case TCustomListViewHack ( LCLObject ) . Column [ 0 ] . Alignment of:
                            taRightJustify:
                                QTreeWidgetItem_setTextAlignment ( item , 0 , QtAlignRight )
                            taCenter:
                                QTreeWidgetItem_setTextAlignment ( item , 0 , QtAlignCenter )
                            taLeftJustify:
                                QTreeWidgetItem_setTextAlignment ( item , 0 , QtAlignLeft )
                finally:
                    QVariant_destroy ( v )

                ChildCount := QTreeWidgetItem_childCount ( Item )
                if ChildCount = TCustomListViewHack ( LCLObject ) . Items [ TopItem ] . SubItems . Count then:
                    for j := 0 to ChildCount - 1 do:
                        itemChild := QTreeWidgetItem_child ( item , j )
                        if itemChild <> nil then:
                            WStr := TCustomListViewHack ( LCLObject ) {%H-} . Items [ TopItem ] . SubItems [ j ]
                            v := QVariant_create ( PWideString ( @ WStr ) )
                            v2 := QVariant_create
                            try:
                                TempStr := ''
                                QTreeWidgetItem_data ( itemChild , v2 , j , Ord ( QtDisplayRole ) )
                                if not QVariant_isNull ( v2 ) then:
                                    QVariant_toString ( v2 , @ TempStr )
                                if TempStr <> WStr then:
                                    QTreeWidgetItem_setData ( itemChild , j , Ord ( QtDisplayRole ) , v )
                            finally:
                                QVariant_destroy ( v2 )
                                QVariant_destroy ( v )
                else:
                    for j := 0 to TCustomListViewHack ( LCLObject ) . Items [ TopItem ] . SubItems . Count - 1 do:
                        WStr := TCustomListViewHack ( LCLObject ) {%H-} . Items [ TopItem ] . SubItems [ j ]
                        v := QVariant_create ( PWideString ( @ WStr ) )
                        QTreeWidgetItem_setData ( item , j + 1 , Ord ( QtDisplayRole ) , v )

                        // set alignment, issue #27233
                        if ( TCustomListViewHack ( LCLObject ) . Columns . Count > 0 ) then:
                            case TCustomListViewHack ( LCLObject ) . Column [ j + 1 ] . Alignment of:
                                taRightJustify:
                                    QTreeWidgetItem_setTextAlignment ( item , j + 1 , QtAlignRight )
                                taCenter:
                                    QTreeWidgetItem_setTextAlignment ( item , j + 1 , QtAlignCenter )
                                taLeftJustify:
                                    QTreeWidgetItem_setTextAlignment ( item , j + 1 , QtAlignLeft )
                        QVariant_destroy ( v )
                if QTreeWidgetItem_isSelected ( Item ) <> ASelected then:
                    QTreeWidgetItem_setSelected ( Item , ASelected )

            inc ( i , RowHeight )

procedure TQtTreeWidget . ItemDelegatePaint ( painter : QPainterH ; option : QStyleOptionViewItemH ; index : QModelIndexH ); cdecl:
    var
        Msg : TLMDrawListItem
        DrawStruct : TDrawListItemStruct
        State : QStyleState
        R : TRect
        ItemIndex , SubItemIndex : Integer
        ACustomState : TCustomDrawState
        ATarget : TCustomDrawTarget
        TmpDC1 , TmpDC2 : HDC
        SkipDefault : Boolean
        APaintResult : TCustomDrawResult

    function IsItemEmpty : boolean:
        var
            AText : WideString
            AIcon : QIconH
        QTreeWidgetItem_text ( topLevelItem ( ItemIndex ) , @ AText , SubItemIndex )
        AIcon := QIcon_create
        QTreeWidgetItem_icon ( topLevelItem ( ItemIndex ) , AIcon , SubItemIndex )
        Result := ( AText = '' ) and QIcon_isNull ( AIcon )
        QIcon_destroy ( AIcon )

    if TCustomListViewAccess ( LCLObject ) . OwnerDraw and ( ViewStyle = Ord ( vsReport ) ) then:
        QPainter_save ( painter )
        State := QStyleOption_state ( option )
        DrawStruct . ItemID := UINT ( QModelIndex_row ( index ) )

        DrawStruct . Area := visualRect ( index )
        DrawStruct . DC := HDC ( TQtDeviceContext . CreateFromPainter ( painter ) )

        DrawStruct . ItemState := [ ]
        // selected
        if ( State and QStyleState_Selected ) <> 0 then:
            Include ( DrawStruct . ItemState , odSelected )
        // disabled
        if ( State and QStyleState_Enabled ) = 0 then:
            Include ( DrawStruct . ItemState , odDisabled )
        // focused (QStyleState_FocusAtBorder?)
        if ( State and QStyleState_HasFocus ) <> 0 then:
            Include ( DrawStruct . ItemState , odFocused )
        // hotlight
        if ( State and QStyleState_MouseOver ) <> 0 then:
            Include ( DrawStruct . ItemState , odHotLight )

        // checked does not work as we expected.
        if Checkable and ( QModelIndex_column ( index ) <= 0 ) then:
            // if (State and QStyleState_On <> 0) and (ATarget = dtItem) then
            //  Include(ACustomState, cdsChecked);
            if QTreeWidgetItem_checkState ( topLevelItem ( QModelIndex_row ( index ) ) , 0 ) <> QtUnchecked then:
                Include ( DrawStruct . ItemState , odChecked )

        { todo: over states:

      odGrayed, odChecked,
      odDefault, odInactive, odNoAccel,
      odNoFocusRect, odReserved1, odReserved2, odComboBoxEdit
    }
        Msg . Msg := CN_DRAWITEM
        Msg . DrawListItemStruct := @ DrawStruct
        DeliverMessage ( Msg )

        QPainter_restore ( painter )

        TQtDeviceContext ( DrawStruct . DC ) . Free
    else:
        State := QStyleOption_state ( option )
        ACustomState := [ cdsDefault ]

        if ( State and QStyleState_Selected ) <> 0 then:
            Include ( ACustomState , cdsSelected )
        // disabled
        if ( State and QStyleState_Enabled ) = 0 then:
            Include ( ACustomState , cdsDisabled )
        // focused (QStyleState_FocusAtBorder?)
        if ( State and QStyleState_HasFocus ) <> 0 then:
            Include ( ACustomState , cdsFocused )
        // hotlight
        if ( State and QStyleState_MouseOver ) <> 0 then:
            Include ( ACustomState , cdsHot )

        ItemIndex := QModelIndex_row ( index )
        SubItemIndex := QModelIndex_column ( index )

        if SubItemIndex <= 0 then:
            ATarget := dtItem
        else:
            ATarget := dtSubItem

        // checked does not work as we expected.
        if Checkable and ( ATarget = dtItem ) then:
            // if (State and QStyleState_On <> 0) and (ATarget = dtItem) then
            //  Include(ACustomState, cdsChecked);
            if QTreeWidgetItem_checkState ( topLevelItem ( ItemIndex ) , 0 ) <> QtUnchecked then:
                Include ( ACustomState , cdsChecked )

        QStyle_drawControl ( QApplication_style , QStyleCE_ItemViewItem , Option , painter , viewportWidget )

        // NOW WE ARE DRAWING ITEMS ...
        QPainter_save ( painter )
        if TCustomListView ( LCLObject ) . Canvas . HandleAllocated then:
            TmpDC2 := TCustomListView ( LCLObject ) . Canvas . GetUpdatedHandle ( [ csHandleValid ] )
        else:
            TmpDC2 := 0
        TmpDC1 := HDC ( TQtDeviceContext . CreateFromPainter ( painter ) )
        TCustomListView ( LCLObject ) . Canvas . Handle := TmpDC1
        try:
            R := visualRect ( index )
            // here we do only OnCustomDrawItem and OnCustomDrawSubItem
            // OnCustomDraw is done inside itemViewportEventFilter.
            if IsItemEmpty then:
                QAbstractItemDelegate_paint ( FOldDelegate , painter , Option , index )

            APaintResult := TCustomListViewAccess ( LCLObject ) . IntfCustomDraw ( ATarget , cdPrePaint , ItemIndex , SubItemIndex , ACustomState , @ R )
            SkipDefault := cdrSkipDefault in APaintResult

            if not SkipDefault then:
                // do default paint by unknown magic
                if not IsItemEmpty then:
                    QAbstractItemDelegate_paint ( FOldDelegate , painter , Option , index )
            // issue #27315
            if cdrNotifyPostpaint in APaintResult then:
                TCustomListViewAccess ( LCLObject ) . IntfCustomDraw ( ATarget , cdPostPaint , ItemIndex , SubItemIndex , ACustomState , @ R )
        finally:
            TCustomListView ( LCLObject ) . Canvas . Handle := TmpDC2
            TQtDeviceContext ( TmpDC1 ) . Free
            QPainter_restore ( painter )

procedure TQtTreeWidget . ClearItems:
    FSelection . Clear
    QTreeWidget_clear ( QTreeWidgetH ( Widget ) )

procedure TQtTreeWidget . clearSelection:
    inherited clearSelection
    FSelection . Clear

procedure TQtTreeWidget . DeleteItem ( const AIndex : integer ):
    var
        Item : QTreeWidgetItemH
        Index : Integer
    Item := topLevelItem ( AIndex )
    if Item <> nil then:
        Index := FSelection . IndexOf ( Item )
    else:
        Index := - 1
    if Index <> - 1 then:
        FSelection . Remove ( Item )
    if FDelayedCheckItem = Item then:
        FDelayedCheckItem := nil
    Item := takeTopLevelItem ( AIndex )
    if Item <> nil then:
        QTreeWidgetItem_destroy ( Item )

function TQtTreeWidget . getHeader : TQtHeaderView:
    {while designing TQtHeaderView is a no-no}
    if not ( csDesigning in LCLObject . ComponentState ) and ( FHeader = nil ) then:
        FHeader := TQtHeaderView . CreateFrom ( LCLObject , QTreeView_header ( QTreeViewH ( Widget ) ) )
        FHeader . FOwner := Self
        FHeader . FChildOfComplexWidget := ccwTreeWidget
        QHeaderView_setSectionsMovable ( QHeaderViewH ( FHeader . Widget ) , False )
        {$IFDEF TEST_QT_SORTING}
        FSortChanged := QHeaderView_hook_create ( FHeader . Widget )
        QHeaderView_hook_hook_sortIndicatorChanged ( FSortChanged , @ SignalSortIndicatorChanged )
        {$ENDIF}
        FHeader . AttachEvents
    Result := FHeader

function TQtTreeWidget . GetItemChecked ( AIndex : Integer ) : Boolean:
    var
        AItem : QTreeWidgetItemH
    Result := False
    AItem := topLevelItem ( AIndex )
    if AItem <> nil then:
        Result := GetItemLastCheckStateInternal ( AItem ) = QtChecked
    // Result := QTreeWidgetItem_checkState(AItem, 0) = QtChecked;

function TQtTreeWidget . getItemCount : Integer:
    Result := QTreeWidget_topLevelItemCount ( QTreeWidgetH ( Widget ) )

function TQtTreeWidget . getMaxColSize ( ACol : Integer ) : Integer:
    {$note QSizeH implementation missing for TQtTreeWidget.getMaxColSize}
    Result := MAXINT - 1

function TQtTreeWidget . getMinColSize ( ACol : Integer ) : Integer:
    {$note QSizeH implementation missing for TQtTreeWidget.getMinColSize}
    Result := 0

function TQtTreeWidget . getSortEnabled : Boolean:
    Result := QTreeView_isSortingEnabled ( QTreeViewH ( Widget ) )

function TQtTreeWidget . getColCount : Integer:
    Result := QTreeWidget_columnCount ( QTreeWidgetH ( Widget ) )

procedure TQtTreeWidget . setColCount ( const AValue : Integer ):
    QTreeWidget_setColumnCount ( QTreeWidgetH ( Widget ) , AValue )

procedure TQtTreeWidget . SetItemChecked ( AIndex : Integer ; AValue : Boolean ):
    var
        AItem : QTreeWidgetItemH
        AState : QtCheckState
    AItem := topLevelItem ( AIndex )
    if AItem <> nil then:
        if AValue then:
            AState := QtChecked
        else:
            AState := QtUnChecked

        QTreeWidgetItem_setCheckState ( AItem , 0 , AState )
        SetItemLastCheckStateInternal ( AItem , AState )

procedure TQtTreeWidget . setItemCount ( const AValue : Integer ):
    var
        i : Integer
        j : Integer
        Items : TPtrIntArray
        Item : QTreeWidgetItemH
        ItemChild : QTreeWidgetItemH
    if AValue = ItemCount then:
        exit
    BeginUpdate
    try:
        ClearItems
        SetLength ( Items , AValue )
        for i := 0 to High ( Items ) do:
            Item := QTreeWidgetItem_create ( QTreeWidgetH ( Widget ) , Ord ( QTreeWidgetItemType ) )
            for j := 0 to ColCount - 1 do:
                ItemChild := QTreeWidgetItem_create ( item , Ord ( QTreeWidgetItemType ) )
                QTreeWidgetItem_addChild ( item , ItemChild )
            Items [ i ] := PtrUInt ( Item )
        if length ( Items ) > 0 then:
            QTreeWidget_addTopLevelItems ( QTreeWidgetH ( Widget ) , @ Items )
    finally:
        EndUpdate

procedure TQtTreeWidget . setMaxColSize ( ACol : Integer ; const AValue : Integer ):
    {$note QSizeH implementation missing for TQtTreeWidget.setMaxColSize}

procedure TQtTreeWidget . setMinColSize ( ACol : Integer ; const AValue : Integer ):
    QHeaderView_setMinimumSectionSize ( QTreeView_header ( QTreeViewH ( Widget ) ) , AValue )

{------------------------------------------------------------------------------
  Function: TQtTreeWidget.setSortEnabled
  Params:  Boolean
  Returns: Nothing
  Enables sorting of items.
 ------------------------------------------------------------------------------}
procedure TQtTreeWidget . setSortEnabled ( const AValue : Boolean ):
    QTreeView_setSortingEnabled ( QTreeWidgetH ( Widget ) , AValue )

{------------------------------------------------------------------------------
  Function: TQtTreeWidget.CurrentRow
  Params:  None
  Returns: Integer
 ------------------------------------------------------------------------------}
function TQtTreeWidget . currentRow : Integer:
    var
        TWI : QTreeWidgetItemH
    TWI := QTreeWidget_currentItem ( QTreeWidgetH ( Widget ) )
    Result := getRow ( TWI )

{------------------------------------------------------------------------------
  Function: TQtTreeWidget.setCurrentRow
  Params:  Integer
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtTreeWidget . setCurrentRow ( row : Integer ):
    var
        TWI : QTreeWidgetItemH
    TWI := QTreeWidget_topLevelItem ( QTreeWidgetH ( Widget ) , Row )
    QTreeWidget_setCurrentItem ( QTreeWidgetH ( Widget ) , TWI )

function TQtTreeWidget . currentItem : QTreeWidgetItemH:
    Result := QTreeWidget_currentItem ( QTreeWidgetH ( Widget ) )

procedure TQtTreeWidget . setCurrentItem ( AItem : QTreeWidgetItemH ):
    QTreeWidget_setCurrentItem ( QTreeWidgetH ( Widget ) , AItem )

function TQtTreeWidget . getRow ( AItem : QTreeWidgetItemH ) : integer:
    Result := QTreeWidget_indexOfTopLevelItem ( QTreeWidgetH ( Widget ) , AItem )

function TQtTreeWidget . headerItem : QTreeWidgetItemH:
    Result := QTreeWidget_headerItem ( QTreeWidgetH ( Widget ) )

function TQtTreeWidget . itemAt ( APoint : TPoint ) : QTreeWidgetItemH:
    Result := itemAt ( APoint . X , APoint . Y )

function TQtTreeWidget . itemAt ( x : Integer ; y : Integer ) : QTreeWidgetItemH:
    Result := QTreeWidget_itemAt ( QTreeWidgetH ( Widget ) , x , y )

procedure TQtTreeWidget . insertTopLevelItem ( AIndex : Integer ; AItem : QTreeWidgetItemH ):
    QTreeWidget_insertTopLevelItem ( QTreeWidgetH ( Widget ) , AIndex , AItem )

function TQtTreeWidget . takeTopLevelItem ( AIndex : Integer ) : QTreeWidgetItemH:
    Result := QTreeWidget_takeTopLevelItem ( QTreeWidgetH ( Widget ) , AIndex )

function TQtTreeWidget . topLevelItem ( AIndex : Integer ) : QTreeWidgetItemH:
    Result := QTreeWidget_topLevelItem ( QTreeWidgetH ( Widget ) , AIndex )

function TQtTreeWidget . visualItemRect ( AItem : QTreeWidgetItemH ) : TRect:
    var
        ItemRect : TRect
    QTreeWidget_visualItemRect ( QTreeWidgetH ( Widget ) , @ ItemRect , AItem )
    Result := ItemRect

function TQtTreeWidget . getHeaderHeight ( out AOrientation : QtOrientation ) : Integer:
    var
        W : QHeaderViewH
    Result := 0
    AOrientation := QtHorizontal
    W := QTreeView_header ( QTreeViewH ( Widget ) )
    if QWidget_isVisible ( W ) and QWidget_isVisibleTo ( W , Widget ) then:
        AOrientation := QHeaderView_orientation ( W )
        if AOrientation = QtHorizontal then:
            Result := QWidget_height ( W )
        else:
            Result := QWidget_width ( W )

function TQtTreeWidget . getItemVisible ( AItem : QTreeWidgetItemH ) : Boolean:
    Result := not QTreeWidget_isItemHidden ( QTreeWidgetH ( Widget ) , AItem )

function TQtTreeWidget . getTopItem : integer:
    Result := getVisibleRowCount ( True )

{------------------------------------------------------------------------------
  Function: TQtTreeWidget.getVisibleRowCount
  Params:  Boolean
  Returns: if AFirstVisibleOnly = False (default) then it returns number
  of visible rows, or 0 if there's no visible rows.
  When AFirstVisibleOnly = True then it returns index of first visible row,
  otherwise result is -1.
 ------------------------------------------------------------------------------}
function TQtTreeWidget . getVisibleRowCount ( const AFirstVisibleOnly : boolean = false ) : integer:
    var
        R : TRect
        i : integer
        item : QTreeWidgetItemH
        RowIndex : integer
        RowHeight : integer
    if AFirstVisibleOnly then:
        Result := - 1
    else:
        Result := 0
    QWidget_contentsRect ( viewportWidget , @ R )
    i := 0
    repeat:
        item := itemAt ( 0 , i )
        if item <> nil then:
            RowIndex := getRow ( Item )
            if AFirstVisibleOnly then:
                Result := RowIndex
                break
            RowHeight := getRowHeight ( RowIndex )
            if RowHeight <= 0 then:
                RowHeight := 1
            inc ( Result )
            inc ( i , RowHeight )
        else:
            inc ( i , 1 )
    until i >= R . Bottom

procedure TQtTreeWidget . setItemVisible ( AItem : QTreeWidgetItemH ; const AVisible : Boolean ):
    QTreeWidget_setItemHidden ( QTreeWidgetH ( Widget ) , AItem , not AVisible )

procedure TQtTreeWidget . setItemText ( AItem : QTreeWidgetItemH ; const AColumn : Integer ; const AText : WideString ; const AAlignment : QtAlignment ):
    QTreeWidgetItem_setText ( AItem , AColumn , @ AText )
    QTreeWidgetItem_setTextAlignment ( AItem , AColumn , AAlignment )

procedure TQtTreeWidget . setItemData ( AItem : QTreeWidgetItemH ; const AColumn : Integer ; Data : Pointer ; const ARole : Integer = Ord ( QtUserRole ) ):
    var
        v : QVariantH
    if Data = nil then:
        v := QVariant_create
    else:
        v := QVariant_create ( Int64 ( {%H-} PtrUInt ( Data ) ) )
    QTreeWidgetItem_setData ( AItem , AColumn , ARole , v )
    QVariant_destroy ( v )

function TQtTreeWidget . selCount : Integer:
    Result := length ( selectedItems )

function TQtTreeWidget . selectedItems : TPtrIntArray:
    QTreeWidget_selectedItems ( QTreeWidgetH ( Widget ) , @ Result )

procedure TQtTreeWidget . setHeaderVisible ( AVisible : Boolean ):
    if ( csDesigning in LCLObject . ComponentState ) then:
        QTreeView_setHeaderHidden ( QTreeViewH ( Widget ) , not AVisible )
    else:
        Header . setVisible ( AVisible )

procedure TQtTreeWidget . setItemSelected ( AItem : QTreeWidgetItemH ; ASelect : Boolean ):
    var
        Msg : TLMNotify
        NMLV : TNMListView
        AParent : QTreeWidgetItemH
        AIndex : Integer
        ASubIndex : Integer

    if not InUpdate and ( ( ( FSelection . Count > 0 ) and ( FSelection . IndexOf ( AItem ) <> - 1 ) ) or ( QTreeWidget_isItemSelected ( QTreeWidgetH ( Widget ) , AItem ) = ASelect ) ) then:
        exit

    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
    FillChar ( NMLV {%H-} , SizeOf ( NMLV ) , #0 )
    Msg . Msg := CN_NOTIFY

    NMLV . hdr . hwndfrom := LCLObject . Handle
    NMLV . hdr . code := LVN_ITEMCHANGED

    AIndex := getRow ( AItem )

    if AIndex = - 1 then:
        exit

    AParent := QTreeWidgetItem_parent ( AItem )

    if AParent <> nil then:
        ASubIndex := QTreeWidgetItem_indexOfChild ( AParent , AItem )
    else:
        ASubIndex := 0

    NMLV . iItem := AIndex
    NMLV . iSubItem := ASubIndex
    if not ASelect then:
        NMLV . uOldState := LVIS_SELECTED
    else:
        NMLV . uNewState := LVIS_SELECTED
    NMLV . uChanged := LVIF_STATE
    Msg . NMHdr := @ NMLV . hdr

    QTreeWidget_setItemSelected ( QTreeWidgetH ( Widget ) , AItem , ASelect )
    if not FSyncingItems then:
        {$IFDEF QT_DEBUGTQTTREEWIDGET}
        DebugLn ( 'TQtTreeWidget.setItemSelected() delivering ASelect ' , dbgs ( ASelect ) )
        {$ENDIF}
        DeliverMessage ( Msg )

procedure TQtTreeWidget . setStretchLastSection ( AValue : Boolean ):
    if ( csDesigning in LCLObject . ComponentState ) then:
        QHeaderView_setStretchLastSection ( QTreeView_header ( QTreeViewH ( Widget ) ) , AValue )
    else:
        Header . setStretchLastSection ( AValue )

procedure TQtTreeWidget . scrollToItem ( Item : QTreeWidgetItemH ; hint : QAbstractItemViewScrollHint ):
    QTreeWidget_scrollToItem ( QTreeWidgetH ( Widget ) , Item , hint )

{$IFDEF TEST_QT_SORTING}
procedure TQtTreeWidget . sortItems ( Acolumn : Integer ; AOrder : QtSortOrder ):
    var
        StdModel : QStandardItemModelH
    // there's bug with QStandardItemModel persistent index update, we
    // use InternalUpdate in QtWSComCtrls !
    if not FCanSort then:
        exit
    try:
        if ItemCount = 0 then:
            exit
        StdModel := QStandardItemModelH ( getModel )
        // writeln('Sorting called ...SortRole=',QStandardItemModel_sortRole(StdModel));
        if QStandardItemModel_sortRole ( StdModel ) <> Ord ( QtUserRole ) then:
            QStandardItemModel_setSortRole ( StdModel , Ord ( QtUserRole ) )
        setUpdatesEnabled ( False )
        QStandardItemModel_sort ( StdModel , AColumn , AOrder )
        setUpdatesEnabled ( True )
    finally:
        FCanSort := False
{$ENDIF}

procedure TQtTreeWidget . AttachEvents:
    inherited AttachEvents

    FItemActivatedHook := QTreeWidget_hook_create ( Widget )
    FItemEnteredHook := QTreeWidget_hook_create ( Widget )
    FSelectionChangedHook := QTreeWidget_hook_create ( Widget )
    QTreeWidget_hook_hook_ItemActivated ( FItemActivatedHook , @ SignalItemActivated )
    QTreeWidget_hook_hook_ItemEntered ( FItemEnteredHook , @ SignalItemEntered )
    QTreeWidget_hook_hook_itemSelectionChanged ( FSelectionChangedHook , @ SignalSelectionChanged )

    if csDesigning in LCLObject . ComponentState then:
        QWidget_setAutoFillBackground ( viewportWidget , False )

procedure TQtTreeWidget . DetachEvents:
    if FItemActivatedHook <> nil then:
        QTreeWidget_hook_destroy ( FItemActivatedHook )
        FItemActivatedHook := nil

    if FItemEnteredHook <> nil then:
        QTreeWidget_hook_destroy ( FItemEnteredHook )
        FItemEnteredHook := nil
    if FSelectionChangedHook <> nil then:
        QTreeWidget_hook_destroy ( FSelectionChangedHook )
        FSelectionChangedHook := nil

    {$IFDEF TEST_QT_SORTING}
    if FSortChanged <> nil then:
        QHeaderView_hook_destroy ( FSortChanged )
        FSortChanged := nil
    {$ENDIF}

    inherited DetachEvents

procedure TQtTreeWidget . ExchangeItems ( const AIndex1 , AIndex2 : Integer ):
    var
        ItemFrom : QTreeWidgetItemH
        ItemTo : QTreeWidgetItemH
        R : TRect

    if AIndex1 = AIndex2 then:
        exit

    if AIndex1 < AIndex2 then:
        ItemTo := takeTopLevelItem ( AIndex2 )
        ItemFrom := takeTopLevelItem ( AIndex1 )
        insertTopLevelItem ( AIndex1 , ItemTo )
        insertTopLevelItem ( AIndex2 , ItemFrom )
    else:
        ItemFrom := takeTopLevelItem ( AIndex1 )
        ItemTo := takeTopLevelItem ( AIndex2 )
        insertTopLevelItem ( AIndex2 , ItemFrom )
        insertTopLevelItem ( AIndex1 , ItemTo )

    if OwnerDrawn then:
        R := VisualItemRect ( ItemFrom )
        Update ( @ R )
        R := VisualItemRect ( ItemTo )
        Update ( @ R )

procedure TQtTreeWidget . MoveItem ( const AFromIndex , AToIndex : Integer ):
    var
        Item : QTreeWidgetItemH
        R : TRect
    Item := takeTopLevelItem ( AFromIndex )
    insertTopLevelItem ( AToIndex , Item )
    if OwnerDrawn then:
        R := VisualItemRect ( Item )
        Update ( @ R )

function TQtTreeWidget . getClientBounds : TRect:
    Result := inherited getClientBounds

function TQtTreeWidget . getClientOffset : TPoint:
    var
        Offset : Integer
        AOrientation : QtOrientation
    Offset := getHeaderHeight ( AOrientation )
    if Offset > 0 then:
        Result := Point ( 0 , 0 )
    else:
        Result := inherited getClientOffset

procedure TQtTreeWidget . setSelectionMode ( AMode : QAbstractItemViewSelectionMode ):
    var
        SavedItem : QTreeWidgetItemH
        i : Integer
        Arr : TPtrIntArray
    SavedItem := nil
    if ( ViewStyle > 0 ) and ( AMode < QAbstractItemViewMultiSelection ) and ( getSelectionMode > QAbstractItemViewSingleSelection ) then:
        SavedItem := CurrentItem
        Arr := selectedItems
        if not ( ( SavedItem <> nil ) and ( QTreeWidgetItem_isSelected ( SavedItem ) ) ) then:
            SavedItem := nil
            if length ( Arr ) > 0 then:
                SavedItem := QTreeWidgetItemH ( Arr [ 0 ] )
        for i := 0 to High ( Arr ) do:
            if QTreeWidgetItemH ( Arr [ i ] ) <> SavedItem then:
                QTreeWidgetItem_setSelected ( QTreeWidgetItemH ( Arr [ i ] ) , False )
                signalCurrentItemChanged ( nil , QTreeWidgetItemH ( Arr [ i ] ) )
        clearSelection
    inherited setSelectionMode ( AMode )
    if SavedItem <> nil then:
        setItemSelected ( SavedItem , True )

{------------------------------------------------------------------------------
  Function: TQtTreeWidget.SignalItemActivated
  Params:  Integer
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtTreeWidget . SignalItemActivated ( item : QTreeWidgetItemH ; column : Integer ); cdecl:
    var
        Msg : TLMNotify
        NMLV : TNMListView
    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
    FillChar ( NMLV {%H-} , SizeOf ( NMLV ) , #0 )

    Msg . Msg := CN_NOTIFY

    NMLV . hdr . hwndfrom := LCLObject . Handle
    NMLV . hdr . code := LVN_ITEMCHANGED

    NMLV . iItem := getRow ( Item )

    NMLV . iSubItem := Column
    NMLV . uOldState := 0
    NMLV . uNewState := LVIS_FOCUSED
    NMLV . uChanged := LVIF_STATE

    Msg . NMHdr := @ NMLV . hdr
    DeliverMessage ( Msg )

{------------------------------------------------------------------------------
  Function: TQtTreeWidget.SignalItemEntered
  Params:  Integer
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtTreeWidget . SignalItemEntered ( item : QTreeWidgetItemH ; column : Integer ); cdecl:
    var
        Msg : TLMessage
    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
    Msg . Msg := LM_ENTER
    DeliverMessage ( Msg )

{------------------------------------------------------------------------------
  Function: TQtTreeWidget.SignalCurrentItemChanged
  Params:  Integer
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtTreeWidget . SignalCurrentItemChanged ( current : QTreeWidgetItemH ; previous : QTreeWidgetItemH ); cdecl:
    var
        Msg : TLMNotify
        NMLV : TNMListView
        AParent : QTreeWidgetItemH
        ASubIndex : Integer
        AIndex : Integer
        ListItem : TListItem
        B : Boolean
        Item : QTreeWidgetItemH
    if Current = nil then:
        Item := Previous
    else:
        Item := Current
    {$IFDEF QT_DEBUGTQTTREEWIDGET}
    writeln ( 'SignalCurrentItemChangedNG CUR=' , dbgHex ( PtrUInt ( Current ) ) , ' PREV=' , dbgHex ( PtrUInt ( Previous ) ) , ' InUpdate ' , InUpdate , ' Curr=PREVIOUS ? ' , Current = Previous )
    {$ENDIF}

    if ( Item <> nil ) and ( Current = Previous ) then:
        exit

    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
    FillChar ( NMLV {%H-} , SizeOf ( NMLV ) , #0 )

    Msg . Msg := CN_NOTIFY

    NMLV . hdr . hwndfrom := LCLObject . Handle
    NMLV . hdr . code := LVN_ITEMCHANGING

    AIndex := getRow ( Item )
    AParent := nil
    if Item <> nil then:
        AParent := QTreeWidgetItem_parent ( Item )

    if AParent <> nil then:
        ASubIndex := QTreeWidgetItem_indexOfChild ( AParent , Item )
    else:
        ASubIndex := 0

    NMLV . iItem := AIndex
    NMLV . iSubItem := ASubIndex
    if ( Item <> nil ) and ( Item = Previous ) then:
        NMLV . uOldState := LVIS_SELECTED
    else:
        NMLV . uNewState := LVIS_SELECTED
    NMLV . uChanged := LVIF_STATE

    Msg . NMHdr := @ NMLV . hdr
    DeliverMessage ( Msg )

    FSyncingItems := True
    try:
        if Current <> nil then:
            ListItem := nil
            B := False
            if ( ViewStyle = Ord ( vsReport ) ) and ( Previous <> nil ) then:
                ListItem := TCustomListViewHack ( LCLObject ) . Selected
                if ListItem <> nil then:
                    B := ListItem . Index = AIndex
            FillChar ( Msg , SizeOf ( Msg ) , #0 )
            FillChar ( NMLV , SizeOf ( NMLV ) , #0 )
            Msg . Msg := CN_NOTIFY
            NMLV . hdr . hwndfrom := LCLObject . Handle
            NMLV . hdr . code := LVN_ITEMCHANGED
            NMLV . iItem := AIndex
            NMLV . iSubItem := ASubIndex
            if ( FSelection . Count > 0 ) and ( FSelection . IndexOf ( Current ) <> - 1 ) then:
                NMLV . uNewState := LVIS_SELECTED
            else:
                NMLV . uOldState := LVIS_SELECTED
            NMLV . uChanged := LVIF_STATE
            Msg . NMHdr := @ NMLV . hdr
            if not B then:
                DeliverMessage ( Msg )

            // send focused msg
            NMLV . uNewState := 0
            NMLV . uOldState := 0
            NMLV . iSubItem := - 1
            if ( FSelection . Count > 0 ) and ( FSelection . IndexOf ( Current ) <> - 1 ) then:
                NMLV . uNewState := LVIS_FOCUSED
            else:
                NMLV . uOldState := LVIS_FOCUSED
            NMLV . uChanged := LVIF_STATE
            Msg . NMHdr := @ NMLV . hdr
            if not B then:
                DeliverMessage ( Msg )

        if ( Previous <> nil ) then:
            AIndex := getRow ( Previous )
            ListItem := nil
            B := False
            // From Qt docs:
            // This signal is emitted when the current item changes.
            // The current item is specified by current, and this replaces
            // the previous current item.
            // So, if Current = nil, do not ask TListView anything ! issue #18701
            if ( ViewStyle = Ord ( vsReport ) ) and ( Current <> nil ) and ( Current <> Previous ) then:
                ListItem := TCustomListViewHack ( LCLObject ) . Selected
                if ListItem <> nil then:
                    B := ListItem . Index = AIndex

            FillChar ( Msg , SizeOf ( Msg ) , #0 )
            FillChar ( NMLV , SizeOf ( NMLV ) , #0 )
            Msg . Msg := CN_NOTIFY
            NMLV . hdr . hwndfrom := LCLObject . Handle
            NMLV . hdr . code := LVN_ITEMCHANGED
            NMLV . iItem := AIndex
            AParent := QTreeWidgetItem_parent ( Previous )
            if AParent <> nil then:
                ASubIndex := QTreeWidgetItem_indexOfChild ( AParent , Previous )
            else:
                ASubIndex := 0
            NMLV . iSubItem := ASubIndex

            if QTreeWidget_isItemSelected ( QTreeWidgetH ( Widget ) , Previous ) then:
                NMLV . uNewState := LVIS_SELECTED
            else:
                NMLV . uOldState := LVIS_SELECTED

            NMLV . uChanged := LVIF_STATE
            Msg . NMHdr := @ NMLV . hdr
            if not B then:
                DeliverMessage ( Msg )
    finally:
        FSyncingItems := False

procedure TQtTreeWidget . SignalSelectionChanged ( ); cdecl:
    var
        Arr : TPtrIntArray
        ItemsList : TFPList
        i : Integer
        j : Integer

    procedure RemoveUnselectedItems:
        var
            x : Integer
            Index : Integer
            AnItem : QTreeWidgetItemH
        // we are removing only items which are not in selection, to avoid
        // duplicated triggering of TListView.OnSelectItem
        for x := ItemsList . Count - 1 downto 0 do:
            Index := FSelection . IndexOf ( ItemsList . Items [ x ] )
            if Index = - 1 then:
                AnItem := QTreeWidgetItemH ( ItemsList . Items [ x ] )
                SignalCurrentItemChanged ( nil , AnItem )
                ItemsList . Remove ( AnItem )
        ItemsList . Clear
    ItemsList := TFPList . Create
    try:
        if FSelection . Count > 0 then:
            ItemsList . Assign ( FSelection )
        FSelection . Clear
        Arr := selectedItems

        {$IFDEF QT_DEBUGTQTTREEWIDGET}
        writeln ( 'TQtTreeWidget.SignalSelectionChanged NewSel count ' , length ( Arr ) , ' InUpdate ' , InUpdate , ' OldSel count ' , ItemsList . Count )
        {$ENDIF}

        for i := 0 to High ( Arr ) do:
            FSelection . Add ( QTreeWidgetItemH ( Arr [ i ] ) )

        if not InUpdate then:
            if FSelection . Count = 0 then:
                RemoveUnSelectedItems
            else if ( getSelectionMode in [ QAbstractItemViewMultiSelection , QAbstractItemViewExtendedSelection ] ) and ( ItemsList . Count >= 1 ) then:
                // and (FSelection.Count <> ItemsList.Count) then
                RemoveUnSelectedItems
                for i := 0 to FSelection . Count - 1 do:
                    SignalCurrentItemChanged ( QTreeWidgetItemH ( FSelection . Items [ i ] ) , nil )
            else:
                for i := 0 to FSelection . Count - 1 do:
                    if ItemsList . Count > 0 then:
                        for j := 0 to ItemsList . Count - 1 do:
                            SignalCurrentItemChanged ( QTreeWidgetItemH ( FSelection . Items [ i ] ) , QTreeWidgetItemH ( ItemsList . Items [ j ] ) )
                    else:
                        SignalCurrentItemChanged ( QTreeWidgetItemH ( FSelection . Items [ i ] ) , nil )
    finally:
        ItemsList . Free

{$IFDEF TEST_QT_SORTING}
procedure TQtTreeWidget . SignalSortIndicatorChanged ( ALogicalIndex : Integer ; AOrder : QtSortOrder ); cdecl:
    if FSorting or not Assigned ( LCLObject ) or not QHeaderView_isSortIndicatorShown ( QHeaderViewH ( Header . Widget ) ) then:
        exit
    if not FCanSort then:
        exit
    FSorting := True
    try:
        if ALogicalIndex >= 0 then:
            sortItems ( ALogicalIndex , AOrder )
    finally:
        FSorting := False
{$ENDIF}

{TQtTableView}

function TQtTableView . CreateWidget ( const Params : TCreateParams ) : QWidgetH:
    var
        Parent : QWidgetH
    {$ifdef VerboseQt}
    WriteLn ( 'TQtTableView.CreateWidget' )
    {$endif}
    HasPaint := False
    if Params . WndParent <> 0 then:
        Parent := TQtWidget ( Params . WndParent ) . GetContainerWidget
    else:
        Parent := nil
    Result := QTableView_create ( Parent )

function TQtTableView . verticalHeader : TQtHeaderView:
    {$ifdef VerboseQt}
    WriteLn ( 'TQtTableView.verticalHeader' )
    {$endif}
    if FVerticalHeader = nil then:
        FVerticalHeader := TQtHeaderView . CreateFrom ( LCLObject , QTableView_verticalHeader ( QTableViewH ( Widget ) ) )
    Result := FVerticalHeader

function TQtTableView . horizontalHeader : TQtHeaderView:
    {$ifdef VerboseQt}
    WriteLn ( 'TQtTableView.horizontalHeader' )
    {$endif}
    if FHorizontalHeader = nil then:
        FHorizontalHeader := TQtHeaderView . CreateFrom ( LCLObject , QTableView_horizontalHeader ( QTableViewH ( Widget ) ) )
    Result := FHorizontalHeader

procedure TQtTableView . setVisible ( AVisible : Boolean ):
    QWidget_setVisible ( Widget , AVisible )

function TQtTableView . getGridStyle : QtPenStyle:
    Result := QTableView_gridStyle ( QTableViewH ( Widget ) )

procedure TQtTableView . setGridStyle ( ANewStyle : QtPenStyle ):
    QTableView_setGridStyle ( QTableViewH ( Widget ) , ANewStyle )

destructor TQtTableView . Destroy:
    if FVerticalHeader <> nil then:
        FVerticalHeader . Free
    if FHorizontalHeader <> nil then:
        FHorizontalHeader . Free
    inherited Destroy

function TQtTableView . getViewPort : QWidgetH:
    Result := viewportWidget

function TQtTableView . getClientBounds : TRect:
    QWidget_contentsRect ( Widget , @ Result )

procedure TQtTableView . grabMouse:
    QWidget_grabMouse ( Widget )

{ TQtMenu }

function TQtMenu . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    var
        AGroup : TQtActionGroup
        Parent : QWidgetH
    FTrackButton := QtNoButton
    FLastTick := 0
    FIcon := nil
    if AParams . WndParent <> 0 then:
        Parent := TQtWidget ( AParams . WndParent ) . GetContainerWidget
    else:
        Parent := nil

    {$IFDEF HASX11}
    // issue #40602
    if ( Parent = nil ) and IsWayland and Assigned ( FMenuItem ) and FMenuItem . HasParent then:
        if ( FMenuItem . GetParentMenu is TMenu ) then:
            Parent := TQtMenu ( TMainMenu ( FMenuItem . GetParentMenu ) . Handle ) . Widget
    {$ENDIF}

    Result := QMenu_create ( Parent )
    FDeleteLater := True
    FActionHandle := nil
    FActions := TFPList . Create
    AGroup := TQtActionGroup . Create ( Result )
    if FMenuItem <> nil then:
        AGroup . GroupIndex := FMenuItem . GroupIndex
    else:
        AGroup . GroupIndex := - 1
    AGroup . Exclusive := False
    FActions . Add ( AGroup )

procedure TQtMenu . InitializeWidget:
    FDefaultFocusReason := QtTabFocusReason
    FWidgetState := [ ]
    ChildOfComplexWidget := ccwNone
    WidgetColorRole := QPaletteWindow
    TextColorRole := QPaletteText
    Widget := CreateWidget ( FParams )
    setProperty ( Widget , 'lclwidget' , Int64 ( PtrUInt ( Self ) ) )
    QtWidgetSet . AddHandle ( Self )
    FWidgetDefaultFont := TQtFont . Create ( QWidget_font ( Widget ) )
    FWidgetLCLFont := nil

constructor TQtMenu . Create ( const AMenuItem : TMenuItem ):
    var
        AParams : TCreateParams
    FillChar ( AParams {%H-} , SizeOf ( AParams ) , #0 )
    FMenuItem := AMenuItem
    inherited Create ( nil , AParams )

destructor TQtMenu . Destroy:
    var
        i : integer
    if FIcon <> nil then:
        QIcon_destroy ( FIcon )

    if Assigned ( FActions ) then:
        for i := 0 to FActions . Count - 1 do:
            TQtActionGroup ( FActions . Items [ i ] ) . Free

        FActions . Free

    inherited Destroy

procedure TQtMenu . AttachEvents:
    FTriggeredHook := QAction_hook_create ( ActionHandle )
    FHoveredHook := QAction_hook_create ( ActionHandle )
    FAboutToShowHook := QMenu_hook_create ( Widget )
    FAboutToHideHook := QMenu_hook_create ( Widget )
    FEventHook := QObject_hook_create ( Widget )

    QAction_hook_hook_triggered ( FTriggeredHook , @ SlotTriggered )

    QAction_hook_hook_hovered ( FHoveredHook , @ SlotHovered )

    QMenu_hook_hook_aboutToShow ( FAboutToShowHook , @ SlotAboutToShow )

    QMenu_hook_hook_aboutToHide ( FAboutToHideHook , @ SlotAboutToHide )

    QObject_hook_hook_events ( FEventHook , @ EventFilter )

procedure TQtMenu . DetachEvents:
    if FActionEventFilter <> nil then:
        QObject_hook_destroy ( FActionEventFilter )
        FActionEventFilter := nil

    if FTriggeredHook <> nil then:
        QAction_hook_destroy ( FTriggeredHook )
        FTriggeredHook := nil

    if FHoveredHook <> nil then:
        QAction_hook_destroy ( FHoveredHook )
        FHoveredHook := nil

    if FAboutToShowHook <> nil then:
        QMenu_hook_destroy ( FAboutToShowHook )
        FAboutToShowHook := nil

    if FAboutToHideHook <> nil then:
        QMenu_hook_destroy ( FAboutToHideHook )
        FAboutToHideHook := nil

    if Assigned ( FActionHandle ) then:
        QAction_Destroy ( FActionHandle )
    FActionHandle := nil

    inherited DetachEvents

procedure TQtMenu . SlotHovered; cdecl:
    FMenuItem . IntfDoSelect

procedure TQtMenu . SlotAboutToShow; cdecl:
    var
        Msg : TLMessage
    //issues #22872 (flickering), #24979 (actions)
    if Assigned ( FMenuItem ) and not ( FMenuItem . Menu is TPopupMenu ) then:
        // DebugLn('TQtMenu.SlotAboutToShow ',dbgsName(FMenuItem));
        if GetTickCount64 - FLastTick > 10 then:
            FLastTick := GetTickCount64
            FillChar ( Msg {%H-} , SizeOf ( Msg ) , 0 )
            Msg . msg := LM_ACTIVATE
            if Assigned ( FMenuItem ) then:
                FMenuItem . Dispatch ( Msg )
            FLastTick := GetTickCount64

procedure TQtMenu . SlotAboutToHide; cdecl:
    var
        Event : QLCLMessageEventH
    if FMenuItem . Menu is TPopupMenu then:
        Event := QLCLMessageEvent_create ( LCLQt_PopupMenuClose )
        QCoreApplication_postEvent ( Widget , Event )
    // DebugLn('TQtMenu.SlotAboutToHide ',dbgsName(FMenuItem));
    FLastTick := GetTickCount64
    // issue #22872, #24979

procedure TQtMenu . DoPopupClose:
    if FMenuItem . Menu is TPopupMenu then:
        TPopupMenu ( FMenuItem . Menu ) . Close

procedure TQtMenu . SlotDestroy; cdecl:
    Widget := nil

procedure TQtMenu . PopUp ( pos : PQtPoint ; at : QActionH ):
    QMenu_popup ( QMenuH ( Widget ) , pos , at )

procedure TQtMenu . Exec ( pos : PQtPoint ; at : QActionH ):
    QMenu_exec ( QMenuH ( Widget ) , pos , at )

function TQtMenu . actionHandle : QActionH:
    {$IFDEF DARWIN}
    var
        S : string
        {$ENDIF}
    if FActionHandle = nil then:
        if FActionEventFilter <> nil then:
            QObject_hook_destroy ( FActionEventFilter )
            FActionEventFilter := nil
        FActionHandle := QMenu_menuAction ( QMenuH ( Widget ) )
        {$IFDEF DARWIN}
        S := FMenuItem . Caption
        {$warning must find better way to map about role}
        if S . StartsWith ( 'about' , True ) then:
            QAction_setMenuRole ( FActionHandle , QActionAboutRole )
        {$ENDIF}

        FActionEventFilter := QObject_hook_create ( FActionHandle )
        QObject_hook_hook_events ( FActionEventFilter , @ ActionEventFilter )
    Result := FActionHandle

function TQtMenu . addMenu ( AMenu : QMenuH ) : QActionH:
    setHasSubmenu ( True )
    Result := QMenu_addMenu ( QMenuH ( Widget ) , AMenu )

procedure TQtMenu . removeActionGroup:
    var
        Action : QActionGroupH
    Action := QAction_actionGroup ( ActionHandle )
    if Action <> nil then:
        QActionGroup_removeAction ( Action , ActionHandle )

procedure TQtMenu . setActionGroups ( AItem : TMenuItem ):
    var
        i : integer
        b : Boolean = True
        Group : TQtActionGroup
    for i := 0 to FActions . Count - 1 do:
        Group := TQtActionGroup ( FActions . Items [ i ] )
        if ( Group . GroupIndex = AItem . GroupIndex ) and ( Group . Exclusive = AItem . RadioItem ) then:
            QAction_setEnabled ( TQtMenu ( AItem . Handle ) . actionHandle , AItem . Enabled )
            QAction_setVisible ( TQtMenu ( AItem . Handle ) . actionHandle , AItem . Visible )
            Group . addAction ( TQtMenu ( AItem . Handle ) . actionHandle )
            Group . Exclusive := AItem . RadioItem
            Group . Visible := True
            Group . Enabled := True
            b := False
            break
    if b then:
        Group := TQtActionGroup . Create ( Widget )
        Group . Exclusive := AItem . RadioItem
        Group . GroupIndex := AItem . GroupIndex
        QAction_setEnabled ( TQtMenu ( AItem . Handle ) . actionHandle , AItem . Enabled )
        QAction_setVisible ( TQtMenu ( AItem . Handle ) . actionHandle , AItem . Visible )
        Group . addAction ( TQtMenu ( AItem . Handle ) . actionHandle )
        Group . Visible := True
        Group . Enabled := True
        FActions . Add ( Group )

function TQtMenu . insertMenu ( AIndex : Integer ; AMenu : QMenuH ; AItem : TMenuItem ) : QActionH:
    var
        actionBefore : QActionH
        AVariant : QVariantH

    setHasSubmenu ( True )

    if ( AItem <> nil ) and not AItem . IsLine then:
        setActionGroups ( AItem )

    actionBefore := getActionByIndex ( AIndex , AItem )

    if actionBefore <> nil then:
        Result := QMenu_insertMenu ( QMenuH ( Widget ) , actionBefore , AMenu )
    else:
        Result := QMenu_addMenu ( QMenuH ( Widget ) , AMenu )
    AVariant := QVariant_create ( PtrUInt ( AItem ) )
    QAction_setData ( Result , AVariant )
    QVariant_destroy ( AVariant )

function TQtMenu . getHasSubMenu : boolean:
    Result := QAction_menu ( ActionHandle ) <> nil

function TQtMenu . getVisible : Boolean:
    if ActionHandle = nil then:
        exit ( False )
    Result := QAction_isVisible ( ActionHandle )

function TQtMenu . getText : WideString:
    QAction_text ( ActionHandle , @ Result )

procedure TQtMenu . setText ( const W : WideString ):
    QAction_setText ( ActionHandle , @ W )

procedure TQtMenu . setVisible ( AVisible : Boolean ):
    QAction_setVisible ( ActionHandle , AVisible )

procedure TQtMenu . setChecked ( p1 : Boolean ):
    setCheckable ( p1 )
    QAction_setChecked ( ActionHandle , p1 )

procedure TQtMenu . setCheckable ( p1 : Boolean ):
    if FMenuItem . RadioItem or FMenuItem . ShowAlwaysCheckable then:
        QAction_setCheckable ( ActionHandle , True )
    else:
        QAction_setCheckable ( ActionHandle , p1 )

procedure TQtMenu . setHasSubmenu ( AValue : Boolean ):
    if AValue then:
        QAction_setMenu ( ActionHandle , QMenuH ( Widget ) )
    else:
        QAction_setMenu ( ActionHandle , nil )

procedure TQtMenu . setIcon ( AIcon : QIconH ):
    QMenu_setIcon ( QMenuH ( Widget ) , AIcon )

procedure TQtMenu . setImage ( AImage : TQtImage ):
    if FIcon <> nil then:
        QIcon_destroy ( FIcon )
        FIcon := nil

    if AImage <> nil then:
        FIcon := AImage . AsIcon ( )
    else:
        FIcon := QIcon_create ( )

    setIcon ( FIcon )

procedure TQtMenu . setSeparator ( AValue : Boolean ):
    QAction_setSeparator ( ActionHandle , AValue )

procedure TQtMenu . setShortcut ( AShortCutK1 , AShortCutK2 : TShortcut ):
    var
        Key : Word
        Shift : TShiftState
        QtK1 , QtK2 : integer
        KeySequence : QKeySequenceH
        {$IFDEF DARWIN}
        APrefs , AQuit : QKeySequenceH
        {$ENDIF}
    QtK1 := 0
    QtK2 := 0
    if AShortCutK1 <> 0 then:
        ShortCutToKey ( AShortCutK1 , Key , Shift )
        QtK1 := LCLKeyToQtKey ( Key ) or ShiftStateToQtModifiers ( Shift )
        if AShortCutK2 <> 0 then:
            ShortCutToKey ( AShortCutK2 , Key , Shift )
            QtK2 := LCLKeyToQtKey ( Key ) or ShiftStateToQtModifiers ( Shift )
    // there is no need in destroying QKeySequnce
    KeySequence := QKeySequence_create ( QtK1 , QtK2 )
    QAction_setShortcut ( ActionHandle , KeySequence )

    {$IFDEF DARWIN}
    APrefs := QKeySequence_Create ( QKeySequencePreferences )
    AQuit := QKeySequence_Create ( QKeySequenceQuit )
    if QKeySequence_matches ( KeySequence , APrefs ) = QKeySequenceExactMatch then:
        QAction_setMenuRole ( FActionHandle , QActionPreferencesRole )
    else if QKeySequence_matches ( KeySequence , AQuit ) = QKeySequenceExactMatch then:
        QAction_setMenuRole ( FActionHandle , QActionQuitRole )
    else if QAction_menuRole ( FActionHandle ) = QActionTextHeuristicRole then:
        QAction_setMenuRole ( FActionHandle , QActionNoRole )
    QKeySequence_Destroy ( APrefs )
    QKeySequence_Destroy ( AQuit )
    {$ENDIF}

    QKeySequence_destroy ( KeySequence )

{------------------------------------------------------------------------------
  Method: TQtMenu.SlotTriggered

  Callback for menu item click
 ------------------------------------------------------------------------------}
procedure TQtMenu . SlotTriggered ( checked : Boolean ); cdecl:
    var
        Event : QLCLMessageEventH
    Event := QLCLMessageEvent_create ( LCLQt_PopupMenuTriggered )
    {high priority}
    QCoreApplication_postEvent ( Widget , Event , 1 )

function TQtMenu . ActionEventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    var
        TempAction : QActionH
        Group : QActionGroupH
    Result := False
    QEvent_accept ( Event )

    if FInActionEventFilter then:
        exit

    if Assigned ( FMenuItem ) and ( QEvent_type ( Event ) = QEventActionChanged ) then:
        {qt shouldn't change checkables in any case, LCL should do that !}
        TempAction := QActionEvent_action ( QActionEventH ( Event ) )
        if ( TempAction <> nil ) and QAction_isCheckable ( TempAction ) and ( QAction_isChecked ( TempAction ) <> FMenuItem . Checked ) then:
            Group := QAction_actionGroup ( TempAction )
            if Group <> nil then:
                if QActionGroup_isExclusive ( Group ) then:
                    QObject_blockSignals ( Group , True )
                else:
                    QObject_blockSignals ( TempAction , True )
            else:
                QObject_blockSignals ( TempAction , True )

            FInActionEventFilter := True
            try:
                QAction_setChecked ( TempAction , FMenuItem . Checked )
            finally:
                FInActionEventFilter := False

            if QObject_signalsBlocked ( TempAction ) then:
                QObject_blockSignals ( TempAction , False )
                Result := True
                QEvent_ignore ( Event )

function TQtMenu . MenuItemEnabled : boolean:
    var
        AParentMenu : TMenuItem
    if not Assigned ( FMenuItem ) then:
        Result := getEnabled
        exit

    Result := FMenuItem . Enabled
    AParentMenu := FMenuItem . Parent
    while AParentMenu <> nil do:
        Result := AParentMenu . Enabled
        if not Result then:
            break
        AParentMenu := AParentMenu . Parent

function TQtMenu . EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    var
        Msg : TLMessage
        TempAction : QActionH
        APos : TQtPoint
    Result := False
    QEvent_accept ( Event )

    case QEvent_type ( Event ) of:
        LCLQt_PopupMenuTriggered:
            {$IFDEF HASX11}
            // make interface snappy after menuitem triggers
            if Assigned ( Application ) and not Application . Terminated then:
                if QApplication_activePopupWidget = nil then:
                    if QApplication_activeModalWidget <> nil then:
                        QWidget_repaint ( QApplication_activeModalWidget )
                    else if QApplication_activeWindow <> nil then:
                        QWidget_repaint ( QApplication_activeWindow )
                    QCoreApplication_processEvents ( QEventLoopAllEvents )
            {$ENDIF}
            FillChar ( Msg {%H-} , SizeOf ( Msg ) , 0 )
            Msg . msg := LM_ACTIVATE
            if MenuItemEnabled then:
                FMenuItem . Dispatch ( Msg )
            Result := True
        LCLQt_PopupMenuClose:
            DoPopupClose
            Result := True
        QEventDestroy:
            SlotDestroy
        QEventMouseButtonPress , QEventMouseButtonRelease:
            Result := ( FTrackButton = QtLeftButton ) and ( QMouseEvent_button ( QMouseEventH ( Event ) ) <> FTrackButton )
            {removed by issue #40249
        if Assigned(FMenuItem) and not (FMenuItem.Menu is TPopupMenu) then
        begin
          QMouseEvent_pos(QMouseEventH(Event), @APos);
          TempAction := QMenu_actionAt(QMenuH(Widget),
            @APos);
          //trigger LCL if root of menu have OnClick() connected,
          // since qt won't do that for us.
          if (QMouseEvent_button(QMouseEventH(Event)) = QtLeftButton) and
            Assigned(FMenuItem.OnClick) and
            (TempAction = nil) and not (FMenuItem.IsInMenuBar) then
            SlotTriggered();
        end;}

{ TQtMenuBar }

constructor TQtMenuBar . Create ( const AParent : QWidgetH ):
    Create
    Widget := QMenuBar_create ( AParent )
    {$IFNDEF DARWIN}
    FCatchNextResizeEvent := False
    FNumOfActions := 0
    {$ENDIF}
    FOwnWidget := AParent = nil
    FWidgetDefaultFont := TQtFont . Create ( QWidget_font ( Widget ) )
    FWidgetLCLFont := nil
    FHeight := getHeight
    FVisible := False
    FIsApplicationMainMenu := False
    Palette . ForceColor := True
    setDefaultColor ( dctFont )
    Palette . ForceColor := False
    setVisible ( FVisible )
    QtWidgetSet . AddHandle ( Self )
    InitializeAccessibility

{$IFNDEF DARWIN}
function TQtMenuBar . IsDesigning : Boolean:
    Result := GetDesignState ( ) <> 0

function TQtMenuBar . ShouldShowMenuBar : Boolean:
    Result := GetDesignState ( ) = 0

function TQtMenuBar . GetDesignState : Integer:
    var
        V : QVariantH
        B : Boolean
    Result := 0
    if Widget = nil then:
        exit

    v := QVariant_create ( )
    try:
        B := False
        QObject_property ( Widget , v , 'lcldesignmenubar' )
        if QVariant_isValid ( v ) and not QVariant_isNull ( v ) then:
            Result := QVariant_toInt ( V , @ B )
    finally:
        QVariant_destroy ( v )
{$ENDIF}

function TQtMenuBar . EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    {$IFNDEF DARWIN}
    procedure UpdateDesignerClientRect:
        var
            WParent : QWidgetH
            Window : HWND
            ACtl : TWinControl
        WParent := getParent
        if ( WParent <> nil ) then:
            Window := HwndFromWidgetH ( WParent )
            if ( Window <> 0 ) and ( TQtWidget ( Window ) is TQtDesignWidget ) and ( TQtWidget ( Window ) . getVisible ) then:
                ACtl := TQtMainWindow ( Window ) . LCLObject
                if Assigned ( ACtl ) and not ( csDestroying in ACtl . ComponentState ) then:
                    {$IF DEFINED(VerboseQtEvents) OR DEFINED(VerboseQtResize)}
                    DebugLn ( 'TQtMenuBar.EventFilter: before DoAdjustClientRecChange=' , dbgs ( ACtl . ClientRect ) )
                    {$ENDIF}
                    ACtl . DoAdjustClientRectChange ( True )
                    {$IF DEFINED(VerboseQtEvents) OR DEFINED(VerboseQtResize)}
                    DebugLn ( 'TQtMenuBar.EventFilter: after DoAdjustClientRecChange=' , dbgs ( ACtl . ClientRect ) )
                    {$ENDIF}
    {$ENDIF}
    Result := False
    QEvent_accept ( Event )
    if ( QEvent_type ( Event ) = QEventFontChange ) then:
        AssignQtFont ( FWidgetDefaultFont . FHandle , QWidget_font ( QWidgetH ( Sender ) ) )

    {$IFNDEF DARWIN}
    if ( QEvent_type ( Event ) = QEventResize ) then:
        // adjusts client rect of designer form.
        if FCatchNextResizeEvent then:
            FCatchNextResizeEvent := False
            if IsDesigning then:
                UpdateDesignerClientRect
    else if ( QEvent_type ( Event ) = QEventActionAdded ) then:
        if IsDesigning then:
            inc ( FNumOfActions )
            FCatchNextResizeEvent := FNumOfActions = 1
            {$IFDEF VerboseQtEvents}
            DebugLn ( Format ( 'TQtMenuBar: Added new action now have %d actions ' , [ FNumOfActions ] ) )
            {$ENDIF}
    else if ( QEvent_type ( Event ) = QEventActionRemoved ) then:
        if IsDesigning then:
            dec ( FNumOfActions )
            {$IFDEF VerboseQtEvents}
            DebugLn ( Format ( 'TQtMenuBar: Removed action still have %d actions ' , [ FNumOfActions ] ) )
            {$ENDIF}
            FCatchNextResizeEvent := FNumOfActions = 0
    {$ENDIF}

function TQtMenuBar . addMenu ( AMenu : QMenuH ) : QActionH:

    {$IFNDEF DARWIN}
    if ShouldShowMenuBar and ( not FVisible ) then:
        FVisible := True
        setVisible ( FVisible )
    {$ENDIF}
    Result := QMenuBar_addMenu ( QMenuBarH ( Widget ) , AMenu )

function TQtMenuBar . insertMenu ( AIndex : Integer ; AMenu : QMenuH ) : QActionH:
    var
        actionBefore : QActionH
        Actions : TPtrIntArray
        Action : QActionH
        i : Integer
        seq : QKeySequenceH
        WStr : WideString
    {$IFNDEF DARWIN}
    if ShouldShowMenuBar and ( not FVisible ) then:
        FVisible := True
        setVisible ( FVisible )
    {$ENDIF}
    actionBefore := getActionByIndex ( AIndex , nil )
    if actionBefore <> nil then:
        Result := QMenuBar_insertMenu ( QMenuBarH ( Widget ) , actionBefore , AMenu )
    else:
        Result := QMenuBar_addMenu ( QMenuBarH ( Widget ) , AMenu )
    if FIsApplicationMainMenu then:
        QWidget_actions ( Widget , @ Actions )
        QtWidgetSet . ClearGlobalActions
        for i := 0 to High ( Actions ) do:
            Action := QActionH ( Actions [ i ] )
            seq := QKeySequence_create ( )
            try:
                if QKeySequence_isEmpty ( seq ) then:
                    QAction_shortcut ( Action , seq )
                    WStr := ''
                    QAction_text ( Action , @ WStr )
                    QKeySequence_destroy ( seq )
                    seq := nil
                    seq := QKeySequence_create ( )
                    QKeySequence_mnemonic ( seq , @ WStr )
                    if not QKeySequence_isEmpty ( seq ) then:
                        QAction_setShortcutContext ( Action , QtApplicationShortcut )
                        QtWidgetSet . AddGlobalAction ( Action )
            finally:
                QKeySequence_destroy ( seq )

function TQtMenuBar . getGeometry : TRect:
    Result := inherited getGeometry

    // workaround since after attaching menu it takes 0 height
    if Result . Bottom = 0 then:
        Result . Bottom := FHeight

{ TQtProgressBar }

function TQtProgressBar . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    var
        Parent : QWidgetH
    // Creates the widget
    {$ifdef VerboseQt}
    WriteLn ( 'TQProgressBar.Create' )
    {$endif}
    if AParams . WndParent <> 0 then:
        Parent := TQtWidget ( AParams . WndParent ) . GetContainerWidget
    else:
        Parent := nil
    Result := QProgressBar_create ( Parent )

procedure TQtProgressBar . AttachEvents:
    inherited AttachEvents

    FValueChangedHook := QProgressBar_hook_create ( Widget )
    QProgressBar_hook_hook_valueChanged ( FValueChangedHook , @ SignalValueChanged )

procedure TQtProgressBar . DetachEvents:
    if FValueChangedHook <> nil then:
        QProgressBar_hook_destroy ( FValueChangedHook )
        FValueChangedHook := nil
    inherited DetachEvents

procedure TQtProgressBar . setRange ( minimum : Integer ; maximum : Integer ):
    QProgressBar_setRange ( QProgressBarH ( Widget ) , minimum , maximum )

procedure TQtProgressBar . setTextVisible ( visible : Boolean ):
    QProgressBar_setTextVisible ( QProgressBarH ( Widget ) , visible )

procedure TQtProgressBar . setAlignment ( const AAlignment : QtAlignment ):
    QProgressBar_setAlignment ( QProgressBarH ( Widget ) , AAlignment )

procedure TQtProgressBar . setTextDirection ( textDirection : QProgressBarDirection ):
    QProgressBar_setTextDirection ( QProgressBarH ( Widget ) , textDirection )

procedure TQtProgressBar . setValue ( value : Integer ):
    QProgressBar_setValue ( QProgressBarH ( Widget ) , value )

procedure TQtProgressBar . setOrientation ( p1 : QtOrientation ):
    QProgressBar_setOrientation ( QProgressBarH ( Widget ) , p1 )

procedure TQtProgressBar . setInvertedAppearance ( invert : Boolean ):
    QProgressBar_setInvertedAppearance ( QProgressBarH ( Widget ) , invert )

procedure TQtProgressBar . SignalValueChanged ( Value : Integer ); cdecl:
    var
        Msg : TLMessage
    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
    Msg . Msg := LM_CHANGED
    if not InUpdate then:
        DeliverMessage ( Msg )

procedure TQtProgressBar . setFocusPolicy ( const APolicy : QtFocusPolicy ):
    if APolicy = QtNoFocus then:
        QWidget_setFocusPolicy ( Widget , APolicy )
    else:
        QWidget_setFocusPolicy ( Widget , QtTabFocus )

procedure TQtProgressBar . reset:
    QProgressBar_reset ( QProgressBarH ( Widget ) )

{ TQtStatusBarPanel }

function TQtStatusBarPanel . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    var
        Parent : QWidgetH
    // Creates the widget
    {$ifdef VerboseQt}
    WriteLn ( 'TQtStatusBarPanel.Create' )
    {$endif}

    if AParams . WndParent <> 0 then:
        Parent := TQtWidget ( AParams . WndParent ) . GetContainerWidget
    else:
        Parent := nil
    Result := QLabel_create ( Parent )

procedure TQtStatusBarPanel . DrawItem ( Sender : QObjectH ; Event : QEventH ):
    var
        Msg : TLMDrawItems
        AStruct : TPaintStruct
        ItemStruct : PDrawItemStruct
        P : TPoint
        B : Boolean
    {$ifdef VerboseQt}
    WriteLn ( 'TQtWidget.DrawItem ' , dbgsName ( LCLObject ) )
    {$endif}
    if CanSendLCLMessage and ( LCLObject is TWinControl ) and ( FContext = 0 ) then:
        FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )

        Msg . Msg := LM_DRAWITEM
        FillChar ( AStruct {%H-} , SizeOf ( TPaintStruct ) , 0 )
        FillChar ( ItemStruct {%H-} , SizeOf ( TDrawItemStruct ) , 0 )
        New ( ItemStruct )

        with PaintData do:
            PaintWidget := QWidgetH ( Sender )
            ClipRegion := QPaintEvent_Region ( QPaintEventH ( Event ) )
            if ClipRect = nil then:
                New ( ClipRect )
            QPaintEvent_Rect ( QPaintEventH ( Event ) , ClipRect )

        ItemStruct ^ . itemID := UINT ( ID )
        ItemStruct ^ . _hDC := BeginPaint ( HWND ( Self ) , AStruct )
        FContext := ItemStruct ^ . _hDC
        ItemStruct ^ . rcItem := PaintData . ClipRect ^
        ItemStruct ^ . hwndItem := HWND ( Self )
        Msg . Ctl := LCLObject . Handle
        Msg . DrawItemStruct := ItemStruct

        P := getClientOffset
        inc ( P . X , FScrollX )
        inc ( P . Y , FScrollY )
        TQtDeviceContext ( FContext ) . translate ( P . X , P . Y )

        // send paint message
        try:
            try:
                LCLObject . WindowProc ( TLMessage ( Msg ) )
            finally:
                Dispose ( PaintData . ClipRect )
                Fillchar ( FPaintData , SizeOf ( FPaintData ) , 0 )
                FContext := 0
                EndPaint ( HWND ( Self ) , AStruct )
                Dispose ( ItemStruct )
        except:
            // prevent recursive repainting !
            B := ( Sender <> nil ) and QtWidgetSet . IsValidHandle ( HWND ( Self ) )
            if B then:
                QWidget_setUpdatesEnabled ( QWidgetH ( Sender ) , False )
            try:
                Application . HandleException ( nil )
            finally:
                if B and Assigned ( Application ) and not Application . Terminated then:
                    QWidget_setUpdatesEnabled ( QWidgetH ( Sender ) , True )

function TQtStatusBarPanel . EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    Result := False
    QEvent_accept ( Event )
    if LCLObject = nil then:
        exit
    if HasPaint and ( QEvent_type ( Event ) = QEventPaint ) then:
        DrawItem ( Sender , Event )
        Result := True

{ TQtStatusBar }

function TQtStatusBar . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    var
        Parent : QWidgetH
    SetLength ( Panels , 0 )
    if AParams . WndParent <> 0 then:
        Parent := TQtWidget ( AParams . WndParent ) . GetContainerWidget
    else:
        Parent := nil
    Result := QStatusBar_create ( Parent )
    Widget := Result

procedure TQtStatusBar . setColor ( const Value : PQColor ):
    var
        I : Integer
        P : QPaletteH
        WP : QPaletteH
    inherited setColor ( Value )
    QWidget_setAutoFillBackground ( Widget , not EqualTQColor ( Palette . CurrentColor , Palette . DefaultColor ) )
    for i := 0 to High ( self . Panels ) do:
        P := QWidget_palette ( getContainerWidget )
        WP := QWidget_palette ( Panels [ i ] . Widget )
        QWidget_setAutoFillBackground ( Panels [ i ] . Widget , not EqualTQColor ( Palette . CurrentColor , Palette . DefaultColor ) )
        QPalette_setBrush ( WP , QPaletteWindow , QPalette_background ( P ) )

procedure TQtStatusBar . showMessage ( text : PWideString ; timeout : Integer ):
    QStatusBar_showMessage ( QStatusBarH ( Widget ) , text , timeout )

procedure TQtStatusBar . addWidget ( AWidget : QWidgetH ; AStretch : Integer = 0 ):
    QStatusBar_addWidget ( QStatusBarH ( Widget ) , AWidget , AStretch )

procedure TQtStatusBar . removeWidget ( AWidget : QWidgetH ):
    QStatusBar_removeWidget ( QStatusBarH ( Widget ) , AWidget )

function TQtStatusBar . isSizeGripEnabled : Boolean:
    Result := QStatusBar_isSizeGripEnabled ( QStatusBarH ( Widget ) )

procedure TQtStatusBar . setSizeGripEnabled ( const Value : Boolean ):
    QStatusBar_setSizeGripEnabled ( QStatusBarH ( Widget ) , Value )

function TQtStatusBar . SlotMouse ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    inherited SlotMouse ( Sender , Event )
    Result := True
    // cancel event propagation

{ TQtDialog }

function TQtDialog . CreateWidget ( parent : QWidgetH ; f : QtWindowFlags ) : QWidgetH:
    Result := QDialog_create ( parent , f )

constructor TQtDialog . Create ( ADialog : TCommonDialog ; parent : QWidgetH ; f : QtWindowFlags ):
    WidgetColorRole := QPaletteWindow
    TextColorRole := QPaletteWindowText
    FOwner := nil
    FCentralWidget := nil
    FOwnWidget := True
    FProps := nil
    LCLObject := nil
    FKeysToEat := [ ]
    FHasPaint := False
    FDialog := ADialog
    Widget := CreateWidget ( parent , f )
    setProperty ( Widget , 'lclwidget' , Int64 ( PtrUInt ( Self ) ) )
    QtWidgetSet . AddHandle ( Self )

procedure TQtDialog . AttachEvents:
    inherited AttachEvents
    FDialogEventHook := QObject_hook_create ( Widget )
    QObject_hook_hook_events ( FDialogEventHook , @ EventFilter )

procedure TQtDialog . DetachEvents:
    if FDialogEventHook <> nil then:
        QObject_hook_destroy ( FDialogEventHook )
        FDialogEventHook := nil
    inherited DetachEvents

function TQtDialog . DeliverMessage ( var Msg ; const AIsInputEvent : Boolean = False ) : LRESULT:
    try:
        if FDialog . HandleAllocated then:
            FDialog . Dispatch ( TLMessage ( Msg ) )
            Result := TLMessage ( Msg ) . Result
        else:
            Result := 0
    except:
        Application . HandleException ( nil )

function TQtDialog . SlotClose : Boolean; cdecl:
    Result := True
    FDialog . DoCanClose ( Result )

function TQtDialog . EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    {we'll need it later. QDialog uses it's own eventLoop !}
    Result := False
    QEvent_accept ( Event )
    if LCLObject <> nil then:
        Result := inherited EventFilter ( Sender , Event )

function TQtDialog . exec : Integer:
    {$IFDEF HASX11}
    var
        AWND : HWND
        {$ENDIF}
    {$IF DEFINED(DARWIN) OR DEFINED(QT_DIALOGS_USE_QT_LOOP)}
    Result := QDialog_exec ( QDialogH ( Widget ) )
    {$ELSE}
    if QWidget_testAttribute ( Widget , QtWA_DeleteOnClose ) then:
        Result := QDialog_exec ( QDialogH ( Widget ) )
    else:
        QWidget_setWindowModality ( Widget , QtApplicationModal )
        QWidget_show ( Widget )
        repeat:
            QCoreApplication_processEvents ( )
            Application . Idle ( true )
        until not QWidget_isVisible ( Widget ) or Application . Terminated
        Result := QDialog_result ( QDialogH ( Widget ) )
    {$ENDIF}
    {$IFDEF HASX11}
    if ( QtWidgetSet . WindowManagerName = 'xfwm4' ) and ( QApplication_activeModalWidget ( ) <> nil ) then:
        AWND := HwndFromWidgetH ( QApplication_activeModalWidget ( ) )
        if ( AWND <> 0 ) and ( X11GetActivewindow <> TQtWidget ( AWND ) . Widget ) then:
            X11Raise ( QWidget_winID ( TQtWidget ( AWND ) . Widget ) )
    {$ENDIF}

procedure TQtDialog . setSizeGripEnabled ( const AEnabled : Boolean ):
    QDialog_setSizeGripEnabled ( QDialogH ( Widget ) , AEnabled )

{ TQtViewPort }

function TQtViewPort . CanPaintBackground : Boolean:
    Result := CanSendLCLMessage and getEnabled and ( FChildOfComplexWidget in [ ccwCustomControl , ccwScrollingWinControl ] ) and ( LCLObject . Color <> clBtnFace ) and ( LCLObject . Color <> clBackground )

function TQtViewPort . EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    var
        ASize : TSize
        AResizeEvent : QResizeEventH
    Result := False
    {$IF DEFINED(VerboseQt) OR DEFINED(VerboseQtEvents)}
    if ( QEvent_type ( Event ) = QEventResize ) or ( QEvent_type ( Event ) = QEventLayoutRequest ) or ( QEvent_type ( Event ) = QEventWheel ) then:
        WriteLn ( 'TQtViewPort.EventFilter: Sender=' , IntToHex ( PtrUInt ( Sender ) , 8 ) , ' LCLObject=' , dbgsName ( LCLObject ) , ' Event=' , EventTypeToStr ( Event ) , ' inUpdate=' , inUpdate )
    {$endif}
    case QEvent_type ( Event ) of:
        QEventShow , QEventShowToParent:
            {Qt does not track scrolled offset of widget when it''s not visible.issue #29239}
            if ( FInvisibleX <> 0 ) or ( FInvisibleY <> 0 ) then:
                QWidget_scroll ( Widget , FInvisibleX , FInvisibleY )
                FInvisibleX := 0
                FInvisibleY := 0
            Result := inherited EventFilter ( Sender , Event )
        QEventMove:;
        // do not flood LCL with viewport position
        QEventResize:
            // immediate update clientRect !
            if FOwner <> nil then:
                {TQtCustomControl does not send resize event, it is done here
         when viewport geometry is finally updated by Qt.}
                ASize := FOwner . getSize
                AResizeEvent := QResizeEvent_create ( @ ASize , @ ASize )
                try:
                    // issue #28596 and others of TCustomControl clientrect related
                    if CanAdjustClientRectOnResize and LCLObject . ClientRectNeedsInterfaceUpdate then:
                        {$IF DEFINED(VerboseSizeMsg) OR DEFINED(VerboseQtResize)}
                        DebugLn ( 'TQtViewPort.EventFilter invalidatingClientRectCache ' , dbgsName ( Self ) , ' LCL=' , dbgsName ( LCLObject ) )
                        {$ENDIF}
                        LCLObject . InvalidateClientRectCache ( False )
                    FOwner . SlotResize ( AResizeEvent )
                finally:
                    QEvent_destroy ( AResizeEvent )
            else:
                {$IF DEFINED(VerboseQtEvents) OR DEFINED(VerboseQtResize)}
                DebugLn ( 'TQtViewport: QEventResize wrong call....possible ERROR' )
                {$ENDIF}
                LCLObject . DoAdjustClientRectChange
        QEventWheel:
            if not getEnabled then:
                inherited EventFilter ( Sender , Event )
        QEventLayoutRequest:
            if FOwner <> nil then:
                if LCLObject . ClientRectNeedsInterfaceUpdate then:
                    {$IF DEFINED(VerboseQtEvents) OR DEFINED(VerboseQtResize) OR DEFINED(VerboseSizeMsg)}
                    if caspComputingBounds in LCLObject . AutoSizePhases then:
                        DebugLn ( 'TQtViewport of ' , dbgsName ( LCLObject ) , ' QEventLayoutRequest calling DoAdjustClientRectChange. CASP=TRUE *** !!!!' )
                    {$ENDIF}
                    LCLObject . DoAdjustClientRectChange ( True )
        else:
            Result := inherited EventFilter ( Sender , Event )

procedure TQtViewPort . InitializeWidget:
    FInvisibleX := 0
    FInvisibleY := 0
    inherited InitializeWidget

procedure TQtViewPort . scroll ( dx , dy : integer ; ARect : PRect = nil ):
    if not getVisible then:
        FInvisibleX += dx
        FInvisibleY += dy
    else:
        inherited scroll ( dx , dy , ARect )
    FScrollX := FScrollX + dx
    FScrollY := FScrollY + dy

procedure TQtViewPort . stackUnder ( AWidget : QWidgetH ):
    // do nothing for TQtViewPort
    // inherited stackUnder(AWidget);

{------------------------------------------------------------------------------
  Function: TQtAbstractScrollArea.horizontalScrollbar
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}

procedure TQtAbstractScrollArea . setScrollBarPolicy ( AIndex : Boolean ; const AValue : QtScrollBarPolicy ):
    var
        Area : QAbstractScrollAreaH
    Area := QAbstractScrollAreaH ( Widget )
    if getScrollBarsPolicy ( AIndex ) <> AValue then:
        if AIndex then:
            QAbstractScrollArea_setVerticalScrollBarPolicy ( Area , AValue )
        else:
            QAbstractScrollArea_setHorizontalScrollBarPolicy ( Area , AValue )

        if Assigned ( LCLObject ) and LCLObject . ClientRectNeedsInterfaceUpdate then:
            if not ( caspComputingBounds in LCLObject . AutoSizePhases ) then:
                LCLObject . DoAdjustClientRectChange ( True )

function TQtAbstractScrollArea . EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    var
        w : QWidgetH
    Result := False

    if ( QEvent_type ( Event ) = QEventHide ) then:
        // issue #28880
        w := QWidget_mouseGrabber
        if w <> nil then:
            if w = Widget then:
                ReleaseCapture
            else if w = viewportWidget then:
                ReleaseCapture
    else if ( QEvent_type ( Event ) = QEventResize ) then:
        // DebugLn('***TQtAbstractScrollArea.EventFilter QEventResize(',dbgsName(LCLObject),') EAT !')
    else if ( QEvent_type ( Event ) = QEventWheel ) and not ( FChildOfComplexWidget in [ ccwCustomControl , ccwScrollingWinControl , ccwScrollingWindow ] ) then:
        // issue #25992.Do not propagate wheel event to lcl, it is done via TQtScrollBar.EventFilter.
    else:
        Result := inherited EventFilter ( Sender , Event )

procedure TQtAbstractScrollArea . grabMouse:
    var
        W : QWidgetH
    W := viewportWidget
    if ( W <> nil ) and QWidget_isVisible ( W ) and QWidget_isEnabled ( W ) then:
        QWidget_grabMouse ( W )
    else:
        inherited grabMouse

function TQtAbstractScrollArea . GetContainerWidget : QWidgetH:
    Result := viewportWidget

function TQtAbstractScrollArea . getClientOffset : TPoint:
    with getClientBounds do:
        Result := Point ( Left , Top )

function TQtAbstractScrollArea . getScrollFrameOffset : Integer:
    Result := 0
    if ( QStyle_styleHint ( QApplication_style ( ) , QStyleSH_ScrollView_FrameOnlyAroundContents ) <> 0 ) then:
        Result := QStyle_pixelMetric ( QApplication_style ( ) , QStylePM_ScrollView_ScrollBarSpacing , nil , Widget )

function TQtAbstractScrollArea . getClientBounds : TRect:
    var
        HaveBar : Boolean
        ASize : TSize
    if not QWidget_testAttribute ( viewportWidget , QtWA_Mapped ) then:
        ASize := getSize
        QWidget_contentsRect ( Widget , @ Result )
        if ( ASize . cx > 0 ) and ( ASize . cy > 0 ) and ( QStyle_styleHint ( QApplication_style ( ) , QStyleSH_ScrollView_FrameOnlyAroundContents ) <= 0 ) then:
            HaveBar := Assigned ( FVScrollbar )
            if HaveBar and ( verticalScrollBar . getVisibleTo ( Widget ) ) then:
                dec ( Result . Right , verticalScrollBar . getWidth )

            HaveBar := Assigned ( FHScrollbar )
            if HaveBar and ( horizontalScrollBar . getVisibleTo ( Widget ) ) then:
                dec ( Result . Bottom , horizontalScrollBar . getHeight )
        Types . OffsetRect ( Result , - Result . Left , - Result . Top )
        {$IF DEFINED(VerboseQtResize) OR DEFINED(VerboseQScrollBarShowHide)}
        DebugLn ( 'TQtAbstractScrollArea.GetClientBounds(not mapped): ' , dbgsName ( LCLObject ) , ':' , dbgsName ( Self ) , ' ' , dbgs ( Result ) , ' ChildComplex=' , dbgs ( Ord ( ChildOfComplexWidget ) ) )
        {$ENDIF}
    else:
        QWidget_rect ( viewportWidget , @ Result )
        {$IF DEFINED(VerboseQtResize) OR DEFINED(VerboseQScrollBarShowHide)}
        DebugLn ( 'TQtAbstractScrollArea.GetClientBounds: ' , dbgsName ( LCLObject ) , ':' , dbgsName ( Self ) , ' ' , dbgs ( Result ) , ' ChildComplex=' , dbgs ( Ord ( ChildOfComplexWidget ) ) )
        {$ENDIF}

function TQtAbstractScrollArea . getViewOrigin : TPoint:
    var
        R : TRect
    QWidget_rect ( viewportWidget , @ R )
    // current bindings (2.1) does not assign TopLeft so it's always 0,0
    Result := R . TopLeft

function TQtAbstractScrollArea . viewportWidget : QWidgetH:
    Result := QAbstractScrollArea_viewport ( QAbstractScrollAreaH ( Widget ) )

function TQtAbstractScrollArea . HBarAllocated : boolean:
    Result := FHScrollbar <> nil

function TQtAbstractScrollArea . VBarAllocated : boolean:
    Result := FVScrollbar <> nil

function TQtAbstractScrollArea . getScrollBarsPolicy ( AIndex : Boolean ) : QtScrollBarPolicy:
    var
        Area : QAbstractScrollAreaH
    Area := QAbstractScrollAreaH ( Widget )
    if AIndex then:
        Result := QAbstractScrollArea_verticalScrollBarPolicy ( Area )
    else:
        Result := QAbstractScrollArea_horizontalScrollBarPolicy ( Area )

function TQtAbstractScrollArea . horizontalScrollBar : TQtScrollBar:
    {$ifdef VerboseQt}
    WriteLn ( 'TQAbstractScrollArea.horizontalScrollBar' )
    {$endif}
    if FHScrollBar = nil then:
        FHScrollBar := TQtScrollBar . CreateFrom ( LCLObject , QAbstractScrollArea_horizontalScrollBar ( QAbstractScrollAreaH ( Widget ) ) )

        if FHScrollBar . getTracking then:
            FHScrollBar . TrackPos := SB_POLICY_CONTINUOUS
        else:
            FHScrollBar . TrackPos := SB_POLICY_DISCONTINUOUS

        FHScrollBar . ChildOfComplexWidget := ccwAbstractScrollArea
        FHScrollBar . FOwner := Self
        FHScrollBar . setFocusPolicy ( QtNoFocus )

        if not FHScrollBar . CanChangeFontColor then:
            with FHScrollBar do:
                Palette . ForceColor := True
                setDefaultColor ( dctFont )
                Palette . ForceColor := False
        FHScrollBar . AttachEvents
    Result := FHScrollBar

procedure TQtAbstractScrollArea . InitializeAccessibility:
    var
        WStr : WideString
    inherited InitializeAccessibility
    WStr := UTF8ToUTF16 ( ClassName + ':ViewPort' )
    QWidget_setAccessibleName ( viewPortWidget , @ WStr )

{------------------------------------------------------------------------------
  Function: TQtAbstractScrollArea.verticalScrollbar
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
function TQtAbstractScrollArea . verticalScrollBar : TQtScrollBar:
    {$ifdef VerboseQt}
    WriteLn ( 'TQAbstractScrollArea.verticalScrollBar' )
    {$endif}
    if FVScrollBar = nil then:
        FVScrollbar := TQtScrollBar . CreateFrom ( LCLObject , QAbstractScrollArea_verticalScrollBar ( QAbstractScrollAreaH ( Widget ) ) )
        if FVScrollBar . getTracking then:
            FVScrollBar . TrackPos := SB_POLICY_CONTINUOUS
        else:
            FVScrollBar . TrackPos := SB_POLICY_DISCONTINUOUS
        FVScrollBar . ChildOfComplexWidget := ccwAbstractScrollArea
        FVScrollBar . FOwner := Self
        FVScrollBar . setFocusPolicy ( QtNoFocus )
        if not FVScrollBar . CanChangeFontColor then:
            with FVScrollBar do:
                Palette . ForceColor := True
                setDefaultColor ( dctFont )
                Palette . ForceColor := False
        FVScrollbar . AttachEvents
    Result := FVScrollBar

procedure TQtAbstractScrollArea . setFocusPolicy ( const APolicy : QtFocusPolicy ):
    QWidget_setFocusPolicy ( Widget , APolicy )

{------------------------------------------------------------------------------
  Function: TQtAbstractScrollArea.setHorizontalScrollbar
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtAbstractScrollArea . setHorizontalScrollBar ( AScrollBar : TQtScrollBar ):
    {$ifdef VerboseQt}
    WriteLn ( 'TQAbstractScrollArea.setHorizontalScrollBar' )
    {$endif}
    FHScrollbar := AScrollBar
    if Assigned ( FHScrollBar ) then:
        QAbstractScrollArea_setHorizontalScrollBar ( QAbstractScrollAreaH ( Widget ) , QScrollBarH ( FHScrollBar . Widget ) )

{------------------------------------------------------------------------------
  Function: TQtAbstractScrollArea.setVerticalScrollbar
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtAbstractScrollArea . setVerticalScrollBar ( AScrollBar : TQtScrollBar ):
    {$ifdef VerboseQt}
    WriteLn ( 'TQAbstractScrollArea.setVerticalScrollBar' )
    {$endif}
    FVScrollBar := AScrollBar
    if Assigned ( FVScrollBar ) then:
        QAbstractScrollArea_setVerticalScrollBar ( QAbstractScrollAreaH ( Widget ) , QScrollBarH ( FVScrollBar . Widget ) )

{------------------------------------------------------------------------------
  Function: TQtAbstractScrollArea.setScrollStyle
  Params:  None
  Returns: Nothing
           Setting scrollbar''s policy (LCL TScrollStyle)
 -----------------------------------------------------------------------------}
procedure TQtAbstractScrollArea . setScrollStyle ( AScrollStyle : TScrollStyle ):
    {$ifdef VerboseQt}
    WriteLn ( 'TQAbstractScrollArea.setScrollStyle' )
    {$endif}
    case AScrollStyle of:
        ssNone:
            ScrollBarPolicy [ True ] := QtScrollBarAlwaysOff
            ScrollBarPolicy [ False ] := QtScrollBarAlwaysOff
        ssHorizontal , ssVertical:
            ScrollBarPolicy [ AScrollStyle = ssVertical ] := QtScrollBarAlwaysOn
        ssBoth:
            ScrollBarPolicy [ True ] := QtScrollBarAlwaysOn
            ScrollBarPolicy [ False ] := QtScrollBarAlwaysOn
        ssAutoHorizontal , ssAutoVertical:
            ScrollBarPolicy [ AScrollStyle = ssAutoVertical ] := QtScrollBarAsNeeded
        ssAutoBoth:
            ScrollBarPolicy [ True ] := QtScrollBarAsNeeded
            ScrollBarPolicy [ False ] := QtScrollBarAsNeeded

procedure TQtAbstractScrollArea . SetNoMousePropagation ( Sender : QWidgetH ; const ANoMousePropagation : Boolean ):
    // keep it so because sender can be dangling pointer from qt inside
    // mouse event of viewportWidget ! issue #26466
    if Sender = viewportWidget then:
        inherited SetNoMousePropagation ( Sender , False )
    else:
        inherited SetNoMousePropagation ( Sender , ANoMousePropagation )

procedure TQtAbstractScrollArea . DestroyNotify ( AWidget : TQtWidget ):
    if AWidget = FHScrollbar then:
        FHScrollbar := nil

    if AWidget = FVScrollbar then:
        FVScrollbar := nil

    inherited DestroyNotify ( AWidget )

destructor TQtAbstractScrollArea . Destroy:
    FreeAndNil ( FHScrollBar )
    FreeAndNil ( FVScrollBar )
    inherited Destroy

procedure TQtAbstractScrollArea . Update ( ARect : PRect ):
    var
        P : TPoint
    if ARect <> nil then:
        P := getClientOffset
        Types . OffsetRect ( ARect ^ , - P . X , - P . Y )
        QWidget_update ( viewportWidget , ARect )
    else:
        QWidget_update ( viewportWidget )

procedure TQtAbstractScrollArea . UpdateRegion ( ARgn : QRegionH ):
    if ARgn <> nil then:
        QWidget_update ( viewportWidget , ARgn )
    else:
        QWidget_update ( viewportWidget )

procedure TQtAbstractScrollArea . Repaint ( ARect : PRect ):
    var
        P : TPoint
    if ARect <> nil then:
        P := getClientOffset
        Types . OffsetRect ( ARect ^ , - P . X , - P . Y )
        QWidget_repaint ( viewportWidget , ARect )
    else:
        QWidget_repaint ( viewportWidget )

{ TQtCustomControl }

{------------------------------------------------------------------------------
  Function: TQtCustomControl.CreateWidget
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
function TQtCustomControl . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    var
        Parent : QWidgetH
    // Creates the widget
    {$ifdef VerboseQt}
    WriteLn ( 'TQtCustomControl.CreateWidget' )
    {$endif}
    FHasPaint := True
    FViewPortWidget := nil
    if AParams . WndParent <> 0 then:
        Parent := TQtWidget ( AParams . WndParent ) . GetContainerWidget
    else:
        Parent := nil
    Result := QLCLAbstractScrollArea_create ( Parent )

    FChildOfComplexWidget := ccwCustomControl

    if ( LCLObject is TScrollingWinControl ) then:
        FChildOfComplexWidget := ccwScrollingWinControl
    else:
        QWidget_setAutoFillBackground ( Result , False )

    QWidget_setAttribute ( Result , QtWA_InputMethodEnabled )
    if Assigned ( LCLObject ) then:
        FIMCaretPos := Point ( 0 , LCLObject . Height )

function TQtCustomControl . ProcessArrowKeys : Boolean:
    Result := True

{------------------------------------------------------------------------------
  Function: TQtCustomControl.Destroy
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
destructor TQtCustomControl . Destroy:
    {$ifdef VerboseQt}
    WriteLn ( 'TQtCustomControl.Destroy' )
    {$endif}
    viewportDelete
    inherited Destroy

function TQtCustomControl . EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    Result := False
    QEvent_accept ( Event )
    if ( LCLObject = nil ) then:
        exit

    // TQtViewport.EventFilter sends resize !
    if ( QEvent_type ( Event ) in [ QEventPaint , QEventResize , QEventMouseButtonPress , QEventMouseButtonRelease , QEventMouseButtonDblClick , QEventContextMenu ] ) and ( ClassType = TQtCustomControl ) then:
        Result := False
    else if QEvent_type ( Event ) = QEventWheel then:
        if not getEnabled then:
            inherited EventFilter ( Sender , Event )
        else if not horizontalScrollBar . getVisible and not verticalScrollBar . getVisible then:
            Result := inherited EventFilter ( Sender , Event )
        else:
            Result := False
    else:
        {$IFDEF MSWINDOWS}
        {sometimes our IDE completely freezes, after screensaver activated
   or OS sleep state / hibernation under Win32 (if cursor stays
   inside SourceEditor), so if application is deactivated by OS
   we must release mouse grab. }
        if QEvent_type ( Event ) = QEventApplicationDeactivate then:
            if HWND ( Self ) = GetCapture then:
                ReleaseCapture
            Result := inherited EventFilter ( Sender , Event )
        else:
            {$ENDIF}
            Result := inherited EventFilter ( Sender , Event )

procedure TQtCustomControl . ViewPortEventFilter ( event : QEventH ; retval : PBoolean ); cdecl:
    var
        MouseEventTyp : Boolean
    {$ifdef VerboseViewPortEventFilter}
    WriteLn ( 'ViewPortEventFilter ' , QEvent_type ( Event ) )
    {$endif}

    QEvent_accept ( Event )

    case QEvent_type ( Event ) of:
        QEventResize , QEventMouseButtonPress , QEventMouseButtonRelease , QEventMouseButtonDblClick , QEventMouseMove , QEventWheel , QEventContextMenu , QEventPaint:
            MouseEventTyp := ( QEvent_type ( Event ) = QEventMouseButtonPress ) or ( QEvent_type ( Event ) = QEventMouseButtonRelease ) or ( QEvent_type ( Event ) = QEventMouseButtonDblClick ) or ( QEvent_type ( Event ) = QEventWheel ) or ( QEvent_type ( Event ) = QEventMouseMove )

            if ( QEvent_type ( Event ) = QEventWheel ) then:
                QLCLAbstractScrollArea_InheritedViewportEvent ( QLCLAbstractScrollAreaH ( Widget ) , event )

            retval ^ := True

            if FViewPortWidget <> nil then:
                Viewport . EventFilter ( ViewPortWidget , Event )

            // do not allow qt to call notifications on user input events (mouse)
            // otherwise we can crash since our object maybe does not exist
            // after mouse clicks
            if not MouseEventTyp then:
                QEvent_ignore ( Event )
        else:
            retval ^ := QLCLAbstractScrollArea_InheritedViewportEvent ( QLCLAbstractScrollAreaH ( Widget ) , event )

procedure TQtCustomControl . Destroyed; cdecl:
    viewportDelete
    inherited Destroyed

procedure TQtCustomControl . DestroyNotify ( AWidget : TQtWidget ):
    if AWidget = FCornerWidget then:
        FCornerWidget := nil

    if AWidget = FViewPortWidget then:
        FViewPortWidget := nil

    inherited DestroyNotify ( AWidget )

function TQtCustomControl . CanAdjustClientRectOnResize : Boolean:
    // DoAdjustClientRectChange(); is called from TQtViewport resize event !
    Result := True

{------------------------------------------------------------------------------
  Function: TQtCustomControl.cornerWidget
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
function TQtCustomControl . cornerWidget : TQtWidget:
    {$ifdef VerboseQt}
    WriteLn ( 'TQAbstractScrollArea.cornerWidget' )
    {$endif}
    Result := FCornerWidget

function TQtCustomControl . MapToGlobal ( APt : TPoint ; const AWithScrollOffset : Boolean = False ) : TPoint:
    var
        Pt : TPoint
    Result := inherited MapToGlobal ( APt )
    if AWithScrollOffset and ( ChildOfComplexWidget = ccwScrollingWinControl ) then:
        Pt := viewport . ScrolledOffset
        dec ( Result . X , Pt . X )
        dec ( Result . Y , Pt . Y )

function TQtCustomControl . MapFromGlobal ( APt : TPoint ; const AWithScrollOffset : Boolean = False ) : TPoint:
    //TODO: see what to do with ccwScrollingWinControl
    Result := inherited MapFromGlobal ( APt )

procedure TQtCustomControl . InitializeAccessibility:
    {$IFDEF QTACCESSIBILITY}
    var
        LCLAxObject : TLazAccessibleObject
        {$ENDIF}
    inherited InitializeAccessibility
    {$IFDEF QTACCESSIBILITY}
    if ( LCLObject <> nil ) then:
        // TWinControl.Handle is still not set so can't do handle creation through LCLAxObject.CreateHandle
        LCLAxObject := LCLObject . GetAccessibleObject
        if LCLAxObject . AccessibleRole = larTreeView then:
            LCLAxObject . Handle := HWND ( TQtAccessibleTree . Create ( LCLAxObject , Widget ) )
        else:
            LCLAxObject . Handle := HWND ( TQtAccessibleObject . Create ( LCLAxObject , Widget ) )
    {$ENDIF}

{------------------------------------------------------------------------------
  Function: TQtCustomControl.setCornerWidget
  Params:  TQtWidget
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtCustomControl . setCornerWidget ( AWidget : TQtWidget ):
    {$ifdef VerboseQt}
    WriteLn ( 'TQAbstractScrollArea.setCornerWidget' )
    {$endif}
    FCornerWidget := AWidget
    if Assigned ( FCornerWidget ) then:
        QAbstractScrollArea_setCornerWidget ( QAbstractScrollAreaH ( Widget ) , FCornerWidget . Widget )
    else:
        QAbstractScrollArea_setCornerWidget ( QAbstractScrollAreaH ( Widget ) , NiL )

procedure TQtCustomControl . setCursor ( const ACursor : QCursorH ):
    if ( LCLObject is TCustomControl ) and HasPaint then:
        viewport . setCursor ( ACursor )
    else:
        inherited setCursor ( ACursor )

procedure TQtCustomControl . setViewport ( const AViewPort : QWidgetH ):
    QAbstractScrollArea_setViewport ( QAbstractScrollAreaH ( Widget ) , AViewPort )

procedure TQtCustomControl . setVisible ( AVisible : Boolean ):
    inherited setVisible ( AVisible )
    if FViewPortWidget <> nil then:
        FViewPortWidget . setVisible ( AVisible )

{------------------------------------------------------------------------------
  Function: TQtCustomControl.viewport
  Params:  None
  Returns: viewport widget of QAbstractScrollArea
 ------------------------------------------------------------------------------}
function TQtCustomControl . viewport : TQtViewPort:
    viewportNeeded
    Result := FViewPortWidget

procedure TQtCustomControl . preferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    if LCLObject is TCustomControl then:
        PreferredWidth := 0
        PreferredHeight := 0
    else:
        inherited preferredSize ( PreferredWidth , PreferredHeight , WithThemeSpace )

{------------------------------------------------------------------------------
  Function: TQtCustomControl.viewportNeeded
  Params:  None
  Returns: Nothing
           Creates viewport widget for QAbstractScrollArea
 ------------------------------------------------------------------------------}
procedure TQtCustomControl . viewportNeeded:
    var
        AParams : TCreateParams
    if FViewPortWidget <> niL then:
        exit
    FillChar ( AParams {%H-} , SizeOf ( AParams ) , #0 )
    FViewPortWidget := TQtViewPort . Create ( LCLObject , AParams )
    FViewPortWidget . setFocusProxy ( Widget )
    FViewPortWidget . setBackgroundRole ( QPaletteNoRole )
    FViewPortWidget . setAutoFillBackground ( False )
    FViewPortWidget . FOwner := Self
    FViewPortWidget . FChildOfComplexWidget := FChildOfComplexWidget

    // some events will be redirected to scroll area
    FViewPortWidget . AttachEvents

    QLCLAbstractScrollArea_override_viewportEvent ( QLCLAbstractScrollAreaH ( Widget ) , @ ViewPortEventFilter )

    setViewport ( FViewPortWidget . Widget )

    if ( LCLObject is TScrollingWinControl ) then:
        if TScrollingWinControl ( LCLObject ) . VertScrollBar . Visible then:
            FViewportWidget . FScrollY := - TScrollingWinControl ( LCLObject ) . VertScrollBar . Position
        if TScrollingWinControl ( LCLObject ) . HorzScrollBar . Visible then:
            FViewportWidget . FScrollX := - TScrollingWinControl ( LCLObject ) . HorzScrollBar . Position

procedure TQtCustomControl . viewportDelete:
    if Assigned ( FViewPortWidget ) then:
        QLCLAbstractScrollArea_override_viewportEvent ( QLCLAbstractScrollAreaH ( Widget ) , QLCLAbstractScrollArea_viewportEvent_Override ( NilMethod ) )
        FViewPortWidget . FOwner := nil
        FViewPortWidget . Release
        FViewPortWidget := nil

{ TQtCalendar }

function TQtCalendar . GetDateTime : TDateTime:
    var
        Date : QDateH
    Date := QDate_create ( )
    QCalendarWidget_selectedDate ( QCalendarWidgetH ( Widget ) , Date )
    AYear := QDate_year ( Date )
    AMonth := QDate_month ( Date )
    ADay := QDate_day ( Date )
    QDate_destroy ( Date )
    Result := EncodeDate ( AYear , AMonth , ADay )

procedure TQtCalendar . SetDateTime ( const AValue : TDateTime ):
    var
        Date : QDateH
    DecodeDate ( AValue , AYear , AMonth , ADay )
    Date := QDate_create ( AYear , AMonth , ADay )
    QCalendarWidget_setCurrentPage ( QCalendarWidgetH ( Widget ) , AYear , AMonth )
    SetSelectedDate ( Date )
    QDate_destroy ( Date )

procedure TQtCalendar . SetSelectedDate ( const AValue : QDateH ):
    QCalendarWidget_setSelectedDate ( QCalendarWidgetH ( Widget ) , AValue )

procedure TQtCalendar . SetMinDate ( AMinDate : TDateTime ):
    var
        Date : QDateH
    DecodeDate ( AMinDate , AYear , AMonth , ADay )
    Date := QDate_create ( AYear , AMonth , ADay )
    QCalendarWidget_setMinimumDate ( QCalendarWidgetH ( Widget ) , Date )
    QDate_destroy ( Date )

procedure TQtCalendar . SetMaxDate ( AMaxDate : TDateTime ):
    var
        Date : QDateH
    DecodeDate ( AMaxDate , AYear , AMonth , ADay )
    Date := QDate_create ( AYear , AMonth , ADay )
    QCalendarWidget_setMaximumDate ( QCalendarWidgetH ( Widget ) , Date )
    QDate_destroy ( Date )

{------------------------------------------------------------------------------
  Function: TQtCalendar.CreateWidget
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
function TQtCalendar . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    var
        Parent : QWidgetH
    // Creates the widget
    {$ifdef VerboseQt}
    WriteLn ( 'TQtCalendar.Create' )
    {$endif}
    FMouseDoubleClicked := False
    if AParams . WndParent <> 0 then:
        Parent := TQtWidget ( AParams . WndParent ) . GetContainerWidget
    else:
        Parent := nil
    Result := QCalendarWidget_create ( Parent )

procedure TQtCalendar . AttachEvents:
    var
        i : integer
        Children : TPtrIntArray
        AnObject : QObjectH
        WP : QWidgetH
    inherited AttachEvents

    FClickedHook := QCalendarWidget_hook_create ( Widget )
    FActivatedHook := QCalendarWidget_hook_create ( Widget )
    FSelectionChangedHook := QCalendarWidget_hook_create ( Widget )
    FCurrentPageChangedHook := QCalendarWidget_hook_create ( Widget )

    QCalendarWidget_hook_hook_clicked ( FClickedHook , @ SignalClicked )

    QCalendarWidget_hook_hook_activated ( FActivatedHook , @ SignalActivated )

    QCalendarWidget_hook_hook_selectionChanged ( FSelectionChangedHook , @ SignalSelectionChanged )

    QCalendarWidget_hook_hook_currentPageChanged ( FCurrentPageChangedHook , @ SignalCurrentPageChanged )

    QObject_children ( Widget , @ Children )
    for i := 0 to High ( Children ) do:
        AnObject := QObjectH ( Children [ i ] )
        if QObject_isWidgetType ( AnObject ) then:
            {do not localize !!}
            if QObject_inherits ( AnObject , 'QAbstractScrollArea' ) then:
                WP := QAbstractScrollArea_viewport ( QAbstractScrollAreaH ( AnObject ) )
                QWidget_setMouseTracking ( WP , True )
                FCalViewportEventHook := QObject_hook_create ( WP )
                QObject_hook_hook_events ( FCalViewportEventHook , @ calViewportEventFilter )
                setProperty ( QWidgetH ( AnObject ) , 'lclwidget' , Int64 ( PtrUInt ( Self ) ) )
                FCalViewAreaEventHook := QObject_hook_create ( QWidgetH ( AnObject ) )
                QObject_hook_hook_events ( FCalViewAreaEventHook , @ AreaViewEventFilter )

procedure TQtCalendar . DetachEvents:
    if FCalViewAreaEventHook <> nil then:
        QObject_hook_destroy ( FCalViewAreaEventHook )
        FCalViewAreaEventHook := nil
    if FCalViewportEventHook <> nil then:
        QObject_hook_destroy ( FCalViewportEventHook )
        FCalViewportEventHook := nil
    if FClickedHook <> nil then:
        QCalendarWidget_hook_destroy ( FClickedHook )
        FClickedHook := nil
    if FActivatedHook <> nil then:
        QCalendarWidget_hook_destroy ( FActivatedHook )
        FActivatedHook := nil
    if FSelectionChangedHook <> nil then:
        QCalendarWidget_hook_destroy ( FSelectionChangedHook )
        FSelectionChangedHook := nil
    if FCurrentPageChangedHook <> nil then:
        QCalendarWidget_hook_destroy ( FCurrentPageChangedHook )
        FCurrentPageChangedHook := nil
    inherited DetachEvents

function TQtCalendar . EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    Result := False
    if ( QEvent_Type ( Event ) = QEventKeyPress ) or ( QEvent_Type ( Event ) = QEventKeyRelease ) then:
        exit
    Result := inherited EventFilter ( Sender , Event )

function TQtCalendar . AreaViewEventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    var
        ADate : QDateH
        AKey : Integer
    Result := False
    if ( LCLObject <> nil ) and ( ( QEvent_type ( Event ) = QEventKeyPress ) or ( QEvent_type ( Event ) = QEventKeyRelease ) ) then:
        AKey := QKeyEvent_key ( QKeyEventH ( Event ) )
        Result := SlotKey ( Widget , Event )
        if ( QEvent_type ( Event ) = QEventKeyRelease ) and ( ( AKey = QtKey_Up ) or ( AKey = QtKey_Left ) or ( AKey = QtKey_Right ) or ( AKey = QtKey_Down ) ) then:
            ADate := QDate_create ( )
            QCalendarWidget_selectedDate ( QCalendarWidgetH ( Widget ) , ADate )
            DeliverDayChanged ( ADate )
            QDate_destroy ( ADate )

function TQtCalendar . calViewportEventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    {we install only mouse dblclick event on QCalendar viewport,
   since inside signalActivated we don't know is it signalled from
   dblclick or by pressing return key.}
    Result := False
    QEvent_accept ( Event )
    if ( LCLObject <> nil ) then:
        case QEvent_type ( Event ) of:
            QEventMouseMove:
                Result := SlotMouseMove ( Sender , Event )
            QEventEnter , QEventLeave:
                Result := SlotMouseEnter ( Sender , Event )
            QEventMouseButtonDblClick:
                FMouseDoubleClicked := True
            QEventWheel:
                if not getEnabled then:
                    QEvent_ignore ( Event )
                    QWidget_setAttribute ( QWidgetH ( Sender ) , QtWA_NoMousePropagation , False )

function TQtCalendar . HitTest ( const APoint : TPoint ) : byte:
    var
        Layout : QLayoutH
        CalendarBody : QWidgetH
        HeaderRect , BodyRect : TRect
        AQtPoint : TQtPoint
        Index : QModelIndexH
    Result := 0
    Layout := QWidget_layout ( Widget )
    // layout must have 2 items:
    // 1 - navigation bar
    // 2 - calendar model
    if QLayout_count ( Layout ) <> 2 then:
        Exit
    QLayoutItem_geometry ( QLayout_itemAt ( Layout , 0 ) , @ HeaderRect )
    QLayoutItem_geometry ( QLayout_itemAt ( Layout , 1 ) , @ BodyRect )
    if PtInRect ( HeaderRect , APoint ) then:
        // we are in the header
        Result := 3
        // todo: detail result more - button / month / year
    else if PtInRect ( BodyRect , APoint ) then:
        CalendarBody := QLayoutItem_widget ( QLayout_itemAt ( Layout , 1 ) )
        AQtPoint := QtPoint ( APoint . X , APoint . Y )
        QWidget_mapFrom ( CalendarBody , @ AQtPoint , Widget , @ AQtPoint )
        Index := QModelIndex_create ( )
        try:
            QTableView_indexAt ( QTableWidgetH ( CalendarBody ) , Index , @ AQtPoint )
            if ( QCalendarWidget_horizontalHeaderFormat ( QCalendarWidgetH ( Widget ) ) = QCalendarWidgetNoHorizontalHeader ) or ( QModelIndex_row ( Index ) > 0 ) then:
                if ( QCalendarWidget_verticalHeaderFormat ( QCalendarWidgetH ( Widget ) ) = QCalendarWidgetNoVerticalHeader ) or ( QModelIndex_column ( Index ) > 0 ) then:
                    Result := 1
                else:
                    Result := 2
        finally:
            QModelIndex_destroy ( Index )

procedure TQtCalendar . SetDisplaySettings ( const AHHdrFmt : QCalendarWidgetHorizontalHeaderFormat ; const AVHdrFmt : QCalendarWidgetVerticalHeaderFormat ; const ASelMode : QCalendarWidgetSelectionMode ; const ANavBarVisible : Boolean ; const AGridVisible : Boolean ):
    QCalendarWidget_setHorizontalHeaderFormat ( QCalendarWidgetH ( Widget ) , AHHdrFmt )
    QCalendarWidget_setNavigationBarVisible ( QCalendarWidgetH ( Widget ) , ANavBarVisible )
    QCalendarWidget_setVerticalHeaderFormat ( QCalendarWidgetH ( Widget ) , AVHdrFmt )
    QCalendarWidget_setGridVisible ( QCalendarWidgetH ( Widget ) , AGridVisible )
    QCalendarWidget_setSelectionMode ( QCalendarWidgetH ( Widget ) , ASelMode )

procedure TQtCalendar . SetFirstDayOfWeek ( const ADayOfWeek : QtDayOfWeek ):
    QCalendarWidget_setFirstDayOfWeek ( QCalendarWidgetH ( Widget ) , ADayOfWeek )

function TQtCalendar . DeliverDayChanged ( ADate : QDateH ) : boolean:
    var
        y , m , d : Integer
        Msg : TLMessage
    Result := False
    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
    Msg . Msg := LM_DAYCHANGED
    y := QDate_year ( ADate )
    m := QDate_month ( ADate )
    d := QDate_day ( ADate )
    Result := ( y <> aYear ) or ( m <> aMonth ) or ( d <> aDay )
    if Result then:
        DeliverMessage ( Msg )
    aYear := y
    aMonth := m
    aDay := d

{------------------------------------------------------------------------------
  Function: TQtCalendar.SignalActivated
  Params:  None
  Returns: Nothing
           Sends signal when RETURN pressed on selected date.
 ------------------------------------------------------------------------------}
procedure TQtCalendar . SignalActivated ( ADate : QDateH ); cdecl:
    var
        AKeyEvent : QKeyEventH
        AMouseEvent : QMouseEventH
        APos , AGlobalPos : TQtPoint
        APosF , AGlobalPosF : TQtPointF
    {$IFDEF VerboseQt}
    writeln ( 'TQtCalendar.signalActivated ' )
    {$ENDIF}

    DeliverDayChanged ( ADate )

    {avoid OnAcceptDate() to trigger twice if doubleclicked
   via FMouseDoubleClicked, also send dummy Key events to LCL when item
   activated (only QtKey_Return activates)}
    if not FMouseDoubleClicked then:
        AKeyEvent := QKeyEvent_create ( QEventKeyPress , QtKey_Return , QtNoModifier )
        SlotKey ( Widget , AKeyEvent )
        QEvent_destroy ( AKeyEvent )
        AKeyEvent := QKeyEvent_create ( QEventKeyRelease , QtKey_Return , QtNoModifier )
        SlotKey ( Widget , AKeyEvent )
        QEvent_destroy ( AKeyEvent )
    else:
        FMouseDoubleClicked := False
        if QWidget_underMouse ( Widget ) then:
            QCursor_pos ( @ AGlobalPos )
            QWidget_mapFromGlobal ( Widget , @ APos , @ AGlobalPos )
            APosF . X := APos . X
            APosF . Y := APos . Y
            AGlobalPosF . X := AGlobalPos . X
            AGlobalPosF . Y := AGlobalPos . Y
            AMouseEvent := QMouseEvent_create ( QEventMouseButtonDblClick , @ APosF , @ AGlobalPosF , QtLeftButton , QtLeftButton , QGUIApplication_keyboardModifiers ( ) )
            SlotMouse ( Widget , AMouseEvent )
            QMouseEvent_destroy ( AMouseEvent )

{------------------------------------------------------------------------------
  Function: TQtCalendar.SignalClicked
  Params:  None
  Returns: Nothing
           Sends msg LM_DAYCHANGED when OldDate<>NewDate
 ------------------------------------------------------------------------------}
procedure TQtCalendar . SignalClicked ( ADate : QDateH ); cdecl:
    var
        AEvent : QMouseEventH
        APos , AGlobalPos : TQtPoint
        APosF , AGlobalPosF : TQtPointF
    {$IFDEF VerboseQt}
    writeln ( 'TQtCalendar.signalClicked' )
    {$ENDIF}
    DeliverDayChanged ( ADate )

    if QWidget_underMouse ( Widget ) then:
        {we create dummy event for LCL, and call directly SlotMouse() - no need
    to send it via event loop}
        QCursor_pos ( @ AGlobalPos )
        QWidget_mapFromGlobal ( Widget , @ APos , @ AGlobalPos )
        APosF . X := APos . X
        APosF . Y := APos . Y
        AGlobalPosF . X := AGlobalPos . X
        AGlobalPosF . Y := AGlobalPos . Y
        AEvent := QMouseEvent_create ( QEventMouseButtonPress , @ APosF , @ AGlobalPosF , QtLeftButton , QtLeftButton , QGUIApplication_keyboardModifiers ( ) )
        SlotMouse ( Widget , AEvent )
        QMouseEvent_destroy ( AEvent )
        AEvent := QMouseEvent_create ( QEventMouseButtonRelease , @ APosF , @ AGlobalPosF , QtLeftButton , QtLeftButton , QGUIApplication_keyboardModifiers ( ) )
        SlotMouse ( Widget , AEvent )
        QMouseEvent_destroy ( AEvent )

{------------------------------------------------------------------------------
  Function: TQtCalendar.SignalSelectionChanged
  Params:  None
  Returns: Nothing

  Notes: no event for date changed by keyboard ?!?
   always triggers even if selection isn't changed ...
   this is not Qt4 bug ... tested with pure Qt C++ app
 ------------------------------------------------------------------------------}
procedure TQtCalendar . SignalSelectionChanged; cdecl:
    var
        Msg : TLMessage
    {$IFDEF VerboseQt}
    writeln ( 'TQtCalendar.SignalSelectionChanged' )
    {$ENDIF}
    if InUpdate then:
        exit
    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
    Msg . Msg := LM_SELCHANGE
    DeliverMessage ( Msg )

{------------------------------------------------------------------------------
  Function: TQtCalendar.SignalCurrentPageChanged
  Params:  None
  Returns: Nothing

  Notes: fixme what's wrong with those values ?!?
   with pure Qt C++ app this works ok, but via bindings get
   impossible year & month values ...
 ------------------------------------------------------------------------------}
procedure TQtCalendar . signalCurrentPageChanged ( p1 , p2 : Integer ); cdecl:
    var
        Msg : TLMessage
        ADate : QDateH
        HasChanges : Boolean
        TempYear , TempMonth : Integer
    {$IFDEF VerboseQt}
    writeln ( 'TQtCalendar.SignalCurrentPageChanged p1=' , p1 , ' p2=' , p2 , ' AMonth=' , AMonth , ' AYear=' , AYear )
    {$ENDIF}
    if InUpdate then:
        exit
    TempYear := AYear
    TempMonth := AMonth
    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
    HasChanges := ( TempYear <> p1 ) or ( TempMonth <> p2 )

    if HasChanges then:
        ADate := QDate_create ( )
        try:
            QCalendarWidget_selectedDate ( QCalendarWidgetH ( Widget ) , ADate )
            QDate_setDate ( ADate , p1 , p2 , QDate_day ( ADate ) )
            SetSelectedDate ( ADate )
        finally:
            QDate_destroy ( ADate )

    if TempYear <> p1 then:
        Msg . Msg := LM_YEARCHANGED
        DeliverMessage ( Msg )

    if TempMonth <> p2 then:
        Msg . Msg := LM_MONTHCHANGED
        DeliverMessage ( Msg )

    if HasChanges then:
        Msg . Msg := LM_CHANGED
        DeliverMessage ( Msg )

{ TQtHintWindow }

function TQtHintWindow . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    var
        Parent : QWidgetH
    FFirstPaintEvent := True
    FHasPaint := True
    FNeedRestoreVisible := False
    if AParams . WndParent <> 0 then:
        Parent := TQtWidget ( AParams . WndParent ) . GetContainerWidget
    else if QApplication_activeModalWidget <> nil then:
        Parent := QApplication_activeModalWidget
    else:
        Parent := nil
    {$IFDEF HASX11}
    if IsWayland then:
        Result := QWidget_create ( Parent , QtToolTip or QtFramelessWindowHint )
    else:
        {$ENDIF}
        Result := QWidget_create ( Parent , QtTool or QtFramelessWindowHint {$IFDEF HASX11} or QtBypassWindowManagerHint {$ENDIF} )
    FDeleteLater := True
    FMenuBar := nil
    {$IFDEF UNIX}
    QWidget_setAttribute ( Result , QtWA_ShowWithoutActivating )
    {$ENDIF}
    {$IFDEF QTSCROLLABLEFORMS}
    ScrollArea := nil
    {$ENDIF}

function TQtHintWindow . WinIDNeeded : boolean:
    Result := False

procedure TQtHintWindow . InitializeWidget:
    inherited InitializeWidget
    {$IFDEF HASX11}
    QtWidgetSet . AddHintHandle ( Self )
    {$ENDIF}

procedure TQtHintWindow . DeInitializeWidget:
    {$IFDEF HASX11}
    QtWidgetSet . RemoveHintHandle ( Self )
    {$ENDIF}
    inherited DeInitializeWidget

function TQtHintWindow . CanPaintBackground : Boolean:
    Result := CanSendLCLMessage and getEnabled and ( LCLObject . Color <> clDefault )

procedure TQtHintWindow . SetDefaultColorRoles:
    WidgetColorRole := QPaletteToolTipBase
    TextColorRole := QPaletteToolTipText

procedure TQtHintWindow . setVisible ( AVisible : Boolean ):
    var
        D : TRect
        R : TRect
        Pt : TQtPoint
        ScreenNumber : integer
    // must use ClassType comparision here since qt is buggy about hints.#16551
    if AVisible and ( ( LCLObject . ClassType = THintWindow ) or ( LCLObject . InheritsFrom ( THintWindow ) ) ) then:
        R := getGeometry

        if QDesktopWidget_isVirtualDesktop ( QApplication_desktop ( ) ) then:
            Pt . x := R . Left
            Pt . y := R . Top
            ScreenNumber := QDesktopWidget_screenNumber ( QApplication_desktop ( ) , @ Pt )
        else:
            if Widget <> nil then:
                ScreenNumber := QDesktopWidget_screenNumber ( QApplication_desktop ( ) , Widget )
            else:
                ScreenNumber := 0
        {$IFDEF DARWIN}
        QDesktopWidget_availableGeometry ( QApplication_desktop ( ) , @ D , ScreenNumber )
        {$ELSE}
        QDesktopWidget_screenGeometry ( QApplication_desktop ( ) , @ D , ScreenNumber )
        {$ENDIF}

        // place hint window within monitor rect
        if R . Right - R . Left > D . Right - D . Left then:
            // check width
            R . Right := R . Left + D . Right - D . Left
        if R . Bottom - R . Top > D . Bottom - D . Top then:
            // check height
            R . Bottom := R . Top + D . Bottom - D . Top
        if R . Left < D . Left then:
            Types . OffsetRect ( R , D . Left - R . Left , 0 )
        if R . Top < D . Top then:
            Types . OffsetRect ( R , 0 , D . Top - R . Top )
        if ( R . Right > D . Right ) then:
            Types . OffsetRect ( R , D . Right - R . Right , 0 )
        if ( R . Bottom > D . Bottom ) then:
            Types . OffsetRect ( R , 0 , D . Bottom - R . Bottom )

        move ( R . Left , R . Top )
    inherited setVisible ( AVisible )

{ TQtPage }

function TQtPage . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    var
        Parent : QWidgetH
    FHasPaint := True
    if AParams . WndParent <> 0 then:
        Parent := TQtWidget ( AParams . WndParent ) . GetContainerWidget
    else:
        Parent := nil
    Result := QWidget_create ( Parent )

function TQtPage . CanPaintBackground : Boolean:
    Result := CanSendLCLMessage and ( LCLObject . Color <> clDefault )

function TQtPage . EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    var
        ASize : TSize
        ACapture : HWND
        B : Boolean
    Result := False
    if LCLObject = nil then:
        exit
    if ( QEvent_type ( Event ) = QEventResize ) then:
        if ( csDestroying in LCLObject . ComponentState ) or ( csDestroyingHandle in LCLObject . ControlState ) then:
            exit
        if not testAttribute ( QtWA_Mapped ) then:
            ASize := QResizeEvent_size ( QResizeEventH ( Event ) ) ^
            {$IFDEF VerboseQtResize}
            DebugLn ( 'TQtPage.EventFilter widget is not mapped, resize event size=' , dbgs ( ASize ) )
            {$ENDIF}
            if ( ASize . cx = 0 ) and ( ASize . cy = 0 ) then:
                ASize . cx := LCLObject . Width
                ASize . cy := LCLObject . Height
                {$IFDEF VerboseQtResize}
                DebugLn ( 'TQtPage.EventFilter sending LCL size as size=' , dbgs ( ASize ) , ' since our size is still 0x0' )
                {$ENDIF}
            DelayResizeEvent ( QWidgetH ( Sender ) , ASize )
            exit
    else if ( QEvent_type ( Event ) = QEventShow ) and Assigned ( LCLObject ) and not ( csDesigning in LCLObject . ComponentState ) then:
        if Assigned ( DragManager ) and DragManager . IsDragging then:
            ACapture := GetCapture
        else:
            ACapture := 0
        B := ( ACapture <> 0 ) and ( ACapture <> HWND ( Self ) )
        Result := inherited EventFilter ( Sender , Event )
        if B then:
            QtWidgetSet . InvalidateWidgetAtCache
            SetCapture ( 0 )
            SetCapture ( HWND ( Self ) )
    else:
        Result := inherited EventFilter ( Sender , Event )

function TQtPage . getIcon : QIconH:
    Result := FIcon

function TQtPage . getIndex ( const ATextChanging : Boolean = False ) : Integer:
    var
        AParent : QTabWidgetH

    function CanReturnIndex : Boolean:
        Result := AParent <> nil
        if Result then:
            Result := QWidget_isVisible ( AParent ) or LCLObject . HandleObjectShouldBeVisible

    AParent := getTabWidget
    if CanReturnIndex or ATextChanging then:
        Result := QTabWidget_indexOf ( AParent , Widget )
    else if not QObject_inherits ( QWidget_parentWidget ( Widget ) , 'QStackedWidget' ) then:
        Result := 0
    else:
        Result := - 1

function TQtPage . getTabWidget : QTabWidgetH:
    var
        AParent : QWidgetH
    // it is placed to the stack widget and stack widget into tab widget
    AParent := QWidget_parentWidget ( Widget )
    // do not localize !
    if ( AParent <> nil ) and QObject_inherits ( AParent , 'QStackedWidget' ) then:
        Result := QTabWidgetH ( QWidget_parentWidget ( AParent ) )
    else:
        Result := nil

procedure TQtPage . setIcon ( const AIcon : QIconH ):
    var
        AParent : QTabWidgetH
        TabWidget : TQtTabWidget
    FIcon := AIcon
    AParent := getTabWidget
    if AParent <> nil then:
        if ChildOfComplexWidget = ccwTabWidget then:
            TabWidget := TQtTabWidget ( LCLObject . Parent . Handle )
            TabWidget . setTabIcon ( TabWidget . indexOf ( Widget ) , AIcon )
        else:
            QTabWidget_setTabIcon ( AParent , getIndex , AIcon )

procedure TQtPage . setText ( const W : WideString ):
    var
        AParent : QTabWidgetH
        Index : integer
    inherited setText ( W )
    AParent := getTabWidget
    if ( AParent <> nil ) then:
        Index := getIndex ( True )
        if Index <> - 1 then:
            QTabWidget_setTabText ( AParent , Index , @ W )

{ TQtAbstractItemView }

function TQtAbstractItemView . GetOwnerDrawn : Boolean:
    Result := FNewDelegate <> nil

function TQtAbstractItemView . getIconSize : TSize:
    QAbstractItemView_iconSize ( QAbstractItemViewH ( Widget ) , @ Result )

function TQtAbstractItemView . GetItemFlags ( AIndex : Integer ) : QtItemFlags:
    Result := QtNoItemFlags

procedure TQtAbstractItemView . setIconSize ( const AValue : TSize ):
    QAbstractItemView_setIconSize ( QAbstractItemViewH ( Widget ) , @ AValue )

procedure TQtAbstractItemView . SetItemFlags ( AIndex : Integer ; AValue : QtItemFlags ):
    // must be overrided !

procedure TQtAbstractItemView . SetOwnerDrawn ( const AValue : Boolean ):
    if AValue and ( FNewDelegate = nil ) then:
        FNewDelegate := QLCLItemDelegate_create ( Widget )

        QLCLItemDelegate_override_sizeHint ( FNewDelegate , @ ItemDelegateSizeHint )

        QLCLItemDelegate_override_Paint ( FNewDelegate , @ ItemDelegatePaint )

        FOldDelegate := QAbstractItemView_itemDelegate ( QAbstractItemViewH ( Widget ) )
        QAbstractItemView_setItemDelegate ( QAbstractItemViewH ( Widget ) , FNewDelegate )
    else if ( ( not AValue ) and ( FNewDelegate <> nil ) ) then:
        {TQtAbstractItemView.SetOwnerDrawn: this call avoid sporadic AVs with
     QLCLItemDelegate_destroy(FNewDelegate).
     howto reproduce: comment next code line, recompile laz, and then in oi click
     in first field eg. Action (TForm), now push kbd down arrow let it pass all properties,
     you'll have crash at Constraints property.}
        FNewDelegate := QLCLItemDelegateH ( QAbstractItemView_itemDelegate ( QAbstractItemViewH ( Widget ) ) )
        QAbstractItemView_setItemDelegate ( QAbstractItemViewH ( Widget ) , FOldDelegate )
        QLCLItemDelegate_destroy ( FNewDelegate )
        FNewDelegate := nil

procedure TQtAbstractItemView . OwnerDataNeeded ( ARect : TRect ):
    // override

procedure TQtAbstractItemView . PostponedMouseRelease ( AEvent : QEventH ):
    // postpone mouse release for LCL
    var
        ev : QMouseEventH
        APos , AGlobalPos : TQtPoint
        APosF , AGlobalPosF : TQtPointF
    if QEvent_type ( AEvent ) = QEventMouseButtonRelease then:
        ev := QMouseEventH ( AEvent )
        QMouseEvent_pos ( ev , @ APos )
        QMouseEvent_globalPos ( ev , @ AGlobalPos )
        APosF . X := APos . X
        APosF . Y := APos . Y
        AGlobalPosF . X := AGlobalPos . X
        AGlobalPosF . Y := AGlobalPos . Y
        FSavedEvent := QMouseEvent_create ( QEventMouseButtonRelease , @ APosF , @ AGlobalPosF , QMouseEvent_button ( ev ) , QMouseEvent_buttons ( ev ) , QInputEvent_modifiers ( QInputEventH ( AEvent ) ) )
        FSavedEventTimer := QTimer_create ( Widget )
        FSavedEventTimerHook := QTimer_hook_create ( FSavedEventTimer )
        QTimer_hook_hook_timeout ( FSavedEventTimerHook , @ PostponedMouseReleaseTimerEvent )
        QTimer_setInterval ( FSavedEventTimer , 5 )
        QTimer_setSingleShot ( FSavedEventTimer , True )
        QTimer_start ( FSavedEventTimer )

procedure TQtAbstractItemView . PostponedMouseReleaseTimerEvent ( ); cdecl:
    if FSavedEvent <> nil then:
        SlotMouse ( Widget , FSavedEvent )
        QMouseEvent_destroy ( FSavedEvent )
        FSavedEvent := nil
        QTimer_hook_destroy ( FSavedEventTimerHook )
        QTimer_destroy ( FSavedEventTimer )
        FSavedEventTimer := nil
        FSavedEventTimerHook := nil

constructor TQtAbstractItemView . Create ( const AWinControl : TWinControl ; const AParams : TCreateParams ):
    inherited Create ( AWinControl , AParams )
    FOldDelegate := nil
    FNewDelegate := nil

destructor TQtAbstractItemView . Destroy:
    if FNewDelegate <> nil then:
        SetOwnerDrawn ( False )
    inherited Destroy

procedure TQtAbstractItemView . signalActivated ( index : QModelIndexH ); cdecl:
    var
        Msg : TLMessage
    // writeln('SIGNAL: TQtAbstractItemView.signalActivated');
    FillChar ( Msg {%H-} , SizeOf ( Msg ) , 0 )
    Msg . Msg := LM_ACTIVATE
    DeliverMessage ( Msg )

procedure TQtAbstractItemView . signalClicked ( index : QModelIndexH ); cdecl:
    {use to be overriden by descedants, don''t implement it here,
   or U get in trouble with TQtListView && TQtListWidget items.}

procedure TQtAbstractItemView . signalDoubleClicked ( index : QModelIndexH ); cdecl:
    {use to be overriden by descedants, don''t implement it here,
   or U get in trouble with TQtListView && TQtListWidget items.}

procedure TQtAbstractItemView . signalEntered ( index : QModelIndexH ); cdecl:
    var
        Msg : TLMessage
    FillChar ( Msg {%H-} , SizeOf ( Msg ) , 0 )
    Msg . Msg := LM_ENTER
    DeliverMessage ( Msg )

procedure TQtAbstractItemView . signalPressed ( index : QModelIndexH ); cdecl:
    {should be overriden by descedants}

procedure TQtAbstractItemView . signalViewportEntered; cdecl:
    {should be overriden by descedants}

procedure TQtAbstractItemView . AttachEvents:
    inherited AttachEvents
    FSignalActivated := QAbstractItemView_hook_create ( Widget )
    FSignalClicked := QAbstractItemView_hook_create ( Widget )
    FSignalDoubleClicked := QAbstractItemView_hook_create ( Widget )
    FSignalEntered := QAbstractItemView_hook_create ( Widget )
    FSignalPressed := QAbstractItemView_hook_create ( Widget )
    FSignalViewportEntered := QAbstractItemView_hook_create ( Widget )

    QAbstractItemView_hook_hook_activated ( FSignalActivated , @ SignalActivated )

    QAbstractItemView_hook_hook_clicked ( FSignalClicked , @ SignalClicked )

    QAbstractItemView_hook_hook_doubleClicked ( FSignalDoubleClicked , @ SignalDoubleClicked )

    QAbstractItemView_hook_hook_entered ( FSignalEntered , @ SignalEntered )

    QAbstractItemView_hook_hook_pressed ( FSignalPressed , @ SignalPressed )

    QAbstractItemView_hook_hook_viewportEntered ( FSignalViewportEntered , @ SignalViewportEntered )

    FAbstractItemViewportEventHook := QObject_hook_create ( viewportWidget )
    QObject_hook_hook_events ( FAbstractItemViewportEventHook , @ itemViewViewportEventFilter )

    // initialize scrollbars
    verticalScrollBar
    horizontalScrollBar

procedure TQtAbstractItemView . DetachEvents:
    if FSignalActivated <> nil then:
        QAbstractItemView_hook_destroy ( FSignalActivated )
        FSignalActivated := nil
    if FSignalClicked <> nil then:
        QAbstractItemView_hook_destroy ( FSignalClicked )
        FSignalClicked := nil
    if FSignalDoubleClicked <> nil then:
        QAbstractItemView_hook_destroy ( FSignalDoubleClicked )
        FSignalDoubleClicked := nil
    if FSignalEntered <> nil then:
        QAbstractItemView_hook_destroy ( FSignalEntered )
        FSignalEntered := nil
    if FSignalPressed <> nil then:
        QAbstractItemView_hook_destroy ( FSignalPressed )
        FSignalPressed := nil
    if FSignalViewportEntered <> nil then:
        QAbstractItemView_hook_destroy ( FSignalViewportEntered )
        FSignalViewportEntered := nil
    if FAbstractItemViewportEventHook <> nil then:
        QObject_hook_destroy ( FAbstractItemViewportEventHook )
        FAbstractItemViewportEventHook := nil
    inherited DetachEvents

function TQtAbstractItemView . itemViewViewportEventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    var
        R : TRect
        ASize : TSize
        AResizeEvent : QResizeEventH
        DC : TQtDeviceContext
    {we install only mouse events on QAbstractItemView viewport}
    Result := False
    QEvent_accept ( Event )

    if ( LCLObject = nil ) then:
        exit

    BeginEventProcessing
    try:
        {ownerdata is needed only before qt paint's data}
        if ( ViewStyle >= 0 ) and FOwnerData and ( QEvent_type ( Event ) = QEventPaint ) then:
            QPaintEvent_rect ( QPaintEventH ( Event ) , @ R )
            OwnerDataNeeded ( R )

        case QEvent_type ( Event ) of:
            QEventPaint:
                if ( csDesigning in LCLObject . ComponentState ) and ( LCLObject . Color = clDefault ) then:
                    QPaintEvent_rect ( QPaintEventH ( Event ) , @ R )
                    DC := TQtDeviceContext . Create ( QWidgetH ( Sender ) , True )
                    try:
                        LCLIntf . SetBkColor ( HDC ( DC ) , ColorToRgb ( clWindow ) )
                        DC . fillRect ( R . Left , R . Top , R . Width , R . Height )
                    finally:
                        DC . Free
            QEventResize:
                if Assigned ( FOwner ) then:
                    ASize := FOwner . getSize
                else:
                    ASize := getSize
                AResizeEvent := QResizeEvent_create ( @ ASize , @ ASize )
                try:
                    SlotResize ( AResizeEvent )
                finally:
                    QEvent_destroy ( AResizeEvent )
            QEventHide:
                if QWidget_mouseGrabber ( ) = QWidgetH ( Sender ) then:
                    ReleaseCapture
            QEventMouseButtonPress , QEventMouseButtonRelease , QEventMouseButtonDblClick:
                Result := SlotMouse ( Sender , Event )
            QEventContextMenu:
                Result := SlotContextMenu ( Sender , Event )
            else:
                if not ( ViewStyle in [ Ord ( vsIcon ) , Ord ( vsSmallIcon ) ] ) then:
                    {do not change selection if mousepressed and mouse moved}
                    Result := ( QEvent_type ( Event ) = QEventMouseMove ) and hasFocus and ( QGUIApplication_mouseButtons ( ) > 0 )
                    QEvent_ignore ( Event )
    finally:
        EndEventProcessing

procedure TQtAbstractItemView . setDefaultColorRoles:
    WidgetColorRole := QPaletteBase
    TextColorRole := QPaletteText

procedure TQtAbstractItemView . clearSelection:
    QAbstractItemView_clearSelection ( QAbstractItemViewH ( Widget ) )

function TQtAbstractItemView . getModel : QAbstractItemModelH:
    Result := QAbstractItemView_model ( QAbstractItemViewH ( Widget ) )

function TQtAbstractItemView . getRowHeight ( ARowIndex : integer ) : integer:
    Result := QAbstractItemView_sizeHintForRow ( QAbstractItemViewH ( Widget ) , ARowIndex )

function TQtAbstractItemView . getSelectionMode : QAbstractItemViewSelectionMode:
    Result := QAbstractItemView_SelectionMode ( QAbstractItemViewH ( Widget ) )

function TQtAbstractItemView . getTopItem : integer:
    Result := - 1

{------------------------------------------------------------------------------
  Function: TQtAbstractItemView.getVisibleRowCount
  Params:  Boolean
  Returns: if AFirstVisibleOnly = False (default) then it returns number
  of visible rows, or 0 if there's no visible rows.
  When AFirstVisibleOnly = True then it returns index of first visible row,
  otherwise result is -1.
  This function is used by TQtTreeWidget and TQtListWidget.
 ------------------------------------------------------------------------------}
function TQtAbstractItemView . getVisibleRowCount ( const AFirstVisibleOnly : boolean = false ) : integer:
    Result := 0

procedure TQtAbstractItemView . modelIndex ( retval : QModelIndexH ; row , column : Integer ; parent : QModelIndexH = nil ):
    QAbstractItemModel_index ( getModel , retval , row , column , parent )

function TQtAbstractItemView . visualRect ( Index : QModelIndexH ) : TRect:
    QAbstractItemView_visualRect ( QAbstractItemViewH ( Widget ) , @ Result , Index )

procedure TQtAbstractItemView . setEditTriggers ( ATriggers : QAbstractItemViewEditTriggers ):
    QAbstractItemView_setEditTriggers ( QAbstractItemViewH ( Widget ) , ATriggers )

procedure TQtAbstractItemView . setSelectionMode ( AMode : QAbstractItemViewSelectionMode ):
    QAbstractItemView_setSelectionMode ( QAbstractItemViewH ( Widget ) , AMode )

procedure TQtAbstractItemView . setSelectionBehavior ( ABehavior : QAbstractItemViewSelectionBehavior ):
    QAbstractItemView_setSelectionBehavior ( QAbstractItemViewH ( Widget ) , ABehavior )

procedure TQtAbstractItemView . setWordWrap ( const AValue : Boolean ):
    // override

procedure TQtAbstractItemView . ItemDelegateSizeHint ( option : QStyleOptionViewItemH ; index : QModelIndexH ; Size : PSize ); cdecl:
    var
        Msg : TLMMeasureItem
        MeasureItemStruct : TMeasureItemStruct
        decorationSize : TSize
        Metric : Integer
    QStyleOptionViewItem_decorationSize ( option , @ decorationSize )
    Metric := QStyle_pixelMetric ( QApplication_style ( ) , QStylePM_FocusFrameVMargin , nil , nil ) * 2
    MeasureItemStruct . itemID := UINT ( QModelIndex_row ( index ) )
    MeasureItemStruct . itemWidth := UINT ( Size ^ . cx )
    MeasureItemStruct . itemHeight := UINT ( Max ( Size ^ . cy , ( decorationSize . cy + Metric ) ) )
    Msg . Msg := LM_MEASUREITEM
    Msg . MeasureItemStruct := @ MeasureItemStruct
    DeliverMessage ( Msg )
    Size ^ . cx := Longint ( MeasureItemStruct . itemWidth )
    Size ^ . cy := Longint ( MeasureItemStruct . itemHeight )

procedure TQtAbstractItemView . ItemDelegatePaint ( painter : QPainterH ; option : QStyleOptionViewItemH ; index : QModelIndexH ); cdecl:
    // should be overrided

{ TQtRubberBand }

function TQtRubberBand . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    var
        Parent : QWidgetH
    if AParams . WndParent <> 0 then:
        Parent := TQtWidget ( AParams . WndParent ) . GetContainerWidget
    else:
        Parent := nil
    Result := QRubberBand_create ( FShape , Parent )

constructor TQtRubberBand . Create ( const AWinControl : TWinControl ; const AParams : TCreateParams ):
    FShape := QRubberBandLine
    inherited Create ( AWinControl , AParams )

procedure TQtRubberBand . move ( ANewLeft , ANewTop : Integer ):
    QRubberBand_move ( QRubberBandH ( Widget ) , ANewLeft , ANewTop )

procedure TQtRubberBand . Resize ( ANewWidth , ANewHeight : Integer ):
    QRubberBand_resize ( QRubberBandH ( Widget ) , ANewWidth , ANewHeight )

procedure TQtRubberBand . setGeometry ( ARect : TRect ):
    QRubberBand_setGeometry ( QRubberBandH ( Widget ) , @ ARect )

function TQtRubberBand . getShape : QRubberBandShape:
    Result := QRubberBand_shape ( QRubberBandH ( Widget ) )

procedure TQtRubberBand . setShape ( AShape : QRubberBandShape ):
    if getShape <> AShape then:
        // recreate widget
        FShape := AShape
        RecreateWidget
        AttachEvents

{ TQtFileDialog }

function TQtFileDialog . CreateWidget ( parent : QWidgetH ; f : QtWindowFlags ) : QWidgetH:
    Result := QFileDialog_create ( parent , f )
    {$ifndef QT_NATIVE_DIALOGS}
    FBackBtn := nil
    FForwardBtn := nil
    FUpBtn := nil
    FFileNameEdit := nil
    FComboType := nil
    FComboHistory := nil
    FSideView := nil
    FTreeView := nil
    FListView := nil

    FTreeViewEventFilter := nil
    // detailed view
    FListViewEventFilter := nil
    // small icons
    FSideViewEventFilter := nil
    // sidebar
    FFileNameEditEventFilter := nil
    // filename editor
    FComboTypeEventFilter := nil
    FComboHistoryEventFilter := nil
    {$endif}

procedure TQtFileDialog . AttachEvents:
    inherited AttachEvents

    FCurrentChangedHook := QFileDialog_hook_create ( Widget )
    FDirecotyEnteredHook := QFileDialog_hook_create ( Widget )
    FFilterSelectedHook := QFileDialog_hook_create ( Widget )

    QFileDialog_hook_hook_filterSelected ( FFilterSelectedHook , @ FilterSelectedEvent )

    QFileDialog_hook_hook_currentChanged ( FCurrentChangedHook , @ CurrentChangedEvent )

    QFileDialog_hook_hook_directoryEntered ( FDirecotyEnteredHook , @ DirectoryEnteredEvent )

procedure TQtFileDialog . DetachEvents:
    if FCurrentChangedHook <> nil then:
        QFileDialog_hook_destroy ( FCurrentChangedHook )
        FCurrentChangedHook := nil
    if FFilterSelectedHook <> nil then:
        QFileDialog_hook_destroy ( FFilterSelectedHook )
        FFilterSelectedHook := nil
    if FDirecotyEnteredHook <> nil then:
        QFileDialog_hook_destroy ( FDirecotyEnteredHook )
        FDirecotyEnteredHook := nil
    {$ifndef QT_NATIVE_DIALOGS}
    if FTreeViewEventFilter <> nil then:
        QObject_hook_destroy ( FTreeViewEventFilter )
        FTreeViewEventFilter := nil
    if FListViewEventFilter <> nil then:
        QObject_hook_destroy ( FListViewEventFilter )
        FListViewEventFilter := nil
    if FSideViewEventFilter <> nil then:
        QObject_hook_destroy ( FSideViewEventFilter )
        FSideViewEventFilter := nil
    if FFileNameEditEventFilter <> nil then:
        QObject_hook_destroy ( FFileNameEditEventFilter )
        FFileNameEditEventFilter := nil
    if FComboTypeEventFilter <> nil then:
        QObject_hook_destroy ( FComboTypeEventFilter )
        FComboTypeEventFilter := nil
    if FComboHistoryEventFilter <> nil then:
        QObject_hook_destroy ( FComboHistoryEventFilter )
        FComboHistoryEventFilter := nil
    {$endif}
    inherited DetachEvents

{$ifndef QT_NATIVE_DIALOGS}
function TQtFileDialog . EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    Result := False
    if Sender <> Widget then:
        // TODO: Ctrl + Letter for Open/Save button trigger
        // ALT + Left, Up, Right to navigate (Backward, Up parent, Forward) in list.
        // ALT + E to focus fileedit
        // ALT + H to focus lookInCombo (history combo)
        // ALT + L to focus view
        // ALT + N to create new folder (TODO)
        // ALT + S to select sidebar
        // ALT + T to focus file type combo
        // ALT + V to change view style (TODO)
        case QEvent_type ( Event ) of:
            QEventKeyPress:
                if ( QKeyEvent_modifiers ( QKeyEventH ( Event ) ) and QtAltModifier <> 0 ) then:
                    case QKeyEvent_key ( QKeyEventH ( Event ) ) of:
                        QtKey_Left:
                            if Assigned ( FBackBtn ) and QWidget_isVisible ( FBackBtn ) and QWidget_isEnabled ( FBackBtn ) then:
                                QAbstractButton_click ( QAbstractButtonH ( FBackBtn ) )
                            Result := True
                        QtKey_Right:
                            if Assigned ( FForwardBtn ) and QWidget_isVisible ( FForwardBtn ) and QWidget_isEnabled ( FForwardBtn ) then:
                                QAbstractButton_click ( QAbstractButtonH ( FForwardBtn ) )
                            Result := True
                        QtKey_Up:
                            if Assigned ( FUpBtn ) and QWidget_isVisible ( FUpBtn ) and QWidget_isEnabled ( FUpBtn ) then:
                                QAbstractButton_click ( QAbstractButtonH ( FUpBtn ) )
                            Result := True
                        QtKey_E:
                            if Assigned ( FFileNameEdit ) and QWidget_isVisible ( FFileNameEdit ) and QWidget_isEnabled ( FFileNameEdit ) and not QWidget_hasFocus ( FFileNameEdit ) then:
                                QWidget_setFocus ( FFileNameEdit )
                            Result := True
                        QtKey_H:
                            if Assigned ( FComboHistory ) and QWidget_isVisible ( FComboHistory ) and QWidget_isEnabled ( FComboHistory ) and not QWidget_hasFocus ( FComboHistory ) then:
                                QWidget_setFocus ( FComboHistory )
                            Result := True
                        QtKey_L:
                            if Assigned ( FTreeView ) and QWidget_isVisible ( FTreeView ) and QWidget_isEnabled ( FTreeView ) and not QWidget_hasFocus ( FTreeView ) then:
                                QWidget_setFocus ( FTreeView )
                            else if Assigned ( FListView ) and QWidget_isVisible ( FListView ) and QWidget_isEnabled ( FListView ) and not QWidget_hasFocus ( FListView ) then:
                                QWidget_setFocus ( FListView )
                            Result := True
                        QtKey_N:
                            //TODO: create newfolder
                            Result := True
                        QtKey_S:
                            // select sidebar
                            if Assigned ( FSideView ) and QWidget_isVisible ( FSideView ) and QWidget_isEnabled ( FSideView ) and not QWidget_hasFocus ( FSideView ) then:
                                QWidget_setFocus ( FSideView )
                            Result := True
                        QtKey_T:
                            // focus combo filetype
                            if Assigned ( FComboType ) and QWidget_isVisible ( FComboType ) and QWidget_isEnabled ( FComboType ) and not QWidget_hasFocus ( FComboType ) then:
                                QWidget_setFocus ( FComboType )
                            Result := True
                        QtKey_V:
                            //TODO: change viewStyle
                            Result := True
    else:
        Result := inherited EventFilter ( Sender , Event )
{$endif}

function TQtFileDialog . selectFile : WideString:
    QFileDialog_selectFile ( QFileDialogH ( Widget ) , @ Result )

procedure TQtFileDialog . selectedFiles ( retval : QStringListH ):
    QFileDialog_selectedFiles ( QFileDialogH ( Widget ) , retval )

procedure TQtFileDialog . setAcceptMode ( const AMode : QFileDialogAcceptMode ):
    QFileDialog_setAcceptMode ( QFileDialogH ( Widget ) , AMode )

procedure TQtFileDialog . setConfirmOverwrite ( const AValue : Boolean ):
    QFileDialog_setConfirmOverwrite ( QFileDialogH ( Widget ) , AValue )

procedure TQtFileDialog . setDirectory ( const ADirectory : WideString ):
    QFileDialog_setDirectory ( QFileDialogH ( Widget ) , @ ADirectory )

procedure TQtFileDialog . setHistory ( AList : TStrings ):
    var
        List : QStringListH
        i : Integer
        WStr : WideString
    List := QStringList_create ( )
    try:
        for i := 0 to AList . Count - 1 do:
            WStr := AList {%H-} . Strings [ i ]
            QStringList_append ( List , @ WStr )
        QFileDialog_setHistory ( QFileDialogH ( Widget ) , List )
    finally:
        QStringList_destroy ( List )

procedure TQtFileDialog . setFileMode ( const AMode : QFileDialogFileMode ):
    QFileDialog_setFileMode ( QFileDialogH ( Widget ) , AMode )

procedure TQtFileDialog . setFilter ( const AFilter : WideString ):
    QFileDialog_setNameFilter ( QFileDialogH ( Widget ) , @ AFilter )

procedure TQtFileDialog . setLabelText ( const ALabel : QFileDialogDialogLabel ; const AText : WideString ):
    QFileDialog_setLabelText ( QFileDialogH ( Widget ) , ALabel , @ AText )

procedure TQtFileDialog . setReadOnly ( const AReadOnly : Boolean ):
    QFileDialog_setOption ( QFileDialogH ( Widget ) , QFileDialogReadOnly , AReadOnly )

procedure TQtFileDialog . setSelectedFilter ( const ASelFilter : WideString ):
    QFileDialog_selectNameFilter ( QFileDialogH ( Widget ) , @ ASelFilter )

procedure TQtFileDialog . setViewMode ( const AMode : QFileDialogViewMode ):
    QFileDialog_setViewMode ( QFileDialogH ( Widget ) , AMode )

{------------------------------------------------------------------------------
  Function: TQtFileDialog.setShortcuts
  Params:  None
  Returns: Nothing
  Qt non-native dialogs doesn't set keyboard shortcuts, so we must do that.
  This functions hooks eventFilter of all widgets on QFileDialog.
 ------------------------------------------------------------------------------}
{$ifndef QT_NATIVE_DIALOGS}
procedure TQtFileDialog . setShortcuts ( const AIsOpenDialog : Boolean ):
    var
        AnIter : TQtObjectDump
        i : Integer
        Obj : QObjectH
        WStr : WideString
        ToolTip : WideString
    // if there's auto recognition enabled then don''t set shortcuts
    // cause we are maybe native dialog and then boomer.
    if not QFileDialog_testOption ( QFileDialogH ( Widget ) , QFileDialogDontUseNativeDialog ) then:
        exit
    FForwardBtn := nil
    FBackBtn := nil
    FUpBtn := nil

    AnIter := TQtObjectDump . Create ( Widget )
    try:
        AnIter . DumpObject

        for i := 0 to AnIter . ObjList . Count - 1 do:
            Obj := QObjectH ( AnIter . Objlist . Items [ i ] )
            if AnIter . IsWidget ( Obj ) then:
                WStr := AnIter . GetObjectName ( Obj )
                if ( WStr = 'treeView' ) or ( WStr = 'listView' ) or ( WStr = 'sidebar' ) then:
                    if FForwardBtn = nil then:
                        FForwardBtn := AnIter . FindWidgetByName ( 'forwardButton' )
                        if FForwardBtn <> nil then:
                            ToolTip := 'Forward (Alt + Right)'
                            QWidget_setToolTip ( FForwardBtn , @ ToolTip )
                    if FBackBtn = nil then:
                        FBackBtn := AnIter . FindWidgetByName ( 'backButton' )
                        if FBackBtn <> nil then:
                            ToolTip := 'Back (Alt + Left)'
                            QWidget_setToolTip ( FBackBtn , @ ToolTip )
                    if FUpBtn = nil then:
                        FUpBtn := AnIter . FindWidgetByName ( 'toParentButton' )
                        if FUpBtn <> nil then:
                            ToolTip := 'To parent directory (Alt + Up)'
                            QWidget_setToolTip ( FUpBtn , @ ToolTip )

                    if FForwardBtn <> nil then:
                        if WStr = 'treeView' then:
                            FTreeView := QWidgetH ( Obj )
                            FTreeViewEventFilter := QObject_hook_create ( Obj )
                            QObject_hook_hook_events ( FTreeViewEventFilter , @ EventFilter )
                            ToolTip := 'Alt + L to focus this widget'
                            QWidget_setToolTip ( FTreeView , @ ToolTip )
                        else if WStr = 'listView' then:
                            FListView := QWidgetH ( Obj )
                            FListViewEventFilter := QObject_hook_create ( Obj )
                            QObject_hook_hook_events ( FListViewEventFilter , @ EventFilter )
                            ToolTip := 'Alt + L to focus this widget'
                            QWidget_setToolTip ( FListView , @ ToolTip )
                        else if WStr = 'sidebar' then:
                            FSideView := QWidgetH ( Obj )
                            FSideViewEventFilter := QObject_hook_create ( Obj )
                            QObject_hook_hook_events ( FSideViewEventFilter , @ EventFilter )
                            ToolTip := 'Alt + S to focus this widget'
                            QWidget_setToolTip ( FSideView , @ ToolTip )

                else if WStr = 'fileNameEdit' then:
                    FFileNameEdit := QWidgetH ( Obj )
                    FFileNameEditEventFilter := QObject_hook_create ( Obj )
                    QObject_hook_hook_events ( FFileNameEditEventFilter , @ EventFilter )
                    ToolTip := 'Alt + E to focus this widget'
                    QWidget_setToolTip ( FFileNameEdit , @ ToolTip )
                else if WStr = 'fileTypeCombo' then:
                    FComboType := QWidgetH ( Obj )
                    FComboTypeEventFilter := QObject_hook_create ( Obj )
                    QObject_hook_hook_events ( FComboTypeEventFilter , @ EventFilter )
                    ToolTip := 'Alt + T to focus this widget'
                    QWidget_setToolTip ( FComboType , @ ToolTip )
                else if WStr = 'lookInCombo' then:
                    FComboHistory := QWidgetH ( Obj )
                    FComboHistoryEventFilter := QObject_hook_create ( Obj )
                    QObject_hook_hook_events ( FComboHistoryEventFilter , @ EventFilter )
                    ToolTip := 'Alt + H to focus this widget'
                    QWidget_setToolTip ( FComboHistory , @ ToolTip )

    finally:
        AnIter . Free
{$endif}

procedure TQtFileDialog . FilterSelectedEvent ( filter : PWideString ); cdecl:
    var
        List : TQtStringList
        i , index : Integer
        s : String
    if filter <> nil then:
        List := TQtStringList . Create
        try:
            getFilters ( List . Handle )
            s := UTF16ToUTF8 ( filter ^ )
            index := - 1
            if s <> '' then:
                if s [ Length ( s ) ] = ')' then:
                    // if QFileDialogDontUseNativeDialog = True
                    index := List . IndexOf ( s )
                else:
                    s := '(' + s + ')'
                    for i := 0 to List . Count - 1 do:
                        if LazEndsStr ( s , List [ i ] ) then:
                            index := i
                            break
            if index <> - 1 then:
                TFileDialog ( FDialog ) . IntfFileTypeChanged ( index + 1 )
        finally:
            List . Free

procedure TQtFileDialog . CurrentChangedEvent ( path : PWideString ); cdecl:
    if FDialog is TOpenDialog then:
        TOpenDialog ( FDialog ) . FileName := UTF16ToUTF8 ( path ^ )
        TOpenDialog ( FDialog ) . DoSelectionChange

procedure TQtFileDialog . DirectoryEnteredEvent ( directory : PWideString ); cdecl:
    if FDialog is TOpenDialog then:
        TOpenDialog ( FDialog ) . DoFolderChange

procedure TQtFileDialog . getFilters ( const retval : QStringListH ):
    QFileDialog_nameFilters ( QFileDialogH ( Widget ) , retval )

{ TQtFilePreviewDialog }

function TQtFilePreviewDialog . CreateWidget ( parent : QWidgetH ; f : QtWindowFlags ) : QWidgetH:
    {$ifndef QT_NATIVE_DIALOGS}
    FPreviewWidget := nil
    FTextWidget := nil
    {$endif}
    Result := inherited CreateWidget ( parent , f )

{$ifndef QT_NATIVE_DIALOGS}

procedure TQtFilePreviewDialog . initializePreview ( const APreviewControl : TWinControl ):
    var
        ALayout : QGridLayoutH
        ATitle : WideString
        W , H : Integer
    ALayout := QGridLayoutH ( QWidget_layout ( Widget ) )
    ATitle := 'No image'
    FTextWidget := QLabel_create ( PWideString ( @ ATitle ) , Widget )
    QFrame_setFrameShape ( FTextWidget , QFrameStyledPanel )
    QLabel_setWordWrap ( FTextWidget , True )
    QLabel_setScaledContents ( FTextWidget , True )
    QLabel_setAlignment ( FTextWidget , QtAlignCenter )
    ATitle := ''
    FPreviewWidget := QLabel_create ( PWideString ( @ ATitle ) , Widget )
    QLabel_setAlignment ( FPreviewWidget , QtAlignCenter )

    W := QWidget_width ( Widget ) div 5
    H := W

    if Assigned ( APreviewControl ) then:
        APreviewControl . Width := W
        APreviewControl . Height := H

    QWidget_setGeometry ( FTextWidget , 0 , 0 , W , 32 )
    QWidget_setMaximumHeight ( FTextWidget , 32 )
    QWidget_setMaximumWidth ( FTextWidget , W )
    QWidget_setMinimumWidth ( FTextWidget , W )

    QWidget_setGeometry ( FPreviewWidget , 0 , 0 , W , H )
    QWidget_setMaximumHeight ( FPreviewWidget , H )
    QWidget_setMaximumWidth ( FPreviewWidget , W )
    QLabel_setScaledContents ( FPreviewWidget , True )
    (*
  do not use layout, Qt asserts with message that another layout already exists.
  ABox := QVBoxLayout_create(Widget);
  QBoxLayout_addWidget(ABox, FTextWidget, 0, QtAlignTop);
  // QBoxLayout_addWidget();
  QBoxLayout_addWidget(ABox, FPreviewWidget, 0, QtAlignCenter);
  QBoxLayout_addStretch(ABox);
  *)
    QGridLayout_addWidget ( ALayout , FTextWidget , 1 , 3 , 3 , 1 , QtAlignTop )
    QGridLayout_addWidget ( ALayout , FPreviewWidget , 1 , 3 , 3 , 1 , QtAlignCenter )
    QGridLayout_columnStretch ( ALayout , 3 )

procedure TQtFilePreviewDialog . CurrentChangedEvent ( path : PWideString ); cdecl:
    var
        APixmap : QPixmapH
        ATitle : WideString
        ASize : TSize
        ANewPixmap : QPixmapH
    if Assigned ( FPreviewWidget ) then:
        APixmap := QPixmap_create ( path )
        if QPixmap_isNull ( APixmap ) then:
            ATitle := 'Not an image'
            QLabel_setText ( FTextWidget , @ ATitle )
            ATitle := ' '
            QLabel_setText ( FPreviewWidget , @ ATitle )
            QWidget_setToolTip ( FTextWidget , @ ATitle )
            QWidget_setToolTip ( FPreviewWidget , @ ATitle )
            QPixmap_destroy ( APixmap )
        else:
            QPixmap_size ( APixmap , @ ASize )
            if path <> nil then:
                ATitle := ''
            // ExtractFileName(path^)
            else:
                ATitle := 'error file'
            if path <> nil then:
                ATitle := UTF8ToUTF16 ( Format ( '%d x %d x %d' , [ ASize . cx , ASize . cy , QPixmap_depth ( APixmap ) ] ) )
            QLabel_setText ( FTextWidget , @ ATitle )
            ATitle := ExtractFileName ( path ^ )
            QWidget_setToolTip ( FTextWidget , @ ATitle )
            ATitle := ATitle + LineEnding + UTF8ToUTF16 ( Format ( 'w %d x h %d x %d' , [ ASize . cx , ASize . cy , QPixmap_depth ( APixmap ) ] ) )
            QWidget_setToolTip ( FPreviewWidget , @ ATitle )
            ANewPixmap := QPixmap_create
            // QPixmap_scaled(APixmap, ANewPixmap,
            //  128, 128, QtKeepAspectRatio, QtSmoothTransformation);
            QLabel_setPixmap ( FPreviewWidget , APixmap )
            QPixmap_destroy ( APixmap )
            QPixmap_destroy ( ANewPixmap )

    TOpenDialog ( FDialog ) . FileName := UTF16ToUTF8 ( path ^ )
    TOpenDialog ( FDialog ) . DoSelectionChange
{$ENDIF}

{ TQtGraphicView }

function TQtGraphicsView . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    var
        Parent : QWidgetH
    FHasPaint := True
    if AParams . WndParent <> 0 then:
        Parent := TQtWidget ( AParams . WndParent ) . GetContainerWidget
    else:
        Parent := nil
    Result := QGraphicsView_create ( Parent )

{ TQtDesignWidget }

function TQtDesignWidget . CreateWidget ( const AParams : TCreateParams ) : QWidgetH:
    Result := inherited CreateWidget ( AParams )
    FDesignControl := QWidget_create ( Result )
    QWidget_setMouseTracking ( FDesignControl , True )
    setProperty ( FDesignControl , 'lclwidget' , Int64 ( PtrUInt ( Self ) ) )
    QtWidgetSet . AddHandle ( Self )
    BringDesignerToFront

procedure TQtDesignWidget . DestroyWidget:
    inherited DestroyWidget
    FDesignControl := nil

procedure TQtDesignWidget . SlotDesignControlPaint ( Sender : QObjectH ; Event : QEventH ); cdecl:
    var
        Msg : TLMPaint
        AStruct : PPaintStruct
        P : TPoint
        B : Boolean
    {$ifdef VerboseQt}
    WriteLn ( 'TQtDesignWidget.SlotDesignControlPaint ' , dbgsName ( LCLObject ) )
    {$endif}

    if ( LCLObject is TWinControl ) then:
        FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )

        Msg . Msg := LM_PAINT
        New ( AStruct )
        FillChar ( AStruct ^ , SizeOf ( TPaintStruct ) , 0 )
        Msg . PaintStruct := AStruct

        with PaintData do:
            PaintWidget := FDesignControl
            ClipRegion := QPaintEvent_Region ( QPaintEventH ( Event ) )
            if ClipRect = nil then:
                New ( ClipRect )
            QPaintEvent_Rect ( QPaintEventH ( Event ) , ClipRect )

        Msg . DC := BeginPaint ( HWND ( Self ) , AStruct ^ )
        FDesignContext := Msg . DC

        Msg . PaintStruct ^ . rcPaint := PaintData . ClipRect ^
        Msg . PaintStruct ^ . hdc := FDesignContext

        P := getClientOffset

        {$IFDEF QTSCROLLABLEFORMS}
        inc ( P . X , - ScrollArea . horizontalScrollBar . getValue )
        inc ( P . Y , - ScrollArea . verticalScrollBar . getValue )
        {$ELSE}
        inc ( P . X , FScrollX )
        inc ( P . Y , FScrollY )
        {$ENDIF}

        TQtDeviceContext ( Msg . DC ) . translate ( P . X , P . Y )

        // send paint message
        try:
            // Saving clip rect and clip region
            try:
                LCLObject . WindowProc ( TLMessage ( Msg ) )
            finally:
                Dispose ( PaintData . ClipRect )
                Fillchar ( FPaintData , SizeOf ( FPaintData ) , 0 )
                FDesignContext := 0
                EndPaint ( HWND ( Self ) , AStruct ^ )
                Dispose ( AStruct )
        except:
            // prevent recursive repainting !
            B := ( Sender <> nil ) and QtWidgetSet . IsValidHandle ( HWND ( Self ) )
            if B then:
                QWidget_setUpdatesEnabled ( QWidgetH ( Sender ) , False )
            try:
                Application . HandleException ( nil )
            finally:
                if B and Assigned ( Application ) and not Application . Terminated then:
                    QWidget_setUpdatesEnabled ( QWidgetH ( Sender ) , True )

procedure TQtDesignWidget . BringDesignerToFront:
    if FDesignControl <> nil then:
        QWidget_raise ( FDesignControl )

procedure TQtDesignWidget . ResizeDesigner:
    var
        R : TRect
    if FDesignControl = nil then:
        Exit
    {$IFDEF QTSCROLLABLEFORMS}
    QWidget_contentsRect ( ScrollArea . viewportWidget , @ R ) ; R . Width := R . Width + ScrollArea . horizontalScrollBar . getMax ; R . Height := R . Height + ScrollArea . verticalScrollBar . getMax
    {$ELSE}
    QWidget_contentsRect ( Widget , @ R )
    {$ENDIF}
    with R do:
        QWidget_move ( FDesignControl , Left , Top )
        QWidget_resize ( FDesignControl , Right - Left , Bottom - Top )

function TQtDesignWidget . GetContext : HDC:
    if FDesignContext <> 0 then:
        Result := FDesignContext
    else:
        Result := FContext

function TQtDesignWidget . DesignControlEventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    var
        p , AGlobalPos , DeltaPt : TQtPoint
        APosF , AGlobalPosF : TQtPointF
        pt : TPoint
        R : TRect
        Control : TControl
        MouseEvent : QMouseEventH
        WidgetToNotify : QWidgetH
        WSQtWidget : TWSWinControlClass
        Action : QActionH
        AWidget : TQtWidget
        ATabWidget : TQtTabWidget
        ATabIndex : Integer
        YStep , XStep : integer
        B : Boolean
        Bar : TQtScrollBar
        ALCLEvent : QLCLMessageEventH

    function FindScrolledParent ( AControl : TWinControl ) : TWinControl:
        Result := AControl
        while Assigned ( AControl ) do:
            if TQtWidget ( aControl . Handle ) is TQtAbstractScrollArea then:
                exit ( AControl )
            AControl := AControl . Parent

    Result := False
    QEvent_Accept ( Event )
    if LCLObject = nil then:
        exit
    if QEvent_type ( Event ) = QEventDestroy then:
        {FDesignControl is always destroyed by it's parent,
     only thing we need is to remove dynamic property.}
        RemoveProperty ( FDesignControl , 'lclwidget' )
        exit
    BeginEventProcessing
    try:
        case QEvent_type ( Event ) of:
            QEventWheel:
                QWheelEvent_pos ( QWheelEventH ( Event ) , @ p )

                OffsetMousePos ( @ p )
                pt := Point ( p . x , p . y )
                Control := LCLObject . ControlAtPos ( pt , [ capfRecursive , capfAllowWinControls ] )

                if Assigned ( Control ) and ( Control is TWinControl ) then:
                    WSQtWidget := TWSWinControlClass ( TWinControl ( Control ) . WidgetSetClass )
                    if Assigned ( WSQtWidget ) and WSQtWidget . GetDesignInteractive ( TWinControl ( Control ) , Pt ) then:
                        Result := TQtWidget ( TWinControl ( Control ) . Handle ) . SlotMouseWheel ( Sender , Event )
                        exit

                if Control = nil then:
                    Control := LCLObject
                if Control is TWinControl then:
                    Control := FindScrolledParent ( TWinControl ( Control ) )
                    if Assigned ( Control ) then:
                        {$IFDEF QTSCROLLABLEFORMS}
                        if Control = LCLObject then:
                            AWidget := ScrollArea
                        else:
                            {$ENDIF}
                            AWidget := TQtWidget ( TWinControl ( Control ) . Handle )
                    else:
                        AWidget := nil

                    if AWidget = nil then:
                        exit

                    if ( AWidget is TQtAbstractScrollArea ) then:
                        if QInputEvent_modifiers ( QInputEventH ( Event ) ) = QtAltModifier then:
                            Bar := TQtAbstractScrollArea ( AWidget ) . horizontalScrollBar
                        else:
                            Bar := TQtAbstractScrollArea ( AWidget ) . verticalScrollBar
                        if Assigned ( Bar ) and Bar . getVisible then:
                            B := Bar . SlotMouseWheel ( Bar . Widget , Event )
                            if not B then:
                                //not handled by control
                                QWheelEvent_angleDelta ( QWheelEventH ( Event ) , @ DeltaPt )
                                YStep := 0
                                XStep := 0
                                if DeltaPt . y <> 0 then:
                                    if DeltaPt . Y < 0 then:
                                        if Bar . getValue + Bar . getSingleStep > Bar . getMax then:
                                            YStep := - ( Bar . getMax - Bar . GetValue )
                                        else:
                                            YStep := - Bar . getSingleStep
                                    else:
                                        if Bar . getValue - Bar . getSingleStep < Bar . getMin then:
                                            YStep := Bar . GetValue - Bar . getMin
                                        else:
                                            YStep := Bar . getSingleStep
                                    Bar . setValue ( Bar . getValue - YStep )
                                else if DeltaPt . x <> 0 then:
                                    if DeltaPt . X < 0 then:
                                        if Bar . getValue + Bar . getSingleStep > Bar . getMax then:
                                            XStep := - ( Bar . getMax - Bar . getValue )
                                        else:
                                            XStep := - Bar . getSingleStep
                                    else:
                                        if Bar . getValue - Bar . getSingleStep < Bar . getMin then:
                                            XStep := Bar . getValue - Bar . getMin
                                        else:
                                            XStep := Bar . getSingleStep
                                    Bar . SetValue ( Bar . getValue - XStep )

                                if ( AWidget . ChildOfComplexWidget in [ ccwCustomControl , ccwScrollingWinControl ] ) then:
                                    if ( AWidget . ChildOfComplexWidget = ccwScrollingWinControl ) and ( LCLObject is TCustomForm ) and ( LCLObject . Parent <> nil ) then:
                                        // issue #41780, embedded form should not call scroll at all while designing.
                                    else:
                                        TQtCustomControl ( AWidget ) . viewport . scroll ( XStep , YStep )
                                    {$IFDEF QTSCROLLABLEFORMS}
                                else if ( aWidget is TQtWindowArea ) then:
                                    TQtWindowArea ( aWidget ) . scroll ( XStep , YStep )
                                {$ENDIF}
                            else:
                                {$IFDEF VerboseQt}
                                DebugLn ( dbgsName ( Control ) , ' handled design scroll.' )
                                {$ENDIF}
                    else:
                        AWidget . SlotMouseWheel ( AWidget . GetContainerWidget , Event )
            QEventMouseButtonPress , QEventMouseButtonRelease:
                QMouseEvent_pos ( QMouseEventH ( Event ) , @ p )
                OffsetMousePos ( @ p )
                pt := Point ( p . x , p . y )
                Control := LCLObject . ControlAtPos ( pt , [ capfRecursive , capfAllowWinControls ] )

                if Control is TWinControl then:
                    AWidget := TQtWidget ( TWinControl ( Control ) . Handle )
                    if ( Control is TCustomTabControl ) and ( AWidget . ChildOfComplexWidget <> ccwTTabControl ) then:
                        WidgetToNotify := TQtTabWidget ( TWinControl ( Control ) . Handle ) . TabBar . Widget
                    else:
                        WidgetToNotify := TQtWidget ( TWinControl ( Control ) . Handle ) . Widget

                    QMouseEvent_pos ( QMouseEventH ( Event ) , @ p )
                    QWidget_mapFrom ( WidgetToNotify , @ p , Widget , @ p )
                    Pt := Point ( p . x , p . y )

                    WSQtWidget := TWSWinControlClass ( TWinControl ( Control ) . WidgetSetClass )

                    if WSQtWidget . GetDesignInteractive ( TWinControl ( Control ) , Pt ) then:
                        if ( Control is TCustomTabControl ) and ( AWidget . ChildOfComplexWidget <> ccwTTabControl ) then:
                            ATabWidget := TQtTabWidget ( TWinControl ( Control ) . Handle )
                            ATabIndex := ATabWidget . tabAt ( Pt )
                            if ATabIndex >= 0 then:
                                ATabWidget . setCurrentIndex ( ATabIndex )
                        else:
                            QMouseEvent_globalpos ( QMouseEventH ( Event ) , @ AGlobalPos )
                            APosF . X := P . X
                            APosF . Y := P . y
                            AGlobalPosF . X := AGlobalPos . X
                            AGlobalPosF . Y := AGlobalPos . Y
                            MouseEvent := QMouseEvent_create ( QEvent_type ( Event ) , @ APosF , @ AGlobalPosF , QMouseEvent_button ( QMouseEventH ( Event ) ) , QMouseEvent_buttons ( QMouseEventH ( Event ) ) , QInputEvent_modifiers ( QInputEventH ( Event ) ) )
                            QCoreApplication_postEvent ( WidgetToNotify , MouseEvent , 1 )
                else:
                    QMouseEvent_globalPos ( QMouseEventH ( Event ) , @ p )
                    WidgetToNotify := QApplication_widgetAt ( @ p )
                    if ( WidgetToNotify <> nil ) then:
                        if Assigned ( TQtMainWindow ( Self ) . FMenuBar ) and ( TQtMainWindow ( Self ) . FMenuBar . Widget <> nil ) then:
                            QMouseEvent_Pos ( QMouseEventH ( Event ) , @ p )
                            QWidget_geometry ( TQtMainWindow ( Self ) . FMenuBar . Widget , @ R )
                            pt := Point ( P . X , P . Y )
                            if LCLIntf . PtInRect ( R , pt ) then:
                                Action := QMenuBar_actionAt ( QMenuBarH ( TQtMainWindow ( Self ) . FMenuBar . Widget ) , @ p )
                                if Action <> nil then:
                                    QCoreApplication_notify ( QCoreApplication_instance ( ) , TQtMainWindow ( Self ) . FMenuBar . Widget , Event )
                                    QEvent_accept ( Event )
                                    Result := True
            QEventPaint:
                if Assigned ( LCLObject ) and ( LCLObject . Parent <> nil ) and Assigned ( FMenuBar ) and FMenuBar . FVisible then:
                    QPaintEvent_rect ( QPaintEventH ( Event ) , @ R )
                    if ( R . Width < QWidget_width ( FDesignControl ) ) or ( R . Height < QWidget_height ( FDesignControl ) ) then:
                        ALCLEvent := QLCLMessageEvent_create ( LCLQt_DesignerUpdate , 0 , 0 , 0 , 0 )
                        QCoreApplication_postEvent ( FDesignControl , ALCLEvent , Ord ( QtHighEventPriority ) )
                SlotDesignControlPaint ( Sender , Event )
                Result := True
            LCLQt_DesignerUpdate:
                QWidget_update ( FDesignControl )
            QEventContextMenu:
                SlotContextMenu ( Sender , Event )
    finally:
        EndEventProcessing

function TQtDesignWidget . EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    Result := False
    QEvent_accept ( Event )
    if LCLObject = nil then:
        exit

    BeginEventProcessing
    try:
        case QEvent_type ( Event ) of:
            QEventWindowActivate:
                Result := inherited EventFilter ( Sender , Event )
                setFocus
                BringDesignerToFront
            QEventChildAdded , QEventChildRemoved:
                BringDesignerToFront
            QEventResize:
                Result := inherited EventFilter ( Sender , Event )
                ResizeDesigner
            else:
                Result := inherited EventFilter ( Sender , Event )
    finally:
        EndEventProcessing

procedure TQtDesignWidget . AttachEvents:
    inherited AttachEvents
    if FDesignControl <> nil then:
        FDesignControlEventHook := QObject_hook_create ( FDesignControl )
        QObject_hook_hook_events ( FDesignControlEventHook , @ DesignControlEventFilter )

procedure TQtDesignWidget . DetachEvents:
    if FDesignControlEventHook <> nil then:
        QObject_hook_destroy ( FDesignControlEventHook )
        FDesignControlEventHook := nil
    inherited DetachEvents

procedure TQtDesignWidget . lowerWidget:
    inherited lowerWidget
    BringDesignerToFront

procedure TQtDesignWidget . raiseWidget:
    inherited raiseWidget
    BringDesignerToFront

{ TQtMessageBox }

function TQtMessageBox . getMsgBoxType : QMessageBoxIcon:
    Result := QMessageBox_icon ( QMessageBoxH ( Widget ) )

function TQtMessageBox . GetTextFormat : QtTextFormat:
    Result := QMessageBox_textFormat ( QMessageBoxH ( Widget ) )

procedure TQtMessageBox . setDetailText ( const AValue : WideString ):
    QMessageBox_setDetailedText ( QMessageBoxH ( Widget ) , @ AValue )

function TQtMessageBox . getMessageStr : WideString:
    QMessageBox_text ( QMessageBoxH ( Widget ) , @ Result )

function TQtMessageBox . getDetailText : WideString:
    QMessageBox_detailedText ( QMessageBoxH ( Widget ) , @ Result )

procedure TQtMessageBox . setMessageStr ( const AValue : WideString ):
    QMessageBox_setText ( QMessageBoxH ( Widget ) , @ AValue )

procedure TQtMessageBox . setMsgBoxType ( const AValue : QMessageBoxIcon ):
    QMessageBox_setIcon ( QMessageBoxH ( Widget ) , AValue )

procedure TQtMessageBox . SetTextFormat ( AValue : QtTextFormat ):
    QMessageBox_setTextFormat ( QMessageBoxH ( Widget ) , AValue )

procedure TQtMessageBox . setTitle ( const AValue : WideString ):
    if AValue <> FTitle then:
        FTitle := AValue
        QMessageBox_setWindowTitle ( QMessageBoxH ( Widget ) , @ FTitle )

function TQtMessageBox . CreateWidget ( AParent : QWidgetH ) : QWidgetH:
    FHasPaint := False
    Result := QMessageBox_create ( AParent )
    QMessageBox_setWindowModality ( QMessageBoxH ( Result ) , QtApplicationModal )

constructor TQtMessageBox . Create ( AParent : QWidgetH ):
    WidgetColorRole := QPaletteWindow
    TextColorRole := QPaletteWindowText
    FOwner := nil
    FCentralWidget := nil
    FOwnWidget := True
    FProps := nil
    LCLObject := nil
    FKeysToEat := [ ]
    FHasPaint := False
    {$IFDEF TQTMESSAGEBOXUSEPARENT}
    if AParent = nil then:
        AParent := QApplication_activeWindow
    {$ENDIF}
    Widget := CreateWidget ( AParent )
    {$IFNDEF QTDIALOGSUSEHTMLTEXT}
    TextFormat := QtPlainText
    {$ENDIF}
    setProperty ( Widget , 'lclwidget' , Int64 ( PtrUInt ( Self ) ) )
    QtWidgetSet . AddHandle ( Self )

procedure TQtMessageBox . AttachEvents:
    inherited AttachEvents
    FMBEventHook := QObject_hook_create ( Widget )
    QObject_hook_hook_events ( FMBEventHook , @ EventFilter )

procedure TQtMessageBox . DetachEvents:
    if FMBEventHook <> nil then:
        QObject_hook_destroy ( FMBEventHook )
        FMBEventHook := nil
    inherited DetachEvents

function TQtMessageBox . EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    {we'll need it later. QMessageBox uses it's own eventLoop !}
    Result := False
    QEvent_accept ( Event )
    if LCLObject <> nil then:
        Result := inherited EventFilter ( Sender , Event )
    else:
        case QEvent_type ( Event ) of:
            QEventKeyPress:
                if ( QKeyEvent_key ( QKeyEventH ( Event ) ) = QtKey_Escape ) and ( QMessageBox_escapeButton ( QMessageBoxH ( Sender ) ) = nil ) then:
                    QDialog_done ( QDialogH ( Sender ) , Ord ( QDialogRejected ) )
                    Result := True
            QEventClose:
                if QMessageBox_escapeButton ( QMessageBoxH ( Sender ) ) = nil then:
                    QDialog_done ( QDialogH ( Sender ) , Ord ( QDialogRejected ) )
                    Result := True

procedure TQtMessageBox . SetButtonProps ( ABtn : QPushButtonH ; AResult : Int64 ; const ADefaultBtn : Boolean ; const AEscapeBtn : Boolean ):
    var
        v : QVariantH
    if ADefaultBtn then:
        QMessageBox_setDefaultButton ( QMessageBoxH ( Widget ) , ABtn )

    if AEscapeBtn then:
        QMessageBox_setEscapeButton ( QMessageBoxH ( Widget ) , ABtn )

    v := QVariant_create ( AResult )
    try:
        QObject_setProperty ( ABtn , 'lclmsgboxbutton' , v )
    finally:
        QVariant_destroy ( v )

function TQtMessageBox . AddButton ( ACaption : WideString ; ABtnType : QMessageBoxStandardButton ; AResult : Int64 ; const ADefaultBtn : Boolean ; const AEscapeBtn : Boolean ) : QPushButtonH:
    Result := QMessageBox_addButton ( QMessageBoxH ( Widget ) , ABtnType )
    QAbstractButton_setText ( Result , @ ACaption )
    SetButtonProps ( Result , AResult , ADefaultBtn , AEscapeBtn )

function TQtMessageBox . AddButton ( ACaption : WideString ; AResult : Int64 ; const ADefaultBtn : Boolean ; const AEscapeBtn : Boolean ) : QPushButtonH:
    Result := QMessageBox_addButton ( QMessageBoxH ( Widget ) , @ ACaption , QMessageBoxActionRole )
    SetButtonProps ( Result , AResult , ADefaultBtn , AEscapeBtn )

function TQtMessageBox . exec : Int64:
    var
        ABtn : QPushButtonH
        v : QVariantH
        ok : Boolean
        QResult : Int64
    Result := mrCancel
    {$IFDEF QTDIALOGS_USES_QT_LOOP}
    QDialog_exec ( QMessageBoxH ( Widget ) )
    {$ELSE}
    QMessageBox_setWindowModality ( QMessageBoxH ( Widget ) , QtApplicationModal )
    QWidget_show ( Widget )

    {$IFDEF HASX11}
    if ( QtWidgetSet . WindowManagerName = 'metacity' ) then:
        X11Raise ( QWidget_winID ( Widget ) )
    {$ENDIF}
    {$IFDEF TQTMESSAGEBOXUSEPARENT}
    QWidget_activateWindow ( Widget )
    QWidget_raise ( Widget )
    {$ENDIF}

    repeat:
        QCoreApplication_processEvents ( )
        Application . Idle ( true )
    until not QWidget_isVisible ( Widget ) or Application . Terminated
    {$ENDIF}
    ABtn := QPushButtonH ( QMessageBox_clickedButton ( QMessageBoxH ( Widget ) ) )
    if ABtn <> nil then:
        v := QVariant_create ( )
        try:
            QObject_property ( ABtn , v , 'lclmsgboxbutton' )
            if QVariant_isValid ( v ) then:
                QResult := QVariant_toLongLong ( v , @ Ok )
                if Ok then:
                    Result := QResult
        finally:
            QVariant_destroy ( v )

{$IFDEF QTACCESSIBILITY}
function LazRoleToQtRole ( ALazRole : TLazAccessibilityRole ) : QAccessibleRole:
    case ALazRole of:
        larIgnore:
            Result := QAccessibleClient
        // Qt follows ATSPI roles and doesn't have an ignore
        larAnimation:
            Result := QAccessibleAnimation
        larButton:
            Result := QAccessibleButton
        larCell:
            Result := QAccessibleCell
        larChart:
            Result := QAccessibleChart
        larCheckBox:
            Result := QAccessibleCheckBox
        larClock:
            Result := QAccessibleClock
        larColorPicker:
            Result := QAccessibleColorChooser
        larColumn:
            Result := QAccessibleColumn
        larComboBox:
            Result := QAccessibleComboBox
        larDateField:
            Result := QAccessibleStaticText
        larGrid:
            Result := QAccessibleTable
        larGroup:
            Result := QAccessibleGrouping
        larImage:
            Result := QAccessibleGraphic
        larLabel:
            Result := QAccessibleStaticText
        larListBox:
            Result := QAccessibleList
        larListItem:
            Result := QAccessibleListItem
        larMenuBar:
            Result := QAccessibleMenuBar
        larMenuItem:
            Result := QAccessibleMenuItem
        larProgressIndicator:
            Result := QAccessibleProgressBar
        larRadioButton:
            Result := QAccessibleRadioButton
        larResizeGrip:
            Result := QAccessibleGrip
        larRow:
            Result := QAccessibleRow
        larScrollBar:
            Result := QAccessibleScrollBar
        larSpinner:
            Result := QAccessibleSpinBox
        larTabControl:
            Result := QAccessiblePageTab
        larText:
            Result := QAccessibleSTaticText
        larTextEditorMultiline:
            Result := QAccessibleEditableText
        larTextEditorSingleline:
            Result := QAccessibleEditableText
        larToolBar:
            Result := QAccessibleToolBar
        larToolBarButton:
            Result := QAccessibleButton
        larTrackBar:
            Result := QAccessibleSlider
        larTreeView:
            Result := QAccessibleTree
        larTreeItem:
            Result := QAccessibleTreeItem
        larWindow:
            Result := QAccessibleWindow
        else:
            // including larIgnore, larUnknown
            Result := QAccessibleNoRole

function CreateAccessibleName ( AObject : TLazAccessibleObject ) : String:
    var
        TargControl : TControl
        S : String
    S := ''
    if Assigned ( AObject ) then:
        if AObject . AccessibleName <> '' then:
            S := AObject . AccessibleName
        if ( S = '' ) and ( AObject . OwnerControl <> nil ) then:
            TargControl := AObject . OwnerControl
            S := TargControl . Caption
            if S = '' then:
                S := TargControl . Name
            if S = '' then:
                S := TargControl . ClassName
    Result := S
{$ENDIF}

function LCLControlRectToQtScreenRect ( ARect : TRect ; AControl : TControl ) : TRect:
    var
        Pt : TPoint
    Pt := AControl . ClientToScreen ( ARect . TopLeft )
    Result := Rect ( Pt . X , Pt . Y , Pt . X + ARect . Width , Pt . Y + ARect . Height )

function QtScreenPointToLCLControlPoint ( APoint : TPoint ; AControl : TControl ) : TPoint:
    Result := AControl . ScreenToClient ( APoint )

{$IFDEF QTACCESSIBILITY}
function QtAxFactory ( name : QStringH ; obj : QObjectH ) : QAccessibleInterfaceH; cdecl:
    var
        CreateLCLAccessibleInterface : Boolean
        H : HWND
        QtObj : TQtObject
        objName : string
        WStr : WideString
    Result := nil
    CreateLCLAccessibleInterface := False
    if QObject_isWidgetType ( obj ) then:
        QObject_objectName ( obj , @ WStr )
        objName := UTF16ToUTF8 ( WStr )
        if ( objName = QtAXObjectName ) then:
            CreateLCLAccessibleInterface := True
        else:
            H := HwndFromWidgetH ( QWidgeth ( obj ) )
            if ( H <> 0 ) then:
                QtObj := TQtObject ( H )
                if ( QtObj is TQtCustomControl ) then:
                    CreateLCLAccessibleInterface := True

    if CreateLCLAccessibleInterface then:
        Result := QLCLAccessibleWidget_Create ( QWidgetH ( obj ) , QAccessibleClient , nil )
    else:
        Result := nil

constructor TQtAccessibleObject . Create ( ALazAxObject : TLazAccessibleObject ; AWidget : QWidgetH ):
    var
        WStr : WideString
        AxInterface : QLCLAccessibleWidgetH
    inherited Create
    FLazAxObject := ALazAxObject
    if ( AWidget = QWidgetH ( 0 ) ) then:
        FAxWidget := QWidget_Create ( )
        WStr := GetUtf8String ( QtAXObjectName )
        QObject_setObjectName ( FAxWidget , @ WStr )
    else:
        FAxWidget := AWidget

    AxInterface := QLCLAccessibleWidgetH ( QAccessible_queryAccessibleInterface ( FAxWidget ) )
    QLCLAccessibleWidget_override_child ( AxInterface , @ childOverride )
    QLCLAccessibleWidget_override_childCount ( AxInterface , @ childCountOverride )
    QLCLAccessibleWidget_override_role ( AxInterface , @ roleOverride )
    QLCLAccessibleWidget_override_text ( AxInterface , @ textOverride )

destructor TQtAccessibleObject . Destroy:
    var
        WStr : WideString
        objName : string
    QObject_objectName ( FAxWidget , @ WStr )
    objName := UTF16ToUTF8 ( WStr )
    if ( objName = QtAXObjectName ) then:
        QObject_Destroy ( FAxWidget )

    inherited Destroy

procedure TQtAccessibleObject . childOverride ( index : integer ; out child : QAccessibleInterfaceH ) cdecl:
    var
        childCount : Integer
        lclAxChild : TLazAccessibleObject
        qtAxObject : TQtAccessibleObject
    child := QAccessibleInterfaceH ( 0 )
    childCount := 0
    lclAxChild := FLazAxObject . GetFirstChildAccessibleObject
    while Assigned ( lclAxChild ) and ( childCount < index ) do:
        inc ( ChildCount )
        lclAxChild := FLazAxObject . GetNextChildAccessibleObject
    if Assigned ( lclAxChild ) and ( lclAxChild . Handle <> 0 ) then:
        qtAxObject := TQtAccessibleObject ( lclAxChild . Handle )
        child := QAccessible_queryAccessibleInterface ( qtAxObject . FAxWidget )

procedure TQtAccessibleObject . childCountOverride ( count : PInteger ) cdecl:
    var
        childCount : Integer
        lclAxChild : TLazAccessibleObject
    childCount := 0
    lclAxChild := FLazAxObject . GetFirstChildAccessibleObject
    while Assigned ( lclAxChild ) do:
        inc ( ChildCount )
        lclAxChild := FLazAxObject . GetNextChildAccessibleObject
    count ^ := childCount

procedure TQtAccessibleObject . roleOverride ( out role : QAccessibleRole ) cdecl:
    if ( FLazAxObject <> nil ) then:
        role := LazRoleToQtRole ( FLazAxObject . AccessibleRole )
    else:
        role := QAccessibleNoRole

procedure TQtAccessibleObject . textOverride ( text : QAccessibleText ; retval : PWideString ) cdecl:
    case text of:
        QAccessibleName:
            retval ^ := GetUtf8String ( CreateAccessibleName ( FLazAxObject ) )
        QAccessibleDescription:
            retval ^ := GetUtf8String ( FLazAxObject . AccessibleDescription )
        QAccessibleValue:
            retval ^ := GetUtf8String ( FLazAxObject . AccessibleValue )
        else:
            retval ^ := GetUtf8String ( '' )

function TQtAccessibleObject . isVisible : Boolean:
    Result := FLazAxObject . OwnerControl . Visible

constructor TQtAccessibleTree . Create ( ALazAxObject : TLazAccessibleObject ; AWidget : QWidgetH ):
    var
        AxInterface : QLCLAccessibleWidgetH
    inherited Create ( ALazAxObject , AWidget )

    AxInterface := QLCLAccessibleWidgetH ( QAccessible_queryAccessibleInterface ( FAxWidget ) )
    QLCLAccessibleWidget_override_child ( AxInterface , @ childOverride )
    QLCLAccessibleWidget_override_childCount ( AxInterface , @ childCountOverride )

procedure TQtAccessibleTree . childOverride ( index : integer ; out child : QAccessibleInterfaceH ); cdecl:
    var
        ChildIndex : Integer
        LCLAxChild : TLazAccessibleObject
        RowAxObject : TQtAccessibleTreeRow
    child := QAccessibleInterfaceH ( 0 )
    ChildIndex := 0
    for LCLAxChild in FLazAxObject do:
        RowAxObject := TQtAccessibleTreeRow ( LCLAxChild . Handle )
        if RowAxObject . isVisible then:
            if ChildIndex = index then:
                child := QAccessible_queryAccessibleInterface ( RowAxObject . FAxWidget )
                Exit
            Inc ( ChildIndex )

procedure TQtAccessibleTree . childCountOverride ( count : PInteger ); cdecl:
    var
        Tree : TCustomTreeView
        TreeNode : TTreeNode
        ChildCount : Integer
    Tree := TCustomTreeView ( FLazAxObject . OwnerControl )
    ChildCount := 0
    TreeNode := Tree . Items . GetFirstVisibleNode
    while ( TreeNode <> nil ) do:
        Inc ( ChildCount )
        TreeNode := TreeNode . GetNextVisible
    count ^ := ChildCount

constructor TQtAccessibleTreeRow . Create ( ALazAxObject : TLazAccessibleObject ; AWidget : QWidgetH ):
    var
        AxInterface : QLCLAccessibleWidgetH
    inherited Create ( ALazAxObject , AWidget )

    AxInterface := QLCLAccessibleWidgetH ( QAccessible_queryAccessibleInterface ( FAxWidget ) )
    QLCLAccessibleWidget_override_actionNames ( AxInterface , @ actionNamesOverride )
    QLCLAccessibleWidget_override_child ( AxInterface , nil )
    QLCLAccessibleWidget_override_childAt ( AxInterface , nil )
    QLCLAccessibleWidget_override_childCount ( AxInterface , @ childCountOverride )
    QLCLAccessibleWidget_override_doAction ( AxInterface , @ doActionOverride )
    QLCLAccessibleWidget_override_parent ( AxInterface , @ parentOVerride )
    QLCLAccessibleWidget_override_rect ( AxInterface , @ rectOverride )
    QLCLAccessibleWidget_override_role ( AxInterface , @ roleOverride )
    QLCLAccessibleWidget_override_text ( AxInterface , @ textOverride )

procedure TQtAccessibleTreeRow . actionNamesOverride ( names : PWideString ) cdecl:
    names ^ := GetUtf8String ( axActionNamePress )
    // Takes a comma separated string of actions

procedure TQtAccessibleTreeRow . doActionOverride ( name : PWideString ) cdecl:
    var
        s : string
        TreeNode : TTreeNode
    s := UTF16ToUTF8 ( name ^ )
    if s = axActionNamePress then:
        TreeNode := TTreeNode ( FLazAxObject . DataObject )
        TreeNode . TreeView . Select ( TreeNode )

procedure TQtAccessibleTreeRow . childCountOverride ( count : PInteger ) cdecl:
    count ^ := 0

procedure TQtAccessibleTreeRow . parentOverride ( out parent : QAccessibleInterfaceH ) cdecl:
    parent := QLCLAccessibleWidgetH ( QAccessible_queryAccessibleInterface ( TQtAccessibleObject ( FLazAxObject . Parent . Handle ) . FAxWidget ) )

procedure TQtAccessibleTreeRow . rectOverride ( left , top , width , height : PInteger ) cdecl:
    var
        TreeNode : TTreeNode
        NodeR : TRect
        R : TRect
    TreeNode := TTreeNode ( FLazAxObject . DataObject )
    NodeR := TreeNode . DisplayRect ( False )
    R := LCLControlRectToQtScreenRect ( NodeR , TreeNode . TreeView )
    left ^ := R . Left
    top ^ := R . Top
    width ^ := R . Width
    height ^ := R . Height

procedure TQtAccessibleTreeRow . roleOverride ( out role : QAccessibleRole ) cdecl:
    role := QAccessibleTreeItem

procedure TQtAccessibleTreeRow . textOverride ( text : QAccessibleText ; retval : PWideString ) cdecl:
    var
        TreeNode : TTreeNode
    TreeNode := TTreeNode ( FLazAxObject . DataObject )
    case text of:
        QAccessibleName , QAccessibleDescription , QAccessibleValue:
            retval ^ := GetUtf8String ( TreeNode . Text )
        else:
            retval ^ := GetUtf8String ( '' )

function TQtAccessibleTreeRow . isVisible : Boolean:
    var
        TreeNode : TTreeNode
    TreeNode := TTreeNode ( FLazAxObject . DataObject )
    Result := TreeNode . IsVisible
{$ENDIF}

end.
