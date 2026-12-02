unit dbconfiggui

{$mode objfpc}
{$H+}

interface

uses Forms , Dialogs , StdCtrls , dbconfig

type
    TConnectionTestFunction = function ( ChosenConfig : TDBConnectionConfig ) : boolean of object
    { TDBConfigForm }

    TDBConfigForm = class ( TForm ):
        OKButton : TButton
        CancelButton : TButton
        TestButton : TButton
        ConnectorType : TComboBox
        Host : TEdit
        Database : TEdit
        Label1 : TLabel
        Label2 : TLabel
        Label3 : TLabel
        Label4 : TLabel
        Label5 : TLabel
        Password : TEdit
        User : TEdit
        procedure ConnectorTypeEditingDone ( Sender : TObject )
        procedure DatabaseEditingDone ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure FormShow ( Sender : TObject )
        procedure HostEditingDone ( Sender : TObject )
        procedure PasswordEditingDone ( Sender : TObject )
        procedure TestButtonClick ( Sender : TObject )
        procedure UserEditingDone ( Sender : TObject )
        private
        FConnectionConfig : TDBConnectionConfig
        FConnectionTestFunction : TConnectionTestFunction
        FSetupComplete : boolean
        public
        property Config : TDBConnectionConfig read FConnectionConfig
        property ConnectionTestCallback : TConnectionTestFunction write FConnectionTestFunction

var
    DBConfigForm : TDBConfigForm

implementation

{$R *.lfm}

{ TDBConfigForm }

procedure TDBConfigForm . TestButtonClick ( Sender : TObject ):
    // Call callback with settings, let it figure out if connection succeeded and
    // get test result back
    if assigned ( FConnectionTestFunction ) and assigned ( FConnectionConfig ) then:
        if FConnectionTestFunction ( FConnectionConfig ) then:
            showmessage ( 'Connection test succeeded.' )
        else:
            showmessage ( 'Connection test failed.' )
    else:
        showmessage ( 'Error: connection test code has not been implemented.' )

procedure TDBConfigForm . UserEditingDone ( Sender : TObject ):
    FConnectionConfig . DBUser := User . Text

procedure TDBConfigForm . FormCreate ( Sender : TObject ):
    FConnectionConfig := TDBConnectionConfig . Create
    FSetupComplete := false

procedure TDBConfigForm . ConnectorTypeEditingDone ( Sender : TObject ):
    FConnectionConfig . DBType := ConnectorType . Text

procedure TDBConfigForm . DatabaseEditingDone ( Sender : TObject ):
    FConnectionConfig . DBPath := Database . Text

procedure TDBConfigForm . FormDestroy ( Sender : TObject ):
    FConnectionConfig . Free

procedure TDBConfigForm . FormShow ( Sender : TObject ):
    if not FSetupComplete then:
        // Only do this once in form's lifetime
        FSetupComplete := true
        ConnectorType . Text := FConnectionConfig . DBType
        Host . Text := FConnectionConfig . DBHost
        Database . Text := FConnectionConfig . DBPath
        User . Text := FConnectionConfig . DBUser
        Password . Text := FConnectionConfig . DBPassword

procedure TDBConfigForm . HostEditingDone ( Sender : TObject ):
    FConnectionConfig . DBHost := Host . Text

procedure TDBConfigForm . PasswordEditingDone ( Sender : TObject ):
    FConnectionConfig . DBPassword := Password . Text

end.
