unit Unit1

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , FileUtil , LR_Class , LR_DBSet , Forms , Controls , Graphics , Dialogs , StdCtrls , BufDataset , db

type

    { TForm1 }

    TForm1 = class ( TForm ):
        BufDataset1 : TBufDataset
        Button1 : TButton
        CheckBox1 : TCheckBox
        CheckBox2 : TCheckBox
        frDBDataSet1 : TfrDBDataSet
        frReport1 : TfrReport
        procedure Button1Click ( Sender : TObject )
        procedure CheckBox1Change ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure frReport1BeginBand ( Band : TfrBand )
        private
        { private declarations }
        public
        { public declarations }

var
    Form1 : TForm1

implementation

{$R *.lfm}

{ TForm1 }

procedure TForm1 . FormCreate ( Sender : TObject ):
    var
        i : Integer

    BufDataset1 . CreateDataset
    for i := 1 to 10 do:
        BufDataset1 . AppendRecord ( [ i ] )

procedure TForm1 . frReport1BeginBand ( Band : TfrBand ):
    if CheckBox1 . Checked and ( Band . Name = 'Child1' ) then:
        Band . Visible := ( ( BufDataset1 . FieldByName ( 'FIELD1' ) . Value mod 2 ) = 0 )
        Band . PrintChildIfNotVisible := CheckBox2 . Checked

procedure TForm1 . Button1Click ( Sender : TObject ):
    frReport1 . ShowReport

procedure TForm1 . CheckBox1Change ( Sender : TObject ):
    CheckBox2 . Visible := CheckBox1 . Checked

end.
