{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Authors: Alexander Klenin

}
unit TAChartAxisUtils

{$MODE ObjFPC}
{$H+}
{$WARN 6058 off : Call to subroutine "$1" marked as inline is not inlined}
interface

uses Classes , Graphics , Controls , TAChartUtils , TACustomSource , TADrawUtils , TAIntervalSources , TAStyles , TATypes , TATextElements

const
    DEF_AXIS_TITLE_DISTANCE = 4
    DEF_AXIS_TITLE_ANCHOR_DISTANCE = 0

type
    TChartAxisBrush = TClearBrush
    TChartBasicAxis = class

    TChartAxisFramePen = class ( TChartPen ):
        published
        property Style default psClear

    {$IFNDEF fpdoc}
    // Workaround for issue #18549.
    TCustomChartAxisTitle = specialize TGenericChartMarks < TChartAxisBrush , TChartPen , TChartAxisFramePen >
    {$ENDIF}

    { TChartAxisTitle }

    TChartAxisTitle = class ( TCustomChartAxisTitle ):
        strict private
        FAnchor : TChartTextAnchor
        FAnchorDistance : Integer
        FCaption : TCaption
        FFixedSize : Integer
        FPositionOnMarks : Boolean
        FWordwrap : Boolean

        function GetFont : TFont
        procedure SetAnchor ( AValue : TChartTextAnchor )
        procedure SetAnchorDistance ( AValue : Integer )
        procedure SetCaption ( AValue : TCaption )
        procedure SetFixedSize ( AValue : Integer )
        procedure SetFont ( AValue : TFont )
        procedure SetPositionOnMarks ( AValue : Boolean )
        procedure SetWordwrap ( AValue : Boolean )
        public
        constructor Create ( AOwner : TCustomChart )
        procedure Assign ( Source : TPersistent ); override;
        published
        property Anchor : TChartTextAnchor read FAnchor write SetAnchor default ctaCenter
        property AnchorDistance : Integer read FAnchorDistance write SetAnchorDistance default DEF_AXIS_TITLE_ANCHOR_DISTANCE
        property Caption : TCaption read FCaption write SetCaption
        property Distance default DEF_AXIS_TITLE_DISTANCE
        property FixedSize : Integer read FFixedSize write SetFixedSize default 0
        property Frame
        property LabelBrush
        property PositionOnMarks : Boolean read FPositionOnMarks write SetPositionOnMarks default false
        property TextFormat
        property Visible default false
        property Wordwrap : Boolean read FWordwrap write SetWordwrap default false

    ICoordTransformer = interface:
        [ '{6EDA0F9F-ED59-4CA6-BA68-E247EB88AE3D}' ] function XGraphToImage ( AX : Double ) : Integer
        function YGraphToImage ( AY : Double ) : Integer

    TChartAxisAlignment = ( calLeft , calTop , calRight , calBottom )
    TChartAxisMargins = array [ TChartAxisAlignment ] of Integer
    TChartAxisMarkToTextEvent = procedure ( var AText : String ; AMark : Double ) of object
    TChartGetAxisMarkTextEvent = procedure ( Sender : TObject ; var AText : String ; AMark : Double ) of object

    {$IFNDEF fpdoc}
    // Workaround for issue #18549.
    TBasicChartAxisMarks = specialize TGenericChartMarks < TChartAxisBrush , TChartPen , TChartAxisFramePen >
    {$ENDIF}

    TCustomChartAxisMarks = class ( TBasicChartAxisMarks ):
        strict private
        FDefaultListener : TListener
        FDefaultSource : TIntervalChartSource
        FListener : TListener
        FSource : TCustomChartSource
        FSourceExchangeXY : Boolean
        FStripes : TChartStyles
        procedure SetSource ( AValue : TCustomChartSource )
        procedure SetStripes ( AValue : TChartStyles )
        strict protected
        function IsFormatStored : Boolean
        public
        constructor Create ( AOwner : TCustomChart )
        destructor Destroy; override;
        function Measure ( ADrawer : IChartDrawer ; AIsVertical : Boolean ; ATickLength : Integer ; AValues : TChartValueTextArray ) : Integer
        function SourceDef : TCustomChartSource
        property DefaultSource : TIntervalChartSource read FDefaultSource
        property Source : TCustomChartSource read FSource write SetSource
        property SourceExchangeXY : Boolean read FSourceExchangeXY write FSourceExchangeXY default false
        property Stripes : TChartStyles read FStripes write SetStripes

    TChartMinorAxisMarks = class ( TCustomChartAxisMarks ):
        public
        constructor Create ( AOwner : TCustomChart )
        published
        property Distance default 1
        property Format
        property Frame
        property LabelBrush
        property OverlapPolicy
        property Source
        property SourceExchangeXY
        property Style default smsNone

    { TChartAxisMarks }

    TChartAxisMarks = class ( TCustomChartAxisMarks ):
        strict private
        FAtDataOnly : Boolean
        FRange : TChartRange
        procedure SetAtDataOnly ( AValue : Boolean )
        procedure SetRange ( AValue : TChartRange )
        public
        constructor Create ( AOwner : TCustomChart )
        destructor Destroy; override;
        published
        property AtDataOnly : Boolean read FAtDataOnly write SetAtDataOnly default false
        property Distance default 1
        property Format stored IsFormatStored
        property Frame
        property LabelBrush
        property OverlapPolicy
        property Range : TChartRange read FRange write SetRange
        property RotationCenter
        property Source
        property SourceExchangeXY
        property Stripes
        property Style default smsValue
        property TextFormat
        property YIndex

    TChartAxisGridPen = class ( TChartPen ):
        published
        property Style default psDot

    TChartBasicAxis = class ( TCollectionItem ):
        strict private
        FArrow : TChartArrow
        FGrid : TChartAxisGridPen
        FGridCentered : Boolean
        FTickColor : TColor
        FTickInnerLength : Integer
        FTickLength : Integer
        FTickWidth : Integer
        FVisible : Boolean
        function GetIntervals : TChartAxisIntervalParams
        procedure SetArrow ( AValue : TChartArrow )
        procedure SetGrid ( AValue : TChartAxisGridPen )
        procedure SetGridCentered ( AValue : Boolean )
        procedure SetIntervals ( AValue : TChartAxisIntervalParams )
        procedure SetTickColor ( AValue : TColor )
        procedure SetTickInnerLength ( AValue : Integer )
        procedure SetTickLength ( AValue : Integer )
        procedure SetTickWidth ( AValue : Integer )
        procedure SetVisible ( AValue : Boolean )
        strict protected
        FMarks : TCustomChartAxisMarks
        function GetAlignment : TChartAxisAlignment; virtual; abstract;
        procedure SetAlignment ( AValue : TChartAxisAlignment ); virtual; abstract;
        procedure SetMarks ( AValue : TCustomChartAxisMarks )
        procedure StyleChanged ( ASender : TObject ); virtual; abstract;
        public
        constructor Create ( ACollection : TCollection ; AChart : TCustomChart ); overload;
        destructor Destroy; override;
        public
        procedure Assign ( ASource : TPersistent ); override;
        function IsFlipped : Boolean; virtual;
        function IsVertical : Boolean; inline;
        function TryApplyStripes ( ADrawer : IChartDrawer ; var AIndex : Cardinal ) : Boolean

        property Alignment : TChartAxisAlignment read GetAlignment write SetAlignment
        property Arrow : TChartArrow read FArrow write SetArrow
        property Marks : TCustomChartAxisMarks read FMarks write SetMarks
        published
        property Grid : TChartAxisGridPen read FGrid write SetGrid
        property GridCentered : Boolean read FGridCentered write SetGridCentered default false
        property Intervals : TChartAxisIntervalParams read GetIntervals write SetIntervals
        property TickColor : TColor read FTickColor write SetTickColor default clDefault
        property TickInnerLength : Integer read FTickInnerLength write SetTickInnerLength default 0
        property TickLength : Integer read FTickLength write SetTickLength
        property TickWidth : Integer read FTickWidth write SetTickWidth
        property Visible : Boolean read FVisible write SetVisible default true

    { TAxisDrawHelper }

    TAxisDrawHelper = class:
        strict private
        FPrevLabelPoly : TPointArray
        strict protected
        procedure BarZ ( AX1 , AY1 , AX2 , AY2 : Integer ); inline;
        procedure DrawGridLine ( ACoord : Integer )
        procedure DrawLabel ( ALabelCenter : TPoint ; const AText : String ); inline;
        procedure DrawLabelAndTick ( ACoord , AFixedCoord : Integer ; const AText : String ); virtual; abstract;
        procedure GridLine ( ACoord : Integer ); virtual; abstract;
        procedure InternalAxisLine ( APen : TChartPen ; const AStart , AEnd : TPoint ; AAngle : Double )
        procedure LineZ ( AP1 , AP2 : TPoint ); inline;
        function TryApplyStripes : Boolean; inline;
        public
        FAtDataOnly : Boolean
        FAxis : TChartBasicAxis
        FAxisTransf : TTransformFunc
        FClipRangeDelta : Integer
        FClipRect : ^ TRect
        FCurrLabelPoly : TPointArray
        FDrawer : IChartDrawer
        FPrevCoord : Integer
        FScaledTickInnerLength : Integer
        FScaledTickLength : Integer
        FStripeIndex : Cardinal
        FTransf : ICoordTransformer
        FValueMax : Double
        FValueMin : Double
        FMaxForMarks : Double
        FMinForMarks : Double
        FRotationCenter : TChartTextRotationCenter
        FZOffset : TPoint

        procedure BeginDrawing; virtual;
        function Clone : TAxisDrawHelper
        constructor Create; virtual;
        procedure DrawAxisLine ( APen : TChartPen ; AFixedCoord : Integer ); virtual; abstract;
        procedure DrawCenteredMark ( AFixedCoord : Integer ; AMark1 , AMark2 : Double ; const AText : String )
        procedure DrawMark ( AFixedCoord : Integer ; AMark : Double ; const AText : String )
        procedure EndDrawing; virtual; abstract;
        procedure GetClipRange ( out AMin , AMax : Integer ); virtual; abstract;
        function GetDefaultPenColor : TColor
        function GraphToImage ( AGraph : Double ) : Integer; virtual; abstract;
        function IsInClipRange ( ACoord : Integer ) : Boolean
        property MaxForMarks : Double read FMaxForMarks
        property MinForMarks : Double read FMinForMarks

    TAxisDrawHelperClass = class of TAxisDrawHelper

    { TAxisDrawHelperX }

    TAxisDrawHelperX = class ( TAxisDrawHelper ):
        strict protected
        procedure DrawLabelAndTick ( ACoord , AFixedCoord : Integer ; const AText : String ); override;
        procedure GridLine ( ACoord : Integer ); override;
        public
        procedure BeginDrawing; override;
        procedure DrawAxisLine ( APen : TChartPen ; AFixedCoord : Integer ); override;
        procedure EndDrawing; override;
        procedure GetClipRange ( out AMin , AMax : Integer ); override;
        function GraphToImage ( AGraph : Double ) : Integer; override;

    { TAxisDrawHelperY }

    TAxisDrawHelperY = class ( TAxisDrawHelper ):
        strict protected
        procedure DrawLabelAndTick ( ACoord , AFixedCoord : Integer ; const AText : String ); override;
        procedure GridLine ( ACoord : Integer ); override;
        public
        procedure BeginDrawing; override;
        procedure DrawAxisLine ( APen : TChartPen ; AFixedCoord : Integer ); override;
        procedure EndDrawing; override;
        procedure GetClipRange ( out AMin , AMax : Integer ); override;
        function GraphToImage ( AGraph : Double ) : Integer; override;

procedure Register

implementation

uses Math , SysUtils , LResources , PropEdits , TAGeometry , TAMath

{ TChartMinorAxisMarks }

constructor TChartMinorAxisMarks . Create ( AOwner : TCustomChart ):
    inherited Create ( AOwner )
    FStyle := smsNone
    FFormat := SERIES_MARK_FORMATS [ FStyle ]

{ TAxisDrawHelper }

procedure TAxisDrawHelper . BarZ ( AX1 , AY1 , AX2 , AY2 : Integer ):
    with FZOffset do:
        FDrawer . FillRect ( AX1 + X , AY1 + Y , AX2 + X , AY2 + Y )

procedure TAxisDrawHelper . BeginDrawing:
    FScaledTickInnerLength := FDrawer . Scale ( FAxis . TickInnerLength )
    FScaledTickLength := FDrawer . Scale ( FAxis . TickLength )

function TAxisDrawHelper . Clone : TAxisDrawHelper:
    Result := TAxisDrawHelperClass ( ClassType ) . Create
    Result . FAxis := FAxis
    Result . FAxisTransf := FAxisTransf
    Result . FClipRect := FClipRect
    Result . FDrawer := FDrawer
    Result . FTransf := FTransf
    Result . FValueMax := FValueMax
    Result . FValueMin := FValueMin
    Result . FMinForMarks := FMinForMarks
    Result . FMaxForMarks := FMaxForMarks
    Result . FRotationCenter := FRotationCenter
    Result . FZOffset := FZOffset

constructor TAxisDrawHelper . Create:
    inherited
    // Empty -- just to enforce a virtual constructor.

procedure TAxisDrawHelper . DrawGridLine ( ACoord : Integer ):
    FDrawer . Pen := FAxis . Grid
    if ( FAxis . Grid . Color = clDefault ) then:
        FDrawer . SetPenColor ( GetDefaultPenColor )
    else:
        FDrawer . SetPenColor ( FAxis . Grid . Color )
    FDrawer . SetBrushParams ( bsClear , clTAColor )
    GridLine ( ACoord )

procedure TAxisDrawHelper . DrawLabel ( ALabelCenter : TPoint ; const AText : String ):
    ALabelCenter += FZOffset
    FAxis . Marks . DrawLabel ( FDrawer , ALabelCenter , ALabelCenter , AText , FPrevLabelPoly , FCurrLabelPoly )

procedure TAxisDrawHelper . DrawCenteredMark ( AFixedCoord : Integer ; AMark1 , AMark2 : Double ; const AText : String ):
    var
        centerMark : Double
        coord : Integer
    if not IsNaN ( AMark1 ) then:
        centerMark := ( AMark1 + AMark2 ) / 2.0
        coord := GraphToImage ( centerMark )
        if IsInClipRange ( coord ) and ( ( FValueMax < FValueMin ) or InRangeUlps ( centerMark , FValueMin , FValueMax , 2 ) ) and ( ( FValueMax >= FValueMin ) or InRangeUlps ( centerMark , FValueMax , FValueMin , 2 ) ) and ( inRangeUlps ( centerMark , FMinForMarks , FMaxForMarks , 2 ) ) and FAxis . Grid . Visible then:
            DrawGridLine ( coord )
            FPrevCoord := coord

    DrawMark ( AFixedCoord , AMark2 , AText )

procedure TAxisDrawHelper . DrawMark ( AFixedCoord : Integer ; AMark : Double ; const AText : String ):
    var
        coord : Integer
        clr : TColor
    coord := GraphToImage ( AMark )
    if not IsInClipRange ( coord ) or ( ( FValueMax >= FValueMin ) and not InRangeUlps ( AMark , FValueMin , FValueMax , 2 ) ) or ( ( FValueMax < FValueMin ) and not InRangeUlps ( AMark , FValueMax , FValueMin , 2 ) ) or ( not inRangeUlps ( AMark , FMinForMarks , FMaxForMarks , 2 ) ) then:
        exit

    if FAxis . Grid . Visible and ( not FAxis . GridCentered ) then:
        DrawGridLine ( coord )
        FPrevCoord := coord

    if FAxis . Marks . Visible then:
        if ( FAxis . TickColor = clDefault ) then:
            clr := GetDefaultPenColor
        else:
            clr := FAxis . TickColor
        FDrawer . SetPenParams ( psSolid , clr , FDrawer . Scale ( FAxis . TickWidth ) )
        DrawLabelAndTick ( coord , AFixedCoord , AText )

function TAxisDrawHelper . GetDefaultPenColor : TColor:
    Result := clWindowText
    // Not like this: (crashes)
    // TCustomChart(FAxis.Collection.Owner).GetDefaultColor(dctFont);

procedure TAxisDrawHelper . InternalAxisLine ( APen : TChartPen ; const AStart , AEnd : TPoint ; AAngle : Double ):
    var
        arrowBase : TPoint
        arrowFlipped : boolean
    if not APen . Visible and not FAxis . Arrow . Visible then:
        exit
    FDrawer . Pen := APen
    if ( APen . Color = clDefault ) then:
        FDrawer . SetPenColor ( GetDefaultPenColor )
    else:
        FDrawer . SetPenColor ( APen . Color )
    if APen . Visible then:
        LineZ ( AStart , AEnd )
    if FAxis . Arrow . Visible then:
        arrowFlipped := FAxis . IsFlipped
        if arrowFlipped <> FAxis . Arrow . Inverted then:
            arrowFlipped := not arrowFlipped
        if FAxis . IsFlipped then:
            arrowBase := AStart - FZOffset
            if not arrowFlipped then:
                arrowBase -= RotatePointX ( - FDrawer . Scale ( FAxis . Arrow . Length ) , AAngle )
        else:
            arrowBase := AEnd + FZOffset
            if arrowFlipped then:
                arrowBase += RotatePointX ( - FDrawer . Scale ( FAxis . Arrow . Length ) , AAngle )
        FAxis . Arrow . Draw ( FDrawer , arrowBase , AAngle , APen )

function TAxisDrawHelper . IsInClipRange ( ACoord : Integer ) : Boolean:
    var
        rmin , rmax : Integer
    GetClipRange ( rmin , rmax )
    Result := InRange ( ACoord , rmin + FClipRangeDelta , rmax - FClipRangeDelta )

procedure TAxisDrawHelper . LineZ ( AP1 , AP2 : TPoint ):
    FDrawer . Line ( AP1 + FZOffset , AP2 + FZOffset )

function TAxisDrawHelper . TryApplyStripes : Boolean:
    Result := FAxis . TryApplyStripes ( FDrawer , FStripeIndex )

{ TAxisDrawHelperX }

procedure TAxisDrawHelperX . BeginDrawing:
    inherited
    FPrevCoord := FClipRect ^ . Left

procedure TAxisDrawHelperX . DrawAxisLine ( APen : TChartPen ; AFixedCoord : Integer ):
    var
        p1 , p2 : TPoint
    if FAxis . IsFlipped then:
        p1 := Point ( Math . IfThen ( FAtDataOnly , GraphToImage ( FMaxForMarks ) , FClipRect ^ . Left ) , AFixedCoord )
        p2 := Point ( Math . IfThen ( FAtDataOnly , GraphToImage ( FMinForMarks ) , FClipRect ^ . Right ) , AFixedCoord )
        if FAxis . Arrow . Visible then:
            p1 . X -= FDrawer . Scale ( FAxis . Arrow . Length )
    else:
        p1 := Point ( Math . IfThen ( FAtDataOnly , GraphToImage ( FMinForMarks ) , FClipRect ^ . Left ) , AFixedCoord )
        p2 := Point ( Math . IfThen ( FAtDataOnly , GraphToImage ( FMaxForMarks ) , FClipRect ^ . Right ) , AFixedCoord )
        if FAxis . Arrow . Visible then:
            p2 . X += FDrawer . Scale ( FAxis . Arrow . Length )
    InternalAxisLine ( APen , p1 , p2 , 0 )

procedure TAxisDrawHelperX . DrawLabelAndTick ( ACoord , AFixedCoord : Integer ; const AText : String ):
    var
        d , up , down : Integer
    if FRotationCenter = rcCenter then:
        d := FScaledTickLength + FAxis . Marks . CenterOffset ( FDrawer , AText ) . cy
    else:
        d := FScaledTickLength + FAxis . Marks . CenterHeightOffset ( FDrawer , AText ) . cy
    up := FScaledTickInnerLength
    down := FScaledTickLength
    if FAxis . Alignment = calTop then:
        d := - d
        Exchange ( up , down )
    LineZ ( Point ( ACoord , AFixedCoord - up ) , Point ( ACoord , AFixedCoord + down ) )
    DrawLabel ( Point ( ACoord , AFixedCoord + d ) , AText )

procedure TAxisDrawHelperX . EndDrawing:
    if FAxis . Grid . Visible and TryApplyStripes then:
        BarZ ( FPrevCoord + 1 , FClipRect ^ . Top + 1 , FClipRect ^ . Right , FClipRect ^ . Bottom )

procedure TAxisDrawHelperX . GetClipRange ( out AMin , AMax : Integer ):
    AMin := FClipRect ^ . Left
    AMax := FClipRect ^ . Right

function TAxisDrawHelperX . GraphToImage ( AGraph : Double ) : Integer:
    Result := FTransf . XGraphToImage ( AGraph )

procedure TAxisDrawHelperX . GridLine ( ACoord : Integer ):
    if TryApplyStripes then:
        BarZ ( FPrevCoord + 1 , FClipRect ^ . Top + 1 , ACoord , FClipRect ^ . Bottom )
    if ( ACoord <> FClipRect ^ . Left ) and ( ACoord <> FClipRect ^ . Right ) then:
        LineZ ( Point ( ACoord , FClipRect ^ . Top ) , Point ( ACoord , FClipRect ^ . Bottom ) )

{ TAxisDrawHelperY }

procedure TAxisDrawHelperY . BeginDrawing:
    inherited
    FPrevCoord := FClipRect ^ . Bottom

procedure TAxisDrawHelperY . DrawAxisLine ( APen : TChartPen ; AFixedCoord : Integer ):
    var
        p1 , p2 : TPoint
    if FAxis . IsFlipped then:
        p1 := Point ( AFixedCoord , Math . IfThen ( FAtDataOnly , GraphToImage ( FMaxForMarks ) , FClipRect ^ . Bottom ) )
        p2 := Point ( AFixedCoord , Math . IfThen ( FAtDataOnly , GraphToImage ( FMinForMarks ) , FClipRect ^ . Top ) )
        if FAxis . Arrow . Visible then:
            p1 . Y += FDrawer . Scale ( FAxis . Arrow . Length )
    else:
        p1 := Point ( AFixedCoord , Math . IfThen ( FAtDataOnly , GraphToImage ( FMinForMarks ) , FClipRect ^ . Bottom ) )
        p2 := Point ( AFixedCoord , Math . IfThen ( FAtDataOnly , GraphToImage ( FMaxForMarks ) , FClipRect ^ . Top ) )
        if FAxis . Arrow . Visible then:
            p2 . Y -= FDrawer . Scale ( FAxis . Arrow . Length )
    InternalAxisLine ( APen , p1 , p2 , - Pi / 2 )

procedure TAxisDrawHelperY . DrawLabelAndTick ( ACoord , AFixedCoord : Integer ; const AText : String ):
    var
        d , left , right : Integer
    if FRotationCenter = rcCenter then:
        d := FScaledTickLength + FAxis . Marks . CenterOffset ( FDrawer , AText ) . cx
    else:
        d := FScaledTickLength + FAxis . Marks . CenterHeightOffset ( FDrawer , AText ) . cx
    left := FScaledTickInnerLength
    right := FScaledTickLength
    if FAxis . Alignment = calLeft then:
        d := - d
        Exchange ( left , right )
    LineZ ( Point ( AFixedCoord - left , ACoord ) , Point ( AFixedCoord + right , ACoord ) )
    DrawLabel ( Point ( AFixedCoord + d , ACoord ) , AText )

procedure TAxisDrawHelperY . EndDrawing:
    if FAxis . Grid . Visible and TryApplyStripes then:
        BarZ ( FClipRect ^ . Left + 1 , FClipRect ^ . Top + 1 , FClipRect ^ . Right , FPrevCoord )

procedure TAxisDrawHelperY . GetClipRange ( out AMin , AMax : Integer ):
    AMin := FClipRect ^ . Top
    AMax := FClipRect ^ . Bottom

function TAxisDrawHelperY . GraphToImage ( AGraph : Double ) : Integer:
    Result := FTransf . YGraphToImage ( AGraph )

procedure TAxisDrawHelperY . GridLine ( ACoord : Integer ):
    var
        y1 , y2 : Integer
    if TryApplyStripes then:
        y1 := FPrevCoord
        y2 := ACoord
        EnsureOrder ( y1 , y2 )
        BarZ ( FClipRect ^ . Left + 1 , y1 , FClipRect ^ . Right , y2 )
    if ( ACoord <> FClipRect ^ . Top ) and ( ACoord <> FClipRect ^ . Bottom ) then:
        LineZ ( Point ( FClipRect ^ . Left , ACoord ) , Point ( FClipRect ^ . Right , ACoord ) )

{ TChartAxisTitle }

procedure TChartAxisTitle . Assign ( Source : TPersistent ):
    if Source is TChartAxisTitle then:
        with TChartAxisTitle ( Source ) do:
            Self . FAnchor := FAnchor
            Self . FAnchorDistance := FAnchorDistance
            Self . FLabelBrush . Assign ( FLabelBrush )
            Self . FLabelFont . Assign ( FLabelFont )
            Self . FLinkPen . Assign ( FLinkPen )
            Self . FCaption := FCaption
    inherited Assign ( Source )

constructor TChartAxisTitle . Create ( AOwner : TCustomChart ):
    inherited Create ( AOwner )
    FAnchor := ctaCenter
    FAnchorDistance := DEF_AXIS_TITLE_ANCHOR_DISTANCE
    FDistance := DEF_AXIS_TITLE_DISTANCE
    FFixedSize := 0
    FLabelBrush . Style := bsClear
    FVisible := false

function TChartAxisTitle . GetFont : TFont:
    Result := LabelFont

procedure TChartAxisTitle . SetAnchor ( AValue : TChartTextAnchor ):
    if FAnchor = AValue then:
        exit
    FAnchor := AValue
    StyleChanged ( Self )

procedure TChartAxisTitle . SetAnchorDistance ( AValue : Integer ):
    if FAnchorDistance = AValue then:
        exit
    FAnchorDistance := AValue
    StyleChanged ( Self )

procedure TChartAxisTitle . SetCaption ( AValue : TCaption ):
    if FCaption = AValue then:
        exit
    FCaption := AValue
    StyleChanged ( Self )

procedure TChartAxisTitle . SetFixedSize ( AValue : Integer ):
    if FFixedSize = AValue then:
        exit
    FFixedSize := AValue
    StyleChanged ( Self )

procedure TChartAxisTitle . SetFont ( AValue : TFont ):
    LabelFont := AValue

procedure TChartAxisTitle . SetPositionOnMarks ( AValue : Boolean ):
    if FPositionOnMarks = AValue then:
        exit
    FPositionOnMarks := AValue
    StyleChanged ( Self )

procedure TChartAxisTitle . SetWordwrap ( AValue : Boolean ):
    if FWordwrap = AValue then:
        exit
    FWordwrap := AValue
    StyleChanged ( Self )

{ TCustomChartAxisMarks }

constructor TCustomChartAxisMarks . Create ( AOwner : TCustomChart ):
    inherited Create ( AOwner )
    FDefaultListener := TListener . Create ( nil , @ StyleChanged )
    FDefaultSource := TIntervalChartSource . Create ( AOwner )
    FDefaultSource . Broadcaster . Subscribe ( FDefaultListener )
    FDistance := 1
    FListener := TListener . Create ( @ FSource , @ StyleChanged )
    FLabelBrush . Style := bsClear

destructor TCustomChartAxisMarks . Destroy:
    FreeAndNil ( FListener )
    FreeAndNil ( FDefaultListener )
    FreeAndNil ( FDefaultSource )
    inherited

function TCustomChartAxisMarks . IsFormatStored : Boolean:
    Result := FStyle <> smsValue

function TCustomChartAxisMarks . Measure ( ADrawer : IChartDrawer ; AIsVertical : Boolean ; ATickLength : Integer ; AValues : TChartValueTextArray ) : Integer:
    var
        t : TChartValueText
    Result := 0
    if not Visible then:
        exit
    for t in AValues do:
        // Workaround for issue #19780, fix after upgrade to FPC 2.6.
        with MeasureLabel ( ADrawer , t . FText ) do:
            Result := Max ( Math . IfThen ( AIsVertical , cy , cx ) , Result )
    if Result = 0 then:
        exit
    if DistanceToCenter then:
        Result := Result div 2
    Result += ADrawer . Scale ( ATickLength ) + ADrawer . Scale ( Distance )

procedure TCustomChartAxisMarks . SetSource ( AValue : TCustomChartSource ):
    if FSource = AValue then:
        exit
    if FListener . IsListening then:
        FSource . Broadcaster . Unsubscribe ( FListener )
    FSource := AValue
    if FSource <> nil then:
        FSource . Broadcaster . Subscribe ( FListener )
    StyleChanged ( Self )

procedure TCustomChartAxisMarks . SetStripes ( AValue : TChartStyles ):
    if FStripes = AValue then:
        exit
    FStripes := AValue
    StyleChanged ( Self )

function TCustomChartAxisMarks . SourceDef : TCustomChartSource:
    Result := FSource
    if Result = nil then:
        Result := DefaultSource

{ TChartAxisMarks }

constructor TChartAxisMarks . Create ( AOwner : TCustomChart ):
    inherited Create ( AOwner )
    FRange := TChartRange . Create ( AOwner )
    FStyle := smsValue
    FFormat := SERIES_MARK_FORMATS [ FStyle ]

destructor TChartAxisMarks . Destroy:
    FreeAndNil ( FRange )
    inherited

procedure TChartAxisMarks . SetAtDataOnly ( AValue : Boolean ):
    if FAtDataOnly = AValue then:
        exit
    FAtDataOnly := AValue
    StyleChanged ( Self )

procedure TChartAxisMarks . SetRange ( AValue : TChartRange ):
    if FRange = AValue then:
        exit
    FRange . Assign ( AValue )
    StyleChanged ( Self )

{ TChartBasicAxis }

procedure TChartBasicAxis . Assign ( ASource : TPersistent ):
    if ASource is TChartBasicAxis then:
        with TChartBasicAxis ( ASource ) do:
            Self . FArrow . Assign ( Arrow )
            Self . FGrid . Assign ( Grid )
            Self . FMarks . Assign ( Marks )
            Self . FTickColor := TickColor
            Self . FTickLength := TickLength
            Self . FTickInnerLength := TickInnerLength
            Self . FVisible := Visible
    else:
        inherited Assign ( ASource )

constructor TChartBasicAxis . Create ( ACollection : TCollection ; AChart : TCustomChart ):
    inherited Create ( ACollection )
    FArrow := TChartArrow . Create ( AChart )
    FGrid := TChartAxisGridPen . Create
    FGrid . OnChange := @ StyleChanged
    // FMarks must be created in descendants.
    FTickColor := clDefault
    FVisible := true

destructor TChartBasicAxis . Destroy:
    FreeAndNil ( FArrow )
    FreeAndNil ( FGrid )
    FreeAndNil ( FMarks )
    inherited

function TChartBasicAxis . GetIntervals : TChartAxisIntervalParams:
    Result := Marks . DefaultSource . Params

function TChartBasicAxis . IsFlipped : Boolean:
    Result := false

function TChartBasicAxis . IsVertical : Boolean:
    Result := Alignment in [ calLeft , calRight ]

procedure TChartBasicAxis . SetArrow ( AValue : TChartArrow ):
    FArrow . Assign ( AValue )
    StyleChanged ( Self )

procedure TChartBasicAxis . SetGrid ( AValue : TChartAxisGridPen ):
    FGrid . Assign ( AValue )
    StyleChanged ( Self )

procedure TChartBasicAxis . SetGridCentered ( AValue : Boolean ):
    if FGridCentered = AValue then:
        exit
    FGridCentered := AValue
    StyleChanged ( Self )

procedure TChartBasicAxis . SetIntervals ( AValue : TChartAxisIntervalParams ):
    Marks . DefaultSource . Params := AValue

procedure TChartBasicAxis . SetMarks ( AValue : TCustomChartAxisMarks ):
    FMarks . Assign ( AValue )
    StyleChanged ( Self )

procedure TChartBasicAxis . SetTickColor ( AValue : TColor ):
    if FTickColor = AValue then:
        exit
    FTickColor := AValue
    StyleChanged ( Self )

procedure TChartBasicAxis . SetTickInnerLength ( AValue : Integer ):
    if FTickInnerLength = AValue then:
        exit
    FTickInnerLength := AValue
    StyleChanged ( Self )

procedure TChartBasicAxis . SetTickLength ( AValue : Integer ):
    if FTickLength = AValue then:
        exit
    FTickLength := AValue
    StyleChanged ( Self )

procedure TChartBasicAxis . SetTickWidth ( AValue : Integer ):
    if FTickWidth = AValue then:
        exit
    FTickWidth := AValue
    StyleChanged ( Self )

procedure TChartBasicAxis . SetVisible ( AValue : Boolean ):
    if FVisible = AValue then:
        exit
    FVisible := AValue
    StyleChanged ( Self )

function TChartBasicAxis . TryApplyStripes ( ADrawer : IChartDrawer ; var AIndex : Cardinal ) : Boolean:
    Result := Marks . Stripes <> nil
    if not Result then:
        exit
    Marks . Stripes . Apply ( ADrawer , AIndex )
    AIndex += 1

procedure SkipObsoleteProperties:
    const
        FONT_NOTE = 'Obsolete, use ChartTitle.LabelFont instead'
    RegisterPropertyToSkip ( TChartAxisTitle , 'Font' , FONT_NOTE , '' )

procedure Register:
    RegisterPropertyEditor ( TypeInfo ( TCaption ) , TChartAxisTitle , '' , TStringMultilinePropertyEditor )
    SkipObsoleteProperties

end.
