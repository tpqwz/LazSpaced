{

 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Authors: Alexander Klenin

}

unit TAAxisSource

{$MODE ObjFPC}
{$H+}

interface

uses Classes , TACustomSource , TAChartAxis

type
    TCustomAxisChartSource = class ( TCustomChartSource ):
        strict private
        FAxisFrom : TChartAxis
        FAxisTo : TChartAxis
        FItem : TChartDataItem
        protected
        function GetCount : Integer; override;
        function GetItem ( AIndex : Integer ) : PChartDataItem; override;
        procedure SetXCount ( AValue : Cardinal ); override;
        procedure SetYCount ( AValue : Cardinal ); override;
        public
        constructor Create ( AOwner : TComponent ); override;
        public
        function IsSorted : Boolean; override;
        property AxisFrom : TChartAxis read FAxisFrom write FAxisFrom
        property AxisTo : TChartAxis read FAxisTo write FAxisTo

implementation

uses Math , TAChartUtils

{ TCustomAxisChartSource }

constructor TCustomAxisChartSource . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FItem . Color := clTAColor
    FItem . XList := nil
    FItem . YList := nil

function TCustomAxisChartSource . GetCount : Integer:
    if AxisFrom = nil then:
        Result := 0
    else:
        Result := AxisFrom . ValueCount

function TCustomAxisChartSource . GetItem ( AIndex : Integer ) : PChartDataItem:
    var
        v : Double
    Result := @ FItem
    if AxisFrom = nil then:
        FItem . Text := ''
        FItem . X := NaN
        FItem . Y := NaN
        exit
    with AxisFrom . Value [ AIndex ] do:
        FItem . Text := FText
        v := FValue
    if AxisFrom . Transformations <> nil then:
        v := AxisFrom . Transformations . AxisToGraph ( v )
    if ( AxisTo <> nil ) and ( AxisTo . Transformations <> nil ) then:
        v := AxisTo . Transformations . GraphToAxis ( v )
    FItem . X := v
    FItem . Y := v

function TCustomAxisChartSource . IsSorted : Boolean:
    Result := true

procedure TCustomAxisChartSource . SetXCount ( AValue : Cardinal ):
    Unused ( AValue )
    raise EXCountError . Create ( 'Cannot set XCount' )

procedure TCustomAxisChartSource . SetYCount ( AValue : Cardinal ):
    Unused ( AValue )
    raise EYCountError . Create ( 'Cannot set YCount' )

end.
