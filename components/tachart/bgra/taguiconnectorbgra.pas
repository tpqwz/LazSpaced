{

 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Authors: Alexander Klenin

}
unit TAGUIConnectorBGRA

{$H+}

interface

uses Classes , Graphics , TAGUIConnector

type
    TChartGUIConnectorBGRA = class ( TChartGUIConnector ):
        public
        procedure CreateDrawer ( var AData : TChartGUIConnectorData ); override;
        procedure SetBounds ( var AData : TChartGUIConnectorData ); override;
        procedure Display ( var AData : TChartGUIConnectorData ); override;

procedure Register

implementation

uses BGRABitmap , SysUtils , TAChartUtils , TADrawerBGRA , TADrawerCanvas , TAGeometry

type
    TBGRABitmapOwnerDrawer = class ( TBGRABitmapDrawer ):
        public
        destructor Destroy; override;
        procedure SetSize ( ASize : TPoint )
        procedure PaintOnCanvas ( ACanvas : TCanvas ; const ARect : TRect )

procedure Register:
    RegisterComponents ( CHART_COMPONENT_IDE_PAGE , [ TChartGUIConnectorBGRA ] )

{ TChartGUIConnectorBGRA }

procedure TChartGUIConnectorBGRA . CreateDrawer ( var AData : TChartGUIConnectorData ):
    AData . FDrawer := TBGRABitmapOwnerDrawer . Create ( TBGRABitmap . Create ( 0 , 0 ) )
    AData . FDrawer . DoGetFontOrientation := @ CanvasGetFontOrientationFunc

procedure TChartGUIConnectorBGRA . Display ( var AData : TChartGUIConnectorData ):
    ( AData . FDrawer as TBGRABitmapOwnerDrawer ) . PaintOnCanvas ( AData . FCanvas , AData . FBounds )

procedure TChartGUIConnectorBGRA . SetBounds ( var AData : TChartGUIConnectorData ):
    AData . FDrawerBounds . TopLeft := Point ( 0 , 0 )
    AData . FDrawerBounds . BottomRight := AData . FBounds . BottomRight - AData . FBounds . TopLeft
    ( AData . FDrawer as TBGRABitmapOwnerDrawer ) . SetSize ( AData . FDrawerBounds . BottomRight )

{ TBGRABitmapOwnerDrawer }

destructor TBGRABitmapOwnerDrawer . Destroy:
    inherited
    FreeAndNil ( FBitmap )

procedure TBGRABitmapOwnerDrawer . PaintOnCanvas ( ACanvas : TCanvas ; const ARect : TRect ):
    FBitmap . Draw ( ACanvas , ARect )

procedure TBGRABitmapOwnerDrawer . SetSize ( ASize : TPoint ):
    FBitmap . SetSize ( ASize . X , ASize . Y )

end.
