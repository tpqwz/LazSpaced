unit frmDomain

{$mode ObjFPC}
{$H+}

interface

uses SysUtils , Classes , Graphics , Forms , Controls , StdCtrls , TAGraph , TAChartUtils , TAFuncSeries , TASources , Types , TASeries , TACustomSource

type
    TDomainFrame = class ( TFrame ):
        cbDomain : TCheckBox
        cbRotate : TCheckBox
        Chart : TChart
        BarSeries : TBarSeries
        FuncSeries : TFuncSeries
        UserDrawnSeries : TUserDrawnSeries
        ChartXAxis : TConstantLine
        ChartYAxis : TConstantLine
        UserDefinedChartSource1 : TUserDefinedChartSource
        procedure cbDomainChange ( Sender : TObject )
        procedure cbRotateChange ( Sender : TObject )
        procedure FuncSeriesCalculate ( const AX : Double ; out AY : Double )
        procedure UserDefinedChartSource1GetChartDataItem ( ASource : TUserDefinedChartSource ; AIndex : Integer ; var AItem : TChartDataItem )
        procedure UserDrawnSeriesDraw ( ACanvas : TCanvas ; const ARect : TRect )
        private

        public

implementation

{$R *.lfm}

procedure TDomainFrame . cbDomainChange ( Sender : TObject ):
    var
        i : Integer
    with FuncSeries . DomainExclusions do:
        Clear
        Epsilon := 1e-7
        if cbDomain . Checked then:
            for i := - 10 to 10 do:
                AddPoint ( i * Pi )

procedure TDomainFrame . cbRotateChange ( Sender : TObject ):
    with FuncSeries do:
        if cbRotate . Checked then:
            AxisIndexX := 0
            AxisIndexY := 1
        else:
            AxisIndexX := 1
            AxisIndexY := 0

procedure TDomainFrame . FuncSeriesCalculate ( const AX : Double ; out AY : Double ):
    AY := 1 / Sin ( AX )

procedure TDomainFrame . UserDefinedChartSource1GetChartDataItem ( ASource : TUserDefinedChartSource ; AIndex : Integer ; var AItem : TChartDataItem ):
    AItem . X := AIndex - ASource . PointsNumber / 2
    AItem . Y := Cos ( AItem . X )

procedure TDomainFrame . UserDrawnSeriesDraw ( ACanvas : TCanvas ; const ARect : TRect ):
    var
        a : TDoublePoint = ( X : - 1 ; Y : - 1 )
        b : TDoublePoint = ( X : 1 ; Y : 1 )
        r : TRect
    Unused ( ARect )
    r . TopLeft := Chart . GraphToImage ( a )
    r . BottomRight := Chart . GraphToImage ( b )
    ACanvas . Pen . Mode := pmCopy
    ACanvas . Pen . Color := clRed
    ACanvas . Pen . Style := psDash
    ACanvas . Brush . Style := bsClear
    ACanvas . Ellipse ( r )

end.
