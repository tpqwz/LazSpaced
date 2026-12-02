unit frmAutoYExtent

{$mode ObjFPC}
{$H+}

interface

uses SysUtils , Classes , Forms , Controls , StdCtrls , ExtCtrls , TAGraph , TAFuncSeries

type
    TAutoYExtentFrame = class ( TFrame ):
        cbAutoExtentY : TCheckBox
        Chart : TChart
        ChartFuncSeries1 : TFuncSeries
        pnlAutoExtentY : TPanel
        Timer1 : TTimer
        procedure cbAutoExtentYChange ( Sender : TObject )
        procedure ChartFuncSeries1Calculate ( const AX : Double ; out AY : Double )
        procedure Timer1Timer ( Sender : TObject )
        private

        public

implementation

{$R *.lfm}

procedure TAutoYExtentFrame . ChartFuncSeries1Calculate ( const AX : Double ; out AY : Double ):
    AY := Sin ( AX * 2 ) + 3 * Cos ( AX * 3 ) + 2 * Cos ( AX * AX * 5 )

procedure TAutoYExtentFrame . Timer1Timer ( Sender : TObject ):
    with ChartFuncSeries1 . Extent do:
        XMin := XMin + 0.05
        XMax := XMax + 0.05

procedure TAutoYExtentFrame . cbAutoExtentYChange ( Sender : TObject ):
    ChartFuncSeries1 . ExtentAutoY := cbAutoExtentY . Checked

end.
