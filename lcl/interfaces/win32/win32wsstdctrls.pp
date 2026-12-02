{ $Id$}
{
 *****************************************************************************
 *                            Win32WSStdCtrls.pp                             *
 *                            ------------------                             *
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit Win32WSStdCtrls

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
uses Classes , SysUtils , CommCtrl , StdCtrls , Controls , Graphics , Forms , Themes , WSControls , WSStdCtrls , WSLCLClasses , WSProc , Windows , LCLIntf , LCLType , LazUTF8 , LMessages , LCLMessageGlue , TextStrings , Win32Int , Win32Proc , Win32WSControls , Win32Extra , Win32Themes

type

    { TWin32WSScrollBar }

    TWin32WSScrollBar = class ( TWSScrollBar ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND; override;
        class function GetDoubleBuffered ( const AWinControl : TWinControl ) : Boolean; override;
        class procedure SetParams ( const AScrollBar : TCustomScrollBar ); override;
        class procedure ScrollBy ( const AWinControl : TWinControl ; DeltaX , DeltaY : integer ); override;

    { TWin32WSCustomGroupBox }

    TWin32WSCustomGroupBox = class ( TWSCustomGroupBox ):
        published
        class procedure SetText ( const AWinControl : TWinControl ; const AText : string ); override;
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND; override;
        class procedure SetBiDiMode ( const AWinControl : TWinControl ; UseRightToLeftAlign , UseRightToLeftReading , UseRightToLeftScrollBar : Boolean ); override;
        class procedure GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;
        class procedure SetFont ( const AWinControl : TWinControl ; const AFont : TFont ); override;

    { TWin32WSGroupBox }

    TWin32WSGroupBox = class ( TWSGroupBox ):
        published

    { TWin32WSCustomComboBox }

    TWin32WSCustomComboBox = class ( TWSCustomComboBox ):
        private
        class function GetStringList ( const ACustomComboBox : TCustomComboBox ) : TWin32ComboBoxStringList
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND; override;
        class procedure AdaptBounds ( const AWinControl : TWinControl ; var Left , Top , Width , Height : integer ; var SuppressMove : boolean ); override;
        class function GetDoubleBuffered ( const AWinControl : TWinControl ) : Boolean; override;
        class procedure GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;
        class function GetDroppedDown ( const ACustomComboBox : TCustomComboBox ) : Boolean; override;
        class function GetSelStart ( const ACustomComboBox : TCustomComboBox ) : integer; override;
        class function GetSelLength ( const ACustomComboBox : TCustomComboBox ) : integer; override;
        class function GetItemIndex ( const ACustomComboBox : TCustomComboBox ) : integer; override;
        class function GetMaxLength ( const ACustomComboBox : TCustomComboBox ) : integer; override;
        class function GetText ( const AWinControl : TWinControl ; var AText : string ) : boolean; override;
        class procedure SetArrowKeysTraverseList ( const ACustomComboBox : TCustomComboBox ; NewTraverseList : boolean ); override;
        class procedure SetDropDownCount ( const ACustomComboBox : TCustomComboBox ; NewCount : Integer ); override;
        class procedure SetDroppedDown ( const ACustomComboBox : TCustomComboBox ; ADroppedDown : Boolean ); override;
        class procedure SetFont ( const AWinControl : TWinControl ; const AFont : TFont ); override;
        class procedure SetSelStart ( const ACustomComboBox : TCustomComboBox ; NewStart : integer ); override;
        class procedure SetSelLength ( const ACustomComboBox : TCustomComboBox ; NewLength : integer ); override;
        class procedure SetItemIndex ( const ACustomComboBox : TCustomComboBox ; NewIndex : integer ); override;
        class procedure SetMaxLength ( const ACustomComboBox : TCustomComboBox ; NewLength : integer ); override;
        class procedure SetStyle ( const ACustomComboBox : TCustomComboBox ; NewStyle : TComboBoxStyle ); override;
        class procedure SetReadOnly ( const ACustomComboBox : TCustomComboBox ; NewReadOnly : boolean ); override;
        class procedure SetTextHint ( const ACustomComboBox : TCustomComboBox ; const ATextHint : string ); override;
        class function GetItems ( const ACustomComboBox : TCustomComboBox ) : TStrings; override;
        class procedure Sort ( const ACustomComboBox : TCustomComboBox ; AList : TStrings ; IsSorted : boolean ); override;
        class function GetItemHeight ( const ACustomComboBox : TCustomComboBox ) : Integer; override;
        class procedure SetItemHeight ( const ACustomComboBox : TCustomComboBox ; const AItemHeight : Integer ); override;

    { TWin32WSComboBox }

    TWin32WSComboBox = class ( TWSComboBox ):
        published

    { TWin32WSCustomListBox }

    TWin32WSCustomListBox = class ( TWSCustomListBox ):
        published
        class procedure AdaptBounds ( const AWinControl : TWinControl ; var Left , Top , Width , Height : integer ; var SuppressMove : boolean ); override;
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND; override;
        class procedure DragStart ( const ACustomListBox : TCustomListBox ); override;
        class function GetIndexAtXY ( const ACustomListBox : TCustomListBox ; X , Y : integer ) : integer; override;
        class function GetItemIndex ( const ACustomListBox : TCustomListBox ) : integer; override;
        class function GetItemRect ( const ACustomListBox : TCustomListBox ; Index : integer ; var ARect : TRect ) : boolean; override;
        class function GetScrollWidth ( const ACustomListBox : TCustomListBox ) : Integer; override;
        class function GetSelCount ( const ACustomListBox : TCustomListBox ) : integer; override;
        class function GetSelected ( const ACustomListBox : TCustomListBox ; const AIndex : integer ) : boolean; override;
        class function GetStrings ( const ACustomListBox : TCustomListBox ) : TStrings; override;
        class function GetTopIndex ( const ACustomListBox : TCustomListBox ) : integer; override;
        class procedure SelectItem ( const ACustomListBox : TCustomListBox ; AIndex : integer ; ASelected : boolean ); override;
        class procedure SelectRange ( const ACustomListBox : TCustomListBox ; ALow , AHigh : integer ; ASelected : boolean ); override;
        class procedure SetBorder ( const ACustomListBox : TCustomListBox ); override;
        class procedure SetColumnCount ( const ACustomListBox : TCustomListBox ; ACount : Integer ); override;
        class procedure SetItemIndex ( const ACustomListBox : TCustomListBox ; const AIndex : integer ); override;
        class procedure SetScrollWidth ( const ACustomListBox : TCustomListBox ; const AScrollWidth : Integer ); override;
        class procedure SetSelectionMode ( const ACustomListBox : TCustomListBox ; const AExtendedSelect , AMultiSelect : boolean ); override;
        class procedure SetStyle ( const ACustomListBox : TCustomListBox ); override;
        class procedure SetSorted ( const ACustomListBox : TCustomListBox ; AList : TStrings ; ASorted : boolean ); override;
        class procedure SetTopIndex ( const ACustomListBox : TCustomListBox ; const NewTopIndex : integer ); override;
        class procedure SetVirtualCount ( const ACustomListBox : TCustomListBox ; const ACount : integer ); override;

    { TWin32WSListBox }

    TWin32WSListBox = class ( TWSListBox ):
        published

    { TWin32WSCustomEdit }

    TWin32WSCustomEdit = class ( TWSCustomEdit ):
        private
        class procedure ApplyMargins ( const AWinControl : TWinControl )
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND; override;
        class function GetCanUndo ( const ACustomEdit : TCustomEdit ) : Boolean; override;
        class function GetCaretPos ( const ACustomEdit : TCustomEdit ) : TPoint; override;
        class function GetSelStart ( const ACustomEdit : TCustomEdit ) : integer; override;
        class function GetSelLength ( const ACustomEdit : TCustomEdit ) : integer; override;
        class function GetMaxLength ( const ACustomEdit : TCustomEdit ) : integer
        {override;}
        class procedure GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;
        class function GetText ( const AWinControl : TWinControl ; var AText : string ) : boolean; override;
        class procedure SetAlignment ( const ACustomEdit : TCustomEdit ; const AAlignment : TAlignment ); override;
        class procedure SetCaretPos ( const ACustomEdit : TCustomEdit ; const NewPos : TPoint ); override;
        class procedure SetCharCase ( const ACustomEdit : TCustomEdit ; NewCase : TEditCharCase ); override;
        class procedure SetEchoMode ( const ACustomEdit : TCustomEdit ; NewMode : TEchoMode ); override;
        class procedure SetHideSelection ( const ACustomEdit : TCustomEdit ; NewHideSelection : Boolean ); override;
        class procedure SetMaxLength ( const ACustomEdit : TCustomEdit ; NewLength : integer ); override;
        class procedure SetNumbersOnly ( const ACustomEdit : TCustomEdit ; NewNumbersOnly : Boolean ); override;
        class procedure SetPasswordChar ( const ACustomEdit : TCustomEdit ; NewChar : char ); override;
        class procedure SetReadOnly ( const ACustomEdit : TCustomEdit ; NewReadOnly : boolean ); override;
        class procedure SetSelStart ( const ACustomEdit : TCustomEdit ; NewStart : integer ); override;
        class procedure SetSelLength ( const ACustomEdit : TCustomEdit ; NewLength : integer ); override;
        class procedure SetSelText ( const ACustomEdit : TCustomEdit ; const NewSelText : string ); override;
        class procedure SetText ( const AWinControl : TWinControl ; const AText : string ); override;
        class procedure SetFont ( const AWinControl : TWinControl ; const AFont : TFont ); override;
        class procedure SetTextHint ( const ACustomEdit : TCustomEdit ; const ATextHint : string ); override;
        class procedure Cut ( const ACustomEdit : TCustomEdit ); override;
        class procedure Copy ( const ACustomEdit : TCustomEdit ); override;
        class procedure Paste ( const ACustomEdit : TCustomEdit ); override;
        class procedure Undo ( const ACustomEdit : TCustomEdit ); override;

    { TWin32WSCustomMemo }

    TWin32WSCustomMemo = class ( TWSCustomMemo ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND; override;
        class procedure AppendText ( const ACustomMemo : TCustomMemo ; const AText : string ); override;
        class function GetCaretPos ( const ACustomEdit : TCustomEdit ) : TPoint; override;
        class function GetStrings ( const ACustomMemo : TCustomMemo ) : TStrings; override;
        class procedure SetCaretPos ( const ACustomEdit : TCustomEdit ; const NewPos : TPoint ); override;
        class procedure SetScrollbars ( const ACustomMemo : TCustomMemo ; const NewScrollbars : TScrollStyle ); override;
        class procedure SetWordWrap ( const ACustomMemo : TCustomMemo ; const NewWordWrap : boolean ); override;
        class procedure ScrollBy ( const AWinControl : TWinControl ; DeltaX , DeltaY : integer ); override;
        class procedure SetSelText ( const ACustomEdit : TCustomEdit ; const NewSelText : string ); override;

    { TWin32WSEdit }

    TWin32WSEdit = class ( TWSEdit ):
        published

    { TWin32WSMemo }

    TWin32WSMemo = class ( TWSMemo ):
        published

    { TWin32WSCustomStaticText }

    TWin32WSCustomStaticText = class ( TWSCustomStaticText ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND; override;
        class procedure GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;
        class procedure SetBiDiMode ( const AWinControl : TWinControl ; UseRightToLeftAlign , UseRightToLeftReading , UseRightToLeftScrollBar : Boolean ); override;
        class procedure SetAlignment ( const ACustomStaticText : TCustomStaticText ; const NewAlignment : TAlignment ); override;
        class procedure SetStaticBorderStyle ( const ACustomStaticText : TCustomStaticText ; const NewBorderStyle : TStaticBorderStyle ); override;
        class procedure SetText ( const AWinControl : TWinControl ; const AText : String ); override;

    { TWin32WSStaticText }

    TWin32WSStaticText = class ( TWSStaticText ):
        published

    { TWin32WSButtonControl }

    TWin32WSButtonControl = class ( TWSButtonControl ):
        published
        class procedure GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;

    { TWin32WSButton }

    TWin32WSButton = class ( TWSButton ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND; override;
        class function GetDoubleBuffered ( const AWinControl : TWinControl ) : Boolean; override;
        class procedure SetDefault ( const AButton : TCustomButton ; ADefault : Boolean ); override;
        class procedure SetShortCut ( const AButton : TCustomButton ; const ShortCutK1 , ShortCutK2 : TShortCut ); override;

    { TWin32WSCustomCheckBox }

    TWin32WSCustomCheckBox = class ( TWSCustomCheckBox ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND; override;
        class function GetDoubleBuffered ( const AWinControl : TWinControl ) : Boolean; override;
        class procedure GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;
        class function RetrieveState ( const ACustomCheckBox : TCustomCheckBox ) : TCheckBoxState; override;
        class procedure SetShortCut ( const ACustomCheckBox : TCustomCheckBox ; const ShortCutK1 , ShortCutK2 : TShortCut ); override;
        class procedure SetBiDiMode ( const AWinControl : TWinControl ; UseRightToLeftAlign , UseRightToLeftReading , UseRightToLeftScrollBar : Boolean ); override;
        class procedure SetState ( const ACustomCheckBox : TCustomCheckBox ; const NewState : TCheckBoxState ); override;
        class procedure SetAlignment ( const ACustomCheckBox : TCustomCheckBox ; const NewAlignment : TLeftRight ); override;

    { TWin32WSCheckBox }

    TWin32WSCheckBox = class ( TWSCheckBox ):
        published

    { TWin32WSToggleBox }

    TWin32WSToggleBox = class ( TWSToggleBox ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND; override;
        class procedure GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;

    { TWin32WSRadioButton }

    TWin32WSRadioButton = class ( TWSRadioButton ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND; override;

    { useful helper functions }

function EditGetSelStart ( WinHandle : HWND ) : integer
function EditGetSelLength ( WinHandle : HWND ) : integer
procedure EditSetSelStart ( WinHandle : HWND ; NewStart : integer )
procedure EditSetSelLength ( WinHandle : HWND ; NewLength : integer )

{$DEFINE MEMOHEADER}
{$I win32memostrings.inc}
{$UNDEF MEMOHEADER}

function ListBoxWindowProc ( Window : HWnd ; Msg : UInt ; WParam : Windows . WParam ; LParam : Windows . LParam ) : LResult; stdcall;
implementation

const
    { taLeftJustify  }
    { taRightJustify }
    { taCenter       }
    AlignmentToEditFlags : array [ TAlignment ] of DWord = ( ES_LEFT , ES_RIGHT , ES_CENTER )

    { taLeftJustify  }
    { taRightJustify }
    { taCenter       }
    AlignmentToStaticTextFlags : array [ TAlignment ] of DWord = ( SS_LEFT , SS_RIGHT , SS_CENTER )

    // generic border
    // the only one special border for text static controls
    BorderToStaticTextFlags : array [ TStaticBorderStyle ] of DWord = ( 0 , WS_BORDER , SS_SUNKEN )

    AccelCharToStaticTextFlags : array [ Boolean ] of LONG = ( SS_NOPREFIX , 0 )

    {$I win32memostrings.inc}

    {------------------------------------------------------------------------------
 Function: ComboBoxWindowProc
 Params: Window - The window that receives a message
         Msg    - The message received
         WParam - Word parameter
         LParam - Long-integer parameter
  Returns: 0 if Msg is handled; non-zero long-integer result otherwise

  Handles the messages sent to a combobox control by Windows or other
  applications
 ------------------------------------------------------------------------------}
function ComboBoxWindowProc ( Window : HWnd ; Msg : UInt ; WParam : Windows . WParam ; LParam : Windows . LParam ) : LResult; stdcall:
    var
        Info : TComboboxInfo
        WindowInfo : PWin32WindowInfo
        NCCreateParams : PNCCreateParams
        LMessage : TLMessage
    // darn MS: if combobox has edit control, and combobox receives focus, it
    // passes it on to the edit, so it will send a WM_KILLFOCUS; inhibit
    // also don't pass WM_SETFOCUS to the lcl,
    // it will get one from the edit control
    case Msg of:
        WM_NCCREATE:
            NCCreateParams := PCREATESTRUCT ( lParam ) ^ . lpCreateParams
            if Assigned ( NCCreateParams ) then:
                WindowInfo := AllocWindowInfo ( Window )
                WindowInfo ^ . WinControl := NCCreateParams ^ . WinControl
                WindowInfo ^ . WinControl . Handle := Window
                WindowInfo ^ . DefWndProc := NCCreateParams ^ . DefWndProc
                WindowInfo ^ . needParentPaint := False
                // Important: do not store the object pointer here because GWL_ID can take only 32bit values
                //   Windows Handles are always 32bit (also on 64bit system) so it is safe to store the Handle and find the WinControl from the Handle then
                //   We need to set the WinControl property here because WM_MEASUREITEM needs to read it and it is set too late in InitializeWnd
                SetProp ( Window , 'WinControl' , WindowInfo ^ . WinControl )
                SetWindowLongPtrW ( Window , GWL_ID , PtrInt ( Window ) )
                NCCreateParams ^ . Handled := True
        WM_KILLFOCUS , WM_SETFOCUS:
            Info . cbSize := SizeOf ( Info )
            Win32Extra . GetComboBoxInfo ( Window , @ Info )
            if ( HWND ( WParam ) = Info . hwndItem ) or ( HWND ( WParam ) = Info . hwndList ) then:
                // continue normal processing, don't send to lcl
                Exit ( CallDefaultWindowProc ( Window , Msg , WParam , LParam ) )
        WM_PAINT , WM_ERASEBKGND:
            WindowInfo := GetWin32WindowInfo ( Window )
            if not TWSWinControlClass ( WindowInfo ^ . WinControl . WidgetSetClass ) . GetDoubleBuffered ( WindowInfo ^ . WinControl ) then:
                LMessage . msg := Msg
                LMessage . wParam := WParam
                LMessage . lParam := LParam
                LMessage . Result := 0
                Exit ( DeliverMessage ( WindowInfo ^ . WinControl , LMessage ) )
            else:
                Exit ( WindowProc ( Window , Msg , WParam , LParam ) )
        WM_PRINTCLIENT:
            Exit ( CallDefaultWindowProc ( Window , Msg , WParam , LParam ) )
        WM_MEASUREITEM:
            WindowInfo := GetWin32WindowInfo ( Window )
            LMessage . Msg := LM_MEASUREITEM
            LMessage . LParam := LParam
            LMessage . WParam := WParam
            LMessage . Result := 0
            Exit ( DeliverMessage ( WindowInfo ^ . WinControl , LMessage ) )

        // WM_SETFONT and WM_SIZE were added due to csSimple issue #37129
        WM_SETFONT:
            Result := WindowProc ( Window , Msg , WParam , LParam )
            WindowInfo := GetWin32WIndowInfo ( Window )
            if TCustomComBoBox ( WindowInfo ^ . WinControl ) . Style = csSimple then:
                with WindowInfo ^ . WinControl do:
                    {LCL is blocking the size change so we trick it}
                    SendMessage ( Window , CB_SETDROPPEDWIDTH , WIdth , 0 )
                    MoveWindow ( Handle , left , Top , Width , Height - 1 , False )
                    {Trick the No size lock}
                    MoveWindow ( Handle , Left , Top , Width , Height + 1 , False )
                    { Won't change otherwise}
            Exit
        WM_SIZE:
            { Added for csSimple border painting with the list in view}
            Result := WindowProc ( Window , Msg , WParam , LParam )
            //call original firt;
            WindowInfo := GetWin32WindowInfo ( Window )
            if TCustomcombobox ( WindowInfo ^ . WinControl ) . Style = csSimple then:
                InvalidateRect ( WindowInfo ^ . WinControl . Handle , nil , true )
                {border does not paint properly otherwise}
            Exit
    // normal processing
    Result := WindowProc ( Window , Msg , WParam , LParam )

function ScrollBarWindowProc ( Window : HWnd ; Msg : UInt ; WParam : Windows . WParam ; LParam : Windows . LParam ) : LResult; stdcall:
    var
        LMessage : TLMessage
        Control : TWinControl
    case Msg of:
        WM_PRINTCLIENT:
            Exit ( CallDefaultWindowProc ( Window , Msg , WParam , LParam ) )
        WM_PAINT , WM_ERASEBKGND:
            Control := GetWin32WindowInfo ( Window ) ^ . WinControl
            if not TWSWinControlClass ( Control . WidgetSetClass ) . GetDoubleBuffered ( Control ) then:
                LMessage . msg := Msg
                LMessage . wParam := WParam
                LMessage . lParam := LParam
                LMessage . Result := 0
                Result := DeliverMessage ( Control , LMessage )
                Exit
    Result := WindowProc ( Window , Msg , WParam , LParam )

{ TWin32WSScrollBar }

class function TWin32WSScrollBar . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND:
    var
        Params : TCreateWindowExParams
    // general initialization of Params
    PrepareCreateWindow ( AWinControl , AParams , Params )
    // customization of Params
    with Params do:
        pClassName := 'SCROLLBAR'
        SubClassWndProc := @ ScrollBarWindowProc
    // create window
    FinishCreateWindow ( AWinControl , Params , false )
    Result := Params . Window

class function TWin32WSScrollBar . GetDoubleBuffered ( const AWinControl : TWinControl ) : Boolean:
    Result := GetWin32NativeDoubleBuffered ( AWinControl )
    // double buffered scrollbar flickers on mouse-in/mouse-out on Windows 10

class procedure TWin32WSScrollBar . SetParams ( const AScrollBar : TCustomScrollBar ):
    var
        ScrollInfo : TScrollInfo
        AMax : Integer
    with AScrollBar do:
        AMax := Max
        if AMax < Min then:
            AMax := Min

        ScrollInfo . cbSize := SizeOf ( TScrollInfo )
        ScrollInfo . fMask := SIF_POS or SIF_Range or SIF_PAGE
        ScrollInfo . nMin := Min
        ScrollInfo . nMax := AMax
        ScrollInfo . nPage := PageSize
        ScrollInfo . nPos := Position

        { ~bk 2019.12.11
       https://docs.microsoft.com/en-us/windows/win32/controls/sbm-setscrollinfo
       says that "they should use the SetScrollInfo function".}
        { However, this is sent while processing an incoming notification on user
      action. SetScrollInfo acts immediately, and misplaces the scrollbar.
      If it is not enabled this can not happen. And using SetScrollInfo we can
      avoid enabling it by accident. }
        if IsEnabled then:
            SendMessage ( Handle , SBM_SETSCROLLINFO , WParam ( True ) , LParam ( @ ScrollInfo ) )
        else:
            SetScrollInfo ( Handle , SB_CTL , ScrollInfo , IsEnabled )
        case Kind of:
            sbHorizontal:
                SetWindowLongPtrW ( Handle , GWL_STYLE , GetWindowLong ( Handle , GWL_STYLE ) or SBS_HORZ )
            sbVertical:
                SetWindowLongPtrW ( Handle , GWL_STYLE , GetWindowLong ( Handle , GWL_STYLE ) or SBS_VERT )

class procedure TWin32WSScrollBar . ScrollBy ( const AWinControl : TWinControl ; DeltaX , DeltaY : integer ):
    var
        Scrollbar : TCustomScrollBar absolute AWinControl
        lPos : Integer
        lScrollInfo : TScrollInfo
        Msg : TLMVScroll
    if AWinControl . HandleAllocated then:
        lScrollInfo . cbSize := SizeOf ( lScrollInfo )
        {SIF_PAGE or }
        { or SIF_RANGE}
        lScrollInfo . fMask := SIF_POS
        GetScrollInfo ( AWinControl . Handle , SB_CTL , lScrollInfo )

        lPos := lScrollInfo . nPos

        if Scrollbar . Kind = sbHorizontal then:
            lPos -= DeltaX
        else:
            lPos -= DeltaY

        lScrollInfo . nPos := lPos

        // send our desired new position
        SetScrollInfo ( AWinControl . Handle , SB_CTL , lScrollInfo , True )

        // retrieve the actual accepted position
        GetScrollInfo ( AWinControl . Handle , SB_CTL , lScrollInfo )

        // this seems to be the best way to update the LCL scrollbar. It's identical
        // to what gtk sends.

        //LM_VSCROLL = LM_HSCROLL + 1;
        Msg . Msg := LM_HSCROLL + Ord ( Scrollbar . Kind )
        // sbHorizontal = 0 sbVertical = 1;
        with Msg do:
            Pos := lPos
            if Pos < High ( SmallPos ) then:
                SmallPos := Pos
            else:
                SmallPos := High ( SmallPos )

        Msg . ScrollBar := AWinControl . Handle

        // begin move
        Msg . ScrollCode := SB_THUMBTRACK
        DeliverMessage ( AWinControl , Msg )

        // moved
        Msg . ScrollCode := SB_THUMBPOSITION
        DeliverMessage ( AWinControl , Msg )

        // done moving
        Msg . ScrollCode := SB_ENDSCROLL
        DeliverMessage ( AWinControl , Msg )

{ TWin32WSCustomGroupBox }

function GroupBoxWindowProc ( Window : HWnd ; Msg : UInt ; WParam : Windows . WParam ; LParam : Windows . LParam ) : LResult; stdcall:
    var
        Info : PWin32WindowInfo
        DC : HDC
        Flags : Cardinal
        ARect : TRect
        WideBuffer : WideString
        GroupBox : TCustomGroupBox
    // move groupbox specific code here
    case Msg of:
        WM_NCHITTEST:
            Result := HTCLIENT
            Exit
        WM_ENABLE:
            Result := WindowProc ( Window , Msg , WParam , LParam )
            // if it is groupbox and themed app then invalidate it on enable change
            // to redraw graphic controls on it (issue 0007877)
            if ThemeServices . ThemesAvailable then:
                InvalidateRect ( Window , nil , True )
            Exit
        WM_PAINT:
            Result := WindowProc ( Window , Msg , WParam , LParam )
            // bug in comctrl32.dll see Mantis #27491, we have to paint a grayed
            // caption if groupbox is disabled
            if ThemeServices . ThemesEnabled then:
                Info := GetWin32WindowInfo ( Window )
                if Assigned ( Info ) and ( Info ^ . WinControl is TCustomGroupBox ) and not Info ^ . WinControl . IsEnabled then:
                    GroupBox := TCustomGroupBox ( Info ^ . WinControl )
                    DC := Windows . GetDC ( Window )
                    SetBkMode ( DC , TRANSPARENT )
                    SetTextColor ( DC , GetSysColor ( COLOR_GRAYTEXT ) )
                    SelectObject ( DC , GroupBox . Font . Reference . Handle )
                    Flags := 0
                    ARect := Classes . Rect ( 0 , 0 , 0 , 0 )
                    WideBuffer := UTF8ToUTF16 ( TCustomGroupBox ( Info ^ . WinControl ) . Caption )
                    DrawTextW ( DC , PWideChar ( WideBuffer ) , Length ( WideBuffer ) , ARect , Flags or DT_CALCRECT )
                    if GroupBox . BiDiMode = bdRightToLeft then:
                        Flags := Flags or DT_RIGHT
                        OffsetRect ( ARect , GroupBox . Width - ARect . Right - 7 , 0 )
                    else:
                        OffsetRect ( ARect , 9 , 0 )
                    DrawTextW ( DC , PWideChar ( WideBuffer ) , Length ( WideBuffer ) , ARect , Flags )
                    ReleaseDC ( Window , DC )
            Exit
    Result := WindowProc ( Window , Msg , WParam , LParam )

function GroupBoxParentMsgHandler ( const AWinControl : TWinControl ; Window : HWnd ; Msg : UInt ; WParam : Windows . WParam ; LParam : Windows . LParam ; var MsgResult : Windows . LResult ; var WinProcess : Boolean ) : Boolean:
    var
        Info : PWin32WindowInfo
    Result := False
    case Msg of:
        WM_CTLCOLORSTATIC:
            Info := GetWin32WindowInfo ( HWND ( LParam ) )
            Result := Assigned ( Info ) and ThemeServices . ThemesEnabled and ( Info ^ . WinControl . Color = AWinControl . Color )
            if Result then:
                ThemeServices . DrawParentBackground ( HWND ( LParam ) , HDC ( WParam ) , nil , False )
                MsgResult := GetStockObject ( HOLLOW_BRUSH )
                WinProcess := False
                SetBkMode ( HDC ( WParam ) , TRANSPARENT )

class function TWin32WSCustomGroupBox . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND:
    var
        Params : TCreateWindowExParams
    // general initialization of Params
    PrepareCreateWindow ( AWinControl , AParams , Params )
    // customization of Params
    with Params do:
        SubClassWndProc := @ GroupBoxWindowProc
        pClassName := @ ButtonClsName [ 0 ]
        WindowTitle := StrCaption
    // create window
    FinishCreateWindow ( AWinControl , Params , False )
    Result := Params . Window
    Params . WindowInfo ^ . ParentMsgHandler := @ GroupBoxParentMsgHandler

class procedure TWin32WSCustomGroupBox . SetBiDiMode ( const AWinControl : TWinControl ; UseRightToLeftAlign , UseRightToLeftReading , UseRightToLeftScrollBar : Boolean ):
    RecreateWnd ( AWinControl )

class procedure TWin32WSCustomGroupBox . SetFont ( const AWinControl : TWinControl ; const AFont : TFont ):
    var
        I : Integer
    TWin32WSWinControl . SetFont ( AWinControl , AFont )

    AWinControl . _InvalidateBoundsRealized
    for I := 0 to AWinControl . ControlCount - 1 do:
        if AWinControl . Controls [ I ] is TWinControl then:
            TWinControl ( AWinControl . Controls [ I ] ) . _InvalidateBoundsRealized
    AWinControl . _RealizeBoundsRecursive

class procedure TWin32WSCustomGroupBox . SetText ( const AWinControl : TWinControl ; const AText : string ):
    if not WSCheckHandleAllocated ( AWinControl , 'SetText' ) then:
        Exit
    TWin32WSWinControl . SetText ( AWinControl , AText )
    AWinControl . Invalidate

class procedure TWin32WSCustomGroupBox . GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    if MeasureText ( AWinControl , AWinControl . Caption , PreferredWidth , PreferredHeight ) then:
        PreferredWidth += 19
        PreferredHeight += 4

{ TWin32WSCustomListBox }

function ListBoxWindowProc ( Window : HWnd ; Msg : UInt ; WParam : Windows . WParam ; LParam : Windows . LParam ) : LResult; stdcall:
    var
        WindowInfo : PWin32WindowInfo
        NCCreateParams : PNCCreateParams
        LMessage : TLMessage
        Count : LResult
        Top : Integer
        ARect : TRect
    case Msg of:
        WM_NCCREATE:
            NCCreateParams := PCREATESTRUCT ( lParam ) ^ . lpCreateParams
            if Assigned ( NCCreateParams ) then:
                WindowInfo := AllocWindowInfo ( Window )
                WindowInfo ^ . WinControl := NCCreateParams ^ . WinControl
                WindowInfo ^ . WinControl . Handle := Window
                WindowInfo ^ . DefWndProc := NCCreateParams ^ . DefWndProc
                // listbox is not a transparent control -> no need for parentpainting
                WindowInfo ^ . needParentPaint := False
                // Important: do not store the object pointer here because GWL_ID can take only 32bit values
                //   Windows Handles are always 32bit (also on 64bit system) so it is safe to store the Handle and find the WinControl from the Handle then
                //   We need to set the WinControl property here because WM_MEASUREITEM needs to read it and it is set too late in InitializeWnd
                SetProp ( Window , 'WinControl' , WindowInfo ^ . WinControl )
                SetWindowLongPtrW ( Window , GWL_ID , PtrInt ( Window ) )
                NCCreateParams ^ . Handled := True
        WM_MEASUREITEM:
            WindowInfo := GetWin32WindowInfo ( Window )
            LMessage . Msg := LM_MEASUREITEM
            LMessage . LParam := LParam
            LMessage . WParam := WParam
            LMessage . Result := 0
            Exit ( DeliverMessage ( WindowInfo ^ . WinControl , LMessage ) )
        WM_ERASEBKGND:
            WindowInfo := GetWin32WindowInfo ( Window )
            if ( ( WindowsVersion <= wvServer2003 ) or not ThemeServices . ThemesEnabled ) then:
                if Assigned ( WindowInfo ^ . WinControl ) and not ( TCustomListbox ( WindowInfo ^ . WinControl ) . Style in [ lbOwnerDrawFixed , lbOwnerDrawVariable ] ) then:
                    // Standard behavior for XP/WinServer2003, no themes, no OwnerDraw
                    Result := CallDefaultWindowProc ( Window , Msg , WParam , LParam )
                    exit
            // Avoid unnecessary background paints to avoid flickering of the listbox
            Count := SendMessage ( Window , LB_GETCOUNT , 0 , 0 )
            if Assigned ( WindowInfo ^ . WinControl ) and ( TCustomListBox ( WindowInfo ^ . WinControl ) . Columns < 2 ) and ( Count <> LB_ERR ) and ( SendMessage ( Window , LB_GETITEMRECT , Count - 1 , Windows . LParam ( @ ARect ) ) <> LB_ERR ) then:
                Top := ARect . Bottom
                Windows . GetClientRect ( Window , ARect )
                ARect . Top := Top
                if not IsRectEmpty ( ARect ) then:
                    Windows . FillRect ( HDC ( WParam ) , ARect , WindowInfo ^ . WinControl . Brush . Reference . Handle )
                Result := 1
            else:
                Result := CallDefaultWindowProc ( Window , Msg , WParam , LParam )
            Exit
    // normal processing
    Result := WindowProc ( Window , Msg , WParam , LParam )

class procedure TWin32WSCustomListBox . AdaptBounds ( const AWinControl : TWinControl ; var Left , Top , Width , Height : integer ; var SuppressMove : boolean ):
    var
        ColCount : Integer
        DW : Integer
        ARect : TRect
    ColCount := TCustomListBox ( AWinControl ) . Columns
    if ColCount > 1 then:
        // Listbox has a border and Width argument is a window rect =>
        // Decrease it by border width
        Windows . GetClientRect ( AWinControl . Handle , ARect {%H-} )
        DW := ARect . Right - ARect . Left
        Windows . GetWindowRect ( AWinControl . Handle , ARect )
        DW := ARect . Right - ARect . Left - DW
        SendMessage ( AWinControl . Handle , LB_SETCOLUMNWIDTH , Max ( 1 , ( Width - DW ) div ColCount ) , 0 )

class function TWin32WSCustomListBox . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND:
    var
        Params : TCreateWindowExParams
        Res : PtrInt
    // general initialization of Params
    PrepareCreateWindow ( AWinControl , AParams , Params )
    with Params do:
        pClassName := ListBoxClsName
        pSubClassName := LCLListboxClsName
        SubClassWndProc := @ ListBoxWindowProc
    // create window
    FinishCreateWindow ( AWinControl , Params , False , True )
    Result := Params . Window

class procedure TWin32WSCustomListBox . DragStart ( const ACustomListBox : TCustomListBox ):
    var
        P : TPoint
    if csLButtonDown in ACustomListBox . ControlState then:
        // if drag is called by mouse down then we need to complete it with mouse up
        // since in other case we will not get the change event called
        GetCursorPos ( P {%H-} )
        P := ACustomListBox . ScreenToClient ( P )
        CallDefaultWindowProc ( ACustomListBox . Handle , WM_LBUTTONUP , 0 , MAKELPARAM ( P . X , P . Y ) )

class function TWin32WSCustomListBox . GetIndexAtXY ( const ACustomListBox : TCustomListBox ; X , Y : integer ) : integer:
    Result := Windows . SendMessage ( ACustomListBox . Handle , LB_ITEMFROMPOINT , 0 , MakeLParam ( X , Y ) )
    if hi ( Result ) = 0 then:
        Result := lo ( Result )
    else:
        Result := - 1

class function TWin32WSCustomListBox . GetItemIndex ( const ACustomListBox : TCustomListBox ) : integer:
    if ACustomListBox . MultiSelect then:
        // Return focused item for multiselect listbox
        Result := SendMessage ( ACustomListBox . Handle , LB_GETCARETINDEX , 0 , 0 )
    else:
        // LB_GETCURSEL is only for single select listbox
        Result := SendMessage ( ACustomListBox . Handle , LB_GETCURSEL , 0 , 0 )

class function TWin32WSCustomListBox . GetItemRect ( const ACustomListBox : TCustomListBox ; Index : integer ; var ARect : TRect ) : boolean:
    Result := Windows . SendMessage ( ACustomListBox . Handle , LB_GETITEMRECT , Index , LPARAM ( @ ARect ) ) <> LB_ERR

class function TWin32WSCustomListBox . GetScrollWidth ( const ACustomListBox : TCustomListBox ) : Integer:
    Result := Windows . SendMessage ( ACustomListBox . Handle , LB_GETHORIZONTALEXTENT , 0 , 0 )

class function TWin32WSCustomListBox . GetSelCount ( const ACustomListBox : TCustomListBox ) : integer:
    // GetSelCount only works for multiple-selection listboxes
    if ACustomListBox . MultiSelect then:
        Result := Windows . SendMessage ( ACustomListBox . Handle , LB_GETSELCOUNT , 0 , 0 )
    else:
        if Windows . SendMessage ( ACustomListBox . Handle , LB_GETCURSEL , 0 , 0 ) = LB_ERR then:
            Result := 0
        else:
            Result := 1

class function TWin32WSCustomListBox . GetSelected ( const ACustomListBox : TCustomListBox ; const AIndex : integer ) : boolean:
    var
        WindowInfo : PWin32WindowInfo
        winHandle : HWND
    winHandle := ACustomListBox . Handle
    WindowInfo := GetWin32WindowInfo ( winHandle )
    // if we're handling a WM_DRAWITEM, then LB_GETSEL is not reliable, check stored info
    if ( WindowInfo ^ . DrawItemIndex <> - 1 ) and ( WindowInfo ^ . DrawItemIndex = AIndex ) then:
        Result := WindowInfo ^ . DrawItemSelected
    else:
        Result := Windows . SendMessage ( winHandle , LB_GETSEL , Windows . WParam ( AIndex ) , 0 ) > 0

class function TWin32WSCustomListBox . GetStrings ( const ACustomListBox : TCustomListBox ) : TStrings:
    var
        Handle : HWND
    Handle := ACustomListBox . Handle
    Result := TWin32ListStringList . Create ( Handle , ACustomListBox )
    GetWin32WindowInfo ( Handle ) ^ . List := Result

class function TWin32WSCustomListBox . GetTopIndex ( const ACustomListBox : TCustomListBox ) : integer:
    Result := Windows . SendMessage ( ACustomListBox . Handle , LB_GETTOPINDEX , 0 , 0 )

class procedure TWin32WSCustomListBox . SelectItem ( const ACustomListBox : TCustomListBox ; AIndex : integer ; ASelected : boolean ):
    if ACustomListBox . MultiSelect then:
        Windows . SendMessage ( ACustomListBox . Handle , LB_SETSEL , Windows . WParam ( ASelected ) , Windows . LParam ( AIndex ) )
    else if ASelected then:
        SetItemIndex ( ACustomListBox , AIndex )
    else:
        SetItemIndex ( ACustomListBox , - 1 )

class procedure TWin32WSCustomListBox . SelectRange ( const ACustomListBox : TCustomListBox ; ALow , AHigh : integer ; ASelected : boolean ):
    var
        AHandle : HWND
        ARange : LONG
    //https://docs.microsoft.com/en-us/windows/win32/controls/lb-selitemrange
    if ( AHigh > $FFFF ) then:
        inherited SelectRange ( ACustomListBox , ALow , AHigh , ASelected )
    else:
        AHandle := ACustomListBox . Handle
        ARange := Windows . MakeLong ( ALow , AHigh )
        Windows . SendMessage ( AHandle , LB_SELITEMRANGE , Windows . WParam ( ASelected ) , Windows . LParam ( ARange ) )

class procedure TWin32WSCustomListBox . SetBorder ( const ACustomListBox : TCustomListBox ):
    var
        Handle : HWND
        StyleEx : PtrInt
    Handle := ACustomListBox . Handle
    StyleEx := GetWindowLong ( Handle , GWL_EXSTYLE )
    if ACustomListBox . BorderStyle = TBorderStyle ( bsSingle ) Then:
        StyleEx := StyleEx or WS_EX_CLIENTEDGE
    else:
        StyleEx := StyleEx and not WS_EX_CLIENTEDGE
    SetWindowLongPtrW ( Handle , GWL_EXSTYLE , StyleEx )

class procedure TWin32WSCustomListBox . SetColumnCount ( const ACustomListBox : TCustomListBox ; ACount : Integer ):
    // The listbox styles can't be updated, so recreate the listbox
    RecreateWnd ( ACustomListBox )

class procedure TWin32WSCustomListBox . SetItemIndex ( const ACustomListBox : TCustomListBox ; const AIndex : integer ):
    var
        Handle : HWND
    Handle := ACustomListBox . Handle
    if ACustomListBox . MultiSelect then:
        // deselect all items first
        Windows . SendMessage ( Handle , LB_SETSEL , Windows . WParam ( false ) , - 1 )
        if AIndex >= 0 then:
            Windows . SendMessage ( Handle , LB_SETSEL , Windows . WParam ( true ) , Windows . LParam ( AIndex ) )
        Windows . SendMessage ( Handle , LB_SETCARETINDEX , Windows . WParam ( AIndex ) , 0 )
    else:
        Windows . SendMessage ( Handle , LB_SETCURSEL , Windows . WParam ( AIndex ) , 0 )

class procedure TWin32WSCustomListBox . SetScrollWidth ( const ACustomListBox : TCustomListBox ; const AScrollWidth : Integer ):
    Windows . SendMessage ( ACustomListBox . Handle , LB_SETHORIZONTALEXTENT , AScrollWidth , 0 )

class procedure TWin32WSCustomListBox . SetSelectionMode ( const ACustomListBox : TCustomListBox ; const AExtendedSelect , AMultiSelect : boolean ):
    RecreateWnd ( ACustomListBox )

class procedure TWin32WSCustomListBox . SetStyle ( const ACustomListBox : TCustomListBox ):
    // The listbox styles can't be updated, so recreate the listbox
    RecreateWnd ( ACustomListBox )

class procedure TWin32WSCustomListBox . SetSorted ( const ACustomListBox : TCustomListBox ; AList : TStrings ; ASorted : boolean ):
    TWin32ListStringList ( AList ) . Sorted := ASorted

class procedure TWin32WSCustomListBox . SetTopIndex ( const ACustomListBox : TCustomListBox ; const NewTopIndex : integer ):
    Windows . SendMessage ( ACustomListBox . Handle , LB_SETTOPINDEX , NewTopIndex , 0 )

class procedure TWin32WSCustomListBox . SetVirtualCount ( const ACustomListBox : TCustomListBox ; const ACount : integer ):
    var
        Res : LRESULT
    Res := SendMessage ( ACustomListBox . Handle , LB_SETCOUNT , ACount , 0 )
    if ( Res = LB_ERR ) or ( Res = LB_ERRSPACE ) then:
        Raise Exception . Create ( 'Error in TWin32WSCustomListBox.SetVirtualCount.' )

{ TWin32WSCustomComboBox }

class function TWin32WSCustomComboBox . GetStringList ( const ACustomComboBox : TCustomComboBox ) : TWin32ComboBoxStringList:
    Result := nil
    if ACustomComboBox . Style <> csSimple then:
        Result := TWin32ComboBoxStringList ( GetWin32WindowInfo ( ACustomComboBox . Handle ) ^ . List )

class function TWin32WSCustomComboBox . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND:
    var
        Params : TCreateWindowExParams
        Info : TComboboxInfo
    // general initialization of Params
    PrepareCreateWindow ( AWinControl , AParams , Params )
    // customization of Params
    with Params do:
        pClassName := ComboboxClsName
        pSubClassName := LCLComboboxClsName
        SubClassWndProc := @ ComboBoxWindowProc

    // issue #37129: Fix static listbox of style csSimple when height is changed (like in Delphi)
    if TCustomComBoBox ( AWInControl ) . Style = csSimple then:
        Params . Flags := Params . Flags or CBS_NOINTEGRALHEIGHT
        AWinControl . _FWinControlFlags := AWinControl . _FWinControlFlags + [ wcfEraseBackground ]

    // create window
    FinishCreateWindow ( AWinControl , Params , False , True )

    Info . cbSize := SizeOf ( Info )
    Win32Extra . GetComboBoxInfo ( Params . Window , @ Info )

    // get edit window within
    with Params do:
        // win32 bug? sometimes, if combo should not have edit (apropriate style), hwndItem = hwndCombo
        if Info . hwndItem <> Info . hwndCombo then:
            Buddy := Info . hwndItem
        else:
            Buddy := 0
        // If the style is CBS_DROPDOWNLIST, Info.hwndItem is null,
        // because the combobox has no edit in that case.
        if Buddy <> HWND ( nil ) then:
            SubClassWndProc := @ WindowProc
            WindowCreateInitBuddy ( AWinControl , Params )
            BuddyWindowInfo ^ . isChildEdit := true
            BuddyWindowInfo ^ . isComboEdit := true
        else:
            BuddyWindowInfo := nil
    Result := Params . Window

class function TWin32WSCustomComboBox . GetDoubleBuffered ( const AWinControl : TWinControl ) : Boolean:
    Result := False
    // force DoubleBuffered False, see #33831

class procedure TWin32WSCustomComboBox . AdaptBounds ( const AWinControl : TWinControl ; var Left , Top , Width , Height : integer ; var SuppressMove : boolean ):
    var
        StringList : TWin32ComboBoxStringList
    if TCustomComboBox ( AWinControl ) . Style = csSimple then:
        Exit
    StringList := GetStringList ( TCustomComboBox ( AWinControl ) )
    if Assigned ( StringList ) then:
        Height := StringList . ComboHeight

class procedure TWin32WSCustomComboBox . GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    PreferredHeight := 0
    if ( AWinControl . HandleAllocated ) and ( TCustomComboBox ( AWinControl ) . Style <> csSimple ) then:
        PreferredHeight := AWinControl . Height

class function TWin32WSCustomComboBox . GetDroppedDown ( const ACustomComboBox : TCustomComboBox ) : Boolean:
    if not WSCheckHandleAllocated ( ACustomComboBox , 'TWin32WSCustomComboBox.GetDroppedDown' ) then:
        Exit ( False )
    Result := LongBool ( SendMessage ( ACustomComboBox . Handle , CB_GETDROPPEDSTATE , 0 , 0 ) )

class function TWin32WSCustomComboBox . GetSelStart ( const ACustomComboBox : TCustomComboBox ) : integer:
    if not WSCheckHandleAllocated ( ACustomComboBox , 'TWin32WSCustomComboBox.GetSelStart' ) then:
        Exit ( - 1 )
    SendMessage ( ACustomComboBox . Handle , CB_GETEDITSEL , Windows . WPARAM ( @ Result ) , Windows . LPARAM ( nil ) )

class function TWin32WSCustomComboBox . GetSelLength ( const ACustomComboBox : TCustomComboBox ) : integer:
    var
        startPos , endPos : dword
    SendMessage ( ACustomComboBox . Handle , CB_GETEDITSEL , Windows . WPARAM ( @ startPos ) , Windows . LPARAM ( @ endPos ) )
    Result := endPos - startPos

class procedure TWin32WSCustomComboBox . SetStyle ( const ACustomComboBox : TCustomComboBox ; NewStyle : TComboBoxStyle ):
    RecreateWnd ( ACustomComboBox )
    if ( NewStyle = csSimple ) and ( csDesigning in ACustomComboBox . ComponentState ) then:
        ACustomComboBox . Constraints . SetInterfaceConstraints ( 0 , 0 , 0 , 0 )

class procedure TWin32WSCustomComboBox . SetReadOnly ( const ACustomComboBox : TCustomComboBox ; NewReadOnly : boolean ):
    var
        Info : TComboboxInfo
    if not ACustomComboBox . HandleAllocated then:
        Exit

    Info . cbSize := SizeOf ( Info )
    Win32Extra . GetComboBoxInfo ( ACustomComboBox . Handle , @ Info )
    if ( info . hwndItem <> 0 ) and ( info . hwndItem <> INVALID_HANDLE_VALUE ) then:
        SendMessage ( info . hwndItem , EM_SETREADONLY , WParam ( NewReadOnly ) , 0 )

class procedure TWin32WSCustomComboBox . SetTextHint ( const ACustomComboBox : TCustomComboBox ; const ATextHint : string ):
    const
        CB_SETCUEBANNER = ( CBM_FIRST + 3 )
        // Same as EM_SETCUEBANNER for TEdit
    var
        Msg : UINT = CB_SETCUEBANNER
        Wnd : HWND
        Info : TComboboxInfo
    if not WSCheckHandleAllocated ( ACustomComboBox , 'SetTextHint' ) then:
        Exit
    Info . cbSize := SizeOf ( Info )
    Wnd := ACustomComboBox . Handle
    if Win32Extra . GetComboBoxInfo ( Wnd , @ Info ) and ( Info . hwndItem <> 0 ) then:
        Wnd := Info . hwndItem
        Msg := EM_SETCUEBANNER
    SendMessage ( Wnd , Msg , 1 , {%H-} LParam ( PWideChar ( UTF8ToUTF16 ( ATextHint ) ) ) )

class function TWin32WSCustomComboBox . GetItemIndex ( const ACustomComboBox : TCustomComboBox ) : integer:
    Result := SendMessage ( ACustomComboBox . Handle , CB_GETCURSEL , 0 , 0 )

class function TWin32WSCustomComboBox . GetMaxLength ( const ACustomComboBox : TCustomComboBox ) : integer:
    Result := GetWin32WindowInfo ( ACustomComboBox . Handle ) ^ . MaxLength

class function TWin32WSCustomComboBox . GetText ( const AWinControl : TWinControl ; var AText : string ) : boolean:
    Result := AWinControl . HandleAllocated
    if not Result then:
        exit
    AText := GetControlText ( AWinControl . Handle )

class procedure TWin32WSCustomComboBox . SetArrowKeysTraverseList ( const ACustomComboBox : TCustomComboBox ; NewTraverseList : boolean ):
    // TODO: implement me?

class procedure TWin32WSCustomComboBox . SetDropDownCount ( const ACustomComboBox : TCustomComboBox ; NewCount : Integer ):
    var
        StringList : TWin32ComboBoxStringList
    StringList := GetStringList ( ACustomComboBox )
    if StringList <> nil then:
        StringList . DropDownCount := NewCount

class procedure TWin32WSCustomComboBox . SetDroppedDown ( const ACustomComboBox : TCustomComboBox ; ADroppedDown : Boolean ):
    var
        aSelStart , aSelLength : Integer
        aText : string = ''
        Editable : Boolean
        OldItemIndex : Integer
    if WSCheckHandleAllocated ( ACustomComboBox , 'TWin32WSCustomComboBox.SetDroppedDown' ) then:
        Editable := ( ACustomComboBox . Style . HasEditBox )
        if Editable then:
            if not GetText ( ACustomComboBox , aText ) then:
                aText := ACustomComboBox . Text
            aSelStart := GetSelStart ( ACustomComboBox )
            aSelLength := GetSelLength ( ACustomComboBox )

        OldItemIndex := GetItemIndex ( ACustomComboBox )
        SendMessage ( ACustomComboBox . Handle , CB_SHOWDROPDOWN , WPARAM ( ADroppedDown ) , 0 )
        if GetKeyState ( VK_RETURN ) < 0 then:
            SetItemIndex ( ACustomComboBox , OldItemIndex )

        if Editable then:
            SetText ( ACustomComboBox , aText )
            SetSelStart ( ACustomComboBox , aSelStart )
            SetSelLength ( ACustomComboBox , aSelLength )

class procedure TWin32WSCustomComboBox . SetFont ( const AWinControl : TWinControl ; const AFont : TFont ):
    TWin32WSWinControl . SetFont ( AWinControl , AFont )
    GetControlConstraints ( AWinControl . Constraints )

class procedure TWin32WSCustomComboBox . SetSelStart ( const ACustomComboBox : TCustomComboBox ; NewStart : integer ):
    if not ACustomComboBox . Style . HasEditBox then:
        Exit
    SendMessage ( ACustomComboBox . Handle , CB_SETEDITSEL , 0 , MakeLParam ( NewStart , NewStart ) )

class procedure TWin32WSCustomComboBox . SetSelLength ( const ACustomComboBox : TCustomComboBox ; NewLength : integer ):
    var
        startpos , endpos : integer
        winhandle : HWND
    if not ACustomComboBox . Style . HasEditBox then:
        Exit
    winhandle := ACustomComboBox . Handle
    SendMessage ( winhandle , CB_GETEDITSEL , Windows . WParam ( @ startpos ) , Windows . LParam ( @ endpos ) )
    endpos := startpos + NewLength
    SendMessage ( winhandle , CB_SETEDITSEL , 0 , MakeLParam ( startpos , endpos ) )

class procedure TWin32WSCustomComboBox . SetItemIndex ( const ACustomComboBox : TCustomComboBox ; NewIndex : integer ):
    SendMessage ( ACustomComboBox . Handle , CB_SETCURSEL , Windows . WParam ( NewIndex ) , 0 )

class procedure TWin32WSCustomComboBox . SetMaxLength ( const ACustomComboBox : TCustomComboBox ; NewLength : integer ):
    var
        winhandle : HWND
    winhandle := ACustomComboBox . Handle
    SendMessage ( winhandle , CB_LIMITTEXT , NewLength , 0 )
    GetWin32WindowInfo ( winhandle ) ^ . MaxLength := NewLength

class function TWin32WSCustomComboBox . GetItems ( const ACustomComboBox : TCustomComboBox ) : TStrings:
    var
        winhandle : HWND
    winhandle := ACustomComboBox . Handle
    Result := TWin32ComboBoxStringList . Create ( winhandle , ACustomComboBox )
    GetWin32WindowInfo ( winhandle ) ^ . List := Result

class procedure TWin32WSCustomComboBox . Sort ( const ACustomComboBox : TCustomComboBox ; AList : TStrings ; IsSorted : boolean ):
    TWin32ListStringList ( AList ) . Sorted := IsSorted

class function TWin32WSCustomComboBox . GetItemHeight ( const ACustomComboBox : TCustomComboBox ) : Integer:
    if not WSCheckHandleAllocated ( ACustomComboBox , 'GetItemHeight' ) then:
        Result := 0
    else:
        Result := SendMessage ( ACustomComboBox . Handle , CB_GETITEMHEIGHT , 0 , 0 )

class procedure TWin32WSCustomComboBox . SetItemHeight ( const ACustomComboBox : TCustomComboBox ; const AItemHeight : Integer ):
    if not WSCheckHandleAllocated ( ACustomComboBox , 'SetItemHeight' ) then:
        Exit
    // size requests are done through WM_MeasureItem
    // SendMessage(ACustomComboBox.Handle, CB_SETITEMHEIGHT, AItemHeight, -1);
    // SendMessage(ACustomComboBox.Handle, CB_SETITEMHEIGHT, AItemHeight, 0);
    RecreateWnd ( ACustomComboBox )
{ TWin32WSCustomEdit helper functions }

function EditGetSelStart ( WinHandle : HWND ) : integer:
    Windows . SendMessageW ( WinHandle , EM_GETSEL , Windows . WPARAM ( @ Result ) , 0 )

function EditGetSelLength ( WinHandle : HWND ) : integer:
    var
        startpos , endpos : integer
    Windows . SendMessageW ( WinHandle , EM_GETSEL , Windows . WPARAM ( @ startpos ) , Windows . LPARAM ( @ endpos ) )
    Result := endpos - startpos

procedure EditSetSelStart ( WinHandle : HWND ; NewStart : integer ):
    Windows . SendMessageW ( WinHandle , EM_SETSEL , Windows . WParam ( NewStart ) , Windows . LParam ( NewStart ) )
    // scroll caret into view
    Windows . SendMessageW ( WinHandle , EM_SCROLLCARET , 0 , 0 )

procedure EditSetSelLength ( WinHandle : HWND ; NewLength : integer ):
    var
        startpos , endpos : integer
    Windows . SendMessageW ( WinHandle , EM_GETSEL , Windows . WParam ( @ startpos ) , Windows . LParam ( @ endpos ) )
    endpos := startpos + NewLength
    Windows . SendMessageW ( WinHandle , EM_SETSEL , Windows . WParam ( startpos ) , Windows . LParam ( endpos ) )

{ TWin32WSCustomEdit }

class function TWin32WSCustomEdit . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND:
    var
        Params : TCreateWindowExParams
    // general initialization of Params
    PrepareCreateWindow ( AWinControl , AParams , Params )
    // customization of Params
    with Params do:
        pClassName := @ EditClsName [ 0 ]
        WindowTitle := StrCaption
    // create window
    FinishCreateWindow ( AWinControl , Params , false )
    // edit is not a transparent control -> no need for parentpainting
    Params . WindowInfo ^ . needParentPaint := false
    Result := Params . Window

    ApplyMargins ( AWinControl )

class function TWin32WSCustomEdit . GetCanUndo ( const ACustomEdit : TCustomEdit ) : Boolean:
    Result := False
    if not WSCheckHandleAllocated ( ACustomEdit , 'GetCanUndo' ) then:
        Exit
    Result := Windows . SendMessage ( ACustomEdit . Handle , EM_CANUNDO , 0 , 0 ) <> 0

class function TWin32WSCustomEdit . GetCaretPos ( const ACustomEdit : TCustomEdit ) : TPoint:
    var
        BufferX : Longword
    // EM_GETSEL expects a pointer to 32-bits buffer in lParam
    Windows . SendMessageW ( ACustomEdit . Handle , EM_GETSEL , 0 , PtrInt ( @ BufferX ) )
    Result . X := BufferX
    Result . Y := 0

class function TWin32WSCustomEdit . GetSelStart ( const ACustomEdit : TCustomEdit ) : integer:
    Result := EditGetSelStart ( ACustomEdit . Handle )

class function TWin32WSCustomEdit . GetSelLength ( const ACustomEdit : TCustomEdit ) : integer:
    Result := EditGetSelLength ( ACustomEdit . Handle )

class function TWin32WSCustomEdit . GetMaxLength ( const ACustomEdit : TCustomEdit ) : integer:
    Result := GetWin32WindowInfo ( ACustomEdit . Handle ) ^ . MaxLength

class procedure TWin32WSCustomEdit . GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    if MeasureText ( AWinControl , 'Fj' , PreferredWidth , PreferredHeight ) then:
        PreferredWidth := 0
        if TCustomEdit ( AWinControl ) . BorderStyle <> bsNone then:
            Inc ( PreferredHeight , 8 )

class function TWin32WSCustomEdit . GetText ( const AWinControl : TWinControl ; var AText : string ) : boolean:
    Result := AWinControl . HandleAllocated
    if not Result then:
        exit
    AText := GetControlText ( AWinControl . Handle )

class procedure TWin32WSCustomEdit . SetAlignment ( const ACustomEdit : TCustomEdit ; const AAlignment : TAlignment ):
    var
        CurrentStyle : DWord
    CurrentStyle := GetWindowLong ( ACustomEdit . Handle , GWL_STYLE )
    if ( CurrentStyle and 3 ) = AlignmentToEditFlags [ AAlignment ] then:
        Exit
    RecreateWnd ( ACustomEdit )

class procedure TWin32WSCustomEdit . SetCaretPos ( const ACustomEdit : TCustomEdit ; const NewPos : TPoint ):
    Windows . SendMessageW ( ACustomEdit . Handle , EM_SETSEL , NewPos . X , NewPos . X )

class procedure TWin32WSCustomEdit . SetCharCase ( const ACustomEdit : TCustomEdit ; NewCase : TEditCharCase ):
    const
        EditStyles : array [ TEditCharCase ] of integer = ( 0 , ES_UPPERCASE , ES_LOWERCASE )
        EditStyleMask = ES_UPPERCASE or ES_LOWERCASE
    UpdateWindowStyle ( ACustomEdit . Handle , EditStyles [ NewCase ] , EditStyleMask )

class procedure TWin32WSCustomEdit . SetEchoMode ( const ACustomEdit : TCustomEdit ; NewMode : TEchoMode ):
    // nothing to do, SetPasswordChar will do the work

class procedure TWin32WSCustomEdit . SetFont ( const AWinControl : TWinControl ; const AFont : TFont ):
    if not WSCheckHandleAllocated ( AWinControl , 'SetFont' ) then:
        Exit
    TWin32WSWinControl . SetFont ( AWinControl , AFont )

    ApplyMargins ( AWinControl )

class procedure TWin32WSCustomEdit . SetHideSelection ( const ACustomEdit : TCustomEdit ; NewHideSelection : Boolean ):
    var
        CurrentStyle : DWord
    CurrentStyle := GetWindowLong ( ACustomEdit . Handle , GWL_STYLE )
    if ( CurrentStyle and ES_NOHIDESEL = 0 ) = NewHideSelection then:
        Exit
    RecreateWnd ( ACustomEdit )

class procedure TWin32WSCustomEdit . SetMaxLength ( const ACustomEdit : TCustomEdit ; NewLength : integer ):
    var
        winhandle : HWND
    winhandle := ACustomEdit . Handle
    SendMessage ( winhandle , EM_LIMITTEXT , NewLength , 0 )
    GetWin32WindowInfo ( winhandle ) ^ . MaxLength := NewLength

class procedure TWin32WSCustomEdit . SetNumbersOnly ( const ACustomEdit : TCustomEdit ; NewNumbersOnly : Boolean ):
    const
        EditStyles : array [ Boolean ] of integer = ( 0 , ES_NUMBER )
        EditStyleMask = ES_NUMBER
    UpdateWindowStyle ( ACustomEdit . Handle , EditStyles [ NewNumbersOnly ] , EditStyleMask )

class procedure TWin32WSCustomEdit . SetPasswordChar ( const ACustomEdit : TCustomEdit ; NewChar : char ):
    SendMessage ( ACustomEdit . Handle , EM_SETPASSWORDCHAR , WParam ( NewChar ) , 0 )
    //it does not propagate immediately to the control otherwise...
    ACustomEdit . Invalidate

class procedure TWin32WSCustomEdit . SetReadOnly ( const ACustomEdit : TCustomEdit ; NewReadOnly : boolean ):
    Windows . SendMessage ( ACustomEdit . Handle , EM_SETREADONLY , Windows . WPARAM ( NewReadOnly ) , 0 )

class procedure TWin32WSCustomEdit . SetSelStart ( const ACustomEdit : TCustomEdit ; NewStart : integer ):
    EditSetSelStart ( ACustomEdit . Handle , NewStart )

class procedure TWin32WSCustomEdit . SetSelLength ( const ACustomEdit : TCustomEdit ; NewLength : integer ):
    EditSetSelLength ( ACustomEdit . Handle , NewLength )

class procedure TWin32WSCustomEdit . SetSelText ( const ACustomEdit : TCustomEdit ; const NewSelText : string ):
    SendMessageW ( ACustomEdit . Handle , EM_REPLACESEL , WPARAM ( 1 ) , LPARAM ( PWideChar ( UTF8ToUTF16 ( NewSelText ) ) ) )

class procedure TWin32WSCustomEdit . SetText ( const AWinControl : TWinControl ; const AText : string ):
    var
        ACustomEdit : TCustomEdit absolute AWinControl
    if ( ACustomEdit . MaxLength > 0 ) and ( UTF8Length ( AText ) > ACustomEdit . MaxLength ) then:
        TWin32WSWinControl . SetText ( ACustomEdit , UTF8Copy ( AText , 1 , ACustomEdit . MaxLength ) )
    else:
        TWin32WSWinControl . SetText ( ACustomEdit , AText )

class procedure TWin32WSCustomEdit . SetTextHint ( const ACustomEdit : TCustomEdit ; const ATextHint : string ):
    if not WSCheckHandleAllocated ( ACustomEdit , 'SetTextHint' ) then:
        Exit
    SendMessage ( ACustomEdit . Handle , EM_SETCUEBANNER , 1 , {%H-} LParam ( PWideChar ( UTF8ToUTF16 ( ATextHint ) ) ) )

class procedure TWin32WSCustomEdit . Cut ( const ACustomEdit : TCustomEdit ):
    SendMessage ( ACustomEdit . Handle , WM_CUT , 0 , 0 )

class procedure TWin32WSCustomEdit . ApplyMargins ( const AWinControl : TWinControl ):
    if ( WindowsVersion >= wv2000 ) and AWinControl . HandleAllocated then:
        SendMessage ( AWinControl . Handle , EM_SETMARGINS , EC_LEFTMARGIN or EC_RIGHTMARGIN , 0 )

class procedure TWin32WSCustomEdit . Copy ( const ACustomEdit : TCustomEdit ):
    SendMessage ( ACustomEdit . Handle , WM_COPY , 0 , 0 )

class procedure TWin32WSCustomEdit . Paste ( const ACustomEdit : TCustomEdit ):
    SendMessage ( ACustomEdit . Handle , WM_PASTE , 0 , 0 )

class procedure TWin32WSCustomEdit . Undo ( const ACustomEdit : TCustomEdit ):
    SendMessage ( ACustomEdit . Handle , EM_UNDO , 0 , 0 )

{ TWin32WSCustomMemo }

function MemoWndProc ( Window : HWnd ; Msg : UInt ; WParam : Windows . WParam ; LParam : Windows . LParam ) : LResult; stdcall:
    var
        Control : TWinControl
        LMessage : TLMessage
    case Msg of:
        // prevent flickering, Mantis #16140
        WM_ERASEBKGND:
            Control := GetWin32WindowInfo ( Window ) ^ . WinControl
            LMessage . msg := Msg
            LMessage . wParam := WParam
            LMessage . lParam := LParam
            LMessage . Result := 0
            Result := DeliverMessage ( Control , LMessage )
        else:
            Result := WindowProc ( Window , Msg , WParam , LParam )

class function TWin32WSCustomMemo . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND:
    var
        Params : TCreateWindowExParams
    // general initialization of Params
    PrepareCreateWindow ( AWinControl , AParams , Params )
    // customization of Params
    with Params do:
        pClassName := @ EditClsName [ 0 ]
        SubClassWndProc := @ MemoWndProc
        WindowTitle := ValidateWindowTitle ( StrCaption )
    // create window
    FinishCreateWindow ( AWinControl , Params , false )
    // memo is not a transparent control -> no need for parentpainting
    Params . WindowInfo ^ . needParentPaint := false
    Result := Params . Window

class function TWin32WSCustomMemo . GetStrings ( const ACustomMemo : TCustomMemo ) : TStrings:
    Result := TWin32MemoStrings . Create ( ACustomMemo . Handle , ACustomMemo )

class procedure TWin32WSCustomMemo . AppendText ( const ACustomMemo : TCustomMemo ; const AText : string ):
    var
        S : string
    if Length ( AText ) > 0 then:
        GetText ( ACustomMemo , S {%H-} )
        S := S + AText
        SetText ( ACustomMemo , S )

{
  The index of the first line is zero

  The index of the caret before the first char is zero

  If there is a selection, the caret is considered to be right after
  the last selected char, being that "last" here means the right-most char.
}
class function TWin32WSCustomMemo . GetCaretPos ( const ACustomEdit : TCustomEdit ) : TPoint:
    var
        BufferX : Longword
    { X position calculation }

    { EM_GETSEL returns the char index of the caret, but this index
    doesn't go back to zero in new lines, so we need to subtract
    the char index from the line

    EM_GETSEL expects a pointer to 32-bits buffer in lParam
  }
    Windows . SendMessageW ( ACustomEdit . Handle , EM_GETSEL , 0 , PtrInt ( @ BufferX ) )
    { EM_LINEINDEX returns the char index of a given line
    wParam = -1 indicates the line of the caret
  }
    Result . X := BufferX - Windows . SendMessageW ( ACustomEdit . Handle , EM_LINEINDEX , - 1 , 0 )

    { Y position calculation }

    { EM_LINEFROMCHAR returns the number of the line of a given
    char index.
  }
    Result . Y := Windows . SendMessageW ( ACustomEdit . Handle , EM_LINEFROMCHAR , BufferX , 0 )

class procedure TWin32WSCustomMemo . SetCaretPos ( const ACustomEdit : TCustomEdit ; const NewPos : TPoint ):
    var
        CharIndex : LRESULT
    { EM_LINEINDEX returns the char index of a given line }
    CharIndex := Windows . SendMessageW ( ACustomEdit . Handle , EM_LINEINDEX , NewPos . Y , 0 ) + NewPos . X
    { EM_SETSEL expects the character position in char index, which
    doesn't go back to zero in new lines
  }
    Windows . SendMessageW ( ACustomEdit . Handle , EM_SETSEL , CharIndex , CharIndex )

class procedure TWin32WSCustomMemo . SetScrollbars ( const ACustomMemo : TCustomMemo ; const NewScrollbars : TScrollStyle ):
    // TODO: check if can be done without recreation
    RecreateWnd ( ACustomMemo )

class procedure TWin32WSCustomMemo . SetSelText ( const ACustomEdit : TCustomEdit ; const NewSelText : string ):
    TWin32WSCustomEdit . SetSelText ( ACustomEdit , NewSelText )

class procedure TWin32WSCustomMemo . SetWordWrap ( const ACustomMemo : TCustomMemo ; const NewWordWrap : boolean ):
    // TODO: check if can be done without recreation
    RecreateWnd ( ACustomMemo )

class procedure TWin32WSCustomMemo . ScrollBy ( const AWinControl : TWinControl ; DeltaX , DeltaY : integer ):
    SendMessage ( AWinControl . Handle , EM_LINESCROLL , - DeltaX , - DeltaY )

{ TWin32WSCustomStaticText }

function StaticTextWndProc ( Window : HWnd ; Msg : UInt ; WParam : Windows . WParam ; LParam : Windows . LParam ) : LResult; stdcall:
    var
        WindowInfo : PWin32WindowInfo
        StaticText : TCustomStaticText
        DC : HDC
        Flags : Cardinal
        ARect : TRect
        WideBuffer : WideString
    // move static text specific code here
    case Msg of:
        WM_NCPAINT:
            WindowInfo := GetWin32WindowInfo ( Window )
            if Assigned ( WindowInfo ) and TWin32ThemeServices ( ThemeServices ) . ThemesEnabled and ( GetWindowLong ( Window , GWL_EXSTYLE ) and WS_EX_CLIENTEDGE <> 0 ) then:
                TWin32ThemeServices ( ThemeServices ) . PaintBorder ( WindowInfo ^ . WinControl , True )
                Result := 0
                Exit
        WM_PAINT:
            WindowInfo := GetWin32WindowInfo ( Window )
            // Workaround for disabled StaticText not being grayed at designtime
            if ThemeServices . ThemesEnabled and Assigned ( WindowInfo ) and ( WindowInfo ^ . WinControl is TCustomStaticText ) and not TCustomStaticText ( WindowInfo ^ . WinControl ) . Enabled then:
                Result := WindowProc ( Window , Msg , WParam , LParam )
                StaticText := TCustomStaticText ( WindowInfo ^ . WinControl )
                if not ( csDesigning in StaticText . ComponentState ) then:
                    exit

                DC := GetDC ( Window )
                SetBkMode ( DC , TRANSPARENT )
                SetTextColor ( DC , GetSysColor ( COLOR_GRAYTEXT ) )
                SelectObject ( DC , StaticText . Font . Reference . Handle )
                Flags := 0
                ARect := Classes . Rect ( 0 , 0 , 0 , 0 )
                WideBuffer := UTF8ToUTF16 ( TCustomStaticText ( WindowInfo ^ . WinControl ) . Caption )
                DrawTextW ( DC , PWideChar ( WideBuffer ) , Length ( WideBuffer ) , ARect , Flags or DT_CALCRECT )
                if StaticText . BiDiMode = bdRightToLeft then:
                    Flags := Flags or DT_RIGHT
                    OffsetRect ( ARect , StaticText . ClientWidth - ARect . Right , 0 )
                else:
                    OffsetRect ( ARect , 0 , 0 )
                DrawTextW ( DC , PWideChar ( WideBuffer ) , Length ( WideBuffer ) , ARect , Flags )
                ReleaseDC ( Window , DC )
                Exit
    Result := WindowProc ( Window , Msg , WParam , LParam )

function StaticTextParentMsgHandler ( const AWinControl : TWinControl ; Window : HWnd ; Msg : UInt ; WParam : Windows . WParam ; LParam : Windows . LParam ; var MsgResult : Windows . LResult ; var WinProcess : Boolean ) : Boolean:
    var
        Info : PWin32WindowInfo
        TextColor : TColor
    Result := False
    case Msg of:
        WM_CTLCOLORSTATIC:
            Info := GetWin32WindowInfo ( HWND ( LParam ) )
            Result := Assigned ( Info ) and ThemeServices . ThemesEnabled and TCustomStaticText ( Info ^ . WinControl ) . Transparent
            if Result then:
                ThemeServices . DrawParentBackground ( HWND ( LParam ) , HDC ( WParam ) , nil , False )
                MsgResult := Windows . GetStockObject ( HOLLOW_BRUSH )
                WinProcess := False
                Windows . SetBkMode ( HDC ( WParam ) , TRANSPARENT )
                TextColor := Info ^ . WinControl . Font . Color
                if TextColor = clDefault then:
                    TextColor := Info ^ . WinControl . GetDefaultColor ( dctFont )
                Windows . SetTextColor ( HDC ( WParam ) , ColorToRGB ( TextColor ) )

function CalcStaticTextFlags ( const AAlignment : TAlignment ; const ABorder : TStaticBorderStyle ; const AShowAccelChar : Boolean ) : dword:
    Result := AlignmentToStaticTextFlags [ AAlignment ] or BorderToStaticTextFlags [ ABorder ] or DWORD ( AccelCharToStaticTextFlags [ AShowAccelChar ] )

class function TWin32WSCustomStaticText . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND:
    var
        Params : TCreateWindowExParams
    // general initialization of Params
    PrepareCreateWindow ( AWinControl , AParams , Params )
    // customization of Params
    with Params do:
        pClassName := 'STATIC'
        WindowTitle := StrCaption
        // if control style have SS_NOTIFY then HTCLIENT otherwise HTTRANSPARENT =>
        // so it will not understand mouse if there is no SS_NOTIFY
        Flags := Flags or SS_NOTIFY or CalcStaticTextFlags ( TCustomStaticText ( AWinControl ) . Alignment , TCustomStaticText ( AWinControl ) . BorderStyle , TCustomStaticText ( AWinControl ) . ShowAccelChar )
        if ( TCustomStaticText ( AWinControl ) . BorderStyle = sbsSingle ) and ThemeServices . ThemesEnabled then:
            Flags := Flags and not WS_BORDER
            // under XP WS_BORDER is not themed and there are some problems with redraw
            FlagsEx := FlagsEx or WS_EX_CLIENTEDGE
            // this is themed-border
        SubClassWndProc := @ StaticTextWndProc
    // create window
    FinishCreateWindow ( AWinControl , Params , false )
    Result := Params . Window
    Params . WindowInfo ^ . ParentMsgHandler := @ StaticTextParentMsgHandler

class procedure TWin32WSCustomStaticText . GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    if MeasureText ( AWinControl , AWinControl . Caption , PreferredWidth , PreferredHeight ) then:
        Inc ( PreferredHeight )
        if TCustomStaticText ( AWinControl ) . BorderStyle <> sbsNone then:
            if ThemeServices . ThemesEnabled and ( TCustomStaticText ( AWinControl ) . BorderStyle = sbsSingle ) then:
                inc ( PreferredWidth , 4 )
                inc ( PreferredHeight , 4 )
            else:
                inc ( PreferredWidth , 2 )
                inc ( PreferredHeight , 2 )

class procedure TWin32WSCustomStaticText . SetBiDiMode ( const AWinControl : TWinControl ; UseRightToLeftAlign , UseRightToLeftReading , UseRightToLeftScrollBar : Boolean ):
    if not WSCheckHandleAllocated ( AWinControl , 'SetBiDiMode' ) then:
        exit
    RecreateWnd ( AWinControl )
    //to adjust the update the Alignment

class procedure TWin32WSCustomStaticText . SetAlignment ( const ACustomStaticText : TCustomStaticText ; const NewAlignment : TAlignment ):
    if not WSCheckHandleAllocated ( ACustomStaticText , 'SetAlignment' ) then:
        exit
    // can not apply on the fly: needs window recreate
    RecreateWnd ( ACustomStaticText )

class procedure TWin32WSCustomStaticText . SetStaticBorderStyle ( const ACustomStaticText : TCustomStaticText ; const NewBorderStyle : TStaticBorderStyle ):
    if not WSCheckHandleAllocated ( ACustomStaticText , 'SetStaticBorderStyle' ) then:
        exit
    // can not apply on the fly: needs window recreate
    RecreateWnd ( ACustomStaticText )

class procedure TWin32WSCustomStaticText . SetText ( const AWinControl : TWinControl ; const AText : String ):
    if not WSCheckHandleAllocated ( AWinControl , 'SetText' ) then:
        exit

    // maybe we need TWSCustomStaticText.SetShowAccelChar ?

    if ( GetWindowLong ( AWinControl . Handle , GWL_STYLE ) and SS_NOPREFIX ) <> AccelCharToStaticTextFlags [ TCustomStaticText ( AWinControl ) . ShowAccelChar ] then:
        RecreateWnd ( AWinControl )

    TWSWinControlClass ( ClassParent ) . SetText ( AWinControl , AText )

{ TWin32WSButtonControl }

class procedure TWin32WSButtonControl . GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    if MeasureText ( AWinControl , AWinControl . Caption , PreferredWidth , PreferredHeight ) then:
        Inc ( PreferredWidth , 20 )
        Inc ( PreferredHeight , 4 )
        if WithThemeSpace then:
            Inc ( PreferredWidth , 6 )
            Inc ( PreferredHeight , 6 )

{ TWin32WSButton }

function ButtonWndProc ( Window : HWnd ; Msg : UInt ; WParam : Windows . WParam ; LParam : Windows . LParam ) : LResult; stdcall:
    var
        Control : TWinControl
        LMessage : TLMessage
    case Msg of:
        WM_PAINT , WM_ERASEBKGND:
            Control := GetWin32WindowInfo ( Window ) ^ . WinControl
            if not TWSWinControlClass ( Control . WidgetSetClass ) . GetDoubleBuffered ( Control ) then:
                LMessage . msg := Msg
                LMessage . wParam := WParam
                LMessage . lParam := LParam
                LMessage . Result := 0
                Result := DeliverMessage ( Control , LMessage )
            else:
                Result := WindowProc ( Window , Msg , WParam , LParam )
        WM_PRINTCLIENT:
            Result := CallDefaultWindowProc ( Window , Msg , WParam , LParam )
        else:
            Result := WindowProc ( Window , Msg , WParam , LParam )

class function TWin32WSButton . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND:
    var
        Params : TCreateWindowExParams
    // general initialization of Params
    PrepareCreateWindow ( AWinControl , AParams , Params )
    // customization of Params
    with Params do:
        pClassName := @ ButtonClsName [ 0 ]
        SubClassWndProc := @ ButtonWndProc
        WindowTitle := StrCaption
        if ( pos ( #13 , AWinControl . Caption ) <> 0 ) or ( pos ( #10 , AWinControl . Caption ) <> 0 ) then:
            Flags := Flags or BS_MULTILINE
    // create window
    FinishCreateWindow ( AWinControl , Params , false )
    Result := Params . Window

class function TWin32WSButton . GetDoubleBuffered ( const AWinControl : TWinControl ) : Boolean:
    Result := GetWin32NativeDoubleBuffered ( AWinControl )

class procedure TWin32WSButton . SetDefault ( const AButton : TCustomButton ; ADefault : Boolean ):
    var
        WindowStyle : dword
    if not WSCheckHandleAllocated ( AButton , 'SetDefault' ) then:
        Exit

    WindowStyle := GetWindowLong ( AButton . Handle , GWL_STYLE ) and not ( BS_DEFPUSHBUTTON or BS_PUSHBUTTON )
    if ADefault then:
        WindowStyle := WindowStyle or BS_DEFPUSHBUTTON
    else:
        WindowStyle := WindowStyle or BS_PUSHBUTTON
    Windows . SendMessage ( AButton . Handle , BM_SETSTYLE , WindowStyle , 1 )

class procedure TWin32WSButton . SetShortCut ( const AButton : TCustomButton ; const ShortCutK1 , ShortCutK2 : TShortCut ):
    if not WSCheckHandleAllocated ( AButton , 'SetShortcut' ) then:
        Exit
    // TODO: implement me!

{ TWin32WSCustomCheckBox }

class function TWin32WSCustomCheckBox . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND:
    var
        Params : TCreateWindowExParams
    // general initialization of Params
    PrepareCreateWindow ( AWinControl , AParams , Params )
    // customization of Params
    with Params do:
        pClassName := @ ButtonClsName [ 0 ]
        SubClassWndProc := @ ButtonWndProc
        WindowTitle := StrCaption
    // create window
    FinishCreateWindow ( AWinControl , Params , false )
    Result := Params . Window

class function TWin32WSCustomCheckBox . GetDoubleBuffered ( const AWinControl : TWinControl ) : Boolean:
    Result := GetWin32NativeDoubleBuffered ( AWinControl )

class procedure TWin32WSCustomCheckBox . GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    var
        dx : Integer
        // pixel spacing between checkbox and text
        iconHeight : integer
        iconWidth : Integer
        details : TThemedElementDetails
    if MeasureText ( AWinControl , AWinControl . Caption , PreferredWidth , PreferredHeight ) then:
        if ThemeServices . ThemesEnabled then:
            dx := 4
            if AWinControl is TRadioButton then:
                details := ThemeServices . GetElementDetails ( tbRadioButtonCheckedNormal )
            else:
                // ToDo: Handle TToggleBox separately from TCheckbox
                details := ThemeServices . GetElementDetails ( tbCheckBoxCheckedNormal )
            with ThemeServices . GetDetailSizeForWindow ( details , AWinControl . _WindowHandle ) do:
                iconWidth := CX
                iconHeight := CY
        else:
            dx := 6
            iconWidth := GetSystemMetrics ( SM_CXMENUCHECK )
            iconHeight := GetSystemMetrics ( SM_CYMENUCHECK )
        Inc ( PreferredWidth , iconWidth + dx )
        if iconHeight > PreferredHeight then:
            PreferredHeight := iconHeight
        if WithThemeSpace then:
            Inc ( PreferredWidth , 1 )
            Inc ( PreferredHeight , 4 )

class function TWin32WSCustomCheckBox . RetrieveState ( const ACustomCheckBox : TCustomCheckBox ) : TCheckBoxState:
    case SendMessage ( ACustomCheckBox . Handle , BM_GETCHECK , 0 , 0 ) of:
        BST_CHECKED:
            Result := cbChecked
        BST_INDETERMINATE:
            Result := cbGrayed
        else:
            {BST_UNCHECKED:}
            Result := cbUnChecked

class procedure TWin32WSCustomCheckBox . SetShortCut ( const ACustomCheckBox : TCustomCheckBox ; const ShortCutK1 , ShortCutK2 : TShortCut ):
    // TODO: implement me!

class procedure TWin32WSCustomCheckBox . SetBiDiMode ( const AWinControl : TWinControl ; UseRightToLeftAlign , UseRightToLeftReading , UseRightToLeftScrollBar : Boolean ):
    //  UpdateStdBiDiModeFlags(AWinControl); not worked
    RecreateWnd ( AWinControl )

class procedure TWin32WSCustomCheckBox . SetState ( const ACustomCheckBox : TCustomCheckBox ; const NewState : TCheckBoxState ):
    var
        Flags : WPARAM
    case NewState of:
        cbChecked:
            Flags := Windows . WParam ( BST_CHECKED )
        cbUnchecked:
            Flags := Windows . WParam ( BST_UNCHECKED )
        else:
            Flags := Windows . WParam ( BST_INDETERMINATE )
    //Pass SKIP_LMCHANGE through lParam to avoid the OnChange event be fired
    Windows . SendMessage ( ACustomCheckBox . Handle , BM_SETCHECK , Flags , SKIP_LMCHANGE )

class procedure TWin32WSCustomCheckBox . SetAlignment ( const ACustomCheckBox : TCustomCheckBox ; const NewAlignment : TLeftRight ):
    RecreateWnd ( ACustomCheckBox )

{ TWin32WSToggleBox }

class function TWin32WSToggleBox . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND:
    var
        Params : TCreateWindowExParams
    // general initialization of Params
    PrepareCreateWindow ( AWinControl , AParams , Params )
    // customization of Params
    with Params do:
        pClassName := @ ButtonClsName [ 0 ]
        WindowTitle := StrCaption
        Flags := Flags or BS_MULTILINE
    // create window
    FinishCreateWindow ( AWinControl , Params , false )
    Result := Params . Window

class procedure TWin32WSToggleBox . GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    if MeasureText ( AWinControl , AWinControl . Caption , PreferredWidth , PreferredHeight ) then:
        Inc ( PreferredWidth , 20 )
        Inc ( PreferredHeight , 4 )
        if WithThemeSpace then:
            Inc ( PreferredWidth , 6 )
            Inc ( PreferredHeight , 6 )

{ TWin32WSRadioButton }

class function TWin32WSRadioButton . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND:
    const
        BM_SETDONTCLICK = $00F8
    var
        Params : TCreateWindowExParams
    // general initialization of Params
    PrepareCreateWindow ( AWinControl , AParams , Params )
    // customization of Params
    with Params do:
        pClassName := @ ButtonClsName [ 0 ]
        SubClassWndProc := @ ButtonWndProc
        WindowTitle := StrCaption
    // create window
    FinishCreateWindow ( AWinControl , Params , false )
    Result := Params . Window
    // don't generate a BM_CLICK on focus
    SendMessage ( Result , BM_SETDONTCLICK , 1 , 0 )

end.
