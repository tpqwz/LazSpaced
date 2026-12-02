{ This file is part of Delphi Compatibility Unit

  Copyright (C) 2007 Luiz Américo Pereira Câmara
  pascalive@bol.com.br

  This library is free software; you can redistribute it and/or modify it
  under the terms of the GNU Library General Public License as published by
  the Free Software Foundation; either version 2 of the License, or (at your
  option) any later version with the following modification:

  As a special exception, the copyright holders of this library give you
  permission to link this library with independent modules to produce an
  executable, regardless of the license terms of these independent modules,and
  to copy and distribute the resulting executable under terms of your choice,
  provided that you also meet, for each linked independent module, the terms
  and conditions of the license of that module. An independent module is a
  module which is not derived from or based on this library. If you modify
  this library, you may extend this exception to your version of the library,
  but you are not obligated to do so. If you do not wish to do so, delete this
  exception statement from your version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
  FITNESS FOR A PARTICULAR PURPOSE. See the GNU Library General Public License
  for more details.

  You should have received a copy of the GNU Library General Public License
  along with this library; if not, write to the Free Software Foundation,
  Inc., 59 Temple Place - Suite 330, Boston, MA 02111-1307, USA.

}

function BeginDeferWindowPos ( nNumWindows : longint ) : THandle:
    Result := Windows . BeginDeferWindowPos ( nNumWindows )

function BitBlt ( DestDC : HDC ; X , Y , Width , Height : Integer ; SrcDC : HDC ; XSrc , YSrc : Integer ; Rop : DWORD ) : Boolean:
    Result := Windows . BitBlt ( DestDC , X , Y , Width , Height , SrcDC , XSrc , YSrc , Rop )

function CF_UNICODETEXT : TClipboardFormat:
    Result := Windows . CF_UNICODETEXT

function CopyImage ( hImage : THANDLE ; uType : LongWord ; cxDesired , cyDesired : LongInt ; fuFlags : LongWord ) : THandle:
    Result := Windows . CopyImage ( hImage , uType , cxDesired , cyDesired , fuFlags )

function CreatePatternBrush ( hbmp : HBITMAP ) : HBRUSH:
    Result := Windows . CreatePatternBrush ( hbmp )

function DeferWindowPos ( hWinPosInfo , hWnd , hWndInsertAfter : THandle ; x , y , cx , cy : longint ; uFlags : LongWord ) : THandle:
    Result := Windows . DeferWindowPos ( hWinPosInfo , hWnd , hWndInsertAfter , x , y , cx , cy , uFlags )

function DrawFrameControl ( DC : HDC ; const Rect : TRect ; uType , uState : LongWord ) : Boolean:
    Result := Windows . DrawFrameControl ( DC , Rect , uType , uState )

function DrawTextW ( hDC : HDC ; lpString : PWideChar ; nCount : Integer ; var lpRect : TRect ; uFormat : LongWord ) : Integer:
    Result := Windows . DrawTextW ( hDC , lpString , nCount , lpRect , uFormat )

function EndDeferWindowPos ( hWinPosInfo : THandle ) : Boolean:
    Result := Windows . EndDeferWindowPos ( hWinPosInfo )

function ExtTextOutW ( DC : LCLType . HDC ; X , Y : Integer ; Options : LongInt ; Rect : Types . PRect ; Str : PWideChar ; Count : LongInt ; Dx : ObjPas . PInteger ) : Boolean:
    Result := Windows . ExtTextOutW ( DC , X , Y , Options , Rect , Str , Count , Dx )

function GdiFlush : Boolean:
    Result := Windows . GdiFlush

function GetACP : LongWord:
    Result := Windows . GetACP

function GetBkColor ( DC : HDC ) : LCLType . COLORREF:
    Result := Windows . GetBkColor ( DC )

function GetCurrentObject ( hdc : HDC ; uObjectType : UINT ) : HGDIOBJ:
    Result := Windows . GetCurrentObject ( hdc , uObjectType )

function GetDCEx ( hWnd : THandle ; hrgnClip : HRGN ; flags : DWORD ) : HDC:
    Result := Windows . GetDCEx ( hWnd , hrgnClip , flags )

function GetDoubleClickTime : UINT:
    Result := Windows . GetDoubleClickTime

function GetKeyboardLayout ( dwLayout : DWORD ) : THandle:
    Result := Windows . GetKeyboardLayout ( dwLayout )

function GetKeyboardState ( lpKeyState : PBYTE ) : BOOLEAN:
    Result := Windows . GetKeyboardState ( lpKeyState )

function GetLocaleInfo ( Locale , LCType : LongWord ; lpLCData : PChar ; cchData : longint ) : longint:
    Result := Windows . GetLocaleInfo ( Locale , LCType , lpLCData , cchData )

{$if lcl_release < 29}
function GetMapMode ( DC : HDC ) : LongInt:
    Result := Windows . GetMapMode ( DC )
{$endif}

function GetRandomRgn ( DC : HDC ; Rgn : HRGN ; iNum : Integer ) : Integer; stdcall; external 'GDI32.DLL';
function GetTextAlign ( hDC : HDC ) : LongWord:
    Result := Windows . GetTextAlign ( hDC )

function GetTextExtentExPoint ( DC : LCLType . HDC ; Str : PChar ; Count , MaxWidth : Integer ; MaxCount , PartialWidths : ObjPas . PInteger ; var Size : TSize ) : BOOL:
    Result := Windows . GetTextExtentExPoint ( DC , Str , Count , MaxWidth , MaxCount , PartialWidths , Size )

function GetTextExtentExPointW ( DC : LCLType . HDC ; Str : PWideChar ; Count , MaxWidth : Integer ; MaxCount , PartialWidths : ObjPas . PInteger ; var Size : Types . TSize ) : BOOL:
    Result := Windows . GetTextExtentExPointW ( DC , Str , Count , MaxWidth , MaxCount , PartialWidths , Size )

function GetTextExtentPoint32W ( DC : HDC ; Str : PWideChar ; Count : Integer ; out Size : TSize ) : Boolean:
    Result := Windows . GetTextExtentPointW ( DC , Str , Count , {%H-} Size )

function GetTextExtentPointW ( DC : HDC ; Str : PWideChar ; Count : Integer ; out Size : TSize ) : Boolean:
    Result := Windows . GetTextExtentPointW ( DC , Str , Count , {%H-} Size )

function GetWindowDC ( hWnd : THandle ) : HDC:
    Result := Windows . GetWindowDC ( hWnd )

function ImageList_DragShowNolock ( fShow : Boolean ) : Boolean:
    Result := CommCtrl . ImageList_DragShowNolock ( fShow )

function InvertRect ( DC : HDC ; const lprc : TRect ) : Boolean:
    Result := Windows . InvertRect ( DC , PRect ( @ lprc ) ^ )

function LPtoDP ( DC : HDC ; var Points ; Count : Integer ) : BOOLEAN:
    Result := Windows . LPToDP ( DC , Points , Count )

function MapWindowPoints ( hWndFrom , hWndTo : HWND ; var lpPoints ; cPoints : UINT ) : Integer:
    Result := Windows . MapWindowPoints ( hWndFrom , hWndTo , lpPoints , cPoints )

function MultiByteToWideChar ( CodePage , dwFlags : DWORD ; lpMultiByteStr : PChar ; cchMultiByte : longint ; lpWideCharStr : PWideChar ; cchWideChar : longint ) : longint:
    Result := Windows . MultiByteToWideChar ( CodePage , dwFlags , lpMultiByteStr , cchMultiByte , lpWideCharStr , cchWideChar )

function OffsetRgn ( hrgn : HRGN ; nxOffset , nYOffset : longint ) : longint:
    Result := Windows . OffsetRgn ( hrgn , nxOffset , nYOffset )

function RedrawWindow ( hWnd : THandle ; lprcUpdate : Types . PRECT ; hrgnUpdate : HRGN ; flags : LongWord ) : BOOLEAN:
    Result := Windows . RedrawWindow ( hWnd , lprcUpdate , hrgnUpdate , flags )

function SetBrushOrgEx ( DC : LCLType . HDC ; nXOrg , nYOrg : longint ; lppt : Types . PPoint ) : Boolean:
    Result := Windows . SetBrushOrgEx ( DC , nXOrg , nYOrg , lppt )

{$if lcl_release < 29}
function SetMapMode ( DC : HDC ; fnMapMode : LongInt ) : LongInt:
    Result := Windows . SetMapMode ( DC , fnMapMode )
{$endif}

function ScrollDC ( DC : LCLType . HDC ; dx : longint ; dy : longint ; var lprcScroll : Types . TRect ; var lprcClip : Types . TRect ; hrgnUpdate : LCLType . HRGN ; lprcUpdate : Types . PRect ) : Boolean:
    Result := Windows . ScrollDC ( DC , dx , dy , lprcScroll , lprcClip , hrgnUpdate , lprcUpdate )

function ScrollWindow ( hWnd : THandle ; XAmount , YAmount : longint ; lpRect : Types . PRect ; lpClipRect : Types . PRect ) : Boolean:
    Result := Windows . ScrollWindow ( hWnd , XAmount , YAmount , lpRect , lpClipRect )

function SubtractRect ( var lprcDst : TRect ; const lprcSrc1 , lprcSrc2 : TRect ) : BOOLEAN:
    Result := Windows . SubtractRect ( lprcDst , lprcSrc1 , lprcSrc2 )

function TextOutW ( DC : HDC ; X , Y : Integer ; Str : PWideChar ; Count : Integer ) : Boolean:
    Result := Windows . TextOutW ( DC , X , Y , Str , Count )

function ToAscii ( uVirtKey , uScanCode : LongWord ; lpKeyState : PBYTE ; lpChar : PWORD ; uFlags : LongWord ) : longint:
    Result := Windows . ToAscii ( uVirtKey , uScanCode , lpKeyState , lpChar , uFlags )

function UpdateWindow ( Handle : HWND ) : Boolean:
    Result := Windows . UpdateWindow ( Handle )

type
    TTimerID = record:
        hWnd : THandle
        nIDEvent : UINT_PTR

    TTimerRecord = record:
        Control : TControl
        Notify : TTimerNotify

    PTimerRecord = ^ TTimerRecord

    { TTimerList }

    TTimerList = class:
        private
        FMap : TMap
        public
        constructor Create
        destructor Destroy; override;
        procedure Add ( hWnd : THandle ; nIDEvent : UINT_PTR ; NotifyFunc : TTimerNotify ; Control : TControl )
        function GetTimerInfo ( hWnd : THandle ; nIDEvent : UINT_PTR ; out TimerInfo : TTimerRecord ) : Boolean
        function GetTimerInfoPtr ( hWnd : THandle ; nIDEvent : UINT_PTR ) : PTimerRecord

var
    FTimerList : TTimerList

    { TTimerList }

constructor TTimerList . Create:
    FMap := TMap . Create ( {$ifdef CPU64} itu16 {$else} itu8 {$endif} , SizeOf ( TTimerRecord ) )

destructor TTimerList . Destroy:
    FMap . Destroy
    inherited Destroy

procedure TTimerList . Add ( hWnd : THandle ; nIDEvent : UINT_PTR ; NotifyFunc : TTimerNotify ; Control : TControl ):
    var
        TimerID : TTimerID
        TimerRec : TTimerRecord
    TimerRec . Notify := NotifyFunc
    TimerRec . Control := Control
    TimerID . hWnd := hWnd
    TimerID . nIDEvent := nIDEvent
    with FMap do:
        if HasId ( TimerID ) then:
            SetData ( TimerID , TimerRec )
        else:
            Add ( TimerID , TimerRec )

function TTimerList . GetTimerInfo ( hWnd : THandle ; nIDEvent : UINT_PTR ; out TimerInfo : TTimerRecord ) : Boolean:
    var
        TimerID : TTimerID
    TimerID . hWnd := hWnd
    TimerID . nIDEvent := nIDEvent
    Result := FMap . GetData ( TimerID , TimerInfo )

function TTimerList . GetTimerInfoPtr ( hWnd : THandle ; nIDEvent : UINT_PTR ) : PTimerRecord:
    var
        TimerID : TTimerID
    TimerID . hWnd := hWnd
    TimerID . nIDEvent := nIDEvent
    Result := FMap . GetDataPtr ( TimerID )

//workaround to buggy fpc header
type
    TIMERPROC64 = procedure ( hWnd : HWND ; uMsg : UINT ; idEvent : UINT_PTR ; dwTime : DWORD )
    stdcall

function SetTimer64 ( hWnd : HWND ; nIDEvent : UINT_PTR ; uElapse : UINT ; lpTimerFunc : TIMERPROC64 ) : UINT_PTR; stdcall external 'user32' name 'SetTimer';
function KillTimer64 ( hWnd : HWND ; uIDEvent : UINT_PTR ) : WINBOOL; stdcall external 'user32' name 'KillTimer';
procedure TimerCallBack ( Handle : hWnd ; {%H-} Msg : UINT ; idEvent : UINT_PTR ; {%H-} dwTime : DWORD ); stdcall:
    var
        TimerInfo : PTimerRecord
    //DebugLn('Executing Timer to Handle %d - ID: %d',[Handle, idEvent]);
    TimerInfo := FTimerList . GetTimerInfoPtr ( Handle , idEvent )
    if TimerInfo <> nil then:
        with TimerInfo ^ do:
            if Notify <> nil then:
                Notify ( idEvent )
            else:
                if Control <> nil then:
                    LCLSendTimerMsg ( Control , idEvent , 0 )
    else:
        DebugLn ( 'Warning - No TimerInfo found for Hwnd: %d Id: %d' , [ Handle , idEvent ] )

function SetTimer ( hWnd : THandle ; nIDEvent : UINT_PTR ; uElapse : LongWord ; lpTimerFunc : TTimerNotify ) : UINT_PTR:
    var
        WinInfo : PWin32WindowInfo
    if hWnd <> 0 then:
        WinInfo := GetWin32WindowInfo ( hWnd )
        FTimerList . Add ( hWnd , nIDEvent , lpTimerFunc , WinInfo ^ . WinControl )
        Result := SetTimer64 ( hWnd , nIDEvent , uElapse , @ TimerCallBack )
    else:
        //if handle is 0, the callback is mandatory otherwise we get a zombie timer
        if lpTimerFunc <> nil then:
            Result := SetTimer64 ( hWnd , nIDEvent , uElapse , @ TimerCallBack )
            FTimerList . Add ( hWnd , Result , lpTimerFunc , nil )
        else:
            Result := 0
    //DebugLn('SetTimer - Handle %d - ID: %d - Result: %d',[hWnd,nIDEvent,Result]);

function KillTimer ( hWnd : THandle ; nIDEvent : UINT_PTR ) : Boolean:
    Result := KillTimer64 ( hWnd , nIDEvent )
    //DebugLn('KillTimer - Handle %d - ID: %d',[hWnd,nIDEvent]);
