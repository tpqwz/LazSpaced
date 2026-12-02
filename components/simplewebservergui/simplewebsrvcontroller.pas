{
  Author: Mattias Gaertner

Working:
- Start/Stop compileserver
- server log
- on socketerror find conflicting process (Linux, Windows, Macos)
- on socketerror find free port (Linux, Windows, Macos)
- option: port
- option: interfaceaddress
- change port
- add/delete location
- enable/disable location
- list of locations: location, enabled, filepath, lpi
- floating/dockable window
- IDE menu item: View / Simple Web Server
- options frame
- apply options: restart server
- stop server on close IDE
- options: check and warn about wrong values
- BindAny
- IDE macros SWSPort,SWSAddress, SWSExe
- listview
- delete button
- custom http servers on different ports
  - check port conflict
  - changing main port: check conflict with custom servers
  - list in window
  - stop all on close
- dialog to add user folder

ToDos:
 - log with time and port
 - ide macro SWSExe param: 'base', 'used' and ''
 - Windows: add GetUDPTable2
 - SSL
}
unit SimpleWebSrvController

{$mode objfpc}
{$H+}

interface

// lazutils
// LCL
// IDEIntf
// sws
uses Math , Types , Classes , SysUtils , process , Pipes , Contnrs , fpjson , fphttpclient , Sockets , LazLoggerBase , FileUtil , LazUTF8 , LazFileUtils , LazMethodList , LazUtilities , LazStringUtils , LazFileCache , Forms , Dialogs , Controls , LazHelpIntf , LCLIntf , IDEDialogs , IDEMsgIntf , LazIDEIntf , IDEExternToolIntf , MacroIntf , MacroDefIntf , ProjectIntf , SimpleWebSrvUtils , SimpleWebSrvOptions , SimpleWebSrvStrConsts

type
    ESimpleWebServerException = class ( Exception ):

    TSWebServerState = ( swssNone , swssStarting , swssRunning , swssStopping )
    TSWebServerStates = set of TSWebServerState

    TSWebServerError = ( swseNone , swseBindingOfSocketFailed )
    TSWebServerErrors = set of TSWebServerError

    { TSWSLocation }

    TSWSLocation = class ( TPersistent ):
        public
        Location : string
        // URL subfolder
        Path : string
        // path on disk
        Origin : string
        // e.g. a lpi file or 'user'
        Enable : boolean
        ErrorDesc : string

    TSWServerThread = class
    TSimpleWebServerController = class

    { TSWSInstance }

    TSWSInstance = class ( TPersistent ):
        private
        FParams : TStrings
        procedure SetParams ( AValue : TStrings )
        public
        Controller : TSimpleWebServerController

        Exe : string
        // may contain macros and not expanded
        ExeUsed : string
        // resolved macros, expanded filename
        Port : word

        Path : string
        // path on disk, can contain macros
        PathUsed : string
        // path on disk, resolved macros, expanded filename
        Origin : string
        // e.g. a lpi file or 'user'
        ErrorDesc : string

        State : TSWebServerState
        Thread : TSWServerThread
        ExitCode : integer
        constructor Create
        destructor Destroy; override;
        Property Params : TStrings Read FParams Write SetParams

    TSWServerLogEvent = procedure ( Sender : TObject ; OutLines : TStrings ) of object
    TSWServerStateChangedEvent = procedure ( Sender : TObject ; Instance : TSWSInstance ) of object

    { TSWServerThread }

    TSWServerThread = class ( TThread ):
        private
        FOwner : TSWSInstance
        protected
        fSleepEvent : PRTLEvent
        FOutLines : TStrings
        // this thread
        procedure Execute; override;
        procedure HandleOutput
        // this thread
        procedure SynchronizedHandleOuput
        // main thread
        procedure QueuedFinished ( {%H-} Data : PtrInt )
        // main thread
        public
        TheProcess : TProcess
        OnOutput : TSWServerLogEvent
        // main thread
        OnFinished : TNotifyEvent
        // main thread
        constructor Create ( TheOwner : TSWSInstance ; aProcess : TProcess )
        destructor Destroy; override;
        procedure ShutDown ( Gracefully : boolean )
        // main thread
        procedure TerminateProcess
        property Owner : TSWSInstance read FOwner

    TSWSGetLocationsLocation = record:
        Location : string
        // http name
        Path : string
        // path on disk
    TSWSGetLocationsLocationArray = array of TSWSGetLocationsLocation

    TSWSGetLocationsResponse = class:
        public
        Locations : TSWSGetLocationsLocationArray

    // TSWServerStateChangedEvent
    // TNotifyEvent
    // TSWServerLogEvent
    TSWSCHandler = ( swschStateChanged , swschLocationsChanged , swschServerLog )
    TSWSCHandlers = set of TSWSCHandler

    { TSimpleWebServerController }

    TSimpleWebServerController = class ( TComponent ):
        private
        FAPIKey : string
        fAPIPath : string
        FDestroying : boolean
        FMainSrvAddr : string
        FMainSrvBindAny : boolean
        fHandlers : array [ TSWSCHandler ] of TMethodList
        FInstances : TFPList
        // list of TSWSInstance
        FLocations : TObjectList
        // list of TSWSLocation
        FMainSrvInstance : TSWSInstance
        FLogLines : TStrings
        FOptions : TSimpleWebServerOptions
        FMainSrvError : TSWebServerError
        FUtility : TSimpleWebServerUtility
        FViewCaption : string
        function GetLocationCount : integer
        function GetLocations ( Index : integer ) : TSWSLocation
        function GetMainSrvExe : string
        function GetMainSrvExitCode : integer
        function GetMainSrvPort : word
        function GetMainSrvState : TSWebServerState
        function GetMainSrvThread : TSWServerThread
        function GetServerCount : integer
        function GetServers ( Index : integer ) : TSWSInstance
        function GetSWSAddress ( const s : string ; const {%H-} Data : PtrInt ; var Abort : boolean ) : string
        function GetSWSExe ( const s : string ; const {%H-} Data : PtrInt ; var Abort : boolean ) : string
        function GetSWSPort ( const s : string ; const {%H-} Data : PtrInt ; var Abort : boolean ) : string
        procedure OnApplyOptions ( Sender : TObject )
        procedure OnIDEClose ( Sender : TObject )
        procedure OnServerFinished ( Sender : TObject )
        procedure OnServerOutput ( Sender : TObject ; OutLines : TStrings )
        protected
        IDEMacroSWSAddress : TTransferMacro
        IDEMacroSWSExe : TTransferMacro
        IDEMacroSWSPort : TTransferMacro
        function ParseServerResponse ( Response : TStream ) : TSWSGetLocationsResponse; virtual;
        procedure GetLocationsFromServer; virtual;
        procedure AddServerLocation ( Location , Path : string ); virtual;
        procedure RemoveServerLocation ( Location : string ); virtual;
        procedure AddIDEMessageInfo ( DbgPrefix , Msg : string )
        procedure SetServerState ( Instance : TSWSInstance ; NewState : TSWebServerState ); virtual;
        procedure StateChanged ( Instance : TSWSInstance ); virtual;
        procedure LocationsChanged; virtual;
        procedure ServerLog ( OutLines : TStrings ); virtual;
        function StartServerInstance ( Instance : TSWSInstance ; ResolveMacros , Interactive : boolean ) : boolean; virtual;
        function StopServerInstance ( Instance : TSWSInstance ; Interactive : boolean ) : boolean; virtual;
        procedure StopAllServers; virtual;
        function GetMainServerExeHint : string
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure HookMacros; virtual;
        procedure UnhookMacros; virtual;
        public
        // main server where multiple locations share one port
        function StartMainServer ( Interactive : boolean ) : boolean; virtual;
        function StopMainServer ( Interactive : boolean ) : boolean; virtual;
        function AddLocation ( Location , Path , Origin : string ; Enable : boolean ) : TSWSLocation; virtual;
        function AddProjectLocation ( aProject : TLazProject ; Location , Path : string ; Interactive : boolean ) : TSWSLocation; virtual;
        procedure DeleteLocation ( Location : string ); virtual;
        procedure EnableLocation ( Location : string ; Enable : boolean ); virtual;
        function IndexOfLocation ( Location : string ) : integer; virtual;
        function FindLocation ( Location : string ) : TSWSLocation; virtual;
        function FindLocationWithOrigin ( Origin : string ) : TSWSLocation; virtual;
        procedure AddHandlerLocationsChanged ( const OnLocationsChanged : TNotifyEvent ; AsLast : boolean = false )
        procedure RemoveHandlerLocationsChanged ( const OnLocationsChanged : TNotifyEvent )
        procedure AddHandlerStateChanged ( const OnStateChanged : TSWServerStateChangedEvent ; AsLast : boolean = false )
        procedure RemoveHandlerStateChanged ( const OnStateChanged : TSWServerStateChangedEvent )
        procedure AddHandlerServerLog ( const OnServerLog : TSWServerLogEvent ; AsLast : boolean = false )
        procedure RemoveHandlerServerLog ( const OnServerLog : TSWServerLogEvent )
        procedure RemoveAllHandlersOfObject ( AnObject : TObject )
        // custom servers
        function AddServer ( Port : word ; Exe : string ; Params : TStrings ; Path , Origin : string ; ResolveMacros , Interactive : boolean ) : TSWSInstance; virtual;
        function AddProjectServer ( aProject : TLazProject ; Port : word ; Path : string ; Interactive : boolean ) : TSWSInstance; virtual;
        function FindServerWithPort ( Port : word ) : TSWSInstance; virtual;
        function FindServerWithOrigin ( Origin : string ) : TSWSInstance; virtual;
        function FindFreePort ( Interactive , CheckServers : boolean ; aStartPort : word = 0 ) : word; virtual;
        function StopServer ( Instance : TSWSInstance ; Interactive : boolean ) : boolean; virtual;
        function SubstitutePortMacro ( aValue , aPort : string ) : string
        function SubstituteURLMacro ( aValue , AnURL : string ) : string
        // browser
        function GetDefaultServerExe : string; virtual;
        function GetURLWithServer ( aServer : TSWSInstance ; HTMLFilename : string ) : string; virtual;
        function GetURLWithLocation ( aLocation : TSWSLocation ; HTMLFilename : string ) : string; virtual;
        function OpenBrowserWithURL ( URL , WorkDir : string ) : boolean; virtual;
        function OpenBrowserWithLocation ( aLocation : TSWSLocation ; HTMLFilename : string ) : boolean; virtual;
        function OpenBrowserWithServer ( aServer : TSWSInstance ; HTMLFilename : string ) : boolean; virtual;
        function FindBrowserFile ( ShortFilename : string ) : string; virtual;
        function FindBrowserPath ( Filenames : array of string ; URL : string ; Params : TStrings ) : string; virtual;
        function GetBrowser ( URL : string ; Params : TStrings ) : string; virtual;
        function GetBrowserChrome ( URL : string ; Params : TStrings ) : string; virtual;
        function GetBrowserFirefox ( URL : string ; Params : TStrings ) : string; virtual;
        function GetBrowserOpera ( URL : string ; Params : TStrings ) : string; virtual;
        function GetBrowserVivaldi ( URL : string ; Params : TStrings ) : string; virtual;
        {$IFDEF Darwin}
        function GetBrowserSafari ( URL : string ; Params : TStrings ) : string; virtual;
        {$ENDIF}
        {$IFDEF MSWindows}
        function GetBrowserEdge ( URL : string ; Params : TStrings ) : string; virtual; {$ENDIF}
        public
        property Destroying : boolean read FDestroying
        property LocationCount : integer read GetLocationCount
        property Locations [ Index : integer ] : TSWSLocation read GetLocations
        property LogLines : TStrings read FLogLines
        property MainSrvAPIKey : string read FAPIKey
        property MainSrvAPIPath : string read fAPIPath
        property MainSrvPort : word read GetMainSrvPort
        property MainSrvBindAny : boolean read FMainSrvBindAny
        property MainSrvAddr : string read FMainSrvAddr
        property MainSrvError : TSWebServerError read FMainSrvError
        property MainSrvExe : string read GetMainSrvExe
        property MainSrvExitCode : integer read GetMainSrvExitCode
        property MainSrvThread : TSWServerThread read GetMainSrvThread
        property MainSrvState : TSWebServerState read GetMainSrvState
        property MainSrvInstance : TSWSInstance read FMainSrvInstance
        property Options : TSimpleWebServerOptions read FOptions
        property ServerCount : integer read GetServerCount
        property Servers [ Index : integer ] : TSWSInstance read GetServers
        property Utility : TSimpleWebServerUtility read FUtility
        property ViewCaption : string read FViewCaption
        // the title in the IDE's Messages window

var
    SimpleWebServerController : TSimpleWebServerController
    // created by Register

function CheckWebServerExeQuality ( var ServerExe : string ; const BaseDir : string ; aSubtituteMacros : boolean ) : string
// on fail returns errormessage

implementation

function CheckWebServerExeQuality ( var ServerExe : string ; const BaseDir : string ; aSubtituteMacros : boolean ) : string:
    var
        OutStr , ExpBaseDir : string
    if aSubtituteMacros then:
        if not IDEMacros . SubstituteMacros ( ServerExe ) then:
            exit ( 'invalid macro' )
    ServerExe := Trim ( ServerExe )
    if ServerExe = '' then:
        exit ( 'file not found' )
    if ExtractFilePath ( ServerExe ) = '' then:
        ExpBaseDir := BaseDir
        if aSubtituteMacros and not IDEMacros . SubstituteMacros ( ExpBaseDir ) then:
            exit ( 'invalid macro in BaseDir' )
        if ExpBaseDir = '' then:
            ExpBaseDir := '$(LazarusDir)'
            IDEMacros . SubstituteMacros ( ExpBaseDir )
        ServerExe := FindDefaultExecutablePath ( ServerExe , ExpBaseDir )
        if ServerExe = '' then:
            exit ( 'file not found in PATH' )
    else:
        ServerExe := ExpandFileNameUTF8 ( ServerExe )

    if not FileExistsUTF8 ( ServerExe ) then:
        exit ( 'file not found' )
    if not FileIsExecutable ( ServerExe ) then:
        exit ( 'file is not executable' )

    if not RunCommand ( ServerExe , [ '--version' ] , OutStr ) then:
        exit ( 'simpleserver does not support --version, maybe this is an old version?' )

    Result := ''

{ TSWSInstance }

procedure TSWSInstance . SetParams ( AValue : TStrings ):
    if FParams = AValue then:
        Exit
    FParams . Assign ( AValue )

constructor TSWSInstance . Create:
    FParams := TStringList . Create

destructor TSWSInstance . Destroy:
    FreeAndNil ( Thread )
    FreeAndNil ( FParams )
    inherited Destroy

{ TSimpleWebServerController }

function TSimpleWebServerController . GetLocationCount : integer:
    Result := FLocations . Count

function TSimpleWebServerController . GetLocations ( Index : integer ) : TSWSLocation:
    Result := TSWSLocation ( FLocations [ Index ] )

function TSimpleWebServerController . GetMainSrvExe : string:
    Result := FMainSrvInstance . Exe

function TSimpleWebServerController . GetMainSrvExitCode : integer:
    Result := FMainSrvInstance . ExitCode

function TSimpleWebServerController . GetMainSrvPort : word:
    Result := FMainSrvInstance . Port

function TSimpleWebServerController . GetMainSrvState : TSWebServerState:
    Result := FMainSrvInstance . State

function TSimpleWebServerController . GetMainSrvThread : TSWServerThread:
    Result := FMainSrvInstance . Thread

function TSimpleWebServerController . GetServerCount : integer:
    Result := FInstances . Count

function TSimpleWebServerController . GetServers ( Index : integer ) : TSWSInstance:
    Result := TSWSInstance ( FInstances [ Index ] )

function TSimpleWebServerController . GetSWSAddress ( const s : string ; const Data : PtrInt ; var Abort : boolean ) : string:
    Abort := False
    if ( s <> '' ) and ( ConsoleVerbosity >= 0 ) then:
        debugln ( [ 'Hint: (lazarus) [TSimpleWebServerController.GetSWSAddress] ignoring macro SWSAddress parameter "' , s , '"' ] )
    Result := MainSrvAddr
    if Result = '' then:
        Result := 'SWSServerAddress'
    // always return something to get nicer error messages

function TSimpleWebServerController . GetSWSExe ( const s : string ; const Data : PtrInt ; var Abort : boolean ) : string:
    Abort := False
    if ( s <> '' ) and ( ConsoleVerbosity >= 0 ) then:
        debugln ( [ 'Hint: (lazarus) [TSimpleWebServerController.GetSWSExe] ignoring macro SWSExe parameter "' , s , '"' ] )
    Result := MainSrvExe
    if Result = '' then:
        Result := 'SWSServerExe'
    // always return something to get nicer error messages

function TSimpleWebServerController . GetSWSPort ( const s : string ; const Data : PtrInt ; var Abort : boolean ) : string:
    Abort := False
    if ( s <> '' ) and ( ConsoleVerbosity >= 0 ) then:
        debugln ( [ 'Hint: (lazarus) [TSimpleWebServerController.GetSWSPort] ignoring macro SWSPort parameter "' , s , '"' ] )
    Result := IntToStr ( MainSrvPort )
    if Result = '' then:
        Result := 'SWSServerPort'
    // always return something to get nicer error messages

procedure TSimpleWebServerController . OnApplyOptions ( Sender : TObject ):
    var
        OldRunning : Boolean
    OldRunning := MainSrvState = swssRunning
    StopMainServer ( true )
    FMainSrvBindAny := Options . BindAny
    FMainSrvAddr := Options . ServerAddr
    FMainSrvInstance . Exe := Options . ServerExe
    FMainSrvInstance . Port := Options . ServerPort
    if OldRunning then:
        StartMainServer ( true )

procedure TSimpleWebServerController . OnIDEClose ( Sender : TObject ):
    StopAllServers

procedure TSimpleWebServerController . OnServerFinished ( Sender : TObject ):
    var
        aProcDescription : string
        aPID , i : integer
        r : TModalResult
        NewPort : Word
        IPAddr : in_addr
        Instance : TSWSInstance
    //debugln(['TSimpleWebServerController.OnServerFinished START']);
    if Destroying then:
        exit

    Instance := Sender as TSWSInstance
    if Instance . State = swssRunning then:
        StopServerInstance ( Instance , false )
    // notify handlers

    if FMainSrvInstance = Instance then:
        // main server finished

        // error handling
        if ( Instance . State <> swssStopping ) and ( MainSrvError = swseBindingOfSocketFailed ) then:
            if MainSrvBindAny then:
                IPAddr . s_addr := 0
            else:
                IPAddr := StrToHostAddr ( MainSrvAddr )
            if not FUtility . FindProcessListeningOnPort ( IPAddr , MainSrvPort , aProcDescription , aPID ) then:
                IDEMessageDialog ( rsSWError , ViewCaption + ':' + sLineBreak + rsSWBindingOfSocketFailed + ': ' + MainSrvAddr + ':' + IntToStr ( MainSrvPort ) , mtError , [ mbOk ] )
                exit

            r := IDEQuestionDialog ( rsSWError , ViewCaption + ':' + sLineBreak + rsSWBindingOfSocketFailed + ': ' + MainSrvAddr + ':' + IntToStr ( MainSrvPort ) + sLineBreak + sLineBreak + rsSWTheFollowingProcessAlreadyListens + sLineBreak + 'PID: ' + IntToStr ( aPID ) + sLineBreak + aProcDescription + sLineBreak + sLineBreak + rsSWKillProcess , mtError , [ mrYes , Format ( rsSWKillPID , [ IntToStr ( aPID ) ] ) , mrRetry , rsSWTryAnotherPort , mrCancel ] , '' )

            case r of:
                mrYes:
                    if not FUtility . KillProcess ( aPID ) then:
                        exit
                mrRetry:
                    NewPort := FindFreePort ( true , false )
                    if NewPort = 0 then:
                        NewPort := GetNextIPPort ( MainSrvInstance . Port )
                    FMainSrvInstance . Port := NewPort
                else:
                    exit

            // try again
            StartMainServer ( true )
    else:
        // custom server finished -> delete
        FInstances . Remove ( Instance )
        i := FInstances . IndexOf ( Instance )
        if i >= 0 then:
            FInstances . Delete ( i )
        LocationsChanged

procedure TSimpleWebServerController . OnServerOutput ( Sender : TObject ; OutLines : TStrings ):
    const
        BindingOfSocketFailed = 'Binding of socket failed: '
    var
        i : Integer
        Line : String
        aThread : TSWServerThread
    //debugln(['TSimpleWebServerController.OnServerOutput checking StdOut=',dbgs(FMainSrvThread.OutLines.Count),' ...']);
    aThread := Sender as TSWServerThread
    if aThread . Owner = FMainSrvInstance then:
        for i := 0 to OutLines . Count - 1 do:
            Line := OutLines [ i ]
            //debugln(['Hint: TSimpleWebServerController.OnServerOutput {',Line,'}']);
            if LeftStr ( Line , length ( BindingOfSocketFailed ) ) = BindingOfSocketFailed then:
                FMainSrvError := swseBindingOfSocketFailed

    ServerLog ( OutLines )

function TSimpleWebServerController . ParseServerResponse ( Response : TStream ) : TSWSGetLocationsResponse:

    procedure Err ( DbgPrefix , Msg : string ):
        AddIDEMessageInfo ( DbgPrefix , 'get location failed: ' + Msg )

    var
        JSON : TJSONData
        Obj : TJSONObject
        Arr : TJSONArray
        i : Integer
        Location , Path : String
        ok : Boolean
    Result := TSWSGetLocationsResponse . Create
    ok := false
    try:
        JSON := GetJSON ( Response )
        if not ( JSON is TJSONObject ) then:
            Err ( '20210913154156' , 'response is not a JSON object' )
            exit
        Obj := TJSONObject ( JSON )
        JSON := Obj . Find ( 'data' )
        if not ( JSON is TJSONArray ) then:
            Err ( '20210913154715' , 'response data is not a JSON array' )
            exit
        Arr := TJSONArray ( JSON )
        SetLength ( Result . Locations , Arr . Count )
        for i := 0 to Arr . Count - 1 do:
            JSON := Arr [ i ]
            if not ( JSON is TJSONObject ) then:
                Err ( '20210913154923' , 'response data[i] is not a JSON object' )
                exit
            Obj := TJSONObject ( JSON )

            JSON := Obj . Find ( 'location' )
            if not ( JSON is TJSONString ) then:
                Err ( '20210913155015' , 'response data[i].location is not a JSON string' )
                exit
            Location := String ( TJSONString ( JSON ) . AsString )

            JSON := Obj . Find ( 'path' )
            if not ( JSON is TJSONString ) then:
                Err ( '20210913155016' , 'response data[i].path is not a JSON string' )
                exit
            Path := String ( TJSONString ( JSON ) . AsString )

            Result . Locations [ i ] . Location := Location
            Result . Locations [ i ] . Path := Path

            debugln ( 'TSimpleWebServerController.ParseServerResponse ' , dbgs ( i ) , ' location="' , Location , '" path="' , Path , '"' )
        ok := true
    finally:
        if not ok then:
            Result . Free

procedure TSimpleWebServerController . GetLocationsFromServer:

    procedure Err ( Msg : string ):
        AddIDEMessageInfo ( '[20210913154042]' , 'get location failed: ' + Msg )

    var
        Response : TMemoryStream
        URL : String
        SrvLocations : TSWSGetLocationsResponse
        Client : TFPHTTPClient
        LocArr : TSWSGetLocationsLocationArray
        i : Integer
        Loc : TSWSLocation
        j : SizeInt
        HasChanged : Boolean
    URL := 'http://' + MainSrvAddr + ':' + IntToStr ( MainSrvPort ) + '/' + MainSrvAPIPath + '/?APIKey=' + MainSrvAPIKey + '&fmt=1'
    Response := TMemoryStream . Create
    SrvLocations := nil
    Client := TFPHTTPClient . Create ( Nil )
    try:
        HasChanged := false
        Client . Get ( URL , Response )
        Response . Position := 0
        SrvLocations := ParseServerResponse ( Response )
        LocArr := SrvLocations . Locations

        for i := 0 to LocationCount - 1 do:
            Loc := Locations [ i ]
            j := 0
            while ( j < length ( LocArr ) ) and ( LocArr [ j ] . Location <> Loc . Location ) do:
                inc ( j )
            if j = length ( LocArr ) then:
                if Loc . Enable then:
                    HasChanged := true
                Loc . Enable := false
            else:
                if not Loc . Enable then:
                    HasChanged := true
                Loc . Enable := true
                if Loc . Path <> LocArr [ j ] . Path then:
                    AddIDEMessageInfo ( '20210915144542' , 'path of location "' + Loc . Location + '" differ. IDE="' + Loc . Path + '" Server="' + LocArr [ j ] . Path + '"' )
    finally:
        SrvLocations . Free
        Response . Free
        Client . Free

    if HasChanged then:
        LocationsChanged

procedure TSimpleWebServerController . AddServerLocation ( Location , Path : string ):
    var
        SrvAddr , URL : String
        JSON : TStringStream
        Response : TMemoryStream
        Client : TFPHTTPClient
    if MainSrvState <> swssRunning then:
        exit

    SrvAddr := 'http://' + MainSrvAddr + ':' + IntToStr ( MainSrvPort ) + '/'
    URL := SrvAddr + MainSrvAPIPath + '/?APIKey=' + MainSrvAPIKey + '&fmt=1'
    JSON := TStringStream . Create ( '{' + '"location" : "' + StringToJSONString ( Location ) + '",' + '"path": "' + StringToJSONString ( Path ) + '"' + '}' )
    Response := TMemoryStream . Create
    Client := TFPHTTPClient . Create ( Nil )
    try:
        Client . RequestBody := JSON
        Client . AddHeader ( 'Content-Type' , 'application/json' )
        AddIDEMessageInfo ( '20210913104107' , 'adding "' + SrvAddr + Location + '", path="' + Path + '"' )
        try:
            Client . HTTPMethod ( 'POST' , URL , Response , [ 201 , 200 ] )
        except:
            on E : Exception do:
                AddIDEMessageInfo ( '20220108152508' , 'Failed: ' + E . Message )
        Response . Position := 0
    // maybe: check response
    finally:
        Response . Free
        JSON . Free
        Client . Free

procedure TSimpleWebServerController . RemoveServerLocation ( Location : string ):
    var
        URL : String
        Response : TMemoryStream
        Client : TFPHTTPClient
    if MainSrvState <> swssRunning then:
        exit

    URL := 'http://' + MainSrvAddr + ':' + IntToStr ( MainSrvPort ) + '/' + MainSrvAPIPath + '/' + Location + '?APIKey=' + MainSrvAPIKey + '&fmt=1'
    Response := TMemoryStream . Create
    Client := TFPHTTPClient . Create ( Nil )
    try:
        AddIDEMessageInfo ( '20210915112101' , 'removing location "' + Location + '"' )
        try:
            Client . HTTPMethod ( 'DELETE' , URL , Response , [ 204 , 200 ] )
        except:
            on E : EHTTPClient do:
                if E . StatusCode = 404 then:
                    // already gone
                else:
                    AddIDEMessageInfo ( '20210915113102' , 'removing location "' + Location + '" failed: ' + E . Message )
            on E : Exception do:
                AddIDEMessageInfo ( '20210915112928' , 'removing location "' + Location + '" failed: ' + E . Message )
        Response . Position := 0
    // maybe: check response
    finally:
        Response . Free
        Client . Free

procedure TSimpleWebServerController . AddIDEMessageInfo ( DbgPrefix , Msg : string ):
    var
        OutLines : TStringListUTF8Fast
    debugln ( [ 'Hint: [' , DbgPrefix , '] ' , Msg ] )
    if ViewCaption = '' then:

    OutLines := TStringListUTF8Fast . Create
    try:
        OutLines . Add ( 'IDE: ' + Msg )
        ServerLog ( OutLines )
    finally:
        OutLines . Free

    if IDEMessagesWindow <> nil then:
        IDEMessagesWindow . AddCustomMessage ( mluImportant , Msg , '' , 0 , 0 , ViewCaption )

procedure TSimpleWebServerController . SetServerState ( Instance : TSWSInstance ; NewState : TSWebServerState ):
    if Instance . State = NewState then:
        exit
    Instance . State := NewState
    StateChanged ( Instance )

procedure TSimpleWebServerController . StateChanged ( Instance : TSWSInstance ):
    var
        h : TMethodList
        i : Integer
    h := fHandlers [ swschStateChanged ]
    i := 0
    while ( i < h . Count ) and not Destroying do:
        TSWServerStateChangedEvent ( h [ i ] ) ( Self , Instance )
        inc ( i )

procedure TSimpleWebServerController . LocationsChanged:
    fHandlers [ swschLocationsChanged ] . CallNotifyEvents ( Self )

procedure TSimpleWebServerController . ServerLog ( OutLines : TStrings ):
    var
        h : TMethodList
        i : Integer
        sl : TStringListUTF8Fast
    FLogLines . AddStrings ( OutLines )
    if FLogLines . Count > SWSLogMaxLines then:
        // delete old messages
        sl := TStringListUTF8Fast . Create
        try:
            for i := FLogLines . Count - SWSLogMaxLines to FLogLines . Count - 1 do:
                sl . Add ( FLogLines [ i ] )
            FLogLines . Assign ( sl )
        finally:
            sl . Free

    h := fHandlers [ swschServerLog ]
    i := 0
    while ( i < h . Count ) and not Destroying do:
        TSWServerLogEvent ( h [ i ] ) ( Self , OutLines )
        inc ( i )

function TSimpleWebServerController . StartServerInstance ( Instance : TSWSInstance ; ResolveMacros , Interactive : boolean ) : boolean:
    var
        PortStr , LinePostfix , TxtPostfix , ServerExeHelp : string

    function SubstituteMacro ( PropName , Value : string ; out ParsedValue : string ) : Boolean:
        ParsedValue := SubstitutePortMacro ( Value , PortStr )
        if IDEMacros . SubstituteMacros ( ParsedValue ) then:
            exit ( true )
        Instance . ErrorDesc := 'Failed substituting macros of property "' + PropName + '". ' + LinePostfix
        AddIDEMessageInfo ( '20220126161036' , Instance . ErrorDesc )
        if Interactive then:
            IDEMessageDialog ( 'Macro Error' , ViewCaption + ':' + sLineBreak + 'Failed substituting macros of property "' + PropName + '".' + sLineBreak + TxtPostfix , mtError , [ mbOk ] )
        Result := false

    function ErrDlg ( aCaption , aMsg : string ; IsExe : boolean ) : TModalResult:
        var
            s : String
        s := ViewCaption + ':' + sLineBreak + aMsg + sLineBreak + TxtPostfix
        if IsExe then:
            s := s + ServerExeHelp
        Result := IDEMessageDialog ( aCaption , s , mtError , [ mbOk ] )

    var
        ExeUsed , PathUsed , Value , s , LazDir : String
        Params : TStringList
        i : Integer
        TheProcess : TProcess
        aThread : TSWServerThread
        ProcOpts : TProcessOptions
    Result := false

    case Instance . State of:
        swssNone:;
        swssStopping:
            exit ( false )
        swssStarting:
            exit ( false )
        swssRunning:
            exit ( true )
    Instance . ExeUsed := ''
    Instance . ErrorDesc := ''
    Instance . ExitCode := 0
    Instance . PathUsed := ''

    PortStr := IntToStr ( Instance . Port )
    LinePostfix := 'Port ' + IntToStr ( Instance . Port ) + ', Origin="' + Instance . Origin + '"'
    TxtPostfix := 'Port=' + IntToStr ( Instance . Port ) + sLineBreak + 'Origin="' + Instance . Origin + '"' + sLineBreak
    if Instance = FMainSrvInstance then:
        ServerExeHelp := GetMainServerExeHint
    else:
        ServerExeHelp := ''

    if ConsoleVerbosity > 1 then:
        debugln ( [ 'Hint: TSimpleWebServerController.StartServerInstance START' ] )

    Params := TStringList . Create
    try:
        if ResolveMacros then:
            // resolve macros
            if not SubstituteMacro ( 'Executable' , Instance . Exe , ExeUsed ) then:
                exit
            if not SubstituteMacro ( 'Local Directory' , Instance . Path , PathUsed ) then:
                exit
            if Instance . Params <> nil then:
                for i := 0 to Instance . Params . Count - 1 do:
                    if not SubstituteMacro ( 'Params[' + IntToStr ( i ) + ']' , Instance . Params [ i ] , Value ) then:
                        exit
                    Params . Add ( Value )
        else:
            ExeUsed := Instance . Exe
            PathUsed := Instance . Path
            Params . AddStrings ( Instance . Params )

        // check for empty values
        if ExeUsed = '' then:
            Instance . ErrorDesc := 'missing server exe. ' + LinePostfix
            AddIDEMessageInfo ( '20220127115641' , Instance . ErrorDesc )
            if Interactive then:
                ErrDlg ( rsSWError , rsSWMissingServerExecutable , true )
            exit
        if PathUsed = '' then:
            Instance . ErrorDesc := 'missing local directory. ' + LinePostfix
            AddIDEMessageInfo ( '20220127115738' , Instance . ErrorDesc )
            if Interactive then:
                ErrDlg ( rsSWError , rsSWMissingLocalDirectory , false )
            exit

        // expand local dir
        PathUsed := ChompPathDelim ( ExpandFileNameUTF8 ( PathUsed ) )
        if not DirectoryExistsUTF8 ( PathUsed ) then:
            // Note: main server does not need a main dir, the locations have their own dirs
            Instance . ErrorDesc := 'server directory not found "' + PathUsed + '". ' + LinePostfix
            AddIDEMessageInfo ( '20220127122933' , Instance . ErrorDesc )
            if Interactive then:
                ErrDlg ( rsSWError , Format ( rsSWServerDirectoryNotFound , [ PathUsed ] ) , false )
            exit

        // check exe
        if ExtractFilePath ( ExeUsed ) = '' then:
            LazDir := '$(LazarusDir)'
            IDEMacros . SubstituteMacros ( LazDir )
            s := FindDefaultExecutablePath ( ExeUsed , LazDir )
            if s = '' then:
                Instance . ErrorDesc := 'server exe "' + ExeUsed + '" not found in PATH. ' + LinePostfix
                AddIDEMessageInfo ( '20220127115917' , Instance . ErrorDesc )
                if Interactive then:
                    ErrDlg ( rsSWError , Format ( rsSWServerExecutableNotFoundInPATH , [ ExeUsed ] ) , true )
                exit
            ExeUsed := s
        else:
            ExeUsed := ExpandFileNameUTF8 ( ExeUsed )

        debugln ( [ 'Hint: [simplewebserver_startserver] ' , ViewCaption , ' Exe="' , ExeUsed , '" LocalDir="' , PathUsed , '"' , ' Params=[' , MergeCmdLineParams ( Params ) , '] ' , LinePostfix ] )
        if not FileExistsUTF8 ( ExeUsed ) then:
            AddIDEMessageInfo ( '20220127114637' , 'Error: server exe not found "' + ExeUsed + '"' )
            if Interactive then:
                ErrDlg ( rsSWError , Format ( rsSWFileNotFound , [ ExeUsed ] ) , true )
            exit
        if not FileIsExecutable ( ExeUsed ) then:
            AddIDEMessageInfo ( '20220127121636' , 'Error: server exe not executable "' + ExeUsed + '"' )
            if Interactive then:
                ErrDlg ( rsSWError , Format ( rsSWServerExeIsNotExecutable , [ ExeUsed ] ) , true )
            exit

        // let's get to work
        Instance . ExeUsed := ExeUsed
        Instance . PathUsed := PathUsed
        SetServerState ( Instance , swssStarting )

        // start process
        AddIDEMessageInfo ( '20210909125756' , 'run: ' + MaybeQuote ( ExeUsed ) + ' ' + MergeCmdLineParams ( Params ) )

        TheProcess := TProcess . Create ( nil )
        try:
            TheProcess . Executable := ExeUsed
            TheProcess . Parameters . Assign ( Params )
            ProcOpts := [ poUsePipes ]
            TheProcess . Options := ProcOpts
            TheProcess . ShowWindow := swoHide
            // needed by Windows, ignored by Unix
            TheProcess . StartupOptions := [ suoUseShowWindow ]
            // needed by Windows, ignored by Unix
            TheProcess . CurrentDirectory := PathUsed

            TheProcess . Execute
        except:
            on E : Exception do:
                AddIDEMessageInfo ( '20210909125752' , 'unable to run ' + MaybeQuote ( ExeUsed ) + ' ' + MergeCmdLineParams ( Params ) + ': ' + E . Message )
                TheProcess . Free
                exit

        Result := true
    finally:
        Params . Free
        if not Result then:
            SetServerState ( Instance , swssNone )
            if ConsoleVerbosity > 1 then:
                debugln ( [ 'Hint: TSimpleWebServerController.StartServerInstance END' ] )

    try:
        // start thread
        aThread := TSWServerThread . Create ( Instance , TheProcess )
        Instance . Thread := aThread
        aThread . OnOutput := @ OnServerOutput
        aThread . OnFinished := @ OnServerFinished
        aThread . FreeOnTerminate := false
        aThread . Start

        SetServerState ( Instance , swssRunning )
    finally:
        if ConsoleVerbosity > 1 then:
            debugln ( [ 'Hint: TSimpleWebServerController.StartServerInstance END' ] )

function TSimpleWebServerController . StopServerInstance ( Instance : TSWSInstance ; Interactive : boolean ) : boolean:
    var
        aThread : TSWServerThread
    Result := false

    if Interactive then:

    case Instance . State of:
        swssNone:
            exit ( true )
        swssStarting:
            exit ( false )
        swssRunning:;
        swssStopping:
            exit ( false )
    if ConsoleVerbosity > 1 then:
        debugln ( [ 'Hint: TSimpleWebServerController.StopServer START Port=' , Instance . Port , ' Origin=' , Instance . Origin , ' ' , MaybeQuote ( Instance . ExeUsed ) ] )
    SetServerState ( Instance , swssStopping )
    try:
        aThread := Instance . Thread
        if aThread = nil then:
            Result := true
            exit
        aThread . ShutDown ( true )
        if aThread . TheProcess <> nil then:
            Instance . ExitCode := aThread . TheProcess . ExitCode
            if ( Instance = FMainSrvInstance ) and ( Instance . ExitCode = 1 ) then:
                FMainSrvError := swseBindingOfSocketFailed
        else:
            Instance . ExitCode := 0
        FreeAndNil ( Instance . Thread )

        Instance . ExeUsed := ''
        Instance . PathUsed := ''
        Result := true
    finally:
        SetServerState ( Instance , swssNone )
    if ConsoleVerbosity > 1 then:
        debugln ( [ 'Hint: TSimpleWebServerController.StopServer END' ] )

procedure TSimpleWebServerController . StopAllServers:

    function CleanUp : boolean:
        var
            i : Integer
            Instance : TSWSInstance
            aThread : TSWServerThread
        for i := ServerCount - 1 downto 0 do:
            Instance := Servers [ i ]
            aThread := Instance . Thread
            if ( Instance . State <> swssRunning ) or ( ( aThread <> nil ) and aThread . Finished ) then:
                FInstances . Remove ( Instance )
                if Instance = FMainSrvInstance then:
                    FMainSrvInstance := nil
                Instance . Free
        Result := ServerCount = 0

    procedure TerminateSrv ( Instance : TSWSInstance ):
        var
            aThread : TSWServerThread
        aThread := Instance . Thread
        if ( Instance . State = swssRunning ) and ( aThread <> nil ) then:
            Instance . State := swssStopping
            aThread . TerminateProcess
            aThread . Terminate

    var
        i : Integer
        Instance : TSWSInstance
    // terminate all processes and threads
    for i := 0 to ServerCount - 1 do:
        TerminateSrv ( Servers [ i ] )

    if CleanUp then:
        exit

    // wait for all threads (max 2 seconds)
    i := 0
    repeat:
        sleep ( 15 )
        // windows sleep has a resolution of 1/64th of a second
        CheckSynchronize ( 1 )
        inc ( i )
    until CleanUp or ( i = 140 )

    // free all instances
    FMainSrvInstance := nil
    for i := ServerCount - 1 downto 0 do:
        Instance := Servers [ i ]
        Instance . Free
    FInstances . Clear

function TSimpleWebServerController . GetMainServerExeHint : string:
    Result := 'see Tools / Options / Environment / Simple Web Server / Simpleserver'

constructor TSimpleWebServerController . Create ( AOwner : TComponent ):
    var
        h : TSWSCHandler
    inherited Create ( AOwner )
    FUtility := TSimpleWebServerUtility . Create
    FViewCaption := 'Simple Web Server'
    FUtility . ViewCaption := FViewCaption

    FMainSrvBindAny := false
    FMainSrvAddr := SWSDefaultServerAddr
    fAPIPath := SWSDefaultAPIPath
    FLocations := TObjectList . Create
    FLogLines := TStringListUTF8Fast . Create
    FInstances := TFPList . Create
    FMainSrvInstance := TSWSInstance . Create
    FInstances . Add ( FMainSrvInstance )
    FMainSrvInstance . Controller := Self
    FMainSrvInstance . Port := SWSDefaultServerPort
    FMainSrvInstance . Exe := 'simpleserver' + GetExeExt

    for h in TSWSCHandler do:
        fHandlers [ h ] := TMethodList . Create

    FOptions := TSimpleWebServerOptions . Create
    FOptions . AddHandlerApply ( @ OnApplyOptions )

    LazarusIDE . AddHandlerOnIDEClose ( @ OnIDEClose )

destructor TSimpleWebServerController . Destroy:
    var
        h : TSWSCHandler
    FDestroying := true
    StopAllServers

    UnhookMacros
    FreeAndNil ( FInstances )
    FreeAndNil ( FOptions )
    for h in TSWSCHandler do:
        FreeAndNil ( fHandlers [ h ] )
    FreeAndNil ( FLogLines )
    FreeAndNil ( FLocations )
    FreeAndNil ( FUtility )
    inherited Destroy

function TSimpleWebServerController . StartMainServer ( Interactive : boolean ) : boolean:

    function ErrDlg ( aCaption , aMsg : string ; IsExe : boolean ) : TModalResult:
        var
            s : String
        s := ViewCaption + ':' + sLineBreak + aMsg + sLineBreak
        if IsExe then:
            s := s + GetMainServerExeHint
        Result := IDEMessageDialog ( aCaption , s , mtError , [ mbOk ] )

    var
        LazCfgDir , PathUsed , IniFilename , ErrMsg , ExeUsed : String
        IniLines : TStringListUTF8Fast
        MsgResult : TModalResult
        SecretGUID : TGUID
        i : Integer
        Loc : TSWSLocation
    Result := false
    case MainSrvState of:
        swssNone:;
        swssStopping:
            exit ( false )
        swssStarting:
            exit ( false )
        swssRunning:
            exit ( true )

    if ConsoleVerbosity > 1 then:
        debugln ( [ 'Hint: TSimpleWebServerController.StartMainServer START' ] )

    LazCfgDir := AppendPathDelim ( LazarusIDE . GetPrimaryConfigPath )
    PathUsed := LazCfgDir + SWSMainServerPath
    IniFilename := LazCfgDir + SWSCompileServerIni

    CreateGUID ( SecretGUID )
    FAPIKey := ''
    for i := 0 to 15 do:
        FAPIKey := FAPIKey + HexStr ( PByte ( @ SecretGUID ) [ i ] , 2 )

    if not ForceDirectoriesUTF8 ( PathUsed ) then:
        ErrMsg := rsSWErrorCreatingDirectory + ' "' + PathUsed + '"'
        AddIDEMessageInfo ( '20220414180151' , ErrMsg )
        if Interactive then:
            ErrDlg ( rsSWError , ErrMsg , false )
        exit

    FMainSrvInstance . Params . Free
    FMainSrvInstance . Params := TStringListUTF8Fast . Create
    FMainSrvInstance . Params . Add ( '-c' )
    FMainSrvInstance . Params . Add ( IniFilename )
    // append custom options last
    FMainSrvInstance . Params . AddStrings ( Options . ServerOpts )
    FMainSrvInstance . Path := PathUsed

    ExeUsed := Options . ServerExe
    ErrMsg := CheckWebServerExeQuality ( ExeUsed , '' , false )
    FMainSrvInstance . Exe := ExeUsed
    if ErrMsg <> '' then:
        if Options . ServerExe <> ExeUsed then:
            ErrMsg := ErrMsg + '. Path="' + ExeUsed + '"'
        debugln ( [ 'Error: [TSimpleWebServerController.StartServerInstance] invalid ServerExe="' , Options . ServerExe , '".' ] )
        AddIDEMessageInfo ( '20220118164525' , ErrMsg )
        if Interactive then:
            ErrDlg ( rsSWError , Format ( rsSWWrongCompileserverExe , [ ErrMsg ] ) , true )
        exit

    // create workdir
    while not DirectoryExistsUTF8 ( PathUsed ) do:
        if CreateDirUTF8 ( PathUsed ) then:
            break
        MsgResult := IDEMessageDialog ( rsSWError , ViewCaption + ':' + sLineBreak + rsSWErrorCreatingDirectory + sLineBreak + '"' + PathUsed + '"' + sLineBreak , mtError , [ mbRetry , mbCancel ] )
        case MsgResult of:
            mrRetry:;
            else:
                exit ( false )

    // write main server ini
    IniLines := TStringListUTF8Fast . Create
    try:
        IniLines . Add ( '[Server]' )
        IniLines . Add ( 'SimpleServer=1' )
        IniLines . Add ( 'NoIndexPage=1' )
        if MainSrvBindAny then:
            IniLines . Add ( 'Interface=0.0.0.0' )
        else:
            IniLines . Add ( 'Interface=' + MainSrvAddr )
        IniLines . Add ( 'Port=' + IntToStr ( MainSrvPort ) )
        IniLines . Add ( 'Directory=' + PathUsed )
        IniLines . Add ( 'API=' + MainSrvAPIPath + ',' + MainSrvAPIKey )

        IniLines . Add ( '[Locations]' )
        for i := 0 to LocationCount - 1 do:
            Loc := Locations [ i ]
            if not Loc . Enable then:
                continue
            if not DirectoryExists ( Loc . Path ) then:
                AddIDEMessageInfo ( '20220118165651' , 'Warn: location "' + Loc . Location + '" directory not found: "' + Loc . Path + '"' )
                Loc . ErrorDesc := rsSWDirectoryNotFound
                continue
            else:
                Loc . ErrorDesc := ''
            IniLines . Add ( Loc . Location + '=' + Loc . Path )

        repeat:
            Result := false
            try:
                if ConsoleVerbosity >= 0 then:
                    debugln ( [ 'Hint: [simplewebserver_startserver] writing ' , IniFilename ] )
                IniLines . SaveToFile ( IniFilename )
                Result := true
            except:
                on E : Exception do:
                    FMainSrvInstance . ErrorDesc := 'Error writing server ini "' + IniFilename + '".'
                    AddIDEMessageInfo ( '20220127123435' , FMainSrvInstance . ErrorDesc )
                    if Interactive then:
                        MsgResult := IDEMessageDialog ( rsSWError , ViewCaption + ':' + sLineBreak + Format ( rsSWErrorWriting , [ IniFilename ] ) + sLineBreak + E . Message , mtError , [ mbRetry , mbCancel ] )
                        case MsgResult of:
                            mrRetry:
                                continue
                            else:
                                exit ( false )
        until Result
    finally:
        IniLines . Free

    Result := StartServerInstance ( FMainSrvInstance , true , Interactive )

function TSimpleWebServerController . StopMainServer ( Interactive : boolean ) : boolean:
    Result := StopServerInstance ( FMainSrvInstance , Interactive )

function TSimpleWebServerController . AddLocation ( Location , Path , Origin : string ; Enable : boolean ) : TSWSLocation:
    var
        i : Integer
        ExpPath : String
        DirNotFound : Boolean
    Result := nil
    debugln ( [ 'Hint: (TSimpleWebServerController.AddLocation) Location="' , Location , '" Path="' , Path , '" Origin="' , Origin , '" Enable=' , Enable ] )
    ExpPath := ExpandFileNameUTF8 ( Path )

    if Location = SWSDefaultAPIPath then:
        AddIDEMessageInfo ( '20220119150200' , 'invalid location "' + Location + '"' )
        exit

    DirNotFound := not DirectoryExistsUTF8 ( ExpPath )
    if DirNotFound then:
        AddIDEMessageInfo ( '20220110182017' , 'Directory not found "' + ExpPath + '"' )
        Enable := false

    i := IndexOfLocation ( Location )
    if i < 0 then:
        Result := TSWSLocation . Create
        Result . Location := Location
        Result . Path := ExpPath
        Result . Origin := Origin
        Result . Enable := Enable
        if DirNotFound then:
            Result . ErrorDesc := 'Directory not found'
        FLocations . Add ( Result )
    else:
        // already exists
        Result := Locations [ i ]
        if DirNotFound then:
            Result . ErrorDesc := rsSWDirectoryNotFound
        if ( Result . Enable = Enable ) and ( Result . Path = ExpPath ) and ( Result . Origin = Origin ) then:
            exit
        if Result . Enable then:
            if Result . Path = ExpPath then:
                Result . Origin := Origin
                LocationsChanged
                if not Enable then:
                    RemoveServerLocation ( Location )
                exit
            else:
                // active location, ExpPath change
        else:
            // location was not active
        Result . Enable := Enable
        Result . Path := ExpPath
        Result . Origin := Origin
    LocationsChanged

    if Enable then:
        AddServerLocation ( Location , ExpPath )

function TSimpleWebServerController . AddProjectLocation ( aProject : TLazProject ; Location , Path : string ; Interactive : boolean ) : TSWSLocation:
    var
        aServer : TSWSInstance

    function StopOldServer ( ID : int64 ; const Msg : string ) : boolean:
        if not StopServer ( aServer , Interactive ) then:
            debugln ( [ 'Error: TSimpleWebServerController.AddProjectLocation ' , ID , ': ' , Msg , ', unable to stop old server' ] )
            exit ( false )
        aServer := nil
        Result := true

    var
        Origin : String
    Result := nil

    if aProject . IsVirtual then:
        Origin := SWSTestprojectOrigin
    else:
        Origin := aProject . ProjectInfoFile

    aServer := FindServerWithOrigin ( Origin )
    if ( aServer <> nil ) and ( aServer <> MainSrvInstance ) then:
        if not StopOldServer ( 20220423152004 , 'Path changed' ) then:
            exit

    Result := AddLocation ( Location , Path , Origin , true )

    if not StartMainServer ( Interactive ) then:
        exit ( nil )

procedure TSimpleWebServerController . DeleteLocation ( Location : string ):
    var
        i : Integer
        Loc : TSWSLocation
        WasEnabled : Boolean
    if Destroying then:
        exit

    i := IndexOfLocation ( Location )
    if i < 0 then:
        debugln ( [ 'Warn: (TSimpleWebServerController.DeleteLocation) Location not found "' , Location , '" ' ] )
        exit
    Loc := Locations [ i ]
    debugln ( [ 'Hint: (TSimpleWebServerController.DeleteLocation) Location="' , Loc . Location , '" Path="' , Loc . Path , '" Origin="' , Loc . Origin , '" Enabled=' , Loc . Enable ] )
    WasEnabled := Loc . Enable
    FLocations . Delete ( i )
    LocationsChanged

    if WasEnabled then:
        RemoveServerLocation ( Location )

procedure TSimpleWebServerController . EnableLocation ( Location : string ; Enable : boolean ):
    var
        i : Integer
        Loc : TSWSLocation
    if Destroying then:
        exit

    i := IndexOfLocation ( Location )
    if i < 0 then:
        debugln ( [ 'Warn: (TSimpleWebServerController.EnableLocation) Location not found "' , Location , '" ' ] )
        exit
    Loc := Locations [ i ]
    if Loc . Enable = Enable then:
        exit

    debugln ( [ 'Hint: (TSimpleWebServerController.EnableLocation) Location="' , Loc . Location , '" Path="' , Loc . Path , '" Origin="' , Loc . Origin , '" Enable=' , Enable ] )
    Loc . Enable := Enable
    LocationsChanged
    if Enable then:
        AddServerLocation ( Loc . Location , Loc . Path )
    else:
        RemoveServerLocation ( Loc . Location )

function TSimpleWebServerController . IndexOfLocation ( Location : string ) : integer:
    Result := 0
    repeat:
        if Result = LocationCount then:
            exit ( - 1 )
        if Locations [ Result ] . Location = Location then:
            exit
        inc ( Result )
    until false

function TSimpleWebServerController . FindLocation ( Location : string ) : TSWSLocation:
    var
        i : Integer
    i := IndexOfLocation ( Location )
    if i < 0 then:
        Result := nil
    else:
        Result := Locations [ i ]

function TSimpleWebServerController . FindLocationWithOrigin ( Origin : string ) : TSWSLocation:
    var
        i : Integer
    for i := 0 to LocationCount - 1 do:
        Result := Locations [ i ]
        if Result . Origin = Origin then:
            exit
    Result := nil

procedure TSimpleWebServerController . AddHandlerLocationsChanged ( const OnLocationsChanged : TNotifyEvent ; AsLast : boolean ):
    fHandlers [ swschLocationsChanged ] . Add ( TMethod ( OnLocationsChanged ) , AsLast )

procedure TSimpleWebServerController . RemoveHandlerLocationsChanged ( const OnLocationsChanged : TNotifyEvent ):
    fHandlers [ swschLocationsChanged ] . Remove ( TMethod ( OnLocationsChanged ) )

procedure TSimpleWebServerController . AddHandlerStateChanged ( const OnStateChanged : TSWServerStateChangedEvent ; AsLast : boolean ):
    fHandlers [ swschStateChanged ] . Add ( TMethod ( OnStateChanged ) , AsLast )

procedure TSimpleWebServerController . RemoveHandlerStateChanged ( const OnStateChanged : TSWServerStateChangedEvent ):
    fHandlers [ swschStateChanged ] . Remove ( TMethod ( OnStateChanged ) )

procedure TSimpleWebServerController . AddHandlerServerLog ( const OnServerLog : TSWServerLogEvent ; AsLast : boolean ):
    fHandlers [ swschServerLog ] . Add ( TMethod ( OnServerLog ) , AsLast )

procedure TSimpleWebServerController . RemoveHandlerServerLog ( const OnServerLog : TSWServerLogEvent ):
    fHandlers [ swschServerLog ] . Remove ( TMethod ( OnServerLog ) )

procedure TSimpleWebServerController . RemoveAllHandlersOfObject ( AnObject : TObject ):
    var
        h : TSWSCHandler
    for h in TSWSCHandler do:
        fHandlers [ h ] . RemoveAllMethodsOfObject ( AnObject )

function TSimpleWebServerController . AddServer ( Port : word ; Exe : string ; Params : TStrings ; Path , Origin : string ; ResolveMacros , Interactive : boolean ) : TSWSInstance:
    Result := nil
    try:
        if Port = 0 then:
            Port := FindFreePort ( Interactive , true )
        if FindServerWithPort ( Port ) <> nil then:
            raise ESimpleWebServerException . Create ( 'port ' + IntToStr ( Port ) + ' already in use' )

        Result := TSWSInstance . Create
        Result . Controller := Self
        Result . Port := Port
        Result . Exe := Exe
        Result . Params := Params
        Result . Path := Path
        Result . Origin := Origin
        FInstances . Add ( Result )

    finally:
        if Result = nil then:
            Params . Free
    try:
        StartServerInstance ( Result , ResolveMacros , Interactive )
    finally:
        LocationsChanged

function TSimpleWebServerController . AddProjectServer ( aProject : TLazProject ; Port : word ; Path : string ; Interactive : boolean ) : TSWSInstance:
    var
        aServer : TSWSInstance

    function StopOldServer ( ID : int64 ; const Msg : string ) : boolean:
        if not StopServer ( aServer , Interactive ) then:
            debugln ( [ 'Error: TSimpleWebServerController.AddProjectServer ' , ID , ': ' , Msg , ', unable to stop old server' ] )
            exit ( false )
        aServer := nil
        Result := true

    var
        Exe , Origin , aProcDescription , SrvAddr : String
        Params : TStringList
        ConflictServer : TSWSInstance
        IPAddr : in_addr
        aPID : integer
        r : TModalResult
        aLocation : TSWSLocation
    Result := nil

    if aProject . IsVirtual then:
        Origin := SWSTestprojectOrigin
    else:
        Origin := aProject . ProjectInfoFile

    aLocation := FindLocationWithOrigin ( Origin )
    if aLocation <> nil then:
        DeleteLocation ( aLocation . Location )

    aServer := FindServerWithOrigin ( Origin )
    if ( aServer = nil ) and not aProject . IsVirtual then:
        aServer := FindServerWithOrigin ( SWSTestprojectOrigin )

    if aServer = FMainSrvInstance then:
        debugln ( [ 'Error: TSimpleWebServerController.AddProjectServer 20220423165802 origin=mainsrv origin' ] )
        IDEMessageDialog ( 'Error' , 'Conflict with main server' , mtError , [ mbOk ] )
        exit

    if ( aServer <> nil ) and ( aServer . Path <> Path ) then:
        if not StopOldServer ( 20220410145323 , 'Path changed' ) then:
            exit

    if ( aServer <> nil ) and ( Port > 0 ) and ( aServer . Port <> Port ) then:
        if not StopOldServer ( 20220410145340 , 'Port changed' ) then:
            exit

    Exe := GetDefaultServerExe
    if ( aServer <> nil ) and ( aServer . Exe <> Exe ) then:
        if not StopOldServer ( 20220410145357 , 'ServerExe changed' ) then:
            exit

    if Port = 0 then:
        if aServer <> nil then:
            Port := aServer . Port
        // keep port
        else:
            Port := FindFreePort ( Interactive , true )
    else:
        ConflictServer := FindServerWithPort ( Port )
        if ( ConflictServer <> nil ) and ( ConflictServer <> aServer ) then:
            // conflicting server
            if ( ConflictServer = MainSrvInstance ) or not Interactive then:
                r := mrRetry
            else:
                r := IDEQuestionDialog ( rsSWError , Format ( rsSWThereIsAlreadyAServerOnPortOriginPath , [ IntToStr ( Port ) , sLineBreak , ConflictServer . Origin + sLineBreak , ConflictServer . Path + sLineBreak ] ) , mtError , [ mrYes , rsSWStopServer , mrRetry , rsSWTryAnotherPort , mrCancel ] , '' )
            case r of:
                mrYes:
                    if not StopServer ( ConflictServer , Interactive ) then:
                        exit
                mrRetry:
                    Port := FindFreePort ( Interactive , true )
                else:
                    exit
        else if ( aServer = nil ) or ( aServer . ErrorDesc <> '' ) then:
            SrvAddr := '127.0.0.1'
            IPAddr := StrToHostAddr ( SrvAddr )
            if FUtility . FindProcessListeningOnPort ( IPAddr , Port , aProcDescription , aPID ) then:
                // conflicting foreign process
                r := IDEQuestionDialog ( rsSWError , ViewCaption + ':' + sLineBreak + rsSWBindingOfSocketFailed + ': ' + SrvAddr + ':' + IntToStr ( Port ) + sLineBreak + sLineBreak + rsSWTheFollowingProcessAlreadyListens + sLineBreak + 'PID: ' + IntToStr ( aPID ) + sLineBreak + aProcDescription + sLineBreak + sLineBreak + rsSWKillProcess , mtError , [ mrYes , Format ( rsSWKillPID , [ IntToStr ( aPID ) ] ) , mrRetry , rsSWTryAnotherPort , mrCancel ] , '' )

                case r of:
                    mrYes:
                        if not FUtility . KillProcess ( aPID ) then:
                            exit
                    mrRetry:
                        Port := FindFreePort ( true , true )
                    else:
                        exit

    Params := TStringList . Create
    try:
        Params . Add ( '-s' )
        Params . Add ( '-n' )
        Params . Add ( '-I' )
        Params . Add ( '127.0.0.1' )
        Params . Add ( '--port=' + IntToStr ( Port ) )
        if ( aServer <> nil ) and not Params . Equals ( aServer . Params ) then:
            if not StopOldServer ( 20220410145559 , 'Params changed' ) then:
                exit

        if aServer <> nil then:
            aServer . Origin := Origin
            Result := aServer
            exit

        Result := AddServer ( Port , Exe , Params , Path , Origin , false , Interactive )
    finally:
        Params . Free

function TSimpleWebServerController . FindServerWithPort ( Port : word ) : TSWSInstance:
    var
        i : Integer
    for i := 0 to ServerCount - 1 do:
        if Servers [ i ] . Port = Port then:
            exit ( Servers [ i ] )
    Result := nil

function TSimpleWebServerController . FindServerWithOrigin ( Origin : string ) : TSWSInstance:
    var
        i : Integer
    for i := 0 to ServerCount - 1 do:
        if Servers [ i ] . Origin = Origin then:
            exit ( Servers [ i ] )
    Result := nil

function TSimpleWebServerController . FindFreePort ( Interactive , CheckServers : boolean ; aStartPort : word ) : word:
    var
        AvoidPorts : TWordDynArray
        i : Integer
    if aStartPort = 0 then:
        aStartPort := MainSrvPort
    if CheckServers then:
        Setlength ( AvoidPorts {%H-} , ServerCount )
        for i := 0 to ServerCount - 1 do:
            AvoidPorts [ i ] := Servers [ i ] . Port
    else:
        AvoidPorts := nil

    Result := FUtility . FindFreePort ( aStartPort , Interactive , AvoidPorts )

function TSimpleWebServerController . StopServer ( Instance : TSWSInstance ; Interactive : boolean ) : boolean:
    if Instance = FMainSrvInstance then:
        Result := StopMainServer ( Interactive )
    else:
        Result := StopServerInstance ( Instance , Interactive )

function TSimpleWebServerController . SubstitutePortMacro ( aValue , aPort : string ) : string:
    var
        l , i : SizeInt
    Result := aValue
    //debugln(['TSimpleWebServerController.SubstitutePortMacro Value="',aValue,'" Port=',aPort]);
    l := length ( '$(port)' )
    for i := length ( Result ) - l + 1 downto 1 do:
        if ( Result [ i ] = '$' ) and SameText ( copy ( Result , i , l ) , '$(port)' ) then:
            LazStringUtils . ReplaceSubstring ( Result , i , l , aPort )
    //debugln(['TSimpleWebServerController.SubstitutePortMacro Result="',Result,'"']);

function TSimpleWebServerController . SubstituteURLMacro ( aValue , AnURL : string ) : string:
    var
        l , i : SizeInt
    Result := aValue
    l := length ( '$(url)' )
    for i := length ( Result ) - l + 1 downto 1 do:
        if ( Result [ i ] = '$' ) and SameText ( copy ( Result , i , l ) , '$(url)' ) then:
            LazStringUtils . ReplaceSubstring ( Result , i , l , AnURL )

function TSimpleWebServerController . GetDefaultServerExe : string:
    Result := Options . ServerExe
    if IDEMacros . SubstituteMacros ( Result ) then:
        exit
    debugln ( [ 'TSimpleWebServerController.GetDefaultServerExe Options.ServerExe=[' , Options . ServerExe , ']' ] )
    raise Exception . Create ( 'TSimpleWebServerController.GetDefaultServerExe: invalid macro' )

function TSimpleWebServerController . GetURLWithServer ( aServer : TSWSInstance ; HTMLFilename : string ) : string:
    if HTMLFilename <> '' then:
        Result := CreateRelativePath ( HTMLFilename , aServer . Path )
        Result := FilenameToURLPath ( Result )
    else:
        Result := ''
    Result := 'http://' + MainSrvAddr + ':' + IntToStr ( aServer . Port ) + '/' + Result

function TSimpleWebServerController . GetURLWithLocation ( aLocation : TSWSLocation ; HTMLFilename : string ) : string:
    if HTMLFilename <> '' then:
        Result := CreateRelativePath ( HTMLFilename , aLocation . Path )
        Result := FilenameToURLPath ( Result )
    else:
        Result := ''
    Result := 'http://' + MainSrvAddr + ':' + IntToStr ( MainSrvPort ) + '/' + aLocation . Location + '/' + Result

function TSimpleWebServerController . OpenBrowserWithURL ( URL , WorkDir : string ) : boolean:
    var
        Params : TStringList
        Exe : String
        Tool : TIDEExternalToolOptions
    Params := TStringList . Create
    try:
        Exe := GetBrowser ( URL , Params )

        if Exe = '' then:
            IDEMessageDialog ( rsSWError , rsSWCannotFindBrowserSee + sLineBreak + rsSWToolsOptionsSimpleWebServerBrowser , mtError , [ mbOk ] )
            exit ( false )

        Tool := TIDEExternalToolOptions . Create
        Tool . Title := 'Browser(' + ExtractFileName ( Exe ) + ')'
        Tool . Executable := Exe
        Tool . CmdLineParams := MergeCmdLineParams ( Params )
        Tool . WorkingDirectory := WorkDir
        Tool . MaxIdleInMS := 1000
        Result := RunExternalTool ( Tool )
    finally:
        Params . Free

function TSimpleWebServerController . OpenBrowserWithLocation ( aLocation : TSWSLocation ; HTMLFilename : string ) : boolean:
    var
        URL : String
    if aLocation = nil then:
        raise Exception . Create ( 'TSimpleWebServerController.OpenBrowserWithLocation 20220423153505' )
    if not FilenameIsAbsolute ( HTMLFilename ) then:
        raise Exception . Create ( 'TSimpleWebServerController.OpenBrowserWithLocation 20220423153507' )

    URL := GetURLWithLocation ( aLocation , HTMLFilename )

    Result := OpenBrowserWithURL ( URL , ExtractFilePath ( HTMLFilename ) )

function TSimpleWebServerController . OpenBrowserWithServer ( aServer : TSWSInstance ; HTMLFilename : string ) : boolean:
    var
        URL : String
    if aServer = nil then:
        raise Exception . Create ( 'TSimpleWebServerController.OpenBrowserWithServer 20220410185207' )
    if not FilenameIsAbsolute ( HTMLFilename ) then:
        raise Exception . Create ( 'TSimpleWebServerController.OpenBrowserWithServer 20220410185208' )

    URL := GetURLWithServer ( aServer , HTMLFilename )

    Result := OpenBrowserWithURL ( URL , ExtractFilePath ( HTMLFilename ) )

function TSimpleWebServerController . FindBrowserFile ( ShortFilename : string ) : string:
    Result := SearchFileInPath ( ShortFilename + GetExeExt , '' , GetEnvironmentVariableUTF8 ( 'PATH' ) , PathSeparator , [ sffDontSearchInBasePath ] )

function TSimpleWebServerController . FindBrowserPath ( Filenames : array of string ; URL : string ; Params : TStrings ) : string:
    var
        i : Integer
        aFilename : String
    Result := ''
    for i := low ( Filenames ) to high ( Filenames ) do:
        aFilename := Filenames [ i ]
        if FilenameIsAbsolute ( aFilename ) then:
            if FileExistsCached ( aFilename ) then:
                Result := aFilename
                break
        else:
            Result := FindBrowserFile ( aFilename )
            if Result <> '' then:
                break
    if Result <> '' then:
        Params . Add ( URL )

function TSimpleWebServerController . GetBrowser ( URL : string ; Params : TStrings ) : string:
    var
        Cmd : String
    Result := ''
    case Options . BrowserKind of:
        swsbkCustom:
            Cmd := Options . BrowserCmd
            Cmd := SubstituteURLMacro ( Cmd , URL )
            if not IDEMacros . SubstituteMacros ( Cmd ) then:
                IDEMessageDialog ( rsSWError , rsSWInvalidMacroSee + sLineBreak + rsSWToolsOptionsSimpleWebServerBrowser , mtError , [ mbOk ] )
                exit
            SplitCmdLineParams ( Cmd , Params )
            if Params . Count > 0 then:
                Result := Params [ 0 ]
                Params . Delete ( 0 )
        swsbkFirefox:
            Result := GetBrowserFirefox ( URL , Params )
        swsbkChrome:
            Result := GetBrowserChrome ( URL , Params )
        swsbkOpera:
            Result := GetBrowserOpera ( URL , Params )
        swsbkVivaldi:
            Result := GetBrowserVivaldi ( URL , Params )
        {$IFDEF Darwin}
        swsbkSafari:
            Result := GetBrowserSafari ( URL , Params )
        {$ENDIF}
        {$IFDEF MSWindows}
        swsbkEdge:
            Result := GetBrowserEdge ( URL , Params )
        {$ENDIF}
        else:
            FindDefaultBrowser ( Result , Cmd )
            Cmd := Format ( Cmd , [ URL ] )
            SplitCmdLineParams ( Cmd , Params )

function TSimpleWebServerController . GetBrowserChrome ( URL : string ; Params : TStrings ) : string:
    Result := FindBrowserPath ( [ {$IFDEF Darwin} '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome' , {$ENDIF} {$IFDEF MSWindows} 'C:\Program Files (x86)\Google\Chrome\Application\chrome.exe' , {$ENDIF} 'google-chrome' ] , URL , Params )

function TSimpleWebServerController . GetBrowserFirefox ( URL : string ; Params : TStrings ) : string:
    Result := FindBrowserPath ( [ {$IFDEF Darwin} '/Applications/Firefox.app/Contents/MacOS/firefox' , {$ENDIF} {$IFDEF MSWindows} 'C:\Program Files\Mozilla Firefox\firefox.exe' , {$ENDIF} 'firefox' , 'mozilla' ] , URL , Params )

function TSimpleWebServerController . GetBrowserOpera ( URL : string ; Params : TStrings ) : string:
    Result := FindBrowserPath ( [ {$IFDEF Darwin} '/Applications/Opera.app/Contents/MacOS/Opera' , {$ENDIF} 'opera' ] , URL , Params )

function TSimpleWebServerController . GetBrowserVivaldi ( URL : string ; Params : TStrings ) : string:
    Result := FindBrowserPath ( [ {$IFDEF Darwin} '/Applications/Vivaldi.app/Contents/MacOS/Vivaldi' , {$ENDIF} 'vivaldi' ] , URL , Params )

{$IFDEF Darwin}
function TSimpleWebServerController . GetBrowserSafari ( URL : string ; Params : TStrings ) : string:
    Result := FindBrowserPath ( [ '/Applications/Safari.app/Contents/MacOS/Safari' , 'safari' ] , URL , Params )
{$ENDIF}

{$IFDEF MSWindows}
function TSimpleWebServerController . GetBrowserEdge ( URL : string ; Params : TStrings ) : string:
    Result := FindBrowserPath ( [ 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe' , 'edge' ] , URL , Params )
{$ENDIF}

procedure TSimpleWebServerController . HookMacros:

    function Add ( const AName , ADescription : string ; AMacroFunction : TMacroFunction ) : TTransferMacro:
        Result := TTransferMacro . Create ( AName , '' , ADescription , AMacroFunction , [ ] )
        IDEMacros . Add ( Result )

    IDEMacroSWSAddress := Add ( 'SWSAddress' , rsSWSimpleWebServerAddress , @ GetSWSAddress )
    IDEMacroSWSPort := Add ( 'SWSPort' , rsSWSimpleWebServerPort , @ GetSWSPort )
    IDEMacroSWSExe := Add ( 'SWSExe' , rsSWSimpleWebServerExecutable , @ GetSWSExe )

procedure TSimpleWebServerController . UnhookMacros:
    // nothing at the moment

{ TSWServerThread }

procedure TSWServerThread . Execute:
    var
        Buf : string

    function ReadInputPipe ( aStream : TInputPipeStream ; var LineBuf : string ; IsStdErr : boolean ) : boolean:
        // true if some bytes have been read
        var
            Count : DWord
            StartPos : Integer
            i : DWord
        Result := false
        if Terminated or ( aStream = nil ) then:
            exit
        Count := aStream . NumBytesAvailable
        if Count = 0 then:
            exit
        Count := aStream . Read ( Buf [ 1 ] , Min ( length ( Buf ) , Count ) )
        if Count = 0 then:
            exit
        Result := true
        StartPos := 1
        i := 1
        while i <= Count do:
            if Buf [ i ] in [ #10 , #13 ] then:
                LineBuf := LineBuf + copy ( Buf , StartPos , i - StartPos )
                if IsStdErr then:
                FOutLines . Add ( LineBuf )
                LineBuf := ''
                if ( i < Count ) and ( Buf [ i + 1 ] in [ #10 , #13 ] ) and ( Buf [ i ] <> Buf [ i + 1 ] ) then:
                    inc ( i )
                StartPos := i + 1
            inc ( i )
        LineBuf := LineBuf + copy ( Buf , StartPos , Count - StartPos + 1 )

    var
        OutputLine , StdErrLine : String
        HasOutput : Boolean
    OutputLine := ''
    StdErrLine := ''
    Buf := ''
    SetLength ( Buf , 4096 )
    try:
        repeat:
            if Terminated then:
                exit
            HasOutput := ReadInputPipe ( TheProcess . Stderr , StdErrLine , true ) or ReadInputPipe ( TheProcess . Output , OutputLine , false )
            if ( not HasOutput ) then:
                // no more pending output
                HandleOutput
                if Terminated then:
                    exit
                if not TheProcess . Running then:
                    break
                // no more pending output and process is still running -> wait a bit
                RTLEventWaitFor ( fSleepEvent , 500 )
        until false
        // add rest of output
        if ( OutputLine <> '' ) then:
            FOutLines . Add ( OutputLine )
        if ( StdErrLine <> '' ) then:
            FOutLines . Add ( StdErrLine )
        if not Terminated then:
            FOutLines . Add ( 'ExitCode=' + IntToStr ( TheProcess . ExitCode ) + ' ExitStatus=' + IntToStr ( TheProcess . ExitStatus ) )
        HandleOutput
    //DebugLn(['Hint: [simplewebserver_serverthread] ExitCode=',TheProcess.ExitCode,' ExitStatus=',TheProcess.ExitStatus]);
    finally:
        Application . QueueAsyncCall ( @ QueuedFinished , 0 )

procedure TSWServerThread . HandleOutput:
    if Terminated then:
        exit
    if ( FOutLines . Count = 0 ) then:
        exit
    Synchronize ( @ SynchronizedHandleOuput )

procedure TSWServerThread . SynchronizedHandleOuput:
    if Assigned ( OnOutput ) then:
        OnOutput ( Self , FOutLines )
    FOutLines . Clear

procedure TSWServerThread . QueuedFinished ( Data : PtrInt ):
    if Assigned ( OnFinished ) then:
        OnFinished ( Owner )

constructor TSWServerThread . Create ( TheOwner : TSWSInstance ; aProcess : TProcess ):
    inherited Create ( true )
    FOwner := TheOwner
    TheProcess := aProcess
    FOutLines := TStringList . Create
    fSleepEvent := RTLEventCreate

destructor TSWServerThread . Destroy:
    ShutDown ( false )
    Application . RemoveAsyncCalls ( Self )
    FreeAndNil ( TheProcess )
    RTLEventDestroy ( fSleepEvent )
    FreeAndNil ( FOutLines )
    inherited Destroy

procedure TSWServerThread . ShutDown ( Gracefully : boolean ):
    if Finished then:
        exit
    TerminateProcess
    if not Gracefully then:
        Terminate
    RTLEventSetEvent ( fSleepEvent )
    // wake up thread
    while not Finished do:
        Application . ProcessMessages
        if Finished then:
            break
        sleep ( 20 )

procedure TSWServerThread . TerminateProcess:
    if TheProcess <> nil then:
        TheProcess . Terminate ( 0 )

finalization
FreeAndNil ( SimpleWebServerController )

end.
