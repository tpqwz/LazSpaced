{

 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

 Authors: Alexander Klenin

}
unit TAGUIConnector

{$MODE ObjFPC}
{$H+}

interface

uses Classes , Graphics , TAChartUtils , TADrawUtils , TADrawerCanvas

type
    TChartGUIConnectorData = record:
        FBounds : TRect
        FCanvas : TCanvas
        FDrawer : IChartDrawer
        FDrawerBounds : TRect

    TChartGUIConnector = class ( TComponent ):
        strict private
        FBroadcaster : TBroadcaster
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure CreateDrawer ( var AData : TChartGUIConnectorData ); virtual; abstract;
        procedure SetBounds ( var AData : TChartGUIConnectorData ); virtual; abstract;
        procedure Display ( var AData : TChartGUIConnectorData ); virtual; abstract;
        property Broadcaster : TBroadcaster read FBroadcaster

    TChartGUIConnectorCanvas = class ( TChartGUIConnector ):
        public
        procedure CreateDrawer ( var AData : TChartGUIConnectorData ); override;
        procedure SetBounds ( var AData : TChartGUIConnectorData ); override;
        procedure Display ( var AData : TChartGUIConnectorData ); override;

implementation

uses SysUtils

{ TChartGUIConnector }

constructor TChartGUIConnector . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FBroadcaster := TBroadcaster . Create

destructor TChartGUIConnector . Destroy:
    FreeAndNil ( FBroadcaster )
    inherited

{ TChartGUIConnectorCanvas }

procedure TChartGUIConnectorCanvas . CreateDrawer ( var AData : TChartGUIConnectorData ):
    AData . FDrawer := TCanvasDrawer . Create ( AData . FCanvas )

procedure TChartGUIConnectorCanvas . Display ( var AData : TChartGUIConnectorData ):
    Unused ( AData )

procedure TChartGUIConnectorCanvas . SetBounds ( var AData : TChartGUIConnectorData ):
    AData . FDrawerBounds := AData . FBounds

end.
