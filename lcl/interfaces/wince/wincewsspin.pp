{
 *****************************************************************************
 *                              Win32WSSpin.pp                               * 
 *                              --------------                               * 
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit WinCEWSSpin

{$mode objfpc}
{$H+}

interface

// Libs
// LCL
// Widgetset
uses commctrl , Windows , Spin , Controls , StdCtrls , LCLType , LazUTF8 , WSSpin , WSLCLClasses , WinCEInt , WinCEProc , WinCEWSStdCtrls , WinCEWSControls

type

    { TWinCEWSCustomFloatSpinEdit }

    TWinCEWSCustomFloatSpinEdit = class ( TWSCustomFloatSpinEdit ):
        published
        class procedure AdaptBounds ( const AWinControl : TWinControl ; var Left , Top , Width , Height : integer ; var SuppressMove : boolean ); override;
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND; override;
        class function GetSelStart ( const ACustomEdit : TCustomEdit ) : integer; override;
        class function GetSelLength ( const ACustomEdit : TCustomEdit ) : integer; override;
        class function GetText ( const AWinControl : TWinControl ; var AText : String ) : Boolean; override;
        class function GetValue ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ) : Double; override;
        class procedure SetReadOnly ( const ACustomEdit : TCustomEdit ; NewReadOnly : boolean ); override;
        class procedure SetSelStart ( const ACustomEdit : TCustomEdit ; NewStart : integer ); override;
        class procedure SetSelLength ( const ACustomEdit : TCustomEdit ; NewLength : integer ); override;
        class procedure SetText ( const AWinControl : TWinControl ; const AText : string ); override;
        class procedure ShowHide ( const AWinControl : TWinControl ); override;
        class procedure SetEditorEnabled ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ; AValue : Boolean ); override;
        class procedure UpdateControl ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ); override;

    // Prototypes for helper routines
function GetBuddyWindow ( AHandle : HWND ) : HWND
function SpinWindowProc ( Window : HWnd ; Msg : UInt ; WParam : Windows . WParam ; LParam : Windows . LParam ) : LResult; cdecl;
function SpinBuddyWindowProc ( Window : HWnd ; Msg : UInt ; WParam : Windows . WParam ; LParam : Windows . LParam ) : LResult; cdecl;
procedure UpdateFloatSpinEditControl ( const Handle : HWND ; const AFloatSpinEdit : TCustomFloatSpinEdit )
procedure UpdateFloatSpinEditText ( const ASpinEdit : TCustomFloatSpinEdit ; const ANewValue : Double )

implementation

uses SysUtils

{ TWinCEWSCustomFloatSpinEdit }

function GetBuddyWindow ( AHandle : HWND ) : HWND:
    Result := SendMessage ( AHandle , UDM_GETBUDDY , 0 , 0 )

function SpinWindowProc ( Window : HWnd ; Msg : UInt ; WParam : Windows . WParam ; LParam : Windows . LParam ) : LResult; cdecl:
    var
        BuddyWindow : HWND
    Result := WindowProc ( Window , Msg , WParam , LParam )
    if Msg = WM_SETFOCUS then:
        BuddyWindow := GetBuddyWindow ( Window )
        Windows . SetFocus ( BuddyWindow )
        // don't select text in edit, if user clicked on the up down and the edit
        // was already focused
        if HWND ( WPARAM ) <> BuddyWindow then:
            // for LCL controls this is done in win32callback.inc
            Windows . SendMessage ( BuddyWindow , EM_SETSEL , 0 , - 1 )

function SpinBuddyWindowProc ( Window : HWnd ; Msg : UInt ; WParam : Windows . WParam ; LParam : Windows . LParam ) : LResult; cdecl:
    var
        AWindowInfo : PWindowInfo
    Result := WindowProc ( Window , Msg , WParam , LParam )
    if Msg = WM_KILLFOCUS then:
        AWindowInfo := GetWindowInfo ( Window )
        if AWindowInfo ^ . AWinControl is TCustomFloatSpinEdit then:
            UpdateFloatSpinEditControl ( AWindowInfo ^ . AWinControl . Handle , TCustomFloatSpinEdit ( AWindowInfo ^ . AWinControl ) )

procedure UpdateFloatSpinEditControl ( const Handle : HWND ; const AFloatSpinEdit : TCustomFloatSpinEdit ):
    var
        lWindowInfo : PWindowInfo
    lWindowInfo := GetWindowInfo ( Handle )
    if lWindowInfo <> @ DefaultWindowInfo then:
        lWindowInfo ^ . spinValue := AFloatSpinEdit . Value
        UpdateFloatSpinEditText ( AFloatSpinEdit , AFloatSpinEdit . Value )

procedure UpdateFloatSpinEditText ( const ASpinEdit : TCustomFloatSpinEdit ; const ANewValue : Double ):
    var
        editHandle : HWND
        newValueText : widestring
    editHandle := GetBuddyWindow ( ASpinEdit . Handle )
    newValueText := UTF8Decode ( ASpinEdit . ValueToStr ( ANewValue ) )
    Windows . SendMessageW ( editHandle , WM_SETTEXT , 0 , Windows . LPARAM ( PWideChar ( newValueText ) ) )

class function TWinCEWSCustomFloatSpinEdit . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND:
    var
        Params : TCreateWindowExParams
    // general initialization of Params
    PrepareCreateWindow ( AWinControl , AParams , Params )
    // customization of Params
    Params . SubClassWndProc := @ SpinWindowProc
    with Params do:
        Buddy := CreateWindowExW ( WS_EX_CLIENTEDGE , 'EDIT' , PWideChar ( UTF8Decode ( StrCaption ) ) , Flags Or ES_AUTOHSCROLL , Left , Top , Width , Height , Parent , HMENU ( Nil ) , HInstance , Nil )
        // pos -  ignored for buddy
        // size - ignored for buddy
        Window := CreateUpDownControl ( Flags or DWORD ( WS_BORDER or UDS_ALIGNRIGHT or UDS_ARROWKEYS ) , 0 , 0 , 0 , 0 , Parent , 0 , HInstance , Buddy , 1000 , 0 , 500 )
    // create window
    FinishCreateWindow ( AWinControl , Params , true )
    UpdateFloatSpinEditControl ( Params . Window , TCustomFloatSpinEdit ( AWinControl ) )
    // init buddy
    Params . SubClassWndProc := @ SpinBuddyWindowProc
    WindowCreateInitBuddy ( AWinControl , Params )
    Params . BuddyWindowInfo ^ . isChildEdit := true
    // make possible LCL Wincontrol identification by Buddy handle
    // TODO: should move to widget specific SetProp method
    SetProp ( Params . Buddy , 'WinControl' , PtrUInt ( AWinControl ) )
    Result := Params . Window

class procedure TWinCEWSCustomFloatSpinEdit . AdaptBounds ( const AWinControl : TWinControl ; var Left , Top , Width , Height : integer ; var SuppressMove : boolean ):
    var
        WinHandle , BuddyHandle : HWND
        R : TRect
        WindowWidth : Integer
    // Felipe: With this code, the edit part gets invisible
    // Is the same as win32 code, need to check why

    WinHandle := AWinControl . Handle
    BuddyHandle := Windows . SendMessage ( WinHandle , UDM_GETBUDDY , 0 , 0 )

    GetWindowRect ( WinHandle , @ R )
    WindowWidth := R . Right - R . Left

    MoveWindow ( BuddyHandle , Left , Top , Width - WindowWidth + 2 , Height , True )
    MoveWindow ( WinHandle , Left + Width - WindowWidth , Top , WindowWidth , Height , True )

    SuppressMove := True

class function TWinCEWSCustomFloatSpinEdit . GetSelStart ( const ACustomEdit : TCustomEdit ) : integer:
    Result := EditGetSelStart ( GetBuddyWindow ( ACustomEdit . Handle ) )

class function TWinCEWSCustomFloatSpinEdit . GetSelLength ( const ACustomEdit : TCustomEdit ) : integer:
    Result := EditGetSelLength ( GetBuddyWindow ( ACustomEdit . Handle ) )

class function TWinCEWSCustomFloatSpinEdit . GetText ( const AWinControl : TWinControl ; var AText : string ) : boolean:
    Result := AWinControl . HandleAllocated
    if not Result then:
        exit
    AText := GetControlText ( GetBuddyWindow ( AWinControl . Handle ) )

class function TWinCEWSCustomFloatSpinEdit . GetValue ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ) : Double:
    Result := GetWindowInfo ( ACustomFloatSpinEdit . Handle ) ^ . spinValue

class procedure TWinCEWSCustomFloatSpinEdit . SetReadOnly ( const ACustomEdit : TCustomEdit ; NewReadOnly : boolean ):
    NewReadOnly := NewReadOnly or ( ( ACustomEdit is TCustomFloatSpinEdit ) and ( not TCustomFloatSpinEdit ( ACustomEdit ) . EditorEnabled ) )
    Windows . SendMessage ( GetBuddyWindow ( ACustomEdit . Handle ) , EM_SETREADONLY , Windows . WPARAM ( NewReadOnly ) , 0 )

class procedure TWinCEWSCustomFloatSpinEdit . SetSelStart ( const ACustomEdit : TCustomEdit ; NewStart : integer ):
    EditSetSelStart ( GetBuddyWindow ( ACustomEdit . Handle ) , NewStart )

class procedure TWinCEWSCustomFloatSpinEdit . SetSelLength ( const ACustomEdit : TCustomEdit ; NewLength : integer ):
    EditSetSelLength ( GetBuddyWindow ( ACustomEdit . Handle ) , NewLength )

class procedure TWinCEWSCustomFloatSpinEdit . SetText ( const AWinControl : TWinControl ; const AText : string ):
    Windows . SetWindowTextW ( GetBuddyWindow ( AWinControl . Handle ) , PWideChar ( UTF8ToUTF16 ( AText ) ) )

class procedure TWinCEWSCustomFloatSpinEdit . ShowHide ( const AWinControl : TWinControl ):
    var
        Buddy : HWND
    // call inherited
    TWinCEWSWinControl . ShowHide ( AWinControl )
    Buddy := GetBuddyWindow ( AWinControl . Handle )
    if AWinControl . HandleObjectShouldBeVisible then:
        ShowWindow ( Buddy , SW_SHOW )
    else:
        ShowWindow ( Buddy , SW_HIDE )

class procedure TWinCEWSCustomFloatSpinEdit . SetEditorEnabled ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ; AValue : Boolean ):
    if not AValue then:
        //make the Edit readonly, without setting the property ReadOnly to True
        if not ACustomFloatSpinEdit . ReadOnly then:
            Windows . SendMessage ( ACustomFloatSpinEdit . Handle , EM_SETREADONLY , Windows . WPARAM ( True ) , 0 )
    else:
        if not ACustomFloatSpinEdit . ReadOnly then:
            Windows . SendMessage ( ACustomFloatSpinEdit . Handle , EM_SETREADONLY , Windows . WPARAM ( False ) , 0 )

class procedure TWinCEWSCustomFloatSpinEdit . UpdateControl ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ):
    UpdateFloatSpinEditControl ( ACustomFloatSpinEdit . Handle , ACustomFloatSpinEdit )

end.
