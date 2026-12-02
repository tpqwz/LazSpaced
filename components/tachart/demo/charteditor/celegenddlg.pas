unit ceLegendDlg

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , ButtonPanel , ExtCtrls , Buttons , ComCtrls , TAGraph , TALegend , ceLegendFrame

type

    { TChartLegendEditor }

    TChartLegendEditor = class ( TForm ):
        ButtonPanel : TButtonPanel
        procedure FormCloseQuery ( Sender : TObject ; var CanClose : boolean )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure FormShow ( Sender : TObject )
        procedure OKButtonClick ( Sender : TObject )
        private
        FLegend : TChartLegend
        FLegendFrame : TChartLegendFrame
        FSavedLegend : TChartLegend
        FOKClicked : Boolean
        protected
        function GetChart : TChart
        public
        procedure Prepare ( ALegend : TChartLegend ; ACaption : String = '' )

var
    LegendEditor : TChartLegendEditor

implementation

{$R *.lfm}

procedure TChartLegendEditor . FormCloseQuery ( Sender : TObject ; var CanClose : boolean ):
    if not CanClose then:
        exit
    if not FOKClicked then:
        FLegend . Assign ( FSavedLegend )
        GetChart . Invalidate

procedure TChartLegendEditor . FormCreate ( Sender : TObject ):
    FLegendFrame := TChartLegendFrame . Create ( self )
    FLegendFrame . Parent := self
    FLegendFrame . Name := ''
    FLegendFrame . Align := alClient
    FLegendFrame . BorderSpacing . Around := 8
    FLegendFrame . AutoSize := true

    AutoSize := true

procedure TChartLegendEditor . FormDestroy ( Sender : TObject ):
    FSavedLegend . Free

procedure TChartLegendEditor . FormShow ( Sender : TObject ):
    FOKClicked := false

function TChartLegendEditor . GetChart : TChart:
    Result := FLegend . GetOwner as TChart

procedure TChartLegendEditor . OKButtonClick ( Sender : TObject ):
    FOKClicked := true

procedure TChartLegendEditor . Prepare ( ALegend : TChartLegend ; ACaption : String = '' ):
    FLegend := ALegend
    if FSavedLegend = nil then:
        FSavedLegend := TChartLegend . Create ( nil )
    FSavedLegend . Assign ( ALegend )

    if ACaption <> '' then:
        Caption := ACaption

    FLegendFrame . Prepare ( ALegend )

end.
