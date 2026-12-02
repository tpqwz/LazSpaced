unit main

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , StdCtrls , ExtCtrls , Spin , TAGraph , TASeries , TANavigation , TAChartLiveView

type

    { TMainForm }

    TMainForm = class ( TForm ):
        btnAddDataPoint : TButton
        Chart1 : TChart
        Chart1LineSeries1 : TLineSeries
        ChartLiveView1 : TChartLiveView
        ChartNavScrollBar1 : TChartNavScrollBar
        cbLiveMode : TCheckBox
        cbFixedExtent : TCheckBox
        cbExtentY : TComboBox
        lblExtentY : TLabel
        seViewportSize : TFloatSpinEdit
        lblViewportSize : TLabel
        Panel1 : TPanel
        procedure btnAddDataPointClick ( Sender : TObject )
        procedure cbLiveModeChange ( Sender : TObject )
        procedure cbFixedExtentChange ( Sender : TObject )
        procedure cbExtentYChange ( Sender : TObject )
        procedure seViewportSizeChange ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        private

        public

var
    MainForm : TMainForm

implementation

{$R *.lfm}

uses Math , TAChartUtils

{ TMainForm }

procedure TMainForm . btnAddDataPointClick ( Sender : TObject ):
    const
        TWO_PI = 2.0 * pi
    var
        x , y : Double
    x := Chart1LineSeries1 . Count
    y := sin ( x * TWO_PI / 10 ) + randg ( 0 , 0.1 )
    Chart1Lineseries1 . AddXY ( x , y )

procedure TMainForm . cbFixedExtentChange ( Sender : TObject ):
    Chart1 . Extent . YMin := - 1.5
    Chart1 . Extent . YMax := 1.5
    Chart1 . Extent . UseYMin := cbFixedExtent . Checked
    Chart1 . Extent . UseYMax := cbFixedExtent . Checked

procedure TMainForm . cbLiveModeChange ( Sender : TObject ):
    ChartLiveView1 . Active := cbLiveMode . Checked
    seViewportSize . Visible := cbLiveMode . Checked
    lblViewportSize . Visible := cbLiveMode . Checked
    cbExtentY . Visible := cbLiveMode . Checked
    lblExtentY . Visible := cbLiveMode . Checked

procedure TMainForm . cbExtentYChange ( Sender : TObject ):
    ChartLiveView1 . ExtentY := TChartLiveViewExtentY ( cbExtentY . ItemIndex )

procedure TMainForm . FormCreate ( Sender : TObject ):
    // Add three data points to start with
    btnAddDataPointClick ( nil )
    btnAddDataPointClick ( nil )
    btnAddDataPointClick ( nil )

    // Initialize live view controls
    cbLiveMode . Checked := ChartLiveView1 . Active
    seViewportSize . Value := ChartLiveView1 . ViewportSize
    cbExtentY . ItemIndex := ord ( ChartLiveView1 . ExtentY )

procedure TMainForm . seViewportSizeChange ( Sender : TObject ):
    ChartLiveView1 . ViewportSize := seViewportSize . Value

end.
