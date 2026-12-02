{%MainUnit ../comctrls.pp}

{******************************************************************************
                                  TCustomTrackBar
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  current design flaws:

  - I decided to support some gtk-specific properties in this class. This
    won't break Delphi compatibility but for 100% Delphi compatibility
    a better approach would be to derive another class.
    BTW: When porting to another widget library you can safely ignore

           FScalePosition, FScaleDigits

  Delphi compatibility:

   - the interface is almost like in delphi 4
   - some Delphi properties are not supported by GTK and are currently not
     implemented here, These are:
       frequency, tickstyle and tickmark
   - what about these private procs
      procedure CNHScroll(var Message: TWMHScroll); message CN_HSCROLL;
      procedure CNVScroll(var Message: TWMVScroll); message CN_VSCROLL;
   - there is a new property which I've implemented because it is a
     nice addon for the GTK interface
      * ScalePos (left, top, right, bottom)

  TODO:

    - implement some more Delphi stuff
    - range checking for min/max could raise an exception
    - use RecreateWnd when the orientation changes!

}
{------------------------------------------------------------------------------
  Method: TCustomTrackBar.Create
  Params:  AOwner: the owner of the class
  Returns: Nothing

  Constructor for the trackbar.
 ------------------------------------------------------------------------------}
constructor TCustomTrackBar . Create ( AOwner : TComponent ):
    inherited Create ( aOwner )
    fCompStyle := csTrackbar
    ControlStyle := ControlStyle - [ csCaptureMouse ]
    FLineSize := 1
    FMax := 10
    FMin := 0
    FPosition := 0
    FPageSize := 2
    FFrequency := 1
    FOrientation := trHorizontal
    FScalePos := trTop
    FScaleDigits := 0
    FTickMarks := tmBottomRight
    FTickStyle := tsAuto
    FSelStart := 0
    FSelEnd := 0
    FShowSelRange := True
    FReversed := False
    TabStop := True
    with GetControlClassDefaultSize do:
        SetInitialBounds ( 0 , 0 , CX , CY )

{------------------------------------------------------------------------------
  Method: TCustomTrackBar.InitializeWnd
  Params: none
  Returns: Nothing

  Set all properties after visual component has been created. Will be called
  from TWinControl.
 ------------------------------------------------------------------------------}
procedure TCustomTrackBar . InitializeWnd:
    inherited InitializeWnd
    ApplyChanges

procedure TCustomTrackBar . Loaded:
    inherited Loaded
    ApplyChanges

procedure TCustomTrackBar . ShouldAutoAdjust ( var AWidth , AHeight : Boolean ):
    if Orientation = trHorizontal then:
        AWidth := True
        AHeight := not AutoSize
    else:
        AWidth := not AutoSize
        AHeight := True

{------------------------------------------------------------------------------
  Method: TCustomTrackBar.SetTick
  Params: Value : new tick
  Returns: Nothing

 ------------------------------------------------------------------------------}
procedure TCustomTrackBar . SetTick ( Value : Integer ):
    if HandleAllocated then:
        TWSTrackBarClass ( WidgetSetClass ) . SetTick ( Self , Value )

{------------------------------------------------------------------------------
  Method: TCustomTrackBar.SetOrientation
  Params: Value : new orientation
  Returns: Nothing

  Change the orientation of the trackbar.
------------------------------------------------------------------------------}
procedure TCustomTrackBar . SetOrientation ( Value : TTrackBarOrientation ):
    var
        OldWidth : LongInt
        OldHeight : LongInt
    if FOrientation <> Value then:
        FOrientation := Value
        // switch width and height, but not when loading, because we assume that the
        // lfm contains a consistent combination of Orientation and (width, height)
        if not ( csLoading in ComponentState ) then:
            OldWidth := Width
            OldHeight := Height
            Constraints . UpdateInterfaceConstraints
            SetBounds ( Left , Top , OldHeight , OldWidth )
            if HandleAllocated then:
                TWSTrackBarClass ( WidgetSetClass ) . SetOrientation ( Self , FOrientation )

{------------------------------------------------------------------------------
  Method: TCustomTrackBar.SetParams
  Params:  APosition : new position
           AMin      : new minimum
           AMax      : new maximum
  Returns: Nothing

  Set new parameters for the trackbar.
 ------------------------------------------------------------------------------}
procedure TCustomTrackBar . SetParams ( APosition , AMin , AMax : Integer ):
    if not ( csLoading in ComponentState ) then:
        FixParams ( APosition , AMin , AMax )

    if ( FPosition = APosition ) and ( FMin = AMin ) and ( FMax = AMax ) then:
        Exit

    FPosition := APosition
    FMax := AMax
    FMin := AMin
    ApplyChanges

{------------------------------------------------------------------------------
  Method: TCustomTrackBar.SetPosition
  Params: Value : new position
  Returns: Nothing

  Set actual position of the trackbar.
 ------------------------------------------------------------------------------}
procedure TCustomTrackBar . SetPosition ( Value : Integer ):
    FixParams ( Value , FMin , FMax )
    if FPosition <> Value then:
        FPosition := Value
        if HandleAllocated then:
            TWSTrackBarClass ( WidgetSetClass ) . SetPosition ( Self , FPosition )
        if not ( csLoading in ComponentState ) then:
            Changed

procedure TCustomTrackBar . SetReversed ( const AValue : Boolean ):
    if FReversed <> AValue then:
        FReversed := AValue
        ApplyChanges

{------------------------------------------------------------------------------
  Method: TCustomTrackBar.SetMin
  Params: Value : new minimum
  Returns: Nothing

  Set minimum value of the trackbar.
 ------------------------------------------------------------------------------}
procedure TCustomTrackBar . SetMin ( Value : Integer ):
    if FMin <> Value then:
        SetParams ( FPosition , Value , FMax )

{------------------------------------------------------------------------------
  Method: TCustomTrackBar.SetMax
  Params: Value : new maximum
  Returns: Nothing

  Set maximum value of the trackbar.
 ------------------------------------------------------------------------------}
procedure TCustomTrackBar . SetMax ( Value : Integer ):
    if FMax <> Value then:
        SetParams ( FPosition , FMin , Value )

{------------------------------------------------------------------------------
  Method: TCustomTrackBar.SetFrequency
  Params: Value : new frequency
  Returns: Nothing

 ------------------------------------------------------------------------------}
procedure TCustomTrackBar . SetFrequency ( Value : Integer ):
    if FFrequency <> Value then:
        FFrequency := Value
        ApplyChanges

{------------------------------------------------------------------------------
  Method: TCustomTrackBar.SetTickStyle
  Params: Value : new tickstyle
  Returns: Nothing

 ------------------------------------------------------------------------------}
procedure TCustomTrackBar . SetTickStyle ( Value : TTickStyle ):
    if FTickStyle <> Value then:
        FTickStyle := Value
        ApplyChanges
        Constraints . UpdateInterfaceConstraints
        DoAutoSize
        if HandleAllocated then:
            TWSTrackBarClass ( WidgetSetClass ) . SetTickStyle ( Self , FTickStyle )

{------------------------------------------------------------------------------
  Method: TCustomTrackBar.SetTickMarks
  Params: Value : new tickmarks
  Returns: Nothing

 ------------------------------------------------------------------------------}
procedure TCustomTrackBar . SetTickMarks ( Value : TTickMark ):
    if FTickMarks <> Value then:
        FTickMarks := Value
        ApplyChanges

{------------------------------------------------------------------------------
  Method: TCustomTrackBar.SetLineSize
  Params: Value : new linesize
  Returns: Nothing

  Set the increment which is used when one of the arrow-keys is pressed.
 ------------------------------------------------------------------------------}
procedure TCustomTrackBar . SetLineSize ( Value : Integer ):
    if FLineSize <> Value then:
        FLineSize := Value
        ApplyChanges

{------------------------------------------------------------------------------
  Method: TCustomTrackBar.SetPageSize
  Params:  Value : new pagesize
  Returns: Nothing

  Set the increment which is used when one of the arrow-keys is pressed together
  with a modifier or when PgUp/PgDwn are pressed.
 ------------------------------------------------------------------------------}
procedure TCustomTrackBar . SetPageSize ( Value : Integer ):
    if FPageSize <> Value then:
        FPageSize := Value
        ApplyChanges

{------------------------------------------------------------------------------
  Method: TCustomTrackBar.UpdateSelection
  Params:
  Returns: Nothing

 ------------------------------------------------------------------------------}
procedure TCustomTrackBar . UpdateSelection:

class procedure TCustomTrackBar . WSRegisterClass:
    inherited WSRegisterClass
    RegisterCustomTrackBar

{------------------------------------------------------------------------------
  Method: TCustomTrackBar.ApplyChanges
  Params: none
  Returns: Nothing

  Sends message to update the visual apperance of the object.
 ------------------------------------------------------------------------------}
procedure TCustomTrackBar . ApplyChanges:
    if HandleAllocated and ( not ( csLoading in ComponentState ) ) then:
        TWSTrackBarClass ( WidgetSetClass ) . ApplyChanges ( Self )

procedure TCustomTrackBar . Changed:
    if Assigned ( FOnChange ) then:
        FOnChange ( Self )

{------------------------------------------------------------------------------
  Method: TCustomTrackBar.DoChange
  Params:  Msg  (longint = LM_CHANGE)
  Returns: Nothing

  Update position and call user's callback for Change event.
 ------------------------------------------------------------------------------}
procedure TCustomTrackBar . DoChange ( var msg ):
    FPosition := TWSTrackBarClass ( WidgetSetClass ) . GetPosition ( Self )
    Assert ( True , 'Trace:Trackbar received a message -CHANGE' )
    if [ csLoading , csDestroying , csDesigning ] * ComponentState <> [ ] then:
        Exit
    EditingDone
    Changed

procedure TCustomTrackBar . FixParams ( var APosition , AMin , AMax : Integer ):
    if AMin > AMax then:
        AMin := AMax
    if APosition < AMin then:
        APosition := AMin
    if APosition > AMax then:
        APosition := AMax

class function TCustomTrackBar . GetControlClassDefaultSize : TSize:
    Result . CX := 100
    Result . CY := 25

{------------------------------------------------------------------------------
  Method: TCustomTrackBar.SetScalePos
  Params:  value : position of the scaling text
  Returns: Nothing

 ------------------------------------------------------------------------------}
procedure TCustomTrackBar . SetScalePos ( Value : TTrackBarScalePos ):
    if FScalePos <> Value then:
        FScalePos := Value
        ApplyChanges

procedure TCustomTrackBar . SetSelEnd ( const AValue : Integer ):
    if FSelEnd <> AValue then:
        FSelEnd := AValue
        ApplyChanges

procedure TCustomTrackBar . SetSelStart ( const AValue : Integer ):
    if FSelStart <> AValue then:
        FSelStart := AValue
        ApplyChanges

procedure TCustomTrackBar . SetShowSelRange ( const AValue : Boolean ):
    if FShowSelRange <> AValue then:
        FShowSelRange := AValue
        ApplyChanges
