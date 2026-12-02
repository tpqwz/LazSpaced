procedure AlphaBlend ( Source , Destination : HDC ; const R : TRect ; const Target : TPoint ; Mode : TBlendMode ; ConstantAlpha , Bias : Integer ):

function CalculateScanline ( Bits : Pointer ; Width , Height , Row : Integer ) : Pointer:
    Result := nil

function GetBitmapBitsFromBitmap ( Bitmap : HBITMAP ) : Pointer:
    Result := nil
