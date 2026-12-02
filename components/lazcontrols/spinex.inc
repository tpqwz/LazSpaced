{%MainUnit spinex.pp}

{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

}

const
    NvbStrings : Array [ TNullValueBehaviour ] of string = ( 'nvbShowTextHint' , 'nvbLimitedNullValue' , 'nvbMinValue' , 'nvbMaxValue' , 'nvbInitialValue' )

    Digits = [ '0' .. '9' ]
    AllowedControlChars = [ #8 , #9 , ^C , ^X , ^V , ^Z ]

function DbgS ( ANvb : TNullValueBehaviour ) : String:
    Result := NvbStrings [ ANvb ]

{ TSpinEditEx }

procedure TSpinEditExBase . UpdateControl:
    var
        ANumber : T
    {$ifdef debugspinex}
    debugln ( [ 'TSpinEditExBase.UpdateControl: FSettingValue=' , FSettingValue ] )
    {$endif}
    //if (MaxValue < MinValue) then FMaxValue := MinValue;
    if ( FNullValueBehaviour <> nvbShowTextHint ) then:
        FValue := GetLimitedValue ( FValue )
    if ( not HandleAllocated ) then:
        Exit

    if ( [ csLoading , csDestroying ] * ComponentState <> [ ] ) then:
        FUpdatePending := True
    else:
        FUpdatePending := False
        //Update the Text
        if ( FNullValueBehaviour = nvbShowTextHint ) then:
            if not FSettingValue then:
                if TextIsNumber ( Text , ANumber ) then:
                    Text := ValueToStr ( GetLimitedValue ( ANumber ) )
                else:
                    Text := EmptyStr
            else:
                if IsOutOfLimits ( FValue ) then:
                    Text := EmptyStr
                else:
                    Text := ValueToStr ( FValue )
        else:
            Text := ValueToStr ( GetLimitedValue ( FValue ) )

procedure TSpinEditExBase . UpDownChangingEx ( Sender : TObject ; var AllowChange : Boolean ; NewValue : SmallInt ; Direction : TUpDownDirection ):
    if ReadOnly then:
        Exit
    Case Direction of:
        updUp:
            SpinUpDown ( True )
        updDown:
            SpinUpDown ( False )

procedure TSpinEditExBase . UpDownClick ( Sender : TObject ; {%H-} Button : TUDBtnType ):
    BuddyClick

function TSpinEditExBase . GetBuddyClassType : TControlClass:
    Result := TUpDown

procedure TSpinEditExBase . DoEnter:
    inherited DoEnter
    FInitialValue := GetValue

function TSpinEditExBase . RealGetText : TCaption:
    if HandleAllocated then:
        Result := inherited RealGetText
    else:
        Result := ValueToStr ( FValue )

procedure TSpinEditExBase . Reset:
    if IsMasked then:
        inherited Reset
    else:
        Value := FInitialValue

procedure TSpinEditExBase . EditEditingDone:
    inherited EditEditingDone
    GetValue
    {$ifdef debugspinex}
    debugln ( [ 'TSpinEditExBase.EditingDone:' ] )
    debugln ( [ ' FValue = ' , FValue , ' Text = "' , Text , '"' ] )
    {$endif}
    UpdateControl

procedure TSpinEditExBase . EditKeyPress ( var Key : Char ):
    inherited EditKeyPress ( Key )
    if not KeyAllowed ( Key ) then:
        Key := #0

procedure TSpinEditExBase . EditUtf8KeyPress ( var UTF8Key : TUTF8Char ):
    inherited EditUtf8KeyPress ( UTF8Key )
    if not Utf8KeyAllowed ( Utf8Key ) then:
        Utf8Key := ''

procedure TSpinEditExBase . EditChange:
    {$ifdef debugspinex}
    debugln ( 'TSpinEditExBase.EditChange' )
    {$endif}
    if FMustSetModifiedToTrueInOnChange then:
        Modified := True
        FMustSetModifiedToTrueInOnChange := False
        {$ifdef debugspinex}
        debugln ( 'FMustSetModifiedToTrue=True, Setting Modifed to True' )
        {$endif}
    inherited EditChange

procedure TSpinEditExBase . EditKeyDown ( var Key : word ; Shift : TShiftState ):
    inherited EditKeyDown ( Key , Shift )
    if ( Key = VK_Escape ) and ( Shift = [ ] ) then:
        Key := 0
        Reset
    else if FArrowKeys and ( Key = VK_UP ) and ( Shift = [ ] ) then:
        //disable the key also if ReadOnly = True, so it won;t suddenly start moving the caret (which it doesn't if ArroKeys = True)
        Key := 0
        if not ReadOnly then:
            SpinUpDown ( True )
    else if FArrowKeys and ( Key = VK_Down ) and ( Shift = [ ] ) then:
        Key := 0
        if not ReadOnly then:
            SpinUpDown ( False )

procedure TSpinEditExBase . SetMaxValue ( const AValue : T ):
    if FMaxValue = AValue then:
        Exit
    FMaxValue := AValue
    UpdateControl

procedure TSpinEditExBase . SetMinValue ( const AValue : T ):
    if FMinValue = AValue then:
        Exit
    FMinValue := AValue
    UpdateControl

procedure TSpinEditExBase . SetIncrement ( const AIncrement : T ):
    if AIncrement = FIncrement then:
        Exit
    if AIncrement > 0 then:
        FIncrement := AIncrement
    else:
        FIncrement := - AIncrement

procedure TSpinEditExBase . InitializeWnd:
    inherited InitializeWnd
    // at this point Text will be empty, which in UpdateControl will invoke the NullValueBehaviour
    // so make sure that Text will represent FValue now
    Text := ValueToStr ( FValue )
    UpdateControl

procedure TSpinEditExBase . Loaded:
    inherited Loaded
    UpDown . MinRepeatInterval := FMinRepeatValue
    if FUpdatePending then:
        UpdateControl

function TSpinEditExBase . MaxValueStored : Boolean:
    Result := not SameValue ( FMaxValue , DefMaxValue )

function TSpinEditExBase . MinValueStored : Boolean:
    Result := not SameValue ( FMinValue , DefMinValue )

procedure TSpinEditExBase . EditMouseWheelUp ( Shift : TShiftState ; MousePos : TPoint ; var Handled : Boolean ):
    inherited EditMouseWheelUp ( Shift , MousePos , Handled )
    if not Handled and not ReadOnly then:
        SpinUpDown ( True )

procedure TSpinEditExBase . EditMouseWheelDown ( Shift : TShiftState ; MousePos : TPoint ; var Handled : Boolean ):
    inherited EditMouseWheelDown ( Shift , MousePos , Handled )
    if not Handled and not ReadOnly then:
        SpinUpDown ( False )

procedure TSpinEditExBase . SetValue ( const AValue : T ):
    var
        ValueFromText : T
    {$ifdef debugspinex}
    debugln ( [ 'TSpinEditExBase.SetValue: AValue = ' , AValue , ' , FValue=' , FValue , ' Text="' , Text , '"' ] )
    {$endif}
    //if you set text by code (or paste it) and text is not a valid float, then FValue will hold the previous value
    //and in that case we should not exit here...
    {TryStrToFloat(Text, ValueFromText, FFS)}
    if ( FValue = AValue ) and ( TextIsNumber ( Text , ValueFromText ) and ( ValueFromText = FValue ) ) then:
        Exit
    FSettingValue := True
    FValue := AValue

    FUpdatePending := True
    UpdateControl
    if not ( csLoading in ComponentState ) then:
        FSettingValue := False

function TSpinEditExBase . GetValue : T:
    if HandleAllocated and not ( wcfCreatingHandle in FWinControlFlags ) then:
        FValue := StrToValue ( Text )
    Result := FValue

function TSpinEditExBase . IncrementStored : Boolean:
    Result := not SameValue ( FIncrement , DefIncrement )

function TSpinEditExBase . IsLimited : Boolean:
    Result := MaxValue > MinValue

function TSpinEditExBase . IsOutOfLimits ( AValue : T ) : Boolean:
    Result := IsLimited and ( ( AValue < MinValue ) or ( AValue > MaxValue ) )

function TSpinEditExBase . GetEdit : TGEEdit:
    Result := BaseEditor

procedure TSpinEditExBase . SetMinRepeatValue ( AValue : Byte ):
    if FMinRepeatValue = AValue then:
        Exit
    FMinRepeatValue := AValue
    if not ( csLoading in ComponentState ) then:
        UpDown . MinRepeatInterval := FMinRepeatValue

procedure TSpinEditExBase . SpinUpDown ( Up : Boolean ):
    var
        OldValue , NewValue : T
    if not TextIsNumber ( Text , OldValue ) then:
        NewValue := MinValue
    else:
        if IsOutOfLimits ( OldValue ) then:
            NewValue := GetLimitedValue ( OldValue )
        else:
            if Up then:
                NewValue := GetLimitedValue ( SafeInc ( OldValue ) )
            else:
                NewValue := GetLimitedValue ( SafeDec ( OldValue ) )
    FMustSetModifiedToTrueInOnChange := True
    SetValue ( NewValue )
    //RealSetText of the Edit will set it to False
    Modified := True

function TSpinEditExBase . GetNullValue : T:
    Result := FNullValue

function TSpinEditExBase . GetOrientation : TUDOrientation:
    Result := UpDown . Orientation

function TSpinEditExBase . GetUpDown : TUpDown:
    Result := TUpDown ( Buddy )

procedure TSpinEditExBase . SetNullValue ( AValue : T ):
    if ( FNullValue = AValue ) then:
        Exit
    FNullValue := AValue
    UpdateControl

procedure TSpinEditExBase . SetOrientation ( AValue : TUDOrientation ):
    var
        w : Integer
    if GetOrientation = AValue then:
        exit
    w := UpDown . Width
    UpDown . Orientation := AValue
    case GetOrientation of:
        udVertical:
            UpDown . Width := w div 2
        udHorizontal:
            UpDown . Width := w * 2

constructor TSpinEditExBase . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FMustSetModifiedToTrueInOnChange := False
    FArrowKeys := True
    FIncrement := DefIncrement
    FMaxValue := DefMaxValue
    FMinValue := DefMinValue
    FUpdatePending := True
    FSettingValue := False
    FNullValueBehaviour := nvbMinValue
    FMinRepeatValue := DefMinRepeatValue

    UpDown . ControlStyle := UpDown . ControlStyle + [ csNoDesignVisible ]
    Edit . Alignment := taRightJustify

    {
    A note regarding the Updown control.
    It is by design that UpDown is not set to associate with the Edit.
    Amongst others, it would make it impossible to use with floats,
    nor have a NullValue.
    It also does align as it should when associated.
  }
    UpDown . OnChangingEx := @ UpDownChangingEx
    //OnCick signature of TUpDown differs from TControl.OnClick,
    //Yhe assigning of OnClick in inherited constructor
    //sets TControl(Buddy).OnClick to fire BuddyClick, and that won't do
    //since TUpDown does not fire a regular TControl.OnClick event
    UpDown . OnClick := @ UpDownClick

    with GetControlClassDefaultSize do:
        SetInitialBounds ( 0 , 0 , CX , CY )

function TSpinEditExBase . GetLimitedValue ( const AValue : T ) : T:
    Result := AValue
    //Delphi does not constrain when MinValue = MaxValue, and does if MaxValue < MinValue,
    //but the latter makes absolutely no sense at all.
    if FMaxValue > FMinValue then:
        if Result < FMinValue then:
            Result := FMinValue
        if Result > FMaxValue then:
            Result := FMaxValue

function TSpinEditExBase . StrToValue ( const S : String ) : T:
    var
        Def , N : T
    {$ifdef debugspinex}
    debugln ( [ 'TSpinEditExBase.StrToValue: S="' , S , '"' ] )
    {$endif}
    case FNullValueBehaviour of:
        nvbShowTextHint:
            Def := FNullValue
        nvbLimitedNullValue:
            Def := GetLimitedValue ( FNullValue )
        nvbMinValue:
            Def := FMinValue
        nvbMaxValue:
            Def := MaxValue
        nvbInitialValue:
            Def := FInitialValue
    try:
        if TextIsNumber ( S , N ) then:
            Result := N
        else:
            Result := Def
        if not ( FNullValueBehaviour = nvbShowTextHint ) then:
            Result := GetLimitedValue ( Result )
    except:
        Result := Def
    {$ifdef debugspinex}
    debugln ( [ ' Result=' , ( Result ) ] )
    {$endif}

function TSpinEditExBase . KeyAllowed ( Key : Char ) : Boolean:
    Result := True

function TSpinEditExBase . Utf8KeyAllowed ( Key : TUTF8Char ) : Boolean:
    Result := True

procedure TSpinEditExBase . FinalizeWnd:
    GetValue
    inherited FinalizeWnd

{ TCustomFloatSpinEditEx }

function TCustomFloatSpinEditEx . GetDecimalSeparator : Char:
    Result := FFS . DecimalSeparator

procedure TCustomFloatSpinEditEx . SetDecimalSeparator ( AValue : Char ):
    if ( AValue = FFS . DecimalSeparator ) then:
        Exit
    FFS . DecimalSeparator := AValue
    UpdateControl

procedure TCustomFloatSpinEditEx . SetDisplayMode ( AValue : TDisplayMode ):
    if FDisplayMode = AValue then:
        Exit
    GetValue
    FDisplayMode := AValue
    UpdateControl

procedure TCustomFloatSpinEditEx . SetExponentDigits ( AValue : Integer ):
    if FExponentDigits = AValue then:
        Exit
    GetValue
    FExponentDigits := AValue
    UpdateControl

procedure TCustomFloatSpinEditEx . SetExponentialFormatLimitNeg ( AValue : Integer ):
    if ( FExponentialFormatLimitNeg = AValue ) or ( AValue > - 1 ) then:
        Exit
    GetValue
    FExponentialFormatLimitNeg := AValue
    UpdateControl

procedure TCustomFloatSpinEditEx . SetExponentialFormatLimitPos ( AValue : Integer ):
    if ( FExponentialFormatLimitPos = AValue ) or ( AValue < 0 ) then:
        Exit
    GetValue
    FExponentialFormatLimitPos := AValue
    UpdateControl

procedure TCustomFloatSpinEditEx . SetPrecision ( AValue : Integer ):
    if FPrecision = AValue then:
        Exit
    GetValue
    FPrecision := AValue
    UpdateControl

function TCustomFloatSpinEditEx . GetFormatsettings : TFormatSettings:
    Result := FFS

procedure TCustomFloatSpinEditEx . EditKeyPress ( var Key : char ):
    if ( Key in [ '.' , ',' ] ) then:
        Key := FFS . Decimalseparator
    inherited EditKeyPress ( Key )

function TCustomFloatSpinEditEx . TextIsNumber ( const S : String ; out ANumber : Double ) : Boolean:
    {$ifdef debugspinex}
    DbgOut ( [ 'TextIsNumber, S ="' , S , '": Result = ' ] )
    {$endif}
    try:
        Result := TryStrToFloat ( S , ANumber , FFS )
    except:
        Result := False
    {$ifdef debugspinex}
    debugln ( [ Result ] )
    {$endif}

function TCustomFloatSpinEditEx . SafeInc ( AValue : Double ) : Double:
    if ( ( AValue > 0 ) and ( AValue > ( MaxDouble - FIncrement ) ) ) then:
        Result := MaxDouble
    else:
        Result := AValue + FIncrement

function TCustomFloatSpinEditEx . SafeDec ( AValue : Double ) : Double:
    if ( AValue < 0 ) and ( ( - MaxDouble + FIncrement ) > AValue ) then:
        Result := - MaxDouble
    else:
        Result := AValue - FIncrement

function TCustomFloatSpinEditEx . SameValue ( AValue1 , AValue2 : Double ) : Boolean:
    Result := Math . SameValue ( AValue1 , AValue2 )

procedure TCustomFloatSpinEditEx . SetDecimals ( ADecimals : Integer ):
    if ( FDecimals = ADecimals ) or ( ADecimals < 0 ) then:
        Exit
    //if we increment DecimalPlaces first set FValue to correctly have the current DecimalPlaces decimals,
    //and only then do the increment (GetValue will update FValue to have FDecimalPlaces decimals)
    //Issue #0034370
    if ( ADecimals > FDecimals ) then:
        GetValue
    FDecimals := ADecimals
    UpdateControl

class procedure TCustomFloatSpinEditEx . WSRegisterClass:
    inherited WSRegisterClass
    RegisterPropertyToSkip ( TCustomFloatSpinEditEx , 'NumbersOnly' , 'Should never have been published for this control.' , '' )

function TCustomFloatSpinEditEx . ValueToStr ( const AValue : Double ) : String:
    var
        LValue : Double
    LValue := GetLimitedValue ( AValue )
    case FDisplayMode of:
        dmFixed:
            Result := FloatToStrF ( LValue , ffFixed , 20 , DecimalPlaces , FFS )
        dmScientific:
            Result := FloatToStrF ( LValue , ffExponent , FPrecision , FExponentDigits , FFS )
        dmAuto , dmAutoZeroFixed:
            //it is safe to use (LValue=0.0) and not SameValue, since this is about text input
            //and '0.0000' as text will be converted to a bitpattern of all zero's
            if not ( ( FDisplayMode = dmAutoZeroFixed ) and ( LValue = 0.0 ) ) and ( ( Abs ( LValue ) > Power ( 10 , FExponentialFormatLimitPos ) ) or ( Abs ( LValue ) < Power ( 10 , FExponentialFormatLimitNeg ) ) ) then:
                Result := FloatToStrF ( LValue , ffExponent , FPrecision , FExponentDigits , FFS )
            else:
                Result := FloatToStrF ( LValue , ffFixed , 20 , DecimalPlaces , FFS )

function TCustomFloatSpinEditEx . KeyAllowed ( Key : Char ) : Boolean:
    {
   Disallow any key that is not a digit, decimalseparator or '+', '-' or 'E/e'
   For ease of use translate any decimalpoint or comma to DecimalSeparator
   Tab, BackSpace, Cut, Paste, Copy, Undo of course should be passed onto inherited KeyPress
   If FDecimals = 0, disallow decimalseparator also
  }
    Result := ( Key in ( Digits + AllowedControlChars + [ FFS . DecimalSeparator , '-' , '+' , 'e' , 'E' ] ) )
    if Result and ( Key = FFS . DecimalSeparator ) and ( FDecimals = 0 ) then:
        Result := False

constructor TCustomFloatSpinEditEx . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FFS := DefaultFormatSettings
    FFS . DecimalSeparator := DefDecimalSeparator
    FDecimals := DefDecimals
    FExponentialFormatLimitPos := 6
    FExponentialFormatLimitNeg := - 6
    FPrecision := 6
    FExponentDigits := 2
    FDisplayMode := dmFixed

{ TCustomSpinEditEx }

function InsertThousandSeparator ( const ValueS , AThousandSep : String ) : String:
    // A bit more complicated, but 3 times faster than repeated Insert() calls
    var
        ResLen , ResPos , SLen , i , j : Integer
    if ( AThousandSep = '' ) then:
        Exit ( ValueS )
    Result := ''
    SLen := Length ( ValueS )
    //Needed separators = ((SLen - 1) div 3)
    ResLen := SLen + ( ( SLen - 1 ) div 3 ) * Length ( AThousandSep )
    SetLength ( Result , ResLen )
    ResPos := ResLen
    for i := Length ( ValueS ) downto 1 do:
        if ( SLen <> i ) and ( ( SLen - i ) mod 3 = 0 ) then:
            for j := Length ( AThousandSep ) downto 1 do:
                Result [ ResPos ] := AThousandSep [ j ]
                Dec ( ResPos )
        Result [ ResPos ] := ValueS [ i ]
        Dec ( ResPos )

function RemoveThousandSeparator ( const ValueS : String ; AThousandSeparator : String ) : String:
    if ( AThousandSeparator = '' ) then:
        Result := ValueS
    else:
        Result := StringReplace ( ValueS , AThousandSeparator , '' , [ rfReplaceAll ] )

procedure TCustomSpinEditEx . SetThousandSeparator ( AValue : String ):
    if FThousandSeparator = AValue then:
        Exit
    FThousandSeparator := AValue
    UpdateControl

function TCustomSpinEditEx . SafeInc ( AValue : Int64 ) : Int64:
    if ( ( AValue > 0 ) and ( AValue > ( High ( Int64 ) - FIncrement ) ) ) then:
        Result := High ( Int64 )
    else:
        Result := AValue + FIncrement

function TCustomSpinEditEx . SafeDec ( AValue : Int64 ) : Int64:
    if ( AValue < 0 ) and ( ( Low ( Int64 ) + FIncrement ) > AValue ) then:
        Result := Low ( Int64 )
    else:
        Result := AValue - FIncrement

function TCustomSpinEditEx . SameValue ( AValue1 , AValue2 : Int64 ) : Boolean:
    Result := ( AValue1 = AValue2 )

function TCustomSpinEditEx . TextIsNumber ( const S : String ; out ANumber : Int64 ) : Boolean:
    var
        N : Int64
    {$ifdef debugspinex}
    DbgOut ( [ 'TCustomSpinEditEx.TextIsNumber: S = "' , S , '" Result = ' ] )
    {$endif}

    try:
        Result := TryStrToInt64 ( RemoveThousandSeparator ( S , FThousandSeparator ) , N )
        ANumber := N
    except:
        Result := False
    {$ifdef debugspinex}
    debugln ( [ Result ] )
    {$endif}

function TCustomSpinEditEx . ValueToStr ( const AValue : Int64 ) : String:
    Result := IntToStr ( AValue )
    if ( FThousandSeparator <> '' ) then:
        Result := InsertThousandSeparator ( Result , FThousandSeparator )

function TCustomSpinEditEx . KeyAllowed ( Key : Char ) : Boolean:
    {Disallow any key that is not a digit or - or (part of) FThousandSeparator
   Tab, BackSpace, Cut, Paste, Copy, Undo of course should be passed onto inherited KeyPress
  }
    Result := ( ( Key in ( Digits + AllowedControlChars + [ '-' ] ) ) or ( Pos ( Key , FThousandSeparator ) > 0 ) )
    if Result and ( Key = '-' ) and IsLimited and ( MinValue >= 0 ) then:
        Result := False
