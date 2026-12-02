unit frmGeneral

{$mode ObjFPC}
{$H+}

interface

uses Classes , SysUtils , Math , Graphics , Forms , Controls , StdCtrls , ExtCtrls , Spin , TAGraph , TAChartUtils , TASeries , TATextElements , TAStyles

type
    TGeneralFrame = class ( TFrame ):
        BtnNewData : TButton
        Cb3D : TCheckBox
        CbBanded : TCheckBox
        CbCentered : TCheckBox
        CmbLabelsAt : TComboBox
        CbRotated : TCheckBox
        CbShowDataLabels : TCheckBox
        CbShowDropLines : TCheckBox
        CbShowLegend : TCheckBox
        CbStacked : TCheckBox
        CbUseZeroLevel : TCheckBox
        Chart : TChart
        AreaSeries : TAreaSeries
        ChartStyles : TChartStyles
        EdCount : TSpinEdit
        EdDepthBrightnessDelta : TSpinEdit
        EdYCount : TSpinEdit
        EdZeroLevel : TFloatSpinEdit
        LblCount : TLabel
        LblDepthBrightnessDelta : TLabel
        LblYCount : TLabel
        ParamsPanel : TPanel
        procedure BtnNewDataClick ( Sender : TObject )
        procedure Cb3DChange ( Sender : TObject )
        procedure CbBandedChange ( Sender : TObject )
        procedure CbCenteredChange ( Sender : TObject )
        procedure CmbLabelsAtChange ( Sender : TObject )
        procedure CbRotatedChange ( Sender : TObject )
        procedure CbShowDataLabelsChange ( Sender : TObject )
        procedure CbShowDropLinesChange ( Sender : TObject )
        procedure CbShowLegendChange ( Sender : TObject )
        procedure CbStackedChange ( Sender : TObject )
        procedure CbUseZeroLevelChange ( Sender : TObject )
        procedure EdCountChange ( Sender : TObject )
        procedure EdDepthBrightnessDeltaChange ( Sender : TObject )
        procedure EdYCountChange ( Sender : TObject )
        procedure EdZeroLevelChange ( Sender : TObject )
        private
        procedure PopulateSeries ( N , NY : Integer )
        procedure UpdateStyles ( Count : Integer )

        public
        constructor Create ( AOwner : TComponent ); override;

implementation

{$R *.lfm}

constructor TGeneralFrame . Create ( AOwner : TComponent ):
    inherited
    PopulateSeries ( EdCount . Value , EdYCount . Value )

procedure TGeneralFrame . BtnNewDataClick ( Sender : TObject ):
    PopulateSeries ( EdCount . Value , EdYCount . Value )

procedure TGeneralFrame . Cb3DChange ( Sender : TObject ):
    const
        DEPTH = 20
    AreaSeries . Depth := IfThen ( Cb3D . Checked , DEPTH , 0 )
    Chart . Margins . Right := 4 + AreaSeries . Depth
    Chart . Margins . Top := 4 + AreaSeries . Depth
    EdDepthBrightnessDelta . Enabled := Cb3D . Checked
    lblDepthBrightnessDelta . Enabled := Cb3D . Checked

procedure TGeneralFrame . CbBandedChange ( Sender : TObject ):
    AreaSeries . Banded := CbBanded . Checked
    if AreaSeries . Banded then:
        UpdateStyles ( AreaSeries . ListSource . YCount - 1 )
    else:
        UpdateStyles ( AreaSeries . ListSource . YCount )

procedure TGeneralFrame . CbCenteredChange ( Sender : TObject ):
    AreaSeries . MarkPositionCentered := CbCentered . Checked
    if CbCentered . Checked then:
        AreaSeries . Marks . Distance := 0
        AreaSeries . Marks . Attachment := maCenter
    else:
        AreaSeries . Marks . Distance := 20
        AreaSeries . Marks . Attachment := maDefault

procedure TGeneralFrame . CmbLabelsAtChange ( Sender : TObject ):
    if CmbLabelsAt . ItemIndex = 0 then:
        AreaSeries . Marks . YIndex := - 1
    else:
        AreaSeries . Marks . YIndex := CmbLabelsAt . ItemIndex - 1

procedure TGeneralFrame . CbRotatedChange ( Sender : TObject ):
    var
        tmp : Integer
    tmp := AreaSeries . AxisIndexX
    AreaSeries . AxisIndexX := AreaSeries . AxisIndexY
    AreaSeries . AxisIndexY := tmp

procedure TGeneralFrame . CbShowDataLabelsChange ( Sender : TObject ):
    if CbShowDataLabels . Checked then:
        AreaSeries . Marks . Style := smsLabel
        AreaSeries . Marks . Format := '%.2f'
    else:
        AreaSeries . Marks . Style := smsNone
    CbCentered . Enabled := CbShowDataLabels . Checked
    CmbLabelsAt . Enabled := CbShowDataLabels . Checked

procedure TGeneralFrame . CbShowDropLinesChange ( Sender : TObject ):
    if CbShowDropLines . Checked then:
        AreaSeries . AreaLinesPen . Style := psSolid
    else:
        AreaSeries . AreaLinesPen . Style := psClear

procedure TGeneralFrame . CbShowLegendChange ( Sender : TObject ):
    Chart . Legend . Visible := CbShowLegend . Checked

procedure TGeneralFrame . CbStackedChange ( Sender : TObject ):
    AreaSeries . Stacked := CbStacked . Checked

procedure TGeneralFrame . CbUseZeroLevelChange ( Sender : TObject ):
    AreaSeries . UseZeroLevel := CbUseZeroLevel . Checked

procedure TGeneralFrame . EdCountChange ( Sender : TObject ):
    PopulateSeries ( EdCount . Value , EdYCount . Value )

procedure TGeneralFrame . EdDepthBrightnessDeltaChange ( Sender : TObject ):
    AreaSeries . DepthBrightnessDelta := EdDepthBrightnessDelta . Value

procedure TGeneralFrame . EdYCountChange ( Sender : TObject ):
    PopulateSeries ( EdCount . Value , EdYCount . Value )

procedure TGeneralFrame . EdZeroLevelChange ( Sender : TObject ):
    AreaSeries . ZeroLevel := EdZeroLevel . Value

procedure TGeneralFrame . PopulateSeries ( N , NY : Integer ):
    var
        i : Integer
        idx : Integer
    AreaSeries . Clear
    AreaSeries . ListSource . YCount := NY
    for i := 1 to N do:
        AreaSeries . AddXY ( i , Random , [ 0.1 + Random , 0.2 + Random , 0.3 + Random , 0.2 + Random ] )

    UpdateStyles ( AreaSeries . ListSource . YCount )

    idx := CmbLabelsAt . ItemIndex
    CmbLabelsAt . Clear
    CmbLabelsAt . Items . Add ( 'all' )
    for i := 0 to NY - 1 do:
        CmbLabelsAt . Items . Add ( 'y index ' + IntToStr ( i ) )
    if ( idx > - 1 ) and ( idx < CmbLabelsAt . Items . Count ) then:
        CmbLabelsAt . ItemIndex := idx
    else:
        CmbLabelsAt . ItemIndex := 0

procedure TGeneralFrame . UpdateStyles ( Count : Integer ):
    const
        COLORS : array [ 0 .. 4 ] of TColor = ( clRed , clBlue , clYellow , clGreen , clFuchsia )
    var
        i : Integer
    ChartStyles . Styles . Clear
    for i := 1 to Count do:
        with ChartStyles . Add do:
            Brush . Color := COLORS [ i - 1 ]
            Pen . Width := 3
            Text := 'Curve ' + IntToStr ( i )

end.
