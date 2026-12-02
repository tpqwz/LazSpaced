unit frmLogarithm

{$mode ObjFPC}
{$H+}

interface

uses SysUtils , Classes , Math , Forms , Controls , StdCtrls , ExtCtrls , Spin , TAGraph , TAStyles , TASeries , TAFuncSeries , TATransformations

type
    TLogarithmFrame = class ( TFrame ):
        catLog : TChartAxisTransformations
        cbLog : TCheckBox
        cfsLog : TFuncSeries
        ChartAxisTransformations1LinearAxisTransform2 : TLinearAxisTransform
        ChartAxisTransformations1LogarithmAxisTransform1 : TLogarithmAxisTransform
        Chart : TChart
        clsLogPoints : TLineSeries
        csStripes : TChartStyles
        lblTolerance : TLabel
        pnlLogControls : TPanel
        seTolerance : TSpinEdit
        procedure cbLogChange ( Sender : TObject )
        procedure cfsLogCalculate ( const AX : Double ; out AY : Double )
        procedure seToleranceChange ( Sender : TObject )
        private

        public
        constructor Create ( AOwner : TComponent ); override;

implementation

{$R *.lfm}

function MyFunc ( AX : Double ) : Double:
    Result := Power ( 10 , AX ) + 3

constructor TLogarithmFrame . Create ( AOwner : TComponent ):
    var
        i : Integer
        x : Double
    inherited Create ( AOwner )

    for i := 0 to 50 do:
        with cfsLog . Extent do:
            x := i / 50 * ( XMax - XMin ) + XMin
        clsLogPoints . AddXY ( x + Random - 0.5 , MyFunc ( x ) + Random - 0.5 )
    seTolerance . Value := Chart . LeftAxis . Intervals . Tolerance

procedure TLogarithmFrame . cbLogChange ( Sender : TObject ):
    ChartAxisTransformations1LogarithmAxisTransform1 . Enabled := cbLog . Checked

procedure TLogarithmFrame . cfsLogCalculate ( const AX : Double ; out AY : Double ):
    AY := MyFunc ( AX )

procedure TLogarithmFrame . seToleranceChange ( Sender : TObject ):
    Chart . LeftAxis . Intervals . Tolerance := seTolerance . Value

end.
