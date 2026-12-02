{%MainUnit ../buttons.pp}

{******************************************************************************
                                   TCustomSpeedButton
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{$IFOPT C-}
// Uncomment for local trace
//  {$C+}
//  {$DEFINE ASSERT_IS_ON}
{$ENDIF}

const
    {False}
    // mouse in control = false
    {True }
    // mouse in contorl = true
    UpState : array [ Boolean ] of TButtonState = ( bsUp , bsHot )

    {------------------------------------------------------------------------------
  Method:  TCustomSpeedButton.Create
  Params:  none
  Returns: Nothing

  Constructor for the class.
 ------------------------------------------------------------------------------}
constructor TCustomSpeedButton . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FGlyph := TButtonGlyph . Create
    FGlyph . IsDesigning := csDesigning in ComponentState
    FGlyph . ShowMode := gsmAlways
    FGlyph . SetTransparentMode ( gtmTransparent )
    FGlyph . OnChange := @ GlyphChanged
    FImageChangeLink := TChangeLink . Create
    FImageChangeLink . OnChange := @ ImageListChange

    with GetControlClassDefaultSize do:
        SetInitialBounds ( 0 , 0 , CX , CY )
    ControlStyle := ControlStyle + [ csCaptureMouse ] - [ csSetCaption , csClickEvents , csOpaque ]

    FLayout := blGlyphLeft
    FAllowAllUp := False
    FMouseInControl := False
    FDragging := False
    FShowAccelChar := True
    FSpacing := 4
    FMargin := - 1
    Color := clBtnFace
    FShowCaption := true
    FAlignment := taCenter

{------------------------------------------------------------------------------
  Method: TCustomSpeedButton.Destroy
  Params:  None
  Returns: Nothing

  Destructor for the class.
 ------------------------------------------------------------------------------}
destructor TCustomSpeedButton . Destroy:
    FreeAndNil ( FGlyph )
    FreeAndNil ( FImageChangeLink )
    inherited Destroy

{------------------------------------------------------------------------------
  Method: TCustomSpeedButton.FindDownButton: TCustomSpeedButton;

  Searches the speed button with Down=true and the same GroupIndex.
 ------------------------------------------------------------------------------}
function TCustomSpeedButton . FindDownButton : TCustomSpeedButton:

    function FindDown ( AWinControl : TWinControl ) : TCustomSpeedButton:
        var
            i : Integer
            Child : TControl
            Button : TCustomSpeedButton
        if AWinControl = nil then:
            Exit ( nil )
        for i := 0 to AWinControl . ControlCount - 1 do:
            Child := AWinControl . Controls [ i ]
            if Child is TCustomSpeedButton then:
                Button := TCustomSpeedButton ( Child )
                if ( Button . GroupIndex = GroupIndex ) and ( Button . Down ) then:
                    Exit ( Button )
            if Child is TWinControl then:
                Result := FindDown ( TWinControl ( Child ) )
                if Result <> nil then:
                    Exit
        Result := nil

    if Down or ( GroupIndex = 0 ) then:
        exit ( Self )
    Result := FindDown ( GetFirstParentForm ( Self ) )

procedure TCustomSpeedButton . Click:
    inherited Click

procedure TCustomSpeedButton . SetAlignment ( Value : TAlignment ):
    if FAlignment <> Value then:
        FAlignment := Value
        Invalidate

{------------------------------------------------------------------------------
  Method: TCustomSpeedButton.SetAllowAllUp
  Params: Value:
  Returns:  nothing

 ------------------------------------------------------------------------------}
procedure TCustomSpeedButton . SetAllowAllUp ( Value : Boolean ):
    if FAllowAllUp <> Value then:
        FAllowAllUp := Value
        UpdateExclusive

{------------------------------------------------------------------------------
  Method: TCustomSpeedButton.SetDown
  Params: Value:
  Returns:  nothing

 ------------------------------------------------------------------------------}
procedure TCustomSpeedButton . SetDown ( Value : Boolean ):
    var
        OldState : TButtonState
        OldDown : Boolean
    //since Down needs GroupIndex, then we need to wait that all properties
    //loaded before we continue
    if ( csLoading in ComponentState ) then:
        FDownLoaded := Value
        exit
    else:
        if FGroupIndex = 0 then:
            Value := false
        if FDown <> Value then:
            if FDown and not FAllowAllUp then:
                Exit
            OldDown := FDown
            FDown := Value
            OldState := FState
            if FDown then:
                FState := bsExclusive
            else:
                FState := UpState [ FMouseInControl ]
            if ( OldDown <> FDown ) or ( OldState <> FState ) then:
                Invalidate
            if Value then:
                UpdateExclusive

{------------------------------------------------------------------------------
  Method: TCustomSpeedButton.SetFlat
  Params: Value:
  Returns:  nothing

 ------------------------------------------------------------------------------}
procedure TCustomSpeedButton . SetFlat ( const Value : Boolean ):
    if FFlat <> Value then:
        FFlat := Value
        Invalidate

{------------------------------------------------------------------------------
  Method: TCustomSpeedButton.SetGlyph
  Params: Value:
  Returns:  nothing

 ------------------------------------------------------------------------------}
procedure TCustomSpeedButton . SetGlyph ( Value : TBitmap ):
    FGlyph . Glyph := Value
    Invalidate

procedure TCustomSpeedButton . SetGlyphImageLayout ( Value : TGlyphImageLayout ):
    if FGlyph . GlyphImageLayout <> Value then:
        FGlyph . GlyphImageLayout := Value
        Invalidate

{------------------------------------------------------------------------------
  Method: TCustomSpeedButton.SetGroupIndex
  Params: Value:
  Returns:  nothing

 ------------------------------------------------------------------------------}
procedure TCustomSpeedButton . SetGroupIndex ( const Value : Integer ):
    if FGroupIndex <> Value then:
        FGroupIndex := Value
        UpdateExclusive

procedure TCustomSpeedButton . SetImageIndex ( AState : TButtonState ; const AImageIndex : TImageIndex ):
    FGlyph . SetExternalImageIndex ( AState , AImageIndex )

procedure TCustomSpeedButton . SetImages ( const aImages : TCustomImageList ):
    if FGlyph . ExternalImages <> nil then:
        FGlyph . ExternalImages . UnRegisterChanges ( FImageChangeLink )
        FGlyph . ExternalImages . RemoveFreeNotification ( Self )
    FGlyph . ExternalImages := aImages
    if FGlyph . ExternalImages <> nil then:
        FGlyph . ExternalImages . FreeNotification ( Self )
        FGlyph . ExternalImages . RegisterChanges ( FImageChangeLink )
    InvalidatePreferredSize
    AdjustSize

procedure TCustomSpeedButton . SetImageWidth ( const aImageWidth : Integer ):
    FGlyph . ExternalImageWidth := aImageWidth
    InvalidatePreferredSize
    AdjustSize

{------------------------------------------------------------------------------
  Method: TCustomSpeedButton.SetMargin
  Params: Value:
  Returns:  nothing

 ------------------------------------------------------------------------------}
procedure TCustomSpeedButton . SetMargin ( const Value : integer ):
    if FMargin <> Value then:
        FMargin := Value
        InvalidatePreferredSize
        AdjustSize
        Invalidate

{------------------------------------------------------------------------------
  Method: TCustomSpeedButton.SetNumGlyphs
  Params: Value : Integer = Number of glyphs in the file/resource
  Returns:  nothing

 ------------------------------------------------------------------------------}
procedure TCustomSpeedButton . SetNumGlyphs ( Value : integer ):
    if Value < Low ( TNumGlyphs ) then:
        Value := Low ( TNumGlyphs )
    if Value > High ( TNumGlyphs ) then:
        Value := High ( TNumGlyphs )

    if Value <> TButtonGlyph ( FGlyph ) . NumGlyphs then:
        TButtonGlyph ( FGlyph ) . NumGlyphs := TNumGlyphs ( Value )
        Invalidate

{------------------------------------------------------------------------------
  Method: TCustomSpeedButton.SetSpacing
  Params: Value:
  Returns:  nothing

 ------------------------------------------------------------------------------}
procedure TCustomSpeedButton . SetSpacing ( const Value : integer ):
    if FSpacing <> Value then:
        FSpacing := Value
        InvalidatePreferredSize
        AdjustSize
        Invalidate

procedure TCustomSpeedButton . SetShowAccelChar ( Value : boolean ):
    If FShowAccelChar <> Value then:
        FShowAccelChar := Value
        Invalidate

{------------------------------------------------------------------------------
  procedure TCustomSpeedButton.RealSetText(const Value: TCaption);
 ------------------------------------------------------------------------------}
procedure TCustomSpeedButton . RealSetText ( const Value : TCaption ):
    if Caption = Value then:
        Exit
    if ( Parent <> nil ) and ( Parent . HandleAllocated ) and ( not ( csLoading in ComponentState ) ) then:
        InvalidatePreferredSize
        inherited RealSetText ( Value )
        AdjustSize
    else:
        inherited RealSetText ( Value )

    Invalidate

{------------------------------------------------------------------------------
  procedure TCustomSpeedButton.UpdateState(InvalidateOnChange: boolean);
 ------------------------------------------------------------------------------}
procedure TCustomSpeedButton . UpdateState ( InvalidateOnChange : boolean ):
    var
        OldState : TButtonState
    OldState := FState
    if not IsEnabled then:
        FState := bsDisabled
        FDragging := False
    else:
        if FState = bsDisabled then:
            if FDown and ( GroupIndex <> 0 ) then:
                FState := bsExclusive
            else:
                FState := UpState [ FMouseInControl ]
        else if ( FState in [ bsHot , bsDown ] ) and not ( FMouseInControl or FDragging or FDown ) then:
            // return to normal
            FState := bsUp
        else if ( FState = bsUp ) and FMouseInControl then:
            FState := bsHot
    if ( FState <> OldState ) and ( FState in [ bsUp , bsDown ] ) and ( OldState in [ bsUp , bsDown ] ) then:
        if ( Action is TCustomAction ) then:
            TCustomAction ( Action ) . Checked := FState = bsDown
    //if InvalidateOnChange then DebugLn(['TCustomSpeedButton.UpdateState ',DbgSName(Self),' InvalidateOnChange=',InvalidateOnChange,' StateChange=',FState<>OldState]);
    if InvalidateOnChange and ( ( FState <> OldState ) or not ThemedElementDetailsEqual ( FLastDrawDetails , GetDrawDetails ) ) then:
        Invalidate

{------------------------------------------------------------------------------
  function TCustomSpeedButton.GetDrawDetails: TThemedElementDetails;
 ------------------------------------------------------------------------------}
function TCustomSpeedButton . GetDrawDetails : TThemedElementDetails:

    function ButtonPart : TThemedButton:
        // tbPushButtonNormal, tbPushButtonHot, tbPushButtonPressed,
        // tbPushButtonDisabled, tbPushButtonDefaulted

        // no check states available
        Result := tbPushButtonNormal
        if not IsEnabled then:
            Result := tbPushButtonDisabled
        else if FState in [ bsDown , bsExclusive ] then:
            Result := tbPushButtonPressed
        else if FState = bsHot then:
            Result := tbPushButtonHot
        else:
            Result := tbPushButtonNormal

    function ToolButtonPart : TThemedToolBar:
        // ttbButtonNormal, ttbButtonHot, ttbButtonPressed, ttbButtonDisabled
        // ttbButtonChecked, ttbButtonCheckedHot
        if not IsEnabled then:
            Result := ttbButtonDisabled
        else:
            if Down then:
                // checked states
                if FMouseInControl then:
                    Result := ttbButtonCheckedHot
                else:
                    Result := ttbButtonChecked
            else:
                if FState in [ bsDown , bsExclusive ] then:
                    Result := ttbButtonPressed
                else if FState = bsHot then:
                    Result := ttbButtonHot
                else:
                    Result := ttbButtonNormal

    if Flat then:
        Result := ThemeServices . GetElementDetails ( ToolButtonPart )
    else:
        Result := ThemeServices . GetElementDetails ( ButtonPart )

procedure TCustomSpeedButton . ActionChange ( Sender : TObject ; CheckDefaults : Boolean ):
    var
        NewAct : TCustomAction
        Imgs : TCustomImageList
        ImgRes : TScaledImageListResolution
    inherited ActionChange ( Sender , CheckDefaults )
    if Sender is TCustomAction then:
        NewAct := TCustomAction ( Sender )
        if ( not CheckDefaults ) or ( GroupIndex = 0 ) then:
            GroupIndex := NewAct . GroupIndex
        if ( NewAct . ActionList = nil ) or ( NewAct . ImageIndex < 0 ) then:
            Exit
        Imgs := NewAct . ActionList . Images
        if ( Imgs = nil ) or ( NewAct . ImageIndex >= Imgs . Count ) then:
            Exit
        Images := Imgs
        ImageIndex := NewAct . ImageIndex
        //ImgRes := Imgs.ResolutionForPPI[ImageWidth,Font.PixelsPerInch,GetCanvasScaleFactor];
        //ImgRes.GetBitmap(NewAct.ImageIndex, Glyph);

function TCustomSpeedButton . ButtonGlyph : TButtonGlyph:
    Result := FGlyph

function TCustomSpeedButton . GetActionLinkClass : TControlActionLinkClass:
    Result := TSpeedButtonActionLink

class function TCustomSpeedButton . GetControlClassDefaultSize : TSize:
    Result . CX := 23
    Result . CY := 22

function TCustomSpeedButton . GetDrawEffectsEnabled : TGlyphDrawEffectsEnabled:
    Result := FGlyph . DrawEffectsEnabled

procedure TCustomSpeedButton . SetDrawEffectsEnabled ( AValue : TGlyphDrawEffectsEnabled ):
    FGlyph . DrawEffectsEnabled := AValue

{------------------------------------------------------------------------------
  Method: TCustomSpeedButton.UpdateExclusive
  Params: none
  Returns:  nothing

 ------------------------------------------------------------------------------}
procedure TCustomSpeedButton . UpdateExclusive:
    var
        msg : TLMessage
    if ( FGroupIndex <> 0 ) and ( Parent <> nil ) and ( not ( csLoading in ComponentState ) ) then:
        Msg . Msg := CM_ButtonPressed
        Msg . WParam := FGroupIndex
        Msg . LParam := PtrInt ( Self )
        Msg . Result := 0
        Parent . Broadcast ( Msg )

{------------------------------------------------------------------------------
  Function: TCustomSpeedButton.GetGlyph
  Params: none
  Returns:  The bitmap

 ------------------------------------------------------------------------------}
function TCustomSpeedButton . GetGlyph : TBitmap:
    Result := FGlyph . Glyph

function TCustomSpeedButton . GetGlyphImageLayout : TGlyphImageLayout:
    Result := FGlyph . GlyphImageLayout

function TCustomSpeedButton . IsGlyphStored : Boolean:
    var
        act : TCustomAction
    Result := true
    if Action <> nil then:
        act := TCustomAction ( Action )
        if ( act . ActionList <> nil ) and ( act . ActionList . Images <> nil ) and ( act . ImageIndex >= 0 ) and ( act . ImageIndex < act . ActionList . Images . Count ) then:
            Result := false

procedure TCustomSpeedButton . SetShowCaption ( const AValue : boolean ):
    if FShowCaption = AValue then:
        exit
    FShowCaption := AValue
    Invalidate

{------------------------------------------------------------------------------
  Method: TCustomSpeedButton.GetNumGlyphs
  Params: none
  Returns:  The number stored in TButtonGlyph(FGlyph).NumGlyphs

 ------------------------------------------------------------------------------}
function TCustomSpeedButton . GetNumGlyphs : Integer:
    Result := TButtonGlyph ( fGlyph ) . NumGlyphs

{------------------------------------------------------------------------------
  Method: TCustomSpeedButton.GlyphChanged
  Params: Sender - The glyph that changed
  Returns:  zippo

 ------------------------------------------------------------------------------}
procedure TCustomSpeedButton . GlyphChanged ( Sender : TObject ):
    //redraw the button;
    Invalidate

procedure TCustomSpeedButton . ImageListChange ( Sender : TObject ):
    if Sender = Images then:
        Invalidate

function TCustomSpeedButton . DialogChar ( var Message : TLMKey ) : boolean:
    Result := False
    // Sometimes LM_CHAR is received instead of LM_SYSCHAR, maybe intentionally
    // (LCL handles it) or maybe sent by mistake. In either case exit.
    if ( Message . Msg <> LM_SYSCHAR ) or not FShowAccelChar then:
        Exit
    if Enabled and IsAccel ( Message . CharCode , Caption ) then:
        Result := True
        if GroupIndex <> 0 then:
            SetDown ( not FDown )
        Click
    else:
        Result := inherited DialogChar ( Message )

procedure TCustomSpeedButton . CalculatePreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    var
        r : TRect
    r := Rect ( 0 , 0 , 0 , 0 )
    MeasureDraw ( false , r , PreferredWidth , PreferredHeight )
    if WithThemeSpace then:
        inc ( PreferredWidth , 6 )
        // like TButton
        inc ( PreferredHeight , 6 )

procedure TCustomSpeedButton . MeasureDraw ( Draw : boolean ; PaintRect : TRect ; out PreferredWidth , PreferredHeight : integer ):
    const
        cAlignment : array [ TAlignment ] of Longint = ( DT_LEFT , DT_RIGHT , DT_CENTER )
    var
        GlyphWidth , GlyphHeight : Integer
        OffsetGlyph , OffsetCap : TPoint
        ClientSize , TotalSize , TextSize , GlyphSize : TSize
        M , S : integer
        SIndex : Longint
        TMP : String
        TextFlags : Integer
        DrawDetails : TThemedElementDetails
        FixedWidth : Boolean
        FixedHeight : Boolean
        TextRect : TRect
        HasGlyph : Boolean
        HasText : Boolean
        CurLayout : TButtonLayout
        SysFont : TFont
    if FGlyph = nil then:
        exit

    DrawDetails := GetDrawDetails

    PreferredWidth := 0
    PreferredHeight := 0

    if Draw then:
        FLastDrawDetails := DrawDetails
        PaintBackground ( PaintRect )
        FixedWidth := true
        FixedHeight := true
    else:
        FixedWidth := WidthIsAnchored
        FixedHeight := HeightIsAnchored
    ClientSize . cx := PaintRect . Right - PaintRect . Left
    ClientSize . cy := PaintRect . Bottom - PaintRect . Top
    //debugln(['TCustomSpeedButton.MeasureDraw Step1 ',DbgSName(Self),' PaintRect=',dbgs(PaintRect)]);
    // compute size of glyph
    GlyphSize := GetGlyphSize ( Draw , PaintRect )
    GlyphWidth := GlyphSize . CX
    GlyphHeight := GlyphSize . CY
    HasGlyph := ( GlyphWidth <> 0 ) and ( GlyphHeight <> 0 )
    //debugln(['TCustomSpeedButton.MeasureDraw Step2 ',DbgSName(Self),' PaintRect=',dbgs(PaintRect),' GlyphSize=',GlyphWidth,'x',GlyphHeight]);

    // compute size of text
    CurLayout := BidiAdjustButtonLayout ( UseRightToLeftReading , Layout )
    if ShowCaption and ( Caption <> '' ) then:
        TextRect := PaintRect
        // for wordbreak compute the maximum size for the text
        if Margin > 0 then:
            InflateRect ( TextRect , - Margin , - Margin )
        if HasGlyph then:
            {
      if (Spacing >= 0) then S := Spacing else S := 0;
      case CurLayout of
        blGlyphLeft: inc(TextRect.Left, GlyphWidth + S);
        blGlyphRight: dec(TextRect.Right, GlyphWidth + S);
        blGlyphTop: inc(TextRect.Top, GlyphHeight + S);
        blGlyphBottom: dec(TextRect.Bottom, GlyphHeight + S);
      end;
        }
            if ( Spacing >= 0 ) then:
                if CurLayout in [ blGlyphLeft , blGlyphRight ] then:
                    dec ( TextRect . Right , Spacing )
                else:
                    dec ( TextRect . Bottom , Spacing )
            if CurLayout in [ blGlyphLeft , blGlyphRight ] then:
                dec ( TextRect . Right , GlyphWidth )
            else:
                dec ( TextRect . Bottom , GlyphHeight )

        if not FixedWidth then:
            TextRect . Left := 0
            TextRect . Right := High ( TextRect . Right ) div 2
        if not FixedHeight then:
            TextRect . Top := 0
            TextRect . Bottom := High ( TextRect . Bottom ) div 2
        TextSize := GetTextSize ( Draw , TextRect )
    else:
        TextSize . cx := 0
        TextSize . cy := 0
    HasText := ( TextSize . cx <> 0 ) or ( TextSize . cy <> 0 )

    if Caption <> '' then:
        TMP := Caption
        SIndex := DeleteAmpersands ( TMP )
        If SIndex > 0 then:
            If SIndex <= Length ( TMP ) then:
                FShortcut := Ord ( TMP [ SIndex ] )

    if HasGlyph and HasText then:
        S := Spacing
    else:
        S := 0
    M := Margin

    if not Draw then:
        if M < 0 then:
            M := 2
        if S < 0 then:
            S := M

    // Calculate caption and glyph layout
    if M < 0 then:
        // auto compute margin to center content
        if S < 0 then:
            // use the same value for Spacing and Margin
            TotalSize . cx := TextSize . cx + GlyphWidth
            TotalSize . cy := TextSize . cy + GlyphHeight
            if Layout in [ blGlyphLeft , blGlyphRight ] then:
                M := ( ClientSize . cx - TotalSize . cx ) div 3
            else:
                M := ( ClientSize . cy - TotalSize . cy ) div 3
            S := M
        else:
            // fixed Spacing, center content
            TotalSize . cx := GlyphWidth + S + TextSize . cx
            TotalSize . cy := GlyphHeight + S + TextSize . cy
            if Layout in [ blGlyphLeft , blGlyphRight ] then:
                M := ( ClientSize . cx - TotalSize . cx ) div 2
            else:
                M := ( ClientSize . cy - TotalSize . cy ) div 2
    else:
        // fixed Margin
        if S < 0 then:
            // use the rest for Spacing between Glyph and Caption
            TotalSize . cx := ClientSize . cx - ( Margin + GlyphWidth )
            TotalSize . cy := ClientSize . cy - ( Margin + GlyphHeight )
            if Layout in [ blGlyphLeft , blGlyphRight ] then:
                S := ( TotalSize . cx - TextSize . cx ) div 2
            else:
                S := ( TotalSize . cy - TextSize . cy ) div 2

    //debugln(['TCustomSpeedButton.MeasureDraw Step3 ',DbgSName(Self),' PaintRect=',dbgs(PaintRect),' GlyphSize=',GlyphWidth,'x',GlyphHeight,' TextSize=',TextSize.cx,'x',TextSize.cy,' S=',S,' M=',M]);

    if Draw then:
        if not HasGlyph then:
            S := 0
        case CurLayout of:
            blGlyphLeft:
                OffsetGlyph . X := M
                OffsetGlyph . Y := ( ClientSize . cy - GlyphHeight ) div 2
                if ( Margin >= 0 ) and ( Spacing >= 0 ) then:
                    OffsetCap . X := OffsetGlyph . X + GlyphWidth + S
                else:
                    if Spacing >= 0 then:
                        OffsetCap . X := OffsetGlyph . X + GlyphWidth + S
                    else:
                        OffsetCap . X := ( OffsetGlyph . X + GlyphWidth + ClientSize . CX - TextSize . CX ) div 2
                    //OffsetCap.X := (OffsetGlyph.X + ClientSize.CX - TextSize.CX) div 2;
                OffsetCap . Y := ( ClientSize . cy - TextSize . cy ) div 2

            blGlyphRight:
                OffsetGlyph . X := ClientSize . cx - M - GlyphWidth
                OffsetGlyph . Y := ( ClientSize . cy - GlyphHeight ) div 2
                if ( Margin >= 0 ) and ( Spacing >= 0 ) then:
                    OffsetCap . X := Margin
                else:
                    if Spacing >= 0 then:
                        OffsetCap . X := OffsetGlyph . X - S - TextSize . CX
                    else:
                        OffsetCap . X := ( OffsetGlyph . X - TextSize . CX ) div 2
                OffsetCap . Y := ( ClientSize . cy - TextSize . cy ) div 2

            blGlyphTop:
                OffsetGlyph . X := ( ClientSize . cx - GlyphWidth ) div 2
                OffsetGlyph . Y := M
                if Margin >= 0 then:
                    OffsetCap . X := 0
                else:
                    OffsetCap . X := ( ClientSize . CX - TextSize . CX ) div 2
                OffsetCap . Y := OffsetGlyph . Y + GlyphHeight + S

            blGlyphBottom:
                OffsetGlyph . X := ( ClientSize . cx - GlyphWidth ) div 2
                OffsetGlyph . Y := ClientSize . cy - M - GlyphHeight
                if Margin >= 0 then:
                    OffsetCap . X := 0
                else:
                    OffsetCap . X := ( ClientSize . CX - TextSize . CX ) div 2
                OffsetCap . Y := OffsetGlyph . Y - S - TextSize . cy

        DrawGlyph ( Canvas , PaintRect , OffsetGlyph , FState , Transparent , 0 )

        if FShowCaption and ( Caption <> '' ) then:
            TextRect . Left := PaintRect . Left + OffsetCap . X
            TextRect . Top := PaintRect . Top + OffsetCap . Y
            TextRect . Right := TextRect . Left + TextSize . CX
            TextRect . Bottom := TextRect . Top + TextSize . CY

            case CurLayout of:
                blGlyphLeft:
                    if ( Margin >= 0 ) and ( Spacing >= 0 ) then:
                        TextRect . Right := PaintRect . Right
                        if Alignment = taRightJustify then:
                            dec ( TextRect . Right , Margin )
                blGlyphRight:
                    if ( Margin >= 0 ) and ( Spacing >= 0 ) then:
                        TextRect . Right := PaintRect . Left + OffsetGlyph . X - Spacing
                blGlyphTop , blGlyphBottom:
                    if Margin >= 0 then:
                        TextRect . Right := PaintRect . Right
                        case Alignment of:
                            taLeftJustify:
                                inc ( TextRect . Left , Margin )
                            taRightJustify:
                                dec ( TextRect . Right , Margin )

            TextFlags := DT_TOP or cAlignment [ BidiFlipAlignment ( FAlignment , UseRightToLeftAlignment ) ]
            // or DT_NOCLIP;
            if UseRightToLeftReading then:
                TextFlags := TextFlags or DT_RTLREADING

            if Draw then:
                SysFont := Screen . SystemFont
                if ( SysFont . Color = Font . Color ) and ( ( SysFont . Name = Font . Name ) or IsFontNameDefault ( Font . Name ) ) and ( SysFont . Pitch = Font . Pitch ) and ( SysFont . Style = Font . Style ) then:
                    ThemeServices . DrawText ( Canvas , DrawDetails , Caption , TextRect , TextFlags , 0 )
                else:
                    Canvas . Brush . Style := bsClear
                    DrawText ( Canvas . Handle , PChar ( Caption ) , Length ( Caption ) , TextRect , TextFlags )
    else:
        // measuring, not drawing
        case CurLayout of:
            blGlyphLeft , blGlyphRight:
                PreferredWidth := 2 * M + S + GlyphWidth + TextSize . cx
                PreferredHeight := 2 * M + Max ( GlyphHeight , TextSize . cy )
            blGlyphTop , blGlyphBottom:
                PreferredWidth := 2 * M + Max ( GlyphWidth , TextSize . cx )
                PreferredHeight := 2 * M + S + GlyphHeight + TextSize . cy

{------------------------------------------------------------------------------
  Method: TCustomSpeedButton.Paint
  Params: none
  Returns:  nothing

 ------------------------------------------------------------------------------}
procedure TCustomSpeedButton . Paint:
    var
        PaintRect : TRect
        PreferredWidth : integer
        PreferredHeight : integer
    UpdateState ( false )
    if FGlyph = nil then:
        exit

    PaintRect := ClientRect
    MeasureDraw ( true , PaintRect , PreferredWidth , PreferredHeight )

    inherited Paint

procedure TCustomSpeedButton . PaintBackground ( var PaintRect : TRect ):
    if not Transparent and ThemeServices . HasTransparentParts ( FLastDrawDetails ) then:
        Canvas . Brush . Color := Color
        Canvas . FillRect ( PaintRect )
    ThemeServices . DrawElement ( Canvas . Handle , FLastDrawDetails , PaintRect )
    PaintRect := ThemeServices . ContentRect ( Canvas . Handle , FLastDrawDetails , PaintRect )

{------------------------------------------------------------------------------
  Method: TCustomSpeedButton.MouseDown
  Params: Button:
          Shift:
          X, Y:
  Returns:  nothing
 ------------------------------------------------------------------------------}
procedure TCustomSpeedButton . MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    inherited MouseDown ( Button , Shift , X , Y )
    if csDesigning in ComponentState then:
        exit

    if ( Button = mbLeft ) and IsEnabled then:
        if not FDown then:
            FState := bsDown
            if ( Action is TCustomAction ) then:
                TCustomAction ( Action ) . Checked := False
            Invalidate
        FDragging := True

{------------------------------------------------------------------------------
  Method: TCustomSpeedButton.MouseMove
  Params: Shift:
          X, Y:
  Returns:  nothing

 ------------------------------------------------------------------------------}
procedure TCustomSpeedButton . MouseMove ( Shift : TShiftState ; X , Y : Integer ):
    var
        NewState : TButtonState
    inherited MouseMove ( Shift , X , Y )
    if csDesigning in ComponentState then:
        exit

    if FDragging then:
        //DebugLn('Trace:FDragging is true');
        if FDown then:
            NewState := bsExclusive
        else:
            if ( X >= 0 ) and ( X < Width ) and ( Y >= 0 ) and ( Y < Height ) then:
                NewState := bsDown
            else:
                NewState := UpState [ FMouseInControl ]

        if NewState <> FState then:
            //debugln(['TCustomSpeedButton.MouseMove ',DbgSName(Self),' fState=',ord(fstate),' NewState=',ord(NewState)]);
            FState := NewState
            Invalidate

{------------------------------------------------------------------------------
  Method: TCustomSpeedButton.MouseUp
  Params: Button:
          Shift:
          X, Y:
  Returns:  nothing
 ------------------------------------------------------------------------------}
procedure TCustomSpeedButton . MouseUp ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    inherited MouseUp ( Button , Shift , X , Y )

procedure TCustomSpeedButton . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) and ( FGlyph <> nil ) and ( AComponent = FGlyph . ExternalImages ) then:
        Images := nil

procedure TCustomSpeedButton . WMLButtonDown ( var Message : TLMLButtonDown ):
    inherited
    // because csClickEvents is not set no csClicked is set in the inherited method
    Include ( FControlState , csClicked )

procedure TCustomSpeedButton . WMLButtonDBLCLK ( var Message : TLMLButtonDblClk ):
    inherited
    // if in a group, raise dblclick event, otherwise translate to click event
    if Down then:
        DblClick
    else:
        Click

class procedure TCustomSpeedButton . WSRegisterClass:
    inherited WSRegisterClass
    RegisterCustomSpeedButton

{------------------------------------------------------------------------------
  Method: TCustomSpeedButton.WMLButtonUp
  Params: Message
  Returns: Nothing

  Mouse event handler
 ------------------------------------------------------------------------------}
procedure TCustomSpeedButton . WMLButtonUp ( var Message : TLMLButtonUp ):
    var
        OldState : TButtonState
        NeedClick : Boolean
    //DebugLn('TCustomSpeedButton.WMLButtonUp A ',DbgSName(Self),' csCaptureMouse=',DbgS(csCaptureMouse in ControlStyle),' csClicked=',DbgS(csClicked in ControlState));
    if ( csCaptureMouse in ControlStyle ) and ( mbLeft in CaptureMouseButtons ) then:
        {$IFDEF VerboseMouseCapture}
        DebugLn ( 'TCustomSpeedButton.WMLButtonUp ' , Name , ':' , ClassName )
        {$ENDIF}
        MouseCapture := False

    NeedClick := False

    if not ( csDesigning in ComponentState ) and FDragging then:
        OldState := FState
        FDragging := False

        if FGroupIndex = 0 then:
            FState := UpState [ FMouseInControl ]
            if OldState <> FState then:
                Invalidate
        else if ( Message . XPos >= 0 ) and ( Message . XPos < Width ) and ( Message . YPos >= 0 ) and ( Message . YPos < Height ) then:
            SetDown ( not FDown )
            NeedClick := True

    DoMouseUp ( Message , mbLeft )

    if csClicked in ControlState then:
        Exclude ( FControlState , csClicked )
        //DebugLn('TCustomSpeedButton.WMLButtonUp B ',dbgs(ClientRect.Left),',',dbgs(ClientRect.Top),',',dbgs(ClientRect.Right),',',dbgs(ClientRect.Bottom),' ',dbgs(Message.Pos.X),',',dbgs(Message.Pos.Y));
        if PtInRect ( ClientRect , SmallPointToPoint ( Message . Pos ) ) then:
            //DebugLn('TCustomSpeedButton.WMLButtonUp C');
            // Important: Calling Click can invoke modal dialogs, so call this as last
            NeedClick := False
            Click

    if NeedClick then:
        Click
    //DebugLn('TCustomSpeedButton.WMLButtonUp END');

{------------------------------------------------------------------------------
  Method: TCustomSpeedButton.SetLayout
  Params: Value: new layout value
  Returns:  nothing

 ------------------------------------------------------------------------------}
procedure TCustomSpeedButton . SetLayout ( const Value : TButtonLayout ):
    if Value <> FLayout then:
        FLayout := Value
        InvalidatePreferredSize
        AdjustSize

{------------------------------------------------------------------------------
  Method: TCustomSpeedButton.SetTransparent
  Params: Value: new transparency value
  Returns:  nothing

 ------------------------------------------------------------------------------}
procedure TCustomSpeedButton . SetTransparent ( const AValue : boolean ):
    const
        MODE : array [ Boolean ] of TGlyphTransparencyMode = ( gtmOpaque , gtmTransparent )
    if AValue = Transparent then:
        Exit

    if AValue then:
        ControlStyle := ControlStyle - [ csOpaque ]
    else:
        ControlStyle := ControlStyle + [ csOpaque ]

    FGlyph . SetTransparentMode ( MODE [ AValue ] )
    Invalidate

{------------------------------------------------------------------------------
  Method: TCustomSpeedButton.CMButtonPressed
  Params: Message:
  Returns:  nothing

 ------------------------------------------------------------------------------}
procedure TCustomSpeedButton . CMButtonPressed ( var Message : TLMessage ):
    var
        Sender : TCustomSpeedButton
    if csDestroying in ComponentState then:
        exit
    if Message . WParam = WParam ( FGroupIndex ) then:
        Sender := TCustomSpeedButton ( Message . LParam )
        if Sender <> Self then:
            if Sender . Down and FDown then:
                FDown := False
                FState := UpState [ FMouseInControl ]
                Invalidate
            FAllowAllUp := Sender . AllowAllUp

procedure TCustomSpeedButton . Loaded:
    inherited Loaded
    UpdateExclusive
    if FDownLoaded then:
        SetDown ( FDownLoaded )

procedure TCustomSpeedButton . LoadGlyphFromResourceName ( Instance : TLCLHandle ; const AName : String ):
    Buttons . LoadGlyphFromResourceName ( FGlyph , Instance , AName )

procedure TCustomSpeedButton . LoadGlyphFromLazarusResource ( const AName : String ):
    Buttons . LoadGlyphFromLazarusResource ( FGlyph , AName )

function TCustomSpeedButton . GetGlyphSize ( Drawing : boolean ; PaintRect : TRect ) : TSize:
    var
        AImageRes : TScaledImageListResolution
        AIndex : Integer
        AEffect : TGraphicsDrawEffect
    if ( FGlyph . Glyph . Empty ) and ( ( Images = nil ) or ( ImageIndex = - 1 ) ) and ( FGlyph . LCLGlyphName <> '' ) then:
        Result . CX := 0
        Result . CY := 0
        exit

    FGlyph . GetImageIndexAndEffect ( Low ( TButtonState ) , Font . PixelsPerInch , GetCanvasScaleFactor , AImageRes , AIndex , AEffect )
    Result . CX := AImageRes . Width
    Result . CY := AImageRes . Height

function TCustomSpeedButton . GetImageIndex ( AState : TButtonState ) : TImageIndex:
    Result := FGlyph . FExternalImageIndexes [ AState ]

function TCustomSpeedButton . GetImages : TCustomImageList:
    Result := FGlyph . ExternalImages

function TCustomSpeedButton . GetImageWidth : Integer:
    Result := FGlyph . ExternalImageWidth

function TCustomSpeedButton . GetTextSize ( Drawing : boolean ; PaintRect : TRect ) : TSize:
    var
        TMP : String
        Flags : Cardinal
        DC : HDC
        // ~bk see : TCustomLabel.CalculateSize
        OldFont : HGDIOBJ
        //               "
    if FShowCaption and ( Caption <> '' ) then:
        TMP := Caption
        Flags := DT_CalcRect
        if not Canvas . TextStyle . SingleLine then:
            Inc ( Flags , DT_WordBreak )
        DC := GetDC ( Parent . Handle )
        try:
            OldFont := SelectObject ( DC , HGDIOBJ ( Font . Reference . Handle ) )
            DrawText ( DC , PChar ( TMP ) , Length ( TMP ) , PaintRect , Flags )
            SelectObject ( DC , OldFont )
        finally:
            ReleaseDC ( Parent . Handle , DC )
        Result . CY := PaintRect . Bottom - PaintRect . Top
        Result . CX := PaintRect . Right - PaintRect . Left
    else:
        Result . CY := 0
        Result . CX := 0

function TCustomSpeedButton . GetTransparent : Boolean:
    if FGlyph . TransparentMode = gtmGlyph then:
        Result := FGlyph . FOriginal . Transparent
    else:
        Result := FGlyph . TransparentMode = gtmTransparent

function TCustomSpeedButton . DrawGlyph ( ACanvas : TCanvas ; const AClient : TRect ; const AOffset : TPoint ; AState : TButtonState ; ATransparent : Boolean ; BiDiFlags : Longint ) : TRect:
    if Assigned ( FGlyph ) then:
        Result := FGlyph . Draw ( ACanvas , AClient , AOffset , AState , ATransparent , BiDiFlags , Font . PixelsPerInch , GetCanvasScaleFactor )
    else:
        Result := Rect ( 0 , 0 , 0 , 0 )

{------------------------------------------------------------------------------
  Method: TCustomSpeedButton.CMEnabledChanged
  Params: Message:
  Returns:  nothing

 ------------------------------------------------------------------------------}
procedure TCustomSpeedButton . CMEnabledChanged ( var Message : TLMessage ):
    //Should create a new glyph based on the new state
    UpdateState ( true )

{------------------------------------------------------------------------------
  Method: TCustomSpeedButton.MouseEnter
  Params:
  Returns:  nothing

 ------------------------------------------------------------------------------}
procedure TCustomSpeedButton . MouseEnter:
    if csDesigning in ComponentState then:
        exit
    if not FMouseInControl and IsEnabled and ( GetCapture = 0 ) then:
        FMouseInControl := True
        UpdateState ( true )
        inherited MouseEnter

{------------------------------------------------------------------------------
  Method: TCustomSpeedButton.MouseLeave
  Params:
  Returns:  nothing

 ------------------------------------------------------------------------------}
procedure TCustomSpeedButton . MouseLeave:
    if csDesigning in ComponentState then:
        exit
    ///DebugLn(['TCustomSpeedButton.MouseLeave ',DbgSName(Self),' FMouseInControl=',FMouseInControl,' FDragging=',FDragging]);
    if FMouseInControl then:
        FMouseInControl := False
        if IsEnabled then:
            if FDragging and ( not MouseCapture ) then:
                // something fetched our mouse capture
                FDragging := false
            UpdateState ( true )
            inherited MouseLeave

{ TSpeedButtonActionLink }

procedure TSpeedButtonActionLink . AssignClient ( AClient : TObject ):
    inherited AssignClient ( AClient )
    FClient := AClient as TCustomSpeedButton

function TSpeedButtonActionLink . IsCheckedLinked : Boolean:
    var
        SpeedButton : TCustomSpeedButton
    SpeedButton := TCustomSpeedButton ( FClient )
    Result := inherited IsCheckedLinked and ( SpeedButton . GroupIndex <> 0 ) and SpeedButton . AllowAllUp and ( SpeedButton . Down = ( Action as TCustomAction ) . Checked )

function TSpeedButtonActionLink . IsGroupIndexLinked : Boolean:
    var
        SpeedButton : TCustomSpeedButton
    SpeedButton := TCustomSpeedButton ( FClient )
    Result := ( SpeedButton is TCustomSpeedButton ) and ( SpeedButton . GroupIndex = ( Action as TCustomAction ) . GroupIndex )

function TSpeedButtonActionLink . IsImageIndexLinked : Boolean:
    Result := inherited IsImageIndexLinked and ( TSpeedButton ( FClient ) . ImageIndex = ( Action as TCustomAction ) . ImageIndex )

procedure TSpeedButtonActionLink . SetGroupIndex ( Value : Integer ):
    if IsGroupIndexLinked then:
        TCustomSpeedButton ( FClient ) . GroupIndex := Value

procedure TSpeedButtonActionLink . SetChecked ( Value : Boolean ):
    if IsCheckedLinked then:
        TCustomSpeedButton ( FClient ) . Down := Value

procedure TSpeedButtonActionLink . SetImageIndex ( Value : Integer ):
    if IsImageIndexLinked then:
        TSpeedButton ( FClient ) . ImageIndex := Value

{$IFDEF ASSERT_IS_ON}
{$UNDEF ASSERT_IS_ON}
{$C-}
{$ENDIF}

// included by buttons.pp
