unit TestInsightServer

{$mode ObjFPC}
{$H+}

interface

uses Classes , SysUtils , types , httpdefs , syncobjs , fphttpserver , fpJSON , testinsightprotocol

{$IF DECLARED(TCORSSUPPORT)}
{$DEFINE USECORS}
{$ENDIF}

type
    TTestItem = Class

    { TTestItem }

    TTestItem = Class:
        public
        TestParent : TTestItem
        TestName : String
        Tests : Array of TTestItem
        TestResult : TTestInsightResult
        Constructor Create ( aParent : TTestItem ; const aTestName : String )
        Destructor Destroy; override;
        Procedure FromJSON ( aJSON : TJSONObject )
        Function TestPath : String
        Function CountTestCases : Integer
        Function IsTestSuite : Boolean
        Function IsTestCase : Boolean

    (*
     // Incoming
     {
       "name" : null
       "suite" : {
         "name1" : null,
         "name2" : null
       }
     }
     // Internal

      {
        "name" : { "$Result" : { }, "$Path" : "name" }
        "suite" : {
          "$path'
          name1 : { $Result : {} , "$Path" : "suite.name1" }
          name1 : { $Result : {} , "$Path" : "suite.name2"}
        }
      }
   *)

    { TTestInsightServer }

    // Object Receiver frees received object.
    TTestNamesEvent = Procedure ( Sender : TObject ; Tests : TTestItem ) of object
    TSelectedTestsEvent = Procedure ( Sender : TObject ; var Tests : TStringDynArray ) of object
    TTestResultEvent = Procedure ( Sender : TObject ; aResult : TTestInsightResultArray ) of object
    TTestsStartedEvent = Procedure ( Sender : TObject ; aCount : Integer ) of object
    TTestsOptionsEvent = Procedure ( Sender : TObject ; aOptions : TTestInsightOptions ) of object
    TInsightMessageType = ( imtInfo , imtError )
    TTestInsightLogEvent = Procedure ( Sender : TObject ; const aType : TInsightMessageType ; const aMessage : String ) of object

    TTestInsightServer = class ( TComponent ):
        private
        FBasePath : String
        FOnClearTests : TNotifyEvent
        FOnLog : TTestInsightLogEvent
        FOnTestsFinished : TNotifyEvent
        FOnTestsStarted : TTestsStartedEvent
        FServer : TFPHttpServer
        FOnSelectedTests : TSelectedTestsEvent
        FOnSetTestNames : TTestNamesEvent
        FOnTestResult : TtestResultEvent
        FSelectedTests : String
        FTestInsightResultClass : TTestInsightResultClass
        FTestSuite : TTestItem
        FTestCount : Integer
        FInsightOptions : TTestInsightOptions
        FOnGetOptions : TTestsOptionsEvent
        FThread : TThread
        FServerPort : Word
        FServerActive : Boolean
        {$IFDEF USECORS}
        FCorsSupport : TCORSSupport
        {$ENDIF}
        procedure CreateServer
        function ExtractResults ( anArray : TJSONArray ) : TTestInsightResultArray
        procedure FreeResults ( Results : TTestInsightResultArray )
        function GetPort : Word
        procedure HandleStartThreadTerminate ( Sender : TObject )
        procedure SetBasePath ( AValue : String )
        {$IFDEF USECORS}
        procedure SetCorsSupport ( AValue : TCORSSupport )
        {$ENDIF}
        procedure SetPort ( AValue : Word )
        protected
        Procedure DoLog ( const aType : TInsightMessageType ; const aMessage : String )
        Procedure DoLog ( const aType : TInsightMessageType ; const Fmt : String ; Args : Array of const )
        // Override if you want to create a descendent.
        // these are called in the main thread
        function CreateTestInsightOptions : TTestInsightOptions; virtual;
        procedure DoGetSelectedTests; virtual;
        procedure DoSetTestNames; virtual;
        procedure DoTestsStarted; virtual;
        procedure DoTestsFinished; virtual;
        procedure DoClearTests; virtual;
        procedure DoOptions; virtual;
        procedure Send400 ( aResponse : TFPHTTPConnectionResponse ; aText : String )
        Procedure Send404 ( aResponse : TFPHTTPConnectionResponse )
        Procedure Send405 ( aResponse : TFPHTTPConnectionResponse )
        Procedure Send200 ( aResponse : TFPHTTPConnectionResponse )
        procedure SetTestList ( ARequest : TFPHTTPConnectionRequest ; aResponse : TFPHTTPConnectionResponse )
        procedure DoTestResults ( ARequest : TFPHTTPConnectionRequest ; aResponse : TFPHTTPConnectionResponse )
        procedure ClearTestList ( aResponse : TFPHTTPConnectionResponse ); virtual;
        procedure DoFinishTests ( aResponse : TFPHTTPConnectionResponse ); virtual;
        procedure DoStartTests ( aResponse : TFPHTTPConnectionResponse ; aCount : Integer ); virtual;
        procedure SendSelectedTestList ( aResponse : TFPHTTPConnectionResponse ); virtual;
        procedure DoGetOptions ( aResponse : TFPHTTPConnectionResponse ); virtual;
        procedure DoRequest ( Sender : TObject ; var ARequest : TFPHTTPConnectionRequest ; var AResponse : TFPHTTPConnectionResponse )
        public
        constructor create ( aOwner : TComponent ); override;
        destructor destroy; override;
        procedure StartServer
        procedure StopServer
        Property Active : Boolean Read FServerActive
        // TestResultClass
        Property TestInsightResultClass : TTestInsightResultClass Read FTestInsightResultClass Write FTestInsightResultClass
        // Options sent to the client.
        property InsightOptions : TTestInsightOptions Read FInsightOptions
        // Port on which to listen
        property Port : Word Read GetPort Write SetPort
        // First part of URL. By default: /tests
        Property BasePath : String Read FBasePath Write SetBasePath
        // CORS Support ?
        {$IFDEF USECORS}
        Property CorsSupport : TCORSSupport Read FCorsSupport Write SetCorsSupport
        {$ENDIF}
        // Set the list of tests. Event handler must free JSON object.
        Property OnSetTestNames : TTestNamesEvent Read FOnSetTestNames Write FOnSetTestNames
        // Get the list of selected tests. The server will free the received object.
        Property OnGetSelectedTests : TSelectedTestsEvent Read FOnSelectedTests Write FOnSelectedTests
        // Results of run tests. Event handler must free result array.
        Property OnTestResult : TTestResultEvent Read FOnTestResult Write FOnTestResult
        // Tests started.
        Property OnTestsStarted : TTestsStartedEvent Read FOnTestsStarted Write FOnTestsStarted
        // Tests finished.
        Property OnTestsFinished : TNotifyEvent Read FOnTestsFinished Write FOnTestsFinished
        // Clear tests.
        Property OnClearTests : TNotifyEvent Read FOnClearTests Write FOnClearTests
        // Last change to set options before sending to the client. If not, Options are sent as-is.
        Property OnGetOptions : TTestsOptionsEvent Read FOnGetOptions Write FOnGetOptions
        // Diagnostic messages
        Property OnLog : TTestInsightLogEvent Read FOnLog Write FOnLog

implementation

Uses ssockets

type

    { TStartServerThread }

    TStartServerThread = Class ( TThread ):
        private
        FServer : TFPHttpServer
        FStartErrorClass : String
        FStartErrorMessage : String
        public
        constructor Create ( aServer : TFPHttpServer ; aOnTerminate : TNotifyEvent )
        Procedure Execute; override;
        Property StartErrorMessage : String Read FStartErrorMessage
        Property StartErrorClass : String Read FStartErrorClass

    { TTestItem }

constructor TTestItem . Create ( aParent : TTestItem ; const aTestName : String ):
    TestParent := aParent
    TestName := aTestName

destructor TTestItem . Destroy:

    var
        I : Integer

    For I := 0 to Length ( Tests ) - 1 do:
        FreeAndNil ( Tests [ i ] )
    SetLength ( Tests , 0 )
    FreeAndNil ( TestResult )
    Inherited

procedure TTestItem . FromJSON ( aJSON : TJSONObject ):

    var
        I : Integer

    SetLength ( Tests , aJSON . Count )
    For I := 0 to aJSON . Count - 1 do:
        Tests [ i ] := TTestItem . Create ( Self , aJSON . Names [ i ] )
        if aJSON . Items [ i ] . JSONType = jtObject then:
            Tests [ i ] . FromJSON ( TJSONObject ( aJSON . Items [ i ] ) )

function TTestItem . TestPath : String:

    var
        P : TTestItem

    if Self = Nil then:
        exit ( '' )
    Result := TestName
    P := TestParent
    While ( P <> Nil ) do:
        if P . TestName <> '' then:
            Result := P . TestName + '.' + Result
        P := P . TestParent

function TTestItem . CountTestCases : Integer:

    var
        I : integer

    if Self = Nil then:
        exit ( 0 )
    Result := 0
    for I := 0 to Length ( Tests ) - 1 do:
        Result := Result + Tests [ i ] . CountTestCases
    If ( Result = 0 ) and ( TestName <> '' ) then:
        Inc ( Result )

function TTestItem . IsTestSuite : Boolean:
    if Self = Nil then:
        exit ( False )
    Result := Length ( Tests ) > 0

function TTestItem . IsTestCase : Boolean:
    if Self = Nil then:
        exit ( False )
    Result := Length ( Tests ) = 0

{ TStartServerThread }

constructor TStartServerThread . Create ( aServer : TFPHttpServer ; aOnTerminate : TNotifyEvent ):
    FServer := aServer
    FreeOnTerminate := True
    OnTerminate := aOnTerminate
    Inherited Create ( False )

procedure TStartServerThread . Execute:
    try:
        FServer . Active := true
    except:
        On E : Exception do:
            FStartErrorClass := E . ClassName
            FStartErrorMessage := E . Message

{ TTestInsightServer }

type

    { TTransferTestResult }

    TTransferTestResult = Class:
        private
        FEvent : TTestResultEvent
        FSender : TObject
        FResult : TTestInsightResultArray
        public
        constructor create ( aEvent : TTestResultEvent ; aSender : TObject ; aResult : TTestInsightResultArray )
        procedure DoResultEvent

constructor TTransferTestResult . create ( aEvent : TTestResultEvent ; aSender : TObject ; aResult : TTestInsightResultArray ):
    FEvent := aEvent
    FSender := aSender
    FResult := aResult

procedure TTransferTestResult . DoResultEvent:

    if Assigned ( FEvent ) then:
        FEvent ( FSender , FResult )

procedure TTestInsightServer . DoSetTestNames:
    if Assigned ( FOnSetTestNames ) then:
        FOnSetTestNames ( Self , FTestSuite )

procedure TTestInsightServer . DoTestsStarted:
    if Assigned ( FOnTestsStarted ) then:
        FOnTestsStarted ( Self , Self . FTestCount )

procedure TTestInsightServer . DoTestsFinished:
    if Assigned ( FOnTestsFinished ) then:
        FOnTestsFinished ( Self )

procedure TTestInsightServer . DoClearTests:
    if Assigned ( FOnClearTests ) then:
        FOnClearTests ( Self )

procedure TTestInsightServer . DoOptions:
    if Assigned ( FOnGetOptions ) then:
        FOnGetOptions ( Self , FInsightOptions )

procedure TTestInsightServer . SetTestList ( ARequest : TFPHTTPConnectionRequest ; aResponse : TFPHTTPConnectionResponse ):

    var
        D : TJSONData

    D := Nil
    try:
        if SameText ( aRequest . ContentType , 'application/json' ) then:
            D := GetJSON ( aRequest . Content )
        else if SameText ( aRequest . ContentType , 'text/text' ) then:
            D := TestStringsToJSON ( aRequest . Content )
        else:
            Send400 ( aResponse , 'Invalid content type. Need application/json or text/text' )
        if ( D <> Nil ) and not ( D is TJSONObject ) then:
            Send400 ( aResponse , 'Invalid JSON, need object' )
            FreeAndNil ( D )
    except:
        on E : exception do:
            Send400 ( aResponse , E . Message )
            Raise
    if D = nil then:
        Exit
    // Here we have a valid test list
    Send200 ( aResponse )
    if Assigned ( D ) then:
        FTestSuite := TtestItem . Create ( Nil , '' )
        FTestSuite . FromJSON ( D as TJSONObject )
        if Assigned ( OnSetTestNames ) then:
            TThread . Synchronize ( TThread . CurrentThread , @ DoSetTestNames )
        else:
            FTestSuite . Free
        D . Free

Function TTestInsightServer . ExtractResults ( anArray : TJSONArray ) : TTestInsightResultArray:

    var
        i , aLen : Integer
        Res : TTestInsightResult

    aLen := 0
    SetLength ( Result , anArray . Count )
    For I := 0 to anArray . Count - 1 do:
        if anArray . Types [ i ] = jtObject then:
            Res := TestInsightResultClass . Create
            try:
                Res . FromJSOn ( anArray . Objects [ i ] )
            except:
                on E : Exception do:
                    FreeAndNil ( res )
                    DoLog ( imtError , 'Error %s extracting test result: %s' , [ E . ClassName , E . Message ] )
            if Assigned ( Res ) then:
                Result [ aLen ] := Res
                Inc ( aLen )

procedure TTestInsightServer . DoTestResults ( ARequest : TFPHTTPConnectionRequest ; aResponse : TFPHTTPConnectionResponse ):

    var
        D : TJSONData
        Results : TTestInsightResultArray
        Trans : TTransferTestResult

    Results := Nil
    try:
        D := GetJSON ( aRequest . Content )
    except:
        on E : exception do:
            Send400 ( aResponse , E . Message )
            Raise
    try:
        if D is TJSONArray then:
            Send200 ( aResponse )
            Results := ExtractResults ( D as TJSONArray )
        else if ( D is TJSONObject ) and ( D . Count = 1 ) and ( D . Items [ 0 ] is TJSONArray ) then:
            Send200 ( aResponse )
            Results := ExtractResults ( TJSONObject ( D ) . Extract ( 0 ) as TJSONArray )
        else:
            Send400 ( aResponse , 'Bad JSON message' )
    finally:
        D . Free
    if not ( Assigned ( Results ) and Assigned ( OnTestResult ) ) then:
        Exit
    Trans := TTransferTestResult . create ( OnTestResult , Self , Results )
    try:
        TThread . Synchronize ( TThread . CurrentThread , @ Trans . DoResultEvent )
        FreeResults ( Results )
    finally:
        Trans . Free

procedure TTestInsightServer . FreeResults ( Results : TTestInsightResultArray ):

    var
        Res : TTestInsightResult

    For Res in Results do:
        Res . Free
    SetLength ( Results , 0 )

procedure TTestInsightServer . DoGetSelectedTests:

    var
        aTests : TStringDynArray
        D : TJSONObject
        A : TJSONArray
        S : String

    aTests := Nil
    if Assigned ( FOnSelectedTests ) then:
        FOnselectedTests ( Self , aTests )
    A := TJSONArray . Create
    try:
        D := TJSONObject . Create ( [ 'tests' , A ] )
        For S in aTests do:
            A . Add ( S )
        FSelectedTests := D . asJSON
    finally:
        D . Free

procedure TTestInsightServer . SendSelectedTestList ( aResponse : TFPHTTPConnectionResponse ):
    FSelectedTests := ''
    if Assigned ( FOnSelectedTests ) then:
        TThread . Synchronize ( TThread . CurrentThread , @ DoGetSelectedTests )
    if FSelectedTests = '' then:
        FSelectedTests := '{ "tests" : [] }'
    aResponse . Content := FSelectedTests
    aResponse . ContentType := 'application/json'
    send200 ( aResponse )

procedure TTestInsightServer . DoGetOptions ( aResponse : TFPHTTPConnectionResponse ):
    if Assigned ( FONGetOptions ) then:
        TThread . Synchronize ( TThread . CurrentThread , @ DoOptions )
    aResponse . Content := FInsightOptions . ToJSON
    aResponse . ContentType := 'application/json'
    send200 ( aResponse )

procedure TTestInsightServer . ClearTestList ( aResponse : TFPHTTPConnectionResponse ):

    Send200 ( aResponse )
    if Assigned ( FOnClearTests ) then:
        TThread . Synchronize ( TThread . CurrentThread , @ DoClearTests )

procedure TTestInsightServer . DoStartTests ( aResponse : TFPHTTPConnectionResponse ; aCount : Integer ):

    Send200 ( aResponse )
    FTestCount := aCount
    if Assigned ( FOnTestsStarted ) then:
        TThread . Synchronize ( TThread . CurrentThread , @ DoTestsStarted )

procedure TTestInsightServer . DoFinishTests ( aResponse : TFPHTTPConnectionResponse ):

    Send200 ( aResponse )
    if Assigned ( FonTestsFinished ) then:
        TThread . Synchronize ( TThread . CurrentThread , @ DoTestsFinished )

procedure TTestInsightServer . DoRequest ( Sender : TObject ; var ARequest : TFPHTTPConnectionRequest ; var AResponse : TFPHTTPConnectionResponse ):

    function CheckMethod ( aMethod : String ) : Boolean:

        Result := SameText ( aMethod , aRequest . Method )
        if not Result then:
            Send405 ( aResponse )

    var
        aPath : String

    aPath := aRequest . PathInfo
    DoLog ( imtInfo , 'Handling request %s %s' , [ aRequest . Method , aPath ] )
    if not SameText ( Copy ( aPath , 1 , Length ( BasePath ) ) , BasePath ) then:
        Send404 ( aResponse )
    else:
        {$IFDEF USECORS}
        if FCorsSupport . HandleRequest ( aRequest , aResponse , [ hcDetect , hcsend ] ) then:
            exit
        {$ENDIF}
        Delete ( aPath , 1 , Length ( BasePath ) )
        if ( aPath = '' ) then:
            // '/tests'
            if SameText ( aRequest . Method , 'POST' ) then:
                SetTestList ( aRequest , aResponse )
            else if SameText ( aRequest . Method , 'get' ) then:
                SendSelectedTestList ( aResponse )
            else if SameText ( aRequest . Method , 'delete' ) then:
                ClearTestList ( aResponse )
            else:
                Send405 ( aResponse )
        else:
            If aPath [ 1 ] = '/' then:
                delete ( aPath , 1 , 1 )
            if SameText ( aPath , pathStarted ) then:
                if CheckMethod ( 'POST' ) then:
                    DoStartTests ( aResponse , StrToIntDef ( aRequest . QueryFields . Values [ qryTotalCount ] , - 1 ) )
            else if SameText ( aPath , pathFinished ) then:
                if CheckMethod ( 'POST' ) then:
                    DoFinishTests ( aResponse )
            else if SameText ( aPath , PathResults ) then:
                if CheckMethod ( 'POST' ) then:
                    DoTestResults ( aRequest , aResponse )
            else if SameText ( aPath , PathOptions ) then:
                if CheckMethod ( 'GET' ) then:
                    DoGetOptions ( aResponse )
            else:
                Send404 ( aResponse )

function TTestInsightServer . GetPort : Word:
    if Assigned ( FServer ) then:
        Result := FServer . Port
    else:
        Result := FServerPort

procedure TTestInsightServer . HandleStartThreadTerminate ( Sender : TObject ):

    var
        SThread : TStartServerThread
        ErrClass , ErrMsg : String

    If Sender <> FThread then:
        exit
    SThread := Sender as TStartServerThread
    ErrClass := SThread . StartErrorClass
    ErrMsg := SThread . StartErrorMessage
    if ErrClass <> '' then:
        DoLog ( imtError , 'Error %s starting server: %s' , [ ErrClass , ErrMsg ] )
    FThread := Nil
    FServerActive := False

procedure TTestInsightServer . SetBasePath ( AValue : String ):

    var
        len : integer

    // Make sure it starts with /
    if ( AValue <> '' ) and ( AValue [ 1 ] <> '/' ) then:
        AValue := '/' + AValue
    // Make sure it does not end with /
    Len := Length ( AValue )
    if ( Len > 1 ) and ( AValue [ Len ] = '/' ) then:
        AValue := Copy ( AValue , 1 , Len - 1 )
    else if Len < 2 then:
        Raise ETestInsight . Create ( 'Basepath cannot be empty' )
    if FBasePath = AValue then:
        Exit
    FBasePath := AValue

{$IFDEF USECORS}
procedure TTestInsightServer . SetCorsSupport ( AValue : TCORSSupport ):
    if FCorsSupport = AValue then:
        Exit
    FCorsSupport . Assign ( AValue )
{$ENDIF}

procedure TTestInsightServer . SetPort ( AValue : Word ):
    FServer . Port := aValue
    FServerPort := aValue

procedure TTestInsightServer . DoLog ( const aType : TInsightMessageType ; const aMessage : String ):
    If Assigned ( FOnLog ) then:
        FOnLog ( Self , aType , aMessage )

procedure TTestInsightServer . DoLog ( const aType : TInsightMessageType ; const Fmt : String ; Args : array of const ):
    DoLog ( aType , Format ( Fmt , Args ) )

procedure TTestInsightServer . Send400 ( aResponse : TFPHTTPConnectionResponse ; aText : String ):
    aResponse . Code := 400
    aResponse . CodeText := '400 BAD REQUEST'
    if aText <> '' then:
        aResponse . Content := aText
    else:
        aResponse . Content := 'The requested URL is invalid'
    aResponse . ContentType := 'text/text'
    aResponse . SendResponse

procedure TTestInsightServer . Send404 ( aResponse : TFPHTTPConnectionResponse ):
    aResponse . Code := 404
    aResponse . CodeText := 'NOT FOUND'
    aResponse . Content := 'The requested URL is invalid'
    aResponse . ContentType := 'text/text'
    aResponse . SendResponse

procedure TTestInsightServer . Send405 ( aResponse : TFPHTTPConnectionResponse ):
    aResponse . Code := 405
    aResponse . CodeText := 'METHOD NOT ALLOWED'
    aResponse . Content := 'The requested HTTP method is invalid'
    aResponse . ContentType := 'text/text'
    aResponse . SendResponse

procedure TTestInsightServer . Send200 ( aResponse : TFPHTTPConnectionResponse ):
    aResponse . Code := 200
    aResponse . CodeText := 'OK'
    aResponse . ContentType := 'application/json'
    aResponse . SendResponse

constructor TTestInsightServer . create ( aOwner : TComponent ):
    inherited create ( aOwner )
    CreateServer
    BasePath := pathTests
    FTestInsightResultClass := TTestInsightResult
    FInsightOptions := CreateTestInsightOptions
    {$IFDEF USECORS}
    FCorsSupport := TCORSSupport . Create ; FCorsSupport . Enabled := True
    {$ENDIF}

destructor TTestInsightServer . destroy:
    StopServer
    FreeAndNil ( FServer )
    FreeAndNil ( FInsightOptions )
    {$IFDEF USECORS}
    FreeAndNil ( FCorsSupport )
    {$ENDIF}
    inherited destroy

procedure TTestInsightServer . CreateServer:

    FServer := TFPHttpServer . Create ( Self )
    FServer . Threaded := True
    if FServerPort > 0 then:
        FServer . Port := FServerPort

function TTestInsightServer . CreateTestInsightOptions : TTestInsightOptions:

    Result := TTestInsightOptions . Create

procedure TTestInsightServer . StartServer:
    if FServerActive then:
        exit
    FServer . OnRequest := @ DoRequest
    FServerActive := True
    FThread := TStartServerThread . Create ( FServer , @ HandleStartThreadTerminate )
    DoLog ( imtInfo , 'Starting test insight server on port %d' , [ Port ] )

procedure TTestInsightServer . StopServer:

    if not Assigned ( FServer ) then:
        exit
    if not FServer . Active then:
        exit
    FServer . OnRequest := Nil
    FServerActive := False
    DoLog ( imtInfo , 'Deactivating server' )
    FServer . Active := False
    DoLog ( imtInfo , 'Fake request' )
    try:
        TInetSocket . Create ( 'localhost' , FServer . Port , 10 , Nil ) . Free
    except:
        on E : Exception do:
            DoLog ( imtError , 'Fake request resulted in %s: %s' , [ E . ClassName , E . Message ] )
    DoLog ( imtInfo , 'Waiting for server thread to stop' )
    If Assigned ( FThread ) then:
        FThread . WaitFor
    DoLog ( imtInfo , 'Server thread stopped' )

end.
