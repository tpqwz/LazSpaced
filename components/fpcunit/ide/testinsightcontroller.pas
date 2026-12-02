unit TestInsightController

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils

const
    DefaultPort = 6789
    DefaultAutoFetchTests = True
    DefaultBasePath = '/tests'
    TestInsightConfig = 'TestInsight.xml'

type

    { TTestInsightOptions }

    TTestInsightOptions = class ( TPersistent ):
        private
        FAutoFetchTests : Boolean
        FBasePath : String
        FPort : Word
        public
        Constructor Create
        procedure Reset; virtual;
        procedure LoadFromFile ( FileName : String )
        procedure SaveToFile ( FileName : String )
        Property Port : Word Read FPort Write FPort
        property BasePath : String Read FBasePath Write FBasePath
        Property AutoFetchTests : Boolean Read FAutoFetchTests Write FautoFetchTests

    { TTestInsightController }

    TTestInsightController = class ( TObject ):
        private
        class var
        _instance : TTestInsightController
        Class constructor Init
        Class destructor Done
        private
        FOptions : TTestInsightOptions
        public
        public
        Constructor Create
        Destructor Destroy; override;
        class property
        Instance : TTestInsightController Read _instance
        Property Options : TTestInsightOptions Read FOptions

Function gTestInsightController : TTestInsightController

implementation

Uses BaseIDEIntf , LazConfigStorage

const
    KeyPort = 'Port/Value'
    KeyAutoFetchTests = 'AutoFetchTests/Value'
    KeyBasePath = 'BasePath/Value'

function gTestInsightController : TTestInsightController:
    Result := TTestInsightController . Instance

{ TTestInsightOptions }

procedure TTestInsightOptions . SaveToFile ( FileName : String ):
    var
        Cfg : TConfigStorage
    Cfg := GetIDEConfigStorage ( Filename , False )
    try:
        Cfg . SetDeleteValue ( KeyPort , Port , DefaultPort )
        Cfg . SetDeleteValue ( KeyBasePath , BasePath , DefaultBasePath )
        Cfg . SetDeleteValue ( KeyAutoFetchTests , AutoFetchTests , DefaultAutoFetchTests )
        Cfg . WriteToDisk

    finally:
        Cfg . Free

constructor TTestInsightOptions . Create:
    Reset

procedure TTestInsightOptions . Reset:
    Port := DefaultPort
    BasePath := DefaultBasePath
    AutoFetchTests := DefaultAutoFetchTests

procedure TTestInsightOptions . LoadFromFile ( FileName : String ):
    var
        Cfg : TConfigStorage
    Cfg := GetIDEConfigStorage ( Filename , True )
    try:
        Port := Cfg . GetValue ( KeyPort , DefaultPort )
        BasePath := Cfg . GetValue ( KeyBasePath , DefaultBasePath )
        AutoFetchTests := Cfg . GetValue ( KeyAutoFetchTests , DefaultAutoFetchTests )
    finally:
        Cfg . Free

{ TTestInsightController }

class constructor TTestInsightController . Init:
    _Instance := TTestInsightController . Create

class destructor TTestInsightController . Done:
    FreeAndNil ( _Instance )

constructor TTestInsightController . Create:
    FOptions := TTestInsightOptions . Create

destructor TTestInsightController . Destroy:
    FreeAndNil ( FOptions )
    inherited Destroy

end.
