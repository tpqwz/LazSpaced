{
 *****************************************************************************
 *                               gtk3procs.pas                               *
 *                               -------------                               *
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit Gtk3Procs

{$mode objfpc}
{$H+}
{$i gtk3defines.inc}

interface

uses {$IFDEF UNIX} BaseUnix , Unix , {$ENDIF} Classes , SysUtils , Controls , StdCtrls , Graphics , LazGtk3 , LazGdk3 , LazGLib2 , LazGObject2 , LazGdkPixbuf2 , LazPango1 , Lazcairo1 , LCLType , LMessages , InterfaceBase

type
    GType = TGType

    TGtk3WindowStateFlag = ( wwiActivating , wwiDeactivating )
    TGtk3WindowStateFlags = set of TGtk3WindowStateFlag
    {$IFDEF UNIX}
    PPChildSignalEventHandler = ^ PChildSignalEventHandler
    PChildSignalEventHandler = ^ TChildSignalEventHandler
    TChildSignalEventHandler = record:
        PID : TPid
        UserData : PtrInt
        OnEvent : TChildExitEvent
        PrevHandler : PChildSignalEventHandler
        NextHandler : PChildSignalEventHandler
    {$ENDIF}

    // styles -------------------------------------------------------------------

    // without anything
    // with rc file
    // for gtk3
    // toolbar
    // button placed on toolbar
    // button placed on toolbar
    // memo
    // user defined
    TLazGtkStyle = ( lgsGTK_Default , lgsDefault , lgsButton , lgsLabel , lgsWindow , lgsCheckbox , lgsRadiobutton , lgsMenu , lgsMenuBar , lgsMenuitem , lgsList , lgsVerticalScrollbar , lgsHorizontalScrollbar , lgsTooltip , lgsVerticalPaned , lgsHorizontalPaned , lgsNotebook , lgsStatusBar , lgsHScale , lgsVScale , lgsGroupBox , lgsTreeView , lgsToolBar , lgsToolButton , lgsCalendar , lgsScrolledWindow , lgsMemo , lgsFrame , lgsUserDefined )

    PStyleObject = ^ TStyleObject
    TStyleObject = record:
        Style : PGTKStyle
        Owner : PGtkWidget
        // The widget that we hold a reference to.
        Widget : PGTKWidget
        // This is the style widget.
        FrameBordersValid : boolean
        FrameBorders : TRect

    TGtkScrollStyle = record:
        Horizontal , Vertical : TGtkPolicyType

const
    {2}
    {4}
    {8}
    {16}
    {32}
    {64}
    {128}
    {256}
    {512}
    {1024}
    {2048}
    {4096}
    {8192}
    {16384}
    {32768}
    {65536}
    {131072}
    {262144}
    {524288}
    {1048576}
    {2097152}
    {4194304}
    // GDK_SMOOTH_SCROLL_MASK {8388608} //there is a bug in GTK3, see https://stackoverflow.com/questions/11775161/gtk3-get-mouse-scroll-direction
    GDK_DEFAULT_EVENTS_MASK = [ GDK_EXPOSURE_MASK , GDK_POINTER_MOTION_MASK , GDK_POINTER_MOTION_HINT_MASK , GDK_BUTTON_MOTION_MASK , GDK_BUTTON1_MOTION_MASK , GDK_BUTTON2_MOTION_MASK , GDK_BUTTON3_MOTION_MASK , GDK_BUTTON_PRESS_MASK , GDK_BUTTON_RELEASE_MASK , GDK_KEY_PRESS_MASK , GDK_KEY_RELEASE_MASK , GDK_ENTER_NOTIFY_MASK , GDK_LEAVE_NOTIFY_MASK , GDK_FOCUS_CHANGE_MASK , GDK_STRUCTURE_MASK , GDK_PROPERTY_CHANGE_MASK , GDK_VISIBILITY_NOTIFY_MASK , GDK_PROXIMITY_IN_MASK , GDK_PROXIMITY_OUT_MASK , GDK_SUBSTRUCTURE_MASK , GDK_SCROLL_MASK , GDK_TOUCH_MASK ]

    SysColorMap : array [ 0 .. MAX_SYS_COLORS ] of DWORD = (
        $C0C0C0, {COLOR_SCROLLBAR}
        $808000, {COLOR_BACKGROUND}
        $800000, {COLOR_ACTIVECAPTION}
        $808080, {COLOR_INACTIVECAPTION}
        $C0C0C0, {COLOR_MENU}
        $FFFFFF, {COLOR_WINDOW}
        $000000, {COLOR_WINDOWFRAME}
        $000000, {COLOR_MENUTEXT}
        $000000, {COLOR_WINDOWTEXT}
        $FFFFFF, {COLOR_CAPTIONTEXT}
        $C0C0C0, {COLOR_ACTIVEBORDER}
        $C0C0C0, {COLOR_INACTIVEBORDER}
        $808080, {COLOR_APPWORKSPACE}
        $800000, {COLOR_HIGHLIGHT}
        $FFFFFF, {COLOR_HIGHLIGHTTEXT}
        $D0D0D0, {COLOR_BTNFACE}
        $808080, {COLOR_BTNSHADOW}
        $808080, {COLOR_GRAYTEXT}
        $000000, {COLOR_BTNTEXT}
        $C0C0C0, {COLOR_INACTIVECAPTIONTEXT}
        $F0F0F0, {COLOR_BTNHIGHLIGHT}
        $000000, {COLOR_3DDKSHADOW}
        $C0C0C0, {COLOR_3DLIGHT}
        $000000, {COLOR_INFOTEXT}
        $AEF3F3, {COLOR_INFOBK}
        $000000, {unassigned}
        $000000, {COLOR_HOTLIGHT}
        $800000, {COLOR_GRADIENTACTIVECAPTION}
        $808080, {COLOR_GRADIENTINACTIVECAPTION}
        $800000, {COLOR_MENUHILIGHT}
        $D0D0D0, {COLOR_MENUBAR}
        $D0D0D0 {COLOR_FORM}
    )
    {end _SysColors}

    LazGtkStyleNames : array [ TLazGtkStyle ] of string = ( 'gtk_default' , 'default' , 'button' , 'label' , 'window' , 'checkbox' , 'radiobutton' , 'menu' , 'menubar' , 'menuitem' , 'list' , 'vertical scrollbar' , 'horizontal scrollbar' , 'tooltip' , 'vertical paned' , 'horizontal paned' , 'notebook' , 'statusbar' , 'hscale' , 'vscale' , 'groupbox' , 'treeview' , 'toolbar' , 'toolbutton' , 'calendar' , 'scrolled window' , 'memo' , 'frame' , '' )

    NO_PROPAGATION_TO_PARENT = 127
    GTK3_LEFT_BUTTON = 1
    GTK3_MIDDLE_BUTTON = 2
    GTK3_RIGHT_BUTTON = 3

    G_TYPE_FUNDAMENTAL_SHIFT = 2
    G_TYPE_FUNDAMENTAL_MAX = 255 shl G_TYPE_FUNDAMENTAL_SHIFT

    { Constant fundamental types,
  introduced by g_type_init(). }
    G_TYPE_INVALID = GType ( 0 shl G_TYPE_FUNDAMENTAL_SHIFT )
    G_TYPE_NONE = GType ( 1 shl G_TYPE_FUNDAMENTAL_SHIFT )
    G_TYPE_INTERFACE = GType ( 2 shl G_TYPE_FUNDAMENTAL_SHIFT )
    G_TYPE_CHAR = GType ( 3 shl G_TYPE_FUNDAMENTAL_SHIFT )
    G_TYPE_UCHAR = GType ( 4 shl G_TYPE_FUNDAMENTAL_SHIFT )
    G_TYPE_BOOLEAN = GType ( 5 shl G_TYPE_FUNDAMENTAL_SHIFT )
    G_TYPE_INT = GType ( 6 shl G_TYPE_FUNDAMENTAL_SHIFT )
    G_TYPE_UINT = GType ( 7 shl G_TYPE_FUNDAMENTAL_SHIFT )
    G_TYPE_LONG = GType ( 8 shl G_TYPE_FUNDAMENTAL_SHIFT )
    G_TYPE_ULONG = GType ( 9 shl G_TYPE_FUNDAMENTAL_SHIFT )
    G_TYPE_INT64 = GType ( 10 shl G_TYPE_FUNDAMENTAL_SHIFT )
    G_TYPE_UINT64 = GType ( 11 shl G_TYPE_FUNDAMENTAL_SHIFT )
    G_TYPE_ENUM = GType ( 12 shl G_TYPE_FUNDAMENTAL_SHIFT )
    G_TYPE_FLAGS = GType ( 13 shl G_TYPE_FUNDAMENTAL_SHIFT )
    G_TYPE_FLOAT = GType ( 14 shl G_TYPE_FUNDAMENTAL_SHIFT )
    G_TYPE_DOUBLE = GType ( 15 shl G_TYPE_FUNDAMENTAL_SHIFT )
    G_TYPE_STRING = GType ( 16 shl G_TYPE_FUNDAMENTAL_SHIFT )
    G_TYPE_POINTER = GType ( 17 shl G_TYPE_FUNDAMENTAL_SHIFT )
    G_TYPE_BOXED = GType ( 18 shl G_TYPE_FUNDAMENTAL_SHIFT )
    G_TYPE_PARAM = GType ( 19 shl G_TYPE_FUNDAMENTAL_SHIFT )
    G_TYPE_OBJECT = GType ( 20 shl G_TYPE_FUNDAMENTAL_SHIFT )

    GtkListItemGtkListTag = 'GtkList'
    GtkListItemLCLListTag = 'LCLList'

    {0  taLeftJustify}
    {1 taRightJustify}
    {2 taCenter}
    AGtkJustification : array [ TAlignment ] of TGTKJustification = ( GTK_JUSTIFY_LEFT , GTK_JUSTIFY_RIGHT , GTK_JUSTIFY_CENTER )

    {GTK_JUSTIFY_LEFT  taLeftJustify}
    {GTK_JUSTIFY_RIGHT taRightJustify}
    {GTK_JUSTIFY_CENTER taCenter}
    AGtkJustificationF : array [ TAlignment ] of gfloat = ( 0.0 , 1.0 , 0.5 )

    {0 bsNone   }
    {3 bsSingle }
    BorderStyleShadowMap : array [ TBorderStyle ] of TGtkShadowType = ( GTK_SHADOW_NONE , GTK_SHADOW_ETCHED_IN )

    {0 sbsNone   }
    {3 sbsSingle }
    {1 sbsSunken}
    StaticBorderShadowMap : array [ TStaticBorderStyle ] of TGtkShadowType = ( GTK_SHADOW_NONE , GTK_SHADOW_ETCHED_IN , GTK_SHADOW_IN )

    MenuDirection : array [ Boolean ] of TGtkPackDirection = ( GTK_PACK_DIRECTION_LTR , GTK_PACK_DIRECTION_RTL )

    odnScrollArea = 'scroll_area'
    // the gtk_scrolled_window of a widget
    // used by TCustomForm and TScrollbox
    odnScrollBar = 'ScrollBar'
    // Gives the scrollbar the tgtkrange is belonging to
    // Used by TScrollbar, TScrollbox and TWinApiWidget
    odnScrollBarLastPos = 'ScrollBarLastPos'

    // checklistbox states
    gtk3CLBState = 0
    // byte
    gtk3CLBText = 1
    // PGChar
    gtk3CLBDisabled = 3
    // gboolean

    // defaults from gtktext.c
    CURSOR_ON_MULTIPLIER = 2
    CURSOR_OFF_MULTIPLIER = 1
    CURSOR_PEND_MULTIPLIER = 3
    CURSOR_DIVIDER = 3

    // drag target type for on drop files event invoking
    FileDragTarget : array [ 0 .. 2 ] of TGtkTargetEntry = ( ( target : 'STRING' ; flags : 0 ; info : 0 ) , ( target : 'text/plain' ; flags : 0 ; info : 0 ) , ( target : 'text/uri-list' ; flags : 0 ; info : 0 ) )

    LCL_GTK_PRIORITY_RESIZE = G_PRIORITY_HIGH_IDLE + 10
    //110

function G_OBJECT_TYPE_NAME ( AWidget : PGObject ) : string

function Gtk3IsObject ( AWidget : PGObject ) : GBoolean
function Gtk3IsButton ( AWidget : PGObject ) : GBoolean
function Gtk3IsToggleButton ( AWidget : PGObject ) : GBoolean

function Gtk3IsCellView ( AWidget : PGObject ) : GBoolean
function Gtk3IsComboBox ( AWidget : PGObject ) : GBoolean
function Gtk3IsContainer ( AWidget : PGObject ) : GBoolean
function Gtk3IsEditable ( AWidget : PGObject ) : GBoolean
function Gtk3IsEntry ( AWidget : PGObject ) : GBoolean
function Gtk3IsTextView ( AWidget : PGObject ) : GBoolean
function Gtk3IsArrowKey ( AKeyval : guint ) : Boolean

function Gtk3IsBox ( AWidget : PGObject ) : GBoolean
function Gtk3IsEventBox ( AWidget : PGObject ) : GBoolean
function Gtk3IsFixed ( AWidget : PGObject ) : GBoolean
function Gtk3IsLayout ( AWidget : PGObject ) : GBoolean

function Gtk3IsMenu ( AWidget : PGObject ) : GBoolean
function Gtk3IsMenuBar ( AWidget : PGObject ) : GBoolean
function Gtk3IsMenuItem ( AWidget : PGObject ) : GBoolean

function Gtk3IsNoteBook ( AWidget : PGObject ) : GBoolean
function Gtk3IsRadioMenuItem ( AWidget : PGObject ) : GBoolean

function Gtk3IsAdjustment ( AWidget : PGObject ) : GBoolean
function Gtk3IsHScrollbar ( AWidget : PGObject ) : GBoolean
function Gtk3IsVScrollbar ( AWidget : PGObject ) : GBoolean

function Gtk3IsScrolledWindow ( AWidget : PGObject ) : GBoolean
function Gtk3IsSpinButton ( AWidget : PGObject ) : GBoolean
function Gtk3IsViewPort ( AWidget : PGObject ) : GBoolean
function Gtk3IsWidget ( AWidget : PGObject ) : GBoolean
function Gtk3IsGtkWindow ( AWidget : PGObject ) : GBoolean
function Gtk3IsGdkWindow ( AWidget : PGObject ) : GBoolean
function Gtk3SafeWindowOrigin ( AWindow : PGdkWindow ; X , Y : Pgint ) : Boolean
function Gtk3SafeWindowRootOrigin ( AWindow : PGdkWindow ; X , Y : Pgint ) : Boolean
function Gtk3IsGdkPixbuf ( AWidget : PGObject ) : GBoolean
function Gtk3IsGdkVisual ( AVisual : PGObject ) : GBoolean

procedure Gtk3ClearLCLWidgetData ( AWidget : PGObject )

function Gtk3WidgetIsA ( AWidget : PGtkWidget ; AType : TGType ) : boolean
function Get3WidgetClassName ( AWidget : PGtkWidget ) : string

function Gtk3IsPangoContext ( APangoContext : PGObject ) : GBoolean
function Gtk3IsPangoFontMetrics ( APangoFontMetrics : PGObject ) : GBoolean

function Gtk3TranslateScrollStyle ( const SS : TScrollStyle ) : TGtkScrollStyle
function Gtk3ScrollTypeToScrollCode ( ScrollType : TGtkScrollType ) : LongWord

function TGdkRGBAToTColor ( const value : TGdkRGBA ; IgnoreAlpha : Boolean = True ) : TColor
function TColortoTGdkRGBA ( const value : TColor ; IgnoreAlpha : Boolean = True ) : TGdkRGBA
function CompositeRGBAOverBg ( const AFg , ABg : TGdkRGBA ) : TColor
function ColorToCairoRGB ( AColor : TColor ; out ARed , AGreen , ABlue : Double ) : Boolean
function RectFromGtkAllocation ( AGtkAllocation : TGtkAllocation ) : TRect
function RectFromGdkRect ( AGdkRect : TGdkRectangle ) : TRect
function RectFromPangoRect ( APangoRect : TPangoRectangle ) : TRect
function GdkRectFromRect ( R : TRect ) : TGdkRectangle
function GtkAllocationFromRect ( R : TRect ) : TGtkAllocation

function CairoRectFromRect ( const R : TRect ) : Tcairo_rectangle_int_t
function RectFromCairoRect ( const ACairoRect : Tcairo_rectangle_int_t ) : TRect

function GdkKeyToLCLKey ( AValue : Word ) : Word
function GdkModifierStateToLCL ( AState : TGdkModifierType ; const AIsKeyEvent : Boolean ) : PtrInt
function GdkModifierStateToShiftState ( AState : TGdkModifierType ) : TShiftState

type
    TGtk3KeyCodeInfo = record:
        VKey1 : Byte
        //primary VK code for this hardware keycode
        VKey2 : Byte
        //secondary VK code (numpad keys with numlock)
        Flags : Byte
        //EXTFLAG/MULTIFLAG bits

procedure InitGtk3KeyboardTables
procedure DoneGtk3KeyboardTables
function Gtk3HwKeyToVKey ( AHwKeyCode : guint16 ) : Word

procedure SetWindowCursor ( AWindow : PGdkWindow ; ACursor : HCursor ; ARecursive : Boolean ; ASetDefault : Boolean )
procedure SetGlobalCursor ( Cursor : HCURSOR )

function GetStyleContextSizes ( awidget : PGtkWidget ; out ABorder , AMargin , APadding : TGtkBorder ; out AWidth , AHeight : integer ) : boolean
procedure ListProperties ( anObject : PGObject )
// helper routine for debugging.

function ConvertRGB24ToARGB32 ( SrcPixbuf : PGdkPixbuf ) : PGdkPixbuf

type
    Charsetstr = string [ 15 ]
    PCharSetEncodingRec = ^ TCharSetEncodingRec
    TCharSetEncodingRec = record:
        CharSet : byte
        // winapi charset value
        CharSetReg : CharSetStr
        // Charset Registry Pattern
        CharSetCod : CharSetStr
        // Charset Encoding Pattern
        EnumMap : boolean
        // this mapping is meanful when enumerating fonts?
        CharsetRegPart : boolean
        // is CharsetReg a partial pattern?
        CharsetCodPart : boolean
        // is CharsetCod a partial pattern?

var
    CharSetEncodingList : TList
    StandardStyles : array [ TLazGtkStyle ] of PStyleObject
    Styles : TStrings
    Gtk3KeyCodeInfo : array [ Byte ] of TGtk3KeyCodeInfo
    Gtk3Keymap : PGdkKeymap
    Gtk3KeymapSignalID : gulong

    {$IFDEF GTK3USEDEFERREDRESIZING}
    {Resize notification queues - filled by size-allocate signal handlers,
   drained by Gtk3DrainResizeQueue called from AppProcessMessages.
   No lock needed: GTK signal handlers always run on the main thread.
   Will be an option to synchronous LM_SIZE/resize() which is
   default atm.}
    // outer widgets  -> Phase 2 LM_SIZE
    // client widgets -> Phase 3 DoAdjustClientRectChange
    // pending GTK outer (FWidget) allocations for Phase 2
    { True while Gtk3DrainResizeQueue is executing - prevents re-entrant drains
    triggered by SetBounds -> size_allocate -> signal handlers during delivery. }
    FWidgetsResized : TFPList ; FFixWidgetsResized : TFPList ; FPendingOuterSizes : TFPList ; Gtk3DrainInProgress : Boolean

procedure Gtk3SaveSizeNotification ( ALCLObject : TWinControl )
procedure Gtk3SaveClientSizeNotification ( ALCLObject : TWinControl )
procedure Gtk3StorePendingOuterSize ( ACtl : TWinControl ; AW , AH : Integer )
function Gtk3TakePendingOuterSize ( ACtl : TWinControl ; out AW , AH : Integer ) : Boolean
procedure Gtk3RemoveFromResizeQueue ( ALCLObject : TWinControl )
procedure Gtk3DrainResizeQueue
procedure Gtk3ScheduleDrainResizeQueue
{$ENDIF GTK3USEDEFERREDRESIZING}

procedure AddCharsetEncoding ( CharSet : Byte ; CharSetReg , CharSetCod : CharSetStr ; ToEnum : boolean = true ; CrPart : boolean = false ; CcPart : boolean = false )
procedure ClearCharsetEncodings
procedure CreateDefaultCharsetEncodings

function PANGO_PIXELS ( d : integer ) : integer; inline;
function GetStyleWidget ( aStyle : TLazGtkStyle ) : PGtkWidget
procedure ReleaseAllStyles

procedure ExtractPangoFontFaceSuffixes ( var AFontName : string ; out AStretch : TPangoStretch ; out AWeight : TPangoWeight )
function AppendPangoFontFaceSuffixes ( AFamilyName : string ; AStretch : TPangoStretch ; AWeight : TPangoWeight ) : string
function PangoFontHasItalicFace ( AContext : PPangoContext ; const AFamilyName : String ) : Boolean
function GetPangoFontDefaultStretch ( const AFamilyName : string ) : TPangoStretch

function GdkEventToStr ( AEvent : TGdkEventType ) : String
function GtkModifierStateToShiftState ( AState : TGdkModifierType ; AIsKeyEvent : Boolean ) : Cardinal

{Returns True when the left mouse button (Button1) is currently held down.
 Intended to detect whether the user is actively drag-resizing a window frame.
 Uses GDK seat pointer query - no X11/Xlib headers needed. On the X11 GDK
 backend, gdk_device_get_state calls XQueryPointer internally, which returns
 the real button state even during a WM pointer grab (drag-resize).
 AWidget may be any realized GtkWidget or GtkWindow cast to PGtkWidget;
 pass nil to query against the default root window.}
function Gtk3IsPointerButtonDown ( AWidget : PGtkWidget ) : Boolean

procedure Gtk3IMCommitCB ( {%H-} context : PGtkIMContext ; str : Pgchar ; data : gpointer ); cdecl;
implementation
uses LCLProc , gtk3objects , gtk3widgets , gtk3int , LazLogger , Math

var
    Gtk3ActiveMainList : TFPList = nil
    Gtk3ActiveFixList : TFPList = nil

procedure Gtk3IMCommitCB ( {%H-} context : PGtkIMContext ; str : Pgchar ; data : gpointer ); cdecl:
    {$IFDEF GTK3DEBUGKEYPRESS}
    writeln ( 'Gtk3IMCommitCB FIRED str="' , str , '" data=' , PtrUInt ( data ) )
    {$ENDIF}
    if data = nil then:
        Exit
    TGtk3WidgetSet ( data ) . IMCommitStr := str
    if not TGtk3WidgetSet ( data ) . IMInFilter and ( TGtk3WidgetSet ( data ) . IMTarget <> nil ) then:
        TGtk3Widget ( TGtk3WidgetSet ( data ) . IMTarget ) . DeliverIMCommit ( TGtk3WidgetSet ( data ) . IMCommitStr )

function PANGO_PIXELS ( d : integer ) : integer:
    Result := ( ( d + 512 ) shr 10 )

function Gtk3IsPointerButtonDown ( AWidget : PGtkWidget ) : Boolean:
    var
        display : PGdkDisplay
        seat : PGdkSeat
        pointer : PGdkDevice
        gdkwin : PGdkWindow
        mask : TGdkModifierType
    Result := False
    display := gdk_display_get_default
    if not Assigned ( display ) then:
        exit
    seat := gdk_display_get_default_seat ( display )
    if not Assigned ( seat ) then:
        exit
    pointer := gdk_seat_get_pointer ( seat )
    if not Assigned ( pointer ) then:
        exit
    gdkwin := nil
    if Assigned ( AWidget ) and gtk_widget_get_realized ( AWidget ) then:
        gdkwin := gtk_widget_get_window ( AWidget )
    if gdkwin = nil then:
        gdkwin := gdk_get_default_root_window
    mask := [ ]
    gdk_device_get_state ( pointer , gdkwin , nil , @ mask )
    {x11 gtk_grab_get_current = nil, wayland gtk_grab_get_current returns widget, so wayland IS accurrate.
  gdk_display_device_is_grabbed(display, pointer) returns false in both cases :( }
    Result := GDK_BUTTON1_MASK in mask

function GdkEventToStr ( AEvent : TGdkEventType ) : String:
    Result := 'GDK_NOTHING'
    case AEvent of:
        GDK_DELETE:
            Result := 'GDK_DELETE'
        GDK_DESTROY:
            Result := 'GDK_DESTROY'
        GDK_EXPOSE:
            Result := 'GDK_EXPOSE'
        GDK_MOTION_NOTIFY:
            Result := 'GDK_MOTION_NOTIFY'
        GDK_BUTTON_PRESS:
            Result := 'GDK_BUTTON_PRESS'
        GDK_2BUTTON_PRESS:
            Result := 'GDK_2BUTTON_PRESS'
        GDK_3BUTTON_PRESS:
            Result := 'GDK_3BUTTON_PRESS'
        GDK_BUTTON_RELEASE:
            Result := 'GDK_BUTTON_RELEASE'
        GDK_KEY_PRESS:
            Result := 'GDK_KEY_PRESS'
        GDK_KEY_RELEASE:
            Result := 'GDK_KEY_RELEASE'
        GDK_ENTER_NOTIFY:
            Result := 'GDK_ENTER_NOTIFY'
        GDK_LEAVE_NOTIFY:
            Result := 'GDK_LEAVE_NOTIFY'
        GDK_FOCUS_CHANGE:
            Result := 'GDK_FOCUS_CHANGE'
        GDK_CONFIGURE:
            Result := 'GDK_CONFIGURE'
        GDK_MAP:
            Result := 'GDK_MAP'
        GDK_UNMAP:
            Result := 'GDK_UNMAP'
        GDK_PROPERTY_NOTIFY:
            Result := 'GDK_PROPERTY_NOTIFY'
        GDK_SELECTION_CLEAR:
            Result := 'GDK_SELECTION_CLEAR'
        GDK_SELECTION_REQUEST:
            Result := 'GDK_SELECTION_REQUEST'
        GDK_SELECTION_NOTIFY:
            Result := 'GDK_SELECTION_NOTIFY'
        GDK_PROXIMITY_IN:
            Result := 'GDK_PROXIMITY_IN'
        GDK_PROXIMITY_OUT:
            Result := 'GDK_PROXIMITY_OUT'
        GDK_DRAG_ENTER:
            Result := 'GDK_DRAG_ENTER'
        GDK_DRAG_LEAVE:
            Result := 'GDK_DRAG_LEAVE'
        GDK_DRAG_MOTION_:
            Result := 'GDK_DRAG_MOTION_'
        GDK_DRAG_STATUS_:
            Result := 'GDK_DRAG_STATUS_'
        GDK_DROP_START:
            Result := 'GDK_DROP_START'
        GDK_DROP_FINISHED:
            Result := 'GDK_DROP_FINISHED'
        GDK_CLIENT_EVENT:
            Result := 'GDK_CLIENT_EVENT'
        GDK_VISIBILITY_NOTIFY:
            Result := 'GDK_VISIBILITY_NOTIFY'
        GDK_SCROLL:
            Result := 'GDK_SCROLL'
        GDK_WINDOW_STATE:
            Result := 'GDK_WINDOW_STATE'
        GDK_SETTING:
            Result := 'GDK_SETTING'
        GDK_OWNER_CHANGE:
            Result := 'GDK_OWNER_CHANGE'
        GDK_GRAB_BROKEN:
            Result := 'GDK_GRAB_BROKEN'
        GDK_DAMAGE:
            Result := 'GDK_DAMAGE'
        GDK_TOUCH_BEGIN:
            Result := 'GDK_TOUCH_BEGIN'
        GDK_TOUCH_UPDATE:
            Result := 'GDK_TOUCH_UPDATE'
        GDK_TOUCH_END:
            Result := 'GDK_TOUCH_END'
        GDK_TOUCH_CANCEL:
            Result := 'GDK_TOUCH_CANCEL'
        GDK_EVENT_LAST:
            Result := 'GDK_EVENT_LAST'
        else:
            Result := 'UNKNOWN GDK EVENT'

function GtkModifierStateToShiftState ( AState : TGdkModifierType ; AIsKeyEvent : Boolean ) : Cardinal:
    Result := 0
    if GDK_SHIFT_MASK in AState then:
        Result := Result or MK_SHIFT
    if GDK_CONTROL_MASK in AState then:
        Result := Result or MK_CONTROL
    if GDK_MOD1_MASK in AState then:
        if AIsKeyEvent then:
            Result := Result or KF_ALTDOWN
        else:
            Result := Result or MK_ALT

procedure ExtractPangoFontFaceSuffixes ( var AFontName : string ; out AStretch : TPangoStretch ; out AWeight : TPangoWeight ):
    var
        stretch , weight : integer
    ExtractFontFaceSuffixes ( AFontName , stretch , weight )
    AStretch := TPangoStretch ( stretch )
    AWeight := TPangoWeight ( weight )

function AppendPangoFontFaceSuffixes ( AFamilyName : string ; AStretch : TPangoStretch ; AWeight : TPangoWeight ) : string:
    var
        stretch : integer
    if AStretch < PANGO_STRETCH_ULTRA_CONDENSED then:
        stretch := FONT_STRETCH_ULTRA_CONDENSED
    else if AStretch > PANGO_STRETCH_ULTRA_EXPANDED then:
        stretch := FONT_STRETCH_ULTRA_EXPANDED
    else:
        stretch := integer ( AStretch )
    result := AppendFontFaceSuffixes ( AFamilyName , stretch , integer ( AWeight ) )

function PangoFontHasItalicFace ( AContext : PPangoContext ; const AFamilyName : String ) : Boolean:
    var
        families : PPPangoFontFamily
        faces : PPPangoFontFace
        num_families , num_faces , i , j : Integer
        fontFamily : PPangoFontFamily
        hasOblique , hasItalic : boolean
        desc : PPangoFontDescription
    Result := False

    AContext ^ . list_families ( @ families , @ num_families )

    for i := 0 to num_families - 1 do:
        fontFamily := families [ i ]
        if StrComp ( fontFamily ^ . get_name , PChar ( AFamilyName ) ) = 0 then:
            fontFamily ^ . list_faces ( @ faces , @ num_faces )
            for j := 0 to num_faces - 1 do:
                desc := faces [ j ] ^ . describe
                if desc ^ . get_style = PANGO_STYLE_ITALIC then:
                    Result := True
                    Break
            g_free ( faces )
        if Result then:
            Break

    g_free ( families )

function GetPangoFontDefaultStretch ( const AFamilyName : string ) : TPangoStretch:
    result := TPangoStretch ( GetFontFamilyDefaultStretch ( AFamilyName ) )

function TGdkRGBAToTColor ( const value : TGdkRGBA ; {%H-} IgnoreAlpha : Boolean ) : TColor:
    Result := Round ( EnsureRange ( value . red , 0 , 1 ) * $FF ) or ( Round ( EnsureRange ( value . green , 0 , 1 ) * $FF ) shl 8 ) or ( Round ( EnsureRange ( value . blue , 0 , 1 ) * $FF ) shl 16 )

function TColortoTGdkRGBA ( const value : TColor ; IgnoreAlpha : Boolean ) : TGdkRGBA:
    var
        RGB : LongInt
    RGB := ColorToRGB ( Value )
    Result . red := ( RGB and $FF ) / 255
    Result . green := ( ( RGB shr 8 ) and $FF ) / 255
    Result . blue := ( ( RGB shr 16 ) and $FF ) / 255
    Result . alpha := 1

function ColorToCairoRGB ( AColor : TColor ; out ARed , AGreen , ABlue : Double ) : Boolean:
    var
        RGB : LongInt
    Result := True
    RGB := ColorToRGB ( AColor )
    ARed := ( RGB and $FF ) / 255
    AGreen := ( ( RGB shr 8 ) and $FF ) / 255
    ABlue := ( ( RGB shr 16 ) and $FF ) / 255

function RectFromGtkAllocation ( AGtkAllocation : TGtkAllocation ) : TRect:
    with AGtkAllocation do:
        Result . Left := x
        Result . Top := y
        Result . Right := Width + x
        Result . Bottom := Height + y

function RectFromGdkRect ( AGdkRect : TGdkRectangle ) : TRect:
    with AGdkRect do:
        Result . Left := x
        Result . Top := y
        Result . Right := Width + x
        Result . Bottom := Height + y

function RectFromPangoRect ( APangoRect : TPangoRectangle ) : TRect:
    with APangoRect do:
        Result . Left := PANGO_PIXELS ( x )
        Result . Top := PANGO_PIXELS ( y )
        Result . Right := PANGO_PIXELS ( Width + x )
        Result . Bottom := PANGO_PIXELS ( Height + y )

function GdkRectFromRect ( R : TRect ) : TGdkRectangle:
    with Result do:
        x := R . Left
        y := R . Top
        width := R . Right - R . Left
        height := R . Bottom - R . Top

function CairoRectFromRect ( const R : TRect ) : Tcairo_rectangle_int_t:
    with Result do:
        x := R . Left
        y := R . Top
        width := R . Right - R . Left
        height := R . Bottom - R . Top

function RectFromCairoRect ( const ACairoRect : Tcairo_rectangle_int_t ) : TRect:
    with Result do:
        Left := ACairoRect . x
        Top := ACairoRect . y
        Right := Left + ACairoRect . Width
        Bottom := Top + ACairoRect . Height

function GtkAllocationFromRect ( R : TRect ) : TGtkAllocation:
    with Result do:
        x := R . Left
        y := R . Top
        width := R . Right - R . Left
        height := R . Bottom - R . Top

function Gtk3IsObject ( AWidget : PGObject ) : GBoolean:
    Result := ( AWidget <> nil ) and g_type_check_instance_is_a ( PGTypeInstance ( AWidget ) , g_object_get_type )

function Gtk3IsButton ( AWidget : PGObject ) : GBoolean:
    Result := ( AWidget <> nil ) and g_type_check_instance_is_a ( PGTypeInstance ( AWidget ) , gtk_button_get_type )

function Gtk3IsToggleButton ( AWidget : PGObject ) : GBoolean:
    Result := ( AWidget <> nil ) and g_type_check_instance_is_a ( PGTypeInstance ( AWidget ) , gtk_toggle_button_get_type )

function Gtk3IsCellView ( AWidget : PGObject ) : GBoolean:
    Result := ( AWidget <> nil ) and g_type_check_instance_is_a ( PGTypeInstance ( AWidget ) , gtk_cell_view_get_type )

function Gtk3IsComboBox ( AWidget : PGObject ) : GBoolean:
    Result := ( AWidget <> nil ) and g_type_check_instance_is_a ( PGTypeInstance ( AWidget ) , gtk_combo_box_get_type )

function Gtk3IsEntry ( AWidget : PGObject ) : GBoolean:
    Result := ( AWidget <> nil ) and g_type_check_instance_is_a ( PGTypeInstance ( AWidget ) , gtk_entry_get_type )

function Gtk3IsContainer ( AWidget : PGObject ) : GBoolean:
    Result := ( AWidget <> nil ) and g_type_check_instance_is_a ( PGTypeInstance ( AWidget ) , gtk_container_get_type )

function Gtk3IsEditable ( AWidget : PGObject ) : GBoolean:
    Result := ( AWidget <> nil ) and g_type_check_instance_is_a ( PGTypeInstance ( AWidget ) , gtk_editable_get_type )

function Gtk3IsTextView ( AWidget : PGObject ) : GBoolean:
    Result := ( AWidget <> nil ) and g_type_check_instance_is_a ( PGTypeInstance ( AWidget ) , gtk_text_view_get_type )

function Gtk3IsArrowKey ( AKeyval : guint ) : Boolean:
    Result := ( AKeyval = GDK_KEY_Up ) or ( AKeyval = GDK_KEY_Down ) or ( AKeyval = GDK_KEY_Left ) or ( AKeyval = GDK_KEY_Right ) or ( AKeyval = GDK_KEY_KP_Up ) or ( AKeyval = GDK_KEY_KP_Down ) or ( AKeyval = GDK_KEY_KP_Left ) or ( AKeyval = GDK_KEY_KP_Right )

function Gtk3IsBox ( AWidget : PGObject ) : GBoolean:
    Result := ( AWidget <> nil ) and g_type_check_instance_is_a ( PGTypeInstance ( AWidget ) , gtk_box_get_type )

function Gtk3IsEventBox ( AWidget : PGObject ) : GBoolean:
    Result := ( AWidget <> nil ) and g_type_check_instance_is_a ( PGTypeInstance ( AWidget ) , gtk_event_box_get_type )

function Gtk3IsFixed ( AWidget : PGObject ) : GBoolean:
    Result := ( AWidget <> nil ) and g_type_check_instance_is_a ( PGTypeInstance ( AWidget ) , gtk_fixed_get_type )

function Gtk3IsLayout ( AWidget : PGObject ) : GBoolean:
    Result := ( AWidget <> nil ) and g_type_check_instance_is_a ( PGTypeInstance ( AWidget ) , gtk_layout_get_type )

function Gtk3IsNoteBook ( AWidget : PGObject ) : GBoolean:
    Result := ( AWidget <> nil ) and g_type_check_instance_is_a ( PGTypeInstance ( AWidget ) , gtk_notebook_get_type )

function Gtk3IsMenu ( AWidget : PGObject ) : GBoolean:
    Result := ( AWidget <> nil ) and g_type_check_instance_is_a ( PGTypeInstance ( AWidget ) , gtk_menu_get_type )

function Gtk3IsMenuBar ( AWidget : PGObject ) : GBoolean:
    Result := ( AWidget <> nil ) and g_type_check_instance_is_a ( PGTypeInstance ( AWidget ) , gtk_menu_bar_get_type )

function Gtk3IsMenuItem ( AWidget : PGObject ) : GBoolean:
    Result := ( AWidget <> nil ) and g_type_check_instance_is_a ( PGTypeInstance ( AWidget ) , gtk_menu_item_get_type )

function Gtk3IsRadioMenuItem ( AWidget : PGObject ) : GBoolean:
    Result := ( AWidget <> nil ) and g_type_check_instance_is_a ( PGTypeInstance ( AWidget ) , gtk_radio_menu_item_get_type )

function Gtk3IsAdjustment ( AWidget : PGObject ) : GBoolean:
    Result := ( AWidget <> nil ) and g_type_check_instance_is_a ( PGTypeInstance ( AWidget ) , gtk_adjustment_get_type )

function Gtk3IsHScrollbar ( AWidget : PGObject ) : GBoolean:
    Result := ( AWidget <> nil ) and g_type_check_instance_is_a ( PGTypeInstance ( AWidget ) , gtk_hscrollbar_get_type )

function Gtk3IsVScrollbar ( AWidget : PGObject ) : GBoolean:
    Result := ( AWidget <> nil ) and g_type_check_instance_is_a ( PGTypeInstance ( AWidget ) , gtk_vscrollbar_get_type )

function Gtk3IsScrolledWindow ( AWidget : PGObject ) : GBoolean:
    Result := ( AWidget <> nil ) and g_type_check_instance_is_a ( PGTypeInstance ( AWidget ) , gtk_scrolled_window_get_type )

function Gtk3IsSpinButton ( AWidget : PGObject ) : GBoolean:
    Result := ( AWidget <> nil ) and g_type_check_instance_is_a ( PGTypeInstance ( AWidget ) , gtk_spin_button_get_type )

function Gtk3IsViewPort ( AWidget : PGObject ) : GBoolean:
    Result := ( AWidget <> nil ) and g_type_check_instance_is_a ( PGTypeInstance ( AWidget ) , gtk_viewport_get_type )

function Gtk3IsWidget ( AWidget : PGObject ) : GBoolean:
    Result := ( AWidget <> nil ) and g_type_check_instance_is_a ( PGTypeInstance ( AWidget ) , gtk_widget_get_type )

function Gtk3IsGtkWindow ( AWidget : PGObject ) : GBoolean:
    Result := ( AWidget <> nil ) and g_type_check_instance_is_a ( PGTypeInstance ( AWidget ) , gtk_window_get_type )

function Gtk3IsGdkWindow ( AWidget : PGObject ) : GBoolean:
    Result := ( AWidget <> nil ) and g_type_check_instance_is_a ( PGTypeInstance ( AWidget ) , gdk_window_get_type )

function Gtk3SafeWindowOrigin ( AWindow : PGdkWindow ; X , Y : Pgint ) : Boolean:
    if X <> nil then:
        X ^ := 0
    if Y <> nil then:
        Y ^ := 0
    Result := False
    if Gtk3IsGdkWindow ( AWindow ) and not gdk_window_is_destroyed ( AWindow ) then:
        gdk_error_trap_push
        try:
            gdk_window_get_origin ( AWindow , X , Y )
            Result := True
        finally:
            gdk_error_trap_pop_ignored

function Gtk3SafeWindowRootOrigin ( AWindow : PGdkWindow ; X , Y : Pgint ) : Boolean:
    if X <> nil then:
        X ^ := 0
    if Y <> nil then:
        Y ^ := 0
    Result := False
    if Gtk3IsGdkWindow ( AWindow ) and not gdk_window_is_destroyed ( AWindow ) then:
        gdk_error_trap_push
        try:
            gdk_window_get_root_origin ( AWindow , X , Y )
            Result := True
        finally:
            gdk_error_trap_pop_ignored

function Gtk3IsGdkPixbuf ( AWidget : PGObject ) : GBoolean:
    Result := ( AWidget <> nil ) and g_type_check_instance_is_a ( PGTypeInstance ( AWidget ) , gdk_pixbuf_get_type )

function Gtk3IsGdkVisual ( AVisual : PGObject ) : GBoolean:
    Result := ( AVisual <> nil ) and g_type_check_instance_is_a ( PGTypeInstance ( AVisual ) , gdk_visual_get_type )

procedure Gtk3ClearLCLWidgetData ( AWidget : PGObject ):
    // removes the back reference to the TGtk3Widget, so that
    // Gtk3WidgetFromGtkWidget() cannot return a dangling object
    if Gtk3IsWidget ( AWidget ) then:
        g_object_set_data ( AWidget , 'lclwidget' , nil )

function Gtk3WidgetIsA ( AWidget : PGtkWidget ; AType : TGType ) : boolean:
    Result := ( AWidget <> nil ) and g_type_check_instance_is_a ( PGTypeInstance ( AWidget ) , AType )

function Get3WidgetClassName ( AWidget : PGtkWidget ) : string:
    var
        ClassPGChar : Pgchar
        ClassLen : Integer
    Result := ''
    if AWidget = nil then:
        Result := 'nil'
        exit
    ClassPGChar := g_type_name_from_instance ( PGTypeInstance ( AWidget ) )
    if ClassPGChar = nil then:
        Result := '<Widget without classname>'
        exit
    ClassLen := strlen ( ClassPGChar )
    SetLength ( Result , ClassLen )
    if ClassLen > 0 then:
        Move ( ClassPGChar [ 0 ] , Result [ 1 ] , ClassLen )

function Gtk3IsPangoContext ( APangoContext : PGObject ) : GBoolean:
    Result := ( APangoContext <> nil ) and g_type_check_instance_is_a ( PGTypeInstance ( APangoContext ) , pango_context_get_type )

function Gtk3IsPangoFontMetrics ( APangoFontMetrics : PGObject ) : GBoolean:
    Result := ( APangoFontMetrics <> nil )
    //  and  g_type_check_instance_is_a(PGTypeInstance(APangoFontMetrics), pango_font_metrics_get_type);

function Gtk3TranslateScrollStyle ( const SS : TScrollStyle ) : TGtkScrollStyle:
    function return ( Horiz , Vert : TGtkPolicyType ) : TGtkScrollStyle:
        with Result do:
            Horizontal := Horiz
            Vertical := Vert
    with Result do:
        Horizontal := GTK_POLICY_AUTOMATIC
        Vertical := GTK_POLICY_AUTOMATIC
    case SS of:
        ssAutoBoth:
            Result := return ( GTK_POLICY_AUTOMATIC , GTK_POLICY_AUTOMATIC )
        ssAutoHorizontal:
            Result := return ( GTK_POLICY_AUTOMATIC , GTK_POLICY_NEVER )
        ssAutoVertical:
            Result := return ( GTK_POLICY_NEVER , GTK_POLICY_AUTOMATIC )
        ssBoth:
            Result := return ( GTK_POLICY_ALWAYS , GTK_POLICY_ALWAYS )
        ssHorizontal:
            Result := return ( GTK_POLICY_ALWAYS , GTK_POLICY_NEVER )
        ssNone:
            Result := return ( GTK_POLICY_NEVER , GTK_POLICY_NEVER )
        ssVertical:
            Result := return ( GTK_POLICY_NEVER , GTK_POLICY_ALWAYS )

function Gtk3ScrollTypeToScrollCode ( ScrollType : TGtkScrollType ) : LongWord:
    (*
  GTK_SCROLL_NONE: TGtkScrollType = 0;
  GTK_SCROLL_JUMP: TGtkScrollType = 1;
  GTK_SCROLL_STEP_BACKWARD: TGtkScrollType = 2;
  GTK_SCROLL_STEP_FORWARD: TGtkScrollType = 3;
  GTK_SCROLL_PAGE_BACKWARD: TGtkScrollType = 4;
  GTK_SCROLL_PAGE_FORWARD: TGtkScrollType = 5;
  GTK_SCROLL_STEP_UP: TGtkScrollType = 6;
  GTK_SCROLL_STEP_DOWN: TGtkScrollType = 7;
  GTK_SCROLL_PAGE_UP: TGtkScrollType = 8;
  GTK_SCROLL_PAGE_DOWN: TGtkScrollType = 9;
  GTK_SCROLL_STEP_LEFT: TGtkScrollType = 10;
  GTK_SCROLL_STEP_RIGHT: TGtkScrollType = 11;
  GTK_SCROLL_PAGE_LEFT: TGtkScrollType = 12;
  GTK_SCROLL_PAGE_RIGHT: TGtkScrollType = 13;
  GTK_SCROLL_START: TGtkScrollType = 14;
  GTK_SCROLL_END: TGtkScrollType = 15;
  *)
    case ScrollType of:
        {0}
        GTK_SCROLL_NONE:
            Result := SB_ENDSCROLL
        {1}
        GTK_SCROLL_JUMP:
            Result := SB_THUMBTRACK
        {2}
        GTK_SCROLL_STEP_BACKWARD:
            Result := SB_LINELEFT
        {3}
        GTK_SCROLL_STEP_FORWARD:
            Result := SB_LINERIGHT
        {4}
        GTK_SCROLL_PAGE_BACKWARD:
            Result := SB_PAGELEFT
        {5}
        GTK_SCROLL_PAGE_FORWARD:
            Result := SB_PAGERIGHT
        {6}
        GTK_SCROLL_STEP_UP:
            Result := SB_LINEUP
        {7}
        GTK_SCROLL_STEP_DOWN:
            Result := SB_LINEDOWN
        {8}
        GTK_SCROLL_PAGE_UP:
            Result := SB_PAGEUP
        {9}
        GTK_SCROLL_PAGE_DOWN:
            Result := SB_PAGEDOWN
        {10}
        GTK_SCROLL_STEP_LEFT:
            Result := SB_LINELEFT
        {11}
        GTK_SCROLL_STEP_RIGHT:
            Result := SB_LINERIGHT
        {12}
        GTK_SCROLL_PAGE_LEFT:
            Result := SB_PAGELEFT
        {13}
        GTK_SCROLL_PAGE_RIGHT:
            Result := SB_PAGERIGHT
        {14}
        GTK_SCROLL_START:
            Result := SB_TOP
        {15}
        GTK_SCROLL_END:
            Result := SB_BOTTOM

//Map well-known keysym to VK code. Returns VK_UNKNOWN if not recognized.
procedure Gtk3KeymapChangedCB ( AKeymap : PGdkKeymap ; AData : gpointer ); cdecl; forward;
function Gtk3FindVKeyForKeySym ( AKeySym : guint ) : Byte:
    var
        ByteKey : Byte
    Result := VK_UNKNOWN
    //Some xkb layouts report keysyms as Unicode in 0x01000000..0x0110FFFF range
    //(form: 0x01000000 | codepoint). Convert basic Latin Unicode back to the
    //legacy 32..255 keysym range so the case below matches.
    if ( AKeySym >= $01000020 ) and ( AKeySym <= $010000FF ) then:
        AKeySym := AKeySym and $FF
    case AKeySym of:
        32 .. 255:
            ByteKey := Byte ( AKeySym )
            case Chr ( ByteKey ) of:
                '0' .. '9':
                    Result := ByteKey
                ' ':
                    Result := ByteKey
                'a' .. 'z':
                    Result := ByteKey - Ord ( 'a' ) + Ord ( 'A' )
                '+':
                    Result := VK_OEM_PLUS
                ',':
                    Result := VK_OEM_COMMA
                '-':
                    Result := VK_OEM_MINUS
                '.':
                    Result := VK_OEM_PERIOD
                ';':
                    Result := VK_OEM_1
                '/':
                    Result := VK_OEM_2
                '`':
                    Result := VK_OEM_3
                '[':
                    Result := VK_OEM_4
                '\':
                    Result := VK_OEM_5
                ']':
                    Result := VK_OEM_6
                '''':
                    Result := VK_OEM_7
                '#':
                    Result := VK_OEM_7
        GDK_KEY_Tab , GDK_KEY_ISO_Left_Tab , GDK_KEY_KP_Tab:
            Result := VK_TAB
        GDK_KEY_Return:
            Result := VK_RETURN
        GDK_KEY_KP_Enter:
            Result := VK_RETURN
        GDK_KEY_BackSpace:
            Result := VK_BACK
        GDK_KEY_Escape:
            Result := VK_ESCAPE
        GDK_KEY_Clear:
            Result := VK_CLEAR
        GDK_KEY_Pause:
            Result := VK_PAUSE
        GDK_KEY_Scroll_Lock:
            Result := VK_SCROLL
        GDK_KEY_Sys_Req:
            Result := VK_SNAPSHOT
        GDK_KEY_Caps_Lock:
            Result := VK_CAPITAL
        GDK_KEY_Num_Lock:
            Result := VK_NUMLOCK
        GDK_KEY_Insert:
            Result := VK_INSERT
        GDK_KEY_Delete:
            Result := VK_DELETE
        GDK_KEY_Home:
            Result := VK_HOME
        GDK_KEY_End:
            Result := VK_END
        GDK_KEY_Page_Up:
            Result := VK_PRIOR
        GDK_KEY_Page_Down:
            Result := VK_NEXT
        GDK_KEY_Left:
            Result := VK_LEFT
        GDK_KEY_Up:
            Result := VK_UP
        GDK_KEY_Right:
            Result := VK_RIGHT
        GDK_KEY_Down:
            Result := VK_DOWN
        GDK_KEY_Shift_L , GDK_KEY_Shift_R:
            Result := VK_SHIFT
        GDK_KEY_Control_L , GDK_KEY_Control_R:
            Result := VK_CONTROL
        GDK_KEY_Alt_L , GDK_KEY_Alt_R:
            Result := VK_MENU
        GDK_KEY_Super_L , GDK_KEY_Meta_L:
            Result := VK_LWIN
        GDK_KEY_Super_R , GDK_KEY_Meta_R:
            Result := VK_RWIN
        GDK_KEY_Menu:
            Result := VK_APPS
        GDK_KEY_F1 .. GDK_KEY_F24:
            Result := VK_F1 + ( AKeySym - GDK_KEY_F1 )
        //Numpad keys are intentionally omitted here. GdkKeyToLCLKey handles them
        //via keyval so NumLock state is respected (VK_HOME vs VK_NUMPAD7 etc.)
        GDK_KEY_3270_BackTab:
            Result := VK_TAB
        GDK_KEY_3270_Enter:
            Result := VK_RETURN

procedure InitGtk3KeyboardTables:
    const
        VK_FIRST_OEM = $92
    var
        NewKeymap : PGdkKeymap
        KeymapKeys : PGdkKeymapKey
        KeyVals : Pguint
        KeySymCount : gint
        KeyCode : Byte
        m : Integer
        VKey , FreeVK : Byte
        AlreadyClaimed : Boolean

    procedure NextFreeVK ( var AFreeVK : Byte ):
        case AFreeVK of:
            $96:
                AFreeVK := $E1
            $E1:
                AFreeVK := $E3
            $E4:
                AFreeVK := $E6
            $E6:
                AFreeVK := $E9
            $F5:
                AFreeVK := $88
            $8F:
                AFreeVK := $97
            $9F:
                AFreeVK := $D8
            $DA:
                AFreeVK := $E5
            $E5:
                AFreeVK := $E8
            $E8:
                AFreeVK := $FF
            $FF:
                AFreeVK := $FF
            else:
                Inc ( AFreeVK )

    //Returns True if VKey can be shared by multiple physical keys (modifiers etc.)
    function VKeyIsShared ( AVKey : Byte ) : Boolean:
        case AVKey of:
            VK_SHIFT , VK_CONTROL , VK_MENU , VK_TAB , VK_RETURN , VK_BACK , VK_ESCAPE , VK_HOME , VK_END , VK_INSERT , VK_DELETE , VK_LEFT , VK_RIGHT , VK_UP , VK_DOWN , VK_PRIOR , VK_NEXT , VK_NUMLOCK , VK_SCROLL , VK_CAPITAL:
                Result := True
            else:
                Result := False

    //Returns True if VKey already has a keycode assigned (for non-shared VKs only).
    function VKeyInUse ( AVKey : Byte ) : Boolean:
        var
            kc : Integer
        if VKeyIsShared ( AVKey ) then:
            exit ( False )
        for kc := 0 to 255 do:
            if Gtk3KeyCodeInfo [ kc ] . VKey1 = AVKey then:
                exit ( True )
        Result := False

    NewKeymap := gdk_keymap_get_for_display ( gdk_display_get_default )
    if NewKeymap = nil then:
        exit
    if NewKeymap <> Gtk3Keymap then:
        if ( Gtk3Keymap <> nil ) and ( Gtk3KeymapSignalID <> 0 ) then:
            g_signal_handler_disconnect ( PGObject ( Gtk3Keymap ) , Gtk3KeymapSignalID )
            Gtk3KeymapSignalID := 0
        Gtk3Keymap := NewKeymap
        Gtk3KeymapSignalID := g_signal_connect_data ( PGObject ( Gtk3Keymap ) , 'keys-changed' , TGCallback ( @ Gtk3KeymapChangedCB ) , nil , nil , G_CONNECT_DEFAULT )

    FillChar ( Gtk3KeyCodeInfo , SizeOf ( Gtk3KeyCodeInfo ) , 0 )

    FreeVK := VK_FIRST_OEM
    KeymapKeys := nil
    KeyVals := nil
    for KeyCode := 1 to 255 do:
        KeymapKeys := nil
        KeyVals := nil
        KeySymCount := 0
        if not gdk_keymap_get_entries_for_keycode ( Gtk3Keymap , KeyCode , @ KeymapKeys , @ KeyVals , @ KeySymCount ) then:
            continue
        if ( KeySymCount <= 0 ) or ( KeyVals = nil ) then:
            g_free ( KeymapKeys )
            g_free ( KeyVals )
            continue
        try:
            //skip keycodes where no keysym is defined at any level
            if KeyVals [ 0 ] = 0 then:
                m := 1
                while ( m < KeySymCount ) and ( KeyVals [ m ] = 0 ) do:
                    Inc ( m )
                if m >= KeySymCount then:
                    Continue

            //Scan level-0 keysyms across all xkb groups (multi-layout support).
            VKey := VK_UNKNOWN
            for m := 0 to KeySymCount - 1 do:
                if KeyVals [ m ] = 0 then:
                    Continue
                if KeymapKeys [ m ] . level <> 0 then:
                    Continue
                VKey := Gtk3FindVKeyForKeySym ( KeyVals [ m ] )
                if VKey <> VK_UNKNOWN then:
                    Break

            //no known VK: assign a free OEM slot unless it is a numpad/modifier keysym
            //that the fallback GdkKeyToLCLKey handles correctly via the keyval.
            if ( VKey = VK_UNKNOWN ) and ( KeyVals [ 0 ] <> 0 ) and not ( ( KeyVals [ 0 ] >= GDK_KEY_KP_Space ) and ( KeyVals [ 0 ] <= GDK_KEY_KP_9 ) ) then:
                VKey := FreeVK
                NextFreeVK ( FreeVK )

            if VKey <> VK_UNKNOWN then:
                Gtk3KeyCodeInfo [ KeyCode ] . VKey1 := VKey
        finally:
            g_free ( KeymapKeys )
            g_free ( KeyVals )

procedure DoneGtk3KeyboardTables:
    if ( Gtk3Keymap <> nil ) and ( Gtk3KeymapSignalID <> 0 ) then:
        g_signal_handler_disconnect ( PGObject ( Gtk3Keymap ) , Gtk3KeymapSignalID )
        Gtk3KeymapSignalID := 0
    Gtk3Keymap := nil
    FillChar ( Gtk3KeyCodeInfo , SizeOf ( Gtk3KeyCodeInfo ) , 0 )

procedure Gtk3KeymapChangedCB ( AKeymap : PGdkKeymap ; AData : gpointer ); cdecl:
    InitGtk3KeyboardTables

//Returns VK code for hardware keycode, or VK_UNKNOWN if not in table.
function Gtk3HwKeyToVKey ( AHwKeyCode : guint16 ) : Word:
    if ( AHwKeyCode = 0 ) or ( AHwKeyCode > 255 ) then:
        exit ( VK_UNKNOWN )
    Result := Gtk3KeyCodeInfo [ AHwKeyCode ] . VKey1
    if Result = 0 then:
        Result := VK_UNKNOWN

function GdkKeyToLCLKey ( AValue : Word ) : Word:
    if AValue <= $FF then:
        if ( AValue = GDK_KEY_bracketleft ) then:
            exit ( VK_OEM_4 )
        else if ( AValue = GDK_KEY_bracketright ) then:
            exit ( VK_OEM_6 )
        else if ( AValue = GDK_KEY_plus ) then:
            exit ( VK_OEM_PLUS )
        else if ( AValue = GDK_KEY_comma ) then:
            exit ( VK_OEM_COMMA )
        else if ( AValue = GDK_KEY_minus ) then:
            exit ( VK_OEM_MINUS )
        else if ( AValue = GDK_KEY_period ) then:
            exit ( VK_OEM_PERIOD )
        else if ( AValue >= GDK_KEY_exclam ) and ( AValue <= GDK_KEY_parenleft ) then:
            exit ( AValue + 16 )
        else if ( AValue >= GDK_KEY_a_ ) and ( AValue <= GDK_KEY_z_ ) then:
            exit ( VK_A + ( AValue - GDK_KEY_a_ ) )
        else:
            exit ( AValue )
    Result := VK_UNKNOWN
    case AValue of:
        GDK_KEY_KP_0 , GDK_KEY_KP_1 , GDK_KEY_KP_2 , GDK_KEY_KP_3 , GDK_KEY_KP_4 , GDK_KEY_KP_5 , GDK_KEY_KP_6 , GDK_KEY_KP_7 , GDK_KEY_KP_8 , GDK_KEY_KP_9:
            Result := AValue - GDK_KEY_Home
        GDK_KEY_Return , GDK_KEY_KP_Enter , GDK_KEY_3270_Enter:
            Result := VK_RETURN
        GDK_KEY_Escape:
            Result := VK_ESCAPE
        GDK_KEY_Insert , GDK_KEY_KP_Insert:
            Result := VK_INSERT
        GDK_KEY_Delete , GDK_KEY_KP_Delete:
            Result := VK_DELETE
        GDK_KEY_BackSpace:
            Result := VK_BACK
        GDK_KEY_Home , GDK_KEY_KP_Home:
            Result := VK_HOME
        GDK_KEY_End , GDK_KEY_KP_End:
            Result := VK_END
        GDK_KEY_Page_Up , GDK_KEY_KP_Page_Up:
            Result := VK_PRIOR
        GDK_KEY_Page_Down , GDK_KEY_KP_Page_Down:
            Result := VK_NEXT
        GDK_KEY_Left , GDK_KEY_KP_LEFT:
            Result := VK_LEFT
        GDK_KEY_Up , GDK_KEY_KP_UP:
            Result := VK_UP
        GDK_KEY_Right , GDK_KEY_KP_Right:
            Result := VK_RIGHT
        GDK_KEY_Down , GDK_KEY_KP_Down:
            Result := VK_DOWN
        GDK_KEY_Menu:
            Result := VK_APPS
        GDK_KEY_Tab , GDK_KEY_3270_BackTab , GDK_KEY_ISO_Left_Tab , GDK_KEY_KP_Tab:
            Result := VK_TAB
        GDK_KEY_Shift_L , GDK_KEY_Shift_R:
            Result := VK_SHIFT
        GDK_KEY_Control_L , GDK_KEY_Control_R:
            Result := VK_CONTROL
        GDK_KEY_F1 .. GDK_KEY_F30:
            Result := VK_F1 + ( AValue - GDK_KEY_F1 )
        GDK_KEY_KP_Add , GDK_KEY_plus:
            Result := VK_ADD
        GDK_KEY_KP_Subtract , GDK_KEY_minus:
            Result := VK_SUBTRACT
        GDK_KEY_KP_Multiply , GDK_KEY_multiply:
            Result := VK_MULTIPLY
        GDK_KEY_division , GDK_KEY_KP_Divide:
            Result := VK_DIVIDE
        GDK_KEY_KP_Begin , GDK_KEY_KP_Space:
            Result := VK_CLEAR
        GDK_KEY_KP_Decimal:
            Result := VK_DECIMAL
        GDK_KEY_KP_Separator:
            Result := VK_SEPARATOR
        GDK_KEY_KP_F1 .. GDK_KEY_KP_F4:
            Result := VK_F1 + ( AValue - GDK_KEY_KP_F1 )

function GdkModifierStateToLCL ( AState : TGdkModifierType ; const AIsKeyEvent : Boolean ) : PtrInt:
    Result := 0
    if GDK_BUTTON1_MASK in AState then:
        Result := Result or MK_LBUTTON

    if GDK_BUTTON2_MASK in AState then:
        Result := Result or MK_MBUTTON

    if GDK_BUTTON3_MASK in AState then:
        Result := Result or MK_RBUTTON

    if GDK_BUTTON4_MASK in AState then:
        Result := Result or MK_XBUTTON1

    if GDK_BUTTON5_MASK in AState then:
        Result := Result or MK_XBUTTON2

    if GDK_SHIFT_MASK in AState then:
        Result := Result or MK_SHIFT

    if GDK_CONTROL_MASK in AState then:
        Result := Result or MK_CONTROL

function GdkModifierStateToShiftState ( AState : TGdkModifierType ) : TShiftState:
    Result := [ ]
    if GDK_BUTTON1_MASK in AState then:
        Include ( Result , ssLeft )

    if GDK_BUTTON2_MASK in AState then:
        Include ( Result , ssMiddle )

    if GDK_BUTTON3_MASK in AState then:
        Include ( Result , ssRight )

    if GDK_BUTTON4_MASK in AState then:
        Include ( Result , ssExtra1 )

    if GDK_BUTTON5_MASK in AState then:
        Include ( Result , ssExtra2 )

    if GDK_SHIFT_MASK in AState then:
        Include ( Result , ssShift )

    if GDK_CONTROL_MASK in AState then:
        Include ( Result , ssCtrl )

    if GDK_META_MASK in AState then:
        Include ( Result , ssAlt )

procedure AddCharsetEncoding ( CharSet : Byte ; CharSetReg , CharSetCod : CharSetStr ; ToEnum : boolean = true ; CrPart : boolean = false ; CcPart : boolean = false ):
    var
        Rec : PCharsetEncodingRec
    New ( Rec )
    Rec ^ . Charset := CharSet
    Rec ^ . CharsetReg := CharSetReg
    Rec ^ . CharsetCod := CharSetCod
    Rec ^ . EnumMap := ToEnum
    Rec ^ . CharsetRegPart := CrPart
    Rec ^ . CharsetCodPart := CcPart
    CharSetEncodingList . Add ( Rec )

procedure ClearCharsetEncodings:
    var
        Rec : PCharsetEncodingRec
        i : Integer
    for i := 0 to CharsetEncodingList . Count - 1 do:
        Rec := CharsetEncodingList [ i ]
        if Rec <> nil then:
            Dispose ( Rec )
    CharsetEncodingList . Clear

procedure CreateDefaultCharsetEncodings:
    ClearCharsetEncodings

    AddCharsetEncoding ( ANSI_CHARSET , 'iso8859' , '1' , false )
    AddCharsetEncoding ( ANSI_CHARSET , 'iso8859' , '3' , false )
    AddCharsetEncoding ( ANSI_CHARSET , 'iso8859' , '15' , false )
    AddCharsetEncoding ( ANSI_CHARSET , 'ansi' , '0' )
    AddCharsetEncoding ( ANSI_CHARSET , '*' , 'cp1252' )
    AddCharsetEncoding ( ANSI_CHARSET , 'iso8859' , '*' )
    AddCharsetEncoding ( DEFAULT_CHARSET , '*' , '*' )
    AddCharsetEncoding ( SYMBOL_CHARSET , '*' , 'fontspecific' )
    AddCharsetEncoding ( MAC_CHARSET , '*' , 'cpxxxx' )
    // todo
    AddCharsetEncoding ( SHIFTJIS_CHARSET , 'jis' , '0' , true , true )
    AddCharsetEncoding ( SHIFTJIS_CHARSET , '*' , 'cp932' )
    AddCharsetEncoding ( HANGEUL_CHARSET , '*' , 'cp949' )
    AddCharsetEncoding ( JOHAB_CHARSET , '*' , 'cp1361' )
    AddCharsetEncoding ( GB2312_CHARSET , 'gb2312' , '0' , true , true )
    AddCharsetEncoding ( CHINESEBIG5_CHARSET , 'big5' , '0' , true , true )
    AddCharsetEncoding ( CHINESEBIG5_CHARSET , '*' , 'cp950' )
    AddCharsetEncoding ( GREEK_CHARSET , 'iso8859' , '7' )
    AddCharsetEncoding ( GREEK_CHARSET , '*' , 'cp1253' )
    AddCharsetEncoding ( TURKISH_CHARSET , 'iso8859' , '9' )
    AddCharsetEncoding ( TURKISH_CHARSET , '*' , 'cp1254' )
    AddCharsetEncoding ( VIETNAMESE_CHARSET , '*' , 'cp1258' )
    AddCharsetEncoding ( HEBREW_CHARSET , 'iso8859' , '8' )
    AddCharsetEncoding ( HEBREW_CHARSET , '*' , 'cp1255' )
    AddCharsetEncoding ( ARABIC_CHARSET , 'iso8859' , '6' )
    AddCharsetEncoding ( ARABIC_CHARSET , '*' , 'cp1256' )
    AddCharsetEncoding ( BALTIC_CHARSET , 'iso8859' , '13' )
    AddCharsetEncoding ( BALTIC_CHARSET , 'iso8859' , '4' )
    // northern europe
    AddCharsetEncoding ( BALTIC_CHARSET , 'iso8859' , '14' )
    // CELTIC_CHARSET
    AddCharsetEncoding ( BALTIC_CHARSET , '*' , 'cp1257' )
    AddCharsetEncoding ( RUSSIAN_CHARSET , 'iso8859' , '5' )
    AddCharsetEncoding ( RUSSIAN_CHARSET , 'koi8' , '*' )
    AddCharsetEncoding ( RUSSIAN_CHARSET , '*' , 'cp1251' )
    AddCharsetEncoding ( THAI_CHARSET , 'iso8859' , '11' )
    AddCharsetEncoding ( THAI_CHARSET , 'tis620' , '*' , true , true )
    AddCharsetEncoding ( THAI_CHARSET , '*' , 'cp874' )
    AddCharsetEncoding ( EASTEUROPE_CHARSET , 'iso8859' , '2' )
    AddCharsetEncoding ( EASTEUROPE_CHARSET , '*' , 'cp1250' )
    AddCharsetEncoding ( OEM_CHARSET , 'ascii' , '0' )
    AddCharsetEncoding ( OEM_CHARSET , 'iso646' , '*' , true , true )
    AddCharsetEncoding ( FCS_ISO_10646_1 , 'iso10646' , '1' )
    AddCharsetEncoding ( FCS_ISO_8859_1 , 'iso8859' , '1' )
    AddCharsetEncoding ( FCS_ISO_8859_2 , 'iso8859' , '2' )
    AddCharsetEncoding ( FCS_ISO_8859_3 , 'iso8859' , '3' )
    AddCharsetEncoding ( FCS_ISO_8859_4 , 'iso8859' , '4' )
    AddCharsetEncoding ( FCS_ISO_8859_5 , 'iso8859' , '5' )
    AddCharsetEncoding ( FCS_ISO_8859_6 , 'iso8859' , '6' )
    AddCharsetEncoding ( FCS_ISO_8859_7 , 'iso8859' , '7' )
    AddCharsetEncoding ( FCS_ISO_8859_8 , 'iso8859' , '8' )
    AddCharsetEncoding ( FCS_ISO_8859_9 , 'iso8859' , '9' )
    AddCharsetEncoding ( FCS_ISO_8859_10 , 'iso8859' , '10' )
    AddCharsetEncoding ( FCS_ISO_8859_15 , 'iso8859' , '15' )

function IndexOfStyleWithName ( const WName : String ) : integer:
    if Styles <> nil then:
        for Result := 0 to Styles . Count - 1 do:
            if CompareText ( WName , Styles [ Result ] ) = 0 then:
                exit
    Result := - 1

function NewStyleObject : PStyleObject:
    New ( Result )
    FillChar ( Result ^ , SizeOf ( TStyleObject ) , 0 )

function CompositeRGBAOverBg ( const AFg , ABg : TGdkRGBA ) : TColor:
    var
        A , R , G , B : Double
    A := AFg . alpha
    if A >= 1 then:
        Result := TGdkRGBAToTColor ( AFg )
        exit
    if A <= 0 then:
        Result := TGdkRGBAToTColor ( ABg )
        exit
    R := AFg . red * A + ABg . red * ( 1 - A )
    G := AFg . green * A + ABg . green * ( 1 - A )
    B := AFg . blue * A + ABg . blue * ( 1 - A )
    Result := Trunc ( R * $FF ) or ( Trunc ( G * $FF ) shl 8 ) or ( Trunc ( B * $FF ) shl 16 )

function LookupThemeRGBA ( ACtx : PGtkStyleContext ; const AName : string ; const ADefault : TGdkRGBA ) : TGdkRGBA:
    Result := ADefault
    if ACtx = nil then:
        exit
    if gtk_style_context_lookup_color ( ACtx , PChar ( AName ) , @ Result ) then:
        exit
    if AName . StartsWith ( 'theme_' ) then:
        gtk_style_context_lookup_color ( ACtx , PChar ( AName . Substring ( 6 ) ) , @ Result )

function LookupThemeColor ( ACtx : PGtkStyleContext ; const AName : string ; ADefault : TColor ; const ABgName : string = 'theme_bg_color' ) : TColor:
    var
        ARGBA , ABgRGBA , AWhite : TGdkRGBA
        AFound : Boolean
    Result := ADefault
    if ACtx = nil then:
        exit
    ARGBA . red := 0
    ARGBA . green := 0
    ARGBA . blue := 0
    ARGBA . alpha := 0
    AFound := gtk_style_context_lookup_color ( ACtx , PChar ( AName ) , @ ARGBA )
    if ( not AFound ) and AName . StartsWith ( 'theme_' ) then:
        AFound := gtk_style_context_lookup_color ( ACtx , PChar ( AName . Substring ( 6 ) ) , @ ARGBA )
    if AFound and ( ARGBA . alpha > 0 ) then:
        AWhite . red := 1
        AWhite . green := 1
        AWhite . blue := 1
        AWhite . alpha := 1
        if ABgName = '' then:
            ABgRGBA := AWhite
        else:
            ABgRGBA := LookupThemeRGBA ( ACtx , ABgName , AWhite )
        Result := CompositeRGBAOverBg ( ARGBA , ABgRGBA )

function GetLabelFgColor ( AState : TGtkStateFlags ; ADefault : TColor ; const ABgName : string = 'theme_bg_color' ) : TColor:
    var
        AWin , AButton , AChild , ATarget : PGtkWidget
        ACtx : PGtkStyleContext
        ARGBA , ABgRGBA , AWhite : TGdkRGBA
    Result := ADefault
    AWin := PGtkWidget ( gtk_offscreen_window_new ( ) )
    if AWin = nil then:
        exit
    AButton := PGtkWidget ( gtk_button_new_with_label ( 'x' ) )
    if AButton <> nil then:
        gtk_container_add ( PGtkContainer ( AWin ) , AButton )
        if GTK_STATE_FLAG_INSENSITIVE in AState then:
            gtk_widget_set_sensitive ( AButton , False )
        gtk_widget_show_all ( AWin )
        gtk_widget_realize ( AWin )
        gtk_widget_realize ( AButton )

        AChild := gtk_bin_get_child ( PGtkBin ( AButton ) )
        if AChild <> nil then:
            ATarget := AChild
        else:
            ATarget := AButton

        ACtx := ATarget ^ . get_style_context
        if ACtx <> nil then:
            ARGBA . red := 0
            ARGBA . green := 0
            ARGBA . blue := 0
            ARGBA . alpha := 0
            gtk_style_context_get_color ( ACtx , AState , @ ARGBA )
            if ARGBA . alpha > 0 then:
                AWhite . red := 1
                AWhite . green := 1
                AWhite . blue := 1
                AWhite . alpha := 1
                ABgRGBA := LookupThemeRGBA ( ACtx , ABgName , AWhite )
                Result := CompositeRGBAOverBg ( ARGBA , ABgRGBA )
    gtk_widget_destroy ( AWin )

procedure UpdateSysColorMap ( Widget : PGtkWidget ; Lgs : TLazGtkStyle ):
    var
        ACtx : PGtkStyleContext
        ARGBA : TGdkRGBA
    if Widget = nil then:
        exit
    if not ( Lgs in [ lgsButton , lgsCheckbox , lgsRadiobutton , lgsWindow , lgsMenuBar , lgsMenuitem , lgsVerticalScrollbar , lgsHorizontalScrollbar , lgsTooltip , lgsMemo , lgsFrame ] ) then:
        exit

    ACtx := Widget ^ . get_style_context
    if ACtx = nil then:
        exit

    case Lgs of:
        lgsWindow:
            SysColorMap [ COLOR_BACKGROUND ] := LookupThemeColor ( ACtx , 'theme_bg_color' , SysColorMap [ COLOR_BACKGROUND ] , '' )
            SysColorMap [ COLOR_FORM ] := SysColorMap [ COLOR_BACKGROUND ]
            SysColorMap [ COLOR_APPWORKSPACE ] := SysColorMap [ COLOR_BACKGROUND ]
            SysColorMap [ COLOR_WINDOW ] := LookupThemeColor ( ACtx , 'theme_base_color' , SysColorMap [ COLOR_WINDOW ] , '' )
            SysColorMap [ COLOR_WINDOWTEXT ] := LookupThemeColor ( ACtx , 'theme_text_color' , SysColorMap [ COLOR_WINDOWTEXT ] , 'theme_base_color' )
            SysColorMap [ COLOR_WINDOWFRAME ] := LookupThemeColor ( ACtx , 'borders' , SysColorMap [ COLOR_WINDOWFRAME ] , 'theme_bg_color' )
            SysColorMap [ COLOR_ACTIVEBORDER ] := SysColorMap [ COLOR_WINDOWFRAME ]
            SysColorMap [ COLOR_INACTIVEBORDER ] := SysColorMap [ COLOR_WINDOWFRAME ]
            ARGBA . red := 0
            ARGBA . green := 0
            ARGBA . blue := 0
            ARGBA . alpha := 0
            if not gtk_style_context_lookup_color ( ACtx , 'insensitive_fg_color' , @ ARGBA ) then:
                SysColorMap [ COLOR_GRAYTEXT ] := GetLabelFgColor ( [ GTK_STATE_FLAG_INSENSITIVE ] , SysColorMap [ COLOR_GRAYTEXT ] , 'theme_bg_color' )
            else:
                SysColorMap [ COLOR_GRAYTEXT ] := LookupThemeColor ( ACtx , 'insensitive_fg_color' , SysColorMap [ COLOR_GRAYTEXT ] , 'theme_bg_color' )
            SysColorMap [ COLOR_HIGHLIGHT ] := LookupThemeColor ( ACtx , 'theme_selected_bg_color' , SysColorMap [ COLOR_HIGHLIGHT ] , 'theme_bg_color' )
            SysColorMap [ COLOR_HIGHLIGHTTEXT ] := LookupThemeColor ( ACtx , 'theme_selected_fg_color' , SysColorMap [ COLOR_HIGHLIGHTTEXT ] , 'theme_selected_bg_color' )
            SysColorMap [ COLOR_HOTLIGHT ] := SysColorMap [ COLOR_HIGHLIGHT ]
            SysColorMap [ COLOR_ACTIVECAPTION ] := SysColorMap [ COLOR_HIGHLIGHT ]
            SysColorMap [ COLOR_CAPTIONTEXT ] := SysColorMap [ COLOR_HIGHLIGHTTEXT ]
            SysColorMap [ COLOR_INACTIVECAPTION ] := LookupThemeColor ( ACtx , 'theme_unfocused_bg_color' , SysColorMap [ COLOR_INACTIVECAPTION ] , '' )
            SysColorMap [ COLOR_INACTIVECAPTIONTEXT ] := LookupThemeColor ( ACtx , 'theme_unfocused_fg_color' , SysColorMap [ COLOR_INACTIVECAPTIONTEXT ] , 'theme_unfocused_bg_color' )
            SysColorMap [ COLOR_GRADIENTACTIVECAPTION ] := SysColorMap [ COLOR_ACTIVECAPTION ]
            SysColorMap [ COLOR_GRADIENTINACTIVECAPTION ] := SysColorMap [ COLOR_INACTIVECAPTION ]
        lgsButton:
            SysColorMap [ COLOR_BTNFACE ] := LookupThemeColor ( ACtx , 'theme_bg_color' , SysColorMap [ COLOR_BTNFACE ] , '' )
            SysColorMap [ COLOR_BTNTEXT ] := LookupThemeColor ( ACtx , 'theme_fg_color' , SysColorMap [ COLOR_BTNTEXT ] , 'theme_bg_color' )
            SysColorMap [ COLOR_BTNSHADOW ] := DecColor ( SysColorMap [ COLOR_BTNFACE ] , 60 )
            SysColorMap [ COLOR_BTNHIGHLIGHT ] := LookupThemeColor ( ACtx , 'theme_base_color' , IncColor ( SysColorMap [ COLOR_BTNFACE ] , 40 ) , '' )
            SysColorMap [ COLOR_3DDKSHADOW ] := DecColor ( SysColorMap [ COLOR_BTNFACE ] , 120 )
            SysColorMap [ COLOR_3DLIGHT ] := IncColor ( SysColorMap [ COLOR_BTNFACE ] , 20 )
        lgsMemo:
            SysColorMap [ COLOR_WINDOW ] := LookupThemeColor ( ACtx , 'theme_base_color' , SysColorMap [ COLOR_WINDOW ] , '' )
            SysColorMap [ COLOR_WINDOWTEXT ] := LookupThemeColor ( ACtx , 'theme_text_color' , SysColorMap [ COLOR_WINDOWTEXT ] , 'theme_base_color' )
        lgsFrame:
            SysColorMap [ COLOR_BACKGROUND ] := LookupThemeColor ( ACtx , 'theme_bg_color' , SysColorMap [ COLOR_BACKGROUND ] , '' )
        lgsMenuBar:
            SysColorMap [ COLOR_MENUBAR ] := LookupThemeColor ( ACtx , 'theme_bg_color' , SysColorMap [ COLOR_MENUBAR ] , '' )
        lgsMenuitem:
            SysColorMap [ COLOR_MENU ] := LookupThemeColor ( ACtx , 'theme_bg_color' , SysColorMap [ COLOR_MENU ] , '' )
            SysColorMap [ COLOR_MENUTEXT ] := LookupThemeColor ( ACtx , 'theme_fg_color' , SysColorMap [ COLOR_MENUTEXT ] , 'theme_bg_color' )
            SysColorMap [ COLOR_MENUHILIGHT ] := LookupThemeColor ( ACtx , 'theme_selected_bg_color' , SysColorMap [ COLOR_MENUHILIGHT ] , 'theme_bg_color' )
        lgsVerticalScrollbar , lgsHorizontalScrollbar:
            SysColorMap [ COLOR_SCROLLBAR ] := LookupThemeColor ( ACtx , 'theme_bg_color' , SysColorMap [ COLOR_SCROLLBAR ] , '' )
        lgsTooltip:
            SysColorMap [ COLOR_INFOBK ] := LookupThemeColor ( ACtx , 'theme_tooltip_bg_color' , SysColorMap [ COLOR_INFOBK ] , '' )
            SysColorMap [ COLOR_INFOTEXT ] := LookupThemeColor ( ACtx , 'theme_tooltip_fg_color' , SysColorMap [ COLOR_INFOTEXT ] , 'theme_tooltip_bg_color' )

function GetStyleWithName ( const WName : String ) : PStyleObject:
    var
        StyleObject : PStyleObject
        AIndex : Integer
        lgs : TLazGtkStyle
        WidgetName : String
    Result := nil
    if ( WName = '' ) then:
        exit
    AIndex := IndexOfStyleWithName ( WName )
    if AIndex >= 0 then:
        Result := PStyleObject ( Styles . Objects [ AIndex ] )
    else:
        StyleObject := NewStyleObject
        Result := StyleObject
        lgs := lgsUserDefined
        //DebugLn('GetStyleWithName creating style widget ',WName);
        WidgetName := 'LazStyle' + WName
        if CompareText ( WName , LazGtkStyleNames [ lgsButton ] ) = 0 then:
            StyleObject ^ . Widget := TGtkButton . new
            gtk_style_context_add_class ( gtk_widget_get_style_context ( StyleObject ^ . Widget ) , GTK_STYLE_CLASS_BACKGROUND )
            gtk_style_context_add_class ( gtk_widget_get_style_context ( StyleObject ^ . Widget ) , GTK_STYLE_CLASS_BUTTON )
            lgs := lgsButton
        else if CompareText ( WName , LazGtkStyleNames [ lgsCheckbox ] ) = 0 then:
            //gtk3 themes are badly designed so we use togglebutton because TGtkCheckBox.new draws only check mark
            StyleObject ^ . Widget := TGtkToggleButton . new
            gtk_style_context_add_class ( gtk_widget_get_style_context ( StyleObject ^ . Widget ) , GTK_STYLE_CLASS_BACKGROUND )
            gtk_style_context_add_class ( gtk_widget_get_style_context ( StyleObject ^ . Widget ) , GTK_STYLE_CLASS_BUTTON )
            gtk_style_context_add_class ( gtk_widget_get_style_context ( StyleObject ^ . Widget ) , GTK_STYLE_CLASS_CHECK )
            lgs := lgsCheckbox
        else if CompareText ( WName , LazGtkStyleNames [ lgsRadiobutton ] ) = 0 then:
            //gtk3 themes are badly designed so we use togglebutton because TGtkRadioButton.new draws only check mark
            StyleObject ^ . Widget := TGtkToggleButton . new
            gtk_style_context_add_class ( gtk_widget_get_style_context ( StyleObject ^ . Widget ) , GTK_STYLE_CLASS_BACKGROUND )
            gtk_style_context_add_class ( gtk_widget_get_style_context ( StyleObject ^ . Widget ) , GTK_STYLE_CLASS_BUTTON )
            gtk_style_context_add_class ( gtk_widget_get_style_context ( StyleObject ^ . Widget ) , GTK_STYLE_CLASS_RADIO )
            lgs := lgsRadioButton
        else if CompareText ( WName , LazGtkStyleNames [ lgsNotebook ] ) = 0 then:
            StyleObject ^ . Widget := TGtkNoteBook . new
            lgs := lgsNotebook
        else if CompareText ( WName , LazGtkStyleNames [ lgsWindow ] ) = 0 then:
            StyleObject ^ . Widget := TGtkWindow . new ( GTK_WINDOW_TOPLEVEL )
            lgs := lgsWindow
        else if CompareText ( WName , LazGtkStyleNames [ lgsTreeView ] ) = 0 then:
            StyleObject ^ . Widget := TGtkTreeView . new
            lgs := lgsTreeView
        else if CompareText ( WName , LazGtkStyleNames [ lgsMemo ] ) = 0 then:
            StyleObject ^ . Widget := TGtkTextView . new
            lgs := lgsMemo
        else if CompareText ( WName , LazGtkStyleNames [ lgsFrame ] ) = 0 then:
            StyleObject ^ . Widget := TGtkFixed . new
            lgs := lgsFrame
        else if CompareText ( WName , LazGtkStyleNames [ lgsVerticalScrollbar ] ) = 0 then:
            StyleObject ^ . Widget := TGtkScrollbar . new ( GTK_ORIENTATION_VERTICAL , nil )
            lgs := lgsVerticalScrollbar
        else if CompareText ( WName , LazGtkStyleNames [ lgsHorizontalScrollbar ] ) = 0 then:
            StyleObject ^ . Widget := TGtkScrollbar . new ( GTK_ORIENTATION_HORIZONTAL , nil )
            lgs := lgsHorizontalScrollbar
        else if CompareText ( WName , LazGtkStyleNames [ lgsMenuBar ] ) = 0 then:
            StyleObject ^ . Widget := TGtkMenuBar . new
            lgs := lgsMenuBar
        else if CompareText ( WName , LazGtkStyleNames [ lgsMenu ] ) = 0 then:
            StyleObject ^ . Widget := TGtkMenu . new
            lgs := lgsMenu
        else if CompareText ( WName , LazGtkStyleNames [ lgsMenuitem ] ) = 0 then:
            StyleObject ^ . Widget := TGtkMenuItem . new
            lgs := lgsMenuItem
        else:
        if Gtk3IsWidget ( StyleObject ^ . Widget ) then:
            StyleObject ^ . Widget ^ . set_name ( PgChar ( WidgetName ) )
            StyleObject ^ . Widget ^ . show_all
            StyleObject ^ . Widget ^ . ensure_style
            Styles . AddObject ( WName , TObject ( StyleObject ) )
            if lgs <> lgsUserDefined then:
                StandardStyles [ lgs ] := StyleObject
            StyleObject ^ . Widget ^ . hide

            //TODO: copy stuff from gtk2proc
            UpdateSysColorMap ( StyleObject ^ . Widget , lgs )
        else:
            Dispose ( StyleObject )
            Result := nil

function GetStyleWidgetWithName ( const WName : String ) : PGtkWidget:
    var
        aStyle : PStyleObject
    aStyle := GetStyleWithName ( WName )
    if aStyle <> nil then:
        Result := aStyle ^ . Widget
    else:
        Result := nil

function GetStyleWidget ( aStyle : TLazGtkStyle ) : PGtkWidget:
    if aStyle in [ lgsUserDefined ] then:
        raise Exception . Create ( 'Gtk3: user styles are defined by name' )

    if StandardStyles [ aStyle ] <> nil then:
        // already created
        Result := StandardStyles [ aStyle ] ^ . Widget
    else:
        // create it
        Result := GetStyleWidgetWithName ( LazGtkStyleNames [ aStyle ] )

procedure FreeStyleObject ( var StyleObject : PStyleObject ):
    // internal function to dispose a styleobject
    // it does *not* remove it from the style lists
    if StyleObject <> nil then:
        if StyleObject ^ . Owner <> nil then:
            // GTK owns the reference to top level widgets created by application,
            // so they cannot be destroyed by unreferencing.
            if gtk_widget_is_toplevel ( StyleObject ^ . Owner ) then:
                gtk_widget_destroy ( StyleObject ^ . Owner )
            else:
                g_object_unref ( StyleObject ^ . Owner )
        if StyleObject ^ . Style <> nil then:
            if StyleObject ^ . Style ^ . attach_count > 0 then:
                g_object_unref ( StyleObject ^ . Style )
        Dispose ( StyleObject )
        StyleObject := nil

procedure ReleaseAllStyles:
    var
        StyleObject : PStyleObject
        lgs : TLazGtkStyle
        i : Integer
    if Styles = nil then:
        exit
    for i := Styles . Count - 1 downto 0 do:
        StyleObject := PStyleObject ( Styles . Objects [ i ] )
        FreeStyleObject ( StyleObject )
    Styles . Clear
    for lgs := Low ( TLazGtkStyle ) to High ( TLazGtkStyle ) do:
        StandardStyles [ lgs ] := nil

{------------------------------------------------------------------------------
  procedure: SetWindowCursor
  Params:  AWindow : PGDkWindow, ACursor: PGdkCursor, ASetDefault: Boolean
  Returns: Nothing

  Sets the cursor for a window.
  Tries to avoid messing with the cursors of implicitly created
  child windows (e.g. headers in TListView) with the following logic:
  - If Cursor <> nil, saves the old cursor (if not already done or ASetDefault = true)
    before setting the new one.
  - If Cursor = nil, restores the old cursor (if not already done).
  ------------------------------------------------------------------------------}
procedure SetWindowCursor ( AWindow : PGdkWindow ; Cursor : PGdkCursor ; ASetDefault : Boolean ):
    var
        OldCursor : PGdkCursor
        SavedCursor : PGdkCursor
    if ASetDefault then:
        //and ((Cursor <> nil) or ( <> nil)) then
        // Override any old default cursor.
        SavedCursor := PGdkCursor ( g_object_steal_data ( PGObject ( AWindow ) , 'savedcursor' ) )
        if SavedCursor <> nil then:
            g_object_unref ( SavedCursor )
        g_object_steal_data ( PGObject ( AWindow ) , 'havesavedcursor' )
        gdk_window_set_cursor ( AWindow , Cursor )
        Exit
    if Cursor <> nil then:
        OldCursor := gdk_window_get_cursor ( AWindow )
        if ASetDefault or ( g_object_get_data ( PGObject ( AWindow ) , 'havesavedcursor' ) = nil ) then:
            if OldCursor <> nil then:
                g_object_ref ( OldCursor )
            g_object_set_data ( PGObject ( AWindow ) , 'havesavedcursor' , gpointer ( 1 ) )
            g_object_set_data ( PGObject ( AWindow ) , 'savedcursor' , gpointer ( OldCursor ) )
        gdk_window_set_cursor ( AWindow , Cursor )
    else:
        if g_object_steal_data ( PGObject ( AWindow ) , 'havesavedcursor' ) <> nil then:
            SavedCursor := PGdkCursor ( g_object_steal_data ( PGObject ( AWindow ) , 'savedcursor' ) )
            gdk_window_set_cursor ( AWindow , SavedCursor )
            if SavedCursor <> nil then:
                g_object_unref ( SavedCursor )

{------------------------------------------------------------------------------
  procedure: SetWindowCursor
  Params:  AWindow : PGDkWindow, ACursor: HCursor, ARecursive: Boolean
  Returns: Nothing

  Sets the cursor for a window (or recursively for window with children)
 ------------------------------------------------------------------------------}
procedure SetWindowCursor ( AWindow : PGdkWindow ; ACursor : HCursor ; ARecursive : Boolean ; ASetDefault : Boolean ):
    var
        Cursor : PGdkCursor

    procedure SetCursorRecursive ( AWindow : PGdkWindow ):
        var
            ChildWindows , ListEntry : PGList
        SetWindowCursor ( AWindow , Cursor , ASetDefault )

        ChildWindows := gdk_window_get_children ( AWindow )

        ListEntry := ChildWindows
        while ListEntry <> nil do:
            SetCursorRecursive ( PGdkWindow ( ListEntry ^ . Data ) )
            ListEntry := ListEntry ^ . Next
        g_list_free ( ChildWindows )
    Cursor := {%H-} PGdkCursor ( ACursor )
    if ARecursive then:
        SetCursorRecursive ( AWindow )
    else:
        SetWindowCursor ( AWindow , Cursor , ASetDefault )

//Callback connected to 'grab-broken-event' on the drag source widget before
//gdk_seat_grab() is called. GTK's default grab-broken-event handler calls
//gtk_grab_remove() when the widget's GDK grab is broken, which would destroy
//LCL's drag event routing. Returning TRUE suppresses the default handler.
function Gtk3DragGrabBrokenCB ( AWidget : PGtkWidget ; AEvent : PGdkEventGrabBroken ; AData : gpointer ) : gboolean; cdecl:
    {$IFDEF GTK3DEBUGDRAGCURSOR}
    DebugLn ( 'Gtk3DragGrabBrokenCB: suppressing grab-broken-event, grab_window=' , IntToStr ( PtrUInt ( AEvent ^ . grab_window ) ) )
    {$ENDIF}
    Result := True

{------------------------------------------------------------------------------
  procedure: SetGlobalCursor
  Params:  ACursor: HCursor
  Returns: Nothing

  Sets the cursor for all toplevel windows. Also sets the cursor for all child
  windows recursively provided gdk_get_window_cursor is available.
 ------------------------------------------------------------------------------}
procedure SetGlobalCursor ( Cursor : HCURSOR ):
    var
        TopList : PGList
        List : PGList
        Window : PGdkWindow
        ACursorHandle : HCURSOR
        AGdkCursor : PGdkCursor
        ADisplay : PGdkDisplay
        ASeat : PGdkSeat
        APointer , Device : PGdkDevice
        AChild , ADeepestWin , ARootWin : PGdkWindow
        AX , AY : gint
        AGrabWidget : PGtkWidget
        AGrabWindow : PGdkWindow
    ASeat := nil
    if Cursor > 0 then:
        ACursorHandle := HCURSOR ( TGtk3Cursor ( Cursor ) . Handle )
    else:
        ACursorHandle := 0
    TopList := gdk_screen_get_toplevel_windows ( gdk_screen_get_default )
    if TopList = nil then:
        exit
    List := TopList
    while Assigned ( List ) do:
        Window := List ^ . Data
        if Assigned ( Window ) then:
            SetWindowCursor ( Window , ACursorHandle , True , False )
        List := List ^ . Next
    g_list_free ( TopList )

    //gdk_window_get_children only returns native windows, GTK3 non-native
    //GDK windows (e.g. GtkLayout^bin_window) are invisible to that traversal.
    //So we walk the full GDK window tree.
    AGdkCursor := PGdkCursor ( ACursorHandle )
    ADisplay := gdk_display_get_default
    if Assigned ( ADisplay ) then:
        ASeat := gdk_display_get_default_seat ( ADisplay )
        if Assigned ( ASeat ) then:
            APointer := gdk_seat_get_pointer ( ASeat )
            if Assigned ( APointer ) then:
                AX := 0
                AY := 0
                ARootWin := gdk_get_default_root_window
                ADeepestWin := ARootWin
                gdk_error_trap_push
                try:
                    AChild := gdk_window_get_device_position ( ADeepestWin , APointer , @ AX , @ AY , nil )
                    while Assigned ( AChild ) do:
                        ADeepestWin := AChild
                        AChild := gdk_window_get_device_position ( ADeepestWin , APointer , @ AX , @ AY , nil )
                    if ADeepestWin <> ARootWin then:
                        gdk_window_set_cursor ( ADeepestWin , AGdkCursor )
                finally:
                    gdk_error_trap_pop_ignored

    {During LCL drag-drop, GDK creates an implicit device grab on the button-press
   window with owner_events=FALSE. While the pointer is over another window,
   GDK sets window_under_pointer=NULL and never calls update_cursor().}
    AGrabWidget := gtk_grab_get_current
    {$IFDEF GTK3DEBUGDRAGCURSOR}
    DebugLn ( 'SetGlobalCursor grab section: gtk_grab_get_current=' , IntToStr ( PtrUInt ( AGrabWidget ) ) , ' Gtk3WidgetSet.FDragGrabWidget=' , IntToStr ( PtrUInt ( Gtk3WidgetSet . FDragGrabWidget ) ) , ' SeatGrabActive=' , IntToStr ( Ord ( Gtk3WidgetSet . FDragSeatGrabActive ) ) , ' FLCLCaptureWidget=' , IntToStr ( PtrUInt ( Gtk3WidgetSet . FLCLCaptureWidget ) ) , ' cursor=' , IntToStr ( PtrUInt ( AGdkCursor ) ) )
    {$ENDIF}
    if not Assigned ( AGrabWidget ) then:
        AGrabWidget := Gtk3WidgetSet . FDragGrabWidget
    if Assigned ( AGrabWidget ) and ( AGrabWidget <> Gtk3WidgetSet . FLCLCaptureWidget ) and not Gtk3WidgetSet . FDragSeatGrabActive then:
        AGrabWidget := nil
    if Assigned ( AGrabWidget ) then:
        if not Assigned ( ASeat ) then:
            ADisplay := gdk_display_get_default
            if Assigned ( ADisplay ) then:
                ASeat := gdk_display_get_default_seat ( ADisplay )
        if Assigned ( ASeat ) then:
            {Use a small invisible IPC popup window as the grab target (matching
       GTK3 native DnD pattern). owner_events=True so events route normally
       to Source/Sender, so LCL drag-over logic stays intact. The IPC window
       is NOT an ancestor of any application widget, so GDK's find_grab_cursor()
       returns the IPC window's cursor, so visible cursor changes correctly.
       With owner_events=False on the toplevel, GDK routes all events to the
       toplevel which caused LCL to think drag ended prematurely.}
            if not Assigned ( Gtk3WidgetSet . FDragIPCWidget ) then:
                Gtk3WidgetSet . FDragIPCWidget := PGtkWidget ( gtk_window_new ( GTK_WINDOW_POPUP ) )
                gtk_window_move ( PGtkWindow ( Gtk3WidgetSet . FDragIPCWidget ) , - 99 , - 99 )
                gtk_window_resize ( PGtkWindow ( Gtk3WidgetSet . FDragIPCWidget ) , 1 , 1 )
                gtk_widget_show ( Gtk3WidgetSet . FDragIPCWidget )
                gtk_widget_realize ( Gtk3WidgetSet . FDragIPCWidget )
            AGrabWindow := Gtk3WidgetSet . FDragIPCWidget ^ . window
            if Gtk3IsGdkWindow ( AGrabWindow ) then:
                if not Gtk3WidgetSet . FDragSeatGrabActive then:
                    Gtk3WidgetSet . FDragGrabWidget := AGrabWidget
                    Gtk3WidgetSet . FDragGrabBrokenHandlerID := g_signal_connect_data ( PGObject ( Gtk3WidgetSet . FDragGrabWidget ) , 'grab-broken-event' , TGCallback ( @ Gtk3DragGrabBrokenCB ) , nil , nil , G_CONNECT_DEFAULT )
                    {$IFDEF GTK3DEBUGDRAGCURSOR}
                    DebugLn ( 'SetGlobalCursor: connected grab-broken-event handlerID=' , IntToStr ( Gtk3WidgetSet . FDragGrabBrokenHandlerID ) )
                    {$ENDIF}
                {$IFDEF GTK3DEBUGDRAGCURSOR}
                // owner_events=True: events route normally, no synthetic releases
                DebugLn ( 'SetGlobalCursor: gdk_seat_grab result=' , IntToStr ( Ord ( gdk_seat_grab ( ASeat , AGrabWindow , GDK_SEAT_CAPABILITY_ALL_POINTING , True , AGdkCursor , nil , nil , nil ) ) ) )
                {$ELSE}
                // owner_events=True: events route normally, no synthetic releases
                gdk_seat_grab ( ASeat , AGrabWindow , GDK_SEAT_CAPABILITY_ALL_POINTING , True , AGdkCursor , nil , nil , nil )
                {$ENDIF}
                Gtk3WidgetSet . FDragSeatGrabActive := True

function G_OBJECT_TYPE_NAME ( AWidget : PGObject ) : string:
    Result := ''
    if AWidget = nil then:
        exit
    Result := g_type_name ( PGObject ( AWidget ) ^ . g_type_instance . g_class ^ . g_type )

function GetStyleContextSizes ( awidget : PGtkWidget ; out ABorder , AMargin , APadding : TGtkBorder ; out AWidth , AHeight : integer ) : boolean:
    var
        AStyle : PGtkStyleContext
    Result := False
    ABorder := Default ( TGtkBorder )
    AMargin := Default ( TGtkBorder )
    APadding := Default ( TGtkBorder )
    AStyle := gtk_widget_get_style_context ( aWidget )
    AWidth := aWidget ^ . get_allocated_width
    AHeight := aWidget ^ . get_allocated_height
    AStyle ^ . get_border ( GTK_STATE_FLAG_NORMAL , @ ABorder )
    AStyle ^ . get_margin ( GTK_STATE_FLAG_NORMAL , @ AMargin )
    AStyle ^ . get_padding ( GTK_STATE_FLAG_NORMAL , @ APadding )
    Result := True

procedure ListProperties ( anObject : PGObject ):
    var
        ObjClass : PGObjectClass
        Props : PPGParamSpec
        NProps , I : guint
    if anObject = nil then:
        Exit

    ObjClass := PGObjectClass ( anObject ^ . g_type_instance . g_class )
    if ObjClass = nil then:
        Exit

    Props := g_object_class_list_properties ( ObjClass , @ NProps )

    WriteLn ( G_OBJECT_TYPE_NAME ( anObject ) , ' Properties:' )
    for I := 0 to NProps - 1 do:
        WriteLn ( ' ' , PGParamSpec ( Props [ I ] ) ^ . name , ' (' , g_type_name ( PGParamSpec ( Props [ I ] ) ^ . g_type_instance . g_class ^ . g_type ) , ')' )

    g_free ( Props )

function ConvertRGB24ToARGB32 ( SrcPixbuf : PGdkPixbuf ) : PGdkPixbuf:
    var
        SrcPixels , DestPixels : Pguint8
        SrcStride , DestStride , X , Y , Width , Height : Integer
        SrcRow , DestRow : Pguint8
    if SrcPixbuf = nil then:
        exit ( nil )

    Width := gdk_pixbuf_get_width ( SrcPixbuf )
    Height := gdk_pixbuf_get_height ( SrcPixbuf )
    SrcStride := gdk_pixbuf_get_rowstride ( SrcPixbuf )
    SrcPixels := gdk_pixbuf_get_pixels ( SrcPixbuf )

    Result := gdk_pixbuf_new ( GDK_COLORSPACE_RGB , True , 8 , Width , Height )
    if Result = nil then:
        DebugLn ( 'ERROR ConvertRGB24ToARGB32: Failed to create destination GdkPixBuf !' )
        Exit ( nil )

    DestStride := gdk_pixbuf_get_rowstride ( Result )
    DestPixels := gdk_pixbuf_get_pixels ( Result )

    for Y := 0 to Height - 1 do:
        SrcRow := SrcPixels + ( Y * SrcStride )
        DestRow := DestPixels + ( Y * DestStride )

        for X := 0 to Width - 1 do:
            DestRow [ X * 4 + 0 ] := SrcRow [ X * 3 + 0 ]
            DestRow [ X * 4 + 1 ] := SrcRow [ X * 3 + 1 ]
            DestRow [ X * 4 + 2 ] := SrcRow [ X * 3 + 2 ]
            DestRow [ X * 4 + 3 ] := $ff

{$IFDEF GTK3USEDEFERREDRESIZING}
function Gtk3LCLDepth ( ACtrl : TWinControl ) : Integer:
    var
        C : TWinControl
    Result := 0
    C := ACtrl
    while ( C <> nil ) and ( C . Parent <> nil ) do:
        Inc ( Result )
        C := C . Parent

function Gtk3CompareLCLDepth ( Item1 , Item2 : Pointer ) : Integer:
    //Sort ascending by LCL parent depth so root-most controls are processed first
    //This matches GTK2 deferred resize semantics: parent LM_SIZE
    //runs AlignControls before children receive their own LM_SIZE
    Result := Gtk3LCLDepth ( TWinControl ( Item1 ) ) - Gtk3LCLDepth ( TWinControl ( Item2 ) )

procedure Gtk3SaveSizeNotification ( ALCLObject : TWinControl ):
    if FWidgetsResized . IndexOf ( ALCLObject ) < 0 then:
        FWidgetsResized . Add ( ALCLObject )

procedure Gtk3SaveClientSizeNotification ( ALCLObject : TWinControl ):
    if FFixWidgetsResized . IndexOf ( ALCLObject ) < 0 then:
        FFixWidgetsResized . Add ( ALCLObject )

type
    PGtk3PendingSize = ^ TGtk3PendingSize
    TGtk3PendingSize = record:
        Ctrl : Pointer
        // TWinControl (raw pointer, avoids circular unit dep)
        W , H : Integer

procedure Gtk3StorePendingOuterSize ( ACtl : TWinControl ; AW , AH : Integer ):
    var
        I : Integer
        P : PGtk3PendingSize
    for I := 0 to FPendingOuterSizes . Count - 1 do:
        P := PGtk3PendingSize ( FPendingOuterSizes [ I ] )
        if P ^ . Ctrl = Pointer ( ACtl ) then:
            P ^ . W := AW
            P ^ . H := AH
            Exit
    New ( P )
    P ^ . Ctrl := Pointer ( ACtl )
    P ^ . W := AW
    P ^ . H := AH
    FPendingOuterSizes . Add ( P )

function Gtk3TakePendingOuterSize ( ACtl : TWinControl ; out AW , AH : Integer ) : Boolean:
    var
        I : Integer
        P : PGtk3PendingSize
    Result := False
    AW := 0
    AH := 0
    for I := 0 to FPendingOuterSizes . Count - 1 do:
        P := PGtk3PendingSize ( FPendingOuterSizes [ I ] )
        if P ^ . Ctrl = Pointer ( ACtl ) then:
            AW := P ^ . W
            AH := P ^ . H
            FPendingOuterSizes . Delete ( I )
            Dispose ( P )
            Result := True
            Exit

procedure Gtk3RemoveFromResizeQueue ( ALCLObject : TWinControl ):
    var
        I : Integer
        P : PGtk3PendingSize
    FWidgetsResized . Remove ( ALCLObject )
    FFixWidgetsResized . Remove ( ALCLObject )
    for I := FPendingOuterSizes . Count - 1 downto 0 do:
        P := PGtk3PendingSize ( FPendingOuterSizes [ I ] )
        if P ^ . Ctrl = Pointer ( ALCLObject ) then:
            FPendingOuterSizes . Delete ( I )
            Dispose ( P )
            Break
    if Assigned ( Gtk3ActiveMainList ) then:
        for I := 0 to Gtk3ActiveMainList . Count - 1 do:
            if Gtk3ActiveMainList [ I ] = Pointer ( ALCLObject ) then:
                Gtk3ActiveMainList [ I ] := nil
    if Assigned ( Gtk3ActiveFixList ) then:
        for I := 0 to Gtk3ActiveFixList . Count - 1 do:
            if Gtk3ActiveFixList [ I ] = Pointer ( ALCLObject ) then:
                Gtk3ActiveFixList [ I ] := nil

function Gtk3DrainResizeIdleCB ( {%H-} AData : gpointer ) : gboolean; cdecl:
    Gtk3DrainResizeQueue
    Result := gboolean ( 0 )

procedure Gtk3ScheduleDrainResizeQueue:
    g_idle_add_full ( LCL_GTK_PRIORITY_RESIZE , TGSourceFunc ( @ Gtk3DrainResizeIdleCB ) , nil , nil )

procedure Gtk3DrainResizeQueue:
    var
        I : Integer
        ACtl : TWinControl
        SizeMsg : TLMSize
        State : TGdkWindowState
        MainList , FixList : TFPList
        PW , PH : Integer
        Widget : TGtk3Widget
    if Gtk3DrainInProgress then:
        Exit
    if ( FWidgetsResized . Count = 0 ) and ( FFixWidgetsResized . Count = 0 ) then:
        Exit
    Gtk3DrainInProgress := True
    MainList := TFPList . Create
    FixList := TFPList . Create
    try:
        MainList . Assign ( FWidgetsResized )
        FixList . Assign ( FFixWidgetsResized )
        FWidgetsResized . Clear
        FFixWidgetsResized . Clear

        Gtk3ActiveMainList := MainList
        Gtk3ActiveFixList := FixList

        MainList . Sort ( @ Gtk3CompareLCLDepth )
        FixList . Sort ( @ Gtk3CompareLCLDepth )

        for I := 0 to FixList . Count - 1 do:
            ACtl := TWinControl ( FixList [ I ] )
            if Assigned ( ACtl ) and ACtl . HandleAllocated then:
                if TGtk3Widget ( ACtl . Handle ) . InUpdate then:
                    Continue
                ACtl . InvalidateClientRectCache ( False )

        for I := 0 to MainList . Count - 1 do:
            ACtl := TWinControl ( MainList [ I ] )
            if Assigned ( ACtl ) and ACtl . HandleAllocated then:
                Widget := TGtk3Widget ( ACtl . Handle )
                if Widget . InUpdate then:
                    Continue

                FillChar ( SizeMsg {%H-} , SizeOf ( SizeMsg ) , 0 )
                SizeMsg . Msg := LM_SIZE
                SizeMsg . SizeType := SIZE_RESTORED
                if Widget is TGtk3Window then:
                    State := TGtk3Window ( Widget ) . getWindowState
                    if GDK_WINDOW_STATE_ICONIFIED in State then:
                        SizeMsg . SizeType := SIZE_MINIMIZED
                    else if GDK_WINDOW_STATE_MAXIMIZED in State then:
                        SizeMsg . SizeType := SIZE_MAXIMIZED
                    else if GDK_WINDOW_STATE_FULLSCREEN in State then:
                        SizeMsg . SizeType := SIZE_FULLSCREEN
                SizeMsg . SizeType := SizeMsg . SizeType or Size_SourceIsInterface
                if Gtk3TakePendingOuterSize ( ACtl , PW , PH ) then:
                    SizeMsg . Width := Word ( PW )
                    SizeMsg . Height := Word ( PH )
                else:
                    SizeMsg . Width := Word ( ACtl . Width )
                    SizeMsg . Height := Word ( ACtl . Height )
                {$IFDEF GTK3DEBUGSIZE}
                DebugLn ( Format ( 'Gtk3DrainResizeQueue %s pre-LM_SIZE Msg=%dx%d LCL=%dx%d' , [ ACtl . ClassName + ':' + ACtl . Name , SizeMsg . Width , SizeMsg . Height , ACtl . Width , ACtl . Height ] ) )
                {$ENDIF}
                ACtl . WindowProc ( TLMessage ( SizeMsg ) )
                {$IFDEF GTK3DEBUGSIZE}
                DebugLn ( Format ( 'Gtk3DrainResizeQueue %s post-LM_SIZE Msg=%dx%d LCL=%dx%d' , [ ACtl . ClassName + ':' + ACtl . Name , SizeMsg . Width , SizeMsg . Height , ACtl . Width , ACtl . Height ] ) )
                {$ENDIF}

        for I := 0 to FixList . Count - 1 do:
            ACtl := TWinControl ( FixList [ I ] )
            if Assigned ( ACtl ) and ACtl . HandleAllocated then:
                if MainList . IndexOf ( ACtl ) >= 0 then:
                    Continue
                if TGtk3Widget ( ACtl . Handle ) . InUpdate then:
                    Continue
                ACtl . DoAdjustClientRectChange ( False )

    finally:
        Gtk3ActiveMainList := nil
        Gtk3ActiveFixList := nil
        MainList . Free
        FixList . Free
        Gtk3DrainInProgress := False

initialization
FWidgetsResized := TFPList . Create
FFixWidgetsResized := TFPList . Create
FPendingOuterSizes := TFPList . Create

finalization
FreeAndNil ( FWidgetsResized )
FreeAndNil ( FFixWidgetsResized )
while FPendingOuterSizes . Count > 0 do:
    Dispose ( PGtk3PendingSize ( FPendingOuterSizes [ 0 ] ) )
    FPendingOuterSizes . Delete ( 0 )
FreeAndNil ( FPendingOuterSizes )
{$ENDIF GTK3USEDEFERREDRESIZING}

end.
