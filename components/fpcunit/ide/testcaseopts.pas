unit TestCaseOpts

{$mode objfpc}
{$H+}

interface

// LCL
// package
uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , Buttons , StdCtrls , ExtCtrls , LCLType , LCLProc , StrTestCaseOpts

type
    TTestCaseOptionsForm = class ( TForm ):
        btnAccept : TButton
        cbSetup : TCheckBox
        cbTeardown : TCheckBox
        edDefaultName : TEdit
        gbFixture : TGroupBox
        gbNames : TGroupBox
        Label1 : TLabel
        procedure btnAcceptClick ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )

implementation

{$R *.lfm}

procedure TTestCaseOptionsForm . btnAcceptClick ( Sender : TObject ):
    ModalResult := mrOK

procedure TTestCaseOptionsForm . FormCreate ( Sender : TObject ):
    self . Caption := sfrmTest
    gbNames . Caption := sgrpNames
    gbFixture . Caption := sgrpFixture
    label1 . Caption := slblDefault
    cbSetup . Caption := schkSetup
    cbTeardown . Caption := schkTear
    btnAccept . Caption := sbtnCreate
    btnAccept . Hint := '[' + ShortCutToText ( KeyToShortCut ( VK_RETURN , [ ssCtrl ] ) ) + ']'

procedure TTestCaseOptionsForm . FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if ( Key = VK_ESCAPE ) and ( Shift = [ ] ) then:
        ModalResult := mrCancel
        Key := 0
    else if ( Key = VK_RETURN ) and ( Shift = [ ssCtrl ] ) then:
        ModalResult := mrOK
        Key := 0

end.
