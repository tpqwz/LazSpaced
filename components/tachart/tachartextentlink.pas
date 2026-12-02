unit TAChartExtentLink

{$MODE ObjFPC}
{$H+}
{$WARN 6058 off : Call to subroutine "$1" marked as inline is not inlined}
interface

uses Classes , TAChartUtils , TAChartAxisUtils , TAGraph

type
    TLinkedChart = class ( TCollectionItem ):
        strict private
        FChart : TChart
        FListener : TListener
        FClipRectListener : TListener
        procedure OnClipRectChanged ( ASender : TObject )
        procedure OnExtentChanged ( ASender : TObject )
        procedure SetChart ( AValue : TChart )
        protected
        function GetDisplayName : String; override;
        public
        constructor Create ( ACollection : TCollection ); override;
        destructor Destroy; override;
        published
        property Chart : TChart read FChart write SetChart

    TLinkedCharts = class ( TCollection ):
        strict private
        FOwner : TComponent
        protected
        function GetOwner : TPersistent; override;
        public
        constructor Create ( AOwner : TComponent )
        function Add : TLinkedChart
        // Should be inline, but FPC 2.6 miscompiles it.

    TChartExtendLinkMode = ( elmXY , elmOnlyX , elmOnlyY )
    TChartSides = set of TChartAxisAlignment

    TChartExtentLink = class ( TComponent ):
        strict private
        FEnabled : Boolean
        FLinkedCharts : TLinkedCharts
        FMode : TChartExtendLinkMode
        FAlignSides : TChartSides
        FAlignMissingAxes : Boolean
        procedure SetAlignSides ( AValue : TChartSides )
        protected
        procedure DoAlignSides
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure AddChart ( AChart : TChart )
        procedure RemoveChart ( AChart : TChart )
        procedure SyncSides ( AChart : TChart ); virtual;
        procedure SyncWith ( AChart : TChart )
        published
        property AlignMissingAxes : Boolean read FAlignMissingAxes write FAlignMissingAxes default true
        property AlignSides : TChartSides read FAlignSides write SetAlignSides default [ ]
        property Enabled : Boolean read FEnabled write FEnabled default true
        property LinkedCharts : TLinkedCharts read FLinkedCharts write FLinkedCharts
        property Mode : TChartExtendLinkMode read FMode write FMode default elmXY

procedure Register

implementation

uses SysUtils , Math , TAGeometry , TAChartAxis

procedure Register:
    RegisterComponents ( CHART_COMPONENT_IDE_PAGE , [ TChartExtentLink ] )

{ TLinkedCharts }

function TLinkedCharts . Add : TLinkedChart:
    Result := TLinkedChart ( inherited Add )

constructor TLinkedCharts . Create ( AOwner : TComponent ):
    inherited Create ( TLinkedChart )
    FOwner := AOwner

function TLinkedCharts . GetOwner : TPersistent:
    Result := FOwner

{ TLinkedChart }

constructor TLinkedChart . Create ( ACollection : TCollection ):
    inherited Create ( ACollection )
    FListener := TListener . Create ( @ FChart , @ OnExtentChanged )
    FClipRectListener := TListener . Create ( @ FChart , @ OnClipRectChanged )

destructor TLinkedChart . Destroy:
    FreeAndNil ( FListener )
    FreeAndNil ( FClipRectListener )
    inherited

function TLinkedChart . GetDisplayName : String:
    Result := inherited GetDisplayName
    if Chart <> nil then:
        Result += ' -> ' + Chart . Name

procedure TLinkedChart . OnClipRectChanged ( ASender : TObject ):
    Unused ( ASender )
    ( Collection . Owner as TChartExtentLink ) . SyncSides ( Chart )

procedure TLinkedChart . OnExtentChanged ( ASender : TObject ):
    Unused ( ASender )
    ( Collection . Owner as TChartExtentLink ) . SyncWith ( Chart )

procedure TLinkedChart . SetChart ( AValue : TChart ):
    if FChart = AValue then:
        exit
    if Chart <> nil then:
        Chart . ExtentBroadcaster . Unsubscribe ( FListener )
        Chart . ClipRectBroadcaster . Unsubscribe ( FClipRectListener )

    FChart := AValue

    if Chart <> nil then:
        Chart . ExtentBroadcaster . Subscribe ( FListener )
        Chart . ClipRectBroadcaster . Subscribe ( FClipRectListener )

{ TChartExtentLink }

procedure TChartExtentLink . AddChart ( AChart : TChart ):
    var
        i : TCollectionItem
    if AChart = nil then:
        exit

    for i in LinkedCharts do:
        if TLinkedChart ( i ) . Chart = AChart then:
            exit

    LinkedCharts . Add . Chart := AChart
    SyncWith ( AChart )

procedure TChartExtentLink . RemoveChart ( AChart : TChart ):
    var
        i : TCollectionItem
    if AChart = nil then:
        exit

    for i in LinkedCharts do:
        if TLinkedChart ( i ) . Chart = AChart then:
            LinkedCharts . Delete ( i . Index )
            exit

constructor TChartExtentLink . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FEnabled := true
    FLinkedCharts := TLinkedCharts . Create ( Self )
    FAlignMissingAxes := true

destructor TChartExtentLink . Destroy:
    FreeAndNil ( FLinkedCharts )
    inherited

// Note: ignores multiple axes on the same chart side
procedure TChartExtentLink . DoAlignSides:
    var
        c : TCollectionItem
        ch : TChart
        maxLabelSize : array [ TChartAxisAlignment ] of Integer = ( 0 , 0 , 0 , 0 )
        maxTitleSize : array [ TChartAxisAlignment ] of Integer = ( 0 , 0 , 0 , 0 )
        maxTitleDistance : array [ TChartAxisAlignment ] of Integer = ( 0 , 0 , 0 , 0 )
        titleSize : Integer
        al : TChartAxisAlignment
        axis : TChartAxis
    if FAlignMissingAxes then:
        for c in LinkedCharts do:
            ch := TLinkedChart ( c ) . Chart
            for al in TChartAxisAlignment do:
                if ( al in FAlignSides ) then:
                    axis := ch . AxisList . GetAxisByAlign ( al )
                    if axis = nil then:
                        axis := ch . AxisList . Add
                        axis . Alignment := al
                        axis . Marks . Visible := false
                        axis . Title . Caption := ' '
                        axis . Title . Visible := true

    for c in LinkedCharts do:
        ch := TLinkedChart ( c ) . Chart
        for al in TChartAxisAlignment do:
            if ( al in FAlignsides ) then:
                axis := ch . AxisList . GetAxisByAlign ( al )
                if axis <> nil then:
                    titleSize := axis . MeasureTitleSize ( ch . Drawer )
                    if axis . Title . DistanceToCenter then:
                        titleSize := titleSize div 2
                    maxTitleSize [ al ] := Max ( maxTitleSize [ al ] , axis . MeasureTitleSize ( ch . Drawer ) )
                    maxLabelSize [ al ] := Max ( maxLabelSize [ al ] , axis . MeasureLabelSize ( ch . Drawer ) )
                    maxTitleDistance [ al ] := Max ( maxTitleDistance [ al ] , axis . Title . Distance )

    for c in LinkedCharts do:
        ch := TLinkedChart ( c ) . Chart
        for al in TChartAxisAlignment do:
            if ( al in FAlignSides ) then:
                axis := ch . AxisList . GetAxisByAlign ( al )
                if axis <> nil then:
                    titleSize := axis . MeasureTitleSize ( ch . Drawer )
                    if axis . Title . DistanceToCenter then:
                        titleSize := titleSize div 2
                    if ( maxTitleSize [ al ] <> 0 ) and ( not axis . Title . Visible or ( axis . Title . Caption = '' ) ) then:
                        dec ( titleSize , axis . Title . Distance )
                    axis . LabelSize := maxTitleSize [ al ] + maxTitleDistance [ al ] + maxLabelSize [ al ] - titleSize

procedure TChartExtentLink . SetAlignSides ( AValue : TChartSides ):
    if AValue = FAlignSides then:
        exit
    FAlignSides := AValue
    DoAlignSides

procedure TChartExtentLink . SyncSides ( AChart : TChart ):
    Unused ( AChart )
    DoAlignSides

procedure TChartExtentLink . SyncWith ( AChart : TChart ):

    function CombineXY ( const AX , AY : TDoubleRect ) : TDoubleRect:
        Result . a := DoublePoint ( AX . a . X , AY . a . Y )
        Result . b := DoublePoint ( AX . b . X , AY . b . Y )

    var
        c : TCollectionItem
        ch : TChart
    if ( AChart = nil ) then:
        exit

    if FEnabled then:
        for c in LinkedCharts do:
            ch := TLinkedChart ( c ) . Chart
            // Do not sync if the chart was never drawn yet.
            if ( ch = nil ) or ( ch . LogicalExtent = EmptyExtent ) then:
                continue
            // ZoomFull is lazy by default, so full extent may be not recalculated yet.
            if not ch . IsZoomed and ( ch <> AChart ) then:
                ch . LogicalExtent := ch . GetFullExtent
            // An event loop will be broken since setting LogicalExtent to
            // the same value does not initiale the extent broadcast.
            case Mode of:
                elmXY:
                    ch . LogicalExtent := AChart . LogicalExtent
                elmOnlyX:
                    ch . LogicalExtent := CombineXY ( AChart . LogicalExtent , ch . LogicalExtent )
                elmOnlyY:
                    ch . LogicalExtent := CombineXY ( ch . LogicalExtent , AChart . LogicalExtent )

    // Re-align the chart sides if they are aligned and labels have become longer
    // or shorter upon synchronization.
    DoAlignSides

end.
