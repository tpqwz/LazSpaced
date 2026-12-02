unit fraprojectdelphioptions

{$mode objfpc}
{$H+}

interface

// IdeIntf
uses Classes , SysUtils , Forms , Controls , StdCtrls , LazLoggerBase , LazFileUtils , LazUTF8 , LazIDEIntf , ProjectIntf , IDEOptionsIntf , IDEOptEditorIntf , delphioptions , strdelphitool , delphitool

type

    { TProjectDelphiOptionsFrame }

    TProjectDelphiOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        cbAdditionalOptions : TComboBox
        cbGenConfigFile : TCheckBox
        lblAdditionalOptions : TLabel
        private

        public
        function GetTitle : string; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

implementation

{$R *.lfm}

{ TProjectDelphiOptionsFrame }

function TProjectDelphiOptionsFrame . GetTitle : string:
    Result := SDelphiLocalizedParserName

procedure TProjectDelphiOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    lblAdditionalOptions . Caption := SDelphiCompilerArgs
    cbGenConfigFile . Caption := SGenerateConfigFileCaption

procedure TProjectDelphiOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    var
        Prj : TLazProject

    if AOptions = nil then:
    Prj := LazarusIDE . ActiveProject
    cbGenConfigFile . Checked := Prj . GenerateDelphiConfigFile
    cbAdditionalOptions . Text := Prj . AdditionalDelphiOptions

procedure TProjectDelphiOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    var
        Prj : TLazProject

    if AOptions = nil then:
    Prj := LazarusIDE . ActiveProject
    Prj . GenerateDelphiConfigFile := cbGenConfigFile . Checked
    Prj . AdditionalDelphiOptions := cbAdditionalOptions . Text

class function TProjectDelphiOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TAbstractIDEProjectOptions

end.
