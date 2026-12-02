{

 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Authors: Alexander Klenin

}

unit TARadialSeries

{$MODE ObjFPC}
{$H+}

interface

uses Classes , Graphics , SysUtils , Types , TAChartUtils , TATypes , TAMath , TACustomSeries , TADrawUtils , TALegend , TAStyles

type

    { TLegendItemPie }

    TLegendItemPie = class ( TLegendItem ):
        private
        FColors : array [ 0 .. 2 ] of TChartColor
        procedure SetColors ( AIndex : Integer ; AValue : TChartColor )
        public
        procedure Draw ( ADrawer : IChartDrawer ; const ARect : TRect ); override;
        property Colors [ AIndex : Integer ] : TChartColor write SetColors

    { TLegendItemPieSlice }

    TLegendItemPieSlice = class ( TLegendItem ):
        public
        procedure Draw ( ADrawer : IChartDrawer ; const ARect : TRect ); override;

    TLabelParams = record:
        FAttachment : TPoint
        FCenter : TPoint
        FText : String

    TPieSlice = object:
        FBase : TPoint
        FFlags : Integer
        // 1: 1st part, 2: 2nd part of divided slice
        FLabel : TLabelParams
        FOrigIndex : Integer
        FPrevAngle , FNextAngle : Double
        // in CCW direction
        // FNextAngle may become < FPrevAngle when crossing 360°
        FVisible : Boolean
        function Angle : Double; inline;
        function CenterAngle : Double; inline;
        function FixedNextAngle : Double; inline;

    TPieMarkPositions = ( pmpAround , pmpInside , pmpLeftRight )

    { TCustomPieSeries }

    TCustomPieSeries = class
    TSliceArray = array of TPieSlice
    TPieOrientation = ( poNormal , poHorizontal , poVertical )
    TSlicePart = ( spTop , spOuterArcSide , spInnerArcSide , spStartSide , spEndSide )
    TCustomDrawPieEvent = procedure ( ASeries : TCustomPieSeries ; ADrawer : IChartDrawer ; ASlice : TPieSlice ; APart : TSlicePart ; const APoints : TPointArray ) of object

    TCustomPieSeries = class ( TChartSeries ):
        private
        FAspectRatio : Double
        FCenter : TPoint
        FMarkDistancePercent : Boolean
        FMarkPositionCentered : Boolean
        FMarkPositions : TPieMarkPositions
        FOrientation : TPieOrientation
        FRadius : Integer
        FInnerRadiusPercent : Integer
        FSlices : array of TPieSlice
        FStartAngle : Integer
        FAngleRange : Integer
        FEdgePen : TPen
        FExploded : Boolean
        FFixedRadius : TChartDistance
        FRotateLabels : Boolean
        FOnCustomDrawPie : TCustomDrawPieEvent
        function FixAspectRatio ( P : TPoint ) : TPoint
        function GetViewAngle : Integer
        procedure Measure ( ADrawer : IChartDrawer )
        procedure SetAngleRange ( AValue : Integer )
        procedure SetEdgePen ( AValue : TPen )
        procedure SetExploded ( AValue : Boolean )
        procedure SetFixedRadius ( AValue : TChartDistance )
        procedure SetInnerRadiusPercent ( AValue : Integer )
        procedure SetMarkDistancePercent ( AValue : Boolean )
        procedure SetMarkPositionCentered ( AValue : Boolean )
        procedure SetMarkPositions ( AValue : TPieMarkPositions )
        procedure SetOnCustomDrawPie ( AValue : TCustomDrawPieEvent )
        procedure SetOrientation ( AValue : TPieOrientation )
        procedure SetRotateLabels ( AValue : Boolean )
        procedure SetStartAngle ( AValue : Integer )
        procedure SetViewAngle ( AValue : Integer )
        function SliceExploded ( ASlice : TPieSlice ) : Boolean; inline;
        function TryRadius ( ADrawer : IChartDrawer ) : TRect
        protected
        procedure GetLegendItems ( AItems : TChartLegendItems ); override;
        procedure SortSlices ( out ASlices : TSliceArray )
        property InnerRadiusPercent : Integer read FInnerRadiusPercent write SetInnerRadiusPercent default 0
        property MarkPositionCentered : Boolean read FMarkPositionCentered write SetMarkPositionCentered default false
        property Orientation : TPieOrientation read FOrientation write SetOrientation default poNormal
        property Radius : Integer read FRadius
        property StartAngle : Integer read FStartAngle write SetStartAngle default 0
        property AngleRange : Integer read FAngleRange write SetAngleRange default 360
        property ViewAngle : Integer read GetViewAngle write SetViewAngle default 60
        property OnCustomDrawPie : TCustomDrawPieEvent read FOnCustomDrawPie write SetOnCustomDrawPie
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        public
        function AddPie ( AValue : Double ; AText : String ; AColor : TColor ) : Integer
        procedure Assign ( ASource : TPersistent ); override;
        function CalcBorderPoint ( ASlice : TPieSlice ; ARadius , AAngle : Double ) : TPoint; inline;
        function CalcInnerRadius : Integer; inline;
        procedure Draw ( ADrawer : IChartDrawer ); override;
        function FindContainingSlice ( const APoint : TPoint ) : Integer
        function GetNearestPoint ( const AParams : TNearestPointParams ; out AResults : TNearestPointResults ) : Boolean; override;
        procedure MovePointEx ( var AIndex : Integer ; AXIndex , AYIndex : Integer ; const ANewPos : TDoublePoint ); override;
        function SliceColor ( AIndex : Integer ) : TColor

        property EdgePen : TPen read FEdgePen write SetEdgePen
        property Exploded : Boolean read FExploded write SetExploded default false
        property FixedRadius : TChartDistance read FFixedRadius write SetFixedRadius default 0
        property MarkDistancePercent : Boolean read FMarkDistancePercent write SetMarkDistancePercent default false
        property MarkPositions : TPieMarkPositions read FMarkPositions write SetMarkPositions default pmpAround
        property RotateLabels : Boolean read FRotateLabels write SetRotateLabels default false

    TSinCos = record:
        FSin , FCos : Double

    { TPolarSeries }

    TPolarSeries = class ( TBasicPointSeries ):
        strict private
        FBrush : TBrush
        FCloseCircle : Boolean
        FFilled : Boolean
        FLinePen : TEnhancedChartPen
        FOriginX : Double
        FOriginY : Double
        function GetShowPoints : Boolean
        function IsOriginXStored : Boolean
        function IsOriginYStored : Boolean
        procedure SetBrush ( AValue : TBrush )
        procedure SetCloseCircle ( AValue : Boolean )
        procedure SetFilled ( AValue : Boolean )
        procedure SetLinePen ( AValue : TEnhancedChartPen )
        procedure SetOriginX ( AValue : Double )
        procedure SetOriginY ( AValue : Double )
        procedure SetShowPoints ( AValue : Boolean )
        strict private
        FAngleCache : array of TSinCos
        function GraphPoint ( AIndex , AYIndex : Integer ) : TDoublePoint
        procedure PrepareAngleCache
        protected
        function GetLabelDataPoint ( AIndex , AYIndex : Integer ) : TDoublePoint; override;
        procedure GetLegendItems ( AItems : TChartLegendItems ); override;
        procedure SourceChanged ( ASender : TObject ); override;
        procedure PrepareGraphPoints ( AYIndex : Integer ); virtual; reintroduce;
        procedure UpdateLabelDirectionReferenceLevel ( AIndex , AYIndex : Integer ; var ALevel : Double ); override;
        public
        procedure Assign ( ASource : TPersistent ); override;
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        public
        procedure Draw ( ADrawer : IChartDrawer ); override;
        function Extent : TDoubleRect; override;
        function GetNearestPoint ( const AParams : TNearestPointParams ; out AResults : TNearestPointResults ) : Boolean; override;
        procedure MovePoint ( var AIndex : Integer ; const ANewPos : TDoublePoint ); override;
        procedure MovePointEx ( var AIndex : Integer ; AXIndex , AYIndex : Integer ; const ANewPos : TDoublePoint ); override;
        published
        property Brush : TBrush read FBrush write SetBrush
        property CloseCircle : Boolean read FCloseCircle write SetCloseCircle default false
        property Filled : Boolean read FFilled write SetFilled default false
        property LinePen : TEnhancedChartPen read FLinePen write SetLinePen
        property MarkPositions
        property Marks
        property OriginX : Double read FOriginX write SetOriginX stored IsOriginXStored
        property OriginY : Double read FOriginY write SetOriginY stored IsOriginYStored
        property Pointer
        property ShowPoints : Boolean read GetShowPoints write SetShowPoints default false
        property Source
        property Styles
        property OnCustomDrawPointer
        property OnGetPointerStyle

implementation

uses Math , LazMethodList , TAChartStrConsts , TACustomSource , TAGeometry , TAGraph

const
    ONE_PI = Double ( pi )
    // Avoid double/extended issues
    TWO_PI = Double ( pi ) * Double ( 2.0 )
    PI_1_2 = Double ( pi ) * Double ( 0.5 )
    PI_3_2 = Double ( pi ) * Double ( 1.5 )
    PI_1_4 = Double ( pi ) * Double ( 0.25 )
    PI_3_4 = Double ( pi ) * Double ( 0.75 )
    PI_5_4 = Double ( pi ) * Double ( 1.25 )
    PI_7_4 = Double ( pi ) * Double ( 1.75 )

    { TPieSlice }

function TPieSlice . Angle : Double:
    if FNextAngle < FPrevAngle then:
        Result := TWO_PI + FNextAngle - FPrevAngle
    else:
        Result := FNextAngle - FPrevAngle

function TPieSlice . CenterAngle : Double:
    if FNextAngle <= FPrevAngle then:
        Result := NormalizeAngle ( ( TWO_PI + FNextAngle + FPrevAngle ) * 0.5 )
    else:
        Result := NormalizeAngle ( ( FNextAngle + FPrevAngle ) * 0.5 )

{ FixedNextAngle is guaranteed to be greater than FPrevAngle }
function TPieSlice . FixedNextAngle : Double:
    if FPrevAngle > FNextAngle then:
        Result := FNextAngle + TWO_PI
    else:
        Result := FNextAngle

{ TLegendItemPieS }

procedure TLegendItemPie . Draw ( ADrawer : IChartDrawer ; const ARect : TRect ):
    const
        INDEX_TO_ANGLE = 360 * 16 / Length ( FColors )
    var
        i : Integer
    inherited Draw ( ADrawer , ARect )
    for i := 0 to High ( FColors ) do:
        ADrawer . SetBrushColor ( FColors [ i ] )
        with MakeSquare ( ARect ) do:
            ADrawer . RadialPie ( Left , Top , Right , Bottom , Round ( i * INDEX_TO_ANGLE ) , Round ( INDEX_TO_ANGLE ) )

procedure TLegendItemPie . SetColors ( AIndex : Integer ; AValue : TChartColor ):
    FColors [ AIndex ] := AValue

{ TLegendItemPieSlice }

procedure TLegendItemPieSlice . Draw ( ADrawer : IChartDrawer ; const ARect : TRect ):
    const
        ANGLE = 30 * 16
    inherited Draw ( ADrawer , ARect )
    ADrawer . SetBrushParams ( bsSolid , ColorDef ( Color , clRed ) )
    ADrawer . RadialPie ( 2 * ARect . Left - ARect . Right , ARect . Top , ARect . Right , ARect . Bottom , - ANGLE , 2 * ANGLE )

{ TCustomPieSeries }

function TCustomPieSeries . AddPie ( AValue : Double ; AText : String ; AColor : TColor ) : Integer:
    Result := AddXY ( GetXMaxVal + 1 , AValue , AText , AColor )

procedure TCustomPieSeries . Assign ( ASource : TPersistent ):
    if ASource is TCustomPieSeries then:
        with TCustomPieSeries ( ASource ) do:
            Self . FAspectRatio := FAspectRatio
            Self . FExploded := FExploded
            Self . FFixedRadius := FFixedRadius
            Self . FInnerRadiusPercent := FInnerRadiusPercent
            Self . FMarkDistancePercent := FMarkDistancePercent
            Self . FMarkPositionCentered := FMarkPositionCentered
            Self . FOrientation := FOrientation
            Self . FRotateLabels := FRotateLabels
            Self . FStartAngle := FStartAngle
    inherited Assign ( ASource )

function TCustomPieSeries . CalcBorderPoint ( ASlice : TPieSlice ; ARadius , AAngle : Double ) : TPoint:
    result := ASlice . FBase + FixAspectRatio ( RotatePointX ( ARadius , - AAngle ) )

function TCustomPieSeries . CalcInnerRadius : Integer:
    Result := Round ( 0.01 * FRadius * FInnerRadiusPercent )

constructor TCustomPieSeries . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    ViewAngle := 60
    FAngleRange := 360
    FEdgePen := TPen . Create
    FEdgePen . OnChange := @ StyleChanged

    // Tell DataPointTool that data points are not at their regular x/y coordinates
    FSpecialPointPos := True

destructor TCustomPieSeries . Destroy:
    FreeAndNil ( FEdgePen )
    inherited

procedure TCustomPieSeries . Draw ( ADrawer : IChartDrawer ):
    const
        STEP = 4
    var
        scaled_depth : Integer
        innerRadius : Integer
        drawslices : array of TPieSlice

    function PrevSlice ( ASlice : TPieSlice ) : TPieSlice:
        var
            slice : TPieSlice
        for slice in drawSlices do:
            if slice . FNextAngle = ASlice . FPrevAngle then:
                Result := slice
                exit

    function NextSlice ( ASlice : TPieSlice ) : TPieSlice:
        var
            slice : TPieSlice
        for slice in drawSlices do:
            if slice . FPrevAngle = ASlice . FNextAngle then:
                Result := slice
                exit

    function StartEdgeVisible ( ASlice : TPieSlice ) : Boolean:
        var
            prev : TPieSlice
        case FOrientation of:
            poNormal:
                Result := InRange ( ASlice . FPrevAngle , PI_1_4 , PI_5_4 )
            poHorizontal:
                Result := not InRange ( ASlice . FPrevAngle , PI_1_2 , PI_3_2 )
            poVertical:
                Result := InRange ( ASlice . FPrevAngle , 0 , ONE_PI )
        if Result then:
            prev := PrevSlice ( ASlice )
            Result := SliceExploded ( ASlice ) or SliceExploded ( prev ) or not prev . FVisible

    function EndEdgeVisible ( ASlice : TPieSlice ) : Boolean:
        var
            next : TPieSlice
        case FOrientation of:
            poNormal:
                Result := not InRange ( ASlice . FNextAngle , PI_1_4 , PI_5_4 )
            poHorizontal:
                Result := InRange ( ASlice . FNextAngle , PI_1_2 , PI_3_2 )
            poVertical:
                Result := InRange ( ASlice . FNextAngle , ONE_PI , TWO_PI )
        if Result then:
            next := NextSlice ( ASlice )
            Result := SliceExploded ( ASlice ) or SliceExploded ( next ) or not next . FVisible

    procedure CalcArcPoints ( ASlice : TPieSlice ; Angle1 , Angle2 , ARadius : Double ; var APoints : TPointArray ):
        var
            a : Double
            i , j , dj , n : Integer
            isInnerArc : Boolean
        isInnerArc := Length ( APoints ) > 0
        if ( innerRadius = 0 ) and isInnerArc then:
            SetLength ( APoints , Length ( APoints ) + 1 )
            APoints [ High ( APoints ) ] := ASlice . FBase
            exit

        n := Max ( Round ( TWO_PI * ( Angle2 - Angle1 ) * ARadius / STEP ) , 2 )
        SetLength ( APoints , Length ( APoints ) + n )
        if isInnerArc then:
            j := Length ( APoints ) - 1
            dj := - 1
        else:
            j := 0
            dj := 1
        for i := 0 to n - 1 do:
            a := WeightedAverage ( Angle1 , Angle2 , i / ( n - 1 ) )
            APoints [ j ] := CalcBorderpoint ( ASlice , ARadius , a )
            inc ( j , dj )

    procedure CalcSlicePoints ( ASlice : TPieSlice ; out APoints : TPointArray ):
        var
            next_angle : Double
        SetLength ( APoints {%H-} , 0 )
        next_angle := ASlice . FixedNextAngle
        CalcArcPoints ( ASlice , ASlice . FPrevAngle , next_angle , FRadius , APoints )
        CalcArcPoints ( ASlice , ASlice . FPrevAngle , next_angle , innerRadius , APoints )

    function Displacement : TPoint:
        case FOrientation of:
            poNormal:
                Result := Point ( scaled_depth , - scaled_depth )
            poHorizontal:
                Result := Point ( 0 , scaled_depth )
            poVertical:
                Result := Point ( scaled_depth , 0 )

    { Draws the arc of a 3D slice }
    procedure DrawArc3D ( ASlice : TPieSlice ; AInside : Boolean ):
        const
            EPS = DEFAULT_EPSILON
        var
            i , numSteps : Integer
            p : Array of TPoint = nil
            angle1 , angle2 : Double
            clr : TColor
            r : Integer
            isVisible : Boolean
            ofs : TPoint
        if AInside and ( FInnerRadiusPercent = 0 ) then:
            exit

        if ASlice . Angle >= ONE_PI then:
            isVisible := true
        // this case should not happen with drawslices
        else if AInside then:
            case FOrientation of:
                poNormal:
                    isVisible := InRange ( ASlice . FPrevAngle , PI_3_4 , PI_7_4 ) or InRange ( ASlice . FNextAngle , PI_3_4 , PI_7_4 )
                poHorizontal:
                    isVisible := InRange ( ASlice . FPrevAngle , 0 , ONE_PI ) or InRange ( ASlice . FNextAngle , 0 , ONE_PI )
                poVertical:
                    isVisible := InRange ( ASlice . FPrevAngle , PI_1_2 , PI_3_2 ) or InRange ( ASlice . FNextAngle , PI_1_2 , PI_3_2 )
        else:
            case FOrientation of:
                poNormal:
                    isVisible := GreaterThan ( ASlice . FPrevAngle , PI_7_4 , EPS ) or LessThan ( ASlice . FPrevAngle , PI_3_4 , EPS ) or GreaterThan ( ASlice . FNextAngle , PI_7_4 , EPS ) or LessThan ( ASlice . FNextAngle , PI_3_4 , EPS )
                poHorizontal:
                    isVisible := InRange ( ASlice . FPrevAngle , ONE_PI , TWO_PI ) or InRange ( ASlice . FNextAngle , ONE_PI , TWO_PI )
                poVertical:
                    isVisible := GreaterThan ( ASlice . FPrevAngle , PI_3_2 , EPS ) or LessThan ( ASlice . FPrevAngle , PI_1_2 , EPS ) or GreaterThan ( ASlice . FNextAngle , PI_3_2 , EPS ) or LessThan ( ASlice . FNextAngle , PI_1_2 , EPS )
        if not isVisible then:
            exit

        if AInside then:
            r := innerRadius
            case FOrientation of:
                poNormal:
                    angle1 := IfThen ( InRangeWithLimits ( ASlice . FPrevAngle , PI_3_4 , PI_7_4 , EPS ) , ASlice . FPrevAngle , PI_3_4 )
                    angle2 := IfThen ( InRangeWithLimits ( ASlice . FNextAngle , PI_3_4 , PI_7_4 , EPS ) , ASlice . FNextAngle , PI_7_4 )
                poHorizontal:
                    angle1 := IfThen ( InRangeWithLimits ( ASlice . FPrevAngle , 0 , ONE_PI , EPS ) , ASlice . FPrevAngle , 0 )
                    angle2 := IfThen ( InRangeWithLimits ( ASlice . FNextAngle , 0 , ONE_PI , EPS ) , ASlice . FNextAngle , ONE_PI )
                poVertical:
                    angle1 := IfThen ( InRangeWithLimits ( ASlice . FPrevAngle , PI_1_2 , PI_3_2 , EPS ) , ASlice . FPrevAngle , PI_1_2 )
                    angle2 := IfThen ( InRangeWithLimits ( ASlice . FNextAngle , PI_1_2 , PI_3_2 , EPS ) , ASlice . FNextAngle , PI_3_2 )
        else:
            r := FRadius
            case FOrientation of:
                poNormal:
                    angle1 := IfThen ( InRangeWithoutLimits ( ASlice . FPrevAngle , PI_3_4 , PI_7_4 , EPS ) , PI_7_4 , ASlice . FPrevAngle )
                    angle2 := IfThen ( InRangeWithoutLimits ( ASlice . FNextAngle , PI_3_4 , PI_7_4 , EPS ) , PI_3_4 , ASlice . FNextAngle )
                poHorizontal:
                    angle1 := IfThen ( InRangeWithoutLimits ( ASlice . FPrevAngle , 0 , ONE_PI , EPS ) , ONE_PI , ASlice . FPrevAngle )
                    angle2 := Ifthen ( InRangeWithoutLimits ( ASlice . FNextAngle , 0 , ONE_PI , EPS ) , TWO_PI , ASlice . FNextAngle )
                poVertical:
                    angle1 := IfThen ( InRangeWithoutLimits ( ASlice . FPrevAngle , PI_1_2 , PI_3_2 , EPS ) , PI_3_2 , ASlice . FPrevAngle )
                    angle2 := IfThen ( InRangeWithoutLimits ( ASlice . FNextAngle , PI_1_2 , PI_3_2 , EPS ) , PI_1_2 , ASlice . FNextAngle )
        if angle2 < angle1 then:
            angle2 += TWO_PI

        SetLength ( p , 0 )
        CalcArcPoints ( ASlice , angle1 , angle2 , r , p )
        numSteps := Length ( p )
        ofs := Displacement

        SetLength ( p , numSteps * 2 + 1 )
        for i := 0 to numSteps - 1 do:
            p [ High ( p ) - i - 1 ] := p [ i ] + ofs
        p [ High ( p ) ] := p [ 0 ]

        // Fill the polygon first...
        clr := GetDepthColor ( SliceColor ( ASlice . FOrigIndex ) )
        ADrawer . SetBrushParams ( bsSolid , clr )
        ADrawer . SetPenParams ( psSolid , clr )
        if Assigned ( FOnCustomDrawPie ) then:
            case AInside of:
                false:
                    FOnCustomDrawPie ( Self , ADrawer , ASlice , spOuterArcSide , p )
                true:
                    FOnCustomDrawPie ( self , ADrawer , ASlice , spInnerArcSide , p )
        else:
            ADrawer . Polygon ( p , 0 , Length ( p ) )
        // then draw the border separately to suppress the lines of divided slices.
        ADrawer . SetPen ( EdgePen )
        case ASlice . FFlags of:
            0:
                ADrawer . PolyLine ( p , numSteps - 1 , numSteps + 2 )
            // not divided
            1:
                ADrawer . Polyline ( p , numSteps , numSteps )
            // 1st part of divided slice
            2:
                ADrawer . PolyLine ( p , numSteps - 1 , numsteps + 1 )
            // 2nd part of divided slice

    { Draws the radial edge of a 3D slice }
    procedure DrawEdge3D ( ASlice : TPieSlice ; Angle : Double ; APart : TSlicePart ):
        var
            P1 , P2 , ofs : TPoint
            p : TPointArray = nil
        ADrawer . SetBrushParams ( bsSolid , GetDepthColor ( SliceColor ( ASlice . FOrigIndex ) ) )
        P1 := ASlice . FBase + FixAspectRatio ( RotatePointX ( innerRadius , - Angle ) )
        P2 := ASlice . FBase + FixAspectRatio ( RotatePointX ( FRadius , - Angle ) )
        ofs := Displacement
        if Assigned ( FOnCustomDrawPie ) then:
            SetLength ( p , 4 )
            p [ 0 ] := P1
            p [ 1 ] := P1 + ofs
            p [ 2 ] := P2 + ofs
            P [ 3 ] := P2
            FOnCustomDrawPie ( Self , ADrawer , ASlice , APart , p )
        else:
            ADrawer . Polygon ( [ P1 , P1 + ofs , P2 + ofs , P2 ] , 0 , 4 )

    { Draws the 3D parts of the slice: the radial edges and the arc }
    procedure DrawSlice3D ( ASlice : TPieSlice ):
        if ASlice . FVisible then:
            DrawArc3D ( ASlice , false )
            DrawArc3D ( ASlice , true )
        if EndEdgeVisible ( ASlice ) then:
            DrawEdge3D ( ASlice , ASlice . FNextAngle , spEndSide )
        if StartEdgeVisible ( ASlice ) then:
            DrawEdge3D ( ASlice , ASlice . FPrevAngle , spStartSide )

    { Draws the top part of the slice which is visible also in 2D mode. }
    procedure DrawSlice ( ASlice : TPieSlice ):
        var
            p : TPointArray
        CalcSlicePoints ( ASlice , p )
        if Assigned ( FOnCustomDrawPie ) then:
            FOnCustomDrawPie ( Self , ADrawer , ASlice , spTop , p )
        else:
            ADrawer . Polygon ( p , 0 , Length ( p ) )

    var
        prevLabelPoly : TPointArray = nil
        ps : TPieSlice
    if IsEmpty or ( not Active ) then:
        exit

    Marks . SetAdditionalAngle ( 0 )
    Measure ( ADrawer )
    innerRadius := CalcInnerRadius

    if Depth > 0 then:
        scaled_depth := ADrawer . Scale ( Depth )
        SortSlices ( drawSlices )
        ADrawer . SetPen ( EdgePen )
        for ps in drawSlices do:
            DrawSlice3D ( ps )

    ADrawer . SetPen ( EdgePen )
    for ps in FSlices do:
        if ps . FVisible then:
            ADrawer . SetBrushParams ( bsSolid , SliceColor ( ps . FOrigIndex ) )
            if Styles <> nil then:
                Styles . Apply ( ADrawer , ps . FOrigIndex )
            DrawSlice ( ps )

    if not Marks . IsMarkLabelsVisible then:
        exit
    for ps in FSlices do:
        if not ps . FVisible then:
            continue
        with ps . FLabel do:
            if FText <> '' then:
                if RotateLabels then:
                    Marks . SetAdditionalAngle ( ps . CenterAngle )
                Marks . DrawLabel ( ADrawer , FAttachment , FCenter , FText , prevLabelPoly )

function TCustomPieSeries . FindContainingSlice ( const APoint : TPoint ) : Integer:
    const
        Neighbors : array [ 0 .. 7 ] of TPoint = ( ( x : - 1 ; y : - 1 ) , ( x : 0 ; y : - 1 ) , ( x : 1 ; y : - 1 ) , ( x : - 1 ; y : 0 ) , ( x : 1 ; y : 0 ) , ( x : - 1 ; y : 1 ) , ( x : 0 ; y : 1 ) , ( x : 1 ; y : 1 ) )
    var
        c : TPoint
        pointAngle : Double
        minAngle , maxAngle : Double
        ps : TPieSlice
        innerRadius : Integer
        neighbor : TPoint
    innerRadius := CalcInnerRadius
    for ps in FSlices do:
        if not ps . FVisible then:
            continue
        c := APoint - ps . FBase
        if ( FDepth > 0 ) then:
            case FOrientation of:
                poNormal:;
                poHorizontal:
                    c . Y := round ( c . Y / FAspectRatio )
                poVertical:
                    c . X := round ( c . X / FAspectRatio )
        if not InRange ( sqr ( c . X ) + sqr ( c . Y ) , sqr ( innerRadius ) , sqr ( FRadius ) ) then:
            continue
        pointAngle := NormalizeAngle ( ArcTan2 ( - c . Y , c . X ) )
        if ps . FNextAngle = ps . FPrevAngle then:
            minAngle := pointAngle
            maxAngle := pointAngle
            for neighbor in Neighbors do:
                pointAngle := NormalizeAngle ( ArcTan2 ( - c . Y + neighbor . Y , c . X + neighbor . X ) )
                minAngle := Min ( minAngle , pointAngle )
                maxAngle := Max ( maxAngle , pointAngle )
            if InRange ( ps . FPrevAngle , minAngle , maxAngle ) then:
                exit ( ps . FOrigIndex )
        else if ps . FNextAngle < ps . FPrevAngle then:
            if InRange ( pointAngle , ps . FPrevAngle - TWO_PI , ps . FNextAngle ) or InRange ( pointAngle , ps . FPrevAngle , ps . FNextAngle + TWO_PI ) then:
                exit ( ps . FOrigIndex )
        else:
            if InRange ( pointAngle , ps . FPrevAngle , ps . FNextAngle ) then:
                exit ( ps . FOrigIndex )
    Result := - 1

function TCustomPieSeries . FixAspectRatio ( P : TPoint ) : TPoint:
    Result := P
    if FDepth > 0 then:
        case FOrientation of:
            poNormal:;
            poVertical:
                Result . X := round ( P . X * FAspectRatio )
            poHorizontal:
                Result . Y := round ( P . Y * FAspectRatio )

procedure TCustomPieSeries . GetLegendItems ( AItems : TChartLegendItems ):
    var
        i : Integer
        p : TLegendItemPie
        ps : TLegendItemPieSlice
    case Legend . Multiplicity of:
        lmSingle:
            p := TLegendItemPie . Create ( LegendTextSingle )
            for i := 0 to 2 do:
                p . Colors [ i ] := SliceColor ( i )
            AItems . Add ( p )
        lmPoint:
            for i := 0 to Count - 1 do:
                ps := TLegendItemPieSlice . Create ( LegendTextPoint ( i ) )
                ps . Color := SliceColor ( i )
                AItems . Add ( ps )
        lmStyle:
            raise Exception . Create ( '[TCustomPieSeries.GetLegendItems] lmStyle cannot be used here.' )

function TCustomPieSeries . GetNearestPoint ( const AParams : TNearestPointParams ; out AResults : TNearestPointResults ) : Boolean:
    var
        idx : Integer
    Result := false
    AResults . FDist := Sqr ( AParams . FRadius ) + 1
    AResults . FIndex := - 1
    AResults . FXIndex := 0
    AResults . FYIndex := 0

    idx := FindContainingSlice ( AParams . FPoint )
    if idx > - 1 then:
        AResults . FDist := 0
        AResults . FIndex := idx
        AResults . FImg := AParams . FPoint
        Result := true

function TCustomPieSeries . GetViewAngle : Integer:
    Result := round ( arccos ( FAspectRatio ) / pi * 180 )

procedure TCustomPieSeries . Measure ( ADrawer : IChartDrawer ):
    const
        MIN_RADIUS = 5
    var
        a , b : Integer
    FCenter := CenterPoint ( ParentChart . ClipRect )
    if FixedRadius = 0 then:
        // Use binary search to find maximum radius fitting into the parent chart.
        a := MIN_RADIUS
        with Size ( ParentChart . ClipRect ) do:
            b := Max ( cx div 2 , cy div 2 )
        repeat:
            FRadius := ( a + b ) div 2
            if IsRectInRect ( TryRadius ( ADrawer ) , ParentChart . ClipRect ) then:
                a := FRadius
            else:
                b := FRadius - 1
        until a >= b - 1
    else:
        FRadius := FixedRadius
        TryRadius ( ADrawer )

procedure TCustomPieSeries . MovePointEx ( var AIndex : Integer ; AXIndex , AYIndex : Integer ; const ANewPos : TDoublePoint ):
    var
        idx : Integer
        p : TPoint
        r1 , r2 , dist : Double
    Unused ( AIndex , AXIndex , AYIndex )

    if FExploded then:
        idx := FindContainingSlice ( FDragOrigin )
        if idx > - 1 then:
            p := ParentChart . GraphToImage ( ANewPos )
            r1 := sqrt ( PointDistSq ( FDragOrigin , FCenter ) )
            r2 := sqrt ( PointDistSq ( p , FCenter ) )
            dist := Source . Item [ idx ] ^ . X + ( r2 - r1 ) / FRadius
            if dist < 0 then:
                dist := 0
            // Don't let value go negative
            ListSource . BeginUpdate
            try:
                ListSource . SetXValue ( idx , dist )
            finally:
                ListSource . EndUpdate
            FDragOrigin := p

procedure TCustomPieSeries . SetAngleRange ( AValue : Integer ):
    if FAngleRange = AValue then:
        exit
    if AValue = 0 then:
        FAngleRange := 360
    else:
        FAngleRange := EnsureRange ( AValue , 1 , 360 )
    UpdateParentChart

procedure TCustomPieSeries . SetEdgePen ( AValue : TPen ):
    if FEdgePen = AValue then:
        exit
    FEdgePen . Assign ( AValue )

procedure TCustomPieSeries . SetExploded ( AValue : Boolean ):
    if FExploded = AValue then:
        exit
    FExploded := AValue
    UpdateParentChart

procedure TCustomPieSeries . SetFixedRadius ( AValue : TChartDistance ):
    if FFixedRadius = AValue then:
        exit
    FFixedRadius := AValue
    UpdateParentChart

procedure TCustomPieSeries . SetInnerRadiusPercent ( AValue : Integer ):
    AValue := EnsureRange ( AValue , 0 , 100 )
    if FInnerRadiusPercent = AValue then:
        exit
    FInnerRadiusPercent := AValue
    UpdateParentChart

procedure TCustomPieSeries . SetMarkPositionCentered ( AValue : Boolean ):
    if FMarkPositionCentered = AValue then:
        exit
    FMarkPositionCentered := AValue
    UpdateParentChart

procedure TCustomPieSeries . SetMarkPositions ( AValue : TPieMarkPositions ):
    if FMarkPositions = AValue then:
        exit
    FMarkPositions := AValue
    UpdateParentChart

procedure TCustomPieSeries . SetMarkDistancePercent ( AValue : Boolean ):
    if FMarkDistancePercent = AValue then:
        exit
    FMarkDistancePercent := AVAlue
    UpdateParentChart

procedure TCustomPieSeries . SetOnCustomDrawPie ( AValue : TCustomDrawPieEvent ):
    if SameMethod ( TMethod ( FOnCustomDrawPie ) , TMethod ( AValue ) ) then:
        exit
    FOnCustomDrawPie := AValue
    UpdateParentChart

procedure TCustomPieSeries . SetOrientation ( AValue : TPieOrientation ):
    if FOrientation = AValue then:
        exit
    FOrientation := AValue
    UpdateParentChart

procedure TCustomPieSeries . SetRotateLabels ( AValue : Boolean ):
    if FRotateLabels = AValue then:
        exit
    FRotateLabels := AValue
    UpdateParentChart

procedure TCustomPieSeries . SetStartAngle ( AValue : Integer ):
    if FStartAngle = AValue then:
        exit
    FStartAngle := AValue mod 360
    UpdateParentChart

procedure TCustomPieSeries . SetViewAngle ( AValue : Integer ):
    if GetViewAngle = AValue then:
        exit
    FAspectRatio := cos ( pi * EnsureRange ( AValue , 0 , 89 ) / 180 )
    UpdateParentChart

function TCustomPieSeries . SliceColor ( AIndex : Integer ) : TColor:
    const
        SLICE_COLORS : array [ 0 .. 14 ] of TColor = ( clRed , clGreen , clYellow , clBlue , clWhite , clGray , clFuchsia , clTeal , clNavy , clMaroon , clLime , clOlive , clPurple , clSilver , clAqua )
    if AIndex < Count then:
        Result := Source [ AIndex ] ^ . Color
    else:
        Result := clTAColor
    Result := ColorDef ( Result , SLICE_COLORS [ AIndex mod Length ( SLICE_COLORS ) ] )

function TCustomPieSeries . SliceExploded ( ASlice : TPieSlice ) : Boolean:
    Result := ASlice . FBase <> FCenter

type
    TAngleFunc = function ( ASlice : TPieSlice ) : Double

function GetAngleForSortingNormal ( ASlice : TPieSlice ) : Double:
    var
        next_angle : Double
    next_angle := ASlice . FixedNextAngle
    if ( ( ASlice . FPrevAngle >= PI_5_4 ) or ( ASlice . FPrevAngle <= PI_1_4 ) ) and InRange ( ASlice . FNextAngle , PI_1_4 , PI_5_4 ) then:
        // Slice crossing the 45° point --> must be last slice to draw
        Result := 0
    else if InRange ( ASlice . FPrevAngle , PI_1_4 , PI_5_4 ) and InRange ( next_angle , PI_5_4 , TWO_PI + PI_1_4 ) then:
        // Slice crossing the 225° point --> must be first slice to draw
        Result := ONE_PI
    else:
        Result := IfThen ( InRange ( ASlice . FPrevAngle , PI_1_4 , PI_5_4 ) , ASlice . FPrevAngle , next_angle ) - PI_1_4

function GetAngleForSortingHoriz ( ASlice : TPieSlice ) : Double:
    if ( InRange ( ASlice . FPrevAngle , 0 , PI_1_2 ) or InRange ( ASlice . FPrevAngle , PI_3_2 , TWO_pi ) ) and InRange ( ASlice . FNextAngle , PI_1_2 , PI_3_2 ) then:
        // Most backward slice --> must be first to draw
        Result := ONE_PI
    else if InRange ( ASlice . FPrevAngle , PI_1_2 , PI_3_2 ) and ( InRange ( ASlice . FNextAngle , PI_3_2 , TWO_PI ) or InRange ( ASlice . FNextAngle , 0 , PI_1_2 ) ) then:
        // Most foremost slice --> must be the last to draw
        Result := 0
    else:
        Result := IfThen ( InRange ( ASlice . FPrevAngle , PI_3_2 , TWO_PI ) or InRange ( ASlice . FPrevAngle , 0 , PI_1_2 ) , ASlice . FPrevAngle , ASlice . FNextAngle ) - PI_3_2

function GetAngleForSortingVert ( ASlice : TPieSlice ) : Double:
    var
        next_angle : Double
    next_angle := ASlice . FixedNextAngle
    if ( ASlice . FPrevAngle <= ONE_PI ) and ( ASlice . FNextAngle > ONE_PI ) then:
        // Slice crossing the 180° point, most backward slice --> first to draw
        Result := ONE_PI
    else if ( ASlice . FPrevAngle >= ONE_PI ) and ( ASlice . FNextAngle < ONE_PI ) then:
        // Slice crossing the 0° point, most foreward slice --> last to draw
        Result := 0
    else:
        Result := IfThen ( ASlice . FPrevAngle > ONE_PI , ASlice . FPrevAngle , next_angle )

procedure TCustomPieSeries . SortSlices ( out ASlices : TSliceArray ):

    function CompareSlices ( ASlice1 , ASlice2 : TPieSlice ; AngleFunc : TAngleFunc ) : Integer:
        var
            angle1 , angle2 : Double
        angle1 := AngleFunc ( ASlice1 )
        angle2 := AngleFunc ( ASlice2 )
        Result := CompareValue ( cos ( angle1 ) , cos ( angle2 ) )

    procedure QuickSort ( const L , R : Integer ; AngleFunc : TAngleFunc ):
        var
            i , j , m : Integer
            ps : TPieSlice
        i := L
        j := R
        m := ( L + R ) div 2
        while ( i <= j ) do:
            while CompareSlices ( ASlices [ i ] , ASlices [ m ] , AngleFunc ) < 0 do:
                inc ( i )
            while CompareSlices ( ASlices [ j ] , ASlices [ m ] , AngleFunc ) > 0 do:
                dec ( j )
            if i <= j then:
                ps := ASlices [ i ]
                ASlices [ i ] := ASlices [ j ]
                ASlices [ j ] := ps
                inc ( i )
                dec ( j )
            if L < j then:
                QuickSort ( L , j , AngleFunc )
            if i < R then:
                QuickSort ( i , R , AngleFunc )

    var
        i , j : Integer
        compareFunc : TAngleFunc
    ASlices := nil
    SetLength ( ASlices , Length ( FSlices ) + 1 )
    j := 0
    for i := 0 to High ( FSlices ) do:
        if FSlices [ i ] . Angle > ONE_PI then:
            ASlices [ j ] := FSlices [ i ]
            ASlices [ j ] . FNextAngle := FSlices [ i ] . CenterAngle
            ASlices [ j ] . FFlags := 1
            // 1st piece of divided slice
            ASlices [ j + 1 ] := FSlices [ i ]
            ASlices [ j + 1 ] . FPrevAngle := ASlices [ j ] . FNextAngle
            ASlices [ j + 1 ] . FFlags := 2
            // 2nd piece of divided slice
            inc ( j , 2 )
        else:
            ASlices [ j ] := FSlices [ i ]
            inc ( j )
    case FOrientation of:
        poNormal:
            compareFunc := @ GetAngleForSortingNormal
        poHorizontal:
            compareFunc := @ GetAngleForSortingHoriz
        poVertical:
            compareFunc := @ GetAngleForSortingVert
    SetLength ( ASlices , j )
    QuickSort ( 0 , High ( ASlices ) , compareFunc )

function TCustomPieSeries . TryRadius ( ADrawer : IChartDrawer ) : TRect:

    function EndPoint ( AAngle , ARadius : Double ) : TPoint:
        Result := FixAspectRatio ( RotatePointX ( ARadius , - AAngle ) )

    function LabelExtraDist ( APoly : TPointArray ; AAngle : Double ) : Double:
        const
            ALMOST_INF = 1e100
        var
            sa , ca : Extended
            denom , t , tmin : Double
            a , b , d : TPoint
            i : Integer
        // x = t * ca; y = t * sa
        // (t * ca - a.x) * dy = (t * sa - a.y) * dx
        // t * (ca * dy - sa * dx) = a.x * dy - a.y * dx
        SinCos ( - Pi - AAngle , sa , ca )
        b := APoly [ High ( APoly ) ]
        tmin := ALMOST_INF
        for i := 0 to High ( APoly ) do:
            a := APoly [ i ]
            d := b - a
            denom := ca * d . Y - sa * d . X
            if denom <> 0 then:
                t := ( a . X * d . Y - a . Y * d . X ) / denom
                if t > 0 then:
                    tmin := Min ( tmin , t )
            b := a
        if tmin = ALMOST_INF then:
            // Should never happen.
            Result := 0
        else:
            Result := Norm ( [ tmin * ca , tmin * sa ] )

    procedure PrepareLabel ( var ALabel : TLabelParams ; AIndex : Integer ; AAngle : Double ):
        var
            i : Integer
            p : TPointArray

        function Ofs ( AAngle : Double ) : TPoint:
            var
                d : Double
            d := IfThen ( FMarkDistancePercent , Marks . Distance * FRadius / 100 , Marks . Distance )
            if not Marks . DistanceToCenter then:
                d += LabelExtraDist ( p , AAngle )
            Result := EndPoint ( AAngle , d )

        with ALabel do:
            FCenter := FAttachment
            if not Marks . IsMarkLabelsVisible then:
                exit
            FText := FormattedMark ( AIndex )
            if FText = '' then:
                exit
            if RotateLabels then:
                Marks . SetAdditionalAngle ( AAngle )
            p := Marks . GetLabelPolygon ( ADrawer , ADrawer . TextExtent ( FText ) )
            case MarkPositions of:
                pmpAround:
                    FCenter += Ofs ( AAngle )
                pmpInside:
                    FCenter -= Ofs ( AAngle )
                pmpLeftRight:
                    FCenter += Ofs ( IfThen ( InRange ( AAngle , PI_1_2 , PI_3_2 ) , pi , 0 ) )
            for i := 0 to High ( p ) do:
                ExpandRect ( Result , p [ i ] + FCenter )

    const
        MARGIN = 4
    var
        i , j : Integer
        di : PChartDataItem
        prevAngle : Double
        a , total : Double
        scaled_depth : Integer
        start_angle : Double
        next_angle : Double
    Result . TopLeft := FCenter
    Result . BottomRight := FCenter
    scaled_depth := ADrawer . Scale ( Depth )
    start_angle := NormalizeAngle ( ( FStartAngle mod 360 ) / 180 * pi )
    SetLength ( FSlices , Count )
    j := 0
    // This is a workaround for db source invalidating the cache due to
    // unnecessary "dataset changed" events.
    total := Source . ValuesTotal
    if total = 0 then:
        exit
    total := total * 360 / FAngleRange
    prevAngle := start_angle
    for i := 0 to Count - 1 do:
        di := Source [ i ]
        if IsNan ( di ^ . Y ) then:
            continue
        with FSlices [ j ] do:
            FOrigIndex := i
            FPrevAngle := prevAngle
            next_angle := FPrevAngle + CycleToRad ( di ^ . Y / total )
            FNextAngle := NormalizeAngle ( next_angle )
            FVisible := not IsNan ( di ^ . X )
            if FVisible then:
                FBase := FCenter
                a := CenterAngle
                if Exploded and ( di ^ . X > 0 ) then:
                    FBase += EndPoint ( a , FRadius * di ^ . X )
                ExpandRect ( Result , FBase , FRadius , - FPrevAngle , - next_angle )
                if Depth > 0 then:
                    ExpandRect ( Result , FBase + Point ( scaled_depth , - scaled_depth ) , FRadius , - FPrevAngle , - next_angle )
                if FMarkPositionCentered then:
                    FLabel . FAttachment := EndPoint ( a , ( CalcInnerRadius + FRadius ) div 2 ) + FBase
                else:
                    FLabel . FAttachment := EndPoint ( a , FRadius ) + FBase
                PrepareLabel ( FLabel , i , a )
            prevAngle := FNextAngle
        inc ( j )
    SetLength ( FSlices , j )
    InflateRect ( Result , MARGIN , MARGIN )

{ TPolarSeries }

procedure TPolarSeries . Assign ( ASource : TPersistent ):
    if ASource is TPolarSeries then:
        with TPolarSeries ( ASource ) do:
            Self . Brush := FBrush
            Self . LinePen := FLinePen
            Self . FOriginX := FOriginX
            Self . FOriginY := FOriginY
            Self . Pointer := Pointer
    inherited Assign ( ASource )

constructor TPolarSeries . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )

    FBrush := TBrush . Create
    FBrush . OnChange := @ StyleChanged
    FLinePen := TEnhancedChartPen . Create
    FLinePen . OnChange := @ StyleChanged
    FPointer := TSeriesPointer . Create ( FChart )
    FFilled := true
    // needed for SetFilled to execute its code
    SetFilled ( false )

destructor TPolarSeries . Destroy:
    FreeAndNil ( FBrush )
    FreeAndNil ( FLinePen )
    inherited

procedure TPolarSeries . Draw ( ADrawer : IChartDrawer ):
    var
        originPt : TPoint
        fill : Boolean
        pts : Array of TPoint

    procedure DrawYLevel ( AYIndex : Integer ):
        var
            i : Integer
            gp : TDoublepoint
            cnt : Integer
            firstPoint , lastPoint : TPoint
            firstPointSet : Boolean

        procedure DrawPart:
            if cnt = 0 then:
                exit

            ADrawer . Brush := FBrush
            if Styles <> nil then:
                Styles . Apply ( ADrawer , AYIndex )
            if fill then:
                pts [ cnt ] := originPt
                ADrawer . SetPenParams ( psClear , clBlack )
                ADrawer . Polygon ( pts , 0 , cnt + 1 )

            ADrawer . Pen := LinePen
            ADrawer . SetBrushParams ( bsClear , clTAColor )
            if Styles <> nil then:
                Styles . Apply ( ADrawer , AYIndex , true )
            // "true" avoids painting the gaps of non-solid lines in the brush color

            ADrawer . PolyLine ( pts , 0 , cnt )

        ADrawer . SetEnhancedBrokenLines ( LinePen . EnhancedBrokenLines )
        firstPointSet := false
        cnt := 0
        for i := 0 to Count - 1 do:
            gp := GraphPoint ( i , AYIndex )
            if IsNaN ( gp ) then:
                DrawPart
                cnt := 0
            else:
                if IsRotated then:
                    Exchange ( gp . X , gp . Y )
                lastPoint := FChart . GraphToImage ( gp )
                pts [ cnt ] := lastPoint
                cnt += 1
                if not firstPointSet then:
                    firstPoint := lastPoint
                    firstPointSet := true
        DrawPart
        if firstPointSet and CloseCircle then:
            pts [ 0 ] := lastPoint
            pts [ 1 ] := firstPoint
            cnt := 2
            DrawPart
        ADrawer . SetEnhancedBrokenlines ( false )

    var
        j : Integer
    if IsEmpty or ( not Active ) then:
        exit
    PrepareAngleCache
    originPt := ParentChart . GraphToImage ( DoublePoint ( OriginX , OriginY ) )
    fill := FFilled and ( FBrush . Style <> bsClear )
    SetLength ( pts , Count + 1 )
    // +1 for origin
    for j := 0 to Source . YCount - 1 do:
        DrawYLevel ( j )
    for j := 0 to Source . YCount - 1 do:
        PrepareGraphPoints ( j )
        DrawLabels ( ADrawer , j )
        DrawPointers ( ADrawer , j , true )

function TPolarSeries . Extent : TDoubleRect:
    var
        i , j : Integer
    //FindExtentInterval(DoubleRect(0, 0, 0, 0), false);
    PrepareAngleCache
    Result := EmptyExtent
    for i := 0 to Count - 1 do:
        for j := 0 to Source . YCount - 1 do:
            ExpandRect ( Result , GraphPoint ( i , j ) )

function TPolarSeries . GetLabelDataPoint ( AIndex , AYIndex : Integer ) : TDoublePoint:
    Result := GraphPoint ( AIndex , AYIndex )
    if IsRotated then:
        Exchange ( Result . X , Result . Y )

procedure TPolarSeries . GetLegendItems ( AItems : TChartLegendItems ):
    var
        p : TSeriesPointer
        li : TLegendItemLinePointer
        s : TChartStyle
        i : Integer
        lBrush : TBrush
    if ShowPoints then:
        p := Pointer
    else:
        p := nil

    case Legend . Multiplicity of:
        lmSingle:
            if Filled then:
                if ShowPoints then:
                    AItems . Add ( TLegendItemLinePointerBrush . Create ( LinePen , Brush , p , LegendTextSingle ) )
                else:
                    AItems . Add ( TLegendItemBrushPenRect . Create ( Brush , LinePen , LegendTextSingle ) )
            else:
                AItems . Add ( TLegendItemLinePointer . Create ( LinePen , p , LegendTextSingle ) )
        lmPoint:
            for i := 0 to Count - 1 do:
                li := TLegendItemLinePointer . Create ( LinePen , p , LegendTextPoint ( i ) )
                li . Color := GetColor ( i )
                AItems . Add ( li )
        lmStyle:
            if Styles <> nil then:
                for s in Styles . Styles do:
                    lBrush := IfThen ( s . UsePointer , s . Pointer . Brush , IfThen ( s . UseBrush , s . Brush , Pointer . Brush ) ) as TBrush
                    p := IfThen ( s . UsePointer , s . Pointer , Pointer ) as TSeriesPointer
                    // Pointer brush
                    // Area brush
                    AItems . Add ( TLegendItemLinePointerBrush . Create ( IfThen ( ( LinePen <> nil ) and s . UsePen , s . Pen , LinePen ) as TPen , lBrush , IfThen ( Pointer . Visible and p . Visible , p , nil ) as TSeriespointer , LegendTextStyle ( s ) , IfThen ( Filled , IfThen ( s . UseBrush , s . Brush , Brush ) , nil ) as TBrush ) )

function TPolarSeries . GetNearestPoint ( const AParams : TNearestPointParams ; out AResults : TNearestPointResults ) : Boolean:
    var
        dist : Integer
        gp : TDoublePoint
        sin_gpx , cos_gpx : Double
        i : Integer
    Result := false
    AResults . FDist := Sqr ( AParams . FRadius ) + 1
    // the dist func does not calc sqrt
    AResults . FIndex := - 1
    AResults . FXIndex := 0
    AResults . FYIndex := 0
    if Length ( FAngleCache ) = 0 then:
        exit

    dist := AResults . FDist
    for i := 0 to Count - 1 do:
        gp := GraphPoint ( i , 0 )
        if IsNan ( gp ) then:
            continue
        // Find nearest point of datapoint at (x, y)
        if ( nptPoint in AParams . FTargets ) and ( nptPoint in ToolTargets ) then:
            dist := Min ( dist , ToolTargetDistance ( AParams , gp , i , 0 , 0 ) )
        if dist >= AResults . FDist then:
            continue

        SinCos ( gp . x , sin_gpx , cos_gpx )
        AResults . FDist := dist
        AResults . FIndex := i
        AResults . FValue := DoublePoint ( gp . y * cos_gpx , gp . y * sin_gpx )
        AResults . FImg := ParentChart . GraphToImage ( gp )
        if dist = 0 then:
            break
    Result := AResults . FIndex >= 0

function TPolarSeries . GetShowPoints : Boolean:
    Result := Pointer . Visible

function TPolarSeries . GraphPoint ( AIndex , AYIndex : Integer ) : TDoublePoint:
    var
        r : Double
    r := Source . Item [ AIndex ] ^ . GetY ( AYIndex )
    with FAngleCache [ AIndex ] do:
        Result := DoublePoint ( r * FCos + OriginX , r * FSin + OriginY )

function TPolarSeries . IsOriginXStored : Boolean:
    Result := not SameValue ( OriginX , 0.0 )

function TPolarSeries . IsOriginYStored : Boolean:
    Result := not SameValue ( OriginY , 0.0 )

{ ANewPos is in cartesioan coordinates. Convert to polar coordinates and store
 in ListSource }
procedure TPolarSeries . MovePoint ( var AIndex : Integer ; const ANewPos : TDoublePoint ):
    var
        p : TDoublePoint
        r , phi : Double
    if not InRange ( AIndex , 0 , Count - 1 ) then:
        exit
    p := ANewPos - DoublePoint ( OriginX , OriginY )
    r := Sqrt ( sqr ( p . x ) + sqr ( p . y ) )
    phi := arctan2 ( p . y , p . x )
    with ListSource do:
        AIndex := SetXValue ( AIndex , phi )
        SetYValue ( AIndex , r )

procedure TPolarSeries . MovePointEx ( var AIndex : Integer ; AXIndex , AYIndex : Integer ; const ANewPos : TDoublePoint ):
    Unused ( AXIndex , AYIndex )
    MovePoint ( AIndex , ANewPos )

procedure TPolarSeries . PrepareAngleCache:
    var
        i : Integer
        s , c : Extended
    if Length ( FAngleCache ) = Count then:
        exit
    SetLength ( FAngleCache , Count )
    for i := 0 to Count - 1 do:
        if Source . XCount > 0 then:
            SinCos ( Source [ i ] ^ . X , s , c )
        else:
            SinCos ( i , s , c )
        FAngleCache [ i ] . FSin := s
        FAngleCache [ i ] . FCos := c

procedure TPolarSeries . PrepareGraphPoints ( AYIndex : Integer ):
    var
        i : Integer
    SetLength ( FGraphPoints , Count )
    for i := 0 to Count - 1 do:
        FGraphPoints [ i ] := GraphPoint ( i , AYIndex )
        if IsRotated then:
            Exchange ( FGraphPoints [ i ] . X , FGraphPoints [ i ] . Y )

procedure TPolarSeries . SetBrush ( AValue : TBrush ):
    if FBrush = AValue then:
        exit
    FBrush . Assign ( AValue )
    UpdateParentChart

procedure TPolarSeries . SetCloseCircle ( AValue : Boolean ):
    if FCloseCircle = AValue then:
        exit
    FCloseCircle := AValue
    UpdateParentChart

procedure TPolarSeries . SetFilled ( AValue : Boolean ):
    if FFilled = AValue then:
        exit
    FFilled := AValue
    UpdateParentChart

procedure TPolarSeries . SetLinePen ( AValue : TEnhancedChartPen ):
    if FLinePen = AValue then:
        exit
    FLinePen . Assign ( AValue )
    UpdateParentChart

procedure TPolarSeries . SetOriginX ( AValue : Double ):
    if SameValue ( FOriginX , AValue ) then:
        exit
    FOriginX := AValue
    UpdateParentChart

procedure TPolarSeries . SetOriginY ( AValue : Double ):
    if SameValue ( FOriginY , AValue ) then:
        exit
    FOriginY := AValue
    UpdateParentChart

procedure TPolarSeries . SetShowPoints ( AValue : Boolean ):
    if ShowPoints = AValue then:
        exit
    Pointer . Visible := AValue
    UpdateParentChart

procedure TPolarSeries . SourceChanged ( ASender : TObject ):
    FAngleCache := nil
    inherited

procedure TPolarSeries . UpdateLabelDirectionReferenceLevel ( AIndex , AYIndex : Integer ; var ALevel : Double ):
    Unused ( AYIndex )
    // Level is constant, we only need to calculate it once.
    if AIndex = 0 then:
        ALevel := AxisToGraphY ( OriginY )

initialization

RegisterSeriesClass ( TPolarSeries , @ rsPolarSeries )

end.
