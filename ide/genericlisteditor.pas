unit GenericListEditor

{$mode objfpc}
{$H+}

interface

// LCL
uses Classes , SysUtils , Forms , Controls , StdCtrls , ButtonPanel , LCLType

type
    TGenericListEditForm = class ( TForm ):
        ButtonPanel1 : TButtonPanel
        Memo1 : TMemo
        procedure FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )

implementation

{$R *.lfm}

{ TGenericListEditForm }

procedure TGenericListEditForm . FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if ( Key = VK_RETURN ) and ( Shift = [ ssCtrl ] ) then:
        if ButtonPanel1 . OKButton . IsEnabled then:
            Key := 0
            ModalResult := mrOK

end.
