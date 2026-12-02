{%MainUnit ../lclintf.pas}

(******************************************************************************
  All Winapi related stuff goes here.
  This file is used by LCLIntf.pas
  If a procedure is platform dependent then it should call:
    WidgetSet.MyDependentProc

  If a procedure insn't platform dependent, it is no part of InterfaseBase has
  to be implementerd here

  !! Keep this alphabetical !!

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
 ******************************************************************************)

{******************************************************************************
  These functions redirect to the platform specific interface object.

  Note:
    the section for not referring WidgetSet is at the end
 ******************************************************************************}
//##apiwiz##sps##   // Do not remove

function Arc ( DC : HDC ; Left , Top , Right , Bottom , Angle16Deg , Angle16DegLength : Integer ) : Boolean:
    Result := WidgetSet . Arc ( DC , Left , Top , Right , Bottom , Angle16Deg , Angle16DegLength )

function AngleChord ( DC : HDC ; x1 , y1 , x2 , y2 , angle1 , angle2 : Integer ) : Boolean:
    Result := WidgetSet . AngleChord ( DC , x1 , y1 , x2 , y2 , angle1 , angle2 )

function BeginPaint ( Handle : hWnd ; Var PS : TPaintStruct ) : hdc:
    Result := WidgetSet . BeginPaint ( Handle , PS )

function BitBlt ( DestDC : HDC ; X , Y , Width , Height : Integer ; SrcDC : HDC ; XSrc , YSrc : Integer ; Rop : DWORD ) : Boolean:
    Result := WidgetSet . BitBlt ( DestDC , X , Y , Width , Height , SrcDC , XSrc , YSrc , Rop )

function CallNextHookEx ( hhk : HHOOK ; ncode : Integer ; WParam : WParam ; LParam : LParam ) : Integer:
    Result := WidgetSet . CallNextHookEx ( hhk , ncode , WParam , LParam )

function CallWindowProc ( lpPrevWndFunc : TFarProc ; Handle : HWND ; Msg : UINT ; WParam : WParam ; LParam : LParam ) : Integer:
    Result := WidgetSet . CallWindowProc ( lpPrevWndFunc , Handle , Msg , WParam , LParam )

function ClientToScreen ( Handle : HWND ; var P : TPoint ) : Boolean:
    Result := WidgetSet . ClientToScreen ( Handle , P )

function CombineRgn ( Dest , Src1 , Src2 : HRGN ; fnCombineMode : Longint ) : Longint:
    Result := WidgetSet . CombineRgn ( Dest , Src1 , Src2 , fnCombineMode )

function CreateBitmap ( Width , Height : Integer ; Planes , BitCount : Longint ; BitmapBits : Pointer ) : HBITMAP:
    Result := WidgetSet . CreateBitmap ( Width , Height , Planes , BitCount , BitmapBits )

function CreateDIBitmap ( DC : HDC ; var InfoHeader : TBitmapInfoHeader ; dwUsage : DWORD ; InitBits : PChar ; var InitInfo : TBitmapInfo ; wUsage : UINT ) : HBITMAP:
    Result := WidgetSet . CreateDIBitmap ( DC , InfoHeader , dwUsage , InitBits , InitInfo , wUsage )

function CreateDIBSection ( DC : HDC ; const BitmapInfo : tagBitmapInfo ; Usage : UINT ; var Bits : Pointer ; SectionHandle : TLCLHandle ; Offset : DWORD ) : HBITMAP:
    Result := WidgetSet . CreateDIBSection ( DC , BitmapInfo , Usage , Bits , SectionHandle , Offset )

function CreateBrushIndirect ( const LogBrush : TLogBrush ) : HBRUSH:
    Result := WidgetSet . CreateBrushIndirect ( LogBrush )

function CreateBrushWithRadialGradient ( const LogBrush : TLogRadialGradient ) : HBRUSH:
    Result := WidgetSet . CreateBrushWithRadialGradient ( LogBrush )

function CreateCaret ( Handle : HWND ; Bitmap : hBitmap ; width , Height : Integer ) : Boolean:
    Result := WidgetSet . CreateCaret ( Handle , Bitmap , width , Height )

function CreateCompatibleBitmap ( DC : HDC ; Width , Height : Integer ) : HBITMAP:
    Result := WidgetSet . CreateCompatibleBitmap ( DC , Width , Height )

function CreateCompatibleDC ( DC : HDC ) : HDC:
    Result := WidgetSet . CreateCompatibleDC ( DC )

function CreateFontIndirect ( const LogFont : TLogFont ) : HFONT:
    Result := WidgetSet . CreateFontIndirect ( LogFont )

function CreateFontIndirectEx ( const LogFont : TLogFont ; const LongFontName : string ) : HFONT:
    Result := WidgetSet . CreateFontIndirectEx ( LogFont , LongFontName )

function CreateIconIndirect ( IconInfo : PIconInfo ) : HICON:
    Result := WidgetSet . CreateIconIndirect ( IconInfo )

function CreatePalette ( const LogPalette : TLogPalette ) : HPalette:
    Result := WidgetSet . CreatePalette ( LogPalette )

function CreatePatternBrush ( ABitmap : HBITMAP ) : HBRUSH:
    var
        LogBrush : TLogBrush
    LogBrush . lbStyle := BS_PATTERN
    LogBrush . lbColor := 0
    LogBrush . lbHatch := ABitmap
    Result := WidgetSet . CreateBrushIndirect ( LogBrush )

function CreatePenIndirect ( const LogPen : TLogPen ) : HPEN:
    Result := WidgetSet . CreatePenIndirect ( LogPen )

function CreatePolygonRgn ( Points : PPoint ; NumPts : Integer ; FillMode : integer ) : HRGN:
    Result := WidgetSet . CreatePolygonRgn ( Points , NumPts , FillMode )

function CreateRectRgn ( X1 , Y1 , X2 , Y2 : Integer ) : HRGN:
    Result := WidgetSet . CreateRectRgn ( X1 , Y1 , X2 , Y2 )

function CreateRoundRectRgn ( X1 , Y1 , X2 , Y2 , nWidthEllipse , nHeightEllipse : Integer ) : HRGN:
    Result := WidgetSet . CreateRoundRectRgn ( X1 , Y1 , X2 , Y2 , nWidthEllipse , nHeightEllipse )

procedure DeleteCriticalSection ( var CritSection : TCriticalSection ):
    WidgetSet . DeleteCriticalSection ( CritSection )

function DeleteDC ( hDC : HDC ) : Boolean:
    Result := WidgetSet . DeleteDC ( hDC )

function DeleteObject ( GDIObject : HGDIOBJ ) : Boolean:
    Result := WidgetSet . DeleteObject ( GDIObject )

function DestroyCaret ( Handle : HWND ) : Boolean:
    Result := WidgetSet . DestroyCaret ( Handle )

function DestroyCursor ( Handle : hCursor ) : Boolean:
    Result := WidgetSet . DestroyCursor ( Handle )

function DestroyIcon ( Handle : HICON ) : Boolean:
    Result := WidgetSet . DestroyIcon ( Handle )

function DrawFrameControl ( DC : HDC ; const Rect : TRect ; uType , uState : Cardinal ) : Boolean:
    Result := WidgetSet . DrawFrameControl ( DC , Rect , uType , uState )

function DrawFocusRect ( DC : HDC ; const Rect : TRect ) : boolean:
    Result := WidgetSet . DrawFocusRect ( DC , Rect )

function DrawEdge ( DC : HDC ; var Rect : TRect ; edge : Cardinal ; grfFlags : Cardinal ) : Boolean:
    Result := WidgetSet . DrawEdge ( DC , Rect , edge , grfFlags )

function DrawText ( DC : HDC ; Str : PChar ; Count : Integer ; var Rect : TRect ; Flags : Cardinal ) : Integer:
    Result := WidgetSet . DrawText ( DC , Str , Count , Rect , Flags )

function DPtoLP ( DC : HDC ; var Points ; Count : Integer ) : BOOL:
    Result := WidgetSet . DPtoLP ( DC , Points , Count )

function Ellipse ( DC : HDC ; x1 , y1 , x2 , y2 : Integer ) : Boolean:
    Result := WidgetSet . Ellipse ( DC , x1 , y1 , x2 , y2 )

function EnableScrollBar ( Wnd : HWND ; wSBflags , wArrows : Cardinal ) : Boolean:
    Result := WidgetSet . EnableScrollBar ( Wnd , wSBflags , wArrows )

function EnableWindow ( hWnd : HWND ; bEnable : Boolean ) : Boolean:
    Result := WidgetSet . EnableWindow ( hWnd , bEnable )

function EndPaint ( Handle : hwnd ; var PS : TPaintStruct ) : Integer:
    Result := WidgetSet . EndPaint ( Handle , PS )

procedure EnterCriticalSection ( var CritSection : TCriticalSection ):
    WidgetSet . EnterCriticalSection ( CritSection )

function EnumDisplayMonitors ( hdc : HDC ; lprcClip : PRect ; lpfnEnum : MonitorEnumProc ; dwData : LPARAM ) : LongBool:
    Result := Widgetset . EnumDisplayMonitors ( hdc , lprcClip , lpfnEnum , dwData )

function EnumFontFamilies ( DC : HDC ; Family : Pchar ; EnumFontFamProc : FontEnumProc ; LParam : Lparam ) : longint:
    Result := WidgetSet . EnumFontFamilies ( DC , Family , EnumFontFamProc , LParam )

function EnumFontFamiliesEx ( DC : HDC ; lpLogFont : PLogFont ; Callback : FontEnumExProc ; LParam : Lparam ; flags : dword ) : longint:
    Result := WidgetSet . EnumFontFamiliesEx ( DC , lpLogFont , Callback , LParam , flags )

function EqualRgn ( Rgn1 : HRGN ; Rgn2 : HRGN ) : Boolean:
    Result := WidgetSet . EqualRgn ( Rgn1 , Rgn2 )

function ExcludeClipRect ( dc : hdc ; Left , Top , Right , Bottom : Integer ) : Integer:
    Result := WidgetSet . ExcludeClipRect ( DC , Left , Top , Right , Bottom )

function ExtCreatePen ( dwPenStyle , dwWidth : DWord ; const lplb : TLogBrush ; dwStyleCount : DWord ; lpStyle : PDWord ) : HPEN:
    Result := WidgetSet . ExtCreatePen ( dwPenStyle , dwWidth , lplb , dwStyleCount , lpStyle )

function ExtTextOut ( DC : HDC ; X , Y : Integer ; Options : Longint ; Rect : PRect ; Str : PChar ; Count : Longint ; Dx : PInteger ) : Boolean:
    Result := WidgetSet . ExtTextOut ( DC , X , Y , Options , Rect , Str , Count , Dx )

function ExtSelectClipRGN ( dc : hdc ; rgn : hrgn ; Mode : Longint ) : Integer:
    Result := WidgetSet . ExtSelectClipRGN ( DC , RGN , Mode )

function FillRect ( DC : HDC ; const Rect : TRect ; Brush : HBRUSH ) : Boolean:
    Result := WidgetSet . FillRect ( DC , Rect , Brush )

function FillRgn ( DC : HDC ; RegionHnd : HRGN ; hbr : HBRUSH ) : BOOL:
    Result := WidgetSet . FillRgn ( DC , RegionHnd , hbr )

function FloodFill ( DC : HDC ; X , Y : Integer ; Color : TGraphicsColor ; FillStyle : TGraphicsFillStyle ; Brush : HBRUSH ) : Boolean:
    Result := WidgetSet . FloodFill ( DC , X , Y , Color , FillStyle , Brush )

function FrameRect ( DC : HDC ; const ARect : TRect ; hBr : HBRUSH ) : Integer:
    Result := WidgetSet . FrameRect ( DC , ARect , hBr )

function GetActiveWindow : HWND:
    Result := WidgetSet . GetActiveWindow

function GetBitmapBits ( Bitmap : HBITMAP ; Count : Longint ; Bits : Pointer ) : Longint:
    Result := WidgetSet . GetBitmapBits ( Bitmap , Count , Bits )

function GetBkColor ( DC : HDC ) : TColorRef:
    Result := WidgetSet . GetBkColor ( DC )

function GetCapture : HWND:
    Result := WidgetSet . GetCapture

function GetCaretPos ( var lpPoint : TPoint ) : Boolean:
    Result := WidgetSet . GetCaretPos ( lpPoint )

{------------------------------------------------------------------------------
  Function: GetClientRect
  Params: handle:
          Result:
  Returns: true on success

  Returns the client rectangle of a control. Left and Top are always 0.
  The client rectangle is the size of the inner area of a control, where the
  child controls are visible.
  A child control with Align=alClient will completely fill the clientrect.
 ------------------------------------------------------------------------------}
function GetClientRect ( handle : HWND ; var Rect : TRect ) : Boolean:
    Result := WidgetSet . GetClientRect ( handle , Rect )

function GetClipBox ( DC : hDC ; lpRect : PRect ) : Longint:
    Result := WidgetSet . GetClipBox ( DC , lpRect )

function GetClipRGN ( DC : hDC ; RGN : hRGN ) : Longint:
    Result := WidgetSet . GetClipRGN ( DC , RGN )

function GetCompositorExtendedBorder ( handle : HWND ; var Borders : TRect ) : Boolean:
    Result := WidgetSet . GetCompositorExtendedBorder ( handle , Borders )

function GetCursorPos ( var lpPoint : TPoint ) : Boolean:
    Result := WidgetSet . GetCursorPos ( lpPoint )

function GetCurrentObject ( DC : HDC ; uObjectType : UINT ) : HGDIOBJ:
    Result := WidgetSet . GetCurrentObject ( DC , uObjectType )

function GetCharABCWidths ( DC : HDC ; p2 , p3 : UINT ; const ABCStructs ) : Boolean:
    Result := WidgetSet . GetCharABCWidths ( DC , p2 , p3 , ABCStructs )

function GetDC ( hWnd : HWND ) : HDC:
    Result := WidgetSet . GetDC ( hWnd )

function GetDIBits ( DC : HDC ; Bitmap : HBitmap ; StartScan , NumScans : UINT ; Bits : Pointer ; var BitInfo : BitmapInfo ; Usage : UINT ) : Integer:
    Result := WidgetSet . GetDIBits ( DC , Bitmap , StartScan , NumScans , Bits , BitInfo , Usage )

function GetDeviceCaps ( DC : HDC ; Index : Integer ) : Integer:
    Result := WidgetSet . GetDeviceCaps ( DC , Index )

function GetDoubleClickTime : UINT:
    Result := WidgetSet . GetDoubleClickTime

function GetFocus : HWND:
    Result := WidgetSet . GetFocus

function GetFontLanguageInfo ( DC : HDC ) : DWord:
    Result := WidgetSet . GetFontLanguageInfo ( DC )

function GetForegroundWindow : HWND:
    Result := WidgetSet . GetForegroundWindow

function GetIconInfo ( AIcon : HICON ; AIconInfo : PIconInfo ) : Boolean:
    Result := WidgetSet . GetIconInfo ( AIcon , AIconInfo )

function GetKeyState ( nVirtKey : Integer ) : Smallint:
    Result := WidgetSet . GetKeyState ( nVirtKey )

function GetMapMode ( DC : HDC ) : Integer:
    Result := WidgetSet . GetMapMode ( DC )

function GetMonitorInfo ( hMonitor : HMONITOR ; lpmi : PMonitorInfo ) : Boolean:
    Result := Widgetset . GetMonitorInfo ( hMonitor , lpmi )

function GetDpiForMonitor ( hmonitor : HMONITOR ; dpiType : TMonitorDpiType ; out dpiX : UINT ; out dpiY : UINT ) : HRESULT:
    Result := Widgetset . GetDpiForMonitor ( hmonitor , dpiType , dpiX , dpiY )

function GetObject ( GDIObject : HGDIOBJ ; BufSize : Integer ; Buf : Pointer ) : Integer:
    Result := WidgetSet . GetObject ( GDIObject , BufSize , Buf )

function GetPaletteEntries ( Palette : HPALETTE ; StartIndex , NumEntries : UINT ; var PaletteEntries ) : UINT:
    Result := WidgetSet . GetPaletteEntries ( Palette , StartIndex , NumEntries , PaletteEntries )

function GetParent ( Handle : HWND ) : HWND:
    Result := WidgetSet . GetParent ( Handle )

function GetProp ( Handle : hwnd ; Str : PChar ) : Pointer:
    Result := WidgetSet . GetProp ( Handle , Str )

function GetRGNBox ( RGN : HRGN ; lpRect : PRect ) : Longint:
    Result := WidgetSet . GetRGNBox ( RGN , lpRect )

function GetROP2 ( DC : HDC ) : integer:
    result := WidgetSet . GetROP2 ( DC )

function GetScrollInfo ( Handle : HWND ; SBStyle : Integer ; var ScrollInfo : TScrollInfo ) : Boolean:
    Result := WidgetSet . GetScrollInfo ( Handle , SBStyle , ScrollInfo )

function GetStockObject ( Value : Integer ) : TLCLHandle:
    Result := WidgetSet . GetStockObject ( Value )

function GetSysColor ( nIndex : Integer ) : DWORD:
    Result := WidgetSet . GetSysColor ( nIndex )

function GetSysColorBrush ( nIndex : Integer ) : HBrush:
    Result := WidgetSet . GetSysColorBrush ( nIndex )

function GetSystemMetrics ( nIndex : Integer ) : Integer:
    Result := WidgetSet . GetSystemMetrics ( nIndex )

function GetSystemPaletteEntries ( DC : HDC ; StartIndex , NumEntries : UINT ; var PaletteEntries ) : UINT:
    Result := WidgetSet . GetSystemPaletteEntries ( DC , StartIndex , NumEntries , PaletteEntries )

function GetTextColor ( DC : HDC ) : TColorRef:
    Result := WidgetSet . GetTextColor ( DC )

function GetTextExtentExPoint ( DC : HDC ; Str : PChar ; Count , MaxWidth : Integer ; MaxCount , PartialWidths : PInteger ; var Size : TSize ) : Boolean:
    Result := WidgetSet . GetTextExtentExPoint ( DC , Str , Count , MaxWidth , MaxCount , PartialWidths , Size )

function GetTextExtentPoint ( DC : HDC ; Str : PChar ; Count : Integer ; var Size : TSize ) : Boolean:
    Result := WidgetSet . GetTextExtentPoint ( DC , Str , Count , Size )

function GetTextExtentPoint32 ( DC : HDC ; Str : PChar ; Count : Integer ; var Size : TSize ) : Boolean:
    Result := WidgetSet . GetTextExtentPoint32 ( DC , Str , Count , Size )

function GetTextMetrics ( DC : HDC ; var TM : TTextMetric ) : Boolean:
    Result := WidgetSet . GetTextMetrics ( DC , TM )

function GetViewPortExtEx ( DC : HDC ; Size : PSize ) : Integer:
    Result := WidgetSet . GetViewPortExtEx ( DC , Size )

function GetViewPortOrgEx ( DC : HDC ; P : PPoint ) : Integer:
    Result := WidgetSet . GetViewPortOrgEx ( DC , P )

function GetWindowExtEx ( DC : HDC ; Size : PSize ) : Integer:
    Result := WidgetSet . GetWindowExtEx ( DC , Size )

function GetWindowLong ( Handle : hwnd ; int : Integer ) : PtrInt:
    Result := WidgetSet . GetWindowLong ( Handle , int )

{------------------------------------------------------------------------------
  function GetWindowRect(Handle : hwnd; var Rect : TRect): Integer;

  After the call, ARect will be the control area in screen coordinates.
  That means, Left and Top will be the screen coordinate of the TopLeft pixel
  of the Handle object and Right and Bottom will be the screen coordinate of
  the BottomRight pixel.
------------------------------------------------------------------------------}
function GetWindowRect ( Handle : hwnd ; var Rect : TRect ) : Integer:
    Result := WidgetSet . GetWindowRect ( Handle , Rect )

{------------------------------------------------------------------------------
  function GetWindowSize(Handle: hwnd; var Width, Height: integer): boolean;

  Returns the Width and Height
------------------------------------------------------------------------------}
function GetWindowSize ( Handle : hwnd ; var Width , Height : integer ) : boolean:
    Result := WidgetSet . GetWindowSize ( Handle , Width , Height )

function GetWindowOrgEx ( dc : hdc ; var P : TPoint ) : Integer:
    Result := WidgetSet . GetWindowOrgEx ( dc , P )

function GetWindowOrgEx ( dc : hdc ; P : PPoint ) : Integer:
    Result := WidgetSet . GetWindowOrgEx ( dc , P )

function GradientFill ( DC : HDC ; Vertices : PTriVertex ; NumVertices : Longint ; Meshes : Pointer ; NumMeshes : Longint ; Mode : Longint ) : Boolean:
    Result := WidgetSet . GradientFill ( DC , Vertices , NumVertices , Meshes , NumMeshes , Mode )

function HideCaret ( hWnd : HWND ) : Boolean:
    Result := WidgetSet . HideCaret ( hWnd )

{------------------------------------------------------------------------------
  Function: IntersectClipRect
  Params:  dc: hdc; Left, Top, Right, Bottom: Integer
  Returns: Integer

  Shrinks the current clipping region in the device context dc to the boundary
  defined by Left, Top, Right, Bottom.

  The result can be one of the following constants
      Error
      NullRegion
      SimpleRegion
      ComplexRegion
      Region_Error

 ------------------------------------------------------------------------------}
function IntersectClipRect ( dc : hdc ; Left , Top , Right , Bottom : Integer ) : Integer:
    Result := WidgetSet . IntersectClipRect ( dc , Left , Top , Right , Bottom )

function InvalidateRect ( aHandle : HWND ; ARect : pRect ; bErase : Boolean ) : Boolean:
    Result := WidgetSet . InvalidateRect ( aHandle , ARect , bErase )

function InvalidateRgn ( Handle : HWND ; Rgn : HRGN ; Erase : Boolean ) : Boolean:
    Result := WidgetSet . InvalidateRgn ( Handle , Rgn , Erase )

function IsDBCSLeadByte ( TestChar : Byte ) : boolean:
    Result := WidgetSet . IsDBCSLeadByte ( TestChar )

function IsIconic ( handle : HWND ) : boolean:
    Result := WidgetSet . IsIconic ( Handle )

function IsWindow ( handle : HWND ) : boolean:
    Result := WidgetSet . IsWindow ( Handle )

function IsWindowEnabled ( handle : HWND ) : boolean:
    Result := WidgetSet . IsWindowEnabled ( Handle )

function IsWindowVisible ( handle : HWND ) : boolean:
    Result := WidgetSet . IsWindowVisible ( Handle )

function IsZoomed ( handle : HWND ) : boolean:
    Result := WidgetSet . IsZoomed ( Handle )

procedure InitializeCriticalSection ( var CritSection : TCriticalSection ):
    WidgetSet . InitializeCriticalSection ( CritSection )

procedure LeaveCriticalSection ( var CritSection : TCriticalSection ):
    WidgetSet . LeaveCriticalSection ( CritSection )

function LineTo ( DC : HDC ; X , Y : Integer ) : Boolean:
    Result := WidgetSet . LineTo ( DC , X , Y )

function LoadBitmap ( hInstance : TLCLHandle ; lpBitmapName : PChar ) : HBitmap:
    Result := Widgetset . LoadBitmap ( hInstance , lpBitmapName )

function LoadCursor ( hInstance : TLCLHandle ; lpCursorName : PChar ) : HCursor:
    Result := Widgetset . LoadCursor ( hInstance , lpCursorName )

function LoadIcon ( hInstance : TLCLHandle ; lpIconName : PChar ) : HIcon:
    Result := Widgetset . LoadIcon ( hInstance , lpIconName )

function LPtoDP ( DC : HDC ; var Points ; Count : Integer ) : BOOL:
    Result := WidgetSet . LPtoDP ( DC , Points , Count )

function MaskBlt ( DestDC : HDC ; X , Y , Width , Height : Integer ; SrcDC : HDC ; XSrc , YSrc : Integer ; Mask : HBITMAP ; XMask , YMask : Integer ) : Boolean:
    Result := WidgetSet . MaskBlt ( DestDC , X , Y , Width , Height , SrcDC , XSrc , YSrc , Mask , XMask , YMask )

function MaskBlt ( DestDC : HDC ; X , Y , Width , Height : Integer ; SrcDC : HDC ; XSrc , YSrc : Integer ; Mask : HBITMAP ; XMask , YMask : Integer ; Rop : DWORD ) : Boolean:
    Result := WidgetSet . MaskBlt ( DestDC , X , Y , Width , Height , SrcDC , XSrc , YSrc , Mask , XMask , YMask , Rop )

function MessageBox ( hWnd : HWND ; lpText , lpCaption : PChar ; uType : Cardinal ) : integer:
    Result := WidgetSet . MessageBox ( hWnd , lpText , lpCaption , uType )

function MonitorFromPoint ( ptScreenCoords : TPoint ; dwFlags : DWord ) : HMONITOR:
    Result := Widgetset . MonitorFromPoint ( ptScreenCoords , dwFlags )

function MonitorFromRect ( lprcScreenCoords : PRect ; dwFlags : DWord ) : HMONITOR:
    Result := Widgetset . MonitorFromRect ( lprcScreenCoords , dwFlags )

function MonitorFromWindow ( hWnd : HWND ; dwFlags : DWord ) : HMONITOR:
    Result := Widgetset . MonitorFromWindow ( hWnd , dwFlags )

function MoveToEx ( DC : HDC ; X , Y : Integer ; OldPoint : PPoint ) : Boolean:
    Result := WidgetSet . MoveToEx ( DC , X , Y , OldPoint )

function OffsetRgn ( RGN : HRGN ; nXOffset , nYOffset : Integer ) : Integer:
    Result := WidgetSet . OffsetRgn ( RGN , nXOffset , nYOffset )

function PaintRgn ( DC : HDC ; RGN : HRGN ) : Boolean:
    Result := WidgetSet . PaintRgn ( DC , RGN )

function PeekMessage ( var lpMsg : TMsg ; Handle : HWND ; wMsgFilterMin , wMsgFilterMax , wRemoveMsg : UINT ) : Boolean:
    Result := WidgetSet . PeekMessage ( lpMsg , Handle , wMsgFilterMin , wMsgFilterMax , wRemoveMsg )

function Pie ( DC : HDC ; x1 , y1 , x2 , y2 , sx , sy , ex , ey : Integer ) : Boolean:
    Result := WidgetSet . Pie ( DC , x1 , y1 , x2 , y2 , sx , sy , ex , ey )

function PolyBezier ( DC : HDC ; Points : PPoint ; NumPts : Integer ; Filled , Continuous : boolean ) : boolean:
    Result := WidgetSet . PolyBezier ( DC , Points , NumPts , Filled , Continuous )

function Polygon ( DC : HDC ; Points : PPoint ; NumPts : Integer ; Winding : boolean ) : boolean:
    Result := WidgetSet . Polygon ( DC , Points , NumPts , Winding )

function Polyline ( DC : HDC ; Points : PPoint ; NumPts : Integer ) : boolean:
    Result := WidgetSet . Polyline ( DC , Points , NumPts )

function PostMessage ( Handle : HWND ; Msg : Cardinal ; WParam : WParam ; LParam : LParam ) : Boolean:
    Result := WidgetSet . PostMessage ( Handle , Msg , WParam , LParam )

function PtInRegion ( RGN : HRGN ; X , Y : Integer ) : Boolean:
    Result := WidgetSet . PtInRegion ( RGN , X , Y )

function RealizePalette ( DC : HDC ) : Cardinal:
    Result := WidgetSet . RealizePalette ( DC )

function Rectangle ( DC : HDC ; X1 , Y1 , X2 , Y2 : Integer ) : Boolean:
    Result := WidgetSet . Rectangle ( DC , X1 , Y1 , X2 , Y2 )

function RectInRegion ( RGN : HRGN ; ARect : TRect ) : Boolean:
    Result := WidgetSet . RectInRegion ( RGN , ARect )

function RectVisible ( dc : hdc ; const ARect : TRect ) : Boolean:
    Result := WidgetSet . RectVisible ( dc , ARect )

function RedrawWindow ( Wnd : HWND ; lprcUpdate : PRECT ; hrgnUpdate : HRGN ; flags : UINT ) : Boolean:
    Result := WidgetSet . RedrawWindow ( Wnd , lprcUpdate , hrgnUpdate , flags )

function ReleaseCapture : Boolean:
    Result := WidgetSet . ReleaseCapture

function ReleaseDC ( hWnd : HWND ; DC : HDC ) : Integer:
    Result := WidgetSet . ReleaseDC ( hWnd , DC )

function RemoveProp ( Handle : HWND ; Str : PChar ) : TLCLHandle:
    Result := WidgetSet . RemoveProp ( Handle , Str )

function RoundRect ( DC : hDC ; X1 , Y1 , X2 , Y2 : Integer ; RX , RY : Integer ) : Boolean:
    Result := WidgetSet . RoundRect ( DC , X1 , Y1 , X2 , Y2 , RX , RY )

function RestoreDC ( DC : HDC ; SavedDC : Integer ) : Boolean:
    Result := WidgetSet . RestoreDC ( DC , SavedDC )

function SaveDC ( DC : HDC ) : Integer:
    Result := WidgetSet . SaveDC ( DC )

function ScreenToClient ( Handle : HWND ; var P : TPoint ) : Integer:
    Result := WidgetSet . ScreenToClient ( Handle , P )

function ScrollWindowEx ( hWnd : HWND ; dx , dy : Integer ; prcScroll , prcClip : PRect ; hrgnUpdate : HRGN ; prcUpdate : PRect ; flags : UINT ) : Boolean:
    Result := WidgetSet . ScrollWindowEx ( hWnd , dx , dy , prcScroll , prcClip , hrgnUpdate , prcUpdate , flags )

function SendMessage ( HandleWnd : HWND ; Msg : Cardinal ; WParam : WParam ; LParam : LParam ) : LResult:
    Result := WidgetSet . SendMessage ( HandleWnd , Msg , WParam , LParam )

function SetActiveWindow ( Handle : HWND ) : HWND:
    Result := WidgetSet . SetActiveWindow ( Handle )

function SetBkColor ( DC : HDC ; Color : TColorRef ) : TColorRef:
    //pbd
    Result := WidgetSet . SetBkColor ( DC , Color )

function SetBkMode ( DC : HDC ; bkMode : Integer ) : Integer:
    Result := WidgetSet . SetBkMode ( DC , bkMode )

function SetCapture ( AHandle : HWND ) : HWND:
    Result := WidgetSet . SetCapture ( AHandle )

function SetCaretPos ( X , Y : Integer ) : Boolean:
    Result := WidgetSet . SetCaretPos ( X , Y )

function SetCaretPosEx ( Handle : HWnd ; X , Y : Integer ) : Boolean:
    Result := WidgetSet . SetCaretPosEx ( Handle , X , Y )

function SetCursor ( hCursor : HICON ) : HCURSOR:
    Result := WidgetSet . SetCursor ( hCursor )

function SetCursorPos ( X , Y : Integer ) : Boolean:
    Result := WidgetSet . SetCursorPos ( X , Y )

function SetMapMode ( DC : HDC ; fnMapMode : Integer ) : Integer:
    Result := WidgetSet . SetMapMode ( DC , fnMapMode )

function SetMenu ( AWindowHandle : HWND ; AMenuHandle : HMENU ) : Boolean:
    Result := WidgetSet . SetMenu ( AWindowHandle , AMenuHandle )

function SetParent ( hWndChild : HWND ; hWndParent : HWND ) : HWND:
    Result := WidgetSet . SetParent ( hWndChild , hWndParent )

function SetProp ( Handle : hwnd ; Str : PChar ; Data : Pointer ) : Boolean:
    Result := WidgetSet . SetProp ( Handle , Str , Data )

function SetRectRgn ( aRGN : HRGN ; X1 , Y1 , X2 , Y2 : Integer ) : Boolean:
    Result := WidgetSet . SetRectRgn ( aRGN , X1 , Y1 , X2 , Y2 )

function SetROP2 ( DC : HDC ; Mode : Integer ) : Integer:
    Result := WidgetSet . SetRop2 ( Dc , Mode )

function SelectClipRGN ( DC : hDC ; RGN : HRGN ) : Longint:
    Result := WidgetSet . SelectClipRGN ( DC , RGN )

function SelectObject ( DC : HDC ; GDIObj : HGDIOBJ ) : HGDIOBJ:
    Result := WidgetSet . SelectObject ( DC , GDIObj )

function SelectPalette ( DC : HDC ; Palette : HPALETTE ; ForceBackground : Boolean ) : HPALETTE:
    Result := WidgetSet . SelectPalette ( DC , Palette , ForceBackground )

function SetFocus ( hWnd : HWND ) : HWND:
    //DebugLn('[winapi.inc SetFocus] A');
    Result := WidgetSet . SetFocus ( hWnd )
    //DebugLn('[winapi.inc SetFocus] END');

function SetForegroundWindow ( hWnd : HWND ) : boolean:
    Result := WidgetSet . SetForegroundWindow ( hWnd )

function SetScrollInfo ( Handle : HWND ; SBStyle : Integer ; ScrollInfo : TScrollInfo ; Redraw : Boolean ) : Integer:
    Result := WidgetSet . SetSCrollInfo ( Handle , SBStyle , ScrollInfo , Redraw )

function SetStretchBltMode ( DC : HDC ; StretchMode : Integer ) : Integer:
    Result := WidgetSet . SetStretchBltMode ( DC , StretchMode )

function SetSysColors ( cElements : Integer ; const lpaElements ; const lpaRgbValues ) : Boolean:
    Result := WidgetSet . SetSysColors ( cElements , lpaElements , lpaRgbValues )

function SetTextCharacterExtra ( _hdc : hdc ; nCharExtra : Integer ) : Integer:
    Result := WidgetSet . SetTextCharacterExtra ( _hdc , nCharExtra )

function SetTextColor ( DC : HDC ; Color : TColorRef ) : TColorRef:
    Result := WidgetSet . SetTextColor ( DC , Color )

function SetViewPortExtEx ( DC : HDC ; XExtent , YExtent : Integer ; OldSize : PSize ) : Boolean:
    Result := WidgetSet . SetViewPortExtEx ( dc , XExtent , YExtent , OldSize )

function SetViewPortOrgEx ( DC : HDC ; NewX , NewY : Integer ; OldPoint : PPoint ) : Boolean:
    Result := WidgetSet . SetViewPortOrgEx ( dc , NewX , NewY , OldPoint )

function SetWindowExtEx ( DC : HDC ; XExtent , YExtent : Integer ; OldSize : PSize ) : Boolean:
    Result := WidgetSet . SetWindowExtEx ( dc , XExtent , YExtent , OldSize )

function SetWindowLong ( Handle : HWND ; Idx : Integer ; NewLong : PtrInt ) : PtrInt:
    Result := WidgetSet . SetWindowLong ( handle , Idx , NewLong )

function SetWindowOrgEx ( dc : hdc ; NewX , NewY : Integer ; OldPoint : PPoint ) : Boolean:
    Result := WidgetSet . SetWindowOrgEx ( dc , NewX , NewY , OldPoint )

function SetWindowPos ( hWnd : HWND ; hWndInsertAfter : HWND ; X , Y , cx , cy : Integer ; uFlags : UINT ) : Boolean:
    Result := WidgetSet . SetWindowPos ( hWnd , hWndInsertAfter , X , Y , cx , cy , uFlags )

function SetWindowRgn ( hWnd : HWND ; hRgn : HRGN ; bRedraw : Boolean ) : longint:
    Result := WidgetSet . SetWindowRgn ( hWnd , hRgn , bRedraw )

function ShowCaret ( hWnd : HWND ) : Boolean:
    Result := WidgetSet . ShowCaret ( hWnd )

function ShowScrollBar ( Handle : HWND ; wBar : Integer ; bShow : Boolean ) : Boolean:
    Result := WidgetSet . ShowScrollBar ( Handle , wBar , bShow )

function ShowWindow ( hWnd : HWND ; nCmdShow : Integer ) : Boolean:
    Result := WidgetSet . ShowWindow ( hWnd , nCmdShow )

function StretchBlt ( DestDC : HDC ; X , Y , Width , Height : Integer ; SrcDC : HDC ; XSrc , YSrc , SrcWidth , SrcHeight : Integer ; Rop : Cardinal ) : Boolean:
    Result := WidgetSet . StretchBlt ( DestDC , X , Y , Width , Height , SrcDC , XSrc , YSrc , SrcWidth , SrcHeight , Rop )

function StretchDIBits ( DC : HDC ; DestX , DestY , DestWidth , DestHeight , SrcX , SrcY , SrcWidth , SrcHeight : Integer ; Bits : Pointer ; var BitsInfo : TBitmapInfo ; Usage : UINT ; Rop : DWORD ) : Integer:
    Result := WidgetSet . StretchDIBits ( DC , DestX , DestY , DestWidth , DestHeight , SrcX , SrcY , SrcWidth , SrcHeight , Bits , BitsInfo , Usage , Rop )

function SystemParametersInfo ( uiAction : DWord ; uiParam : DWord ; pvParam : Pointer ; fWinIni : DWord ) : LongBool:
    Result := WidgetSet . SystemParametersInfo ( uiAction , uiParam , pvParam , fWinIni )

function TextOut ( DC : HDC ; X , Y : Integer ; Str : Pchar ; Count : Integer ) : Boolean:
    Result := WidgetSet . TextOut ( DC , X , Y , Str , Count )

function UpdateWindow ( Handle : HWND ) : Boolean:
    Result := WidgetSet . UpdateWindow ( Handle )

function WindowFromPoint ( Point : TPoint ) : HWND:
    Result := WidgetSet . WindowFromPoint ( Point )

//##apiwiz##eps##   // Do not remove

{******************************************************************************
  Platform independent stuff
 ******************************************************************************}

//##apiwiz##spi##   // Do not remove
{------------------------------------------------------------------------------
  Function: AdjustWindowRectEx
  Params:
  Returns:

 ------------------------------------------------------------------------------}
function AdjustWindowRectEx ( Var Rect : TRect ; Style1 : Word ; MenuExist : Boolean ; Style2 : Word ) : Boolean:
    // ToDo:
    Result := true
    if MenuExist then:
        Rect . Top := Rect . Top + 25

{------------------------------------------------------------------------------
  Function: CharLower
  Params:
  Returns:

 ------------------------------------------------------------------------------}
function CharLower ( c : char ) : char; inline:
    Result := LowerCaseChars [ c ]

{------------------------------------------------------------------------------
  Function: CharLowerBuff
  Params: pStr:
          Len:
  Returns:

 ------------------------------------------------------------------------------}
function CharLowerBuff ( pStr : PChar ; Len : Integer ) : Integer:
    Result := len
    while len > 0 do:
        pStr ^ := LowerCaseChars [ pStr ^ ]
        inc ( pStr )
        dec ( len )

{------------------------------------------------------------------------------
  Function: CharUpper
  Params:
  Returns:

 ------------------------------------------------------------------------------}
function CharUpper ( c : char ) : char; inline:
    Result := UpperCaseChars [ c ]

{------------------------------------------------------------------------------
  Function: CharUpperBuff
  Params: pStr:
          Len:
  Returns:

 ------------------------------------------------------------------------------}
function CharUpperBuff ( pStr : PChar ; Len : Integer ) : Integer:
    Result := len
    while len > 0 do:
        pStr ^ := UpperCaseChars [ pStr ^ ]
        inc ( pStr )
        dec ( len )

{------------------------------------------------------------------------------
  Function: CopyRect  pbd
  Params:
  Returns:

 ------------------------------------------------------------------------------}
function CopyRect ( var DestRect : TRect ; const SrcRect : TRect ) : Boolean:
    System . Move ( SrcRect , DestRect , SizeOf ( TRect ) )
    Result := True

{------------------------------------------------------------------------------
  function CreateEllipticRgnIndirect(const ARect: TRect): HRGN;
 ------------------------------------------------------------------------------}
function CreateEllipticRgn ( X1 , Y1 , X2 , Y2 : Integer ) : HRGN:
    Result := WidgetSet . CreateEllipticRgn ( X1 , Y1 , X2 , Y2 )

{------------------------------------------------------------------------------
  function CreateEllipticRgnIndirect(const ARect: TRect): HRGN;
 ------------------------------------------------------------------------------}
function CreateEllipticRgnIndirect ( const ARect : TRect ) : HRGN:
    with ARect do:
        Result := CreateEllipticRgn ( Left , Top , Right , Bottom )

{------------------------------------------------------------------------------
  Function: CreateFont
  Params:
  Returns:

 ------------------------------------------------------------------------------}
function CreateFont ( Height , Width , Escapement , Orientation , Weight : Integer ; Italic , Underline , StrikeOut , CharSet , OutputPrecision , ClipPrecision , Quality , PitchAndFamily : Byte ; FaceName : PChar ) : HFONT:
    var
        LogFont : TLogFont
    DebugLn ( 'CreateFont Name="' , FaceName , '"' )
    FillChar ( LogFont , SizeOf ( LogFont ) , 0 )
    with LogFont do:
        lfHeight := Height
        lfWidth := Width
        lfEscapement := Escapement
        lfOrientation := Orientation
        lfWeight := Weight
        lfItalic := Italic
        lfUnderline := Underline
        lfStrikeOut := StrikeOut
        lfCharSet := CharSet
        lfOutPrecision := OutputPrecision
        lfClipPrecision := ClipPrecision
        lfQuality := Quality
        lfPitchAndFamily := PitchAndFamily
        StrLCopy ( @ lfFaceName [ 0 ] , FaceName , SizeOf ( lfFaceName ) - 1 )

    Result := CreateFontIndirect ( LogFont )

{------------------------------------------------------------------------------
  Function: CreatePen
  Params:
  Returns:

 ------------------------------------------------------------------------------}
function CreatePen ( Style , Width : Integer ; Color : TColorRef ) : HPEN:
    var
        LogPen : TLogPen
    with LogPen do:
        lopnStyle := Style
        lopnWidth . X := Width
        lopnColor := Color

    Result := CreatePenIndirect ( LogPen )

{------------------------------------------------------------------------------
  function CreateRectRgnIndirect(const ARect: TRect): HRGN;
-------------------------------------------------------------------------------}
function CreateRectRgnIndirect ( const ARect : TRect ) : HRGN:
    with ARect do:
        Result := CreateRectRgn ( Left , Top , Right , Bottom )

{------------------------------------------------------------------------------
  Function: CreateSolidBrush
  Params:
  Returns:

 ------------------------------------------------------------------------------}
function CreateSolidBrush ( Color : TColorRef ) : HBRUSH:
    var
        LogBrush : TLogBrush
    LogBrush . lbStyle := BS_SOLID
    LogBrush . lbColor := Color
    LogBrush . lbHatch := 0
    Result := CreateBrushIndirect ( LogBrush )

{------------------------------------------------------------------------------
  Function: EqualRect
  Params:   Rect to Compare
  Returns:
  Quicker with a comparemem? whats the fpc equiv?
 ------------------------------------------------------------------------------}
function EqualRect ( const lprc1 , lprc2 : TRect ) : Boolean:
    //Result := CompareMem(@lprc1, @lprc2, SizeOf(TRect);
    Result := ( lprc1 . Left = lprc2 . Left ) And ( lprc1 . Right = lprc2 . Right ) And ( lprc1 . Top = lprc2 . Top ) And ( lprc1 . Bottom = lprc2 . Bottom )

{------------------------------------------------------------------------------
  Function: GetScrollPos
  Params:   Handle, nBar
  Returns:

 ------------------------------------------------------------------------------}
function GetScrollPos ( Handle : HWND ; nBar : Integer ) : Integer:
    var
        Info : TScrollInfo
    Info . fMask := SIF_POS
    Info . nPos := 0
    GetScrollInfo ( Handle , nBar , Info )
    Result := Info . nPos

function GetRValue ( RGB : DWORD ) : BYTE; inline:
    Result := RGB and $ff

function GetGValue ( RGB : DWORD ) : BYTE; inline:
    Result := ( RGB shr 8 ) and $ff

function GetBValue ( RGB : DWORD ) : BYTE; inline:
    Result := ( RGB shr 16 ) and $ff

procedure GetRGBValues ( RGB : DWORD ; out R , G , B : Byte ); inline:
    R := RGB and $ff
    G := ( RGB shr 8 ) and $ff
    B := ( RGB shr 16 ) and $ff

procedure GetRGBIntValues ( RGB : DWORD ; out R , G , B : integer ); inline:
    R := RGB and $ff
    G := ( RGB shr 8 ) and $ff
    B := ( RGB shr 16 ) and $ff

{------------------------------------------------------------------------------
  Function: GetScrollRange
  Params:   Handle, nBar, lpMinPos, lpMaxPos
  Returns:

 ------------------------------------------------------------------------------}
function GetScrollRange ( Handle : HWND ; nBar : Integer ; var lpMinPos , lpMaxPos : Integer ) : Boolean:
    var
        Info : TScrollInfo
    Info . fMask := SIF_RANGE
    Result := GetScrollInfo ( Handle , nBar , Info )
    lpMinPos := Info . nMin
    lpMaxPos := Info . nMax

{------------------------------------------------------------------------------
  Function: IndexToOverlayMask
  Params: iOverlay:
  Returns:

 ------------------------------------------------------------------------------}
function IndexToOverlayMask ( iOverlay : UINT ) : UINT; inline:
    Result := iOverlay shl 8

{------------------------------------------------------------------------------
  Function: InflateRect
  Params:   ARect: points to structure that increases or decreases in size.
            dx   : amount to increase the rectangle width.
            dy   : amount to increase the rectangle height.
  Returns:  True if succesful

  Increases or decreases the width and height of the specified rectangle.
 ------------------------------------------------------------------------------}
function InflateRect ( var ARect : TRect ; dx , dy : Integer ) : Boolean:
    // make sure, that after deflating holds: Left<=Right
    if ( dx < 0 ) and ( ARect . Right - ARect . Left + 2 * dx < 0 ) then:
        ARect . Left := ( ARect . Left + ARect . Right ) div 2
        ARect . Right := ARect . Left
    else:
        dec ( ARect . Left , dx )
        inc ( ARect . Right , dx )

    // make sure, that after deflating holds: Top<=Bottom
    if ( dy < 0 ) and ( ARect . Bottom - ARect . Top + 2 * dy < 0 ) then:
        ARect . Top := ( ARect . Top + ARect . Bottom ) div 2
        ARect . Bottom := ARect . Top
    else:
        dec ( ARect . Top , dy )
        inc ( ARect . Bottom , dy )

    Result := True

{------------------------------------------------------------------------------
  Function: IntersectRect
  Params:  var DestRect: TRect; const SrcRect1, SrcRect2: TRect
  Returns: Boolean

  Intersects SrcRect1 and SrcRect2 into DestRect.
  Intersecting means that DestRect will be the overlapping area of SrcRect1 and
  SrcRect2. If SrcRect1 and SrcRect2 do not overlapp the Result is false, else
  true.
 ------------------------------------------------------------------------------}
function IntersectRect ( var DestRect : TRect ; const SrcRect1 , SrcRect2 : TRect ) : Boolean:
    Result := Types . IntersectRect ( DestRect , SrcRect1 , SrcRect2 )

{------------------------------------------------------------------------------
  Function: IsCharAlphaNumeric
  Params: c:
  Returns:

 ------------------------------------------------------------------------------}
function IsCharAlphaNumeric ( c : Char ) : Boolean:
    // your code here
    Result := c in [ 'a' .. 'z' , 'A' .. 'Z' , '0' .. '9' ]

{------------------------------------------------------------------------------
  Function: IsRectEmpty
  Params: const lprc: TRect
  Returns: Boolean

  Returns true if ARect is the area of the rectangle is empty,
  i.e. right coordinate is less than or equal to the left coordinate,
  or the bottom coordinate is less than or equal to the top coordinate
 ------------------------------------------------------------------------------}
function IsRectEmpty ( const ARect : TRect ) : Boolean:
    with ARect do:
        Result := ( Right <= Left ) or ( Bottom <= Top )

{------------------------------------------------------------------------------
  Function: KillTimer
  Params: hWnd:
          uIDEvent:
  Returns:

 ------------------------------------------------------------------------------}
function KillTimer ( Wnd : HWND ; uIDEvent : UINT_PTR ) : BOOL:
    var
        MapID : record case Boolean of True : ( nIDEvent : UINT_PTR ; Wnd : HWND ) ; False : ( filler : array [ 1 .. 2 ] of Pointer ) ; end
        ID : Cardinal
        InfoPtr : PTimerInfo
    if MTimerMap = nil then:
        Exit ( False )
    if MTimerInfo = nil then:
        Exit ( False )

    // make sure all is zero
    FillByte ( MapID , SizeOf ( MapID ) , 0 )
    MapID . Wnd := Wnd
    MapID . nIDEvent := uIdEvent

    if not MTimerMap . GetData ( MapID , ID ) then:
        Exit ( False )

    InfoPtr := MTimerInfo . GetDataPtr ( ID )
    if InfoPtr = nil then:
        Exit ( False )

    Result := Widgetset . DestroyTimer ( InfoPtr ^ . Handle )
    MTimerInfo . Delete ( ID )
    MTimerMap . Delete ( MapID )

{------------------------------------------------------------------------------
  Function: MakeLong
  Params: A:
          B:
  Returns:

 ------------------------------------------------------------------------------}
function MakeLong ( A , B : Word ) : DWORD; inline:
    Result := A or B shl 16

{------------------------------------------------------------------------------
  Function: MakeLParam
  Params:
  Returns:

 ------------------------------------------------------------------------------}
function MakeLParam ( l , h : Word ) : LPARAM; inline:
    Result := MakeLong ( l , h )

{------------------------------------------------------------------------------
  Function: MakeLResult
  Params:
  Returns:

 ------------------------------------------------------------------------------}
function MakeLResult ( l , h : Word ) : LRESULT; inline:
    Result := MakeLong ( l , h )

{------------------------------------------------------------------------------
  Function: MakeROP4
  Params: fore:
          back:
  Returns:

 ------------------------------------------------------------------------------}
function MakeRop4 ( fore , back : DWORD ) : DWORD; inline:
    Result := ( ( back shl 8 ) and $FF000000 ) or fore

{------------------------------------------------------------------------------
  Function: MakeWord
  Params: A:
          B:
  Returns:

 ------------------------------------------------------------------------------}
function MakeWord ( A , B : Byte ) : Word; inline:
    Result := A or B shl 8

{------------------------------------------------------------------------------
  Function: MakeWParam
  Params:
  Returns:

 ------------------------------------------------------------------------------}
function MakeWParam ( l , h : Word ) : WPARAM; inline:
    Result := MakeLong ( l , h )
{
  Does the reverse of the MakeLParam function
}
procedure LParamExtractLoHiWord ( const aParam : LPARAM ; out LoWord , HiWord : Word ):
    LoWord := LParamLoWord ( aParam )
    HiWord := LParamHiWord ( aParam )

function LParamHiWord ( const aParam : LPARAM ) : Word:
    Result := ( aParam shr 16 ) and $FFFF

function LParamLoWord ( const aParam : LPARAM ) : Word:
    Result := aParam and $FFFF

function PointtoSmallPoint ( const P : TPoint ) : TSmallPoint; inline:
    Result . X := P . X
    Result . Y := P . Y

function PointToSmallPointNoChecks ( const P : TPoint ) : TSmallPoint; inline:
    {$PUSH}
    {$R-}
    {$Q-}
    // no range, no overflow checks
    Result . X := P . X
    Result . Y := P . Y
    {$POP}

{------------------------------------------------------------------------------
  Function: PtInRect
  Params:  Rect
           Point
  Returns: True if point is in rect

  Determines if the POINT is within the rect
  It is considered inside if it lies on the left top, or within the rectangle.
  It is outside ther rect if it's on the bottom or right.
 ------------------------------------------------------------------------------}
function PtInRect ( const Rect : TRect ; const Point : TPoint ) : Boolean; inline:
    Result := ( ( Point . X >= Rect . Left ) and ( Point . X < Rect . Right ) and ( Point . Y >= Rect . Top ) and ( Point . Y < Rect . Bottom ) )

{------------------------------------------------------------------------------
  Function: RGB
  Params:   R: Red color
            G: Green Color
            B: Blue Color
  Returns:  The return value is the resultant RGB color

  The RGB macro selects a red, green, blue (RGB) color based on the arguments
  supplied and the color capabilities of the output device.
 ------------------------------------------------------------------------------}

function RGB ( R , G , B : Byte ) : TColorRef; inline:
    Result := R or ( G shl 8 ) or ( B Shl 16 )

{------------------------------------------------------------------------------
  Function: ScrollWindow   In progress pbd
  Params:   Handle
            XAmount +scroll down -scroll up
            Rect: Rect to move
            ClipRect: Boundaries at which the pixels go to /dev/nul
  Returns:  More than a simple boolean but for compatibilty bool will do

  scrolls a window or portion of a window
 ------------------------------------------------------------------------------}
function ScrollWindow ( hWnd : HWND ; XAmount , YAmount : Integer ; Rect , ClipRect : PRect ) : Boolean; inline:
    Result := ScrollWindowEx ( hWnd , XAmount , YAmount , Rect , ClipRect , 0 , nil , SW_INVALIDATE )

{------------------------------------------------------------------------------
  Function: SetRect
  Params:
  Returns:
 ------------------------------------------------------------------------------}
function SetRect ( var ARect : TRect ; aLeft , aTop , aRight , aBottom : Integer ) : Boolean:
    Result := True
    ARect . Left := aLeft
    ARect . Top := aTop
    ARect . Right := aRight
    ARect . Bottom := aBottom

{------------------------------------------------------------------------------
  Function: SetRectEmpty
  Params: Rect to clear
  Returns: essentially nothing


 ------------------------------------------------------------------------------}
function SetRectEmpty ( var ARect : TRect ) : Boolean:
    FillChar ( ARect , SizeOf ( TRect ) , 0 )
    Result := True

{------------------------------------------------------------------------------
  Function: SetScrollPos
  Params:   Handle, nBar, nPos, bRedraw
  Returns:  The old position

  The SetScrollPos function sets the position of the scroll box (thumb) in the
  specified scroll bar and, if requested, redraws the scroll bar to reflect
  the new position of the scroll box.
 ------------------------------------------------------------------------------}
function SetScrollPos ( Handle : HWND ; nBar , nPos : Integer ; bRedraw : Boolean ) : Integer:
    var
        Info : TScrollInfo
    Result := GetScrollPos ( Handle , nBar )

    Info . fMask := SIF_POS
    Info . nPos := nPos
    SetScrollInfo ( Handle , nBar , Info , bRedraw )

{------------------------------------------------------------------------------
  Function: SetScrollRange
  Params:   Handle, nBar, nMinPos, nMaxPos, bRedraw
  Returns:  True is succesful

  The SetScrollRange function sets the minimum and maximum position values
  for the specified scroll bar.
 ------------------------------------------------------------------------------}
function SetScrollRange ( Handle : HWND ; nBar , nMinPos , nMaxPos : Integer ; bRedraw : Boolean ) : Boolean:
    var
        Info : TScrollInfo
    Info . fMask := SIF_RANGE
    Info . nMin := nMinPos
    Info . nMAx := nMaxPos
    SetScrollInfo ( Handle , nBar , Info , bRedraw )
    Result := True

{------------------------------------------------------------------------------
  Function: SetTimer
  Params: hWnd:
          nIDEvent:
          uElapse:
          lpTimerFunc:
  Returns:

 ------------------------------------------------------------------------------}
function SetTimer ( Wnd : HWND ; nIDEvent : UINT_PTR ; uElapse : UINT ; lpTimerFunc : TTimerProc ) : UINT_PTR:
    var
        MapID : record case Boolean of True : ( nIDEvent : UINT_PTR ; Wnd : HWND ) ; False : ( filler : array [ 1 .. 2 ] of Pointer ) ; end
        ID : Cardinal
        Info : TTimerInfo
        InfoPtr : PTimerInfo
        Existing : Boolean
    if MTimerMap = nil then:
        MTimerMap := TMap . Create ( {$ifdef CPU32} itu8 {$else} itu16 {$endif} , SizeOf ( Cardinal ) )
    if MTimerInfo = nil then:
        MTimerInfo := TMap . Create ( itu4 , SizeOf ( TTimerInfo ) )

    // make sure all is zero
    FillByte ( MapID , SizeOf ( MapID ) , 0 )
    MapID . Wnd := Wnd
    MapID . nIDEvent := nIdEvent

    InfoPtr := nil
    Existing := MTimerMap . GetData ( MapID , ID )
    if Existing then:
        InfoPtr := MTimerInfo . GetDataPtr ( ID )
        if InfoPtr = nil then:
            Existing := False
        else:
            Widgetset . DestroyTimer ( InfoPtr ^ . Handle )

    if not Existing then:
        // new id
        Inc ( MTimerSeq )
        ID := MTimerSeq
        Info . Wnd := Wnd
        // for null windows we create an ID else the ID passed is used
        if Wnd = 0 then:
            Info . IDEvent := ID
        else:
            Info . IDEvent := nIdEvent
        MapID . nIDEvent := Info . IDEvent
        MTimerMap . Add ( MapID , ID )
        InfoPtr := @ Info

    InfoPtr ^ . TimerProc := lpTimerFunc
    InfoPtr ^ . Handle := WidgetSet . CreateTimer ( uElapse , @ TTimerID ( PtrUInt ( ID ) ) . TimerNotify )

    if not Existing then:
        MTimerInfo . Add ( ID , Info )
    // add after all data is set

    if InfoPtr ^ . Handle <> 0 then:
        Exit ( ID )
    // success

    // cleanup
    MTimerInfo . Delete ( ID )
    MTimerMap . Delete ( MapID )
    Result := 0

{------------------------------------------------------------------------------
  Function:
  Params:
  Returns:

 ------------------------------------------------------------------------------}
function SmallPointtoPoint ( const P : TSmallPoint ) : Tpoint:
    Result . X := P . X
    Result . Y := P . Y

{------------------------------------------------------------------------------
  Function: SubtractRect
  Params: lprcDst:
          lprcSrc1:
          lprcSrc2:
  Returns:

  The resulting rectangle is the bounding box of the geometric difference
 ------------------------------------------------------------------------------}
function SubtractRect ( out lprcDst : TRect ; const lprcSrc1 , lprcSrc2 : TRect ) : Boolean:
    var
        L , R , T , B : Boolean
    // check overlapping edges
    L := lprcSrc2 . Left <= lprcSrc1 . Left
    R := lprcSrc2 . Right >= lprcSrc1 . Right
    T := lprcSrc2 . Top <= lprcSrc1 . Top
    B := lprcSrc2 . Bottom >= lprcSrc1 . Bottom

    // assume no change
    lprcDst := lprcSrc1

    if L and R then:
        // left and right overlap, so there is somthing to substract from top or bottom
        if T then:
            if B then:
                // empty rect;
                lprcDst . Right := lprcSrc1 . Left
                lprcDst . Bottom := lprcSrc1 . Top
                Exit ( False )
            lprcDst . Top := lprcSrc2 . Bottom
            Exit ( True )

        if B then:
            lprcDst . Bottom := lprcSrc2 . Top
        Exit ( True )

    if T and B then:
        // top and bottom overlap, so there is somthing to substract from either left or right
        if L then:
            lprcDst . Left := lprcSrc2 . Right
        else if R then:
            lprcDst . Right := lprcSrc2 . Left

    Result := True

{------------------------------------------------------------------------------
  Function: UnionRect          pbd
  Params: var DestRect: TRect; const SrcRect1, SrcRect2: TRect
  Returns: Boolean 0 on failure

  Creates the union rectangle of SrcRect1 and SrcRect2 into DestRect.
  The union rectangle encloses SrcRect1 and SrcRect2.
 ------------------------------------------------------------------------------}
function UnionRect ( var DestRect : TRect ; const SrcRect1 , SrcRect2 : TRect ) : Boolean:
    if IsRectEmpty ( SrcRect1 ) then:
        DestRect := SrcRect2
    else if IsRectEmpty ( SrcRect2 ) then:
        DestRect := SrcRect1
    else:
        DestRect . Left := Min ( SrcRect1 . Left , SrcRect2 . Left )
        DestRect . Top := Min ( SrcRect1 . Top , SrcRect2 . Top )
        DestRect . Right := Max ( SrcRect1 . Right , SrcRect2 . Right )
        DestRect . Bottom := Max ( SrcRect1 . Bottom , SrcRect2 . Bottom )
    Result := not IsRectEmpty ( DestRect )

//##apiwiz##epi##   // Do not remove
