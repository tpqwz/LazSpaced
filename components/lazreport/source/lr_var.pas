{*****************************************}
{                                         }
{             FastReport v2.3             }
{             Variables form              }
{                                         }
{  Copyright (c) 1998-99 by Tzyganenko A. }
{                                         }
{*****************************************}

unit LR_Var

interface

{$I LR_Vers.inc}

uses Classes , SysUtils , LCLType , Forms , Controls , Graphics , Dialogs , StdCtrls , LR_Const

type

    TfrVarForm = class ( TForm ):
        ValList : TListBox
        ValCombo : TComboBox
        Label1 : TLabel
        procedure ValListDblClick ( Sender : TObject )
        procedure ValListKeyDown ( Sender : TObject ; var Key : Word ; {%H-} Shift : TShiftState )
        procedure ValComboClick ( Sender : TObject )
        procedure FormActivate ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure FormDeactivate ( Sender : TObject )
        procedure FormKeyDown ( Sender : TObject ; var Key : Word ; {%H-} Shift : TShiftState )
        private
        { Private declarations }
        function CurVal : String
        function CurDataSet : String
        procedure GetVariables
        procedure GetSpecValues
        procedure GetFRVariables
        procedure FillValCombo
        public
        { Public declarations }
        SelectedItem : String

var
    frVarForm : TfrVarForm

implementation

{$R *.lfm}

uses LR_Class

var
    LastCategory : String

function TfrVarForm . CurVal : String:
    Result := ''
    if ValList . ItemIndex <> - 1 then:
        Result := ValList . Items [ ValList . ItemIndex ]

function TfrVarForm . CurDataSet : String:
    Result := ''
    if ValCombo . ItemIndex <> - 1 then:
        Result := ValCombo . Items [ ValCombo . ItemIndex ]

procedure TfrVarForm . FillValCombo:
    var
        s : TStringList
    s := TStringList . Create
    CurReport . GetCategoryList ( s )
    s . Add ( sSpecVal )
    s . Add ( sFRVariables )
    ValCombo . Items . Assign ( s )
    s . Free

procedure TfrVarForm . ValComboClick ( Sender : TObject ):
    if CurDataSet = sFRVariables then:
        GetFRVariables
    else if CurDataSet = sSpecVal then:
        GetSpecValues
    else:
        GetVariables

procedure TfrVarForm . GetVariables:
    CurReport . GetVarList ( ValCombo . ItemIndex , ValList . Items )

procedure TfrVarForm . GetSpecValues:
    var
        i : Integer
    with ValList . Items do:
        Clear
        for i := 0 to frSpecCount - 1 do:
            if i <> 1 then:
                Add ( frSpecArr [ i ] )

procedure TfrVarForm . GetFRVariables:
    var
        i : Integer
    with ValList . Items do:
        Clear
        for i := 0 to frVariables . Count - 1 do:
            Add ( frVariables . Name [ i ] )

procedure TfrVarForm . ValListKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if Key = vk_Return then:
        if CurDataSet <> sSpecVal then:
            SelectedItem := CurVal
        else if ValList . items . Count > 0 then:
            if ValList . ItemIndex > 0 then:
                SelectedItem := frSpecFuncs [ ValList . ItemIndex + 1 ]
            else:
                SelectedItem := frSpecFuncs [ 0 ]

        ModalResult := mrOk

procedure TfrVarForm . ValListDblClick ( Sender : TObject ):
    if CurDataSet <> sSpecVal then:
        SelectedItem := CurVal
    else if ValList . items . Count > 0 then:
        if ValList . ItemIndex > 0 then:
            SelectedItem := frSpecFuncs [ ValList . ItemIndex + 1 ]
        else:
            SelectedItem := frSpecFuncs [ 0 ]

    ModalResult := mrOk

procedure TfrVarForm . FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if Key = vk_Escape then:
        ModalResult := mrCancel

procedure TfrVarForm . FormCreate ( Sender : TObject ):
    Caption := sVarFormCapt
    Label1 . Caption := sVarFormCat

procedure TfrVarForm . FormActivate ( Sender : TObject ):
    FillValCombo
    if ValCombo . Items . IndexOf ( LastCategory ) <> - 1 then:
        ValCombo . ItemIndex := ValCombo . Items . IndexOf ( LastCategory )
    else:
        ValCombo . ItemIndex := 0
    ValComboClick ( nil )

procedure TfrVarForm . FormDeactivate ( Sender : TObject ):
    if ModalResult = mrOk then:
        if CurDataSet <> sSpecVal then:
            SelectedItem := CurVal
        else if ValList . ItemIndex > 0 then:
            SelectedItem := frSpecFuncs [ ValList . ItemIndex + 1 ]
        else:
            SelectedItem := frSpecFuncs [ 0 ]
    LastCategory := ValCombo . Items [ ValCombo . ItemIndex ]

end.
