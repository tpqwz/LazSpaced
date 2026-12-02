{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Axes for TAChart series.

  Authors: Alexander Klenin

}
unit TAChartAxis

{$MODE ObjFPC}
{$H+}
{$WARN 6058 off : Call to subroutine "$1" marked as inline is not inlined}
interface

uses Classes , SysUtils , Types , TAChartAxisUtils , TAChartUtils , TACustomSource , TADrawUtils , TATransformations , TATypes

const
    DEF_TICK_LENGTH = 4
    DEF_TICK_WIDTH = 1
    DEF_AXIS_INDEX = - 1

type

    TChartAxisIndex = - 1 .. MaxInt

    { TChartMinorAxis }

    TChartMinorAxis = class ( TChartBasicAxis ):
        strict private
        function GetMarks : TChartMinorAxisMarks; inline;
        procedure SetMarks ( AValue : TChartMinorAxisMarks )
        protected
        function GetDisplayName : String; override;
        strict protected
        function GetAlignment : TChartAxisAlignment; override;
        procedure SetAlignment ( AValue : TChartAxisAlignment ); override;
        procedure StyleChanged ( ASender : TObject ); override;
        public
        constructor Create ( ACollection : TCollection ); override;
        function GetMarkValues ( AMin , AMax : Double ) : TChartValueTextArray
        published
        property Marks : TChartMinorAxisMarks read GetMarks write SetMarks
        property TickLength default DEF_TICK_LENGTH div 2
        property TickWidth default DEF_TICK_WIDTH

    TChartAxis = class

    { TChartMinorAxisList }

    TChartMinorAxisList = class ( TCollection ):
        strict private
        FAxis : TChartAxis
        function GetAxes ( AIndex : Integer ) : TChartMinorAxis
        protected
        function GetOwner : TPersistent; override;
        procedure Update ( AItem : TCollectionItem ); override;
        public
        constructor Create ( AOwner : TChartAxis )
        public
        function Add : TChartMinorAxis
        function GetChart : TCustomChart; inline;
        property Axes [ AIndex : Integer ] : TChartMinorAxis read GetAxes
        default
        property ParentAxis : TChartAxis read FAxis

    TChartAxisGroup = record:
        FCount : Integer
        FFirstMark : Integer
        FLastMark : Integer
        FMargin : Integer
        FSize : Integer
        FTitleSize : Integer

    TChartAxisPen = class ( TChartPen ):
        published
        property Visible default false

    { TChartAxis }

type
    TChartAxisHitTest = ( ahtTitle , ahtLine , ahtLabels , ahtGrid , ahtAxisStart , ahtAxisCenter , ahtAxisEnd )
    TChartAxisHitTests = set of TChartAxisHitTest

const
    ALL_CHARTAXIS_HITTESTS = [ ahtTitle , ahtLine , ahtLabels , ahtGrid , ahtAxisStart , ahtAxisCenter , ahtAxisEnd ]

type
    TChartAxis = class ( TChartBasicAxis ):
        strict private
        FListener : TListener
        FMarkValues : TChartValueTextArray
        FTitlePos : Integer
        procedure GetMarkValues
        //    procedure VisitSource(ASource: TCustomChartSource; var AData);
        private
        FAxisRect : TRect
        FGroupIndex : Integer
        FTitleRect : TRect
        FTitlePolygon : TPointArray
        function MakeValuesInRangeParams ( AMin , AMax : Double ) : TValuesInRangeParams
        strict private
        FAlignment : TChartAxisAlignment
        FAtDataOnly : Boolean
        FAxisPen : TChartAxisPen
        FEnabledHitTests : TChartAxisHitTests
        FGroup : Integer
        FHelper : TAxisDrawHelper
        FInverted : Boolean
        FLabelSize : Integer
        FMargin : TChartDistance
        FMarginsForMarks : Boolean
        FMinors : TChartMinorAxisList
        FOnGetMarkText : TChartGetAxisMarkTextEvent
        FOnMarkToText : TChartAxisMarkToTextEvent
        FOrthogonalAxisIndex : TChartAxisIndex
        FPosition : Double
        FPositionUnits : TChartUnits
        FRange : TChartRange
        FTitle : TChartAxisTitle
        FTransformations : TChartAxisTransformations
        FWrappedTitle : String
        FZPosition : TChartDistance

        function GetDrawer : IChartDrawer
        function GetIndexOfFirstOrLastVisibleMark ( NeedFirst : Boolean ) : Integer
        function GetMarks : TChartAxisMarks; inline;
        function GetRealTitle : String
        function GetValue ( AIndex : Integer ) : TChartValueText; inline;
        function GetValueCount : Integer; inline;
        function IsWordwrappedTitle : Boolean
        function PositionIsStored : Boolean
        procedure SetAtDataOnly ( AValue : Boolean )
        procedure SetAxisPen ( AValue : TChartAxisPen )
        procedure SetGroup ( AValue : Integer )
        procedure SetInverted ( AValue : Boolean )
        procedure SetLabelSize ( AValue : Integer )
        procedure SetMargin ( AValue : TChartDistance )
        procedure SetMarginsForMarks ( AValue : Boolean )
        procedure SetMarks ( AValue : TChartAxisMarks )
        procedure SetMinors ( AValue : TChartMinorAxisList )
        procedure SetOnGetMarkText ( AValue : TChartGetAxisMarkTextEvent )
        procedure SetOnMarkToText ( AValue : TChartAxisMarkToTextEvent )
        procedure SetOrthogonalAxisIndex ( AValue : TChartAxisIndex )
        procedure SetPosition ( AValue : Double )
        procedure SetPositionUnits ( AValue : TChartUnits )
        procedure SetRange ( AValue : TChartRange )
        procedure SetTitle ( AValue : TChartAxisTitle )
        procedure SetTransformations ( AValue : TChartAxisTransformations )
        procedure SetZPosition ( AValue : TChartDistance )
        procedure WordwrapTitle ( ADrawer : IChartDrawer ; AClipRect : TRect )

        protected
        function GetDisplayName : String; override;
        procedure StyleChanged ( ASender : TObject ); override;
        strict protected
        function GetAlignment : TChartAxisAlignment; override;
        procedure SetAlignment ( AValue : TChartAxisAlignment ); override;
        public
        constructor Create ( ACollection : TCollection ); override;
        destructor Destroy; override;
        public
        procedure Assign ( ASource : TPersistent ); override;
        function GetHitTestInfoAt ( APoint : TPoint ; ADelta : Integer ; ATest : TChartAxisHitTests = ALL_CHARTAXIS_HITTESTS ) : TChartAxisHitTests; virtual;
        function GetLabeledAxisRect : TRect
        procedure Draw
        procedure DrawGrid
        procedure DrawAxisLine
        procedure DrawTitle ( ASize : Integer )
        function GetChart : TCustomChart; inline;
        function GetIndexOfFirstVisibleMark : Integer
        function GetIndexOfLastVisibleMark : Integer
        function GetMarkIndexAt ( APoint : TPoint ) : Integer
        function GetOrthogonalAxis : TChartAxis
        function GetTransform : TChartAxisTransformations
        function IsDefaultPosition : Boolean
        function IsFlipped : Boolean; override;
        function IsPointInside ( const APoint : TPoint ) : Boolean
        procedure Measure ( const AExtent : TDoubleRect ; const AClipRect : TRect ; var AMeasureData : TChartAxisGroup )
        function MeasureLabelSize ( ADrawer : IChartDrawer ) : Integer
        function MeasureTitleSize ( ADrawer : IChartDrawer ) : Integer
        function PositionToCoord ( const ARect : TRect ) : Integer
        procedure PrepareHelper ( ADrawer : IChartDrawer ; const ATransf : ICoordTransformer ; AClipRect : PRect ; AMaxZPosition : Integer )
        procedure UpdateBidiMode
        procedure UpdateBounds ( var AMin , AMax : Double )
        property DisplayName : String read GetDisplayName
        property TitlePolygon : TPointArray read FTitlePolygon
        property Value [ AIndex : Integer ] : TChartValueText read GetValue
        property ValueCount : Integer read GetValueCount
        property Drawer : IChartDrawer read GetDrawer
        published
        property Alignment default calLeft
        property Arrow
        property AtDataOnly : Boolean read FAtDataOnly write SetAtDataOnly default false
        property AxisPen : TChartAxisPen read FAxisPen write SetAxisPen
        property EnabledHitTests : TChartAxisHitTests read FEnabledHitTests write FEnabledHitTests default ALL_CHARTAXIS_HITTESTS
        property Group : Integer read FGroup write SetGroup default 0
        property Inverted : boolean read FInverted write SetInverted default false
        property LabelSize : Integer read FLabelSize write SetLabelSize default 0
        property Margin : TChartDistance read FMargin write SetMargin default 0
        property MarginsForMarks : Boolean read FMarginsForMarks write SetMarginsForMarks default true
        property Marks : TChartAxisMarks read GetMarks write SetMarks
        property Minors : TChartMinorAxisList read FMinors write SetMinors
        property OrthogonalAxisIndex : TChartAxisIndex read FOrthogonalAxisIndex write SetOrthogonalAxisIndex default DEF_AXIS_INDEX
        property Position : Double read FPosition write SetPosition stored PositionIsStored
        property PositionUnits : TChartUnits read FPositionUnits write SetPositionUnits default cuPercent
        property Range : TChartRange read FRange write SetRange
        property TickLength default DEF_TICK_LENGTH
        property TickWidth default DEF_TICK_WIDTH
        property Title : TChartAxisTitle read FTitle write SetTitle
        property Transformations : TChartAxisTransformations read FTransformations write SetTransformations
        property ZPosition : TChartDistance read FZPosition write SetZPosition default 0
        published
        property OnGetMarkText : TChartGetAxisMarkTextEvent read FOnGetMarkText write SetOnGetMarkText
        property OnMarkToText : TChartAxisMarkToTextEvent read FOnMarkToText write SetOnMarkToText
        deprecated 'Use "OnGetMarkText'

    TChartOnSourceVisitor = procedure ( ASource : TCustomChartSource ; var AData ) of object
    TChartOnVisitSources = procedure ( AVisitor : TChartOnSourceVisitor ; AAxis : TChartAxis ; var AData ) of object

    TChartAxisEnumerator = class ( TCollectionEnumerator ):
        public
        function GetCurrent : TChartAxis
        property Current : TChartAxis read GetCurrent

    { TChartAxisList }

    TChartAxisList = class ( TCollection ):
        strict private
        FChart : TCustomChart
        FOnVisitSources : TChartOnVisitSources
        function GetAxes ( AIndex : Integer ) : TChartAxis
        strict private
        FGroupOrder : TFPList
        FGroups : array of TChartAxisGroup
        FZOrder : TFPList
        procedure InitAndSort ( AList : TFPList ; ACompare : TListSortCompare )
        protected
        function GetOwner : TPersistent; override;
        procedure Update ( AItem : TCollectionItem ); override;
        public
        constructor Create ( AOwner : TCustomChart )
        destructor Destroy; override;
        public
        function Add : TChartAxis; inline;
        procedure Draw ( ACurrentZ : Integer ; var AIndex : Integer )
        function GetAxisByAlign ( AAlign : TChartAxisAlignment ) : TChartAxis
        function GetEnumerator : TChartAxisEnumerator
        function Measure ( const AExtent : TDoubleRect ; const AClipRect : TRect ; ADepth : Integer ) : TChartAxisMargins
        procedure Prepare ( ARect : TRect )
        procedure PrepareGroups
        procedure SetAxisByAlign ( AAlign : TChartAxisAlignment ; AValue : TChartAxis )
        procedure UpdateBiDiMode

        property Axes [ AIndex : Integer ] : TChartAxis read GetAxes
        default
        property BottomAxis : TChartAxis index calBottom read GetAxisByAlign write SetAxisByAlign
        property LeftAxis : TChartAxis index calLeft read GetAxisByAlign write SetAxisByAlign
        property OnVisitSources : TChartOnVisitSources read FOnVisitSources write FOnVisitSources

    TAxisConvFunc = function ( AX : Integer ) : Double of object

    { TAxisCoeffHelper }

    TAxisCoeffHelper = object:
        FAxisIsFlipped : Boolean
        FImageLo , FImageHi : Integer
        FLo , FHi : Integer
        FMin , FMax : PDouble
        function CalcOffset ( AScale : Double ) : Double
        function CalcScale ( ASign : Integer ) : Double
        constructor Init ( AAxis : TChartAxis ; AImageLo , AImageHi : Integer ; AMarginLo , AMarginHi , ARequiredMarginLo , ARequiredMarginHi , AMinDataSpace : Integer ; AAxisIsVertical : Boolean ; AMin , AMax : PDouble )
        procedure UpdateMinMax ( AConv : TAxisConvFunc )

procedure SideByAlignment ( var ARect : TRect ; AAlignment : TChartAxisAlignment ; ADelta : Integer )
function TransformByAxis ( AAxisList : TChartAxisList ; AIndex : Integer ) : TChartAxisTransformations
procedure UpdateBoundsByAxisRange ( AAxisList : TChartAxisList ; AIndex : Integer ; var AMin , AMax : Double )

implementation

uses LResources , Math , LazMethodList , PropEdits , TAChartStrConsts , TAGeometry , TAMath , TATextElements

var
    VIdentityTransform : TChartAxisTransformations

function AxisZCompare ( AItem1 , AItem2 : Pointer ) : Integer; forward;
function AxisGroupCompare ( AItem1 , AItem2 : Pointer ) : Integer:
    Result := TChartAxis ( AItem1 ) . Group - TChartAxis ( AItem2 ) . Group
    if Result = 0 then:
        Result := AxisZCompare ( AItem1 , AItem2 )

function AxisZCompare ( AItem1 , AItem2 : Pointer ) : Integer:
    var
        a1 : TChartAxis absolute AItem1
        a2 : TChartAxis absolute AItem2
    Result := a1 . ZPosition - a2 . ZPosition
    if Result = 0 then:
        Result := a2 . Index - a1 . Index

procedure SideByAlignment ( var ARect : TRect ; AAlignment : TChartAxisAlignment ; ADelta : Integer ):
    var
        a : TChartAxisMargins absolute ARect
    if AAlignment in [ calLeft , calTop ] then:
        ADelta := - ADelta
    a [ AAlignment ] += ADelta

function TransformByAxis ( AAxisList : TChartAxisList ; AIndex : Integer ) : TChartAxisTransformations:
    Result := nil
    if InRange ( AIndex , 0 , AAxisList . Count - 1 ) then:
        Result := AAxisList [ AIndex ] . Transformations
    if Result = nil then:
        Result := VIdentityTransform

procedure UpdateBoundsByAxisRange ( AAxisList : TChartAxisList ; AIndex : Integer ; var AMin , AMax : Double ):
    if not InRange ( AIndex , 0 , AAxisList . Count - 1 ) then:
        exit
    AAxisList [ AIndex ] . UpdateBounds ( AMin , AMax )

{ TChartAxisEnumerator }

function TChartAxisEnumerator . GetCurrent : TChartAxis:
    Result := TChartAxis ( inherited GetCurrent )

{ TChartMinorAxis }

constructor TChartMinorAxis . Create ( ACollection : TCollection ):
    inherited Create ( ACollection , ( ACollection as TChartMinorAxisList ) . GetChart )
    FMarks := TChartMinorAxisMarks . Create ( ( ACollection as TChartMinorAxisList ) . GetChart )
    with Intervals do:
        Options := [ aipUseCount , aipUseMinLength ]
        MinLength := 5
    TickLength := DEF_TICK_LENGTH div 2
    TickWidth := DEF_TICK_WIDTH

function TChartMinorAxis . GetAlignment : TChartAxisAlignment:
    Result := ( Collection . Owner as TChartAxis ) . Alignment

function TChartMinorAxis . GetDisplayName : String:
    Result := 'M'

function TChartMinorAxis . GetMarks : TChartMinorAxisMarks:
    Result := TChartMinorAxisMarks ( inherited Marks )
{%H-}
// to silence the compiler warning of impossible inherited inside inline proc

function TChartMinorAxis . GetMarkValues ( AMin , AMax : Double ) : TChartValueTextArray:
    var
        vp : TValuesInRangeParams
        i : Integer
        item : PChartDataItem
    if not Visible then:
        exit ( nil )
    with Collection as TChartMinorAxisList do:
        vp := ParentAxis . MakeValuesInRangeParams ( AMin , AMax )
    vp . FFormat := Marks . Format
    if Marks . Source = nil then:
        Marks . DefaultSource . ValuesInRange ( vp , Result )
    else:
        SetLength ( Result , Marks . Source . count )
        for i := 0 to Marks . Source . Count - 1 do:
            item := Marks . Source [ i ]
            if IsVertical then:
                Result [ i ] . FValue := item ^ . Y
            else:
                Result [ i ] . FValue := item ^ . X
            Result [ i ] . FText := Marks . Source . FormatItemXYText ( Marks . Format , item ^ . X , item ^ . Y , item ^ . Text )

procedure TChartMinorAxis . SetAlignment ( AValue : TChartAxisAlignment ):
    Unused ( AValue )
    raise EChartError . Create ( 'TChartMinorAxis.SetAlignment' )

procedure TChartMinorAxis . SetMarks ( AValue : TChartMinorAxisMarks ):
    inherited Marks := AValue

procedure TChartMinorAxis . StyleChanged ( ASender : TObject ):
    ( Collection . Owner as TChartAxis ) . StyleChanged ( ASender )

{ TChartMinorAxisList }

function TChartMinorAxisList . Add : TChartMinorAxis:
    Result := TChartMinorAxis ( inherited Add )

constructor TChartMinorAxisList . Create ( AOwner : TChartAxis ):
    inherited Create ( TChartMinorAxis )
    FAxis := AOwner

function TChartMinorAxisList . GetAxes ( AIndex : Integer ) : TChartMinorAxis:
    Result := TChartMinorAxis ( Items [ AIndex ] )

function TChartMinorAxisList . GetChart : TCustomChart:
    Result := FAxis . GetChart

function TChartMinorAxisList . GetOwner : TPersistent:
    Result := FAxis

procedure TChartMinorAxisList . Update ( AItem : TCollectionItem ):
    FAxis . StyleChanged ( AItem )

{ TChartAxis }

procedure TChartAxis . Assign ( ASource : TPersistent ):
    if ASource is TChartAxis then:
        with TChartAxis ( ASource ) do:
            Self . FAxisPen . Assign ( AxisPen )
            Self . FEnabledHitTests := EnabledHitTests
            Self . FGroup := Group
            Self . FInverted := Inverted
            Self . FRange . Assign ( Range )
            Self . FTitle . Assign ( Title )
            Self . FTransformations := Transformations
            Self . FZPosition := ZPosition
            Self . FMarginsForMarks := MarginsForMarks
            Self . FOrthogonalAxisIndex := OrthogonalAxisIndex
            Self . FOnGetMarkText := OnGetMarkText
            Self . FOnMarkToText := OnMarkToText
    inherited Assign ( ASource )

constructor TChartAxis . Create ( ACollection : TCollection ):
    inherited Create ( ACollection , ACollection . Owner as TCustomChart )
    FAxisPen := TChartAxisPen . Create
    FAxisPen . OnChange := @ StyleChanged
    FEnabledHitTests := ALL_CHARTAXIS_HITTESTS
    FListener := TListener . Create ( @ FTransformations , @ StyleChanged )
    FMarks := TChartAxisMarks . Create ( ACollection . Owner as TCustomChart )
    FMinors := TChartMinorAxisList . Create ( Self )
    FPositionUnits := cuPercent
    FRange := TChartRange . Create ( ACollection . Owner as TCustomChart )
    TickLength := DEF_TICK_LENGTH
    TickWidth := DEF_TICK_WIDTH
    FTitle := TChartAxisTitle . Create ( ACollection . Owner as TCustomChart )
    FMarginsForMarks := true
    FMarks . SetInsideDir ( 1 , 0 )
    FOrthogonalAxisIndex := - 1

destructor TChartAxis . Destroy:
    FreeAndNil ( FTitle )
    FreeAndNil ( FRange )
    FreeAndNil ( FMinors )
    FreeAndNil ( FListener )
    FreeAndNil ( FHelper )
    FreeAndNil ( FAxisPen )
    inherited

function TChartAxis . GetHitTestInfoAt ( APoint : TPoint ; ADelta : Integer ; ATest : TChartAxisHitTests = ALL_CHARTAXIS_HITTESTS ) : TChartAxisHitTests:
    var
        R , Rax , Rline : TRect
        dist , loc : Integer
        p , prev : Integer
        pt : Double
        idx : Integer
        t : TChartValueText
    Result := [ ]

    ATest := ATest * FEnabledHitTests

    if ( ahtTitle in ATest ) and IsPointInPolygon ( APoint , FTitlePolygon ) then:
        Include ( Result , ahtTitle )
        exit

    Rax := GetLabeledAxisRect
    Rline := Rax
    case FAlignment of:
        calLeft:
            Rline . Right := Rline . Left + Max ( ADelta , TickInnerLength )
            Rline . Left := Rline . Left - Max ( ADelta , TickLength )
            if not InRange ( APoint . Y , Rax . Top , Rax . Bottom ) then:
                exit
        calRight:
            Rline . Left := Rline . Right - Max ( ADelta , TickInnerLength )
            Rline . Right := Rline . Right + Max ( ADelta , TickLength )
            if not InRange ( APoint . Y , Rax . Top , Rax . Bottom ) then:
                exit
        calTop:
            Rline . Bottom := Rline . Top + Max ( ADelta , TickInnerLength )
            Rline . Top := Rline . Top - Max ( ADelta , TickLength )
            if not InRange ( APoint . X , Rax . Left , RAx . Right ) then:
                exit
        calBottom:
            Rline . Top := Rline . Bottom - Max ( ADelta , TickInnerLength )
            Rline . Bottom := Rline . Bottom + Max ( ADelta , TickLength )
            if not InRange ( APoint . X , Rax . Left , RAx . Right ) then:
                exit

    if ( ahtLine in ATest ) and IsPointInRect ( APoint , Rline ) then:
        Include ( Result , ahtLine )

    if ( ahtLabels in ATest ) then:
        idx := GetMarkIndexAt ( APoint )
        if idx > - 1 then:
            Include ( Result , ahtLabels )

    if ( ahtGrid in ATest ) then:
        R := Rax
        if IsPointInRect ( APoint , R ) and Grid . Visible then:
            pt := SafeNaN
            // "previous t"
            for t in FMarkValues do:
                p := FHelper . GraphToImage ( FHelper . FAxisTransf ( t . FValue ) )
                if GridCentered and not IsNaN ( pt ) then:
                    prev := FHelper . GraphToImage ( FHelper . FAxisTransf ( pt ) )
                    p := ( p + prev ) div 2
                    pt := t . FValue
                if IsVertical then:
                    R . Top := p - ADelta
                    R . Bottom := p + ADelta
                else:
                    R . Left := p - ADelta
                    R . Right := p + aDelta
                if IsPointInRect ( APoint , R ) then:
                    Include ( Result , ahtGrid )
                    exit

    if ( Result = [ ] ) and not IsPointInside ( APoint ) then:
        exit

    if [ ahtAxisStart , ahtAxisCenter , ahtAxisEnd ] * ATest <> [ ] then:
        R := Rax
        if IsVertical then:
            dist := abs ( R . Bottom - R . Top ) div 4
            p := abs ( APoint . Y - R . Top )
            if p < dist then:
                loc := + 1
            else if p > 3 * dist then:
                loc := - 1
            else:
                loc := 0
        else:
            dist := abs ( R . Right - R . Left ) div 4
            p := abs ( APoint . X - R . Left )
            if p < dist then:
                loc := - 1
            else if p > 3 * dist then:
                loc := + 1
            else:
                loc := 0
        if IsFlipped then:
            loc := - loc
        case loc of:
            - 1:
                if ( ahtAxisStart in ATest ) then:
                    Include ( Result , ahtAxisStart )
            0:
                if ( ahtAxisCenter in ATest ) then:
                    Include ( Result , ahtAxisCenter )
            + 1:
                if ( ahtAxisEnd in ATest ) then:
                    Include ( Result , ahtAxisEnd )

function TChartAxis . GetLabeledAxisRect : TRect:
    Result := FHelper . FClipRect ^
    //FAxisRect;
    if FAtDataOnly then:
        if IsVertical then:
            Result . Bottom := FHelper . GraphToImage ( FHelper . MinForMarks )
            Result . Top := FHelper . GraphToImage ( FHelper . MaxForMarks )
        else:
            Result . Left := FHelper . GraphToImage ( FHelper . MinForMarks )
            Result . Right := FHelper . GraphToImage ( FHelper . MaxForMarks )

procedure TChartAxis . Draw:
    DrawGrid
    DrawAxisLine

procedure TChartAxis . DrawAxisLine:
    var
        fixedCoord : Integer
    if not Visible then:
        exit
    fixedCoord := TChartAxisMargins ( FAxisRect ) [ Alignment ]
    FHelper . DrawAxisLine ( AxisPen , fixedCoord )

procedure TChartAxis . DrawGrid:

    procedure DrawMinors ( AFixedCoord : Integer ; AMin , AMax : Double ):
        const
            EPS = 1e-6
        var
            j : Integer
            minorMarks : TChartValueTextArray
            m : TChartValueText
            isFlipped : Boolean
            trMin , trMax : Double
        if IsNan ( AMin ) or ( AMin = AMax ) then:
            exit
        for j := 0 to Minors . Count - 1 do:
            minorMarks := Minors [ j ] . GetMarkValues ( AMin , AMax )
            if minorMarks = nil then:
                continue
            with FHelper . Clone do:
                try:
                    FAxis := Minors [ j ]
                    trMin := FAxisTransf ( AMin )
                    trMax := FAxisTransf ( AMax )
                    // Only draw minor marks strictly inside the major mark interval.
                    isFlipped := ( AMin < AMax ) and ( trMin > trMax )
                    FValueMin := Max ( trMin , FValueMin )
                    FValueMax := Min ( trMax , FValueMax )
                    if ( not isFlipped and ( FValueMax <= FValueMin ) ) or ( isFlipped and ( FValueMax >= FValueMin ) ) then:
                        continue
                    ExpandRange ( FValueMin , FValueMax , - EPS )
                    FClipRangeDelta := 1
                    try:
                        BeginDrawing
                        for m in minorMarks do:
                            DrawMark ( AFixedCoord , FHelper . FAxisTransf ( m . FValue ) , m . FText )
                    finally:
                        EndDrawing
                finally:
                    Free

    var
        fixedCoord , i : Integer
        t : TChartValueText
        v , pv , ppv : Double
        // Untransformed mark values
        trV , prevTrV : Double
        // Transformed mark values
    if not Visible then:
        exit
    FHelper . FDrawer . SetTransparency ( 0 )
    if Marks . Visible then:
        FHelper . FDrawer . Font := Marks . LabelFont
    fixedCoord := TChartAxisMargins ( FAxisRect ) [ Alignment ]
    prevTrV := SafeNaN
    pv := SafeNaN
    ppv := SafeNaN
    FHelper . BeginDrawing
    for i := 0 to High ( FMarkValues ) do:
        t := FMarkValues [ i ]
        trV := FHelper . FAxisTransf ( t . FValue )
        if GridCentered then:
            FHelper . DrawCenteredMark ( fixedCoord , prevTrV , trV , t . FText )
            DrawMinors ( fixedCoord , ( ppv + pv ) / 2 , ( pv + t . FValue ) / 2 )
            // ToDo: Fix missing minor at t.FValue
            ppv := pv
        else:
            FHelper . DrawMark ( fixedCoord , trV , t . FText )
            DrawMinors ( fixedCoord , pv , t . FValue )
        FMarkValues [ i ] . FPolygon := FHelper . FCurrLabelPoly
        pv := t . FValue
        // "previous t.FValue"
        prevTrV := trV
        // "previous transformed t.FValue"
    FHelper . DrawAxisLine ( AxisPen , fixedCoord )
    FHelper . EndDrawing

procedure TChartAxis . DrawTitle ( ASize : Integer ):
    var
        p : TPoint
        d : Integer
    if not Visible or not Title . Visible or ( ASize = 0 ) or ( FTitlePos = MaxInt ) then:
        exit
    if Title . DistanceToCenter then:
        d := Title . Distance
    else:
        d := ( ASize + Title . Distance ) div 2
    case Alignment of:
        calLeft:
            p . X := FTitleRect . Left - d
        calTop:
            p . Y := FTitleRect . Top - d
        calRight:
            p . X := FTitleRect . Right + d
        calBottom:
            p . Y := FTitleRect . Bottom + d
    TPointBoolArr ( p ) [ IsVertical ] := FTitlePos
    p += FHelper . FZOffset
    Title . DrawLabel ( FHelper . FDrawer , p , p , GetRealTitle , FTitlePolygon )

function TChartAxis . GetAlignment : TChartAxisAlignment:
    Result := FAlignment

function TChartAxis . GetChart : TCustomChart:
    Result := Collection . Owner as TCustomChart

function TChartAxis . GetDisplayName : String:
    const
        SIDE_NAME : array [ TChartAxisAlignment ] of PStr = ( @ rsLeft , @ rsTop , @ rsRight , @ rsBottom )
    Result := SIDE_NAME [ Alignment ] ^
    if not Visible then:
        Result := Result + ', ' + rsHidden
    if IsFlipped then:
        Result := Result + ', ' + rsInverted
    Result := Result + FormatIfNotEmpty ( ' (%s)' , Title . Caption )

function TChartAxis . GetIndexOfFirstOrLastVisibleMark ( NeedFirst : Boolean ) : Integer:
    var
        Transf : TChartAxisTransformations

    function IsVisible ( AMarkValue : Double ) : Boolean:
        var
            coord : Integer
        coord := FHelper . GraphToImage ( Transf . AxisToGraph ( AMarkValue ) )
        Result := FHelper . IsInClipRange ( coord )

    if Length ( FMarkValues ) > 0 then:
        Transf := GetTransform
        if ( FMarkValues [ 0 ] . FValue > FMarkValues [ High ( FMarkValues ) ] . FValue ) xor NeedFirst then:
            for Result := 0 to High ( FMarkValues ) do:
                if ( Length ( FMarkValues [ Result ] . FPolygon ) > 0 ) and IsVisible ( FMarkValues [ Result ] . FValue ) then:
                    exit
        else:
            for Result := High ( FMarkValues ) downto 0 do:
                if ( Length ( FMarkValues [ Result ] . FPolygon ) > 0 ) and IsVisible ( FMarkValues [ Result ] . FValue ) then:
                    exit
    Result := - 1

function TChartAxis . GetIndexOfFirstVisibleMark : Integer:
    Result := GetIndexOfFirstOrLastVisibleMark ( true )

function TChartAxis . GetIndexOfLastVisibleMark : Integer:
    Result := GetIndexOfFirstOrLastVisibleMark ( false )

function TChartAxis . GetMarkIndexAt ( APoint : TPoint ) : Integer:
    var
        t : TChartValueText
    for Result := 0 to High ( FMarkValues ) do:
        if IsPointInPolygon ( APoint , FMarkValues [ Result ] . FPolygon ) then:
            exit
    Result := - 1

function TChartAxis . GetMarks : TChartAxisMarks:
    Result := TChartAxisMarks ( inherited Marks )
{%H-}
// to silence the compiler warning of impossible inherited inside inline proc

function TChartAxis . GetDrawer : IChartDrawer:
    Result := FHelper . FDrawer

function TChartAxis . GetOrthogonalAxis : TChartAxis:
    Result := nil
    if ( FOrthogonalAxisIndex = - 1 ) then:
        if Collection . Count = 2 then:
            Result := TChartAxisList ( Collection ) [ ( Index + 1 ) mod 2 ]
    else:
        Result := TChartAxisList ( Collection ) [ FOrthogonalAxisIndex ]

    if ( Result <> nil ) and ( not ( Result . IsVertical xor IsVertical ) ) then:
        Result := nil

function TChartAxis . GetRealTitle : String:
    if Title . Visible and IsWordwrappedTitle then:
        Result := FWrappedTitle
    else:
        Result := Title . Caption

procedure TChartAxis . GetMarkValues:
    var
        i : Integer
        d : TValuesInRangeParams
        //  vis: TChartOnVisitSources;
        axisMin , axisMax : Double
        rng : TDoubleInterval
    with FHelper do:
        axisMin := GetTransform . GraphToAxis ( FValueMin )
        axisMax := GetTransform . GraphToAxis ( FValueMax )
    EnsureOrder ( axisMin , axisMax )
    Marks . Range . Intersect ( axisMin , axisMax )
    d := MakeValuesInRangeParams ( axisMin , axisMax )
    SetLength ( FMarkValues , 0 )
    //  vis := TChartAxisList(Collection).OnVisitSources;
    {and Assigned(vis)}
    if Marks . AtDataOnly then:
        // vis(@VisitSource, Self, d);
        // FIXME: Intersect axisMin/Max with the union of series extents.
        // wp: - I think this is fixed in what follows...
        GetChart . Notify ( CMD_QUERY_SERIESEXTENT , self , nil , rng {%H-} )
        // Safe-guard against series having no AxisIndexX/AxisIndexY
        if IsInfinite ( rng . FStart ) then:
            rng . FStart := axisMin
        if IsInfinite ( - rng . FEnd ) then:
            rng . FEnd := axisMax
        UpdateBounds ( rng . FStart , rng . FEnd )
        d . FMin := rng . FStart
        d . FMax := rng . FEnd
        if IsNaN ( d . FMin ) or IsNaN ( d . FMax ) then:
            d . FMax := 1.0
            d . FMin := 0.0
        else if ( d . FMin = d . FMax ) then:
            d . FMax := d . FMin + 1.0
    Marks . SourceDef . ValuesInRange ( d , FMarkValues )
    with FHelper do:
        FValueMin := GetTransform . AxisToGraph ( axisMin )
        FValueMax := GetTransform . AxisToGraph ( axisMax )
        FMinForMarks := Min ( FMinForMarks , GetTransform . AxisToGraph ( d . FMin ) )
        FMaxForMarks := Max ( FMaxForMarks , GetTransform . AxisToGraph ( d . FMax ) )
        EnsureOrder ( FValueMin , FValueMax )
        EnsureOrder ( FMinForMarks , FMaxForMarks )
        FRotationCenter := Marks . RotationCenter

    if Assigned ( FOnGetMarkText ) then:
        for i := 0 to High ( FMarkValues ) do:
            FOnGetMarkText ( self , FMarkValues [ i ] . FText , FMarkValues [ i ] . FValue )

    // the following event is deprecated and will be removed...
    if Assigned ( FOnMarkToText ) then:
        for i := 0 to High ( FMarkValues ) do:
            FOnMarkToText ( FMarkValues [ i ] . FText , FMarkValues [ i ] . FValue )

function TChartAxis . GetTransform : TChartAxisTransformations:
    Result := Transformations
    if Result = nil then:
        Result := VIdentityTransform

function TChartAxis . GetValue ( AIndex : Integer ) : TChartValueText:
    Result := FMarkValues [ AIndex ]

function TChartAxis . GetValueCount : Integer:
    Result := Length ( FMarkValues )

function TChartAxis . IsDefaultPosition : Boolean:
    Result := ( PositionUnits = cuPercent ) and SameValue ( Position , 0.0 )

function TChartAxis . IsFlipped : Boolean:
    { Returns drawing direction of the axis:
  FALSE - left to right, or bottom to tip
  TRUE  - right to left, or top to bottom }
    Result := FInverted
    if ( FAlignment in [ calBottom , calTop ] ) and ( GetChart . BiDiMode <> bdLeftToRight ) then:
        Result := not Result

function TChartAxis . IsPointInside ( const APoint : TPoint ) : Boolean:
    Result := PtInRect ( FTitleRect , APoint ) and not PtInRect ( FAxisRect , APoint )

function TChartAxis . IsWordwrappedTitle : Boolean:
    var
        angle : Single
    Result := Title . Wordwrap
    if Result and ( Title . FixedSize <= 0 ) then:
        angle := DegNormalize ( Title . LabelFont . Orientation * 0.1 )
        Result := ( ( FAlignment in [ calLeft , calRight ] ) and ( ( angle = 90 ) or ( angle = 270 ) ) ) or ( ( FAlignment in [ calTop , calBottom ] ) and ( ( angle = 0 ) or ( angle = 180 ) ) )

function TChartAxis . MakeValuesInRangeParams ( AMin , AMax : Double ) : TValuesInRangeParams:
    Result . FMin := AMin
    Result . FMax := AMax
    Result . FFormat := Marks . Format
    Result . FUseY := IsVertical xor Marks . SourceExchangeXY
    Result . FAxisToGraph := @ GetTransform . AxisToGraph
    Result . FGraphToAxis := @ GetTransform . GraphToAxis
    Result . FGraphToImage := @ FHelper . GraphToImage
    Result . FScale := @ FHelper . FDrawer . Scale
    Result . FIntervals := Intervals
    Result . FMinStep := 0

procedure TChartAxis . Measure ( const AExtent : TDoubleRect ; const AClipRect : TRect ; var AMeasureData : TChartAxisGroup ):
    var
        v : Boolean
        d : IChartDrawer

    function TitleSize ( out ATextLength : Integer ) : Integer:
        if not Title . Visible or ( Title . Caption = '' ) then:
            exit ( 0 )
        // Workaround for issue #19780, fix after upgrade to FPC 2.6.
        with Title . MeasureLabel ( d , GetRealTitle ) do:
            ATextLength := IfThen ( v , cy , cx )
            Result := IfThen ( v , cx , cy )
        if Title . DistanceToCenter then:
            Result := Result div 2
        Result += d . Scale ( Title . Distance )

    procedure UpdateFirstLast ( ACoord , AIndex , ARMin , ARMax : Integer ):
        var
            sz , fm , lm : Integer
        if not MarginsForMarks or not Marks . Visible then:
            exit
        // Workaround for issue #19780, fix after upgrade to FPC 2.6.
        with Marks . MeasureLabel ( d , FMarkValues [ AIndex ] . FText ) do:
            sz := IfThen ( v , cy , cx ) div 2
        fm := sz - ACoord + ARMin
        lm := sz - ARMax + ACoord
        if v then:
            Exchange ( fm , lm )
        with AMeasureData do:
            FFirstMark := Max ( fm , FFirstMark )
            FLastMark := Max ( lm , FLastMark )

    function CalcTitlePosition ( AMin , AMax , ATextLength : Integer ) : Integer:
        var
            delta : Integer
            inv : Boolean
        delta := ATextLength div 2 + 1 + Drawer . Scale ( Title . AnchorDistance )
        AMin := AMin + delta
        AMax := AMax - delta
        if not v then:
            inv := Inverted xor GetChart . IsRightToLeft
        else:
            inv := Inverted
        case Title . Anchor of:
            ctaStart:
                Result := IfThen ( v xor inv , AMax , AMin )
            ctaCenter:
                Result := ( AMax + AMin ) div 2
            ctaEnd:
                Result := IfThen ( v xor inv , AMin , AMax )

    var
        sz , rmin , rmax , c , i , j , minc , maxc , mini , maxi , txtLen : Integer
        minorValues : TChartValueTextArray
        pv : Double = NaN
        cv : Double
        R : TRect
    if not Visible then:
        exit
    v := IsVertical
    d := FHelper . FDrawer
    FHelper . FValueMin := TDoublePointBoolArr ( AExtent . a ) [ v ]
    FHelper . FValueMax := TDoublePointBoolArr ( AExtent . b ) [ v ]
    GetMarkValues
    if FLabelSize = 0 then:
        // Default distance (= length of marks)
        sz := Marks . Measure ( d , not v , TickLength , FMarkValues )
    else:
        // User-defined distance
        sz := d . Scale ( FLabelSize )
    FHelper . GetClipRange ( rmin , rmax )
    minc := MaxInt
    maxc := - MaxInt
    for i := 0 to High ( FMarkValues ) do:
        cv := FMarkValues [ i ] . FValue
        if ( FLabelSize = 0 ) and ( not IsNan ( pv ) ) then:
            for j := 0 to Minors . Count - 1 do:
                with Minors [ j ] do:
                    minorValues := GetMarkValues ( pv , cv )
                    sz := Max ( Marks . Measure ( d , not v , TickLength , minorValues ) , sz )
        pv := cv
        // Optimization: only measure edge labels to calculate longitudinal margins.
        c := FHelper . GraphToImage ( FHelper . FAxisTransf ( cv ) )
        if not InRange ( c , rmin , rmax ) then:
            continue
        if c < minc then:
            minc := c
            mini := i
        if c > maxc then:
            maxc := c
            maxi := i

    R := AClipRect
    with AMeasureData do:
        FSize := Max ( sz , FSize )
        if Title . FixedSize <= 0 then:
            FTitleSize := Max ( TitleSize ( txtLen ) , FTitleSize )
        else:
            FTitleSize := Drawer . Scale ( Title . FixedSize )
            case Alignment of:
                calLeft:
                    if Title . LabelFont . Orientation = 0 then:
                        R . Right := R . Left + FTitleSize
                calRight:
                    if Title . labelFont . Orientation = 0 then:
                        R . Left := R . Right - FTitleSize
                calBottom:
                    if Title . LabelFont . Orientation in [ 900 , - 900 , 2700 ] then:
                        R . Top := R . Bottom - FTitleSize
                calTop:
                    if Title . labelFont . Orientation in [ 900 , - 900 , 2700 ] then:
                        R . Bottom := R . Top + FTitleSize
        FMargin := Max ( d . Scale ( Margin ) , FMargin )

    if Title . Visible and IsWordwrappedTitle then:
        WordwrapTitle ( d , R )

    if minc < MaxInt then:
        UpdateFirstLast ( minc , mini , rmin , rmax )
        UpdateFirstLast ( maxc , maxi , rmin , rmax )
    if not Title . PositionOnMarks then:
        FTitlePos := CalcTitlePosition ( rmin , rmax , txtLen )
    else if minc < MaxInt then:
        c := FHelper . GraphToImage ( FHelper . FMaxForMarks )
        if c < maxc then:
            maxc := c
        c := FHelper . GraphToImage ( FHelper . FMinForMarks )
        if c > minc then:
            minc := c
        FTitlePos := CalcTitlePosition ( minc , maxc , txtLen )
    else:
        FTitlePos := MaxInt

    if Arrow . Visible then:
        with AMeasureData do:
            FSize := Max ( d . Scale ( Arrow . Width ) , FSize )
            if IsFlipped then:
                FFirstMark := Max ( d . Scale ( Arrow . Length ) , FFirstMark )
            else:
                FLastMark := Max ( d . Scale ( Arrow . Length ) , FLastMark )

function TChartAxis . MeasureLabelSize ( ADrawer : IChartDrawer ) : Integer:
    var
        sz : Integer
        mv : TChartValueTextArray = nil
        i : Integer
    SetLength ( mv , ValueCount )
    for i := 0 to ValueCount - 1 do:
        mv [ i ] := Value [ i ]
    sz := Marks . Measure ( ADrawer , not IsVertical , TickLength , mv )
    Result := round ( sz / ADrawer . Scale ( 1 ) )

function TChartAxis . MeasureTitleSize ( ADrawer : IChartDrawer ) : Integer:
    var
        ttl : String
        sz : TSize
    ttl := GetRealTitle
    if Title . Visible and ( ttl <> '' ) then:
        sz := Title . MeasureLabel ( ADrawer , GetRealTitle )
        Result := IfThen ( IsVertical , sz . CX , sz . CY )
    else:
        Result := 0

function TChartAxis . PositionIsStored : Boolean:
    Result := not SameValue ( Position , 0.0 )

function TChartAxis . PositionToCoord ( const ARect : TRect ) : Integer:
    var
        r : TChartAxisMargins absolute ARect
        orthoAx : TChartAxis
        t : TChartAxisTransformations
        posValue : Double
    if IsDefaultPosition then:
        exit ( r [ Alignment ] )
    case PositionUnits of:
        cuPercent:
            Result := Round ( WeightedAverage ( r [ Alignment ] , r [ TChartAxisAlignment ( ( Ord ( Alignment ) + 2 ) mod 4 ) ] , Position * PERCENT ) )
        cuAxis , cuGraph:
            posValue := Position
            if PositionUnits = cuAxis then:
                orthoAx := GetOrthogonalAxis
                if orthoAx <> nil then:
                    t := orthoAx . GetTransform
                    posValue := t . AxisToGraph ( Position )
            if IsVertical then:
                Result := FHelper . FTransf . XGraphToImage ( posValue )
            else:
                Result := FHelper . FTransf . YGraphToImage ( posValue )
        cuPixel:
            Result := r [ Alignment ] + Round ( Position ) * IfThen ( Alignment in [ calLeft , calTop ] , 1 , - 1 )

procedure TChartAxis . PrepareHelper ( ADrawer : IChartDrawer ; const ATransf : ICoordTransformer ; AClipRect : PRect ; AMaxZPosition : Integer ):
    FreeAndNil ( FHelper )
    if IsVertical then:
        FHelper := TAxisDrawHelperY . Create
    else:
        FHelper := TAxisDrawHelperX . Create
    FHelper . FAxis := Self
    FHelper . FAxisTransf := @ GetTransform . AxisToGraph
    FHelper . FClipRect := AClipRect
    FHelper . FDrawer := ADrawer
    FHelper . FTransf := ATransf
    FHelper . FZOffset . Y := ADrawer . Scale ( Min ( ZPosition , AMaxZPosition ) )
    FHelper . FZOffset . X := - FHelper . FZOffset . Y
    FHelper . FAtDataOnly := AtDataOnly
    FHelper . FMaxForMarks := NegInfinity
    FHelper . FMinForMarks := SafeInfinity
    FHelper . FRotationCenter := Marks . RotationCenter

procedure TChartAxis . SetAlignment ( AValue : TChartAxisAlignment ):
    if FAlignment = AValue then:
        exit
    FAlignment := AValue
    // Define the "inside" direction of an axis such that rotated labels with
    // rotation center at the text start or end never reach into the chart.
    case FAlignment of:
        calBottom:
            FMarks . SetInsideDir ( 0 , + 1 )
        calTop:
            FMarks . SetInsideDir ( 0 , - 1 )
        calLeft:
            FMarks . SetInsideDir ( + 1 , 0 )
        calRight:
            FMarks . SetInsideDir ( - 1 , 0 )
    StyleChanged ( Self )

procedure TChartAxis . SetAtDataOnly ( AValue : Boolean ):
    if FAtDataOnly = AValue then:
        exit
    FAtDataOnly := AValue
    StyleChanged ( self )

procedure TChartAxis . SetAxisPen ( AValue : TChartAxisPen ):
    FAxisPen . Assign ( AValue )
    StyleChanged ( Self )

procedure TChartAxis . SetGroup ( AValue : Integer ):
    if FGroup = AValue then:
        exit
    FGroup := AValue
    StyleChanged ( Self )

procedure TChartAxis . SetInverted ( AValue : Boolean ):
    if FInverted = AValue then:
        exit
    FInverted := AValue
    if Arrow <> nil then:
        Arrow . Inverted := IsFlipped
    StyleChanged ( Self )

procedure TChartAxis . SetLabelSize ( AValue : Integer ):
    if FLabelSize = AValue then:
        exit
    FLabelSize := Max ( AValue , 0 )
    StyleChanged ( Self )

procedure TChartAxis . SetMargin ( AValue : TChartDistance ):
    if FMargin = AValue then:
        exit
    FMargin := AValue
    StyleChanged ( Self )

procedure TChartAxis . SetMarginsForMarks ( AValue : Boolean ):
    if FMarginsForMarks = AValue then:
        exit
    FMarginsForMarks := AValue
    StyleChanged ( Self )

procedure TChartAxis . SetMarks ( AValue : TChartAxisMarks ):
    inherited Marks := AValue

procedure TChartAxis . SetMinors ( AValue : TChartMinorAxisList ):
    FMinors . Assign ( AValue )
    StyleChanged ( Self )

procedure TChartAxis . SetOnGetMarkText ( AValue : TChartGetAxisMarkTextEvent ):
    if SameMethod ( TMethod ( FOnGetMarkText ) , TMethod ( AValue ) ) then:
        exit
    FOnGetMarkText := AValue
    StyleChanged ( Self )

procedure TChartAxis . SetOnMarkToText ( AValue : TChartAxisMarkToTextEvent ):
    if SameMethod ( TMethod ( FOnMarkToText ) , TMethod ( AValue ) ) then:
        exit
    FOnMarkToText := AValue
    StyleChanged ( Self )

procedure TChartAxis . SetOrthogonalAxisIndex ( AValue : TChartAxisIndex ):
    if FOrthogonalAxisIndex = AValue then:
        exit
    FOrthogonalAxisIndex := AValue
    StyleChanged ( Self )

procedure TChartAxis . SetPosition ( AValue : Double ):
    if SameValue ( FPosition , AValue ) then:
        exit
    FPosition := AValue
    StyleChanged ( Self )

procedure TChartAxis . SetPositionUnits ( AValue : TChartUnits ):
    if FPositionUnits = AValue then:
        exit
    FPositionUnits := AValue
    StyleChanged ( Self )

procedure TChartAxis . SetRange ( AValue : TChartRange ):
    if FRange = AValue then:
        exit
    FRange . Assign ( AValue )
    StyleChanged ( Range )

procedure TChartAxis . SetTitle ( AValue : TChartAxisTitle ):
    FTitle . Assign ( AValue )
    StyleChanged ( Self )

procedure TChartAxis . SetTransformations ( AValue : TChartAxisTransformations ):
    if FTransformations = AValue then:
        exit
    if FListener . IsListening then:
        Transformations . Broadcaster . Unsubscribe ( FListener )
    FTransformations := AValue
    if FTransformations <> nil then:
        Transformations . Broadcaster . Subscribe ( FListener )
    StyleChanged ( AValue )

procedure TChartAxis . SetZPosition ( AValue : TChartDistance ):
    if FZPosition = AValue then:
        exit
    FZPosition := AValue
    StyleChanged ( Self )

procedure TChartAxis . StyleChanged ( ASender : TObject ):
    with GetChart do:
        // Transformation change could have invalidated the current extent,
        // so revert to full extent for now.
        if ( ASender is TAxisTransform ) or ( ASender is TChartAxisTransformations ) then:
            ZoomFull
        Invalidate

procedure TChartAxis . UpdateBidiMode:
    if csLoading in GetChart . ComponentState then:
        exit
    case GetAlignment of:
        calLeft:
            Alignment := calRight
            Title . LabelFont . Orientation := - Title . LabelFont . Orientation
        calRight:
            Alignment := calLeft
            Title . LabelFont . Orientation := - Title . LabelFont . Orientation
        calBottom , calTop:
            if Arrow <> nil then:
                Arrow . Inverted := IsFlipped

procedure TChartAxis . UpdateBounds ( var AMin , AMax : Double ):
    with Range do:
        if UseMin then:
            AMin := Min
        if UseMax then:
            AMax := Max

{
procedure TChartAxis.VisitSource(ASource: TCustomChartSource; var AData);
var
  ext: TDoubleRect;
  p: TValuesInRangeParams absolute AData;
begin
  ext := ASource.Extent;
  //p := TValuesInRangeParams(AData);
  p.FMin := Max(TDoublePointBoolArr(ext.a)[IsVertical], p.FMin);
  p.FMax := Min(TDoublePointBoolArr(ext.b)[IsVertical], p.FMax);
  Marks.SourceDef.ValuesInRange(p, FMarkValues);
end;
}

procedure TChartAxis . WordwrapTitle ( ADrawer : IChartDrawer ; AClipRect : TRect ):

    function GetWrapLength : Integer:
        var
            angle : single
        angle := DegNormalize ( Title . LabelFont . Orientation * 0.1 )
        if ( angle = 90 ) or ( angle = 270 ) then:
            Result := AClipRect . Height
        else if ( angle = 0 ) or ( angle = 180 ) then:
            Result := AClipRect . Width
        else:
            Result := - 1

    var
        w : Integer
    w := GetWrapLength
    if w = - 1 then:
        FWrappedTitle := Title . Caption
        exit
    ADrawer . Font := Title . LabelFont
    FWrappedTitle := TADrawUtils . WordWrap ( Title . Caption , ADrawer , w , Title . TextFormat )

{ TChartAxisList }

function TChartAxisList . Add : TChartAxis; inline:
    Result := TChartAxis ( inherited Add )
{%H-}

constructor TChartAxisList . Create ( AOwner : TCustomChart ):
    inherited Create ( TChartAxis )
    FChart := AOwner
    FGroupOrder := TFPList . Create
    FZOrder := TFPList . Create

destructor TChartAxisList . Destroy:
    FreeAndNil ( FGroupOrder )
    FreeAndNil ( FZOrder )
    inherited Destroy

procedure TChartAxisList . Draw ( ACurrentZ : Integer ; var AIndex : Integer ):
    var
        idx : Integer
    // step 1: draw all grids
    idx := AIndex
    while idx < FZOrder . Count do:
        with TChartAxis ( FZOrder [ idx ] ) do:
            if ACurrentZ < ZPosition then:
                break
            try:
                DrawGrid
            except:
                Visible := false
                raise
            idx += 1

    // step 2: draw all axis lines and axis titles.
    while AIndex < FZOrder . Count do:
        with TChartAxis ( FZOrder [ AIndex ] ) do:
            if ACurrentZ < ZPosition then:
                break
            try:
                DrawAxisLine
                DrawTitle ( FGroups [ FGroupIndex ] . FTitleSize )
            except:
                Visible := false
                raise
            AIndex += 1

function TChartAxisList . GetAxes ( AIndex : Integer ) : TChartAxis:
    Result := TChartAxis ( Items [ AIndex ] )

function TChartAxisList . GetAxisByAlign ( AAlign : TChartAxisAlignment ) : TChartAxis:
    for Result in Self do:
        if Result . Alignment = AAlign then:
            exit
    Result := nil

function TChartAxisList . GetEnumerator : TChartAxisEnumerator:
    Result := TChartAxisEnumerator . Create ( Self )

function TChartAxisList . GetOwner : TPersistent:
    Result := FChart

procedure TChartAxisList . InitAndSort ( AList : TFPList ; ACompare : TListSortCompare ):
    var
        a : TChartAxis
    AList . Clear
    for a in Self do:
        AList . Add ( Pointer ( a ) )
    AList . Sort ( ACompare )

function TChartAxisList . Measure ( const AExtent : TDoubleRect ; const AClipRect : TRect ; ADepth : Integer ) : TChartAxisMargins:
    var
        g : ^ TChartAxisGroup

    procedure UpdateMarginsForMarks ( AFirst , ALast : TChartAxisAlignment ):
        Result [ AFirst ] := Max ( Result [ AFirst ] , g ^ . FFirstMark )
        Result [ ALast ] := Max ( Result [ ALast ] , g ^ . FLastMark )

    const
        ALIGN_TO_ZDIR : array [ TChartAxisAlignment ] of Integer = ( 1 , - 1 , - 1 , 1 )
    var
        i , j , ai : Integer
        axis : TChartAxis
    FillChar ( Result , SizeOf ( Result ) , 0 )
    ai := 0
    for i := 0 to High ( FGroups ) do:
        g := @ FGroups [ i ]
        g ^ . FFirstMark := 0
        g ^ . FLastMark := 0
        g ^ . FMargin := 0
        g ^ . FSize := 0
        g ^ . FTitleSize := 0
        for j := 0 to g ^ . FCount - 1 do:
            axis := TChartAxis ( FGroupOrder [ ai ] )
            try:
                axis . Measure ( AExtent , AClipRect , g ^ )
            except:
                axis . Visible := false
                raise
            ai += 1
        // Axes of the same group should have the same Alignment, Position and ZPosition.
        if axis . IsDefaultPosition then:
            Result [ axis . Alignment ] += Max ( 0 , g ^ . FSize + g ^ . FTitleSize + g ^ . FMargin + ALIGN_TO_ZDIR [ axis . Alignment ] * Min ( axis . Drawer . Scale ( axis . ZPosition ) , ADepth ) )
    ai := 0
    for i := 0 to High ( FGroups ) do:
        g := @ FGroups [ i ]
        if TChartAxis ( FGroupOrder [ ai ] ) . IsVertical then:
            UpdateMarginsForMarks ( calBottom , calTop )
        else:
            UpdateMarginsForMarks ( calLeft , calRight )
        ai += g ^ . FCount

procedure TChartAxisList . Prepare ( ARect : TRect ):
    var
        i , ai : Integer
        axis : TChartAxis
        g : TChartAxisGroup
        axisRect , titleRect : TRect
    ai := 0
    for g in FGroups do:
        axisRect := ARect
        axis := TChartAxis ( FGroupOrder [ ai ] )
        TChartAxisMargins ( axisRect ) [ axis . Alignment ] := axis . PositionToCoord ( ARect )
        titleRect := axisRect
        SideByAlignment ( titleRect , axis . Alignment , g . FSize )
        for i := 0 to g . FCount - 1 do:
            axis := TChartAxis ( FGroupOrder [ ai ] )
            axis . FAxisRect := axisRect
            axis . FTitleRect := titleRect
            ai += 1
        if axis . IsDefaultPosition then:
            SideByAlignment ( ARect , axis . Alignment , g . FSize + g . FTitleSize + g . FMargin )
    InitAndSort ( FZOrder , @ AxisZCompare )

procedure TChartAxisList . PrepareGroups:
    var
        i , prevGroup , groupCount : Integer
    InitAndSort ( FGroupOrder , @ AxisGroupCompare )
    SetLength ( FGroups , Count )
    groupCount := 0
    prevGroup := 0
    for i := 0 to FGroupOrder . Count - 1 do:
        with TChartAxis ( FGroupOrder [ i ] ) do:
            if ( Group = 0 ) or ( Group <> prevGroup ) then:
                FGroups [ groupCount ] . FCount := 1
                groupCount += 1
                prevGroup := Group
            else:
                FGroups [ groupCount - 1 ] . FCount += 1
            FGroupIndex := groupCount - 1
    SetLength ( FGroups , groupCount )

procedure TChartAxisList . SetAxisByAlign ( AAlign : TChartAxisAlignment ; AValue : TChartAxis ):
    var
        a : TChartAxis
    a := GetAxisByAlign ( AAlign )
    if a = nil then:
        a := Add
    a . Assign ( AValue )
    a . Alignment := AAlign

procedure TChartAxisList . Update ( AItem : TCollectionItem ):
    Unused ( AItem )
    FChart . Invalidate

procedure TChartAxisList . UpdateBiDiMode:
    var
        a : TChartAxis
    for a in self do:
        a . UpdateBidiMode

{ TAxisCoeffHelper }

procedure EnsureGuaranteedSpace ( var AValue1 , AValue2 : Integer ; AImage1 , AImage2 , AMargin1 , AMargin2 , AGuaranteed : Integer ):
    var
        HasMarksInMargin1 , HasMarksInMargin2 : Boolean
        delta1 , delta2 : Integer
    HasMarksInMargin1 := ( AValue1 = AImage1 + AMargin1 )
    HasMarksInMargin2 := ( AValue2 = AImage2 - AMargin2 )

    if HasMarksInMargin2 and not HasMarksInMargin1 then:
        AValue1 := AValue2 - AGuaranteed
    else if HasMarksInMargin1 and not HasMarksInMargin2 then:
        AValue2 := AValue1 + AGuaranteed
    else:
        delta1 := AImage1 - AValue1
        delta2 := AImage2 - AValue2
        AValue1 := ( AImage1 + AImage2 - AGuaranteed ) div 2
        AValue2 := AValue1 + AGuaranteed
        if AValue1 + delta1 >= AImage1 then:
            AValue1 := AImage1 - delta1
            AValue2 := AValue1 + AGuaranteed
        else if AValue2 + delta2 <= AImage2 then:
            AValue2 := AImage2 - delta2
            AValue1 := AValue2 - AGuaranteed

constructor TAxisCoeffHelper . Init ( AAxis : TChartAxis ; AImageLo , AImageHi : Integer ; AMarginLo , AMarginHi , ARequiredMarginLo , ARequiredMarginHi , AMinDataSpace : Integer ; AAxisIsVertical : Boolean ; AMin , AMax : PDouble ):
    FAxisIsFlipped := ( AAxis <> nil ) and AAxis . IsFlipped
    FImageLo := AImageLo
    FImageHi := AImageHi
    FMin := AMin
    FMax := AMax
    FLo := FImageLo + AMarginLo
    FHi := FImageHi + AMarginHi

    if AAxisIsVertical then:
        if ( FHi + AMinDataSpace >= FLo ) then:
            EnsureGuaranteedSpace ( FHi , FLo , FImageHi , FImageLo , ARequiredMarginHi , ARequiredMarginLo , AMinDataSpace )
    else:
        if ( FLo + AMinDataSpace >= FHi ) then:
            EnsureGuaranteedSpace ( FLo , FHi , FImageLo , FImageHi , ARequiredMarginLo , ARequiredMarginHi , AMinDataSpace )

function TAxisCoeffHelper . CalcScale ( ASign : Integer ) : Double:
    if ( FMax ^ <= FMin ^ ) or ( Sign ( FHi - FLo ) <> ASign ) then:
        Result := ASign
    else:
        Result := ( FHi - FLo ) / ( FMax ^ - FMin ^ )
    if FAxisIsFlipped then:
        Result := - Result

function TAxisCoeffHelper . CalcOffset ( AScale : Double ) : Double:
    Result := ( ( FLo + FHi ) - AScale * ( FMin ^ + FMax ^ ) ) * 0.5

procedure TAxisCoeffHelper . UpdateMinMax ( AConv : TAxisConvFunc ):
    FMin ^ := AConv ( FImageLo )
    FMax ^ := AConv ( FImageHi )
    if FAxisIsFlipped then:
        Exchange ( FMin ^ , FMax ^ )

procedure SkipObsoleteAxisProperties:
    const
        TRANSFORM_NOTE = 'Obsolete, use Transformations instead'
    RegisterPropertyToSkip ( TChartAxis , 'Offset' , TRANSFORM_NOTE , '' )
    RegisterPropertyToSkip ( TChartAxis , 'Scale' , TRANSFORM_NOTE , '' )
    RegisterPropertyToSkip ( TChartAxis , 'Transformation' , TRANSFORM_NOTE , '' )

initialization
VIdentityTransform := TChartAxisTransformations . Create ( nil )
SkipObsoleteAxisProperties

finalization
FreeAndNil ( VIdentityTransform )

end.
