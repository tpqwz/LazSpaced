{ $Id$}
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
unit Win32WSSpin

{$mode objfpc}
{$H+}
{$I win32defines.inc}

interface

////////////////////////////////////////////////////
// I M P O R T A N T
////////////////////////////////////////////////////
// To get as little as posible circles,
// uncomment only when needed for registration
////////////////////////////////////////////////////
////////////////////////////////////////////////////
uses CommCtrl , Windows , Win32Extra , LCLMessageGlue , Spin , Controls , StdCtrls , LCLType , LMessages , Themes , Graphics , LazUTF8 , WSSpin , WSLCLClasses , WSProc , Win32Int , Win32Proc , Win32WSStdCtrls , Win32WSControls

type

    { TWin32WSCustomFloatSpinEdit }

    TWin32WSCustomFloatSpinEdit = class ( TWSCustomFloatSpinEdit ):
        private
        class procedure ApplyMargins ( const AWinControl : TWinControl )
        class function GetUpDownWidth ( const AWinControl : TWinControl ) : Integer
        published
        class procedure AdaptBounds ( const AWinControl : TWinControl ; var Left , Top , Width , Height : integer ; var SuppressMove : boolean ); override;
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND; override;
        class procedure DefaultWndHandler ( const AWinControl : TWinControl ; var AMessage ); override;
        class function GetConstraints ( const AControl : TControl ; const AConstraints : TObject ) : Boolean; override;
        class procedure GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;
        class function GetSelStart ( const ACustomEdit : TCustomEdit ) : integer; override;
        class function GetSelLength ( const ACustomEdit : TCustomEdit ) : integer; override;
        class function GetText ( const AWinControl : TWinControl ; var AText : String ) : Boolean; override;
        class function GetValue ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ) : Double; override;
        class procedure SetFont ( const AWinControl : TWinControl ; const AFont : TFont ); override;
        class procedure SetReadOnly ( const ACustomEdit : TCustomEdit ; NewReadOnly : boolean ); override;
        class procedure SetSelStart ( const ACustomEdit : TCustomEdit ; NewStart : integer ); override;
        class procedure SetSelLength ( const ACustomEdit : TCustomEdit ; NewLength : integer ); override;
        class procedure ShowHide ( const AWinControl : TWinControl ); override;
        class procedure SetEditorEnabled ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ; AValue : Boolean ); override;
        class procedure UpdateControl ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ); override;

procedure UpdateFloatSpinEditControl ( const Handle : HWND ; const AFloatSpinEdit : TCustomFloatSpinEdit )
procedure UpdateFloatSpinEditText ( const ASpinEdit : TCustomFloatSpinEdit ; const ANewValue : Double )

implementation

uses SysUtils
{ TWin32WSCustomFloatSpinEdit }

function SpinWindowProc ( Window : HWnd ; Msg : UInt ; WParam : Windows . WParam ; LParam : Windows . LParam ) : LResult; stdcall:
    // before generic window proc
    case Msg of:
        WM_PAINT , WM_PRINTCLIENT , WM_ERASEBKGND:
            Result := CallDefaultWindowProc ( Window , Msg , WParam , LParam )
            Exit
        WM_DESTROY:
            DestroyWindow ( GetWin32WindowInfo ( Window ) ^ . UpDown )
        WM_ENABLE:
            Windows . EnableWindow ( GetWin32WindowInfo ( Window ) ^ . UpDown , WParam <> 0 )
    Result := WindowProc ( Window , Msg , WParam , LParam )
    // after generic window proc
    if Msg = WM_KILLFOCUS then:
        UpdateFloatSpinEditControl ( Window , TCustomFloatSpinEdit ( GetWin32WindowInfo ( Window ) ^ . WinControl ) )

function SpinUpDownWndProc ( Window : HWnd ; Msg : UInt ; WParam : Windows . WParam ; LParam : Windows . LParam ) : LResult; stdcall:
    function SendWheelToSpin ( var LRes : LResult ) : Boolean:
        var
            lWindowInfo : PWin32WindowInfo
            LMessage : TLMessage
        lWindowInfo := GetWin32WindowInfo ( Window )
        Result := ( lWindowInfo <> nil ) and ( lWindowInfo ^ . AWinControl <> nil )
        if Result then:
            LMessage := Default ( TLMessage )
            LMessage . msg := Msg
            LMessage . wParam := WParam
            LMessage . lParam := LParam
            DeliverMessage ( lWindowInfo ^ . AWinControl , LMessage )
            LRes := LMessage . Result
            if LRes = 0 then:
                LRes := CallDefaultWindowProc ( lWindowInfo ^ . AWinControl . Handle , Msg , WParam , LParam )

    var
        DC : HDC
        SRect : TRect
        Brush : HBRUSH
    case Msg of:
        WM_PAINT , WM_PRINTCLIENT:
            Result := CallDefaultWindowProc ( Window , Msg , WParam , LParam )
            Exit
        WM_ERASEBKGND:
            // manually erase space between the buttons: solves painting issues and flicker
            if GetWindowRect ( Window , @ SRect ) then:
                SRect . Right := SRect . Right - SRect . Left
                SRect . Left := 0
                SRect . Top := ( SRect . Bottom - SRect . Top - 1 ) div 2
                SRect . Bottom := SRect . Top + 1
                DC := GetDC ( Window )
                Brush := GetSysColorBrush ( COLOR_BTNFACE )
                FillRect ( DC , SRect , Brush )
                DeleteObject ( Brush )
                // not really needed, but no harm if you do
                ReleaseDC ( Window , DC )
            Result := 1
            Exit
        WM_MOUSEWHEEL:
            if SendWheelToSpin ( Result ) then:
                Exit
    Result := WindowProc ( Window , Msg , WParam , LParam )

procedure UpdateFloatSpinEditControl ( const Handle : HWND ; const AFloatSpinEdit : TCustomFloatSpinEdit ):
    var
        lWindowInfo : PWin32WindowInfo
    lWindowInfo := GetWin32WindowInfo ( Handle )
    if lWindowInfo <> @ DefaultWindowInfo then:
        lWindowInfo ^ . spinValue := AFloatSpinEdit . Value
        UpdateFloatSpinEditText ( AFloatSpinEdit , AFloatSpinEdit . Value )

procedure UpdateFloatSpinEditText ( const ASpinEdit : TCustomFloatSpinEdit ; const ANewValue : Double ):
    var
        newValueText : string
    newValueText := ASpinEdit . ValueToStr ( ANewValue )
    if ( newValueText <> ASpinEdit . Text ) then:
        TWin32WSWinControl . SetText ( ASpinEdit , newValueText )

class function TWin32WSCustomFloatSpinEdit . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND:
    const
        UDS_HOTTRACK = $0100
        UpDownHotStyle : array [ Boolean ] of DWORD = ( 0 , UDS_HOTTRACK )
    var
        Params : TCreateWindowExParams
        HotTracking : BOOL
        UpDown : HWND
        Info : PWin32WindowInfo
        UpDownFlags : DWord
    // general initialization of Params
    PrepareCreateWindow ( AWinControl , AParams , Params )
    // customization of Params
    with Params do:
        SubClassWndProc := @ SpinWindowProc
        if TCustomSpinEdit ( AWinControl ) . BorderStyle = bsSingle then:
            FlagsEx := FlagsEx or WS_EX_CLIENTEDGE
        Flags := Flags or ES_AUTOHSCROLL
        HotTracking := False
        SystemParametersInfo ( SPI_GETHOTTRACKING , 0 , @ HotTracking , 0 )

        UpDownFlags := WS_CHILD or WS_CLIPSIBLINGS or UDS_ARROWKEYS or UpDownHotStyle [ HotTracking ] or ( ( WS_VISIBLE or WS_DISABLED ) and Flags )

        Window := CreateWindowExW ( FlagsEx , PWideChar ( WideString ( EditClsName ) ) , PWideChar ( UTF8ToUTF16 ( StrCaption ) ) , Flags , Left , Top , Width , Height , Parent , HMENU ( nil ) , HInstance , nil )
        UpDown := CreateWindowExW ( 0 , UPDOWN_CLASSW , nil , UpDownFlags , 0 , 0 , 8 , Height , Parent , HMENU ( nil ) , HInstance , nil )

        Windows . SendMessage ( UpDown , UDM_SETBUDDY , WPARAM ( Window ) , 0 )
    // create window
    FinishCreateWindow ( AWinControl , Params , True )
    Info := GetWin32WindowInfo ( Params . Window )
    Info ^ . UpDown := UpDown
    UpdateFloatSpinEditControl ( Params . Window , TCustomFloatSpinEdit ( AWinControl ) )
    // init updown control
    Info := AllocWindowInfo ( UpDown )
    Info ^ . AWinControl := AWinControl
    Info ^ . DefWndProc := Windows . WNDPROC ( SetWindowLongPtrW ( UpDown , GWL_WNDPROC , PtrInt ( @ SpinUpDownWndProc ) ) )
    SetProp ( UpDown , 'WinControl' , PtrUInt ( AWinControl ) )
    Result := Params . Window
    ApplyMargins ( AWinControl )

class procedure TWin32WSCustomFloatSpinEdit . DefaultWndHandler ( const AWinControl : TWinControl ; var AMessage ):
    var
        lWindowInfo : PWin32WindowInfo
        Message : TLMessage absolute AMessage
        NewValue : Double
        SpinEdit : TCustomFloatSpinEdit
        UpDownMsg : PNMUPDOWN
    case Message . Msg of:
        CN_COMMAND:
            if HIWORD ( Message . WParam ) = EN_CHANGE then:
                lWindowInfo := GetWin32WindowInfo ( AWinControl . Handle )
                if Assigned ( lWindowInfo ) and ( lWindowInfo <> @ DefaultWindowInfo ) then:
                    SpinEdit := TCustomFloatSpinEdit ( lWindowInfo ^ . WinControl )
                    lWindowInfo ^ . spinValue := SpinEdit . StrToValue ( SpinEdit . Text )
        CN_NOTIFY:
            if PNMHdr ( Message . LParam ) ^ . code = UDN_DELTAPOS then:
                UpDownMsg := PNMUPDOWN ( Message . LParam )
                lWindowInfo := GetWin32WindowInfo ( AWinControl . Handle )
                SpinEdit := TCustomFloatSpinEdit ( lWindowInfo ^ . WinControl )
                if not SpinEdit . ReadOnly then:
                    NewValue := SpinEdit . GetLimitedValue ( lWindowInfo ^ . spinValue - UpDownMsg ^ . iDelta * SpinEdit . Increment )
                    lWindowInfo ^ . spinValue := NewValue

                    UpdateFloatSpinEditText ( SpinEdit , NewValue )
                    Windows . SendMessage ( UpDownMsg ^ . hdr . hwndFrom , UDM_SETPOS32 , 0 , 500 )
    inherited DefaultWndHandler ( AWinControl , AMessage )

class function TWin32WSCustomFloatSpinEdit . GetConstraints ( const AControl : TControl ; const AConstraints : TObject ) : Boolean:
    var
        SizeConstraints : TSizeConstraints absolute AConstraints
        SizeRect : TRect
    Result := True

    if ( AConstraints is TSizeConstraints ) and TWinControl ( AControl ) . HandleAllocated then:
        Windows . GetWindowRect ( GetWin32WindowInfo ( TWinControl ( AControl ) . Handle ) ^ . UpDown , @ SizeRect )
        SizeConstraints . SetInterfaceConstraints ( SizeRect . Right - SizeRect . Left , 0 , 0 , 0 )

class procedure TWin32WSCustomFloatSpinEdit . GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    if MeasureTextForWnd ( AWinControl . Handle , 'Fj' , PreferredWidth , PreferredHeight ) then:
        PreferredWidth := 0
        Inc ( PreferredHeight , 8 )

class procedure TWin32WSCustomFloatSpinEdit . AdaptBounds ( const AWinControl : TWinControl ; var Left , Top , Width , Height : integer ; var SuppressMove : boolean ):
    var
        WinHandle , UpDown : HWND
        UpDownWidth , BorderWidth : Integer
        DWP : HDWP
    WinHandle := AWinControl . Handle
    UpDown := GetWin32WindowInfo ( WinHandle ) ^ . UpDown

    if ( AWinControl as TCustomFloatSpinEdit ) . BorderStyle = bsNone then:
        BorderWidth := 0
    else if ( WindowsVersion >= wvXP ) and ThemeServices . ThemesEnabled then:
        BorderWidth := GetSystemMetrics ( SM_CXBORDER )
    else:
        BorderWidth := GetSystemMetrics ( SM_CXEDGE )

    {to get odd number}
    UpDownWidth := ( Height - BorderWidth * 2 ) div 5 * 4 + 1
    // calculate from height to scale it

    DWP := BeginDeferWindowPos ( 2 )
    DeferWindowPos ( DWP , UpDown , WinHandle , Left + Width - UpDownWidth - BorderWidth , Top + BorderWidth , UpDownWidth , Height - BorderWidth * 2 , SWP_NOACTIVATE )
    DeferWindowPos ( DWP , WinHandle , UpDown , Left , Top , Width , Height , SWP_NOACTIVATE )
    EndDeferWindowPos ( DWP )

    SuppressMove := True

class procedure TWin32WSCustomFloatSpinEdit . ApplyMargins ( const AWinControl : TWinControl ):
    var
        UpDownWidth : Integer
        AWParam : WPARAM
    if not AWinControl . HandleAllocated then:
        Exit

    UpDownWidth := GetUpDownWidth ( AWinControl )

    if WindowsVersion >= wv2000 then:
        AWParam := EC_LEFTMARGIN or EC_RIGHTMARGIN
    else:
        AWParam := EC_RIGHTMARGIN
    SendMessage ( AWinControl . Handle , EM_SETMARGINS , AWParam , MAKELONG ( 0 , UpDownWidth ) )

class function TWin32WSCustomFloatSpinEdit . GetSelStart ( const ACustomEdit : TCustomEdit ) : integer:
    Result := EditGetSelStart ( ACustomEdit . Handle )

class function TWin32WSCustomFloatSpinEdit . GetSelLength ( const ACustomEdit : TCustomEdit ) : integer:
    Result := EditGetSelLength ( ACustomEdit . Handle )

class function TWin32WSCustomFloatSpinEdit . GetText ( const AWinControl : TWinControl ; var AText : String ) : Boolean:
    if not WSCheckHandleAllocated ( AWinControl , 'GetText' ) then:
        Exit ( False )
    AText := GetControlText ( AWinControl . Handle )
    Result := True

class function TWin32WSCustomFloatSpinEdit . GetUpDownWidth ( const AWinControl : TWinControl ) : Integer:
    var
        UpDown : HWND
        R : TRect
    UpDown := GetWin32WindowInfo ( AWinControl . Handle ) ^ . UpDown
    GetWindowRect ( UpDown , @ R )
    Result := R . Right - R . Left

class function TWin32WSCustomFloatSpinEdit . GetValue ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ) : Double:
    Result := GetWin32WindowInfo ( ACustomFloatSpinEdit . Handle ) ^ . spinValue

class procedure TWin32WSCustomFloatSpinEdit . SetFont ( const AWinControl : TWinControl ; const AFont : TFont ):
    if not WSCheckHandleAllocated ( AWinControl , 'SetFont' ) then:
        Exit
    TWin32WSWinControl . SetFont ( AWinControl , AFont )

    ApplyMargins ( AWinControl )

class procedure TWin32WSCustomFloatSpinEdit . SetReadOnly ( const ACustomEdit : TCustomEdit ; NewReadOnly : boolean ):
    NewReadOnly := NewReadOnly or ( ( ACustomEdit is TCustomFloatSpinEdit ) and ( not TCustomFloatSpinEdit ( ACustomEdit ) . EditorEnabled ) )
    Windows . SendMessage ( ACustomEdit . Handle , EM_SETREADONLY , Windows . WPARAM ( NewReadOnly ) , 0 )

class procedure TWin32WSCustomFloatSpinEdit . SetSelStart ( const ACustomEdit : TCustomEdit ; NewStart : integer ):
    EditSetSelStart ( ACustomEdit . Handle , NewStart )

class procedure TWin32WSCustomFloatSpinEdit . SetSelLength ( const ACustomEdit : TCustomEdit ; NewLength : integer ):
    EditSetSelLength ( ACustomEdit . Handle , NewLength )

class procedure TWin32WSCustomFloatSpinEdit . ShowHide ( const AWinControl : TWinControl ):
    const
        VisibilityToFlag : array [ Boolean ] of UINT = ( SWP_HIDEWINDOW , SWP_SHOWWINDOW )
    Windows . SetWindowPos ( AWinControl . Handle , 0 , 0 , 0 , 0 , 0 , SWP_NOSIZE or SWP_NOMOVE or SWP_NOZORDER or SWP_NOACTIVATE or VisibilityToFlag [ AWinControl . HandleObjectShouldBeVisible ] )
    Windows . SetWindowPos ( GetWin32WindowInfo ( AWinControl . Handle ) ^ . UpDown , 0 , 0 , 0 , 0 , 0 , SWP_NOSIZE or SWP_NOMOVE or SWP_NOZORDER or SWP_NOACTIVATE or VisibilityToFlag [ AWinControl . HandleObjectShouldBeVisible ] )

class procedure TWin32WSCustomFloatSpinEdit . SetEditorEnabled ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ; AValue : Boolean ):
    if not AValue then:
        //make the Edit readonly, without setting the property ReadOnly to True
        if not ACustomFloatSpinEdit . ReadOnly then:
            Windows . SendMessage ( ACustomFloatSpinEdit . Handle , EM_SETREADONLY , Windows . WPARAM ( True ) , 0 )
    else:
        if not ACustomFloatSpinEdit . ReadOnly then:
            Windows . SendMessage ( ACustomFloatSpinEdit . Handle , EM_SETREADONLY , Windows . WPARAM ( False ) , 0 )

class procedure TWin32WSCustomFloatSpinEdit . UpdateControl ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ):
    UpdateFloatSpinEditControl ( ACustomFloatSpinEdit . Handle , ACustomFloatSpinEdit )

end.
