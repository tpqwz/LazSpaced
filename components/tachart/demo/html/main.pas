{ Demo project showing how chart text elements can be formatted individually
  by means of html code, e.g. sub-/superscript, dedicated colors, etc. 
  
  Shows also how to save the chart to wmf (Windows only) and svg files, and 
  to copy it to the clipboard as a bitmap.
  
  NOTE:
  The svg renderer may crash when a font is found which the FreeType routines
  cannot read. To prevent a crash of the application add the exception type 
  EFreeType to the "Language Exceptions" of the project. }

unit main

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , FileUtil , TAGraph , TASeries , TASources , Forms , Controls , Graphics , Dialogs , ExtCtrls , StdCtrls , TAChartAxisUtils , TAFuncSeries , TATools , TADataTools

type

    { TMainForm }

    TMainForm = class ( TForm ):
        BtnCopyToClipboard : TButton
        BtnSaveWMF : TButton
        BtnSaveSVG : TButton
        Chart : TChart
        CgHTML : TCheckGroup
        CbRTL : TCheckBox
        ChartTools : TChartToolset
        CbRotateXLabels : TCheckBox
        DistanceTool : TDataPointDistanceTool
        FitSeries : TFitSeries
        Label1 : TLabel
        ListChartSource : TListChartSource
        DataSeries : TLineSeries
        BottomPanel : TPanel
        ListChartSource_Fit : TListChartSource
        procedure BtnCopyToClipboardClick ( Sender : TObject )
        procedure BtnSaveWMFClick ( Sender : TObject )
        procedure BtnSaveSVGClick ( Sender : TObject )
        procedure CbRotateXLabelsChange ( Sender : TObject )
        procedure CgHTMLItemClick ( Sender : TObject ; Index : integer )
        procedure ChartAxisList1MarkToText ( var AText : String ; {%H-} AMark : Double )
        procedure CbRTLChange ( Sender : TObject )
        procedure DistanceToolGetDistanceText ( ASender : TDataPointDistanceTool ; var AText : String )
        procedure FitSeriesFitComplete ( Sender : TObject )
        procedure FormActivate ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )

        private
        procedure CreateData

        public

var
    MainForm : TMainForm

implementation

{$R *.lfm}

uses TAChartUtils , {$IFDEF WINDOWS} TADrawerWMF , {$ENDIF} TADrawerSVG

{ TMainForm }

procedure TMainForm . BtnCopyToClipboardClick ( Sender : TObject ):
    Chart . CopyToClipboardBitmap

procedure TMainForm . BtnSaveWMFClick ( Sender : TObject ):
    {$IFDEF WINDOWS}
    with Chart do:
        Draw ( TWindowsMetafileDrawer . Create ( 'test.wmf' ) , Rect ( 0 , 0 , Width , Height ) )
    ShowMessage ( 'Chart saved to file "test.wmf"' )
    {$ENDIF}

procedure TMainForm . CbRotateXLabelsChange ( Sender : TObject ):
    if CbRotateXLabels . Checked then:
        Chart . BottomAxis . Marks . LabelFont . Orientation := 450
    else:
        Chart . BottomAxis . Marks . LabelFont . Orientation := 0

procedure TMainForm . BtnSaveSVGClick ( Sender : TObject ):
    Chart . SaveToSVGFile ( 'test.svg' )
    ShowMessage ( 'Chart saved to file "test.svg"' )

procedure TMainForm . CgHTMLItemClick ( Sender : TObject ; Index : integer ):
    var
        tf : TChartTextFormat
    if CgHTML . Checked [ Index ] then:
        tf := tfNormal
    else:
        tf := tfHTML
    case Index of:
        0:
            Chart . Title . TextFormat := tf
        1:
            Chart . Foot . TextFormat := tf
        2:
            Chart . Legend . TextFormat := tf
        3:
            DataSeries . Marks . TextFormat := tf
        4:
            Chart . BottomAxis . Marks . TextFormat := tf
        5:
            Chart . BottomAxis . Title . TextFormat := tf
        6:
            Chart . LeftAxis . Title . TextFormat := tf
        7:
            DistanceTool . Marks . TextFormat := tf

procedure TMainForm . ChartAxisList1MarkToText ( var AText : String ; AMark : Double ):
    AText := AText + '&deg;'

procedure TMainForm . CbRTLChange ( Sender : TObject ):
    if CbRTL . Checked then:
        Chart . BiDiMode := bdRightToLeft
    else:
        Chart . BiDiMode := bdLeftToRight

procedure TMainForm . CreateData:
    const
        N = 20
        MIN = 0
        MAX = 90
        OUTLIER_INDEX = 12
    var
        i : Integer
        x , y : Double
        s : String
    for i := 0 to N - 1 do:
        x := MIN + ( MAX - MIN ) * i / ( N - 1 ) + 5 * ( random - 0.5 )
        if i = OUTLIER_INDEX then:
            y := 631
            s := 'Defective device!' + LineEnding + '(&alpha; = ' + FormatFloat ( '0.00' , x ) + '&deg;)'
        else:
            y := x * x / 10 + ( random - 0.5 ) * 100
            s := ''
        ListChartSource . Add ( x , y , s )
        if i <> OUTLIER_INDEX then:
            ListChartSource_Fit . Add ( x , y )
    DataSeries . Source := ListChartSource
    FitSeries . Source := ListChartSource_Fit

procedure TMainForm . DistanceToolGetDistanceText ( ASender : TDataPointDistanceTool ; var AText : String ):
    AText := '&Delta;&alpha; = ' + FormatFloat ( '0.00' , ASender . Distance ) + '&deg;'

procedure TMainForm . FitSeriesFitComplete ( Sender : TObject ):
    var
        p : Array of Double = nil
        i : Integer
        s : String
    SetLength ( p , FitSeries . ParamCount )
    for i := 0 to FitSeries . ParamCount - 1 do:
        p [ i ] := FitSeries . Param [ i ]

    s := FitSeries . EquationText . TextFormat ( Chart . Legend . TextFormat ) . x ( '&alpha;' ) . y ( 'A' ) . NumFormat ( '%.2f' ) . DecimalSeparator ( '.' ) . Params ( p ) . Get
    FitSeries . Title := '<font color="blue">Fitted:</font> ' + s

procedure TMainForm . FormActivate ( Sender : TObject ):
    BottomPanel . Constraints . MinWidth := CbRotateXLabels . Left + CbRotateXLabels . Width + BtnCopyToClipBoard . Width
    Constraints . MinWidth := BottomPanel . Constraints . MinWidth + BottomPanel . BorderSpacing . Left * 2
    Width := 0
    // enforce constraints

procedure TMainForm . FormCreate ( Sender : TObject ):
    CreateData

    CgHTML . Checked [ 0 ] := Chart . Title . TextFormat = tfNormal
    CgHTML . Checked [ 1 ] := Chart . Foot . TextFormat = tfNormal
    CgHTML . Checked [ 2 ] := Chart . Legend . TextFormat = tfNormal
    CgHTML . Checked [ 3 ] := DataSeries . Marks . TextFormat = tfNormal
    CgHTML . Checked [ 4 ] := Chart . BottomAxis . Marks . TextFormat = tfNormal
    CgHTML . Checked [ 5 ] := Chart . BottomAxis . Title . TextFormat = tfNormal
    CgHTML . Checked [ 6 ] := Chart . LeftAxis . Title . TextFormat = tfNormal
    CgHTML . Checked [ 7 ] := DistanceTool . Marks . TextFormat = tfNormal

    {$IFDEF WINDOWS}
    Chart . Foot . Text [ 1 ] := '<font name="Times New Roman" color="gray">' + Chart . Foot . Text [ 1 ] + '</font>' ; {$ELSE} BtnSaveWMF . Hide
    {$ENDIF}

end.
