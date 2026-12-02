{%MainUnit ../graphics.pp}

{******************************************************************************
                                TGIFImage
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{ TGIFImage }

constructor TGIFImage . Create:
    inherited Create

class function TGIFImage . IsStreamFormatSupported ( Stream : TStream ) : Boolean:
    var
        Pos : Int64
        Signature : array [ 0 .. 5 ] of char
    Pos := Stream . Position
    try:
        Stream . Read ( Signature , SizeOf ( Signature ) )
        Result := ( Signature = 'GIF89a' ) or ( Signature = 'GIF87a' )
    finally:
        Stream . Position := Pos

procedure TGIFImage . FinalizeReader ( AReader : TFPCustomImageReader ):
    inherited
    with TFPReaderGif ( AReader ) do:
        FTransparent := Transparent
        FInterlaced := Interlace
        FBitsPerPixel := BitsPerPixel

class function TGIFImage . GetFileExtensions : string:
    Result := 'gif'

class function TGIFImage . GetReaderClass : TFPCustomImageReaderClass:
    Result := TFPReaderGif

class function TGIFImage . GetSharedImageClass : TSharedRasterImageClass:
    Result := TSharedGIFImage

procedure TGIFImage . InitializeReader ( AImage : TLazIntfImage ; AReader : TFPCustomImageReader ):
    inherited
    //Nothing by now. Maybe not needed at all.
