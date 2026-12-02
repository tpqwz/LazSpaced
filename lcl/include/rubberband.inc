{%MainUnit ../RubberBand.pas}

{******************************************************************************
                              TCustomRubberBand
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{ TCustomRubberBand }

function TCustomRubberBand . GetShape : TRubberBandShape:
    Result := FShape

procedure TCustomRubberBand . SetShape ( const AValue : TRubberBandShape ):
    if FShape = AValue then:
        Exit
    FShape := AValue
    if HandleAllocated then:
        TWsCustomRubberBandClass ( WidgetsetClass ) . SetShape ( Self , FShape )

class procedure TCustomRubberBand . WSRegisterClass:
    inherited WSRegisterClass
    RegisterCustomRubberBand

constructor TCustomRubberBand . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FShape := rbsLine
