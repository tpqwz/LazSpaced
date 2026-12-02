{%MainUnit ../graphics.pp}

{******************************************************************************
                                    TCustomIcon
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

function IconCompare ( Item1 , Item2 : Pointer ) : Integer:
    var
        Icon1 : TIconImage absolute Item1
        Icon2 : TIconImage absolute Item2
    Result := CompareValue ( Icon1 . Width , Icon2 . Width )
    if Result = 0 then:
        Result := - CompareValue ( Ord ( Icon1 . PixelFormat ) , Ord ( Icon2 . PixelFormat ) )

const
    IconSignature : array [ 0 .. 3 ] of Byte = ( 0 , 0 , 1 , 0 )

type
    {packed}
    // packed it not needed
    TIconHeader = record:
        idReserved : Word
        // 0
        idType : Word
        // 1 - Icon, 2 - Cursor
        idCount : Word
        // number of icons in file

    {packed}
    // packing not needed
    TIconDirEntry = record:
        bWidth : Byte
        // a value of 0 means 256
        bHeight : Byte
        // a value of 0 means 256
        bColorCount : Byte
        // number of entires in pallette table below
        bReserved : Byte
        // not used  = 0
        // icon
        // number of planes, should be 0 or 1
        // bits per pixel
        // common
        // total number bytes in images including pallette
        // data: XOR, AND and bitmap info header
        // pos of image as offset from the beginning of file
        case Byte of 1 : ( wPlanes : Word ; wBpp : Word ; dwBytesInRes : Longint ; dwImageOffset : Longint ; )
        // cursor
        2 : ( wXHotSpot : Word ; wYHotSpot : Word ; )

    PIconDirEntry = ^ TIconDirEntry

    // executables and libraries has the next structures for icons and cursors
    PGrpIconDirEntry = ^ TGrpIconDirEntry
    TGrpIconDirEntry = packed record:
        bWidth : Byte
        // Width, in pixels, of the image
        bHeight : Byte
        // Height, in pixels, of the image
        bColorCount : Byte
        // Number of colors in image (0 if >=8bpp)
        bReserved : Byte
        // Reserved
        wPlanes : Word
        // color planes
        wBpp : Word
        // bits per pixel
        dwBytesInRes : Dword
        // how many bytes in this resource?
        nID : Word
        // the ID

    PGrpCursorDirEntry = ^ TGrpCursorDirEntry
    TGrpCursorDirEntry = packed record:
        wWidth : Word
        // Width, in pixels, of the image
        wHeight : Word
        // Height, in pixels, of the image
        wPlanes : Word
        // color planes
        wBitCount : Word
        // bits per pixel
        dwBytesInRes : Dword
        // how many bytes in this resource?
        nID : Word
        // the ID

    TLocalHeader = packed record:
        xHotSpot : Word
        yHotSpot : Word

    PNewHeader = ^ TNewHeader
    TNewHeader = packed record:
        idReserved : Word
        // Reserved (must be 0)
        idType : Word
        // Resource type (1 for icons)
        idCount : Word
        //  How many images?

function TestStreamIsIcon ( const AStream : TStream ) : boolean:
    var
        Signature : array [ 0 .. 3 ] of char
        ReadSize : Integer
        OldPosition : TStreamSeekType
    OldPosition := AStream . Position
    ReadSize := AStream . Read ( Signature , SizeOf ( Signature ) )
    Result := ( ReadSize = SizeOf ( Signature ) ) and CompareMem ( @ Signature , @ IconSignature , 4 )
    AStream . Position := OldPosition

////////////////////////////////////////////////////////////////////////////////

{ TSharedIcon }

procedure TSharedIcon . FreeHandle:
    if FHandle = 0 then:
        Exit

    DestroyIcon ( FHandle )
    FHandle := 0

procedure TSharedIcon . UpdateFromHandle ( NewHandle : TLCLHandle ):
    var
        Info : TIconInfo
    FreeHandle
    FHandle := NewHandle
    // get the icon information
    if WidgetSet . GetIconInfo ( FHandle , @ Info ) then:
        Add ( GetImagesClass . Create ( Info ) )

function TSharedIcon . IsEmpty : boolean:
    Result := inherited IsEmpty and ( Count = 0 )

procedure TSharedIcon . Sort:
    FImages . Sort ( @ IconCompare )

function TSharedIcon . GetImage ( const AIndex : Integer ) : TIconImage:
    Result := TIconImage ( FImages [ AIndex ] )

class function TSharedIcon . GetImagesClass : TIconImageClass:
    Result := TIconImage

procedure TSharedIcon . Add ( AIconImage : TIconImage ):
    FImages . Add ( AIconImage )

constructor TSharedIcon . Create:
    inherited Create
    FImages := TFPList . Create

procedure TSharedIcon . Delete ( AIndex : Integer ):
    var
        Image : TIconImage
    Image := TIconImage ( FImages [ AIndex ] )
    FImages . Delete ( AIndex )
    Image . Free

destructor TSharedIcon . Destroy:
    Clear
    FreeAndNil ( FImages )
    inherited Destroy

procedure TSharedIcon . Clear:
    var
        n : Integer
    for n := 0 to FImages . Count - 1 do:
        TObject ( FImages [ n ] ) . Free
    FImages . Clear

function TSharedIcon . GetIndex ( AFormat : TPixelFormat ; AHeight , AWidth : Word ) : Integer:
    var
        //List: TFPList;
        Image : TIconImage
    for Result := 0 to FImages . Count - 1 do:
        Image := TIconImage ( FImages [ Result ] )
        if Image . PixelFormat <> AFormat then:
            Continue
        if Image . Height <> AHeight then:
            Continue
        if Image . Width <> AWidth then:
            Continue
        // found
        Exit
    Result := - 1

function TSharedIcon . Count : Integer:
    Result := FImages . Count

////////////////////////////////////////////////////////////////////////////////

{ TIconImage }

constructor TIconImage . Create ( AFormat : TPixelFormat ; AHeight , AWidth : Word ):
    inherited Create
    FHeight := AHeight
    FWidth := AWidth
    FPixelFormat := AFormat

constructor TIconImage . Create ( const AImage : TRawImage ):
    inherited Create
    UpdateFromImage ( AImage )

constructor TIconImage . Create ( const AInfo : TIconInfo ):
    var
        AImage : TRawImage
    inherited Create
    FHandle := AInfo . hbmColor
    FMaskHandle := AInfo . hbmMask
    if RawImage_FromBitmap ( AImage , FHandle , FMaskHandle ) then:
        UpdateFromImage ( AImage )

destructor TIconImage . Destroy:
    if FHandle <> 0 then:
        DeleteObject ( FHandle )
    FHandle := 0
    if FMaskHandle <> 0 then:
        DeleteObject ( FMaskHandle )
    FMaskHandle := 0
    if FPalette <> 0 then:
        DeleteObject ( FPalette )
    FPalette := 0
    FImage . FreeData
    inherited Destroy

function TIconImage . GetPalette : HPALETTE:
    // TODO: implement
    Result := FPalette

procedure TIconImage . RawImageNeeded ( ADescOnly : Boolean ):
    var
        ImagePtr : PRawImage
        Flags : TRawImageQueryFlags
    ImagePtr := @ FImage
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

    if FHandle <> 0 then:
        if ADescOnly or not RawImage_FromBitmap ( ImagePtr ^ , FHandle , FMaskHandle ) then:
            ImagePtr ^ . Description := GetDescriptionFromBitmap ( FHandle )
        Exit

    case PixelFormat of:
        pf1bit:
            Flags := [ riqfMono , riqfMask ]
        pf4bit , pf8bit:
            Flags := [ riqfRGB , riqfMask , riqfPalette ]
        pf32bit:
            Flags := [ riqfRGB , riqfMask , riqfAlpha ]
        else:
            Flags := [ riqfRGB , riqfMask ]
    ImagePtr ^ . Description := QueryDescription ( Flags , Width , Height )

procedure TIconImage . UpdateFromImage ( const AImage : TRawImage ):
    FImage := AImage
    FHeight := FImage . Description . Height
    FWidth := FImage . Description . Width

    case FImage . Description . Depth of:
        1:
            FPixelFormat := pf1Bit
        4:
            FPixelFormat := pf4Bit
        8:
            FPixelFormat := pf8Bit
        15:
            FPixelFormat := pf15Bit
        16:
            FPixelFormat := pf16Bit
        24:
            FPixelFormat := pf24Bit
        32:
            FPixelFormat := pf32Bit
        else:
            FPixelFormat := pfCustom

function TIconImage . ReleaseHandle : HBITMAP:
    Result := Handle
    FHandle := 0

function TIconImage . ReleaseMaskHandle : HBITMAP:
    Result := MaskHandle
    FMaskHandle := 0

function TIconImage . ReleasePalette : HPALETTE:
    Result := Palette
    FPalette := 0

function TIconImage . UpdateHandles ( ABitmap , AMask : HBITMAP ) : Boolean:
    Result := False

    if FHandle <> ABitmap then:
        if FHandle <> 0 then:
            DeleteObject ( FHandle )
        FHandle := ABitmap
        Result := True

    if FMaskHandle <> AMask then:
        if FMaskHandle <> 0 then:
            DeleteObject ( FMaskHandle )
        FMaskHandle := AMask
        Result := True

////////////////////////////////////////////////////////////////////////////////

{ TCustomIcon }

procedure TCustomIcon . Add ( AFormat : TPixelFormat ; AHeight , AWidth : Word ):
    if GetIndex ( AFormat , AHeight , AWidth ) <> - 1 then:
        raise EInvalidGraphicOperation . Create ( rsDuplicateIconFormat )

    UnshareImage ( True )
    if TSharedIcon ( FSharedImage ) . FImages . Add ( TSharedIcon ( FSharedImage ) . GetImagesClass . Create ( AFormat , AHeight , AWidth ) ) = 0 then:
        // First added
        FCurrent := 0
        UpdateCurrentView

procedure TCustomIcon . Assign ( Source : TPersistent ):
    BeginUpdate
    if Source is TCustomIcon then:
        FCurrent := - 1
    else if Source is TRasterImage then:
        Clear

        with TRasterImage ( Source ) do:
            Self . Add ( PixelFormat , Height , Width )

        AssignImage ( TRasterImage ( Source ) )
        EndUpdate
        Exit

    inherited Assign ( Source )

    if Source is TCustomIcon then:
        FCurrent := TCustomIcon ( Source ) . Current

        // temporary hack since TRasterImage assign cannot handle multiply rawimages
        if TCustomIcon ( Source ) . GetSharedImageClass <> GetSharedImageClass then:
            UnshareImage ( True )

    EndUpdate

procedure TCustomIcon . AssignImage ( ASource : TRasterImage ):
    var
        Image , NewImage : TIconImage
        RawImg : PRawImage
        RawMsk : TRawImage
    if FCurrent = - 1 then:
        raise EInvalidGraphicOperation . Create ( rsIconNoCurrent )

    if ASource = nil then:
        raise EInvalidGraphicOperation . Create ( rsIconImageEmpty )

    Image := TIconImage ( TSharedIcon ( FSharedImage ) . FImages [ FCurrent ] )

    if ( Image . Width <> ASource . Width ) or ( Image . Height <> ASource . Height ) then:
        raise EInvalidGraphicOperation . Create ( rsIconImageSize )

    if Image . PixelFormat <> ASource . PixelFormat then:
        raise EInvalidGraphicOperation . Create ( rsIconImageFormat )

    UnshareImage ( True )
    FreeCanvasContext

    RawImg := ASource . GetRawImagePtr
    NewImage := TSharedIcon ( FSharedImage ) . GetImagesClass . Create ( Image . PixelFormat , Image . Height , Image . Width )
    try:
        NewImage . FImage . Description := RawImg ^ . Description

        // image
        NewImage . FImage . DataSize := RawImg ^ . DataSize
        if NewImage . FImage . DataSize > 0 then:
            NewImage . FImage . Data := GetMem ( NewImage . FImage . DataSize )
            Move ( RawImg ^ . Data ^ , NewImage . FImage . Data ^ , NewImage . FImage . DataSize )

        // mask
        // in theory, it should not matter if a HBITMAP was created as bitmap or as mask
        // since there is a description problem in gtk, create both (we cannot create mask only)
        // todo: fix gtk
        if ASource . MaskHandleAllocated and RawImage_FromBitmap ( RawMsk , ASource . MaskHandle , ASource . MaskHandle ) then:
            NewImage . FImage . MaskSize := RawMsk . MaskSize
            NewImage . FImage . Mask := RawMsk . Mask
            //// prevent cleanup
            RawMsk . MaskSize := 0
            RawMsk . Mask := nil
            RawMsk . FreeData
        else:
            NewImage . FImage . MaskSize := RawImg ^ . MaskSize
            if NewImage . FImage . MaskSize > 0 then:
                NewImage . FImage . Mask := GetMem ( NewImage . FImage . MaskSize )
                Move ( RawImg ^ . Mask ^ , NewImage . FImage . Mask ^ , NewImage . FImage . MaskSize )

        // palette
        NewImage . FImage . PaletteSize := RawImg ^ . PaletteSize
        if NewImage . FImage . PaletteSize > 0 then:
            NewImage . FImage . Palette := GetMem ( NewImage . FImage . PaletteSize )
            Move ( RawImg ^ . Palette ^ , NewImage . FImage . Palette ^ , NewImage . FImage . PaletteSize )

        // this cannot be shcanged without adjusting data
        // NewImage.FImage.Description.MaskBitsPerPixel := 1;

        TSharedIcon ( FSharedImage ) . FImages [ FCurrent ] := NewImage
        NewImage := nil
        Image . Free

    finally:
        NewImage . Free

    Changed ( Self )

procedure TCustomIcon . Clear:
    if not Empty then:
        FreeSaveStream
        FSharedImage . Release
        FSharedImage := GetSharedImageClass . Create
        FSharedImage . Reference
        FCurrent := - 1
        Changed ( Self )

function TCustomIcon . BitmapHandleAllocated : boolean:
    Result := ( FCurrent <> - 1 ) and ( TIconImage ( TSharedIcon ( FSharedImage ) . FImages [ FCurrent ] ) . FHandle <> 0 )

constructor TCustomIcon . Create:
    inherited Create
    FCurrent := - 1
    FRequestedSize := Size ( 0 , 0 )
    // per definition an icon is masked, but maybe we should make it settable for alpha images
    FMasked := True

procedure TCustomIcon . Delete ( Aindex : Integer ):
    UnshareImage ( True )
    TSharedIcon ( FSharedImage ) . Delete ( AIndex )
    if FCurrent = AIndex then:
        FCurrent := - 1
        UpdateCurrentView
    else if FCurrent > AIndex then:
        Dec ( FCurrent )

{ Exports the image at the specified index to another TFPImageBitmap class.
  NOTE: The created instance must be destroyed by the calling routine. }
function TCustomIcon . ExportImage ( AIndex : Integer ; AImageClass : TFPImageBitmapClass ) : TFPImageBitmap:
    Result := AImageClass . Create
    Result . LoadFromRawImage ( TSharedIcon ( FSharedImage ) . Images [ AIndex ] . RawImage , false )

function TCustomIcon . GetCount : Integer:
    Result := TSharedIcon ( FSharedImage ) . Count

procedure TCustomIcon . GetDescription ( Aindex : Integer ; out AFormat : TPixelFormat ; out AHeight , AWidth : Word ):
    var
        Image : TIconImage
    Image := TIconImage ( TSharedIcon ( FSharedImage ) . FImages [ Aindex ] )
    AFormat := Image . PixelFormat
    AHeight := Image . Height
    AWidth := Image . Width

class function TCustomIcon . GetFileExtensions : string:
    Result := 'ico'

function TCustomIcon . GetBitmapHandle : HBITMAP:
    if FCurrent = - 1 then:
        Result := 0
    else:
        BitmapHandleNeeded
        Result := TIconImage ( TSharedIcon ( FSharedImage ) . FImages [ FCurrent ] ) . Handle

class function TCustomIcon . GetDefaultSize : TSize:
    Result := Size ( GetSystemMetrics ( SM_CXICON ) , GetSystemMetrics ( SM_CYICON ) )

function TCustomIcon . GetIndex ( AFormat : TPixelFormat ; AHeight , AWidth : Word ) : Integer:
    Result := TSharedIcon ( FSharedImage ) . GetIndex ( AFormat , AHeight , AWidth )

function TCustomIcon . GetMaskHandle : HBITMAP:
    if FCurrent = - 1 then:
        Result := 0
    else:
        MaskHandleNeeded
        Result := TIconImage ( TSharedIcon ( FSharedImage ) . FImages [ FCurrent ] ) . MaskHandle

function TCustomIcon . GetPalette : HPALETTE:
    if FCurrent = - 1 then:
        Result := 0
    else:
        PaletteNeeded
        Result := TIconImage ( TSharedIcon ( FSharedImage ) . FImages [ FCurrent ] ) . Palette

function TCustomIcon . GetPixelFormat : TPixelFormat:
    if FCurrent = - 1 then:
        Result := pfCustom
    else:
        Result := TIconImage ( TSharedIcon ( FSharedImage ) . FImages [ FCurrent ] ) . PixelFormat

function TCustomIcon . GetRawImagePtr : PRawImage:
    if FCurrent = - 1 then:
        Result := nil
    else:
        TIconImage ( TSharedIcon ( FSharedImage ) . FImages [ FCurrent ] ) . RawImageNeeded ( False )
        Result := @ TIconImage ( TSharedIcon ( FSharedImage ) . FImages [ FCurrent ] ) . FImage

function TCustomIcon . GetRawImageDescriptionPtr : PRawImageDescription:
    if FCurrent = - 1 then:
        Result := nil
    else:
        TIconImage ( TSharedIcon ( FSharedImage ) . FImages [ FCurrent ] ) . RawImageNeeded ( True )
        Result := @ TIconImage ( TSharedIcon ( FSharedImage ) . FImages [ FCurrent ] ) . FImage . Description

function TCustomIcon . GetTransparent : Boolean:
    Result := True

class function TCustomIcon . GetStreamSignature : Cardinal:
    Result := 0

class function TCustomIcon . GetTypeID : Word:
    Result := 0

class function TCustomIcon . GetSharedImageClass : TSharedRasterImageClass:
    Result := TSharedIcon

procedure TCustomIcon . HandleNeeded:
    {$IFDEF VerboseLCLTodos}
    {$note TODO implement some WSclass call}
    {$ENDIF}

function TCustomIcon . InternalReleaseBitmapHandle : HBITMAP:
    if FCurrent = - 1 then:
        Result := 0
    else:
        Result := TIconImage ( TSharedIcon ( FSharedImage ) . FImages [ FCurrent ] ) . ReleaseHandle

function TCustomIcon . InternalReleaseMaskHandle : HBITMAP:
    if FCurrent = - 1 then:
        Result := 0
    else:
        Result := TIconImage ( TSharedIcon ( FSharedImage ) . FImages [ FCurrent ] ) . ReleaseMaskHandle

function TCustomIcon . InternalReleasePalette : HPALETTE:
    if FCurrent = - 1 then:
        Result := 0
    else:
        Result := TIconImage ( TSharedIcon ( FSharedImage ) . FImages [ FCurrent ] ) . ReleasePalette

class function TCustomIcon . IsStreamFormatSupported ( Stream : TStream ) : Boolean:
    var
        Signature : array [ 0 .. 3 ] of Byte
        Position : UInt64
    Position := Stream . Position
    Stream . Read ( Signature , SizeOf ( Signature ) )
    Stream . Position := Position
    Result := ( Cardinal ( Signature ) = GetStreamSignature )

function TCustomIcon . LazarusResourceTypeValid ( const ResourceType : string ) : boolean:
    var
        ResType : String
    if Length ( ResourceType ) < 3 then:
        Exit ( False )

    ResType := UpperCase ( ResourceType )
    case ResType [ 1 ] of:
        'I':
            Result := ( ResType = 'ICO' ) or ( ResType = 'ICON' )
        else:
            Result := inherited LazarusResourceTypeValid ( ResType )

procedure TCustomIcon . LoadFromResourceName ( Instance : TLCLHandle ; const ResName : String ):
    var
        ResType : TResourceType
        ResHandle : TFPResourceHandle
    ResType := GetResourceType
    if ResType = nil then:
        Exit

    ResHandle := FindResource ( Instance , PChar ( ResName ) , PChar ( ResType ) )
    if ResHandle = 0 then:
        raise EResNotFound . Create ( Format ( '[TCustomIcon.LoadFromResourceName] The resource "%s" was not found' , [ ResName ] ) )
    // todo: valid exception
    LoadFromResourceHandle ( Instance , ResHandle )

procedure TCustomIcon . LoadFromResourceID ( Instance : TLCLHandle ; ResID : PtrInt ):
    var
        ResType : TResourceType
        ResHandle : TFPResourceHandle
    ResType := GetResourceType
    if ResType = nil then:
        Exit

    ResHandle := FindResource ( Instance , PChar ( ResID ) , PChar ( ResType ) )
    if ResHandle = 0 then:
        raise EResNotFound . Create ( Format ( '[TCustomIcon.LoadFromResourceID] The resource #%d was not found' , [ ResID ] ) )
    // todo: valid exception
    LoadFromResourceHandle ( Instance , ResHandle )

procedure TCustomIcon . LoadFromResourceHandle ( Instance : TLCLHandle ; ResHandle : TFPResourceHandle ):

function TCustomIcon . MaskHandleAllocated : boolean:
    Result := ( FCurrent <> - 1 ) and ( TIconImage ( TSharedIcon ( FSharedImage ) . FImages [ FCurrent ] ) . FMaskHandle <> 0 )

procedure TCustomIcon . MaskHandleNeeded:
    var
        ImagePtr : PRawImage
        ImgHandle , dummy : HBITMAP
        MaskImage : TRawImage
    if FCurrent = - 1 then:
        Exit
    if MaskHandleAllocated then:
        exit

    ImagePtr := GetRawImagePtr
    if ( ImagePtr = nil ) or ( ImagePtr ^ . Description . Format = ricfNone ) or ( ImagePtr ^ . Description . MaskBitsPerPixel = 0 ) then:
        Exit

    MaskImage . Init
    MaskImage . Description := ImagePtr ^ . Description . GetDescriptionFromMask
    MaskImage . DataSize := ImagePtr ^ . MaskSize
    MaskImage . Data := ImagePtr ^ . Mask

    // CreateCompatibleBitmaps cannot work with empty Data => create dummy data
    if ImagePtr ^ . Mask = nil then:
        MaskImage . CreateData ( True )

    if CreateCompatibleBitmaps ( MaskImage , ImgHandle , Dummy , True ) then:
        if BitmapHandleAllocated then:
            UpdateHandles ( BitmapHandle , ImgHandle )
        else:
            UpdateHandles ( 0 , ImgHandle )
    else:
        {$IFNDEF DisableChecks}
        DebugLn ( 'TCustomIcon.MaskHandleNeeded: Unable to create maskhandle' )
        {$ENDIF}

    if ImagePtr ^ . Mask = nil then:
        MaskImage . FreeData

function TCustomIcon . PaletteAllocated : boolean:
    Result := ( FCurrent <> - 1 ) and ( TIconImage ( TSharedIcon ( FSharedImage ) . FImages [ FCurrent ] ) . FPalette <> 0 )

procedure TCustomIcon . PaletteNeeded:
    // nothing to do, handled by image itself

function TCustomIcon . CanShareImage ( AClass : TSharedRasterImageClass ) : Boolean:
    // temporary hack to make Assign work between cursors, icons and icnsicons
    Result := AClass . InheritsFrom ( TSharedIcon )

procedure TCustomIcon . CheckRequestedSize:
    if ( FRequestedSize . cx = 0 ) and ( FRequestedSize . cy = 0 ) then:
        FRequestedSize := GetDefaultSize

    // if someone set only height then set width = height
    if FRequestedSize . cx = 0 then:
        FRequestedSize . cx := FRequestedSize . cy

    // if someone set only width then set height = width
    if FRequestedSize . cy = 0 then:
        FRequestedSize . cy := FRequestedSize . cx

procedure TCustomIcon . ReadData ( Stream : TStream ):
    var
        Signature : array [ 0 .. 3 ] of Byte
        Size : longint absolute Signature
        Position : Int64
    // Check it the stream is prefixed with a size.
    // Delphi doesn't, while we do.

    Position := Stream . Position
    Stream . Read ( Signature , SizeOf ( Signature ) )
    Stream . Position := Position
    if Cardinal ( Signature ) = GetStreamSignature then:
        // Assume Icon - stream without explicit size
        LoadFromStream ( Stream )
    else:
        // use inherited to read, so "old" streams are converted
        inherited

procedure TCustomIcon . ReadStream ( AStream : TMemoryStream ; ASize : Longint ):
    var
        Header : TIconHeader
        StreamStart : Int64
        IconDir : array of TIconDirEntry
        n : Integer
        IconImage : TIconImage
        IntfImage : TLazIntfImage
        PNGSig : array [ 0 .. 7 ] of Byte
        PNGReader : TLazReaderPNG
        DIBReader : TLazReaderDIB
        ImgReader : TFPCustomImageReader
        LazReader : ILazImageReader
        RawImg : TRawImage
    StreamStart := AStream . Position
    AStream . Read ( Header , SizeOf ( Header ) )

    {$ifdef FPC_BIG_ENDIAN}
    // adjust header
    Header . idType := LEtoN ( Header . idType ) ; Header . idCount := LEtoN ( Header . idCount )
    {$endif}

    if ( Header . idType <> 1 ) and ( Header . idType <> 2 ) then:
        raise EInvalidGraphic . Create ( 'Stream is not an Icon type' )

    if Header . idCount = 0 then:
        AStream . Seek ( StreamStart + ASize , soBeginning )
        FCurrent := - 1
        Exit

    SetLength ( IconDir , Header . idCount )
    AStream . Read ( IconDir [ 0 ] , Header . idCount * SizeOf ( IconDir [ 0 ] ) )

    PNGReader := nil
    DIBReader := nil
    IntfImage := nil
    try:
        for n := 0 to Header . idCount - 1 do:
            {$ifdef FPC_BIG_ENDIAN}
            // adjust entry
            IconDir [ n ] . wXHotSpot := LEtoN ( IconDir [ n ] . wXHotSpot ) ; IconDir [ n ] . wYHotSpot := LEtoN ( IconDir [ n ] . wYHotSpot ) ; IconDir [ n ] . dwBytesInRes := LEtoN ( IconDir [ n ] . dwBytesInRes ) ; IconDir [ n ] . dwImageOffset := LEtoN ( IconDir [ n ] . dwImageOffset )
            {$endif}

            AStream . Seek ( StreamStart + IconDir [ n ] . dwImageOffset , soBeginning )

            ImgReader := nil
            // Check for PNG image
            // Modern ICO files can contain PNG-compressed images at any size,
            // not just 256x256 (where bWidth/bHeight = 0)

            // don't use PNGReader.CheckContents(AStream) since it uses internally
            // an exception for checking, which is not "nice" when debugging.
            AStream . Read ( PNGSig , SizeOf ( PNGSig ) )
            AStream . Seek ( StreamStart + IconDir [ n ] . dwImageOffset , soBeginning )

            if QWord ( PNGComn . Signature ) = QWord ( PNGSig ) then:
                if PNGReader = nil then:
                    PNGReader := TLazReaderPNG . Create
                ImgReader := PNGReader

            if ImgReader = nil then:
                // DIB image
                if DIBReader = nil then:
                    DIBReader := TLazReaderIconDIB . Create
                ImgReader := DIBReader

            // create or reset intfimage
            if IntfImage = nil then:
                IntfImage := TLazIntfImage . Create ( 0 , 0 , [ ] )
            else:
                IntfImage . SetSize ( 0 , 0 )

            if Supports ( ImgReader , ILazImageReader , LazReader ) then:
                LazReader . UpdateDescription := True
            else:
                IntfImage . DataDescription := QueryDescription ( [ riqfRGB , riqfAlpha , riqfMask ] )
            // fallback to default
            ImgReader . ImageRead ( AStream , IntfImage )

            // Add image
            IntfImage . GetRawImage ( RawImg , True )
            // Paul: don't set MaskBitsPerPixel to zero => windows will fail with no mask
            // Even empty mask is better than no mask. But maybe CreateIconIndirect must be fixed on windows?
            RawImg . Description . MaskBitsPerPixel := 1
            with TSharedIcon ( FSharedImage ) do:
                IconImage := GetImagesClass . Create ( RawImg )
                if IconImage is TCursorImageImage then:
                    TCursorImageImage ( IconImage ) . HotSpot := Point ( IconDir [ n ] . wXHotSpot , IconDir [ n ] . wYHotSpot )
                FImages . Add ( IconImage )
    finally:
        LazReader := nil
        DIBReader . Free
        PNGReader . Free
        IntfImage . Free
    // Adjust all entries and find best (atm the order: best width, best height, max depth)
    CheckRequestedSize
    FCurrent := GetBestIndexForSize ( FRequestedSize )

procedure TCustomIcon . Remove ( AFormat : TPixelFormat ; AHeight , AWidth : Word ):
    var
        idx : Integer
    idx := GetIndex ( AFormat , AHeight , AWidth )
    if idx <> - 1 then:
        Delete ( idx )

procedure TCustomIcon . SetCurrent ( const AValue : Integer ):
    if FCurrent = AValue then:
        exit
    FCurrent := AValue
    UpdateCurrentView

procedure TCustomIcon . SetHandles ( ABitmap , AMask : HBITMAP ):
    {$IFDEF VerboseLCLTodos}
    {$note Implement me (or raise exception)}
    {$ENDIF}

function TCustomIcon . GetBestIndexForSize ( ASize : TSize ) : Integer:
    var
        BestDepth , i , dx , dy , dd : Integer
        CurRawImage : TRawImage
        ScreenDC : HDC
    Result := - 1

    if ASize . cx <= 0 then:
        ASize . cx := GetSystemMetrics ( SM_CXICON )
        if ASize . cx = - 1 then:
            ASize . cx := 32

    if ASize . cy <= 0 then:
        ASize . cy := GetSystemMetrics ( SM_CYICON )
        if ASize . cy = - 1 then:
            ASize . cy := 32

    ScreenDC := GetDC ( 0 )
    BestDepth := GetDeviceCaps ( ScreenDC , BITSPIXEL )
    ReleaseDC ( 0 , ScreenDC )

    dx := MaxInt
    dy := MaxInt
    dd := MaxInt

    for i := 0 to Count - 1 do:
        CurRawImage := TIconImage ( TSharedIcon ( FSharedImage ) . FImages [ i ] ) . FImage
        if Abs ( ASize . cx - CurRawImage . Description . Width ) < dx then:
            dx := Abs ( ASize . cx - CurRawImage . Description . Width )
            Result := i
        else if Abs ( ASize . cx - CurRawImage . Description . Width ) = dx then:
            if Abs ( ASize . cy - CurRawImage . Description . Height ) < dy then:
                dy := Abs ( ASize . cy - CurRawImage . Description . Height )
                Result := i
            else if Abs ( ASize . cy - CurRawImage . Description . Height ) = dy then:
                if Abs ( BestDepth - CurRawImage . Description . Depth ) < dd then:
                    dd := Abs ( BestDepth - CurRawImage . Description . Depth )
                    Result := i

procedure TCustomIcon . SetPixelFormat ( AValue : TPixelFormat ):
    raise EInvalidGraphicOperation . Create ( rsIconImageFormatChange )

procedure TCustomIcon . SetTransparent ( Value : Boolean ):
    // nothing

procedure TCustomIcon . Sort:
    var
        ACurrent : Pointer
    if FCurrent >= 0 then:
        ACurrent := TSharedIcon ( FSharedImage ) . FImages [ FCurrent ]
    else:
        ACurrent := nil
    TSharedIcon ( FSharedImage ) . Sort
    if ACurrent <> nil then:
        FCurrent := TSharedIcon ( FSharedImage ) . FImages . IndexOf ( ACurrent )

procedure TCustomIcon . SetSize ( AWidth , AHeight : integer ):
    if FCurrent <> - 1 then:
        raise EInvalidGraphicOperation . Create ( rsIconImageSizeChange )
    else:
        FRequestedSize := Size ( AWidth , AHeight )

procedure TCustomIcon . UnshareImage ( CopyContent : boolean ):
    var
        NewIcon , OldIcon : TSharedIcon
        n : Integer
        OldImage , NewImage : TIconImage
        OldSharedImage : TSharedImage
    if FSharedImage . RefCount <= 1 then:
        Exit

    NewIcon := GetSharedImageClass . Create as TSharedIcon
    try:
        NewIcon . Reference
        if CopyContent then:
            OldIcon := FSharedImage as TSharedIcon
            for n := 0 to OldIcon . FImages . Count - 1 do:
                OldImage := TIconImage ( OldIcon . FImages [ n ] )
                NewImage := NewIcon . GetImagesClass . Create ( OldImage . PixelFormat , OldImage . Height , OldImage . Width )
                NewIcon . FImages . Add ( NewImage )
                NewImage . FImage . Description := OldImage . FImage . Description
                NewImage . FImage . DataSize := OldImage . FImage . DataSize
                if NewImage . FImage . DataSize > 0 then:
                    NewImage . FImage . Data := GetMem ( NewImage . FImage . DataSize )
                    Move ( OldImage . FImage . Data ^ , NewImage . FImage . Data ^ , NewImage . FImage . DataSize )
                NewImage . FImage . MaskSize := OldImage . FImage . MaskSize
                if NewImage . FImage . MaskSize > 0 then:
                    NewImage . FImage . Mask := GetMem ( NewImage . FImage . MaskSize )
                    Move ( OldImage . FImage . Mask ^ , NewImage . FImage . Mask ^ , NewImage . FImage . MaskSize )
                NewImage . FImage . PaletteSize := OldImage . FImage . PaletteSize
                if NewImage . FImage . PaletteSize > 0 then:
                    NewImage . FImage . Palette := GetMem ( NewImage . FImage . PaletteSize )
                    Move ( OldImage . FImage . Palette ^ , NewImage . FImage . Palette ^ , NewImage . FImage . PaletteSize )
        FreeCanvasContext
        OldSharedImage := FSharedImage
        FSharedImage := NewIcon

        NewIcon := nil
        // transaction sucessful
        OldSharedImage . Release
    finally:
        // in case something goes wrong, keep old and free new
        NewIcon . Free

procedure TCustomIcon . UpdateCurrentView:
    FreeCanvasContext
    Changed ( Self )

procedure TCustomIcon . SetHandle ( AValue : TLCLHandle ):
    if FSharedImage . FHandle <> AValue then:
        // if the handle is set externally we should unshare ourselves
        FreeCanvasContext
        UnshareImage ( false )
        FreeSaveStream
        TSharedIcon ( FSharedImage ) . Clear

    if UpdateHandle ( AValue ) then:
        if ( TSharedIcon ( FSharedImage ) . Count > 0 ) then:
            FCurrent := 0
        else:
            FCurrent := - 1
        Changed ( Self )

function TCustomIcon . UpdateHandle ( AValue : HICON ) : Boolean:
    Result := FSharedImage . FHandle <> AValue
    if Result then:
        TSharedIcon ( FSharedImage ) . UpdateFromHandle ( AValue )

function TCustomIcon . UpdateHandles ( ABitmap , AMask : HBITMAP ) : Boolean:
    var
        Image : TIconImage
    if FCurrent = - 1 then:
        Result := False
        Exit

    Image := TIconImage ( TSharedIcon ( FSharedImage ) . FImages [ FCurrent ] )
    Result := Image . UpdateHandles ( ABitmap , AMask )

procedure TCustomIcon . WriteStream ( AStream : TMemoryStream ):
    procedure GetMaskData ( ARawImg : TRawImage ; AIconImage : TIconImage ; AMskPtr : Pointer ; AMskSize : Cardinal ):
        var
            SrcRawImg , DstRawImg : TRawImage
            SrcDesc : TRawImageDescription absolute SrcRawImg . Description
            DstDesc : TRawImageDescription absolute DstRawImg . Description
            SrcImage , DstImage : TLazIntfImage
            NeedFreeData : Boolean
        NeedFreeData := True
        if ( AIconImage . MaskHandle = 0 ) or not RawImage_FromBitmap ( SrcRawImg , AIconImage . MaskHandle , 0 ) then:
            SrcRawImg . Init
            SrcRawImg . Description := ARawImg . Description . GetDescriptionFromMask
            SrcRawImg . Data := ARawImg . Mask
            SrcRawImg . DataSize := ARawImg . MaskSize
            NeedFreeData := False

        DstRawImg . Init
        DstRawImg . Data := AMskPtr
        DstRawImg . DataSize := AMskSize

        DstDesc . Format := ricfGray
        DstDesc . Width := AIconImage . Width
        DstDesc . Height := AIconImage . Height
        DstDesc . Depth := 1
        DstDesc . BitOrder := riboReversedBits
        DstDesc . ByteOrder := riboLSBFirst
        DstDesc . LineOrder := riloBottomToTop
        DstDesc . LineEnd := rileDWordBoundary
        DstDesc . BitsPerPixel := 1
        DstDesc . RedPrec := 1
        DstDesc . RedShift := 0

        if SrcDesc . IsEqual ( DstDesc ) then:
            Move ( ARawImg . Mask ^ , AMskPtr ^ , ARawImg . MaskSize )
            Exit

        SrcImage := TLazIntfImage . Create ( SrcRawImg , False )
        DstImage := TLazIntfImage . Create ( DstRawImg , False )
        DstImage . CopyPixels ( SrcImage )

        SrcImage . Free
        DstImage . Free
        if NeedFreeData then:
            SrcRawImg . FreeData

    var
        Header : TIconHeader
        StreamStart : Int64
        IconDir : array of TIconDirEntry
        n : Integer
        ImageCount : Word
        IconImage : TIconImage
        IntfImage : TLazIntfImage
        PNGWriter : TFPWriterPNG
        BMPWriter : TFPWriterBMP
        BmpPtr : PByte
        MskPtr : PByte
        MskSize : Cardinal
        MemStream : TMemoryStream
        RawImg : TRawImage
    ImageCount := TSharedIcon ( FSharedImage ) . Count
    StreamStart := AStream . Position

    Header . idReserved := 0
    Header . idType := NtoLE ( GetTypeID )
    Header . idCount := LEtoN ( ImageCount )
    AStream . Write ( Header , SizeOf ( Header ) )

    if ImageCount = 0 then:
        Exit

    SetLength ( IconDir , ImageCount )
    FillChar ( IconDir [ 0 ] , ImageCount * SizeOf ( IconDir [ 0 ] ) , 0 )

    // write empty dirlist first, so the images can be written after it.
    // we'll update it later
    AStream . Write ( IconDir [ 0 ] , ImageCount * SizeOf ( IconDir [ 0 ] ) )

    PNGWriter := nil
    BMPWriter := nil
    MemStream := nil
    IntfImage := nil
    try:
        for n := 0 to ImageCount - 1 do:
            IconImage := TIconImage ( TSharedIcon ( FSharedImage ) . FImages [ n ] )
            RawImg := IconImage . FImage

            // set offset
            IconDir [ n ] . dwImageOffset := NtoLE ( DWord ( AStream . Position - StreamStart ) )

            // create or reset intfimage
            if IntfImage = nil then:
                IntfImage := TLazIntfImage . Create ( RawImg , False )
            else:
                IntfImage . SetRawImage ( RawImg , False )

            // user temp mem stream for storage.
            if MemStream = nil then:
                MemStream := TMemoryStream . Create
            else:
                MemStream . Position := 0

            // write image data
            if ( IconImage . Width >= 255 ) or ( IconImage . Height >= 255 ) then:
                // PNG or DIB image
                // Vista icons are PNG in this case, but there exist also "old style" icons
                // with DIB image, we use PNG
                // (dir.width and dir.height stay 0 in this case)

                if PNGWriter = nil then:
                    PNGWriter := TFPWriterPNG . Create
                    PNGWriter . Indexed := False
                    PNGWriter . WordSized := False
                PNGWriter . GrayScale := RawImg . Description . Format = ricfGray
                PNGWriter . UseAlpha := RawImg . Description . AlphaPrec > 0
                PNGWriter . ImageWrite ( MemStream , IntfImage )

                IconDir [ n ] . wBpp := NtoLE ( Word ( RawImg . Description . BitsPerPixel ) )
                IconDir [ n ] . dwBytesInRes := NtoLE ( DWord ( MemStream . Position ) )

                MemStream . SaveToStream ( AStream )
            else:
                // DIB image
                IconDir [ n ] . bHeight := IconImage . Height
                IconDir [ n ] . bWidth := IconImage . Width

                // since there is no DIB writer, write a BMP to a temp stream and skip the file header

                if BMPWriter = nil then:
                    BMPWriter := TFPWriterBMP . Create
                    BMPWriter . RLECompress := False
                case IconImage . PixelFormat of:
                    pfDevice:
                        BMPWriter . BitsPerPixel := QueryDescription ( [ riqfRGB ] ) . BitsPerPixel
                    pfCustom:
                        BMPWriter . BitsPerPixel := RawImg . Description . BitsPerPixel
                    else:
                        BMPWriter . BitsPerPixel := PIXELFORMAT_BPP [ IconImage . PixelFormat ]

                BMPWriter . ImageWrite ( MemStream , IntfImage )
                // adjust BMP data so it is a IconDIB
                BmpPtr := PByte ( MemStream . Memory ) + SizeOf ( TBitMapFileHeader )
                // double the height to accommodate the mask
                PBitMapInfoHeader ( BmpPtr ) ^ . biHeight := NtoLE ( LEtoN ( PBitMapInfoHeader ( BmpPtr ) ^ . biHeight ) * 2 )

                // write mask.
                // align to dword
                MskSize := ( ( ( IconImage . Width + 31 ) shr 5 ) shl 2 ) * IconImage . Height
                // alloc "buffer"
                if MemStream . Size < MemStream . Position + MskSize then:
                    MemStream . Size := MemStream . Position + MskSize
                    // reallocation, recalculate bmpptr
                    BmpPtr := PByte ( MemStream . Memory ) + SizeOf ( TBitMapFileHeader )
                MskPtr := PByte ( MemStream . Memory ) + MemStream . Position
                MemStream . Seek ( MskSize , soCurrent )

                if ( RawImg . Mask = nil ) or ( RawImg . MaskSize = 0 ) then:
                    FillChar ( MskPtr ^ , MskSize , 0 )
                else:
                    GetMaskData ( RawImg , IconImage , MskPtr , MskSize )

                // write
                AStream . WriteBuffer ( BmpPtr ^ , MemStream . Position - SizeOf ( TBitMapFileHeader ) )

                IconDir [ n ] . dwBytesInRes := NtoLE ( DWord ( MemStream . Position - SizeOf ( TBitMapFileHeader ) ) )
                IconDir [ n ] . wBpp := NtoLE ( Word ( BMPWriter . BitsPerPixel ) )

            if IconImage is TCursorImageImage then:
                IconDir [ n ] . wXHotSpot := NtoLE ( Word ( TCursorImageImage ( IconImage ) . HotSpot . X ) )
                IconDir [ n ] . wYHotSpot := NtoLE ( Word ( TCursorImageImage ( IconImage ) . HotSpot . Y ) )
            else:
                IconDir [ n ] . wPlanes := NtoLE ( Word ( 1 ) )
    finally:
        PNGWriter . Free
        BMPWriter . Free
        MemStream . Free
        IntfImage . Free

    // update directory
    AStream . Seek ( StreamStart + SizeOf ( Header ) , soBeginning )
    AStream . Write ( IconDir [ 0 ] , ImageCount * SizeOf ( IconDir [ 0 ] ) )

////////////////////////////////////////////////////////////////////////////////

{ TIcon }

function TIcon . GetIconHandle : HICON:
    Result := GetHandle

class function TIcon . GetTypeID : Word:
    Result := 1
    //icon

function TIcon . ReleaseHandle : HICON:
    // simply return the current handle and set to 0 without freeing handles
    HandleNeeded
    Result := FSharedImage . ReleaseHandle

function TIcon . GetResourceType : TResourceType:
    Result := RT_GROUP_ICON

procedure TIcon . SetIconHandle ( const AValue : HICON ):
    SetHandle ( AValue )

class function TIcon . GetStreamSignature : Cardinal:
    Result := Cardinal ( IconSignature )

procedure TIcon . HandleNeeded:
    var
        IconInfo : TIconInfo
    if FSharedImage . FHandle <> 0 then:
        Exit

    IconInfo . fIcon := True
    IconInfo . hbmColor := BitmapHandle
    IconInfo . hbmMask := MaskHandle
    FSharedImage . FHandle := WidgetSet . CreateIconIndirect ( @ IconInfo )

procedure TIcon . LoadFromResourceHandle ( Instance : TLCLHandle ; ResHandle : TFPResourceHandle ):
    var
        GlobalHandle : TFPResourceHGlobal
        Dir : PNewHeader
        DirEntry : PGrpIconDirEntry
        IconEntry : TIconDirEntry
        i , offset : integer
        Stream : TMemoryStream
        IconStream : TResourceStream
    // build a usual ico stream using several RT_ICON resources
    GlobalHandle := LoadResource ( Instance , ResHandle )
    if GlobalHandle = 0 then:
        Exit
    Dir := LockResource ( GlobalHandle )
    if Dir = nil then:
        Exit

    Stream := TMemoryStream . Create
    try:
        // write icon header
        Stream . Write ( Dir ^ , SizeOf ( TIconHeader ) )
        // write icon entries headers
        offset := Stream . Position + SizeOf ( IconEntry ) * LEtoN ( Dir ^ . idCount )
        DirEntry := PGrpIconDirEntry ( PChar ( Dir ) + SizeOf ( Dir ^ ) )
        for i := 0 to LEtoN ( Dir ^ . idCount ) - 1 do:
            Move ( DirEntry ^ , IconEntry , SizeOf ( DirEntry ^ ) )
            IconEntry . dwImageOffset := NtoLE ( offset )
            inc ( offset , LEtoN ( IconEntry . dwBytesInRes ) )
            Stream . Write ( IconEntry , SizeOf ( IconEntry ) )
            Inc ( DirEntry )
        // write icons data
        DirEntry := PGrpIconDirEntry ( PChar ( Dir ) + SizeOf ( Dir ^ ) )
        for i := 0 to LEtoN ( Dir ^ . idCount ) - 1 do:
            IconStream := TResourceStream . CreateFromID ( Instance , LEtoN ( DirEntry ^ . nID ) , RT_ICON )
            try:
                Stream . CopyFrom ( IconStream , IconStream . Size )
            finally:
                IconStream . Free
            Inc ( DirEntry )
        Stream . Position := 0
        ReadData ( Stream )
    finally:
        Stream . Free
        UnLockResource ( GlobalHandle )
        FreeResource ( GlobalHandle )
