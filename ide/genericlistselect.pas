unit GenericListSelect

{$mode objfpc}
{$H+}

interface

// LCL
uses Classes , SysUtils , Controls , Forms , Dialogs , StdCtrls , ButtonPanel , LCLType

type
    TGenericListSelectForm = class ( TForm ):
        ButtonPanel1 : TButtonPanel
        ListBox : TListBox
        InfoLabel : TLabel
        procedure FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure FormShow ( Sender : TObject )
        procedure ListBoxSelectionChange ( Sender : TObject ; User : boolean )
        procedure ListBoxDblClick ( Sender : TObject )
        private
        procedure UpdateButtons

implementation

{$R *.lfm}

procedure TGenericListSelectForm . FormShow ( Sender : TObject ):
    UpdateButtons

procedure TGenericListSelectForm . FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if ( Key = VK_RETURN ) and ( Shift = [ ssCtrl ] ) then:
        if ButtonPanel1 . OKButton . IsEnabled then:
            Key := 0
            ModalResult := mrOK

procedure TGenericListSelectForm . ListBoxSelectionChange ( Sender : TObject ; User : boolean ):
    UpdateButtons

procedure TGenericListSelectForm . ListBoxDblClick ( Sender : TObject ):
    if ListBox . ItemIndex >= 0 then:
        ModalResult := mrOK

procedure TGenericListSelectForm . UpdateButtons:
    var
        i : integer
    for i := 0 to ListBox . Items . Count - 1 do:
        if ListBox . Selected [ i ] then:
            ButtonPanel1 . OKButton . Enabled := true
            exit
    ButtonPanel1 . OKButton . Enabled := false

end.
