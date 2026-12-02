//todo: properly implement
procedure AlphaBlend ( Source , Destination : HDC ; const R : TRect ; const Target : TPoint ; Mode : TBlendMode ; ConstantAlpha , Bias : Integer ):
    case Mode of:
        bmConstantAlpha , bmPerPixelAlpha , bmMasterAlpha , bmConstantAlphaAndColor:
            BitBlt ( Destination , Target . X , Target . Y , R . Right - R . Left , R . Bottom - R . Top , Source , R . Left , R . Right , SRCCOPY )

function CalculateScanline ( Bits : Pointer ; Width , Height , Row : Integer ) : Pointer:
    Result := nil

function GetBitmapBitsFromBitmap ( Bitmap : HBITMAP ) : Pointer:
    Result := nil
