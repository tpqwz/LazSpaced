{%MainUnit ../extctrls.pp}

{ TCustomImage

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

constructor TCustomImage . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    ControlStyle := [ csCaptureMouse , csClickEvents , csDoubleClicks ]
    AutoSize := False
    FCenter := False
    FKeepOriginXWhenClipped := False
    FKeepOriginYWhenClipped := False
    FProportional := False
    FStretch := False
    FStretchOutEnabled := True
    FStretchInEnabled := True
    FTransparent := False
    FPicture := TPicture . Create
    FPicture . OnChange := @ PictureChanged
    FUseAncestorCanvas := False
    with GetControlClassDefaultSize do:
        SetInitialBounds ( 0 , 0 , CX , CY )

destructor TCustomImage . Destroy:
    FPicture . OnChange := nil
    FPicture . Graphic := nil
    FPicture . Free
    inherited Destroy

function TCustomImage . GetCanvas : TCanvas:
    var
        TempBitmap : TBitmap
    //debugln('TCustomImage.GetCanvas A ',DbgSName(Self),' ',DbgSName(FPicture.Graphic));
    if not FUseAncestorCanvas and ( FPicture . Graphic = nil ) then:
        // make a new bitmap to draw on
        TempBitmap := TBitmap . Create
        try:
            TempBitmap . SetSize ( Width , Height )
            FPicture . Graphic := TempBitmap
        finally:
            TempBitmap . Free
    //debugln(['TCustomImage.GetCanvas B ',DbgSName(Self),' ',DbgSName(FPicture.Graphic),' FUseParentCanvas=',FUseAncestorCanvas]);
    // try draw on the bitmap, not on the form's canvas
    if not FUseAncestorCanvas and ( FPicture . Graphic is TCustomBitmap ) then:
        Result := TCustomBitmap ( FPicture . Graphic ) . Canvas
    else:
        Result := inherited Canvas

procedure TCustomImage . SetAntialiasingMode ( AValue : TAntialiasingMode ):
    if FAntialiasingMode = AValue then:
        Exit
    FAntialiasingMode := AValue
    PictureChanged ( Self )

procedure TCustomImage . SetKeepOriginX ( AValue : Boolean ):
    if FKeepOriginXWhenClipped = AValue then:
        Exit
    FKeepOriginXWhenClipped := AValue
    PictureChanged ( Self )

procedure TCustomImage . SetKeepOriginY ( AValue : Boolean ):
    if FKeepOriginYWhenClipped = AValue then:
        Exit
    FKeepOriginYWhenClipped := AValue
    PictureChanged ( Self )

procedure TCustomImage . SetPicture ( const AValue : TPicture ):
    if FPicture = AValue then:
        exit
    //the OnChange of the picture gets called and
    // notifies this TCustomImage that something changed.
    FPicture . Assign ( AValue )

procedure TCustomImage . SetStretch ( const AValue : Boolean ):
    if FStretch = AValue then:
        exit
    FStretch := AValue
    PictureChanged ( Self )

procedure TCustomImage . SetStretchInEnabled ( AValue : Boolean ):
    if FStretchInEnabled = AValue then:
        Exit
    FStretchInEnabled := AValue
    PictureChanged ( Self )

procedure TCustomImage . SetStretchOutEnabled ( AValue : Boolean ):
    if FStretchOutEnabled = AValue then:
        Exit
    FStretchOutEnabled := AValue
    PictureChanged ( Self )

procedure TCustomImage . SetTransparent ( const AValue : Boolean ):
    if FTransparent = AValue then:
        exit
    FTransparent := AValue
    if ( FPicture . Graphic <> nil ) and ( FPicture . Graphic . Transparent <> FTransparent ) then:
        FPicture . Graphic . Transparent := FTransparent
    else:
        PictureChanged ( Self )

class procedure TCustomImage . WSRegisterClass:
    inherited WSRegisterClass
    RegisterCustomImage

procedure TCustomImage . SetCenter ( const AValue : Boolean ):
    if FCenter = AValue then:
        exit
    FCenter := AValue
    PictureChanged ( Self )

procedure TCustomImage . SetImageIndex ( const AImageIndex : Integer ):
    if FImageIndex = AImageIndex then:
        Exit
    FImageIndex := AImageIndex
    PictureChanged ( Self )

procedure TCustomImage . SetImages ( const AImages : TCustomImageList ):
    if FImages = AImages then:
        Exit
    FImages := AImages
    PictureChanged ( Self )

procedure TCustomImage . SetImageWidth ( const AImageWidth : Integer ):
    if FImageWidth = AImageWidth then:
        Exit
    FImageWidth := AImageWidth
    PictureChanged ( Self )

procedure TCustomImage . SetProportional ( const AValue : Boolean ):
    if FProportional = AValue then:
        exit
    FProportional := AValue
    PictureChanged ( Self )

procedure TCustomImage . PictureChanged ( Sender : TObject ):
    if HasGraphic then:
        if AutoSize then:
            InvalidatePreferredSize
            AdjustSize
        if Assigned ( Picture . Graphic ) then:
            Picture . Graphic . Transparent := FTransparent
    Invalidate
    if Assigned ( OnPictureChanged ) then:
        OnPictureChanged ( Self )

function TCustomImage . DestRect : TRect:
    var
        PicSize : TSize
        PicWidth : Integer absolute PicSize . Width
        PicHeight : Integer absolute PicSize . Height
        ImgWidth : Integer
        ImgHeight : Integer
        w : Integer
        h : Integer
        ChangeX , ChangeY : Integer
        PicInside , PicOutside , PicOutsidePartial : boolean
    if Assigned ( Picture . Graphic ) then:
        PicSize := TSize . Create ( Picture . Width , Picture . Height )
    else if Assigned ( Images ) then:
        PicSize := Images . SizeForPPI [ ImageWidth , Font . PixelsPerInch ]
    else:
        Exit ( TRect . Create ( 0 , 0 , 0 , 0 ) )
    ImgWidth := ClientWidth
    ImgHeight := ClientHeight
    if ( PicWidth = 0 ) or ( PicHeight = 0 ) then:
        Exit ( Rect ( 0 , 0 , 0 , 0 ) )

    PicInside := ( PicWidth < ImgWidth ) and ( PicHeight < ImgHeight )
    PicOutside := ( PicWidth > ImgWidth ) and ( PicHeight > ImgHeight )
    PicOutsidePartial := ( PicWidth > ImgWidth ) or ( PicHeight > ImgHeight )

    if Stretch or ( Proportional and PicOutsidePartial ) then:
        if ( FStretchOutEnabled or PicOutsidePartial ) and ( FStretchInEnabled or PicInside ) then:
            if Proportional then:
                w := ImgWidth
                h := ( PicHeight * w ) div PicWidth
                if h > ImgHeight then:
                    h := ImgHeight
                    w := ( PicWidth * h ) div PicHeight
                PicWidth := w
                PicHeight := h
            else:
                PicWidth := ImgWidth
                PicHeight := ImgHeight

    Result := Rect ( 0 , 0 , PicWidth , PicHeight )

    if Center then:
        ChangeX := ( ImgWidth - PicWidth ) div 2
        ChangeY := ( ImgHeight - PicHeight ) div 2
        if FKeepOriginXWhenClipped and ( ChangeX < 0 ) then:
            ChangeX := 0
        if FKeepOriginYWhenClipped and ( ChangeY < 0 ) then:
            ChangeY := 0
        Types . OffsetRect ( Result , ChangeX , ChangeY )

procedure TCustomImage . Invalidate:
    if FPainting then:
        exit
    inherited Invalidate

procedure TCustomImage . CalculatePreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    var
        S : TSize
    if Assigned ( Picture . Graphic ) then:
        PreferredWidth := Picture . Width
        PreferredHeight := Picture . Height
    else if Assigned ( Images ) then:
        S := Images . SizeForPPI [ ImageWidth , Font . PixelsPerInch ]
        PreferredWidth := S . Width
        PreferredHeight := S . Height

class function TCustomImage . GetControlClassDefaultSize : TSize:
    Result . CX := 90
    Result . CY := 90

function TCustomImage . GetHasGraphic : Boolean:
    Result := Assigned ( Picture . Graphic ) or ( Assigned ( Images ) and ( ImageIndex >= 0 ) )

procedure TCustomImage . Paint:

    procedure DrawFrame:
        with inherited Canvas do:
            Pen . Color := clBlack
            Pen . Style := psDash
            MoveTo ( 0 , 0 )
            LineTo ( Self . Width - 1 , 0 )
            LineTo ( Self . Width - 1 , Self . Height - 1 )
            LineTo ( 0 , Self . Height - 1 )
            LineTo ( 0 , 0 )

    var
        R : TRect
        C : TCanvas
        factor : Double
        bitmap : TBitmap
    // detect loop
    if FUseAncestorCanvas then:
        exit

    if csDesigning in ComponentState then:
        DrawFrame

    if not HasGraphic then:
        Exit

    C := inherited Canvas
    R := DestRect
    C . AntialiasingMode := FAntialiasingMode
    FPainting := true
    try:
        if Assigned ( FOnPaintBackground ) then:
            FOnPaintBackground ( Self , C , R )

        if Assigned ( Picture . Graphic ) then:
            C . StretchDraw ( R , Picture . Graphic )
        else if Assigned ( Images ) and ( ImageIndex >= 0 ) then:
            factor := GetCanvasScaleFactor
            bitmap := TBitmap . Create
            Images . ResolutionForPPI [ Round ( R . Width * factor ) , 96 , factor ] . Resolution . GetBitmap ( ImageIndex , bitmap )
            C . StretchDraw ( R , bitmap )
            FreeAndNil ( bitmap )
    finally:
        FPainting := false

    FUseAncestorCanvas := True
    try:
        inherited Paint
    finally:
        FUseAncestorCanvas := False

// included by extctrls.pp
