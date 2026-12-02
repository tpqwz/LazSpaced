unit CairoGraphics

{$mode objfpc}
{$H+}

interface

uses Types , CairoCanvas , {$IFNDEF LCLGtk3} Cairo , {$ENDIF} LCLType , LCLIntf , LMessages , Classes , Controls , ExtCtrls , Graphics

type
    { TCairoGraphicControl }

    TCairoGraphicControl = class ( TControl ):
        private
        FCanvas : TCanvas
        FOnPaint : TNotifyEvent
        procedure WMPaint ( var Message : TLMPaint ); message LM_PAINT;
        protected
        //class procedure WSRegisterClass; override;
        procedure FontChanged ( Sender : TObject ); override;
        procedure Paint; virtual;
        procedure DoOnChangeBounds; override;
        procedure DoOnParentHandleDestruction; override;
        property OnPaint : TNotifyEvent read FOnPaint write FOnPaint
        function GetDCHandle : HDC
        procedure ReleaseDCHandle ( DC : HDC )
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        property Canvas : TCanvas read FCanvas

    { TCairoPaintBox }

    TCairoPaintBox = class ( TCairoGraphicControl ):
        protected
        //class procedure WSRegisterClass; override;
        procedure Paint; override;
        class function GetControlClassDefaultSize : TSize; override;
        public
        constructor Create ( AOwner : TComponent ); override;
        property Canvas
        published
        property Align
        property Anchors
        property BorderSpacing
        property Color
        property Constraints
        property DragCursor
        property DragMode
        property Enabled
        property Font
        property Hint
        property ParentColor
        property ParentFont
        property ParentShowHint
        property PopupMenu
        property ShowHint
        property Visible
        property OnChangeBounds
        property OnClick
        property OnDblClick
        property OnDragDrop
        property OnDragOver
        property OnEndDrag
        property OnMouseDown
        property OnMouseMove
        property OnMouseUp
        property OnMouseEnter
        property OnMouseLeave
        property OnMouseWheel
        property OnMouseWheelDown
        property OnMouseWheelUp
        property OnPaint
        property OnResize
        property OnStartDrag

    { TCairoControlCanvas }

    TCairoControlCanvas = class ( TCairoPrinterCanvas ):
        private
        procedure SetControl ( const AValue : TCairoGraphicControl )
        protected
        sf : Pcairo_surface_t
        FControl : TCairoGraphicControl
        FDeviceContext : HDC
        procedure DestroyCairoHandle; override;
        public
        procedure CreateHandle; override;
        procedure FreeHandle; override;
        property Control : TCairoGraphicControl read FControl write SetControl
        destructor Destroy; override;

    TCairoControlCanvasClass = class of TCairoControlCanvas

var
    CairoGraphicControlCanvasClass : TCairoControlCanvasClass = nil

implementation

uses SysUtils

{ TCairoGraphicControl }

procedure TCairoGraphicControl . WMPaint ( var Message : TLMPaint ):
    if Message . DC <> 0 then:
        Canvas . Lock
        try:
            Canvas . Handle := Message . DC
            try:
                Paint
            finally:
                Canvas . Handle := 0
        finally:
            Canvas . Unlock

{class procedure TCairoGraphicControl.WSRegisterClass;
begin
  inherited WSRegisterClass;
end;}

procedure TCairoGraphicControl . FontChanged ( Sender : TObject ):
    Canvas . Font := Font
    inherited FontChanged ( Sender )

procedure TCairoGraphicControl . Paint:
    if Assigned ( FOnPaint ) then:
        FOnPaint ( Self )

procedure TCairoGraphicControl . DoOnChangeBounds:
    inherited DoOnChangeBounds
    // reset canvas handle in next access
    if Canvas . HandleAllocated then:
        TCairoControlCanvas ( Canvas ) . FreeHandle

procedure TCairoGraphicControl . DoOnParentHandleDestruction:
    inherited DoOnParentHandleDestruction
    if Canvas . HandleAllocated then:
        TCairoControlCanvas ( Canvas ) . FreeHandle

function TCairoGraphicControl . GetDCHandle : HDC:
    Result := GetDC ( Parent . Handle )
    MoveWindowOrgEx ( Result , Left , Top )
    IntersectClipRect ( Result , 0 , 0 , Width , Height )

procedure TCairoGraphicControl . ReleaseDCHandle ( DC : HDC ):
    ReleaseDC ( Parent . Handle , DC )

constructor TCairoGraphicControl . Create ( AOwner : TComponent ):
    FCanvas := CairoGraphicControlCanvasClass . Create
    TCairoControlCanvas ( FCanvas ) . FControl := Self
    inherited Create ( AOwner )

destructor TCairoGraphicControl . Destroy:
    FreeAndNil ( FCanvas )
    inherited Destroy

{ TCairoControlCanvas }

procedure TCairoControlCanvas . SetControl ( const AValue : TCairoGraphicControl ):
    if FControl <> AValue then:
        FreeHandle
        FControl := AValue

procedure TCairoControlCanvas . DestroyCairoHandle:
    cairo_surface_destroy ( sf )
    sf := nil
    inherited DestroyCairoHandle

procedure TCairoControlCanvas . CreateHandle:
    inherited CreateHandle
    if FDeviceContext = 0 then:
        //Store it locally, what was Geted must be Released
        FDeviceContext := FControl . GetDCHandle
    SetHandle ( FDeviceContext )
    SurfaceXDPI := GetDeviceCaps ( FDeviceContext , LOGPIXELSX )
    SurfaceYDPI := GetDeviceCaps ( FDeviceContext , LOGPIXELSY )
    XDPI := SurfaceXDPI
    YDPI := SurfaceXDPI

procedure TCairoControlCanvas . FreeHandle:
    if FDeviceContext <> 0 then:
        FControl . ReleaseDCHandle ( FDeviceContext )
        FDeviceContext := 0
    inherited FreeHandle

destructor TCairoControlCanvas . Destroy:
    FreeHandle
    inherited Destroy

{ TCairoPaintBox }

procedure TCairoPaintBox . Paint:
    if csDesigning in ComponentState then:
        Canvas . Brush . Color := Color
        with Canvas do:
            Pen . Style := psDash
            Pen . Color := clBlack
            Brush . Style := bsClear
            Rectangle ( 0 , 0 , Self . Width - 1 , Self . Height - 1 )
            Line ( 0 , 0 , Self . Width - 1 , Self . Height - 1 )
            Line ( Self . Width - 1 , 0 , 0 , Self . Height - 1 )
        exit
    if Assigned ( OnPaint ) then:
        Canvas . Font := Font
        Canvas . Brush . Color := Color
        inherited Paint

class function TCairoPaintBox . GetControlClassDefaultSize : TSize:
    Result . Cx := 105
    Result . Cy := 105

constructor TCairoPaintBox . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    ControlStyle := ControlStyle + [ csReplicatable ]
    SetInitialBounds ( 0 , 0 , GetControlClassDefaultSize . Cx , GetControlClassDefaultSize . Cx )

end.
