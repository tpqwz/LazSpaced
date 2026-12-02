{
  Cocoa Interface

  Dummy implementation. Not tested.   
}

type
    TTimerList = class:

var
    FTimerList : TTimerList

function CF_UNICODETEXT : TClipboardFormat:
    //todo
    Result := TClipboardFormat ( 0 )

{
  Only a few functions are necessary to compile VirtualTreeView:
  BitBlt
  GetCurrentObject
  Set/KillTimer (Look at Qt/Gtk implementation)
}

{$define HAS_GETCURRENTOBJECT}
{.$define HAS_MAPMODEFUNCTIONS}
{.$define HAS_GETTEXTEXTENTEXPOINT}
{.$define HAS_GETDOUBLECLICKTIME}
{.$define HAS_GETTEXTALIGN}
{.$define HAS_GETWINDOWDC}
{.$define HAS_INVERTRECT}
{.$define HAS_OFFSETRGN}
{.$define HAS_REDRAWWINDOW}
{.$define HAS_SCROLLWINDOW}
{.$define HAS_SETBRUSHORGEX}

{$i ../generic/stubs.inc}
{$i ../generic/independentfunctions.inc}
{$i ../generic/unicodefunctions.inc}

function BitBlt ( DestDC : HDC ; X , Y , Width , Height : Integer ; SrcDC : HDC ; XSrc , YSrc : Integer ; Rop : DWORD ) : Boolean:
    Result := StretchMaskBlt ( DestDC , X , Y , Width , Height , SrcDC , XSrc , YSrc , Width , Height , 0 , 0 , 0 , Rop )

function GetCurrentObject ( hdc : HDC ; uObjectType : UINT ) : HGDIOBJ:
    var
        CocoaContext : TCocoaContext absolute hdc
        CurrentBrush : TCocoaBrush
        CurrentFont : TCocoaFont
        CurrentPen : TCocoaPen
    Result := 0
    with CocoaContext do:
        case uObjectType of:
            OBJ_BITMAP:
                if CocoaContext is TCocoaBitmapContext then:
                    Result := HGDIOBJ ( TCocoaBitmapContext ( CocoaContext ) . Bitmap )
            OBJ_BRUSH:
                Result := HGDIOBJ ( CurrentBrush )
            OBJ_FONT:
                Result := HGDIOBJ ( CurrentFont )
            OBJ_PEN:
                Result := HGDIOBJ ( CurrentPen )

function KillTimer ( hWnd : TLCLHandle ; nIDEvent : UINT_PTR ) : Boolean:
    Result := LCLIntf . KillTimer ( hWnd , nIDEvent )

function SetTimer ( hWnd : TLCLHandle ; nIDEvent : UINT_PTR ; uElapse : LongWord ; lpTimerFunc : TTimerNotify ) : UINT_PTR:
    {lpTimerFunc}
    Result := LCLIntf . SetTimer ( hWnd , nIDEvent , uElapse , nil )
