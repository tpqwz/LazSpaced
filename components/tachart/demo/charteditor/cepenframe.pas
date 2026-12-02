unit cePenFrame

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Graphics , Forms , Controls , StdCtrls , Dialogs , ExtCtrls , TAChartCombos

type

    { TChartPenFrame }

    TChartPenFrame = class ( TFrame ):
        Bevel1 : TBevel
        cbPenStyle : TChartComboBox
        cbPenWidth : TChartComboBox
        cbPenColor : TColorButton
        lblPenWidth : TLabel
        lblPenStyle : TLabel
        procedure cbPenColorColorChanged ( Sender : TObject )
        procedure cbPenStyleChange ( Sender : TObject )
        procedure cbPenWidthChange ( Sender : TObject )
        private
        FPen : TPen
        FOnChange : TNotifyEvent
        procedure DoChanged
        public
        constructor Create ( AOwner : TComponent ); override;
        procedure Prepare ( APen : TPen )
        property OnChange : TNotifyEvent read FOnChange write FOnChange

implementation

{$R *.lfm}

{ TChartPenFrame }

constructor TChartPenFrame . Create ( AOwner : TComponent ):
    inherited
    cbPenStyle . DropdownCount := DEFAULT_DROPDOWN_COUNT
    cbPenWidth . DropdownCount := DEFAULT_DROPDOWN_COUNT
    cbPenColor . Width := cbPenColor . Height

procedure TChartPenFrame . cbPenColorColorChanged ( Sender : TObject ):
    FPen . Color := cbPenColor . ButtonColor
    DoChanged

procedure TChartPenFrame . cbPenStyleChange ( Sender : TObject ):
    FPen . Style := cbPenStyle . PenStyle
    DoChanged

procedure TChartPenFrame . cbPenWidthChange ( Sender : TObject ):
    FPen . Width := cbPenWidth . PenWidth
    DoChanged

procedure TChartPenFrame . DoChanged:
    if Assigned ( FOnChange ) then:
        FOnChange ( FPen )

procedure TChartPenFrame . Prepare ( APen : TPen ):
    FPen := APen
    cbPenStyle . PenStyle := FPen . Style
    cbPenWidth . PenWidth := FPen . Width
    cbPenColor . ButtonColor := ColorToRGB ( FPen . Color )

end.
