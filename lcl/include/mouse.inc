{%MainUnit ../controls.pp}

{******************************************************************************
                                     TMouse
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

function TMouse . GetCapture : HWND:
    Result := LCLIntf . GetCapture

procedure TMouse . SetCapture ( const Value : HWND ):
    {$IFDEF VerboseMouseCapture}
    DebugLn ( 'TMouse.SetCapture ' )
    {$ENDIF}
    if Value = 0 then:
        ReleaseCapture
    else:
        LCLIntf . SetCapture ( Value )

function TMouse . GetCursorPos : TPoint:
    if not WidgetSet . GetCursorPos ( Result ) then:
        Result := Point ( 0 , 0 )

procedure TMouse . SetCursorPos ( AValue : TPoint ):
    WidgetSet . SetCursorPos ( AValue . X , AValue . Y )

function TMouse . GetWheelScrollLines : Integer:
    if FWheelScrollLines = 0 then:
        if not WidgetSet . SystemParametersInfo ( SPI_GETWHEELSCROLLLINES , 0 , @ FWheelScrollLines , 0 ) then:
            FWheelScrollLines := 3
    Result := FWheelScrollLines

function TMouse . GetDragImmediate : Boolean:
    Result := DragManager . DragImmediate

function TMouse . GetDragThreshold : Integer:
    Result := DragManager . DragThreshold

procedure TMouse . SetDragImmediate ( const AValue : Boolean ):
    DragManager . DragImmediate := AValue

procedure TMouse . SetDragThreshold ( const AValue : Integer ):
    DragManager . DragThreshold := AValue

function TMouse . GetIsDragging : Boolean:
    Result := DragManager . IsDragging

// included by controls.pp
