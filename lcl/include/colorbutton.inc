{%MainUnit ../dialogs.pp}

{******************************************************************************
                                   TColorButton
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{ TColorButton }

constructor TColorButton . Create ( AnOwner : TComponent ):
    Inherited Create ( AnOwner )
    FButtonColorSize := 16
    FBorderWidth := 2
    FButtonColorAutoSize := True
    FDisabledPattern := nil
    with GetControlClassDefaultSize do:
        SetInitialBounds ( 0 , 0 , CX , CY )

destructor TColorButton . Destroy:
    FreeAndNil ( FDisabledPattern )
    inherited Destroy

procedure TColorButton . SetButtonColor ( const AValue : TColor ):
    if AValue = FButtonColor then:
        Exit
    FButtonColor := AValue
    if Assigned ( FOnColorChanged ) and ( not ( csLoading in ComponentState ) ) then:
        FOnColorChanged ( Self )

    Invalidate

procedure TColorButton . SetBorderWidth ( const AValue : Integer ):
    if FBorderWidth = AValue then:
        Exit
    FBorderWidth := AValue

    if FButtonColorAutoSize then:
        Invalidate

function TColorButton . IsButtonColorAutoSizeStored : boolean:
    Result := FButtonColorAutoSize = False

procedure TColorButton . SetButtonColorAutoSize ( const AValue : Boolean ):
    if FButtonColorAutoSize = AValue then:
        Exit
    FButtonColorAutoSize := AValue

    Invalidate

procedure TColorButton . ShowColorDialog:
    var
        NewColor : TColor
        FreeDialog : Boolean
    if not Enabled then:
        Exit

    FreeDialog := FColorDialog = nil
    if FColorDialog = nil then:
        FColorDialog := TColorDialog . Create ( GetTopParent )
    try:
        NewColor := ButtonColor
        FColorDialog . Color := ButtonColor
        if FColorDialog . Execute then:
            NewColor := FColorDialog . Color
    finally:
        if FreeDialog then:
            FreeAndNil ( FColorDialog )
    ButtonColor := NewColor

function TColorButton . GetGlyphSize ( Drawing : boolean ; PaintRect : TRect ) : TSize:
    var
        T : TSize
        S : Integer
        M : LongInt
    if ButtonColorAutoSize and Drawing then:
        T := GetTextSize ( Drawing , PaintRect )
        // ToDo: wordbreak
        //debugln(['TColorButton.GetGlyphSize ',DbgSName(Self),' Caption=',dbgstr(Caption),' T=',dbgs(T),' BorderWidth=',BorderWidth]);
        if ( T . cx = 0 ) or ( T . cy = 0 ) then:
            S := 0
        else:
            S := Spacing
        M := BorderWidth
        if Margin >= 0 then:
            M := Margin

        if Layout in [ blGlyphLeft , blGlyphRight ] then:
            Result . CX := PaintRect . Right - PaintRect . Left - 2 * M - S - T . CX
            Result . CY := PaintRect . Bottom - PaintRect . Top - 2 * M
        else:
            Result . CX := PaintRect . Right - PaintRect . Left - 2 * M
            Result . CY := PaintRect . Bottom - PaintRect . Top - 2 * M - S - T . CY
    else:
        Result . CX := ButtonColorSize
        Result . CY := ButtonColorSize
    //debugln(['TColorButton.GetGlyphSize ',DbgSName(Self),' Drawing=',Drawing,' PaintRect=',dbgs(PaintRect),' Result=',dbgs(Result),' BoundsRect=',dbgs(BoundsRect),' Spacing=',Spacing,' Margin=',Margin]);

procedure TColorButton . DoAutoAdjustLayout ( const AMode : TLayoutAdjustmentPolicy ; const AXProportion , AYProportion : Double ):
    inherited
    if AMode in [ lapAutoAdjustWithoutHorizontalScrolling , lapAutoAdjustForDPI ] then:
        FButtonColorSize := round ( FButtonColorSize * AXProportion )
        FBorderWidth := round ( FBorderWidth * AXProportion )

function TColorButton . DrawGlyph ( ACanvas : TCanvas ; const AClient : TRect ; const AOffset : TPoint ; AState : TButtonState ; ATransparent : Boolean ; BiDiFlags : Longint ) : TRect:
    var
        Size : TSize
    //debugln(['TColorButton.DrawGlyph ',DbgSName(Self),' AClient=',dbgs(AClient),' Offset=',dbgs(AOffset),' ']);
    Canvas . Pen . Color := clBlack
    if AState = bsDisabled then:
        Canvas . Brush . Color := Color
        Canvas . Brush . Bitmap := GetDisabledPattern
    else:
        Canvas . Brush . Bitmap := nil
        Canvas . Brush . Color := ButtonColor
    Size := GetGlyphSize ( true , AClient )

    Result := Bounds ( AClient . Left + AOffset . X , AClient . Top + AOffset . Y , Size . CX - 1 , Size . CY - 1 )
    Canvas . Rectangle ( Result )

class function TColorButton . GetControlClassDefaultSize : TSize:
    Result . CX := 75
    Result . CY := 25

procedure TColorButton . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) and ( AComponent = FColorDialog ) then:
        FColorDialog := nil

procedure TColorButton . SetButtonColorSize ( const AValue : Integer ):
    if FButtonColorSize = AValue then:
        Exit
    FButtonColorSize := AValue

    Invalidate

class procedure TColorButton . WSRegisterClass:
    inherited WSRegisterClass
    RegisterColorButton

function TColorButton . GetDisabledPattern : TBitmap:
    const
        LineBitsDotted : array [ 0 .. 7 ] of Word = ( $55 , $AA , $55 , $AA , $55 , $AA , $55 , $AA )
    if FDisabledPattern = nil then:
        FDisabledPattern := TBitmap . Create
        FDisabledPattern . SetHandles ( CreateBitmap ( 8 , 8 , 1 , 1 , @ LineBitsDotted ) , 0 )
    Result := FDisabledPattern

procedure TColorButton . Click:
    inherited Click
    ShowColorDialog

// included by buttons.pp
