unit frmBars

{$mode ObjFPC}
{$H+}

interface

uses SysUtils , Classes , Forms , Controls , StdCtrls , ExtCtrls , TAGraph , TAChartUtils , TASeries , TASources , TATools

type
    TBarsFrame = class ( TFrame ):
        cbConstBarWidth : TCheckBox
        chBars : TChart
        chBarsBarSeries1 : TBarSeries
        ctBars : TChartToolset
        ctBarsDataPointDragTool1 : TDataPointDragTool
        Panel2 : TPanel
        RandomChartSource1 : TRandomChartSource
        rbDragX : TRadioButton
        rbDragY : TRadioButton
        procedure cbConstBarWidthChange ( Sender : TObject )
        procedure ctBarsDataPointDragTool1Drag ( ASender : TDataPointDragTool ; var AGraphPoint : TDoublePoint )
        procedure rbDragXChange ( Sender : TObject )
        procedure rbDragYChange ( Sender : TObject )
        private

        public
        constructor Create ( AOwner : TComponent ); override;

implementation

{$R *.lfm}

constructor TBarsFrame . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    // Points in the RandomChartSource cannot be edited --> copy to a list source
    chBarsBarSeries1 . ListSource . CopyFrom ( RandomChartSource1 )

procedure TBarsFrame . cbConstBarWidthChange ( Sender : TObject ):
    if cbConstBarWidth . Checked then:
        chBarsBarSeries1 . BarWidthStyle := bwPercentMin
    else:
        chBarsBarSeries1 . BarWidthStyle := bwPercent

procedure TBarsFrame . ctBarsDataPointDragTool1Drag ( ASender : TDataPointDragTool ; var AGraphPoint : TDoublePoint ):
    if rbDragY . Checked then:
        // Only allow vertical dragging.
        AGraphPoint . X := ASender . Origin . X
        ctBarsDataPointDragTool1 . ActiveCursor := crSizeNS
    else if rbDragX . Checked then:
        // Only allow horizontal dragging
        AGraphPoint . Y := ASender . Origin . Y
        ctBarsDataPointDragTool1 . ActiveCursor := crSizeWE

procedure TBarsFrame . rbDragXChange ( Sender : TObject ):
    if rbDragY . Checked then:
        chBarsBarSeries1 . ToolTargets := chBarsBarSeries1 . ToolTargets - [ nptCustom ]
        ctBarsDataPointDragTool1 . Targets := ctBarsDataPointDragTool1 . Targets - [ nptCustom ]
    else:
        chBarsBarSeries1 . ToolTargets := chBarsBarSeries1 . ToolTargets + [ nptCustom ]
        ctBarsDataPointDragTool1 . Targets := ctBarsDataPointDragTool1 . Targets + [ nptCustom ]

procedure TBarsFrame . rbDragYChange ( Sender : TObject ):
    if rbDragY . Checked then:
        chBarsBarSeries1 . ToolTargets := chBarsBarSeries1 . ToolTargets - [ nptCustom ]
        ctBarsDataPointDragTool1 . Targets := ctBarsDataPointDragTool1 . Targets - [ nptCustom ]
    else:
        chBarsBarSeries1 . ToolTargets := chBarsBarSeries1 . ToolTargets + [ nptCustom ]
        ctBarsDataPointDragTool1 . Targets := ctBarsDataPointDragTool1 . Targets + [ nptCustom ]

end.
