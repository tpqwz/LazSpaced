{
 /***************************************************************************
                               TAGraph.pas
                               -----------
                    Component Library Standard Graph


 ***************************************************************************/

 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Authors: Luís Rodrigues, Philippe Martinole, Alexander Klenin

}
 unit TAGraph

{$MODE ObjFPC}
{$H+}
{$WARN 6058 off : Call to subroutine "$1" marked as inline is not inlined}

interface

uses Graphics , Classes , Controls , LCLType , SysUtils , TAChartAxis , TAChartAxisUtils , TAChartUtils , TADrawUtils , TAGUIConnector , TALegend , TATextElements , TATypes

type
    TChart = class

    TChartDrawLegendEvent = procedure ( ASender : TChart ; ADrawer : IChartDrawer ; ALegendItems : TChartLegendItems ; ALegendItemSize : TPoint ; const ALegendRect : TRect ; AColCount , ARowCount : Integer ) of object

    { TBasicChartSeries }

    TBasicChartSeries = class ( TIndexedComponent ):
        protected
        FActive : Boolean
        FChart : TChart
        FDepth : TChartDistance
        FDragOrigin : TPoint
        FShadow : TChartShadow
        FTransparency : TChartTransparency
        FZPosition : TChartDistance
        FSpecialPointPos : Boolean

        procedure AfterAdd; virtual; abstract;
        procedure AfterDraw; virtual;
        procedure BeforeDraw; virtual;
        procedure GetLegendItemsBasic ( AItems : TChartLegendItems ); virtual; abstract;
        function GetShowInLegend : Boolean; virtual; abstract;
        function RequestValidChartScaling : Boolean; virtual;
        procedure SetActive ( AValue : Boolean ); virtual; abstract;
        procedure SetDepth ( AValue : TChartDistance ); virtual; abstract;
        procedure SetShadow ( AValue : TChartShadow ); virtual; abstract;
        procedure SetShowInLegend ( AValue : Boolean ); virtual; abstract;
        procedure SetTransparency ( AValue : TChartTransparency ); virtual; abstract;
        procedure SetZPosition ( AValue : TChartDistance ); virtual; abstract;
        procedure UpdateMargins ( ADrawer : IChartDrawer ; var AMargins : TRect ); virtual;
        procedure VisitSources ( AVisitor : TChartOnSourceVisitor ; AAxis : TChartAxis ; var AData ); virtual;
        public
        function AxisToGraphX ( AX : Double ) : Double; virtual;
        function AxisToGraphY ( AY : Double ) : Double; virtual;
        function GraphToAxisX ( AX : Double ) : Double; virtual;
        function GraphToAxisY ( AY : Double ) : Double; virtual;
        public
        procedure Assign ( Source : TPersistent ); override;
        destructor Destroy; override;
        public
        procedure ClipRectChanged; virtual;
        procedure Draw ( ADrawer : IChartDrawer ); virtual; abstract;
        function GetAxisBounds ( AAxis : TChartAxis ; out AMin , AMax : Double ) : boolean; virtual; abstract;
        function GetGraphBounds : TDoubleRect; virtual; abstract;
        function IsEmpty : Boolean; virtual; abstract;
        procedure MovePoint ( var AIndex : Integer ; const ANewPos : TPoint ); overload; inline;
        procedure MovePoint ( var AIndex : Integer ; const ANewPos : TDoublePoint ); overload; virtual;
        procedure MovePointEx ( var AIndex : Integer ; AXIndex , AYIndex : Integer ; const ANewPos : TDoublePoint ); virtual;
        procedure UpdateBiDiMode; virtual;
        property Active : Boolean read FActive write SetActive default true
        property Depth : TChartDistance read FDepth write SetDepth default 0
        property DragOrigin : TPoint read FDragOrigin write FDragOrigin
        property ParentChart : TChart read FChart
        property Shadow : TChartShadow read FShadow write SetShadow
        property SpecialPointPos : Boolean read FSpecialPointPos
        property Transparency : TChartTransparency read FTransparency write SetTransparency default 0
        property ZPosition : TChartDistance read FZPosition write SetZPosition default 0

    TSeriesClass = class of TBasicChartSeries

    { TBasicСhartTool }

    TBasicChartTool = class ( TIndexedComponent ):
        strict protected
        FChart : TChart
        FStartMousePos : TPoint

        procedure Activate; virtual;
        procedure Deactivate; virtual;
        function PopupMenuConflict : Boolean; virtual;
        public
        property Chart : TChart read FChart

    TChartToolEventId = ( evidKeyDown , evidKeyUp , evidMouseDown , evidMouseMove , evidMouseUp , evidMouseWheelDown , evidMouseWheelUp )

    { TBasicChartToolset }

    TBasicChartToolset = class ( TComponent ):
        public
        function Dispatch ( AChart : TChart ; AEventId : TChartToolEventId ; AShift : TShiftState ; APoint : TPoint ) : Boolean; virtual; abstract; overload;
        procedure Draw ( AChart : TChart ; ADrawer : IChartDrawer ); virtual; abstract;

    TBasicChartSeriesEnumerator = class ( TFPListEnumerator ):
        public
        function GetCurrent : TBasicChartSeries
        property Current : TBasicChartSeries read GetCurrent

    { TChartSeriesList }

    TChartSeriesList = class ( TPersistent ):
        private
        FList : TIndexedComponentList
        function GetItem ( AIndex : Integer ) : TBasicChartSeries
        public
        constructor Create
        destructor Destroy; override;
        public
        procedure Clear
        function Count : Integer
        function GetEnumerator : TBasicChartSeriesEnumerator
        procedure UpdateBiDiMode
        public
        property Items [ AIndex : Integer ] : TBasicChartSeries read GetItem
        default
        property List : TIndexedComponentList read FList

    TChartAfterCustomDrawEvent = procedure ( ASender : TChart ; ADrawer : IChartDrawer ; const ARect : TRect ) of object
    TChartBeforeCustomDrawEvent = procedure ( ASender : TChart ; ADrawer : IChartDrawer ; const ARect : TRect ; var ADoDefaultDrawing : Boolean ) of object

    TChartAfterDrawEvent = procedure ( ASender : TChart ; ACanvas : TCanvas ; const ARect : TRect ) of object
    TChartBeforeDrawEvent = procedure ( ASender : TChart ; ACanvas : TCanvas ; const ARect : TRect ; var ADoDefaultDrawing : Boolean ) of object
    TChartEvent = procedure ( ASender : TChart ) of object
    TChartPaintEvent = procedure ( ASender : TChart ; const ARect : TRect ; var ADoDefaultDrawing : Boolean ) of object
    TChartDrawEvent = procedure ( ASender : TChart ; ADrawer : IChartDrawer ) of object
    TChartExtentValidateEvent = procedure ( ASender : TChart ; var ALogicalExtent : TDoubleRect ; var AllowChange : Boolean ) of object

    TChartRenderingParams = record:
        FClipRect : TRect
        FIsZoomed : Boolean
        FLogicalExtent , FPrevLogicalExtent : TDoubleRect
        FScale , FOffset : TDoublePoint

    { TChart }

    TChart = class ( TCustomChart , ICoordTransformer ):
        strict private
        // Property fields
        FAllowZoom : Boolean
        FAllowPanning : Boolean
        FAntialiasingMode : TChartAntialiasingMode
        FAxisList : TChartAxisList
        FAxisVisible : Boolean
        FBackColor : TColor
        FConnectorData : TChartGUIConnectorData
        FDepth : TChartDistance
        FDefaultGUIConnector : TChartGUIConnector
        FExpandPercentage : Integer
        FExtent : TChartExtent
        FExtentSizeLimit : TChartExtent
        FFoot : TChartTitle
        FFrame : TChartPen
        FGUIConnector : TChartGUIConnector
        FGUIConnectorListener : TListener
        FLegend : TChartLegend
        FLogicalExtent : TDoubleRect
        FMargins : TChartMargins
        FMarginsExternal : TChartMargins
        FMinDataSpace : Integer
        FOnAfterCustomDrawBackground : TChartAfterCustomDrawEvent
        FOnAfterCustomDrawBackWall : TChartAfterCustomDrawEvent
        FOnAfterDraw : TChartDrawEvent
        FOnAfterDrawBackground : TChartAfterDrawEvent
        FOnAfterDrawBackWall : TChartAfterDrawEvent
        FOnBeforeCustomDrawBackground : TChartBeforeCustomDrawEvent
        FOnBeforeCustomDrawBackWall : TChartBeforeCustomDrawEvent
        FOnBeforeDrawBackground : TChartBeforeDrawEvent
        FOnBeforeDrawBackWall : TChartBeforeDrawEvent
        FOnChartPaint : TChartPaintEvent
        FOnDrawLegend : TChartDrawLegendEvent
        FProportional : Boolean
        FSeries : TChartSeriesList
        FSetLogicalExtentCounter : Integer
        FTitle : TChartTitle
        FToolset : TBasicChartToolset

        function ClipRectWithoutFrame ( AZPosition : TChartDistance ) : TRect
        function EffectiveGUIConnector : TChartGUIConnector; inline;
        private
        FActiveToolIndex : Integer
        FAutoFocus : Boolean
        FBroadcaster : TBroadcaster
        FClipRectBroadcaster : TBroadcaster
        FBuiltinToolset : TBasicChartToolset
        FClipRect : TRect
        FCurrentExtent : TDoubleRect
        FDisableRedrawingCounter : Integer
        FExtentBroadcaster : TBroadcaster
        FFullExtentBroadcaster : TBroadcaster
        FIsZoomed : Boolean
        FOffset : TDoublePoint
        // Coordinates transformation
        FOffsetInt : TPoint
        // Coordinates transformation
        FOnAfterPaint : TChartEvent
        FOnExtentChanged : TChartEvent
        FOnExtentChanging : TChartEvent
        FOnExtentValidate : TChartExtentValidateEvent
        FOnFullExtentChanged : TChartEvent
        FBufferedFullExtent : TDoubleRect
        FPrevFullExtent : TDoubleRect
        FPrevLogicalExtent : TDoubleRect
        FScale : TDoublePoint
        // Coordinates transformation
        FScalingValid : Boolean
        FMultiPassScalingNeeded : Boolean
        FOldClipRect : TRect
        FSavedClipRect : TRect
        FClipRectLock : Integer

        procedure CalculateTransformationCoeffs ( const AMargin , AChartMargins : TRect ; const AMinDataSpace : Integer )
        procedure FindComponentClass ( AReader : TReader ; const AClassName : String ; var AClass : TComponentClass )
        function FullExtentBroadcastActive : Boolean
        function GetChartHeight : Integer
        function GetChartWidth : Integer
        function GetHorAxis : TChartAxis
        function GetMargins ( ADrawer : IChartDrawer ) : TRect
        function GetRenderingParams : TChartRenderingParams
        function GetSeriesCount : Integer
        function GetToolset : TBasicChartToolset
        function GetVertAxis : TChartAxis
        procedure SetAntialiasingMode ( AValue : TChartAntialiasingMode )
        procedure SetAxisList ( AValue : TChartAxisList )
        procedure SetAxisVisible ( Value : Boolean )
        procedure SetBackColor ( AValue : TColor )
        procedure SetDepth ( AValue : TChartDistance )
        procedure SetExpandPercentage ( AValue : Integer )
        procedure SetExtent ( AValue : TChartExtent )
        procedure SetExtentSizeLimit ( AValue : TChartExtent )
        procedure SetFoot ( Value : TChartTitle )
        procedure SetFrame ( Value : TChartPen )
        procedure SetGUIConnector ( AValue : TChartGUIConnector )
        procedure SetLegend ( Value : TChartLegend )
        procedure SetLogicalExtent ( AValue : TDoubleRect )
        procedure SetMargins ( AValue : TChartMargins )
        procedure SetMarginsExternal ( AValue : TChartMargins )
        procedure SetMinDataSpace ( const AValue : Integer )
        procedure SetOnAfterCustomDrawBackground ( AValue : TChartAfterCustomDrawEvent )
        procedure SetOnAfterCustomDrawBackWall ( AValue : TChartAfterCustomDrawEvent )
        procedure SetOnAfterDraw ( AValue : TChartDrawEvent )
        procedure SetOnAfterDrawBackground ( AValue : TChartAfterDrawEvent )
        procedure SetOnAfterDrawBackWall ( AValue : TChartAfterDrawEvent )
        procedure SetOnBeforeCustomDrawBackground ( AValue : TChartBeforeCustomDrawEvent )
        procedure SetOnBeforeCustomDrawBackWall ( AValue : TChartBeforeCustomDrawEvent )
        procedure SetOnBeforeDrawBackground ( AValue : TChartBeforeDrawEvent )
        procedure SetOnBeforeDrawBackWall ( AValue : TChartBeforeDrawEvent )
        procedure SetOnChartPaint ( AValue : TChartPaintEvent )
        procedure SetOnDrawLegend ( AValue : TChartDrawLegendEvent )
        procedure SetProportional ( AValue : Boolean )
        procedure SetRenderingParams ( AValue : TChartRenderingParams )
        procedure SetTitle ( Value : TChartTitle )
        procedure SetToolset ( AValue : TBasicChartToolset )
        procedure VisitSources ( AVisitor : TChartOnSourceVisitor ; AAxis : TChartAxis ; var AData )
        protected
        FDisablePopupMenu : Boolean
        procedure DoContextPopup ( MousePos : TPoint ; var Handled : Boolean ); override;
        function DoMouseWheel ( AShift : TShiftState ; AWheelDelta : Integer ; AMousePos : TPoint ) : Boolean; override;
        procedure MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ); override;
        procedure MouseMove ( Shift : TShiftState ; X , Y : Integer ); override;
        procedure MouseUp ( AButton : TMouseButton ; AShift : TShiftState ; AX , AY : Integer ); override;
        protected
        function GetAxisBounds ( AAxis : TChartAxis ) : TDoubleInterval
        function GetAxisByAlign ( AAlign : TChartAxisAlignment ) : TChartAxis
        procedure SetAxisByAlign ( AAlign : TChartAxisAlignment ; AValue : TChartAxis ); inline;
        protected
        procedure Clear ( ADrawer : IChartDrawer ; const ARect : TRect )
        procedure DisplaySeries ( ADrawer : IChartDrawer )
        procedure DrawBackWall ( ADrawer : IChartDrawer )
        procedure KeyDownAfterInterface ( var AKey : Word ; AShift : TShiftState ); override;
        procedure KeyUpAfterInterface ( var AKey : Word ; AShift : TShiftState ); override;
        {$IFDEF LCLGtk2}
        procedure DoOnResize; override; {$ENDIF}
        procedure Notification ( AComponent : TComponent ; AOperation : TOperation ); override;
        procedure PrepareAxis ( ADrawer : IChartDrawer )
        function PrepareLegend ( ADrawer : IChartDrawer ; var AClipRect : TRect ) : TChartLegendDrawingData
        procedure RequestMultiPassScaling; inline;
        procedure SetBiDiMode ( AValue : TBiDiMode ); override;
        procedure SetName ( const AValue : TComponentName ); override;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure EraseBackground ( DC : HDC ); override;
        procedure GetChildren ( AProc : TGetChildProc ; ARoot : TComponent ); override;
        procedure Paint; override;
        procedure SetChildOrder ( Child : TComponent ; Order : Integer ); override;
        public
        // Helpers for series drawing
        procedure DrawLineHoriz ( ADrawer : IChartDrawer ; AY : Integer )
        procedure DrawLineVert ( ADrawer : IChartDrawer ; AX : Integer )
        function IsPointInViewPort ( const AP : TDoublePoint ) : Boolean

        public
        procedure AddSeries ( ASeries : TBasicChartSeries )
        procedure ClearSeries
        function Clone : TChart; overload;
        function Clone ( ANewOwner , ANewParent : TComponent ) : TChart; overload;
        procedure CopyToClipboard ( AClass : TRasterImageClass )
        procedure CopyToClipboardBitmap
        procedure DeleteSeries ( ASeries : TBasicChartSeries )
        procedure DisableRedrawing
        procedure Draw ( ADrawer : IChartDrawer ; const ARect : TRect )
        procedure DrawLegendOn ( ACanvas : TCanvas ; var ARect : TRect )
        procedure EnableRedrawing
        procedure GetAllSeriesAxisLimits ( AAxis : TChartAxis ; out AMin , AMax : Double )
        function GetFullExtent : TDoubleRect
        function GetLegendItems ( AIncludeHidden : Boolean = false ) : TChartLegendItems
        procedure InvalidateClipRect
        procedure Notify ( ACommand : Integer ; AParam1 , AParam2 : Pointer ; var AData ); override;
        procedure PaintOnAuxCanvas ( ACanvas : TCanvas ; ARect : TRect )
        procedure PaintOnCanvas ( ACanvas : TCanvas ; ARect : TRect )
        procedure Prepare
        procedure RemoveSeries ( ASeries : TBasicChartSeries ); inline;
        procedure SaveToBitmapFile ( const AFileName : String ); inline;
        procedure SaveToFile ( AClass : TRasterImageClass ; AFileName : String )
        function SaveToImage ( AClass : TRasterImageClass ) : TRasterImage
        procedure StyleChanged ( Sender : TObject ); override;
        function UsesBuiltinToolset : Boolean
        procedure ZoomFull ( AImmediateRecalc : Boolean = false ); override;
        property Drawer : IChartDrawer read FConnectorData . FDrawer

        public
        // Coordinate conversion
        function GraphToImage ( const AGraphPoint : TDoublePoint ) : TPoint
        function ImageToGraph ( const APoint : TPoint ) : TDoublePoint
        function XGraphToImage ( AX : Double ) : Integer; inline;
        function XImageToGraph ( AX : Integer ) : Double; inline;
        function YGraphToImage ( AY : Double ) : Integer; inline;
        function YImageToGraph ( AY : Integer ) : Double; inline;
        property ScalingValid : Boolean read FScalingValid

        public
        procedure LockClipRect
        procedure UnlockClipRect

        public
        property ActiveToolIndex : Integer read FActiveToolIndex
        property Broadcaster : TBroadcaster read FBroadcaster
        property ChartHeight : Integer read GetChartHeight
        property ChartWidth : Integer read GetChartWidth
        property ClipRect : TRect read FClipRect
        property ClipRectBroadcaster : TBroadcaster read FClipRectBroadcaster
        property CurrentExtent : TDoubleRect read FCurrentExtent
        property ExtentBroadcaster : TBroadcaster read FExtentBroadcaster
        property FullExtentBroadcaster : TBroadcaster read FFullExtentBroadcaster
        property HorAxis : TChartAxis read GetHorAxis
        property IsZoomed : Boolean read FIsZoomed
        property LogicalExtent : TDoubleRect read FLogicalExtent write SetLogicalExtent
        property MinDataSpace : Integer read FMinDataSpace write SetMinDataSpace
        // default DEF_MIN_DATA_SPACE;
        property OnChartPaint : TChartPaintEvent read FOnChartPaint write SetOnChartPaint
        experimental
        property PrevLogicalExtent : TDoubleRect read FPrevLogicalExtent
        property RenderingParams : TChartRenderingParams read GetRenderingParams write SetRenderingParams
        property SeriesCount : Integer read GetSeriesCount
        property VertAxis : TChartAxis read GetVertAxis
        property XGraphMax : Double read FCurrentExtent . b . X
        property XGraphMin : Double read FCurrentExtent . a . X
        property YGraphMax : Double read FCurrentExtent . b . Y
        property YGraphMin : Double read FCurrentExtent . a . Y

        published
        property AutoFocus : Boolean read FAutoFocus write FAutoFocus default false
        property AllowPanning : Boolean read FAllowPanning write FAllowPanning default true
        property AllowZoom : Boolean read FAllowZoom write FAllowZoom default true
        property AntialiasingMode : TChartAntialiasingMode read FAntialiasingMode write SetAntialiasingMode default amDontCare
        property AxisList : TChartAxisList read FAxisList write SetAxisList
        property AxisVisible : Boolean read FAxisVisible write SetAxisVisible default true
        property BackColor : TColor read FBackColor write SetBackColor default clWindow
        property BottomAxis : TChartAxis index calBottom read GetAxisByAlign write SetAxisByAlign stored false
        property Depth : TChartDistance read FDepth write SetDepth default 0
        property ExpandPercentage : Integer read FExpandPercentage write SetExpandPercentage default 0
        property Extent : TChartExtent read FExtent write SetExtent
        property ExtentSizeLimit : TChartExtent read FExtentSizeLimit write SetExtentSizeLimit
        property Foot : TChartTitle read FFoot write SetFoot
        property Frame : TChartPen read FFrame write SetFrame
        property GUIConnector : TChartGUIConnector read FGUIConnector write SetGUIConnector
        property LeftAxis : TChartAxis index calLeft read GetAxisByAlign write SetAxisByAlign stored false
        property Legend : TChartLegend read FLegend write SetLegend
        property Margins : TChartMargins read FMargins write SetMargins
        property MarginsExternal : TChartMargins read FMarginsExternal write SetMarginsExternal
        property Proportional : Boolean read FProportional write SetProportional default false
        property Series : TChartSeriesList read FSeries
        property Title : TChartTitle read FTitle write SetTitle
        property Toolset : TBasicChartToolset read FToolset write SetToolset

        published
        property OnAfterCustomDrawBackground : TChartAfterCustomDrawEvent read FOnAfterCustomDrawBackground write SetOnAfterCustomDrawBackground
        property OnAfterCustomDrawBackWall : TChartAfterCustomDrawEvent read FOnAfterCustomDrawBackWall write SetOnAfterCustomDrawBackWall
        property OnAfterDraw : TChartDrawEvent read FOnAfterDraw write SetOnAfterDraw
        property OnAfterDrawBackground : TChartAfterDrawEvent read FOnAfterDrawBackground write SetOnAfterDrawBackground
        deprecated 'Use OnAfterCustomDrawBackground instead'
        property OnAfterDrawBackWall : TChartAfterDrawEvent read FOnAfterDrawBackWall write SetOnAfterDrawBackWall
        deprecated 'Use OnAfterCustomDrawBackWall instead'
        property OnAfterPaint : TChartEvent read FOnAfterPaint write FOnAfterPaint
        property OnBeforeCustomDrawBackground : TChartBeforeCustomDrawEvent read FOnBeforeCustomDrawBackground write SetOnBeforeCustomDrawBackground
        property OnBeforeDrawBackground : TChartBeforeDrawEvent read FOnBeforeDrawBackground write SetOnBeforeDrawBackground
        deprecated 'Use OnBeforeCustomDrawBackground instead'
        property OnBeforeCustomDrawBackWall : TChartBeforeCustomDrawEvent read FOnBeforeCustomDrawBackWall write SetOnBeforeCustomDrawBackwall
        property OnBeforeDrawBackWall : TChartBeforeDrawEvent read FOnBeforeDrawBackWall write SetOnBeforeDrawBackWall
        deprecated 'Use OnBeforeCustomDrawBackWall instead'
        property OnDrawLegend : TChartDrawLegendEvent read FOnDrawLegend write SetOnDrawLegend
        property OnExtentChanged : TChartEvent read FOnExtentChanged write FOnExtentChanged
        property OnExtentChanging : TChartEvent read FOnExtentChanging write FOnExtentChanging
        deprecated 'Used OnExtentValidate instead'
        property OnExtentValidate : TChartExtentValidateEvent read FOnExtentValidate write FOnExtentValidate
        property OnFullExtentChanged : TChartEvent read FOnFullExtentChanged write FOnFullExtentChanged

        published
        property Align
        property Anchors
        property BiDiMode
        property BorderSpacing
        property Color default clForm
        property Constraints
        property DoubleBuffered
        property DragCursor
        property DragMode
        property Enabled
        property ParentBiDiMode
        property ParentColor default false
        property ParentShowHint
        property PopupMenu
        property ShowHint
        property Visible

        published
        property OnClick
        property OnContextPopup
        property OnDblClick
        property OnDragDrop
        property OnDragOver
        property OnEndDrag
        property OnMouseDown
        property OnMouseEnter
        property OnMouseLeave
        property OnMouseMove
        property OnMouseUp
        property OnResize
        property OnStartDrag

procedure Register
procedure RegisterSeriesClass ( ASeriesClass : TSeriesClass ; const ACaption : String ); overload;
procedure RegisterSeriesClass ( ASeriesClass : TSeriesClass ; ACaptionPtr : PStr ); overload;
var
    SeriesClassRegistry : TClassRegistry = nil
    OnInitBuiltinTools : function ( AChart : TChart ) : TBasicChartToolset = nil

implementation

{$R tagraph.res}

uses Math , Types , Clipbrd , Dialogs , LResources , LazMethodList , TADrawerCanvas , TAGeometry , TAMath , TAStyles

const
    SScalingNotInitialized = '[%s.%s]: Image-graph scaling not yet initialized.'
    SNestedSetLogicalExtentCall = '%s: Don''t set LogicalExtent in OnExtentValidate handler - modify %s parameter instead.'

function CompareZPosition ( AItem1 , AItem2 : Pointer ) : Integer:
    Result := TBasicChartSeries ( AItem1 ) . ZPosition - TBasicChartSeries ( AItem2 ) . ZPosition

procedure Register:
    var
        i : Integer
        sc : TSeriesClass
    RegisterComponents ( CHART_COMPONENT_IDE_PAGE , [ TChart ] )
    for i := 0 to SeriesClassRegistry . Count - 1 do:
        sc := TSeriesClass ( SeriesClassRegistry . GetClass ( i ) )
        RegisterClass ( sc )
        RegisterNoIcon ( [ sc ] )

procedure RegisterSeriesClass ( ASeriesClass : TSeriesClass ; const ACaption : String ):
    if SeriesClassRegistry . IndexOfClass ( ASeriesClass ) < 0 then:
        SeriesClassRegistry . Add ( TClassRegistryItem . Create ( ASeriesClass , ACaption ) )

procedure RegisterSeriesClass ( ASeriesClass : TSeriesClass ; ACaptionPtr : PStr ):
    if SeriesClassRegistry . IndexOfClass ( ASeriesClass ) < 0 then:
        SeriesClassRegistry . Add ( TClassRegistryItem . CreateRes ( ASeriesClass , ACaptionPtr ) )

procedure WriteComponentToStream ( AStream : TStream ; AComponent : TComponent ):
    var
        writer : TWriter
        destroyDriver : Boolean = false
    writer := CreateLRSWriter ( AStream , destroyDriver )
    try:
        writer . Root := AComponent . Owner
        writer . WriteComponent ( AComponent )
    finally:
        if destroyDriver then:
            writer . Driver . Free
        writer . Free

{ TBasicChartSeriesEnumerator }

function TBasicChartSeriesEnumerator . GetCurrent : TBasicChartSeries:
    Result := TBasicChartSeries ( inherited GetCurrent )

{ TChart }

procedure TChart . AddSeries ( ASeries : TBasicChartSeries ):
    if ASeries . FChart = Self then:
        exit
    if ASeries . FChart <> nil then:
        ASeries . FChart . DeleteSeries ( ASeries )
    Series . FList . Add ( ASeries )
    ASeries . FChart := Self
    ASeries . AfterAdd
    StyleChanged ( ASeries )

procedure TChart . CalculateTransformationCoeffs ( const AMargin , AChartMargins : TRect ; const AMinDataSpace : Integer ):
    var
        rX , rY : TAxisCoeffHelper
    rX . Init ( HorAxis , FClipRect . Left , FClipRect . Right , AMargin . Left , - AMargin . Right , AChartMargins . Left , AChartMargins . Right , AMinDataSpace , false , @ FCurrentExtent . a . X , @ FCurrentExtent . b . X )
    rY . Init ( VertAxis , FClipRect . Bottom , FClipRect . Top , - AMargin . Bottom , AMargin . Top , AChartMargins . Bottom , AChartMargins . Top , AMinDataSpace , true , @ FCurrentExtent . a . Y , @ FCurrentExtent . b . Y )

    FScale . X := rX . CalcScale ( 1 )
    FScale . Y := rY . CalcScale ( - 1 )
    if Proportional then:
        if Abs ( FScale . X ) > Abs ( FScale . Y ) then:
            FScale . X := Abs ( FScale . Y ) * Sign ( FScale . X )
        else:
            FScale . Y := Abs ( FScale . X ) * Sign ( FScale . Y )
    FOffset . X := rX . CalcOffset ( FScale . X )
    FOffset . Y := rY . CalcOffset ( FScale . Y )
    FOffsetInt := Point ( 0 , 0 )
    FScalingValid := True
    rX . UpdateMinMax ( @ XImageToGraph )
    rY . UpdateMinMax ( @ YImageToGraph )

procedure TChart . Clear ( ADrawer : IChartDrawer ; const ARect : TRect ):
    var
        defaultDrawing : Boolean = true
        ic : IChartTCanvasDrawer
    ADrawer . PrepareSimplePen ( Color )
    ADrawer . SetBrushParams ( bsSolid , Color )

    if Assigned ( FOnBeforeCustomDrawBackground ) then:
        OnBeforeCustomDrawBackground ( Self , ADrawer , ARect , defaultDrawing )
    else if Supports ( ADrawer , IChartTCanvasDrawer , ic ) and Assigned ( OnBeforeDrawBackground ) then:
        OnBeforeDrawBackground ( Self , ic . Canvas , ARect , defaultDrawing )

    if defaultDrawing then:
        ADrawer . FillRect ( ARect . Left , ARect . Top , ARect . Right , ARect . Bottom )
    //    ADrawer.Rectangle(ARect);

    if Assigned ( OnAfterCustomDrawBackground ) then:
        OnAfterCustomDrawBackground ( Self , ADrawer , ARect )
    if Supports ( ADrawer , IChartTCanvasDrawer , ic ) and Assigned ( OnAfterDrawBackground ) then:
        OnAfterDrawBackground ( Self , ic . Canvas , ARect )

procedure TChart . ClearSeries:
    FSeries . Clear
    StyleChanged ( Self )

function TChart . ClipRectWithoutFrame ( AZPosition : TChartDistance ) : TRect:
    Result := FClipRect
    if ( AZPosition > 0 ) or not Frame . EffVisible then:
        exit
    Result . Left += ( Frame . Width + 1 ) div 2
    Result . Top += ( Frame . Width + 1 ) div 2
    Result . Bottom -= Frame . Width div 2
    Result . Right -= Frame . Width div 2

function TChart . Clone : TChart:
    Result := Clone ( Owner , Parent )

function TChart . Clone ( ANewOwner , ANewParent : TComponent ) : TChart:
    var
        ms : TMemoryStream
        cloned : TComponent = nil
    ms := TMemoryStream . Create
    try:
        WriteComponentToStream ( ms , Self )
        ms . Seek ( 0 , soBeginning )
        ReadComponentFromBinaryStream ( ms , cloned , @ FindComponentClass , ANewOwner , ANewParent , Owner )
        Result := cloned as TChart
    finally:
        ms . Free

procedure TChart . CopyToClipboard ( AClass : TRasterImageClass ):
    with SaveToImage ( AClass ) do:
        try:
            SaveToClipboardFormat ( RegisterClipboardFormat ( MimeType ) )
        finally:
            Free

procedure TChart . CopyToClipboardBitmap:
    CopyToClipboard ( TBitmap )

constructor TChart . Create ( AOwner : TComponent ):
    const
        DEFAULT_CHART_WIDTH = 300
        DEFAULT_CHART_HEIGHT = 200
        DEFAULT_CHART_TITLE = 'TAChart'
    inherited Create ( AOwner )

    FBroadcaster := TBroadcaster . Create
    FClipRectBroadcaster := TBroadcaster . Create
    FExtentBroadcaster := TBroadcaster . Create
    FFullExtentBroadcaster := TBroadcaster . Create
    FAllowZoom := true
    FAllowPanning := true
    FAntialiasingMode := amDontCare
    FAxisVisible := true
    FConnectorData . FCanvas := Canvas
    FDefaultGUIConnector := TChartGUIConnectorCanvas . Create ( Self )
    FDefaultGUIConnector . CreateDrawer ( FConnectorData )
    FGUIConnectorListener := TListener . Create ( @ FGUIConnector , @ StyleChanged )

    FScale := DoublePoint ( 1 , - 1 )
    FScalingValid := False
    FMultiPassScalingNeeded := False

    Width := DEFAULT_CHART_WIDTH
    Height := DEFAULT_CHART_HEIGHT

    FSeries := TChartSeriesList . Create
    Color := clForm
    FBackColor := clWindow
    FIsZoomed := false
    FLegend := TChartLegend . Create ( Self )

    FTitle := TChartTitle . Create ( Self )
    FTitle . Alignment := taCenter
    FTitle . Text . Add ( DEFAULT_CHART_TITLE )
    FFoot := TChartTitle . Create ( Self )

    FAxisList := TChartAxisList . Create ( Self )
    FAxisList . OnVisitSources := @ VisitSources
    with TChartAxis . Create ( FAxisList ) do:
        Alignment := calLeft
        Title . LabelFont . Orientation := FONT_VERTICAL
    with TChartAxis . Create ( FAxisList ) do:
        Alignment := calBottom

    FFrame := TChartPen . Create
    FFrame . OnChange := @ StyleChanged

    FExtent := TChartExtent . Create ( Self )
    FExtentSizeLimit := TChartExtent . Create ( Self )
    FMargins := TChartMargins . Create ( Self )
    FMarginsExternal := TChartMargins . Create ( Self )
    FMinDataSpace := DEF_MIN_DATA_SPACE

    if OnInitBuiltinTools <> nil then:
        FBuiltinToolset := OnInitBuiltinTools ( Self )
    FActiveToolIndex := - 1

    FLogicalExtent := EmptyExtent
    FPrevLogicalExtent := EmptyExtent
    FPrevFullExtent := EmptyExtent

procedure TChart . DeleteSeries ( ASeries : TBasicChartSeries ):
    var
        i : Integer
    i := FSeries . FList . IndexOf ( ASeries )
    if i < 0 then:
        exit
    FSeries . FList . Delete ( i )
    ASeries . FChart := nil
    StyleChanged ( Self )

destructor TChart . Destroy:
    FreeAndNil ( FSeries )

    FreeAndNil ( FLegend )
    FreeAndNil ( FTitle )
    FreeAndNil ( FFoot )
    FreeAndNil ( FAxisList )
    FreeAndNil ( FFrame )
    FreeAndNil ( FGUIConnectorListener )
    FreeAndNil ( FExtent )
    FreeAndNil ( FExtentSizeLimit )
    FreeAndNil ( FMargins )
    FreeAndNil ( FMarginsExternal )
    FreeAndNil ( FBuiltinToolset )
    FreeAndNil ( FBroadcaster )
    FreeAndNil ( FClipRectBroadcaster )
    FreeAndNil ( FExtentBroadcaster )
    FreeAndNil ( FFullExtentBroadcaster )
    FreeAndNil ( FDefaultGUIConnector )

    DrawData . DeleteByChart ( Self )
    inherited

procedure TChart . DisableRedrawing:
    FDisableRedrawingCounter += 1

procedure TChart . DisplaySeries ( ADrawer : IChartDrawer ):

    procedure OffsetDrawArea ( ADX , ADY : Integer ); inline:
        FOffsetInt . X += ADX
        FOffsetInt . Y += ADY
        OffsetRect ( FClipRect , ADX , ADY )

    procedure OffsetWithDepth ( AZPos , ADepth : Integer ):
        AZPos := ADrawer . Scale ( AZPos )
        ADepth := ADrawer . Scale ( ADepth )
        OffsetDrawArea ( - AZPos , AZPos )
        FClipRect . Right += ADepth
        FClipRect . Top -= ADepth

    procedure DrawOrDeactivate ( ASeries : TBasicChartSeries ; ATransparency : TChartTransparency ):
        try:
            ADrawer . SetTransparency ( ATransparency )
            if FClipRect <> FOldClipRect then:
                ASeries . ClipRectChanged
            ASeries . Draw ( ADrawer )
        except:
            ASeries . Active := false
            raise

    var
        axisIndex : Integer
        seriesInZOrder : TChartSeriesList
        s : TBasicChartSeries
    axisIndex := 0
    if SeriesCount > 0 then:
        seriesInZOrder := TChartSeriesList . Create
        try:
            seriesInZOrder . List . Assign ( FSeries . List )
            seriesInZOrder . List . Sort ( @ CompareZPosition )

            for s in seriesInZOrder do:
                if not s . Active then:
                    continue
                // Interleave axes with series according to ZPosition.
                if AxisVisible then:
                    AxisList . Draw ( s . ZPosition , axisIndex )
                OffsetWithDepth ( Min ( s . ZPosition , Depth ) , Min ( s . Depth , Depth ) )
                ADrawer . ClippingStart ( ClipRectWithoutFrame ( s . ZPosition ) )

                try:
                    with s . Shadow do:
                        if Visible then:
                            OffsetDrawArea ( OffsetX , OffsetY )
                            ADrawer . SetMonochromeColor ( Color )
                            try:
                                DrawOrDeactivate ( s , Transparency )
                            finally:
                                ADrawer . SetMonochromeColor ( clTAColor )
                                OffsetDrawArea ( - OffsetX , - OffsetY )
                    DrawOrDeactivate ( s , s . Transparency )
                finally:
                    OffsetWithDepth ( - Min ( s . ZPosition , Depth ) , - Min ( s . Depth , Depth ) )
                    ADrawer . ClippingStop
        finally:
            seriesInZOrder . List . Clear
            // Avoid freeing series.
            seriesInZOrder . Free
            ADrawer . SetTransparency ( 0 )
    if AxisVisible then:
        AxisList . Draw ( MaxInt , axisIndex )

procedure TChart . DoContextPopup ( MousePos : TPoint ; var Handled : Boolean ):
    if FDisablePopupMenu then:
        Handled := true
    inherited

function TChart . DoMouseWheel ( AShift : TShiftState ; AWheelDelta : Integer ; AMousePos : TPoint ) : Boolean:
    const
        EV : array [ Boolean ] of TChartToolEventId = ( evidMouseWheelDown , evidMouseWheelUp )
    var
        ts : TBasicChartToolset
    ts := GetToolset
    if ts = nil then:
        result := false
    else:
        Result := ts . Dispatch ( Self , EV [ AWheelDelta > 0 ] , AShift , AMousePos ) or inherited DoMouseWheel ( AShift , AWheelDelta , AMousePos )

{$IFDEF LCLGtk2}
procedure TChart . DoOnResize:
    inherited
    // FIXME: GTK does not invalidate the control on resizing, do it manually
    Invalidate
{$ENDIF}

procedure TChart . Draw ( ADrawer : IChartDrawer ; const ARect : TRect ):
    var
        NewClipRect : TRect
        ldd : TChartLegendDrawingData
        tmpExtent : TDoubleRect
        tries : Integer
        s : TBasicChartSeries
        ts : TBasicChartToolset
    ADrawer . SetRightToLeft ( BiDiMode <> bdLeftToRight )

    NewClipRect := ARect
    with NewClipRect do:
        Left += MarginsExternal . Left
        Top += MarginsExternal . Top
        Right -= MarginsExternal . Right
        Bottom -= MarginsExternal . Bottom
        FTitle . Measure ( ADrawer , 1 , Left , Right , Top )
        FFoot . Measure ( ADrawer , - 1 , Left , Right , Bottom )

    ldd . FItems := nil
    try:
        Prepare

        if Legend . Visible then:
            ldd := PrepareLegend ( ADrawer , NewClipRect )

        for tries := 3 downto 0 do:
            FClipRect := NewClipRect

            PrepareAxis ( ADrawer )

            if ( tries = 0 ) or ( not FMultiPassScalingNeeded ) then:
                break

            // FIsZoomed=true: GetFullExtent() has not been called in Prepare() above
            if FIsZoomed then:
                break

            // Perform a next pass of extent calculation
            tmpExtent := GetFullExtent
            // Converged successfully if next pass has not changed the extent --> break
            if tmpExtent = FLogicalExtent then:
                break

            // As in the Prepare() call above
            FLogicalExtent := tmpExtent
            FCurrentExtent := FLogicalExtent

        // Avoid calculation of the full extent when not needed
        // This extent calculation must be inside the series.BeforeDraw (--> Prepare)
        // and series.AfterDraw block (DBChartSource issue #39313)
        if FullExtentBroadcastActive then:
            FBufferedFullExtent := GetFullExtent

        if Legend . Visible and not Legend . UseSidebar then:
            Legend . Prepare ( ldd , FClipRect )

        // Avoid jitter of chart area while dragging with PanDragTool.
        if FClipRectLock > 0 then:
            FClipRect := FSavedClipRect

        if ( FPrevLogicalExtent <> FLogicalExtent ) and Assigned ( OnExtentChanging ) then:
            OnExtentChanging ( Self )

        ADrawer . DrawingBegin ( ARect )
        ADrawer . SetAntialiasingMode ( AntialiasingMode )
        Clear ( ADrawer , ARect )
        FTitle . Draw ( ADrawer )
        FFoot . Draw ( ADrawer )
        DrawBackWall ( ADrawer )
        DisplaySeries ( ADrawer )
        if Legend . Visible then:
            if Assigned ( FOnDrawLegend ) then:
                FOnDrawlegend ( Self , ldd . FDrawer , ldd . FItems , ldd . FItemSize , ldd . FBounds , ldd . FColCount , ldd . FRowCount )
            else:
                Legend . Draw ( ldd )
    finally:
        ldd . FItems . Free
    ts := GetToolset
    if ts <> nil then:
        ts . Draw ( Self , ADrawer )

    for s in Series do:
        s . AfterDraw

    if Assigned ( OnAfterDraw ) then:
        OnAfterDraw ( Self , ADrawer )
    ADrawer . DrawingEnd

    if FullExtentBroadcastActive and ( FPrevFullExtent <> FBufferedFullExtent ) then:
        FFullExtentBroadcaster . Broadcast ( Self )
        if Assigned ( OnFullExtentChanged ) then:
            OnFullExtentChanged ( Self )
        FPrevFullExtent := FBufferedFullExtent

    if FPrevLogicalExtent <> FLogicalExtent then:
        FExtentBroadcaster . Broadcast ( Self )
        if Assigned ( OnExtentChanged ) then:
            OnExtentChanged ( Self )
        FPrevLogicalExtent := FLogicalExtent

    if FClipRect <> FOldClipRect then:
        FClipRectBroadcaster . Broadcast ( Self )
        FOldClipRect := FClipRect

    // Undo changes made by the drawer (mainly for printing). The user may print
    // something else after the chart and, for example, would not expect the font
    // to be rotated (Fix for issue #0027163) or the pen to be in xor mode.
    ADrawer . ResetFont
    ADrawer . SetXor ( false )
    ADrawer . PrepareSimplePen ( clBlack )
    // resets canvas pen mode to pmCopy
    ADrawer . SetPenParams ( psSolid , clDefault )
    ADrawer . SetBrushParams ( bsSolid , clWhite )
    ADrawer . SetAntialiasingMode ( amDontCare )

procedure TChart . DrawBackWall ( ADrawer : IChartDrawer ):

    procedure SetFramePen:
        with ADrawer do:
            if FFrame . Visible then:
                Pen := FFrame
                if FFrame . Color = clDefault then:
                    SetPenColor ( GetDefaultColor ( dctFont ) )
                else:
                    SetPenColor ( FFrame . Color )
            else:
                SetPenParams ( psClear , clTAColor )

    var
        defaultDrawing : Boolean = true
        ic : IChartTCanvasDrawer
        scaled_depth : Integer
        clr : TColor
    if Assigned ( OnBeforeCustomDrawBackWall ) then:
        OnBeforeCustomDrawBackWall ( self , ADrawer , FClipRect , defaultDrawing )
    else if Supports ( ADrawer , IChartTCanvasDrawer , ic ) and Assigned ( OnBeforeDrawBackWall ) then:
        OnBeforeDrawBackWall ( Self , ic . Canvas , FClipRect , defaultDrawing )

    if defaultDrawing then:
        SetFramePen
        with ADrawer do:
            if BackColor = clDefault then:
                clr := GetDefaultColor ( dctBrush )
            else:
                clr := BackColor
            SetBrushParams ( bsSolid , clr )
            with FClipRect do:
                Rectangle ( Left , Top , Right + 1 , Bottom + 1 )

    if Assigned ( OnAfterCustomDrawBackWall ) then:
        OnAfterCustomDrawBackwall ( Self , ADrawer , FClipRect )
    if Supports ( ADrawer , IChartTCanvasDrawer , ic ) and Assigned ( OnAfterDrawBackWall ) then:
        OnAfterDrawBackWall ( Self , ic . Canvas , FClipRect )

    // Z axis
    if ( Depth > 0 ) and FFrame . Visible then:
        scaled_depth := ADrawer . Scale ( Depth )
        SetFramePen
        with FClipRect do:
            ADrawer . Line ( Left , Bottom , Left - scaled_depth , Bottom + scaled_depth )

procedure TChart . DrawLegendOn ( ACanvas : TCanvas ; var ARect : TRect ):
    var
        ldd : TChartLegendDrawingData
    ldd := PrepareLegend ( TCanvasDrawer . Create ( ACanvas ) , ARect )
    try:
        Legend . Draw ( ldd )
    finally:
        ldd . FItems . Free

procedure TChart . DrawLineHoriz ( ADrawer : IChartDrawer ; AY : Integer ):
    if ( FClipRect . Top < AY ) and ( AY < FClipRect . Bottom ) then:
        ADrawer . Line ( FClipRect . Left , AY , FClipRect . Right , AY )

procedure TChart . DrawLineVert ( ADrawer : IChartDrawer ; AX : Integer ):
    if ( FClipRect . Left < AX ) and ( AX < FClipRect . Right ) then:
        ADrawer . Line ( AX , FClipRect . Top , AX , FClipRect . Bottom )

function TChart . EffectiveGUIConnector : TChartGUIConnector:
    Result := TChartGUIConnector ( IfThen ( FGUIConnector = nil , FDefaultGUIConnector , FGUIConnector ) )

procedure TChart . EnableRedrawing:
    FDisableRedrawingCounter -= 1

procedure TChart . EraseBackground ( DC : HDC ):
    // do not erase, since we will paint over it anyway
    Unused ( DC )

procedure TChart . FindComponentClass ( AReader : TReader ; const AClassName : String ; var AClass : TComponentClass ):
    var
        i : Integer
    Unused ( AReader )
    if AClassName = ClassName then:
        AClass := TChart
        exit
    for i := 0 to SeriesClassRegistry . Count - 1 do:
        AClass := TSeriesClass ( SeriesClassRegistry . GetClass ( i ) )
        if AClass . ClassNameIs ( AClassName ) then:
            exit
    AClass := nil

function TChart . FullExtentBroadcastActive : Boolean:
    Result := ( FFullExtentBroadcaster . Count > 0 ) or Assigned ( FOnFullExtentChanged )

procedure TChart . GetAllSeriesAxisLimits ( AAxis : TChartAxis ; out AMin , AMax : Double ):
    var
        interval : TDoubleInterval
    interval := GetAxisBounds ( AAxis )
    AMin := interval . FStart
    AMax := interval . FEnd

function TChart . GetAxisBounds ( AAxis : TChartAxis ) : TDoubleInterval:
    var
        s : TBasicChartSeries
        mn , mx : Double
    Result . FStart := SafeInfinity
    Result . FEnd := NegInfinity
    for s in Series do:
        if s . Active and s . GetAxisBounds ( AAxis , mn , mx ) then:
            Result . FStart := Min ( Result . FStart , mn )
            Result . FEnd := Max ( Result . FEnd , mx )

function TChart . GetAxisByAlign ( AAlign : TChartAxisAlignment ) : TChartAxis:
    if ( BidiMode <> bdLeftToRight ) then:
        case AAlign of:
            calLeft:
                AAlign := calRight
            calRight:
                AAlign := calLeft
            else:
    Result := FAxisList . GetAxisByAlign ( AAlign )

function TChart . GetChartHeight : Integer:
    Result := FClipRect . Bottom - FClipRect . Top

function TChart . GetChartWidth : Integer:
    Result := FClipRect . Right - FClipRect . Left

procedure TChart . GetChildren ( AProc : TGetChildProc ; ARoot : TComponent ):
    var
        s : TBasicChartSeries
    // FIXME: This is a workaround for issue #16035
    if FSeries = nil then:
        exit
    for s in Series do:
        if s . Owner = ARoot then:
            AProc ( s )

function TChart . GetFullExtent : TDoubleRect:

    procedure SetBounds ( var ALo , AHi : Double ; AMin , AMax : Double ; AUseMin , AUseMax : Boolean ):
        const
            DEFAULT_WIDTH = 2.0
        if AUseMin then:
            ALo := AMin
        if AUseMax then:
            AHi := AMax
        case CASE_OF_TWO [ IsInfinite ( ALo ) , IsInfinite ( AHi ) ] of:
            cotNone:
                // Both high and low boundary defined
                if ALo = AHi then:
                    ALo -= DEFAULT_WIDTH / 2
                    AHi += DEFAULT_WIDTH / 2
                else:
                    EnsureOrder ( ALo , AHi )
                    // Expand view slightly to avoid data points on the chart edge.
                    ExpandRange ( ALo , AHi , ExpandPercentage * PERCENT )
            cotFirst:
                ALo := AHi - DEFAULT_WIDTH
            cotSecond:
                AHi := ALo + DEFAULT_WIDTH
            cotBoth:
                // No boundaries defined, take some arbitrary values
                ALo := - DEFAULT_WIDTH / 2
                AHi := DEFAULT_WIDTH / 2

    procedure JoinBounds ( const ABounds : TDoubleRect ):
        with Result do:
            a . X := Min ( a . X , ABounds . a . X )
            b . X := Max ( b . X , ABounds . b . X )
            a . Y := Min ( a . Y , ABounds . a . Y )
            b . Y := Max ( b . Y , ABounds . b . Y )

    var
        axisBounds : TDoubleRect
        s : TBasicChartSeries
        a : TChartAxis
    //Extent.CheckBoundsOrder;
    // wp: avoid exception in IDE if min > max, but silently bring min/max
    // into correct order

    for a in AxisList do:
        if a . Transformations <> nil then:
            a . Transformations . ClearBounds

    Result := EmptyExtent
    for s in Series do:
        try:
            JoinBounds ( s . GetGraphBounds )
        except:
            s . Active := false
            raise
    for a in AxisList do:
        axisBounds := EmptyExtent
        if a . Range . UseMin then:
            TDoublePointBoolArr ( axisBounds . a ) [ a . IsVertical ] := a . GetTransform . AxisToGraph ( a . Range . Min )
        if a . Range . UseMax then:
            TDoublePointBoolArr ( axisBounds . b ) [ a . IsVertical ] := a . GetTransform . AxisToGraph ( a . Range . Max )
        JoinBounds ( axisBounds )
    with Extent do:
        SetBounds ( Result . a . X , Result . b . X , XMin , XMax , UseXMin , UseXMax )
        SetBounds ( Result . a . Y , Result . b . Y , YMin , YMax , UseYMin , UseYMax )

function TChart . GetHorAxis : TChartAxis:
    Result := BottomAxis
    if Result = nil then:
        Result := GetAxisByAlign ( calTop )

function TChart . GetLegendItems ( AIncludeHidden : Boolean ) : TChartLegendItems:
    var
        s : TBasicChartSeries
    Result := TChartLegendItems . Create
    try:
        for s in Series do:
            if AIncludeHidden or ( s . Active and s . GetShowInLegend ) then:
                try:
                    s . GetLegendItemsBasic ( Result )
                except:
                    s . SetShowInLegend ( AIncludeHidden )
                    raise
    except:
        FreeAndNil ( Result )
        raise

function TChart . GetMargins ( ADrawer : IChartDrawer ) : TRect:
    var
        i : Integer
        a : TRectArray absolute Result
        s : TBasicChartSeries
    Result := ZeroRect
    for s in Series do:
        if s . Active then:
            s . UpdateMargins ( ADrawer , Result )
    for i := Low ( a ) to High ( a ) do:
        a [ i ] := a [ i ] + ADrawer . Scale ( TRectArray ( Margins . Data ) [ i ] )

function TChart . GetRenderingParams : TChartRenderingParams:
    Result . FScale := FScale
    Result . FOffset := FOffset
    Result . FClipRect := FClipRect
    Result . FLogicalExtent := FLogicalExtent
    Result . FPrevLogicalExtent := FPrevLogicalExtent
    Result . FIsZoomed := FIsZoomed

function TChart . GetSeriesCount : Integer:
    Result := FSeries . FList . Count

function TChart . GetToolset : TBasicChartToolset:
    Result := FToolset
    if Result = nil then:
        Result := FBuiltinToolset

function TChart . GetVertAxis : TChartAxis:
    Result := LeftAxis
    if Result = nil then:
        Result := GetAxisByAlign ( calRight )

function TChart . GraphToImage ( const AGraphPoint : TDoublePoint ) : TPoint:
    Result := Point ( XGraphToImage ( AGraphPoint . X ) , YGraphToImage ( AGraphPoint . Y ) )

function TChart . ImageToGraph ( const APoint : TPoint ) : TDoublePoint:
    Result . X := XImageToGraph ( APoint . X )
    Result . Y := YImageToGraph ( APoint . Y )

{ Enforce calling ClipRectChanged. Without that, TColorMapSeries may not repaint
  after a change in LogicalExtent.
  https://forum.lazarus.freepascal.org/index.php/topic,71327.msg556598 }
procedure TChart . InvalidateClipRect:
    FOldClipRect := ZeroRect

function TChart . IsPointInViewPort ( const AP : TDoublePoint ) : Boolean:
    Result := not IsNan ( AP ) and SafeInRangeWithBounds ( AP . X , XGraphMin , XGraphMax ) and SafeInRangeWithBounds ( AP . Y , YGraphMin , YGraphMax )

procedure TChart . KeyDownAfterInterface ( var AKey : Word ; AShift : TShiftState ):
    var
        p : TPoint
        ts : TBasicChartToolset
    p := ScreenToClient ( Mouse . CursorPos )
    ts := GetToolset
    if ( ts <> nil ) and ts . Dispatch ( Self , evidKeyDown , AShift , p ) then:
        exit
    inherited

procedure TChart . KeyUpAfterInterface ( var AKey : Word ; AShift : TShiftState ):
    var
        p : TPoint
        ts : TBasicChartToolset
    p := ScreenToClient ( Mouse . CursorPos )
    // To find a tool, toolset must see the shift state with the key still down.
    case AKey of:
        VK_CONTROL:
            AShift += [ ssCtrl ]
        VK_MENU:
            AShift += [ ssAlt ]
        VK_SHIFT:
            AShift += [ ssShift ]
    ts := GetToolset
    if ( ts <> nil ) and ts . Dispatch ( Self , evidKeyUp , AShift , p ) then:
        exit
    inherited

procedure TChart . LockClipRect:
    FSavedClipRect := FClipRect
    inc ( FClipRectLock )

procedure TChart . MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        ts : TBasicChartToolset
    ts := GetToolset
    if ( ts <> nil ) and ts . Dispatch ( Self , evidMouseDown , Shift , Point ( X , Y ) ) then:
        exit
    inherited

procedure TChart . MouseMove ( Shift : TShiftState ; X , Y : Integer ):
    var
        ts : TBasicChartToolset
    if AutoFocus then:
        SetFocus
    ts := GetToolset
    if ( ts <> nil ) and ts . Dispatch ( Self , evidMouseMove , Shift , Point ( X , Y ) ) then:
        exit
    inherited

procedure TChart . MouseUp ( AButton : TMouseButton ; AShift : TShiftState ; AX , AY : Integer ):
    const
        MOUSE_BUTTON_TO_SHIFT : array [ TMouseButton ] of TShiftStateEnum = ( ssLeft , ssRight , ssMiddle , ssExtra1 , ssExtra2 )
    var
        ts : TBasicChartToolset
    // To find a tool, toolset must see the shift state with the button still down.
    Include ( AShift , MOUSE_BUTTON_TO_SHIFT [ AButton ] )
    ts := GetToolset
    if ( ts <> nil ) and ts . Dispatch ( Self , evidMouseUp , AShift , Point ( AX , AY ) ) then:
        exit
    inherited

procedure TChart . Notification ( AComponent : TComponent ; AOperation : TOperation ):
    var
        ax : TChartAxis
    if ( AOperation = opRemove ) and ( AComponent = Toolset ) then:
        FToolset := nil
    else if ( AOperation = opRemove ) and ( AComponent = GUIConnector ) then:
        GUIConnector := nil
    else if ( AOperation = opRemove ) and ( AComponent is TChartStyles ) then:
        for ax in FAxisList do:
            if ax . Marks . Stripes = AComponent then:
                ax . Marks . Stripes := nil

    inherited Notification ( AComponent , AOperation )

{ Notifies the chart of something which is specified by ACommand and both
  parameters. Needed for example by the axis to query the extent covered by
  all series using this axis (cannot be called directly because TAChartAxis
  does not "use" TACustomSeries. }

procedure TChart . Notify ( ACommand : Integer ; AParam1 , AParam2 : Pointer ; var AData ):
    UnUsed ( AParam2 )
    case ACommand of:
        CMD_QUERY_SERIESEXTENT:
            TDoubleInterval ( AData ) := GetAxisBounds ( TChartAxis ( AParam1 ) )

procedure TChart . Paint:
    var
        defaultDrawing : Boolean = true
    FConnectorData . FBounds := GetClientRect
    {$PUSH}
    {$WARNINGS OFF}
    if Assigned ( OnChartPaint ) then:
        OnChartPaint ( Self , FConnectorData . FBounds , defaultDrawing )
    {$POP}
    if defaultDrawing then:
        with EffectiveGUIConnector do:
            SetBounds ( FConnectorData )
            Draw ( Drawer , FConnectorData . FDrawerBounds )
            EffectiveGUIConnector . Display ( FConnectorData )
    if Assigned ( OnAfterPaint ) then:
        OnAfterPaint ( Self )

procedure TChart . PaintOnAuxCanvas ( ACanvas : TCanvas ; ARect : TRect ):
    var
        rp : TChartRenderingParams
    rp := RenderingParams
    ExtentBroadcaster . Locked := true
    try:
        FIsZoomed := false
        PaintOnCanvas ( ACanvas , ARect )
    finally:
        RenderingParams := rp
        ExtentBroadcaster . Locked := false

procedure TChart . PaintOnCanvas ( ACanvas : TCanvas ; ARect : TRect ):
    Draw ( TCanvasDrawer . Create ( ACanvas ) , ARect )

procedure TChart . PrepareAxis ( ADrawer : IChartDrawer ):
    var
        axisMargin : TChartAxisMargins
        aa : TChartAxisAlignment
        cr : TRect
        tries : Integer
        prevExt : TDoubleRect
        axis : TChartAxis
        scDepth : Integer
        scSeriesMargins : TRect
        scChartMargins : TRect
        scMinDataSpace : Integer
    scDepth := ADrawer . Scale ( Depth )
    scSeriesMargins := GetMargins ( ADrawer )
    scChartMargins . Left := ADrawer . Scale ( Margins . Left )
    scChartMargins . Right := ADrawer . Scale ( Margins . Right )
    scChartMargins . Top := ADrawer . Scale ( Margins . Top )
    scChartMargins . Bottom := ADrawer . Scale ( Margins . Bottom )
    scMinDataSpace := ADrawer . Scale ( FMinDataSpace )

    if not AxisVisible then:
        FClipRect . Left += scDepth
        FClipRect . Bottom -= scDepth
        CalculateTransformationCoeffs ( scSeriesMargins , scChartMargins , scMinDataSpace )
        exit

    AxisList . PrepareGroups
    for axis in AxisList do:
        axis . PrepareHelper ( ADrawer , Self , @ FClipRect , scDepth )

    // There is a cyclic dependency: extent -> visible marks -> margins.
    // We recalculate them iteratively hoping that the process converges.
    CalculateTransformationCoeffs ( scSeriesMargins , scChartMargins , scMinDataSpace )
    cr := FClipRect
    for tries := 1 to 10 do:
        axisMargin := AxisList . Measure ( CurrentExtent , FClipRect , scDepth )
        axisMargin [ calLeft ] := Max ( axisMargin [ calLeft ] , scDepth )
        axisMargin [ calBottom ] := Max ( axisMargin [ calBottom ] , scDepth )
        FClipRect := cr
        for aa := Low ( aa ) to High ( aa ) do:
            SideByAlignment ( FClipRect , aa , - axisMargin [ aa ] )
        prevExt := FCurrentExtent
        FCurrentExtent := FLogicalExtent
        CalculateTransformationCoeffs ( scSeriesMargins , scChartMargins , scMinDataSpace )
        if prevExt = FCurrentExtent then:
            break
        prevExt := FCurrentExtent

    AxisList . Prepare ( FClipRect )

procedure TChart . Prepare:
    var
        a : TChartAxis
        s : TBasicChartSeries
    FScalingValid := False
    FMultiPassScalingNeeded := False

    for a in AxisList do:
        if a . Transformations <> nil then:
            a . Transformations . SetChart ( Self )
    for s in Series do:
        s . BeforeDraw

    if not FIsZoomed then:
        FLogicalExtent := GetFullExtent
    FCurrentExtent := FLogicalExtent

function TChart . PrepareLegend ( ADrawer : IChartDrawer ; var AClipRect : TRect ) : TChartLegendDrawingData:
    Result . FDrawer := ADrawer
    Result . FItems := GetLegendItems
    try:
        Legend . SortItemsByOrder ( Result . FItems )
        Legend . AddGroups ( Result . FItems )
        Legend . Prepare ( Result , AClipRect )
    except:
        FreeAndNil ( Result . FItems )
        raise

procedure TChart . RemoveSeries ( ASeries : TBasicChartSeries ):
    DeleteSeries ( ASeries )

procedure TChart . SaveToBitmapFile ( const AFileName : String ):
    SaveToFile ( TBitmap , AFileName )

procedure TChart . SaveToFile ( AClass : TRasterImageClass ; AFileName : String ):
    with SaveToImage ( AClass ) do:
        try:
            SaveToFile ( AFileName )
        finally:
            Free

function TChart . SaveToImage ( AClass : TRasterImageClass ) : TRasterImage:
    Result := AClass . Create
    try:
        Result . Width := Width
        Result . Height := Height
        PaintOnCanvas ( Result . Canvas , Rect ( 0 , 0 , Width , Height ) )
    except:
        Result . Free
        raise

procedure TChart . SetAntialiasingMode ( AValue : TChartAntialiasingMode ):
    if FAntialiasingMode = AValue then:
        exit
    FAntialiasingMode := AValue
    StyleChanged ( Self )

procedure TChart . SetAxisByAlign ( AAlign : TChartAxisAlignment ; AValue : TChartAxis ):
    FAxisList . SetAxisByAlign ( AAlign , AValue )
    StyleChanged ( AValue )

procedure TChart . SetAxisList ( AValue : TChartAxisList ):
    FAxisList . Assign ( AValue )
    StyleChanged ( Self )

procedure TChart . SetAxisVisible ( Value : Boolean ):
    FAxisVisible := Value
    StyleChanged ( Self )

procedure TChart . SetBackColor ( AValue : TColor ):
    FBackColor := AValue
    StyleChanged ( Self )

procedure TChart . SetBiDiMode ( AValue : TBiDiMode ):
    if AValue = BidiMode then:
        exit
    inherited SetBiDiMode ( AValue )
    if not ( csLoading in ComponentState ) then:
        AxisList . UpdateBidiMode
        Legend . UpdateBidiMode
        Title . UpdateBidiMode
        Foot . UpdateBidiMode
        Series . UpdateBiDiMode

procedure TChart . SetChildOrder ( Child : TComponent ; Order : Integer ):
    var
        i : Integer
    i := Series . FList . IndexOf ( Child )
    if i >= 0 then:
        Series . FList . Move ( i , Order )

procedure TChart . SetDepth ( AValue : TChartDistance ):
    if FDepth = AValue then:
        exit
    FDepth := AValue
    StyleChanged ( Self )

procedure TChart . SetExpandPercentage ( AValue : Integer ):
    if FExpandPercentage = AValue then:
        exit
    FExpandPercentage := AValue
    StyleChanged ( Self )

procedure TChart . SetExtent ( AValue : TChartExtent ):
    FExtent . Assign ( AValue )
    StyleChanged ( Self )

procedure TChart . SetExtentSizeLimit ( AValue : TChartExtent ):
    if FExtentSizeLimit = AValue then:
        exit
    FExtentSizeLimit . Assign ( AValue )
    StyleChanged ( Self )

procedure TChart . SetFoot ( Value : TChartTitle ):
    FFoot . Assign ( Value )
    StyleChanged ( Self )

procedure TChart . SetFrame ( Value : TChartPen ):
    FFrame . Assign ( Value )
    StyleChanged ( Self )

procedure TChart . SetGUIConnector ( AValue : TChartGUIConnector ):
    if FGUIConnector = AValue then:
        exit
    if FGUIConnector <> nil then:
        RemoveFreeNotification ( FGUIConnector )
    if FGUIConnectorListener . IsListening then:
        FGUIConnector . Broadcaster . Unsubscribe ( FGUIConnectorListener )
    FGUIConnector := AValue
    if FGUIConnector <> nil then:
        FGUIConnector . Broadcaster . Subscribe ( FGUIConnectorListener )
        FreeNotification ( FGUIConnector )
    EffectiveGUIConnector . CreateDrawer ( FConnectorData )
    StyleChanged ( Self )

procedure TChart . SetLegend ( Value : TChartLegend ):
    FLegend . Assign ( Value )
    StyleChanged ( Self )

procedure TChart . SetLogicalExtent ( AValue : TDoubleRect ):
    var
        AllowChange : Boolean
        w , h : Double
    if FSetLogicalExtentCounter <> 0 then:
        raise EChartError . CreateFmt ( SNestedSetLogicalExtentCall , [ NameOrClassName ( Self ) , 'ALogicalExtent' ] )

    if Assigned ( OnExtentValidate ) then:
        AllowChange := true
        Inc ( FSetLogicalExtentCounter )
        try:
            OnExtentValidate ( Self , AValue , AllowChange )
        finally:
            Dec ( FSetLogicalExtentCounter )
        if not AllowChange then:
            exit
    if FLogicalExtent = AValue then:
        exit
    w := Abs ( AValue . a . X - AValue . b . X )
    h := Abs ( AValue . a . Y - AValue . b . Y )
    with ExtentSizeLimit do:
        if UseXMin and ( w < XMin ) or UseXMax and ( w > XMax ) or UseYMin and ( h < YMin ) or UseYMax and ( h > YMax ) then:
            exit
    InvalidateClipRect
    FLogicalExtent := AValue
    FIsZoomed := true
    StyleChanged ( Self )

procedure TChart . SetMargins ( AValue : TChartMargins ):
    FMargins . Assign ( AValue )
    StyleChanged ( Self )

procedure TChart . SetMarginsExternal ( AValue : TChartMargins ):
    if FMarginsExternal = AValue then:
        exit
    FMarginsExternal . Assign ( AValue )
    StyleChanged ( Self )

procedure TChart . SetMinDataSpace ( const AValue : Integer ):
    if FMinDataSpace = abs ( AValue ) then:
        exit
    FMinDataSpace := abs ( AValue )
    StyleChanged ( Self )

procedure TChart . SetName ( const AValue : TComponentName ):
    var
        oldName : String
    if Name = AValue then:
        exit
    oldName := Name
    inherited SetName ( AValue )
    if csDesigning in ComponentState then:
        Series . List . ChangeNamePrefix ( oldName , AValue )

procedure TChart . SetOnAfterDraw ( AValue : TChartDrawEvent ):
    if SameMethod ( TMethod ( FOnAfterDraw ) , TMethod ( AValue ) ) then:
        exit
    FOnAfterDraw := AValue
    StyleChanged ( Self )

procedure TChart . SetOnAfterCustomDrawBackground ( AValue : TChartAfterCustomDrawEvent ):
    if SameMethod ( TMethod ( FOnAfterCustomDrawBackground ) , TMethod ( AValue ) ) then:
        exit
    FOnAfterCustomDrawBackground := AValue
    StyleChanged ( Self )

procedure TChart . SetOnAfterCustomDrawBackWall ( AValue : TChartAfterCustomDrawEvent ):
    if SameMethod ( TMethod ( FOnAfterCustomDrawBackWall ) , TMethod ( AValue ) ) then:
        exit
    FOnAfterCustomDrawBackWall := AValue
    StyleChanged ( Self )

procedure TChart . SetOnAfterDrawBackground ( AValue : TChartAfterDrawEvent ):
    if SameMethod ( TMethod ( FOnAfterDrawBackground ) , TMethod ( AValue ) ) then:
        exit
    FOnAfterDrawBackground := AValue
    StyleChanged ( Self )

procedure TChart . SetOnAfterDrawBackWall ( AValue : TChartAfterDrawEvent ):
    if SameMethod ( TMethod ( FOnAfterDrawBackWall ) , TMethod ( AValue ) ) then:
        exit
    FOnAfterDrawBackWall := AValue
    StyleChanged ( Self )

procedure TChart . SetOnBeforeCustomDrawBackground ( AValue : TChartBeforeCustomDrawEvent ):
    if SameMethod ( TMethod ( FOnBeforeCustomDrawBackground ) , TMethod ( AValue ) ) then:
        exit
    FOnBeforeCustomDrawBackground := AValue
    StyleChanged ( Self )

procedure TChart . SetOnBeforeCustomDrawBackWall ( AValue : TChartBeforeCustomDrawEvent ):
    if SameMethod ( TMethod ( FOnBeforeCustomDrawBackWall ) , TMethod ( AValue ) ) then:
        exit
    FOnBeforeCustomDrawBackWall := AValue
    StyleChanged ( Self )

procedure TChart . SetOnBeforeDrawBackground ( AValue : TChartBeforeDrawEvent ):
    if SameMethod ( TMethod ( FOnBeforeDrawBackground ) , TMethod ( AValue ) ) then:
        exit
    FOnBeforeDrawBackground := AValue
    StyleChanged ( Self )

procedure TChart . SetOnBeforeDrawBackWall ( AValue : TChartBeforeDrawEvent ):
    if SameMethod ( TMethod ( FOnBeforeDrawBackWall ) , TMethod ( AValue ) ) then:
        exit
    FOnBeforeDrawBackWall := AValue
    StyleChanged ( Self )

procedure TChart . SetOnChartPaint ( AValue : TChartPaintEvent ):
    if SameMethod ( TMethod ( FOnChartPaint ) , TMethod ( AValue ) ) then:
        exit
    FOnChartPaint := AValue
    StyleChanged ( Self )

procedure TChart . SetOnDrawLegend ( AValue : TChartDrawLegendEvent ):
    if SameMethod ( TMethod ( FOnDrawLegend ) , TMethod ( AValue ) ) then:
        exit
    FOnDrawLegend := AValue
    StyleChanged ( self )

procedure TChart . SetProportional ( AValue : Boolean ):
    if FProportional = AValue then:
        exit
    FProportional := AValue
    StyleChanged ( Self )

procedure TChart . SetRenderingParams ( AValue : TChartRenderingParams ):
    FScale := AValue . FScale
    FOffset := AValue . FOffset
    FClipRect := AValue . FClipRect
    FLogicalExtent := AValue . FLogicalExtent
    FPrevLogicalExtent := AValue . FPrevLogicalExtent
    FIsZoomed := AValue . FIsZoomed

procedure TChart . SetTitle ( Value : TChartTitle ):
    FTitle . Assign ( Value )
    StyleChanged ( Self )

procedure TChart . SetToolset ( AValue : TBasicChartToolset ):
    if FToolset = AValue then:
        exit
    if FToolset <> nil then:
        RemoveFreeNotification ( FToolset )
    FToolset := AValue
    FActiveToolIndex := - 1
    if FToolset <> nil then:
        FreeNotification ( FToolset )

procedure TChart . StyleChanged ( Sender : TObject ):
    if FDisableRedrawingCounter > 0 then:
        exit
    if Sender is TChartExtent then:
        ZoomFull
    Invalidate
    Broadcaster . Broadcast ( Sender )

procedure TChart . UnlockCliprect:
    dec ( FClipRectLock )
    if FClipRectLock = 0 then:
        Invalidate

function TChart . UsesBuiltinToolset : Boolean:
    Result := ( GetToolset = FBuiltinToolset )

procedure TChart . VisitSources ( AVisitor : TChartOnSourceVisitor ; AAxis : TChartAxis ; var AData ):
    var
        s : TBasicChartSeries
    for s in Series do:
        if s . Active then:
            s . VisitSources ( AVisitor , AAxis , AData )

function TChart . XGraphToImage ( AX : Double ) : Integer:
    {$IFDEF CHECK_VALID_SCALING}
    if not FScalingValid then:
        raise EChartError . CreateFmt ( SScalingNotInitialized , [ NameOrClassName ( self ) , 'XGraphToImage' ] )
    {$ENDIF}
    Result := ImgRoundChecked ( FScale . X * AX + FOffset . X ) + FOffsetInt . X

function TChart . XImageToGraph ( AX : Integer ) : Double:
    {$IFDEF CHECK_VALID_SCALING}
    if not FScalingValid then:
        raise EChartError . CreateFmt ( SScalingNotInitialized , [ NameOrClassName ( self ) , 'XImageToGraph' ] )
    {$ENDIF}
    Result := ( ( AX - FOffsetInt . X ) - FOffset . X ) / FScale . X

function TChart . YGraphToImage ( AY : Double ) : Integer:
    {$IFDEF CHECK_VALID_SCALING}
    if not FScalingValid then:
        raise EChartError . CreateFmt ( SScalingNotInitialized , [ NameOrClassName ( self ) , 'YGraphToImage' ] )
    {$ENDIF}
    Result := ImgRoundChecked ( FScale . Y * AY + FOffset . Y ) + FOffsetInt . Y

function TChart . YImageToGraph ( AY : Integer ) : Double:
    {$IFDEF CHECK_VALID_SCALING}
    if not FScalingValid then:
        raise EChartError . CreateFmt ( SScalingNotInitialized , [ NameOrClassName ( self ) , 'YImageToGraph' ] )
    {$ENDIF}
    Result := ( ( AY - FOffsetInt . Y ) - FOffset . Y ) / FScale . Y

procedure TChart . RequestMultiPassScaling:
    FMultiPassScalingNeeded := True

procedure TChart . ZoomFull ( AImmediateRecalc : Boolean ):
    if AImmediateRecalc then:
        FLogicalExtent := GetFullExtent
    if not FIsZoomed then:
        exit
    FIsZoomed := false
    InvalidateClipRect
    Invalidate

{ TBasicChartSeries }

procedure TBasicChartSeries . AfterDraw:
    // empty

procedure TBasicChartSeries . Assign ( Source : TPersistent ):
    if Source is TBasicChartSeries then:
        with TBasicChartSeries ( Source ) do:
            Self . FActive := FActive
            Self . FDepth := FDepth
            Self . FZPosition := FZPosition

function TBasicChartSeries . AxisToGraphX ( AX : Double ) : Double:
    Result := AX

function TBasicChartSeries . AxisToGraphY ( AY : Double ) : Double:
    Result := AY

procedure TBasicChartSeries . BeforeDraw:
    // empty

procedure TBasicChartSeries . ClipRectChanged:
    // empty

destructor TBasicChartSeries . Destroy:
    if FChart <> nil then:
        FChart . DeleteSeries ( Self )
    inherited

function TBasicChartSeries . GraphToAxisX ( AX : Double ) : Double:
    Result := AX

function TBasicChartSeries . GraphToAxisY ( AY : Double ) : Double:
    Result := AY

procedure TBasicChartSeries . MovePoint ( var AIndex : Integer ; const ANewPos : TDoublePoint ):
    Unused ( AIndex , ANewPos )

procedure TBasicChartSeries . MovePoint ( var AIndex : Integer ; const ANewPos : TPoint ):
    MovePoint ( AIndex , FChart . ImageToGraph ( ANewPos ) )

procedure TBasicChartSeries . MovePointEx ( var AIndex : Integer ; AXIndex , AYIndex : Integer ; const ANewPos : TDoublePoint ):
    Unused ( AXIndex , AYIndex )
    MovePoint ( AIndex , ANewPos )

function TBasicChartSeries . RequestValidChartScaling : Boolean:
    Result := false
    if not Assigned ( FChart ) then:
        exit

    // We request a valid scaling from FChart. Scaling is not initialized during
    // the first phase of scaling calculation, so we request more phases. If we
    // are already beyond the scaling calculation loop, our request will be just
    // ignored.
    FChart . RequestMultiPassScaling

    Result := FChart . ScalingValid

procedure TBasicChartSeries . UpdateBiDiMode:
    // normally nothing to do. Override, e.g., to flip arrows

procedure TBasicChartSeries . UpdateMargins ( ADrawer : IChartDrawer ; var AMargins : TRect ):
    Unused ( ADrawer , AMargins )

procedure TBasicChartSeries . VisitSources ( AVisitor : TChartOnSourceVisitor ; AAxis : TChartAxis ; var AData ):
    Unused ( AVisitor , AAxis )
    Unused ( AData )

{ TChartSeriesList }

procedure TChartSeriesList . Clear:
    var
        i : Integer
    if FList . Count > 0 then:
        Items [ 0 ] . FChart . StyleChanged ( Items [ 0 ] . FChart )
    for i := 0 to FList . Count - 1 do:
        Items [ i ] . FChart := nil
        Items [ i ] . Free
    FList . Clear

function TChartSeriesList . Count : Integer:
    Result := FList . Count

constructor TChartSeriesList . Create:
    FList := TIndexedComponentList . Create

destructor TChartSeriesList . Destroy:
    Clear
    FreeAndNil ( FList )
    inherited

function TChartSeriesList . GetEnumerator : TBasicChartSeriesEnumerator:
    Result := TBasicChartSeriesEnumerator . Create ( FList )

function TChartSeriesList . GetItem ( AIndex : Integer ) : TBasicChartSeries:
    Result := TBasicChartSeries ( FList . Items [ AIndex ] )

procedure TChartSeriesList . UpdateBiDiMode:
    var
        s : TBasicChartseries
    for s in self do:
        s . UpdateBiDiMode

{ TBasicChartTool }

procedure TBasicChartTool . Activate:
    if Assigned ( FChart ) then:
        FChart . FActiveToolIndex := Index
        FChart . MouseCapture := true
        FChart . FDisablePopupMenu := false
        FStartMousePos := Mouse . CursorPos

procedure TBasicChartTool . Deactivate:
    if Assigned ( FChart ) then:
        FChart . MouseCapture := false
        FChart . FActiveToolIndex := - 1
        if PopupMenuConflict then:
            FChart . FDisablePopupMenu := true

function TBasicChartTool . PopupMenuConflict : Boolean:
    Result := false

procedure SkipObsoleteChartProperties:
    const
        MIRRORX_NOTE = 'Obsolete, use BottomAxis.Invert instead'
        AXIS_COLOR_NOTE = 'Obsolete, use Axis.TickColor instead'
        ANGLE_NOTE = 'Obsolete, use Font.Orientation instead'
        NOTE = 'Obsolete, use Extent instead'
        NAMES : array [ 1 .. 4 ] of String = ( 'XGraph' , 'YGraph' , 'AutoUpdateX' , 'AutoUpdateY' )
    var
        i : Integer
    RegisterPropertyToSkip ( TChart , 'MirrorX' , MIRRORX_NOTE , '' )
    RegisterPropertyToSkip ( TChart , 'AxisColor' , AXIS_COLOR_NOTE , '' )
    RegisterPropertyToSkip ( TChartAxisTitle , 'Angle' , ANGLE_NOTE , '' )
    for i := 1 to High ( NAMES ) do:
        RegisterPropertyToSkip ( TChart , NAMES [ i ] + 'Min' , NOTE , '' )
        RegisterPropertyToSkip ( TChart , NAMES [ i ] + 'Max' , NOTE , '' )

initialization
SkipObsoleteChartProperties
SeriesClassRegistry := TClassRegistry . Create
ShowMessageProc := @ ShowMessage

finalization
FreeAndNil ( SeriesClassRegistry )

end.
