{*****************************************}
{                                         }
{             FastReport v2.3             }
{               Fields list               }
{                                         }
{  Copyright (c) 1998-99 by Tzyganenko A. }
{                                         }
{*****************************************}

unit LR_Flds

interface

{$I LR_Vers.inc}

uses Classes , SysUtils , LCLType , Forms , Controls , Dialogs , StdCtrls

type

    { TfrFieldsForm }

    TfrFieldsForm = class ( TForm ):
        ValCombo : TComboBox
        ValList : TListBox
        Label1 : TLabel
        procedure ValComboClick ( Sender : TObject )
        procedure FormActivate ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure FormDeactivate ( Sender : TObject )
        procedure ValListDblClick ( Sender : TObject )
        procedure ValListKeyDown ( Sender : TObject ; var Key : Word ; {%H-} Shift : TShiftState )
        procedure FormKeyDown ( Sender : TObject ; var Key : Word ; {%H-} Shift : TShiftState )
        procedure ValListSelectionChange ( Sender : TObject ; {%H-} User : boolean )
        private
        { Private declarations }
        procedure FillValCombo
        procedure UpdateDBField
        public
        { Public declarations }
        DBField : String

var
    frFieldsForm : TfrFieldsForm
implementation

{$R *.lfm}

uses LR_Class , LR_Const , LR_Utils , LR_DBRel , DB

var
    LastDB : String

procedure TfrFieldsForm . ValListKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if Key = vk_Return then:
        UpdateDBField
        ModalResult := mrOk

procedure TfrFieldsForm . FillValCombo:
    var
        Lst : TStringList
    Lst := TStringList . Create
    try:
        if Curreport . DataType = dtDataSet then:
            frGetComponents ( CurReport . Owner , TDataSet , Lst , nil )
        else:
            frGetComponents ( CurReport . Owner , TDataSource , Lst , nil )
        Lst . Sort
        ValCombo . Items . Assign ( Lst )
        ValCombo . Enabled := ( Lst . Count > 0 )
    finally:
        Lst . Free

procedure TfrFieldsForm . UpdateDBField:
    if ValCombo . Items . Count > 0 then:
        LastDB := ValCombo . Items [ ValCombo . ItemIndex ]
        if ValList . ItemIndex <> - 1 then:
            DBField := LastDB + '."' + ValList . Items [ ValList . ItemIndex ] + '"'
    else:
        DBField := ''

procedure TfrFieldsForm . ValComboClick ( Sender : TObject ):
    var
        DataSet : TfrTDataSet
    ValList . Items . Clear
    if ValCombo . Items . Count > 0 then:
        DataSet := nil
        DataSet := frGetDataSet ( ValCombo . Items [ ValCombo . ItemIndex ] )
        if Assigned ( DataSet ) then:
            try:
                frGetFieldNames ( DataSet , ValList . Items )
            except:

procedure TfrFieldsForm . FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if Key = vk_Escape then:
        ModalResult := mrCancel

procedure TfrFieldsForm . ValListSelectionChange ( Sender : TObject ; User : boolean ):
    {  if User then
  begin
    UpdateDbField;
    if DBField<>'' then
      ModalResult := mrOk;
  end;}

procedure TfrFieldsForm . FormCreate ( Sender : TObject ):
    Caption := sFieldsFormInsert
    Label1 . Caption := sFieldsFormAviableDB

procedure TfrFieldsForm . FormActivate ( Sender : TObject ):
    FillValCombo
    if ValCombo . Items . Count > 0 then:
        if ValCombo . Items . IndexOf ( LastDB ) <> - 1 then:
            ValCombo . ItemIndex := ValCombo . Items . IndexOf ( LastDB )
        else:
            ValCombo . ItemIndex := 0
        ValComboClick ( nil )

procedure TfrFieldsForm . FormDeactivate ( Sender : TObject ):
    //UpdateDBField;

procedure TfrFieldsForm . ValListDblClick ( Sender : TObject ):
    UpdateDbField
    if DBField <> '' then:
        ModalResult := mrOk

end.
