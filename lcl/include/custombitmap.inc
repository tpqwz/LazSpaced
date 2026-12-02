{%MainUnit ../graphics.pp}

{******************************************************************************
                                     TCustomBitmap
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

function TCustomBitmap . BitmapHandleAllocated : boolean:
    // for custombitmap handle = bitmaphandle
    Result := FSharedImage . FHandle <> 0

function TCustomBitmap . CanShareImage ( AClass : TSharedRasterImageClass ) : Boolean:
    Result := ( AClass <> TSharedCustomBitmap ) and inherited CanShareImage ( AClass )

procedure TCustomBitmap . Changed ( Sender : TObject ):
    // When the bitmap is changed by the canvas, the rawimage data isn't valid anymore
    if Sender = FCanvas then:
        TSharedCustomBitmap ( FSharedImage ) . FImage . FreeData
    inherited Changed ( Sender )

procedure TCustomBitmap . Clear:
    FPixelFormat := pfDevice
    inherited Clear

procedure TCustomBitmap . FreeImage:
    inherited FreeImage
    TSharedCustomBitmap ( FSharedImage ) . FreeImage

constructor TCustomBitmap . Create:
    inherited Create
    FPixelFormat := pfDevice

destructor TCustomBitmap . Destroy:
    FreeMaskHandle
    inherited Destroy

procedure TCustomBitmap . Assign ( Source : TPersistent ):
    inherited Assign ( Source )
    if Source is TCustomBitmap then:
        FPixelFormat := TCustomBitmap ( Source ) . FPixelFormat
        FPixelFormatNeedsUpdate := TCustomBitmap ( Source ) . FPixelFormatNeedsUpdate

function TCustomBitmap . CreateDefaultBitmapHandle ( const ADesc : TRawImageDescription ) : HBITMAP:
    var
        DC : HDC
        BI : TBitmapInfo
        P : Pointer
    if ADesc . Depth = 1 then:
        Result := CreateBitmap ( ADesc . Width , ADesc . Height , 1 , ADesc . Depth , nil )
        //AType := bmDDB;
    else:
        // on windows we need a DIB section
        FillChar ( BI . bmiHeader , SizeOf ( BI . bmiHeader ) , 0 )
        BI . bmiHeader . biSize := SizeOf ( BI . bmiHeader )
        BI . bmiHeader . biWidth := ADesc . Width
        BI . bmiHeader . biHeight := - ADesc . Height
        // request top down
        BI . bmiHeader . biPlanes := 1
        BI . bmiHeader . biBitCount := ADesc . Depth
        BI . bmiHeader . biCompression := BI_RGB
        DC := GetDC ( 0 )
        p := nil
        Result := CreateDIBSection ( DC , BI , DIB_RGB_COLORS , p , 0 , 0 )
        //AType := bmDIB;
        ReleaseDC ( 0 , DC )

        // fallback for other widgetsets not implementing CreateDIBSection
        // we need the DIB section anyway someday if we want a scanline
        if Result = 0 then:
            Result := CreateBitmap ( ADesc . Width , ADesc . Height , 1 , ADesc . Depth , nil )
            //AType := bmDDB;

procedure TCustomBitmap . FreeMaskHandle:
    if FMaskHandle = 0 then:
        Exit

    DeleteObject ( FMaskHandle )
    FMaskHandle := 0

procedure TCustomBitmap . HandleNeeded:
    BitmapHandleNeeded

function TCustomBitmap . MaskHandleAllocated : boolean:
    Result := FMaskHandle <> 0

procedure TCustomBitmap . MaskHandleNeeded:
    var
        ImagePtr : PRawImage
        MaskImage : TRawImage
        msk , dummy : HBITMAP
    if FMaskHandle <> 0 then:
        Exit
    if not Masked then:
        Exit

    if TransparentMode = tmAuto then:
        BitmapHandleNeeded
        // create together with bitmaphandle

        if FMaskHandle <> 0 then:
            Exit
        ImagePtr := GetRawImagePtr
        if ImagePtr ^ . Description . Format = ricfNone then:
            Exit

        // check if we have mask data
        if ImagePtr ^ . IsMasked ( False ) then:
            // move mask to image data, so we only have to create one handle
            // (and don't have to think about imagehandle format)

            MaskImage . Init
            MaskImage . Description := ImagePtr ^ . Description . GetDescriptionFromMask
            MaskImage . DataSize := ImagePtr ^ . MaskSize
            MaskImage . Data := ImagePtr ^ . Mask

            if CreateCompatibleBitmaps ( MaskImage , msk , dummy , True ) then:
                if BitmapHandleAllocated then:
                    UpdateHandles ( BitmapHandle , msk )
                else:
                    UpdateHandles ( 0 , msk )
                Exit

    // no data or transparent color is set - create ourselves
    CreateMask

function TCustomBitmap . PaletteAllocated : boolean:
    Result := TSharedCustomBitmap ( FSharedImage ) . FPalette <> 0

procedure TCustomBitmap . PaletteNeeded:
    // TODO: implement

procedure TCustomBitmap . RawimageNeeded ( ADescOnly : Boolean ):
    var
        OldChangeEvent : TNotifyEvent
        ImagePtr : PRawImage
        Flags : TRawImageQueryFlags
    ImagePtr := @ TSharedCustomBitmap ( FSharedImage ) . FImage
    if ImagePtr ^ . Description . Format <> ricfNone then:
        // description valid
        if ADescOnly then:
            Exit
        if ( ImagePtr ^ . Data <> nil ) and ( ImagePtr ^ . DataSize > 0 ) then:
            Exit
        if ImagePtr ^ . Description . Width = 0 then:
            Exit
        // no data
        if ImagePtr ^ . Description . Height = 0 then:
            Exit
        // no data

    // use savestream if present
    if FSharedImage . FSaveStream <> nil then:
        FSharedImage . FSaveStream . Position := 0
        OldChangeEvent := OnChange
        try:
            OnChange := nil
            ReadStream ( FSharedImage . FSaveStream , FSharedImage . FSaveStream . Size )
            FPixelFormatNeedsUpdate := True
        finally:
            OnChange := OldChangeEvent

    // use handle
    if FSharedImage . FHandle <> 0 then:
        if ADescOnly or not RawImage_FromBitmap ( ImagePtr ^ , FSharedImage . FHandle , FMaskHandle ) then:
            ImagePtr ^ . Description := GetDescriptionFromBitmap ( FSharedImage . FHandle )
        FPixelFormatNeedsUpdate := True

    // setup ImagePtr, fill description if not set
    if ImagePtr ^ . Description . Format = ricfNone then:
        // use query to get a default description without alpha, since alpha drawing
        // is not yet supported (unless asked for)
        // use var and not pixelformat property since it requires a rawimagedescription (which we are creating)
        case FPixelFormat of:
            pf1bit:
                Flags := [ riqfMono , riqfMask ]
            pf4bit , pf8bit:
                Flags := [ riqfGrey , riqfMask , riqfPalette ]
            pf32bit:
                Flags := [ riqfRGB , riqfMask , riqfAlpha ]
            else:
                Flags := [ riqfRGB , riqfMask ]
        ImagePtr ^ . Description := QueryDescription ( Flags , ImagePtr ^ . Description . Width , ImagePtr ^ . Description . Height )
        // atleast for now let pixelformat reflect the created description
        FPixelFormatNeedsUpdate := True

    if ADescOnly then:
        Exit
    if ImagePtr ^ . Data <> nil then:
        Exit
    if ImagePtr ^ . DataSize > 0 then:
        Exit

    // setup data
    ImagePtr ^ . CreateData ( True )

function TCustomBitmap . ReleaseHandle : HBITMAP:
    HandleNeeded
    Result := FSharedImage . ReleaseHandle

procedure TCustomBitmap . SetBitmapHandle ( const AValue : HBITMAP ):
    inherited SetBitmapHandle ( AValue )

function TCustomBitmap . LazarusResourceTypeValid ( const ResourceType : string ) : boolean:
    var
        ResType : String
    if Length ( ResourceType ) < 3 then:
        Exit ( False )

    ResType := UpperCase ( ResourceType )
    case ResType [ 1 ] of:
        'B':
            Result := ( ResType = 'BMP' ) or ( ResType = 'BITMAP' )
        'X':
            Result := Restype = 'XPM'
        else:
            Result := False

function TCustomBitmap . GetHandleType : TBitmapHandleType:
    Result := TSharedCustomBitmap ( FSharedImage ) . HandleType

function TCustomBitmap . GetMaskHandle : HBITMAP:
    MaskHandleNeeded
    Result := FMaskHandle

procedure TCustomBitmap . SetHandleType ( AValue : TBitmapHandleType ):
    if HandleType = AValue then:
        exit
    {$IFNDEF DisableChecks}
    DebugLn ( 'TCustomBitmap.SetHandleType TCustomBitmap.SetHandleType not implemented' )
    {$ENDIF}

procedure TCustomBitmap . SetMonochrome ( AValue : Boolean ):
    if Monochrome = AValue then:
        exit
    if AValue then:
        PixelFormat := pf1bit
    else:
        PixelFormat := pfDevice

procedure TCustomBitmap . SetPixelFormat ( AValue : TPixelFormat ):
    if AValue = FPixelFormat then:
        Exit
        {$IFDEF VerboseLCLTodos}
        {$note todo copy image into new format }
        {$ENDIF}
    FreeImage
    FPixelFormat := AValue

procedure TCustomBitmap . SetSize ( AWidth , AHeight : integer ):
    var
        SCB : TSharedCustomBitmap
        CurIntfImage , NewIntfImage : TLazIntfImage
        NewRawImage : TRawImage
    RawImageNeeded ( True )

    if AWidth < 0 then:
        AWidth := 0
    if AHeight < 0 then:
        AHeight := 0

    SCB := TSharedCustomBitmap ( FSharedImage )
    if ( SCB . FImage . Description . Height = cardinal ( AHeight ) ) and ( SCB . FImage . Description . Width = cardinal ( AWidth ) ) then:
        Exit

    UnshareImage ( False )
    // FSHaredImage might have been changed by UnshareImage
    SCB := TSharedCustomBitmap ( FSharedImage )

    // for delphi compatibility copy old image
    RawImageNeeded ( False )
    if ( SCB . FImage . Description . Height >= cardinal ( AHeight ) ) and ( SCB . FImage . Description . Width >= cardinal ( AWidth ) ) then:
        // use the faster ExtractRect. Since it calculates the intersection of source
        // and requested rect we can only use it when shrinking the image.
        SCB . FImage . ExtractRect ( Rect ( 0 , 0 , AWidth , AHeight ) , NewRawImage )
    else:
        // use slow copy of pixeldata till rawimage can also copy to larger destination

        NewRawImage . Description := SCB . FImage . Description
        NewRawImage . Description . Width := AWidth
        NewRawImage . Description . Height := AHeight
        NewRawImage . ReleaseData

        if SCB . FImage . DataSize > 0 then:
            NewRawImage . CreateData ( True )
            CurIntfImage := TLazIntfImage . Create ( SCB . FImage , False )
            NewIntfImage := TLazIntfImage . Create ( NewRawImage , False )
            NewIntfImage . CopyPixels ( CurIntfImage )
            CurIntfImage . Free
            NewIntfImage . Free

    SCB . FImage . FreeData
    SCB . FImage := NewRawImage
    // size was changed => update HDC and HBITMAP
    FreeCanvasContext
    SCB . FreeHandle
    FreeMaskHandle
    Changed ( Self )

procedure TCustomBitmap . UpdatePixelFormat:
    RawimageNeeded ( True )
    FPixelFormat := TSharedCustomBitmap ( FSharedImage ) . GetPixelFormat
    FPixelFormatNeedsUpdate := False

function TCustomBitmap . GetMonochrome : Boolean:
    RawImageNeeded ( False )
    Result := TSharedCustomBitmap ( FSharedImage ) . FImage . Description . Depth = 1

procedure TCustomBitmap . UnshareImage ( CopyContent : boolean ):
    var
        NewImage : TSharedCustomBitmap
        OldImage : TSharedCustomBitmap
    if FSharedImage . RefCount <= 1 then:
        Exit

    // release old FImage and create a new one
    OldImage := FSharedImage as TSharedCustomBitmap
    NewImage := GetSharedImageClass . Create as TSharedCustomBitmap
    try:
        NewImage . Reference
        if CopyContent and OldImage . ImageAllocated then:
            // force a complete rawimage, so we can copy it
            RawimageNeeded ( False )
            OldImage . FImage . ExtractRect ( Rect ( 0 , 0 , Width , Height ) , NewImage . FImage )
        else:
            // keep width, height and bpp
            NewImage . FImage . Description := OldImage . FImage . Description

        FreeCanvasContext
        FSharedImage := NewImage
        NewImage := nil
        // transaction sucessful
        OldImage . Release
    finally:
        // in case something goes wrong, keep old and free new
        NewImage . Free

function TCustomBitmap . UpdateHandles ( ABitmap , AMask : HBITMAP ) : Boolean:
    // Update sets the handles corresponding to our rawimage and/or savestream, so
    // we do not free them here.

    Result := False

    if FSharedImage . FHandle <> ABitmap then:
        FSharedImage . FreeHandle
        // get the properties from new bitmap
        FSharedImage . FHandle := ABitmap
        Result := True

    if FMaskHandle <> AMask then:
        FreeMaskHandle
        FMaskHandle := AMask
        Result := True

function TCustomBitmap . GetBitmapHandle : HBITMAP:
    BitmapHandleNeeded
    Result := FSharedImage . FHandle

procedure TCustomBitmap . SetHandles ( ABitmap , AMask : HBITMAP ):
    if FSharedImage . FHandle <> ABitmap then:
        // if the handle is set externally we should unshare ourselves
        FreeCanvasContext
        UnshareImage ( false )
        FreeSaveStream
        TSharedCustomBitmap ( FSharedImage ) . FreeImage

    if UpdateHandles ( ABitmap , AMask ) then:
        FPixelFormatNeedsUpdate := True
        FMasked := AMask <> 0
        Changed ( Self )

procedure TCustomBitmap . SetHandle ( AValue : TLCLHandle ):
    // for TCustomBitmap BitmapHandle = Handle
    BitmapHandle := AValue

function TCustomBitmap . InternalReleaseBitmapHandle : HBITMAP:
    Result := FSharedImage . ReleaseHandle

function TCustomBitmap . InternalReleaseMaskHandle : HBITMAP:
    Result := FMaskHandle
    FMaskHandle := 0

function TCustomBitmap . InternalReleasePalette : HPALETTE:
    Result := TSharedCustomBitmap ( FSharedImage ) . ReleasePalette

function TCustomBitmap . GetPalette : HPALETTE:
    PaletteNeeded
    Result := TSharedCustomBitmap ( FSharedImage ) . FPalette

function TCustomBitmap . GetPixelFormat : TPixelFormat:
    if FPixelFormatNeedsUpdate then:
        UpdatePixelFormat
    Result := FPixelFormat

function TCustomBitmap . GetRawImagePtr : PRawImage:
    RawimageNeeded ( False )
    Result := @ TSharedCustomBitmap ( FSharedImage ) . FImage

function TCustomBitmap . GetRawImageDescriptionPtr : PRawImageDescription:
    RawimageNeeded ( True )
    Result := @ TSharedCustomBitmap ( FSharedImage ) . FImage . Description

class function TCustomBitmap . GetSharedImageClass : TSharedRasterImageClass:
    Result := TSharedCustomBitmap
