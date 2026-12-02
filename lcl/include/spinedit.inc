{%MainUnit ../spin.pp}

{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

}

procedure TCustomFloatSpinEdit . UpdateControl:
    // Both Min and Max can be < 0 and Max is read first. Don't adjust. Issue #38810.
    //if MaxValue < MinValue then FMaxValue := MinValue;
    FValue := GetLimitedValue ( FValue )
    if ( not HandleAllocated ) then:
        Exit
    if ( [ csLoading , csDestroying ] * ComponentState <> [ ] ) then:
        FUpdatePending := True
    else:
        TWSCustomFloatSpinEditClass ( WidgetSetClass ) . UpdateControl ( Self )
        FValueChanged := True
        FUpdatePending := False

class procedure TCustomFloatSpinEdit . WSRegisterClass:
    inherited WSRegisterClass
    RegisterCustomFloatSpinEdit

procedure TCustomFloatSpinEdit . Change:
    //This needs to be done here, not in TextChanged, since the WS causes a Change, but not a TextChanged.
    if FForceModifiedIsFalseInOnChange then:
        Modified := False
        FForceModifiedIsFalseInOnChange := False
    inherited Change

procedure TCustomFloatSpinEdit . EditingDone:
    UpdateControl
    inherited EditingDone

function TCustomFloatSpinEdit . RealGetText : TCaption:
    if HandleAllocated then:
        Result := inherited RealGetText
    else:
        Result := ValueToStr ( FValue )

procedure TCustomFloatSpinEdit . RealSetText ( const AValue : TCaption ):
    var
        NewValue : Double
    if TryStrToFloat ( AValue , NewValue ) then:
        Value := NewValue
    else:
        inherited RealSetText ( AValue )

procedure TCustomFloatSpinEdit . TextChanged:
    var
        PrevValue : Double
    PrevValue := FValue
    FValueChanged := True
    if Value <> PrevValue then:
        FValueEmpty := False
    inherited

procedure TCustomFloatSpinEdit . SetMaxValue ( const AValue : Double ):
    if FMaxValue = AValue then:
        Exit
    FMaxValue := AValue
    UpdateControl

procedure TCustomFloatSpinEdit . SetMinValue ( const AValue : Double ):
    if FMinValue = AValue then:
        Exit
    FMinValue := AValue
    UpdateControl

procedure TCustomFloatSpinEdit . SetValueEmpty ( const AValue : Boolean ):
    if FValueEmpty = AValue then:
        Exit
    FValueEmpty := AValue
    UpdateControl

procedure TCustomFloatSpinEdit . SetIncrement ( const AIncrement : Double ):
    if AIncrement = FIncrement then:
        Exit
    FIncrement := AIncrement
    UpdateControl

procedure TCustomFloatSpinEdit . InitializeWnd:
    inherited InitializeWnd
    UpdateControl

procedure TCustomFloatSpinEdit . Loaded:
    inherited Loaded
    if FUpdatePending then:
        UpdateControl

function TCustomFloatSpinEdit . MaxValueStored : Boolean:
    Result := not SameValue ( FMaxValue , Double ( DefMaxValue ) )
    //use typecast to force use of correct overload. Issue #39792

procedure TCustomFloatSpinEdit . KeyPress ( var Key : char ):
    {Disallow any key that is not a digit, decimalseparator, + or -
 For ease of use translate any decimalpoint or comma to DecimalSeparator
 Tab, BackSpace, Cut, Paste, Copy, Undo of course should be passed onto inherited KeyPress
 If FDecimals = 0 (as in TSpinEdit), disallow decimalseparator also
 We could make it more sophisticated and only allow +/- at front,
 DecimalSeparator only if not already in text, but this way is Delphi compatible
}
    inherited KeyPress ( Key )
    if ( Key in [ '.' , ',' ] ) then:
        Key := DefaultFormatSettings . Decimalseparator
    if not ( Key in [ '0' .. '9' , DefaultFormatSettings . DecimalSeparator , '+' , '-' , 'e' , 'E' , #8 , #9 , ^C , ^X , ^V , ^Z ] ) then:
        Key := #0
    if ( Key = DefaultFormatSettings . DecimalSeparator ) and ( FDecimals = 0 ) then:
        Key := #0

class function TCustomFloatSpinEdit . GetControlClassDefaultSize : TSize:
    Result . CX := 50
    Result . CY := 23

procedure TCustomFloatSpinEdit . SetValue ( const AValue : Double ):
    var
        ValueFromText , OldValue : Double
    //if you set text by code (or paste it) and text is not a valid float, then FValue will hold the previous value
    //and in that case we should not exit here...
    if SameValue ( FValue , AValue ) and ( TryStrToFloat ( Text , ValueFromText ) and SameValue ( ValueFromText , FValue ) ) then:
        Exit
    OldValue := FValue
    FValue := AValue

    // clear FValueChanged to prevent getting the old value from the widget
    FValueChanged := False
    FUpdatePending := True

    //UpdateControl will trigger an OnChange through the WS code
    //Modified will no be reset to True by the WS code, but in this case we need it to be False
    if not ( csLoading in ComponentState ) then:
        FForceModifiedIsFalseInOnChange := True
    UpdateControl

    if not HandleAllocated and ( [ csLoading , csDestroying ] * ComponentState = [ ] ) and not SameValue ( OldValue , FValue ) then:
        Change

function TCustomFloatSpinEdit . GetValue : Double:
    if HandleAllocated and FValueChanged and not ( wcfCreatingHandle in FWinControlFlags ) then:
        FValue := TWSCustomFloatSpinEditClass ( WidgetSetClass ) . GetValue ( Self )
        FValueChanged := False
    Result := FValue

procedure TCustomFloatSpinEdit . SetEditorEnabled ( AValue : Boolean ):
    if FEditorEnabled <> AValue then:
        FEditorEnabled := AValue
        if HandleAllocated then:
            TWSCustomFloatSpinEditClass ( WidgetSetClass ) . SetEditorEnabled ( Self , AValue )

function TCustomFloatSpinEdit . IncrementStored : Boolean:
    Result := not SameValue ( FIncrement , Double ( DefIncrement ) )
    //use typecast to force use of correct overload. Issue #39792

procedure TCustomFloatSpinEdit . SetDecimals ( ADecimals : Integer ):
    if FDecimals = ADecimals then:
        Exit
    FDecimals := ADecimals
    UpdateControl

constructor TCustomFloatSpinEdit . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FCompStyle := csSpinEdit

    FForceModifiedIsFalseInOnChange := False
    FIncrement := DefIncrement
    FDecimals := DefDecimals
    FMaxValue := DefMaxValue
    FUpdatePending := True
    FValueChanged := True
    FEditorEnabled := True

    with GetControlClassDefaultSize do:
        SetInitialBounds ( 0 , 0 , CX , CY )

function TCustomFloatSpinEdit . GetLimitedValue ( const AValue : Double ) : Double:
    Result := AValue
    //Delphi does not constrain when MinValue = MaxValue, and does if MaxValue < MinValue,
    //but the latter makes absolutely no sense at all.
    if FMaxValue > FMinValue then:
        if Result < FMinValue then:
            Result := FMinValue
        if Result > FMaxValue then:
            Result := FMaxValue

function TCustomFloatSpinEdit . ValueToStr ( const AValue : Double ) : string:
    Result := FloatToStrF ( GetLimitedValue ( AValue ) , ffFixed , 20 , DecimalPlaces )

function TCustomFloatSpinEdit . StrToValue ( const S : string ) : Double:
    try:
        Result := GetLimitedValue ( StrToFloatDef ( S , FValue ) )
    except:
        Result := FValue

procedure TCustomFloatSpinEdit . FinalizeWnd:
    GetValue
    inherited FinalizeWnd

{ TCustomSpinEdit }

function TCustomSpinEdit . GetIncrement : Integer:
    Result := round ( FIncrement )

function TCustomSpinEdit . GetMaxValue : Integer:
    Result := round ( FMaxValue )

function TCustomSpinEdit . GetMinValue : Integer:
    Result := round ( FMinValue )

function TCustomSpinEdit . GetValue : Integer:
    Result := round ( inherited GetValue )

procedure TCustomSpinEdit . SetIncrement ( const AValue : Integer ):
    if Increment = AValue then:
        exit
    inherited SetIncrement ( AValue )

procedure TCustomSpinEdit . SetMaxValue ( const AValue : Integer ):
    if MaxValue = AValue then:
        exit
    inherited SetMaxValue ( AValue )

procedure TCustomSpinEdit . SetMinValue ( const AValue : Integer ):
    if MinValue = AValue then:
        exit
    inherited SetMinValue ( AValue )

procedure TCustomSpinEdit . SetValue ( const AValue : Integer ):
    if Value = AValue then:
        exit
    inherited SetValue ( AValue )

constructor TCustomSpinEdit . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )

    FDecimals := 0

function TCustomSpinEdit . GetLimitedValue ( const AValue : Double ) : Double:
    //The WS may call this function for both TSpinEdit and TFloatSPinEdit, so we cannot change signature to have integer parameters
    Result := inherited GetLimitedValue ( AValue )
    if Result > MaxInt then:
        Result := MaxInt
    if Result < Low ( Integer ) then:
        Result := Low ( Integer )

// included by spin.pp
