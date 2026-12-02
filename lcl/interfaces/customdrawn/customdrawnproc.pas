unit customdrawnproc

{$mode objfpc}
{$H+}
{$include customdrawndefines.inc}

interface

// rtl+ftl
// LazUtils
// LazFreeType
// Custom Drawn Canvas
// LCL
uses Types , Classes , SysUtils , fpimage , fpcanvas , Math , LazFileUtils , {$ifndef CD_UseNativeText} TTTypes , LazFreeTypeIntfDrawer , LazFreeType , EasyLazFreeType , IniFiles , {$endif} IntfGraphics , lazcanvas , lazregions , customdrawndrawers , customdrawncontrols , GraphType , Controls , LCLMessageGlue , WSControls , LCLType , LCLProc , StdCtrls , ExtCtrls , Forms , Graphics , ComCtrls , LMessages , InterfaceBase , LCLIntf

type
    { TCDBaseControl }

    TCDBaseControl = class:
        private
        FProps : TStringList
        function GetProps ( AnIndex : String ) : pointer
        procedure SetProps ( AnIndex : String ; AValue : pointer )
        protected
        FWinControl : TWinControl
        public
        Children : TFPList
        // of TCDWinControl;
        // For scrolling a control
        // The initial values are x=0, y=0 After scrolling downwards (by dragging upwards)
        // it will be for example x=0, y=+27
        ScrollX , ScrollY : Integer
        LastMousePos : TPoint
        IsScrolling : Boolean
        // Counter to keep track of when we requested Invalidate
        // Some systems like X11 and Win32 will keep sending unnecessary paint messages
        // so for them we just throw the previously painted image
        InvalidateCount : Integer
        // painting objects
        ControlImage : TLazIntfImage
        ControlCanvas : TLazCanvas
        constructor Create; virtual;
        destructor Destroy; override;
        procedure IncInvalidateCount
        function AdjustCoordinatesForScrolling ( AX , AY : Integer ) : TPoint
        procedure UpdateImageAndCanvas; virtual;
        function IsControlBackgroundVisible : Boolean; virtual;
        function GetWinControl : TWinControl; virtual;
        property Props [ AnIndex : String ] : pointer read GetProps write SetProps

    { TCDWinControl }

    // WARNING: TCDWinControl and TCDForm are SIBLING classes under
    // TCDBaseControl, not parent-child. Never cast a TCDForm to a
    // TCDWinControl (or vice versa): the field layouts differ past
    // TCDBaseControl, so e.g. TCDWinControl(form.Handle).Region would
    // type-pun TCDForm.LCLForm into a region pointer, and writing through
    // .Region.Childs lands inside TComponent.FComponents of the form.
    // To branch on form-vs-non-form, test AWinControl.Parent against
    // TCustomForm at the LCL level (see TCDWSWinControl.CreateHandle for
    // the canonical pattern).
    TCDWinControl = class ( TCDBaseControl ):
        public
        Region : TLazRegionWithChilds
        WinControl : TWinControl
        CDControl : TCDControl
        CDControlInjected : Boolean
        procedure UpdateImageAndCanvas; override;
        function IsControlBackgroundVisible : Boolean; override;
        function GetWinControl : TWinControl; override;

    { TCDForm }

    // See WARNING on TCDWinControl: do not cross-cast.
    TCDForm = class ( TCDBaseControl ):
        public
        LCLForm : TCustomForm
        NativeHandle : HWND
        //
        LastMouseDownControl : TWinControl
        // Stores the control which should receive the next MouseUp
        FocusedControl : TWinControl
        // The control focused in the form
        FocusedIntfControl : TWinControl
        // The intf control focused in the form
        LayoutAutoAdjusted : Boolean
        // Indicates if the form layout was already auto-adjusted once
        { Form-level input gate. Toggled by TCDWidgetSet.EnableWindow. The
      LCL's TCustomForm.ShowModal calls Screen.DisableForms before the
      modal pump (when GetLCLCapability(lcModalWindow) = NO), which
      walks every form and EnableWindow(handle, False)s it. The
      mouse / keyboard callbacks check this flag and drop events that
      target a disabled form -- without that, modal dialogs are
      cosmetic only on customdrawn-Wayland (no compositor-side input
      blocking exists for same-process windows). }
        InputDisabled : Boolean
        // For merging invalidate requests, currently utilized in X11
        InvalidateRequestedInAnyControl : Boolean
        // painting objects which represent the composed form image, don't confuse with ControlImage/ControlCanvas
        Image : TLazIntfImage
        Canvas : TLazCanvas
        constructor Create; virtual;
        function GetFocusedControl : TWinControl
        function GetFormVirtualHeight ( AScreenHeight : Integer ) : Integer
        procedure SanityCheckScrollPos ( )
        procedure UpdateImageAndCanvas; override;
        function IsControlBackgroundVisible : Boolean; override;
        function GetWinControl : TWinControl; override;

    TCDNonNativeForm = class ( TCDForm ):
        public
        Visible : Boolean

    { TCDBitmap }

    TCDBitmap = class:
        public
        Image : TLazIntfImage
        destructor Destroy; override;

    TCDTimer = class:
        public
        NativeHandle : PtrInt
        // The X11 timer uses this to store the current time which is summed up to the next interval
        NativeGlobalReference : PtrInt
        // Utilized in Android to store the global JNI reference
        Interval : integer
        TimerFunc : TWSTimerProc

    { TCDScrollBars -- bridges the LCLIntf scrollbar API (ShowScrollBar,
    SetScrollInfo, GetScrollInfo) for non-windowed clients (TCustomGrid
    etc.) to a pair of LCL TScrollBar children of the owning control.
    Customdrawn has no native non-client area, so the scrollbars live
    as children inside the owner; the owner is expected to track its
    own client-area shrinkage (TCustomGrid does this via its FGCache).

    Scrollbar children are only materialised when ShowScrollBar(*,True)
    is first called. Range / page / pos arrive earlier (TCustomGrid
    calls SetScrollInfo before ShowScrollBar in UpdateScrollBarRange);
    we cache them here and apply them on first creation. Creating the
    child in the middle of the owner's CreateWnd would re-enter the
    grid's own scrollbar bookkeeping, so deferral is the safer order.

    Stored on the owner's TCDBaseControl as Props['cdScrollBars']. }
    TCDScrollBars = class:
        private
        FOwner : TWinControl
        FHSB : TScrollBar
        FVSB : TScrollBar
        FHParams , FVParams : TScrollInfo
        // pending values when the bar isn't yet created
        procedure HSBScroll ( Sender : TObject ; ScrollCode : TScrollCode ; var ScrollPos : Integer )
        procedure VSBScroll ( Sender : TObject ; ScrollCode : TScrollCode ; var ScrollPos : Integer )
        procedure DispatchScroll ( LMMsg : Cardinal ; ABar : TScrollBar ; ScrollCode : TScrollCode ; ScrollPos : Integer )
        function CreateBar ( Kind : TScrollBarKind ) : TScrollBar
        procedure ApplyParams ( Bar : TScrollBar ; const Info : TScrollInfo )
        public
        constructor Create ( AOwner : TWinControl )
        destructor Destroy; override;
        function GetBar ( SBStyle : Integer ) : TScrollBar
        // SB_HORZ / SB_VERT, may return nil
        procedure StoreParams ( SBStyle : Integer ; const Info : TScrollInfo )
        // updates pending + live
        procedure ReadParams ( SBStyle : Integer ; var Info : TScrollInfo )
        procedure SetVisibility ( SBStyle : Integer ; bShow : Boolean )
        // SB_HORZ / VERT / BOTH

    // Returns the TCDScrollBars helper attached to AHandle, creating it on first
    // access. AHandle must be a TCDBaseControl whose WinControl is non-nil.
function GetOrCreateScrollBars ( AHandle : HWND ) : TCDScrollBars
// Returns the helper, or nil if none was ever created. Doesn't allocate.
function FindScrollBars ( AHandle : HWND ) : TCDScrollBars

// Routines for form managing (both native and non-native)

procedure AddCDWinControlToForm ( const AForm : TCustomForm ; ACDWinControl : TCDWinControl )
function GetCDWinControlList ( const AForm : TCustomForm ) : TFPList

// Routines for non-native form managing
procedure InitNonNativeForms ( )
function GetCurrentForm ( ) : TCDNonNativeForm
function GetForm ( AIndex : Integer ) : TCDNonNativeForm
function GetFormCount ( ) : Integer
function AddNewForm ( AForm : TCustomForm ) : TCDNonNativeForm
procedure AddFormWithCDHandle ( AHandle : TCDForm )
function FindFormWithNativeHandle ( AHandle : HWND ) : TCDForm
procedure ShowForm ( ACDForm : TCDNonNativeForm )
procedure HideForm ( ACDForm : TCDNonNativeForm )
procedure BringFormToFront ( ACDForm : TCDNonNativeForm )
procedure SendFormToBack ( ACDForm : TCDNonNativeForm )
function FindTopMostVisibleForm : TCDNonNativeForm

// Routines for non-native wincontrol

procedure UpdateControlLazImageAndCanvas ( var AImage : TLazIntfImage ; var ACanvas : TLazCanvas ; AWidth , AHeight : Integer ; AFormat : TLazCanvasImageFormat ; AData : Pointer = nil ; AForceUpdate : Boolean = False ; AFreeImageOnUpdate : Boolean = True ; ADataOwner : Boolean = True )
procedure DrawFormBackground ( var AImage : TLazIntfImage ; var ACanvas : TLazCanvas ; AForm : TCustomForm )
procedure RenderChildWinControls ( var AImage : TLazIntfImage ; var ACanvas : TLazCanvas ; ACDControlsList : TFPList ; ACDForm : TCDForm )
function RenderWinControl ( var AImage : TLazIntfImage ; var ACanvas : TLazCanvas ; ACDWinControl : TCDWinControl ; ACDForm : TCDForm ) : Boolean
procedure RenderWinControlAndChildren ( var AImage : TLazIntfImage ; var ACanvas : TLazCanvas ; ACDWinControl : TCDWinControl ; ACDForm : TCDForm )
procedure RenderForm ( var AImage : TLazIntfImage ; var ACanvas : TLazCanvas ; AForm : TCustomForm )
function FindControlWhichReceivedEvent ( AForm : TCustomForm ; AControlsList : TFPList ; AX , AY : Integer ) : TWinControl
function FindControlPositionRelativeToTheForm ( ALCLControl : TWinControl ; AConsiderScrolling : Boolean = False ) : TPoint
function FormPosToControlPos ( ALCLControl : TWinControl ; AX , AY : Integer ) : TPoint

// Other routines

function DateTimeToMilliseconds ( aDateTime : TDateTime ) : Int64
function IsValidDC ( ADC : HDC ) : Boolean
function IsValidGDIObject ( AGDIObj : HGDIOBJ ) : Boolean
function IsValidBitmap ( ABitmap : HBITMAP ) : Boolean
function RemoveAccelChars ( AStr : string ) : string

// Timers list management (for platforms that need it)

procedure InitTimersList ( )
procedure AddTimer ( ATimer : TCDTimer )
function GetTimer ( AIndex : Integer ) : TCDTimer
function GetTimerCount ( ) : Integer
function GetSmallestTimerInterval ( ) : Integer
procedure RemoveTimer ( ATimer : TCDTimer )
function FindTimerWithNativeHandle ( ANativeHandle : PtrInt ) : TCDTimer

// Font choosing routines

{$ifndef CD_UseNativeText}
procedure VerifyAndCleanUpFontDirectories ( AFontDirectories : TStringList )
procedure FontsScanForTTF ( APath : string ; var AFontTable : THashedStringList )
procedure FontsScanDir ( APath : string ; var AFontPaths : TStringList ; var AFontList : THashedStringList )
{$endif}

implementation

uses customdrawnint

var
    // List with the Z-order of non-native forms, index=0 is the bottom-most form
    NonNativeForms : TFPList = nil
    lCurrentForm : TCDNonNativeForm = nil

    // List of timers
    TimersList : TFPList = nil

procedure AddCDWinControlToForm ( const AForm : TCustomForm ; ACDWinControl : TCDWinControl ):
    var
        lWindowInfo : TCDForm
    lWindowInfo := TCDForm ( AForm . Handle )
    if lWindowInfo . Children = nil then:
        lWindowInfo . Children := TFPList . Create
    lWindowInfo . Children . Add ( ACDWinControl )

function GetCDWinControlList ( const AForm : TCustomForm ) : TFPList:
    var
        lWindowInfo : TCDForm
    lWindowInfo := TCDForm ( AForm . Handle )
    if lWindowInfo . Children = nil then:
        lWindowInfo . Children := TFPList . Create
    Result := lWindowInfo . Children

procedure InitNonNativeForms ( ):
    if NonNativeForms <> nil then:
        Exit
    NonNativeForms := TFPList . Create

function GetCurrentForm ( ) : TCDNonNativeForm:
    {$IFDEF VerboseCDForms}
    DebugLn ( 'GetCurrentForm' )
    {$ENDIF}
    Result := lCurrentForm

function GetForm ( AIndex : Integer ) : TCDNonNativeForm:
    InitNonNativeForms ( )
    Result := TCDNonNativeForm ( NonNativeForms . Items [ AIndex ] )

function GetFormCount : Integer:
    InitNonNativeForms ( )
    Result := NonNativeForms . Count

function AddNewForm ( AForm : TCustomForm ) : TCDNonNativeForm:
    var
        lFormInfo : TCDNonNativeForm
    {$IFDEF VerboseCDForms}
    DebugLn ( 'AddNewForm' )
    {$ENDIF}
    lFormInfo := TCDNonNativeForm . Create
    lFormInfo . LCLForm := AForm
    AddFormWithCDHandle ( lFormInfo )
    Result := lFormInfo

procedure AddFormWithCDHandle ( AHandle : TCDForm ):
    InitNonNativeForms ( )
    NonNativeForms . Insert ( 0 , AHandle )

function FindFormWithNativeHandle ( AHandle : HWND ) : TCDForm:
    var
        lCDForm : TCDForm
        i : Integer
    Result := nil
    InitNonNativeForms ( )
    for i := 0 to NonNativeForms . Count - 1 do:
        lCDForm := TCDForm ( NonNativeForms . Items [ i ] )
        if lCDForm . NativeHandle = AHandle then:
            Result := lCDForm
            Exit

procedure ShowForm ( ACDForm : TCDNonNativeForm ):
    {$IFDEF VerboseCDForms}
    DebugLn ( Format ( 'ShowForm LCLForm=%s:%s' , [ ACDForm . LCLForm . Name , ACDForm . LCLForm . ClassName ] ) )
    {$ENDIF}
    ACDForm . Visible := True
    BringFormToFront ( ACDForm )
    lCurrentForm := ACDForm

procedure HideForm ( ACDForm : TCDNonNativeForm ):
    ACDForm . Visible := False
    // update the Current Form if required, and invalidate too
    if lCurrentForm = ACDForm then:
        lCurrentForm := FindTopMostVisibleForm ( )
        LCLIntf . InvalidateRect ( HWND ( lCurrentForm ) , nil , True )
    // Warn the LCL that the form was hidden
    LCLSendCloseQueryMsg ( ACDForm . LCLForm )

procedure BringFormToFront ( ACDForm : TCDNonNativeForm ):
    var
        lCount , lCurIndex : Integer
    InitNonNativeForms ( )
    lCount := NonNativeForms . Count
    lCurIndex := NonNativeForms . IndexOf ( ACDForm )
    {$IFDEF VerboseCDForms}
    DebugLn ( Format ( 'BringFormToFront lOldIndex=%d lNewIndex=%d' , [ lCurIndex , lCount - 1 ] ) )
    {$ENDIF}
    NonNativeForms . Move ( lCurIndex , lCount - 1 )

procedure SendFormToBack ( ACDForm : TCDNonNativeForm ):
    var
        lCurIndex : Integer
    // Hide the form
    ACDForm . Visible := False

    InitNonNativeForms ( )
    lCurIndex := NonNativeForms . IndexOf ( ACDForm )
    {$IFDEF VerboseCDForms}
    DebugLn ( Format ( 'SendFormToBack lOldIndex=%d lNewIndex=0' , [ lCurIndex ] ) )
    {$ENDIF}
    NonNativeForms . Move ( lCurIndex , 0 )

function FindTopMostVisibleForm : TCDNonNativeForm:
    var
        lCount : Integer
        lForm : TCDNonNativeForm
        i : Integer
    Result := nil
    InitNonNativeForms ( )
    // Iterate starting from Count to zero until we find a visible form
    lCount := NonNativeForms . Count

    for i := lCount - 1 downto 0 do:
        lForm := TCDNonNativeForm ( NonNativeForms . Items [ i ] )
        if lForm . Visible then:
            Result := lForm
            Break
    {$IFDEF VerboseCDForms}
    DebugLn ( Format ( 'FindTopMostVisibleForm FoundIndex=%d FoundForm=%s:%s' , [ i , Result . LCLForm . Name , Result . LCLForm . ClassName ] ) )
    {$ENDIF}

// If AForceUpdate=True then it will update even if the width and height remain the same
procedure UpdateControlLazImageAndCanvas ( var AImage : TLazIntfImage ; var ACanvas : TLazCanvas ; AWidth , AHeight : Integer ; AFormat : TLazCanvasImageFormat ; AData : Pointer = nil ; AForceUpdate : Boolean = False ; AFreeImageOnUpdate : Boolean = True ; ADataOwner : Boolean = True ):
    var
        lRawImage : TRawImage
        lPixelSize : Byte
    {$IFDEF VerboseCDLazCanvas}
    DebugLn ( Format ( ':>[UpdateControlLazImageAndCanvas] Input Image: %x Canvas: %x' , [ PtrInt ( AImage ) , PtrInt ( ACanvas ) ] ) )
    {$ENDIF}
    // Check if the image needs update
    if ( AImage = nil ) or ( AWidth <> AImage . Width ) or ( AHeight <> AImage . Height ) or AForceUpdate then:
        if ( AImage <> nil ) and AFreeImageOnUpdate then:
            AImage . Free
        // Free the canvas and create a new one if it is a dummy Canvas created for text metrics reading by GetDC(control)
        if ( ACanvas <> nil ) and ACanvas . HasNoImage then:
            ACanvas . Free
            ACanvas := nil

        lRawImage . Init
        case AFormat of:
            clfRGB16_R5G6B5:
                lRawImage . Description . Init_BPP16_R5G6B5 ( AWidth , AHeight )
            clfRGB24:
                lRawImage . Description . Init_BPP24_R8G8B8_BIO_TTB ( AWidth , AHeight )
            clfRGB24UpsideDown:
                lRawImage . Description . Init_BPP24_R8G8B8_BIO_TTB_UpsideDown ( AWidth , AHeight )
            clfBGR24:
                lRawImage . Description . Init_BPP24_B8G8R8_BIO_TTB ( AWidth , AHeight )
            clfBGRA32:
                lRawImage . Description . Init_BPP32_B8G8R8A8_BIO_TTB ( AWidth , AHeight )
            clfRGBA32:
                lRawImage . Description . Init_BPP32_R8G8B8A8_BIO_TTB ( AWidth , AHeight )
            clfARGB32:
                lRawImage . Description . Init_BPP32_A8R8G8B8_BIO_TTB ( AWidth , AHeight )

        // Now connect the pixel buffer or create one
        if AData = nil then:
            lRawImage . CreateData ( True )
        else:
            case AFormat of:
                clfRGB16_R5G6B5:
                    lPixelSize := 2
                clfRGB24 , clfRGB24UpsideDown , clfBGR24:
                    lPixelSize := 3
                clfBGRA32 , clfRGBA32 , clfARGB32:
                    lPixelSize := 4

            lRawImage . Data := AData
            lRawImage . DataSize := AWidth * lPixelSize * AHeight

        AImage := TLazIntfImage . Create ( AWidth , AHeight )
        AImage . SetRawImage ( lRawImage , ADataOwner )

        if ( ACanvas <> nil ) then:
            ACanvas . Free
        ACanvas := TLazCanvas . Create ( AImage )
        ACanvas . ImageFormat := AFormat
    {$IFDEF VerboseCDLazCanvas}
    DebugLn ( Format ( ':<[UpdateControlLazImageAndCanvas] Output Image: %x Canvas: %x' , [ PtrInt ( AImage ) , PtrInt ( ACanvas ) ] ) )
    {$ENDIF}

procedure DrawFormBackground ( var AImage : TLazIntfImage ; var ACanvas : TLazCanvas ; AForm : TCustomForm ):
    var
        lColor : TColor
    ACanvas . SaveState
    ACanvas . ResetCanvasState
    lColor := AForm . Color
    if ( lColor <> clForm ) and ( lColor <> clDefault ) then:
        lColor := ColorToRGB ( lColor )
    else:
        lColor := ColorToRGB ( clForm )
    ACanvas . Brush . FPColor := TColorToFPColor ( lColor )
    ACanvas . Pen . FPColor := TColorToFPColor ( lColor )
    ACanvas . Rectangle ( 0 , 0 , AImage . Width , AImage . Height )
    ACanvas . RestoreState ( - 1 )

// This does not render the win control itself, only it's children
// The WinControls themselves will render child TControls not descending from TWinControl
procedure RenderChildWinControls ( var AImage : TLazIntfImage ; var ACanvas : TLazCanvas ; ACDControlsList : TFPList ; ACDForm : TCDForm ):
    var
        i , lChildrenCount : Integer
        lCDWinControl : TCDWinControl
    lChildrenCount := ACDControlsList . Count
    {$ifdef VerboseCDWinControl}
    DebugLn ( Format ( '[RenderChildWinControls] ACanvas=%x ACDControlsList=%x lChildrenCount=%d' , [ PtrInt ( ACanvas ) , PtrInt ( ACDControlsList ) , lChildrenCount ] ) )
    {$endif}

    for i := 0 to lChildrenCount - 1 do:
        {$ifdef VerboseCDWinControl}
        DebugLn ( Format ( '[RenderChildWinControls] i=%d' , [ i ] ) )
        {$endif}

        lCDWinControl := TCDWinControl ( ACDControlsList . Items [ i ] )

        RenderWinControlAndChildren ( AImage , ACanvas , lCDWinControl , ACDForm )

// Renders a WinControl, but not it's children
// Returns if the control is visible and therefore if its children should be rendered
function RenderWinControl ( var AImage : TLazIntfImage ; var ACanvas : TLazCanvas ; ACDWinControl : TCDWinControl ; ACDForm : TCDForm ) : Boolean:
    var
        lWinControl , lParentControl : TWinControl
        struct : TPaintStruct
        lCanvas : TCanvas
        lControlCanvas : TLazCanvas
        lBaseWindowOrg : TPoint
        lControlStateEx : TCDControlStateEx
        lDrawControl : Boolean
        lRegion : TLazRegionWithChilds
    Result := False

    lWinControl := ACDWinControl . WinControl

    {$ifdef VerboseCDWinControl}
    DebugLn ( Format ( '[RenderWinControl] lWinControl=%x Name=%s:%s Left=%d' + ' Top=%d Width=%d Height=%d' , [ PtrInt ( lWinControl ) , lWinControl . Name , lWinControl . ClassName , lWinControl . Left , lWinControl . Top , lWinControl . Width , lWinControl . Height ] ) )
    {$endif}

    if lWinControl . Visible = False then:
        Exit

    { A zero-sized control would create a zero-dimension TLazIntfImage
    in UpdateImageAndCanvas, whose FLineStarts table is never built --
    a subsequent CanvasCopyRect then crashes in GetDataLineStart on
    the nil positions array. There's nothing meaningful to render
    here. }
    if ( lWinControl . Width <= 0 ) or ( lWinControl . Height <= 0 ) then:
        Exit

    // Disable the drawing itself, but keep the window org and region operations
    // or else clicking and other things are broken
    lDrawControl := ACDWinControl . IsControlBackgroundVisible ( )

    // Save the Canvas state
    ACanvas . SaveState
    ACanvas . ResetCanvasState

    // lBaseWindowOrg makes debugging easier
    // Iterate to find the appropriate BaseWindowOrg relative to the parent control
    lBaseWindowOrg := FindControlPositionRelativeToTheForm ( lWinControl )
    ACanvas . BaseWindowOrg := Point ( lBaseWindowOrg . X , lBaseWindowOrg . Y - ACDForm . ScrollY )
    ACanvas . WindowOrg := Point ( 0 , 0 )

    // Prepare the clippping relative to the form
    ACanvas . Clipping := True
    ACDWinControl . Region . Rect := Bounds ( lBaseWindowOrg . X , lBaseWindowOrg . Y - ACDForm . ScrollY , lWinControl . Width , lWinControl . Height )
    lRegion := TLazRegionWithChilds . Create
    lRegion . Assign ( ACDWinControl . Region )
    ACanvas . ClipRegion := lRegion

    lControlCanvas := ACanvas

    if ( ACDWinControl . InvalidateCount > 0 ) and lDrawControl then:
        ACDWinControl . UpdateImageAndCanvas ( )
        lControlCanvas := ACDWinControl . ControlCanvas
        ACDWinControl . InvalidateCount := 0

        // Special drawing for some native controls
        if ( lWinControl is TCustomPanel ) or ( lWinControl is TTabSheet ) or ( lWinControl is TCustomPage ) or ( lWinControl is TNotebook ) then:
            // Erase the background of TPanel controls, since it can draw it's own border, but fails to draw it's own background
            // and also erase the background for TTabSheet (children of TPageControl) and TCustomPage (children of TNotebook)
            lControlCanvas . SaveState
            lControlCanvas . Brush . FPColor := TColorToFPColor ( lWinControl . GetRGBColorResolvingParent ( ) )
            lControlCanvas . Pen . FPColor := lControlCanvas . Brush . FPColor
            lControlCanvas . Rectangle ( Bounds ( 0 , 0 , lWinControl . Width , lWinControl . Height ) )
            lControlCanvas . RestoreState ( - 1 )
        else if lWinControl is TCustomGroupBox then:
            lControlCanvas . SaveState
            lControlStateEx := TCDControlStateEx . Create
            try:
                lControlStateEx . Font := lWinControl . Font
                lControlStateEx . Caption := lWinControl . Caption
                lControlStateEx . ParentRGBColor := lWinControl . GetRGBColorResolvingParent ( )
                GetDefaultDrawer ( ) . DrawGroupBox ( lControlCanvas , Point ( 0 , 0 ) , Size ( lWinControl . Width , lWinControl . Height ) , [ ] , lControlStateEx )
            finally:
                lControlStateEx . Free
                lControlCanvas . RestoreState ( - 1 )

        // Send the drawing message
        {$ifdef VerboseCDWinControl}
        DebugLn ( '[RenderWinControl] before LCLSendPaintMsg' )
        {$endif}
        FillChar ( struct , SizeOf ( TPaintStruct ) , 0 )
        struct . hdc := HDC ( lControlCanvas )
        LCLSendEraseBackgroundMsg ( lWinControl , struct . hdc )
        LCLSendPaintMsg ( lWinControl , struct . hdc , @ struct )
        {$ifdef VerboseCDWinControl}
        DebugLn ( '[RenderWinControl] after LCLSendPaintMsg' )
        {$endif}

    // Here we actually blit the control to the form canvas
    if lDrawControl then:
        ACanvas . CanvasCopyRect ( ACDWinControl . ControlCanvas , 0 , 0 , 0 , 0 , lWinControl . Width , lWinControl . Height )

    // Now restore it
    ACanvas . RestoreState ( - 1 )

    Result := True

// Render a WinControl and all it's children
procedure RenderWinControlAndChildren ( var AImage : TLazIntfImage ; var ACanvas : TLazCanvas ; ACDWinControl : TCDWinControl ; ACDForm : TCDForm ):
    if not RenderWinControl ( AImage , ACanvas , ACDWinControl , ACDForm ) then:
        Exit

    // Now Draw all sub-controls
    if ACDWinControl . Children <> nil then:
        RenderChildWinControls ( AImage , ACanvas , ACDWinControl . Children , ACDForm )

// Draws a form and all of its child controls
procedure RenderForm ( var AImage : TLazIntfImage ; var ACanvas : TLazCanvas ; AForm : TCustomForm ):
    var
        struct : TPaintStruct
        lWindowHandle : TCDForm
        lFormCanvas : TLazCanvas
        lDrawControl : Boolean
    lWindowHandle := TCDForm ( AForm . Handle )

    // Disable the drawing itself, but keep the window org and region operations
    // or else clicking and other things are broken, specially in Android
    //
    // If the form is smaller then the buffer (this might happen in Android)
    // then we need to force drawing the background to erase old contents of the buffer
    //
    // Consider also if the user wants to manually disable the background drawing
    lDrawControl := lWindowHandle . IsControlBackgroundVisible ( ) or ( AForm . Height < AImage . Height )
    if Assigned ( CDWidgetset . DisableFormBackgroundDrawingProc ) then:
        if not CDWidgetset . DisableFormBackgroundDrawingProc ( AForm ) then:
            if lDrawControl then:
                DrawFormBackground ( AImage , ACanvas , AForm )
    else if lDrawControl then:
        DrawFormBackground ( AImage , ACanvas , AForm )

    // Consider the form scrolling
    // ToDo: Figure out why this "div 2" factor is necessary for drawing non-windows controls and remove this factor
    // If you remove this factor then the wincontrols are fine,
    // but graphiccontrols scroll with a different speed which is a huge problem
    ACanvas . BaseWindowOrg := Point ( 0 , - lWindowHandle . ScrollY div 2 )
    ACanvas . WindowOrg := Point ( 0 , 0 )

    lFormCanvas := ACanvas

    if lDrawControl then:
        // Send the paint message to the LCL
        {$IFDEF VerboseCDForms}
        DebugLn ( Format ( '[RenderForm] OnPaint event started context: %x' , [ struct . hdc ] ) )
        {$ENDIF}
        FillChar ( struct , SizeOf ( TPaintStruct ) , 0 )
        struct . hdc := HDC ( lFormCanvas )
        LCLSendPaintMsg ( AForm , struct . hdc , @ struct )
        {$IFDEF VerboseCDForms}
        DebugLn ( '[RenderForm] OnPaint event ended' )
        {$ENDIF}

    // Now paint all child win controls
    RenderChildWinControls ( AImage , ACanvas , GetCDWinControlList ( AForm ) , lWindowHandle )

function FindControlWhichReceivedEvent ( AForm : TCustomForm ; AControlsList : TFPList ; AX , AY : Integer ) : TWinControl:
    var
        i : Integer
        lRegionOfEvent : TLazRegionWithChilds
        lCurCDControl : TCDWinControl
        lEventPos : TPoint
        // local, already adjusted for the scrolling
    Result := AForm
    lEventPos := Point ( AX , AY )
    // Don't adjust for the scrolling because the regions are scrolled too

    // The order of this loop is important to respect the Z-order of controls
    for i := AControlsList . Count - 1 downto 0 do:
        lCurCDControl := TCDWinControl ( AControlsList . Items [ i ] )
        if lCurCDControl . Region = nil then:
            Continue
        if not lCurCDControl . WinControl . HandleObjectShouldBeVisible then:
            Continue
        lRegionOfEvent := lCurCDControl . Region . IsPointInRegion ( lEventPos . X , lEventPos . Y )
        if lRegionOfEvent <> nil then:
            if lRegionOfEvent . UserData = nil then:
                raise Exception . Create ( '[FindControlWhichReceivedEvent] Malformed tree of regions' )
            Result := TWinControl ( lRegionOfEvent . UserData )

            { Redirect to the injected CDControl only when the hit was on the
        outer control itself (not on one of its child sub-regions). For a
        click that landed on a real LCL child (e.g. a TUpDown nested
        inside an injected TCDIntfSpinEdit), the inner region's
        UserData IS the actual target -- redirecting to the parent's
        CDControl would swallow the click and lose the inner control.
        (Region-tree consistency for invisible controls is maintained
        in TCDWSWinControl.ShowHide; if a control is hidden its region
        is taken out of the parent's region tree, so IsPointInRegion
        never descends through it.) }
            if ( lCurCDControl . CDControl <> nil ) and ( lRegionOfEvent = lCurCDControl . Region ) then:
                Result := lCurCDControl . CDControl

            Exit

function FindControlPositionRelativeToTheForm ( ALCLControl : TWinControl ; AConsiderScrolling : Boolean = False ) : TPoint:
    var
        lParentControl : TWinControl
        lParentHandle : TCDBaseControl
        lScroll , lParentPos : TPoint
    lParentControl := ALCLControl . Parent
    if lParentControl = nil then:
        Exit ( Point ( 0 , 0 ) )
    // Iterate to find the appropriate BaseWindowOrg relative to the parent control
    Result := Point ( ALCLControl . Left , ALCLControl . Top )
    repeat:
        if AConsiderScrolling and lParentControl . HandleAllocated then:
            lParentHandle := TCDBaseControl ( lParentControl . Handle )
            lScroll := Point ( lParentHandle . ScrollX , lParentHandle . ScrollY )
        else:
            lScroll := Point ( 0 , 0 )

        if ( lParentControl is TCustomForm ) then:
            lParentPos := Point ( 0 , 0 )
        else:
            lParentPos := Point ( lParentControl . Left , lParentControl . Top )

        Result . X := Result . X + lParentPos . X - lScroll . X
        Result . Y := Result . Y + lParentPos . Y - lScroll . Y
        lParentControl := lParentControl . Parent
    until lParentControl = nil

function FormPosToControlPos ( ALCLControl : TWinControl ; AX , AY : Integer ) : TPoint:
    var
        lControlPos : TPoint
    lControlPos := FindControlPositionRelativeToTheForm ( ALCLControl , True )
    Result . X := AX - lControlPos . X
    Result . Y := AY - lControlPos . Y

function DateTimeToMilliseconds ( aDateTime : TDateTime ) : Int64:
    var
        TimeStamp : TTimeStamp
    {Call DateTimeToTimeStamp to convert DateTime to TimeStamp:}
    TimeStamp := DateTimeToTimeStamp ( aDateTime )
    {Multiply and add to complete the conversion:}
    Result := TimeStamp . Time

function IsValidDC ( ADC : HDC ) : Boolean:
    Result := ADC <> 0

function IsValidGDIObject ( AGDIObj : HGDIOBJ ) : Boolean:
    Result := AGDIObj <> 0

function IsValidBitmap ( ABitmap : HBITMAP ) : Boolean:
    Result := ABitmap <> 0

function RemoveAccelChars ( AStr : string ) : string:
    // ToDo convert && to & and keep it
    Result := StringReplace ( AStr , '&' , '' , [ rfReplaceAll ] )

procedure InitTimersList:
    if TimersList = nil then:
        TimersList := TFPList . Create

procedure AddTimer ( ATimer : TCDTimer ):
    InitTimersList ( )
    TimersList . Add ( ATimer )

function GetTimer ( AIndex : Integer ) : TCDTimer:
    InitTimersList ( )
    Result := TCDTimer ( TimersList . Items [ AIndex ] )

function GetTimerCount : Integer:
    InitTimersList ( )
    Result := TimersList . Count

function GetSmallestTimerInterval : Integer:
    var
        i : Integer
        lTimer : TCDTimer
    Result := High ( Integer )
    for i := 0 to GetTimerCount ( ) - 1 do:
        lTimer := GetTimer ( i )
        Result := Min ( Result , lTimer . Interval )
    if Result = High ( Integer ) then:
        Result := - 1

procedure RemoveTimer ( ATimer : TCDTimer ):
    InitTimersList ( )
    TimersList . Remove ( ATimer )

function FindTimerWithNativeHandle ( ANativeHandle : PtrInt ) : TCDTimer:
    var
        lTimer : TCDTimer
        i : Integer
    Result := nil
    InitTimersList ( )
    for i := 0 to TimersList . Count - 1 do:
        lTimer := TCDTimer ( TimersList . Items [ i ] )
        if lTimer . NativeHandle = ANativeHandle then:
            Exit ( lTimer )

{$ifndef CD_UseNativeText}
procedure VerifyAndCleanUpFontDirectories ( AFontDirectories : TStringList ):
    var
        i , j : Integer
    // Add path delimitiers to the end of all paths
    for i := 0 to AFontDirectories . Count - 1 do:
        AFontDirectories . Strings [ i ] := IncludeTrailingPathDelimiter ( AFontDirectories . Strings [ i ] )

    // remove all duplicates
    i := 0
    while i < AFontDirectories . Count do:
        j := i + 1
        while j < AFontDirectories . Count do:
            if AFontDirectories . Strings [ i ] = AFontDirectories . Strings [ j ] then:
                AFontDirectories . Delete ( j )
            else:
                Inc ( j )
        Inc ( i )

    // Now remove all directories which don't exist
    i := 0
    while i < AFontDirectories . Count do:
        if not DirectoryExistsUTF8 ( AFontDirectories . Strings [ i ] ) then:
            AFontDirectories . Delete ( i )
        else:
            Inc ( i )

    // Raise an exception if there are no font directories
    if AFontDirectories . Count = 0 then:
        raise Exception . Create ( '[VerifyAndCleanUpFontDirectories] After cleaning up no font directories were found.' )

{------------------------------------------------------------------------------
 Procedure: BackendScanForTTF - Scope=local
 Params: APath - path for a font directory
         AFontTable - Font name to Font path Hashed List

 Scan a directory for ttf fonts and updates the FontTable
------------------------------------------------------------------------------}
procedure FontsScanForTTF ( APath : string ; var AFontTable : THashedStringList ):
    var
        Rslt : TSearchRec
        AFace : TT_Face
        ErrNum : TT_Error
        SearchResult , J : Integer
        FontPath : String
        NameCount : Integer
        NameString : Pchar
        NameLen : Integer
        Platform , Encoding , Language : Integer
        NameID : Integer
        AName : String
        {$ifdef CD_Debug_TTF}
        DebugList : TstringList
        {$endif}
    SearchResult := FindFirstUTF8 ( APath + '*.ttf' , faAnyFile , Rslt )
    {$ifdef CD_Debug_TTF}
    DebugList := TStringList . Create
    {$endif}
    while SearchResult = 0 do:
        FontPath := APath + Rslt . Name

        {$ifdef CD_Debug_TTF}
        DebugLn ( Format ( '[FontsScanForTTF] font=%s' , [ FontPath ] ) )
        {$endif}

        // Work around for fonts which cause errors. See bug 21456
        if Rslt . Name = 'tunga.ttf' then:
            SearchResult := FindNextUTF8 ( Rslt )
            Continue

        ErrNum := TT_Open_Face ( FontPath , AFace )
        if ErrNum = TT_Err_Ok then:
            NameCount := TT_Get_Name_Count ( AFace )
            for J := 0 to NameCount - 1 do:
                ErrNum := TT_Get_Name_ID ( AFace , J , Platform , Encoding , Language , NameID )
                { -------------------------------------------------------------------
            NameID: 0= Copyright
                    1= Font Family (e.g. Arial, Times, Liberation )
                    2= Font Subfamily (e.g. Bold, Italic, Condensed)
                    3= Unique Font Identifier
                    4= Full Name - Human readable - the one used by the IDE
        -----------------------------------------------------------------------}
                {$ifdef CD_Debug_TTF}
                if ErrNum = TT_Err_Ok then:
                    ErrNum := TT_Get_Name_String ( AFace , J , NameString , NameLen )
                    AName := NameString
                    if NameString <> '' then:
                        //DBG
                        SetLength ( AName , NameLen )
                        DebugList . Add ( 'ID=' + IntToStr ( NameID ) + ' Path=' + FontPath + ' Name=' + AName )
                    else:
                        DebugList . Add ( 'ID=' + IntToStr ( NameID ) + ' Path=' + FontPath + ' Name=<Empty String>' )
                {$endif}
                if ( ErrNum = TT_Err_Ok ) and ( NameID = 4 ) then:
                    ErrNum := TT_Get_Name_String ( AFace , J , NameString , NameLen )
                    AName := NameString
                    // Skip empty entries
                    if NameString <> '' then:
                        SetLength ( AName , NameLen )
                        AFontTable . Add ( AName + '=' + FontPath )
        {$ifdef CD_Debug_TTF}
        DebugList . Add ( '------' )
        {$endif}
        ErrNum := TT_Close_Face ( AFace )
        SearchResult := FindNextUTF8 ( Rslt )
    FindCloseUTF8 ( Rslt )
    {$ifdef CD_Debug_TTF}
    AName := ExtractFileDir ( Apath )
    AName := ExtractFileName ( AName ) + '.txt'
    DebugList . SaveToFile ( {$ifdef UNIX} '/tmp/' + {$endif} {$ifdef Windows} 'C:\' + {$endif} AName )
    DebugList . Free
    {$endif}

{------------------------------------------------------------------------------
 Procedure: BackendScanDir - Scope=Local
 Params: APath - path for a font directory
         AFontPaths - Font path List

 Recursively scans font directories to find the ones populated only
by fonts
------------------------------------------------------------------------------}
procedure FontsScanDir ( APath : string ; var AFontPaths : TStringList ; var AFontList : THashedStringList ):
    var
        NextPath : string
        Rslt : TSearchRec
        I : Integer
        DirFound , DirEmpty : Boolean
        TmpList : THashedStringList
    DirFound := False
    DirEmpty := True
    I := FindFirstUTF8 ( APath + '*' , faAnyFile , Rslt )
    while I >= 0 do:
        if ( Rslt . Name <> '.' ) and ( Rslt . Name <> '..' ) then:
            DirEmpty := False
            if ( Rslt . Attr and faDirectory ) <> 0 then:
                NextPath := APath + Rslt . Name + PathDelim
                DirFound := true
                FontsScanDir ( NextPath , AFontPaths , AFontList )
        I := FindNextUTF8 ( Rslt )
    FindCloseUTF8 ( Rslt )
    if ( not DirFound ) and ( not DirEmpty ) then:
        AFontPaths . Add ( APath )

{$endif}

{ TCDWinControl }

procedure TCDWinControl . UpdateImageAndCanvas:
    UpdateControlLazImageAndCanvas ( ControlImage , ControlCanvas , WinControl . Width , WinControl . Height , {$ifdef CD_Support_Alpha_Controls} clfARGB32 {$else} CDWidgetset . ScreenFormat {$endif} )

function TCDWinControl . IsControlBackgroundVisible : Boolean:
    FWinControl := WinControl
    Result := inherited IsControlBackgroundVisible

function TCDWinControl . GetWinControl : TWinControl:
    Result := WinControl

{ TCDBitmap }

destructor TCDBitmap . Destroy:
    if Image <> nil then:
        Image . Free
    inherited Destroy

{ TCDBaseControl }

function TCDBaseControl . GetProps ( AnIndex : String ) : pointer:
    var
        i : Integer
    i := Fprops . IndexOf ( AnIndex )
    if i >= 0 then:
        result := Fprops . Objects [ i ]
        exit
    result := nil

function TCDBaseControl . GetWinControl : TWinControl:
    Result := FWinControl

procedure TCDBaseControl . SetProps ( AnIndex : String ; AValue : pointer ):
    var
        i : Integer
    i := Fprops . IndexOf ( AnIndex )
    if i < 0 then:
        i := FProps . Add ( AnIndex )
    Fprops . Objects [ i ] := TObject ( AValue )

constructor TCDBaseControl . Create:
    inherited Create
    FProps := TStringList . Create
    //FProps.CaseSensitive:=false; commented as in the qt widgetset
    FProps . Sorted := true
    IncInvalidateCount ( )
    // Always starts needing an invalidate

    Children := TFPList . Create

{ TCDScrollBars }

constructor TCDScrollBars . Create ( AOwner : TWinControl ):
    inherited Create
    FOwner := AOwner
    FHParams . cbSize := SizeOf ( FHParams )
    FVParams . cbSize := SizeOf ( FVParams )
    FHParams . fMask := SIF_RANGE or SIF_PAGE or SIF_POS
    FVParams . fMask := SIF_RANGE or SIF_PAGE or SIF_POS

destructor TCDScrollBars . Destroy:
    { Bars are LCL children of FOwner; freed by the owner's
    destruction. Clear these references here. }
    FHSB := nil
    FVSB := nil
    inherited Destroy

function TCDScrollBars . CreateBar ( Kind : TScrollBarKind ) : TScrollBar:
    var
        Bar : TScrollBar
    Bar := TScrollBar . Create ( FOwner )
    Bar . Visible := False
    { keep hidden until caller enables -- avoids
                                 a zero-sized control entering the form's
                                 paint pipeline before AlignControls runs }
    Bar . Kind := Kind
    if Kind = sbHorizontal then:
        Bar . Align := alBottom
        Bar . OnScroll := @ HSBScroll
    else:
        Bar . Align := alRight
        Bar . OnScroll := @ VSBScroll
    Bar . Parent := FOwner
    { handle is allocated here; ApplyParams
                                   then has the inner TCDIntfScrollBar to
                                   push SmallChange/LargeChange into. }
    if Kind = sbHorizontal then:
        ApplyParams ( Bar , FHParams )
    else:
        ApplyParams ( Bar , FVParams )
    Result := Bar

procedure TCDScrollBars . ApplyParams ( Bar : TScrollBar ; const Info : TScrollInfo ):
    var
        PageSz , SmallC , LargeC : Integer
        Inner : TCDScrollBar
    if Bar = nil then:
        Exit
    if ( Info . fMask and SIF_RANGE ) <> 0 then:
        Bar . Min := Info . nMin
        Bar . Max := Info . nMax
    if ( Info . fMask and SIF_PAGE ) <> 0 then:
        PageSz := Integer ( Info . nPage )
        if PageSz < 1 then:
            PageSz := 1
        Bar . PageSize := PageSz
        { TCustomGrid (and other clients that don't manage SmallChange /
      LargeChange explicitly) need a useful trough-click step. Native
      backends get this from the OS scrollbar; here we derive
      sensible values from the page size. The actual scroll amounts
      are determined by the host's WMVScroll handler from the SB_*
      code (TCDIntfScrollBar.HandleChangeByUser dispatches LINEUP /
      PAGEUP / etc); FLargeChange has to be distinct from the
      thumb-drag deltas so detection works. }
        LargeC := PageSz
        SmallC := PageSz div 10
        if SmallC < 1 then:
            SmallC := 1
        Bar . LargeChange := LargeC
        Bar . SmallChange := SmallC
    if ( Info . fMask and SIF_POS ) <> 0 then:
        Bar . Position := Info . nPos
    { Mirror to the inner customdrawn drawer. TCDWSScrollBar.SetParams is
    a no-op stub, so the LCL setters above don't reach the drawer; we
    have to walk to it ourselves. Without this the thumb visualisation
    and the trough hit-test ignore the host's range. }
    if Bar . HandleAllocated then:
        Inner := TCDScrollBar ( TCDWinControl ( Bar . Handle ) . CDControl )
        if Inner <> nil then:
            if ( Info . fMask and SIF_RANGE ) <> 0 then:
                Inner . Min := Bar . Min
                Inner . Max := Bar . Max
            if ( Info . fMask and SIF_PAGE ) <> 0 then:
                Inner . PageSize := Bar . PageSize
                Inner . SetIncrements ( Bar . SmallChange , Bar . LargeChange )
            if ( Info . fMask and SIF_POS ) <> 0 then:
                Inner . Position := Bar . Position

function TCDScrollBars . GetBar ( SBStyle : Integer ) : TScrollBar:
    case SBStyle of:
        SB_HORZ:
            Result := FHSB
        SB_VERT:
            Result := FVSB
        else:
            Result := nil

procedure TCDScrollBars . StoreParams ( SBStyle : Integer ; const Info : TScrollInfo ):
    procedure MergeInto ( var Dst : TScrollInfo ; const Src : TScrollInfo ):
        if ( Src . fMask and SIF_RANGE ) <> 0 then:
            Dst . nMin := Src . nMin
            Dst . nMax := Src . nMax
            Dst . fMask := Dst . fMask or SIF_RANGE
        if ( Src . fMask and SIF_PAGE ) <> 0 then:
            Dst . nPage := Src . nPage
            Dst . fMask := Dst . fMask or SIF_PAGE
        if ( Src . fMask and SIF_POS ) <> 0 then:
            Dst . nPos := Src . nPos
            Dst . fMask := Dst . fMask or SIF_POS
    case SBStyle of:
        SB_HORZ:
            MergeInto ( FHParams , Info )
            if FHSB <> nil then:
                ApplyParams ( FHSB , Info )
        SB_VERT:
            MergeInto ( FVParams , Info )
            if FVSB <> nil then:
                ApplyParams ( FVSB , Info )

procedure TCDScrollBars . ReadParams ( SBStyle : Integer ; var Info : TScrollInfo ):
    var
        Bar : TScrollBar
        Src : TScrollInfo
    Bar := GetBar ( SBStyle )
    if Bar <> nil then:
        if ( Info . fMask and SIF_RANGE ) <> 0 then:
            Info . nMin := Bar . Min
            Info . nMax := Bar . Max
        if ( Info . fMask and SIF_PAGE ) <> 0 then:
            Info . nPage := Bar . PageSize
        if ( Info . fMask and SIF_POS ) <> 0 then:
            Info . nPos := Bar . Position
        if ( Info . fMask and SIF_TRACKPOS ) <> 0 then:
            Info . nTrackPos := Bar . Position
        Exit
    case SBStyle of:
        SB_HORZ:
            Src := FHParams
        SB_VERT:
            Src := FVParams
        else:
            Exit
    if ( Info . fMask and SIF_RANGE ) <> 0 then:
        Info . nMin := Src . nMin
        Info . nMax := Src . nMax
    if ( Info . fMask and SIF_PAGE ) <> 0 then:
        Info . nPage := Src . nPage
    if ( Info . fMask and SIF_POS ) <> 0 then:
        Info . nPos := Src . nPos

procedure TCDScrollBars . SetVisibility ( SBStyle : Integer ; bShow : Boolean ):
    procedure ApplyOne ( Style : Integer ):
        var
            Existing : TScrollBar
        Existing := GetBar ( Style )
        if Existing = nil then:
            if not bShow then:
                Exit
            // hide-without-bar is a no-op
            if Style = SB_HORZ then:
                FHSB := CreateBar ( sbHorizontal )
            else:
                FVSB := CreateBar ( sbVertical )
            Existing := GetBar ( Style )
        if Existing <> nil then:
            Existing . Visible := bShow
    if SBStyle in [ SB_HORZ , SB_BOTH ] then:
        ApplyOne ( SB_HORZ )
    if SBStyle in [ SB_VERT , SB_BOTH ] then:
        ApplyOne ( SB_VERT )

procedure TCDScrollBars . DispatchScroll ( LMMsg : Cardinal ; ABar : TScrollBar ; ScrollCode : TScrollCode ; ScrollPos : Integer ):
    var
        Msg : TLMScroll
    if FOwner = nil then:
        Exit
    FillChar ( Msg , SizeOf ( Msg ) , 0 )
    Msg . Msg := LMMsg
    Msg . ScrollCode := SmallInt ( Ord ( ScrollCode ) )
    Msg . SmallPos := SmallInt ( ScrollPos )
    Msg . Pos := ScrollPos
    if ( ABar <> nil ) and ABar . HandleAllocated then:
        Msg . ScrollBar := ABar . Handle
    FOwner . Dispatch ( Msg )

procedure TCDScrollBars . HSBScroll ( Sender : TObject ; ScrollCode : TScrollCode ; var ScrollPos : Integer ):
    DispatchScroll ( LM_HSCROLL , TScrollBar ( Sender ) , ScrollCode , ScrollPos )

procedure TCDScrollBars . VSBScroll ( Sender : TObject ; ScrollCode : TScrollCode ; var ScrollPos : Integer ):
    DispatchScroll ( LM_VSCROLL , TScrollBar ( Sender ) , ScrollCode , ScrollPos )

const
    CDScrollBarsKey = 'cdScrollBars'

function FindScrollBars ( AHandle : HWND ) : TCDScrollBars:
    var
        Base : TCDBaseControl
    Result := nil
    if AHandle = 0 then:
        Exit
    Base := TCDBaseControl ( AHandle )
    Result := TCDScrollBars ( Base . Props [ CDScrollBarsKey ] )

function GetOrCreateScrollBars ( AHandle : HWND ) : TCDScrollBars:
    var
        Base : TCDBaseControl
        WC : TWinControl
    Result := nil
    if AHandle = 0 then:
        Exit
    Base := TCDBaseControl ( AHandle )
    Result := TCDScrollBars ( Base . Props [ CDScrollBarsKey ] )
    if Result <> nil then:
        Exit

    WC := Base . GetWinControl
    if WC = nil then:
        Exit

    Result := TCDScrollBars . Create ( WC )
    Base . Props [ CDScrollBarsKey ] := Result

destructor TCDBaseControl . Destroy:
    FProps . Free
    Children . Free

    // Free the Canvas and Image if required
    // Dont free for the Form because elsewhere this is taken care of
    if ControlCanvas <> nil then:
        ControlCanvas . Free
    if ControlImage <> nil then:
        ControlImage . Free

    inherited Destroy

procedure TCDBaseControl . IncInvalidateCount:
    Inc ( InvalidateCount )

function TCDBaseControl . AdjustCoordinatesForScrolling ( AX , AY : Integer ) : TPoint:
    DebugLn ( Format ( 'AX=%d AY=%d ScrollX=%d ScrollY=%d' , [ AX , AY , ScrollX , ScrollY ] ) )
    Result := Point ( AX + ScrollX , AY + ScrollY )

procedure TCDBaseControl . UpdateImageAndCanvas:

// This is utilized for optimizing the painting. If we figure out that there is
// nothing visible from a control, just give up drawing it completely
//
// What usually happens is that child controls might completely cover their
// parent controls
//
// We should watch out for alpha-blending, however
function TCDBaseControl . IsControlBackgroundVisible : Boolean:
    var
        i : Integer
        lChild : TControl
        lWinChild : TWinControl
    Result := True
    if FWinControl = nil then:
        Exit
    for i := 0 to FWinControl . ControlCount - 1 do:
        lChild := FWinControl . Controls [ i ]
        if not ( lChild is TWinControl ) then:
            Continue
        lWinChild := TWinControl ( lChild )

        // Ignore invisible controls
        if not lWinChild . Visible then:
            Continue

        // ToDo: Ignore alpha blended controls

        // Basic case: alClient, but watch out for borders!!!
        if ( lWinChild . Align = alClient ) and ( lWinChild . BorderSpacing . Around = 0 ) and ( lWinChild . BorderSpacing . Bottom = 0 ) and ( lWinChild . BorderSpacing . Left = 0 ) and ( lWinChild . BorderSpacing . Right = 0 ) and ( lWinChild . BorderSpacing . Top = 0 ) then:
            Exit ( False )

        // Another case: coordinates match
        if ( lWinChild . Left = 0 ) and ( lWinChild . Top = 0 ) and ( lWinChild . Width = FWinControl . Width ) and ( lWinChild . Height = FWinControl . Height ) then:
            Exit ( False )

{ TCDForm }

constructor TCDForm . Create:
    inherited Create
    InvalidateCount := 1

function TCDForm . GetFocusedControl : TWinControl:
    if FocusedIntfControl <> nil then:
        Result := FocusedIntfControl
    else if FocusedControl <> nil then:
        Result := FocusedControl
    else:
        Result := LCLForm

function TCDForm . GetFormVirtualHeight ( AScreenHeight : Integer ) : Integer:
    var
        i , lControlRequiredHeight : Integer
        lControl : TControl
    Result := AScreenHeight
    for i := 0 to LCLForm . ControlCount - 1 do:
        lControl := LCLForm . Controls [ i ]
        lControlRequiredHeight := lControl . Top + lControl . Height
        Result := Max ( lControlRequiredHeight , Result )

procedure TCDForm . SanityCheckScrollPos:
    ScrollY := Max ( ScrollY , 0 )
    ScrollY := Min ( ScrollY , GetFormVirtualHeight ( Image . Height ) - Image . Height )

procedure TCDForm . UpdateImageAndCanvas:
    UpdateControlLazImageAndCanvas ( ControlImage , ControlCanvas , LCLForm . ClientWIdth , LCLForm . ClientHeight , clfARGB32 )

function TCDForm . IsControlBackgroundVisible : Boolean:
    FWinControl := LCLForm
    Result := inherited IsControlBackgroundVisible

function TCDForm . GetWinControl : TWinControl:
    Result := LCLForm

end.
