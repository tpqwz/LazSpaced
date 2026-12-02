unit main

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , StdCtrls , ExtCtrls , Spin , TAGraph , TATextElements , Types , TAChartUtils , TASeries

type

    { TMainForm }

    TMainForm = class ( TForm ):
        Bevel1 : TBevel
        Chart1 : TChart
        cbFullWidth : TCheckBox
        cbShowAxisMarksAndTitle : TCheckBox
        cbShape : TComboBox
        cbFrame : TCheckBox
        clbFrameColor : TColorButton
        gbTitleMargins : TGroupBox
        Label1 : TLabel
        Label2 : TLabel
        lblTitleText : TLabel
        lblShape : TLabel
        mmoTitleText : TMemo
        rgAlignment : TRadioGroup
        seLeftMargin : TSpinEdit
        seRightMargin : TSpinEdit
        procedure cbFrameChange ( Sender : TObject )
        procedure Chart1ChartTitleGetShape ( ASender : TChartTextElement ; const ABoundingBox : TRect ; var APolygon : TPointArray )
        procedure cbFullWidthChange ( Sender : TObject )
        procedure cbShowAxisMarksAndTitleChange ( Sender : TObject )
        procedure cbShapeChange ( Sender : TObject )
        procedure clbFrameColorColorChanged ( Sender : TObject )
        procedure FormActivate ( Sender : TObject )
        procedure mmoTitleTextChange ( Sender : TObject )
        procedure rgAlignmentClick ( Sender : TObject )
        procedure seLeftMarginChange ( Sender : TObject )
        procedure seRightMarginChange ( Sender : TObject )
        private
        FActivated : Boolean

        public

var
    MainForm : TMainForm

implementation

{$R *.lfm}

{ TMainForm }

procedure TMainForm . mmoTitleTextChange ( Sender : TObject ):
    Chart1 . Title . Text . Text := mmoTitleText . Lines . Text

procedure TMainForm . rgAlignmentClick ( Sender : TObject ):
    case rgAlignment . ItemIndex of:
        0:
            Chart1 . Title . Alignment := taLeftJustify
        1:
            Chart1 . Title . Alignment := taCenter
        2:
            Chart1 . Title . Alignment := taRightJustify

procedure TMainForm . seLeftMarginChange ( Sender : TObject ):
    Chart1 . Title . Margins . Left := seLeftMargin . Value

procedure TMainForm . seRightMarginChange ( Sender : TObject ):
    Chart1 . Title . Margins . Right := seRightMargin . Value

procedure TMainForm . cbFullWidthChange ( Sender : TObject ):
    Chart1 . Title . FullWidth := cbFullWidth . Checked

procedure TMainForm . Chart1ChartTitleGetShape ( ASender : TChartTextElement ; const ABoundingBox : TRect ; var APolygon : TPointArray ):
    var
        delta : Integer
    delta := ABoundingBox . Height div 2
    SetLength ( APolygon , 4 )
    APolygon [ 0 ] := Point ( ABoundingBox . Left + delta , ABoundingBox . Top )
    APolygon [ 1 ] := Point ( ABoundingBox . Right , ABoundingBox . Top )
    APolygon [ 2 ] := Point ( ABoundingBox . Right - delta , ABoundingBox . Bottom )
    APolygon [ 3 ] := Point ( ABoundingBox . Left , ABoundingBox . Bottom )

procedure TMainForm . cbFrameChange ( Sender : TObject ):
    Chart1 . Title . Frame . Visible := cbFrame . Checked

procedure TMainForm . cbShowAxisMarksAndTitleChange ( Sender : TObject ):
    Chart1 . BottomAxis . Marks . Visible := cbShowAxisMarksAndTitle . Checked
    Chart1 . BottomAxis . Title . Visible := cbShowAxisMarksAndTitle . Checked
    Chart1 . LeftAxis . Marks . Visible := cbShowAxisMarksAndTitle . Checked
    Chart1 . LeftAxis . Title . Visible := cbShowAxisMarksAndTitle . Checked

procedure TMainForm . cbShapeChange ( Sender : TObject ):
    Chart1 . Title . Shape := TChartLabelShape ( cbShape . ItemIndex )
    if Chart1 . Title . Shape = clsUserDefined then:
        Chart1 . Title . OnGetShape := @ Chart1ChartTitleGetShape
    else:
        Chart1 . Title . OnGetShape := nil

procedure TMainForm . clbFrameColorColorChanged ( Sender : TObject ):
    Chart1 . Title . Frame . Color := clbFrameColor . ButtonColor

procedure TMainForm . FormActivate ( Sender : TObject ):
    if not FActivated then:
        FActivated := True
        Constraints . MinWidth := Chart1 . Width + Chart1 . BorderSpacing . Around * 2 + rgAlignment . Width + rgAlignment . BorderSpacing . Right
        Constraints . MinHeight := cbFrame . Top + cbFrame . Height + cbFrame . BorderSpacing . Bottom
        if Width < Constraints . MinWidth then:
            Width := Constraints . MinWidth
        if Height < Constraints . MinHeight then:
            Height := Constraints . MinHeight

end.
