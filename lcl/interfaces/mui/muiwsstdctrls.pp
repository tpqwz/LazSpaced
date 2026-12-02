{
 *****************************************************************************
 *                              MUIWSStdCtrls.pp                             *
 *                              ---------------                              *
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
 *                                                                           *
 *  This file is part of the Lazarus Component Library (LCL)                 *
 *                                                                           *
 *  See the file COPYING.LCL, included in this distribution,                 *
 *  for details about the copyright.                                         *
 *                                                                           *
 *  This program is distributed in the hope that it will be useful,          *
 *  but WITHOUT ANY WARRANTY; without even the implied warranty of           *
 *  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.                     *
 *                                                                           *
 *****************************************************************************
}
unit MuiWSStdCtrls

{$mode objfpc}
{$H+}

interface

// Bindings
// LCL
//
// Widgetset
uses exec , intuition , agraphics , utility , mui , Classes , StdCtrls , Controls , LCLType , sysutils , Math , MUIBaseUnit , MuiStdCtrls , tagsparamshelper , WSStdCtrls , WSLCLClasses

type
    { TMUIWSScrollBar }

    TMUIWSScrollBar = class ( TWSScrollBar ):
        private
        protected
        public
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure SetKind ( const AScrollBar : TCustomScrollBar ; const AIsHorizontal : Boolean ); override;
        class procedure SetParams ( const AScrollBar : TCustomScrollBar ); override;
        class procedure ShowHide ( const AWinControl : TWinControl ); override;

    { TMUIWSCustomGroupBox }

    TMUIWSCustomGroupBox = class ( TWSCustomGroupBox ):
        private
        protected
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure DestroyHandle ( const AWinControl : TWinControl ); override;

    { TMUIWSGroupBox }

    TMUIWSGroupBox = class ( TWSCustomGroupBox ):
        private
        protected
        public

    { TMUIWSCustomComboBox }

    TMUIWSCustomComboBox = class ( TWSCustomComboBox ):
        private
        protected
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure DestroyHandle ( const AWinControl : TWinControl ); override;
        class procedure GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;
        class function GetItemIndex ( const ACustomComboBox : TCustomComboBox ) : integer; override;
        class procedure SetItemIndex ( const ACustomComboBox : TCustomComboBox ; NewIndex : integer ); override;
        class function GetText ( const AWinControl : TWinControl ; var AText : String ) : Boolean; override;
        class procedure SetText ( const AWinControl : TWinControl ; const AText : String ); override;
        class function GetItems ( const ACustomComboBox : TCustomComboBox ) : TStrings; override;
        class procedure FreeItems ( var AItems : TStrings ); override;

    { TMUIWSComboBox }

    TMUIWSComboBox = class ( TWSComboBox ):
        private
        protected
        public

    { TMUIWSCustomListBox }

    TMUIWSCustomListBox = class ( TWSCustomListBox ):
        private
        protected
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class function GetStrings ( const ACustomListBox : TCustomListBox ) : TStrings; override;
        class procedure FreeStrings ( var AStrings : TStrings ); override;
        class procedure SetItemIndex ( const ACustomListBox : TCustomListBox ; const AIndex : integer ); override;
        class function GetItemIndex ( const ACustomListBox : TCustomListBox ) : integer; override;

    { TMUIWSListBox }

    TMUIWSListBox = class ( TWSListBox ):
        private
        protected
        public

    { TMUIWSCustomEdit }

    TMUIWSCustomEdit = class ( TWSCustomEdit ):
        private
        protected
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure DestroyHandle ( const AWinControl : TWinControl ); override;
        class function GetText ( const AWinControl : TWinControl ; var AText : String ) : Boolean; override;
        class procedure SetText ( const AWinControl : TWinControl ; const AText : String ); override;
        class procedure SetReadOnly ( const ACustomEdit : TCustomEdit ; NewReadOnly : boolean ); override;
        class procedure SetNumbersOnly ( const ACustomEdit : TCustomEdit ; NewNumbersOnly : Boolean ); override;
        public

    { TMUIWSCustomMemo }

    TMUIWSCustomMemo = class ( TWSCustomMemo ):
        private
        protected
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        {    class procedure AppendText(const ACustomMemo: TCustomMemo; const AText: string); override;
    class procedure SetAlignment(const ACustomMemo: TCustomMemo; const AAlignment: TAlignment); override;}
        class procedure DestroyHandle ( const AWinControl : TWinControl ); override;
        class function GetStrings ( const ACustomMemo : TCustomMemo ) : TStrings; override;
        class procedure FreeStrings ( var AStrings : TStrings ); override;
        class function GetText ( const AWinControl : TWinControl ; var AText : String ) : Boolean; override;
        class procedure SetText ( const AWinControl : TWinControl ; const AText : String ); override;

    { TMUIWSEdit }

    TMUIWSEdit = class ( TWSEdit ):
        private
        protected
        public

    { TMUIWSMemo }

    TMUIWSMemo = class ( TWSMemo ):
        private
        protected
        public

    { TMUIWSButtonControl }

    TMUIWSButtonControl = class ( TWSButtonControl ):
        private
        protected
        public

    { TMUIWSButton }

    TMUIWSButton = class ( TWSButton ):
        private
        protected
        published
        class procedure GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure DestroyHandle ( const AWinControl : TWinControl ); override;
        class procedure Invalidate ( const AWinControl : TWinControl ); override;
        class function GetText ( const AWinControl : TWinControl ; var AText : String ) : Boolean; override;
        class procedure SetText ( const AWinControl : TWinControl ; const AText : String ); override;

    { TMUIWSCustomCheckBox }

    TMUIWSCustomCheckBox = class ( TWSCustomCheckBox ):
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

    { TMUIWSCheckBox }

    TMUIWSCheckBox = class ( TWSCheckBox ):
        private
        protected
        public

    { TMUIWSToggleBox }

    TMUIWSToggleBox = class ( TWSToggleBox ):
        private
        protected
        public
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure DestroyHandle ( const AWinControl : TWinControl ); override;

    { TMUIWSRadioButton }

    TMUIWSRadioButton = class ( TWSRadioButton ):
        private
        protected
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure DestroyHandle ( const AWinControl : TWinControl ); override;

    { TMUIWSCustomStaticText }

    TMUIWSCustomStaticText = class ( TWSCustomStaticText ):
        private
        protected
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure DestroyHandle ( const AWinControl : TWinControl ); override;
        class function GetText ( const AWinControl : TWinControl ; var AText : String ) : Boolean; override;
        class procedure SetText ( const AWinControl : TWinControl ; const AText : String ); override;
        class procedure SetColor ( const AWinControl : TWinControl ); override;

    { TMUIWSStaticText }

    TMUIWSStaticText = class ( TWSStaticText ):
        private
        protected
        public

implementation

uses MuiStringsUnit , forms

class function TMUIWSScrollBar . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        MUIScrollbar : TMUIScrollbar
        TagList : TATagList
        AScrollBar : TCustomScrollBar
    AScrollBar := TCustomScrollBar ( AWinControl )
    TagList . AddTags ( [ MUIA_Prop_First , AScrollBar . Position , MUIA_Prop_Entries , AScrollBar . Max - AScrollBar . Min , MUIA_Prop_Visible , AScrollBar . PageSize ] )
    if TScrollbar ( AWinControl ) . Kind = sbHorizontal then:
        TagList . AddTags ( [ MUIA_Group_Horiz , TagTrue ] )
    else:
        TagList . AddTags ( [ MUIA_Group_Horiz , TagFalse ] )
    MUIScrollbar := TMUIScrollbar . Create ( TagList )
    With MUIScrollbar do:
        Left := AParams . X
        Top := AParams . Y
        Width := AParams . Width
        Height := AParams . Height
        PasObject := AWinControl

    if AWinControl . Parent <> NIL then:
        MUIScrollbar . Parent := TMuiObject ( AWinControl . Parent . Handle )
    //
    Result := TLCLHandle ( MUIScrollbar )

class procedure TMUIWSScrollBar . SetKind ( const AScrollBar : TCustomScrollBar ; const AIsHorizontal : Boolean ):
    var
        MUIScrollbar : TMUIScrollbar
    MUIScrollBar := TMUIScrollbar ( AScrollBar . Handle )
    if Assigned ( MUIScrollBar ) then:
        if MUIScrollBar . Horizontal <> AIsHorizontal then:
            RecreateWnd ( AScrollBar )

class procedure TMUIWSScrollBar . SetParams ( const AScrollBar : TCustomScrollBar ):
    var
        MUIScrollbar : TMUIScrollbar
    MUIScrollBar := TMUIScrollbar ( AScrollBar . Handle )
    if Assigned ( MUIScrollBar ) then:
        MUIScrollBar . MinValue := AScrollBar . Min
        MUIScrollBar . MaxValue := AScrollBar . Max
        MUIScrollBar . Position := AScrollBar . Position
        MUIScrollBar . PageSize := AScrollBar . PageSize

class procedure TMUIWSScrollBar . ShowHide ( const AWinControl : TWinControl ):

{ TMUIWSCustomStaticText }

class function TMUIWSCustomStaticText . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        MuiLabel : TMuiText
        TagList : TATagList
    //writeln('-->Create Label');
    TagList . Clear
    MuiLabel := TMuiText . Create ( TagList )
    With MuiLabel do:
        Left := AParams . X
        Top := AParams . Y
        Width := AParams . Width
        Height := AParams . Height
        PasObject := AWinControl
        Caption := PChar ( AParams . Caption )
        Color := AWinControl . Color

    if AWinControl . Parent <> NIL then:
        MuiLabel . Parent := TMuiObject ( AWinControl . Parent . Handle )
    //
    Result := TLCLHandle ( MuiLabel )
    //

class procedure TMUIWSCustomStaticText . DestroyHandle ( const AWinControl : TWinControl ):
    TMuiObject ( AWinControl . Handle ) . Free
    AWinControl . Handle := 0

class function TMUIWSCustomStaticText . GetText ( const AWinControl : TWinControl ; var AText : String ) : Boolean:
    Result := True
    AText := TMuiArea ( AWinControl . Handle ) . Caption

class procedure TMUIWSCustomStaticText . SetText ( const AWinControl : TWinControl ; const AText : String ):
    TMuiArea ( AWinControl . Handle ) . Caption := AText

class procedure TMUIWSCustomStaticText . SetColor ( const AWinControl : TWinControl ):
    TMUIArea ( AWinControl . Handle ) . Color := AWinControl . Color

{ TMUIWSCustomComboBox }

{------------------------------------------------------------------------------
  Method: TMUIWSCustomComboBox.CreateHandle
  Params:  None
  Returns: Nothing

  Allocates memory and resources for the control and shows it
 ------------------------------------------------------------------------------}
class function TMUIWSCustomComboBox . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        MuiCycle : TMuiCycle
    //writeln('-->Create ComboBox');
    MuiCycle := TMuiCycle . Create ( PChar ( AWinControl . Caption ) , TCustomComboBox ( AWinControl ) . items , TCustomComboBox ( AWinControl ) . Style = csDropDown )
    With MuiCycle do:
        Left := AParams . X
        Top := AParams . Y
        Width := AParams . Width
        Height := AParams . Height
        PasObject := AWinControl

    if AWinControl . Parent <> NIL then:
        MuiCycle . Parent := TMuiObject ( AWinControl . Parent . Handle )
    //
    Result := TLCLHandle ( MuiCycle )
    //

{------------------------------------------------------------------------------
  Method: TMUIWSCustomComboBox.DestroyHandle
  Params:  None
  Returns: Nothing

  Releases allocated memory and resources
 ------------------------------------------------------------------------------}
class procedure TMUIWSCustomComboBox . DestroyHandle ( const AWinControl : TWinControl ):
    TMuiCycle ( AWinControl . Handle ) . Free
    AWinControl . Handle := 0

class procedure TMUIWSCustomComboBox . GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    var
        i : Integer
        CCN : TCustomComboBox absolute AWinControl
        MaxWidth : Integer
    PreferredHeight := 22
    PreferredWidth := 50
    if Assigned ( CCN ) then:
        MaxWidth := Length ( CCN . Text )
        for i := 0 to CCN . Items . Count - 1 do:
            if Length ( CCN . Items [ i ] ) > MaxWidth then:
                MaxWidth := Length ( CCN . Items [ i ] )
        PreferredWidth := 20 + ( MaxWidth + 2 ) * 7
    if AWinControl . Width < PreferredWidth then:
        PreferredWidth := AWinControl . Width

{------------------------------------------------------------------------------
  Method: TMUIWSCustomComboBox.GetItemIndex
  Params:  None
  Returns: The state of the control
 ------------------------------------------------------------------------------}
class function TMUIWSCustomComboBox . GetItemIndex ( const ACustomComboBox : TCustomComboBox ) : integer:
    Result := TMuiCycle ( ACustomComboBox . Handle ) . Active

{------------------------------------------------------------------------------
  Method: TMUIWSCustomComboBox.SetItemIndex
  Params:  Item index in combo
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TMUIWSCustomComboBox . SetItemIndex ( const ACustomComboBox : TCustomComboBox ; NewIndex : integer ):
    TMuiCycle ( ACustomComboBox . Handle ) . Active := NewIndex

class function TMUIWSCustomComboBox . GetText ( const AWinControl : TWinControl ; var AText : String ) : Boolean:
    var
        MuiCycle : TMuiCycle
    Result := True
    MuiCycle := TMuiCycle ( AWinControl . Handle )
    AText := MuiCycle . Text

class procedure TMUIWSCustomComboBox . SetText ( const AWinControl : TWinControl ; const AText : String ):
    var
        MuiCycle : TMuiCycle
    MuiCycle := TMuiCycle ( AWinControl . Handle )
    MuiCycle . Text := AText

{------------------------------------------------------------------------------
  Method: TMUIWSCustomComboBox.GetItems
  Params:  None
  Returns: Returns a TStrings controlling the combo items
 ------------------------------------------------------------------------------}
class function TMUIWSCustomComboBox . GetItems ( const ACustomComboBox : TCustomComboBox ) : TStrings:
    Result := TMuiCycle ( ACustomComboBox . Handle ) . Strings

class procedure TMUIWSCustomComboBox . FreeItems ( var AItems : TStrings ):
    // Freed by TMUICycle;

{ TMUIWSCustomEdit }

{------------------------------------------------------------------------------
  Method: TMUIWSCustomEdit.CreateHandle
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TMUIWSCustomEdit . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        MuiEdit : TMuiStringEdit
        Tags : TATagList
        CEdit : TCustomEdit absolute AWinControl
        Len : Integer
        MUIAlign : Integer
    //writeln('-->Create StringEdit ', AWinControl.name);
    //writeln('    Caption: "', CEdit.Text, '" ', CEdit.MaxLength, ' password: ', CEdit.EchoMode);
    //writeln('    Align: ', CEDit.Alignment);
    //MuiEdit := TMuiStringEdit.Create([PChar(AParams.Caption), 2048]);
    MUIAlign := MUIV_String_Format_Left
    case CEDit . Alignment of:
        taLeftJustify:
            MUIAlign := MUIV_String_Format_Left
        taRightJustify:
            MUIAlign := MUIV_String_Format_Right
        taCenter:
            MUIAlign := MUIV_String_Format_Center
    Len := CEdit . MaxLength
    if Len = 0 then:
        Len := 2048
    Tags . AddTags ( [ MUIA_String_Format , MUIAlign , MUIA_String_MaxLen , Len , MUIA_String_Contents , NativeUInt ( PChar ( CEDit . Text ) ) , MUIA_String_Secret , IfThen ( CEdit . EchoMode <> emNormal , TagTrue , TagFalse ) ] )
    MuiEdit := TMuiStringEdit . Create ( Tags )
    With MuiEdit do:
        Left := AParams . X
        Top := AParams . Y
        Width := AParams . Width
        Height := AParams . Height
        PasObject := AWinControl
        Text := CEDit . Text
        TabStop := AWinControl . TabStop

    if AWinControl . Parent <> NIL then:
        MuiEdit . Parent := TMuiObject ( AWinControl . Parent . Handle )
    //
    Result := TLCLHandle ( MuiEdit )
    //

class procedure TMUIWSCustomEdit . DestroyHandle ( const AWinControl : TWinControl ):
    //writeln('-->Free StringEdit');
    TMuiObject ( AWinControl . Handle ) . Free
    AWinControl . Handle := 0

class function TMUIWSCustomEdit . GetText ( const AWinControl : TWinControl ; var AText : String ) : Boolean:
    //writeln('-->GetText');
    Result := True
    if TObject ( AWinControl . Handle ) is TMuiStringEdit then:
        AText := TMuiStringEdit ( AWinControl . Handle ) . Text
    //writeln('-->Get Text ', AWinControl.Name, ' "'+AText+'"');

class procedure TMUIWSCustomEdit . SetText ( const AWinControl : TWinControl ; const AText : String ):
    //writeln('-->Set Text ', AWinControl.Name, ' "'+AText+'"');
    if TObject ( AWinControl . Handle ) is TMuiStringEdit then:
        TMuiStringEdit ( AWinControl . Handle ) . Text := AText

class procedure TMUIWSCustomEdit . SetReadOnly ( const ACustomEdit : TCustomEdit ; NewReadOnly : boolean ):
    if ACustomEdit is TMemo then:
        TMuiTextEdit ( ACustomEdit . Handle ) . ReadOnly := NewReadOnly

class procedure TMUIWSCustomEdit . SetNumbersOnly ( const ACustomEdit : TCustomEdit ; NewNumbersOnly : Boolean ):
    //writeln('set numbers only ', NewNumbersOnly);
    if TObject ( ACustomEdit . Handle ) is TMuiStringEdit then:
        TMuiStringEdit ( ACustomEdit . Handle ) . NumbersOnly := NewNumbersOnly

{ TMUIWSButton }

class procedure TMUIWSButton . GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    PreferredHeight := 20
    PreferredWidth := 150
    if AWinControl is TCustomButton then:
        PreferredWidth := 7 * Length ( TCustomButton ( AWinControl ) . Caption )
    if AWinControl . Width < PreferredWidth then:
        PreferredWidth := AWinControl . Width

{------------------------------------------------------------------------------
  Method: TMUIWSButton.GetText
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TMUIWSButton . GetText ( const AWinControl : TWinControl ; var AText : String ) : Boolean:
    Result := True
    AText := TMuiButton ( AWinControl . Handle ) . Caption

{------------------------------------------------------------------------------
  Method: TMUIWSButton.SetText
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TMUIWSButton . SetText ( const AWinControl : TWinControl ; const AText : String ):
    var
        t : string
    t := stringreplace ( AText , '&' , '' , [ rfReplaceAll ] )
    TMuiButton ( AWinControl . Handle ) . Caption := t

{------------------------------------------------------------------------------
  Method: TMUIWSButton.CreateHandle
  Params:  None
  Returns: Nothing

  Allocates memory and resources for the control and shows it
 ------------------------------------------------------------------------------}
class function TMUIWSButton . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:

    var
        MuiButton : TMuiButton
        Params : TAParamList
    //writeln('-->Create Button');
    Params . SetParams ( [ NativeUInt ( PChar ( AParams . Caption ) ) ] )
    MuiButton := TMuiButton . Create ( Params )
    With MuiButton do:
        Left := AParams . X
        Top := AParams . Y
        Width := AParams . Width
        Height := AParams . Height
        PasObject := AWinControl

    if AWinControl . Parent <> NIL then:
        MuiButton . Parent := TMuiObject ( AWinControl . Parent . Handle )
    //
    Result := TLCLHandle ( MuiButton )
    //

class procedure TMUIWSButton . DestroyHandle ( const AWinControl : TWinControl ):
    //writeln('<--Destroy Button');
    TMuiButton ( AWinControl . Handle ) . Free
    AWinControl . Handle := 0

class procedure TMUIWSButton . Invalidate ( const AWinControl : TWinControl ):
    inherited Invalidate ( AWinControl )

{ TMUIWSCustomCheckBox }

class procedure TMUIWSCustomCheckBox . GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    PreferredHeight := 20
    PreferredWidth := Length ( AWinControl . Caption ) * 7 + 40
    if AWinControl . Width < PreferredWidth then:
        PreferredWidth := AWinControl . Width

class function TMUIWSCustomCheckBox . RetrieveState ( const ACustomCheckBox : TCustomCheckBox ) : TCheckBoxState:
    if TMuiArea ( ACustomCheckBox . Handle ) . Checked then:
        Result := cbChecked
    else:
        Result := cbUnchecked

class procedure TMUIWSCustomCheckBox . SetState ( const ACustomCheckBox : TCustomCheckBox ; const NewState : TCheckBoxState ):
    //writeln('----> SET ', ACustomCheckBox.Tag, ' to ', (NewState = cbChecked));
    TMuiArea ( ACustomCheckBox . Handle ) . Checked := ( NewState = cbChecked )
    //writeln('<---- SET ', ACustomCheckBox.Tag, ' to ', (NewState = cbChecked));

class function TMUIWSCustomCheckBox . GetText ( const AWinControl : TWinControl ; var AText : String ) : Boolean:
    Result := False
    if AWinControl = nil then:
        Exit
    if AWinControl . Handle = 0 then:
        Exit
    AText := TMuiArea ( AWinControl . Handle ) . Caption
    Result := True

class procedure TMUIWSCustomCheckBox . SetText ( const AWinControl : TWinControl ; const AText : String ):
    //
    //writeln('checkmark text: ',AText);
    TMuiArea ( AWinControl . Handle ) . Caption := AText

class function TMUIWSCustomCheckBox . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        MuiCheckMark : TMuiCheckMark
        Params : TAParamList
    //writeln('create CheckBox');
    Params . SetParams ( [ NativeUInt ( PChar ( AParams . Caption ) ) ] )
    MuiCheckMark := TMuiCheckMark . Create ( Params )
    With MuiCheckMark do:
        Left := AParams . X
        Top := AParams . Y
        Width := AParams . Width
        Height := AParams . Height
        PasObject := AWinControl
        Color := AWinControl . Color

    if AWinControl . Parent <> NIL then:
        MuiCheckMark . Parent := TMuiCheckMark ( AWinControl . Parent . Handle )
    //
    Result := TLCLHandle ( MuiCheckMark )

class procedure TMUIWSCustomCheckBox . DestroyHandle ( const AWinControl : TWinControl ):
    //writeln('Destroy CheckBox');
    TMuiCheckMark ( AWinControl . Handle ) . Free
    AWinControl . Handle := 0

{ TMUIWSRadioButton }

class function TMUIWSRadioButton . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        MUIRadioButton : TMuiRadioButton
        Params : TAParamList
    //writeln('create CheckBox ', AParams.Caption);
    Params . SetParams ( [ NativeUInt ( PChar ( AParams . Caption ) ) ] )
    MUIRadioButton := TMuiRadioButton . Create ( Params )
    With MUIRadioButton do:
        Left := AParams . X
        Top := AParams . Y
        Width := AParams . Width
        Height := AParams . Height
        Visible := False
        PasObject := AWinControl

    if AWinControl . Parent <> NIL then:
        MUIRadioButton . Parent := TMUIRadioButton ( AWinControl . Parent . Handle )
    //
    Result := TLCLHandle ( MUIRadioButton )

class procedure TMUIWSRadioButton . DestroyHandle ( const AWinControl : TWinControl ):
    //writeln('Destroy RadioButton');
    TMuiRadioButton ( AWinControl . Handle ) . Free
    AWinControl . Handle := 0

class function TMUIWSToggleBox . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        MUIToggleButton : TMuiToggleButton
        Params : TAParamList
    //writeln('create ToggleBox');
    Params . SetParams ( [ NativeUInt ( PChar ( AParams . Caption ) ) ] )
    MUIToggleButton := TMuiToggleButton . Create ( MUIO_Button , Params )
    With MUIToggleButton do:
        Left := AParams . X
        Top := AParams . Y
        Width := AParams . Width
        Height := AParams . Height
        PasObject := AWinControl

    if AWinControl . Parent <> NIL then:
        MUIToggleButton . Parent := TMUIToggleButton ( AWinControl . Parent . Handle )
    //
    Result := TLCLHandle ( MUIToggleButton )

class procedure TMUIWSToggleBox . DestroyHandle ( const AWinControl : TWinControl ):
    TMuiToggleButton ( AWinControl . Handle ) . Free
    AWinControl . Handle := 0

{ TMUIWSCustomMemo }

class function TMUIWSCustomMemo . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        MuiTEdit : TMuiTextEdit
        TagList : TATagList
    //writeln('-->Create TextEdit NOW');
    TagList . Clear
    MuiTEdit := TMuiTextEdit . Create ( TCustomMemo ( AWinControl ) . Lines , TagList )
    With MuiTEdit do:
        Left := AParams . X
        Top := AParams . Y
        Width := AParams . Width
        Height := AParams . Height
        PasObject := AWinControl

    if AWinControl . Parent <> NIL then:
        MuiTEdit . Parent := TMuiObject ( AWinControl . Parent . Handle )
    //
    Result := TLCLHandle ( MuiTEdit )
    //

class procedure TMUIWSCustomMemo . DestroyHandle ( const AWinControl : TWinControl ):
    //writeln('free object');
    TMuiObject ( AWinControl . Handle ) . free
    AWinControl . Handle := 0
    //writeln('done free object')

class function TMUIWSCustomMemo . GetStrings ( const ACustomMemo : TCustomMemo ) : TStrings:
    Result := TMuiTextEdit ( ACustomMemo . Handle ) . Strings

class procedure TMUIWSCustomMemo . FreeStrings ( var AStrings : TStrings ):
    AStrings := NIL

class function TMUIWSCustomMemo . GetText ( const AWinControl : TWinControl ; var AText : String ) : Boolean:
    Result := True
    AText := TMuiTextEdit ( AWinControl . Handle ) . Strings . Text

class procedure TMUIWSCustomMemo . SetText ( const AWinControl : TWinControl ; const AText : String ):
    TMuiTextEdit ( AWinControl . Handle ) . Strings . Text := AText

{ TMUIWSListBox }

class function TMUIWSCustomListBox . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        MuiList : TMuiListView
        TagList : TATagList
    //writeln('-->Create ListView');
    TagList . Clear
    MuiList := TMuiListView . Create ( TCustomListBox ( AWinControl ) . items , TagList )
    With MuiList do:
        Left := AParams . X
        Top := AParams . Y
        Width := AParams . Width
        Height := AParams . Height
        PasObject := AWinControl

    if AWinControl . Parent <> NIL then:
        MuiList . Parent := TMuiObject ( AWinControl . Parent . Handle )
    //
    Result := TLCLHandle ( MuiList )
    //

class function TMUIWSCustomListBox . GetStrings ( const ACustomListBox : TCustomListBox ) : TStrings:
    Result := TMuiListView ( ACustomListBox . Handle ) . Strings

class procedure TMUIWSCustomListBox . FreeStrings ( var AStrings : TStrings ):
    //Do nothing, autofree by MUIlistbox

class procedure TMUIWSCustomListBox . SetItemIndex ( const ACustomListBox : TCustomListBox ; const AIndex : integer ):
    TMuiListView ( ACustomListBox . Handle ) . Active := AIndex

class function TMUIWSCustomListBox . GetItemIndex ( const ACustomListBox : TCustomListBox ) : integer:
    Result := TMuiListView ( ACustomListBox . Handle ) . Active

{ TMUIWSCustomGroupBox }

class function TMUIWSCustomGroupBox . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        MuiArea : TMUIGroupBox
        Tags : TATagList
        FText : PChar
        cap : String
    Cap := AWinControl . Caption
    FText := System . AllocMem ( Length ( Cap ) + 1 )
    Move ( Cap [ 1 ] , FText ^ , Length ( cap ) )
    Tags . AddTags ( [ MUIA_Frame , MUIV_Frame_Group , MUIA_FrameTitle , NativeUInt ( FText ) ] )
    MuiArea := TMUIGroupBox . Create ( Tags )
    With MuiArea do:
        Left := AParams . X
        Top := AParams . Y
        Width := AParams . Width
        Height := AParams . Height
        PasObject := AWinControl
        Color := AWinControl . Color
    MUIArea . FText := FText

    if AWinControl . Parent <> NIL then:
        MuiArea . Parent := TMuiObject ( AWinControl . Parent . Handle )
    //
    Result := TLCLHandle ( MUIArea )
    //

class procedure TMUIWSCustomGroupBox . DestroyHandle ( const AWinControl : TWinControl ):
    TMUIGroupBox ( AWinControl . Handle ) . Free

end.
