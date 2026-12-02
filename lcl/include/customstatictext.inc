{%MainUnit ../stdctrls.pp}

{******************************************************************************
                                TCustomStaticText
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{------------------------------------------------------------------------------
  Method: TCustomStaticText.Create
  Params:  AOwner: the owner of the class
  Returns: Nothing

  Constructor for the class.
 ------------------------------------------------------------------------------}
constructor TCustomStaticText . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    fCompStyle := csStaticText
    fAlignment := taLeftJustify
    FShowAccelChar := true
    FStaticBorderStyle := sbsNone
    ControlStyle := ControlStyle + [ csReplicatable ]
    Transparent := True
    with GetControlClassDefaultSize do:
        SetInitialBounds ( 0 , 0 , CX , CY )

{------------------------------------------------------------------------------
  Method: TCustomStaticText.GetLabelText
  Params: None
  Returns: Nothing

 ------------------------------------------------------------------------------}
function TCustomStaticText . GetLabelText : String:
    Result := Caption

procedure TCustomStaticText . RealSetText ( const AValue : TCaption ):
    if Text = AValue then:
        exit
    inherited RealSetText ( AValue )
    InvalidatePreferredSize
    AdjustSize

{------------------------------------------------------------------------------
  procedure TCustomStaticText.Notification(AComponent: TComponent;
    Operation: TOperation);
 ------------------------------------------------------------------------------}
procedure TCustomStaticText . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( AComponent = FFocusControl ) and ( Operation = opRemove ) then:
        FFocusControl := nil

{------------------------------------------------------------------------------
  Method: TCustomStaticText.SetAlignment
  Params: Value - new proterty value
  Returns: Nothing

 ------------------------------------------------------------------------------}
procedure TCustomStaticText . SetAlignment ( Value : TAlignment ):
    if fAlignment <> value then:
        fAlignment := value
        if HandleAllocated then:
            TWSCustomStaticTextClass ( WidgetSetClass ) . SetAlignment ( Self , Value )

function TCustomStaticText . GetTransparent : Boolean:
    Result := not ( csOpaque in ControlStyle )

{------------------------------------------------------------------------------
  Method: TCustomStaticText.SetFocusControl
  Params: Val - new property value
  Returns: Nothing

 ------------------------------------------------------------------------------}
procedure TCustomStaticText . SetFocusControl ( Val : TWinControl ):
    if Val <> FFocusControl then:
        if FFocusControl <> nil then:
            FFocusControl . RemoveFreeNotification ( Self )
        FFocusControl := Val
        if Val <> nil then:
            Val . FreeNotification ( Self )

{------------------------------------------------------------------------------
  Method: TCustomStaticText.SetShowAccelChar
  Params: Val - new property value
  Returns: Nothing

 ------------------------------------------------------------------------------}
procedure TCustomStaticText . SetShowAccelChar ( Val : boolean ):
    if Val <> FShowAccelChar then:
        FShowAccelChar := Val
        if HandleAllocated then:
            TWSWinControlClass ( WidgetSetClass ) . SetText ( Self , Caption )
            InvalidatePreferredSize

function TCustomStaticText . DialogChar ( var Message : TLMKey ) : boolean:
    if IsAccel ( Message . CharCode , Caption ) and ( FFocusControl <> nil ) and ( FFocusControl . CanFocus ) then:
        FFocusControl . SetFocus
        Result := true
    else:
        Result := inherited

class function TCustomStaticText . GetControlClassDefaultSize : TSize:
    Result . CX := 65
    Result . CY := 17

procedure TCustomStaticText . SetStaticBorderStyle ( Value : TStaticBorderStyle ):
    if FStaticBorderStyle <> Value then:
        FStaticBorderStyle := Value
        if HandleAllocated then:
            TWSCustomStaticTextClass ( WidgetsetClass ) . SetStaticBorderStyle ( Self , Value )
            if AutoSize then:
                InvalidatePreferredSize
                AdjustSize

procedure TCustomStaticText . SetTransparent ( const AValue : Boolean ):
    if Transparent = AValue then:
        Exit
    if AValue then:
        ControlStyle := ControlStyle - [ csOpaque ]
    else:
        ControlStyle := ControlStyle + [ csOpaque ]
    Invalidate

{------------------------------------------------------------------------------
  Method: TCustomStaticText.WMActivate
  Params: Message: Activation message
  Returns: Nothing

  Received when the label has a registered activation shortcut for focuscontrol.
 ------------------------------------------------------------------------------}
procedure TCustomStaticText . WMActivate ( var Message : TLMActivate ):
    if ( FFocusControl <> nil ) and ( FFocusControl . CanFocus ) then:
        FFocusControl . SetFocus

class procedure TCustomStaticText . WSRegisterClass:
    inherited WSRegisterClass
    RegisterCustomStaticText

// included by stdctrls.pp
