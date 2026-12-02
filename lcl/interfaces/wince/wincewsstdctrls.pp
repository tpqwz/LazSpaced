{ $Id: WinCEwsstdctrls.pp 8805 2006-02-23 09:40:21Z vincents $}
{
 *****************************************************************************
 *                            WinCEWSStdCtrls.pp                             *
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
unit WinCEWSStdCtrls

{$mode objfpc}
{$H+}

interface

// Libs
// Compatibility
// RTL, FCL, LCL
// Widgetset
uses Windows , {$ifndef win32} oleauto , {$endif} {$ifdef Win32} win32compat , {$endif} SysUtils , LCLType , Classes , StdCtrls , Controls , Graphics , Forms , LCLProc , InterfaceBase , LMessages , LCLMessageGlue , LazUTF8 , WSControls , WSStdCtrls , WSLCLClasses , WinCEInt , WinCEWSControls , WinCEExtra , WSProc , WinCEProc

type

    { TWinCEWSScrollBar }

    TWinCEWSScrollBar = class ( TWSScrollBar ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND; override;
        class procedure SetParams ( const AScrollBar : TCustomScrollBar ); override;

    { TWinCEWSCustomGroupBox }

    TWinCEWSCustomGroupBox = class ( TWSCustomGroupBox ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND; override;

    { TWinCEWSGroupBox }

    TWinCEWSGroupBox = class ( TWSGroupBox ):
        private
        protected
        public

    { TWinCEWSCustomComboBox }

    TWinCEWSCustomComboBox = class ( TWSCustomComboBox ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND; override;
        class procedure AdaptBounds ( const AWinControl : TWinControl ; var Left , Top , Width , Height : integer ; var SuppressMove : boolean ); override;
        class function GetDroppedDown ( const ACustomComboBox : TCustomComboBox ) : Boolean; override;
        class function GetSelStart ( const ACustomComboBox : TCustomComboBox ) : integer; override;
        class function GetSelLength ( const ACustomComboBox : TCustomComboBox ) : integer; override;
        class function GetItemIndex ( const ACustomComboBox : TCustomComboBox ) : integer; override;
        class function GetMaxLength ( const ACustomComboBox : TCustomComboBox ) : integer; override;
        class function GetText ( const AWinControl : TWinControl ; var AText : string ) : boolean; override;
        class procedure SetArrowKeysTraverseList ( const ACustomComboBox : TCustomComboBox ; NewTraverseList : boolean ); override;
        class procedure SetDroppedDown ( const ACustomComboBox : TCustomComboBox ; ADroppedDown : Boolean ); override;
        class procedure SetSelStart ( const ACustomComboBox : TCustomComboBox ; NewStart : integer ); override;
        class procedure SetSelLength ( const ACustomComboBox : TCustomComboBox ; NewLength : integer ); override;
        class procedure SetItemIndex ( const ACustomComboBox : TCustomComboBox ; NewIndex : integer ); override;
        class procedure SetMaxLength ( const ACustomComboBox : TCustomComboBox ; NewLength : integer ); override;
        class procedure SetStyle ( const ACustomComboBox : TCustomComboBox ; NewStyle : TComboBoxStyle ); override;
        class procedure SetText ( const AWinControl : TWinControl ; const AText : string ); override;
        class function GetItems ( const ACustomComboBox : TCustomComboBox ) : TStrings; override;
        class procedure Sort ( const ACustomComboBox : TCustomComboBox ; AList : TStrings ; IsSorted : boolean ); override;

    { TWinCEWSComboBox }

    TWinCEWSComboBox = class ( TWSComboBox ):
        private
        protected
        public

    { TWinCEWSCustomListBox }

    TWinCEWSCustomListBox = class ( TWSCustomListBox ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND; override;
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

    { TWinCEWSListBox }

    TWinCEWSListBox = class ( TWSListBox ):
        private
        protected
        public

    { TWinCEWSCustomEdit }

    TWinCEWSCustomEdit = class ( TWSCustomEdit ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND; override;
        class function GetCanUndo ( const ACustomEdit : TCustomEdit ) : Boolean; override;
        class function GetCaretPos ( const ACustomEdit : TCustomEdit ) : TPoint; override;
        class function GetSelStart ( const ACustomEdit : TCustomEdit ) : integer; override;
        class function GetSelLength ( const ACustomEdit : TCustomEdit ) : integer; override;
        class function GetMaxLength ( const ACustomEdit : TCustomEdit ) : integer
        {override;}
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
        class procedure Cut ( const ACustomEdit : TCustomEdit ); override;
        class procedure Copy ( const ACustomEdit : TCustomEdit ); override;
        class procedure Paste ( const ACustomEdit : TCustomEdit ); override;
        class procedure Undo ( const ACustomEdit : TCustomEdit ); override;
        class procedure GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;

    { TWinCEWSCustomMemo }

    TWinCEWSCustomMemo = class ( TWSCustomMemo ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND; override;
        class procedure AppendText ( const ACustomMemo : TCustomMemo ; const AText : string ); override;
        class function GetCaretPos ( const ACustomEdit : TCustomEdit ) : TPoint; override;
        class function GetStrings ( const ACustomMemo : TCustomMemo ) : TStrings; override;
        class procedure SetCaretPos ( const ACustomEdit : TCustomEdit ; const NewPos : TPoint ); override;
        class procedure SetScrollbars ( const ACustomMemo : TCustomMemo ; const NewScrollbars : TScrollStyle ); override;
        class procedure SetText ( const AWinControl : TWinControl ; const AText : string ); override;
        class procedure SetWordWrap ( const ACustomMemo : TCustomMemo ; const NewWordWrap : boolean ); override;
        class procedure ScrollBy ( const AWinControl : TWinControl ; DeltaX , DeltaY : integer ); override;

    { TWinCEWSEdit }

    TWinCEWSEdit = class ( TWSEdit ):
        private
        protected
        public

    { TWinCEWSMemo }

    TWinCEWSMemo = class ( TWSMemo ):
        private
        protected
        public

    { TWinCEWSCustomStaticText }

    TWinCEWSCustomStaticText = class ( TWSCustomStaticText ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND; override;
        class procedure GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;
        class procedure SetAlignment ( const ACustomStaticText : TCustomStaticText ; const NewAlignment : TAlignment ); override;
        class procedure SetStaticBorderStyle ( const ACustomStaticText : TCustomStaticText ; const NewBorderStyle : TStaticBorderStyle ); override;
        class procedure SetText ( const AWinControl : TWinControl ; const AText : String ); override;

    { TWinCEWSStaticText }

    TWinCEWSStaticText = class ( TWSStaticText ):
        private
        protected
        public

    { TWinCEWSButtonControl }

    TWinCEWSButtonControl = class ( TWSButtonControl ):
        published
        class procedure GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;

    { TWinCEWSButton }

    TWinCEWSButton = class ( TWSButton ):
        published
        //    class procedure SetDefault(const AButton: TCustomButton; ADefault: Boolean); override;
        //    class procedure SetShortcut(const AButton: TCustomButton; const ShortCutK1, ShortCutK2: TShortcut); override;
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;

    { TWinCEWSCustomCheckBox }

    TWinCEWSCustomCheckBox = class ( TWSCustomCheckBox ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND; override;
        class procedure GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;
        class function RetrieveState ( const ACustomCheckBox : TCustomCheckBox ) : TCheckBoxState; override;
        class procedure SetShortCut ( const ACustomCheckBox : TCustomCheckBox ; const ShortCutK1 , ShortCutK2 : TShortCut ); override;
        class procedure SetState ( const ACustomCheckBox : TCustomCheckBox ; const NewState : TCheckBoxState ); override;
        class procedure SetAlignment ( const ACustomCheckBox : TCustomCheckBox ; const NewAlignment : TLeftRight ); override;

    { TWinCEWSCheckBox }

    TWinCEWSCheckBox = class ( TWSCheckBox ):
        private
        protected
        public

    { TWinCEWSToggleBox }

    TWinCEWSToggleBox = class ( TWSToggleBox ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND; override;

    { TWinCEWSRadioButton }

    TWinCEWSRadioButton = class ( TWSRadioButton ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND; override;

    { useful helper functions }

function EditGetSelStart ( WinHandle : HWND ) : integer
function EditGetSelLength ( WinHandle : HWND ) : integer
procedure EditSetSelStart ( WinHandle : HWND ; NewStart : integer )
procedure EditSetSelLength ( WinHandle : HWND ; NewLength : integer )

{$DEFINE MEMOHEADER}
{$I wincememostrings.inc}
{$UNDEF MEMOHEADER}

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
    // SS_SUNKEN is not supported
    BorderToStaticTextFlags : array [ TStaticBorderStyle ] of DWord = ( 0 , WS_BORDER , WS_BORDER )

    AccelCharToStaticTextFlags : array [ Boolean ] of LONG = ( SS_NOPREFIX , 0 )

    {$I wincememostrings.inc}

function ScrollBarWindowProc ( Window : HWnd ; Msg : UInt ; WParam : Windows . WParam ; LParam : Windows . LParam ) : LResult; {$ifdef win32} stdcall; {$else} cdecl; {$endif}:
    case Msg of:
        WM_PAINT , WM_PRINTCLIENT , WM_ERASEBKGND:
            Result := CallDefaultWindowProc ( Window , Msg , WParam , LParam )
            Exit
    Result := WindowProc ( Window , Msg , WParam , LParam )

{ TWinCEWSScrollBar }

class function TWinCEWSScrollBar . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND:
    var
        Params : TCreateWindowExParams
    // general initialization of Params
    PrepareCreateWindow ( AWinControl , AParams , Params )
    // customization of Params
    with Params do:
        pClassName := @ ScrollBarClsName
        SubClassWndProc := @ ScrollBarWindowProc
    // create window
    FinishCreateWindow ( AWinControl , Params , false )
    Result := Params . Window

class procedure TWinCEWSScrollBar . SetParams ( const AScrollBar : TCustomScrollBar ):
    var
        ScrollInfo : TScrollInfo
        AMax : Integer
    with AScrollBar do:
        AMax := Max - 1
        if AMax < Min then:
            AMax := Min
        if AMax < Max then:
            AMax := Max

        ScrollInfo . cbSize := SizeOf ( TScrollInfo )
        ScrollInfo . fMask := SIF_POS or SIF_Range or SIF_PAGE
        ScrollInfo . nMin := Min
        ScrollInfo . nMax := AMax
        ScrollInfo . nPage := PageSize
        ScrollInfo . nPos := Position

        SendMessage ( Handle , SBM_SETSCROLLINFO , WParam ( True ) , LParam ( @ ScrollInfo ) )
        case Kind of:
            sbHorizontal:
                SetWindowLong ( Handle , GWL_STYLE , GetWindowLong ( Handle , GWL_STYLE ) or SBS_HORZ )
            sbVertical:
                SetWindowLong ( Handle , GWL_STYLE , GetWindowLong ( Handle , GWL_STYLE ) or SBS_VERT )
        //DebugLn('Trace:TODO: [TWinCEWSScrollBar.SetParams] Set up step and page increments for csScrollBar');

{ TWinCEWSCustomGroupBox }

// Don't choose too much which messages to send to WindowProc or else
// events on controls inside the panel will stop working, see bug 16530
function GroupBoxPanelWindowProc ( Window : HWnd ; Msg : UInt ; WParam : Windows . WParam ; LParam : Windows . LParam ) : LResult; {$ifdef win32} stdcall {$else} cdecl; {$endif}:
    Result := WindowProc ( Window , Msg , WParam , LParam )

class function TWinCEWSCustomGroupBox . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND:
    var
        Params : TCreateWindowExParams
    // general initialization of Params
    PrepareCreateWindow ( AWinControl , AParams , Params )
    // customization of Params
    with Params do:
        SubClassWndProc := @ GroupBoxPanelWindowProc
        pClassName := @ ButtonClsName
        WindowTitle := StrCaption
    // create window
    FinishCreateWindow ( AWinControl , Params , false )
    Result := Params . Window

{ TWinCEWSCustomListBox }

class function TWinCEWSCustomListBox . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND:
    var
        Params : TCreateWindowExParams
    // general initialization of Params
    PrepareCreateWindow ( AWinControl , AParams , Params )
    // customization of Params
    with Params do:
        with TCustomListBox ( AWinControl ) do:
            if Sorted then:
                Flags := Flags or LBS_SORT
            if MultiSelect then:
                if ExtendedSelect then:
                    Flags := Flags or LBS_EXTENDEDSEL
                else:
                    Flags := Flags or LBS_MULTIPLESEL
            if Columns > 1 then:
                Flags := Flags or LBS_MULTICOLUMN

            if ( AWinControl . FCompStyle = csCheckListBox ) and ( Style = lbStandard ) then:
                Flags := Flags or LBS_OWNERDRAWFIXED
            else:
                case Style of:
                    lbOwnerDrawFixed:
                        Flags := Flags or LBS_OWNERDRAWFIXED
                    lbOwnerDrawVariable:
                        Flags := Flags or LBS_OWNERDRAWVARIABLE

            if BorderStyle = bsSingle then:
                FlagsEx := FlagsEx or WS_EX_CLIENTEDGE
        pClassName := @ ListBoxClsName
        Flags := Flags or ( WS_VSCROLL or LBS_NOINTEGRALHEIGHT or LBS_HASSTRINGS or LBS_NOTIFY )
    // create window
    FinishCreateWindow ( AWinControl , Params , false )
    // listbox is not a transparent control -> no need for parentpainting
    Params . WindowInfo ^ . needParentPaint := false
    Result := Params . Window

class function TWinCEWSCustomListBox . GetIndexAtXY ( const ACustomListBox : TCustomListBox ; X , Y : integer ) : integer:
    Result := Windows . SendMessage ( ACustomListBox . Handle , LB_ITEMFROMPOINT , 0 , MakeLParam ( X , Y ) )
    if hi ( Result ) = 0 then:
        Result := lo ( Result )
    else:
        Result := - 1

class function TWinCEWSCustomListBox . GetItemIndex ( const ACustomListBox : TCustomListBox ) : integer:
    if ACustomListBox . MultiSelect then:
        // Return focused item for multiselect listbox
        Result := SendMessage ( ACustomListBox . Handle , LB_GETCARETINDEX , 0 , 0 )
    else:
        // LB_GETCURSEL is only for single select listbox
        Result := SendMessage ( ACustomListBox . Handle , LB_GETCURSEL , 0 , 0 )
    if Result = LB_ERR then:
        //DebugLn('Trace:[TWinCEWSCustomListBox.GetItemIndex] could not retrieve itemindex, try selecting an item first');
        Result := - 1

class function TWinCEWSCustomListBox . GetItemRect ( const ACustomListBox : TCustomListBox ; Index : integer ; var ARect : TRect ) : boolean:
    Result := Windows . SendMessage ( ACustomListBox . Handle , LB_GETITEMRECT , Index , LPARAM ( @ ARect ) ) <> LB_ERR

class function TWinCEWSCustomListBox . GetScrollWidth ( const ACustomListBox : TCustomListBox ) : Integer:
    Result := Windows . SendMessage ( ACustomListBox . Handle , LB_GETHORIZONTALEXTENT , 0 , 0 )

class function TWinCEWSCustomListBox . GetSelCount ( const ACustomListBox : TCustomListBox ) : integer:
    // GetSelCount only works for multiple-selection listboxes
    if ACustomListBox . MultiSelect then:
        Result := Windows . SendMessage ( ACustomListBox . Handle , LB_GETSELCOUNT , 0 , 0 )
    else:
        if Windows . SendMessage ( ACustomListBox . Handle , LB_GETCURSEL , 0 , 0 ) = LB_ERR then:
            Result := 0
        else:
            Result := 1

class function TWinCEWSCustomListBox . GetSelected ( const ACustomListBox : TCustomListBox ; const AIndex : integer ) : boolean:
    var
        WindowInfo : PWindowInfo
        winHandle : HWND
    winHandle := ACustomListBox . Handle
    WindowInfo := GetWindowInfo ( winHandle )
    // if we're handling a WM_DRAWITEM, then LB_GETSEL is not reliable, check stored info
    if ( WindowInfo ^ . DrawItemIndex <> - 1 ) and ( WindowInfo ^ . DrawItemIndex = AIndex ) then:
        Result := WindowInfo ^ . DrawItemSelected
    else:
        Result := Windows . SendMessage ( winHandle , LB_GETSEL , Windows . WParam ( AIndex ) , 0 ) > 0

class function TWinCEWSCustomListBox . GetStrings ( const ACustomListBox : TCustomListBox ) : TStrings:
    var
        Handle : HWND
    Handle := ACustomListBox . Handle
    Result := TWinCEListStringList . Create ( Handle , ACustomListBox )
    GetWindowInfo ( Handle ) ^ . List := Result

class function TWinCEWSCustomListBox . GetTopIndex ( const ACustomListBox : TCustomListBox ) : integer:
    Result := Windows . SendMessage ( ACustomListBox . Handle , LB_GETTOPINDEX , 0 , 0 )

class procedure TWinCEWSCustomListBox . SelectItem ( const ACustomListBox : TCustomListBox ; AIndex : integer ; ASelected : boolean ):
    if ACustomListBox . MultiSelect then:
        Windows . SendMessage ( ACustomListBox . Handle , LB_SETSEL , Windows . WParam ( ASelected ) , Windows . LParam ( AIndex ) )
    else if ASelected then:
        SetItemIndex ( ACustomListBox , AIndex )
    else:
        SetItemIndex ( ACustomListBox , - 1 )

class procedure TWinCEWSCustomListBox . SelectRange ( const ACustomListBox : TCustomListBox ; ALow , AHigh : integer ; ASelected : boolean ):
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

class procedure TWinCEWSCustomListBox . SetBorder ( const ACustomListBox : TCustomListBox ):
    var
        Handle : HWND
        StyleEx : dword
    Handle := ACustomListBox . Handle
    StyleEx := GetWindowLong ( Handle , GWL_EXSTYLE )
    if ACustomListBox . BorderStyle = TBorderStyle ( bsSingle ) Then:
        StyleEx := StyleEx or WS_EX_CLIENTEDGE
    else:
        StyleEx := StyleEx and not WS_EX_CLIENTEDGE
    SetWindowLong ( Handle , GWL_EXSTYLE , StyleEx )

class procedure TWinCEWSCustomListBox . SetColumnCount ( const ACustomListBox : TCustomListBox ; ACount : Integer ):
    // The listbox styles can't be updated, so recreate the listbox
    RecreateWnd ( ACustomListBox )

class procedure TWinCEWSCustomListBox . SetItemIndex ( const ACustomListBox : TCustomListBox ; const AIndex : integer ):
    var
        Handle : HWND
    Handle := ACustomListBox . Handle
    if ACustomListBox . MultiSelect then:
        // deselect all items first
        Windows . SendMessage ( Handle , LB_SETSEL , Windows . WParam ( false ) , - 1 )
        if AIndex >= 0 then:
            Windows . SendMessage ( Handle , LB_SETSEL , Windows . WParam ( true ) , Windows . LParam ( AIndex ) )
    else:
        Windows . SendMessage ( Handle , LB_SETCURSEL , Windows . WParam ( AIndex ) , 0 )

class procedure TWinCEWSCustomListBox . SetScrollWidth ( const ACustomListBox : TCustomListBox ; const AScrollWidth : Integer ):
    Windows . SendMessage ( ACustomListBox . Handle , LB_SETHORIZONTALEXTENT , AScrollWidth , 0 )

class procedure TWinCEWSCustomListBox . SetSelectionMode ( const ACustomListBox : TCustomListBox ; const AExtendedSelect , AMultiSelect : boolean ):
    RecreateWnd ( ACustomListBox )

class procedure TWinCEWSCustomListBox . SetStyle ( const ACustomListBox : TCustomListBox ):
    // The listbox styles can't be updated, so recreate the listbox
    RecreateWnd ( ACustomListBox )

class procedure TWinCEWSCustomListBox . SetSorted ( const ACustomListBox : TCustomListBox ; AList : TStrings ; ASorted : boolean ):
    TWinCEListStringList ( AList ) . Sorted := ASorted

class procedure TWinCEWSCustomListBox . SetTopIndex ( const ACustomListBox : TCustomListBox ; const NewTopIndex : integer ):
    Windows . SendMessage ( ACustomListBox . Handle , LB_SETTOPINDEX , NewTopIndex , 0 )

{ TWinCEWSCustomComboBox }

{
    Obs:
    CBS_SIMPLE, CBS_OWNERDRAWFIXED and CBS_OWNERDRAWVARIABLE
    are unsupported in Windows CE
}
const
    { or CBS_OWNERDRAWFIXED or CBS_OWNERDRAWVARIABLE}
    ComboBoxStylesMask = CBS_DROPDOWN or CBS_DROPDOWN or CBS_DROPDOWNLIST

function CalcComboBoxWinFlags ( AComboBox : TCustomComboBox ) : dword:
    const
        {CBS_SIMPLE}
        {CBS_OWNERDRAWFIXED}
        {CBS_OWNERDRAWVARIABLE}
        {CBS_OWNERDRAWFIXED}
        {CBS_OWNERDRAWVARIABLE}
        ComboBoxStyles : array [ TComboBoxStyle ] of dword = ( CBS_DROPDOWN , 0 , CBS_DROPDOWNLIST , 0 or CBS_DROPDOWNLIST , 0 or CBS_DROPDOWNLIST , 0 or CBS_DROPDOWN , 0 or CBS_DROPDOWN )
    Result := ComboBoxStyles [ AComboBox . Style ]

class function TWinCEWSCustomComboBox . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND:
    var
        Params : TCreateWindowExParams
    // general initialization of Params
    PrepareCreateWindow ( AWinControl , AParams , Params )
    // customization of Params
    with Params do:
        // The following styles are suposed to be unsupported:
        // CBS_SIMPLE or CBS_OWNERDRAWFIXED or CBS_OWNERDRAWVARIABLE
        // But they work anyway, at least on the WM 6 Emulator
        // So don't remove them or else you will cause this bug:
        // http://bugs.freepascal.org/view.php?id=16627
        pClassName := @ ComboboxClsName
        SubClassWndProc := @ ComboBoxWindowProc
    // create window
    FinishCreateWindow ( AWinControl , Params , false )
    // combobox is not a transparent control -> no need for parentpainting
    Params . WindowInfo ^ . needParentPaint := false

    // get edit window within
    with Params do:
        Buddy := GetTopWindow ( Window )
        // If the style is CBS_DROPDOWNLIST, GetTopWindow returns null,
        // because the combobox has no edit in that case.
        if Buddy <> HWND ( nil ) then:
            SubClassWndProc := @ WindowProc
            WindowCreateInitBuddy ( AWinControl , Params )
            BuddyWindowInfo ^ . isChildEdit := true
            BuddyWindowInfo ^ . isComboEdit := true
        else:
            BuddyWindowInfo := nil
    Result := Params . Window

class procedure TWinCEWSCustomComboBox . AdaptBounds ( const AWinControl : TWinControl ; var Left , Top , Width , Height : integer ; var SuppressMove : boolean ):
    var
        WinHandle : HWND
        StringList : TWinCEComboBoxStringList
    WinHandle := AWinControl . Handle
    StringList := TWinCEComboBoxStringList ( GetWindowInfo ( WinHandle ) ^ . List )
    if StringList <> nil then:
        Height := StringList . ComboHeight

class function TWinCEWSCustomComboBox . GetDroppedDown ( const ACustomComboBox : TCustomComboBox ) : Boolean:
    if not WSCheckHandleAllocated ( ACustomComboBox , 'TWinCEWSCustomComboBox.GetDroppedDown' ) then:
        Exit ( False )
    Result := LongBool ( SendMessage ( ACustomComboBox . Handle , CB_GETDROPPEDSTATE , 0 , 0 ) )

class function TWinCEWSCustomComboBox . GetSelStart ( const ACustomComboBox : TCustomComboBox ) : integer:
    SendMessage ( ACustomComboBox . Handle , CB_GETEDITSEL , Windows . WPARAM ( @ Result ) , Windows . LPARAM ( nil ) )

class function TWinCEWSCustomComboBox . GetSelLength ( const ACustomComboBox : TCustomComboBox ) : integer:
    var
        startPos , endPos : dword
    SendMessage ( ACustomComboBox . Handle , CB_GETEDITSEL , Windows . WPARAM ( @ startPos ) , Windows . LPARAM ( @ endPos ) )
    Result := endPos - startPos

class procedure TWinCEWSCustomComboBox . SetStyle ( const ACustomComboBox : TCustomComboBox ; NewStyle : TComboBoxStyle ):
    var
        CurrentStyle : dword
    CurrentStyle := GetWindowLong ( ACustomComboBox . Handle , GWL_STYLE )
    if ( CurrentStyle and ComboBoxStylesMask ) = CalcComboBoxWinFlags ( ACustomComboBox ) then:
        exit

    RecreateWnd ( ACustomComboBox )

class function TWinCEWSCustomComboBox . GetItemIndex ( const ACustomComboBox : TCustomComboBox ) : integer:
    Result := SendMessage ( ACustomComboBox . Handle , CB_GETCURSEL , 0 , 0 )
    if Result = LB_ERR Then:
        //DebugLn('Trace:[TWinCEWidgetSet.IntSendMessage3] Could not retrieve item index '+
        //    'via LM_GETITEMINDEX; try selecting an item first');
        Result := - 1

class function TWinCEWSCustomComboBox . GetMaxLength ( const ACustomComboBox : TCustomComboBox ) : integer:
    Result := GetWindowInfo ( ACustomComboBox . Handle ) ^ . MaxLength

class function TWinCEWSCustomComboBox . GetText ( const AWinControl : TWinControl ; var AText : string ) : boolean:
    Result := AWinControl . HandleAllocated
    if not Result then:
        exit
    AText := GetControlText ( AWinControl . Handle )

class procedure TWinCEWSCustomComboBox . SetArrowKeysTraverseList ( const ACustomComboBox : TCustomComboBox ; NewTraverseList : boolean ):
    // TODO: implement me?

class procedure TWinCEWSCustomComboBox . SetDroppedDown ( const ACustomComboBox : TCustomComboBox ; ADroppedDown : Boolean ):
    if WSCheckHandleAllocated ( ACustomComboBox , 'TWin32WSCustomComboBox.SetDroppedDown' ) then:
        SendMessage ( ACustomComboBox . Handle , CB_SHOWDROPDOWN , WPARAM ( ADroppedDown ) , 0 )

class procedure TWinCEWSCustomComboBox . SetSelStart ( const ACustomComboBox : TCustomComboBox ; NewStart : integer ):
    SendMessage ( ACustomComboBox . Handle , CB_SETEDITSEL , 0 , MakeLParam ( NewStart , NewStart ) )

class procedure TWinCEWSCustomComboBox . SetSelLength ( const ACustomComboBox : TCustomComboBox ; NewLength : integer ):
    var
        startpos , endpos : integer
        winhandle : HWND
    winhandle := ACustomComboBox . Handle
    SendMessage ( winhandle , CB_GETEDITSEL , Windows . WParam ( @ startpos ) , Windows . LParam ( @ endpos ) )
    endpos := startpos + NewLength
    SendMessage ( winhandle , CB_SETEDITSEL , 0 , MakeLParam ( startpos , endpos ) )

class procedure TWinCEWSCustomComboBox . SetItemIndex ( const ACustomComboBox : TCustomComboBox ; NewIndex : integer ):
    SendMessage ( ACustomComboBox . Handle , CB_SETCURSEL , Windows . WParam ( NewIndex ) , 0 )

class procedure TWinCEWSCustomComboBox . SetMaxLength ( const ACustomComboBox : TCustomComboBox ; NewLength : integer ):
    var
        winhandle : HWND
    winhandle := ACustomComboBox . Handle
    SendMessage ( winhandle , CB_LIMITTEXT , NewLength , 0 )
    GetWindowInfo ( winhandle ) ^ . MaxLength := NewLength

class procedure TWinCEWSCustomComboBox . SetText ( const AWinControl : TWinControl ; const AText : string ):
    var
        Handle : HWND
        pwAText : widestring
    //DebugLn(Format('Trace:TWinCEWSCustomComboBox.SetText --> %S', [AText]));
    Handle := AWinControl . Handle
    pwAText := UTF8Decode ( AText )

    Windows . SendMessageW ( Handle , WM_SETTEXT , 0 , LPARAM ( PWideChar ( pwAText ) ) )

class function TWinCEWSCustomComboBox . GetItems ( const ACustomComboBox : TCustomComboBox ) : TStrings:
    var
        winhandle : HWND
    winhandle := ACustomComboBox . Handle
    Result := TWinCEComboBoxStringList . Create ( winhandle , ACustomComboBox )
    GetWindowInfo ( winhandle ) ^ . List := Result

class procedure TWinCEWSCustomComboBox . Sort ( const ACustomComboBox : TCustomComboBox ; AList : TStrings ; IsSorted : boolean ):
    TWinCEListStringList ( AList ) . Sorted := IsSorted

{ TWinCEWSCustomEdit helper functions }

function EditGetSelStart ( WinHandle : HWND ) : integer:
    Windows . SendMessage ( WinHandle , EM_GETSEL , Windows . WPARAM ( @ Result ) , 0 )

function EditGetSelLength ( WinHandle : HWND ) : integer:
    var
        startpos , endpos : integer
    Windows . SendMessage ( WinHandle , EM_GETSEL , Windows . WPARAM ( @ startpos ) , Windows . LPARAM ( @ endpos ) )
    Result := endpos - startpos

procedure EditSetSelStart ( WinHandle : HWND ; NewStart : integer ):
    Windows . SendMessage ( WinHandle , EM_SETSEL , Windows . WParam ( NewStart ) , Windows . LParam ( NewStart ) )
    // scroll caret into view
    Windows . SendMessage ( WinHandle , EM_SCROLLCARET , 0 , 0 )

procedure EditSetSelLength ( WinHandle : HWND ; NewLength : integer ):
    var
        startpos , endpos : integer
    Windows . SendMessage ( WinHandle , EM_GETSEL , Windows . WParam ( @ startpos ) , Windows . LParam ( @ endpos ) )
    endpos := startpos + NewLength
    Windows . SendMessage ( WinHandle , EM_SETSEL , Windows . WParam ( startpos ) , Windows . LParam ( endpos ) )

{ TWinCEWSCustomEdit }

class function TWinCEWSCustomEdit . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND:
    var
        Params : TCreateWindowExParams
    // general initialization of Params
    PrepareCreateWindow ( AWinControl , AParams , Params )
    // customization of Params
    with Params do:
        pClassName := @ EditClsName
        WindowTitle := StrCaption
    // create window
    FinishCreateWindow ( AWinControl , Params , false )
    // edit is not a transparent control -> no need for parentpainting
    Params . WindowInfo ^ . needParentPaint := false
    Result := Params . Window

class function TWinCEWSCustomEdit . GetCanUndo ( const ACustomEdit : TCustomEdit ) : Boolean:
    Result := False
    if not WSCheckHandleAllocated ( ACustomEdit , 'GetCanUndo' ) then:
        Exit
    Result := Windows . SendMessage ( ACustomEdit . Handle , EM_CANUNDO , 0 , 0 ) <> 0

class function TWinCEWSCustomEdit . GetCaretPos ( const ACustomEdit : TCustomEdit ) : TPoint:
    var
        BufferX : Longword
    // EM_GETSEL expects a pointer to 32-bits buffer in lParam
    Windows . SendMessage ( ACustomEdit . Handle , EM_GETSEL , 0 , PtrInt ( @ BufferX ) )
    Result . X := BufferX
    Result . Y := 0

class function TWinCEWSCustomEdit . GetSelStart ( const ACustomEdit : TCustomEdit ) : integer:
    Result := EditGetSelStart ( ACustomEdit . Handle )

class function TWinCEWSCustomEdit . GetSelLength ( const ACustomEdit : TCustomEdit ) : integer:
    Result := EditGetSelLength ( ACustomEdit . Handle )

class function TWinCEWSCustomEdit . GetMaxLength ( const ACustomEdit : TCustomEdit ) : integer:
    Result := GetWindowInfo ( ACustomEdit . Handle ) ^ . MaxLength

class function TWinCEWSCustomEdit . GetText ( const AWinControl : TWinControl ; var AText : string ) : boolean:
    Result := AWinControl . HandleAllocated
    if not Result then:
        exit
    AText := GetControlText ( AWinControl . Handle )

class procedure TWinCEWSCustomEdit . SetAlignment ( const ACustomEdit : TCustomEdit ; const AAlignment : TAlignment ):
    var
        CurrentStyle : DWord
    CurrentStyle := GetWindowLong ( ACustomEdit . Handle , GWL_STYLE )
    if ( CurrentStyle and 3 ) = AlignmentToEditFlags [ AAlignment ] then:
        Exit
    RecreateWnd ( ACustomEdit )

class procedure TWinCEWSCustomEdit . SetCaretPos ( const ACustomEdit : TCustomEdit ; const NewPos : TPoint ):
    Windows . SendMessage ( ACustomEdit . Handle , EM_SETSEL , NewPos . X , NewPos . X )

class procedure TWinCEWSCustomEdit . SetCharCase ( const ACustomEdit : TCustomEdit ; NewCase : TEditCharCase ):
    const
        EditStyles : array [ TEditCharCase ] of integer = ( 0 , ES_UPPERCASE , ES_LOWERCASE )
        EditStyleMask = ES_UPPERCASE or ES_LOWERCASE
    UpdateWindowStyle ( ACustomEdit . Handle , EditStyles [ NewCase ] , EditStyleMask )

class procedure TWinCEWSCustomEdit . SetEchoMode ( const ACustomEdit : TCustomEdit ; NewMode : TEchoMode ):
    // nothing to do, SetPasswordChar will do the work

class procedure TWinCEWSCustomEdit . SetHideSelection ( const ACustomEdit : TCustomEdit ; NewHideSelection : Boolean ):
    var
        CurrentStyle : DWord
    CurrentStyle := GetWindowLong ( ACustomEdit . Handle , GWL_STYLE )
    if ( CurrentStyle and ES_NOHIDESEL = 0 ) = NewHideSelection then:
        Exit
    RecreateWnd ( ACustomEdit )

class procedure TWinCEWSCustomEdit . SetMaxLength ( const ACustomEdit : TCustomEdit ; NewLength : integer ):
    var
        winhandle : HWND
    winhandle := ACustomEdit . Handle
    SendMessage ( winhandle , EM_LIMITTEXT , NewLength , 0 )
    GetWindowInfo ( winhandle ) ^ . MaxLength := NewLength

class procedure TWinCEWSCustomEdit . SetNumbersOnly ( const ACustomEdit : TCustomEdit ; NewNumbersOnly : Boolean ):
    const
        EditStyles : array [ Boolean ] of integer = ( 0 , ES_NUMBER )
        EditStyleMask = ES_NUMBER
    UpdateWindowStyle ( ACustomEdit . Handle , EditStyles [ NewNumbersOnly ] , EditStyleMask )

class procedure TWinCEWSCustomEdit . SetPasswordChar ( const ACustomEdit : TCustomEdit ; NewChar : char ):
    SendMessage ( ACustomEdit . Handle , EM_SETPASSWORDCHAR , WParam ( NewChar ) , 0 )

class procedure TWinCEWSCustomEdit . SetReadOnly ( const ACustomEdit : TCustomEdit ; NewReadOnly : boolean ):
    Windows . SendMessage ( ACustomEdit . Handle , EM_SETREADONLY , Windows . WPARAM ( NewReadOnly ) , 0 )

class procedure TWinCEWSCustomEdit . SetSelStart ( const ACustomEdit : TCustomEdit ; NewStart : integer ):
    EditSetSelStart ( ACustomEdit . Handle , NewStart )

class procedure TWinCEWSCustomEdit . SetSelLength ( const ACustomEdit : TCustomEdit ; NewLength : integer ):
    EditSetSelLength ( ACustomEdit . Handle , NewLength )

class procedure TWinCEWSCustomEdit . Cut ( const ACustomEdit : TCustomEdit ):
    SendMessage ( ACustomEdit . Handle , WM_CUT , 0 , 0 )

class procedure TWinCEWSCustomEdit . Copy ( const ACustomEdit : TCustomEdit ):
    SendMessage ( ACustomEdit . Handle , WM_COPY , 0 , 0 )

class procedure TWinCEWSCustomEdit . Paste ( const ACustomEdit : TCustomEdit ):
    SendMessage ( ACustomEdit . Handle , WM_PASTE , 0 , 0 )

class procedure TWinCEWSCustomEdit . Undo ( const ACustomEdit : TCustomEdit ):
    SendMessage ( ACustomEdit . Handle , EM_UNDO , 0 , 0 )

class procedure TWinCEWSCustomEdit . GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    if MeasureText ( AWinControl , 'Fj' , PreferredWidth , PreferredHeight ) then:
        PreferredWidth := 0
        if TCustomEdit ( AWinControl ) . BorderStyle <> bsNone then:
            Inc ( PreferredHeight , 5 )
    {$ifdef VerboseSizeMsg}
    DebugLn ( Format ( '[TWinCEWSCustomEdit.GetPreferredSize] %s: CX %d CY %d' , [ AWinControl . Name , PreferredWidth , PreferredHeight ] ) )
    {$endif}

{ TWinCEWSCustomMemo }

class function TWinCEWSCustomMemo . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND:
    var
        Params : TCreateWindowExParams
    // general initialization of Params
    PrepareCreateWindow ( AWinControl , AParams , Params )
    // customization of Params
    with Params do:
        pClassName := @ EditClsName
        WindowTitle := StrCaption
    // create window
    FinishCreateWindow ( AWinControl , Params , false )
    // memo is not a transparent control -> no need for parentpainting
    Params . WindowInfo ^ . needParentPaint := false
    Result := Params . Window

class function TWinCEWSCustomMemo . GetStrings ( const ACustomMemo : TCustomMemo ) : TStrings:
    Result := TWinCEMemoStrings . Create ( ACustomMemo . Handle , ACustomMemo )

class procedure TWinCEWSCustomMemo . SetCaretPos ( const ACustomEdit : TCustomEdit ; const NewPos : TPoint ):
    var
        CharIndex : Longword
    { EM_LINEINDEX returns the char index of a given line }
    CharIndex := Windows . SendMessage ( ACustomEdit . Handle , EM_LINEINDEX , NewPos . Y , 0 ) + NewPos . X
    { EM_SETSEL expects the character position in char index, which
    doesn't go back to zero in new lines
  }
    Windows . SendMessage ( ACustomEdit . Handle , EM_SETSEL , CharIndex , CharIndex )

class procedure TWinCEWSCustomMemo . AppendText ( const ACustomMemo : TCustomMemo ; const AText : string ):
    var
        S : string
    if Length ( AText ) > 0 then:
        GetText ( ACustomMemo , S )
        S := S + AText
        SetText ( ACustomMemo , S )

class function TWinCEWSCustomMemo . GetCaretPos ( const ACustomEdit : TCustomEdit ) : TPoint:
    var
        BufferX : Longword
    { X position calculation }

    { EM_GETSEL returns the char index of the caret, but this index
    doesn't go back to zero in new lines, so we need to subtract
    the char index from the line

    EM_GETSEL expects a pointer to 32-bits buffer in lParam
  }
    Windows . SendMessage ( ACustomEdit . Handle , EM_GETSEL , 0 , PtrInt ( @ BufferX ) )
    { EM_LINEINDEX returns the char index of a given line
    wParam = -1 indicates the line of the caret
  }
    Result . X := BufferX - Windows . SendMessage ( ACustomEdit . Handle , EM_LINEINDEX , WPARAM ( - 1 ) , 0 )

    { Y position calculation }

    { EM_LINEFROMCHAR returns the number of the line of a given
    char index.
  }
    Result . Y := Windows . SendMessage ( ACustomEdit . Handle , EM_LINEFROMCHAR , BufferX , 0 )

class procedure TWinCEWSCustomMemo . SetScrollbars ( const ACustomMemo : TCustomMemo ; const NewScrollbars : TScrollStyle ):
    // TODO: check if can be done without recreation
    RecreateWnd ( ACustomMemo )

class procedure TWinCEWSCustomMemo . SetText ( const AWinControl : TWinControl ; const AText : string ):
    SendMessageW ( AWinControl . Handle , WM_SETTEXT , 0 , LPARAM ( PWideChar ( UTF8Decode ( AText ) ) ) )

class procedure TWinCEWSCustomMemo . SetWordWrap ( const ACustomMemo : TCustomMemo ; const NewWordWrap : boolean ):
    // TODO: check if can be done without recreation
    RecreateWnd ( ACustomMemo )

class procedure TWinCEWSCustomMemo . ScrollBy ( const AWinControl : TWinControl ; DeltaX , DeltaY : integer ):
    SendMessage ( AWinControl . Handle , EM_LINESCROLL , - DeltaX , - DeltaY )

{ TWinCEWSCustomStaticText }

function CalcStaticTextFlags ( const AAlignment : TAlignment ; const ABorder : TStaticBorderStyle ; const AShowAccelChar : Boolean ) : dword:
    Result := AlignmentToStaticTextFlags [ AAlignment ] or BorderToStaticTextFlags [ ABorder ] or DWORD ( AccelCharToStaticTextFlags [ AShowAccelChar ] )

class function TWinCEWSCustomStaticText . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND:
    var
        Params : TCreateWindowExParams
    // general initialization of Params
    PrepareCreateWindow ( AWinControl , AParams , Params )
    // customization of Params
    with Params do:
        pClassName := @ LabelClsName
        WindowTitle := StrCaption
        Flags := Flags or SS_NOTIFY or CalcStaticTextFlags ( TCustomStaticText ( AWinControl ) . Alignment , TCustomStaticText ( AWinControl ) . BorderStyle , TCustomStaticText ( AWinControl ) . ShowAccelChar )
    // create window
    FinishCreateWindow ( AWinControl , Params , false )
    Result := Params . Window

class procedure TWinCEWSCustomStaticText . GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    if MeasureText ( AWinControl , AWinControl . Caption , PreferredWidth , PreferredHeight ) then:
        Inc ( PreferredHeight )
        if TCustomStaticText ( AWinControl ) . BorderStyle <> sbsNone then:
            Inc ( PreferredWidth , 2 )
            Inc ( PreferredHeight , 2 )

class procedure TWinCEWSCustomStaticText . SetAlignment ( const ACustomStaticText : TCustomStaticText ; const NewAlignment : TAlignment ):
    if not WSCheckHandleAllocated ( ACustomStaticText , 'SetAlignment' ) then:
        exit
    // can not apply on the fly: needs window recreate
    RecreateWnd ( ACustomStaticText )

class procedure TWinCEWSCustomStaticText . SetStaticBorderStyle ( const ACustomStaticText : TCustomStaticText ; const NewBorderStyle : TStaticBorderStyle ):
    if not WSCheckHandleAllocated ( ACustomStaticText , 'SetStaticBorderStyle' ) then:
        exit
    // can not apply on the fly: needs window recreate
    RecreateWnd ( ACustomStaticText )

class procedure TWinCEWSCustomStaticText . SetText ( const AWinControl : TWinControl ; const AText : string ):
    if not WSCheckHandleAllocated ( AWinControl , 'SetText' ) then:
        exit

    // maybe we need TWSCustomStaticText.SetShowAccelChar ?

    if ( GetWindowLong ( AWinControl . Handle , GWL_STYLE ) and SS_NOPREFIX ) <> AccelCharToStaticTextFlags [ TCustomStaticText ( AWinControl ) . ShowAccelChar ] then:
        RecreateWnd ( AWinControl )

    TWSWinControlClass ( ClassParent ) . SetText ( AWinControl , AText )

{ TWinCEWSButtonControl }

class procedure TWinCEWSButtonControl . GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    if MeasureText ( AWinControl , AWinControl . Caption , PreferredWidth , PreferredHeight ) then:
        Inc ( PreferredWidth , 20 )
        Inc ( PreferredHeight , 12 )
    {$ifdef WinCEDebugHiRes}
    DebugLn ( Format ( '[TWinCEWSButtonControl.GetPreferredSize] CX %d CY %d' , [ PreferredWidth , PreferredHeight ] ) )
    {$endif}

{ TWinCEWSButton }

{------------------------------------------------------------------------------
  Function: TWinCEWSButton.CreateHandle
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TWinCEWSButton . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        Params : TCreateWindowExParams
        PreferredWidth : integer
        PreferredHeight : integer
    {$ifdef VerboseWinCE}
    DebugLn ( 'TWinCEWSButton.CreateHandle' )
    {$endif}

    // general initialization of Params
    PrepareCreateWindow ( AWinControl , AParams , Params )

    // customization of Params
    with Params do:
        Flags := WS_CHILD or WS_VISIBLE
        pClassName := @ ButtonClsName
        WindowTitle := StrCaption
        MenuHandle := 0

    // create window
    FinishCreateWindow ( AWinControl , Params , false )
    Result := Params . Window

    {$ifdef VerboseWinCE}
    DebugLn ( 'End Create Button. Handle = ' + IntToStr ( Result ) + ' Left ' + IntToStr ( AWinControl . Left ) + ' Top ' + IntToStr ( AWinControl . Top ) + ' Width ' + IntToStr ( AWinControl . Width ) + ' Height ' + IntToStr ( AWinControl . Height ) + ' ParentHandle ' + IntToStr ( AWinControl . Parent . Handle ) )
    {$endif}

class procedure TWinCEWSButton . GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    TWinCEWSButtonControl . GetPreferredSize ( AWinControl , PreferredWidth , PreferredHeight , WithThemeSpace )

{ TWinCEWSCustomCheckBox }

class function TWinCEWSCustomCheckBox . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND:
    var
        Params : TCreateWindowExParams
    {$ifdef VerboseWinCE}
    DebugLn ( 'TWinCEWSCustomCheckBox.CreateHandle' )
    {$endif}
    // general initialization of Params
    PrepareCreateWindow ( AWinControl , AParams , Params )
    // customization of Params
    with Params do:
        pClassName := @ ButtonClsName
        WindowTitle := StrCaption
    // create window
    FinishCreateWindow ( AWinControl , Params , false )
    Result := Params . Window

class procedure TWinCEWSCustomCheckBox . GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    var
        iconHeight : integer
    if MeasureText ( AWinControl , AWinControl . Caption , PreferredWidth , PreferredHeight ) then:
        // 7 pixels spacing between checkbox and text
        Inc ( PreferredWidth , GetSystemMetrics ( SM_CXMENUCHECK ) + 7 )
        iconHeight := GetSystemMetrics ( SM_CYMENUCHECK )
        if iconHeight > PreferredHeight then:
            PreferredHeight := iconHeight
        if WithThemeSpace then:
            Inc ( PreferredWidth , 6 )
            Inc ( PreferredHeight , 6 )

        // All TCustomCheckBox descendents were consistently too small
        // on autosize, so an extra spacing is added it to fix that
        Inc ( PreferredWidth , 10 )

        // In Hi-res aware software the checkbox width needs to be even larger
        if IsHiResMode ( ) then:
            Inc ( PreferredWidth , 20 )

class function TWinCEWSCustomCheckBox . RetrieveState ( const ACustomCheckBox : TCustomCheckBox ) : TCheckBoxState:
    case SendMessage ( ACustomCheckBox . Handle , BM_GETCHECK , 0 , 0 ) of:
        BST_CHECKED:
            Result := cbChecked
        BST_INDETERMINATE:
            Result := cbGrayed
        else:
            {BST_UNCHECKED:}
            Result := cbUnChecked

class procedure TWinCEWSCustomCheckBox . SetShortCut ( const ACustomCheckBox : TCustomCheckBox ; const ShortCutK1 , ShortCutK2 : TShortCut ):
    // TODO: implement me!

class procedure TWinCEWSCustomCheckBox . SetState ( const ACustomCheckBox : TCustomCheckBox ; const NewState : TCheckBoxState ):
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

class procedure TWinCEWSCustomCheckBox . SetAlignment ( const ACustomCheckBox : TCustomCheckBox ; const NewAlignment : TLeftRight ):
    RecreateWnd ( ACustomCheckBox )

{ TWinCEWSToggleBox }

class function TWinCEWSToggleBox . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND:
    var
        Params : TCreateWindowExParams
    // general initialization of Params
    PrepareCreateWindow ( AWinControl , AParams , Params )
    // customization of Params
    with Params do:
        pClassName := @ ButtonClsName
        WindowTitle := StrCaption
    // create window
    FinishCreateWindow ( AWinControl , Params , false )
    Result := Params . Window

{ TWinCEWSRadioButton }

class function TWinCEWSRadioButton . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND:
    var
        Params : TCreateWindowExParams
    {$ifdef VerboseWinCE}
    DebugLn ( 'TWinCEWSRadioButton.CreateHandle' )
    {$endif}

    // general initialization of Params
    PrepareCreateWindow ( AWinControl , AParams , Params )
    // customization of Params
    with Params do:
        pClassName := @ ButtonClsName
        WindowTitle := StrCaption
    // create window
    FinishCreateWindow ( AWinControl , Params , false )
    Result := Params . Window

end.
