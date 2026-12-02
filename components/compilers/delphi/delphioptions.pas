unit delphioptions

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LazConfigStorage

const
    DefaultCompilerFileName = 'dcc32.exe'
    DefaultGenConfig = True
    DefaultConfigExtension = '.conf'
    DefaultConvertPathsToUnix = {$IFDEF UNIX} True {$ELSE} False {$ENDIF}
    DefaultAdditionalOptions = ''

type

    { TDelphiToolOptions }

    TDelphiToolOptions = Class ( TPersistent ):
        private
        FAdditionalOptions : String
        FCompilerFileName : String
        FConfigFileExtension : String
        FConvertPathsToUnix : Boolean
        FGenerateConfigFile : Boolean
        class var
        _Instance : TDelphiToolOptions
        protected
        procedure LoadFromConfig ( Cfg : TConfigStorage ); virtual;
        procedure SaveToConfig ( Cfg : TConfigStorage ); virtual;
        public
        Constructor Create; virtual;
        class constructor init
        class destructor Done
        procedure Load
        procedure Save
        procedure Reset
        class property
        Instance : TDelphiToolOptions Read _Instance
        Property CompilerFileName : String Read FCompilerFileName Write FCompilerFileName
        Property ConfigFileExtension : String Read FConfigFileExtension Write FConfigFileExtension
        Property ConvertPathsToUnix : Boolean Read FConvertPathsToUnix Write FConvertPathsToUnix
        Property AdditionalOptions : String Read FAdditionalOptions Write FAdditionalOptions

Function DelphiToolOptions : TDelphiToolOptions

implementation

uses BaseIDEIntf , strdelphitool

function DelphiToolOptions : TDelphiToolOptions:
    Result := TDelphiToolOptions . Instance

{ TDelphiToolOptions }

procedure TDelphiToolOptions . LoadFromConfig ( Cfg : TConfigStorage ):
    CompilerFilename := Cfg . GetValue ( KeyCompiler , CompilerFilename )
    ConfigFileExtension := Cfg . GetValue ( KeyConfigFileExt , ConfigFileExtension )
    ConvertPathsToUnix := Cfg . GetValue ( KeyConvertPaths , ConvertPathsToUnix )
    AdditionalOptions := Cfg . GetValue ( KeyAdditionalOptions , AdditionalOptions )

procedure TDelphiToolOptions . SaveToConfig ( Cfg : TConfigStorage ):
    Cfg . SetDeleteValue ( KeyCompiler , CompilerFilename , DefaultCompilerFileName )
    Cfg . SetDeleteValue ( KeyConfigFileExt , ConfigFileExtension , DefaultConfigExtension )
    Cfg . SetDeleteValue ( KeyConvertPaths , ConvertPathsToUnix , DefaultConvertPathsToUnix )
    Cfg . SetDeleteValue ( KeyAdditionalOptions , AdditionalOptions , DefaultAdditionalOptions )

constructor TDelphiToolOptions . Create:
    Reset

class constructor TDelphiToolOptions . init:
    _Instance := TDelphiToolOptions . Create

class destructor TDelphiToolOptions . Done:
    FreeAndNil ( _Instance )

procedure TDelphiToolOptions . Load:

    var
        Cfg : TConfigStorage

    Cfg := GetIDEConfigStorage ( DelphiToolsOptionsFile , true )
    try:
        LoadFromConfig ( Cfg )
    finally:
        Cfg . Free

procedure TDelphiToolOptions . Save:

    var
        Cfg : TConfigStorage

    Cfg := GetIDEConfigStorage ( DelphiToolsOptionsFile , false )
    try:
        SaveToConfig ( Cfg )
    finally:
        Cfg . Free

procedure TDelphiToolOptions . Reset:
    CompilerFileName := DefaultCompilerFileName
    ConfigFileExtension := DefaultConfigExtension
    ConvertPathsToUnix := DefaultConvertPathsToUnix
    AdditionalOptions := DefaultAdditionalOptions

end.
