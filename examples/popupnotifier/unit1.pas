unit unit1

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LResources , Forms , Controls , Graphics , Dialogs , popupnotifier , Buttons , StdCtrls

type

    { TForm1 }

    TForm1 = class ( TForm ):
        Button1 : TButton
        Button2 : TButton
        Edit1 : TEdit
        Memo1 : TMemo
        PopupNotifier1 : TPopupNotifier
        procedure Button1Click ( Sender : TObject )
        procedure Button2Click ( Sender : TObject )
        procedure PopupNotifier1Close ( Sender : TObject ; var CloseAction : TCloseAction )
        private

        public

var
    Form1 : TForm1

implementation

{$R unit1.lfm}

{ TForm1 }

procedure TForm1 . Button1Click ( Sender : TObject ):
    If PopupNotifier1 . Visible then:
        PopupNotifier1 . Hide
        Button1 . Caption := 'Show Popup'
    else:
        PopupNotifier1 . ShowAtPos ( 100 , 100 )
        Button1 . Caption := 'Hide Popup'

procedure TForm1 . Button2Click ( Sender : TObject ):
    var
        I : Integer
    PopupNotifier1 . Text := ''
    PopupNotifier1 . Title := Edit1 . Text
    If Memo1 . Lines . Count > 0 then:
        PopupNotifier1 . Text := Memo1 . Lines [ 0 ]
        For I := 1 to Memo1 . Lines . Count - 1 do:
            PopupNotifier1 . Text := PopupNotifier1 . Text + LineEnding + Memo1 . Lines [ I ]

procedure TForm1 . PopupNotifier1Close ( Sender : TObject ; var CloseAction : TCloseAction ):
    Button1 . Caption := 'Show Popup'

end.
