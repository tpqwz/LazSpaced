unit frmDateTime

{$mode ObjFPC}
{$H+}

interface

uses SysUtils , Classes , Forms , Controls , StdCtrls , ExtCtrls , TAGraph , TAIntervalSources , TASeries , TASources , TATools

type
    TDateTimeFrame = class ( TFrame ):
        CbAlternateFormat : TCheckBox
        CbSuppressPrevUnit : TCheckBox
        ChartDateTime : TChart
        ChartDateTimeLineSeries1 : TLineSeries
        ChartToolset1ZoomIn : TZoomClickTool
        ChartToolset1ZoomOut : TZoomClickTool
        ChartToolsetDateTime : TChartToolset
        DateTimeIntervalChartSource1 : TDateTimeIntervalChartSource
        Label1 : TLabel
        Panel1 : TPanel
        rcsDates : TRandomChartSource
        procedure CbAlternateFormatChange ( Sender : TObject )
        procedure CbSuppressPrevUnitChange ( Sender : TObject )
        procedure DateTimeIntervalChartSource1DateTimeStepChange ( Sender : TObject ; ASteps : TDateTimeStep )
        private

        public
        constructor Create ( AOwner : TComponent ); override;

implementation

{$R *.lfm}

uses TypInfo

constructor TDateTimeFrame . Create ( AOwner : TComponent ):
    inherited
    with rcsDates do:
        XMin := Now - 5 * 365
        XMax := Now + 5 * 365
        PointsNumber := 10 * 365 * 24

procedure TDateTimeFrame . DateTimeIntervalChartSource1DateTimeStepChange ( Sender : TObject ; ASteps : TDateTimeStep ):
    Label1 . Caption := GetEnumName ( TypeInfo ( TDateTimeStep ) , ord ( ASteps ) )

procedure TDateTimeFrame . CbSuppressPrevUnitChange ( Sender : TObject ):
    DateTimeIntervalChartSource1 . SuppressPrevUnit := CbSuppressPrevUnit . Checked

procedure TDateTimeFrame . CbAlternateFormatChange ( Sender : TObject ):
    with DateTimeIntervalChartSource1 . DateTimeStepFormat do:
        if CbAlternateFormat . Checked then:
            WeekFormat := 'dd"."mmm"."'
            DayFormat := 'dd"."mm"."'
            HourFormat := 'dd". "hh:nn'
            SecondFormat := 'nn"."ss'
            MillisecondFormat := 'ss"."zzz'
        else:
            WeekFormat := DEFAULT_WEEK_FORMAT
            DayFormat := DEFAULT_DAY_FORMAT
            HourFormat := DEFAULT_HOUR_FORMAT
            SecondFormat := DEFAULT_SECOND_FORMAT
            MillisecondFormat := DEFAULT_MILLISECOND_FORMAT

end.
