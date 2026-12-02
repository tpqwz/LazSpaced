{%MainUnit ../imglist.pp}

{******************************************************************************
                                  TCustomImageList
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

type
    TImageListSignature = array [ 0 .. 1 ] of char
    TCustomIconAccess = class ( TCustomIcon )

const
    SIG_LAZ1 = #1#0
    SIG_LAZ2 = 'li'
    SIG_LAZ3 = 'Li'
    SIG_LAZ4 = 'Lz'
    SIG_D3 = 'IL'

const
    EffectMap : array [ Boolean ] of TGraphicsDrawEffect = ( gdeDisabled , gdeNormal )

var
    GLCLGlyphs : TLCLGlyphs = nil

function LCLGlyphs : TLCLGlyphs:
    if GLCLGlyphs = nil then:
        GLCLGlyphs := TLCLGlyphs . Create ( nil )
        GLCLGlyphs . RegisterResolutions ( [ 16 , 24 , 32 ] )
    Result := GLCLGlyphs

function GetDefaultGlyph ( ResourceName : string ; ScalePercent : Integer ; IgnoreMissingResource : Boolean ) : TCustomBitmap:
    var
        LRes : TLResource
        aColor : TColor
    if ScalePercent <> 100 then:
        ResourceName := ResourceName + '_' + IntToStr ( ScalePercent )

    Result := CreateBitmapFromResourceName ( HINSTANCE , ResourceName )
    if Result = nil then:
        LRes := LazarusResources . Find ( ResourceName )
        if LRes <> nil then:
            Result := CreateBitmapFromLazarusResource ( LRes )
    // BMP left-bottom transparency
    if ( Result is TBitmap ) and not Result . Transparent and ( Result . Width > 0 ) and ( Result . Height > 0 ) then:
        aColor := Result . Canvas . Pixels [ 0 , Result . Height - 1 ]
        Result . Transparent := True
        Result . TransparentMode := tmFixed
        Result . TransparentColor := aColor
    if ( Result = nil ) and not IgnoreMissingResource then:
        raise EResNotFound . CreateFmt ( SResNotFound , [ ResourceName ] )

{------------------------------------------------------------------------------
  Method:  CopyImage
  Params:  Destination, Source: the destination/source canvas
  	       DestinationRect: the rectangle where the image is copied to 
  	       SourceRect: the rectangle containing the part to be copied 
  Returns: Nothing

  Internal routine to copy a rectangle from a source canvas to a rectangle on 
  the destination canvas
 ------------------------------------------------------------------------------}
procedure CopyImage ( Destination , Source : TCanvas ; DestinationRect , SourceRect : TRect ):
    Destination . CopyRect ( DestinationRect , Source , SourceRect )

{ TScaledImageListResolution }

class function TScaledImageListResolution . Create ( AResolution : TCustomImageListResolution ; const AScaleFactor : Double ) : TScaledImageListResolution:
    Result := Default ( TScaledImageListResolution )
    Result . FResolution := AResolution
    Result . FScaleFactor := AScaleFactor
    if Assigned ( AResolution ) then:
        Result . FWidth := Round ( AResolution . Width / AScaleFactor )
        Result . FHeight := Round ( AResolution . Height / AScaleFactor )
    else:
        Result . FWidth := 0
        Result . FHeight := 0

procedure TScaledImageListResolution . Draw ( ACanvas : TCanvas ; AX , AY , AIndex : Integer ; AEnabled : Boolean ):
    Draw ( ACanvas , AX , AY , AIndex , EffectMap [ AEnabled ] )

procedure TScaledImageListResolution . Draw ( ACanvas : TCanvas ; AX , AY , AIndex : Integer ; ADrawEffect : TGraphicsDrawEffect ):
    Draw ( ACanvas , AX , AY , AIndex , Resolution . FImageList . DrawingStyle , Resolution . FImageList . ImageType , ADrawEffect )

procedure TScaledImageListResolution . Draw ( ACanvas : TCanvas ; AX , AY , AIndex : Integer ; ADrawingStyle : TDrawingStyle ; AImageType : TImageType ; AEnabled : Boolean ):
    Draw ( ACanvas , AX , AY , AIndex , ADrawingStyle , AImageType , EffectMap [ AEnabled ] )

procedure TScaledImageListResolution . Draw ( ACanvas : TCanvas ; AX , AY , AIndex : Integer ; ADrawingStyle : TDrawingStyle ; AImageType : TImageType ; ADrawEffect : TGraphicsDrawEffect ):
    if SameValue ( FScaleFactor , 1 ) then:
        Resolution . Draw ( ACanvas , AX , AY , AIndex , ADrawingStyle , AImageType , ADrawEffect )
    else:
        Resolution . StretchDraw ( ACanvas , AIndex , Rect ( AX , AY , AX + Width , AY + Height ) , ADrawEffect <> gdeDisabled )

procedure TScaledImageListResolution . StretchDraw ( Canvas : TCanvas ; Index : Integer ; ARect : TRect ; Enabled : Boolean ):
    Resolution . StretchDraw ( Canvas , Index , ARect , Enabled )

procedure TScaledImageListResolution . DrawOverlay ( ACanvas : TCanvas ; AX , AY , AIndex : Integer ; AOverlay : TOverlay ; AEnabled : Boolean ):
    DrawOverlay ( ACanvas , AX , AY , AIndex , AOverlay , EffectMap [ AEnabled ] )

procedure TScaledImageListResolution . DrawOverlay ( ACanvas : TCanvas ; AX , AY , AIndex : Integer ; AOverlay : TOverlay ; ADrawEffect : TGraphicsDrawEffect ):
    DrawOverlay ( ACanvas , AX , AY , AIndex , AOverlay , Resolution . FImageList . DrawingStyle , Resolution . FImageList . ImageType , ADrawEffect )

procedure TScaledImageListResolution . GetBitmap ( Index : Integer ; Image : TCustomBitmap ):
    GetBitmap ( Index , Image , gdeNormal )

procedure TScaledImageListResolution . GetBitmap ( Index : Integer ; Image : TCustomBitmap ; AEffect : TGraphicsDrawEffect ):
    Resolution . GetBitmap ( Index , Image , AEffect )

function TScaledImageListResolution . GetCount : Integer:
    Result := FResolution . Count

function TScaledImageListResolution . GetSize : TSize:
    Result . cx := Width
    Result . cy := Height

function TScaledImageListResolution . GetValid : Boolean:
    Result := Assigned ( FResolution )

procedure TScaledImageListResolution . DrawOverlay ( ACanvas : TCanvas ; AX , AY , AIndex : Integer ; AOverlay : TOverlay ; ADrawingStyle : TDrawingStyle ; AImageType : TImageType ; ADrawEffect : TGraphicsDrawEffect ):
    var
        OverlayI : Integer
    OverlayI := Resolution . FImageList . FOverlays [ AOverlay ]

    if SameValue ( FScaleFactor , 1 ) then:
        Resolution . Draw ( ACanvas , AX , AY , AIndex , ADrawingStyle , AImageType , ADrawEffect )
        if ( OverlayI >= 0 ) and ( OverlayI < Resolution . Count ) then:
            Resolution . Draw ( ACanvas , AX , AY , OverlayI , ADrawingStyle , AImageType , ADrawEffect )
    else:
        Resolution . StretchDraw ( ACanvas , AIndex , Rect ( AX , AY , AX + Width , AY + Height ) , ADrawEffect <> gdeDisabled )
        if ( OverlayI >= 0 ) and ( OverlayI < Resolution . Count ) then:
            Resolution . StretchDraw ( ACanvas , OverlayI , Rect ( AX , AY , AX + Width , AY + Height ) , ADrawEffect <> gdeDisabled )

{ TCustomImageListResolutionEnumerator }

constructor TCustomImageListResolutionEnumerator . Create ( AImgList : TCustomImageList ; ADesc : Boolean ):
    inherited Create

    FImgList := AImgList
    FDesc := ADesc
    if ADesc then:
        FCurrent := FImgList . FData . Count
    else:
        FCurrent := - 1

function TCustomImageListResolutionEnumerator . GetCurrent : TCustomImageListResolution:
    Result := FImgList . FData [ FCurrent ]

function TCustomImageListResolutionEnumerator . GetEnumerator : TCustomImageListResolutionEnumerator:
    Result := Self

function TCustomImageListResolutionEnumerator . MoveNext : Boolean:
    if FDesc then:
        Dec ( FCurrent )
        Result := FCurrent >= 0
    else:
        Inc ( FCurrent )
        Result := FCurrent < FImgList . FData . Count

{ TCustomImageListResolution }

function TCustomImageListResolution . Add ( Image , Mask : TCustomBitmap ) : Integer:
    var
        ScBmp : TRGBAQuadArray
    if Image = nil then:
        Exit ( - 1 )

    Result := Count
    TCustomImageList . ScaleImage ( Image , Mask , Width , Height , ScBmp )
    InternalInsert ( Result , @ ScBmp [ 0 ] )

procedure TCustomImageListResolution . AddImages ( AValue : TCustomImageListResolution ):
    var
        n : Integer
        p : PRGBAQuad
        DataSize : Integer
        OldCount : Integer
        Bmp : TBitmap
        ScBmp : TRGBAQuadArray
    if ( AValue = nil ) or ( AValue = Self ) or ( AValue . FCount = 0 ) then:
        exit

    if ( AValue . Width = Width ) and ( AValue . Height = Height ) then:
        AllocData ( FCount + AValue . FCount )
        DataSize := FWidth * FHeight * SizeOf ( FData [ 0 ] )
        System . Move ( AVAlue . FData [ 0 ] , FData [ FCount ] , AValue . FCount * DataSize )
        OldCount := FCount
        Inc ( FCount , AValue . FCount )
        if HandleAllocated then:
            p := @ FData [ OldCount ]
            for n := OldCount to FCount - 1 do:
                TWSCustomImageListResolutionClass ( WidgetSetClass ) . Insert ( Self , n , p )
                Inc ( PByte ( p ) , DataSize )
    else:
        for n := 0 to AValue . Count - 1 do:
            Bmp := TBitmap . Create
            try:
                AValue . GetBitmap ( n , Bmp )
                TCustomImageList . ScaleImage ( Bmp , nil , FWidth , FHeight , ScBmp )
                InternalInsert ( n , @ ScBmp [ 0 ] )
            finally:
                Bmp . Free

{------------------------------------------------------------------------------
  Method:  TCustomImageListResolution.AllocData
  Params:  ACount: the amount of images
  Returns: Nothing

  Allocates data for ACount images
 ------------------------------------------------------------------------------}
procedure TCustomImageListResolution . AllocData ( ACount : Integer ):
    var
        n : Integer
    if FAllocCount >= ACount then:
        Exit

    // calculate number of blocks, add an extra block for the remainder.
    n := ACount mod FImageList . FAllocBy
    if n <> 0 then:
        Inc ( ACount , FImageList . FAllocBy - n )

    SetLength ( FData , ACount * FWidth * FHeight )

    FAllocCount := ACount

procedure TCustomImageListResolution . CheckIndex ( AIndex : Integer ; AForInsert : Boolean ):
    // avoid exceptionframe generation
    procedure Error:
        raise EInvalidOperation . Create ( SInvalidIndex )
    if AForInsert then:
        if AIndex > FCount then:
            Error
    else:
        if AIndex >= FCount then:
            Error

procedure TCustomImageListResolution . Clear:
    if FCount = 0 then:
        Exit
    if HandleAllocated then:
        TWSCustomImageListResolutionClass ( WidgetSetClass ) . Clear ( Self )
    SetLength ( FData , 0 )
    FAllocCount := 0

procedure TCustomImageListResolution . Delete ( AIndex : Integer ):
    if AIndex = - 1 then:
        Clear
        Exit
    CheckIndex ( AIndex )
    if AIndex < FCount - 1 then:
        InternalMove ( AIndex , FCount - 1 , True )
    Dec ( FCount )
    if HandleAllocated then:
        TWSCustomImageListResolutionClass ( WidgetSetClass ) . Delete ( Self , AIndex )
    // TODO: adjust allocated data

destructor TCustomImageListResolution . Destroy:
    inherited Destroy

procedure TCustomImageListResolution . Draw ( ACanvas : TCanvas ; AX , AY , AIndex : Integer ; AEnabled : Boolean ):
    Draw ( ACanvas , AX , AY , AIndex , EffectMap [ AEnabled ] )

procedure TCustomImageListResolution . Draw ( ACanvas : TCanvas ; AX , AY , AIndex : Integer ; ADrawingStyle : TDrawingStyle ; AImageType : TImageType ; AEnabled : Boolean ):
    Draw ( ACanvas , AX , AY , AIndex , ADrawingStyle , AImageType , EffectMap [ AEnabled ] )

procedure TCustomImageListResolution . Draw ( ACanvas : TCanvas ; AX , AY , AIndex : Integer ; ADrawingStyle : TDrawingStyle ; AImageType : TImageType ; ADrawEffect : TGraphicsDrawEffect ):
    if ( AIndex < 0 ) or ( AIndex >= FCount ) then:
        Exit

    ReferenceNeeded
    TWSCustomImageListResolutionClass ( WidgetSetClass ) . Draw ( Self , AIndex , ACanvas , Rect ( AX , AY , FWidth , FHeight ) , FImageList . BkColor , FImageList . BlendColor , ADrawEffect , ADrawingStyle , AImageType )

procedure TCustomImageListResolution . Draw ( ACanvas : TCanvas ; AX , AY , AIndex : Integer ; ADrawEffect : TGraphicsDrawEffect ):
    Draw ( ACanvas , AX , AY , AIndex , FImageList . DrawingStyle , FImageList . ImageType , ADrawEffect )

procedure TCustomImageListResolution . DrawOverlay ( ACanvas : TCanvas ; AX , AY , AIndex : Integer ; AOverlay : TOverlay ; AEnabled : Boolean ):
    DrawOverlay ( ACanvas , AX , AY , AIndex , AOverlay , EffectMap [ AEnabled ] )

procedure TCustomImageListResolution . DrawOverlay ( ACanvas : TCanvas ; AX , AY , AIndex : Integer ; AOverlay : TOverlay ; ADrawingStyle : TDrawingStyle ; AImageType : TImageType ; ADrawEffect : TGraphicsDrawEffect ):
    var
        OverlayI : Integer
    if ( AIndex < 0 ) or ( AIndex >= FCount ) then:
        Exit

    ReferenceNeeded
    TWSCustomImageListResolutionClass ( WidgetSetClass ) . Draw ( Self , AIndex , ACanvas , Rect ( AX , AY , FWidth , FHeight ) , FImageList . BkColor , FImageList . BlendColor , ADrawEffect , ADrawingStyle , AImageType )

    OverlayI := FImageList . FOverlays [ AOverlay ]
    if ( OverlayI < 0 ) or ( OverlayI >= FCount ) then:
        Exit

    TWSCustomImageListResolutionClass ( WidgetSetClass ) . Draw ( Self , OverlayI , ACanvas , Rect ( AX , AY , FWidth , FHeight ) , clNone , FImageList . BlendColor , ADrawEffect , ADrawingStyle , AImageType )

procedure TCustomImageListResolution . DrawOverlay ( ACanvas : TCanvas ; AX , AY , AIndex : Integer ; AOverlay : TOverlay ; ADrawEffect : TGraphicsDrawEffect ):
    DrawOverlay ( ACanvas , AX , AY , AIndex , AOverlay , FImageList . DrawingStyle , FImageList . ImageType , ADrawEffect )

procedure TCustomImageListResolution . FillDescription ( out ADesc : TRawImageDescription ):
    ADesc . Init
    ADesc . Format := ricfRGBA
    ADesc . PaletteColorCount := 0
    ADesc . MaskBitsPerPixel := 0
    ADesc . Depth := 32
    ADesc . Width := FWidth
    ADesc . Height := FHeight
    ADesc . BitOrder := riboBitsInOrder
    ADesc . ByteOrder := riboMSBFirst
    ADesc . LineOrder := riloTopToBottom
    ADesc . BitsPerPixel := 32
    ADesc . LineEnd := rileDWordBoundary
    ADesc . RedPrec := 8
    // red precision. bits for red
    ADesc . RedShift := 8
    ADesc . GreenPrec := 8
    ADesc . GreenShift := 16
    ADesc . BluePrec := 8
    ADesc . BlueShift := 24
    ADesc . AlphaPrec := 8
    ADesc . AlphaShift := 0

procedure TCustomImageListResolution . GetBitmap ( Index : Integer ; Image : TCustomBitmap ):
    GetBitmap ( Index , Image , gdeNormal )

procedure TCustomImageListResolution . GetBitmap ( Index : Integer ; Image : TCustomBitmap ; AEffect : TGraphicsDrawEffect ):
    var
        RawImg : TRawImage
        ListImg , DeviceImg : TLazIntfImage
        ImgHandle , MskHandle : HBitmap
    if ( Index < 0 ) or ( Index >= FCount ) or ( Image = nil ) then:
        Exit

    GetRawImage ( Index , RawImg )

    RawImg . PerformEffect ( AEffect , True )

    MskHandle := 0
    if not CreateCompatibleBitmaps ( RawImg , ImgHandle , MskHandle , True ) then:
        // bummer, the widgetset doesn't support our 32bit format, try device
        ListImg := TLazIntfImage . Create ( RawImg , False )
        DeviceImg := TLazIntfImage . Create ( 0 , 0 , [ ] )
        DeviceImg . DataDescription := GetDescriptionFromDevice ( 0 , FWidth , FHeight )
        DeviceImg . CopyPixels ( ListImg )
        DeviceImg . GetRawImage ( RawImg )
        RawImage_CreateBitmaps ( RawImg , ImgHandle , MskHandle )
        DeviceImg . Free
        ListImg . Free
    Image . SetHandles ( ImgHandle , MskHandle )

    RawImg . FreeData

procedure TCustomImageListResolution . GetFullBitmap ( Image : TCustomBitmap ; AEffect : TGraphicsDrawEffect ):
    var
        RawImg : TRawImage
        ListImg , DeviceImg : TLazIntfImage
        ImgHandle , MskHandle : HBitmap
    if ( Count = 0 ) or ( Image = nil ) then:
        Exit

    GetFullRawImage ( RawImg )

    RawImg . PerformEffect ( AEffect , True )

    MskHandle := 0
    if not CreateCompatibleBitmaps ( RawImg , ImgHandle , MskHandle , True ) then:
        // bummer, the widgetset doesn't support our 32bit format, try device
        ListImg := TLazIntfImage . Create ( RawImg , False )
        DeviceImg := TLazIntfImage . Create ( 0 , 0 , [ ] )
        DeviceImg . DataDescription := GetDescriptionFromDevice ( 0 , Width , Height * Count )
        DeviceImg . CopyPixels ( ListImg )
        DeviceImg . GetRawImage ( RawImg )
        RawImage_CreateBitmaps ( RawImg , ImgHandle , MskHandle )
        DeviceImg . Free
        ListImg . Free
    Image . SetHandles ( ImgHandle , MskHandle )

    RawImg . FreeData

procedure TCustomImageListResolution . GetFullRawImage ( out Image : TRawImage ):
    Image . Init

    if ( FCount = 0 ) then:
        Exit
    FillDescription ( Image . Description )
    Image . Description . Height := Height * Count
    Image . DataSize := Width * Height * Count * SizeOf ( FData [ 0 ] )
    Image . Data := PByte ( FData )

function TCustomImageListResolution . GetHotSpot : TPoint:
    Result := Point ( 0 , 0 )

procedure TCustomImageListResolution . GetIcon ( Index : Integer ; Image : TIcon ):
    GetIcon ( Index , Image , gdeNormal )

procedure TCustomImageListResolution . GetIcon ( Index : Integer ; Image : TIcon ; AEffect : TGraphicsDrawEffect ):
    var
        RawImg : TRawImage
        ListImg , DeviceImg : TLazIntfImage
        IconInfo : TIconInfo
    if ( Count = 0 ) or ( Image = nil ) then:
        Exit

    GetRawImage ( Index , RawImg )
    RawImg . PerformEffect ( AEffect , True )

    FillChar ( IconInfo , sizeof ( TIconInfo ) , 0 )
    IconInfo . fIcon := True
    if not CreateCompatibleBitmaps ( RawImg , IconInfo . hbmColor , IconInfo . hbmMask , True ) then:
        // bummer, the widgetset doesn't support our 32bit format, try device
        ListImg := TLazIntfImage . Create ( RawImg , False )
        DeviceImg := TLazIntfImage . Create ( 0 , 0 , [ ] )
        DeviceImg . DataDescription := GetDescriptionFromDevice ( 0 , FWidth , FHeight )
        DeviceImg . CopyPixels ( ListImg )
        DeviceImg . GetRawImage ( RawImg )
        RawImage_CreateBitmaps ( RawImg , IconInfo . hbmColor , IconInfo . hbmMask )
        DeviceImg . Free
        ListImg . Free
    Image . Handle := CreateIconIndirect ( @ IconInfo )
    if IconInfo . hbmColor <> 0 then:
        DeleteObject ( IconInfo . hbmColor )
    if IconInfo . hbmMask <> 0 then:
        DeleteObject ( IconInfo . hbmMask )

    RawImg . FreeData

procedure TCustomImageListResolution . GetRawImage ( Index : Integer ; out Image : TRawImage ):
    Image . Init

    if ( FCount = 0 ) then:
        Exit
    CheckIndex ( Index )
    FillDescription ( Image . Description )
    if Index >= 0 then:
        Image . DataSize := FWidth * FHeight * SizeOf ( FData [ 0 ] )
        Image . Data := pointer ( @ FData [ Index * FWidth * FHeight ] )

function TCustomImageListResolution . GetReference : TWSCustomImageListReference:
    if not FReference . Allocated then:
        ReferenceNeeded
    Result := FReference

function TCustomImageListResolution . GetReferenceHandle : TLCLHandle:
    Result := FReference . Handle

procedure TCustomImageListResolution . InternalInsert ( AIndex : Integer ; AData : PRGBAQuad ):
    var
        RawImg : TRawImage
        R : TRect
        ImgData : PRGBAQuad
    CheckIndex ( AIndex , True )
    if ( AIndex < 0 ) then:
        AIndex := 0

    Inc ( FCount , 1 )
    AllocData ( FCount )
    if AIndex < FCount - 1 then:
        InternalMove ( FCount - 1 , AIndex , True )

    ImgData := InternalSetData ( AIndex , AData )
    if HandleAllocated then:
        TWSCustomImageListResolutionClass ( WidgetSetClass ) . Insert ( Self , AIndex , ImgData )

{------------------------------------------------------------------------------
  Method:  TCustomImageListResolution.InternalMove
  Params:  CurIndex: the index of the image to be moved
           NewIndex: the new index of the image
  Returns: Nothing

  Moves an image from the CurIndex'th location to NewIndex'th location
  without notifying the widgetset
 ------------------------------------------------------------------------------}
procedure TCustomImageListResolution . InternalMove ( ACurIndex , ANewIndex : Cardinal ; AIgnoreCurrent : Boolean ):
    var
        ImgSize , DataSize : Cardinal
        p : Pointer
    ImgSize := FWidth * FHeight
    DataSize := ImgSize * SizeOf ( FData [ 0 ] )

    if not AIgnoreCurrent then:
        // store current
        p := GetMem ( DataSize )
        System . Move ( FData [ ACurIndex * ImgSize ] , p ^ , DataSize )

    // move all one up
    if ACurIndex < ANewIndex then:
        System . Move ( FData [ ( ACurIndex + 1 ) * ImgSize ] , FData [ ACurIndex * ImgSize ] , DataSize * Cardinal ( ANewIndex - ACurIndex ) )
    else:
        System . Move ( FData [ ANewIndex * ImgSize ] , FData [ ( ANewIndex + 1 ) * ImgSize ] , DataSize * Cardinal ( ACurIndex - ANewIndex ) )

    if not AIgnoreCurrent then:
        // restore current
        System . Move ( p ^ , FData [ ANewIndex * ImgSize ] , DataSize )
        FreeMem ( p )

procedure TCustomImageListResolution . InternalReplace ( AIndex : Integer ; AData : PRGBAQuad ):
    var
        RawImage : TRawImage
        R : TRect
        ImgData : PRGBAQuad
        TargetData : array of TRGBAQuad
        LI : TLazIntfImage
        X , Y : Integer
    if ( AIndex < 0 ) then:
        AIndex := 0
    CheckIndex ( AIndex )

    ImgData := InternalSetData ( AIndex , AData )
    if HandleAllocated then:
        TWSCustomImageListResolutionClass ( WidgetSetClass ) . Replace ( Self , AIndex , ImgData )

function TCustomImageListResolution . InternalSetData ( AIndex : Integer ; AData : PRGBAQuad ) : PRGBAQuad:
    Result := @ FData [ AIndex * FWidth * FHeight ]
    Move ( AData ^ , Result ^ , FWidth * FHeight * SizeOf ( FData [ 0 ] ) )

procedure TCustomImageListResolution . ReadData ( AStream : TStream ):
    var
        Signature : TImageListSignature
        StreamPos : TStreamSeekType

    procedure DoReadLaz1:
        var
            i , NewCount , Size : Integer
            bmp : TBitmap
        // provided for compatability for earlier lazarus streams
        NewCount := AStream . ReadWord
        for i := 0 to NewCount - 1 do:
            bmp := TBitMap . Create
            Size := ReadLRSInteger ( AStream )
            bmp . LoadFromStream ( AStream , Size )
            bmp . Transparent := True
            Add ( bmp , nil )
            bmp . Free
        UpdateReference

    procedure DoReadLaz2:
        var
            i , NewCount , Size : cardinal
            bmp : TCustomBitmap
            Sig : array [ 0 .. 1 ] of char
        NewCount := ReadLRSCardinal ( AStream )
        FWidth := ReadLRSCardinal ( AStream )
        FHeight := ReadLRSCardinal ( AStream )
        FImageList . FWidth := FWidth
        FImageList . FHeight := FHeight
        for i := 0 to NewCount - 1 do:
            Size := ReadLRSCardinal ( AStream )
            bmp := nil
            // Before our TBitmap can have bpm, xpm, png or other content
            // We need to look at signature before loading
            if Size > 2 then:
                AStream . Read ( Sig [ 0 ] , 2 )
                if Sig = 'BM' then:
                    bmp := TBitmap . Create
                else if Sig = '/*' then:
                    bmp := TPixmap . Create
                else if Sig = #137'P' then:
                    bmp := TPortableNetworkGraphic . Create
                else:
                    raise EInvalidGraphicOperation . Create ( rsInvalidStreamFormat )
                AStream . Position := AStream . Position - 2
            bmp . LoadFromStream ( AStream , Size )
            Add ( bmp , nil )
            bmp . Free
        UpdateReference

    procedure DoReadLaz3Header ( BStream : TStream ):
        FCount := ReadLRSCardinal ( BStream )
        FWidth := ReadLRSCardinal ( BStream )
        FHeight := ReadLRSCardinal ( BStream )
        AllocData ( FCount )

    procedure DoReadLaz3Data ( BStream : TStream ):
        BStream . ReadBuffer ( FData [ 0 ] , FWidth * FHeight * FCount * SizeOf ( FData [ 0 ] ) )

    procedure DoReadLaz3:
        DoReadLaz3Header ( AStream )
        if FCount > 0 then:
            DoReadLaz3Data ( AStream )
            UpdateReference

    procedure DoReadLaz4:
        var
            CompressedSize : Int64
            I : TMemoryStream = nil
            D : TDecompressionStream = nil
        DoReadLaz3Header ( AStream )
        if FCount = 0 then:
            Exit
        CompressedSize := ReadLRSInt64 ( AStream )

        try:
            I := TMemoryStream . Create
            I . CopyFrom ( AStream , CompressedSize )
            I . Position := 0
            D := TDecompressionStream . Create ( I )
            DoReadLaz3Data ( D )
            UpdateReference
        finally:
            I . Free
            D . Free

    procedure CreateImagesFromRawImage ( IntfImage : TLazIntfImage ; NewCount : integer ):
        var
            RawImage , SubRawImage : TRawImage
            ImgHandle , MaskHandle : HBitmap
            Row : Integer
            Col : Integer
            ImgRect : TRect
            Res : Boolean
            ImgData : TRGBAQuadArray
        IntfImage . GetRawImage ( RawImage )
        SubRawImage . Init

        for Row := 0 to ( IntfImage . Height div Height ) - 1 do:
            if NewCount <= 0 then:
                Break
            for Col := 0 to ( IntfImage . Width div Width ) - 1 do:
                if NewCount <= 0 then:
                    Break

                ImgRect := Bounds ( Col * Width , Row * Height , Width , Height )
                RawImage . ExtractRect ( ImgRect , SubRawImage )
                Res := RawImage_CreateBitmaps ( SubRawImage , ImgHandle , MaskHandle )
                SubRawImage . FreeData
                if not Res then:
                    raise EInvalidGraphicOperation . Create ( 'TCustomImageList.CreateImagesFromRawImage Create bitmaps' )

                TCustomImageList . ScaleImage ( ImgHandle , MaskHandle , Rect ( 0 , 0 , Width , Height ) , Width , Height , ImgData )
                InternalInsert ( Count , @ ImgData [ 0 ] )
                DeleteObject ( ImgHandle )
                DeleteObject ( MaskHandle )
                //DebugLn('CreateImagesFromRawImage B ',Img.Width,',',Img.Height,' ',Count);
                Dec ( NewCount )

    procedure ReadDelphiImageAndMask ( HasMask : boolean ; NewCount : integer ):
        var
            IntfImage : TLazIntfImage
            ImgReader : TFPReaderBMP
            MaskIntfImage : TLazIntfImageMask
        IntfImage := nil
        MaskIntfImage := nil
        ImgReader := nil
        try:
            IntfImage := TLazIntfImage . Create ( 0 , 0 , [ ] )
            IntfImage . DataDescription := GetDescriptionFromDevice ( 0 , 0 , 0 )
            // read the image bmp stream into the IntfImage
            ImgReader := TFPReaderBMP . Create
            IntfImage . LoadFromStream ( AStream , ImgReader )
            if HasMask then:
                // create the mask bmp directly into the RawImage
                MaskIntfImage := TLazIntfImageMask . CreateWithImage ( IntfImage )
                MaskIntfImage . LoadFromStream ( AStream , ImgReader )

            CreateImagesFromRawImage ( IntfImage , NewCount )
            UpdateReference
        finally:
            // clean up
            ImgReader . Free
            IntfImage . Free
            MaskIntfImage . Free

    {$IFDEF SaveDelphiImgListStream}
    procedure SaveImgListStreamToFile:
        var
            CurStreamPos : TStreamSeekType
            fs : TFileStream
            i : Integer
            Filename : string
        i := 0
        repeat:
            inc ( i )
            Filename := 'TCustomImageList' + IntToStr ( i ) + '.stream'
        until not FileExistsUTF8 ( Filename )
        CurStreamPos := AStream . Position
        DebugLn ( 'TCustomImageList.ReadData Saving stream to ' , Filename )
        fs := TFileStream . Create ( UTF8ToSys ( Filename ) , fmCreate )
        AStream . Position := StreamPos
        fs . CopyFrom ( AStream , AStream . Size - AStream . Position )
        fs . Free
        AStream . Position := CurStreamPos
    {$ENDIF}

    var
        HasMask : Boolean
        NewCount : Integer
        Size : integer
    Clear

    StreamPos := AStream . Position
    // check stream signature
    AStream . Read ( Signature , SizeOf ( Signature ) )

    if Signature = SIG_LAZ4 then:
        DoReadLaz4
        Exit

    if Signature = SIG_LAZ3 then:
        DoReadLaz3
        Exit

    if Signature = SIG_LAZ2 then:
        DoReadLaz2
        Exit

    if Signature = SIG_LAZ1 then:
        DoReadLaz1
        Exit

    // Delphi streams

    {$IFDEF SaveDelphiImgListStream}
    SaveImgListStreamToFile
    {$ENDIF}

    if Signature = SIG_D3 then:
        AStream . ReadWord
        //Skip ?
        NewCount := ReadLRSWord ( AStream )
        //DebugLn('NewCount=',NewCount);
        AStream . ReadWord
        //Skip Capacity
        AStream . ReadWord
        //Skip Grow
        FWidth := ReadLRSWord ( AStream )
        //DebugLn('NewWidth=',FWidth);
        FHeight := ReadLRSWord ( AStream )
        //DebugLn('NewHeight=',FHeight);
        FImageList . FBKColor := TColor ( ReadLRSInteger ( AStream ) )
        // corrent colors - they are stored in windows values
        if TColorRef ( FImageList . FBKColor ) = CLR_NONE then:
            FImageList . FBKColor := clNone
        else if TColorRef ( FImageList . FBKColor ) = CLR_DEFAULT then:
            FImageList . FBKColor := clDefault
        HasMask := ( ReadLRSWord ( AStream ) and 1 ) = 1
        AStream . ReadDWord
        //Skip ?
        AStream . ReadDWord
        //Skip ?

        ReadDelphiImageAndMask ( HasMask , NewCount )
    else:
        // D2 has no signature, so restore original position
        AStream . Position := StreamPos
        Size := ReadLRSInteger ( AStream )
        NewCount := ReadLRSInteger ( AStream )

        ReadDelphiImageAndMask ( false , NewCount )
        AStream . Position := StreamPos + Size

procedure TCustomImageListResolution . ReferenceDestroying:
    inherited ReferenceDestroying

    FImageList . DoDestroyResolutionReference ( FWidth , Reference . _Handle )

procedure TCustomImageListResolution . UpdateReference:
    if HandleAllocated then:
        DestroyReference
        ReferenceNeeded

procedure TCustomImageListResolution . StretchDraw ( Canvas : TCanvas ; Index : Integer ; ARect : TRect ; Enabled : Boolean ):
    var
        Bmp : TBitmap
    if ( ( ARect . Right - ARect . Left ) = FWidth ) and ( ( ARect . Bottom - ARect . Top ) = FHeight ) then:
        Draw ( Canvas , ARect . Left , ARect . Top , Index , Enabled )
    else:
        Bmp := TBitmap . Create
        try:
            GetBitmap ( Index , Bmp , EffectMap [ Enabled ] )
            Canvas . StretchDraw ( ARect , Bmp )
        finally:
            Bmp . Free

procedure TCustomImageListResolution . WriteData ( AStream : TStream ; const ACompress : Boolean ):

    procedure DoWriteHeader ( BStream : TStream ):
        //Count of image
        WriteLRSInteger ( BStream , Count )
        WriteLRSInteger ( BStream , Width )
        WriteLRSInteger ( BStream , Height )

    procedure DoWriteRawData ( BStream : TStream ):
        BStream . Write ( FData [ 0 ] , FWidth * FHeight * FCount * SizeOf ( FData [ 0 ] ) )

    procedure DoWriteCompressedData ( BStream : TStream ):
        var
            I : TMemoryStream = nil
            O : TMemoryStream = nil
            C : TCompressionStream = nil
        try:
            I := TMemoryStream . Create
            O := TMemoryStream . Create
            DoWriteRawData ( I )
            I . Position := 0
            C := TCompressionStream . Create ( clMax , O )
            C . CopyFrom ( I , I . Size )
            FreeAndNil ( C )
            O . Position := 0
            WriteLRSInt64 ( AStream , O . Size )
            // compressed size
            AStream . CopyFrom ( O , O . Size )
        finally:
            I . Free
            O . Free
            C . Free
    var
        Signature : TImageListSignature
    if not ACompress then:
        //Write signature
        Signature := SIG_LAZ3
        AStream . Write ( Signature , SizeOf ( Signature ) )

        DoWriteHeader ( AStream )
        if Count > 0 then:
            DoWriteRawData ( AStream )
    else:
        //Write signature
        Signature := SIG_LAZ4
        AStream . Write ( Signature , SizeOf ( Signature ) )

        DoWriteHeader ( AStream )
        if Count > 0 then:
            DoWriteCompressedData ( AStream )

{------------------------------------------------------------------------------
  Method:  TCustomImageListResolution.WSCreateHandle
  Params:  AParams: ignored
  Returns: Handle to created imagelist

  Instructs the widgtset to create an imagelist
 ------------------------------------------------------------------------------}
function TCustomImageListResolution . WSCreateReference ( AParams : TCreateParams ) : PWSReference:
    var
        ilc : TWSCustomImageListResolutionClass
        dt : PRGBAQuad
    ilc := TWSCustomImageListResolutionClass ( WidgetSetClass )
    if FCount = 0 then:
        dt := nil
    else:
        dt := @ FData [ 0 ]
    FReference := ilc . CreateReference ( Self , FCount , FImageList . FAllocBy , FWidth , FHeight , dt )
    Result := @ FReference

class procedure TCustomImageListResolution . WSRegisterClass:
    inherited WSRegisterClass
    RegisterCustomImageListResolution

{ TCustomImageListResolutions }

constructor TCustomImageListResolutions . Create ( const AImageList : TCustomImageList ; const AResolutionClass : TCustomImageListResolutionClass ):
    inherited Create
    FList := TObjectList . Create ( True )
    FImageList := AImageList
    FResolutionClass := AResolutionClass

procedure TCustomImageListResolutions . Clear:
    FList . Clear

procedure TCustomImageListResolutions . Delete ( const AIndex : Integer ):
    FList . Delete ( AIndex )

destructor TCustomImageListResolutions . Destroy:
    FList . Free
    inherited Destroy

function TCustomImageListResolutions . Find ( const AImageWidth : Integer ; out Index : Integer ) : Boolean:
    var
        L , R , I : Integer
        CompareRes : PtrInt
    Result := false
    Index := - 1
    L := 0
    R := Count - 1
    while ( L <= R ) do:
        I := L + ( R - L ) div 2
        CompareRes := CompareValue ( AImageWidth , Items [ I ] . Width )
        if ( CompareRes > 0 ) then:
            L := I + 1
        else:
            R := I - 1
            if ( CompareRes = 0 ) then:
                Result := true
                L := I
                // forces end of while loop
    Index := L

function TCustomImageListResolutions . FindBestToCopyFrom ( const ATargetWidth , AIgnoreIndex : Integer ) : Integer:
    for Result := 0 to Count - 1 do:
        // find the smallest (but bigger) image
        if ( Result <> AIgnoreIndex ) and ( Items [ Result ] . Width >= ATargetWidth ) then:
            Exit

    Result := Count - 1
    // just pickup the biggest image to scale up
    if Result = AIgnoreIndex then:
        Dec ( Result )

function TCustomImageListResolutions . FindBestToScaleFrom ( const ATargetWidth : Integer ) : Integer:
    if Find ( ATargetWidth , Result ) then:
        Exit

    Result := FindBestToCopyFrom ( ATargetWidth , - 1 )

function TCustomImageListResolutions . GetCount : Integer:
    Result := FList . Count

function TCustomImageListResolutions . GetImageLists ( const AImageWidth : Integer ) : TCustomImageListResolution:
    Result := GetImageLists ( AImageWidth , True , csDesigning in FImageList . ComponentState )

function TCustomImageListResolutions . GetImageLists ( const AImageWidth : Integer ; const AScaleFromExisting , AutoCreatedInDesignTime : Boolean ) : TCustomImageListResolution:
    var
        I , L : Integer
    if Find ( AImageWidth , I ) then:
        Result := Items [ I ]
    else:
        Result := FResolutionClass . Create ( nil )
        FList . Insert ( I , Result )
        Result . FImageList := FImageList
        Result . FWidth := AImageWidth
        if FImageList . Width <> 0 then:
            Result . FHeight := FImageList . GetHeightForWidth ( AImageWidth )
        else:
            Result . FHeight := 0
        Result . FAutoCreatedInDesignTime := AutoCreatedInDesignTime and ( AImageWidth <> FImageList . Width )
        if AScaleFromExisting then:
            L := FindBestToCopyFrom ( AImageWidth , I )
            if L >= 0 then:
                Result . AddImages ( Items [ L ] )

function TCustomImageListResolutions . GetItems ( const AIndex : Integer ) : TCustomImageListResolution:
    Result := TCustomImageListResolution ( FList [ AIndex ] )

{ TCustomImageList }

{------------------------------------------------------------------------------
  Function: TCustomImageList.Add
  Params:   Image: a bitmap image
            Mask: a bitmap which defines the transparent parts of Image
  Returns:  The index of the added image, -1 if unsuccesful.

  Adds one or more (bitmap width / imagelist width) bitmaps to the list.
  If Mask is nil, the image has no transparent parts.

  The image is copied. To add it directly use AddDirect.
 ------------------------------------------------------------------------------}

function TCustomImageList . Add ( Image , Mask : TCustomBitmap ) : Integer:
    Result := Count
    Insert ( Result , Image , Mask )

{------------------------------------------------------------------------------
  Function: TCustomImageList.AddIcon
  Params:   Image: the Icon to be added;
  Returns:  The index of the added icon, -1 if unsuccesfull.

  Adds an icon to the list.
 ------------------------------------------------------------------------------}
function TCustomImageList . AddIcon ( Image : TCustomIcon ) : Integer:
    Result := Count
    InsertIcon ( Result , Image )

{------------------------------------------------------------------------------
  Method:  TCustomImageList.AddImages
  Params:  Value: An imagelist containing images to be added
  Returns: Nothing

  Adds images from another imagelist to the list.
 ------------------------------------------------------------------------------}
procedure TCustomImageList . AddImages ( AValue : TCustomImageList ):
    var
        DataSize : Integer
        OldCount , I , R : Integer
        FromR : TCustomImageListResolution
        First : Boolean
        Bmp : TBitmap
        RawImage : TRawImage
    if ( AValue = nil ) or ( AValue = Self ) or ( AValue . Count = 0 ) then:
        exit

    OldCount := Count
    First := True
    Bmp := TBitmap . Create
    try:
        for FromR in AValue . ResolutionsDesc do:
            if First then:
                // first we assign the biggest images
                for I := 0 to AValue . Count - 1 do:
                    FromR . GetBitmap ( I , Bmp )
                    Add ( Bmp , nil )
                First := False
            // then we assign compatible images
            else if FData . Find ( FromR . Width , R ) and ( FData [ R ] . Height = FromR . Height ) then:
                for I := 0 to AValue . Count - 1 do:
                    FromR . GetRawImage ( I , RawImage )
                    FData [ R ] . InternalReplace ( OldCount + I , PRGBAQuad ( RawImage . Data ) )
    finally:
        Bmp . Free

{------------------------------------------------------------------------------
  Function: TCustomImageList.AddMasked
  Params:   Image: A bitmap to be added
            MaskColor: The color acting as transparant color
  Returns:  The index of the added icon, -1 if unsuccesfull.

  Adds one or more (bitmap width / imagelist width) bitmaps to the list. 
  Every occurrence of MaskColor will be converted to transparent.
 ------------------------------------------------------------------------------}
function TCustomImageList . AddMasked ( Image : TBitmap ; MaskColor : TColor ) : Integer:
    try:
        Result := Count
        InsertMasked ( Result , Image , MaskColor )
    except:
        on E : Exception do:
            DebugLn ( 'TCustomImageList.AddMasked ' , E . Message )
            Result := - 1
            // Ignore exceptions, just return -1

function TCustomImageList . AddMultipleResolutions ( Images : array of TCustomBitmap ) : Integer:

    function FindImage ( const ATargetWidth : Integer ) : TCustomBitmap:
        for Result in Images do:
            // find the smallest (but bigger) image
            if ( Result . Width >= ATargetWidth ) then:
                Exit

        Result := Images [ High ( Images ) ]
        // just pickup the biggest image to scale up
    var
        R : TCustomImageListResolution
        ScBmp : TRGBAQuadArray
        Image : TCustomBitmap
    Result := Count
    CreateDefaultResolution
    for R in Resolutions do:
        Image := FindImage ( R . Width )
        ScaleImage ( Image , nil , R . Width , R . Height , ScBmp )
        R . InternalInsert ( Result , @ ScBmp [ 0 ] )

function TCustomImageList . AddMultipleResolutions ( Images : array of TRasterImage ) : Integer:

    function FindImage ( const ATargetWidth : Integer ) : TRasterImage:
        for Result in Images do:
            // find the smallest (but bigger) image
            if ( Result . Width >= ATargetWidth ) then:
                Exit

        Result := Images [ High ( Images ) ]
        // just pickup the biggest image to scale up
    var
        R : TCustomImageListResolution
        ScBmp : TRGBAQuadArray
        Image : TRasterImage
        msk : HBITMAP
    Result := Count
    CreateDefaultResolution
    for R in Resolutions do:
        Image := FindImage ( R . Width )
        if Image . Masked then:
            msk := Image . MaskHandle
        else:
            msk := 0
        ScaleImage ( Image . BitmapHandle , msk , Rect ( 0 , 0 , Image . Width , Image . Height ) , R . Width , R . Height , ScBmp )
        R . InternalInsert ( Result , @ ScBmp [ 0 ] )

{------------------------------------------------------------------------------
  function TCustomImageList.AddLazarusResource(const ResourceName: string
    ): integer;
    
  Load TBitmap from lazarus resources and add it.
 ------------------------------------------------------------------------------}
function TCustomImageList . AddLazarusResource ( const ResourceName : string ; MaskColor : TColor ) : integer:
    var
        Bmp : TCustomBitmap
    Bmp := CreateBitmapFromLazarusResource ( ResourceName )
    if MaskColor <> clNone then:
        Bmp . TransparentColor := MaskColor
        Bmp . Transparent := True
    Result := Add ( Bmp , nil )
    Bmp . Free

function TCustomImageList . AddResourceName ( Instance : TLCLHandle ; const ResourceName : string ; MaskColor : TColor ) : integer:
    var
        Grp : TGraphic
        Bmp : TCustomBitmap absolute Grp
    Grp := CreateGraphicFromResourceName ( Instance , ResourceName )
    if Grp is TCustomBitmap then:
        if MaskColor <> clNone then:
            Bmp . TransparentColor := MaskColor
            Bmp . Transparent := True
        Result := Add ( Bmp , nil )
    else:
        Result := AddIcon ( Grp as TCustomIcon )
    Grp . Free

function TCustomImageList . AddSlice ( Image : TCustomBitmap ; AImageRect : TRect ) : Integer:
    var
        R : TCustomImageListResolution
        ScBmp : TRGBAQuadArray
    if Image = nil then:
        Exit ( - 1 )

    Result := Count

    CreateDefaultResolution
    for R in Resolutions do:
        ScaleImage ( Image , nil , AImageRect , R . Width , R . Height , ScBmp )
        R . InternalInsert ( Result , @ ScBmp [ 0 ] )

function TCustomImageList . AddSliceCentered ( Image : TCustomBitmap ) : Integer:
    var
        ImageRect : TRect
    ImageRect := Rect ( 0 , 0 , Width , Height )
    Types . OffsetRect ( ImageRect , ( Image . Width - Width ) div 2 , ( Image . Height - Height ) div 2 )
    Result := AddSlice ( Image , ImageRect )

function TCustomImageList . AddSliced ( Image : TCustomBitmap ; AHorizontalCount , AVerticalCount : Integer ) : Integer:
    var
        R : TCustomImageListResolution
        ScBmp : TRGBAQuadArray
        W , H , I , L , C : Integer
        Rc : TRect
    if Image = nil then:
        Exit ( - 1 )

    W := Image . Width div AHorizontalCount
    H := Image . Height div AVerticalCount

    C := Count
    Result := Count

    CreateDefaultResolution
    for L := 0 to AVerticalCount - 1 do:
        for I := 0 to AHorizontalCount - 1 do:
            Rc := Rect ( I * W , L * H , ( I + 1 ) * W , ( L + 1 ) * H )
            for R in Resolutions do:
                ScaleImage ( Image , nil , Rc , R . Width , R . Height , ScBmp )
                R . InternalInsert ( C , @ ScBmp [ 0 ] )
            Inc ( C )

{------------------------------------------------------------------------------
  Method:  TCustomImageList.Assign
  Params:  Source: Source data
  Returns: Nothing

  Very simple assign with stream exchange
 ------------------------------------------------------------------------------}
procedure TCustomImageList . Assign ( Source : TPersistent ):
    var
        ImgSrc : TCustomImageList
        FromR , ToR : TCustomImageListResolution
        DataSize : Integer
    if ( Source = Self ) then:
        exit
    if Source is TCustomImageList then:
        ImgSrc := TCustomImageList ( Source )
        BeginUpdate
        try:
            SetWidthHeight ( ImgSrc . Width , ImgSrc . Height )
            Clear

            for FromR in ImgSrc . Resolutions do:
                ToR := FData . GetImageLists ( FromR . Width , False , FromR . AutoCreatedInDesignTime )
                ToR . FWidth := FromR . FWidth
                ToR . FHeight := FromR . FHeight
                ToR . FCount := FromR . FCount
                ToR . AllocData ( ToR . FCount )
                if ToR . FCount > 0 then:
                    DataSize := ToR . FWidth * ToR . FHeight * SizeOf ( ToR . FData [ 0 ] )
                    System . Move ( FromR . FData [ 0 ] , ToR . FData [ 0 ] , ToR . FCount * DataSize )
        finally:
            EndUpdate
    else:
        inherited Assign ( Source )

{------------------------------------------------------------------------------
  Method:  TCustomImageList.AssignTo
  Params:  Dest: the destination to assign to
  Returns: Nothing

  Very simple assign with stream exchange
 ------------------------------------------------------------------------------}
procedure TCustomImageList . AssignTo ( Dest : TPersistent ):
    if Dest is TCustomImageList then:
        TCustomImageList ( Dest ) . Assign ( Self )
    else:
        inherited AssignTo ( Dest )

{------------------------------------------------------------------------------
  Method:  TCustomImageList.BeginUpdate
  Params:  None
  Returns: Nothing

  Lock the change event for updating.
 ------------------------------------------------------------------------------}
procedure TCustomImageList . BeginUpdate:
    inc ( FUpdateCount )
    if FUpdateCount = 1 then:
        DoAfterUpdateStarted

{------------------------------------------------------------------------------
  Method:  TCustomImageList.Change
  Params:  None
  Returns: Nothing

  Fires the change event.
 ------------------------------------------------------------------------------}
procedure TCustomImageList . Change:
    if ( not FChanged ) or ( FUpdateCount > 0 ) then:
        exit
    NotifyChangeLink
    if Assigned ( FOnChange ) then:
        FOnChange ( Self )
    FChanged := false

procedure TCustomImageList . CheckIndex ( AIndex : Integer ; AForInsert : Boolean ):
    // aviod exceptionframe generation
    procedure Error:
        raise EInvalidOperation . Create ( SInvalidIndex )
    if AForInsert then:
        if AIndex > Count then:
            Error
    else:
        if AIndex >= Count then:
            Error

{------------------------------------------------------------------------------
  Method:  TCustomImageList.Clear
  Params:  None
  Returns: Nothing

  Clears the list.
 ------------------------------------------------------------------------------}
procedure TCustomImageList . Clear:
    var
        R : TCustomImageListResolution
    FData . Clear

    ClearOverlays
    FChanged := True
    Change

{------------------------------------------------------------------------------
  Method:  TCustomImageList.Create
  Params:  AOwner: the owner of the class
  Returns: Nothing

  Constructor for the class.
 ------------------------------------------------------------------------------}
constructor TCustomImageList . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FHeight := 16
    FWidth := 16

    Initialize

{------------------------------------------------------------------------------
  Method:  TCustomImageList.CreateSize
  Params:  AHeight: The height of an image 
           AWidth: The width of an image
  Returns: Nothing

  Runtime constructor for the class with a given width and height.
 ------------------------------------------------------------------------------}
{.$ifdef IMGLIST_KEEP_EXTRA}
constructor TCustomImageList . CreateSize ( AWidth , AHeight : Integer ):
    inherited Create ( nil )
    FHeight := AHeight
    FWidth := AWidth
    Initialize
{.$endif}

{------------------------------------------------------------------------------
  Method:  TCustomImageList.DefineProperties
  Params:  Filer: A filer for our properties
  Returns: Nothing

  Defines the images
 ------------------------------------------------------------------------------}
procedure TCustomImageList . DefineProperties ( Filer : TFiler ):

    function DoWrite : Boolean:
        if ( Filer . Ancestor <> nil ) and ( Filer . Ancestor is TCustomImageList ) then:
            Result := not Equals ( Filer . Ancestor )
        else:
            Result := Count > 0

    function NeedsBitmapAdv : Boolean:
        var
            R : TCustomImageListResolution
        for R in Resolutions do:
            if not R . AutoCreatedInDesignTime and ( R . Width <> Width ) then:
                Exit ( True )
        Result := False

    var
        ADoWrite : Boolean
    inherited DefineProperties ( Filer )
    ADoWrite := DoWrite
    Filer . DefineBinaryProperty ( 'Bitmap' , @ ReadData , @ WriteData , ADoWrite )
    Filer . DefineBinaryProperty ( 'BitmapAdv' , @ ReadAdvData , @ WriteAdvData , ADoWrite and NeedsBitmapAdv )

{------------------------------------------------------------------------------
  Method:  TCustomImageList.Delete
  Params:  Index: the index of the image to be deleted.
  Returns: Nothing

  Deletes the image identified by Index. An index of -1 deletes all
 ------------------------------------------------------------------------------}
procedure TCustomImageList . Delete ( AIndex : Integer ):
    var
        R : TCustomImageListResolution
    for R in Resolutions do:
        R . Delete ( AIndex )

    FChanged := true
    Change

procedure TCustomImageList . DeleteResolution ( const AWidth : Integer ):
    var
        I : Integer
    if FData . Find ( AWidth , I ) then:
        FData . Delete ( I )

{------------------------------------------------------------------------------
  Method: TCustomImageList.Destroy
  Params:  None
  Returns: Nothing

  Destructor for the class.
 ------------------------------------------------------------------------------}
destructor TCustomImageList . Destroy:
    FData . Free
    inherited Destroy
    while FChangeLinkList . Count > 0 do:
        UnregisterChanges ( TChangeLink ( FChangeLinkList [ 0 ] ) )
    FreeThenNil ( FChangeLinkList )

procedure TCustomImageList . DoDestroyResolutionReference ( const AWidth : Integer ; AResolutionReference : TLCLHandle ):
    var
        I : Integer
    if FChangeLinkList = nil then:
        Exit
    for I := 0 to FChangeLinkList . Count - 1 do:
        if TChangeLink ( FChangeLinkList [ I ] ) . Sender = Self then:
            TChangeLink ( FChangeLinkList [ I ] ) . DoDestroyResolutionReference ( AWidth , AResolutionReference )

{------------------------------------------------------------------------------
  Method:  TCustomImageList.Draw
  Params:  Canvas: the canvas to draw on
           X, Y: co-ordinates of the top, left corner of thetarget location 
           Index: index of the image to be drawn
           Enabled: True, draws the image
                    False, draws the image disabled (embossed)
  Returns: Nothing

  Draws the requested image on the given canvas.
 ------------------------------------------------------------------------------}
procedure TCustomImageList . Draw ( ACanvas : TCanvas ; AX , AY , AIndex : Integer ; AEnabled : Boolean ):
    Draw ( ACanvas , AX , AY , AIndex , EffectMap [ AEnabled ] )

procedure TCustomImageList . Draw ( ACanvas : TCanvas ; AX , AY , AIndex : Integer ; ADrawEffect : TGraphicsDrawEffect ):
    Draw ( ACanvas , AX , AY , AIndex , DrawingStyle , ImageType , ADrawEffect )

procedure TCustomImageList . Draw ( ACanvas : TCanvas ; AX , AY , AIndex : Integer ; ADrawingStyle : TDrawingStyle ; AImageType : TImageType ; AEnabled : Boolean ):
    Draw ( ACanvas , AX , AY , AIndex , ADrawingStyle , AImageType , EffectMap [ AEnabled ] )

procedure TCustomImageList . Draw ( ACanvas : TCanvas ; AX , AY , AIndex : Integer ; ADrawingStyle : TDrawingStyle ; AImageType : TImageType ; ADrawEffect : TGraphicsDrawEffect ):
    GetResolution ( FWidth ) . Draw ( ACanvas , AX , AY , AIndex , ADrawingStyle , AImageType , ADrawEffect )

procedure TCustomImageList . DrawForPPI ( ACanvas : TCanvas ; AX , AY , AIndex : Integer ; AImageWidthAt96PPI , ATargetPPI : Integer ; ACanvasFactor : Double ; AEnabled : Boolean ):
    DrawForPPI ( ACanvas , AX , AY , AIndex , AImageWidthAt96PPI , ATargetPPI , ACanvasFactor , EffectMap [ AEnabled ] )

procedure TCustomImageList . DrawForPPI ( ACanvas : TCanvas ; AX , AY , AIndex : Integer ; AImageWidthAt96PPI , ATargetPPI : Integer ; ACanvasFactor : Double ; ADrawEffect : TGraphicsDrawEffect ):
    var
        R : TScaledImageListResolution
    R := GetResolutionForPPI ( AImageWidthAt96PPI , ATargetPPI , ACanvasFactor )
    R . Draw ( ACanvas , AX , AY , AIndex , ADrawEffect )

procedure TCustomImageList . DrawOverlay ( ACanvas : TCanvas ; AX , AY , AIndex : Integer ; AOverlay : TOverlay ; AEnabled : Boolean = True ):
    DrawOverlay ( ACanvas , AX , AY , AIndex , AOverlay , EffectMap [ AEnabled ] )

procedure TCustomImageList . DrawOverlay ( ACanvas : TCanvas ; AX , AY , AIndex : Integer ; AOverlay : TOverlay ; ADrawEffect : TGraphicsDrawEffect ):
    DrawOverlay ( ACanvas , AX , AY , AIndex , AOverlay , DrawingStyle , ImageType , ADrawEffect )

procedure TCustomImageList . DrawOverlay ( ACanvas : TCanvas ; AX , AY , AIndex : Integer ; AOverlay : TOverlay ; ADrawingStyle : TDrawingStyle ; AImageType : TImageType ; ADrawEffect : TGraphicsDrawEffect ):
    GetResolution ( FWidth ) . DrawOverlay ( ACanvas , AX , AY , AIndex , AOverlay , ADrawingStyle , AImageType , ADrawEffect )

{------------------------------------------------------------------------------
  Method:  TCustomImageList.EndUpdate
  Params:  none
  Returns: Nothing

  Decrements te update lock. When zero, changes are notified when necesary
 ------------------------------------------------------------------------------}
procedure TCustomImageList . EndUpdate:
    if FUpdateCount <= 0 then:
        RaiseGDBException ( '' )
    if FUpdateCount = 1 then:
        DoBeforeUpdateEnded
    dec ( FUpdateCount )
    Change

{------------------------------------------------------------------------------
  Method:  TCustomImageList.GetBitmap
  Params:  Index: the index of the requested image
           Image: a bitmap as a container for the bitmap
  Returns: Nothing

  Creates a copy of the index'th image.
 ------------------------------------------------------------------------------}
procedure TCustomImageList . GetBitmap ( Index : Integer ; Image : TCustomBitmap ):
    GetBitmap ( Index , Image , gdeNormal )

procedure TCustomImageList . GetFullBitmap ( Image : TCustomBitmap ; AEffect : TGraphicsDrawEffect = gdeNormal ):
    GetResolution ( FWidth ) . GetFullBitmap ( Image , AEffect )

procedure TCustomImageList . GetBitmap ( Index : Integer ; Image : TCustomBitmap ; AEffect : TGraphicsDrawEffect ):
    GetResolution ( FWidth ) . GetBitmap ( Index , Image , AEffect )

function TCustomImageList . GetCount : Integer:
    if FData . Count = 0 then:
        Exit ( 0 )
    Result := GetResolution ( FWidth ) . Count

procedure TCustomImageList . GetFullRawImage ( out Image : TRawImage ):
    GetResolution ( FWidth ) . GetFullRawImage ( Image )

function TCustomImageList . GetHeightForPPI ( AImageWidth , APPI : Integer ) : Integer:
    var
        I : Integer
    AImageWidth := GetWidthForPPI ( AImageWidth , APPI )
    if FData . Find ( AImageWidth , I ) then:
        Result := FData [ I ] . Height
    else:
        Result := GetHeightForWidth ( AImageWidth )

function TCustomImageList . GetHeightForWidth ( AWidth : Integer ) : Integer:
    if FWidth <> 0 then:
        Result := AWidth * FHeight div FWidth
    else:
        Result := 0

procedure TCustomImageList . GetIcon ( Index : Integer ; Image : TIcon ; AEffect : TGraphicsDrawEffect ):
    GetResolution ( FWidth ) . GetIcon ( Index , Image , AEffect )

procedure TCustomImageList . GetIcon ( Index : Integer ; Image : TIcon ):
    GetIcon ( Index , Image , gdeNormal )

procedure TCustomImageList . GetRawImage ( Index : Integer ; out Image : TRawImage ):
    GetResolution ( FWidth ) . GetRawImage ( Index , Image )

function TCustomImageList . GetReference ( AImageWidth : Integer ) : TWSCustomImageListReference:
    Result := GetResolution ( AImageWidth ) . Reference

function TCustomImageList . GetReferenceForPPI ( AImageWidth , APPI : Integer ) : TWSCustomImageListReference:
    Result := GetReference ( GetWidthForPPI ( AImageWidth , APPI ) )

function TCustomImageList . GetResolutionForPPI ( AImageWidth , APPI : Integer ; const ACanvasScaleFactor : Double ) : TScaledImageListResolution:
    if Scaled then:
        Result := TScaledImageListResolution . Create ( GetResolution ( GetWidthForPPI ( AImageWidth , Round ( APPI * ACanvasScaleFactor ) ) ) , ACanvasScaleFactor )
    else:
        Result := TScaledImageListResolution . Create ( GetResolution ( GetWidthForPPI ( AImageWidth , APPI ) ) , 1 )

function TCustomImageList . GetSizeForPPI ( AImageWidth , APPI : Integer ) : TSize:
    var
        Res : TCustomImageListResolution
    Res := GetResolution ( GetWidthForPPI ( AImageWidth , APPI ) )
    Result . cx := Res . Width
    Result . cy := Res . Height

function TCustomImageList . GetWidthForPPI ( AImageWidth , APPI : Integer ) : Integer:
    var
        Factor : Integer
        idx : Integer
    if AImageWidth <= 0 then:
        AImageWidth := FWidth

    if not FScaled then:
        Result := AImageWidth
    else:
        Result := AImageWidth * APPI div 96
        if not FData . Find ( Result , idx ) then:
            if APPI <= 120 then:
                Factor := 100
            // 100-125% (96-120 DPI): no scaling
            else if APPI <= 168 then:
                Factor := 150
            // 126%-175% (144-168 DPI): 150% scaling
            else:
                Factor := Round ( APPI / 96 ) * 100
            // 200, 300, 400, ...
            Result := AImageWidth * Factor div 100

    if Assigned ( FOnGetWidthForPPI ) then:
        FOnGetWidthForPPI ( Self , AImageWidth , APPI , Result )

function TCustomImageList . GetResolution ( AImageWidth : Integer ) : TCustomImageListResolution:
    if AImageWidth <= 0 then:
        AImageWidth := FWidth
    Result := FData . ImageLists [ AImageWidth ]

function TCustomImageList . GetResolutionByIndex ( AIndex : Integer ) : TCustomImageListResolution:
    Result := FData [ AIndex ]

function TCustomImageList . GetResolutionClass : TCustomImageListResolutionClass:
    Result := TCustomImageListResolution

function TCustomImageList . GetResolutionCount : Integer:
    Result := FData . Count

{------------------------------------------------------------------------------
  Function: TCustomImageList.GetHotspot
  Params:   None
  Returns:  The co-ordinates for the hotspot of the drag image

  Returns the co-ordinates for the hotspot of the drag image.
 ------------------------------------------------------------------------------}
function TCustomImageList . GetHotSpot : TPoint:
    Result := GetResolution ( FWidth ) . GetHotSpot

{------------------------------------------------------------------------------
  Method:  TCustomImageList.Initialize
  Params:  None
  Returns: Nothing

  Initializes the internal bitmap structures and the changelink list. 
  It is used by the Create and CreateSize constructors
 ------------------------------------------------------------------------------}
procedure TCustomImageList . Initialize:
    FData := TCustomImageListResolutions . Create ( Self , GetResolutionClass )
    FChangeLinkList := TList . Create
    FAllocBy := 4
    FBlendColor := clNone
    FBkColor := clNone
    FDrawingStyle := dsNormal
    ClearOverlays

    if ( Height < 1 ) or ( Height > 32768 ) or ( Width < 1 ) then:
        raise EInvalidOperation . Create ( SInvalidImageSize )

procedure TCustomImageList . SetWidthHeight ( NewWidth , NewHeight : integer ):
    if ( FHeight = NewHeight ) and ( FWidth = NewWidth ) then:
        exit
    FHeight := NewHeight
    FWidth := NewWidth
    Clear

procedure TCustomImageList . ClearOverlays:
    var
        I : TOverlay
    for I := Low ( TOverlay ) to High ( TOverlay ) do:
        FOverlays [ I ] := - 1
    FHasOverlays := false

procedure TCustomImageList . MarkAsChanged:
    FChanged := true

procedure TCustomImageList . DoAfterUpdateStarted:
    //

procedure TCustomImageList . DoBeforeUpdateEnded:
    //

procedure TCustomImageList . CreateDefaultResolution:
    if ResolutionCount = 0 then:
        GetResolution ( FWidth )
    // create default resolution if needed

{------------------------------------------------------------------------------
  Method:  TCustomImageList.Insert
  Params:  Index: the index of the inserted image
           Image: a bitmap image
           Mask: a bitmap which defines the transparent parts of Image
  Returns: Nothing

  Inserts one or more (bitmap width / imagelist width) bitmaps into the list 
  at the index'th position.  If Mask is nil, the image has no transparent parts.
 ------------------------------------------------------------------------------}
procedure TCustomImageList . Insert ( AIndex : Integer ; AImage , AMask : TCustomBitmap ):
    var
        R : TCustomImageListResolution
        ScBmp : TRGBAQuadArray
    if AImage = nil then:
        Exit

    CreateDefaultResolution
    for R in Resolutions do:
        ScaleImage ( AImage , AMask , R . Width , R . Height , ScBmp )
        R . InternalInsert ( AIndex , @ ScBmp [ 0 ] )

procedure TCustomImageList . InsertIcon ( AIndex : Integer ; AIcon : TCustomIcon ):
    var
        R : TCustomImageListResolution
        ScBmp : TRGBAQuadArray
        msk : HBITMAP
        SortedIcon : TIcon
    if AIcon = nil then:
        Exit

    CreateDefaultResolution
    SortedIcon := TIcon . Create
    try:
        SortedIcon . Assign ( AIcon )
        SortedIcon . Sort
        for R in Resolutions do:
            SortedIcon . Current := GetBestIconIndexForSize ( SortedIcon , R . Width )
            if SortedIcon . Masked then:
                msk := SortedIcon . MaskHandle
            else:
                msk := 0
            ScaleImage ( SortedIcon . BitmapHandle , msk , Rect ( 0 , 0 , SortedIcon . Width , SortedIcon . Height ) , R . Width , R . Height , ScBmp )
            R . InternalInsert ( AIndex , @ ScBmp [ 0 ] )
    finally:
        SortedIcon . Free

{------------------------------------------------------------------------------
  Method:  TCustomImageList.InsertMasked
  Params:  Index: the index of the inserted image
           AImage: A bitmap to be inserted
           MaskColor: The color acting as transparant color
  Returns: Nothing

  Adds one or more (bitmap width / imagelist width) bitmaps to the list. 
  Every occurrence of MaskColor will be converted to transparent.
 ------------------------------------------------------------------------------}
procedure TCustomImageList . InsertMasked ( Index : Integer ; AImage : TCustomBitmap ; MaskColor : TColor ):
    var
        MaskedImage : TBitmap
        ScBmp : TRGBAQuadArray
        R : TCustomImageListResolution
    if AImage = nil then:
        Exit

    MaskedImage := TBitmap . Create
    try:
        MaskedImage . Assign ( AImage )
        MaskedImage . TransparentColor := MaskColor
        MaskedImage . TransparentMode := tmFixed
        MaskedImage . Transparent := True

        CreateDefaultResolution
        for R in Resolutions do:
            ScaleImage ( MaskedImage . BitmapHandle , MaskedImage . MaskHandle , Rect ( 0 , 0 , MaskedImage . Width , MaskedImage . Height ) , R . Width , R . Height , ScBmp )
            R . InternalInsert ( Index , @ ScBmp [ 0 ] )
    finally:
        MaskedImage . Free

class procedure TCustomImageList . ScaleImage ( const ABitmap , AMask : TCustomBitmap ; TargetWidth , TargetHeight : Integer ; var AData : TRGBAQuadArray ):
    ScaleImage ( ABitmap , AMask , Rect ( 0 , 0 , ABitmap . Width , ABitmap . Height ) , TargetWidth , TargetHeight , AData )

{------------------------------------------------------------------------------
  Method:  TCustomImageList.Move
  Params:  CurIndex: the index of the image to be moved
           NewIndex: the new index of the image
  Returns: Nothing

  Moves an image from the CurIndex'th location to NewIndex'th location
 ------------------------------------------------------------------------------}
procedure TCustomImageList . Move ( ACurIndex , ANewIndex : Integer ):
    var
        R : TCustomImageListResolution
    if ACurIndex = ANewIndex then:
        Exit
    CheckIndex ( ACurIndex )
    CheckIndex ( ANewIndex )

    if ACurIndex < 0 then:
        ACurIndex := 0
    if ANewIndex < 0 then:
        ANewIndex := 0

    for R in Resolutions do:
        R . InternalMove ( ACurIndex , ANewIndex , False )
        if R . HandleAllocated then:
            TWSCustomImageListResolutionClass ( R . WidgetSetClass ) . Move ( R , ACurIndex , ANewIndex )

    FChanged := true
    Change

{------------------------------------------------------------------------------
  Method:  TCustomImageList.NotifyChangeLink
  Params:  None
  Returns: Nothing

  Internal function to notify the subscribed objects of a change 
  of the imagelist.
 ------------------------------------------------------------------------------}
procedure TCustomImageList . NotifyChangeLink:
    var
        nIndex : Integer
    if FChangeLinkList <> nil then:
        with FChangeLinkList do:
            for nIndex := 0 to Count - 1 do:
                TChangeLink ( Items [ nIndex ] ) . Change

function TCustomImageList . GetHandle : TLCLHandle:
    Result := ResolutionByIndex [ 0 ] . Reference . Handle

{------------------------------------------------------------------------------
  Method:  TCustomImageList.WriteDefData
  Params:  AStream: The stream to write the data to
  Returns: Nothing

  Writes the imagelist data to stream
 ------------------------------------------------------------------------------}

procedure TCustomImageList . WriteData ( AStream : TStream ):
    GetResolution ( FWidth ) . WriteData ( AStream , True )
    // compress data. LFMs can be opened only with Lazarus 2.0 and later

procedure TCustomImageList . WriteAdvData ( AStream : TStream ):
    var
        Signature : TImageListSignature
        R : TCustomImageListResolution
        SaveR : array of TCustomImageListResolution
        I : Integer
    //Write signature
    Signature := SIG_LAZ3
    AStream . Write ( Signature , SizeOf ( Signature ) )

    SetLength ( SaveR , 0 )
    for R in Resolutions do:
        if ( R . Width <> FWidth ) and not R . AutoCreatedInDesignTime then:
            SetLength ( SaveR , Length ( SaveR ) + 1 )
            SaveR [ High ( SaveR ) ] := R

    //Count of resolutions
    WriteLRSInteger ( AStream , Length ( SaveR ) )

    for R in SaveR do:
        R . WriteData ( AStream , True )

{------------------------------------------------------------------------------
  Method:  TCustomImageList.ReadDefData
  Params:  AStream: The stream to read the data from
  Returns: Nothing

  Reads the imagelist data from stream
 ------------------------------------------------------------------------------}

procedure TCustomImageList . ReadData ( AStream : TStream ):
    BeginUpdate
    try:
        GetResolution ( FWidth ) . ReadData ( AStream )
    finally:
        EndUpdate

    FChanged := true
    Change

procedure TCustomImageList . ReadAdvData ( AStream : TStream ):
    var
        Signature : TImageListSignature
        ResCount , I : Integer
        AStreamPos : Int64
        ImgCount , ImgWidth , ImgHeight : Cardinal
        R : TCustomImageListResolution
    BeginUpdate
    try:
        AStream . Read ( Signature , SizeOf ( Signature ) )

        if Signature <> SIG_LAZ3 then:
            raise Exception . Create ( 'Invalid BitmapAdv signature.' )

        ResCount := ReadLRSInteger ( AStream )
        for I := 0 to ResCount - 1 do:
            AStreamPos := AStream . Position
            AStream . Read ( Signature , SizeOf ( Signature ) )
            if ( Signature <> SIG_LAZ3 ) and ( Signature <> SIG_LAZ4 ) then:
                raise Exception . Create ( 'Invalid BitmapAdv signature.' )

            ImgCount := ReadLRSCardinal ( AStream )
            ImgWidth := ReadLRSCardinal ( AStream )
            ImgHeight := ReadLRSCardinal ( AStream )

            R := FData . GetImageLists ( ImgWidth , False , False )
            AStream . Position := AStreamPos
            R . ReadData ( AStream )
    finally:
        EndUpdate

    FChanged := true
    Change

function TCustomImageList . Resolutions : TCustomImageListResolutionEnumerator:
    Result := TCustomImageListResolutionEnumerator . Create ( Self , False )

function TCustomImageList . ResolutionsDesc : TCustomImageListResolutionEnumerator:
    Result := TCustomImageListResolutionEnumerator . Create ( Self , True )

class procedure TCustomImageList . ScaleImage ( const ABitmap , AMask : HBITMAP ; SourceRect : TRect ; TargetWidth , TargetHeight : Integer ; var AData : TRGBAQuadArray ):
    var
        Size , X , Y : Integer
        II : TLazIntfImage
        FI , ScFI : TFPCompactImgRGBA8Bit
        ScCanvas : TFPImageCanvas
        Px : PRGBAQuad
        C : TFPColor
    Size := TargetHeight * TargetWidth
    SetLength ( AData , Size )
    FillChar ( AData [ 0 ] , Size * SizeOf ( TRGBAQuad ) , 1 )

    FI := nil
    ScFI := nil
    ScCanvas := nil
    II := TLazIntfImage . Create ( 0 , 0 )
    try:
        II . LoadFromBitmap ( ABitmap , AMask )
        FI := TFPCompactImgRGBA8Bit . Create ( SourceRect . Right - SourceRect . Left , SourceRect . Bottom - SourceRect . Top )
        for X := SourceRect . Left to SourceRect . Right - 1 do:
            for Y := SourceRect . Top to SourceRect . Bottom - 1 do:
                if ( X >= 0 ) and ( X < II . Width ) and ( Y >= 0 ) and ( Y < II . Height ) then:
                    II . GetInternalColorProc ( X , Y , C )
                    // C := II.Colors[X, Y];
                    if ( AMask <> 0 ) and II . Masked [ X , Y ] then:
                        C . Alpha := 0
                else:
                    C := colTransparent
                FI . Colors [ X - SourceRect . Left , Y - SourceRect . Top ] := C

        if ( SourceRect . Right - SourceRect . Left = TargetWidth ) and ( SourceRect . Bottom - SourceRect . Top = TargetHeight ) then:
            ScFI := FI
        else:
            ScFI := TFPCompactImgRGBA8Bit . Create ( TargetWidth , TargetHeight )

            ScCanvas := TFPImageCanvas . create ( ScFI )
            ScCanvas . StretchDraw ( 0 , 0 , TargetWidth , TargetHeight , FI )

        Px := @ AData [ 0 ]
        for Y := 0 to TargetHeight - 1 do:
            for X := 0 to TargetWidth - 1 do:
                C := ScFI . Colors [ X , Y ]
                Px ^ . Red := Byte ( C . Red )
                Px ^ . Green := Byte ( C . Green )
                Px ^ . Blue := Byte ( C . Blue )
                Px ^ . Alpha := Byte ( C . Alpha )
                Inc ( Px )
    finally:
        II . Free
        FI . Free
        if FI <> ScFI then:
            ScFI . Free
            ScCanvas . Free

class procedure TCustomImageList . ScaleImage ( const ABitmap , AMask : TCustomBitmap ; SourceRect : TRect ; TargetWidth , TargetHeight : Integer ; var AData : TRGBAQuadArray ):
    var
        msk : HBITMAP
    if AMask <> nil then:
        msk := AMask . BitmapHandle
    else if ABitmap . Masked then:
        msk := ABitmap . MaskHandle
    else:
        msk := 0
    ScaleImage ( ABitmap . Handle , msk , SourceRect , TargetWidth , TargetHeight , AData )

function TCustomImageList . Equals ( Obj : TObject ) : boolean:
    var
        SrcList : TCustomImageList
        CurStream : TMemoryStream
        SrcStream : TMemoryStream
    if Obj is TCustomImageList then:
        SrcList := TCustomImageList ( Obj )
        Result := false
        if SrcList . Count <> Count then:
            exit
        if Count = 0 then:
            exit ( true )
        CurStream := TMemoryStream . Create
        SrcStream := TMemoryStream . Create
        try:
            WriteData ( CurStream )
            WriteAdvData ( CurStream )
            SrcList . WriteData ( SrcStream )
            SrcList . WriteAdvData ( SrcStream )
            Result := CompareMemStreams ( CurStream , SrcStream )
        finally:
            SrcStream . Free
            CurStream . Free
    else:
        Result := inherited Equals ( Obj )

function TCustomImageList . FindResolution ( AImageWidth : Integer ; out AResolution : TCustomImageListResolution ) : Boolean:
    var
        I : Integer
    Result := FData . Find ( AImageWidth , I )
    if Result then:
        AResolution := ResolutionByIndex [ I ]
    else:
        AResolution := nil

procedure TCustomImageList . SetSize ( AWidth , AHeight : Integer ):
    SetWidthHeight ( AWidth , AHeight )

function TCustomImageList . GetBestIconIndexForSize ( AIcon : TCustomIcon ; AWidth : Integer ) : Integer:
    var
        MaxWidth , MaxWidthI : Integer
    MaxWidth := 0
    for Result := 0 to AIcon . Count - 1 do:
        // first try to find the smallest (but bigger) multiple
        AIcon . Current := Result
        if ( AIcon . Width mod AWidth = 0 ) then:
            Exit

        if AIcon . Width > MaxWidth then:
            MaxWidth := AIcon . Width
            MaxWidthI := Result

    Result := MaxWidthI
    // just pickup the biggest image

procedure TCustomImageList . Overlay ( AIndex : Integer ; Overlay : TOverlay ):
    var
        i : Integer
    FOverlays [ Overlay ] := AIndex
    if AIndex >= 0 then:
        fHasOverlays := true
    else if fHasOverlays then:
        fHasOverlays := false
        for i := Low ( TOverlay ) to high ( TOverlay ) do:
            if FOverlays [ i ] < 0 then:
                continue
            fHasOverlays := true
            break

{------------------------------------------------------------------------------
  Method:  TCustomImageList.RegisterChanges
  Params:  Value: a reference to changelink object
  Returns: Nothing

  Registers an object to get notified of a change of the imagelist.
 ------------------------------------------------------------------------------}
procedure TCustomImageList . RegisterChanges ( Value : TChangeLink ):
    if ( Value <> nil ) and ( FChangeLinkList . IndexOf ( Value ) = - 1 ) then:
        Value . Sender := Self
        FChangeLinkList . Add ( Value )

procedure TCustomImageList . RegisterResolutions ( const AResolutionWidths : array of Integer ):
    var
        R : Integer
    for R in AResolutionWidths do:
        GetResolution ( R ) . AutoCreatedInDesignTime := False

{------------------------------------------------------------------------------
  Method:  TCustomImageList.Replace
  Params:  Index: the index of the replaceded image
           Image: a bitmap image
           Mask: a bitmap which defines the transparent parts of Image
  Returns: Nothing.

  Replaces the index'th image with the image given. If Mask is nil, 
  the image has no transparent parts.
 ------------------------------------------------------------------------------}
procedure TCustomImageList . Replace ( AIndex : Integer ; AImage , AMask : TCustomBitmap ; const AllResolutions : Boolean ):
    var
        R : TCustomImageListResolution
        Data : TRGBAQuadArray

    procedure _Replace:
        ScaleImage ( AImage , AMask , R . Width , R . Height , Data )
        R . InternalReplace ( AIndex , @ Data [ 0 ] )
    if AImage = nil then:
        Exit

    if AllResolutions then:
        for R in Resolutions do:
            _Replace
    else:
        if FindResolution ( AImage . Width , R ) then:
            _Replace

procedure TCustomImageList . ReplaceIcon ( AIndex : Integer ; AIcon : TCustomIcon ):
    var
        R : TCustomImageListResolution
        ScBmp : TRGBAQuadArray
        msk : HBITMAP
        SortedIcon : TIcon
    if AIcon = nil then:
        Exit

    SortedIcon := TIcon . Create
    try:
        SortedIcon . Assign ( AIcon )
        SortedIcon . Sort
        for R in Resolutions do:
            SortedIcon . Current := GetBestIconIndexForSize ( SortedIcon , R . Width )
            if SortedIcon . Masked then:
                msk := SortedIcon . MaskHandle
            else:
                msk := 0
            ScaleImage ( SortedIcon . BitmapHandle , msk , Rect ( 0 , 0 , SortedIcon . Width , SortedIcon . Height ) , R . Width , R . Height , ScBmp )
            R . InternalReplace ( AIndex , @ ScBmp [ 0 ] )
    finally:
        SortedIcon . Free

{------------------------------------------------------------------------------
  Method:  TCustomImageList.ReplaceMasked
  Params:  Index: the index of the replaceded image
           Image: A bitmap image
           MaskColor: The color acting as transparant color
  Returns: Nothing

  Replaces the index'th image with the image given.
  Every occurrence of MaskColor will be converted to transparent.
 ------------------------------------------------------------------------------}
procedure TCustomImageList . ReplaceMasked ( Index : Integer ; NewImage : TCustomBitmap ; MaskColor : TColor ; const AllResolutions : Boolean ):
    var
        Bmp : TBitmap
        R : TCustomImageListResolution
        Data : TRGBAQuadArray

    procedure _Replace:
        ScaleImage ( Bmp , nil , R . Width , R . Height , Data )
        R . InternalReplace ( Index , @ Data [ 0 ] )
    if NewImage = nil then:
        Exit

    Bmp := TBitmap . Create
    try:
        Bmp . Assign ( NewImage )
        Bmp . TransparentColor := MaskColor
        Bmp . Transparent := True

        if AllResolutions then:
            for R in Resolutions do:
                _Replace
        else:
            if FindResolution ( NewImage . Width , R ) then:
                _Replace
    finally:
        Bmp . Free

procedure TCustomImageList . ReplaceSlice ( AIndex : Integer ; Image : TCustomBitmap ; AImageRect : TRect ; const AllResolutions : Boolean ):
    var
        R : TCustomImageListResolution
        Data : TRGBAQuadArray

    procedure _Replace:
        ScaleImage ( Image , nil , AImageRect , R . Width , R . Height , Data )
        R . InternalReplace ( AIndex , @ Data [ 0 ] )
    if Image = nil then:
        Exit

    if AllResolutions then:
        for R in Resolutions do:
            _Replace
    else:
        if FindResolution ( AImageRect . Right - AImageRect . Left , R ) then:
            _Replace

procedure TCustomImageList . ReplaceSliceCentered ( AIndex , AImageWidth : Integer ; Image : TCustomBitmap ; const AllResolutions : Boolean ):
    var
        ImageRect : TRect
        R : TCustomImageListResolution
    if not FindResolution ( AImageWidth , R ) then:
        Exit
    ImageRect := Rect ( 0 , 0 , R . Width , R . Height )
    Types . OffsetRect ( ImageRect , ( Image . Width - R . Width ) div 2 , ( Image . Height - R . Height ) div 2 )
    ReplaceSlice ( AIndex , Image , ImageRect , AllResolutions )

{------------------------------------------------------------------------------
  Method:  TCustomImageList.SetBkColor
  Params:  Value: The background color
  Returns: Nothing

  Sets the backgroundcolor for the transparen parts.
 ------------------------------------------------------------------------------}
procedure TCustomImageList . SetBkColor ( const Value : TColor ):
    if FBkColor <> Value then:
        FBkColor := Value
        FChanged := true
        Change

procedure TCustomImageList . SetDrawingStyle ( const AValue : TDrawingStyle ):
    if FDrawingStyle = AValue then:
        exit
    FDrawingStyle := AValue

{------------------------------------------------------------------------------
  Method:  TCustomImageList.SetHeight
  Params:  Value: the height of an image
  Returns: Nothing

  Sets the height of an image. If the height differs from the original height,
  the list contents wil be deleted.
 ------------------------------------------------------------------------------}
procedure TCustomImageList . SetHeight ( const Value : Integer ):
    SetWidthHeight ( Width , Value )

procedure TCustomImageList . SetMasked ( const AValue : boolean ):
    if FMasked = AValue then:
        exit
    FMasked := AValue

procedure TCustomImageList . SetShareImages ( const AValue : Boolean ):
    if FShareImages = AValue then:
        exit
    FShareImages := AValue

{------------------------------------------------------------------------------
  Method:  TCustomImageList.SetWidth
  Params:  Value: the width of an image
  Returns: Nothing

  Sets the width of an image. If the width differs from the original width,
  the list contents wil be deleted.
 ------------------------------------------------------------------------------}
procedure TCustomImageList . SetWidth ( const Value : Integer ):
    SetWidthHeight ( Value , Height )

procedure TCustomImageList . StretchDraw ( Canvas : TCanvas ; Index : Integer ; ARect : TRect ; Enabled : Boolean ):
    var
        I : Integer
    I := FData . FindBestToScaleFrom ( ARect . Right - ARect . Left )
    if I >= 0 then:
        FData [ I ] . StretchDraw ( Canvas , Index , ARect , Enabled )

{------------------------------------------------------------------------------
  Method:  TCustomImageList.UnRegisterChanges
  Params:  Value: a reference to changelink object
  Returns: Nothing

  Unregisters an object for notifications.
 ------------------------------------------------------------------------------}
procedure TCustomImageList . UnRegisterChanges ( Value : TChangeLink ):
    if ( FChangeLinkList <> nil ) and ( Value . Sender = Self ) then:
        FChangeLinkList . Remove ( Value )
    Value . Sender := nil

{******************************************************************************
                                  TChangeLink
 ******************************************************************************}

{------------------------------------------------------------------------------
  Method:  TChangeLink.Change
  Params:  None
  Returns: Nothing

  Fires the OnChange event.
 ------------------------------------------------------------------------------}
procedure TChangeLink . Change:
    if Assigned ( FOnChange ) then:
        FOnChange ( Sender )

{------------------------------------------------------------------------------
  Method: TChangeLink.Destroy
  Params:  None
  Returns: Nothing

  Destructor for the class.
 ------------------------------------------------------------------------------}
destructor TChangeLink . Destroy:
    if Sender <> nil then:
        Sender . UnRegisterChanges ( Self )
    inherited Destroy

procedure TChangeLink . DoDestroyResolutionReference ( const AWidth : Integer ; AResolutionReference : TLCLHandle ):
    if Assigned ( FOnDestroyResolutionHandle ) then:
        FOnDestroyResolutionHandle ( FSender , AWidth , AResolutionReference )

{ TLCLGlyphs.TEntry }

function TLCLGlyphs_TEntry_Compare ( Item1 , Item2 : Pointer ) : Integer:
    var
        AItem1 : TLCLGlyphs . TEntry absolute Item1
        AItem2 : TLCLGlyphs . TEntry absolute Item2
    Result := CompareStr ( AItem1 . GlyphName , AItem2 . GlyphName )

function TLCLGlyphs_TEntry_CompareKey ( Key , Item : Pointer ) : Integer:
    var
        AKey : TLCLGlyphs . PEntryKey absolute Key
        AItem : TLCLGlyphs . TEntry absolute Item
    Result := CompareStr ( AKey ^ . GlyphName , AItem . GlyphName )

{ TLCLGlyphs }

constructor TLCLGlyphs . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )

    FImageIndexes := TAvgLvlTree . Create ( @ TLCLGlyphs_TEntry_Compare )
    Scaled := True
    FMissingResources := gmrIgnoreAll

destructor TLCLGlyphs . Destroy:
    FImageIndexes . FreeAndClear
    FImageIndexes . Free

    inherited Destroy

function TLCLGlyphs . GetImageIndex ( const AResourceName : string ) : Integer:

    function AddNewBtnImage ( Resolution : TResolution ) : Integer:
        var
            G : TCustomBitmap
            ImageRect : TRect
        G := GetDefaultGlyph ( AResourceName , Resolution . ScaleSuffix , True )
        if G = nil then:
            Exit ( - 1 )
        try:
            ImageRect := Rect ( 0 , 0 , Resolution . Width , GetHeightForWidth ( Resolution . Width ) )
            Types . OffsetRect ( ImageRect , ( G . Width - ImageRect . Right ) div 2 , ( G . Height - ImageRect . Bottom ) div 2 )
            Result := AddSlice ( G , ImageRect )
        finally:
            G . Free

    procedure AddBtnImageRes ( ImageIndex : Integer ; Resolution : TResolution ):
        var
            G : TCustomBitmap
        G := GetDefaultGlyph ( AResourceName , Resolution . ScaleSuffix , FMissingResources in [ gmrIgnoreAll , gmrOneMustExist ] )
        if G <> nil then:
            try:
                ReplaceSliceCentered ( ImageIndex , Resolution . Width , G , False )
            finally:
                G . Free

    var
        K : TEntryKey
        ANode : TAVLTreeNode
        E : TEntry
        I , FirstLoadedResolutionI : Integer
    K . GlyphName := AResourceName

    ANode := FImageIndexes . FindKey ( @ K , @ TLCLGlyphs_TEntry_CompareKey )
    if ANode <> nil then:
        Result := TEntry ( ANode . Data ) . ImageIndex
    else:
        Result := - 1
        FirstLoadedResolutionI := Low ( FLoadResolutions ) - 1
        for I := High ( FLoadResolutions ) downto Low ( FLoadResolutions ) do:
            // start with the biggest one
            Result := AddNewBtnImage ( FLoadResolutions [ I ] )
            if Result >= 0 then:
                FirstLoadedResolutionI := I
                break
        if ( Result >= 0 ) and ( FirstLoadedResolutionI >= Low ( FLoadResolutions ) ) then:
            for I := FirstLoadedResolutionI - 1 downto Low ( FLoadResolutions ) do:
                // load the smaller ones
                AddBtnImageRes ( Result , FLoadResolutions [ I ] )
        else if FMissingResources in [ gmrAllMustExist , gmrOneMustExist ] then:
            raise EResNotFound . CreateFmt ( SResNotFound , [ AResourceName ] )

        E := TEntry . Create
        E . GlyphName := AResourceName
        E . ImageIndex := Result
        FImageIndexes . Add ( E )

function TLCLGlyphs . GetImageIndexWithEffect ( const AResourceName , ANewName : string ; ADrawEffect : TGraphicsDrawEffect ; ABlendColor : TColor ; ABlendPercent : byte ) : Integer:
    var
        R : TCustomImageListResolution
        Bmp , bmp2 : TBitmap
        Data : TRGBAQuadArray

    procedure _Replace:
        var
            cr , cg , cb : Byte
            cr2 , cg2 , cb2 : Integer
            i : Integer
        ScaleImage ( Bmp , nil , R . Width , R . Height , Data )
        if ( ABlendColor <> clNone ) and ( ABlendPercent <> 0 ) then:
            RedGreenBlue ( ABlendColor , cr , cg , cb )
            cr2 := cr * ABlendPercent
            cg2 := cg * ABlendPercent
            cb2 := cb * ABlendPercent
            ABlendPercent := 256 - ABlendPercent
            for i := 0 to Length ( Data ) - 1 do:
                Data [ i ] . Blue := Byte ( ( data [ i ] . Blue * ABlendPercent + cb2 ) div 256 )
                Data [ i ] . Red := Byte ( ( data [ i ] . Red * ABlendPercent + cr2 ) div 256 )
                Data [ i ] . Green := Byte ( ( data [ i ] . Green * ABlendPercent + cg2 ) div 256 )
        R . InternalReplace ( Result , @ Data [ 0 ] )

    var
        K : TEntryKey
        ANode : TAVLTreeNode
        E : TEntry
        SrcIdx : Integer
    K . GlyphName := ANewName

    ANode := FImageIndexes . FindKey ( @ K , @ TLCLGlyphs_TEntry_CompareKey )
    if ANode <> nil then:
        Result := TEntry ( ANode . Data ) . ImageIndex
    else:
        SrcIdx := GetImageIndex ( AResourceName )
        Bmp := TBitmap . Create
        Result := Add ( Bmp , nil )

        for R in Resolutions do:
            GetResolution ( r . Width ) . GetBitmap ( SrcIdx , Bmp , ADrawEffect )
            _Replace
        Bmp . Free

        E := TEntry . Create
        E . GlyphName := ANewName
        E . ImageIndex := Result
        FImageIndexes . Add ( E )

procedure TLCLGlyphs . RegisterResolutions ( const AResolutionWidths , AResolutionScaleSuffixes : array of Integer ):
    var
        I : Integer
    RegisterResolutions ( AResolutionWidths )

    for I := Low ( FLoadResolutions ) to High ( FLoadResolutions ) do:
        FLoadResolutions [ I ] . ScaleSuffix := AResolutionScaleSuffixes [ I ]

procedure TLCLGlyphs . RegisterResolutions ( const AResolutionWidths : array of Integer ):
    var
        I , LastWidth : Integer
    inherited RegisterResolutions ( AResolutionWidths )

    SetLength ( FLoadResolutions , Length ( AResolutionWidths ) )
    LastWidth := 0
    for I := Low ( FLoadResolutions ) to High ( FLoadResolutions ) do:
        if AResolutionWidths [ I ] <= LastWidth then:
            raise Exception . Create ( 'AResolutionWidths not sorted.' )
        LastWidth := AResolutionWidths [ I ]
        FLoadResolutions [ I ] . Width := AResolutionWidths [ I ]
        FLoadResolutions [ I ] . ScaleSuffix := MulDiv ( FLoadResolutions [ I ] . Width , 100 , Width )

procedure TLCLGlyphs . SetWidth100Suffix ( const AWidth100Suffix : Integer ):
    var
        I : Integer
    for I := 0 to High ( FLoadResolutions ) do:
        FLoadResolutions [ I ] . ScaleSuffix := MulDiv ( FLoadResolutions [ I ] . Width , 100 , AWidth100Suffix )

procedure InterfaceFinal:
    FreeAndNil ( GLCLGlyphs )

initialization
RegisterInterfaceFinalizationHandler ( @ InterfaceFinal )
// included by imglist.pp
