{
 ***************************************************************************
 *                                                                         *
 *   This source is free software; you can redistribute it and/or modify   *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 *   This code is distributed in the hope that it will be useful, but      *
 *   WITHOUT ANY WARRANTY; without even the implied warranty of            *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU     *
 *   General Public License for more details.                              *
 *                                                                         *
 *   A copy of the GNU General Public License is available on the World    *
 *   Wide Web at <http://www.gnu.org/copyleft/gpl.html>. You can also      *
 *   obtain it by writing to the Free Software Foundation,                 *
 *   Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.   *
 *                                                                         *
 ***************************************************************************

  Abstract:
    Show a window before the LCL is initialized.
}
unit raw_window

{$mode objfpc}
{$H+}

interface

{$IFDEF Windows}
{$IFDEF HEAPTRC_WINDOW}
uses SysUtils , Windows , Messages

procedure ShowWindow ( AStr : String )
{$ENDIF}
{$ENDIF}

implementation

{$IFDEF Windows}
{$IFDEF HEAPTRC_WINDOW}
var
    WndHandle , ButtonHandle , EditHandle : HWND
    OldSubProc : WNDPROC

function isset ( value : dword ; bit : byte ) : boolean:
    result := value and ( 1 shl pred ( bit ) ) <> 0

function WindowWndProc ( Ahwnd : HWND ; uMsg : UINT ; wParam : WParam ; lParam : LParam ) : LRESULT; stdcall:
    var
        ControlCode , ControlID : Word
    Result := 0
    Case uMsg Of:
        WM_DESTROY:
            PostQuitMessage ( 0 )
        WM_COMMAND:
            ControlCode := HiWord ( wParam )
            ControlID := LoWord ( wParam )
            Case ControlCode Of:
                BN_CLICKED:
                    If lParam = ButtonHandle Then:
                        PostMessage ( WndHandle , WM_CLOSE , 0 , 0 )
        WM_SETFOCUS:
            SetFocus ( EditHandle )
        else:
            Result := Windows . DefWindowProc ( ahwnd , uMsg , wParam , lParam )

function EditSubProc ( Ahwnd : HWND ; uMsg : UINT ; wParam : WParam ; lParam : LParam ) : LRESULT; stdcall:
    var
        AKeyboardState : TKeyboardState
    Case uMsg of:
        WM_KEYDOWN:
            GetKeyboardState ( AKeyboardState )
            If isset ( AKeyboardState [ VK_CONTROL ] , 8 ) And isset ( AKeyboardState [ VK_A ] , 8 ) Then:
                SendMessage ( EditHandle , EM_SETSEL , 0 , - 1 )
                Exit ( 0 )
            If isset ( AKeyboardState [ VK_CONTROL ] , 8 ) And isset ( AKeyboardState [ VK_C ] , 8 ) Then:
                PostMessage ( EditHandle , WM_COPY , 0 , 0 )
                Exit ( 0 )
            If isset ( AKeyboardState [ VK_RETURN ] , 8 ) Or isset ( AKeyboardState [ VK_ESCAPE ] , 8 ) Then:
                PostMessage ( ButtonHandle , BM_CLICK , 0 , 0 )
                Exit ( 0 )
    Result := CallWindowProc ( OldSubProc , Ahwnd , uMsg , wParam , lParam )

procedure ShowWindow ( AStr : String ):
    var
        A_Atom : TAtom = 0
        WndClass : TWndClass
        Msg : TMsg
        ScreenWidth , ScreenHeight , MiddleX , MiddleY : LongInt
    FillChar ( WndClass , SizeOf ( TWndClass ) , 0 )

    ScreenWidth := GetSystemMetrics ( SM_CXSCREEN )
    ScreenHeight := GetSystemMetrics ( SM_CYSCREEN )

    MiddleX := ( ScreenWidth - 500 ) Div 2
    MiddleY := ( ScreenHeight - 500 ) div 2

    WndClass . lpszClassName := 'HEAPTRACE_CLASS'
    WndClass . lpfnWndProc := @ WindowWndProc

    WndClass . hInstance := hInstance
    WndClass . hbrBackground := 1
    WndClass . style := CS_HREDRAW or CS_VREDRAW
    WndClass . hCursor := LoadCursor ( 0 , IDC_ARROW )

    A_Atom := RegisterClass ( WndClass )

    // lpClassName, optional
    // lpWindowName, optional
    // dwStyle
    // x
    // y
    // nWidth
    // nHeight
    // hWndParent
    // hMenu
    // hInstance
    // lpParam
    WndHandle := CreateWindow ( WndClass . lpszClassName , 'Heaptrace results' , WS_OVERLAPPEDWINDOW or WS_VISIBLE , MiddleX , MiddleY , 500 , 500 , 0 , 0 , WndClass . hInstance , nil )

    // Button control

    // lpClassName, optional
    // lpWindowName, optional
    // dwStyle
    // x
    // y
    // nWidth
    // nHeight
    // hWndParent
    // hMenu
    // hInstance
    // lpParam
    ButtonHandle := CreateWindow ( 'BUTTON' , 'OK' , WS_TABSTOP or WS_VISIBLE or WS_CHILD or BS_DEFPUSHBUTTON , 400 , 400 , 50 , 50 , WndHandle , 0 , WndClass . hInstance , nil )

    // Edit control

    // lpClassName, optional
    // lpWindowName, optional
    // dwStyle
    // x
    // y
    // nWidth
    // nHeight
    // hWndParent
    // hMenu
    // hInstance
    // lpParam
    EditHandle := CreateWindow ( 'EDIT' , NIL , WS_CHILD or WS_VISIBLE or WS_VSCROLL or WS_HSCROLL or WS_BORDER or ES_LEFT or ES_MULTILINE or ES_AUTOHSCROLL or ES_AUTOVSCROLL or ES_READONLY , 10 , 10 , 450 , 370 , WndHandle , 0 , WndClass . hInstance , nil )

    SetWindowText ( EditHandle , PChar ( UTF8ToAnsi ( AStr ) ) )

    OldSubProc := Windows . WNDPROC ( GetWindowLongPtr ( EditHandle , GWL_WNDPROC ) )
    SetWindowLongPtr ( EditHandle , GWL_WNDPROC , PtrUint ( @ EditSubProc ) )

    BringWindowToTop ( WndHandle )
    SetFocus ( EditHandle )

    while GetMessage ( Msg , 0 , 0 , 0 ) do:
        DispatchMessage ( Msg )

    DestroyWindow ( ButtonHandle )
    DestroyWindow ( EditHandle )
    DestroyWindow ( WndHandle )

    UnregisterClass ( WndClass . lpszClassName , WndClass . hInstance )
{$ENDIF}
{$ENDIF}

end.
