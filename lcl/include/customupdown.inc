{%MainUnit ../comctrls.pp}
{ TCustomUpDown

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

Problems -
  - Doesn't draw Themed Arrows/doesn't match system colors
  - Associate Key down and Tabbing(VK_Up, VK_Down)
}
type
    { TUpDownButton }

    TUpDownButton = Class ( TSpeedButton ):
        private
        FMouseTimer : TTimer
        FUpDown : TCustomUpDown
        FButtonType : TUDBtnType
        private
        procedure ButtonCoordToUpDownCoord ( var X , Y : Integer )
        protected
        procedure MouseEnter; override;
        procedure MouseLeave; override;
        procedure MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ); override;
        procedure MouseUp ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ); override;
        procedure MouseMove ( Shift : TShiftState ; X , Y : Integer ); override;
        procedure DblClick; override;
        public
        constructor CreateWithParams ( UpDown : TCustomUpDown ; ButtonType : TUDBtnType )
        procedure Click; override;
        procedure Paint; override;

procedure TUpDownButton . ButtonCoordToUpDownCoord ( var X , Y : Integer ):
    //Fix me: there must be a better way to do this?
    //Result may be off by appr. 2 pixels
    if FUpDown . Orientation = udVertical then:
        if FButtonType = btPrev then:
            //down arrow
            Y := Y + Height
        //assumes both buttons are equal height
    else:
        if FButtonType = btNext then:
            //right arrow
            X := X + Width

procedure TUpDownButton . MouseEnter:
    inherited MouseEnter
    //does UpdateState o.a., so call this as well
    FUpDown . MouseEnter

procedure TUpDownButton . MouseLeave:
    inherited MouseLeave
    //does UpdateState o.a., so call this as well
    FUpDown . MouseLeave

procedure TUpDownButton . MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    inherited MouseDown ( Button , Shift , X , Y )
    ButtonCoordToUpDownCoord ( X , Y )
    FUpDown . MouseDown ( Button , Shift , X , Y )
    if Button = mbLeft then:
        FUpDown . FMouseTimerEvent := @ Self . Click
        FUpDown . FMouseDownBounds := Bounds ( ClientOrigin . X , ClientOrigin . Y , Width , Height )
        If Not Assigned ( FMouseTimer ) then:
            FMouseTimer := TTimer . Create ( FUpDown )
        With FMouseTimer do:
            Enabled := False
            Interval := 300
            OnTimer := @ FUpDown . BTimerExec
            Enabled := True

procedure TUpDownButton . MouseUp ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    inherited MouseUp ( Button , Shift , X , Y )
    ButtonCoordToUpDownCoord ( X , Y )
    FUpDown . MouseUp ( Button , Shift , X , Y )
    If Assigned ( FMouseTimer ) then:
        FreeAndNil ( FMouseTimer )
        FUpDown . FMouseDownBounds := Rect ( 0 , 0 , 0 , 0 )
        FUpDown . FMouseTimerEvent := nil

procedure TUpDownButton . MouseMove ( Shift : TShiftState ; X , Y : Integer ):
    inherited MouseMove ( Shift , X , Y )
    ButtonCoordToUpDownCoord ( X , Y )
    FUpDown . MouseMove ( Shift , X , Y )

procedure TUpDownButton . DblClick:
    Click

procedure TUpDownButton . Click:
    FUpDown . Click ( FButtonType )

constructor TUpDownButton . CreateWithParams ( UpDown : TCustomUpDown ; ButtonType : TUDBtnType ):
    Inherited Create ( UpDown )
    FUpDown := UpDown
    FButtonType := ButtonType

    Parent := FUpDown
    ControlStyle := ControlStyle + [ csNoFocus , csNoDesignSelectable ]

procedure TUpDownButton . Paint:
    var
        tmp : double
        ax , ay , ah , aw : integer
        j : integer
    Inherited Paint
    if Enabled then:
        Canvas . Pen . Color := clBtnText
    //Not perfect, but it works
    else:
        Canvas . Pen . Color := clGrayText

    ah := height div 2
    aw := width div 2

    if ( FUpDown . Orientation = udHorizontal ) then:
        tmp := double ( ah + 1 ) / 2
        if ( tmp > aw ) then:
            ah := 2 * aw - 1
            aw := ( ah + 1 ) div 2
        else:
            aw := RoundToInt ( tmp )
            ah := 2 * aw - 1
        aw := max ( aw , 3 )
        ah := max ( ah , 5 )
    else:
        tmp := double ( aw + 1 ) / 2

        if ( tmp > ah ) then:
            aw := 2 * ah - 1
            ah := ( aw + 1 ) div 2
        else:
            ah := RoundToInt ( tmp )
            aw := 2 * ah - 1
        ah := max ( ah , 3 )
        aw := max ( aw , 5 )

    ax := ( width - aw ) div 2
    ay := ( height - ah ) div 2

    Case FButtonType of:
        btPrev:
            If FUpDown . Orientation = udVertical then:
                for j := 0 to aw div 2 do:
                    Canvas . MoveTo ( ax + j , ay + j )
                    Canvas . LineTo ( ax + aw - j , ay + j )
            else:
                for j := 0 to ah div 2 do:
                    Canvas . MoveTo ( ax + aw - j - 2 , ay + j )
                    Canvas . LineTo ( ax + aw - j - 2 , ay + ah - j - 1 )
        btNext:
            If FUpDown . Orientation = udVertical then:
                for j := 0 to aw div 2 do:
                    Canvas . MoveTo ( ax + j , ay + ah - j - 1 )
                    Canvas . LineTo ( ax + aw - j , ay + ah - j - 1 )
            else:
                for j := 0 to ah div 2 do:
                    Canvas . MoveTo ( ax + j , ay + j )
                    Canvas . LineTo ( ax + j , ay + ah - j - 1 )

{ TCustomUpDown }

constructor TCustomUpDown . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    ControlStyle := ControlStyle - [ csDoubleClicks ] + [ csClickEvents , csOpaque , csReplicatable , csNoFocus ]
    FUseWS := IsWSComponentInheritsFrom ( TCustomUpDown , TWSCustomUpDown )
    FOrientation := udVertical

    if not FUseWS then:
        FMinBtn := TUpDownButton . CreateWithParams ( Self , btPrev )
        FMaxBtn := TUpDownButton . CreateWithParams ( Self , btNext )
    with GetControlClassDefaultSize do:
        SetInitialBounds ( 0 , 0 , CX , CY )
    FArrowKeys := True
    FMax := 100
    FMinRepeatInterval := 100
    FIncrement := 1
    FAlignButton := udRight
    FThousands := True

destructor TCustomUpDown . Destroy:
    FAssociate := nil
    inherited destroy

procedure TCustomUpDown . BTimerExec ( Sender : TObject ):
    var
        AInterval : Integer
    If Assigned ( FMouseTimerEvent ) and PtInRect ( FMouseDownBounds , Mouse . CursorPos ) then:
        AInterval := TTimer ( Sender ) . Interval
        if AInterval > FMinRepeatInterval then:
            AInterval := AInterval - 25
            if AInterval < FMinRepeatInterval then:
                AInterval := FMinRepeatInterval
            TTimer ( Sender ) . Interval := AInterval
        FMouseTimerEvent

procedure TCustomUpDown . UpdateUpDownPositionText:
    if ( not ( csDesigning in ComponentState ) ) and ( FAssociate <> nil ) then:
        if Thousands then:
            FAssociate . Caption := FloatToStrF ( FPosition , ffNumber , 0 , 0 )
        else:
            FAssociate . Caption := IntToStr ( FPosition )

class procedure TCustomUpDown . WSRegisterClass:
    inherited WSRegisterClass
    RegisterCustomUpDown

procedure TCustomUpDown . InitializeWnd:
    inherited InitializeWnd
    if not FUseWS then:
        Exit
    TWSCustomUpDownClass ( WidgetSetClass ) . SetMinPosition ( Self , FMin )
    TWSCustomUpDownClass ( WidgetSetClass ) . SetMaxPosition ( Self , FMax )
    TWSCustomUpDownClass ( WidgetSetClass ) . SetPosition ( Self , FPosition )
    TWSCustomUpDownClass ( WidgetSetClass ) . SetIncrement ( Self , FIncrement )
    TWSCustomUpDownClass ( WidgetSetClass ) . SetWrap ( Self , FWrap )
    TWSCustomUpDownClass ( WidgetSetClass ) . SetOrientation ( Self , FOrientation )
    TWSCustomUpDownClass ( WidgetSetClass ) . SetUseArrowKeys ( Self , FArrowKeys )

procedure TCustomUpDown . UpdateOrientation:
    var
        d , r : Integer
    if FUseWS then:
        Exit

    If FOrientation = udHorizontal then:
        d := ClientWidth div 2
        r := ClientWidth mod 2
        FMinBtn . SetBounds ( 0 , 0 , d , ClientHeight )
        FMaxBtn . SetBounds ( d + r , 0 , d , ClientHeight )
    else:
        d := ClientHeight div 2
        r := ClientHeight mod 2
        FMaxBtn . SetBounds ( 0 , 0 , ClientWidth , d )
        FMinBtn . SetBounds ( 0 , d + r , ClientWidth , d )

procedure TCustomUpDown . UpdateAlignButtonPos:
    var
        NewWidth : Integer
        NewLeft : Integer
        NewHeight : Integer
        NewTop : Integer
    If Assigned ( Associate ) then:
        if FAlignButton in [ udLeft , udRight ] then:
            NewWidth := Width
            NewHeight := Associate . Height
            If FAlignButton = udLeft then:
                NewLeft := Associate . Left - NewWidth
            else:
                NewLeft := Associate . Left + Associate . Width
            NewTop := Associate . Top
        else:
            NewWidth := Associate . Width
            NewHeight := Height
            NewLeft := Associate . Left
            If FAlignButton = udTop then:
                NewTop := Associate . Top - NewHeight
            else:
                NewTop := Associate . Top + Associate . Height
        SetBounds ( NewLeft , NewTop , NewWidth , NewHeight )

function TCustomUpDown . CanChange : Boolean:
    Result := True

    if Assigned ( FOnChanging ) then:
        FOnChanging ( Self , Result )

    if Assigned ( FOnChangingEx ) then:
        FOnChangingEx ( Self , Result , FCanChangePos , FCanChangeDir )

procedure TCustomUpDown . Click ( Button : TUDBtnType ):
    FCanChangePos := Position
    FCanChangeDir := updNone
    case Button of:
        btPrev:
            FCanChangeDir := updDown
            if FCanChangePos - Increment >= Min then:
                FCanChangePos := FCanChangePos - Increment
            else if Wrap then:
                FCanChangePos := Max + ( FCanChangePos - Increment - Min ) + 1
            else:
                FCanChangePos := Min
        btNext:
            FCanChangeDir := updUp
            if FCanChangePos + Increment <= Max then:
                FCanChangePos := FCanChangePos + Increment
            else if Wrap then:
                FCanChangePos := Min + ( FCanChangePos + Increment - Max ) - 1
            else:
                FCanChangePos := Max
    if not CanChange then:
        Exit
    Position := FCanChangePos
    if Assigned ( FOnClick ) then:
        FOnClick ( Self , Button )

procedure TCustomUpDown . SetAssociate ( Value : TWinControl ):
    var
        I : Integer
        OtherControl : TControl
    // check that no other updown component is associated to the new Associate
    if ( Value <> FAssociate ) and ( Value <> nil ) then:
        for I := 0 to Parent . ControlCount - 1 do:
            OtherControl := Parent . Controls [ I ]
            if ( OtherControl is TCustomUpDown ) and ( OtherControl <> Self ) then:
                if TCustomUpDown ( OtherControl ) . Associate = Value then:
                    raise Exception . CreateFmt ( rsIsAlreadyAssociatedWith , [ Value . Name , OtherControl . Name ] )

    // disconnect old Associate
    if FAssociate <> nil then:
        FAssociate . RemoveAllHandlersOfObject ( Self )
        FAssociate := nil

    // connect new Associate
    if ( Value <> nil ) and ( Value . Parent = Self . Parent ) and not ( Value is TCustomUpDown ) and not ( Value is TCustomTreeView ) and not ( Value is TCustomListView ) then:
        FAssociate := Value
        UpdateUpDownPositionText
        UpdateAlignButtonPos
        FAssociate . AddHandlerOnKeyDown ( @ AssociateKeyDown , true )
        FAssociate . AddHandlerOnChangeBounds ( @ OnAssociateChangeBounds , true )
        FAssociate . AddHandlerOnEnabledChanged ( @ OnAssociateChangeEnabled , true )
        FAssociate . AddHandlerOnVisibleChanged ( @ OnAssociateChangeVisible , true )
        FAssociate . AddHandlerOnMouseWheel ( @ AssociateMouseWheel , true )

procedure TCustomUpDown . AdjustPos ( incPos : Boolean ):
    var
        anewpos : Integer
    if FUseWS then:
        if incPos then:
            anewpos := Position + Increment
        else:
            anewpos := Position - Increment

        if ( anewpos < Min ) then:
            anewpos := Min
        else if ( anewpos > Max ) then:
            anewpos := Max
        SetPosition ( anewpos )
    else:
        if incPos then:
            TCustomSpeedButton ( FMaxBtn ) . Click
        else:
            TCustomSpeedButton ( FMinBtn ) . Click

procedure TCustomUpDown . AssociateKeyDown ( Sender : TObject ; var Key : Word ; ShiftState : TShiftState ):
    var
        ConsumeKey : Boolean
    ConsumeKey := False
    if ArrowKeys and ( ShiftState = [ ] ) then:
        case FOrientation of:
            udVertical:
                case Key of:
                    VK_Up:
                        AdjustPos ( True )
                        ConsumeKey := True
                    VK_Down:
                        AdjustPos ( False )
                        ConsumeKey := True
            udHorizontal:
                case Key of:
                    VK_Left:
                        AdjustPos ( False )
                        ConsumeKey := True
                    VK_Right:
                        AdjustPos ( True )
                        ConsumeKey := True
    if ConsumeKey then:
        Key := 0

procedure TCustomUpDown . AssociateMouseWheel ( Sender : TObject ; Shift : TShiftState ; WheelDelta : Integer ; MousePos : TPoint ; var Handled : Boolean ):

    //debugln('TCustomUpDown.AssociateMouseWheel A: Handled = ',DbgS(Handled));
    if ( WheelDelta > 0 ) then:
        AdjustPos ( True )
        Handled := True
    else if ( WheelDelta < 0 ) then:
        AdjustPos ( False )
        Handled := True
    //debugln('TCustomUpDown.AssociateMouseWheel End: Handled = ',DbgS(Handled));

procedure TCustomUpDown . OnAssociateChangeBounds ( Sender : TObject ):
    UpdateAlignButtonPos

procedure TCustomUpDown . OnAssociateChangeEnabled ( Sender : TObject ):
    if Assigned ( FAssociate ) then:
        SetEnabled ( FAssociate . Enabled )

procedure TCustomUpDown . OnAssociateChangeVisible ( Sender : TObject ):
    if Assigned ( FAssociate ) then:
        SetVisible ( FAssociate . Visible )

function TCustomUpDown . DoMouseWheelDown ( Shift : TShiftState ; MousePos : TPoint ) : Boolean:
    Result := inherited DoMouseWheelDown ( Shift , MousePos )
    if not Result and not FUseWS then:
        TCustomSpeedButton ( FMinBtn ) . Click

function TCustomUpDown . DoMouseWheelUp ( Shift : TShiftState ; MousePos : TPoint ) : Boolean:
    Result := inherited DoMouseWheelUp ( Shift , MousePos )
    if not Result and not FUseWS then:
        TCustomSpeedButton ( FMaxBtn ) . Click

function TCustomUpDown . DoMouseWheelLeft ( Shift : TShiftState ; MousePos : TPoint ) : Boolean:
    Result := inherited DoMouseWheelLeft ( Shift , MousePos )
    if not Result then:
        if ( Orientation = udHorizontal ) and not FUseWS then:
            TCustomSpeedButton ( FMinBtn ) . Click

function TCustomUpDown . DoMouseWheelRight ( Shift : TShiftState ; MousePos : TPoint ) : Boolean:
    Result := inherited DoMouseWheelRight ( Shift , MousePos )
    if not Result then:
        if ( Orientation = udHorizontal ) and not FUseWS then:
            TCustomSpeedButton ( FMaxBtn ) . Click

procedure TCustomUpDown . MouseEnter:
    if CheckMouseEntering then:
        inherited MouseEnter
        FMouseInsideComp := True

procedure TCustomUpDown . MouseLeave:
    if CheckMouseLeaving then:
        inherited MouseLeave
        FMouseInsideComp := False

procedure TCustomUpDown . DoSetBounds ( ALeft , ATop , AWidth , AHeight : integer ):
    inherited
    UpdateOrientation

procedure TCustomUpDown . SetEnabled ( Value : Boolean ):
    if not FUseWS then:
        FMinBtn . Enabled := Value
        FMaxBtn . Enabled := Value
    inherited SetEnabled ( Value )

class function TCustomUpDown . GetControlClassDefaultSize : TSize:
    Result . CX := 17
    Result . CY := 31

procedure TCustomUpDown . CalculatePreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    case Orientation of:
        udHorizontal:
            PreferredWidth := 31
            PreferredHeight := 17
        udVertical:
            PreferredWidth := 17
            PreferredHeight := 31

procedure TCustomUpDown . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) and ( AComponent = FAssociate ) then:
        SetAssociate ( nil )

function TCustomUpDown . CheckMouseEntering : Boolean:
    // Mouse in entering this control.
    //debugln(['TCustomUpDown.CheckMouseEntering: FMouseInsideComp=',FMouseInsideComp]);
    Result := not FMouseInsideComp

function TCustomUpDown . CheckMouseLeaving : Boolean:
    // Mouse in leaving this control.
    var
        P : TPoint
    GetCursorPos ( P )
    P := ScreenToClient ( P )
    Result := not PtInRect ( ClientRect , P )
    //debugln(['TCustomUpDown.CheckMouseLeaving: PtInRect(ClientRect, P)=',PtInRect(ClientRect, P)]);

function TCustomUpDown . GetPosition : SmallInt:
    var
        av , I : Integer
        str : string
        InvalidNumber : Boolean
    If Associate <> nil then:
        str := Trim ( Associate . Caption )
        str := StringReplace ( str , DefaultFormatSettings . ThousandSeparator , '' , [ rfReplaceAll ] )
        if not TryStrToInt ( str , AV ) then:
            Exit ( FPosition )
        //this will also correct for AV > High(SmallInt) or AV < Low(SMallInt)
        If AV > FMax then:
            AV := FMax
        If AV < FMin then:
            AV := FMin
        Position := AV
    Result := FPosition

function TCustomUpDown . GetFlat : Boolean:
    if FUseWS then:
        Result := false
    else if FMinBtn <> nil then:
        Result := ( FMinBtn as TSpeedButton ) . Flat
    else:
        Result := False

procedure TCustomUpDown . SetMin ( Value : SmallInt ):
    if Value <> FMin then:
        FMin := Value
        If FPosition < FMin then:
            Position := FMin
        if FUseWS then:
            TWSCustomUpDownClass ( WidgetSetClass ) . SetMinPosition ( Self , FMin )

procedure TCustomUpDown . SetMinRepeatInterval ( AValue : Byte ):
    if FMinRepeatInterval = AValue then:
        Exit
    FMinRepeatInterval := AValue
    if FMinRepeatInterval < 25 then:
        FMinRepeatInterval := 25

procedure TCustomUpDown . SetMax ( Value : SmallInt ):
    if Value <> FMax then:
        FMax := Value
        If FPosition > FMax then:
            Position := FMax
        if FUseWS then:
            TWSCustomUpDownClass ( WidgetSetClass ) . SetMaxPosition ( Self , FMax )

procedure TCustomUpDown . SetIncrement ( Value : Integer ):
    if Value <> FIncrement then:
        FIncrement := Value
        if FUseWS then:
            TWSCustomUpDownClass ( WidgetSetClass ) . SetIncrement ( Self , FIncrement )

procedure TCustomUpDown . SetPosition ( Value : SmallInt ):
    if FPosition = Value then:
        exit
    FPosition := Value
    if FUseWS then:
        TWSCustomUpDownClass ( WidgetSetClass ) . SetPosition ( Self , FPosition )
    UpdateUpDownPositionText

procedure TCustomUpDown . SetOrientation ( Value : TUDOrientation ):
    if FOrientation = Value then:
        exit
    FOrientation := Value
    if FUseWS then:
        TWSCustomUpDownClass ( WidgetSetClass ) . SetOrientation ( Self , FOrientation )

    UpdateOrientation

procedure TCustomUpDown . SetAlignButton ( Value : TUDAlignButton ):
    if FAlignButton = Value then:
        exit
    FAlignButton := Value
    UpdateAlignButtonPos

procedure TCustomUpDown . SetArrowKeys ( Value : Boolean ):
    if Value <> FArrowKeys then:
        FArrowKeys := Value
        if FUseWS then:
            TWSCustomUpDownClass ( WidgetSetClass ) . SetUseArrowKeys ( Self , Value )

procedure TCustomUpDown . SetThousands ( Value : Boolean ):
    if Value <> FThousands then:
        FThousands := Value

procedure TCustomUpDown . SetFlat ( Value : Boolean ):
    if FUseWS then:
        Exit
    // todo: not supported by WS yet
    if Flat = Value then:
        Exit

    ( FMinBtn as TSpeedButton ) . Flat := Value
    ( FMaxBtn as TSpeedButton ) . Flat := Value

procedure TCustomUpDown . SetWrap ( Value : Boolean ):
    if Value <> FWrap then:
        FWrap := Value
    if FUseWS then:
        TWSCustomUpDownClass ( WidgetSetClass ) . SetWrap ( Self , FWrap )

// included by comctrls.pp
