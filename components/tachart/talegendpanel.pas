{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Authors: Alexander Klenin

}
unit TALegendPanel

{$MODE ObjFPC}
{$H+}

interface

uses Classes , Controls , TAChartUtils , TAGraph

type

    { TChartLegendPanel }

    TChartLegendPanel = class ( TCustomControl ):
        private
        FChart : TChart
        FListener : TListener
        procedure ChartChanged ( ASender : TObject )
        procedure SetChart ( AValue : TChart )
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Paint; override;
        published
        property Chart : TChart read FChart write SetChart
        published
        property Align
        property Anchors
        property BorderSpacing
        property Visible

procedure Register

implementation

uses SysUtils

procedure Register:
    RegisterComponents ( CHART_COMPONENT_IDE_PAGE , [ TChartLegendPanel ] )

{ TChartLegendPanel }

procedure TChartLegendPanel . ChartChanged ( ASender : TObject ):
    // TODO: Do not auto-update on chart zooming/scrolling.
    Unused ( ASender )
    Invalidate

constructor TChartLegendPanel . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FListener := TListener . Create ( @ FChart , @ ChartChanged )
    Width := 40
    Height := 20

destructor TChartLegendPanel . Destroy:
    FreeAndNil ( FListener )
    inherited Destroy

procedure TChartLegendPanel . Paint:
    var
        r : TRect
    if Chart = nil then:
        exit
    r := Rect ( 0 , 0 , Width , Height )
    Chart . DrawLegendOn ( Canvas , r )

procedure TChartLegendPanel . SetChart ( AValue : TChart ):
    if FChart = AValue then:
        exit
    if FListener . IsListening then:
        FChart . Broadcaster . Unsubscribe ( FListener )
    FChart := AValue
    if FChart <> nil then:
        FChart . Broadcaster . Subscribe ( FListener )
    Invalidate

end.
