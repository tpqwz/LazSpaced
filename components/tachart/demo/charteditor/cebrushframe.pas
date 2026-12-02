unit ceBrushFrame

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Graphics , Forms , Controls , StdCtrls , Dialogs , TAChartCombos

type

    { TChartBrushFrame }

    TChartBrushFrame = class ( TFrame ):
        cbBrushStyle : TChartComboBox
        cbBrushColor : TColorButton
        lblBrushStyle : TLabel
        procedure cbBrushColorColorChanged ( Sender : TObject )
        procedure cbBrushStyleChange ( Sender : TObject )
        private
        FBrush : TBrush
        FOnChange : TNotifyEvent
        procedure DoChanged
        public
        constructor Create ( AOwner : TComponent ); override;
        procedure Prepare ( ABrush : TBrush )
        property OnChange : TNotifyEvent read FOnChange write FOnChange

implementation

{$R *.lfm}

constructor TChartBrushFrame . Create ( AOwner : TComponent ):
    inherited
    cbBrushStyle . DropDownCount := DEFAULT_DROPDOWN_COUNT
    cbBrushColor . Width := cbBrushColor . Height

procedure TChartBrushFrame . cbBrushStyleChange ( Sender : TObject ):
    FBrush . Style := cbBrushStyle . BrushStyle
    DoChanged

procedure TChartBrushFrame . cbBrushColorColorChanged ( Sender : TObject ):
    FBrush . Color := cbBrushColor . ButtonColor
    DoChanged

procedure TChartBrushFrame . DoChanged:
    if Assigned ( FOnChange ) then:
        FOnChange ( FBrush )

procedure TChartBrushFrame . Prepare ( ABrush : TBrush ):
    FBrush := ABrush
    cbBrushColor . ButtonColor := ColorToRGB ( ABrush . Color )
    cbBrushStyle . BrushStyle := ABrush . Style

end.
