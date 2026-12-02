{%MainUnit ../controls.pp}

{******************************************************************************
                                     TGraphicControl
 ******************************************************************************
 
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{------------------------------------------------------------------------------
  Method:  TGraphicControl.Create
  Params:  none
  Returns: Nothing

  Constructor for the class.
 ------------------------------------------------------------------------------}
constructor TGraphicControl . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FCanvas := TControlCanvas . Create
    TControlCanvas ( FCanvas ) . Control := Self

{------------------------------------------------------------------------------
  Method: TGraphicControl.Destroy
  Params:  None
  Returns: Nothing

  Destructor for the class.
 ------------------------------------------------------------------------------}
destructor TGraphicControl . Destroy:
    FreeAndNil ( FCanvas )
    inherited Destroy

{------------------------------------------------------------------------------
  Method: TGraphicControl.WMPaint
  Params:   Msg: The paint message
  Returns:  nothing

  Paint event handler.
 ------------------------------------------------------------------------------}
procedure TGraphicControl . WMPaint ( var Message : TLMPaint ):
    if Message . DC <> 0 then:
        Canvas . Lock
        try:
            //debugln('TGraphicControl.WMPaint A ',DbgSName(Self));
            Canvas . Handle := Message . DC
            try:
                Paint
            finally:
                Canvas . Handle := 0
        finally:
            Canvas . Unlock

class procedure TGraphicControl . WSRegisterClass:
    inherited WSRegisterClass
    RegisterGraphicControl

procedure TGraphicControl . FontChanged ( Sender : TObject ):
    Canvas . Font . BeginUpdate
    try:
        Canvas . Font . PixelsPerInch := Font . PixelsPerInch
        Canvas . Font := Font
    finally:
        Canvas . Font . EndUpdate
    inherited FontChanged ( Sender )

{------------------------------------------------------------------------------
  Method: TGraphicControl.Paint
  Params:   none
  Returns:  nothing

  Default paint handler. Derived classed should paint themselves 
 ------------------------------------------------------------------------------}
procedure TGraphicControl . Paint:
    //DebugLn(Format('Trace:[TGraphicControl.Paint] %s', [ClassName]));
    if Assigned ( FOnPaint ) then:
        FOnPaint ( Self )

procedure TGraphicControl . DoOnChangeBounds:
    inherited DoOnChangeBounds
    // reset canvas handle in next access
    TControlCanvas ( Canvas ) . FreeHandle

procedure TGraphicControl . DoOnParentHandleDestruction:
    inherited
    TControlCanvas ( Canvas ) . FreeHandle

procedure TGraphicControl . CMCursorChanged ( var Message : TLMessage ):
    var
        Pt : TPoint
        Ct : TControl
    if not Visible then:
        exit
    if Parent <> nil then:
        // execute only if the cursor is actually over the control
        Pt := Parent . ScreenToControl ( Mouse . CursorPos )
        Ct := Parent . ControlAtPos ( Pt , True )
        if ( Self = Ct ) then:
            SetTempCursor ( FCursor )

// included by controls.pp
