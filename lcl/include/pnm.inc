{%MainUnit ../graphics.pp}

{******************************************************************************
                         TPortableAnyMapGraphic
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{ TPortableAnyMapGraphic }

class function TPortableAnyMapGraphic . GetFileExtensions : string:
    Result := 'pbm;pgm;ppm'

class function TPortableAnyMapGraphic . GetReaderClass : TFPCustomImageReaderClass:
    Result := TFPReaderPNM

class function TPortableAnyMapGraphic . GetSharedImageClass : TSharedRasterImageClass:
    Result := TSharedPortableAnyMapGraphic

class function TPortableAnyMapGraphic . IsStreamFormatSupported ( Stream : TStream ) : Boolean:
    var
        Pos : Int64
        C : array [ 0 .. 1 ] of Char
        r : integer
    Pos := Stream . Position
    try:
        r := Stream . Read ( C , 2 )
        if r = 2 then:
            Result := ( C [ 0 ] = 'P' )
            Result := Result and ( ( Ord ( C [ 1 ] ) - Ord ( '0' ) ) in [ 1 .. 6 ] )
            // P1,P2,..,P6
        else:
            Result := False
    finally:
        Stream . Position := Pos

class function TPortableAnyMapGraphic . GetWriterClass : TFPCustomImageWriterClass:
    Result := TFPWriterPNM

// included by graphics.pp
