{

 Function series for TAChart.

 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

 Authors: Alexander Klenin

}
 unit TAFuncSeries

{$MODE ObjFPC}
{$H+}
{$WARN 6058 off : Call to subroutine "$1" marked as inline is not inlined}

interface

uses Classes , Graphics , typ , Types , IntfGraphics , TAChartUtils , TACustomFuncSeries , TACustomSeries , TACustomSource , TASources , TADrawUtils , TAFitUtils , TALegend , TATypes , TAFitLib , TAStyles , TAColorMap

const
    DEF_FUNC_STEP = 2
    DEF_ADAPTIVE_FUNC_STEP = 20
    DEF_PIXEL_OVERSAMPLING = 16
    DEF_SPLINE_DEGREE = 3
    DEF_SPLINE_STEP = 4
    DEF_FIT_STEP = 4
    DEF_FIT_PARAM_COUNT = 3
    DEF_COLORMAP_STEP = 4
    DEF_COLORMAP_LEGENDFORMAT = 'z ≤ %1:g|%g < z ≤ %g|%g < z'

type
    TFuncCalculateEvent = procedure ( const AX : Double ; out AY : Double ) of object

    TFuncSeriesStep = 1 .. MaxInt

    TFuncStepMode = ( smConstant , smAdaptive )

    TCustomFuncSeries = class ( TBasicFuncSeries ):
        strict private
        FDomainExclusions : TIntervalList
        FEpsilon : Integer
        FExtentAutoY : Boolean
        FPen : TEnhancedChartPen
        FPixelOverSampling : Integer
        FSavedStep : array [ TFuncStepMode ] of TFuncSeriesStep
        FStep : TFuncSeriesStep
        FStepMode : TFuncStepMode

        procedure SetEpsilon ( AValue : Integer )
        procedure SetExtentAutoY ( AValue : Boolean )
        procedure SetPen ( AValue : TEnhancedChartPen )
        procedure SetPixelOverSampling ( AValue : Integer )
        procedure SetStep ( AValue : TFuncSeriesStep )
        procedure SetStepMode ( AValue : TFuncStepMode )

        protected
        function DoCalculate ( AX : Double ) : Double; virtual; abstract;
        procedure GetBounds ( var ABounds : TDoubleRect ); override;
        procedure GetLegendItems ( AItems : TChartLegendItems ); override;
        property Epsilon : Integer read FEpsilon write FEpsilon default 1
        property PixelOversampling : Integer read FPixelOverSampling write SetPixelOversampling default DEF_PIXEL_OVERSAMPLING
        property StepMode : TFuncStepMode read FStepMode write SetStepMode default smConstant

        public
        procedure Assign ( ASource : TPersistent ); override;
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Draw ( ADrawer : IChartDrawer ); override;
        function GetNearestPoint ( const AParams : TNearestPointParams ; out AResults : TNearestPointResults ) : Boolean; override;
        public
        property DomainExclusions : TIntervalList read FDomainExclusions
        published
        property AxisIndexX
        property AxisIndexY
        property ExtentAutoY : Boolean read FExtentAutoY write SetExtentAutoY default false
        property Pen : TEnhancedChartPen read FPen write SetPen
        property Step : TFuncSeriesStep read FStep write SetStep default DEF_FUNC_STEP

    TFuncSeries = class ( TCustomFuncSeries ):
        strict private
        FOnCalculate : TFuncCalculateEvent
        procedure SetOnCalculate ( AValue : TFuncCalculateEvent )
        protected
        function DoCalculate ( AX : Double ) : Double; override;
        procedure GetBounds ( var ABounds : TDoubleRect ); override;
        public
        procedure Assign ( ASource : TPersistent ); override;
        procedure Draw ( ADrawer : IChartDrawer ); override;
        function IsEmpty : Boolean; override;
        published
        property Epsilon
        property PixelOverSampling
        property StepMode
        property OnCalculate : TFuncCalculateEvent read FOnCalculate write SetOnCalculate

    TParametricCurveCalculateEvent = procedure ( const AT : Double ; out AX , AY : Double ) of object

    TParametricCurveSeries = class ( TBasicFuncSeries ):
        strict private
        FOnCalculate : TParametricCurveCalculateEvent
        FParamMax : Double
        FParamMaxStep : Double
        FParamMin : Double
        FPen : TEnhancedChartPen
        FStep : TFuncSeriesStep
        function DoCalculate ( AT : Double ) : TDoublePoint
        function ParamMaxIsStored : Boolean
        function ParamMaxStepIsStored : Boolean
        function ParamMinIsStored : Boolean
        procedure SetOnCalculate ( AValue : TParametricCurveCalculateEvent )
        procedure SetParamMax ( AValue : Double )
        procedure SetParamMaxStep ( AValue : Double )
        procedure SetParamMin ( AValue : Double )
        procedure SetPen ( AValue : TEnhancedChartPen )
        procedure SetStep ( AValue : TFuncSeriesStep )
        protected
        procedure GetLegendItems ( AItems : TChartLegendItems ); override;
        public
        procedure Assign ( ASource : TPersistent ); override;
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Draw ( ADrawer : IChartDrawer ); override;
        function IsEmpty : Boolean; override;
        published
        property AxisIndexX
        property AxisIndexY
        property OnCalculate : TParametricCurveCalculateEvent read FOnCalculate write SetOnCalculate
        property ParamMax : Double read FParamMax write SetParamMax stored ParamMaxIsStored
        property ParamMaxStep : Double read FParamMaxStep write SetParamMaxStep stored ParamMaxStepIsStored
        property ParamMin : Double read FParamMin write SetParamMin stored ParamMinIsStored
        property Pen : TEnhancedChartPen read FPen write SetPen
        property Step : TFuncSeriesStep read FStep write SetStep default DEF_FUNC_STEP

    TSplineDegree = 1 .. 100

    { TBSplineSeries }

    TBSplineSeries = class ( TBasicPointSeries ):
        strict private
        FDegree : TSplineDegree
        FPen : TEnhancedChartPen
        FStep : TFuncSeriesStep

        procedure InternalPrepareGraphPoints
        procedure SetDegree ( AValue : TSplineDegree )
        procedure SetPen ( AValue : TEnhancedChartPen )
        procedure SetStep ( AValue : TFuncSeriesStep )
        protected
        procedure GetLegendItems ( AItems : TChartLegendItems ); override;
        public
        procedure Assign ( ASource : TPersistent ); override;
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        function Calculate ( AX : Double ) : Double
        procedure Draw ( ADrawer : IChartDrawer ); override;
        function GetNearestPoint ( const AParams : TNearestPointParams ; out AResults : TNearestPointResults ) : Boolean; override;
        published
        property Active default true
        property AxisIndexX
        property AxisIndexY
        property ShowInLegend
        property Source
        property Title
        property ZPosition
        published
        property Degree : TSplineDegree read FDegree write SetDegree default DEF_SPLINE_DEGREE
        property MarkPositions
        property Marks
        property Pen : TEnhancedChartPen read FPen write SetPen
        property Pointer
        property Step : TFuncSeriesStep read FStep write SetStep default DEF_SPLINE_STEP
        property Styles
        property ToolTargets default [ nptPoint , nptCustom ]
        property XErrorBars
        property YErrorBars
        property OnCustomDrawPointer
        property OnGetPointerStyle

    TBadDataChartPen = class ( TEnhancedChartPen ):
        published
        property Color default clRed

    TCubicSplineOptions = set of ( csoDrawUnorderedX , csoExtrapolateLeft , csoExtrapolateRight )

    TCubicSplineType = ( cstNatural , cstHermiteMonotone )

    TCubicSplineSeries = class ( TBasicPointSeries ):
        strict private
        FBadDataPen : TBadDataChartPen
        FCachedExtent : TDoubleRect
        FOptions : TCubicSplineOptions
        FSplineType : TCubicSplineType
        FPen : TEnhancedChartPen
        FStep : TFuncSeriesStep
        FX , FY : array of ArbFloat
        procedure SetPen ( AValue : TEnhancedChartPen )
        procedure SetStep ( AValue : TFuncSeriesStep )
        strict private
        type
            TSpline = class:
                public
                FOwner : TCubicSplineSeries
                FCoeff : array of ArbFloat
                FIntervals : TIntervalList
                FIsUnorderedX : Boolean
                FSourceStartIndex : Integer
                FFirstCacheIndex , FLastCacheIndex : Integer
                constructor Create ( AOwner : TCubicSplineSeries )
                destructor Destroy; override;
                function Calculate ( AX : Double ) : Double
                function IsFewPoints : Boolean; inline;
                function PrepareCoeffs ( ASource : TCustomChartSource ; var ASourceIndex , ACacheIndex : Integer ) : Boolean
                procedure PrepareIntervals

        var FSplines : array of TSpline
        procedure FreeSplines
        function GetSplineXRange ( ASpline : TSpline ; out AXMin , AXMax : Double ) : Boolean
        function IsUnorderedVisible : Boolean; inline;
        procedure PrepareCoeffs
        procedure SetBadDataPen ( AValue : TBadDataChartPen )
        procedure SetOptions ( AValue : TCubicSplineOptions )
        procedure SetSplineType ( AValue : TCubicSplineType )
        protected
        procedure GetLegendItems ( AItems : TChartLegendItems ); override;
        procedure SourceChanged ( ASender : TObject ); override;
        public
        procedure Assign ( ASource : TPersistent ); override;
        function Calculate ( AX : Double ) : Double
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Draw ( ADrawer : IChartDrawer ); override;
        function Extent : TDoubleRect; override;
        function GetNearestPoint ( const AParams : TNearestPointParams ; out AResults : TNearestPointResults ) : Boolean; override;
        published
        property Active default true
        property AxisIndexX
        property AxisIndexY
        property MarkPositions
        property Marks
        property Pointer
        property ShowInLegend
        property Source
        property Title
        property ToolTargets default [ nptPoint , nptCustom ]
        property ZPosition
        property OnCustomDrawPointer
        property OnGetPointerStyle
        published
        // Used when data is not suitable for drawing cubic spline --
        // e.g. points are not ordered by X value.
        property BadDataPen : TBadDataChartPen read FBadDataPen write SetBadDataPen
        property Options : TCubicSplineOptions read FOptions write SetOptions default [ ]
        property Pen : TEnhancedChartPen read FPen write SetPen
        property SplineType : TCubicSplineType read FSplineType write SetSplineType default cstNatural
        property Step : TFuncSeriesStep read FStep write SetStep default DEF_SPLINE_STEP
        property XErrorBars
        property YErrorBars

    TFitSeries = class

    TFitParamsState = ( fpsUnknown , fpsInvalid , fpsValid )
    TFitFuncIndex = 0 .. MaxInt
    TFitFuncEvent = procedure ( AIndex : TFitFuncIndex ; AFitFunc : TFitFunc ) of object
    TFitEquationTextEvent = procedure ( ASeries : TFitSeries ; AEquationText : IFitEquationText ) of object

    TFitSeries = class ( TBasicPointSeries ):
        strict private
        FAutoFit : Boolean
        FDrawFitRangeOnly : Boolean
        FUseCombinedExtentY : Boolean
        FFitEquation : TFitEquation
        FFitParams : TFitParamArray
        // raw values, not transformed!
        FFitRange : TChartRange
        FFixedParams : String
        FOnFitComplete : TNotifyEvent
        FOnFitEquationText : TFitEquationTextEvent
        FPen : TEnhancedChartPen
        FState : TFitParamsState
        FStep : TFuncSeriesStep
        FErrCode : TFitErrCode
        FFitStatistics : TFitStatistics
        FConfidenceLevel : Double
        FLockFit : Integer
        function GetParam ( AIndex : Integer ) : Double
        function GetParamCount : Integer
        function GetParamError ( AIndex : Integer ) : Double
        function GetParam_RawError ( AIndex : Integer ) : Double
        function GetParam_RawValue ( AIndex : Integer ) : Double
        function GetParam_tValue ( AIndex : Integer ) : Double
        function IsFixedParamsStored : Boolean
        procedure SetConfidenceLevel ( AValue : Double )
        procedure SetDrawFitRangeOnly ( AValue : Boolean )
        procedure SetFitEquation ( AValue : TFitEquation )
        procedure SetFitRange ( AValue : TChartRange )
        procedure SetFixedParams ( AValue : String )
        procedure SetParamCount ( AValue : Integer )
        procedure SetPen ( AValue : TEnhancedChartPen )
        procedure SetStep ( AValue : TFuncSeriesStep )
        procedure SetUseCombinedExtentY ( AValue : Boolean )
        procedure GetInterval ( const Ax : Double ; out AY : Double ; IsUpper , IsPrediction : Boolean )
        function GetParam_pValue ( AIndex : Integer ) : Double
        strict protected
        procedure CalcXRange ( out AXMin , AXMax : Double )
        function TransformX ( AX : Double ) : Extended; inline;
        function TransformY ( AY : Double ) : Extended; inline;
        protected
        procedure AfterAdd; override;
        procedure GetLegendItems ( AItems : TChartLegendItems ); override;
        procedure InvalidateFitResults; virtual;
        procedure Loaded; override;
        function PrepareFitParams : boolean
        function PrepareIntervals : TIntervalList; virtual;
        procedure SourceChanged ( ASender : TObject ); override;
        public
        procedure Assign ( ASource : TPersistent ); override;
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        public
        procedure BeginUpdate
        function Calculate ( AX : Double ) : Double; virtual;
        procedure Clear; override;
        procedure Draw ( ADrawer : IChartDrawer ); override;
        procedure EndUpdate
        function ErrorMsg : String
        procedure ExecFit; virtual;
        function Extent : TDoubleRect; override;
        function EquationText : IFitEquationText
        function FitParams : TDoubleDynArray
        procedure GetConfidenceLimits ( AIndex : Integer ; out ALower , AUpper : Double )
        procedure GetLowerConfidenceInterval ( const Ax : Double ; out AY : Double )
        procedure GetUpperConfidenceInterval ( const Ax : Double ; out AY : Double )
        procedure GetLowerPredictionInterval ( const Ax : Double ; out AY : Double )
        procedure GetUpperPredictionInterval ( const Ax : Double ; out AY : Double )
        function GetNearestPoint ( const AParams : TNearestPointParams ; out AResults : TNearestPointResults ) : Boolean; override;
        procedure SetFitBasisFunc ( AIndex : TFitFuncIndex ; AFitFunc : TFitFunc ; AFitFuncName : String )
        public
        // properties
        property Param [ AIndex : Integer ] : Double read GetParam
        property ParamError [ AIndex : Integer ] : Double read GetParamError
        property Param_pValue [ AIndex : Integer ] : Double read GetParam_pValue
        property Param_tValue [ AIndex : Integer ] : Double read GetParam_tValue
        property FitStatistics : TFitStatistics read FFitStatistics
        property ConfidenceLevel : Double read FConfidenceLevel write SetConfidenceLevel
        property ErrCode : TFitErrCode read FErrCode
        property State : TFitParamsState read FState
        published
        property AutoFit : Boolean read FAutoFit write FAutoFit default true
        property AxisIndexX
        property AxisIndexY
        property DrawFitRangeOnly : Boolean read FDrawFitRangeOnly write SetDrawFitRangeOnly default true
        property FitEquation : TFitEquation read FFitEquation write SetFitEquation default fePolynomial
        property FitRange : TChartRange read FFitRange write SetFitRange
        property FixedParams : String read FFixedParams write SetFixedParams stored IsFixedParamsStored
        property MarkPositions
        property Marks
        property ParamCount : Integer read GetParamCount write SetParamCount default DEF_FIT_PARAM_COUNT
        property Pen : TEnhancedChartPen read FPen write SetPen
        property Pointer
        property Source
        property Step : TFuncSeriesStep read FStep write SetStep default DEF_FIT_STEP
        property ToolTargets default [ nptPoint , nptCustom ]
        property UseCombinedExtentY : Boolean read FUseCombinedExtentY write SetUseCombinedExtentY default false
        property XErrorBars
        property YErrorBars
        property OnCustomDrawPointer
        property OnFitComplete : TNotifyEvent read FOnFitComplete write FOnFitComplete
        property OnFitEquationText : TFitEquationTextEvent read FOnFitEquationText write FOnFitEquationText
        property OnGetPointerStyle

    TColorMapPalette = TAColorMap . TColorMapPalette

    TFuncCalculate3DEvent = procedure ( const AX , AY : Double ; out AZ : Double ) of object

    TCustomColorMapSeries = class ( TBasicFuncSeries ):
        public
        type
            TUseImage = ( cmuiAuto , cmuiAlways , cmuiNever )
        strict private
        FBrush : TBrush
        FColorMap : TColorMap
        FStepX : TFuncSeriesStep
        FStepY : TFuncSeriesStep
        FUseImage : TUseImage
        FBufferImage : TLazIntfImage
        function GetBuiltinColorSource : TListChartSource
        function GetBuiltinPalette : TColorMapPalette
        function GetColorSource : TCustomChartSource
        function GetInterpolate : Boolean
        function GetPaletteMax : Double
        function GetPaletteMin : Double
        function IsColorSourceStored : boolean
        function IsPaletteMaxStored : Boolean
        function IsPaletteMinStored : Boolean
        procedure SetBrush ( AValue : TBrush )
        procedure SetBuiltinPalette ( AValue : TColorMapPalette )
        procedure SetColorSource ( AValue : TCustomChartSource )
        procedure SetInterpolate ( AValue : Boolean )
        procedure SetPaletteMax ( AValue : Double )
        procedure SetPaletteMin ( AValue : Double )
        procedure SetStepX ( AValue : TFuncSeriesStep )
        procedure SetStepY ( AValue : TFuncSeriesStep )
        procedure SetUseImage ( AValue : TUseImage )
        protected
        FMinZ , FMaxZ : Double
        function BufferImageValid : Boolean
        procedure GetLegendItems ( AItems : TChartLegendItems ); override;
        procedure GetZRange ( ARect : TRect ; dx , dy : Integer )
        class procedure GetXYCountNeeded ( out AXCount , AYCount : Cardinal ); virtual;
        procedure InvalidateBufferImage
        property BuiltinColorSource : TListChartSource read GetBuiltinColorSource

        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Assign ( ASource : TPersistent ); override;
        public
        procedure ClipRectChanged; override;
        procedure Draw ( ADrawer : IChartDrawer ); override;
        function FunctionValue ( AX , AY : Double ) : Double; virtual;
        function IsEmpty : Boolean; override;
        published
        property AxisIndexX
        property AxisIndexY
        property Brush : TBrush read FBrush write SetBrush
        property BuiltInPalette : TColorMapPalette read GetBuiltinPalette write SetBuiltinPalette default cmpHot
        property BuiltInPaletteMax : Double read GetPaletteMax write SetPaletteMax stored IsPaletteMaxStored
        property BuiltInPaletteMin : Double read GetPaletteMin write SetPaletteMin stored IsPaletteMinStored
        property ColorSource : TCustomChartSource read GetColorSource write SetColorSource stored IsColorSourceStored
        property Interpolate : Boolean read GetInterpolate write SetInterpolate default false
        property StepX : TFuncSeriesStep read FStepX write SetStepX default DEF_COLORMAP_STEP
        property StepY : TFuncSeriesStep read FStepY write SetStepY default DEF_COLORMAP_STEP
        property UseImage : TUseImage read FUseImage write SetUseImage default cmuiAuto

    TColorMapSeries = class ( TCustomColorMapSeries ):
        private
        FOnCalculate : TFuncCalculate3DEvent
        procedure SetOnCalculate ( AValue : TFuncCalculate3DEvent )
        public
        procedure Assign ( ASource : TPersistent ); override;
        function FunctionValue ( AX , AY : Double ) : Double; override;
        function IsEmpty : Boolean; override;
        published
        property OnCalculate : TFuncCalculate3DEvent read FOnCalculate write SetOnCalculate

    // Builds an equation string based on the parameters and the type of equation.
    // AXText and AYText are placeholders for the x and y variables, respectively.
    // Parameters are formatted by passing ANumFormat to the "Format" function.
function ParamsToEquation ( AEquation : TFitEquation ; const AParams : array of Double ; ANumFormat : String ; AXText : String = 'x' ; AYText : String = 'y' ) : String

implementation

uses ipf , GraphType , Math , spe , StrUtils , SysUtils , LazMethodList , TAChartStrConsts , TAGeometry , TAGraph , TAMath

const
    DEF_PARAM_MIN = 0.0
    DEF_PARAM_MAX = 1.0

    SIndexOutOfRange = '[%s.%s] Index out of range.'

type
    TFitSeriesRange = class ( TChartRange ):
        strict private
        FSeries : TFitSeries
        strict protected
        procedure StyleChanged ( ASender : TObject ); override;
        public
        constructor Create ( ASeries : TFitSeries )

    TLegendItemColorMap = class ( TLegendItem ):
        strict private
        FColor2 : TColor
        FFramePen : TChartPen
        public
        constructor Create ( AColor1 , AColor2 : TColor ; AFramePen : TChartPen ; const AText : String )
        procedure Draw ( ADrawer : IChartDrawer ; const ARect : TRect ); override;

function ParamsToEquation ( AEquation : TFitEquation ; const AParams : array of Double ; ANumFormat , AXText , AYText : String ) : String:
    Result := TFitEquationText . Create . Equation ( AEquation ) . X ( AXText ) . Y ( AYText ) . NumFormat ( ANumFormat ) . Params ( AParams )

// Workaround for numlib issue with too-small arguments of exp()
// https://bugs.freepascal.org/view.php?id=34434
function exp ( x : ArbFloat ) : ArbFloat:
    Result := system . exp ( x )

{ TColorMapLegendItem }

constructor TLegendItemColorMap . Create ( AColor1 , AColor2 : TColor ; AFramePen : TChartPen ; const AText : String ):
    inherited Create ( AText )
    Color := AColor1
    FColor2 := AColor2
    FFramePen := AFramePen

procedure TLegendItemColorMap . Draw ( ADrawer : IChartDrawer ; const ARect : TRect ):
    var
        x , w , pw : Integer
        c : TColor
    inherited Draw ( ADrawer , ARect )
    with FFramePen do:
        pw := Math . IfThen ( EffVisible , ( Width + 1 ) div 2 , 0 )
    w := ARect . Right - ARect . Left - 2 * pw
    if w <= 0 then:
        exit
    for x := ARect . Left + pw to ARect . Right - pw do:
        c := InterpolateRGB ( Color , FColor2 , ( x - ARect . Left - pw ) / w )
        ADrawer . SetPenParams ( psSolid , c )
        ADrawer . Line ( x , ARect . Top , x , ARect . Bottom - 1 )
    if pw > 0 then:
        ADrawer . Pen := FFramePen
        ADrawer . SetPenColor ( FFramePen . Color )
        ADrawer . SetBrushParams ( bsClear , clTAColor )
        ADrawer . Rectangle ( ARect )

{ TFitSeriesRange }

constructor TFitSeriesRange . Create ( ASeries : TFitSeries ):
    inherited Create ( ASeries . ParentChart )
    FSeries := ASeries

procedure TFitSeriesRange . StyleChanged ( ASender : TObject ):
    FSeries . InvalidateFitResults
    //  if FSeries.AutoFit then FSeries.ExecFit;
    inherited

{ TCustomFuncSeries }

procedure TCustomFuncSeries . Assign ( ASource : TPersistent ):
    if ASource is TCustomFuncSeries then:
        with TCustomFuncSeries ( ASource ) do:
            Self . FDomainExclusions . Assign ( FDomainExclusions )
            Self . FEpsilon := FEpsilon
            Self . FExtentAutoY := FExtentAutoY
            Self . Pen := FPen
            Self . FPixelOverSampling := FPixelOverSampling
            Self . FStep := FStep
            Self . FStepMode := FStepMode
    inherited Assign ( ASource )

constructor TCustomFuncSeries . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FDomainExclusions := TIntervalList . Create
    FDomainExclusions . OnChange := @ StyleChanged
    FPen := TEnhancedChartPen . Create
    FPen . OnChange := @ StyleChanged
    FPixelOverSampling := DEF_PIXEL_OVERSAMPLING
    FSavedStep [ smConstant ] := DEF_FUNC_STEP
    FSavedStep [ smAdaptive ] := DEF_ADAPTIVE_FUNC_STEP
    FStepMode := smConstant
    FStep := FSavedStep [ FStepMode ]
    FEpsilon := 1

destructor TCustomFuncSeries . Destroy:
    FreeAndNil ( FDomainExclusions )
    FreeAndNil ( FPen )
    inherited

procedure TCustomFuncSeries . Draw ( ADrawer : IChartDrawer ):
    if IsEmpty or ( not Active ) then:
        exit
    if not RequestValidChartScaling then:
        exit

    ADrawer . SetBrushParams ( bsClear , clTAColor )
    ADrawer . Pen := Pen
    if Pen . Color = clDefault then:
        ADrawer . SetPenColor ( FChart . GetDefaultColor ( dctFont ) )
    else:
        ADrawer . SetPenColor ( Pen . Color )
    with TDrawFuncHelper . Create ( Self , DomainExclusions , @ DoCalculate , Step , Pen . EnhancedBrokenLines ) do:
        try:
            if ( Self . StepMode = smAdaptive ) then:
                SetAdaptiveMode ( Self . PixelOversampling , Self . Epsilon )
            DrawFunction ( ADrawer )
        finally:
            Free

procedure TCustomFuncSeries . GetBounds ( var ABounds : TDoubleRect ):
    var
        ymin , ymax : Double
    inherited GetBounds ( ABounds )
    if not Extent . UseXMin or not Extent . UseXMax or not ExtentAutoY then:
        exit
    if IsEmpty or ( not Active ) then:
        exit
    if not RequestValidChartScaling then:
        exit

    with TDrawFuncHelper . Create ( Self , DomainExclusions , @ DoCalculate , Step ) do:
        try:
            if ( Self . StepMode = smAdaptive ) then:
                SetAdaptiveMode ( Self . PixelOversampling , Self . Epsilon )
            ymin := SafeInfinity
            ymax := NegInfinity
            CalcAxisExtentY ( ABounds . a . X , ABounds . b . X , ymin , ymax )
            if not Extent . UseYMin or ( ymin > Extent . YMin ) then:
                ABounds . a . Y := ymin
            if not Extent . UseYMax or ( ymax < Extent . YMax ) then:
                ABounds . b . Y := ymax
        finally:
            Free

procedure TCustomFuncSeries . GetLegendItems ( AItems : TChartLegendItems ):
    AItems . Add ( TLegendItemLine . Create ( Pen , LegendTextSingle ) )

function TCustomFuncSeries . GetNearestPoint ( const AParams : TNearestPointParams ; out AResults : TNearestPointResults ) : Boolean:
    // As in TBasicPointSeries.GetNearestPoint()
    AResults . FDist := Sqr ( AParams . FRadius ) + 1
    AResults . FIndex := - 1
    AResults . FXIndex := 0
    AResults . FYIndex := 0
    if IsEmpty then:
        exit ( false )
    if not RequestValidChartScaling then:
        exit ( false )

    with TDrawFuncHelper . Create ( Self , DomainExclusions , @ DoCalculate , Step ) do:
        try:
            if ( Self . StepMode = smAdaptive ) then:
                SetAdaptiveMode ( Self . PixelOversampling , Self . Epsilon )
            Result := GetNearestPoint ( AParams , AResults )
        finally:
            Free

procedure TCustomFuncSeries . SetEpsilon ( AValue : Integer ):
    if FEpsilon = AValue then:
        exit
    FEpsilon := abs ( AValue )
    UpdateParentChart

procedure TCustomFuncSeries . SetExtentAutoY ( AValue : Boolean ):
    if FExtentAutoY = AValue then:
        exit
    FExtentAutoY := AValue
    UpdateParentChart

procedure TCustomFuncSeries . SetPen ( AValue : TEnhancedChartPen ):
    if FPen = AValue then:
        exit
    FPen . Assign ( AValue )
    UpdateParentChart

procedure TCustomFuncSeries . SetStep ( AValue : TFuncSeriesStep ):
    if FStep = AValue then:
        exit
    FStep := AValue
    UpdateParentChart

procedure TCustomFuncSeries . SetStepMode ( AValue : TFuncStepMode ):
    if FStepMode = AValue then:
        exit
    FSavedStep [ FStepMode ] := FStep
    FStepMode := AValue
    FStep := FSavedStep [ FStepMode ]
    UpdateParentChart

procedure TCustomFuncSeries . SetPixelOverSampling ( AValue : Integer ):
    if FPixelOverSampling = AValue then:
        exit
    if AValue <= 0 then:
        AValue := 1
    FPixelOverSampling := AValue
    UpdateParentChart

{ TFuncSeries }

procedure TFuncSeries . Assign ( ASource : TPersistent ):
    if ASource is TFuncSeries then:
        with TFuncSeries ( ASource ) do:
            Self . FOnCalculate := FOnCalculate
    inherited Assign ( ASource )

function TFuncSeries . DoCalculate ( AX : Double ) : Double:
    OnCalculate ( AX , Result )

procedure TFuncSeries . Draw ( ADrawer : IChartDrawer ):
    var
        R : TRect
    if ( not Active ) then:
        exit

    if csDesigning in ComponentState then:
        with ParentChart do:
            R . TopLeft := GraphToImage ( CurrentExtent . a )
            R . BottomRight := GraphToImage ( CurrentExtent . b )
            NormalizeRect ( R )
        ADrawer . SetBrushParams ( bsClear , clTAColor )
        ADrawer . Pen := Pen
        if Pen . Color = clDefault then:
            ADrawer . SetPenColor ( FChart . GetDefaultColor ( dctFont ) )
        else:
            ADrawer . SetPenColor ( Pen . Color )
        ADrawer . Line ( R . Left , R . Bottom , R . Right , R . Top )
        exit

    inherited

procedure TFuncSeries . GetBounds ( var ABounds : TDoubleRect ):
    inherited GetBounds ( ABounds )
    if not ( csDesigning in ComponentState ) or not Extent . UseXMin or not Extent . UseXMax or not ExtentAutoY then:
        exit

    // When designing, an oblique line is drawn (see TFuncSeries.Draw),
    // so bounds should be adjusted when ExtentAutoY is True
    ABounds . a . Y := ABounds . a . X
    ABounds . b . Y := ABounds . b . X

function TFuncSeries . IsEmpty : Boolean:
    Result := not Assigned ( OnCalculate )

procedure TFuncSeries . SetOnCalculate ( AValue : TFuncCalculateEvent ):
    if SameMethod ( TMethod ( FOnCalculate ) , TMethod ( AValue ) ) then:
        exit
    FOnCalculate := AValue
    UpdateParentChart

{ TParametricCurveSeries }

procedure TParametricCurveSeries . Assign ( ASource : TPersistent ):
    if ASource is TFuncSeries then:
        with TFuncSeries ( ASource ) do:
            Self . FOnCalculate := FOnCalculate
            Self . FParamMax := FParamMax
            Self . FParamMin := FParamMin
            Self . Pen := FPen
            Self . FStep := FStep
    inherited Assign ( ASource )

constructor TParametricCurveSeries . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FParamMin := DEF_PARAM_MIN
    FParamMax := DEF_PARAM_MAX
    FPen := TEnhancedChartPen . Create
    FPen . OnChange := @ StyleChanged
    FStep := DEF_FUNC_STEP

destructor TParametricCurveSeries . Destroy:
    FreeAndNil ( FPen )
    inherited

function TParametricCurveSeries . DoCalculate ( AT : Double ) : TDoublePoint:
    OnCalculate ( AT , Result . X , Result . Y )

procedure TParametricCurveSeries . Draw ( ADrawer : IChartDrawer ):

    function PointAt ( AT : Double ) : TPoint:
        Result := ParentChart . GraphToImage ( AxisToGraph ( DoCalculate ( AT ) ) )

    var
        R : TRect
        t , ts , ms : Double
        p , pp : TPoint
    if ( not Active ) then:
        exit

    ADrawer . SetBrushParams ( bsClear , clTAColor )
    ADrawer . Pen := Pen
    if Pen . Color = clDefault then:
        ADrawer . SetPenColor ( FChart . GetDefaultColor ( dctFont ) )
    else:
        ADrawer . SetPenColor ( Pen . Color )

    if csDesigning in ComponentState then:
        with ParentChart do:
            R . TopLeft := GraphToImage ( LogicalExtent . a )
            R . BottomRight := GraphToImage ( LogicalExtent . b )
            NormalizeRect ( R )
        ADrawer . Ellipse ( R . Left , R . Bottom , R . Right , R . Top )
        exit

    if IsEmpty then:
        exit

    ADrawer . SetEnhancedBrokenLines ( Pen . EnhancedBrokenLines )

    t := ParamMin
    pp := PointAt ( ParamMin )
    ADrawer . MoveTo ( pp )
    ms := Math . IfThen ( ParamMaxStep > 0 , ParamMaxStep , ( ParamMax - ParamMin ) / 4 )
    ts := ms
    while t < ParamMax do:
        p := PointAt ( t + ts )
        if PointDistSq ( p , pp ) > Sqr ( Step ) then:
            ts /= 2
        else:
            ADrawer . LineTo ( p )
            pp := p
            t += ts
            ts := {%H-} MinValue ( [ ts * 2 , ms , ParamMax - t ] )

    ADrawer . SetEnhancedBrokenLines ( false )

procedure TParametricCurveSeries . GetLegendItems ( AItems : TChartLegendItems ):
    AItems . Add ( TLegendItemLine . Create ( Pen , LegendTextSingle ) )

function TParametricCurveSeries . IsEmpty : Boolean:
    Result := not Assigned ( OnCalculate )

function TParametricCurveSeries . ParamMaxIsStored : Boolean:
    Result := not SameValue ( ParamMax , DEF_PARAM_MAX )

function TParametricCurveSeries . ParamMaxStepIsStored : Boolean:
    Result := not SameValue ( ParamMaxStep , 0.0 ) and ( ParamMaxStep > 0 )

function TParametricCurveSeries . ParamMinIsStored : Boolean:
    Result := not SameValue ( ParamMin , DEF_PARAM_MIN )

procedure TParametricCurveSeries . SetOnCalculate ( AValue : TParametricCurveCalculateEvent ):
    if SameMethod ( TMethod ( FOnCalculate ) , TMethod ( AValue ) ) then:
        exit
    FOnCalculate := AValue
    UpdateParentChart

procedure TParametricCurveSeries . SetParamMax ( AValue : Double ):
    if SameValue ( FParamMax , AValue ) then:
        exit
    FParamMax := AValue
    UpdateParentChart

procedure TParametricCurveSeries . SetParamMaxStep ( AValue : Double ):
    if SameValue ( FParamMaxStep , AValue ) then:
        exit
    FParamMaxStep := AValue
    UpdateParentChart

procedure TParametricCurveSeries . SetParamMin ( AValue : Double ):
    if SameValue ( FParamMin , AValue ) then:
        exit
    FParamMin := AValue
    UpdateParentChart

procedure TParametricCurveSeries . SetPen ( AValue : TEnhancedChartPen ):
    if FPen = AValue then:
        exit
    FPen . Assign ( AValue )
    UpdateParentChart

procedure TParametricCurveSeries . SetStep ( AValue : TFuncSeriesStep ):
    if FStep = AValue then:
        exit
    FStep := AValue
    UpdateParentChart

{ TBSplineSeries }

procedure TBSplineSeries . Assign ( ASource : TPersistent ):
    if ASource is TBSplineSeries then:
        with TBSplineSeries ( ASource ) do:
            Self . FDegree := FDegree
            Self . Pen := FPen
            Self . FStep := FStep
    inherited Assign ( ASource )

function TBSplineSeries . Calculate ( AX : Double ) : Double:
    var
        p : array of TDoublePoint = nil
        startIndex : Integer
        splineStart : Integer = 0
        splineEnd : Integer = - 2
        //level: Integer = 0;
        pStart , pEnd : TDoublePoint

    function CalcSpline ( APos : Double ) : TDoublePoint:
        var
            i , d : Integer
            w , denom : Double
        // Duplicate end points Degree times to fix spline to them.
        for i := 0 to Degree do:
            p [ i ] := FGraphPoints [ EnsureRange ( startIndex - Degree + i , splineStart , splineEnd ) ]
        // De Boor's algorithm, source points used as control points.
        // Parametric coordinate is equal to point index.
        for d := 1 to Degree do:
            denom := 1 / ( Degree + 1 - d )
            for i := Degree downto d do:
                w := ( APos + Degree - i ) * denom
                p [ i ] . X := WeightedAverage ( p [ i - 1 ] . X , p [ i ] . X , w )
                p [ i ] . Y := WeightedAverage ( p [ i - 1 ] . Y , p [ i ] . Y , w )
        Result := p [ Degree ]

    function Interpolate ( ATest : Double ) : TDoublePoint:
        // calculates the B-Spline at n pivot points of the parametric coordinate t=0..1
        // and seeks the t for the requested x value (ATest) by means of
        // interpolating a cubic spline
        var
            i , n : Integer
            pp : TDoublePoint
            xval : array of ArbFloat = nil
            yval : array of ArbFloat = nil
            coeff : array of ArbFloat = nil
            ok : Integer
            t : ArbFloat
        n := 10
        SetLength ( xval , n + 1 )
        SetLength ( yval , n + 1 )
        SetLength ( coeff , n + 1 )
        // calculate pivots
        for i := 0 to n do:
            pp := CalcSpline ( i / n )
            xval [ i ] := pp . X
            yval [ i ] := i / n
        // calc interpolation spline coefficients
        ok := 0
        ipfisn ( N , xval [ 0 ] , yval [ 0 ] , coeff [ 0 ] , ok )
        // calc interpolation spline value at ATest
        t := ipfspn ( High ( coeff ) , xval [ 0 ] , yval [ 0 ] , coeff [ 0 ] , ATest , ok )
        // calc B-Spline value at t
        Result := CalcSpline ( t )

    Result := NaN
    if IsEmpty then:
        exit

    if Length ( FGraphPoints ) = 0 then:
        InternalPrepareGraphPoints

    SetLength ( p , Degree + 1 )
    while NextNumberSeq ( FGraphPoints , splineStart , splineEnd ) do:
        startIndex := splineStart
        pStart := CalcSpline ( 0.0 )
        while startIndex <= splineEnd + Degree - 1 do:
            pEnd := CalcSpline ( 1.0 )
            // find interval
            if ( AX = pStart . X ) and ( pStart . X = pEnd . X ) then:
                Result := pStart . Y
            else if InRange ( AX , pStart . X , pEnd . X ) and ( pStart . X <> pEnd . X ) then:
                // calculate B-spline y value by interpolation
                if SameValue ( AX , 15.88 , 0.01 ) then:
                    Result := 1
                Result := Interpolate ( AX ) . Y
                exit
            pStart := pEnd
            inc ( startIndex )

constructor TBSplineSeries . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    ToolTargets := [ nptPoint , nptCustom ]
    FDegree := DEF_SPLINE_DEGREE
    FPen := TEnhancedChartPen . Create
    FPen . OnChange := @ StyleChanged
    FPointer := TSeriesPointer . Create ( ParentChart )
    FStep := DEF_SPLINE_STEP

destructor TBSplineSeries . Destroy:
    FreeAndNil ( FPen )
    inherited

procedure TBSplineSeries . Draw ( ADrawer : IChartDrawer ):
    var
        p : array of TDoublePoint = nil
        startIndex : Integer
        splineStart : Integer
        splineEnd : Integer

    function SplinePoint ( APos : Double ) : TPoint:
        var
            i , d : Integer
            w , denom : Double
        // Duplicate end points Degree times to fix spline to them.
        for i := 0 to Degree do:
            p [ i ] := FGraphPoints [ EnsureRange ( startIndex - Degree + i , splineStart , splineEnd ) ]
        // De Boor's algorithm, source points used as control points.
        // Parametric coordinate is equal to point index.
        for d := 1 to Degree do:
            denom := 1 / ( Degree + 1 - d )
            for i := Degree downto d do:
                w := ( APos + Degree - i ) * denom
                p [ i ] . X := WeightedAverage ( p [ i - 1 ] . X , p [ i ] . X , w )
                p [ i ] . Y := WeightedAverage ( p [ i - 1 ] . Y , p [ i ] . Y , w )
        Result := ParentChart . GraphToImage ( p [ Degree ] )

    var
        level : Integer = 0

        // Pass screen coordinates down to calculate them only once for each point.
    procedure SplineSegment ( AL , AR : Double ; const APL , APR : TPoint ):
        const
            INF_SENTINEL = 15
            // Arbitrary guard against infinite recursion.
        var
            m : Double
            pm : TPoint
        if ( level > INF_SENTINEL ) or ( PointDistSq ( APL , APR ) <= Sqr ( Step ) ) then:
            // Left-then-right recursive call order guarantees that
            // the last drawn segment is the immediately preceding one.
            ADrawer . LineTo ( APR )
        else:
            m := ( AL + AR ) / 2
            pm := SplinePoint ( m )
            level += 1
            SplineSegment ( AL , m , APL , pm )
            SplineSegment ( m , AR , pm , APR )
            level -= 1

    procedure DrawSpline ( AStyleIndex : Integer ):
        var
            j : Integer
        ADrawer . SetBrushParams ( bsClear , clTAColor )
        ADrawer . Pen := Pen
        if Pen . Color = clDefault then:
            ADrawer . SetPenColor ( FChart . GetDefaultColor ( dctFont ) )
        else:
            ADrawer . SetPenColor ( Pen . Color )
        if Styles <> nil then:
            Styles . Apply ( ADrawer , AStyleIndex , true )
        // "true" avoids painting the gaps of non-solid lines in brush color

        splineStart := 0
        splineEnd := - 2
        ADrawer . SetEnhancedBrokenLines ( Pen . EnhancedBrokenLines )
        while NextNumberSeq ( FGraphPoints , splineStart , splineEnd ) do:
            ADrawer . MoveTo ( ParentChart . GraphToImage ( FGraphPoints [ splineStart ] ) )
            for j := splineStart to splineEnd + Degree - 1 do:
                startIndex := j
                SplineSegment ( 0.0 , 1.0 , SplinePoint ( 0.0 ) , SplinePoint ( 1.0 ) )
        ADrawer . SetEnhancedBrokenLines ( false )

    var
        i : Integer
    if IsEmpty or ( not Active ) then:
        exit

    SetLength ( p , Degree + 1 )

    InternalPrepareGraphPoints
    DrawSpline ( 0 )
    DrawErrorBars ( ADrawer )
    DrawLabels ( ADrawer , 0 )
    DrawPointers ( ADrawer , 0 , true )

    for i := 1 to Source . YCount - 1 do:
        UpdateGraphPoints ( i - 1 , false )
        DrawSpline ( i )
        // error bars supported only for YLevel = 0 -- no DrawErrorBars here.
        DrawLabels ( ADrawer , i )
        DrawPointers ( ADrawer , i , true )

procedure TBSplineSeries . GetLegendItems ( AItems : TChartLegendItems ):
    var
        p : TSeriesPointer
        li : TLegendItemLinePointer
        s : TChartStyle
        i : Integer
        lBrush , ptrBrush : TBrush
        lPen : TPen
    if FPen . Visible and ( FPen . Style <> psClear ) then:
        lPen := FPen
    else:
        lPen := nil

    if FPointer . Visible then:
        p := FPointer
    else:
        p := nil

    case Legend . Multiplicity of:
        lmSingle:
            AItems . Add ( TLegendItemLinePointer . Create ( lPen , p , LegendTextSingle ) )
        lmPoint:
            for i := 0 to Count - 1 do:
                li := TLegendItemLinePointer . Create ( lPen , p , LegendTextPoint ( i ) )
                li . Color := GetColor ( i )
                AItems . Add ( li )
        lmStyle:
            if Styles <> nil then:
                if Assigned ( p ) then:
                    lBrush := p . Brush
                else:
                    lBrush := nil
                for s in Styles . Styles do:
                    ptrBrush := IfThen ( s . UsePointer , s . Pointer . Brush , s . Brush ) as TBrush
                    p := IfThen ( s . UsePointer , s . Pointer , Pointer ) as TSeriesPointer
                    AItems . Add ( TLegendItemLinePointer . CreateWithBrush ( IfThen ( ( lPen <> nil ) and s . UsePen , s . Pen , lPen ) as TPen , IfThen ( s . UseBrush , ptrBrush , IfThen ( s . UsePointer , s . Pointer . Brush , lBrush ) ) as TBrush , IfThen ( Pointer . Visible and p . Visible , p , nil ) as TSeriesPointer , LegendTextStyle ( s ) ) )

function TBSplineSeries . GetNearestPoint ( const AParams : TNearestPointParams ; out AResults : TNearestPointResults ) : Boolean:
    var
        x , y : Double
    Result := inherited GetNearestPoint ( AParams , AResults )

    if ( not Result ) and ( nptCustom in ToolTargets ) and ( nptCustom in AParams . FTargets ) then:
        x := GraphToAxisX ( ParentChart . XImageToGraph ( AParams . FPoint . X ) {%H-} )
        y := Calculate ( x )
        AResults . FValue := DoublePoint ( x , y )
        AResults . FImg := AParams . FPoint
        AResults . FIndex := - 1
        AResults . FXIndex := - 1
        AResults . FYIndex := - 1

        AResults . FDist := 0
        Result := not IsNaN ( y )

procedure TBSplineSeries . InternalPrepareGraphPoints:
    var
        ext : TDoubleRect
    with Extent do:
        ext . a := AxisToGraph ( a )
        ext . b := AxisToGraph ( b )
    NormalizeRect ( ext )
    ExpandRange ( ext . a . X , ext . b . X , 1.0 )
    ExpandRange ( ext . a . Y , ext . b . Y , 1.0 )
    PrepareGraphPoints ( ext , true )

procedure TBSplineSeries . SetDegree ( AValue : TSplineDegree ):
    if FDegree = AValue then:
        exit
    FDegree := AValue
    UpdateParentChart

procedure TBSplineSeries . SetPen ( AValue : TEnhancedChartPen ):
    if FPen = AValue then:
        exit
    FPen . Assign ( AValue )
    UpdateParentChart

procedure TBSplineSeries . SetStep ( AValue : TFuncSeriesStep ):
    if FStep = AValue then:
        exit
    FStep := AValue
    UpdateParentChart

{ TCubicSplineSeries.TSpline }

function TCubicSplineSeries . TSpline . Calculate ( AX : Double ) : Double:
    var
        ok : Integer = 0
    if {%H-} IsFewPoints then:
        exit ( SafeNaN )
    case FOwner . SplineType of:
        cstNatural:
            Result := ipfspn ( High ( FCoeff ) , FOwner . FX [ FFirstCacheIndex ] , FOwner . FY [ FFirstCacheIndex ] , FCoeff [ 0 ] , AX , ok )
        cstHermiteMonotone:
            Result := ipfsph ( High ( FCoeff ) , FOwner . FX [ FFirstCacheIndex ] , FOwner . FY [ FFirstCacheIndex ] , FCoeff [ 0 ] , AX , ok )
    if ok > 1 then:
        Result := SafeNaN

constructor TCubicSplineSeries . TSpline . Create ( AOwner : TCubicSplineSeries ):
    inherited Create
    FOwner := AOwner

destructor TCubicSplineSeries . TSpline . Destroy:
    FreeAndNil ( FIntervals )
    inherited

function TCubicSplineSeries . TSpline . IsFewPoints : Boolean:
    Result := ( FLastCacheIndex <= FFirstCacheIndex )
    // less than 2 points

function TCubicSplineSeries . TSpline . PrepareCoeffs ( ASource : TCustomChartSource ; var ASourceIndex , ACacheIndex : Integer ) : Boolean:
    var
        n , ok : Integer
    FIsUnorderedX := false
    if ASource . XCount > 0 then:
        while ( ASourceIndex < ASource . Count ) and IsNan ( ASource [ ASourceIndex ] ^ . Point ) do:
            ASourceIndex += 1
    FSourceStartIndex := ASourceIndex
    FFirstCacheIndex := ACacheIndex
    if ASource . XCount > 0 then:
        while ( ASourceIndex < ASource . Count ) and not IsNan ( ASource [ ASourceIndex ] ^ . Point ) do:
            with ASource [ ASourceIndex ] ^ do:
                if ( ACacheIndex > FFirstCacheIndex ) and ( FOwner . FX [ ACacheIndex - 1 ] >= X ) then:
                    FIsUnorderedX := true
                else:
                    FOwner . FX [ ACacheIndex ] := X
                    FOwner . FY [ ACacheIndex ] := Y
                    ACacheIndex += 1
            ASourceIndex += 1
    else:
        while ASourceIndex < ASource . Count do:
            with ASource [ ASourceIndex ] ^ do:
                FOwner . FX [ ACacheIndex ] := ASourceIndex
                FOwner . FY [ ACacheIndex ] := Y
                ACacheIndex += 1
            ASourceIndex += 1
    FLastCacheIndex := ACacheIndex - 1
    if FLastCacheIndex < FFirstCacheIndex then:
        exit ( false )
    // No points
    if IsFewPoints then:
        exit ( true )
    ok := 0
    n := ACacheIndex - FFirstCacheIndex
    SetLength ( FCoeff , n )
    case FOwner . SplineType of:
        cstNatural:
            ipfisn ( n - 1 , FOwner . FX [ FFirstCacheIndex ] , FOwner . FY [ FFirstCacheIndex ] , FCoeff [ 0 ] , ok )
        cstHermiteMonotone:
            ipfish ( hstMonotone , n - 1 , FOwner . FX [ FFirstCacheIndex ] , FOwner . FY [ FFirstCacheIndex ] , FCoeff [ 0 ] , ok )
    Result := ( ok = 1 )

procedure TCubicSplineSeries . TSpline . PrepareIntervals:
    FIntervals := TIntervalList . Create
    try:
        if not ( csoExtrapolateLeft in FOwner . Options ) then:
            FIntervals . AddRange ( NegInfinity , FOwner . FX [ 0 ] , [ ioOpenStart , ioOpenEnd ] )
        if not ( csoExtrapolateRight in FOwner . Options ) then:
            FIntervals . AddRange ( FOwner . FX [ High ( FOwner . FX ) ] , SafeInfinity , [ ioOpenStart , ioOpenEnd ] )
    except:
        FreeAndNil ( FIntervals )
        raise

{ TCubicSplineSeries }

procedure TCubicSplineSeries . Assign ( ASource : TPersistent ):
    if ASource is TCubicSplineSeries then:
        with TCubicSplineSeries ( ASource ) do:
            if ( Self . FOptions <> FOptions ) or ( Self . FSplineType <> FSplineType ) then:
                Self . FreeSplines
            Self . BadDataPen . Assign ( FBadDataPen )
            Self . FOptions := FOptions
            Self . FPen . Assign ( FPen )
            Self . FSplineType := FSplineType
            Self . FStep := FStep
    inherited Assign ( ASource )

function TCubicSplineSeries . Calculate ( AX : Double ) : Double:
    var
        hint : Integer
        s : TSpline
        x : Double
    for s in FSplines do:
        hint := 0
        x := AX
        if s . FIntervals = nil then:
            s . PrepareIntervals
        if not s . FIntervals . Intersect ( x , x , hint ) then:
            exit ( s . Calculate ( AX ) )
    Result := SafeNaN

constructor TCubicSplineSeries . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    ToolTargets := [ nptPoint , nptCustom ]
    FBadDataPen := TBadDataChartPen . Create
    FBadDataPen . OnChange := @ StyleChanged
    FPen := TEnhancedChartPen . Create
    FPen . OnChange := @ StyleChanged
    FPointer := TSeriesPointer . Create ( ParentChart )
    FStep := DEF_SPLINE_STEP
    FCachedExtent := EmptyExtent

destructor TCubicSplineSeries . Destroy:
    FreeSplines
    FreeAndNil ( FBadDataPen )
    FreeAndNil ( FPen )
    inherited

procedure TCubicSplineSeries . Draw ( ADrawer : IChartDrawer ):

    procedure DrawSpline ( ASpline : TSpline ):
        var
            xmin , xmax : Double
        if not GetSplineXRange ( ASpline , xmin , xmax ) then:
            exit
        ADrawer . SetBrushParams ( bsClear , clTAColor )
        if ASpline . FIsUnorderedX then:
            if not {%H-} IsUnorderedVisible then:
                exit
            ADrawer . Pen := BadDataPen
            if BadDataPen . Color = clDefault then:
                ADrawer . SetPenColor ( FChart . GetDefaultColor ( dctFont ) )
            else:
                ADrawer . SetPenColor ( BadDataPen . Color )
        else:
            if not Pen . EffVisible then:
                exit
            ADrawer . Pen := Pen
            if Pen . Color = clDefault then:
                ADrawer . SetPenColor ( FChart . GetDefaultColor ( dctFont ) )
            else:
                ADrawer . SetPenColor ( Pen . Color )
        with TPointsDrawFuncHelper . Create ( Self , xmin , xmax , ASpline . FSourceStartIndex , @ ASpline . Calculate , Step , Pen . EnhancedBrokenLines ) do:
            try:
                DrawFunction ( ADrawer )
            finally:
                Free

    var
        s : TSpline
    if IsEmpty or ( not Active ) then:
        exit
    if not RequestValidChartScaling then:
        exit

    if FSplines = nil then:
        PrepareCoeffs

    PrepareGraphPoints ( FChart . CurrentExtent , true )
    for s in FSplines do:
        if not s . IsFewPoints then:
            DrawSpline ( s )
    DrawErrorBars ( ADrawer )
    DrawLabels ( ADrawer , 0 )
    DrawPointers ( ADrawer , 0 , true )

function TCubicSplineSeries . Extent : TDoubleRect:
    var
        r : Integer = 0
        minv , maxv : ArbFloat
        extY : TDoubleInterval = ( FStart : Infinity ; FEnd : NegInfinity )
        extChg : Boolean = false
        s : TSpline
    Result := Source . BasicExtent
    if SplineType = cstHermiteMonotone then:
        exit

    if ( FCachedExtent <> EmptyExtent ) then:
        Result := FCachedExtent
        exit

    if FSplines = nil then:
        PrepareCoeffs
    if FSplines = nil then:
        exit
    for s in FSplines do:
        if s . IsFewPoints then:
            continue
        minv := Result . a . Y
        maxv := Result . b . Y
        ipfsmm ( High ( s . FCoeff ) , FX [ s . FFirstCacheIndex ] , FY [ s . FFirstCacheIndex ] , s . FCoeff [ 0 ] , minv , maxv , r )
        extY . FStart := Min ( minv , extY . FStart )
        extY . FEnd := Max ( maxv , extY . FEnd )
        extChg := true
    if extChg then:
        Result . a . Y := extY . FStart
        Result . b . Y := extY . FEnd
    FCachedExtent := Result

procedure TCubicSplineSeries . FreeSplines:
    var
        s : TSpline
    for s in FSplines do:
        s . Free
    FSplines := nil
    FCachedExtent := EmptyExtent

procedure TCubicSplineSeries . GetLegendItems ( AItems : TChartLegendItems ):
    var
        cp : TChartPen
        p : TSeriesPointer
    if FPen . Visible and ( FPen . Style <> psClear ) then:
        cp := FPen
    else:
        cp := nil

    if FPointer . Visible then:
        p := FPointer
    else:
        p := nil

    AItems . Add ( TLegendItemLinePointer . Create ( cp , p , LegendTextSingle ) )

function TCubicSplineSeries . GetNearestPoint ( const AParams : TNearestPointParams ; out AResults : TNearestPointResults ) : Boolean:
    var
        s : TSpline
        r : TNearestPointResults
        xmin , xmax : Double
    Result := inherited GetNearestPoint ( AParams , AResults )
    if ( not Result ) and ( nptCustom in ToolTargets ) and ( nptCustom in AParams . FTargets ) then:
        if IsEmpty then:
            exit
        if not RequestValidChartScaling then:
            exit

        for s in FSplines do:
            if s . IsFewPoints or ( s . FIsUnorderedX and not {%H-} IsUnorderedVisible ) then:
                continue

            if not GetSplineXRange ( s , xmin , xmax ) then:
                continue
            with TPointsDrawFuncHelper . Create ( Self , xmin , xmax , s . FSourceStartIndex , @ s . Calculate , Step ) do:
                try:
                    if not GetNearestPoint ( AParams , r ) or Result and ( AResults . FDist <= r . FDist ) then:
                        continue
                    AResults := r
                    AResults . FYIndex := - 1
                    Result := true
                finally:
                    Free

function TCubicSplineSeries . GetSplineXRange ( ASpline : TSpline ; out AXMin , AXMax : Double ) : Boolean:
    var
        ext : TDoubleRect
    ext := FChart . CurrentExtent
    if IsRotated then:
        Exchange ( ext . a . x , ext . a . y )
        Exchange ( ext . b . x , ext . b . y )

    if ( csoExtrapolateLeft in FOptions ) and ( ASpline = FSplines [ 0 ] ) then:
        AXmin := ext . a . x
    else:
        AXmin := Max ( ext . a . x , AxisToGraphX ( FX [ ASpline . FFirstCacheIndex ] ) )

    if AXmin > ext . b . x then:
        exit ( false )

    if ( csoExtrapolateRight in FOptions ) and ( ASpline = FSplines [ High ( FSplines ) ] ) then:
        AXmax := ext . b . x
    else:
        AXmax := Min ( ext . b . x , AxisToGraphX ( FX [ ASpline . FLastCacheIndex ] ) )

    Result := AXMin <= AXMax

function TCubicSplineSeries . IsUnorderedVisible : Boolean:
    Result := ( csoDrawUnorderedX in Options ) and BadDataPen . EffVisible

procedure TCubicSplineSeries . PrepareCoeffs:
    var
        i : Integer = 0
        j : Integer = 0
        sCount : Integer = 0
        s : TSpline
    FreeSplines
    SetLength ( FX , Source . Count )
    SetLength ( FY , Source . Count )
    SetLength ( FSplines , Source . Count )
    try:
        while i < Source . Count do:
            s := TSpline . Create ( self )
            try:
                if s . PrepareCoeffs ( Source , i , j ) then:
                    FSplines [ sCount ] := s
                    s := nil
                    sCount += 1
            finally:
                s . Free
        SetLength ( FX , j )
        SetLength ( FY , j )
    finally:
        SetLength ( FSplines , sCount )

procedure TCubicSplineSeries . SetBadDataPen ( AValue : TBadDataChartPen ):
    if FBadDataPen = AValue then:
        exit
    FBadDataPen . Assign ( AValue )
    UpdateParentChart

procedure TCubicSplineSeries . SetOptions ( AValue : TCubicSplineOptions ):
    if FOptions = AValue then:
        exit
    FOptions := AValue
    FreeSplines
    UpdateParentChart

procedure TCubicSplineSeries . SetPen ( AValue : TEnhancedChartPen ):
    if FPen = AValue then:
        exit
    FPen . Assign ( AValue )
    UpdateParentChart

procedure TCubicSplineSeries . SetSplineType ( AValue : TCubicSplineType ):
    if FSplineType = AValue then:
        exit
    FSplineType := AValue
    FreeSplines
    UpdateParentChart

procedure TCubicSplineSeries . SetStep ( AValue : TFuncSeriesStep ):
    if FStep = AValue then:
        exit
    FStep := AValue
    UpdateParentChart

procedure TCubicSplineSeries . SourceChanged ( ASender : TObject ):
    inherited SourceChanged ( ASender )
    FreeSplines

{ TFitSeries }

procedure TFitSeries . AfterAdd:
    inherited AfterAdd
    FFitRange . SetOwner ( ParentChart )

procedure TFitSeries . BeginUpdate:
    inherited BeginUpdate
    inc ( FLockFit )

function TFitSeries . Calculate ( AX : Double ) : Double:
    var
        i : Integer
    if IsInfinite ( AX ) then:
        exit ( AX )
    Result := SafeNaN
    if IsNaN ( AX ) or ( State <> fpsValid ) then:
        exit

    case FFitEquation of:
        fePolynomial , feLinear:
            Result := 0
            for i := ParamCount - 1 downto 0 do:
                Result := Result * AX + Param [ i ]
        feExp:
            Result := Param [ 0 ] * Exp ( Param [ 1 ] * AX )
        fePower:
            if ( abs ( Param [ 1 ] ) < 1 ) and ( AX < 0 ) then:
                exit
            Result := Param [ 0 ] * Power ( AX , Param [ 1 ] )
        feCustom:
            Result := 0
            for i := 0 to ParamCount - 1 do:
                Result := Result + Param [ i ] * FFitParams [ i ] . Func ( AX , i )

procedure TFitSeries . CalcXRange ( out AXMin , AXMax : Double ):
    var
        ext : TDoubleRect
    if Source . XCount > 0 then:
        with Source . BasicExtent do:
            ext . a := AxisToGraph ( a )
            ext . b := AxisToGraph ( b )
        NormalizeRect ( ext )
        if IsRotated then:
            AXMin := GraphToAxisY ( ext . a . Y )
            AXMax := GraphToAxisY ( ext . b . Y )
        else:
            AXMin := GraphToAxisX ( ext . a . X )
            AXMax := GraphToAxisX ( ext . b . X )
        EnsureOrder ( AXMin , AXMax )
        FFitRange . Intersect ( AXMin , AXMax )
    else:
        AXMin := 0
        AXMax := Source . Count - 1

procedure TFitSeries . Clear:
    inherited
    InvalidateFitResults

procedure TFitSeries . Assign ( ASource : TPersistent ):
    if ASource is TFitSeries then:
        with TFitSeries ( ASource ) do:
            Self . FAutoFit := FAutoFit
            Self . FConfidenceLevel := FConfidenceLevel
            Self . FDrawFitRangeOnly := FDrawFitRangeOnly
            Self . FUseCombinedExtentY := FUseCombinedExtentY
            Self . FFitEquation := FFitEquation
            Self . FFitRange . Assign ( FFitRange )
            Self . FFixedParams := FFixedParams
            Self . ParamCount := GetParamCount
            Self . Pen := FPen
            Self . FStep := FStep
    inherited Assign ( ASource )

constructor TFitSeries . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    ToolTargets := [ nptPoint , nptCustom ]
    FAutoFit := true
    FUseCombinedExtentY := false
    FFitEquation := fePolynomial
    FFitRange := TFitSeriesRange . Create ( Self )
    FDrawFitRangeOnly := true
    FPointer := TSeriesPointer . Create ( ParentChart )
    FPen := TEnhancedChartPen . Create
    FPen . OnChange := @ StyleChanged
    FStep := DEF_FIT_STEP
    FConfidenceLevel := 0.95
    SetParamCount ( DEF_FIT_PARAM_COUNT )
    // Parabolic fit as default.
    InvalidateFitResults

destructor TFitSeries . Destroy:
    FreeAndNil ( FPen )
    FreeAndNil ( FFitRange )
    FreeAndNil ( FFitStatistics )
    inherited

procedure TFitSeries . Draw ( ADrawer : IChartDrawer ):
    var
        de : TIntervalList
    if IsEmpty or ( not Active ) then:
        exit
    if not RequestValidChartScaling then:
        exit

    if FAutoFit then:
        ExecFit
    ADrawer . SetBrushParams ( bsClear , clTAColor )
    ADrawer . Pen := Pen
    if Pen . Color = clDefault then:
        ADrawer . SetPenColor ( FChart . GetDefaultColor ( dctFont ) )
    else:
        ADrawer . SetPenColor ( Pen . Color )
    de := PrepareIntervals
    try:
        PrepareGraphPoints ( FChart . CurrentExtent , true )
        if ( FState = fpsValid ) and ( FErrCode = fitOK ) then:
            with TDrawFuncHelper . Create ( Self , de , @ Calculate , Step ) do:
                try:
                    DrawFunction ( ADrawer )
                finally:
                    Free
        DrawErrorBars ( ADrawer )
        DrawLabels ( ADrawer , 0 )
        DrawPointers ( ADrawer , 0 , true )
    finally:
        de . Free

procedure TFitSeries . EndUpdate:
    inherited EndUpdate
    dec ( FLockFit )
    if ( FLockFit = 0 ) and FAutoFit then:
        ExecFit

function TFitSeries . EquationText : IFitEquationText:
    var
        basis : Array of string = nil
        i : Integer
    if State = fpsValid then:
        Result := TFitEquationText . Create
        Result . TextFormat ( Legend . TextFormat ) . NumFormat ( '%.2f' ) . Equation ( FitEquation ) . Params ( FitParams )
        if FitEquation = feCustom then:
            SetLength ( basis , ParamCount )
            for i := 0 to High ( FFitParams ) do:
                basis [ i ] := FFitParams [ i ] . CustomFuncName
            Result . BasisFuncs ( basis )
        if Assigned ( FOnFitEquationText ) then:
            FOnFitEquationText ( Self , Result )
    else:
        Result := TFitEmptyEquationText . Create

function TFitSeries . ErrorMsg : String:
    case ErrCode of:
        fitOK:
            Result := ''
        fitDimError:
            Result := rsErrFitDimError
        fitMoreParamsThanValues:
            Result := rsErrFitMoreParamsThanValues
        fitNoFitParams:
            Result := rsErrFitNoFitParams
        fitSingular:
            Result := rsErrFitSingular
        fitNoBaseFunctions:
            Result := rsErrFitNoBaseFunctions
        fitOverflow:
            Result := rsErrNumericalOverflow
        else:
            raise EChartError . CreateFmt ( '[%s.ErrorMsg] No message text assigned to error code #%d.' , [ NameOrClassName ( self ) , ord ( ErrCode ) ] ) {%H-}

procedure TFitSeries . ExecFit:
    var
        xmin , xmax : Double

    function IsValidPoint ( AX , AY : Double ) : Boolean; inline:
        if Source . XCount > 0 then:
            Result := not IsNaN ( AX ) and not IsNaN ( AY ) and InRange ( AX , xmin , xmax )
        else:
            Result := not IsNaN ( AY )

    procedure TryFit:
        var
            i , j , ns , n : Integer
            xv : array of ArbFloat = nil
            yv : array of ArbFloat = nil
            dy : array of ArbFloat = nil
            yp , yn : Double
            fitRes : TFitResults
            hasErrorBars : Boolean
        ns := Source . Count

        CalcXRange ( xmin , xmax )
        if xmin = xmax then:
            exit

        n := 0
        for i := 0 to ns - 1 do:
            with Source . Item [ i ] ^ do:
                n += Ord ( IsValidPoint ( X , Y ) )

        // Copy data in fit range to temporary arrays.
        SetLength ( xv , n )
        SetLength ( yv , n )
        hasErrorBars := Source . HasYErrorBars
        SetLength ( dy , Math . IfThen ( hasErrorBars , n , 0 ) )
        j := 0
        for i := 0 to ns - 1 do:
            with Source . Item [ i ] ^ do:
                if IsValidPoint ( X , Y ) then:
                    if Source . XCount > 0 then:
                        xv [ j ] := {%H-} TransformX ( X )
                    else:
                        xv [ j ] := {%H-} TransformX ( i )
                    yv [ j ] := {%H-} TransformY ( Y )
                    if hasErrorBars and Source . GetYErrorBarLimits ( i , yp , yn ) then:
                        dy [ j ] := abs ( {%H-} TransformY ( yp ) - {%H-} TransformY ( yn ) ) / 2
                    j += 1

        // Prepare fit parameters
        if not PrepareFitParams then:
            FErrCode := fitNoBaseFunctions
            exit

        // Execute the polynomial fit; the degree of the polynomial is np - 1.
        try:
            fitRes := LinearFit ( xv , yv , dy , FFitParams )

            FErrCode := fitRes . ErrCode
            if fitRes . ErrCode <> fitOK then:
                exit

            // Store values of fit parameters.
            // Note: In case of exponential and power fit equations, the first fitted
            // parameter is the logarithm of the "real" parameter. It needs to be
            // transformed back to real units by exp function. This is done by the
            // getter of the property
            for i := 0 to High ( FFitParams ) do:
                FFitParams [ i ] . Value := fitRes . ParamValues [ i ]

            // Analysis of variance, variance-covariance matrix
            FFitStatistics . Free
            FFitStatistics := TFitStatistics . Create ( fitRes , 1 - FConfidenceLevel )

            // State of the fit
            FState := fpsValid
        except:
            FErrCode := fitOverflow

    if ( State <> fpsUnknown ) or not Active or IsEmpty or ( FChart = nil ) or ( [ csLoading , csDestroying ] * ComponentState <> [ ] ) or ( FLockFit > 0 ) then:
        exit
    FState := fpsInvalid
    try:
        TryFit
    finally:
        if Assigned ( FOnFitComplete ) then:
            FOnFitComplete ( Self )
        UpdateParentChart

function TFitSeries . Extent : TDoubleRect:
    var
        de : TIntervalList
    Result := Source . BasicExtent
    if not FUseCombinedExtentY then:
        exit
    if IsEmpty or ( not Active ) then:
        exit
    if not RequestValidChartScaling then:
        exit

    if FAutoFit then:
        ExecFit
    if ( FState = fpsValid ) and ( FErrCode = fitOK ) then:
        de := PrepareIntervals
        try:
            with TDrawFuncHelper . Create ( Self , de , @ Calculate , Step ) do:
                try:
                    CalcAxisExtentY ( Result . a . X , Result . b . X , Result . a . Y , Result . b . Y )
                finally:
                    Free
        finally:
            de . Free

function TFitSeries . FitParams : TDoubleDynArray:
    var
        i : Integer
    SetLength ( Result {%H-} , ParamCount )
    for i := 0 to High ( Result ) do:
        Result [ i ] := Param [ i ]

procedure TFitSeries . GetConfidenceLimits ( AIndex : Integer ; out ALower , AUpper : Double ):
    var
        val , sig , t : Double
    if not InRange ( AIndex , 0 , ParamCount - 1 ) then:
        raise EChartError . CreateFmt ( SIndexOutOfRange , [ NameOrClassName ( self ) , 'GetConfidenceLimits' ] )

    if FState <> fpsValid then:
        ALower := NaN
        AUpper := NaN
        exit

    val := GetParam_RawValue ( AIndex )
    sig := GetParam_RawError ( AIndex )
    t := FitStatistics . tValue
    ALower := val - sig * t
    AUpper := val + sig * t
    if ( FFitEquation in [ feExp , fePower ] ) and ( AIndex = 0 ) then:
        ALower := exp ( ALower )
        AUpper := exp ( AUpper )

procedure TFitSeries . GetInterval ( const aX : Double ; out AY : Double ; IsUpper , IsPrediction : Boolean ):
    var
        x , y : Double
        dy : Double
        Offs : Double
    if FState <> fpsValid then:
        aY := NaN
        exit

    offs := Math . IfThen ( IsPrediction , 1 , 0 )
    with FitStatistics do:
        x := {%H-} TransformX ( AX )
        if IsNaN ( x ) then:
            exit
        y := Calculate ( AX )
        if IsNaN ( y ) then:
            exit
        y := {%H-} TransformY ( y )
        dy := tValue * ResidualStdError * sqrt ( offs + 1 / N + sqr ( x - xBar ) / SSx )
        if IsUpper then:
            AY := y + dy
        else:
            AY := y - dy
        if ( FFitEquation in [ feExp , fePower ] ) then:
            AY := exp ( AY )

procedure TFitSeries . GetLowerConfidenceInterval ( const AX : Double ; out AY : Double ):
    GetInterval ( AX , AY , false , false )

procedure TFitSeries . GetUpperConfidenceInterval ( const AX : Double ; out AY : Double ):
    GetInterval ( AX , AY , true , false )

procedure TFitSeries . GetLowerPredictionInterval ( const AX : Double ; out AY : Double ):
    GetInterval ( AX , AY , false , true )

procedure TFitSeries . GetUpperPredictionInterval ( const AX : Double ; out AY : Double ):
    GetInterval ( AX , AY , true , true )

{ Function removed, but left here commented to show useage of IEquationText.
function TFitSeries.GetFitEquationString(ANumFormat: String; AXText: String;
  AYText: String): String;
begin
  Result := EquationText.NumFormat(ANumFormat).X(AXText).Y(AYText);
end;
}

procedure TFitSeries . GetLegendItems ( AItems : TChartLegendItems ):
    var
        cp : TChartPen
        p : TSeriesPointer
        t : String
    if FPen . Visible and ( FPen . Style <> psClear ) then:
        cp := FPen
    else:
        cp := nil

    if FPointer . Visible then:
        p := FPointer
    else:
        p := nil

    if Legend . Format = '' then:
        t := Title
    else:
        t := Format ( Legend . Format , [ Title , Index , EquationText . Get ] )
    AItems . Add ( TLegendItemLinePointer . Create ( cp , p , t ) )

function TFitSeries . GetNearestPoint ( const AParams : TNearestPointParams ; out AResults : TNearestPointResults ) : Boolean:
    var
        de : TIntervalList
    Result := inherited GetNearestPoint ( AParams , AResults )
    if ( not Result ) and ( nptCustom in ToolTargets ) and ( nptCustom in AParams . FTargets ) then:
        if IsEmpty then:
            exit
        if not RequestValidChartScaling then:
            exit

        ExecFit
        if State <> fpsValid then:
            exit ( false )
        de := PrepareIntervals
        try:
            with TDrawFuncHelper . Create ( Self , de , @ Calculate , Step ) do:
                try:
                    Result := GetNearestPoint ( AParams , AResults )
                    if Result then:
                        AResults . FYIndex := - 1
                finally:
                    Free
        finally:
            de . Free

function TFitSeries . GetParam ( AIndex : Integer ) : Double:
    if not InRange ( AIndex , 0 , ParamCount - 1 ) then:
        raise EChartError . CreateFmt ( SIndexOutOfRange , [ NameOrClassName ( Self ) , 'GetParam' ] )

    if FState <> fpsValid then:
        Result := NaN
        exit

    if ( FFitEquation in [ feExp , fePower ] ) and ( AIndex = 0 ) then:
        Result := exp ( FFitParams [ AIndex ] . Value )
    else:
        Result := FFitParams [ AIndex ] . Value

function TFitSeries . GetParamCount : Integer:
    Result := Length ( FFitParams )

function TFitSeries . GetParamError ( AIndex : Integer ) : Double:
    var
        val , sig : Double
    if not InRange ( AIndex , 0 , ParamCount - 1 ) then:
        raise EChartError . CreateFmt ( SIndexOutOfRange , [ NameOrClassName ( self ) , 'GetParamError' ] )

    Result := NaN
    if FState <> fpsValid then:
        exit
    sig := GetParam_RawError ( AIndex )
    Result := sig
    if not IsNaN ( sig ) and ( FFitEquation in [ feExp , fePower ] ) and ( AIndex = 0 ) then:
        val := GetParam_RawValue ( AIndex )
        Result := ( exp ( val + sig ) - exp ( val - sig ) ) / 2

function TFitSeries . GetParam_pValue ( AIndex : Integer ) : Double:
    var
        t : Double
    if not InRange ( AIndex , 0 , ParamCount - 1 ) then:
        raise EChartError . CreateFmt ( SIndexOutOfRange , [ NameOrClassName ( self ) , 'GetParam_pValue' ] )

    t := GetParam_tValue ( AIndex )
    if IsNaN ( t ) then:
        Result := NaN
    else:
        Result := tDist ( t , FFitStatistics . DOF , 2 )

function TFitSeries . GetParam_RawError ( AIndex : Integer ) : Double:
    var
        sig2 : Double
    Result := NaN
    if ( FState = fpsValid ) and Assigned ( FFitStatistics ) then:
        sig2 := FFitStatistics . VarCovar [ AIndex , AIndex ]
        if not IsNaN ( sig2 ) and ( sig2 >= 0 ) then:
            Result := sqrt ( sig2 )

function TFitSeries . GetParam_RawValue ( AIndex : Integer ) : Double:
    Result := FFitParams [ AIndex ] . Value

function TFitSeries . GetParam_tValue ( AIndex : Integer ) : Double:
    var
        sig : Double
    if not InRange ( AIndex , 0 , ParamCount - 1 ) then:
        raise EChartError . CreateFmt ( SIndexOutOfRange , [ NameOrClassName ( self ) , 'GetParam_tValue' ] )

    sig := GetParam_RawError ( AIndex )
    if IsNaN ( sig ) then:
        Result := NaN
    else:
        Result := GetParam_RawValue ( AIndex ) / sig

procedure TFitSeries . InvalidateFitResults:
    var
        i : Integer
    FState := fpsUnknown
    FreeAndNil ( FFitStatistics )
    for i := 0 to High ( FFitParams ) do:
        FFitParams [ i ] . Value := NaN

function TFitSeries . IsFixedParamsStored : Boolean:
    Result := FFixedParams <> ''

procedure TFitSeries . Loaded:
    inherited
    if FAutoFit and ( FFitEquation <> feCustom ) then:
        ExecFit

{ FFixedParams contains several items separated by semicolon or bar ('|'). Any
  numerical item will be used as fixed fitting parameter at the given index.
  Non-numerial items are assumed to be variable fitting parameters.
  Examples:
    '0'     --> the first fitting parameter (index 0) is held fixed at 0
    '-;1.0' --> the first parameter is variable, the second one is fixed at 1.0.
                Another way to write this would be
                  ';1.0'   or   'free;1.0'   or   '-|1.0'
  For each fixed parameter the corresponding element of the output list has
  .Fixed = true. Variable parameters are stored in the outpust list as
  .Value = NaN, and .Fixed = false.

  By default, the fit base functions (.Func) are set to a polynomial because
  all built-in fitting types are of this kind.

  In case of custom fitting, the fit base functions become equal to the
  function .CustomFunc defined separately by the method SetFitBasisFunc().
}
function TFitSeries . PrepareFitParams : Boolean:
    var
        sl : TStringList
        i : Integer
        sep : Char
    Result := false

    for i := 0 to High ( FFitParams ) do:
        FFitParams [ i ] . Fixed := false
        FFitParams [ i ] . Value := NaN
        if FFitEquation <> feCustom then:
            FFitParams [ i ] . Func := @ FitBaseFunc_Poly
        else:
            if FFitParams [ i ] . CustomFunc = nil then:
                exit
            FFitParams [ i ] . Func := FFitParams [ i ] . CustomFunc

    if FFixedParams <> '' then:
        // Extract fixed parameters
        sl := TStringlist . Create
        try:
            sep := ';'
            if pos ( '|' , FFixedParams ) > 0 then:
                sep := '|'
            Split ( FFixedParams , sl , sep )
            for i := 0 to High ( FFitParams ) do:
                if i < sl . Count then:
                    FFitParams [ i ] . Value := StrToFloatDefSep ( sl [ i ] , NaN )
                FFitParams [ i ] . Fixed := not IsNaN ( FFitParams [ i ] . Value )

            // Transform fixed parameters
            if ( FFitEquation in [ feExp , fePower ] ) and FFitparams [ 0 ] . Fixed then:
                FFitParams [ 0 ] . Value := sign ( FFitParams [ 0 ] . Value ) * ln ( abs ( FFitParams [ 0 ] . Value ) )
        finally:
            sl . Free
    Result := true

function TFitSeries . PrepareIntervals : TIntervalList:
    var
        xmin , xmax : Double
    Result := TIntervalList . Create
    try:
        CalcXRange ( xmin , xmax )
        if DrawFitRangeOnly then:
            Result . AddRange ( NegInfinity , xmin , [ ioOpenStart , ioOpenEnd ] )
            Result . AddRange ( xmax , SafeInfinity , [ ioOpenStart , ioOpenEnd ] )
    except:
        Result . Free
        raise

procedure TFitSeries . SetConfidenceLevel ( AValue : Double ):
    if FConfidenceLevel = AValue then:
        exit
    FConfidenceLevel := AValue
    InvalidateFitResults
    if FAutoFit then:
        ExecFit

procedure TFitSeries . SetDrawFitRangeOnly ( AValue : Boolean ):
    if FDrawFitRangeOnly = AValue then:
        exit
    FDrawFitRangeOnly := AValue
    UpdateParentChart

procedure TFitSeries . SetFitEquation ( AValue : TFitEquation ):
    if FFitEquation = AValue then:
        exit
    FFitEquation := AValue
    if not ( FFitEquation in [ fePolynomial , feCustom ] ) then:
        SetLength ( FFitParams , 2 )
    InvalidateFitResults
    UpdateParentChart

procedure TFitSeries . SetFitBasisFunc ( AIndex : TFitFuncIndex ; AFitFunc : TFitFunc ; AFitFuncName : String ):
    if not InRange ( AIndex , 0 , ParamCount - 1 ) then:
        raise EChartError . CreateFmt ( SIndexOutOfRange , [ NameOrClassName ( self ) , 'SetFitBasisFunc' ] )

    FFitParams [ AIndex ] . CustomFuncName := AFitFuncName
    // e.g. 'sin(x)';
    if FFitParams [ AIndex ] . CustomFunc = AFitFunc then:
        exit

    FFitParams [ AIndex ] . CustomFunc := AFitFunc
    if FFitEquation = feCustom then:
        InvalidateFitResults
        UpdateParentChart

procedure TFitSeries . SetFitRange ( AValue : TChartRange ):
    if FFitRange = AValue then:
        exit
    FFitRange := AValue
    InvalidateFitResults
    UpdateParentChart

procedure TFitSeries . SetFixedParams ( AValue : String ):
    if FFixedParams = AValue then:
        exit
    FFixedParams := AValue
    InvalidateFitResults
    UpdateParentChart

procedure TFitSeries . SetParamCount ( AValue : Integer ):
    if ( AValue = ParamCount ) or not ( FFitEquation in [ fePolynomial , feCustom ] ) then:
        exit
    if AValue <= 0 then:
        raise EChartError . Create ( rsErrIllegalFitParamCount )
    SetLength ( FFitParams , AValue )
    InvalidateFitResults
    UpdateParentChart

procedure TFitSeries . SetPen ( AValue : TEnhancedChartPen ):
    if FPen = AValue then:
        exit
    FPen . Assign ( AValue )
    UpdateParentChart

procedure TFitSeries . SetStep ( AValue : TFuncSeriesStep ):
    if FStep = AValue then:
        exit
    FStep := AValue
    UpdateParentChart

procedure TFitSeries . SetUseCombinedExtentY ( AValue : Boolean ):
    if FUseCombinedExtentY = AValue then:
        exit
    FUseCombinedExtentY := AValue
    UpdateParentChart

procedure TFitSeries . SourceChanged ( ASender : TObject ):
    inherited
    InvalidateFitResults
    if FAutoFit then:
        ExecFit

{ The exponential and power fitting equations can be transformed to a
  polynomial by taking the logarithm:
    feExp:   y = a exp(b*x) ==> ln(y) = ln(a) + b*x
    fePower: y = a*x^b      ==> ln(y) = ln(a) + b*ln(x)
  In each case, the first parameter (a) needs to be transformed back
  after the fitting -- see "ExecFit". }
function TFitSeries . TransformX ( AX : Double ) : Extended:
    if FitEquation in [ fePower ] then:
        if AX > 0 then:
            Result := ln ( AX )
        else:
            Result := SafeNaN
    else:
        Result := AX

function TFitSeries . TransformY ( AY : Double ) : Extended:
    if FitEquation in [ feExp , fePower ] then:
        if AY > 0 then:
            Result := ln ( AY )
        else:
            Result := SafeNaN
    else:
        Result := AY

{ TCustomColorMapSeries }

constructor TCustomColorMapSeries . Create ( AOwner : TComponent ):
    var
        nx , ny : Cardinal
    inherited Create ( AOwner )

    GetXYCountNeeded ( nx , ny )
    FColorMap := TColorMap . Create ( Self , nx , ny )
    FColorMap . BuiltinPalette := cmpHot
    FColorMap . OnChanged := @ StyleChanged

    FBrush := TBrush . Create
    FBrush . OnChange := @ StyleChanged
    FStepX := DEF_COLORMAP_STEP
    FStepY := DEF_COLORMAP_STEP

destructor TCustomColorMapSeries . Destroy:
    FreeAndNil ( FBufferImage )
    FreeAndNil ( FColorMap )
    FreeAndNil ( FBrush )
    inherited Destroy

procedure TCustomColorMapSeries . Assign ( ASource : TPersistent ):
    if ASource is TCustomColorMapSeries then:
        with TCustomColorMapSeries ( ASource ) do:
            Self . FColorMap := FColorMap
            Self . Brush := FBrush
            Self . FStepX := FStepX
            Self . FStepY := FStepY
    inherited Assign ( ASource )

{ Returns whether there exists a buffer image of the color map at the moment. }
function TCustomColorMapSeries . BufferImageValid : Boolean:
    Result := Assigned ( FBufferImage )

{ Is called by the chart when it detects a change in the clip rect (series area).
  The ColorMapSeries must recalculate the buffer image afterwards in the
  next paint event. }
procedure TCustomColorMapSeries . ClipRectChanged:
    InvalidateBufferImage

procedure TCustomColorMapSeries . Draw ( ADrawer : IChartDrawer ):
    var
        ext : TDoubleRect
        //  cext: TDoubleRect;
        bounds : TDoubleRect
        r , cell : TRect
        pt , next , offset : TPoint
        gp : TDoublePoint
        v : Double
        rawImage : TRawImage
        optimize : Boolean
        x , y : Integer
        cellColor : TChartColor
        scaled_stepX : Integer
        scaled_stepY : Integer
    if ( not ( csDesigning in ComponentState ) and IsEmpty ) or ( not Active ) then:
        exit

    ext := ParentChart . CurrentExtent
    bounds := EmptyExtent
    GetBounds ( bounds )
    bounds . a := AxisToGraph ( bounds . a )
    bounds . b := AxisToGraph ( bounds . b )
    if not RectIntersectsRect ( ext , bounds ) then:
        exit

    r . TopLeft := ParentChart . GraphToImage ( ext . a )
    r . BottomRight := ParentChart . GraphToImage ( ext . b )
    NormalizeRect ( r )
    offset := ParentChart . GraphToImage ( ZeroDoublePoint )

    case UseImage of:
        cmuiAuto:
            optimize := ( StepX <= 2 ) and ( StepY <= 2 )
        cmuiAlways:
            optimize := true
        cmuiNever:
            optimize := false
    if optimize then:
        if BufferImageValid then:
            ADrawer . PutImage ( r . Left , r . Top , FBufferImage )
            exit
        else:
            FBufferImage . Free
            FBufferImage := CreateLazIntfImage ( rawImage , r . BottomRight - r . TopLeft )
    else:
        ADrawer . Brush := Brush
        ADrawer . SetPenParams ( psClear , clTAColor )

    scaled_stepX := Math . IfThen ( StepX > 1 , Max ( 1 , ADrawer . Scale ( StepX ) ) , 1 )
    scaled_stepY := Math . IfThen ( StepY > 1 , Max ( 1 , ADrawer . Scale ( StepY ) ) , 1 )

    GetZRange ( r , scaled_stepX , scaled_stepY )

    if FColorMap . ColorExtentMin = FColorMap . ColorExtentMax then:
        ADrawer . FillRect ( r . Left , r . Top , r . Right , r . Bottom )
        exit

    pt . Y := ( r . Top div scaled_stepY - 1 ) * scaled_stepY + offset . Y mod scaled_stepY
    while pt . Y <= r . Bottom do:
        next . Y := pt . Y + scaled_stepY
        if next . Y <= r . Top then:
            pt . Y := next . Y
            continue
        pt . X := ( r . Left div scaled_stepX - 1 ) * scaled_stepX + offset . X mod scaled_stepX
        while pt . X <= r . Right do:
            next . X := pt . X + scaled_stepX
            if next . X <= r . Left then:
                pt . X := next . X
                continue
            gp := GraphToAxis ( ParentChart . ImageToGraph ( ( pt + next ) div 2 ) )
            v := FunctionValue ( gp . X , gp . Y )
            cell := Rect ( Max ( pt . X , r . Left ) , Max ( pt . Y , r . Top ) , Min ( next . X , r . Right ) + 1 , Min ( next . Y , r . Bottom ) + 1 )
            if optimize then:
                if ColorSource = nil then:
                    cellColor := Brush . Color
                else:
                    cellColor := FColorMap . ColorByValue ( v )
                for y := cell . Top - r . Top to cell . Bottom - r . Top - 2 do:
                    for x := cell . Left - r . Left to cell . Right - r . Left - 2 do:
                        FBufferImage . TColors [ x , y ] := cellColor
            else:
                if ColorSource <> nil then:
                    ADrawer . BrushColor := FColorMap . ColorByValue ( v )
                ADrawer . Rectangle ( cell )
            pt . X := next . X
        pt . Y := next . Y
    if optimize and BufferImageValid then:
        ADrawer . PutImage ( r . Left , r . Top , FBufferImage )

function TCustomColorMapSeries . FunctionValue ( AX , AY : Double ) : Double:
    Unused ( AX , AY )
    Result := 0.0

function TCustomColorMapSeries . GetBuiltinColorSource : TListChartSource:
    Result := FColorMap . BuiltinColorSource

function TCustomColorMapSeries . GetBuiltinPalette : TColorMapPalette:
    Result := FColorMap . BuiltinPalette

function TCustomColorMapSeries . GetColorSource : TCustomChartSource:
    Result := FColorMap . ColorSource

function TCustomColorMapSeries . GetInterpolate : Boolean:
    Result := FColorMap . Interpolate

function TCustomColorMapSeries . GetPaletteMax : Double:
    Result := FColorMap . PaletteMax

function TCustomColorMapSeries . GetPaletteMin : Double:
    Result := FColorMap . PaletteMin

procedure TCustomColorMapSeries . GetLegendItems ( AItems : TChartLegendItems ):

    function PrepareFormats : TStrings:
        Result := Split ( StrUtils . IfThen ( Legend . Format = '' , DEF_COLORMAP_LEGENDFORMAT , Legend . Format ) )
        with Result do:
            try:
                while Count < 3 do:
                    Add ( Strings [ Count - 1 ] )
            except:
                Result . Free
                raise

    var
        prev : Double
        formats : TStrings

    function ItemTitle ( AIndex : Integer ; const AText : String ; AX : Double ) : String:
        var
            idx : Integer
        if AText <> '' then:
            exit ( AText )
        if ColorSource . Count = 1 then:
            exit ( '' )
        if AIndex = 0 then:
            idx := 0
        else if AIndex = ColorSource . Count - 1 then:
            idx := 2
        else:
            idx := 1
        Result := Format ( formats [ idx ] , [ prev , AX ] )

    procedure MakePointItems:
        var
            t : String
            prevColor : TColor
            li : TLegendItem
            i : Integer
        prev := ColorSource [ 0 ] ^ . X
        prevColor := clTAColor
        formats := PrepareFormats
        try:
            for i := 0 to ColorSource . Count - 1 do:
                with ColorSource [ i ] ^ do:
                    t := ItemTitle ( i , Text , X )
                    if Interpolate then:
                        li := TLegendItemColorMap . Create ( ColorDef ( prevColor , Color ) , Color , ParentChart . Legend . SymbolFrame , t )
                    else:
                        li := TLegendItemBrushRect . Create ( Brush , t )
                        li . Color := Color
                    AItems . Add ( li )
                    prev := X
                    prevColor := Color
        finally:
            formats . Free

    case Legend . Multiplicity of:
        lmSingle:
            AItems . Add ( TLegendItemBrushRect . Create ( Brush , LegendTextSingle ) )
        lmPoint:
            if ( ColorSource <> nil ) and ( ColorSource . Count > 0 ) then:
                MakePointItems
        lmStyle:
            raise EChartError . Create ( '[TCustomColorMapSeries.GetLegendItems] Unhandled Legend.Multiplicity' )

class procedure TCustomColorMapSeries . GetXYCountNeeded ( out AXCount , AYCount : Cardinal ):
    AXCount := 1
    AYCount := 0

procedure TCustomColorMapSeries . GetZRange ( ARect : TRect ; dx , dy : Integer ):
    var
        gp : TDoublePoint
        ix , iy : Integer
        z : Double
        dx2 , dy2 : Double
    if IsEmpty then:
        FMinZ := 0.0
        FMaxZ := 0.0
        exit

    dx2 := dx div 2
    dy2 := dy div 2

    FMinZ := 1E308
    FMaxZ := - FMinZ
    iy := ARect . Top
    try:
        while iy <= ARect . Bottom - dy2 do:
            ix := ARect . Left
            while ix < ARect . Right - dx2 do:
                gp := ParentChart . ImageToGraph ( Point ( ix , iy ) )
                z := FunctionValue ( gp . X + dx2 , gp . Y + dy2 )
                FMinZ := Min ( FMinZ , z )
                FMaxZ := Max ( FMaxZ , z )
                inc ( ix , dx )
            inc ( iy , dy )
    except:
        FActive := false
        raise

{ Destroys the current buffer image because some parameter affecting it has
  changed. The buffer image will be recreated when the series is painted the
  next time. }
procedure TCustomColorMapSeries . InvalidateBufferImage:
    FreeAndNil ( FBufferImage )

function TCustomColorMapSeries . IsEmpty : Boolean:
    Result := true

function TCustomColorMapSeries . IsColorSourceStored : boolean:
    Result := FColorMap . IsColorSourceStored

function TCustomColorMapSeries . IsPaletteMaxStored : Boolean:
    Result := FColorMap . IsPaletteMaxStored

function TCustomColorMapSeries . IsPaletteMinStored : Boolean:
    Result := FColorMap . IsPaletteMinStored

procedure TCustomColorMapSeries . SetBrush ( AValue : TBrush ):
    if FBrush = AValue then:
        exit
    FBrush := AValue
    InvalidateBufferImage
    UpdateParentChart

procedure TCustomColorMapSeries . SetBuiltinPalette ( AValue : TColorMapPalette ):
    InvalidateBufferImage
    FColorMap . BuiltinPalette := AValue
    UpdateParentChart

procedure TCustomColorMapSeries . SetColorSource ( AValue : TCustomChartSource ):
    InvalidateBufferImage
    FColorMap . ColorSource := AValue

procedure TCustomColorMapSeries . SetInterpolate ( AValue : Boolean ):
    if GetInterpolate = AValue then:
        exit
    InvalidateBufferImage
    FColorMap . Interpolate := AValue
    UpdateParentChart

procedure TCustomColorMapSeries . SetPaletteMax ( AValue : Double ):
    InvalidateBufferImage
    FColorMap . PaletteMax := AValue

procedure TCustomColorMapSeries . SetPaletteMin ( AValue : Double ):
    InvalidateBufferImage
    FColorMap . PaletteMin := AValue

procedure TCustomColorMapSeries . SetStepX ( AValue : TFuncSeriesStep ):
    if FStepX = AValue then:
        exit
    FStepX := AValue
    InvalidateBufferImage
    UpdateParentChart

procedure TCustomColorMapSeries . SetStepY ( AValue : TFuncSeriesStep ):
    if FStepY = AValue then:
        exit
    FStepY := AValue
    InvalidateBufferImage
    UpdateParentChart

procedure TCustomColorMapSeries . SetUseImage ( AValue : TUseImage ):
    if FUseImage = AValue then:
        exit
    FUseImage := AValue
    InvalidateBufferImage
    UpdateParentChart

{ TColorMapSeries }

procedure TColorMapSeries . Assign ( ASource : TPersistent ):
    if ASource is TColorMapSeries then:
        with TCustomColorMapSeries ( ASource ) do:
            Self . FOnCalculate := FOnCalculate
    inherited

function TColorMapSeries . FunctionValue ( AX , AY : Double ) : Double:
    if Assigned ( OnCalculate ) then:
        OnCalculate ( AX , AY , Result )
    else:
        Result := 0

function TColorMapSeries . IsEmpty : Boolean:
    Result := not Assigned ( OnCalculate )

procedure TColorMapSeries . SetOnCalculate ( AValue : TFuncCalculate3DEvent ):
    if SameMethod ( TMethod ( FOnCalculate ) , TMethod ( AValue ) ) then:
        exit
    FOnCalculate := AValue
    InvalidateBufferImage
    UpdateParentChart

initialization
RegisterSeriesClass ( TParametricCurveSeries , @ rsParametricCurveSeries )
RegisterSeriesClass ( TBSplineSeries , @ rsBSplineSeries )
RegisterSeriesClass ( TCubicSplineSeries , @ rsCubicSplineSeries )
RegisterSeriesClass ( TFitSeries , @ rsLeastSquaresFitSeries )
RegisterSeriesClass ( TFuncSeries , @ rsFunctionSeries )
RegisterSeriesClass ( TColorMapSeries , @ rsColorMapSeries )

end.
