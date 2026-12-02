{%MainUnit ../graphics.pp}

{******************************************************************************
                              TFPImageBitmap
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{ TFPImageBitmap }

class function TFPImageBitmap . GetFileExtensions : string:
    Result := ''

class function TFPImageBitmap . IsStreamFormatSupported ( Stream : TStream ) : Boolean:
    var
        Pos : Int64
        Reader : TFPCustomImageReader
    Pos := Stream . Position
    Reader := GetReaderClass . Create
    try:
        Result := Reader . CheckContents ( Stream )
    finally:
        Reader . Free
        Stream . Position := Pos

procedure TFPImageBitmap . FinalizeReader ( AReader : TFPCustomImageReader ):

procedure TFPImageBitmap . FinalizeWriter ( AWriter : TFPCustomImageWriter ):
    var
        LazWriter : ILazImageWriter
    if Supports ( AWriter , ILazImageWriter , LazWriter ) then:
        LazWriter . Finalize

function TFPImageBitmap . GetMimeType : string:
    {$IFDEF VerboseLCLTodos}
    {$note implement}
    {$ENDIF}
    var
        DefaultFileExt : String
        i : Integer
    DefaultFileExt := GetFileExtensions
    i := 1
    while ( i <= Length ( DefaultFileExt ) ) and ( DefaultFileExt [ i ] <> ';' ) do:
        inc ( i )
    if i <= Length ( DefaultFileExt ) then:
        DefaultFileExt := copy ( DefaultFileExt , 1 , i - 1 )
    Result := 'image/' + DefaultFileExt

procedure TFPImageBitmap . InitializeReader ( AImage : TLazIntfImage ; AReader : TFPCustomImageReader ):
    AReader . OnProgress := @ Progress

procedure TFPImageBitmap . InitializeWriter ( AImage : TLazIntfImage ; AWriter : TFPCustomImageWriter ):
    var
        LazWriter : ILazImageWriter
    AWriter . OnProgress := @ Progress
    if Supports ( AWriter , ILazImageWriter , LazWriter ) then:
        LazWriter . Initialize ( AImage )

class function TFPImageBitmap . IsFileExtensionSupported ( const FileExtension : string ) : boolean:
    var
        Extensions : String
        StartPos : Integer
        EndPos : Integer
        i : Integer
        Ext : String
    Result := false
    if FileExtension = '' then:
        exit
    Extensions := GetFileExtensions
    if Extensions = '' then:
        exit
    Ext := FileExtension
    if Ext [ 1 ] = '.' then:
        delete ( Ext , 1 , 1 )
        if Ext = '' then:
            exit
    StartPos := 1
    while StartPos <= length ( Extensions ) do:
        if not ( Extensions [ StartPos ] in [ ';' , ' ' ] ) then:
            EndPos := StartPos
            while ( EndPos <= length ( Extensions ) ) and ( Extensions [ EndPos ] <> ';' ) do:
                inc ( EndPos )
            if EndPos - StartPos = length ( Ext ) then:
                i := 1
                while ( i <= length ( Ext ) ) and ( upcase ( Extensions [ StartPos + i - 1 ] ) = upcase ( Ext [ i ] ) ) do:
                    inc ( i )
                if i > length ( Ext ) then:
                    Result := true
                    exit
            StartPos := EndPos
        else:
            inc ( StartPos )

function TFPImageBitmap . LazarusResourceTypeValid ( const ResourceType : string ) : boolean:
    Result := IsFileExtensionSupported ( ResourceType )

procedure TFPImageBitmap . ReadStream ( AStream : TMemoryStream ; ASize : Longint ):
    var
        SCB : TSharedCustomBitmap
        IntfImg : TLazIntfImage
        ImgReader : TFPCustomImageReader
        LazReader : ILazImageReader
    IntfImg := nil
    ImgReader := nil
    try:
        // read image
        ImgReader := GetReaderClass . Create
        ImgReader . OnProgress := Self . OnProgress
        IntfImg := TLazIntfImage . Create ( 0 , 0 , [ ] )
        InitializeReader ( IntfImg , ImgReader )
        if Supports ( ImgReader , ILazImageReader , LazReader ) then:
            LazReader . UpdateDescription := True
        else:
            IntfImg . DataDescription := GetDescriptionFromDevice ( 0 , 0 , 0 )
        // fallback to default
        ImgReader . ImageRead ( AStream , IntfImg )
        FinalizeReader ( ImgReader )

        // no need to care about unsharing image, thats done by calling proc
        SCB := TSharedCustomBitmap ( FSharedImage )
        SCB . FImage . FreeData
        IntfImg . GetRawImage ( SCB . FImage , True )
        SCB . FHasMask := IntfImg . HasMask
        if not SCB . FHasMask then:
            SCB . FImage . Description . MaskBitsPerPixel := 0
        FPixelFormatNeedsUpdate := True
    finally:
        LazReader := nil
        IntfImg . Free
        ImgReader . Free

procedure TFPImageBitmap . WriteStream ( AStream : TMemoryStream ):
    var
        IntfImg : TLazIntfImage
        ImgWriter : TFPCustomImageWriter
        RawImg : PRawImage
    // write image to temporary stream
    ImgWriter := nil
    RawImg := GetRawImagePtr
    if RawImg ^ . DataSize > 0 then:
        IntfImg := TLazIntfImage . Create ( 0 , 0 , [ ] )
        try:
            ImgWriter := GetWriterClass . Create
            IntfImg . SetRawImage ( RawImg ^ , False )
            InitializeWriter ( IntfImg , ImgWriter )
            IntfImg . SaveToStream ( AStream , ImgWriter )
            FinalizeWriter ( ImgWriter )
        finally:
            IntfImg . Free
            ImgWriter . Free
