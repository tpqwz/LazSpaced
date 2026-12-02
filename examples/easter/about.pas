UNIT about

{$mode objfpc}
{$H+}

interface

USES Classes , SysUtils , LResources , Forms , Controls , Graphics , Dialogs , StdCtrls , Buttons

type
    TAboutBox = CLASS ( TForm ):
        CloseButton : TBUTTON
        Label1 : TLABEL
        Label2 : TLABEL
        Warn2Label : TLABEL
        Warn1Label : TLABEL
        Warn3Label : TLABEL
        PROCEDURE Button1CLICK ( Sender : TObject )

var
    AboutBox : TAboutBox

implementation

{$R about.lfm}

{ TAboutBox }

PROCEDURE TAboutBox . Button1CLICK ( Sender : TObject ):
    Close

end.
