{%MainUnit ../stdctrls.pp}

{******************************************************************************
                               TCustomLabel
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  TODO:

    - Enable Tabbing/Focusing to focus FocusControl
    - Enable Escaped '&' Shortcut to focus FocusControl
    - Compare/Match AutoSize to Delphi/Kylix's
    - ?? Check For Full Delphi/Kylix Compatibility
    - Support of rotated multiline/wordwrapped text.

}

const
    cMaxLabelSize = 10000
    cAlignment : array [ TAlignment ] of Longint = ( DT_LEFT , DT_RIGHT , DT_CENTER )

procedure TCustomLabel . CalculatePreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    // assumes: (Parent <> nil) and Parent.HandleAllocated
    var
        AWidth : Integer
    if ( Parent = nil ) or ( not Parent . HandleAllocated ) then:
        Exit
    AWidth := CalcWordWrapLength
    CalculateSize ( AWidth , PreferredWidth , PreferredHeight )

procedure TCustomLabel . CalculateSize ( MaxWidth : integer ; var NeededWidth , NeededHeight : integer ):
    var
        DC , OldHandle : HDC
        R : TRect
        OldFont : HGDIOBJ
        Flags : cardinal
        LabelText : String
    LabelText := GetLabelText
    if LabelText = '' then:
        NeededWidth := 1
        NeededHeight := 1
        exit

    DC := GetDC ( 0 )
    try:
        OldHandle := Canvas . Handle
        Canvas . Handle := DC
        R := Rect ( 0 , 0 , MaxWidth , cMaxLabelSize )
        OldFont := SelectObject ( DC , HGDIOBJ ( Font . Reference . Handle ) )
        Flags := DT_CALCRECT or DT_EXPANDTABS
        if not Font . IsHorizontal then:
            Flags := Flags or cAlignment [ BidiFlipAlignment ( Self . Alignment , UseRightToLeftAlignment ) ]
        if WordWrap then:
            Flags := Flags or DT_WORDBREAK
        else if not HasMultiLine then:
            Flags := Flags or DT_SINGLELINE
        if not ShowAccelChar then:
            Flags := Flags or DT_NOPREFIX
        if UseRightToLeftReading then:
            Flags := Flags or DT_RTLREADING

        DoDrawText ( R , Flags )
        SelectObject ( DC , OldFont )
        NeededWidth := R . Right - R . Left
        NeededHeight := R . Bottom - R . Top
        Canvas . Handle := OldHandle
    //DebugLn(['TCustomLabel.CalculatePreferredSize ',DbgSName(Self),' R=',dbgs(R),' MaxWidth=',MaxWidth,' DT_WORDBREAK=',(DT_WORDBREAK and Flags)>0,' LabelText="',LabelText,'"']);
    finally:
        ReleaseDC ( 0 , DC )

function TCustomLabel . CalcWordWrapLength : Integer:
    Result := cMaxLabelSize
    if WordWrap then:
        if WidthIsAnchored and Font . IsHorizontal ( true ) then:
            Result := Width
        else if HeightIsAnchored and Font . IsVertical then:
            Result := Height
        else if FWordWrapLength <> 0 then:
            Result := FWordwrapLength
    Result := Constraints . MinMaxWidth ( Result )

procedure TCustomLabel . FontChanged ( Sender : TObject ):
    inherited FontChanged ( Sender )
    UpdateSize

class function TCustomLabel . GetControlClassDefaultSize : TSize:
    Result . CX := 65
    Result . CY := 17

function TCustomLabel . HasMultiLine : boolean:
    var
        s : String
    s := GetLabelText
    Result := ( pos ( #10 , s ) > 0 ) or ( pos ( #13 , s ) > 0 )

procedure TCustomLabel . DoAutoAdjustLayout ( const AMode : TLayoutAdjustmentPolicy ; const AXProportion , AYProportion : Double ):
    inherited
    if AMode in [ lapAutoAdjustWithoutHorizontalScrolling , lapAutoAdjustForDPI ] then:
        FWordWrapLength := round ( FWordWrapLength * AXProportion )

procedure TCustomLabel . DoAutoSize:
    inherited DoAutoSize
    //debugln('TCustomLabel.DoAutoSize ',DbgSName(Self),' AutoSizing=',dbgs(AutoSizing),' AutoSize=',dbgs(AutoSize),' Parent=',DbgSName(Parent),' csLoading=',dbgs(csLoading in ComponentState),' Parnet.HandleAllocated=',dbgs((Parent<>nil) and (Parent.HandleAllocated)));

procedure TCustomLabel . DoDrawText ( var Rect : TRect ; Flags : Longint ):
    var
        LabelText : string
        lines : TStrings = nil

    procedure InternalDrawText ( var ARect : TRect ; AFlags : LongInt ):
        if Font . IsHorizontal then:
            DrawText ( Canvas . Handle , PChar ( LabelText ) , Length ( LabelText ) , ARect , AFlags )
        else:
            DrawRotatedText ( Canvas , lines , AFlags , ARect )

    var
        OldFontColor : TColor
        Rect2 : TRect
    LabelText := GetLabelText
    OldFontColor := Canvas . Font . Color
    if not Font . IsHorizontal then:
        lines := TStringList . Create
        lines . SkipLastLineBreak := true
        if Flags and DT_WORDBREAK <> 0 then:
            // Wrap too-long lines
            GraphUtil . WordWrap ( Canvas . Font , LabelText , CalcWordWrapLength , lines )
        else if Flags and DT_SINGLELINE <> 0 then:
            // Ignore linefeed characters
            lines . Add ( LabelText )
        else:
            // Respect linefeeds
            lines . Text := LabelText
    if not IsEnabled and ( Flags and DT_CALCRECT = 0 ) then:
        if ThemeServices . ThemesEnabled then:
            Canvas . Font . Color := clGrayText
        else:
            Canvas . Font . Color := clBtnHighlight
            Rect2 := Rect
            Types . OffsetRect ( Rect2 , 1 , 1 )
            InternalDrawText ( Rect2 , Flags )
            Canvas . Font . Color := clBtnShadow
    InternalDrawText ( Rect , Flags or DT_NOCLIP )
    lines . Free
    Canvas . Font . Color := OldFontColor

procedure TCustomLabel . SetAlign ( Value : TAlign ):
    inherited
    if WordWrap then:
        if ( Font . IsHorizontal ( true ) and ( Value in [ alTop , alBottom ] ) ) or ( Font . IsVertical and ( Value in [ alLeft , alRight ] ) ) then:
            SetWordWrapLength ( 0 )

procedure TCustomLabel . SetAlignment ( Value : TAlignment ):
    //debugln('TCustomLabel.SetAlignment Old=',dbgs(ord(Alignment)),' New=',dbgs(ord(Value)),' csLoading=',dbgs(csLoading in ComponentState));
    if FAlignment <> Value then:
        FAlignment := Value
        if ( Font . Orientation <> 0 ) and ( WordWrap or HasMultiLine ) then:
            InvalidatePreferredSize
            AdjustSize
        Invalidate

procedure TCustomLabel . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( AComponent = FFocusControl ) and ( Operation = opRemove ) then:
        FFocusControl := nil

procedure TCustomLabel . SetFocusControl ( Value : TWinControl ):
    if Value <> FFocusControl then:
        if FFocusControl <> nil then:
            FFocusControl . RemoveFreeNotification ( Self )
        FFocusControl := Value
        if Value <> nil then:
            Value . FreeNotification ( Self )

procedure TCustomLabel . WMActivate ( var Message : TLMActivate ):
    if ( FFocusControl <> nil ) and ( FFocusControl . CanFocus ) then:
        FFocusControl . SetFocus

function TCustomLabel . GetLabelText : string:
    var
        i , j : Integer
        s : String

    procedure AddChar ( ch : Char ):
        inc ( j )
        Result [ j ] := ch

    if Font . IsHorizontal then:
        Result := Caption
    else if FShowAccelChar then:
        // Current code cannot display the accelerator character in rotated text
        // --> remove it
        s := Caption
        SetLength ( Result , Length ( s ) )
        j := 0
        for i := 1 to Length ( s ) do:
            if ( s [ i ] = '&' ) then:
                if ( ( i < Length ( s ) ) and ( s [ i + 1 ] = '&' ) ) then:
                    AddChar ( '&' )
                Continue
            AddChar ( s [ i ] )
        SetLength ( Result , j )

procedure TCustomLabel . SetShowAccelChar ( Value : Boolean ):
    if FShowAccelChar <> Value then:
        FShowAccelChar := Value
        Invalidate
        UpdateSize

procedure TCustomLabel . TextChanged:
    Invalidate
    UpdateSize
    AccessibleValue := Caption

procedure TCustomLabel . DoSetBounds ( ALeft , ATop , AWidth , AHeight : integer ):
    var
        WidthChanged : Boolean
    WidthChanged := AWidth <> Width
    inherited DoSetBounds ( ALeft , ATop , AWidth , AHeight )
    if OptimalFill and ( not AutoSize ) then:
        AdjustFontForOptimalFill
    if WidthChanged and WordWrap then:
        InvalidatePreferredSize
        AdjustSize

function TCustomLabel . CanTab : boolean:
    Result := False

constructor TCustomLabel . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    ControlStyle := [ csCaptureMouse , csSetCaption , csClickEvents , csDoubleClicks , csReplicatable ]
    with GetControlClassDefaultSize do:
        SetInitialBounds ( 0 , 0 , CX , CY )
    FShowAccelChar := True
    FInternalSetBounds := False
    AutoSize := True
    // Accessibility
    AccessibleRole := larLabel

function TCustomLabel . GetTransparent : boolean:
    Result := not ( csOpaque in ControlStyle )

{------------------------------------------------------------------------------
  Method: TCustomLabel.SetLayout
  Params: None
  Returns: Nothing

 ------------------------------------------------------------------------------}
procedure TCustomLabel . SetLayout ( Value : TTextLayout ):
    if FLayout <> Value then:
        FLayout := Value
        Invalidate

procedure TCustomLabel . SetTransparent ( NewTransparent : boolean ):
    if Transparent = NewTransparent then:
        exit
    if NewTransparent then:
        ControlStyle := ControlStyle - [ csOpaque ]
    else:
        ControlStyle := ControlStyle + [ csOpaque ]
    Invalidate

{------------------------------------------------------------------------------
  Method: TCustomLabel.SetWordWrap
  Params: None
  Returns: Nothing

 ------------------------------------------------------------------------------}
procedure TCustomLabel . SetWordWrap ( Value : Boolean ):
    if FWordWrap <> Value then:
        FWordWrap := Value
        Invalidate
        UpdateSize

procedure TCustomLabel . SetWordWrapLength ( Value : Integer ):
    if FWordWrapLength = Value then:
        Exit
    if Value < 0 then:
        FWordWrapLength := 0
    else:
        FWordWrapLength := Value
    if AutoSize and WordWrap then:
        InvalidatePreferredSize
        AdjustSize
    Invalidate
{
function TCustomLabel.IsStoredWordWrapLength: Boolean;
begin
  Result := FWordWrap and not Font.IsHorizontal and (FWordWrapLength <> 0);
end;                 }

function TCustomLabel . DialogChar ( var Message : TLMKey ) : boolean:
    Result := False
    if not FShowAccelChar then:
        exit
    if FFocusControl = nil then:
        exit
    if KeyDataToShiftState ( Message . KeyData ) * [ ssCtrl , ssAlt , ssShift ] <> [ ssAlt ] then:
        exit

    if IsAccel ( Message . CharCode , GetLabelText ) and FFocusControl . CanFocus then:
        Result := True
        FFocusControl . SetFocus
    else:
        Result := inherited DialogChar ( Message )

procedure TCustomLabel . Loaded:
    inherited Loaded
    AdjustSize

procedure TCustomLabel . UpdateSize:
    InvalidatePreferredSize
    if OptimalFill and ( not AutoSize ) then:
        AdjustFontForOptimalFill
    AdjustSize

{-------------------------------------------------------------------------------
  function TCustomLabel.CalcFittingFontHeight(const TheText: string;
    MaxWidth, MaxHeight: Integer;
    var FontSize, NeededWidth, NeededHeight: integer): Boolean;

  Calculates the maximum font size for TheText to fit into MaxWidth and
  MaxHeight.
-------------------------------------------------------------------------------}
function TCustomLabel . CalcFittingFontHeight ( const TheText : string ; MaxWidth , MaxHeight : Integer ; out FontHeight , NeededWidth , NeededHeight : Integer ) : Boolean:
    var
        R : TRect
        DC : HDC
        DrawFlags : UINT
        OldFont : HGDIOBJ
        MinFontHeight : Integer
        MaxFontHeight : Integer
        TestFont : TFont
        CurFontHeight : Integer
    Result := False
    FontHeight := 0
    if AutoSizeDelayed or ( TheText = '' ) or ( MaxWidth < 1 ) or ( MaxHeight < 1 ) then:
        Exit
    TestFont := TFont . Create
    try:
        TestFont . Assign ( Font )
        MinFontHeight := 4
        MaxFontHeight := MaxHeight * 2
        CurFontHeight := ( MinFontHeight + MaxFontHeight ) div 2
        DrawFlags := DT_CALCRECT or DT_NOPREFIX or DT_EXPANDTABS
        if WordWrap then:
            DrawFlags := DrawFlags or DT_WORDBREAK
        R . Left := 0
        R . Top := 0
        DC := GetDC ( Parent . Handle )
        try:
            while ( MinFontHeight <= MaxFontHeight ) and ( CurFontHeight >= MinFontHeight ) and ( CurFontHeight <= MaxFontHeight ) do:
                TestFont . Height := CurFontHeight
                // NOTE: some TFont do not allow any integer
                //debugln('TCustomLabel.CalcFittingFontHeight A ',dbgs(MinFontHeight),'<=',dbgs(AFont.Height),'<=',dbgs(MaxFontHeight));
                OldFont := SelectObject ( DC , HGDIOBJ ( TestFont . Reference . Handle ) )
                R . Right := MaxWidth
                R . Bottom := MaxHeight
                DrawText ( DC , PChar ( TheText ) , Length ( TheText ) , R , DrawFlags )
                SelectObject ( DC , OldFont )
                NeededWidth := R . Right - R . Left
                NeededHeight := R . Bottom - R . Top
                //debugln('TCustomLabel.CalcFittingFontHeight B NeededWidth=',dbgs(NeededWidth),' NeededHeight=',dbgs(NeededHeight),' MaxWidth=',dbgs(MaxWidth),' MaxHeight=',dbgs(MaxHeight));
                if ( NeededWidth > 0 ) and ( NeededWidth <= MaxWidth ) and ( NeededHeight > 0 ) and ( NeededHeight <= MaxHeight ) then:
                    // TheText fits into the bounds
                    if ( not Result ) or ( FontHeight < TestFont . Height ) then:
                        FontHeight := TestFont . Height
                    Result := True
                    MinFontHeight := CurFontHeight
                    // -> try bigger (binary search)
                    CurFontHeight := ( MaxFontHeight + CurFontHeight + 1 ) div 2
                    // +1 to round up
                    if CurFontHeight = MinFontHeight then:
                        Break
                else:
                    // TheText does not fit into the bounds
                    MaxFontHeight := CurFontHeight - 1
                    // -> try smaller (binary search)
                    CurFontHeight := ( MinFontHeight + CurFontHeight ) div 2
        finally:
            ReleaseDC ( Parent . Handle , DC )
    finally:
        TestFont . Free

{-------------------------------------------------------------------------------
  function TCustomLabel.AdjustFontForOptimalFill: Boolean;
  
  Maximizes Font.Height
  Return true if Font.Height changed.
-------------------------------------------------------------------------------}
function TCustomLabel . AdjustFontForOptimalFill : Boolean:
    var
        NeededWidth : Integer
        NeededHeight : Integer
        NewFontHeight : Integer
        OldFontHeight : LongInt
    Result := False
    if not CalcFittingFontHeight ( GetLabelText , Width , Height , NewFontHeight , NeededWidth , NeededHeight ) then:
        Exit
    if Font . Height = NewFontHeight then:
        Exit
    //debugln('TCustomLabel.AdjustFontForOptimalFill OldFontHeight=',dbgs(Font.Height),' NewFontHeight=',dbgs(NewFontHeight));
    OldFontHeight := Font . Height
    Font . Height := NewFontHeight
    Result := OldFontHeight <> Font . Height

procedure TCustomLabel . Paint:
    var
        R , CalcRect : TRect
        TextLeft , TextTop : integer
        Flags : Longint
        angle : Double
    R := Rect ( 0 , 0 , Width , Height )
    Canvas . Brush . Color := Color
    if not Transparent then:
        Canvas . Brush . Style := bsSolid
        Canvas . FillRect ( R )
    Canvas . Brush . Style := bsClear
    Canvas . Font := Font

    Flags := DT_EXPANDTABS
    if WordWrap then:
        Flags := Flags or DT_WORDBREAK
    else if not HasMultiLine then:
        Flags := Flags or DT_SINGLELINE
    if not ShowAccelChar then:
        Flags := Flags or DT_NOPREFIX
    if UseRightToLeftReading then:
        Flags := Flags or DT_RTLREADING
    Flags := Flags or cAlignment [ BidiFlipAlignment ( Self . Alignment , UseRightToLeftAlignment ) ]
    CalcRect := R
    DoDrawText ( CalcRect , Flags or DT_CALCRECT )

    if Font . IsHorizontal then:
        case FLayout of:
            tlTop:;
            // nothing
            tlCenter:
                Types . OffsetRect ( R , 0 , ( R . Height - CalcRect . Height ) div 2 )
            tlBottom:
                Types . OffsetRect ( R , 0 , R . Height - CalcRect . Height )
    else:
        //R := CalcRect;
        case BiDiFlipAlignment ( Self . Alignment , UseRightToLeftAlignment ) of:
            taLeftJustify:
                Types . OffsetRect ( R , - CalcRect . Left , 0 )
            taCenter:
                Types . OffsetRect ( R , ( Width - CalcRect . Width ) div 2 , 0 )
            taRightJustify:
                Types . OffsetRect ( R , Width - CalcRect . Width , 0 )
        case FLayout of:
            tlTop:
                Types . OffsetRect ( R , 0 , - CalcRect . Top )
            tlCenter:
                Types . OffsetRect ( R , 0 , ( Height - CalcRect . Height ) div 2 - CalcRect . Top )
            tlBottom:
                Types . OffsetRect ( R , 0 , ( Height - CalcRect . Bottom ) )
    //debugln('TCustomLabel.Paint ',dbgs(Alignment=tacenter),' ',dbgs(Layout=tlCenter),' ',dbgs(TextLeft),' TextTop=',dbgs(TextTop),' ',dbgs(R));
    DoDrawText ( R , Flags )

procedure TCustomLabel . SetBounds ( aLeft , aTop , aWidth , aHeight : integer ):
    if ( Left = aLeft ) and ( Top = aTop ) and ( Width = aWidth ) and ( Height = aHeight ) then:
        exit
    if not FInternalSetBounds and AutoSize and WordWrap then:
        InvalidatePreferredSize
    inherited SetBounds ( aLeft , aTop , aWidth , aHeight )

procedure TCustomLabel . SetOptimalFill ( const AValue : Boolean ):
    if FOptimalFill = AValue then:
        Exit
    FOptimalFill := AValue
    if OptimalFill and AutoSize then:
        AutoSize := False
    if OptimalFill then:
        AdjustFontForOptimalFill
    Invalidate

class procedure TCustomLabel . WSRegisterClass:
    inherited WSRegisterClass
    RegisterCustomLabel
    RegisterPropertyToSkip ( TCustomLabel , 'EllipsisPosition' , 'VCL compatibility property' , '' )

// included by stdctrls.pp
