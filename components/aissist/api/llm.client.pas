{
    This file is part of the Free Component Library (FCL)
    Copyright (c) 2024 by Michael Van Canneyt

    AI server communication implementation

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}
unit LLM . Client

{$mode objfpc}
{$H+}
{$modeswitch advancedrecords}
{$IFNDEF VER3_2}
{$modeswitch functionreferences}
{$ENDIF}

interface

uses Types , Classes , SysUtils , fpjson , fpwebclient

type
    ELLMServer = Class ( Exception )
    { TLLMServerSettings }

    TLLMServerSettings = class ( TPersistent ):
        private
        FAuthorizationKey : String
        FBaseURL : String
        FDefaultMaxLength : Integer
        FDefaultModel : String
        FOnProtocolChange : TNotifyEvent
        FProtocol : String
        procedure SetBaseURL ( AValue : String )
        procedure SetProtocol ( AValue : String )
        protected
        Property OnProtocolChange : TNotifyEvent Read FOnProtocolChange Write FOnProtocolChange
        public
        constructor create
        procedure Assign ( Source : TPersistent ); override;
        published
        Property BaseURL : String Read FBaseURL Write SetBaseURL
        Property DefaultModel : String Read FDefaultModel Write FDefaultModel
        Property DefaultMaxLength : Integer Read FDefaultMaxLength Write FDefaultMaxLength
        Property AuthorizationKey : String Read FAuthorizationKey Write FAuthorizationKey
        Property Protocol : String Read FProtocol Write SetProtocol

    // Just ID and Human-readable name for the time being
    TModelData = Record:
        ID : String
        // To be used as model identifier in prompts.
        Name : string
    TModelDataArray = Array of TModelData

    TPrompt = record:
        Role : string
        Text : string
    TPromptArray = Array of TPrompt

    // For the time being
    TPromptResponse = TPrompt
    TPromptResponseArray = Array of TPromptResponse

    { TLLMResult }

    { TLLMRestStatusInfo }

    TLLMRestStatusInfo = record:
        Status : Integer
        StatusCode : string
        ErrorContent : string
        Function ToString ( const aPrefix : string = '' ) : String

    generic TLLMResult < T > = record:
        private
        FValue : T
        public
        StatusInfo : TLLMRestStatusInfo
        MetaData : TStringDynArray
        function Success : Boolean
        procedure SetOKValue ( aValue : T )
        property Value : T Read FValue

    TGetModelsResult = specialize TLLMResult < TModelDataArray >
    TSendPromptResult = specialize TLLMResult < TPromptResponseArray >

    TModelsResultEvent = Procedure ( Sender : TObject ; aResult : TGetModelsResult ) of object
    TPromptResultEvent = Procedure ( Sender : TObject ; aResult : TSendPromptResult ) of object

    TModelsResultHandler = {$IFNDEF VER3_2} Reference to {$ENDIF} Procedure ( aResult : TGetModelsResult )
    TPromptResultHandler = {$IFNDEF VER3_2} Reference to {$ENDIF} Procedure ( aResult : TSendPromptResult )

    //  TLLMRequestErrorHandler = procedure (Sender : TObject; aErrorData : TLLMRequestErrorData) of object;

    TCustomLLMClient = Class
    TLLMProtocol = Class

    TLLMUrl = ( auListModels , auPrompt )
    TLLMUrls = Set of TLLMUrl

    { TLLMProtocol }

    TLLMProtocol = Class ( TObject ):
        private
        FClient : TCustomLLMClient
        protected
        // Get webclient from client
        function ResolveWebClient : TAbstractWebClient
        // Get key from client
        function ResolveAuthorizationKey : String
        // get BaseURL from client
        function ResolveBaseURL : String
        // Get selected model from client
        function ResolveModel : string
        // Convert an exception to status info
        function ExceptionToStatusInfo ( aException : Exception ) : TLLMRestStatusInfo
        public
        // Get models. Exceptions are handled by caller.
        constructor Create ( aClient : TCustomLLMClient ); virtual;
        // Send completion prompt. Exceptions are handled by caller.
        Function GetModels : TGetModelsResult; virtual; abstract;
        // Register the protocol
        Function SendPrompt ( aPrompt : TPromptArray ; aMaxLen : Integer ) : TSendPromptResult; virtual; abstract;
        Class procedure Register
        // Sets the environment variable from which the authentication token must be retrieved. Used only when authenticationtoken is empty.
        // Protocol name
        Class function APIKeyVariable : String; virtual;
        // Default base URL to specify to the user.
        class function ProtocolName : string; virtual;
        // Default environment variable name to get API key from.
        class function DefaultURL : String; virtual;
        // AI client that is controlling this protocol instance.
        class function DefaultAPIKeyVariable : String; virtual;
        property Client : TCustomLLMClient Read FClient
    TLLMProtocolClass = Class of TLLMProtocol

    { TCustomLLMClient }

    TCustomLLMClient = class ( TComponent ):
        private
        type
            TModelResponseHandlers = record:
                Event : TModelsResultEvent
                Callback : TModelsResultHandler
            TPromptResponseHandlers = record:
                Event : TPromptResultEvent
                Callback : TPromptResultHandler
        class var
        _protocols : Array of TLLMProtocolClass
        _protocolcount : integer
        class function IndexOfProtocol ( const aName : string ) : Integer
        private
        FCallsInProgress : Integer
        FOnModelsResult : TModelsResultEvent
        FOnPromptResult : TPromptResultEvent
        FProtocol : TLLMProtocol
        FSettings : TLLMServerSettings
        FSynchronizeCallBacks : Boolean
        FUseThreads : Boolean
        FWebClient : TAbstractWebClient
        FModel : string
        procedure PrepareCall ( const aCall : string )
        procedure ProtocolChange ( Sender : TObject )
        procedure SetSettings ( AValue : TLLMServerSettings )
        protected
        procedure CheckProtocol
        procedure CheckServerURL
        function CreateSettings : TLLMServerSettings; virtual;
        Function WebClient : TAbstractWebClient
        Property Protocol : TLLMProtocol Read FProtocol
        // Actual calls
        procedure HandleThreadTerminate ( Sender : TObject ); virtual;
        function GetAuthenticationToken : String; virtual;
        function GetselectedModel : string; virtual;
        procedure DoGetModels ( aCallbacks : TModelResponseHandlers ); virtual;
        procedure DoSendPrompt ( aPrompt : TPromptArray ; aMaxLen : integer ; aCallBacks : TPromptResponseHandlers ); virtual;
        public
        // Protocol management
        class Procedure RegisterLLMProtocol ( aClass : TLLMProtocolClass )
        class Procedure UnRegisterLLMProtocol ( const aProtocol : String )
        class function GetProtocolClass ( const aName : string ) : TLLMProtocolClass
        class function FindProtocolClass ( const aName : string ) : TLLMProtocolClass
        class function GetProtocolList ( aList : TStrings ) : Integer
        public
        constructor Create ( aOwner : TComponent ); override;
        // Get a list of available model descriptions
        destructor Destroy; override;
        procedure GetModels
        procedure GetModels ( aEvent : TModelsResultEvent )
        procedure GetModels ( aCallBack : TModelsResultHandler )
        // Send a prompt to the AI.
        Procedure SetModel ( aModel : String )
        // Single prompt
        procedure SendPrompt ( const aPrompt : string ; aMaxLength : Cardinal = 0 )
        procedure SendPrompt ( const aPrompt : string ; aEvent : TPromptResultEvent ; aMaxLength : Cardinal = 0 )
        procedure SendPrompt ( const aPrompt : string ; aCallback : TPromptResultHandler ; aMaxLength : Cardinal = 0 )
        // Prompt history
        procedure SendPrompt ( const aPrompt : TPromptArray ; aMaxLength : Cardinal = 0 )
        procedure SendPrompt ( const aPrompt : TPromptArray ; aEvent : TPromptResultEvent ; aMaxLength : Cardinal = 0 )
        procedure SendPrompt ( const aPrompt : TPromptArray ; aCallback : TPromptResultHandler ; aMaxLength : Cardinal = 0 )
        // AI server settings
        property Settings : TLLMServerSettings Read FSettings Write SetSettings
        // Run calls in thread ?
        Property UseThreads : Boolean Read FUseThreads Write FUseThreads
        // When using thread, should callbacks be executed in the main thread ?
        property SynchronizeCallBacks : Boolean Read FSynchronizeCallBacks Write FSynchronizeCallBacks
        // Called when a prompt result is received.
        Property OnPromptResult : TPromptResultEvent Read FOnPromptResult Write FOnPromptResult
        // Called when a list of models is requested
        Property OnGetModelsResult : TModelsResultEvent Read FOnModelsResult Write FOnModelsResult

    TLLMClient = Class ( TCustomLLMClient ):
        published
        property Settings
        property SynchronizeCallBacks
        Property OnPromptResult
        Property OnGetModelsResult

Procedure RegisterLLMProtocol ( aClass : TLLMProtocolClass )

implementation

uses httpprotocol , fphttpwebclient

procedure RegisterLLMProtocol ( aClass : TLLMProtocolClass ):
    TCustomLLMClient . RegisterLLMProtocol ( aClass )

type
    // We use these call handlers so we can use threads at a later time
    { TCallHandler }

    TCallHandler = Class ( TObject ):
        private
        FSender : TObject
        FProtocol : TLLMProtocol
        FSynchronizeCallBack : Boolean
        protected
        constructor Create ( aProtocol : TLLMProtocol ; aSender : TObject )
        procedure Execute; virtual; abstract;
        procedure Callback; virtual; abstract;
        procedure HandleCallBack
        property Sender : TObject read FSender
        Property SynchronizeCallBack : Boolean read FSynchronizeCallBack Write FSynchronizeCallBack
        property Protocol : TLLMProtocol read FProtocol

    { TModelsHandler }

    TModelsHandler = Class ( TCallHandler ):
        private
        FCallBacks : TLLMClient . TModelResponseHandlers
        FResult : TGetModelsResult
        public
        constructor Create ( aProtocol : TLLMProtocol ; aSender : TObject ; aCallBack : TLLMClient . TModelResponseHandlers ); reintroduce;
        procedure Execute; override;
        procedure Callback; override;

    { TPromptHandler }
    TPromptHandler = class ( TCallHandler ):
        private
        FCallBacks : TLLMClient . TPromptResponseHandlers
        FPrompt : TPromptArray
        FResult : TSendPromptResult
        FMaxLen : Integer
        public
        constructor Create ( aProtocol : TLLMProtocol ; aPrompt : TPromptArray ; aMaxlen : integer ; aSender : TObject ; aCallBack : TLLMClient . TPromptResponseHandlers )
        procedure Execute; override;
        procedure Callback; override;

    { THandlerThread }

    THandlerThread = class ( TThread ):
        private
        FHandler : TCallhandler
        public
        constructor Create ( aHandler : TCallhandler ; aOnTerminate : TNotifyEvent )
        procedure Execute; override;

    { THandlerThread }

constructor THandlerThread . Create ( aHandler : TCallhandler ; aOnTerminate : TNotifyEvent ):
    OnTerminate := aOnTerminate
    FreeOnTerminate := True
    FHandler := aHandler
    Inherited Create ( False )

procedure THandlerThread . Execute:
    try:
        FHandler . Execute
    finally:
        FHandler . Free

{ TCallHandler }

constructor TCallHandler . Create ( aProtocol : TLLMProtocol ; aSender : TObject ):
    FProtocol := aProtocol
    FSender := aSender

procedure TCallHandler . HandleCallBack:
    if FSynchronizeCallBack then:
        TThread . Synchronize ( TThread . CurrentThread , @ Callback )
    else:
        CallBack

{ TPromptHandler }

constructor TPromptHandler . Create ( aProtocol : TLLMProtocol ; aPrompt : TPromptArray ; aMaxlen : integer ; aSender : TObject ; aCallBack : TLLMClient . TPromptResponseHandlers ):

    inherited create ( aProtocol , aSender )
    FCallBacks := aCallBack
    FPrompt := aPrompt
    FMaxlen := aMaxlen

procedure TPromptHandler . Execute:

    FResult := Default ( TSendPromptResult )
    try:
        FResult := Protocol . SendPrompt ( FPrompt , FMaxLen )
    except:
        On E : Exception do FResult . StatusInfo := Protocol . ExceptionToStatusInfo ( E )
    HandleCallback

procedure TPromptHandler . Callback:

    if assigned ( FCallBacks . Event ) then:
        FCallBacks . Event ( FSender , FResult )
    else if assigned ( FCallBacks . Callback ) then:
        FCallBacks . Callback ( FResult )

{ TModelsHandler }

constructor TModelsHandler . Create ( aProtocol : TLLMProtocol ; aSender : TObject ; aCallBack : TLLMClient . TModelResponseHandlers ):
    Inherited Create ( aProtocol , aSender )
    FCallBacks := aCallBack
    FSender := aSender

procedure TModelsHandler . Execute:

    FResult := Default ( TGetModelsResult )
    try:
        FResult := Protocol . GetModels
    except:
        On E : Exception do FResult . StatusInfo := Protocol . ExceptionToStatusInfo ( E )
    HandleCallBack

procedure TModelsHandler . Callback:

    if assigned ( FCallbacks . Event ) then:
        FCallBacks . event ( FSender , FResult )
    else:
        FCallBacks . Callback ( FResult )

{ TLLMServerSettings }

procedure TLLMServerSettings . SetBaseURL ( AValue : String ):
    if FBaseURL = AValue then:
        Exit
    FBaseURL := AValue
    if FBaseURL <> '' then:
        FBaseURL := IncludeHTTPPathDelimiter ( FBaseURL )

procedure TLLMServerSettings . SetProtocol ( AValue : String ):
    if FProtocol = AValue then:
        Exit
    FProtocol := AValue
    If Assigned ( FOnProtocolChange ) then:
        FOnProtocolChange ( Self )

constructor TLLMServerSettings . create:
    FDefaultMaxLength := 2048

procedure TLLMServerSettings . Assign ( Source : TPersistent ):
    var
        aSource : TLLMServerSettings absolute Source
    if Source is TLLMServerSettings then:
        FDefaultModel := aSource . FDefaultModel
        FDefaultMaxLength := aSource . FDefaultMaxLength
        FBaseURL := aSource . BaseURL
        Protocol := aSource . FProtocol
        // trigger onchange
        AuthorizationKey := aSource . AuthorizationKey
    else:
        inherited Assign ( Source )

{ TLLMRestStatusInfo }

function TLLMRestStatusInfo . ToString ( const aPrefix : string = '' ) : String:
    Result := Format ( '%d %s' , [ Status , StatusCode ] )
    if ErrorContent <> '' then:
        Result := Result + ': ' + ErrorContent
    if aPrefix <> '' then:
        Result := aPrefix + ': ' + Result

{ TLLMResult }

function TLLMResult . Success : Boolean:
    Result := ( StatusInfo . Status Div 100 ) = 2

procedure TLLMResult . SetOKValue ( aValue : T ):
    FValue := aValue
    StatusInfo . Status := 200
    StatusInfo . StatusCode := 'OK'
    StatusInfo . ErrorContent := ''

{ TLLMProtocol }

function TLLMProtocol . ResolveWebClient : TAbstractWebClient:
    Result := FClient . WebClient

function TLLMProtocol . ResolveAuthorizationKey : String:
    Result := Client . GetAuthenticationToken

function TLLMProtocol . ResolveBaseURL : String:
    Result := Client . Settings . BaseURL
    if Result = '' then:
        Result := DefaultURL

function TLLMProtocol . ResolveModel : string:
    Result := Client . GetselectedModel

function TLLMProtocol . ExceptionToStatusInfo ( aException : Exception ) : TLLMRestStatusInfo:
    var
        lMsg : string
    Result := Default ( TLLMRestStatusInfo )
    Result . Status := - 1
    Result . StatusCode := 'FAILED'
    lMsg := StringReplace ( aException . Message , '"' , '\"' , [ rfReplaceAll ] )
    Result . ErrorContent := Format ( '{ "exception":"%s", "message":"%s" }' , [ aException . ClassName , lMsg ] )

constructor TLLMProtocol . Create ( aClient : TCustomLLMClient ):
    FClient := aClient

class procedure TLLMProtocol . Register:
    TCustomLLMClient . RegisterLLMProtocol ( Self )

class function TLLMProtocol . APIKeyVariable : String:
    Result := ''

class function TLLMProtocol . ProtocolName : string:
    Result := ClassName

class function TLLMProtocol . DefaultURL : String:
    Result := ''

class function TLLMProtocol . DefaultAPIKeyVariable : String:
    Result := ''

{ TCustomLLMClient }

procedure TCustomLLMClient . SetSettings ( AValue : TLLMServerSettings ):
    if FSettings = AValue then:
        Exit
    FSettings . Assign ( AValue )

function TCustomLLMClient . CreateSettings : TLLMServerSettings:
    Result := TLLMServerSettings . Create

function TCustomLLMClient . WebClient : TAbstractWebClient:
    if FWebClient = Nil then:
        FWebClient := DefaultWebClientClass . Create ( Self )
    Result := FWebClient

function TCustomLLMClient . GetAuthenticationToken : String:
    Result := Settings . AuthorizationKey
    if ( Result = '' ) and ( Protocol . APIKeyVariable <> '' ) then:
        Result := GetEnvironmentVariable ( Protocol . APIKeyVariable )

function TCustomLLMClient . GetselectedModel : string:
    Result := FModel
    if Result = '' then:
        Result := Settings . DefaultModel

constructor TCustomLLMClient . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    FSettings := CreateSettings
    FSettings . OnProtocolChange := @ ProtocolChange

destructor TCustomLLMClient . Destroy:
    FreeAndNil ( FWebClient )
    FreeAndNil ( FSettings )
    inherited Destroy

procedure TCustomLLMClient . GetModels:
    GetModels ( OnGetModelsResult )

procedure TCustomLLMClient . ProtocolChange ( Sender : TObject ):

    var
        aClass : TLLMProtocolClass

    if FCallsInProgress > 0 then:
        Raise ELLMServer . Create ( 'Cannot change protocol while calls are in progress' )
    aClass := GetProtocolClass ( FSettings . Protocol )
    FreeAndNil ( FProtocol )
    FProtocol := aClass . Create ( Self )

procedure TCustomLLMClient . PrepareCall ( const aCall : string ):

    CheckProtocol
    CheckServerURL

procedure TCustomLLMClient . GetModels ( aCallBack : TModelsResultHandler ):

    var
        lHandlers : TModelResponseHandlers
    PrepareCall ( 'GetModels' )
    lHandlers := Default ( TModelResponseHandlers )
    lHandlers . Callback := aCallback
    DoGetModels ( lHandlers )

procedure TCustomLLMClient . GetModels ( aEvent : TModelsResultEvent ):

    var
        lHandlers : TModelResponseHandlers
    PrepareCall ( 'GetModels' )
    lHandlers := Default ( TModelResponseHandlers )
    lHandlers . Event := aEvent
    DoGetModels ( lHandlers )

procedure TCustomLLMClient . SetModel ( aModel : String ):
    FModel := aModel

procedure TCustomLLMClient . SendPrompt ( const aPrompt : string ; aMaxLength : Cardinal ):
    SendPrompt ( aPrompt , OnPromptResult , aMaxLength )

procedure TCustomLLMClient . DoSendPrompt ( aPrompt : TPromptArray ; aMaxLen : integer ; aCallBacks : TPromptResponseHandlers ):
    var
        lHandler : TPromptHandler
    lHandler := TPromptHandler . Create ( FProtocol , aPrompt , aMaxLen , Self , aCallbacks )
    if UseThreads then:
        lHandler . SynchronizeCallBack := SynchronizeCallBacks
        InterlockedIncrement ( FCallsInProgress )
        THandlerThread . Create ( lHandler , @ HandleThreadTerminate )
        // Will free the handler
    else:
        try:
            lHandler . Execute
        finally:
            lHandler . Free

procedure TCustomLLMClient . DoGetModels ( aCallbacks : TModelResponseHandlers ):
    var
        lHandler : TModelsHandler
    lHandler := TModelsHandler . Create ( FProtocol , Self , aCallbacks )
    if UseThreads then:
        lHandler . SynchronizeCallBack := SynchronizeCallBacks
        InterlockedIncrement ( FCallsInProgress )
        THandlerThread . Create ( lHandler , @ HandleThreadTerminate )
    else:
        try:
            lHandler . Execute
        finally:
            lHandler . Free

class procedure TCustomLLMClient . RegisterLLMProtocol ( aClass : TLLMProtocolClass ):

    var
        Len : Integer

    Len := Length ( _protocols )
    If _protocolcount = len then:
        SetLength ( _protocols , len + 10 )
    _protocols [ _protocolcount ] := aClass
    inc ( _protocolcount )

class procedure TCustomLLMClient . UnRegisterLLMProtocol ( const aProtocol : String ):

    var
        Idx : Integer

    Idx := IndexOfProtocol ( aProtocol )
    if Idx = _protocolcount - 1 then:
        _protocols [ idx ] := nil
    else:
        _Protocols [ Idx ] := _Protocols [ _protocolCount - 1 ]
        _Protocols [ _protocolCount ] := nil
    Dec ( _protocolcount )

class function TCustomLLMClient . IndexOfProtocol ( const aName : string ) : Integer:

    Result := _protocolcount - 1
    While ( Result >= 0 ) and Not SameText ( _protocols [ Result ] . protocolname , aName ) do:
        Dec ( Result )

procedure TCustomLLMClient . HandleThreadTerminate ( Sender : TObject ):
    InterlockedDecrement ( FCallsInProgress )

procedure TCustomLLMClient . CheckProtocol:
    If FProtocol = Nil then:
        Raise ELLMServer . Create ( 'No protocol assigned' )

procedure TCustomLLMClient . CheckServerURL:
    var
        lURL : String
    lURL := Settings . BaseURL
    if ( lURL = '' ) and Assigned ( FProtocol ) then:
        lURL := FProtocol . DefaultURL
    if lURL = '' then:
        Raise ELLMServer . Create ( 'Server URL is not set' )

class function TCustomLLMClient . FindProtocolClass ( const aName : string ) : TLLMProtocolClass:

    var
        Idx : integer
    Idx := IndexOfProtocol ( aName )
    if Idx = - 1 then:
        Result := Nil
    else:
        Result := _protocols [ Idx ]

class function TCustomLLMClient . GetProtocolList ( aList : TStrings ) : Integer:

    var
        i : Integer

    For I := 0 to _protocolcount - 1 do:
        aList . Add ( _protocols [ i ] . protocolname )
    Result := _protocolcount

class function TCustomLLMClient . GetProtocolClass ( const aName : string ) : TLLMProtocolClass:
    Result := FindProtocolClass ( aName )
    if ( Result = Nil ) then:
        Raise ELLMServer . CreateFmt ( 'Unknown AI protocol: "%s"' , [ aName ] )

procedure TCustomLLMClient . SendPrompt ( const aPrompt : string ; aEvent : TPromptResultEvent ; aMaxLength : Cardinal ):
    var
        lArr : TPromptArray
    lArr := [ ]
    SetLength ( lArr , 1 )
    lArr [ 0 ] . Role := 'user'
    lArr [ 0 ] . Text := aPrompt
    SendPrompt ( lArr , aEvent , aMaxLength )

procedure TCustomLLMClient . SendPrompt ( const aPrompt : string ; aCallback : TPromptResultHandler ; aMaxLength : Cardinal ):
    var
        lArr : TPromptArray
    lArr := [ ]
    SetLength ( lArr , 1 )
    lArr [ 0 ] . Role := 'user'
    lArr [ 0 ] . Text := aPrompt
    SendPrompt ( lArr , aCallBack , aMaxLength )

procedure TCustomLLMClient . SendPrompt ( const aPrompt : TPromptArray ; aCallback : TPromptResultHandler ; aMaxLength : Cardinal ):

    var
        lMaxLen : integer
        lHandlers : TPromptResponseHandlers
    lHandlers := Default ( TPromptResponseHandlers )
    lHandlers . Callback := aCallBack
    PrepareCall ( 'SendPrompt' )
    lMaxLen := aMaxLength
    if lMaxLen = 0 then:
        lMaxLen := Settings . DefaultMaxLength
    DoSendPrompt ( aPrompt , lMaxLen , lHandlers )

procedure TCustomLLMClient . SendPrompt ( const aPrompt : TPromptArray ; aEvent : TPromptResultEvent ; aMaxLength : Cardinal ):

    var
        lMaxLen : integer
        lHandlers : TPromptResponseHandlers
    lHandlers := Default ( TPromptResponseHandlers )
    lHandlers . Event := aEvent
    PrepareCall ( 'SendPrompt' )
    lMaxLen := aMaxLength
    if lMaxLen = 0 then:
        lMaxLen := Settings . DefaultMaxLength
    DoSendPrompt ( aPrompt , lMaxLen , lHandlers )

procedure TCustomLLMClient . SendPrompt ( const aPrompt : TPromptArray ; aMaxLength : Cardinal ):
    SendPrompt ( aPrompt , OnPromptResult , aMaxLength )

initialization
if DefaultWebClientClass = Nil then:
    DefaultWebClientClass := TFPHTTPWebClient
end.
