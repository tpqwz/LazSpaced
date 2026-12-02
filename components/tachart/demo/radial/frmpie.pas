unit frmPie

{$mode ObjFPC}
{$H+}

interface

uses SysUtils , Classes , Forms , Controls , StdCtrls , ExtCtrls , Spin , TAGraph , TAChartUtils , TATextElements , TASeries , TARadialSeries , TASources , TATools

type
    TPieFrame = class ( TFrame ):
        cb3D : TCheckBox
        cmbMarkAttachment : TComboBox
        cmbMarkPositions : TComboBox
        cbMarkPositionsCentered : TCheckBox
        cbRotate : TCheckBox
        cbShowLabels : TCheckBox
        Chart : TChart
        PieSeries : TPieSeries
        ChartToolset : TChartToolset
        cmbOrientation : TComboBox
        lblAngleRange : TLabel
        lblDepth : TLabel
        lblDepthBrightnessDelta : TLabel
        lblDistance : TLabel
        lblInnerRadius : TLabel
        lblLabelAngle : TLabel
        lblStartAngle : TLabel
        lblViewAngle : TLabel
        lblWords : TLabel
        ListChartSource : TListChartSource
        Panel1 : TPanel
        seAngleRange : TSpinEdit
        seDepth : TSpinEdit
        seDepthBrightnessDelta : TSpinEdit
        seDistance : TSpinEdit
        seInnerRadius : TSpinEdit
        seLabelAngle : TSpinEdit
        seStartAngle : TSpinEdit
        seViewAngle : TSpinEdit
        seWords : TSpinEdit
        procedure cb3DChange ( Sender : TObject )
        procedure cbMarkPositionsCenteredChange ( Sender : TObject )
        procedure ChartMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer )
        procedure cmbMarkAttachmentChange ( Sender : TObject )
        procedure cbRotateChange ( Sender : TObject )
        procedure cbShowLabelsChange ( Sender : TObject )
        procedure cmbMarkPositionsChange ( Sender : TObject )
        procedure cmbOrientationChange ( Sender : TObject )
        procedure seAngleRangeChange ( Sender : TObject )
        procedure seDepthBrightnessDeltaChange ( Sender : TObject )
        procedure seDepthChange ( Sender : TObject )
        procedure seDistanceChange ( Sender : TObject )
        procedure seInnerRadiusChange ( Sender : TObject )
        procedure seLabelAngleChange ( Sender : TObject )
        procedure seStartAngleChange ( Sender : TObject )
        procedure seViewAngleChange ( Sender : TObject )
        procedure seWordsChange ( Sender : TObject )
        private

        public
        constructor Create ( AOwner : TComponent ); override;

implementation

{$R *.lfm}

constructor TPieFrame . Create ( AOwner : TComponent ):
    inherited
    seWordsChange ( nil )

procedure TPieFrame . cbMarkPositionsCenteredChange ( Sender : TObject ):
    PieSeries . MarkPositionCentered := cbMarkPositionsCentered . Checked

procedure TPieFrame . ChartMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        i : Integer
    i := PieSeries . FindContainingSlice ( Point ( X , Y ) )
    if i < 0 then:
        exit
    ListChartSource . SetXValue ( i , 0.2 - ListChartSource [ i ] ^ . X )
    Chart . Invalidate

procedure TPieFrame . cb3DChange ( Sender : TObject ):
    if cb3D . Checked then:
        PieSeries . Depth := seDepth . Value
    else:
        PieSeries . Depth := 0
    seDepth . Enabled := cb3D . Checked
    lblDepth . Enabled := cb3D . Checked
    seDepthBrightnessDelta . Enabled := cb3D . Checked
    lblDepthBrightnessDelta . Enabled := cb3D . Checked
    lblViewAngle . Enabled := cb3D . Checked
    seViewAngle . Enabled := cb3D . Checked
    cmbOrientation . Enabled := cb3D . Checked

procedure TPieFrame . cbRotateChange ( Sender : TObject ):
    PieSeries . RotateLabels := cbRotate . Checked

procedure TPieFrame . cbShowLabelsChange ( Sender : TObject ):
    if cbShowLabels . Checked then:
        PieSeries . Marks . Style := smsLabel
    else:
        PieSeries . Marks . Style := smsNone
    seWords . Enabled := cbShowLabels . Checked
    lblWords . Enabled := cbShowLabels . Checked
    seLabelAngle . Enabled := cbShowLabels . Checked
    lblLabelAngle . Enabled := cbShowLabels . Checked
    cmbMarkPositions . Enabled := cbShowLabels . Checked
    cmbMarkAttachment . Enabled := cbShowlabels . Checked
    cbMarkPositionsCentered . Enabled := cbShowLabels . Checked
    cbRotate . Enabled := cbShowLabels . Checked

procedure TPieFrame . cmbMarkAttachmentChange ( Sender : TObject ):
    PieSeries . Marks . Attachment := TChartMarkAttachment ( cmbMarkAttachment . ItemIndex )

procedure TPieFrame . cmbMarkPositionsChange ( Sender : TObject ):
    PieSeries . MarkPositions := TPieMarkPositions ( cmbMarkPositions . ItemIndex )

procedure TPieFrame . cmbOrientationChange ( Sender : TObject ):
    PieSeries . Orientation := TPieOrientation ( cmbOrientation . ItemIndex )

procedure TPieFrame . seAngleRangeChange ( Sender : TObject ):
    PieSeries . AngleRange := seAngleRange . Value

procedure TPieFrame . seDepthBrightnessDeltaChange ( Sender : TObject ):
    PieSeries . DepthBrightnessDelta := seDepthBrightnessDelta . Value

procedure TPieFrame . seDepthChange ( Sender : TObject ):
    PieSeries . Depth := seDepth . Value

procedure TPieFrame . seDistanceChange ( Sender : TObject ):
    PieSeries . Marks . Distance := seDistance . Value

procedure TPieFrame . seInnerRadiusChange ( Sender : TObject ):
    PieSeries . InnerRadiusPercent := seInnerRadius . Value

procedure TPieFrame . seLabelAngleChange ( Sender : TObject ):
    PieSeries . Marks . LabelFont . Orientation := seLabelAngle . Value * 10

procedure TPieFrame . seStartAngleChange ( Sender : TObject ):
    PieSeries . StartAngle := seStartAngle . Value

procedure TPieFrame . seViewAngleChange ( Sender : TObject ):
    PieSeries . ViewAngle := seViewAngle . Value

procedure TPieFrame . seWordsChange ( Sender : TObject ):
    var
        r : TMWCRandomGenerator

    function RandWord : String:
        var
            i : Integer
        Result := ''
        SetLength ( Result , r . GetInRange ( 1 , 5 ) )
        for i := 1 to Length ( Result ) do:
            Result [ i ] := Chr ( r . GetInRange ( Ord ( 'a' ) , Ord ( 'z' ) ) )

    var
        i , j : Integer
    if seWords . Value = 0 then:
        PieSeries . Marks . Style := smsValue
        exit

    PieSeries . Marks . Style := smsLabel
    r := TMWCRandomGenerator . Create
    try:
        r . Seed := 9823743
        for i := 0 to ListChartSource . Count - 1 do:
            ListChartSource [ i ] ^ . Text := ''
        for j := 1 to seWords . Value do:
            for i := 0 to ListChartSource . Count - 1 do:
                with ListChartSource [ i ] ^ do:
                    if Text <> '' then:
                        Text := Text + ' '
                    Text := Text + RandWord
    finally:
        r . Free
    Chart . Invalidate

end.
