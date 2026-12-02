{%MainUnit ../controls.pp}
{******************************************************************************
                                     TControlCanvas
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{------------------------------------------------------------------------------
  Method:  TControlCanvas.SetControl
  Params:  AControl: The control this canvas belongs to
  Returns: Nothing

  Sets the owner of this canvas
 ------------------------------------------------------------------------------}
procedure TControlCanvas . SetControl ( AControl : TControl ):
    if FControl <> AControl then:
        FreeHandle
        FControl := AControl

function TControlCanvas . GetDefaultColor ( const ADefaultColorType : TDefaultColorType ) : TColor:
    if Assigned ( FControl ) then:
        Result := FControl . GetDefaultColor ( ADefaultColorType )
    else:
        Result := inherited GetDefaultColor ( ADefaultColorType )

{------------------------------------------------------------------------------
  Method: TControlCanvas.Create
  Params:  none
  Returns: Nothing

  Constructor for the class.
 ------------------------------------------------------------------------------}
constructor TControlCanvas . Create:
    inherited Create
    FDeviceContext := 0
    FControl := nil
    FWindowHandle := 0

{------------------------------------------------------------------------------
  Method: TControlCanvas.Destroy
  Params:  None
  Returns: Nothing

  Destructor for the class.
 ------------------------------------------------------------------------------}
destructor TControlCanvas . Destroy:
    FreeHandle
    inherited Destroy

{------------------------------------------------------------------------------
  Method:  TControlCanvas.CreateHandle
  Params:  None
  Returns: Nothing

  Creates the handle ( = object).
 ------------------------------------------------------------------------------}
procedure TControlCanvas . CreateHandle:
    var
        WinControl : TWinControl
    //DebugLn('[TControlCanvas.CreateHandle] ',FControl<>nil,' DC=',DbgS(FDeviceContext,8),' WinHandle=',DbgS(FWindowHandle,8));
    if FControl = nil then:
        inherited CreateHandle
    else:
        {$IFDEF VerboseCanvas}
        if not ControlIsPainting and ( WidgetSet . GetLCLCapability ( lcCanDrawOutsideOnPaint ) = LCL_CAPABILITY_NO ) then:
            debugln ( [ 'TControlCanvas.CreateHandle WARNING: accessing the canvas of ' + DbgSName ( FControl ) + ' is not supported outside of paint message' ] )
        {$ENDIF}
        if ( FDeviceContext = 0 ) then:
            // access to window handle can cause another TControlCanvas.CreateHandle
            // as result we get a resource leak. To prevent this require handle before
            // accessing it
            if FControl is TWinControl then:
                WinControl := TWinControl ( FControl )
            else:
                WinControl := FControl . Parent
            WinControl . HandleNeeded

            // important: keep the condition here again because
            // CreateWnd (called via WinControl.HandleNeeded above) could execute
            // this function again and thus allocate FDeviceContext twice
            // resulting in a memory leak
            if FDeviceContext = 0 then:
                // store the handle locally since  we need it to check (and do not
                // want to fire creation events)
                FDeviceContext := FControl . GetDeviceContext ( FWindowHandle )
        Handle := FDeviceContext

{------------------------------------------------------------------------------
  Method:  TControlCanvas.FreeHandle
  Params:  None
  Returns: Nothing

  Frees the handle
 ------------------------------------------------------------------------------}
procedure TControlCanvas . FreeHandle:
    inherited
    if FDeviceContext <> 0 then:
        ReleaseDC ( FWindowHandle , FDeviceContext )
        FDeviceContext := 0

function TControlCanvas . ControlIsPainting : boolean:
    Result := Assigned ( FControl ) and FControl . IsProcessingPaintMsg
