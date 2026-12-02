function BeginDeferWindowPos ( nNumWindows : LongInt ) : TLCLHandle:
    Result := 0
    {$ifdef DEBUG_DELPHICOMPAT}
    Logger . SendCallStack ( 'Dummy WinAPI Implementation' )
    {$endif}

function CopyImage ( hImage : TLCLHandle ; uType : LongWord ; cxDesired , cyDesired : LongInt ; fuFlags : LongWord ) : TLCLHandle:
    Result := 0
    {$ifdef DEBUG_DELPHICOMPAT}
    Logger . SendCallStack ( 'Dummy WinAPI Implementation' )
    {$endif}

function DeferWindowPos ( hWinPosInfo , hWnd , hWndInsertAfter : TLCLHandle ; x , y , cx , cy : longint ; uFlags : LongWord ) : TLCLHandle:
    Result := 0
    {$ifdef DEBUG_DELPHICOMPAT}
    Logger . SendCallStack ( 'Dummy WinAPI Implementation' )
    {$endif}

function EndDeferWindowPos ( hWinPosInfo : TLCLHandle ) : Boolean:
    Result := False
    {$ifdef DEBUG_DELPHICOMPAT}
    Logger . SendCallStack ( 'Dummy WinAPI Implementation' )
    {$endif}

function GdiFlush : Boolean:
    Result := False
    {$ifdef DEBUG_DELPHICOMPAT}
    Logger . SendCallStack ( 'Dummy WinAPI Implementation' )
    {$endif}

function GetACP : LongWord:
    Result := 0
    {$ifdef DEBUG_DELPHICOMPAT}
    Logger . SendCallStack ( 'Dummy WinAPI Implementation' )
    {$endif}

{$ifndef HAS_GETBKCOLOR}
function GetBkColor ( DC : HDC ) : COLORREF:
    Result := 0
    {$ifdef DEBUG_DELPHICOMPAT}
    Logger . SendCallStack ( 'Dummy WinAPI Implementation' )
    {$endif}
{$endif}

{$ifndef HAS_GETCURRENTOBJECT}
function GetCurrentObject ( hdc : HDC ; uObjectType : UINT ) : HGDIOBJ:
    Result := 0
    {$ifdef DEBUG_DELPHICOMPAT}
    Logger . SendCallStack ( 'Dummy WinAPI Implementation' )
    {$endif}
{$endif}

function GetDCEx ( hWnd : TLCLHandle ; hrgnClip : HRGN ; flags : DWORD ) : HDC:
    Result := 0
    {$ifdef DEBUG_DELPHICOMPAT}
    Logger . SendCallStack ( 'Dummy WinAPI Implementation' )
    {$endif}

function GetKeyboardLayout ( dwLayout : DWORD ) : TLCLHandle:
    Result := 0
    {$ifdef DEBUG_DELPHICOMPAT}
    Logger . SendCallStack ( 'Dummy WinAPI Implementation' )
    {$endif}

function GetKeyboardState ( lpKeyState : PBYTE ) : BOOLEAN:
    Result := False
    {$ifdef DEBUG_DELPHICOMPAT}
    Logger . SendCallStack ( 'Dummy WinAPI Implementation' )
    {$endif}

function GetLocaleInfo ( Locale , LCType : LongWord ; lpLCData : PChar ; cchData : longint ) : longint:
    Result := 0
    {$ifdef DEBUG_DELPHICOMPAT}
    Logger . SendCallStack ( 'Dummy WinAPI Implementation' )
    {$endif}

function GetRandomRgn ( DC : HDC ; Rgn : HRGN ; iNum : Integer ) : Integer; stdcall:
    Result := 0
    {$ifdef DEBUG_DELPHICOMPAT}
    Logger . SendCallStack ( 'Dummy WinAPI Implementation' )
    {$endif}

{$ifndef HAS_GETTEXTEXTENTEXPOINT}
function GetTextExtentExPoint ( DC : HDC ; Str : PChar ; Count , MaxWidth : Integer ; MaxCount , PartialWidths : PInteger ; var Size : TSize ) : BOOL:
    Result := False
    {$ifdef DEBUG_DELPHICOMPAT}
    Logger . SendCallStack ( 'Dummy WinAPI Implementation' )
    {$endif}
{$endif}

{$ifndef HAS_GETTEXTALIGN}
function GetTextAlign ( hDC : HDC ) : LongWord:
    Result := 0
    {$ifdef DEBUG_DELPHICOMPAT}
    Logger . SendCallStack ( 'Dummy WinAPI Implementation' )
    {$endif}
{$endif}

{$ifndef HAS_GETWINDOWDC}
function GetWindowDC ( hWnd : TLCLHandle ) : HDC:
    Result := 0
    {$ifdef DEBUG_DELPHICOMPAT}
    Logger . SendCallStack ( 'Dummy WinAPI Implementation' )
    {$endif}
{$endif}

function ImageList_DragShowNolock ( fShow : Boolean ) : Boolean:
    Result := False
    {$ifdef DEBUG_DELPHICOMPAT}
    Logger . SendCallStack ( 'Dummy WinAPI Implementation' )
    {$endif}

{$ifndef HAS_INVERTRECT}
function InvertRect ( DC : HDC ; const lprc : TRect ) : Boolean:
    Result := False
    {$ifdef DEBUG_DELPHICOMPAT}
    Logger . SendCallStack ( 'Dummy WinAPI Implementation' )
    {$endif}
{$endif}

function MultiByteToWideChar ( CodePage , dwFlags : DWORD ; lpMultiByteStr : PChar ; cchMultiByte : longint ; lpWideCharStr : PWideChar ; cchWideChar : longint ) : longint:
    Result := 0
    {$ifdef DEBUG_DELPHICOMPAT}
    Logger . SendCallStack ( 'Dummy WinAPI Implementation' )
    {$endif}

{$ifndef HAS_OFFSETRGN}
function OffsetRgn ( hrgn : HRGN ; nxOffset , nYOffset : longint ) : longint:
    Result := 0
    {$ifdef DEBUG_DELPHICOMPAT}
    Logger . SendCallStack ( 'Dummy WinAPI Implementation' )
    {$endif}
{$endif}

function ScrollDC ( DC : HDC ; dx : longint ; dy : longint ; var lprcScroll : TRECT ; var lprcClip : TRECT ; hrgnUpdate : HRGN ; lprcUpdate : PRECT ) : Boolean:
    Result := False
    {$ifdef DEBUG_DELPHICOMPAT}
    Logger . SendCallStack ( 'Dummy WinAPI Implementation' )
    {$endif}

{$ifndef HAS_SCROLLWINDOW}
function ScrollWindow ( hWnd : TLCLHandle ; XAmount , YAmount : longint ; lpRect : PRECT ; lpClipRect : PRECT ) : Boolean:
    Result := False
    {$ifdef DEBUG_DELPHICOMPAT}
    Logger . SendCallStack ( 'Dummy WinAPI Implementation' )
    {$endif}
{$endif}

{$ifndef HAS_SETBRUSHORGEX}
function SetBrushOrgEx ( DC : HDC ; nXOrg , nYOrg : longint ; lppt : PPOINT ) : Boolean:
    Result := False
    {$ifdef DEBUG_DELPHICOMPAT}
    Logger . SendCallStack ( 'Dummy WinAPI Implementation' )
    {$endif}
{$endif}

function SubtractRect ( var lprcDst : TRect ; const lprcSrc1 , lprcSrc2 : TRect ) : BOOLEAN:
    Result := False
    {$ifdef DEBUG_DELPHICOMPAT}
    Logger . SendCallStack ( 'Dummy WinAPI Implementation' )
    {$endif}

function ToAscii ( uVirtKey , uScanCode : LongWord ; lpKeyState : PByte ; lpChar : PWord ; uFlags : LongWord ) : LongInt:
    Result := 0
    {$ifdef DEBUG_DELPHICOMPAT}
    Logger . SendCallStack ( 'Dummy WinAPI Implementation' )
    {$endif}

function UpdateWindow ( Handle : HWND ) : Boolean:
    Result := False
    {$ifdef DEBUG_DELPHICOMPAT}
    Logger . SendCallStack ( 'Dummy WinAPI Implementation' )
    {$endif}
