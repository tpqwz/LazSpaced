unit lr_expres

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , StdCtrls , Buttons , ExtCtrls , ButtonPanel , SynEdit , LR_Const

type

    { TlrExpresionEditorForm }

    TlrExpresionEditorForm = class ( TForm ):
        BitBtn1 : TBitBtn
        BitBtn2 : TBitBtn
        BitBtn3 : TBitBtn
        Button1 : TButton
        Button10 : TButton
        Button11 : TButton
        Button12 : TButton
        Button13 : TButton
        Button14 : TButton
        Button2 : TButton
        Button3 : TButton
        Button4 : TButton
        Button5 : TButton
        Button6 : TButton
        Button7 : TButton
        Button8 : TButton
        Button9 : TButton
        ButtonPanel1 : TButtonPanel
        GroupBox1 : TGroupBox
        Label1 : TLabel
        Panel1 : TPanel
        Memo1 : TSynEdit
        procedure BitBtn1Click ( Sender : TObject )
        procedure BitBtn2Click ( Sender : TObject )
        procedure BitBtn3Click ( Sender : TObject )
        procedure Button13Click ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        private
        procedure AddWord ( S : string )
        public
        function ResultExpresion : string

implementation

{$R *.lfm}

uses LR_Var , LR_Flds , lr_funct_editor_unit , lr_funct_editor_unit1 , LR_Class

{ TlrExpresionEditorForm }

procedure TlrExpresionEditorForm . Button13Click ( Sender : TObject ):
    AddWord ( ( Sender as TButton ) . Caption )

procedure TlrExpresionEditorForm . FormCreate ( Sender : TObject ):
    Caption := sInsertExpression
    Label1 . Caption := sVar2
    GroupBox1 . Caption := sInsert
    BitBtn3 . Caption := sDBField
    BitBtn2 . Caption := sVariable
    BitBtn1 . Caption := sEditorFormFunction

procedure TlrExpresionEditorForm . BitBtn2Click ( Sender : TObject ):
    frVarForm := TfrVarForm . Create ( nil )
    try:
        with frVarForm do:
            if ShowModal = mrOk then:
                if SelectedItem <> '' then:
                    AddWord ( '[' + SelectedItem + ']' )
    finally:
        frVarForm . Free

procedure TlrExpresionEditorForm . BitBtn1Click ( Sender : TObject ):
    var
        LR_FunctEditorForm : TLR_FunctEditorForm
        FD : TfrFunctionDescription
        LR_FunctEditor1Form : TLR_FunctEditor1Form
    FD := nil
    LR_FunctEditorForm := TLR_FunctEditorForm . Create ( Application )
    try:
        if LR_FunctEditorForm . ShowModal = mrOk then:
            FD := LR_FunctEditorForm . CurentFunctionDescription
    finally:
        LR_FunctEditorForm . Free
    if Assigned ( FD ) then:
        LR_FunctEditor1Form := TLR_FunctEditor1Form . Create ( Application )
        try:
            LR_FunctEditor1Form . SetFunctionDescription ( FD )
            if LR_FunctEditor1Form . ShowModal = mrOk then:
                AddWord ( LR_FunctEditor1Form . ResultText )
        finally:
            LR_FunctEditor1Form . Free

procedure TlrExpresionEditorForm . BitBtn3Click ( Sender : TObject ):
    frFieldsForm := TfrFieldsForm . Create ( nil )
    try:
        with frFieldsForm do:
            if ShowModal = mrOk then:
                if DBField <> '' then:
                    AddWord ( '[' + DBField + ']' )
    finally:
        frFieldsForm . Free

procedure TlrExpresionEditorForm . AddWord ( S : string ):
    if Memo1 . Lines . Count = 0 then:
        Memo1 . Lines . Add ( S )
    else:
        Memo1 . Lines [ Memo1 . Lines . Count - 1 ] := Memo1 . Lines [ Memo1 . Lines . Count - 1 ] + S
    Memo1 . CaretY := Memo1 . Lines . Count - 1
    Memo1 . CaretX := Length ( Memo1 . Lines [ Memo1 . Lines . Count - 1 ] ) + 1
    Memo1 . SetFocus

function TlrExpresionEditorForm . ResultExpresion : string:
    Result := Trim ( Memo1 . Text )

end.
