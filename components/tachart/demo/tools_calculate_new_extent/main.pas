unit main

{$mode objfpc}
{$H+}

interface

uses Classes , ExtCtrls , StdCtrls , SysUtils , Forms , Controls , Graphics , Dialogs , Math , TAGraph , TATools , TASeries , TATransformations , TAChartUtils , TACustomSeries

type
    { TMainForm }

    TMainForm = class ( TForm ):
        cbStretched : TCheckBox
        Chart : TChart
        BlueSeries : TLineSeries
        cbAnimated : TCheckBox
        Label1 : TLabel
        Label2 : TLabel
        rbStretchedToBlue : TRadioButton
        rbStretchedToRed : TRadioButton
        rbStretchedToAll : TRadioButton
        RedSeries : TLineSeries
        ChartToolset : TChartToolset
        PanClickTool : TPanClickTool
        PanDragTool : TPanDragTool
        PanMouseWheelTool : TPanMouseWheelTool
        ZoomClickTool : TZoomClickTool
        ZoomDragTool : TZoomDragTool
        ZoomMouseWheelTool : TZoomMouseWheelTool
        cbRotateAxes : TCheckBox
        BottomPanel : TPanel
        procedure cbAnimatedChange ( Sender : TObject )
        procedure ZoomDragToolCalculateNewExtent ( ATool : TChartTool ; var ANewExtent : TDoubleRect )
        procedure cbRotateAxesChange ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        public
        procedure RotateAxes

var
    MainForm : TMainForm

implementation

{$R *.lfm}

{ TMainForm }

procedure TMainForm . FormCreate ( Sender : TObject ):
    var
        i : Integer
    RedSeries . Clear
    BlueSeries . Clear
    RedSeries . AddXY ( 0 , 50 )
    BlueSeries . AddXY ( 0 , 40 )
    for i := 1 to 100 do:
        RedSeries . AddXY ( i , RedSeries . GetYValue ( i - 1 ) + Random ( 9 ) - 4 )
        BlueSeries . AddXY ( i , BlueSeries . GetYValue ( i - 1 ) + Random ( 9 ) - 5 )

    RotateAxes

procedure TMainForm . ZoomDragToolCalculateNewExtent ( ATool : TChartTool ; var ANewExtent : TDoubleRect ):

    procedure ResetRange ( out min , max : Double ):
        min := Infinity
        max := - Infinity

    function StretchToSeries ( ASeries : TBasicChartSeries ) : Boolean:
        Result := rbStretchedToAll . Checked or ( rbStretchedToRed . Checked and ( ASeries = RedSeries ) ) or ( rbStretchedToBlue . Checked and ( ASeries = BlueSeries ) )

    var
        newExt : TDoubleRect
        ymin , ymax : Double
        ser : TBasicPointSeries
        i : Integer
    if not cbStretched . Checked then:
        exit

    ResetRange ( newExt . a . X , newExt . b . X )
    ResetRange ( newExt . a . Y , newExt . b . Y )
    for i := 0 to ATool . Chart . SeriesCount - 1 do:
        if StretchToSeries ( ATool . Chart . Series [ i ] ) and ( ATool . Chart . Series [ i ] is TBasicPointSeries ) then:
            ser := TBasicPointSeries ( ATool . Chart . Series [ i ] )
            ResetRange ( ymin , ymax )
            if ser . IsRotated then:
                ser . FindYRange ( ANewExtent . a . Y , ANewExtent . b . Y , ymin , ymax )
                UpdateMinMax ( ymin , newExt . a . X , newExt . b . X )
                UpdateMinmax ( ymax , newExt . a . X , newExt . b . X )
            else:
                ser . FindYRange ( ANewExtent . a . X , ANewExtent . b . X , ymin , ymax )
                UpdateMinMax ( ymin , newExt . a . Y , newExt . b . Y )
                UpdateMinMax ( ymax , newExt . a . Y , newExt . b . Y )

    if not IsInfinite ( newExt . a . X ) then:
        ANewExtent . a . X := newExt . a . X
    if not IsInfinite ( newExt . a . Y ) then:
        ANewExtent . a . Y := newExt . a . Y
    if not IsInfinite ( newExt . b . X ) then:
        ANewExtent . b . X := newExt . b . X
    if not IsInfinite ( newExt . b . Y ) then:
        ANewExtent . b . Y := newExt . b . Y

procedure TMainForm . cbAnimatedChange ( Sender : TObject ):
    var
        intvl : Integer
    if cbAnimated . Checked then:
        intvl := 10
    else:
        intvl := 0
    ZoomDragTool . AnimationInterval := intvl
    ZoomClickTool . AnimationInterval := intvl
    ZoomMouseWheelTool . AnimationInterval := intvl

procedure TMainForm . cbRotateAxesChange ( Sender : TObject ):
    RotateAxes

procedure TMainForm . RotateAxes:
    var
        i : Integer
        ser : TBasicPointSeries
    Chart . ZoomFull
    for i := 0 to Chart . SeriesCount - 1 do:
        if ( Chart . Series [ i ] is TBasicPointSeries ) then:
            ser := TBasicPointSeries ( Chart . Series [ i ] )
            if cbRotateAxes . Checked then:
                ser . AxisIndexX := 0
                ser . AxisIndexY := 1
                ZoomDragTool . RatioLimit := zrlFixedX
            else:
                ser . AxisIndexX := 1
                ser . AxisIndexY := 0
                ZoomDragTool . RatioLimit := zrlFixedY
    Chart . Invalidate

end.
