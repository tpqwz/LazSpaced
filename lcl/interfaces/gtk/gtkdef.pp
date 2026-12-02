{ $Id$
                         ------------------------------ 
                         gtkdef.pp  -  Type definitions
                         ------------------------------ 
 
 @created(Wed Jan 24st WET 2001)
 @lastmod($Date$)
 @author(Marc Weustink <marc@@lazarus.dommelstein.net>)                       

 This unit contains type definitions needed in the GTK <-> LCL interface
 
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

unit GtkDef

{$mode objfpc}
{$LONGSTRINGS ON}

interface

uses {$IFDEF gtk2} glib2 , gdk2pixbuf , pango , gdk2 , gtk2 , {$ELSE} glib , gdk , gtk , gdkpixbuf , {$ENDIF} Classes , SysUtils , LCLIntf , LCLProc , LCLType , LazMemManager , DynHashArray , GraphType , GtkExtra , GtkGlobals

{$ifdef TraceGdiCalls}
const
    MaxTraces = 5
    MaxCallBacks = 11
type
    TCallBacksArray = array [ 0 .. MaxCallBacks ] of Pointer
    PCallBacksArray = ^ TCallBacksArray
    {$endif}

    // styles -------------------------------------------------------------------
type
    // without anything
    // with rc file
    // for gtk2
    // toolbar
    // button placed on toolbar
    // button placed on toolbar
    // user defined
    TLazGtkStyle = ( lgsGTK_Default , lgsDefault , lgsButton , lgsLabel , lgsWindow , lgsCheckbox , lgsRadiobutton , lgsMenu , lgsMenuBar , lgsMenuitem , lgsList , lgsVerticalScrollbar , lgsHorizontalScrollbar , lgsTooltip , lgsVerticalPaned , lgsHorizontalPaned , lgsNotebook , lgsStatusBar , lgsHScale , lgsVScale , lgsGroupBox , lgsTreeView , lgsToolBar , lgsToolButton , lgsCalendar , lgsScrolledWindow , lgsUserDefined )

const
    LazGtkStyleNames : array [ TLazGtkStyle ] of string = ( 'gtk_default' , 'default' , 'button' , 'label' , 'window' , 'checkbox' , 'radiobutton' , 'menu' , 'menubar' , 'menuitem' , 'list' , 'vertical scrollbar' , 'horizontal scrollbar' , 'tooltip' , 'vertical paned' , 'horizontal paned' , 'statusbar' , 'notebook' , 'hscale' , 'vscale' , 'groupbox' , 'treeview' , 'toolbar' , 'toolbutton' , 'calendar' , 'scrolled window' , '' )

const
    // drag target type for on drop files event invoking
    FileDragTarget : TGtkTargetEntry = ( target : 'text/uri-list' ; flags : 0 ; info : 0 ; )

type
    TGDIType = ( gdiBitmap , gdiBrush , gdiFont , gdiPen , gdiRegion , gdiPalette )
    TGDIBitmapType = ( gbBitmap , gbPixmap , gbPixbuf )

    TGtkDeviceContext = class

    {$IFDEF Gtk1}
    TGtkIntfFont = PGDKFont
    {$ELSE}
    TGtkIntfFont = PPangoLayout
    {$ENDIF}

    PGDIRGB = ^ TGDIRGB
    TGDIRGB = record:
        Red , Green , Blue : Byte

    TGDIColorFlag = ( cfColorAllocated )
    TGDIColorFlags = set of TGDIColorFlag

    TGDIColor = record:
        ColorRef : TColorRef
        //Color passed - can be a SYSCOLOR or RGB
        ColorFlags : TGDIColorFlags
        Color : TGDKColor
        //Actual GDK Color(If any) for use with GC's
        Colormap : PGDKColormap
        //Colormap GDKColor was allocated with
    PGDIColor = ^ TGDIColor

    { Create a GDIObject with NewGDIObject. Then RefCount is 1.
    Free a GDIObject with DeleteObject. This will decrease the RefCount
    and when 0 calls DisposeGDIObject. }
    PGDIObject = ^ TGDIObject
    TGDIObject = record:
        RefCount : integer
        // see ReleaseGDIObject, ReferenceGDIObject
        DCCount : integer
        // number of DeviceContexts using this GDIObject
        Shared : Boolean
        // stock or system object which skips DeleteObject calls
        Owner : TGtkDeviceContext
        {$ifdef TraceGdiCalls}
        StackAddrs : TCallBacksArray
        {$endif}
        Next : PGDIObject
        // 'Next' is used by the internal mem manager
        // pixmap with depth 1
        // normal pixmap
        // imagedata
        // the mask for images with 1 bit alpha and pixmap not supporting alpha
        case GDIType : TGDIType of gdiBitmap : ( Depth : integer ; SystemVisual : Boolean ; Visual : PGDKVisual ; Colormap : PGDKColormap ; case GDIBitmapType : TGDIBitmapType of gbBitmap : ( GDIBitmapObject : PGdkBitmap ) ; gbPixmap : ( GDIPixmapObject : record Image : PGdkPixmap ; Mask : PGdkBitmap ; end ) ; gbPixbuf : ( GDIPixbufObject : PGdkPixbuf ) ; )
        // ToDo: add bitmap mask
        gdiBrush : ( IsNullBrush : Boolean ; GDIBrushColor : TGDIColor ; GDIBrushFill : TGdkFill ; GDIBrushPixMap : PGdkPixmap ; )
        // font info is stored as well, for later query font params
        gdiFont : ( GDIFontObject : TGtkIntfFont ; LogFont : TLogFont ; UnTransfFontHeight : Integer ; )
        //GDK will bomb with a NULL Pen Hatch
        gdiPen : ( IsNullPen : Boolean ; IsExtPen : Boolean ; GDIPenColor : TGDIColor ; GDIPenWidth : DWord ; GDIPenStyle : DWord ; GDIPenDashes : Pgint8 ; GDIPenDashesCount : DWord ; UnTransfPenWidth : DWord ; )
        { ! Always without the DCOrigin
            GDIObjects can exists without DCs and so they are independent

            - When the DCOrigin is moved, the region is not moved automatically
            - Any clipping operation must be mapped, *before* applying it to the
              GDIRegionObject, and *after* reading it
          }
        gdiRegion : ( GDIRegionObject : PGdkRegion ; )
        //Is this the system palette?
        //or, Has it been added to the system palette?
        //Type of visual expected
        //Actual visual created
        //Colormap for mapping colors
        //For mapping from Index to RGB
        gdiPalette : ( SystemPalette : Boolean ; PaletteRealized : Boolean ; VisualType : TGdkVisualType ; PaletteVisual : PGDKVisual ; PaletteColormap : PGDKColormap ; RGBTable : TDynHashArray ; IndexTable : TDynHashArray ; )

    TDevContextTextMetric = record:
        lBearing : LongInt
        rBearing : LongInt
        TextMetric : TTextMetric
        IsDoubleByteChar : boolean
        IsMonoSpace : boolean

    // pen changed and needs selecting
    // pen is not a valid GDIObject
    // Drawable is a double buffer
    TDeviceContextsFlag = ( dcfPenSelected , dcfPenInvalid , dcfTextMetricsValid , dcfDoubleBuffer )
    TDeviceContextsFlags = set of TDeviceContextsFlag

    TDevContextsColorType = ( dccNone , dccCurrentBackColor , dccCurrentTextColor , dccGDIBrushColor , dccGDIPenColor )

    TDevContextSelectedColorsType = ( dcscCustom , dcscPen , dcscBrush , dcscFont )

    { TGtkDeviceContext }

    TGtkDeviceContextClass = class of TGtkDeviceContext
    TGtkDeviceContext = class:
        private
        FClipRegion : PGdiObject
        FCurrentBitmap : PGdiObject
        FCurrentBrush : PGdiObject
        FCurrentFont : PGdiObject
        FCurrentPalette : PGdiObject
        FCurrentPen : PGdiObject
        FGC : pgdkGC
        FGCValues : TGdkGCValues

        FHasTransf : Boolean
        // is any viewport/affine transformation applied?

        FDrawable : PGDKDrawable
        // either the gdk_window of the owner
        // or the gdk_bitmap/pixmap of the selected image
        // or the double buffer (OriginalDrawable will hold the original)

        FOriginalDrawable : PGDKDrawable
        // only set if dcfDoubleBuffer in DCFlags

        FWidget : PGtkWidget
        // the owner (in case of a windowDC)

        FWithChildWindows : boolean
        // this DC covers sub gdkwindows
        FOrigin : TPoint
        FSpecialOrigin : Boolean

        FFlags : TDeviceContextsFlags
        FSelectedColors : TDevContextSelectedColorsType

        FOwnedGDIObjects : array [ TGDIType ] of PGdiObject

        // viewport/affine transformations
        FMapMode : Integer
        // current viewport/window mapping mode
        FViewPortExt : TPoint
        // current viewport extent
        FViewPortOrg : TPoint
        // current viewport origin
        FWindowExt : TPoint
        // current window extent

        function GetGDIObjects ( ID : TGDIType ) : PGdiObject
        function GetOffset : TPoint
        function GetOwnedGDIObjects ( ID : TGDIType ) : PGdiObject
        procedure SetClipRegion ( const AValue : PGdiObject )
        procedure SetCurrentBitmap ( const AValue : PGdiObject )
        procedure SetCurrentBrush ( const AValue : PGdiObject )
        procedure SetCurrentFont ( const AValue : PGdiObject )
        procedure SetCurrentPalette ( const AValue : PGdiObject )
        procedure SetCurrentPen ( const AValue : PGdiObject )
        procedure ChangeGDIObject ( var GDIObject : PGdiObject ; const NewValue : PGdiObject )
        procedure SetGDIObjects ( ID : TGDIType ; const AValue : PGdiObject )
        procedure SetMapMode ( AValue : Integer )
        procedure SetOwnedGDIObjects ( ID : TGDIType ; const AValue : PGdiObject )
        procedure SetSelectedColors ( AValue : TDevContextSelectedColorsType )

        function GetGC : pgdkGC

        // winapi
        function GetROP2 : Integer
        procedure SetROP2 ( AROP : Integer )
        procedure SetViewPortExt ( const AValue : TPoint )
        procedure SetViewPortOrg ( const AValue : TPoint )
        procedure SetWindowExt ( const AValue : TPoint )
        protected
        function CreateGC : PGdkGC; virtual;
        procedure CreateFont; virtual;
        procedure CreateBrush; virtual;
        procedure CreatePen; virtual;
        // winapi
        procedure CreateBitmap; virtual;
        function SelectBitmap ( AGdiObject : PGdiObject ) : PGdiObject; virtual;
        // viewport/affine transformations
        function SelectPen ( AGdiObject : PGdiObject ) : PGdiObject; virtual;
        procedure TransfUpdateFont; virtual;
        // brushes not transformed!
        procedure TransfUpdatePen; virtual;
        public
        {$ifdef TraceGdiCalls}
        StackAddrs : TCallBacksArray
        {$endif}
        PenPos : TPoint
        CurrentTextColor : TGDIColor
        CurrentBackColor : TGDIColor
        DCTextMetric : TDevContextTextMetric
        // only valid if dcfTextMetricsValid set
        PaintRectangle : TRect
        // set during paint, BeginPaint/EndPaint
        SavedContext : TGtkDeviceContext
        // linked list of saved DCs

        constructor Create; virtual;
        procedure CreateGDIObject ( AGDIType : TGDIType )
        procedure SelectBrushProps; virtual;
        procedure SelectTextProps; virtual;
        procedure SelectPenProps; virtual;
        procedure SelectRegion
        // device handles
        procedure SetWidget ( AWidget : PGtkWidget ; AWindow : PGdkWindow ; AWithChildWindows : Boolean ; ADoubleBuffer : PGdkDrawable = nil )
        function HasGC : Boolean
        procedure ResetGCClipping
        procedure Clear
        function GetFont : PGdiObject
        function GetBrush : PGdiObject
        function GetPen : PGdiObject
        function GetBitmap : PGdiObject
        function GetFunction : TGdkFunction; virtual; abstract;
        function IsNullBrush : boolean
        function IsNullPen : boolean
        function SelectObject ( AGdiObject : PGdiObject ) : PGdiObject
        procedure SetTextMetricsValid ( AValid : Boolean )
        // temp helper, to allow flag manipulation

        // viewport/affine transformations
        procedure InvTransfPoint ( var X1 , Y1 : Integer )
        function InvTransfPointIndirect ( const P : TPoint ) : TPoint
        // point can be const
        procedure InvTransfRect ( var X1 , Y1 , X2 , Y2 : Integer )
        function InvTransfRectIndirect ( const R : TRect ) : TRect
        // rect can be const
        procedure InvTransfExtent ( var ExtX , ExtY : Integer )
        function InvTransfExtentIndirect ( const Extent : TPoint ) : TPoint
        // extent can be const
        procedure TransfAngles ( var Angle1 , Angle2 : Integer )
        procedure TransfNormalize ( var Lower , Higher : Integer )
        procedure TransfPoint ( var X1 , Y1 : Integer )
        function TransfPointIndirect ( const P : TPoint ) : TPoint
        // point can be const
        procedure TransfRect ( var X1 , Y1 , X2 , Y2 : Integer )
        function TransfRectIndirect ( const R : TRect ) : TRect
        // rect can be const
        procedure TransfExtent ( var ExtX , ExtY : Integer )
        function TransfExtentIndirect ( const Extent : TPoint ) : TPoint
        // extent can be const

        // help functions
        function CopyDataFrom ( ASource : TGtkDeviceContext ; AClearSource , AMoveGDIOwnerShip , ARestore : Boolean ) : Boolean
        function FillRect ( ARect : TRect ; ABrush : HBrush ; SkipRop : Boolean ) : Boolean

        // origins
        property Origin : TPoint read FOrigin write FOrigin
        property Offset : TPoint read GetOffset
        // drawing settings
        property CurrentBitmap : PGdiObject read FCurrentBitmap write SetCurrentBitmap
        property CurrentFont : PGdiObject read FCurrentFont write SetCurrentFont
        property CurrentPen : PGdiObject read FCurrentPen write SetCurrentPen
        property CurrentBrush : PGdiObject read FCurrentBrush write SetCurrentBrush
        property CurrentPalette : PGdiObject read FCurrentPalette write SetCurrentPalette
        property ClipRegion : PGdiObject read FClipRegion write SetClipRegion
        property GCValues : TGdkGCValues read FGCValues
        property GDIObjects [ ID : TGDIType ] : PGdiObject read GetGDIObjects write SetGDIObjects
        // viewport/window and affine transformations
        property HasTransf : Boolean read FHasTransf
        property MapMode : Integer read FMapMode write SetMapMode
        property ViewPortExt : TPoint read FViewPortExt write SetViewPortExt
        property ViewPortOrg : TPoint read FViewPortOrg write SetViewPortOrg
        property WindowExt : TPoint read FWindowExt write SetWindowExt
        // control
        property SelectedColors : TDevContextSelectedColorsType read FSelectedColors write SetSelectedColors
        property Flags : TDeviceContextsFlags read FFlags write FFlags
        property OwnedGDIObjects [ ID : TGDIType ] : PGdiObject read GetOwnedGDIObjects write SetOwnedGDIObjects
        property Drawable : PGDKDrawable read FDrawable
        property Widget : PGtkWidget read FWidget
        // the owner
        property GC : pgdkGC read GetGC write FGC
        property WithChildWindows : Boolean read FWithChildWindows
        // winapi
        property ROP2 : Integer read GetRop2 write SetRop2

    // memory system for TDeviceContext(s) ---------------------------------------------

    { TDeviceContextMemManager }

    TDeviceContextMemManager = class ( TLCLMemManager ):
        private
        FDeviceContextClass : TGtkDeviceContextClass
        protected
        procedure FreeFirstItem; override;
        public
        constructor Create ( AClass : TGtkDeviceContextClass )
        procedure DisposeDeviceContext ( ADeviceContext : TGtkDeviceContext )
        function NewDeviceContext : TGtkDeviceContext

    // Mark this widgetinfo as valid queued proc
    // see gtkwsmenus.pp: gtkWSPopupMenuDeactivate
    // during gtk deactivate
    // during gtk activate
    // erase background is disabled for widget
    // special mark for widgetinfo
    // see gtkchanged_editbox and
    // gtkchanged_editbox_backspace in gtkcallback.inc
    TWidgetInfoFlag = ( wwiNotOnParentsClientArea , wwiValidQueuedEvent , wwiDeactivating , wwiActivating , wwiNoEraseBkgnd , wwiInvalidEvent )
    TWidgetInfoFlags = set of TWidgetInfoFlag
    tGtkStateEnumRange = 0 .. 31
    tGtkStateEnum = set of tGtkStateEnumRange

    // Info needed by the API of a HWND (=Widget)
    PWidgetInfo = ^ TWidgetInfo
    TWidgetInfo = record:
        LCLObject : TObject
        // the object which created this widget
        ClientWidget : PGTKWidget
        // the widget which contains the childwidgets
        // used to be "fixed" or "core-child"
        CoreWidget : PGTKWidget
        // the widget which implements the main functionality
        // For a TListBox the GTKList is the CoreWidget
        // and the scrollbox around it is the handle
        // So in most cases handle = CoreWidget
        UpdateRect : TRect
        // used by LM_Paint, beginpaint etc
        WndProc : Integer
        // window data
        Style : Integer
        ExStyle : Integer
        EventMask : TGdkEventMask
        DoubleBuffer : PGdkPixmap
        ControlCursor : HCursor
        // current widget cursor
        DefaultCursor : HCursor
        // default widget cursor
        Flags : TWidgetInfoFlags
        ChangeLock : Integer
        // lock events
        PaintDepth : integer
        // increased/decreased by Begin/EndPaint
        DataOwner : Boolean
        // Set if the UserData should be freed when the info is freed
        UserData : Pointer
        FormBorderStyle : Integer
        // used only by forms
        {$IFDEF GTK2}
        FormWindowState : TGdkEventWindowState
        // used only by forms to stop infinite loops eg. issue #16505
        {$ENDIF}

    //TODO: remove
    PWinWidgetInfo = ^ TWidgetInfo
    TWinWidgetInfo = TWidgetInfo
    //--

const
    GdkTrue = {$IFDEF Gtk2} true {$ELSE} 1 {$ENDIF}
    GdkFalse = {$IFDEF Gtk2} false {$ELSE} 0 {$ENDIF}

    GTK_STYLE_BASE = 20
    // see GTK_STATE_NORMAL..GTK_STATE_INSENSITIVE,
    GTK_STYLE_TEXT = 21
    // see tGtkStateEnum, and see TGtkWidgetSet.SetWidgetColor

type
    TGdkPixBufBuffer = {$IFDEF Gtk2} Pguchar {$ELSE} PChar {$ENDIF}

    {$IFDEF GTK2}
const
    GDK_VOIDSYMBOL = $FFFFFF
    {$ENDIF}

    // MWE: All the IFDEFs for GTK2 annoyed me so I defined all (most) constants here
    {$IFNDEF GTK2}
    {$I gtkkeysyms.inc}
    {$ENDIF}

    // MWE:
    // Additional GDK_KEY_xxx definitions, not defined in GDK. Since GDK (on Linux)
    // simply passes the X vvalue I definde those extra here as GDKX_KEY_xxx
    // I don't know what the values are in win32 so I assume the same
    // Original source: /usr/X11R6/include/X11/XF86keysym.h

    // Keys found on some "Internet" keyboards.
const
    GDKX_KEY_Standby = $1008FF10
    GDKX_KEY_AudioLowerVolume = $1008FF11
    GDKX_KEY_AudioMute = $1008FF12
    GDKX_KEY_AudioRaiseVolume = $1008FF13
    GDKX_KEY_AudioPlay = $1008FF14
    GDKX_KEY_AudioStop = $1008FF15
    GDKX_KEY_AudioPrev = $1008FF16
    GDKX_KEY_AudioNext = $1008FF17
    GDKX_KEY_HomePage = $1008FF18
    GDKX_KEY_Mail = $1008FF19
    GDKX_KEY_Start = $1008FF1A
    GDKX_KEY_Search = $1008FF1B
    GDKX_KEY_AudioRecord = $1008FF1C

    // These are sometimes found on PDA's (e.g. Palm, PocketPC or elsewhere)
    GDKX_KEY_Calculator = $1008FF1D
    GDKX_KEY_Memo = $1008FF1E
    GDKX_KEY_ToDoList = $1008FF1F
    GDKX_KEY_Calendar = $1008FF20
    GDKX_KEY_PowerDown = $1008FF21
    GDKX_KEY_ContrastAdjust = $1008FF22
    GDKX_KEY_RockerUp = $1008FF23
    GDKX_KEY_RockerDown = $1008FF24
    GDKX_KEY_RockerEnter = $1008FF25

    // Some more "Internet" keyboard symbols
    GDKX_KEY_Back = $1008FF26
    GDKX_KEY_Forward = $1008FF27
    GDKX_KEY_Stop = $1008FF28
    GDKX_KEY_Refresh = $1008FF29
    GDKX_KEY_PowerOff = $1008FF2A
    GDKX_KEY_WakeUp = $1008FF2B
    GDKX_KEY_Eject = $1008FF2C
    GDKX_KEY_ScreenSaver = $1008FF2D
    GDKX_KEY_WWW = $1008FF2E
    GDKX_KEY_Sleep = $1008FF2F
    GDKX_KEY_Favorites = $1008FF30
    GDKX_KEY_AudioPause = $1008FF31
    GDKX_KEY_AudioMedia = $1008FF32
    GDKX_KEY_MyComputer = $1008FF33
    GDKX_KEY_VendorHome = $1008FF34
    GDKX_KEY_LightBulb = $1008FF35
    GDKX_KEY_Shop = $1008FF36
    GDKX_KEY_History = $1008FF37
    GDKX_KEY_OpenURL = $1008FF38
    GDKX_KEY_AddFavorite = $1008FF39
    GDKX_KEY_HotLinks = $1008FF3A
    GDKX_KEY_BrightnessAdjust = $1008FF3B
    GDKX_KEY_Finance = $1008FF3C
    GDKX_KEY_Community = $1008FF3D

    GDKX_KEY_Launch0 = $1008FF40
    GDKX_KEY_Launch1 = $1008FF41
    GDKX_KEY_Launch2 = $1008FF42
    GDKX_KEY_Launch3 = $1008FF43
    GDKX_KEY_Launch4 = $1008FF44
    GDKX_KEY_Launch5 = $1008FF45
    GDKX_KEY_Launch6 = $1008FF46
    GDKX_KEY_Launch7 = $1008FF47
    GDKX_KEY_Launch8 = $1008FF48
    GDKX_KEY_Launch9 = $1008FF49
    GDKX_KEY_LaunchA = $1008FF4A
    GDKX_KEY_LaunchB = $1008FF4B
    GDKX_KEY_LaunchC = $1008FF4C
    GDKX_KEY_LaunchD = $1008FF4D
    GDKX_KEY_LaunchE = $1008FF4E
    GDKX_KEY_LaunchF = $1008FF4F

function InternalNewPGDIObject : PGDIObject
procedure InternalDisposePGDIObject ( GDIObject : PGdiObject )
type
    TReferenceGDIObject = procedure ( GDIObject : PGdiObject ) of object
    TReleaseGDIObject = function ( GDIObject : PGdiObject ) : boolean of object
var
    ReleaseGDIObject : TReleaseGDIObject
    // see TGtkWidgetSet.ReleaseGDIObject
    ReferenceGDIObject : TReferenceGDIObject
    // see TGtkWidgetSet.ReferenceGDIObject

    {$IFDEF DebugLCLComponents}
var
    DebugGtkWidgets : TDebugLCLItems = nil
    DebugGdiObjects : TDebugLCLItems = nil
    DebugDeviceContexts : TDebugLCLItems = nil
    {$ENDIF}

procedure GtkDefDone

function dbgs ( g : TGDIType ) : string; overload;
function dbgs ( const r : TGDKRectangle ) : string; overload;
function dbgs ( r : PGDKRectangle ) : string; overload;
implementation

// until all code is transfered to objects, these circles are needed;
uses gtkint , gtkproc , GtkFontCache , GTKWinApiWindow , LazUtilities

{$IFOpt R+}
{$Define RangeChecksOn}
{$Endif}

{$i gtkdevicecontext.inc}

// memory system for PGDIObject(s) ---------------------------------------------
type
    TGDIObjectMemManager = class ( TLCLMemManager ):
        protected
        procedure FreeFirstItem; override;
        public
        procedure DisposeGDIObjectMem ( AGDIObject : PGDIObject )
        function NewGDIObjectMem : PGDIObject

const
    GDIObjectMemManager : TGDIObjectMemManager = nil

function InternalNewPGDIObject : PGDIObject:
    if GDIObjectMemManager = nil then:
        GDIObjectMemManager := TGDIObjectMemManager . Create
        GDIObjectMemManager . MinimumFreeCount := 1000
    Result := GDIObjectMemManager . NewGDIObjectMem
    {$IFDEF DebugLCLComponents}
    DebugGdiObjects . MarkCreated ( Result , 'NewPGDIObject' )
    {$ENDIF}

procedure InternalDisposePGDIObject ( GDIObject : PGdiObject ):
    {$IFDEF DebugLCLComponents}
    DebugGdiObjects . MarkDestroyed ( GDIObject )
    {$ENDIF}
    GDIObjectMemManager . DisposeGDIObjectMem ( GDIObject )

{ TGDIObjectMemManager }

procedure TGDIObjectMemManager . FreeFirstItem:
    var
        AGDIObject : PGDIObject
    AGDIObject := PGDIObject ( FFirstFree )
    PGDIObject ( FFirstFree ) := AGDIObject ^ . Next
    Dispose ( AGDIObject )
    //DebugLn('TGDIObjectMemManager.DisposeGDIObject A FFreedCount=',FFreedCount);
    {$R-}
    inc ( FFreedCount )
    {$IfDef RangeChecksOn}
    {$R+}
    {$Endif}

procedure TGDIObjectMemManager . DisposeGDIObjectMem ( AGDIObject : PGDIObject ):
    //DebugLn('TGDIObjectMemManager.DisposeGDIObjectMem ',DbgS(AGDIObject));
    if AGDIObject ^ . RefCount <> 0 then:
        RaiseGDBException ( '' )
    if ( FFreeCount < FMinFree ) or ( FFreeCount < ( ( FCount shr 3 ) * FMaxFreeRatio ) ) then:
        // add AGDIObject to Free list
        AGDIObject ^ . Next := PGDIObject ( FFirstFree )
        PGDIObject ( FFirstFree ) := AGDIObject
        inc ( FFreeCount )
    else:
        // free list full -> free the ANode
        Dispose ( AGDIObject )
        //DebugLn('TGDIObjectMemManager.DisposeGDIObjectMem B FFreedCount=',FFreedCount);
        {$R-}
        inc ( FFreedCount )
        {$IfDef RangeChecksOn}
        {$R+}
        {$Endif}
    dec ( FCount )

function TGDIObjectMemManager . NewGDIObjectMem : PGDIObject:
    if FFirstFree <> nil then:
        // take from free list
        Result := PGDIObject ( FFirstFree )
        PGDIObject ( FFirstFree ) := Result ^ . Next
        dec ( FFreeCount )
    else:
        // free list empty -> create new node
        New ( Result )
        // DebugLn('TGDIObjectMemManager.NewGDIObjectMem FAllocatedCount=',FAllocatedCount);
        {$R-}
        inc ( FAllocatedCount )
        {$IfDef RangeChecksOn}
        {$R+}
        {$Endif}
    FillChar ( Result ^ , SizeOf ( TGDIObject ) , 0 )
    inc ( FCount )
    //DebugLn('TGDIObjectMemManager.NewGDIObjectMem ',DbgS(Result));

{ TDeviceContextMemManager }

procedure TDeviceContextMemManager . FreeFirstItem:
    var
        ADeviceContext : TGtkDeviceContext
    ADeviceContext := TGtkDeviceContext ( FFirstFree )
    TGtkDeviceContext ( FFirstFree ) := ADeviceContext . SavedContext
    //DebugLn('TDeviceContextMemManager.FreeFirstItem FFreedCount=',FFreedCount);
    ADeviceContext . Free
    {$R-}
    inc ( FFreedCount )
    {$IfDef RangeChecksOn}
    {$R+}
    {$Endif}

constructor TDeviceContextMemManager . Create ( AClass : TGtkDeviceContextClass ):
    inherited Create
    FDeviceContextClass := AClass

procedure TDeviceContextMemManager . DisposeDeviceContext ( ADeviceContext : TGtkDeviceContext ):
    if ( FFreeCount < FMinFree ) or ( FFreeCount < ( ( FCount shr 3 ) * FMaxFreeRatio ) ) then:
        // add ADeviceContext to Free list
        ADeviceContext . SavedContext := TGtkDeviceContext ( FFirstFree )
        TGtkDeviceContext ( FFirstFree ) := ADeviceContext
        inc ( FFreeCount )
    else:
        // free list full -> free the ANode
        //DebugLn('TDeviceContextMemManager.DisposeDeviceContext FFreedCount=',FFreedCount);
        ADeviceContext . Free
        {$R-}
        inc ( FFreedCount )
        {$IfDef RangeChecksOn}
        {$R+}
        {$Endif}
    dec ( FCount )

function TDeviceContextMemManager . NewDeviceContext : TGtkDeviceContext:
    if FFirstFree <> nil then:
        // take from free list
        Result := TGtkDeviceContext ( FFirstFree )
        TGtkDeviceContext ( FFirstFree ) := Result . SavedContext
        Dec ( FFreeCount )
        Result . Clear
    else:
        // free list empty -> create new node
        Result := FDeviceContextClass . Create
        //DebugLn('TDeviceContextMemManager.NewDeviceContext FAllocatedCount=',FAllocatedCount);
        {$R-}
        inc ( FAllocatedCount )
        {$IfDef RangeChecksOn}
        {$R+}
        {$Endif}
    Inc ( FCount )

//------------------------------------------------------------------------------

procedure GtkDefInit:
    {$IFDEF DebugLCLComponents}
    DebugGtkWidgets := TDebugLCLItems . Create
    DebugGdiObjects := TDebugLCLItems . Create
    DebugDeviceContexts := TDebugLCLItems . Create
    {$ENDIF}

procedure GtkDefDone:
    GDIObjectMemManager . Free
    GDIObjectMemManager := nil
    {$IFDEF DebugLCLComponents}
    FreeAndNil ( DebugGtkWidgets )
    FreeAndNil ( DebugGdiObjects )
    FreeAndNil ( DebugDeviceContexts )
    {$ENDIF}

function dbgs ( g : TGDIType ) : string:
    case g of:
        gdiBitmap:
            Result := 'gdiBitmap'
        gdiBrush:
            Result := 'gdiBrush'
        gdiFont:
            Result := 'gdiFont'
        gdiPen:
            Result := 'gdiPen'
        gdiRegion:
            Result := 'gdiRegion'
        gdiPalette:
            Result := 'gdiPalette'
        else:
            Result := '<?? unknown gdi type ' + dbgs ( ord ( g ) ) + '>'

function dbgs ( const r : TGDKRectangle ) : string:
    Result := dbgs ( Bounds ( r . x , r . y , r . width , r . height ) )

function dbgs ( r : PGDKRectangle ) : string:
    if r = nil then:
        Result := 'nil'
    else:
        Result := dbgs ( r ^ )

initialization
GtkDefInit

finalization

end.
