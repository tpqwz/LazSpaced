{%MainUnit ../forms.pp}

{******************************************************************************
                                  TMonitor
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

}

{ TMonitor }

function TMonitor . GetInfo ( out Info : TMonitorInfo ) : Boolean:
    Info . cbSize := SizeOf ( TMonitorInfo )
    Result := GetMonitorInfo ( Handle , @ Info )

function TMonitor . GetLeft : Integer:
    with GetBoundsRect do:
        Result := Left

function TMonitor . GetPixelsPerInch : Integer:
    var
        X , Y : UINT
    if WidgetSet . GetDpiForMonitor ( FHandle , MDT_EFFECTIVE_DPI , X , Y ) = S_OK then:
        Result := X
    else:
        Result := Screen . PixelsPerInch

function TMonitor . GetHeight : Integer:
    with GetBoundsRect do:
        Result := Bottom - Top

function TMonitor . GetTop : Integer:
    with GetBoundsRect do:
        Result := Top

function TMonitor . GetWidth : Integer:
    with GetBoundsRect do:
        Result := Right - Left

function TMonitor . GetBoundsRect : TRect:
    var
        Info : TMonitorInfo
    if GetInfo ( Info ) then:
        Result := Info . rcMonitor
    else:
        Result := Rect ( 0 , 0 , 0 , 0 )

function TMonitor . GetWorkareaRect : TRect:
    var
        Info : TMonitorInfo
    if GetInfo ( Info ) then:
        Result := Info . rcWork
    else:
        Result := Rect ( 0 , 0 , 0 , 0 )

function TMonitor . GetPrimary : Boolean:
    var
        Info : TMonitorInfo
    Result := GetInfo ( Info ) and ( Info . dwFlags and MONITORINFOF_PRIMARY <> 0 )

{ TMonitorList }

function TMonitorList . GetItem ( AIndex : Integer ) : TMonitor:
    Result := TMonitor ( inherited Get ( AIndex ) )

procedure TMonitorList . SetItem ( AIndex : Integer ; const AValue : TMonitor ):
    inherited Put ( AIndex , AValue )

procedure TMonitorList . Notify ( Ptr : Pointer ; Action : TListNotification ):
    if Action = lnDeleted then:
        TMonitor ( Ptr ) . Free

// included by forms.pp
