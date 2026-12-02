unit dlgeditorsettings

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , StdCtrls , ButtonPanel

type

    { TSchemaEditorSettingsDialog }

    TSchemaEditorSettingsDialog = class ( TForm ):
        BPSettings : TButtonPanel
        cbDisableVersionCheck : TCheckBox
        GBConnections : TGroupBox
        procedure FormClose ( Sender : TObject ; var CloseAction : TCloseAction )
        procedure FormShow ( Sender : TObject )
        private

        public
        Procedure LoadSettings
        Procedure SaveSettings

var
    SchemaEditorSettingsDialog : TSchemaEditorSettingsDialog

implementation

uses schemaeditorconf

{$R *.lfm}

{ TSchemaEditorSettingsDialog }

procedure TSchemaEditorSettingsDialog . FormShow ( Sender : TObject ):
    LoadSettings

procedure TSchemaEditorSettingsDialog . LoadSettings:
    cbDisableVersionCheck . Checked := SchemaSettings . DisableMySQLVersionCheck

procedure TSchemaEditorSettingsDialog . SaveSettings:
    SchemaSettings . DisableMySQLVersionCheck := cbDisableVersionCheck . Checked
    if SchemaSettings . CurrentFile <> '' then:
        SchemaSettings . SaveToFile ( SchemaSettings . CurrentFile )

procedure TSchemaEditorSettingsDialog . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    if ModalResult = mrOK then:
        SaveSettings

end.
