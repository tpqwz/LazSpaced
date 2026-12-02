unit LR_EditVariables

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , FileUtil , Forms , Controls , Graphics , Dialogs , StdCtrls , Buttons , ButtonPanel , LR_Intrp

type

    { TlrEditVariablesForm }

    TlrEditVariablesForm = class ( TForm ):
        BitBtn1 : TBitBtn
        ButtonPanel1 : TButtonPanel
        Label1 : TLabel
        Label2 : TLabel
        Label3 : TLabel
        ListBox1 : TListBox
        Memo2 : TMemo
        procedure BitBtn1Click ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure ListBox1Click ( Sender : TObject )
        private
        EditItem : integer
        ValList : TStringList
        public
        procedure LoadParamList ( AVars : TfrVariables )
        procedure SaveParamList ( AVars : TfrVariables )

var
    lrEditVariablesForm : TlrEditVariablesForm

implementation
uses lr_expres

{$R *.lfm}

{ TlrEditVariablesForm }

procedure TlrEditVariablesForm . ListBox1Click ( Sender : TObject ):
    if ( ListBox1 . Items . Count > 0 ) and ( ListBox1 . ItemIndex > - 1 ) and ( ListBox1 . ItemIndex < ListBox1 . Items . Count ) then:
        if EditItem > - 1 then:
            ValList . Values [ ListBox1 . Items [ EditItem ] ] := Memo2 . Text
        EditItem := ListBox1 . ItemIndex
        Memo2 . Text := ValList . Values [ ListBox1 . Items [ EditItem ] ]

procedure TlrEditVariablesForm . FormCreate ( Sender : TObject ):
    ValList := TStringList . Create
    Memo2 . Text := ''

procedure TlrEditVariablesForm . BitBtn1Click ( Sender : TObject ):
    var
        EF : TlrExpresionEditorForm
    EF := TlrExpresionEditorForm . Create ( Application )
    if EF . ShowModal = mrOk then:
        Memo2 . Text := EF . ResultExpresion
    EF . Free

procedure TlrEditVariablesForm . FormDestroy ( Sender : TObject ):
    FreeAndNil ( ValList )

procedure TlrEditVariablesForm . LoadParamList ( AVars : TfrVariables ):
    var
        i : integer
    ListBox1 . Items . Clear
    for i := 0 to AVars . Count - 1 do:
        ListBox1 . Items . Add ( AVars . Name [ i ] )
        ValList . Values [ AVars . Name [ i ] ] := AVars . Value [ i ]
    EditItem := - 1
    Memo2 . Enabled := ListBox1 . Items . Count > 0
    ListBox1 . Enabled := ListBox1 . Items . Count > 0
    if ListBox1 . Items . Count > 0 then:
        ListBox1 . ItemIndex := 0
        ListBox1Click ( nil )

procedure TlrEditVariablesForm . SaveParamList ( AVars : TfrVariables ):
    var
        i : integer
    ListBox1Click ( nil )
    AVars . Clear
    for i := 0 to ListBox1 . Items . Count - 1 do:
        AVars [ ListBox1 . Items [ i ] ] := ValList . Values [ ListBox1 . Items [ i ] ]

end.
