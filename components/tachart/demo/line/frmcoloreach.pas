unit frmColorEach

{$mode ObjFPC}
{$H+}

interface

uses Classes , SysUtils , Forms , Graphics , Controls , StdCtrls , ExtCtrls , TAGraph , TAChartUtils , TASeries

type
    TColorEachDatapointFrame = class ( TFrame ):
        cmbColorEach : TComboBox
        cmbColorEachLineType : TComboBox
        cbColorEachRotated : TCheckBox
        Chart : TChart
        LineSeries : TLineSeries
        pnlColorEach : TPanel
        procedure cmbColorEachChange ( Sender : TObject )
        procedure cmbColorEachLineTypeChange ( Sender : TObject )
        procedure cbColorEachRotatedChange ( Sender : TObject )
        private

        public
        constructor Create ( AOwner : TComponent ); override;

implementation

{$R *.lfm}

constructor TColorEachDatapointFrame . Create ( AOwner : TComponent ):
    var
        i : Integer
        x , y : Double
        clr : TColor
    inherited Create ( AOwner )

    // Populate series for the "ColorEach" demo
    for i := 0 to 20 do:
        x := i / 2
        y := sin ( x )
        clr := InterpolateRGB ( clRed , clYellow , ( y + 1 ) / 2 )
        LineSeries . AddXY ( x , y , '' , clr )
    cmbColorEach . ItemIndex := ord ( LineSeries . ColorEach )

procedure TColorEachDatapointFrame . cbColorEachRotatedChange ( Sender : TObject ):
    LineSeries . AxisIndexY := Ord ( cbColorEachRotated . Checked )
    LineSeries . AxisIndexX := 1 - LineSeries . AxisIndexY

procedure TColorEachDatapointFrame . cmbColorEachChange ( Sender : TObject ):
    LineSeries . ColorEach := TColorEachMode ( cmbColorEach . ItemIndex )

procedure TColorEachDatapointFrame . cmbColorEachLineTypeChange ( Sender : TObject ):
    LineSeries . LineType := TLineType ( cmbColorEachLineType . ItemIndex )

end.
