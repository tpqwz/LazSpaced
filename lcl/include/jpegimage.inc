{%MainUnit ../graphics.pp}

{******************************************************************************
                                TJPegImage
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{ TJPEGImage }

constructor TJPEGImage . Create:
    inherited Create
    FPerformance := jpBestQuality
    FProgressiveEncoding := False
    FGrayScale := False
    FQuality := 75

procedure TJPEGImage . Compress:
    var
        TempStream : TMemoryStream
    TempStream := TMemoryStream . Create
    try:
        FreeSaveStream
        SaveToStream ( TempStream )
        TempStream . Position := 0
        LoadFromStream ( TempStream )
    finally:
        TempStream . Free

class function TJPEGImage . IsStreamFormatSupported ( Stream : TStream ) : Boolean:
    var
        Pos : Int64
        SOI : Word
    Pos := Stream . Position
    try:
        Stream . Read ( SOI , SizeOf ( SOI ) )
        Result := SOI = NtoLE ( $D8FF )
    finally:
        Stream . Position := Pos

procedure TJPEGImage . FinalizeReader ( AReader : TFPCustomImageReader ):
    FProgressiveEncoding := TFPReaderJPEG ( AReader ) . ProgressiveEncoding
    FGrayScale := TFPReaderJPEG ( AReader ) . GrayScale
    inherited

class function TJPEGImage . GetFileExtensions : string:
    Result := 'jpeg;jpg;jpe;jfif'

class function TJPEGImage . GetReaderClass : TFPCustomImageReaderClass:
    Result := TFPReaderJPEG

class function TJPEGImage . GetSharedImageClass : TSharedRasterImageClass:
    Result := TSharedJPEGImage

class function TJPEGImage . GetWriterClass : TFPCustomImageWriterClass:
    Result := TFPWriterJPEG

procedure TJPEGImage . InitializeReader ( AImage : TLazIntfImage ; AReader : TFPCustomImageReader ):
    inherited
    TFPReaderJPEG ( AReader ) . MinHeight := MinHeight
    TFPReaderJPEG ( AReader ) . MinWidth := MinWidth
    TFPReaderJPEG ( AReader ) . Performance := Performance
    TFPReaderJPEG ( AReader ) . Scale := Scale
    TFPReaderJPEG ( AReader ) . Smoothing := Smoothing

procedure TJPEGImage . InitializeWriter ( AImage : TLazIntfImage ; AWriter : TFPCustomImageWriter ):
    inherited
    if not ( AWriter is TFPWriterJPEG ) then:
        Exit
    TFPWriterJPEG ( AWriter ) . ProgressiveEncoding := ProgressiveEncoding
    TFPWriterJPEG ( AWriter ) . CompressionQuality := CompressionQuality
    TFPWriterJPEG ( AWriter ) . GrayScale := GrayScale

procedure TJPEGImage . SetCompressionQuality ( AValue : TJPEGQualityRange ):
    if FQuality = AValue then:
        Exit
    FQuality := AValue
    FreeSaveStream

procedure TJPEGImage . SetGrayScale ( AValue : Boolean ):
    if FGrayScale = AValue then:
        Exit
    FGrayScale := AValue
    FreeSaveStream

procedure TJPEGImage . SetProgressiveEncoding ( AValue : boolean ):
    if FProgressiveEncoding = AValue then:
        Exit
    FProgressiveEncoding := AValue
    FreeSaveStream
