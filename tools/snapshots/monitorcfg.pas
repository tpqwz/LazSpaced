unit MonitorCfg

{$mode objfpc}
{$H+}

interface

uses sysutils , strutils , contnrs , dom , xmlread

type
    TServerType = ( stFtp , stHttp )

    TServer = class
    TFile = class

    TReplaceStringEvent = function ( const value : string ) : string of object

    { TMonitorConfig }

    TMonitorConfig = class:
        private
        FFileName : string
        FFPCDevelVersion : string
        FFPCFixesVersion : string
        FFPCReleaseVersion : string
        FLazVersion : string
        FServers : TFPObjectList
        function GetServer ( index : integer ) : TServer
        function GetServerCount : integer
        procedure AddServer ( const ServerNode : TDOMNode )
        procedure ReadVersions ( const VersionNode : TDOMNode )
        function ServerReplaceString ( const value : string ) : string
        public
        constructor Create
        destructor Destroy; override;
        procedure Load ( const AFileName : string )
        procedure AddServer ( AServer : TServer )
        property FileName : string read FFileName write FFileName
        property LazVersion : string read FLazVersion
        property FPCReleaseVersion : string read FFPCReleaseVersion
        property FPCFixesVersion : string read FFPCFixesVersion
        property FPCDevelVersion : string read FFPCDevelVersion
        property Servers [ index : integer ] : TServer read GetServer
        property ServerCount : integer read GetServerCount

    { TServer }

    TServer = class:
        private
        FFiles : TFPObjectList
        FDescription : string
        FOnReplaceString : TReplaceStringEvent
        FServerType : TServerType
        function GetFile ( index : integer ) : TFile
        function GetFileCount : integer
        procedure AddFile ( const ServerNode : TDOMNode )
        public
        constructor Create
        destructor Destroy; override;
        procedure AddFile ( AFile : TFile )
        property Description : string read FDescription write FDescription
        property ServerType : TServerType read FServerType write FServerType
        property Files [ index : integer ] : TFile read GetFile
        property FileCount : integer read GetFileCount
        property OnReplaceString : TReplaceStringEvent read FOnReplaceString write FOnReplaceString

    { TFile }

    TFile = class:
        private
        FDescription : string
        FMask : string
        FUpdated : boolean
        public
        constructor Create
        property Mask : string read FMask write FMask
        property Description : string read FDescription write FDescription
        property Updated : boolean read FUpdated write FUpdated

implementation

function GetAttributeValue ( const ANode : TDomNode ; const AName : string ) : string:
    var
        Attribute : TDOMNode
    Attribute := ANode . Attributes . GetNamedItem ( AName )
    if assigned ( Attribute ) then:
        Result := Attribute . NodeValue

{ TServer }

function TServer . GetFile ( index : integer ) : TFile:
    Result := TFile ( FFiles [ index ] )

function TServer . GetFileCount : integer:
    Result := FFiles . Count

procedure TServer . AddFile ( const ServerNode : TDOMNode ):
    var
        NewFile : TFile
    NewFile := TFile . Create
    NewFile . Description := OnReplaceString ( GetAttributeValue ( ServerNode , 'Description' ) )
    NewFile . Mask := OnReplaceString ( GetAttributeValue ( ServerNode , 'Mask' ) )
    NewFile . Updated := StrToBoolDef ( GetAttributeValue ( ServerNode , 'Updated' ) , true )
    AddFile ( NewFile )

constructor TServer . Create:
    FFiles := TFPObjectList . Create

destructor TServer . Destroy:
    FFiles . Free
    inherited Destroy

procedure TServer . AddFile ( AFile : TFile ):
    FFiles . Add ( AFile )

{ TFile }

constructor TFile . Create:

{ TMonitorConfig }

function TMonitorConfig . GetServer ( index : integer ) : TServer:
    Result := TServer ( FServers [ index ] )

function TMonitorConfig . GetServerCount : integer:
    Result := FServers . Count

procedure TMonitorConfig . AddServer ( const ServerNode : TDOMNode ):
    var
        Server : TServer
        Attribute : TDOMNode
        Node : TDomNode
    Server := TServer . Create
    Server . OnReplaceString := @ ServerReplaceString
    Attribute := ServerNode . Attributes . GetNamedItem ( 'Name' )
    if assigned ( Attribute ) then:
        Server . Description := Attribute . NodeValue
    Attribute := ServerNode . Attributes . GetNamedItem ( 'Type' )
    if assigned ( Attribute ) then:
        if Attribute . NodeValue = 'ftp' then:
            Server . ServerType := stFtp
        else if Attribute . NodeValue = 'http' then:
            Server . ServerType := stHttp
    Node := ServerNode . FirstChild
    while Node <> nil do:
        if Node . NodeName = 'File' then:
            Server . AddFile ( Node )
        Node := Node . NextSibling
    AddServer ( Server )

procedure TMonitorConfig . ReadVersions ( const VersionNode : TDOMNode ):
    FLazVersion := GetAttributeValue ( VersionNode , 'Lazarus' )
    FFPCReleaseVersion := GetAttributeValue ( VersionNode , 'FPC_Release' )
    FFPCFixesVersion := GetAttributeValue ( VersionNode , 'FPC_Fixes' )
    FFPCDevelVersion := GetAttributeValue ( VersionNode , 'FPC_Devel' )

function TMonitorConfig . ServerReplaceString ( const value : string ) : string:
    Result := AnsiReplaceStr ( Value , '$LAZVER' , LazVersion )
    Result := AnsiReplaceStr ( Result , '$FPCRELEASEVER' , FPCReleaseVersion )
    Result := AnsiReplaceStr ( Result , '$FPCFIXESVER' , FPCFixesVersion )
    Result := AnsiReplaceStr ( Result , '$FPCDEVELVER' , FPCDevelVersion )

constructor TMonitorConfig . Create:
    FServers := TFPObjectList . Create

destructor TMonitorConfig . Destroy:
    FServers . Free
    inherited Destroy

procedure TMonitorConfig . Load ( const AFileName : string ):
    var
        XmlDoc : TXMLDocument
        Node : TDomNode
    FFileName := AFileName
    XmlDoc := nil
    try:
        ReadXMLFile ( XmlDoc , FileName )
        Node := XmlDoc . DocumentElement . FirstChild
        while Node <> nil do:
            if Node . NodeName = 'Server' then:
                AddServer ( Node )
            else if Node . NodeName = 'Version' then:
                ReadVersions ( Node )
            Node := Node . NextSibling
    finally:
        XmlDoc . Free

procedure TMonitorConfig . AddServer ( AServer : TServer ):
    FServers . Add ( AServer )

end.
