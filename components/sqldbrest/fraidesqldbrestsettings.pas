unit fraidesqldbrestsettings

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , StdCtrls , ColorBox , Dialogs , SpinEx , IDEOptionsIntf , IDEOptEditorIntf

type

    { TSQLDBRestConfigFrame }

    TSQLDBRestConfigFrame = class ( TAbstractIDEOptionsEditor ):
        cbSkipMysqlVersionCheck : TCheckBox
        private

        public
        function GetTitle : String; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( {%H-} AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( {%H-} AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

implementation

uses schemaeditorconf

{$R *.lfm}

{ TSQLDBRestConfigFrame }

function TSQLDBRestConfigFrame . GetTitle : String:
    Result := 'SQLDBRest Editor'

procedure TSQLDBRestConfigFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):

procedure TSQLDBRestConfigFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    cbSkipMysqlVersionCheck . Checked := SchemaSettings . DisableMySQLVersionCheck

procedure TSQLDBRestConfigFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    SchemaSettings . DisableMySQLVersionCheck := cbSkipMysqlVersionCheck . Checked
    SchemaSettings . SaveToFile ( SchemaSettings . CurrentFile )

class function TSQLDBRestConfigFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := IDEEditorGroups . GetByIndex ( GroupEnvironment ) ^ . GroupClass

end.
