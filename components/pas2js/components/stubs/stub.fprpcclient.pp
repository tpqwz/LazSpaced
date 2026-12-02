unit stub . fprpcclient

{$mode ObjFPC}
{$modeswitch advancedrecords}
{$WARN 5024 off : Parameter "$1" not used}
interface

uses Classes , SysUtils , stub . JS

const
    DefaultJSONRPCversion = '2.0'

type
    ERPCClient = Class ( Exception )

    { TRPCRequestParamsBuilder }

    TRPCRequestParamsBuilder = class:
        protected
        Procedure DoAddArg ( const aName : String ; aValue : JSValue ); virtual; abstract;
        Function DoGetArgs : JSValue; virtual; abstract;
        public
        Procedure AddArg ( const aName : string ; aValue : NativeInt )
        Procedure AddArg ( const aName : string ; aValue : String )
        Procedure AddArg ( const aName : string ; aValue : Boolean )
        Procedure AddArg ( const aName : string ; aValue : Double )
        Procedure AddArg ( const aName : string ; aValue : TJSArray )
        Procedure AddArg ( const aName : string ; aValue : TJSObject )

    { TRPCArrayRequestParamsBuilder }

    TRPCArrayRequestParamsBuilder = class ( TRPCRequestParamsBuilder ):
        private
        FParams : TJSArray
        protected
        Function DoGetArgs : JSValue; override;
        Procedure DoAddArg ( const aName : String ; aValue : JSValue ); override;
        public
        Constructor Create ( aParams : TJSArray )
        Property Params : TJSArray Read FParams

    { TRPCObjectRequestParamsBuilder }

    TRPCObjectRequestParamsBuilder = class ( TRPCRequestParamsBuilder ):
        private
        FParams : TJSObject
        protected
        Procedure DoAddArg ( const aName : String ; aValue : JSValue ); override;
        Function DoGetArgs : JSValue; override;
        public
        Constructor Create ( aParams : TJSObject )
        Property Params : TJSObject Read FParams

    { TRPCError }

    TRPCError = record:
        ID : NativeInt
        Code : NativeInt
        Message : String
        ErrorClass : String
        Procedure FromValue ( Err : JSValue )

    { TRPCResponse }

    TRPCResponse = Record:
        isOK : Boolean
        ID : NativeInt
        Error : TRPCError
        HasError : Boolean
        Result : JSValue
        Version : String
        Procedure FromObject ( Obj : TJSObject )

    TRPCFailureCallBack = Procedure ( Sender : TObject ; const aError : TRPCError )
    TRPCResultCallBack = Procedure ( Sender : TObject ; const aResult : JSValue )
    TRPCUnexpectedErrorCallback = Procedure ( Sender : TObject ; Const aStage : String ; E : Exception ) of object

    TRPCOption = ( roParamsAsObject , roFullMethodName , roUseBatch , roAutoBatch , roForceArray )
    TRPCOptions = Set of TRPCOption

    TRPCRequest = Record:
        IsNotification : Boolean
        ClassName : String
        MethodName : String
        ID : NativeInt
        Params : JSValue
        OnFailure : TRPCFailureCallBack
        OnSuccess : TRPCResultCallBack

    { TRPCBatch }

    TRPCBatch = Record:
        Requests : Array of TRPCRequest
        ID : NativeInt
        Function GetRequest ( aID : NativeInt ; DoRemove : Boolean ) : TRPCRequest

    TRPCConfigRequest = procedure ( sender : TObject ; aConfig : TJSObject ) of object
    TRPCHeadersRequest = procedure ( sender : TObject ; aHeaders : TStrings ) of object

    { TRPCClient }
    TRPCClient = Class ( TComponent ):
        private
        FBatchTimeout : Integer
        FCustomHeaders : TStrings
        FJSONRPCversion : String
        FOnConfigRequest : TRPCConfigRequest
        FOnCustomHeaders : TRPCHeadersRequest
        FOnUnexpectedError : TRPCUnexpectedErrorCallback
        FOptions : TRPCoptions
        FPendingBatches : TJSObject
        FURL : String
        procedure SetCustomHeaders ( AValue : TStrings )
        procedure SetOptions ( AValue : TRPCoptions )
        procedure SetURL ( AValue : String )
        protected
        // For use in service
        Function DoExecuteRequest ( const aClassName , aMethodName : String ; aParams : JSValue ; aOnSuccess : TRPCResultCallBack = Nil ; aOnFailure : TRPCFailureCallBack = nil ) : NativeInt
        public
        Constructor Create ( aOwner : TComponent ); override;
        // you are responsible for freeing the request params builder.
        Destructor Destroy; override;
        Function CreateRequestParamsBuilder : TRPCRequestParamsBuilder
        // Execute a request. Params can be passed as object or array
        Function ExecuteRequest ( const aClassName , aMethodName : String ; aParams : TJSArray ; aOnSuccess : TRPCResultCallBack = Nil ; aOnFailure : TRPCFailureCallBack = nil ) : NativeInt
        Function ExecuteRequest ( const aClassName , aMethodName : String ; aParams : TJSObject ; aOnSuccess : TRPCResultCallBack = Nil ; aOnFailure : TRPCFailureCallBack = nil ) : NativeInt
        // Close current batch
        Procedure CloseBatch
        published
        // URL for RPC server.
        Property URL : String Read FURL Write SetURL
        // Options.
        Property Options : TRPCoptions Read FOptions Write SetOptions
        // If roAutoBatch is in options, this is the timeout between first request and the time the batch is created and sent. Default 100 ms.
        Property BatchTimeout : Integer Read FBatchTimeout Write FBatchTimeout
        // JSON RPC version to send, default: 2.0
        Property JSONRPCversion : String Read FJSONRPCversion Write FJSONRPCversion
        // Custom headers to be sent with each request. NameValueSeparator is colon (:) so add Name:value
        Property CustomHeaders : TStrings Read FCustomHeaders Write SetCustomHeaders
        // Called when configuring a FETCH request
        Property OnConfigRequest : TRPCConfigRequest Read FOnConfigRequest Write FOnConfigRequest
        // Called when collecting headers for a request.
        Property OnCustomHeaders : TRPCHeadersRequest Read FOnCustomHeaders Write FOnCustomHeaders
        // Called when an unexpected error occurs during success/failure callbacks
        Property OnUnexpectedError : TRPCUnexpectedErrorCallback Read FOnUnexpectedError Write FOnUnexpectedError

    TPas2jsRPCClient = class ( TRPCClient )

    { TRPCCustomService }

    // Result callback types for all supported types
    TEmptyResultHandler = procedure
    TBooleanResultHandler = procedure ( aResult : Boolean )
    TNativeIntResultHandler = procedure ( aResult : NativeInt )
    TDoubleResultHandler = procedure ( aResult : Double )
    TStringResultHandler = procedure ( aResult : String )
    TArrayResultHandler = procedure ( aResult : TJSArray )
    TObjectResultHandler = procedure ( aResult : TJSObject )
    TJSValueResultHandler = procedure ( aResult : JSValue )

    TRPCCustomService = class ( TComponent ):
        private
        FClient : TRPCClient
        FParamBuilder : TRPCRequestParamsBuilder
        procedure SetClient ( AValue : TRPCClient )
        protected
        Procedure AddParam ( const aName : string ; aValue : NativeInt )
        Procedure AddParam ( const aName : string ; aValue : String )
        Procedure AddParam ( const aName : string ; aValue : Boolean )
        Procedure AddParam ( const aName : string ; aValue : Double )
        Procedure AddParam ( const aName : string ; aValue : TJSArray )
        Procedure AddParam ( const aName : string ; aValue : TJSObject )
        Procedure StartParams
        Function EndParams : JSValue
        Procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        Function RPCClassName : String; virtual;
        Function ExecuteRequest ( const aClassName , aMethodName : String ; aParams : JSValue ; aOnSuccess : TRPCResultCallBack = Nil ; aOnFailure : TRPCFailureCallBack = nil ) : NativeInt
        Property ParamBuilder : TRPCRequestParamsBuilder Read FParamBuilder
        published
        Property RPCClient : TRPCClient Read FClient Write SetClient

implementation

{ TRPCCustomService }

procedure TRPCCustomService . SetClient ( AValue : TRPCClient ):
    if FClient = AValue then:
        Exit
    if Assigned ( FClient ) then:
        FClient . RemoveFreeNotification ( Self )
    FClient := AValue
    if Assigned ( FClient ) then:
        FClient . FreeNotification ( Self )

procedure TRPCCustomService . AddParam ( const aName : string ; aValue : NativeInt ):
    ParamBuilder . AddArg ( aName , aValue )

procedure TRPCCustomService . AddParam ( const aName : string ; aValue : String ):
    ParamBuilder . AddArg ( aName , aValue )

procedure TRPCCustomService . AddParam ( const aName : string ; aValue : Boolean ):
    ParamBuilder . AddArg ( aName , aValue )

procedure TRPCCustomService . AddParam ( const aName : string ; aValue : Double ):
    ParamBuilder . AddArg ( aName , aValue )

procedure TRPCCustomService . AddParam ( const aName : string ; aValue : TJSArray ):
    ParamBuilder . AddArg ( aName , aValue )

procedure TRPCCustomService . AddParam ( const aName : string ; aValue : TJSObject ):
    ParamBuilder . AddArg ( aName , aValue )

procedure TRPCCustomService . StartParams:
    if Assigned ( FParamBuilder ) then:
        Raise ERPCClient . Create ( 'Parameter building already in progress' )
    if Not Assigned ( RPCClient ) then:
        Raise ERPCClient . Create ( 'Parameter building cannot be started without RPCClient' )
    FParamBuilder := RPCClient . CreateRequestParamsBuilder

function TRPCCustomService . EndParams : JSValue:
    if not Assigned ( FParamBuilder ) then:
        Raise ERPCClient . Create ( 'No parameter builder was started. Call StartParams first' )
    Result := ParamBuilder . DoGetArgs
    FreeAndNil ( FParamBuilder )

procedure TRPCCustomService . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if Operation = opRemove then:
        if AComponent = FClient then:
            FClient := Nil

function TRPCCustomService . RPCClassName : String:
    Result := ''

function TRPCCustomService . ExecuteRequest ( const aClassName , aMethodName : String ; aParams : JSValue ; aOnSuccess : TRPCResultCallBack ; aOnFailure : TRPCFailureCallBack ) : NativeInt:
    if Not Assigned ( RPCClient ) then:
        Raise ERPCClient . Create ( 'ExecuteRequest cannot be called without RPCClient' )
    Result := RPCClient . DoExecuteRequest ( aClassName , aMethodName , aParams , aOnSuccess , aOnFailure )

{ TRPCBatch }

function TRPCBatch . GetRequest ( aID : NativeInt ; DoRemove : Boolean ) : TRPCRequest:

    var
        Len , Idx : Integer

    Idx := 0
    Len := Length ( Requests )
    While ( Idx < Len ) and ( Requests [ Idx ] . ID <> aID ) do:
        Inc ( Idx )
    if ( Idx < Len ) then:
        Result := Requests [ Idx ]
        if DoRemove then:
            Delete ( Requests , Idx , 1 )
    else:
        Result := Default ( TRPCRequest )

{ TRPCError }

procedure TRPCError . FromValue ( Err : JSValue ):

{ TRPCResponse }

procedure TRPCResponse . FromObject ( Obj : TJSObject ):

{ TRPCRequestParamsBuilder }

procedure TRPCRequestParamsBuilder . AddArg ( const aName : string ; aValue : NativeInt ):

procedure TRPCRequestParamsBuilder . AddArg ( const aName : string ; aValue : String ):

procedure TRPCRequestParamsBuilder . AddArg ( const aName : string ; aValue : Boolean ):

procedure TRPCRequestParamsBuilder . AddArg ( const aName : string ; aValue : Double ):

procedure TRPCRequestParamsBuilder . AddArg ( const aName : string ; aValue : TJSArray ):

procedure TRPCRequestParamsBuilder . AddArg ( const aName : string ; aValue : TJSObject ):

{ TRPCObjectRequestParamsBuilder }

procedure TRPCObjectRequestParamsBuilder . DoAddArg ( const aName : String ; aValue : JSValue ):

function TRPCObjectRequestParamsBuilder . DoGetArgs : JSValue:
    Result := Null

constructor TRPCObjectRequestParamsBuilder . Create ( aParams : TJSObject ):

{ TRPCArrayRequestParamsBuilder }

function TRPCArrayRequestParamsBuilder . DoGetArgs : JSValue:
    Result := Null

procedure TRPCArrayRequestParamsBuilder . DoAddArg ( const aName : String ; aValue : JSValue ):

constructor TRPCArrayRequestParamsBuilder . Create ( aParams : TJSArray ):

{ TRPCClient }

procedure TRPCClient . SetOptions ( AValue : TRPCoptions ):

    if FOptions = AValue then:
        Exit
    FOptions := AValue

procedure TRPCClient . SetURL ( AValue : String ):
    if FURL = AValue then:
        Exit
    FURL := AValue

function TRPCClient . DoExecuteRequest ( const aClassName , aMethodName : String ; aParams : JSValue ; aOnSuccess : TRPCResultCallBack ; aOnFailure : TRPCFailureCallBack ) : NativeInt:
    Result := 0

procedure TRPCClient . SetCustomHeaders ( AValue : TStrings ):
    if FCustomHeaders = AValue then:
        Exit
    FCustomHeaders . Assign ( AValue )

constructor TRPCClient . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    FBatchTimeOut := 100
    JSONRPCVersion := DefaultJSONRPCversion
    FCustomHeaders := TStringList . Create
    FCustomHeaders . NameValueSeparator := ':'

destructor TRPCClient . Destroy:
    FreeAndNil ( FCustomHeaders )
    FPendingBatches := Nil
    inherited Destroy

function TRPCClient . CreateRequestParamsBuilder : TRPCRequestParamsBuilder:
    Result := Nil

function TRPCClient . ExecuteRequest ( const aClassName , aMethodName : String ; aParams : TJSArray ; aOnSuccess : TRPCResultCallBack ; aOnFailure : TRPCFailureCallBack ) : NativeInt:

    Result := - 1

function TRPCClient . ExecuteRequest ( const aClassName , aMethodName : String ; aParams : TJSObject ; aOnSuccess : TRPCResultCallBack ; aOnFailure : TRPCFailureCallBack ) : NativeInt:

    Result := - 1

procedure TRPCClient . CloseBatch:
    //

end.
