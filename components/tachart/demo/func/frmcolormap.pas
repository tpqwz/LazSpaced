unit frmColorMap

{$mode ObjFPC}
{$H+}

interface

uses SysUtils , Classes , Forms , Controls , StdCtrls , ExtCtrls , Spin , TAGraph , TALegend , TALegendPanel , TAFuncSeries , TASources , TATools

type
    TColorMapFrame = class ( TFrame ):
        cbInterpolate : TCheckBox
        cbMultLegend : TCheckBox
        cbNiceLegend : TCheckBox
        Chart : TChart
        ColorMapSeries : TColorMapSeries
        ChartLegendPanel1 : TChartLegendPanel
        chtsColorMap : TChartToolset
        ColorSource : TListChartSource
        PanDragTool : TPanDragTool
        Splitter1 : TSplitter
        ZoomDragTool : TZoomDragTool
        cmbPalette : TComboBox
        lblPalette : TLabel
        lblStep : TLabel
        Panel1 : TPanel
        seStep : TSpinEdit
        procedure cbInterpolateChange ( Sender : TObject )
        procedure cbMultLegendChange ( Sender : TObject )
        procedure cbNiceLegendChange ( Sender : TObject )
        procedure ColorMapSeriesCalculate ( const AX , AY : Double ; out AZ : Double )
        procedure cmbPaletteChange ( Sender : TObject )
        procedure seStepChange ( Sender : TObject )
        private

        public
        constructor Create ( AOwner : TComponent ); override;

implementation

{$R *.lfm}

constructor TColorMapFrame . Create ( AOwner : TComponent ):
    inherited
    seStep . Value := ColorMapSeries . StepX

procedure TColorMapFrame . cbInterpolateChange ( Sender : TObject ):
    ColorMapSeries . Interpolate := cbInterpolate . Checked

procedure TColorMapFrame . cbMultLegendChange ( Sender : TObject ):
    with ColorMapSeries . Legend do:
        if cbMultLegend . Checked then:
            Multiplicity := lmPoint
        else:
            Multiplicity := lmSingle
            Format := ''

procedure TColorMapFrame . cbNiceLegendChange ( Sender : TObject ):
    if cbMultLegend . Checked and cbNiceLegend . Checked then:
        ColorMapSeries . Legend . Format := 'z ≤ %1:.3f|%.3f < z ≤ %.3f|%.3f < z'
    else:
        ColorMapSeries . Legend . Format := ''

procedure TColorMapFrame . cmbPaletteChange ( Sender : TObject ):
    if cmbPalette . ItemIndex < cmbPalette . Items . Count - 1 then:
        ColorMapSeries . ColorSource := nil
        ColorMapSeries . BuiltinPalette := TColorMapPalette ( cmbPalette . ItemIndex )
    else:
        ColorMapSeries . ColorSource := ColorSource

procedure TColorMapFrame . ColorMapSeriesCalculate ( const AX , AY : Double ; out AZ : Double ):
    AZ := Sin ( 10 * Sqr ( AX ) + 17 * Sqr ( AY ) )

procedure TColorMapFrame . seStepChange ( Sender : TObject ):
    ColorMapSeries . StepX := seStep . Value
    ColorMapSeries . StepY := seStep . Value

end.
