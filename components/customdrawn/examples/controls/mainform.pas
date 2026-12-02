unit MainForm

{$mode objfpc}
{$H+}

interface

//        LazLogger,
// other forms
// CD
uses Classes , SysUtils , FileUtil , Forms , Controls , Graphics , Dialogs , StdCtrls , TypInfo , ToolBarTest , ButtonTest , customdrawndrawers , customdrawn_common , customdrawn_mac , customdrawn_winxp

type

    { TFormCDControlsTest }

    TFormCDControlsTest = class ( TForm ):
        Button1 : TButton
        Button2 : TButton
        comboDrawer : TComboBox
        Label1 : TLabel
        procedure Button1Click ( Sender : TObject )
        procedure Button2Click ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        private
        { private declarations }
        public
        { public declarations }

var
    FormCDControlsTest : TFormCDControlsTest

implementation

{$R *.lfm}

{ TFormCDControlsTest }

procedure TFormCDControlsTest . Button1Click ( Sender : TObject ):
    FormToolBar . ShowModal ( )

procedure TFormCDControlsTest . Button2Click ( Sender : TObject ):
    FormButtons . ShowModal ( )

procedure TFormCDControlsTest . FormCreate ( Sender : TObject ):
    var
        lStyle : TCDDrawStyle
        lStr : string
    for lStyle in TCDDrawStyle do:
        lStr := GetEnumName ( TypeInfo ( TCDDrawStyle ) , integer ( lStyle ) )
        comboDrawer . Items . Add ( lStr )
    comboDrawer . ItemIndex := 1

end.
