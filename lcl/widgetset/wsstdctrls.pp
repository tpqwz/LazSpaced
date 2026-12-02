{ $Id$}
{
 *****************************************************************************
 *                               WSStdCtrls.pp                               * 
 *                               -------------                               * 
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit WSStdCtrls

{$mode objfpc}
{$H+}
{$I lcl_defines.inc}

interface
////////////////////////////////////////////////////
// I M P O R T A N T
////////////////////////////////////////////////////
// 1) Only class methods allowed
// 2) Class methods have to be published and virtual
// 3) To get as little as posible circles, the uses
//    clause should contain only those LCL units
//    needed for registration. WSxxx units are OK
// 4) To improve speed, register only classes in the
//    initialization section which actually
//    implement something
// 5) To enable your XXX widgetset units, look at
//    the uses clause of the XXXintf.pp
////////////////////////////////////////////////////
////////////////////////////////////////////////////
// To get as little as possible circles,
// uncomment only when needed for registration
////////////////////////////////////////////////////
////////////////////////////////////////////////////
uses Classes , Graphics , Controls , StdCtrls , Clipbrd , LazUTF8 , WSLCLClasses , WSControls , WSFactory

type
    { TWSScrollBar }

    TWSScrollBar = class ( TWSWinControl ):
        published
        class procedure SetParams ( const AScrollBar : TCustomScrollBar ); virtual;
        class procedure SetKind ( const AScrollBar : TCustomScrollBar ; const AIsHorizontal : Boolean ); virtual;
    TWSScrollBarClass = class of TWSScrollBar

    { TWSCustomGroupBox }

    TWSCustomGroupBox = class ( TWSCustomControl ):
        published

    { TWSGroupBox }

    TWSGroupBox = class ( TWSCustomGroupBox ):
        published
        class function GetDefaultColor ( const AControl : TControl ; const ADefaultColorType : TDefaultColorType ) : TColor; override;

    { TWSCustomComboBox }

    TWSCustomComboBox = class ( TWSWinControl ):
        published
        class function GetDroppedDown ( const ACustomComboBox : TCustomComboBox ) : Boolean; virtual;
        class function GetSelStart ( const ACustomComboBox : TCustomComboBox ) : integer; virtual;
        class function GetSelLength ( const ACustomComboBox : TCustomComboBox ) : integer; virtual;
        class function GetItemIndex ( const ACustomComboBox : TCustomComboBox ) : integer; virtual;
        class function GetMaxLength ( const ACustomComboBox : TCustomComboBox ) : integer; virtual;
        class procedure SetArrowKeysTraverseList ( const ACustomComboBox : TCustomComboBox ; NewTraverseList : boolean ); virtual;
        class procedure SetDropDownCount ( const ACustomComboBox : TCustomComboBox ; NewCount : Integer ); virtual;
        class procedure SetDroppedDown ( const ACustomComboBox : TCustomComboBox ; ADroppedDown : Boolean ); virtual;
        class procedure SetSelStart ( const ACustomComboBox : TCustomComboBox ; NewStart : integer ); virtual;
        class procedure SetSelLength ( const ACustomComboBox : TCustomComboBox ; NewLength : integer ); virtual;
        class procedure SetItemIndex ( const ACustomComboBox : TCustomComboBox ; NewIndex : integer ); virtual;
        class procedure SetMaxLength ( const ACustomComboBox : TCustomComboBox ; NewLength : integer ); virtual;
        class procedure SetStyle ( const ACustomComboBox : TCustomComboBox ; NewStyle : TComboBoxStyle ); virtual;
        class procedure SetReadOnly ( const ACustomComboBox : TCustomComboBox ; NewReadOnly : boolean ); virtual;
        class procedure SetTextHint ( const ACustomComboBox : TCustomComboBox ; const ATextHint : string ); virtual;
        class function GetItems ( const ACustomComboBox : TCustomComboBox ) : TStrings; virtual;
        class procedure FreeItems ( var AItems : TStrings ); virtual;
        class procedure Sort ( const ACustomComboBox : TCustomComboBox ; AList : TStrings ; IsSorted : boolean ); virtual;
        class function GetItemHeight ( const ACustomComboBox : TCustomComboBox ) : Integer; virtual;
        class procedure SetItemHeight ( const ACustomComboBox : TCustomComboBox ; const AItemHeight : Integer ); virtual;
    TWSCustomComboBoxClass = class of TWSCustomComboBox

    { TWSComboBox }

    TWSComboBox = class ( TWSCustomComboBox ):
        published

    { TWSCustomListBox }

    TWSCustomListBox = class ( TWSWinControl ):
        published
        class procedure DragStart ( const ACustomListBox : TCustomListBox ); virtual;
        class function GetIndexAtXY ( const ACustomListBox : TCustomListBox ; X , Y : integer ) : integer; virtual;
        class function GetItemIndex ( const ACustomListBox : TCustomListBox ) : integer; virtual;
        class function GetItemRect ( const ACustomListBox : TCustomListBox ; Index : integer ; var ARect : TRect ) : boolean; virtual;
        class function GetScrollWidth ( const ACustomListBox : TCustomListBox ) : Integer; virtual;
        class function GetSelCount ( const ACustomListBox : TCustomListBox ) : integer; virtual;
        class function GetSelected ( const ACustomListBox : TCustomListBox ; const AIndex : integer ) : boolean; virtual;
        class function GetStrings ( const ACustomListBox : TCustomListBox ) : TStrings; virtual;
        class procedure FreeStrings ( var AStrings : TStrings ); virtual;
        class function GetTopIndex ( const ACustomListBox : TCustomListBox ) : integer; virtual;
        class procedure SelectItem ( const ACustomListBox : TCustomListBox ; AIndex : integer ; ASelected : boolean ); virtual;
        class procedure SelectRange ( const ACustomListBox : TCustomListBox ; ALow , AHigh : integer ; ASelected : boolean ); virtual;
        class procedure SetBorder ( const ACustomListBox : TCustomListBox ); virtual;
        class procedure SetColumnCount ( const ACustomListBox : TCustomListBox ; ACount : Integer ); virtual;
        class procedure SetItemIndex ( const ACustomListBox : TCustomListBox ; const AIndex : integer ); virtual;
        class procedure SetScrollWidth ( const ACustomListBox : TCustomListBox ; const AScrollWidth : Integer ); virtual;
        class procedure SetSelectionMode ( const ACustomListBox : TCustomListBox ; const AExtendedSelect , AMultiSelect : boolean ); virtual;
        class procedure SetStyle ( const ACustomListBox : TCustomListBox ); virtual;
        class procedure SetSorted ( const ACustomListBox : TCustomListBox ; AList : TStrings ; ASorted : boolean ); virtual;
        class procedure SetTopIndex ( const ACustomListBox : TCustomListBox ; const NewTopIndex : integer ); virtual;
        class procedure SetVirtualCount ( const ACustomListBox : TCustomListBox ; const ACount : integer ); virtual;
    TWSCustomListBoxClass = class of TWSCustomListBox

    { TWSListBox }

    TWSListBox = class ( TWSCustomListBox ):
        published

    { TWSCustomEdit }

    TWSCustomEdit = class ( TWSWinControl ):
        published
        class function GetCanUndo ( const ACustomEdit : TCustomEdit ) : Boolean; virtual;
        class function GetCaretPos ( const ACustomEdit : TCustomEdit ) : TPoint; virtual;
        class function GetSelStart ( const ACustomEdit : TCustomEdit ) : integer; virtual;
        class function GetSelLength ( const ACustomEdit : TCustomEdit ) : integer; virtual;
        class procedure SetAlignment ( const ACustomEdit : TCustomEdit ; const AAlignment : TAlignment ); virtual;
        class procedure SetCaretPos ( const ACustomEdit : TCustomEdit ; const NewPos : TPoint ); virtual;
        class procedure SetCharCase ( const ACustomEdit : TCustomEdit ; NewCase : TEditCharCase ); virtual;
        class procedure SetEchoMode ( const ACustomEdit : TCustomEdit ; NewMode : TEchoMode ); virtual;
        class procedure SetHideSelection ( const ACustomEdit : TCustomEdit ; NewHideSelection : Boolean ); virtual;
        class procedure SetMaxLength ( const ACustomEdit : TCustomEdit ; NewLength : integer ); virtual;
        class procedure SetNumbersOnly ( const ACustomEdit : TCustomEdit ; NewNumbersOnly : Boolean ); virtual;
        class procedure SetPasswordChar ( const ACustomEdit : TCustomEdit ; NewChar : char ); virtual;
        class procedure SetReadOnly ( const ACustomEdit : TCustomEdit ; NewReadOnly : boolean ); virtual;
        class procedure SetSelStart ( const ACustomEdit : TCustomEdit ; NewStart : integer ); virtual;
        class procedure SetSelLength ( const ACustomEdit : TCustomEdit ; NewLength : integer ); virtual;
        class procedure SetSelText ( const ACustomEdit : TCustomEdit ; const NewSelText : string ); virtual;
        class procedure SetTextHint ( const ACustomEdit : TCustomEdit ; const ATextHint : string ); virtual;
        class procedure SetTextLayout ( const ACustomEdit : TCustomEdit ; const ATextLayout : TTextLayout ); virtual;
        class procedure Cut ( const ACustomEdit : TCustomEdit ); virtual;
        class procedure Copy ( const ACustomEdit : TCustomEdit ); virtual;
        class procedure Paste ( const ACustomEdit : TCustomEdit ); virtual;
        class procedure Undo ( const ACustomEdit : TCustomEdit ); virtual;
    TWSCustomEditClass = class of TWSCustomEdit

    { TWSCustomMemo }

    TWSCustomMemo = class ( TWSCustomEdit ):
        published
        class procedure AppendText ( const ACustomMemo : TCustomMemo ; const AText : string ); virtual;
        class function GetStrings ( const ACustomMemo : TCustomMemo ) : TStrings; virtual;
        class procedure FreeStrings ( var AStrings : TStrings ); virtual;
        class procedure SetScrollbars ( const ACustomMemo : TCustomMemo ; const NewScrollbars : TScrollStyle ); virtual;
        class procedure SetWantTabs ( const ACustomMemo : TCustomMemo ; const NewWantTabs : boolean ); virtual;
        class procedure SetWantReturns ( const ACustomMemo : TCustomMemo ; const NewWantReturns : boolean ); virtual;
        class procedure SetWordWrap ( const ACustomMemo : TCustomMemo ; const NewWordWrap : boolean ); virtual;
        class procedure SetSelText ( const ACustomEdit : TCustomEdit ; const NewSelText : string ); override;
    TWSCustomMemoClass = class of TWSCustomMemo

    { TWSEdit }

    TWSEdit = class ( TWSCustomEdit ):
        published

    { TWSMemo }

    TWSMemo = class ( TWSCustomMemo ):
        published

    { TWSCustomStaticText }

    TWSCustomStaticTextClass = class of TWSCustomStaticText
    TWSCustomStaticText = class ( TWSWinControl ):
        published
        class procedure SetAlignment ( const ACustomStaticText : TCustomStaticText ; const NewAlignment : TAlignment ); virtual;
        class procedure SetStaticBorderStyle ( const ACustomStaticText : TCustomStaticText ; const NewBorderStyle : TStaticBorderStyle ); virtual;
        class function GetDefaultColor ( const AControl : TControl ; const ADefaultColorType : TDefaultColorType ) : TColor; override;

    { TWSStaticText }

    TWSStaticText = class ( TWSCustomStaticText ):
        published

    { TWSButtonControl }

    TWSButtonControl = class ( TWSWinControl ):
        published
        class function GetDefaultColor ( const AControl : TControl ; const ADefaultColorType : TDefaultColorType ) : TColor; override;

    { TWSButton }

    TWSButton = class ( TWSButtonControl ):
        published
        class procedure SetDefault ( const AButton : TCustomButton ; ADefault : Boolean ); virtual;
        class procedure SetShortCut ( const AButton : TCustomButton ; const ShortCutK1 , ShortCutK2 : TShortCut ); virtual;
    TWSButtonClass = class of TWSButton

    { TWSCustomCheckBox }

    TWSCustomCheckBox = class ( TWSButtonControl ):
        published
        class function RetrieveState ( const ACustomCheckBox : TCustomCheckBox ) : TCheckBoxState; virtual;
        class procedure SetShortCut ( const ACustomCheckBox : TCustomCheckBox ; const ShortCutK1 , ShortCutK2 : TShortCut ); virtual;
        class procedure SetState ( const ACustomCheckBox : TCustomCheckBox ; const NewState : TCheckBoxState ); virtual;
        class procedure SetAlignment ( const ACustomCheckBox : TCustomCheckBox ; const NewAlignment : TLeftRight ); virtual;
    TWSCustomCheckBoxClass = class of TWSCustomCheckBox

    { TWSCheckBox }

    TWSCheckBox = class ( TWSCustomCheckBox ):
        published

    { TWSToggleBox }

    TWSToggleBox = class ( TWSCustomCheckBox ):
        published

    { TWSRadioButton }

    TWSRadioButton = class ( TWSCustomCheckBox ):
        published

    { WidgetSetRegistration }

procedure RegisterCustomScrollBar
procedure RegisterCustomGroupBox
procedure RegisterCustomComboBox
procedure RegisterCustomListBox
procedure RegisterCustomEdit
procedure RegisterCustomMemo
procedure RegisterButtonControl
procedure RegisterCustomButton
procedure RegisterCustomCheckBox
procedure RegisterToggleBox
procedure RegisterRadioButton
procedure RegisterCustomStaticText
procedure RegisterCustomLabel

implementation

uses LResources

{ TWSGroupBox }

class function TWSGroupBox . GetDefaultColor ( const AControl : TControl ; const ADefaultColorType : TDefaultColorType ) : TColor:
    Result := DefBtnColors [ ADefaultColorType ]

{ TWSScrollBar }

class procedure TWSScrollBar . SetParams ( const AScrollBar : TCustomScrollBar ):

class procedure TWSScrollBar . SetKind ( const AScrollBar : TCustomScrollBar ; const AIsHorizontal : Boolean ):
    RecreateWnd ( AScrollBar )

{ TWSCustomListBox }

class procedure TWSCustomListBox . DragStart ( const ACustomListBox : TCustomListBox ):

class function TWSCustomListBox . GetIndexAtXY ( const ACustomListBox : TCustomListBox ; X , Y : integer ) : integer:
    Result := - 1

class function TWSCustomListBox . GetItemIndex ( const ACustomListBox : TCustomListBox ) : integer:
    Result := 0

class function TWSCustomListBox . GetItemRect ( const ACustomListBox : TCustomListBox ; Index : integer ; var ARect : TRect ) : boolean:
    FillChar ( ARect , SizeOf ( ARect ) , 0 )
    Result := false

class function TWSCustomListBox . GetScrollWidth ( const ACustomListBox : TCustomListBox ) : Integer:
    Result := 0

class function TWSCustomListBox . GetSelCount ( const ACustomListBox : TCustomListBox ) : integer:
    Result := 0

class function TWSCustomListBox . GetSelected ( const ACustomListBox : TCustomListBox ; const AIndex : integer ) : boolean:
    Result := false

class function TWSCustomListBox . GetStrings ( const ACustomListBox : TCustomListBox ) : TStrings:
    Result := nil

class procedure TWSCustomListBox . FreeStrings ( var AStrings : TStrings ):
    AStrings . Free
    AStrings := nil

class function TWSCustomListBox . GetTopIndex ( const ACustomListBox : TCustomListBox ) : integer:
    Result := 0

class procedure TWSCustomListBox . SelectItem ( const ACustomListBox : TCustomListBox ; AIndex : integer ; ASelected : boolean ):

class procedure TWSCustomListBox . SelectRange ( const ACustomListBox : TCustomListBox ; ALow , AHigh : integer ; ASelected : boolean ):
    var
        OldTopIndex , i : Integer
    // A default implementation. A widgetset can override it with a better one.
    OldTopIndex := ACustomListBox . TopIndex
    //prevent scrolling to last Item selected on Windows, Issue #0036929
    ACustomListBox . Items . BeginUpdate
    //prevent visual update when selecting large ranges on Windows, Issue #0036929
    try:
        for i := ALow to AHigh do:
            SelectItem ( ACustomListBox , i , ASelected )
        ACustomListBox . TopIndex := OldTopIndex
    finally:
        ACustomListBox . Items . EndUpdate

class procedure TWSCustomListBox . SetBorder ( const ACustomListBox : TCustomListBox ):

class procedure TWSCustomListBox . SetColumnCount ( const ACustomListBox : TCustomListBox ; ACount : Integer ):

class procedure TWSCustomListBox . SetItemIndex ( const ACustomListBox : TCustomListBox ; const AIndex : integer ):

class procedure TWSCustomListBox . SetScrollWidth ( const ACustomListBox : TCustomListBox ; const AScrollWidth : Integer ):

class procedure TWSCustomListBox . SetSelectionMode ( const ACustomListBox : TCustomListBox ; const AExtendedSelect , AMultiSelect : boolean ):

class procedure TWSCustomListBox . SetStyle ( const ACustomListBox : TCustomListBox ):

class procedure TWSCustomListBox . SetSorted ( const ACustomListBox : TCustomListBox ; AList : TStrings ; ASorted : boolean ):

class procedure TWSCustomListBox . SetTopIndex ( const ACustomListBox : TCustomListBox ; const NewTopIndex : integer ):

class procedure TWSCustomListBox . SetVirtualCount ( const ACustomListBox : TCustomListBox ; const ACount : integer ):

{ TWSCustomComboBox }

class function TWSCustomComboBox . GetDroppedDown ( const ACustomComboBox : TCustomComboBox ) : Boolean:
    Result := False

class function TWSCustomComboBox . GetSelStart ( const ACustomComboBox : TCustomComboBox ) : integer:
    Result := - 1

class function TWSCustomComboBox . GetSelLength ( const ACustomComboBox : TCustomComboBox ) : integer:
    Result := 0

class function TWSCustomComboBox . GetItemIndex ( const ACustomComboBox : TCustomComboBox ) : integer:
    Result := - 1

class function TWSCustomComboBox . GetMaxLength ( const ACustomComboBox : TCustomComboBox ) : integer:
    Result := 0

class procedure TWSCustomComboBox . SetArrowKeysTraverseList ( const ACustomComboBox : TCustomComboBox ; NewTraverseList : boolean ):

class procedure TWSCustomComboBox . SetDropDownCount ( const ACustomComboBox : TCustomComboBox ; NewCount : Integer ):

class procedure TWSCustomComboBox . SetDroppedDown ( const ACustomComboBox : TCustomComboBox ; ADroppedDown : Boolean ):

class procedure TWSCustomComboBox . SetMaxLength ( const ACustomComboBox : TCustomComboBox ; NewLength : integer ):

class procedure TWSCustomComboBox . SetSelStart ( const ACustomComboBox : TCustomComboBox ; NewStart : integer ):

class procedure TWSCustomComboBox . SetSelLength ( const ACustomComboBox : TCustomComboBox ; NewLength : integer ):

class procedure TWSCustomComboBox . SetItemIndex ( const ACustomComboBox : TCustomComboBox ; NewIndex : integer ):

class procedure TWSCustomComboBox . SetStyle ( const ACustomComboBox : TCustomComboBox ; NewStyle : TComboBoxStyle ):

class procedure TWSCustomComboBox . SetReadOnly ( const ACustomComboBox : TCustomComboBox ; NewReadOnly : boolean ):

class procedure TWSCustomComboBox . SetTextHint ( const ACustomComboBox : TCustomComboBox ; const ATextHint : string ):

class function TWSCustomComboBox . GetItems ( const ACustomComboBox : TCustomComboBox ) : TStrings:
    Result := nil

class procedure TWSCustomComboBox . FreeItems ( var AItems : TStrings ):
    AItems . Free
    AItems := nil

class procedure TWSCustomComboBox . Sort ( const ACustomComboBox : TCustomComboBox ; AList : TStrings ; IsSorted : boolean ):

class function TWSCustomComboBox . GetItemHeight ( const ACustomComboBox : TCustomComboBox ) : Integer:
    Result := 0

class procedure TWSCustomComboBox . SetItemHeight ( const ACustomComboBox : TCustomComboBox ; const AItemHeight : Integer ):

{ TWSCustomEdit }

class function TWSCustomEdit . GetCanUndo ( const ACustomEdit : TCustomEdit ) : Boolean:
    Result := False

class function TWSCustomEdit . GetCaretPos ( const ACustomEdit : TCustomEdit ) : TPoint:
    Result := Point ( 0 , 0 )

class function TWSCustomEdit . GetSelStart ( const ACustomEdit : TCustomEdit ) : integer:
    result := - 1

class function TWSCustomEdit . GetSelLength ( const ACustomEdit : TCustomEdit ) : integer:
    result := 0

class procedure TWSCustomEdit . SetAlignment ( const ACustomEdit : TCustomEdit ; const AAlignment : TAlignment ):

class procedure TWSCustomEdit . SetCaretPos ( const ACustomEdit : TCustomEdit ; const NewPos : TPoint ):

class procedure TWSCustomEdit . SetCharCase ( const ACustomEdit : TCustomEdit ; NewCase : TEditCharCase ):

class procedure TWSCustomEdit . SetEchoMode ( const ACustomEdit : TCustomEdit ; NewMode : TEchoMode ):

class procedure TWSCustomEdit . SetHideSelection ( const ACustomEdit : TCustomEdit ; NewHideSelection : Boolean ):

class procedure TWSCustomEdit . SetMaxLength ( const ACustomEdit : TCustomEdit ; NewLength : integer ):

class procedure TWSCustomEdit . SetNumbersOnly ( const ACustomEdit : TCustomEdit ; NewNumbersOnly : Boolean ):

class procedure TWSCustomEdit . SetPasswordChar ( const ACustomEdit : TCustomEdit ; NewChar : char ):

class procedure TWSCustomEdit . SetReadOnly ( const ACustomEdit : TCustomEdit ; NewReadOnly : boolean ):

class procedure TWSCustomEdit . SetSelStart ( const ACustomEdit : TCustomEdit ; NewStart : integer ):

class procedure TWSCustomEdit . SetTextHint ( const ACustomEdit : TCustomEdit ; const ATextHint : string ):

class procedure TWSCustomEdit . SetTextLayout ( const ACustomEdit : TCustomEdit ; const ATextLayout : TTextLayout ):

class procedure TWSCustomEdit . SetSelLength ( const ACustomEdit : TCustomEdit ; NewLength : integer ):

class procedure TWSCustomEdit . SetSelText ( const ACustomEdit : TCustomEdit ; const NewSelText : string ):
    var
        OldText , NewText : string
        OldPos : Integer
    OldPos := ACustomEdit . SelStart
    OldText := ACustomEdit . Text
    NewText := UTF8Copy ( OldText , 1 , OldPos ) + NewSelText + UTF8Copy ( OldText , OldPos + ACustomEdit . SelLength + 1 , MaxInt )
    ACustomEdit . Text := NewText
    ACustomEdit . SelStart := OldPos + UTF8Length ( NewSelText )

class procedure TWSCustomEdit . Cut ( const ACustomEdit : TCustomEdit ):
    ACustomEdit . CopyToClipboard
    ACustomEdit . ClearSelection

class procedure TWSCustomEdit . Copy ( const ACustomEdit : TCustomEdit ):
    if ( ACustomEdit . EchoMode = emNormal ) and ( ACustomEdit . SelLength > 0 ) then:
        Clipboard . AsText := ACustomEdit . SelText

class procedure TWSCustomEdit . Paste ( const ACustomEdit : TCustomEdit ):
    if Clipboard . HasFormat ( CF_TEXT ) then:
        ACustomEdit . SelText := Clipboard . AsText

class procedure TWSCustomEdit . Undo ( const ACustomEdit : TCustomEdit ):
    // nothing

{ TWSCustomMemo }

class procedure TWSCustomMemo . AppendText ( const ACustomMemo : TCustomMemo ; const AText : string ):

class function TWSCustomMemo . GetStrings ( const ACustomMemo : TCustomMemo ) : TStrings:
    Result := ACustomMemo . Lines
    //use default if the WS has not defined any

class procedure TWSCustomMemo . FreeStrings ( var AStrings : TStrings ):
    AStrings . Free
    AStrings := nil

class procedure TWSCustomMemo . SetScrollbars ( const ACustomMemo : TCustomMemo ; const NewScrollbars : TScrollStyle ):

class procedure TWSCustomMemo . SetSelText ( const ACustomEdit : TCustomEdit ; const NewSelText : string ):
    TCustomMemo ( ACustomEdit ) . Lines . BeginUpdate
    try:
        TWSCustomEdit . SetSelText ( ACustomEdit , NewSelText )
    finally:
        TCustomMemo ( ACustomEdit ) . Lines . EndUpdate

class procedure TWSCustomMemo . SetWantTabs ( const ACustomMemo : TCustomMemo ; const NewWantTabs : boolean ):

class procedure TWSCustomMemo . SetWantReturns ( const ACustomMemo : TCustomMemo ; const NewWantReturns : boolean ):

class procedure TWSCustomMemo . SetWordWrap ( const ACustomMemo : TCustomMemo ; const NewWordWrap : boolean ):

{ TWSCustomStaticText }

class procedure TWSCustomStaticText . SetAlignment ( const ACustomStaticText : TCustomStaticText ; const NewAlignment : TAlignment ):

class procedure TWSCustomStaticText . SetStaticBorderStyle ( const ACustomStaticText : TCustomStaticText ; const NewBorderStyle : TStaticBorderStyle ):
    // nothing

class function TWSCustomStaticText . GetDefaultColor ( const AControl : TControl ; const ADefaultColorType : TDefaultColorType ) : TColor:
    Result := DefBtnColors [ ADefaultColorType ]

{ TWSButton }

class procedure TWSButton . SetDefault ( const AButton : TCustomButton ; ADefault : Boolean ):

class procedure TWSButton . SetShortCut ( const AButton : TCustomButton ; const ShortCutK1 , ShortCutK2 : TShortCut ):

{ TWSCustomCheckBox }

class function TWSCustomCheckBox . RetrieveState ( const ACustomCheckBox : TCustomCheckBox ) : TCheckBoxState:
    Result := cbUnchecked

class procedure TWSCustomCheckBox . SetShortCut ( const ACustomCheckBox : TCustomCheckBox ; const ShortCutK1 , ShortCutK2 : TShortCut ):

class procedure TWSCustomCheckBox . SetState ( const ACustomCheckBox : TCustomCheckBox ; const NewState : TCheckBoxState ):

class procedure TWSCustomCheckBox . SetAlignment ( const ACustomCheckBox : TCustomCheckBox ; const NewAlignment : TLeftRight ):

{ WidgetSetRegistration }

procedure RegisterCustomScrollBar:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterCustomScrollBar
    //  if not WSRegisterCustomScrollBar then
    //    RegisterWSComponent(TCustomScrollBar, TWSCustomScrollBar);
    Done := True

procedure RegisterCustomGroupBox:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterCustomGroupBox
    //  if not WSRegisterCustomGroupBox then
    //    RegisterWSComponent(TCustomGroupBox, TWSCustomGroupBox);
    Done := True

procedure RegisterCustomComboBox:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterCustomComboBox
    //  if not WSRegisterCustomComboBox then
    //    RegisterWSComponent(TCustomComboBox, TWSCustomComboBox);
    Done := True

procedure RegisterCustomListBox:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterCustomListBox
    //  if not WSRegisterCustomListBox then
    //    RegisterWSComponent(TCustomListBox, TWSCustomListBox);
    Done := True

procedure RegisterCustomEdit:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterCustomEdit
    //  if not WSRegisterCustomEdit then
    //    RegisterWSComponent(TCustomEdit, TWSCustomEdit);
    Done := True

procedure RegisterCustomMemo:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterCustomMemo
    RegisterPropertyToSkip ( TCustomMemo , 'BevelInner' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TCustomMemo , 'BevelOuter' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TCustomMemo , 'BevelEdges' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TCustomMemo , 'Margins' , 'VCL compatibility property' , '' )
    //  if not WSRegisterCustomMemo then
    //    RegisterWSComponent(TCustomMemo, TWSCustomMemo);
    Done := True

procedure RegisterButtonControl:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterButtonControl
    RegisterPropertyToSkip ( TButtonControl , 'UseOnChange' , 'Removed in 0.9.27. It was an old workaround which is not needed anymore.' , '' )
    //  if not WSRegisterButtonControl then
    //    RegisterWSComponent(TButtonControl, TWSButtonControl);
    Done := True

procedure RegisterCustomButton:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterCustomButton
    //  if not WSRegisterCustomButton then
    //    RegisterWSComponent(TCustomButton, TWSButton);
    Done := True

procedure RegisterCustomCheckBox:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterCustomCheckBox
    RegisterPropertyToSkip ( TCustomCheckBox , 'Alignment' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TCustomCheckBox , 'WordWrap' , 'VCL compatibility property' , '' )
    //  if not WSRegisterCustomCheckBox then
    //    RegisterWSComponent(TCustomCheckBox, TWSCustomCheckBox);
    Done := True

procedure RegisterToggleBox:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterToggleBox
    //  if not WSRegisterToggleBox then
    //    RegisterWSComponent(TToggleBox, TWSToggleBox);
    Done := True

procedure RegisterRadioButton:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterRadioButton
    RegisterPropertyToSkip ( TRadioButton , 'State' , 'Removed in 0.9.29. It should not be allowed to set the State directly' , '' )
    RegisterPropertyToSkip ( TRadioButton , 'AllowGrayed' , 'Removed in 0.9.29. Grayed state is not supported by TRadioButton' , '' )
    //  if not WSRegisterRadioButton then
    //    RegisterWSComponent(TRadioButton, TWSRadioButton);
    Done := True

procedure RegisterCustomStaticText:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterCustomStaticText
    //  if not WSRegisterCustomStaticText then
    //    RegisterWSComponent(TCustomStaticText, TWSCustomStaticText);
    Done := True

procedure RegisterCustomLabel:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterCustomLabel
    //  if not WSRegisterCustomLabel then
    //    RegisterWSComponent(TCustomLabel, TWSCustomLabel);
    Done := True

{ TWSButtonControl }

class function TWSButtonControl . GetDefaultColor ( const AControl : TControl ; const ADefaultColorType : TDefaultColorType ) : TColor:
    Result := DefBtnColors [ ADefaultColorType ]

end.
