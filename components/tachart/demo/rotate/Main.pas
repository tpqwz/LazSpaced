unit Main

{$mode objfpc}
{$H+}

interface

uses Classes , ExtCtrls , StdCtrls , SysUtils , FileUtil , LResources , Forms , Controls , Graphics , Dialogs , TAGraph , TASeries , TASources

type

    { TForm1 }

    TForm1 = class ( TForm ):
        Bevel1 : TBevel
        cbRotateBar : TCheckBox
        cbNegative : TCheckBox
        cbRotateArea : TCheckBox
        Chart1 : TChart
        Chart1AreaSeries1 : TAreaSeries
        Chart1BarSeries1 : TBarSeries
        Chart1LineSeries1 : TLineSeries
        cbRotateLine : TCheckBox
        cbMarkPositions : TComboBox
        lblMarkPositions : TLabel
        Panel1 : TPanel
        RandomChartSource1 : TRandomChartSource
        procedure cbMarkPositionsChange ( Sender : TObject )
        procedure cbNegativeChange ( Sender : TObject )
        procedure cbRotateAreaChange ( Sender : TObject )
        procedure cbRotateBarChange ( Sender : TObject )
        procedure cbRotateLineChange ( Sender : TObject )

var
    Form1 : TForm1

implementation

{$R *.lfm}

uses TACustomSeries

procedure Rotate ( ASeries : TBasicPointSeries ):
    var
        t : Integer
    with ASeries do:
        t := AxisIndexX
        AxisIndexX := AxisIndexY
        AxisIndexY := t

{ TForm1 }

procedure TForm1 . cbMarkPositionsChange ( Sender : TObject ):
    Chart1LineSeries1 . MarkPositions := TLinearMarkPositions ( cbMarkPositions . ItemIndex )

procedure TForm1 . cbNegativeChange ( Sender : TObject ):
    RandomChartSource1 . YMin := - RandomChartSource1 . YMin

procedure TForm1 . cbRotateAreaChange ( Sender : TObject ):
    Rotate ( Chart1AreaSeries1 )

procedure TForm1 . cbRotateBarChange ( Sender : TObject ):
    Rotate ( Chart1BarSeries1 )

procedure TForm1 . cbRotateLineChange ( Sender : TObject ):
    Rotate ( Chart1LineSeries1 )

end.
