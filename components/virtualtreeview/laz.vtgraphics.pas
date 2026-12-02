unit laz . VTGraphics

{$mode delphi}

interface

uses DelphiCompat , Types , LCLIntf , LCLType

type
    // Describes the mode how to blend pixels.
    // apply given constant alpha
    // use alpha value of the source pixel
    // use alpha value of source pixel and multiply it with the constant alpha value
    // blend the destination color with the given constant color und the constant alpha value
    TBlendMode = ( bmConstantAlpha , bmPerPixelAlpha , bmMasterAlpha , bmConstantAlphaAndColor )

procedure AlphaBlend ( Source , Destination : HDC ; const R : TRect ; const Target : TPoint ; Mode : TBlendMode ; ConstantAlpha , Bias : Integer )

function CalculateScanline ( Bits : Pointer ; Width , {%H-} Height , Row : Integer ) : Pointer

function GetBitmapBitsFromBitmap ( Bitmap : HBITMAP ) : Pointer

implementation

{$i laz.vtgraphicsi.inc}

end.
