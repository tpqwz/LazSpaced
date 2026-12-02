unit ceArrowFrame

{$mode ObjFPC}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , StdCtrls , Spin , TATypes

type

    { TChartArrowFrame }

    TChartArrowFrame = class ( TFrame ):
        cbArrowVisible : TCheckBox
        lblArrowBaseLength : TLabel
        lblArrowLength : TLabel
        lblArrowWidth : TLabel
        seArrowBaseLength : TSpinEdit
        seArrowLength : TSpinEdit
        seArrowWidth : TSpinEdit
        procedure cbArrowVisibleChange ( Sender : TObject )
        procedure seArrowBaseLengthChange ( Sender : TObject )
        procedure seArrowLengthChange ( Sender : TObject )
        procedure seArrowWidthChange ( Sender : TObject )
        private
        FArrow : TChartArrow
        procedure DoChange
        public
        procedure Prepare ( Arrow : TChartArrow )

implementation

{$R *.lfm}

procedure TChartArrowFrame . cbArrowVisibleChange ( Sender : TObject ):
    FArrow . Visible := cbArrowVisible . Checked
    DoChange

procedure TChartArrowFrame . DoChange:
    lblArrowBaseLength . Enabled := cbArrowVisible . Checked
    seArrowBaseLength . Enabled := cbArrowVisible . Checked
    lblArrowLength . Enabled := cbArrowVisible . Checked
    seArrowLength . Enabled := cbArrowVisible . Checked
    lblArrowWidth . Enabled := cbArrowVisible . Checked
    seArrowWidth . Enabled := cbArrowVisible . Checked

procedure TChartArrowFrame . Prepare ( Arrow : TChartArrow ):
    FArrow := Arrow
    cbArrowVisible . Checked := Arrow . Visible
    seArrowBaseLength . Value := Arrow . BaseLength
    seArrowLength . Value := Arrow . Length
    seArrowWidth . Value := Arrow . Width
    DoChange

procedure TChartArrowFrame . seArrowBaseLengthChange ( Sender : TObject ):
    FArrow . BaseLength := seArrowBaseLength . Value

procedure TChartArrowFrame . seArrowLengthChange ( Sender : TObject ):
    FArrow . Length := seArrowLength . Value

procedure TChartArrowFrame . seArrowWidthChange ( Sender : TObject ):
    FArrow . Width := seArrowWidth . Value

end.
