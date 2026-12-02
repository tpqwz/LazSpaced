unit unit1

{$mode objfpc}
{$H+}

interface

uses SysUtils , Forms , Graphics , ExtCtrls , TAGraph , TASeries , TATools , Buttons , StdCtrls , Spin , Classes

type
    { TForm1 }

    TForm1 = class ( TForm ):
        Bevel1 : TBevel
        btnClearArea : TButton
        btnClearBar : TButton
        btnClearLine : TButton
        btnClearAll : TButton
        btnClearPie : TButton
        btnAddBar : TButton
        btnAddPie : TButton
        btnAddLine : TButton
        btnAddArea : TButton
        cbShowAxisTitles : TCheckBox
        Chart1 : TChart
        cbBottomAxis : TCheckBox
        cbLeftAxis : TCheckBox
        cbTitle : TCheckBox
        cbFooter : TCheckBox
        cbInverted : TCheckBox
        cbLegend : TCheckBox
        cbShowGridCheckBox : TCheckBox
        Chart1LineHor : TConstantLine
        Chart1LineVert : TConstantLine
        cbMarkStyle : TComboBox
        ChartToolset1 : TChartToolset
        DataPointCrosshairTool : TDataPointCrosshairTool
        cbCrosshairTool : TComboBox
        lblCrossHairTool : TLabel
        lblAddCount : TLabel
        lblAdd : TLabel
        lblMarkStyle : TLabel
        lblClear : TLabel
        Panel1 : TPanel
        edAddCount : TSpinEdit
        procedure btnClearAllClick ( Sender : TObject )
        procedure btnClearAreaClick ( Sender : TObject )
        procedure btnClearBarClick ( Sender : TObject )
        procedure btnClearLineClick ( Sender : TObject )
        procedure btnClearPieClick ( Sender : TObject )
        procedure cbCrosshairToolChange ( Sender : TObject )
        procedure cbInvertedChange ( Sender : TObject )
        procedure btnAddAreaClick ( Sender : TObject )
        procedure btnAddBarClick ( Sender : TObject )
        procedure btnAddLineClick ( Sender : TObject )
        procedure btnAddPieClick ( Sender : TObject )
        procedure cbBottomAxisChange ( Sender : TObject )
        procedure cbLeftAxisChange ( Sender : TObject )
        procedure cbShowAxisTitlesChange ( Sender : TObject )
        procedure cbTitleChange ( Sender : TObject )
        procedure cbFooterChange ( Sender : TObject )
        procedure cbLegendChange ( Sender : TObject )
        procedure cbShowGridCheckBoxChange ( Sender : TObject )
        private
        FArea : TAreaSeries
        FBar : TBarSeries
        FLine : TLineSeries
        FPie : TPieSeries
        x , y , x1 , y1 , x3 , y3 : Double
        procedure InitBar
        procedure InitLine
        procedure InitPie
        procedure InitArea
        procedure BringToFront ( ASeries : TBasicChartSeries )
        procedure UpdateAffectedSeries

var
    Form1 : TForm1

implementation

{$R *.lfm}

uses GraphUtil , TAChartUtils , TATextElements , TATypes

{ TForm1 }

procedure TForm1 . BringToFront ( ASeries : TBasicChartSeries ):
    var
        s : TBasicChartSeries
    for s in Chart1 . Series do:
        s . ZPosition := Ord ( s = ASeries )

procedure TForm1 . btnAddAreaClick ( Sender : TObject ):
    var
        i : integer
    if FArea = nil then:
        InitArea
    BringToFront ( FArea )
    FArea . Marks . Style := TSeriesMarksStyle ( cbMarkStyle . ItemIndex )
    for i := 1 to edAddCount . Value do:
        X3 := X3 + 1
        if random ( 2 ) >= 0.7 then:
            Y3 := Y3 + random ( 5 )
        else if random ( 2 ) >= 0.7 then:
            Y3 := 0
        else:
            Y3 := Y3 - random ( 5 )
        FArea . AddXY ( x3 , y3 , Format ( 'Area%d' , [ i ] ) )

procedure TForm1 . btnAddBarClick ( Sender : TObject ):
    var
        i : integer
    if FBar = nil then:
        InitBar
    BringToFront ( FBar )
    FBar . Marks . Style := TSeriesMarksStyle ( cbMarkStyle . ItemIndex )
    for i := 1 to edAddCount . Value do:
        FBar . AddXY ( x , y , Format ( 'Bar%d' , [ i ] ) )
        X := X + 1
        if random ( 2 ) >= 0.7 then:
            Y := Y + random ( 5 )
        else if random ( 2 ) >= 0.7 then:
            Y := 0
        else:
            Y := Y - random ( 5 )

procedure TForm1 . btnAddLineClick ( Sender : TObject ):
    var
        i : integer
    if FLine = nil then:
        InitLine
    BringToFront ( FLine )
    FLine . Marks . Style := TSeriesMarksStyle ( cbMarkStyle . ItemIndex )
    for i := 1 to edAddCount . Value do:
        FLine . AddXY ( x1 , y1 , Format ( 'Line%d' , [ i ] ) )
        X1 := X1 + 1.5
        if random ( 2 ) >= 0.5 then:
            Y1 := Y1 + random ( 10 )
        else:
            Y1 := Y1 - random ( 5 )

procedure TForm1 . btnAddPieClick ( Sender : TObject ):
    var
        i : integer
    if FPie = nil then:
        InitPie
    BringToFront ( FPie )
    FPie . Marks . Style := TSeriesMarksStyle ( cbMarkStyle . ItemIndex )
    for i := 1 to edAddCount . Value do:
        FPie . AddPie ( 3.4234235235 , 'sde21312' , clTAColor )
        FPie . AddPie ( 0.2323 , 'adassssssdddddd' , clTAColor )
        FPie . AddPie ( 30 , 'filipe romao' , clTAColor )
        FPie . AddPie ( 40 , '234eds sa' , clTAColor )

procedure TForm1 . btnClearAllClick ( Sender : TObject ):
    Chart1 . ClearSeries
    FArea := nil
    FBar := nil
    FLine := nil
    FPie := nil
    UpdateAffectedSeries

procedure TForm1 . btnClearAreaClick ( Sender : TObject ):
    FreeAndNil ( FArea )
    UpdateAffectedSeries

procedure TForm1 . btnClearBarClick ( Sender : TObject ):
    FreeAndNil ( FBar )
    UpdateAffectedSeries

procedure TForm1 . btnClearLineClick ( Sender : TObject ):
    FreeAndNil ( FLine )
    UpdateAffectedSeries

procedure TForm1 . btnClearPieClick ( Sender : TObject ):
    FreeAndNil ( FPie )
    UpdateAffectedSeries

procedure TForm1 . cbCrosshairToolChange ( Sender : TObject ):
    case cbCrosshairTool . ItemIndex of:
        1:
            DatapointCrosshairTool . Shape := ccsVertical
            DatapointCrosshairTool . DistanceMode := cdmOnlyX
        2:
            DatapointCrosshairTool . Shape := ccsHorizontal
            DatapointCrosshairTool . DistanceMode := cdmOnlyY
        3:
            DatapointCrosshairTool . Shape := ccsCross
            DatapointCrosshairTool . DistanceMode := cdmXY
    DataPointCrosshairTool . Enabled := CbCrosshairTool . ItemIndex > 0
    Chart1 . Invalidate
    // Remove residues of previous crosshair shape

procedure TForm1 . cbBottomAxisChange ( Sender : TObject ):
    Chart1 . BottomAxis . Visible := cbBottomAxis . Checked

procedure TForm1 . cbFooterChange ( Sender : TObject ):
    Chart1 . Foot . Visible := cbFooter . Checked

procedure TForm1 . cbInvertedChange ( Sender : TObject ):
    Chart1 . BottomAxis . Inverted := cbInverted . Checked
    Chart1 . LeftAxis . Inverted := cbInverted . Checked

procedure TForm1 . cbLegendChange ( Sender : TObject ):
    Chart1 . Legend . Visible := cbLegend . Checked

procedure TForm1 . cbShowAxisTitlesChange ( Sender : TObject ):
    with Chart1 . BottomAxis . Title do:
        if cbShowAxisTitles . Checked then:
            Caption := 'X axis'
        else:
            Caption := ''
    with Chart1 . LeftAxis . Title do:
        if cbShowAxisTitles . Checked then:
            Caption := 'Y axis'
        else:
            Caption := ''

procedure TForm1 . cbShowGridCheckBoxChange ( Sender : TObject ):
    Chart1 . LeftAxis . Grid . Visible := cbShowGridCheckBox . Checked
    Chart1 . BottomAxis . Grid . Visible := cbShowGridCheckBox . Checked

procedure TForm1 . cbLeftAxisChange ( Sender : TObject ):
    Chart1 . LeftAxis . Visible := cbLeftAxis . Checked

procedure TForm1 . cbTitleChange ( Sender : TObject ):
    Chart1 . Title . Visible := cbTitle . Checked

procedure TForm1 . InitArea:
    FArea := TAreaSeries . Create ( Chart1 )
    FArea . SeriesColor := clFuchsia
    FArea . Title := 'area'
    FArea . Marks . LabelBrush . Color := GetHighlightColor ( FArea . SeriesColor , 100 )
    Chart1 . AddSeries ( FArea )
    UpdateAffectedSeries

procedure TForm1 . InitBar:
    FBar := TBarSeries . Create ( Chart1 )
    FBar . Title := 'bars'
    FBar . BarBrush . Color := clGreen
    FBar . Marks . LabelBrush . Color := GetHighlightColor ( FBar . BarBrush . Color , 100 )
    Chart1 . AddSeries ( FBar )
    UpdateAffectedSeries

procedure TForm1 . InitLine:
    FLine := TLineSeries . Create ( Chart1 )
    FLine . ShowLines := true
    FLine . ShowPoints := true
    FLine . Pointer . Style := psRectangle
    FLine . Pointer . Brush . Color := clRed
    FLine . Title := 'line'
    FLine . SeriesColor := clRed
    FLine . Marks . LabelBrush . Color := GetHighlightColor ( FLine . SeriesColor , 100 )
    Chart1 . AddSeries ( FLine )
    UpdateAffectedSeries

procedure TForm1 . InitPie:
    FPie := TPieSeries . Create ( Chart1 )
    FPie . Title := 'pie'
    FPie . Marks . LabelBrush . Color := $80FFFF
    FPie . Marks . LinkPen . Width := 2
    FPie . Marks . OverlapPolicy := opHideNeighbour
    Chart1 . AddSeries ( FPie )
    UpdateAffectedSeries

// The chart contains two constant lines which should not interact with the
// DatapointCrosshairTool - we use the Affectedseries property to exclude them.
procedure TForm1 . UpdateAffectedSeries:
    var
        s : String
        i : Integer
    if Chart1 . SeriesCount < 2 then:
        exit
    s := '2'
    for i := 3 to Chart1 . SeriesCount - 1 do:
        s := s + ',' + IntToStr ( i )
    DatapointCrossHairTool . AffectedSeries := s

end.
