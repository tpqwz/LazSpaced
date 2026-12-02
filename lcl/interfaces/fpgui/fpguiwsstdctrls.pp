{ $Id: FpGuiwsstdctrls.pp 5319 2004-03-17 20:11:29Z marc $}
{
 *****************************************************************************
 *                              FpGuiWSStdCtrls.pp                              * 
 *                              ---------------                              * 
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.LCL, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit FpGuiWSStdCtrls

{$mode objfpc}
{$H+}

interface

// Bindings
// LCL
// Widgetset
uses fpguiwsprivate , Classes , StdCtrls , Controls , LCLType , sysutils , Forms , WSStdCtrls , WSLCLClasses

type

    { TFpGuiWSScrollBar }

    TFpGuiWSScrollBar = class ( TWSScrollBar ):
        private
        protected
        class procedure intfSetParams ( APrivate : TFPGUIPrivateScrollBar ; AScrollBar : TCustomScrollBar )
        public
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure DestroyHandle ( const AWinControl : TWinControl ); override;
        class procedure SetParams ( const AScrollBar : TCustomScrollBar ); override;
        class procedure SetKind ( const AScrollBar : TCustomScrollBar ; const AIsHorizontal : Boolean ); override;

    { TFpGuiWSCustomGroupBox }

    TFpGuiWSCustomGroupBox = class ( TWSCustomGroupBox ):
        private
        protected
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure DestroyHandle ( const AWinControl : TWinControl ); override;

    { TFpGuiWSGroupBox }

    TFpGuiWSGroupBox = class ( TWSCustomGroupBox ):
        private
        protected
        public

    { TFpGuiWSCustomComboBox }

    TFpGuiWSCustomComboBox = class ( TWSCustomComboBox ):
        private
        protected
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        {    class function  GetSelStart(const ACustomComboBox: TCustomComboBox): integer; override;
    class function  GetSelLength(const ACustomComboBox: TCustomComboBox): integer; override;}
        class procedure DestroyHandle ( const AWinControl : TWinControl ); override;
        {    class function  GetMaxLength(const ACustomComboBox: TCustomComboBox): integer; override;

    class procedure SetArrowKeysTraverseList(const ACustomComboBox: TCustomComboBox;
      NewTraverseList: boolean); virtual;
    class procedure SetDroppedDown(const ACustomComboBox: TCustomComboBox;
                                     ADroppedDown: Boolean); override;
    class procedure SetSelStart(const ACustomComboBox: TCustomComboBox; NewStart: integer); override;
    class procedure SetSelLength(const ACustomComboBox: TCustomComboBox; NewLength: integer); override;}
        class function GetItemIndex ( const ACustomComboBox : TCustomComboBox ) : integer; override;
        {    class procedure SetMaxLength(const ACustomComboBox: TCustomComboBox; NewLength: integer); override;
    class procedure SetStyle(const ACustomComboBox: TCustomComboBox; NewStyle: TComboBoxStyle); override;
    class procedure SetReadOnly(const ACustomComboBox: TCustomComboBox; NewReadOnly: boolean); override;}
        class procedure SetItemIndex ( const ACustomComboBox : TCustomComboBox ; NewIndex : integer ); override;
        class function GetItems ( const ACustomComboBox : TCustomComboBox ) : TStrings; override;
        class procedure FreeItems ( var AItems : TStrings ); override;

    { TFpGuiWSComboBox }

    TFpGuiWSComboBox = class ( TWSComboBox ):
        private
        protected
        public

    { TFpGuiWSCustomListBox }

    TFpGuiWSCustomListBox = class ( TWSCustomListBox ):
        private
        protected
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class function GetStrings ( const ACustomListBox : TCustomListBox ) : TStrings; override;
        class procedure FreeStrings ( var AStrings : TStrings ); override;
        class procedure SetItemIndex ( const ACustomListBox : TCustomListBox ; const AIndex : integer ); override;
        class function GetItemIndex ( const ACustomListBox : TCustomListBox ) : integer; override;
        class procedure SetBorderStyle ( const AWinControl : TWinControl ; const ABorderStyle : TBorderStyle ); override;

    { TFpGuiWSListBox }

    TFpGuiWSListBox = class ( TWSListBox ):
        private
        protected
        public

    { TFpGuiWSCustomEdit }

    TFpGuiWSCustomEdit = class ( TWSCustomEdit ):
        private
        protected
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        public

    { TFpGuiWSCustomMemo }

    TFpGuiWSCustomMemo = class ( TWSCustomMemo ):
        private
        protected
        published
        {    class procedure AppendText(const ACustomMemo: TCustomMemo; const AText: string); override;
    class procedure SetAlignment(const ACustomMemo: TCustomMemo; const AAlignment: TAlignment); override;}
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class function GetStrings ( const ACustomMemo : TCustomMemo ) : TStrings; override;
        class procedure FreeStrings ( var AStrings : TStrings ); override;

    { TFpGuiWSEdit }

    TFpGuiWSEdit = class ( TWSEdit ):
        private
        protected
        public

    { TFpGuiWSMemo }

    TFpGuiWSMemo = class ( TWSMemo ):
        private
        protected
        public

    { TFpGuiWSButtonControl }

    TFpGuiWSButtonControl = class ( TWSButtonControl ):
        private
        protected
        public

    { TFpGuiWSButton }

    TFpGuiWSButton = class ( TWSButton ):
        private
        protected
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure DestroyHandle ( const AWinControl : TWinControl ); override;
        class procedure Invalidate ( const AWinControl : TWinControl ); override;
        class function GetText ( const AWinControl : TWinControl ; var AText : String ) : Boolean; override;
        class procedure SetText ( const AWinControl : TWinControl ; const AText : String ); override;
        class procedure SetDefault ( const AButton : TCustomButton ; ADefault : Boolean ); override;

    { TFpGuiWSCustomCheckBox }

    TFpGuiWSCustomCheckBox = class ( TWSCustomCheckBox ):
        private
        protected
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure DestroyHandle ( const AWinControl : TWinControl ); override;
        class function RetrieveState ( const ACustomCheckBox : TCustomCheckBox ) : TCheckBoxState; override;
        class procedure SetState ( const ACustomCheckBox : TCustomCheckBox ; const NewState : TCheckBoxState ); override;
        class function GetText ( const AWinControl : TWinControl ; var AText : String ) : Boolean; override;
        class procedure SetText ( const AWinControl : TWinControl ; const AText : String ); override;

    { TFpGuiWSCheckBox }

    TFpGuiWSCheckBox = class ( TWSCheckBox ):
        private
        protected
        public

    { TFpGuiWSToggleBox }

    TFpGuiWSToggleBox = class ( TWSToggleBox ):
        private
        protected
        public

    { TFpGuiWSRadioButton }

    TFpGuiWSRadioButton = class ( TWSRadioButton ):
        private
        protected
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure DestroyHandle ( const AWinControl : TWinControl ); override;
        class function RetrieveState ( const ACustomCheckBox : TCustomCheckBox ) : TCheckBoxState; override;
        class procedure SetState ( const ACustomCheckBox : TCustomCheckBox ; const NewState : TCheckBoxState ); override;
        class function GetText ( const AWinControl : TWinControl ; var AText : String ) : Boolean; override;
        class procedure SetText ( const AWinControl : TWinControl ; const AText : String ); override;
        class procedure GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;

    { TFpGuiWSCustomStaticText }

    TFpGuiWSCustomStaticText = class ( TWSCustomStaticText ):
        private
        protected
        public
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure DestroyHandle ( const AWinControl : TWinControl ); override;
        class procedure SetAlignment ( const ACustomStaticText : TCustomStaticText ; const NewAlignment : TAlignment ); override;

    { TFpGuiWSStaticText }

    TFpGuiWSStaticText = class ( TWSStaticText ):
        private
        protected
        public

implementation

uses fpg_combobox , fpg_editcombo , fpg_checkbox , fpg_radiobutton , fpg_listbox

{ TFpGuiWSCustomStaticText }

class function TFpGuiWSCustomStaticText . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        PrivateWidget : TFPGUIPrivateStaticText
    Result := TLCLHandle ( TFPGUIPrivateStaticText . Create ( AWinControl , AParams ) )
    PrivateWidget := TFPGUIPrivateStaticText ( Result )
    case TCustomStaticText ( AWinControl ) . Alignment of:
        taLeftJustify:
            PrivateWidget . StaticText . Alignment := taLeftJustify
        taRightJustify:
            PrivateWidget . StaticText . Alignment := taRightJustify
        taCenter:
            PrivateWidget . StaticText . Alignment := taCenter

class procedure TFpGuiWSCustomStaticText . DestroyHandle ( const AWinControl : TWinControl ):
    TFPGUIPrivateStaticText ( AWinControl . Handle ) . Free
    AWinControl . Handle := 0

class procedure TFpGuiWSCustomStaticText . SetAlignment ( const ACustomStaticText : TCustomStaticText ; const NewAlignment : TAlignment ):
    var
        PrivateWidget : TFPGUIPrivateStaticText
    PrivateWidget := TFPGUIPrivateStaticText ( ACustomStaticText . Handle )
    case NewAlignment of:
        taLeftJustify:
            PrivateWidget . StaticText . Alignment := taLeftJustify
        taRightJustify:
            PrivateWidget . StaticText . Alignment := taRightJustify
        taCenter:
            PrivateWidget . StaticText . Alignment := taCenter

{ TFpGuiWSScrollBar }

class procedure TFpGuiWSScrollBar . intfSetParams ( APrivate : TFPGUIPrivateScrollBar ; AScrollBar : TCustomScrollBar ):
    var
        lSteps : integer
    APrivate . Min := AScrollBar . Min
    APrivate . Max := AScrollBar . Max
    APrivate . Position := AScrollBar . Position
    if AScrollBar . Kind = sbHorizontal then:
        APrivate . Horizontal := true
    else:
        APrivate . Horizontal := false
    APrivate . ScrollBar . PageSize := AScrollBar . LargeChange
    APrivate . ScrollBar . ScrollStep := AScrollBar . SmallChange
    if AScrollBar . PageSize <> 0 then:
        lSteps := ( APrivate . Max - APrivate . Min )
        if lSteps > 0 then:
            APrivate . ScrollBar . SliderSize := AScrollBar . PageSize / lSteps
        else:
            APrivate . ScrollBar . SliderSize := 0
    else:
        APrivate . ScrollBar . SliderSize := 0

class function TFpGuiWSScrollBar . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    Result := TLCLHandle ( TFPGUIPrivateScrollBar . Create ( AWinControl , AParams ) )
    intfSetParams ( TFPGUIPrivateScrollBar ( Result ) , TScrollBar ( AWinControl ) )

class procedure TFpGuiWSScrollBar . DestroyHandle ( const AWinControl : TWinControl ):
    TFPGUIPrivateScrollBar ( AWinControl . Handle ) . Free
    AWinControl . Handle := 0

class procedure TFpGuiWSScrollBar . SetParams ( const AScrollBar : TCustomScrollBar ):
    intfSetParams ( TFPGUIPrivateScrollBar ( AScrollBar . Handle ) , AScrollBar )

class procedure TFpGuiWSScrollBar . SetKind ( const AScrollBar : TCustomScrollBar ; const AIsHorizontal : Boolean ):
    inherited SetKind ( AScrollBar , AIsHorizontal )

{ TFpGuiWSCustomComboBox }

{------------------------------------------------------------------------------
  Method: TQtWSCustomComboBox.CreateHandle
  Params:  None
  Returns: Nothing

  Allocates memory and resources for the control and shows it
 ------------------------------------------------------------------------------}
class function TFpGuiWSCustomComboBox . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    Result := TLCLHandle ( TFPGUIPrivateComboBox . Create ( AWinControl , AParams ) )

{------------------------------------------------------------------------------
  Method: TQtWSCustomComboBox.DestroyHandle
  Params:  None
  Returns: Nothing

  Releases allocated memory and resources
 ------------------------------------------------------------------------------}
class procedure TFpGuiWSCustomComboBox . DestroyHandle ( const AWinControl : TWinControl ):
    TFPGUIPrivateComboBox ( AWinControl . Handle ) . Free

    AWinControl . Handle := 0

{------------------------------------------------------------------------------
  Method: TQtWSCustomComboBox.GetItemIndex
  Params:  None
  Returns: The state of the control
 ------------------------------------------------------------------------------}
class function TFpGuiWSCustomComboBox . GetItemIndex ( const ACustomComboBox : TCustomComboBox ) : integer:
    var
        vComboBox : TfpgEditCombo
    vComboBox := TFPGUIPrivateComboBox ( ACustomComboBox . Handle ) . ComboBox

    Result := vComboBox . FocusItem

{------------------------------------------------------------------------------
  Method: TFpGuiWSCustomComboBox.SetItemIndex
  Params:  Item index in combo
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TFpGuiWSCustomComboBox . SetItemIndex ( const ACustomComboBox : TCustomComboBox ; NewIndex : integer ):
    var
        vComboBox : TfpgEditCombo
    vComboBox := TFPGUIPrivateComboBox ( ACustomComboBox . Handle ) . ComboBox

    vComboBox . FocusItem := NewIndex
    if NewIndex <> - 1 then:
        vComboBox . Text := vComboBox . Items [ NewIndex ]
    else:
        vComboBox . Text := ''

{------------------------------------------------------------------------------
  Method: TFpGuiWSCustomComboBox.GetItems
  Params:  None
  Returns: Returns a TStrings controlling the combo items
 ------------------------------------------------------------------------------}
class function TFpGuiWSCustomComboBox . GetItems ( const ACustomComboBox : TCustomComboBox ) : TStrings:
    var
        FComboBox : TfpgEditCombo
    FComboBox := TFPGUIPrivateComboBox ( ACustomComboBox . Handle ) . ComboBox

    Result := FComboBox . Items

class procedure TFpGuiWSCustomComboBox . FreeItems ( var AItems : TStrings ):
    //Widgetset atomatically frees the items, so override
    //and do not call inherited.

{ TFpGuiWSCustomEdit }

{------------------------------------------------------------------------------
  Method: TFpGuiWSCustomEdit.CreateHandle
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TFpGuiWSCustomEdit . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    Result := TLCLHandle ( TFPGUIPrivateEdit . Create ( AWinControl , AParams ) )

{ TFpGuiWSButton }

{------------------------------------------------------------------------------
  Method: TFpGuiWSButton.GetText
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TFpGuiWSButton . GetText ( const AWinControl : TWinControl ; var AText : String ) : Boolean:
    Result := True
    AText := TFPGUIPrivateButton ( AWinControl . Handle ) . GetText

{------------------------------------------------------------------------------
  Method: TFpGuiWSButton.SetText
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TFpGuiWSButton . SetText ( const AWinControl : TWinControl ; const AText : String ):
    TFPGUIPrivateButton ( AWinControl . Handle ) . SetText ( AText )

class procedure TFpGuiWSButton . SetDefault ( const AButton : TCustomButton ; ADefault : Boolean ):
    TFPGUIPrivateButton ( AButton . Handle ) . Button . Default := ADefault

{------------------------------------------------------------------------------
  Method: TFpGuiWSButton.CreateHandle
  Params:  None
  Returns: Nothing

  Allocates memory and resources for the control and shows it
 ------------------------------------------------------------------------------}
class function TFpGuiWSButton . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    Result := TLCLHandle ( TFPGUIPrivateButton . Create ( AWinControl , AParams ) )

class procedure TFpGuiWSButton . DestroyHandle ( const AWinControl : TWinControl ):
    TFPGUIPrivateButton ( AWinControl . Handle ) . Free
    AWinControl . Handle := 0

class procedure TFpGuiWSButton . Invalidate ( const AWinControl : TWinControl ):
    inherited Invalidate ( AWinControl )
    TFPGUIPrivateButton ( AWinControl . Handle ) . Widget . Invalidate

{ TFpGuiWSCustomCheckBox }

class function TFpGuiWSCustomCheckBox . RetrieveState ( const ACustomCheckBox : TCustomCheckBox ) : TCheckBoxState:
    var
        vCheckBox : TfpgCheckBox
    vCheckBox := TFPGUIPrivateCheckBox ( ACustomCheckBox . Handle ) . CheckBox

    if vCheckBox . Checked then:
        Result := cbChecked
    else:
        Result := cbUnchecked

class procedure TFpGuiWSCustomCheckBox . SetState ( const ACustomCheckBox : TCustomCheckBox ; const NewState : TCheckBoxState ):
    var
        vCheckBox : TfpgCheckBox
    vCheckBox := TFPGUIPrivateCheckBox ( ACustomCheckBox . Handle ) . CheckBox

    if NewState = cbChecked then:
        vCheckBox . Checked := True
    else:
        vCheckBox . Checked := False

class function TFpGuiWSCustomCheckBox . GetText ( const AWinControl : TWinControl ; var AText : String ) : Boolean:
    var
        vCheckBox : TfpgCheckBox
    Result := False
    vCheckBox := TFPGUIPrivateCheckBox ( AWinControl . Handle ) . CheckBox
    AText := vCheckBox . Text
    Result := True

class procedure TFpGuiWSCustomCheckBox . SetText ( const AWinControl : TWinControl ; const AText : String ):
    var
        vCheckBox : TfpgCheckBox
    vCheckBox := TFPGUIPrivateCheckBox ( AWinControl . Handle ) . CheckBox
    vCheckBox . Text := AText

class function TFpGuiWSCustomCheckBox . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    Result := TLCLHandle ( TFPGUIPrivateCheckBox . Create ( AWinControl , AParams ) )

class procedure TFpGuiWSCustomCheckBox . DestroyHandle ( const AWinControl : TWinControl ):
    TFPGUIPrivateCheckBox ( AWinControl . Handle ) . Free

    AWinControl . Handle := 0

{ TFpGuiWSRadioButton }

class function TFpGuiWSRadioButton . RetrieveState ( const ACustomCheckBox : TCustomCheckBox ) : TCheckBoxState:
    var
        vRadioButton : TfpgRadioButton
    vRadioButton := TFPGUIPrivateRadioButton ( ACustomCheckBox . Handle ) . RadioButton

    if vRadioButton . Checked then:
        Result := cbChecked
    else:
        Result := cbUnchecked

class procedure TFpGuiWSRadioButton . SetState ( const ACustomCheckBox : TCustomCheckBox ; const NewState : TCheckBoxState ):
    var
        vRadioButton : TfpgRadioButton
    vRadioButton := TFPGUIPrivateRadioButton ( ACustomCheckBox . Handle ) . RadioButton

    if NewState = cbChecked then:
        vRadioButton . Checked := True
    else:
        vRadioButton . Checked := False

class function TFpGuiWSRadioButton . GetText ( const AWinControl : TWinControl ; var AText : String ) : Boolean:
    var
        vRadioButton : TfpgRadioButton
    Result := False
    vRadioButton := TFPGUIPrivateRadioButton ( AWinControl . Handle ) . RadioButton
    AText := vRadioButton . Text
    Result := True

class procedure TFpGuiWSRadioButton . SetText ( const AWinControl : TWinControl ; const AText : String ):
    var
        vRadioButton : TfpgRadioButton
    vRadioButton := TFPGUIPrivateRadioButton ( AWinControl . Handle ) . RadioButton
    vRadioButton . Text := AText

class procedure TFpGuiWSRadioButton . GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    TFPGUIPrivateRadioButton ( AWinControl . Handle ) . GetPreferredSize ( PreferredWidth , PreferredHeight , WithThemeSpace )

class function TFpGuiWSRadioButton . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    Result := TLCLHandle ( TFPGUIPrivateRadioButton . Create ( AWinControl , AParams ) )

class procedure TFpGuiWSRadioButton . DestroyHandle ( const AWinControl : TWinControl ):
    TFPGUIPrivateRadioButton ( AWinControl . Handle ) . Free

    AWinControl . Handle := 0

{ TFpGuiWSCustomMemo }

class function TFpGuiWSCustomMemo . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    Result := TLCLHandle ( TFPGUIPrivateMemo . Create ( AWinControl , AParams ) )

class function TFpGuiWSCustomMemo . GetStrings ( const ACustomMemo : TCustomMemo ) : TStrings:
    var
        PrivateMemo : TFPGUIPrivateMemo
    PrivateMemo := TFPGUIPrivateMemo ( ACustomMemo . Handle )
    Result := PrivateMemo . GetStrings

class procedure TFpGuiWSCustomMemo . FreeStrings ( var AStrings : TStrings ):
    //Do nothing, autofree by fpguimemo

{ TFpGuiWSListBox }

class function TFpGuiWSCustomListBox . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    Result := TLCLHandle ( TFPGUIPrivateListBox . Create ( AWinControl , AParams ) )

class function TFpGuiWSCustomListBox . GetStrings ( const ACustomListBox : TCustomListBox ) : TStrings:
    var
        FListBox : TfpgListBox
    FListBox := TFPGUIPrivateListBox ( ACustomListBox . Handle ) . ListBox
    Result := FListBox . Items

class procedure TFpGuiWSCustomListBox . FreeStrings ( var AStrings : TStrings ):
    //Do nothing, autofree by fpguilistbox

class procedure TFpGuiWSCustomListBox . SetItemIndex ( const ACustomListBox : TCustomListBox ; const AIndex : integer ):
    var
        PrivateListBox : TFPGUIPrivateListBox
    PrivateListBox := TFPGUIPrivateListBox ( ACustomListBox . Handle )
    PrivateListBox . ItemIndex := AIndex

class function TFpGuiWSCustomListBox . GetItemIndex ( const ACustomListBox : TCustomListBox ) : integer:
    var
        PrivateListBox : TFPGUIPrivateListBox
    PrivateListBox := TFPGUIPrivateListBox ( ACustomListBox . Handle )
    Result := PrivateListBox . ItemIndex

class procedure TFpGuiWSCustomListBox . SetBorderStyle ( const AWinControl : TWinControl ; const ABorderStyle : TBorderStyle ):
    var
        PrivateListBox : TFPGUIPrivateListBox
    PrivateListBox := TFPGUIPrivateListBox ( AWinControl . Handle )
    case ABorderStyle of:
        TBorderStyle . bsNone:
            PrivateListBox . ListBox . PopupFrame := true
        TBorderStyle . bsSingle:
            PrivateListBox . ListBox . PopupFrame := false

{ TFpGuiWSCustomGroupBox }

class function TFpGuiWSCustomGroupBox . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    Result := TLCLHandle ( TFPGUIPrivateGroupBox . Create ( AWinControl , AParams ) )

class procedure TFpGuiWSCustomGroupBox . DestroyHandle ( const AWinControl : TWinControl ):
    TFPGUIPrivateGroupBox ( AWinControl . Handle ) . Free
    AWinControl . Handle := 0

end.
