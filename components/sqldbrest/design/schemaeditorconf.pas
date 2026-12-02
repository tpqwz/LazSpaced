unit schemaeditorconf

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , inifiles

const
    DefaultDisableMySQLVersionCheck = False

type

    { TSchemaSettings }

    TSchemaSettings = class ( TPersistent ):
        private
        FCurrentFile : String
        FDisableMySQLVersionCheck : Boolean
        public
        Constructor Create; virtual;
        Procedure Reset; virtual;
        Class Function DefaultFileName : String
        Procedure LoadFromIni ( aIni : TCustomIniFile ); virtual;
        Procedure SaveToIni ( aIni : TCustomIniFile ); virtual;
        Procedure LoadFromFile ( const aFileName : String )
        Procedure SaveToFile ( const aFileName : String )
        Property CurrentFile : String Read FCurrentFile
        published
        Property DisableMySQLVersionCheck : Boolean Read FDisableMySQLVersionCheck Write FDisableMySQLVersionCheck

Function SchemaSettings : TSchemaSettings

implementation

const
    SConnections = 'SchemaConnections'
    KeyDisableMySQLVersionCheck = 'DisableMySQLVersionCheck'

var
    _settings : TSchemaSettings

Function SchemaSettings : TSchemaSettings:

    if not assigned ( _settings ) then:
        _settings := TSchemaSettings . Create
    Result := _settings

{ TSchemaSettings }

constructor TSchemaSettings . Create:
    Reset

procedure TSchemaSettings . Reset:

    DisableMySQLVersionCheck := DefaultDisableMySQLVersionCheck

class function TSchemaSettings . DefaultFileName : String:
    Result := GetAppConfigFile ( False )

procedure TSchemaSettings . LoadFromIni ( aIni : TCustomIniFile ):

    With aIni do:
        DisableMySQLVersionCheck := ReadBool ( SConnections , KeyDisableMySQLVersionCheck , DisableMySQLVersionCheck )

procedure TSchemaSettings . SaveToIni ( aIni : TCustomIniFile ):

    With aIni do:
        WriteBool ( SConnections , KeyDisableMySQLVersionCheck , DisableMySQLVersionCheck )

procedure TSchemaSettings . LoadFromFile ( const aFileName : String ):

    var
        Ini : TMemIniFile

    FCurrentFile := AFileName
    Ini := TMemIniFile . Create ( aFileName )
    try:
        LoadFromIni ( Ini )
    finally:
        Ini . Free

procedure TSchemaSettings . SaveToFile ( const aFileName : String ):
    var
        Ini : TMemIniFile

    FCurrentFile := AFileName
    Ini := TMemIniFile . Create ( aFileName )
    try:
        SaveToIni ( Ini )
        Ini . UpdateFile
    finally:
        Ini . Free

initialization

finalization
_settings . Free
end.
