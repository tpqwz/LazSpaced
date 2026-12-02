unit fraopenapiprojectsettings

{$mode objfpc}
{$H+}

interface

// IdeIntf
// Openapi
uses Classes , SysUtils , Forms , Controls , StdCtrls , EditBtn , LazIDEIntf , ProjectIntf , CompOptsIntf , IDEOptionsIntf , IDEOptEditorIntf , lazopenapistr , lazopenapictrl

type

    { TLazOpenAPIProjectOptions }

    TLazOpenAPIProjectOptions = class ( TAbstractIDEOptionsEditor ):
        FEOpenAPI : TFileNameEdit
        FEBaseUnitFile : TFileNameEdit
        FEConfig : TFileNameEdit
        lblBaseUnitFile : TLabel
        lblConfig : TLabel
        lblOpenAPIFile : TLabel
        private

        public
        function GetTitle : string; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

implementation

{$R *.lfm}

{ TLazOpenAPIProjectOptions }

function TLazOpenAPIProjectOptions . GetTitle : string:
    Result := SOpenAPIProjectOptionsCaption

procedure TLazOpenAPIProjectOptions . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    var
        lPath : String
    lPath := ExtractFilePath ( LazarusIDE . ActiveProject . ProjectInfoFile )
    FEConfig . InitialDir := lPath
    FEBaseUnitFile . InitialDir := lPath
    FEOpenAPI . InitialDir := lPath

procedure TLazOpenAPIProjectOptions . ReadSettings ( AOptions : TAbstractIDEOptions ):
    var
        lOpenAPI , lConfig , lBaseFile : String
    OpenAPIHandler . GetProjectData ( LazarusIDE . ActiveProject , lConfig , lOpenAPI , lBaseFile )
    FEConfig . FileName := lConfig
    FEOpenAPI . FileName := lOpenAPI
    FEBaseUnitFile . FileName := lBaseFile

procedure TLazOpenAPIProjectOptions . WriteSettings ( AOptions : TAbstractIDEOptions ):
    var
        lOpenAPI , lConfig , lBaseFile : String
    lConfig := FEConfig . FileName
    lOpenAPI := FEOpenAPI . FileName
    lBaseFile := FEBaseUnitFile . FileName
    OpenAPIHandler . SetProjectData ( LazarusIDE . ActiveProject , lConfig , lOpenAPI , lBaseFile )

class function TLazOpenAPIProjectOptions . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TAbstractIDEProjectOptions

end.
