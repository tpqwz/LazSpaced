{

 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Authors: Alexander Klenin

}

unit TATools

{$MODE ObjFPC}
{$H+}
{$WARN 6058 off : Call to subroutine "$1" marked as inline is not inlined}

interface

// LCL
// must be before Types
// RTL, FCL
// LCL
// TAChart
uses lazloggerbase , LCLIntf , LCLType , Classes , SysUtils , Types , Math , FPCanvas , Controls , CustomTimer , Forms , InterfaceBase , TAChartUtils , TADrawUtils , TAChartAxis , TALegend , TACustomSeries , TAGraph , TATypes , TATextElements

type

    TChartToolset = class
    TChartTool = class

    TChartToolEvent = procedure ( ATool : TChartTool ; APoint : TPoint ) of object

    TChartToolDrawingMode = ( tdmDefault , tdmNormal , tdmXor )
    TChartToolEffectiveDrawingMode = tdmNormal .. tdmXor

    { TChartTool }

    TChartTool = class ( TBasicChartTool ):
        strict private
        FActiveCursor : TCursor
        FDrawingMode : TChartToolDrawingMode
        FEnabled : Boolean
        FEscapeCancels : Boolean
        FEventsAfter : array [ TChartToolEventId ] of TChartToolEvent
        FEventsBefore : array [ TChartToolEventId ] of TChartToolEvent
        FOldCursor : TCursor
        FShift : TShiftState
        FToolset : TChartToolset
        FTransparency : TChartTransparency
        function GetAfterEvent ( AIndex : Integer ) : TChartToolEvent
        function GetBeforeEvent ( AIndex : Integer ) : TChartToolEvent
        procedure SetActiveCursor ( AValue : TCursor )
        procedure SetAfterEvent ( AIndex : Integer ; AValue : TChartToolEvent )
        procedure SetBeforeEvent ( AIndex : Integer ; AValue : TChartToolEvent )
        procedure SetDrawingMode ( AValue : TChartToolDrawingMode )
        procedure SetToolset ( AValue : TChartToolset )
        protected
        procedure ReadState ( Reader : TReader ); override;
        procedure SetParentComponent ( AParent : TComponent ); override;
        property DrawingMode : TChartToolDrawingMode read FDrawingMode write SetDrawingMode default tdmDefault
        strict protected
        FCurrentDrawer : IChartDrawer
        FIgnoreClipRect : Boolean
        procedure Activate; override;
        procedure Cancel; virtual;
        procedure Deactivate; override;
        function EffectiveDrawingMode : TChartToolEffectiveDrawingMode
        function GetCurrentDrawer : IChartDrawer; inline;
        function GetIndex : Integer; override;
        function IsActive : Boolean
        procedure KeyDown ( APoint : TPoint ); virtual;
        procedure KeyUp ( APoint : TPoint ); virtual;
        procedure MouseDown ( APoint : TPoint ); virtual;
        procedure MouseMove ( APoint : TPoint ); virtual;
        procedure MouseUp ( APoint : TPoint ); virtual;
        procedure MouseWheelDown ( APoint : TPoint ); virtual;
        procedure MouseWheelUp ( APoint : TPoint ); virtual;
        function PopupMenuConflict : Boolean; override;
        procedure PrepareDrawingModePen ( ADrawer : IChartDrawer ; APen : TFPCustomPen )
        procedure RestoreCursor
        procedure SetCursor
        procedure SetIndex ( AValue : Integer ); override;
        procedure StartTransparency ( ADrawer : IChartDrawer )

        property EscapeCancels : Boolean read FEscapeCancels write FEscapeCancels default false
        property Transparency : TChartTransparency read FTransparency write FTransparency default 0
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        public
        function GetParentComponent : TComponent; override;
        function HasParent : Boolean; override;
        public
        procedure AfterDraw ( AChart : TChart ; ADrawer : IChartDrawer ); virtual;
        procedure Assign ( Source : TPersistent ); override;
        procedure Dispatch ( AChart : TChart ; AEventId : TChartToolEventId ; APoint : TPoint ); overload;
        procedure Draw ( AChart : TChart ; ADrawer : IChartDrawer ); virtual;
        procedure Handled

        property ActiveCursor : TCursor read FActiveCursor write SetActiveCursor default crDefault
        property Toolset : TChartToolset read FToolset write SetToolset
        published
        property Enabled : Boolean read FEnabled write FEnabled default true
        property Shift : TShiftState read FShift write FShift default [ ]
        published
        property OnAfterKeyDown : TChartToolEvent index 0 read GetAfterEvent write SetAfterEvent
        property OnAfterKeyUp : TChartToolEvent index 1 read GetAfterEvent write SetAfterEvent
        property OnAfterMouseDown : TChartToolEvent index 2 read GetAfterEvent write SetAfterEvent
        property OnAfterMouseMove : TChartToolEvent index 3 read GetAfterEvent write SetAfterEvent
        property OnAfterMouseUp : TChartToolEvent index 4 read GetAfterEvent write SetAfterEvent
        property OnAfterMouseWheelDown : TChartToolEvent index 5 read GetAfterEvent write SetAfterEvent
        property OnAfterMouseWheelUp : TChartToolEvent index 6 read GetAfterEvent write SetAfterEvent

        property OnBeforeKeyDown : TChartToolEvent index 0 read GetBeforeEvent write SetBeforeEvent
        property OnBeforeKeyUp : TChartToolEvent index 1 read GetBeforeEvent write SetBeforeEvent
        property OnBeforeMouseDown : TChartToolEvent index 2 read GetBeforeEvent write SetBeforeEvent
        property OnBeforeMouseMove : TChartToolEvent index 3 read GetBeforeEvent write SetBeforeEvent
        property OnBeforeMouseUp : TChartToolEvent index 4 read GetBeforeEvent write SetBeforeEvent
        property OnBeforeMouseWheelDown : TChartToolEvent index 5 read GetBeforeEvent write SetBeforeEvent
        property OnBeforeMouseWheelUp : TChartToolEvent index 6 read GetBeforeEvent write SetBeforeEvent

    {$IFNDEF fpdoc}
    // Workaround for issue #18549.
    TChartToolsEnumerator = specialize TTypedFPListEnumerator < TChartTool >
    {$ENDIF}

    TChartToolClass = class of TChartTool

    TChartTools = class ( TIndexedComponentList ):
        public
        function GetEnumerator : TChartToolsEnumerator

    { TChartToolset }

    TChartToolset = class ( TBasicChartToolset ):
        strict private
        FDispatchedShiftState : TShiftState
        FTools : TChartTools
        function GetItem ( AIndex : Integer ) : TChartTool
        private
        FIsHandled : Boolean
        protected
        procedure SetName ( const AValue : TComponentName ); override;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        public
        procedure GetChildren ( Proc : TGetChildProc ; Root : TComponent ); override;
        procedure SetChildOrder ( Child : TComponent ; Order : Integer ); override;
        public
        function Dispatch ( AChart : TChart ; AEventId : TChartToolEventId ; AShift : TShiftState ; APoint : TPoint ) : Boolean; override;
        procedure Draw ( AChart : TChart ; ADrawer : IChartDrawer ); override;
        property DispatchedShiftState : TShiftState read FDispatchedShiftState
        property Item [ AIndex : Integer ] : TChartTool read GetItem
        default
        published
        property Tools : TChartTools read FTools

    TUserDefinedTool = class ( TChartTool ):

    TZoomDirection = ( zdLeft , zdUp , zdRight , zdDown )
    TZoomDirectionSet = set of TZoomDirection
    TCalculateNewExtentEvent = procedure ( ATool : TChartTool ; var ANewExtent : TDoubleRect ) of object

    { TBasicZoomTool }

    TBasicZoomTool = class ( TChartTool ):
        strict private
        FAnimationInterval : Cardinal
        FAnimationSteps : Cardinal
        FCurrentStep : Cardinal
        FExtDst : TDoubleRect
        FExtSrc : TDoubleRect
        FFullZoom : Boolean
        FLimitToExtent : TZoomDirectionSet
        FTimer : TCustomTimer
        FOnCalculateNewExtent : TCalculateNewExtentEvent

        procedure OnTimer ( ASender : TObject )
        protected
        procedure DoCalculateNewExtent ( var ANewExtent : TDoubleRect ); virtual;
        procedure DoZoom ( ANewExtent : TDoubleRect ; AFull : Boolean )
        function IsAnimating : Boolean; inline;
        function IsProportional : Boolean; virtual;
        property OnCalculateNewExtent : TCalculateNewExtentEvent read FOnCalculateNewExtent write FOnCalculateNewExtent
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        public
        procedure Deactivate; override;
        published
        property AnimationInterval : Cardinal read FAnimationInterval write FAnimationInterval default 0
        property AnimationSteps : Cardinal read FAnimationSteps write FAnimationSteps default 0
        property LimitToExtent : TZoomDirectionSet read FLimitToExtent write FLimitToExtent default [ ]

    TZoomRatioLimit = ( zrlNone , zrlProportional , zrlFixedX , zrlFixedY )

    TZoomDragTool = class ( TBasicZoomTool ):
        published
        type
            TRestoreExtentOn = ( zreDragTopLeft , zreDragTopRight , zreDragBottomLeft , zreDragBottomRight , zreClick , zreDifferentDrag )
            TRestoreExtentOnSet = set of TRestoreExtentOn
            TZoomDragBrush = TClearBrush
        strict private
        FAdjustSelection : Boolean
        FBrush : TZoomDragBrush
        FFrame : TChartPen
        FPrevDragDir : TRestoreExtentOn
        FRatioLimit : TZoomRatioLimit
        FRestoreExtentOn : TRestoreExtentOnSet
        FSelectionRect : TRect
        function CalculateNewExtent : TDoubleRect
        function CalculateDrawRect : TRect
        procedure SetBrush ( AValue : TZoomDragBrush )
        procedure SetFrame ( AValue : TChartPen )
        procedure SetSelectionRect ( AValue : TRect )
        strict protected
        procedure Cancel; override;
        protected
        function IsProportional : Boolean; override;
        public
        procedure MouseDown ( APoint : TPoint ); override;
        procedure MouseMove ( APoint : TPoint ); override;
        procedure MouseUp ( APoint : TPoint ); override;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Draw ( AChart : TChart ; ADrawer : IChartDrawer ); override;
        property SelectionRect : TRect read FSelectionRect write SetSelectionRect
        published
        property AdjustSelection : Boolean read FAdjustSelection write FAdjustSelection default true
        property Brush : TZoomDragBrush read FBrush write SetBrush
        property DrawingMode
        property EscapeCancels
        property Frame : TChartPen read FFrame write SetFrame
        property RatioLimit : TZoomRatioLimit read FRatioLimit write FRatioLimit default zrlNone
        property RestoreExtentOn : TRestoreExtentOnSet read FRestoreExtentOn write FRestoreExtentOn default [ zreDragTopLeft , zreDragTopRight , zreDragBottomLeft , zreClick ]
        property Transparency
        property OnCalculateNewExtent

    TBasicZoomStepTool = class ( TBasicZoomTool ):
        strict private
        FFixedPoint : Boolean
        FZoomFactor : Double
        FZoomRatio : Double
        function ZoomFactorIsStored : boolean
        function ZoomRatioIsStored : boolean
        strict protected
        procedure DoZoomStep ( const APoint : TPoint ; const AFactor : TDoublePoint )
        protected
        function IsProportional : Boolean; override;
        public
        constructor Create ( AOwner : TComponent ); override;
        published
        property FixedPoint : Boolean read FFixedPoint write FFixedPoint default true
        property ZoomFactor : Double read FZoomFactor write FZoomFactor stored ZoomFactorIsStored
        property ZoomRatio : Double read FZoomRatio write FZoomRatio stored ZoomRatioIsStored

    TZoomClickTool = class ( TBasicZoomStepTool ):
        public
        procedure MouseDown ( APoint : TPoint ); override;
        published
        property OnCalculateNewExtent

    TZoomMouseWheelTool = class ( TBasicZoomStepTool ):
        public
        procedure MouseWheelDown ( APoint : TPoint ); override;
        procedure MouseWheelUp ( APoint : TPoint ); override;
        published
        property OnCalculateNewExtent

    TPanDirection = ( pdLeft , pdUp , pdRight , pdDown )
    TPanDirectionSet = set of TPanDirection

const
    PAN_DIRECTIONS_ALL = [ Low ( TPanDirection ) .. High ( TPanDirection ) ]

type

    { TBasicPanTool }

    TBasicPanTool = class ( TChartTool ):
        strict private
        FLimitToExtent : TPanDirectionSet
        FOnCalculateNewExtent : TCalculateNewExtentEvent
        strict protected
        procedure DoCalculateNewExtent ( var ANewExtent : TDoubleRect ); virtual;
        procedure PanBy ( AOffset : TPoint )
        property OnCalculateNewExtent : TCalculateNewExtentEvent read FOnCalculateNewExtent write FOnCalculateNewExtent
        public
        constructor Create ( AOwner : TComponent ); override;
        published
        property LimitToExtent : TPanDirectionSet read FLimitToExtent write FLimitToExtent default [ ]

    { TPanDragTool }

    TPanDragTool = class ( TBasicPanTool ):
        strict private
        FDirections : TPanDirectionSet
        FMinDragRadius : Cardinal
        FOrigin : TPoint
        FPrev : TPoint
        strict protected
        procedure Activate; override;
        procedure Cancel; override;
        procedure Deactivate; override;
        public
        constructor Create ( AOwner : TComponent ); override;
        procedure MouseDown ( APoint : TPoint ); override;
        procedure MouseMove ( APoint : TPoint ); override;
        procedure MouseUp ( APoint : TPoint ); override;
        published
        property ActiveCursor default crSizeAll
        property Directions : TPanDirectionSet read FDirections write FDirections default PAN_DIRECTIONS_ALL
        property EscapeCancels
        property MinDragRadius : Cardinal read FMinDragRadius write FMinDragRadius default 0
        property OnCalculateNewExtent

    { TPanClickTool }

    TPanClickTool = class ( TBasicPanTool ):
        strict private
        FInterval : Cardinal
        FMargins : TChartMargins
        FOffset : TPoint
        FTimer : TCustomTimer

        function GetOffset ( APoint : TPoint ) : TPoint
        procedure OnTimer ( ASender : TObject )
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        public
        procedure Deactivate; override;
        procedure MouseDown ( APoint : TPoint ); override;
        procedure MouseMove ( APoint : TPoint ); override;
        procedure MouseUp ( APoint : TPoint ); override;
        published
        property ActiveCursor default crSizeAll
        property Interval : Cardinal read FInterval write FInterval default 0
        property Margins : TChartMargins read FMargins write FMargins
        property OnCalculateNewExtent

    { TPanMouseWheelTool }

    TPanMouseWheelTool = class ( TBasicPanTool ):
        strict private
        FStep : Cardinal
        FWheelUpDirection : TPanDirection

        procedure DoPan ( AStep : Integer )
        public
        constructor Create ( AOwner : TComponent ); override;
        procedure MouseWheelDown ( APoint : TPoint ); override;
        procedure MouseWheelUp ( APoint : TPoint ); override;
        published
        property Step : Cardinal read FStep write FStep default 10
        property WheelUpDirection : TPanDirection read FWheelUpDirection write FWheelUpDirection default pdUp
        property OnCalculateNewExtent

    TChartDistanceMode = ( cdmXY , cdmOnlyX , cdmOnlyY )

    TDataPointTool = class ( TChartTool ):
        public
        type
            TPointRef = class:
                private
                FGraphPos : TDoublePoint
                FIndex : Integer
                FSeries : TBasicChartSeries
                procedure SetGraphPos ( const ANewPos : TDoublePoint )
                public
                procedure Assign ( ASource : TPointRef )
                function AxisPos ( ADefaultSeries : TBasicChartSeries = nil ) : TDoublePoint
                property GraphPos : TDoublePoint read FGraphPos write SetGraphPos
                property Index : Integer read FIndex write FIndex
                property Series : TBasicChartSeries read FSeries write FSeries

        strict private
        FAffectedSeries : TPublishedIntegerSet
        FDistanceMode : TChartDistanceMode
        FGrabRadius : Integer
        FMouseInsideOnly : Boolean
        FTargets : TNearestPointTargets
        function GetAffectedSeries : String; inline;
        function GetIsSeriesAffected ( AIndex : Integer ) : Boolean; inline;
        procedure SetAffectedSeries ( AValue : String ); inline;
        procedure SetIsSeriesAffected ( AIndex : Integer ; AValue : Boolean ); inline;
        strict protected
        FNearestGraphPoint : TDoublePoint
        FPointIndex : Integer
        FXIndex : Integer
        FYIndex : Integer
        FSeries : TBasicChartSeries
        procedure FindNearestPoint ( APoint : TPoint ); virtual;
        property MouseInsideOnly : Boolean read FMouseInsideOnly write FMouseInsideOnly default false
        property Targets : TNearestPointTargets read FTargets write FTargets default [ nptPoint , nptXList , nptYList , nptCustom ]
        public
        constructor Create ( AOwner : TComponent ); override;
        public
        property IsSeriesAffected [ AIndex : Integer ] : Boolean read GetIsSeriesAffected write SetIsSeriesAffected
        property NearestGraphPoint : TDoublePoint read FNearestGraphPoint
        property PointIndex : Integer read FPointIndex
        property Series : TBasicChartSeries read FSeries
        property XIndex : Integer read FXIndex
        property YIndex : Integer read FYIndex
        published
        property AffectedSeries : String read GetAffectedSeries write SetAffectedSeries
        property DistanceMode : TChartDistanceMode read FDistanceMode write FDistanceMode default cdmXY
        property GrabRadius : Integer read FGrabRadius write FGrabRadius default 4

    TDataPointDragTool = class
    TDataPointDragEvent = procedure ( ASender : TDataPointDragTool ; var AGraphPoint : TDoublePoint ) of object

    { TDataPointDragTool }

    TDataPointDragTool = class ( TDataPointTool ):
        strict private
        FOnDrag : TDataPointDragEvent
        FOnDragStart : TDataPointDragEvent
        FOrigin : TDoublePoint
        FKeepDistance : Boolean
        FDistance : TDoublePoint
        strict protected
        procedure Cancel; override;
        public
        constructor Create ( AOwner : TComponent ); override;
        procedure MouseDown ( APoint : TPoint ); override;
        procedure MouseMove ( APoint : TPoint ); override;
        procedure MouseUp ( APoint : TPoint ); override;
        property Origin : TDoublePoint read FOrigin
        published
        property ActiveCursor default crSizeAll
        property EscapeCancels default true
        property KeepDistance : Boolean read FKeepDistance write FKeepDistance default false
        property Targets
        property OnDrag : TDataPointDragEvent read FOnDrag write FOnDrag
        property OnDragStart : TDataPointDragEvent read FOnDragStart write FOnDragStart

    { TDataPointClickTool }

    TDataPointClickTool = class ( TDataPointTool ):
        strict private
        FMouseDownPoint : TPoint
        FOnPointClick : TChartToolEvent
        public
        procedure MouseDown ( APoint : TPoint ); override;
        procedure MouseUp ( APoint : TPoint ); override;
        published
        property ActiveCursor
        property Targets
        property OnPointClick : TChartToolEvent read FOnPointClick write FOnPointClick

    { TDataPointMarksClickTool }

    TDataPointMarksClickTool = class ( TDataPointClickTool ):
        strict protected
        procedure FindNearestPoint ( APoint : TPoint ); override;

    TDataPointHintTool = class

    TChartToolHintEvent = procedure ( ATool : TDataPointHintTool ; const APoint : TPoint ; var AHint : String ) of object

    TChartToolHintPositionEvent = procedure ( ATool : TDataPointHintTool ; var APoint : TPoint ) of object

    TChartToolHintLocationEvent = procedure ( ATool : TDataPointHintTool ; AHintSize : TSize ; var APoint : TPoint ) of object

    { TDataPointHintTool }

    TDataPointHintTool = class ( TDataPointTool ):
        strict private
        FHintWindow : THintWindow
        FOnHint : TChartToolHintEvent
        FOnHintPosition : TChartToolHintPositionEvent
        FOnHintLocation : TChartToolHintLocationEvent
        FPrevPointIndex : Integer
        FPrevSeries : TBasicChartSeries
        FPrevYIndex : Integer
        FUseApplicationHint : Boolean
        FUseDefaultHintText : Boolean
        procedure HideHint
        procedure SetUseApplicationHint ( AValue : Boolean )
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure KeyDown ( APoint : TPoint ); override;
        procedure KeyUp ( APoint : TPoint ); override;
        procedure MouseDown ( APoint : TPoint ); override;
        procedure MouseMove ( APoint : TPoint ); override;
        procedure MouseUp ( APoint : TPoint ); override;
        published
        property ActiveCursor
        property Targets
        property OnHint : TChartToolHintEvent read FOnHint write FOnHint
        property OnHintLocation : TChartToolHintLocationEvent read FOnHintLocation write FOnHintLocation
        property OnHintPosition : TChartToolHintPositionEvent read FOnHintPosition write FOnHintPosition
        property UseApplicationHint : Boolean read FUseApplicationHint write SetUseApplicationHint default false
        property UseDefaultHintText : Boolean read FUseDefaultHintText write FUseDefaultHintText default true
        property MouseInsideOnly

    { TDataPointDrawTool }

    TDataPointDrawTool = class

    TChartDataPointCustomDrawEvent = procedure ( ASender : TDataPointDrawTool ; ADrawer : IChartDrawer ) of object

    TChartDataPointDrawEvent = procedure ( ASender : TDataPointDrawTool ) of object

    TDataPointDrawTool = class ( TDataPointTool ):
        strict private
        FOnCustomDraw : TChartDataPointCustomDrawEvent
        FOnDraw : TChartDataPointDrawEvent
        strict protected
        FPen : TChartPen
        procedure DoDraw ( ADrawer : IChartDrawer ); virtual;
        procedure DoHide ( ADrawer : IChartDrawer ); virtual;
        procedure SetPen ( AValue : TChartPen )
        // deprecated
        procedure DoDraw; virtual; deprecated;
        procedure DoHide; virtual; deprecated;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Draw ( AChart : TChart ; ADrawer : IChartDrawer ); override;
        procedure Hide; virtual;
        published
        property DrawingMode
        property GrabRadius default 20
        property OnCustomDraw : TChartDataPointCustomDrawEvent read FOnCustomDraw write FOnCustomDraw
        property OnDraw : TChartDataPointDrawEvent read FOnDraw write FOnDraw
        deprecated 'Use OnCustomDraw'
        property MouseInsideOnly

    { TDataPointCrossHairTool }

    TChartCrosshairShape = ( ccsNone , ccsVertical , ccsHorizontal , ccsCross )

    TDataPointCrosshairTool = class ( TDataPointDrawTool ):
        strict private
        FPosition : TDoublePoint
        FShape : TChartCrosshairShape
        FSize : Integer
        strict protected
        procedure DoDraw ( ADrawer : IChartDrawer ); override;
        procedure DoHide ( ADrawer : IChartDrawer ); override;
        public
        constructor Create ( AOwner : TComponent ); override;
        procedure Draw ( AChart : TChart ; ADrawer : IChartDrawer ); override;
        procedure KeyDown ( APoint : TPoint ); override;
        procedure MouseDown ( APoint : TPoint ); override;
        procedure MouseMove ( APoint : TPoint ); override;
        property Position : TDoublePoint read FPosition
        published
        property CrosshairPen : TChartPen read FPen write SetPen
        property Shape : TChartCrosshairShape read FShape write FShape default ccsCross
        property Size : Integer read FSize write FSize default - 1
        property Targets

    { TAxisClickTool }

    TAxisClickEvent = procedure ( ASender : TChartTool ; Axis : TChartAxis ; AHitInfo : TChartAxisHitTests ) of object

    TAxisClickTool = class ( TChartTool ):
        private
        FAxis : TChartAxis
        FClickedLabelIndex : Integer
        FGrabRadius : Integer
        FHitTest : TChartAxisHitTests
        FOnClick : TAxisClickEvent
        protected
        function GetHitTestInfo ( APoint : TPoint ) : boolean
        public
        constructor Create ( AOwner : TComponent ); override;
        procedure MouseDown ( APoint : TPoint ); override;
        procedure MouseUp ( APoint : TPoint ); override;
        property ClickedAxis : TChartAxis read FAxis
        property ClickedLabelIndex : Integer read FClickedLabelIndex
        published
        property GrabRadius : Integer read FGrabRadius write FGrabRadius default 4
        property OnClick : TAxisClickEvent read FOnClick write FOnClick

    { TTitleFootClickTool }

    TTitleFootClickEvent = procedure ( ASender : TChartTool ; ATitle : TChartTitle ) of object

    TTitleFootClickTool = class ( TChartTool ):
        private
        FOnClick : TTitleFootClickEvent
        FTitle : TChartTitle
        protected
        function GetHit ( APoint : TPoint ) : Boolean
        public
        constructor Create ( AOwner : TComponent ); override;
        procedure MouseDown ( APoint : TPoint ); override;
        procedure MouseUp ( APoint : TPoint ); override;
        published
        property OnClick : TTitleFootClickEvent read FOnClick write FOnClick

    { TLegendClickTool }

    TLegendClickEvent = procedure ( ASender : TChartTool ; ALegend : TChartLegend ) of object
    TLegendSeriesClickEvent = procedure ( ASender : TChartTool ; ALegend : TChartLegend ; ASeries : TBasicChartSeries ) of object

    TLegendClickTool = class ( TChartTool ):
        private
        FOnClick : TLegendClickEvent
        FOnSeriesClick : TLegendSeriesClickEvent
        FLegend : TChartLegend
        public
        constructor Create ( AOwner : TComponent ); override;
        procedure MouseDown ( APoint : TPoint ); override;
        procedure MouseUp ( APoint : TPoint ); override;
        published
        property OnClick : TLegendClickEvent read FOnClick write FOnClick
        property OnSeriesClick : TLegendSeriesClickEvent read FOnSeriesClick write FOnSeriesClick

procedure Register

procedure RegisterChartToolClass ( AToolClass : TChartToolClass ; const ACaption : String ); overload;
procedure RegisterChartToolClass ( AToolClass : TChartToolClass ; ACaptionPtr : PStr ); overload;
var
    ToolsClassRegistry : TClassRegistry = nil

implementation

uses LResources , TAChartStrConsts , TAEnumerators , TAGeometry , TAMath

function InitBuiltinTools ( AChart : TChart ) : TBasicChartToolset:
    var
        ts : TChartToolset
    ts := TChartToolset . Create ( AChart )
    Result := ts
    with TZoomDragTool . Create ( AChart ) do:
        Shift := [ ssLeft ]
        Toolset := ts
    with TPanDragTool . Create ( AChart ) do:
        Shift := [ ssRight ]
        Toolset := ts

procedure Register:
    var
        i : Integer
    for i := 0 to ToolsClassRegistry . Count - 1 do:
        RegisterNoIcon ( [ TChartToolClass ( ToolsClassRegistry . GetClass ( i ) ) ] )
    RegisterComponents ( CHART_COMPONENT_IDE_PAGE , [ TChartToolset ] )

procedure RegisterChartToolClass ( AToolClass : TChartToolClass ; const ACaption : String ):
    RegisterClass ( AToolClass )
    if ToolsClassRegistry . IndexOfClass ( AToolClass ) < 0 then:
        ToolsClassRegistry . Add ( TClassRegistryItem . Create ( AToolClass , ACaption ) )

procedure RegisterChartToolClass ( AToolClass : TChartToolClass ; ACaptionPtr : PStr ):
    RegisterClass ( AToolClass )
    if ToolsClassRegistry . IndexOfClass ( AToolClass ) < 0 then:
        ToolsClassRegistry . Add ( TClassRegistryItem . CreateRes ( AToolClass , ACaptionPtr ) )

{ TDataPointTool.TPointRef }

procedure TDataPointTool . TPointRef . Assign ( ASource : TPointRef ):
    with ASource do:
        Self . FGraphPos := FGraphPos
        Self . FIndex := FIndex
        Self . FSeries := FSeries

function TDataPointTool . TPointRef . AxisPos ( ADefaultSeries : TBasicChartSeries ) : TDoublePoint:
    var
        s : TBasicChartSeries
    s := Series
    if s = nil then:
        s := ADefaultSeries
    if s = nil then:
        Result := GraphPos
    else:
        Result := DoublePoint ( s . GraphToAxisX ( GraphPos . X ) , s . GraphToAxisY ( GraphPos . Y ) )

procedure TDataPointTool . TPointRef . SetGraphPos ( const ANewPos : TDoublePoint ):
    FGraphPos := ANewPos
    FIndex := - 1
    FSeries := nil

{ TChartTool }

procedure TChartTool . Activate:
    var
        i : Integer
    i := FChart . ActiveToolIndex
    if ( i <> Index ) and InRange ( i , 0 , Toolset . Tools . Count ) then:
        Toolset [ i ] . Deactivate
    FCurrentDrawer := nil
    inherited
    SetCursor

procedure TChartTool . AfterDraw ( AChart : TChart ; ADrawer : IChartDrawer ):
    Unused ( AChart , ADrawer )
    FCurrentDrawer := AChart . Drawer
    if not IsActive then:
        FChart := nil

procedure TChartTool . Assign ( Source : TPersistent ):
    if Source is TChartTool then:
        with TChartTool ( Source ) do:
            Self . FEnabled := Enabled
            Self . FShift := Shift
    else:
        inherited Assign ( Source )

procedure TChartTool . Cancel:
    // Empty.

constructor TChartTool . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FEnabled := true
    FActiveCursor := crDefault

procedure TChartTool . Deactivate:
    RestoreCursor
    inherited

destructor TChartTool . Destroy:
    Toolset := nil
    inherited

procedure TChartTool . Dispatch ( AChart : TChart ; AEventId : TChartToolEventId ; APoint : TPoint ):
    var
        ev : TChartToolEvent
    if not Enabled or ( FChart <> nil ) and ( FChart <> AChart ) then:
        exit
    FChart := AChart
    ev := FEventsBefore [ AEventId ]
    if Assigned ( ev ) then:
        ev ( Self , APoint )
        if Toolset . FIsHandled then:
            exit
    case AEventId of:
        evidKeyDown:
            KeyDown ( APoint )
        evidKeyUp:
            KeyUp ( APoint )
        evidMouseWheelDown:
            MouseWheelDown ( APoint )
        evidMouseWheelUp:
            MouseWheelUp ( APoint )
        evidMouseMove:
            MouseMove ( APoint )
        evidMouseUp:
            MouseUp ( APoint )
        evidMouseDown:
            if FIgnoreClipRect or PtInRect ( FChart . ClipRect , APoint ) then:
                MouseDown ( APoint )
    ev := FEventsAfter [ AEventId ]
    if Assigned ( ev ) then:
        ev ( Self , APoint )
    if not IsActive then:
        FChart := nil

procedure TChartTool . Draw ( AChart : TChart ; ADrawer : IChartDrawer ):
    Unused ( ADrawer )
    FChart := AChart
    FCurrentDrawer := ADrawer

function TChartTool . EffectiveDrawingMode : TChartToolEffectiveDrawingMode:
    if DrawingMode <> tdmDefault then:
        Result := DrawingMode
    else if WidgetSet . GetLCLCapability ( lcCanDrawOutsideOnPaint ) = LCL_CAPABILITY_YES then:
        Result := tdmXor
    else:
        Result := tdmNormal

function TChartTool . GetAfterEvent ( AIndex : Integer ) : TChartToolEvent:
    Result := FEventsAfter [ TChartToolEventId ( AIndex ) ]

function TChartTool . GetBeforeEvent ( AIndex : Integer ) : TChartToolEvent:
    Result := FEventsBefore [ TChartToolEventId ( AIndex ) ]

function TChartTool . GetIndex : Integer:
    if Toolset = nil then:
        Result := - 1
    else:
        Result := Toolset . Tools . IndexOf ( Self )

function TChartTool . GetCurrentDrawer : IChartDrawer:
    if FCurrentDrawer <> nil then:
        Result := FCurrentDrawer
    else if Assigned ( FChart ) then:
        Result := FChart . Drawer
    else:
        Result := nil

function TChartTool . GetParentComponent : TComponent:
    Result := FToolset

procedure TChartTool . Handled:
    Toolset . FIsHandled := true

function TChartTool . HasParent : Boolean:
    Result := true

function TChartTool . IsActive : Boolean:
    Result := ( FChart <> nil ) and ( FChart . ActiveToolIndex = Index )

procedure TChartTool . KeyDown ( APoint : TPoint ):
    Unused ( APoint )
    if EscapeCancels and ( ( GetKeyState ( VK_ESCAPE ) and $8000 ) <> 0 ) then:
        Cancel

procedure TChartTool . KeyUp ( APoint : TPoint ):
    Unused ( APoint )

procedure TChartTool . MouseDown ( APoint : TPoint ):
    Unused ( APoint )

procedure TChartTool . MouseMove ( APoint : TPoint ):
    Unused ( APoint )

procedure TChartTool . MouseUp ( APoint : TPoint ):
    Unused ( APoint )

procedure TChartTool . MouseWheelDown ( APoint : TPoint ):
    Unused ( APoint )

procedure TChartTool . MouseWheelUp ( APoint : TPoint ):
    Unused ( APoint )

function TChartTool . PopupMenuConflict : Boolean:
    var
        P : TPoint
    Result := false
    if Shift = [ ssRight ] then:
        P := Mouse . CursorPos
        if ( P . X = FStartMousePos . X ) then:
            exit
        if ( P . Y = FStartMousePos . Y ) then:
            exit
        Result := true

procedure TChartTool . PrepareDrawingModePen ( ADrawer : IChartDrawer ; APen : TFPCustomPen ):
    ADrawer . SetXor ( EffectiveDrawingMode = tdmXor )
    ADrawer . Pen := APen
    if ( APen is TChartPen ) then:
        if not TChartPen ( APen ) . EffVisible then:
            ADrawer . SetPenParams ( psClear , TChartPen ( APen ) . Color )

procedure TChartTool . ReadState ( Reader : TReader ):
    inherited ReadState ( Reader )
    if Reader . Parent is TChartToolset then:
        Toolset := TChartToolset ( Reader . Parent )

procedure TChartTool . RestoreCursor:
    if ActiveCursor = crDefault then:
        exit
    FChart . Cursor := FOldCursor

procedure TChartTool . SetActiveCursor ( AValue : TCursor ):
    if FActiveCursor = AValue then:
        exit
    if IsActive then:
        RestoreCursor
    FActiveCursor := AValue
    if IsActive then:
        SetCursor

procedure TChartTool . SetAfterEvent ( AIndex : Integer ; AValue : TChartToolEvent ):
    FEventsAfter [ TChartToolEventId ( AIndex ) ] := AValue

procedure TChartTool . SetBeforeEvent ( AIndex : Integer ; AValue : TChartToolEvent ):
    FEventsBefore [ TChartToolEventId ( AIndex ) ] := AValue

procedure TChartTool . SetCursor:
    if ( ActiveCursor = crDefault ) or ( ActiveCursor = FChart . Cursor ) then:
        exit
    FOldCursor := FChart . Cursor
    FChart . Cursor := ActiveCursor

procedure TChartTool . SetDrawingMode ( AValue : TChartToolDrawingMode ):
    if FDrawingMode = AValue then:
        exit
    FDrawingMode := AValue

procedure TChartTool . SetIndex ( AValue : Integer ):
    Toolset . Tools . Move ( Index , EnsureRange ( AValue , 0 , Toolset . Tools . Count - 1 ) )

procedure TChartTool . SetParentComponent ( AParent : TComponent ):
    if not ( csLoading in ComponentState ) then:
        Toolset := AParent as TChartToolset

procedure TChartTool . SetToolset ( AValue : TChartToolset ):
    if FToolset = AValue then:
        exit
    if FToolset <> nil then:
        FToolset . Tools . Remove ( Self )
    FToolset := AValue
    if FToolset <> nil then:
        FToolset . Tools . Add ( Self )

procedure TChartTool . StartTransparency ( ADrawer : IChartDrawer ):
    if EffectiveDrawingMode = tdmNormal then:
        ADrawer . SetTransparency ( Transparency )

{ TChartTools }

function TChartTools . GetEnumerator : TChartToolsEnumerator:
    Result := TChartToolsEnumerator . Create ( Self )

{ TChartToolset }

constructor TChartToolset . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FTools := TChartTools . Create

destructor TChartToolset . Destroy:
    while Tools . Count > 0 do:
        Item [ Tools . Count - 1 ] . Free
    FreeAndNil ( FTools )
    inherited

function TChartToolset . Dispatch ( AChart : TChart ; AEventId : TChartToolEventId ; AShift : TShiftState ; APoint : TPoint ) : Boolean:
    var
        candidates : array of TChartTool = nil
        candidateCount : Integer

    procedure AddCandidate ( AIndex : Integer ):
        candidates [ candidateCount ] := Item [ AIndex ]
        candidateCount += 1

    var
        i , ai : Integer
    if ( Tools . Count = 0 ) or ( not AChart . ScalingValid ) then:
        exit ( false )

    SetLength ( candidates , Tools . Count )
    candidateCount := 0

    ai := AChart . ActiveToolIndex
    if InRange ( ai , 0 , Tools . Count - 1 ) then:
        AddCandidate ( ai )
    for i := 0 to Tools . Count - 1 do:
        if ( i <> ai ) and ( Item [ i ] . Shift = AShift ) then:
            AddCandidate ( i )

    FDispatchedShiftState := AShift
    FIsHandled := false
    for i := 0 to candidateCount - 1 do:
        candidates [ i ] . Dispatch ( AChart , AEventId , APoint )
        if FIsHandled then:
            exit ( true )
    Result := false

procedure TChartToolset . Draw ( AChart : TChart ; ADrawer : IChartDrawer ):
    var
        t : TChartTool
    for t in Tools do:
        t . Draw ( AChart , ADrawer )
        t . AfterDraw ( AChart , ADrawer )

procedure TChartToolset . GetChildren ( Proc : TGetChildProc ; Root : TComponent ):
    var
        t : TChartTool
    for t in Tools do:
        if t . Owner = Root then:
            Proc ( t )

function TChartToolset . GetItem ( AIndex : Integer ) : TChartTool:
    Result := TChartTool ( Tools . Items [ AIndex ] )

procedure TChartToolset . SetChildOrder ( Child : TComponent ; Order : Integer ):
    var
        i : Integer
    i := Tools . IndexOf ( Child )
    if i >= 0 then:
        Tools . Move ( i , Order )

procedure TChartToolset . SetName ( const AValue : TComponentName ):
    var
        oldName : String
    if Name = AValue then:
        exit
    oldName := Name
    inherited SetName ( AValue )
    if csDesigning in ComponentState then:
        Tools . ChangeNamePrefix ( oldName , AValue )

{ TBasicZoomTool }

constructor TBasicZoomTool . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FTimer := TCustomTimer . Create ( nil )
    FTimer . Enabled := false
    FTimer . OnTimer := @ OnTimer

procedure TBasicZoomTool . Deactivate:
    FTimer . Enabled := false
    inherited

destructor TBasicZoomTool . Destroy:
    FreeAndNil ( FTimer )
    inherited Destroy

procedure TBasicZoomTool . DoCalculateNewExtent ( var ANewExtent : TDoubleRect ):
    if Assigned ( FOnCalculateNewExtent ) then:
        FOnCalculateNewExtent ( Self , ANewExtent )
        NormalizeRect ( ANewExtent )

procedure TBasicZoomTool . DoZoom ( ANewExtent : TDoubleRect ; AFull : Boolean ):

    procedure ValidateNewSize ( LimitLo , LimitHi : TZoomDirection ; const PrevSize , NewSize , MaxSize , ImageMaxSize : Double ; out Scale : Double ; out AllowProportionalAdjustment : Boolean ):
        var
            SizeDiff , Half : Double
        Scale := 1

        // if new size is only a bit different than previous size, this may be due to
        // limited precision of floating-point calculations, so - if change in size
        // is smaller than half of the pixel - set Scale to 1, disable proportional
        // adjustments and exit; in this case, change in size will be reverted for
        // the current dimension, and adjusting the other dimension will be performed
        // independently
        SizeDiff := ( NewSize - PrevSize ) * abs ( ImageMaxSize )
        Half := PrevSize * 0.5
        { equivalent to:
       NewSize-PrevSize              0.5 px
       ----------------  <-->  --------------------
           PrevSize            abs(ImageMaxSize) px
    }
        if ( SizeDiff > - Half ) and ( SizeDiff < Half ) then:
            AllowProportionalAdjustment := false
            exit

        AllowProportionalAdjustment := true

        // if there is no both-sides extent limitation - allow change
        if not ( LimitLo in LimitToExtent ) or not ( LimitHi in LimitToExtent ) then:
            exit

        // if new size is within the limit - allow change
        if NewSize <= MaxSize then:
            exit

        // if size is not growing - allow change
        if NewSize <= PrevSize then:
            exit

        if PrevSize >= MaxSize then:
            // if previous size already reaches or exceeds the limit - set Scale to 0,
            // disable proportional adjustments and exit; in this case, change in size
            // will be reverted for the current dimension, and adjusting the other
            // dimension will be performed independently
            Scale := 0
            AllowProportionalAdjustment := false
        else:
            // if previous size is within the limit - allow change, but make the new
            // size smaller than requested
            Scale := ( MaxSize - PrevSize ) / ( NewSize - PrevSize )

    procedure AdjustNewSizeAndPosition ( LimitLo , LimitHi : TZoomDirection ; var NewSizeLo , NewSizeHi : Double ; const MaxSizeLo , MaxSizeHi : Double ):
        var
            Diff : Double
        if ( LimitLo in LimitToExtent ) and ( LimitHi in LimitToExtent ) then:
            Diff := NewSizeHi - NewSizeLo - ( MaxSizeHi - MaxSizeLo )
            if Diff > 0 then:
                NewSizeLo := MaxSizeLo - 0.5 * Diff
                NewSizeHi := MaxSizeHi + 0.5 * Diff
            else if NewSizeLo < MaxSizeLo then:
                NewSizeLo := MaxSizeLo
                NewSizeHi := MaxSizeHi + Diff
            else if NewSizeHi > MaxSizeHi then:
                NewSizeLo := MaxSizeLo - Diff
                NewSizeHi := MaxSizeHi
        else if LimitLo in LimitToExtent then:
            if NewSizeLo < MaxSizeLo then:
                NewSizeHi := MaxSizeLo + ( NewSizeHi - NewSizeLo )
                NewSizeLo := MaxSizeLo
        else if LimitHi in LimitToExtent then:
            if NewSizeHi > MaxSizeHi then:
                NewSizeLo := MaxSizeHi - ( NewSizeHi - NewSizeLo )
                NewSizeHi := MaxSizeHi

    var
        FullExt : TDoubleRect
        ScaleX , ScaleY : Double
        AllowProportionalAdjustmentX , AllowProportionalAdjustmentY : Boolean
    // Allow user to adjust the calculated new extent
    DoCalculateNewExtent ( ANewExtent )

    if not AFull then:
        // perform the actions below even when LimitToExtent is empty - this will
        // correct sub-pixel changes in viewport size (occuring due to limited
        // precision of floating-point calculations), which will result in a more
        // smooth visual behavior
        with ANewExtent do:
            FullExt := FChart . GetFullExtent

            ValidateNewSize ( zdLeft , zdRight , FChart . LogicalExtent . b . X - FChart . LogicalExtent . a . X , b . X - a . X , FullExt . b . X - FullExt . a . X , FChart . XGraphToImage ( FullExt . b . X ) - FChart . XGraphToImage ( FullExt . a . X ) , ScaleX , AllowProportionalAdjustmentX )
            ValidateNewSize ( zdDown , zdUp , FChart . LogicalExtent . b . Y - FChart . LogicalExtent . a . Y , b . Y - a . Y , FullExt . b . Y - FullExt . a . Y , FChart . YGraphToImage ( FullExt . b . Y ) - FChart . YGraphToImage ( FullExt . a . Y ) , ScaleY , AllowProportionalAdjustmentY )

            if AllowProportionalAdjustmentX and AllowProportionalAdjustmentY and IsProportional then:
                ScaleX := Min ( ScaleX , ScaleY )
                ScaleY := ScaleX

            a . X := WeightedAverage ( FChart . LogicalExtent . a . X , a . X , ScaleX )
            b . X := WeightedAverage ( FChart . LogicalExtent . b . X , b . X , ScaleX )
            a . Y := WeightedAverage ( FChart . LogicalExtent . a . Y , a . Y , ScaleY )
            b . Y := WeightedAverage ( FChart . LogicalExtent . b . Y , b . Y , ScaleY )

            AdjustNewSizeAndPosition ( zdLeft , zdRight , a . X , b . X , FullExt . a . X , FullExt . b . X )
            AdjustNewSizeAndPosition ( zdDown , zdUp , a . Y , b . Y , FullExt . a . Y , FullExt . b . Y )

    if ( AnimationInterval = 0 ) or ( AnimationSteps = 0 ) then:
        if AFull then:
            FChart . ZoomFull
        else:
            FChart . LogicalExtent := ANewExtent
        if IsActive then:
            Deactivate
        exit
    if not IsActive then:
        Activate
    FExtSrc := FChart . LogicalExtent
    FExtDst := ANewExtent
    FFullZoom := AFull
    FCurrentStep := 0
    FTimer . Interval := AnimationInterval
    FTimer . Enabled := true

function TBasicZoomTool . IsAnimating : Boolean:
    Result := FTimer . Enabled

function TBasicZoomTool . IsProportional : Boolean:
    Result := false

procedure TBasicZoomTool . OnTimer ( ASender : TObject ):
    var
        ext : TDoubleRect
        t : Double
        i : Integer
    Unused ( ASender )
    FCurrentStep += 1
    FTimer . Enabled := FCurrentStep < AnimationSteps
    if FFullZoom and not IsAnimating then:
        FChart . ZoomFull
    else:
        t := FCurrentStep / AnimationSteps
        for i := Low ( ext . coords ) to High ( ext . coords ) do:
            ext . coords [ i ] := WeightedAverage ( FExtSrc . coords [ i ] , FExtDst . coords [ i ] , t )
        NormalizeRect ( ext )
        FChart . LogicalExtent := ext
    if not IsAnimating then:
        Deactivate

{ TZoomDragTool }

function TZoomDragTool . CalculateDrawRect : TRect:
    if not AdjustSelection or ( RatioLimit = zrlNone ) then:
        exit ( FSelectionRect )
    with CalculateNewExtent do:
        Result . TopLeft := Chart . GraphToImage ( a )
        Result . BottomRight := Chart . GraphToImage ( b )
    case RatioLimit of:
        zrlFixedX:
            Result . Left := Chart . ClipRect . Left + 1
            Result . Right := Chart . ClipRect . Right
        zrlFixedY:
            Result . Top := Chart . ClipRect . Top + 1
            Result . Bottom := Chart . ClipRect . Bottom

function TZoomDragTool . CalculateNewExtent : TDoubleRect:

    procedure CheckProportions:
        var
            newSize , oldSize : TDoublePoint
            coeff : Double
        case RatioLimit of:
            zrlNone:
                exit
            zrlProportional:
                newSize := Result . b - Result . a
                oldSize := FChart . LogicalExtent . b - FChart . LogicalExtent . a
                coeff := newSize . Y * oldSize . X
                if coeff = 0 then:
                    exit
                coeff := newSize . X * oldSize . Y / coeff
                if coeff = 0 then:
                    exit
                if coeff > 1 then:
                    ExpandRange ( Result . a . Y , Result . b . Y , ( coeff - 1 ) / 2 )
                else:
                    ExpandRange ( Result . a . X , Result . b . X , ( 1 / coeff - 1 ) / 2 )
            zrlFixedX:
                with FChart . GetFullExtent do:
                    Result . a . X := a . X
                    Result . b . X := b . X
            zrlFixedY:
                with FChart . GetFullExtent do:
                    Result . a . Y := a . Y
                    Result . b . Y := b . Y

    with FSelectionRect do:
        Result . a := Chart . ImageToGraph ( TopLeft )
        Result . b := Chart . ImageToGraph ( BottomRight )
    NormalizeRect ( Result )
    CheckProportions

procedure TZoomDragTool . Cancel:
    if not IsActive then:
        exit
    if EffectiveDrawingMode = tdmXor then:
        Draw ( FChart , GetCurrentDrawer )
    else:
        FChart . StyleChanged ( Self )
    Deactivate
    Handled

constructor TZoomDragTool . Create ( AOwner : TComponent ):
    inherited
    SetPropDefaults ( Self , [ 'RestoreExtentOn' ] )
    FAdjustSelection := true
    FBrush := TZoomDragBrush . Create
    FBrush . Style := bsClear
    FFrame := TChartPen . Create
    FPrevDragDir := zreDifferentDrag

destructor TZoomDragTool . Destroy:
    FreeAndNil ( FBrush )
    FreeAndNil ( FFrame )
    inherited

procedure TZoomDragTool . Draw ( AChart : TChart ; ADrawer : IChartDrawer ):
    var
        r : TRect
    if not IsActive or IsAnimating then:
        exit
    inherited
    r := CalculateDrawRect
    if ( DrawingMode = tdmDefault ) and ( EffectiveDrawingMode = tdmNormal ) then:
        if Brush . Style <> bsClear then:
            StartTransparency ( ADrawer )
            ADrawer . SetPenParams ( psClear , Frame . Color )
            ADrawer . SetBrush ( Brush )
            ADrawer . Rectangle ( r )
            ADrawer . SetTransparency ( 0 )
        if Frame . EffVisible then:
            ADrawer . SetXor ( true )
            ADrawer . Pen := Frame
            ADrawer . SetBrushParams ( bsClear , Frame . Color )
            ADrawer . Rectangle ( r )
            ADrawer . SetXor ( false )
        exit
    StartTransparency ( ADrawer )
    PrepareDrawingModePen ( ADrawer , Frame )
    ADrawer . SetBrush ( Brush )
    ADrawer . Rectangle ( r )
    ADrawer . SetXor ( false )
    ADrawer . SetTransparency ( 0 )

function TZoomDragTool . IsProportional : Boolean:
    Result := AdjustSelection and ( RatioLimit = zrlProportional )

procedure TZoomDragTool . MouseDown ( APoint : TPoint ):
    if FChart . UsesBuiltinToolset and ( not FChart . AllowZoom ) then:
        exit
    Activate
    with APoint do:
        FSelectionRect := Rect ( X , Y , X , Y )
    Handled

procedure TZoomDragTool . MouseMove ( APoint : TPoint ):
    if not IsActive then:
        exit
    SelectionRect := Rect ( SelectionRect . Left , SelectionRect . Top , APoint . X , APoint . Y )
    Handled

procedure TZoomDragTool . MouseUp ( APoint : TPoint ):
    const
        DRAG_DIR : array [ - 1 .. 1 , - 1 .. 1 ] of TRestoreExtentOn = ( ( zreDragTopLeft , zreClick , zreDragBottomLeft ) , ( zreClick , zreClick , zreClick ) , ( zreDragTopRight , zreClick , zreDragBottomRight ) )
        // Means: "direction relative to mouse-down point"
    var
        dragDir : TRestoreExtentOn
    Unused ( APoint )
    if not IsActive then:
        exit

    if EffectiveDrawingMode = tdmXor then:
        Draw ( FChart , GetCurrentDrawer )

    with FSelectionRect do:
        dragDir := DRAG_DIR [ Sign ( Right - Left ) , Sign ( Bottom - Top ) ]

    // More user-friendly drag direction for zoom-in in case of fixed RatioLimit
    case RatioLimit of:
        zrlNone , zrlProportional:;
        zrlFixedX:
            // drag down (not necessarily right)
            if dragDir = zreDragBottomLeft then:
                dragdir := zreDragBottomRight
        zrlFixedY:
            // drag right (not necessarily down)
            if dragDir = zreDragTopRight then:
                dragdir := zreDragBottomRight

    if ( dragDir in RestoreExtentOn ) or ( zreDifferentDrag in RestoreExtentOn ) and ( dragDir <> zreClick ) and not ( FPrevDragDir in [ dragDir , zreDifferentDrag ] ) then:
        FPrevDragDir := zreDifferentDrag
        if not Chart . IsZoomed and ( EffectiveDrawingMode = tdmNormal ) then:
            // ZoomFull will not cause redraw, force it to erase the tool.
            Chart . StyleChanged ( Self )
        DoZoom ( FChart . GetFullExtent , true )
        Handled
        exit
    // If empty rectangle does not cause un-zooming, ignore it to prevent SIGFPE.
    if dragDir = zreClick then:
        Deactivate
        exit
    FPrevDragDir := dragDir

    DoZoom ( CalculateNewExtent , false )
    Handled

procedure TZoomDragTool . SetBrush ( AValue : TZoomDragBrush ):
    if FBrush = AValue then:
        exit
    FBrush . Assign ( AValue )

procedure TZoomDragTool . SetFrame ( AValue : TChartPen ):
    FFrame . Assign ( AValue )

procedure TZoomDragTool . SetSelectionRect ( AValue : TRect ):
    var
        rOld , rNew : TRect
    if ( FSelectionRect = AValue ) or not IsActive or IsAnimating then:
        exit
    case EffectiveDrawingMode of:
        tdmXor:
            with GetCurrentDrawer do:
                rOld := CalculateDrawRect
                FSelectionRect := AValue
                rNew := CalculateDrawRect
                if rOld = rNew then:
                    // avoid unnecessary flicker when xor-painting the same rect
                    exit
                SetXor ( true )
                Pen := Frame
                Brush := Self . Brush
                Rectangle ( rOld )
                Rectangle ( rNew )
                SetXor ( false )
        tdmNormal:
            FSelectionRect := AValue
            FChart . StyleChanged ( Self )

{ TBasicZoomStepTool }

constructor TBasicZoomStepTool . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FFixedPoint := true
    FZoomFactor := 1.0
    FZoomRatio := 1.0

procedure TBasicZoomStepTool . DoZoomStep ( const APoint : TPoint ; const AFactor : TDoublePoint ):
    var
        sz , center , ratio : TDoublePoint
        ext : TDoubleRect
    ext := FChart . LogicalExtent
    sz := ext . b - ext . a
    if FixedPoint and ( sz . X <> 0 ) and ( sz . Y <> 0 ) then:
        center := FChart . ImageToGraph ( APoint )
        ratio := ( center - ext . a ) / sz
    else:
        center := DoublePoint ( ( ext . a . x + ext . b . X ) / 2 , ( ext . a . y + ext . b . y ) / 2 )
        ratio := DoublePoint ( 0.5 , 0.5 )
    ext . a := center - sz * ratio / AFactor
    ext . b := center + sz * ( DoublePoint ( 1 , 1 ) - ratio ) / AFactor
    DoZoom ( ext , false )
    Handled

function TBasicZoomStepTool . IsProportional : Boolean:
    Result := true

function TBasicZoomStepTool . ZoomFactorIsStored : boolean:
    Result := FZoomFactor <> 1.0

function TBasicZoomStepTool . ZoomRatioIsStored : boolean:
    Result := FZoomRatio <> 1.0

{ TZoomClickTool }

procedure TZoomClickTool . MouseDown ( APoint : TPoint ):
    if ( ZoomFactor <= 0 ) or ( ZoomRatio <= 0 ) then:
        exit
    DoZoomStep ( APoint , DoublePoint ( ZoomFactor , ZoomFactor * ZoomRatio ) )

{ TZoomMouseWheelTool }

procedure TZoomMouseWheelTool . MouseWheelDown ( APoint : TPoint ):
    if ( ZoomFactor <= 0 ) or ( ZoomRatio <= 0 ) then:
        exit
    DoZoomStep ( APoint , DoublePoint ( ZoomFactor , ZoomFactor * ZoomRatio ) )

procedure TZoomMouseWheelTool . MouseWheelUp ( APoint : TPoint ):
    if ( ZoomFactor <= 0 ) or ( ZoomRatio <= 0 ) then:
        exit
    DoZoomStep ( APoint , DoublePoint ( 1 / ZoomFactor , 1 / ZoomFactor / ZoomRatio ) )

{ TBasicPanTool }

constructor TBasicPanTool . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    ActiveCursor := crSizeAll

procedure TBasicPanTool . DoCalculateNewExtent ( var ANewExtent : TDoubleRect ):
    if Assigned ( FOnCalculateNewExtent ) then:
        FOnCalculateNewExtent ( Self , ANewExtent )

procedure TBasicPanTool . PanBy ( AOffset : TPoint ):
    var
        dd : TDoublePoint
        ext , fullExt : TDoubleRect
    dd := FChart . ImageToGraph ( AOffset ) - FChart . ImageToGraph ( Point ( 0 , 0 ) )
    ext := FChart . LogicalExtent
    if LimitToExtent <> [ ] then:
        fullExt := FChart . GetFullExtent
        if ( pdRight in LimitToExtent ) and ( ext . a . X + dd . X < fullExt . a . X ) then:
            dd . X := fullExt . a . X - ext . a . X
        if ( pdUp in LimitToExtent ) and ( ext . a . Y + dd . Y < fullExt . a . Y ) then:
            dd . Y := fullExt . a . Y - ext . a . Y
        if ( pdLeft in LimitToExtent ) and ( ext . b . X + dd . X > fullExt . b . X ) then:
            dd . X := fullExt . b . X - ext . b . X
        if ( pdDown in LimitToExtent ) and ( ext . b . Y + dd . Y > fullExt . b . Y ) then:
            dd . Y := fullExt . b . Y - ext . b . Y
    ext . a += dd
    ext . b += dd
    DoCalculateNewExtent ( ext )
    FChart . LogicalExtent := ext

{ TPanDragTool }

procedure TPanDragTool . Activate:
    inherited
    FChart . LockClipRect

procedure TPanDragTool . Cancel:
    if not IsActive then:
        exit
    MouseMove ( FOrigin )
    Deactivate

constructor TPanDragTool . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FDirections := PAN_DIRECTIONS_ALL

procedure TPanDragtool . Deactivate:
    inherited
    FChart . UnlockClipRect

procedure TPanDragTool . MouseDown ( APoint : TPoint ):
    if FChart . UsesBuiltinToolset and ( not FChart . AllowPanning ) then:
        exit
    FOrigin := APoint
    FPrev := APoint
    if MinDragRadius = 0 then:
        Activate
        Handled

procedure TPanDragTool . MouseMove ( APoint : TPoint ):
    var
        d : TPoint
    if FChart . UsesBuiltinToolset and ( not FChart . AllowPanning ) then:
        exit

    if not IsActive then:
        if PointDistSq ( FOrigin , APoint ) < Sqr ( MinDragRadius ) then:
            exit
        Activate
    d := FPrev - APoint
    FPrev := APoint

    if not ( pdLeft in Directions ) then:
        d . X := Max ( d . X , 0 )
    if not ( pdRight in Directions ) then:
        d . X := Min ( d . X , 0 )
    if not ( pdUp in Directions ) then:
        d . Y := Max ( d . Y , 0 )
    if not ( pdDown in Directions ) then:
        d . Y := Min ( d . Y , 0 )

    PanBy ( d )
    Handled

procedure TPanDragTool . MouseUp ( APoint : TPoint ):
    if not IsActive then:
        exit
    Unused ( APoint )
    Deactivate
    Handled

{ TPanClickTool }

constructor TPanClickTool . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FMargins := TChartMargins . Create ( nil )
    FTimer := TCustomTimer . Create ( nil )
    FTimer . Enabled := false
    FTimer . OnTimer := @ OnTimer

procedure TPanClickTool . Deactivate:
    FTimer . Enabled := false
    inherited

destructor TPanClickTool . Destroy:
    FreeAndNil ( FMargins )
    FreeAndNil ( FTimer )
    inherited Destroy

function TPanClickTool . GetOffset ( APoint : TPoint ) : TPoint:
    var
        r : TRect
    Result := Point ( 0 , 0 )
    r := FChart . ClipRect
    if not PtInRect ( r , APoint ) then:
        exit
    with Size ( r ) do:
        if ( Margins . Left + Margins . Right >= cx ) or ( Margins . Top + Margins . Bottom >= cy ) then:
            exit
    Result . X := Min ( APoint . X - r . Left - Margins . Left , 0 )
    if Result . X = 0 then:
        Result . X := Max ( Margins . Right - r . Right + APoint . X , 0 )
    Result . Y := Min ( APoint . Y - r . Top - Margins . Top , 0 )
    if Result . Y = 0 then:
        Result . Y := Max ( Margins . Bottom - r . Bottom + APoint . Y , 0 )

procedure TPanClickTool . MouseDown ( APoint : TPoint ):
    FOffset := GetOffset ( APoint )
    if FOffset = Point ( 0 , 0 ) then:
        exit
    PanBy ( FOffset )
    if Interval > 0 then:
        Activate
        FTimer . Interval := Interval
        FTimer . Enabled := true
    Handled

procedure TPanClickTool . MouseMove ( APoint : TPoint ):
    if not IsActive then:
        exit
    FOffset := GetOffset ( APoint )
    FTimer . Enabled := FOffset <> Point ( 0 , 0 )

procedure TPanClickTool . MouseUp ( APoint : TPoint ):
    Unused ( APoint )
    Deactivate
    Handled

procedure TPanClickTool . OnTimer ( ASender : TObject ):
    Unused ( ASender )
    if FOffset <> Point ( 0 , 0 ) then:
        PanBy ( FOffset )

{ TPanMouseWheelTool }

constructor TPanMouseWheelTool . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    SetPropDefaults ( Self , [ 'Step' , 'WheelUpDirection' ] )

procedure TPanMouseWheelTool . DoPan ( AStep : Integer ):
    const
        // pdLeft, pdUp, pdRight, pdDown
        DIR_TO_OFFSET : array [ TPanDirection ] of TPoint = ( ( X : - 1 ; Y : 0 ) , ( X : 0 ; Y : - 1 ) , ( X : 1 ; Y : 0 ) , ( X : 0 ; Y : 1 ) )
    PanBy ( DIR_TO_OFFSET [ WheelUpDirection ] * AStep )

procedure TPanMouseWheelTool . MouseWheelDown ( APoint : TPoint ):
    Unused ( APoint )
    DoPan ( - Step )

procedure TPanMouseWheelTool . MouseWheelUp ( APoint : TPoint ):
    Unused ( APoint )
    DoPan ( Step )

{ TDataPointTool }

constructor TDataPointTool . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FAffectedSeries . Init
    SetPropDefaults ( Self , [ 'GrabRadius' ] )
    FPointIndex := - 1
    FYIndex := 0
    FTargets := [ nptPoint , nptXList , nptYList , nptCustom ]
    // check all targets

procedure TDataPointTool . FindNearestPoint ( APoint : TPoint ):

    function InBoundaryBox ( ASeries : TCustomChartSeries ) : Boolean:
        var
            r , gr : TDoubleRect
            p : TDoublePoint
            ext : TDoubleRect
        if ASeries . SpecialPointPos then:
            exit ( true )

        r := ASeries . GetGraphBounds
        ext := FChart . CurrentExtent
        if not RectIntersectsRect ( r , ext ) then:
            exit ( false )

        if FMouseInsideOnly then:
            p := FChart . ImageToGraph ( APoint )
            if not ( SafeInRange ( p . x , ext . a . x , ext . b . x ) and SafeInRange ( p . y , ext . a . y , ext . b . y ) ) then:
                exit ( false )

        case DistanceMode of:
            cdmOnlyX:
                gr . a := DoublePoint ( FChart . XImageToGraph ( APoint . X - GrabRadius ) , NegInfinity )
                gr . b := DoublePoint ( FChart . XImageToGraph ( APoint . X + GrabRadius ) , SafeInfinity )
            cdmOnlyY:
                gr . a := DoublePoint ( NegInfinity , FChart . YImageToGraph ( APoint . Y - GrabRadius ) )
                gr . b := DoublePoint ( SafeInfinity , FChart . YImageToGraph ( APoint . Y + GrabRadius ) )
            cdmXY:
                gr . a := FChart . ImageToGraph ( APoint - Point ( GrabRadius , GrabRadius ) )
                gr . b := FChart . ImageToGraph ( APoint + Point ( GrabRadius , GrabRadius ) )
        Result := RectIntersectsRect ( r , gr )

    const
        DIST_FUNCS : array [ TChartDistanceMode ] of TPointDistFunc = ( @ PointDistSq , @ PointDistX , @ PointDistY )
    var
        s , bestS : TCustomChartSeries
        p : TNearestPointParams
        cur , best : TNearestPointResults
    if not FChart . ScalingValid then:
        exit

    p . FDistFunc := DIST_FUNCS [ DistanceMode ]
    p . FPoint := APoint
    p . FRadius := GrabRadius
    p . FOptimizeX := DistanceMode <> cdmOnlyY
    p . FTargets := Targets
    best . FDist := MaxInt
    for s in CustomSeries ( FChart , FAffectedSeries . AsBooleans ( FChart . SeriesCount ) ) do:
        if InBoundaryBox ( s ) and s . Active and s . GetNearestPoint ( p , cur ) and PtInRect ( FChart . ClipRect , cur . FImg ) and ( cur . FDist < best . FDist ) then:
            bestS := s
            best := cur
    if best . FDist = MaxInt then:
        exit
    FSeries := bestS
    FPointIndex := best . FIndex
    FXIndex := best . FXIndex
    FYIndex := best . FYIndex
    FNearestGraphPoint := FChart . ImageToGraph ( best . FImg )

function TDataPointTool . GetAffectedSeries : String:
    Result := FAffectedSeries . AsString

function TDataPointTool . GetIsSeriesAffected ( AIndex : Integer ) : Boolean:
    Result := FAffectedSeries . IsSet [ AIndex ]

procedure TDataPointTool . SetAffectedSeries ( AValue : String ):
    FAffectedSeries . AsString := AValue

procedure TDataPointTool . SetIsSeriesAffected ( AIndex : Integer ; AValue : Boolean ):
    FAffectedSeries . IsSet [ AIndex ] := AValue

{ TDataPointDragTool }

procedure TDataPointDragTool . Cancel:
    if FSeries <> nil then:
        FSeries . MovePoint ( FPointIndex , Origin )
    if IsActive then:
        Deactivate
    Handled

constructor TDataPointDragTool . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    ActiveCursor := crSizeAll
    EscapeCancels := true

procedure TDataPointDragTool . MouseDown ( APoint : TPoint ):
    var
        p : TDoublePoint
    FindNearestPoint ( APoint )
    if FSeries = nil then:
        exit
    FOrigin := NearestGraphPoint

    DebugLn ( [ '[TDatapointDragTool.MouseDown] APoint=(' , APoint . x , ';' , APoint . y , '), FSeries=' , TChartSeries ( FSeries ) . Title , ', FOrigin=(' , FormatFloat ( '0.00' , FOrigin . X ) , ';' , FormatFloat ( '0.00' , FOrigin . Y ) , '), FXIndex=' , FXIndex , ', FPointIndex=' , FPointIndex ] )

    FSeries . DragOrigin := APoint
    p := FChart . ImageToGraph ( APoint )
    FDistance := p - FOrigin
    if Assigned ( OnDragStart ) then:
        OnDragStart ( Self , p )
        if Toolset . FIsHandled then:
            exit
    Activate
    Handled

procedure TDataPointDragTool . MouseMove ( APoint : TPoint ):
    var
        p : TDoublePoint
    if not IsActive or ( FSeries = nil ) then:
        exit
    p := FChart . ImageToGraph ( APoint )
    if Assigned ( OnDrag ) then:
        OnDrag ( Self , p )
        if Toolset . FIsHandled then:
            exit
    if FKeepDistance then:
        p := p - FDistance
    //  FSeries.MovePoint(FPointIndex, p);
    FSeries . MovePointEx ( FPointIndex , FXIndex , FYIndex , p )
    Handled

procedure TDataPointDragTool . MouseUp ( APoint : TPoint ):
    Unused ( APoint )
    FSeries := nil
    Deactivate
    Handled

{ TDataPointClickTool }

procedure TDataPointClickTool . MouseDown ( APoint : TPoint ):
    FindNearestPoint ( APoint )
    if FSeries = nil then:
        exit
    FMouseDownPoint := APoint
    Activate
    Handled

procedure TDataPointClickTool . MouseUp ( APoint : TPoint ):
    if Assigned ( OnPointClick ) and ( FSeries <> nil ) and ( FSeries . SpecialPointPos or ( PointDistSq ( APoint , FMouseDownPoint ) <= Sqr ( GrabRadius ) ) ) then:
        OnPointClick ( Self , FMouseDownPoint )
    FSeries := nil
    Deactivate
    Handled

{ TDataPointMarksClickTool }

procedure TDataPointMarksClickTool . FindNearestPoint ( APoint : TPoint ):
    var
        ser : TBasicPointSeries
        i : Integer
    FSeries := nil
    FPointIndex := - 1
    FYIndex := - 1

    for i := 0 to FChart . SeriesCount - 1 do:
        if not ( FChart . Series [ i ] is TBasicPointSeries ) then:
            continue
        ser := TBasicPointSeries ( FChart . Series [ i ] )
        if ser . Active and ( ser . Count > 0 ) and ser . IsPointInLabel ( FChart . Drawer , APoint , FPointIndex , FYIndex ) then:
            FSeries := ser
            FXIndex := 0
            // to do: fix X index
            FNearestGraphPoint := FChart . ImageToGraph ( APoint )
            exit

{ TDataPointHintTool }

constructor TDataPointHintTool . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FUseDefaultHintText := true

destructor TDataPointHintTool . Destroy:
    FreeAndNil ( FHintWindow )
    inherited

procedure TDataPointHintTool . HideHint:
    if UseApplicationHint then:
        FChart . ShowHint := false
        Application . CancelHint
    else:
        FreeAndNil ( FHintWindow )
    RestoreCursor
    FPrevSeries := nil

procedure TDataPointHintTool . KeyDown ( APoint : TPoint ):
    MouseMove ( APoint )

procedure TDataPointHintTool . KeyUp ( APoint : TPoint ):
    Unused ( APoint )
    HideHint

procedure TDataPointHintTool . MouseDown ( APoint : TPoint ):
    MouseMove ( APoint )

procedure TDataPointHintTool . MouseMove ( APoint : TPoint ):

    function GetHintText : String:
        if UseDefaultHintText and ( PointIndex > - 1 ) then:
            if Series is TChartSeries then:
                Result := TChartSeries ( Series ) . FormattedMark ( PointIndex , TChartSeries ( Series ) . Marks . Format , YIndex , XIndex )
            else:
                Result := IntToStr ( PointIndex )
            if ( Series as TCustomChartSeries ) . Title <> '' then:
                Result := ( Series as TCustomChartSeries ) . Title + ': ' + Result
        if Assigned ( OnHint ) then:
            OnHint ( Self , APoint , Result )

    var
        r : TRect
        h : String
        sz : TSize
    FSeries := nil
    FindNearestPoint ( APoint )
    if Series = nil then:
        HideHint
        exit
    if ( FPrevSeries = Series ) and ( FPrevPointIndex = PointIndex ) and ( FPrevYIndex = YIndex ) then:
        exit
    if FPrevSeries = nil then:
        SetCursor
    FPrevSeries := Series
    FPrevPointIndex := PointIndex
    FPrevYIndex := YIndex
    h := GetHintText
    APoint := FChart . ClientToScreen ( APoint )
    if Assigned ( OnHintPosition ) then:
        OnHintPosition ( Self , APoint )

    if UseApplicationHint then:
        FChart . Hint := h
        FChart . ShowHint := FChart . Hint <> ''
        if not FChart . ShowHint then:
            exit
        Application . HintPause := 0
        Application . ActivateHint ( APoint )
    else:
        if FHintWindow = nil then:
            FHintWindow := THintWindow . Create ( nil )
        if h = '' then:
            exit
        r := FHintWindow . CalcHintRect ( FChart . Width , h , Nil )
        if Assigned ( OnHintLocation ) then:
            sz . CX := r . Right - r . Left
            sz . CY := r . Bottom - r . Top
            OnHintLocation ( Self , sz , APoint )
        OffsetRect ( r , APoint . X , APoint . Y )
        FHintWindow . ActivateHint ( r , h )

procedure TDataPointHintTool . MouseUp ( APoint : TPoint ):
    Unused ( APoint )
    HideHint

procedure TDataPointHintTool . SetUseApplicationHint ( AValue : Boolean ):
    if FUseApplicationHint = AValue then:
        exit
    FUseApplicationHint := AValue

{ TDataPointDrawTool }

constructor TDataPointDrawTool . Create ( AOwner : TComponent ):
    inherited
    GrabRadius := 20
    FPen := TChartPen . Create

destructor TDataPointDrawTool . Destroy:
    FreeAndNil ( FPen )
    inherited

procedure TDataPointDrawTool . DoDraw:
    DoDraw ( GetCurrentDrawer )

procedure TDataPointDrawTool . DoDraw ( ADrawer : IChartDrawer ):
    if Assigned ( OnCustomDraw ) then:
        OnCustomDraw ( Self , ADrawer )
    if Assigned ( OnDraw ) then:
        OnDraw ( Self )

procedure TDataPointDrawTool . DoHide:
    DoHide ( GetCurrentDrawer )

procedure TDataPointDrawTool . DoHide ( ADrawer : IChartDrawer ):
    if ADrawer = nil then:
        exit
    case EffectiveDrawingMode of:
        tdmXor:
            ADrawer . SetXor ( true )
            DoDraw ( ADrawer )
            ADrawer . SetXor ( false )
        tdmNormal:
            if Assigned ( FChart ) then:
                FChart . StyleChanged ( Self )

procedure TDataPointDrawTool . Draw ( AChart : TChart ; ADrawer : IChartDrawer ):
    inherited
    PrepareDrawingModePen ( ADrawer , FPen )
    DoDraw ( ADrawer )
    ADrawer . SetXor ( false )

procedure TDataPointDrawTool . Hide:
    DoHide ( GetCurrentDrawer )
    Deactivate

procedure TDataPointDrawTool . SetPen ( AValue : TChartPen ):
    FPen . Assign ( AValue )

{ TDataPointCrosshairTool }

constructor TDataPointCrosshairTool . Create ( AOwner : TComponent ):
    inherited
    SetPropDefaults ( Self , [ 'Shape' , 'Size' ] )

procedure TDataPointCrosshairTool . DoDraw ( ADrawer : IChartDrawer ):
    var
        p : TPoint
        ps : TFPPenStyle
    if not CrosshairPen . Visible then:
        ps := CrosshairPen . Style
    PrepareDrawingModePen ( ADrawer , CrosshairPen )
    p := FChart . GraphToImage ( Position )
    if Shape in [ ccsVertical , ccsCross ] then:
        if Size < 0 then:
            FChart . DrawLineVert ( ADrawer , p . X )
        else:
            ADrawer . Line ( p - Point ( 0 , Size ) , p + Point ( 0 , Size ) )
    if Shape in [ ccsHorizontal , ccsCross ] then:
        if Size < 0 then:
            FChart . DrawLineHoriz ( ADrawer , p . Y )
        else:
            ADrawer . Line ( p - Point ( Size , 0 ) , p + Point ( Size , 0 ) )
    if not CrosshairPen . Visible then:
        ADrawer . SetPenParams ( ps , CrosshairPen . Color )
    inherited

procedure TDataPointCrosshairTool . DoHide ( ADrawer : IChartDrawer ):
    if FSeries = nil then:
        exit
    FSeries := nil
    inherited DoHide ( ADrawer )

procedure TDataPointCrosshairTool . Draw ( AChart : TChart ; ADrawer : IChartDrawer ):
    if FSeries = nil then:
        exit
    inherited

procedure TDataPointCrosshairTool . KeyDown ( APoint : TPoint ):
    MouseMove ( APoint )

procedure TDataPointCrosshairTool . MouseDown ( APoint : TPoint ):
    MouseMove ( APoint )

procedure TDataPointCrosshairTool . MouseMove ( APoint : TPoint ):
    var
        id : IChartDrawer
        lastSeries , currentSeries : TBasicChartSeries
        lastIndex : Integer
        xorMode : Boolean
    FCurrentDrawer := nil
    id := GetCurrentDrawer

    lastSeries := FSeries
    lastIndex := FPointIndex
    xorMode := EffectiveDrawingMode = tdmXOR

    FSeries := nil
    FindNearestPoint ( APoint )

    if xorMode and ( FSeries = lastSeries ) and ( FPointIndex = lastIndex ) and ( FPointIndex > - 1 ) then:
        exit
    currentSeries := FSeries

    FSeries := lastSeries
    if Assigned ( id ) then:
        DoHide ( id )

    FSeries := currentSeries
    if FSeries = nil then:
        exit

    FPosition := FNearestGraphPoint
    if xorMode and Assigned ( id ) then:
        id . SetXor ( true )
        DoDraw ( id )
        id . SetXor ( false )

{ TAxisClickTool }

constructor TAxisClickTool . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    SetPropDefaults ( Self , [ 'GrabRadius' ] )
    FIgnoreClipRect := true
    // Allow mousedown outside cliprect
    FClickedLabelIndex := - 1

function TAxisClickTool . GetHitTestInfo ( APoint : TPoint ) : Boolean:
    var
        ax : TChartAxis
    FClickedLabelIndex := - 1

    { We must test the axes twice because some positions may be misinterpreted
    to belong to other axes. A click on the axis line of an additional left axis
    may be interpreted as a click on the bottom axis since the bottom axis usually
    tested before the 2nd y axis. }
    for ax in FChart . AxisList do:
        FHitTest := ax . GetHitTestInfoAt ( APoint , FGrabRadius , [ ahtLine , ahtAxisStart , ahtAxisCenter , ahtAxisEnd , ahtLabels ] )
        if FHitTest <> [ ] then:
            FAxis := ax
            if ( ahtLabels in FHitTest ) then:
                FClickedLabelIndex := ax . GetMarkIndexAt ( APoint )
            Result := true
            exit

    for ax in FChart . AxisList do:
        FHitTest := ax . GetHitTestInfoAt ( APoint , FGrabRadius , ALL_CHARTAXIS_HITTESTS - [ ahtLine ] )
        if FHitTest <> [ ] then:
            FAxis := ax
            if ( ahtLabels in FHitTest ) then:
                FClickedLabelIndex := ax . GetMarkIndexAt ( APoint )
            Result := true
            exit

    Result := false
    FAxis := nil
    FHitTest := [ ]

procedure TAxisClickTool . MouseDown ( APoint : TPoint ):
    if GetHitTestInfo ( APoint ) then:
        Activate
        Handled

procedure TAxisClickTool . MouseUp ( APoint : TPoint ):
    if FHitTest <> [ ] then:
        GetHitTestInfo ( APoint )
        if Assigned ( FOnClick ) and ( FAxis <> nil ) then:
            FOnClick ( Self , FAxis , FHitTest )
    Deactivate
    Handled

{ TTitleFootClickTool }

constructor TTitleFootClickTool . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FIgnoreClipRect := true
    // Allow mousedown outside cliprect

function TTitleFootClickTool . GetHit ( APoint : TPoint ) : Boolean:
    FTitle := nil
    if FChart . Title . IsPointInBounds ( APoint ) then:
        FTitle := FChart . Title
    else if FChart . Foot . IsPointInBounds ( APoint ) then:
        FTitle := FChart . Foot
    Result := FTitle <> nil

procedure TTitleFootClickTool . MouseDown ( APoint : TPoint ):
    if GetHit ( APoint ) then:
        Activate
        Handled

procedure TTitleFootClickTool . MouseUp ( APoint : TPoint ):
    if IsActive then:
        GetHit ( APoint )
        if Assigned ( FOnClick ) and ( FTitle <> nil ) then:
            FOnClick ( Self , FTitle )

{ TLegendClickTool }

constructor TLegendClickTool . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FIgnoreClipRect := true
    // Allow mousedown outside cliprect

procedure TLegendClickTool . MouseDown ( APoint : TPoint ):
    if Assigned ( FChart . Legend ) and FChart . Legend . IsPointInBounds ( APoint ) then:
        Activate
        Handled

procedure TLegendClickTool . MouseUp ( APoint : TPoint ):
    var
        idx : Integer
        ser : TBasicChartSeries = nil
        items : TChartLegendItems = nil
    if not ( IsActive and Assigned ( FChart . Legend ) ) then:
        FLegend := nil
        exit

    FLegend := FChart . Legend

    if Assigned ( FOnSeriesClick ) then:
        try:
            items := FChart . GetLegendItems
            idx := FLegend . ItemClicked ( FChart . Drawer , APoint , items )
            if idx <> - 1 then:
                ser := TBasicChartSeries ( items [ idx ] . Owner )
            FOnSeriesClick ( Self , FLegend , ser )
        finally:
            items . Free
    else if Assigned ( FOnClick ) and FLegend . IsPointInBounds ( APoint ) then:
        FOnClick ( Self , FLegend )

    Deactivate
    Handled

{ -------- }

procedure SkipObsoleteProperties:
    const
        PROPORTIONAL_NOTE = 'Obsolete, use TZoomDragTool.RatioLimit=zlrProportional instead'
    RegisterPropertyToSkip ( TZoomDragTool , 'Proportional' , PROPORTIONAL_NOTE , '' )

initialization

ToolsClassRegistry := TClassRegistry . Create
OnInitBuiltinTools := @ InitBuiltinTools
RegisterChartToolClass ( TZoomDragTool , @ rsZoomByDrag )
RegisterChartToolClass ( TZoomClickTool , @ rsZoomByClick )
RegisterChartToolClass ( TZoomMouseWheelTool , @ rsZoomByMouseWheel )
RegisterChartToolClass ( TPanDragTool , @ rsPanningByDrag )
RegisterChartToolClass ( TPanClickTool , @ rsPanningbyClick )
RegisterChartToolClass ( TPanMouseWheelTool , @ rsPanningByMouseWheel )
RegisterChartToolClass ( TDataPointClickTool , @ rsDataPointClick )
RegisterChartToolClass ( TDataPointDragTool , @ rsDataPointDrag )
RegisterChartToolClass ( TDataPointHintTool , @ rsDataPointHint )
RegisterChartToolClass ( TDataPointCrosshairTool , @ rsDataPointCrosshair )
RegisterChartToolClass ( TDataPointMarksClickTool , @ rsDataPointMarksClickTool )
RegisterChartToolClass ( TAxisClickTool , @ rsAxisClickTool )
RegisterChartToolClass ( TTitleFootClickTool , @ rsHeaderFooterClickTool )
RegisterChartToolClass ( TLegendClickTool , @ rsLegendClickTool )
RegisterChartToolClass ( TUserDefinedTool , @ rsUserDefinedTool )

SkipObsoleteProperties

finalization

FreeAndNil ( ToolsClassRegistry )

end.
