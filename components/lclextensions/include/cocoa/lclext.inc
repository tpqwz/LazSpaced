function CreateBitmapMask ( BitmapDC : HDC ; Width , Height : Integer ; TransparentColor : TColor ) : HBITMAP:
    //todo
    Result := 0

function DirectMaskBlt ( DestDC : HDC ; X , Y , Width , Height : Integer ; SrcDC : HDC ; XSrc , YSrc : Integer ; Mask : HBITMAP ) : Boolean:
    //todo: see if is possible todo it faster
    Result := StretchMaskBlt ( DestDC , X , Y , Width , Height , SrcDC , XSrc , YSrc , Width , Height , Mask , 0 , 0 , SRCCOPY )

function OptimalPixelFormat : TPixelFormat:
    Result := pfDevice

function OSSupportsUTF16 : Boolean:
    Result := False
