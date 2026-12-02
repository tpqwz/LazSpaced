unit IDERPCCodeGen

{$mode ObjFPC}
{$h+}
interface

uses Classes , SysUtils , fpjson , pascodegen

type

    { TAPIClientCodeGen }
    TClientCodeOption = ( ccoPreferNativeInt , ccoForceJSValueResult )
    TClientCodeOptions = set of TClientCodeOption

    { TAPIMethodParam }

    TAPIMethodParam = Class ( TCollectionItem ):
        private
        FDefaultValue : String
        FJSType : TJSONtype
        FName : String
        FPasName : String
        FPasType : String
        FRequired : Boolean
        public
        Procedure Assign ( Source : TPersistent ); override;
        Property Name : String Read FName Write FName
        Property PasName : String Read FPasName Write FPasName
        Property JSType : TJSONtype Read FJSType Write FJSType
        Property PasType : String Read FPasType Write FPasType
        Property Required : Boolean Read FRequired Write FRequired
        Property DefaultValue : String Read FDefaultValue Write FDefaultValue

    { TAPIService }

    { TAPIMethodParams }

    TAPIMethodParams = Class ( TCollection ):
        private
        function GetParam ( aIndex : Integer ) : TAPIMethodParam
        public
        Constructor Create; overload;
        Function AddParam : TAPIMethodParam
        Property Params [ aIndex : Integer ] : TAPIMethodParam Read GetParam
        default

    { TAPIServiceMethod }

    TAPIServiceMethod = Class ( TCollectionItem ):
        private
        FName : String
        FParams : TAPIMethodParams
        FPasName : String
        FPasReturnType : String
        FReturnType : TJSONtype
        function GetPasReturnType : String
        procedure SetParams ( AValue : TAPIMethodParams )
        public
        Constructor Create ( aCollection : TCollection ); override;
        Destructor Destroy; override;
        Procedure Assign ( Source : TPersistent ); override;
        Property Name : String Read FName Write FName
        Property PasName : String Read FPasName Write FPasName
        Property ReturnType : TJSONtype Read FReturnType Write FReturnType
        Property PasReturnType : String Read GetPasReturnType Write FPasReturnType
        Property Params : TAPIMethodParams Read FParams Write SetParams

    { TAPIServiceMethods }

    TAPIServiceMethods = Class ( TCollection ):
        private
        function GetMethod ( aIndex : Integer ) : TAPIServiceMethod
        public
        Constructor Create; overload;
        Function AddMethod : TAPIserviceMethod
        Property Methods [ aIndex : Integer ] : TAPIServiceMethod Read GetMethod
        default

    TAPIService = Class ( TCollectionItem ):
        private
        FMethods : TAPIServiceMethods
        FName : String
        FPasName : String
        procedure SetMethods ( AValue : TAPIServiceMethods )
        public
        Constructor Create ( aCollection : TCollection ); override;
        Destructor Destroy; override;
        Procedure Assign ( aSource : TPersistent ); override;
        Property Methods : TAPIServiceMethods Read FMethods Write SetMethods
        Property Name : String Read FName Write FName
        Property PasName : String Read FPasName Write FPasName

    { TAPService }

    TAPIServices = Class ( TCollection ):
        private
        function GetAPIService ( aIndex : Integer ) : TAPIService
        public
        Constructor Create; overload;
        Function AddService : TAPIservice
        Property Service [ aIndex : Integer ] : TAPIService Read GetAPIService
        default

    TAPIClientCodeGen = Class ( TPascalCodeGenerator ):
        private
        FAPI : TJSONObject
        FOptions : TClientCodeOptions
        FServiceParentClass : String
        procedure SetAPI ( AValue : TJSONObject )
        protected
        // Overrides
        Function BaseUnits : String; override;
        function StringToJSType ( S : String ) : TJSONtype
        // High-level decl
        procedure GenerateServiceClassDeclarations ( aServices : TAPIServices ); virtual;
        procedure GenerateServiceDeclaration ( aService : TAPIService ); virtual;
        // High-level impl
        procedure GenerateServiceMethodDeclaration ( aSvc : TAPIService ; aMeth : TAPIServiceMethod ); virtual;
        procedure GenerateServiceClassImplementations ( aServices : TAPIServices ); virtual;
        procedure GenerateServiceImplementation ( aService : TAPIService ); virtual;
        procedure GenerateServiceMethodImplementation ( aSvc : TAPIService ; aMeth : TAPIServiceMethod ); virtual;
        // Get names. All incoming names are the original names of the API
        procedure GenerateRPCClassNameImplementation ( aService : TAPIService ); virtual;
        function GetServiceClassName ( const aName : string ) : String; virtual;
        function GetServiceMethodName ( const aClassName , aMethodName : string ) : String; virtual;
        function GetServiceMethodParamName ( const aClassName , aMethodName , aParamName : string ) : String; virtual;
        function GetServiceMethodParamType ( const aClassName , aMethodName , aParamName : String ; aParamType : TJSONtype ) : String; virtual;
        function GetServiceMethodParamDefault ( const aClassName , aMethodName , aParamName : string ; aParamType : TJSONType ) : String; virtual;
        // Convert JSON to API structures
        function GetServiceMethodResultHandler ( const aClassName , aMethodName : string ; aResultType : TJSONType ) : String; virtual;
        Procedure FillAPIServices ( aAPI : TAPIServices ); virtual;
        procedure FillAPIMethod ( aSvc : TAPIService ; aMeth : TAPIServiceMethod ; aJSParams : TJSONArray ); virtual;
        procedure FillAPIMethodParam ( aSvc : TAPIService ; aMeth : TAPIServiceMethod ; aParam : TAPIMethodParam ; aJSON : TJSONObject ); virtual;
        procedure FillAPIService ( aSvc : TAPIService ; aJSService : TJSONArray ); virtual;
        public
        Constructor Create ( aOwner : TComponent ); override;
        Procedure Execute
        Property API : TJSONObject Read FAPI Write SetAPI
        Property Options : TClientCodeOptions Read FOptions Write FOptions
        Property ServiceParentClass : String Read FServiceParentClass Write FServiceParentClass

implementation

{ TAPIMethodParams }

function TAPIMethodParams . GetParam ( aIndex : Integer ) : TAPIMethodParam:
    Result := TAPIMethodParam ( Items [ aIndex ] )

constructor TAPIMethodParams . Create:
    Inherited Create ( TAPIMethodParam )

function TAPIMethodParams . AddParam : TAPIMethodParam:
    Result := TAPIMethodParam ( Add )

{ TAPIMethodParam }

procedure TAPIMethodParam . Assign ( Source : TPersistent ):

    var
        P : TAPIMethodParam absolute Source

    if Source is TAPIMethodParam then:
        FName := P . FName
        FPasName := P . FPasName
        FPasType := P . FPasType
        FRequired := P . FRequired
        FDefaultValue := P . FDefaultValue
        FJSType := P . FJSType
    else:
        inherited Assign ( Source )

{ TAPIServiceMethod }

procedure TAPIServiceMethod . SetParams ( AValue : TAPIMethodParams ):
    if FParams = AValue then:
        Exit
    FParams . Assign ( AValue )

function TAPIServiceMethod . GetPasReturnType : String:
    Result := FPasReturnType
    if Result = '' then:
        Case ReturnType of:
            jtNull , jtUnknown:
                Result := 'JSValue'
            jtNumber:
                Result := 'Double'
            jtString:
                Result := 'String'
            jtBoolean:
                Result := 'Boolean'
            jtArray:
                Result := 'TJSArray'
            jtObject:
                Result := 'TJSObject'

constructor TAPIServiceMethod . Create ( aCollection : TCollection ):
    inherited Create ( aCollection )
    FParams := TAPIMethodParams . Create

destructor TAPIServiceMethod . Destroy:
    FreeAndNil ( FParams )
    Inherited

procedure TAPIServiceMethod . Assign ( Source : TPersistent ):

    var
        M : TAPIServiceMethod absolute Source

    if Source is TAPIServiceMethod then:
        FName := M . FName
        FPasName := M . FPasName
        FReturnType := M . FReturnType
        FPasReturnType := M . FPasReturnType
        FParams . Assign ( M . Params )
    else:
        inherited Assign ( Source )

{ TAPIServiceMethods }

function TAPIServiceMethods . GetMethod ( aIndex : Integer ) : TAPIServiceMethod:
    Result := TAPIServiceMethod ( Items [ aIndex ] )

constructor TAPIServiceMethods . Create:
    Inherited Create ( TAPIServiceMethod )

function TAPIServiceMethods . AddMethod : TAPIserviceMethod:
    Result := Add as TAPIserviceMethod

{ TAPIService }

procedure TAPIService . SetMethods ( AValue : TAPIServiceMethods ):
    if FMethods = AValue then:
        Exit
    FMethods . Assign ( AValue )

constructor TAPIService . Create ( aCollection : TCollection ):
    inherited Create ( aCollection )
    FMethods := TAPIServiceMethods . Create

destructor TAPIService . Destroy:
    FreeAndNil ( FMethods )
    Inherited

procedure TAPIService . Assign ( aSource : TPersistent ):

    var
        svc : TAPIService absolute aSource

    if aSource is TAPIService then:
        FName := svc . FName
        FPasName := svc . FPasName
        FMethods . Assign ( svc . Methods )
    else:
        inherited Assign ( aSource )

{ TAPIServices }

function TAPIServices . GetAPIService ( aIndex : Integer ) : TAPIService:
    Result := TAPIService ( Items [ aIndex ] )

constructor TAPIServices . Create:
    Inherited Create ( TAPIService )

function TAPIServices . AddService : TAPIservice:
    Result := Add as TAPIservice

{ TAPIClientCodeGen }

procedure TAPIClientCodeGen . SetAPI ( AValue : TJSONObject ):
    if FAPI = AValue then:
        Exit
    FAPI . Free
    FAPI := AValue

procedure TAPIClientCodeGen . GenerateServiceClassDeclarations ( aServices : TAPIServices ):

    var
        I : Integer

    For I := 0 to aServices . Count - 1 do:
        GenerateServiceDeclaration ( aServices [ i ] )

procedure TAPIClientCodeGen . GenerateServiceClassImplementations ( aServices : TAPIServices ):

    var
        I : Integer

    For I := 0 to aServices . Count - 1 do:
        GenerateServiceImplementation ( aServices [ i ] )

procedure TAPIClientCodeGen . Execute:

    var
        Services : TAPIServices
    CreateUnitClause
    CreateHeader
    AddLn ( 'Type' )
    Indent
    Services := TAPIServices . Create
    try:
        FillAPIServices ( Services )
        GenerateServiceClassDeclarations ( Services )
        Addln ( '' )
        Addln ( 'implementation' )
        Addln ( '' )
        GenerateServiceClassImplementations ( Services )
        Addln ( '' )
        Addln ( 'end.' )

    finally:
        Services . Free
        Undent

function TAPIClientCodeGen . GetServiceClassName ( const aName : string ) : String:

    Result := 'T' + EscapeKeyWord ( aName ) + 'Service'

function TAPIClientCodeGen . GetServiceMethodName ( const aClassName , aMethodName : string ) : String:

    if aClassName = '' then:
    Result := EscapeKeyWord ( aMethodName )

function TAPIClientCodeGen . GetServiceMethodParamName ( const aClassName , aMethodName , aParamName : string ) : String:

    if aClassName = '' then:
    if aMethodName = '' then:
    Result := EscapeKeyWord ( aParamName )

function TAPIClientCodeGen . GetServiceMethodParamType ( const aClassName , aMethodName , aParamName : String ; aParamType : TJSONtype ) : String:

    if aClassName = '' then:
    if aMethodName = '' then:
    if aParamName = '' then:
    case aParamtype of:
        jtString:
            Result := 'String'
        jtBoolean:
            Result := 'Boolean'
        jtNumber:
            if ccoPreferNativeInt in Options then:
                Result := 'NativeInt'
            else:
                Result := 'Double'
        jtArray:
            Result := 'TJSArray'
        jtObject:
            Result := 'TJSObject'
        else:
            Result := 'JSValue'

function TAPIClientCodeGen . GetServiceMethodParamDefault ( const aClassName , aMethodName , aParamName : string ; aParamType : TJSONType ) : String:

    if aClassName = '' then:
    if aMethodName = '' then:
    if aParamName = '' then:
    case aParamtype of:
        jtString:
            Result := ''''''
        jtBoolean:
            Result := 'False'
        jtNumber:
            if ccoPreferNativeInt in Options then:
                Result := '0'
            else:
                Result := '0.0'
        jtArray:
            Result := 'Nil'
        jtObject:
            Result := 'Nil'
        else:
            Result := 'Nil'

function TAPIClientCodeGen . GetServiceMethodResultHandler ( const aClassName , aMethodName : string ; aResultType : TJSONType ) : String:

    {
  TEmptyResultHandler = reference to procedure;
  TBooleanResultHandler = reference to procedure (aResult : Boolean);
  TNativeIntResultHandler = reference to procedure (aResult : NativeInt);
  TDoubleResultHandler = reference to procedure (aResult : Double);
  TStringResultHandler = reference to procedure (aResult : String);
  TArrayResultHandler = reference to procedure (aResult : TJSArray);
  TObjectResultHandler = reference to procedure (aResult : TJSObject);
  TJSValueResultHandler = reference to procedure (aResult : JSValue);

  }
    if aClassName = '' then:
    if aMethodName = '' then:
    if ccoForceJSValueResult in options then:
        Result := 'TJSValueResultHandler'
    else:
        case aResultType of:
            jtString:
                Result := 'TStringResultHandler'
            jtBoolean:
                Result := 'TBooleanResultHandler'
            jtNumber:
                if ccoPreferNativeInt in Options then:
                    Result := 'TNativeIntResultHandler'
                else:
                    Result := 'TDoubleResultHandler'
            jtArray:
                Result := 'TArrayResultHandler'
            jtObject:
                Result := 'TObjectResultHandler'
            jtNull:
                Result := 'TEmptyResultHandler'
            jtUnknown:
                Result := 'TJSValueResultHandler'
            else:
                Result := 'TEmptyResultHandler'

procedure TAPIClientCodeGen . FillAPIServices ( aAPI : TAPIServices ):

    var
        Actions : TJSONObject
        I : Integer
        AService : TJSONArray
        svc : TAPIService

    Actions := API . Get ( 'actions' , TJSONObject ( Nil ) )
    If Not Assigned ( Actions ) then:
        exit
    For I := 0 to Actions . Count - 1 do:
        svc := aAPI . AddService
        svc . Name := Actions . Names [ i ]
        svc . PasName := GetServiceClassName ( svc . Name )
        aService := Actions . Arrays [ svc . Name ]
        FillAPIService ( svc , aService )

function TAPIClientCodeGen . StringToJSType ( S : String ) : TJSONtype:

    S := LowerCase ( S )
    Case S of:
        'jtunknown':
            Result := jtUnknown
        'jtnumber':
            Result := jtNumber
        'jtstring':
            Result := jtString
        'jtboolean':
            Result := jtBoolean
        'jtnull':
            Result := jtNull
        'jtarray':
            Result := jtArray
        'jtobject':
            Result := jtObject
        else:
            Result := jtUnknown

procedure TAPIClientCodeGen . FillAPIService ( aSvc : TAPIService ; aJSService : TJSONArray ):

    var
        I : Integer
        aJSON : TJSONObject
        aMeth : TAPIServiceMethod
        aParams : TJSONArray

    For I := 0 to aJSService . Count - 1 do:
        aJSON := aJSService . Objects [ i ]
        aMeth := aSvc . Methods . AddMethod
        aMeth . Name := aJSON . Get ( 'name' , '' )
        aMeth . PasName := GetServiceMethodName ( aSvc . Name , aMeth . Name )
        aMeth . ReturnType := StringToJSType ( aJSON . Get ( 'resulttype' , '' ) )
        if ( aMeth . ReturnType = jtNumber ) and ( ccoPreferNativeInt in Options ) then:
            aMeth . PasReturnType := 'NativeInt'
        aParams := aJSON . Get ( 'paramdefs' , TJSONarray ( Nil ) )
        if ( aJSON . Get ( 'len' , 0 ) > 0 ) and Assigned ( aParams ) then:
            FillAPIMethod ( aSvc , aMeth , aParams )

constructor TAPIClientCodeGen . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    FServiceParentClass := 'TRPCCustomService'

procedure TAPIClientCodeGen . FillAPIMethodParam ( aSvc : TAPIService ; aMeth : TAPIServiceMethod ; aParam : TAPIMethodParam ; aJSON : TJSONObject ):

    aParam . Name := aJSON . get ( 'name' , '' )
    aParam . PasName := GetServiceMethodParamName ( aSvc . Name , aMeth . Name , aParam . Name )
    aParam . JSType := StringToJSType ( aJSON . Get ( 'type' , '' ) )
    aParam . PasType := GetServiceMethodParamType ( aSvc . Name , aMeth . Name , aParam . Name , aParam . JSType )
    aParam . Required := aJSON . Get ( 'required' , true )
    aParam . DefaultValue := GetServiceMethodParamDefault ( aSVC . Name , aMeth . Name , aParam . Name , aParam . JSType )

procedure TAPIClientCodeGen . FillAPIMethod ( aSvc : TAPIService ; aMeth : TAPIServiceMethod ; aJSParams : TJSONArray ):

    var
        I : Integer
        aJSON : TJSONObject
        aParam : TAPIMethodParam

    For I := 0 to aJSParams . Count - 1 do:
        aJSON := aJSParams . Objects [ i ]
        aParam := aMeth . Params . AddParam
        FillAPIMethodParam ( aSvc , aMeth , aParam , aJSON )

procedure TAPIClientCodeGen . GenerateServiceMethodDeclaration ( aSvc : TAPIService ; aMeth : TAPIServiceMethod ):

    var
        I : Integer
        ResType , ParamLine : String
        aParam : TAPIMethodParam

    resType := GetServiceMethodResultHandler ( aSvc . Name , aMeth . Name , aMeth . ReturnType )
    ParamLine := ''
    For I := 0 to aMeth . Params . Count - 1 do:
        aParam := aMeth . Params [ i ]
        if ParamLine <> '' then:
            ParamLine := ParamLine + '; '
        ParamLine := ParamLine + aParam . PasName + ' : ' + aParam . PasType
        if ( not aParam . Required ) and ( aParam . DefaultValue <> '' ) then:
            ParamLine := ParamLine + ' = ' + aParam . DefaultValue
    if ParamLine <> '' then:
        ParamLine := ParamLine + '; '
    ParamLine := ParamLine + 'aOnSuccess : ' + ResType + ' = Nil; aOnFailure : TRPCFailureCallBack = Nil'
    AddLn ( 'Function %s (%s) : NativeInt;' , [ aMeth . PasName , ParamLine ] )
    //  For I:=0 to

procedure TAPIClientCodeGen . GenerateServiceMethodImplementation ( aSvc : TAPIService ; aMeth : TAPIServiceMethod ):

    var
        I : Integer
        ResType , ParamLine : String
        aParam : TAPIMethodParam

    resType := GetServiceMethodResultHandler ( aSvc . Name , aMeth . Name , aMeth . ReturnType )
    ParamLine := ''
    For I := 0 to aMeth . Params . Count - 1 do:
        aParam := aMeth . Params [ i ]
        if ParamLine <> '' then:
            ParamLine := ParamLine + '; '
        ParamLine := ParamLine + aParam . PasName + ' : ' + aParam . PasType
        if ( not aParam . Required ) and ( aParam . DefaultValue <> '' ) then:
            ParamLine := ParamLine + ' = ' + aParam . DefaultValue
    if ParamLine <> '' then:
        ParamLine := ParamLine + '; '
    ParamLine := ParamLine + 'aOnSuccess : ' + ResType + ' = Nil; aOnFailure : TRPCFailureCallBack = Nil'
    AddLn ( 'Function %s.%s (%s) : NativeInt;' , [ aSvc . PasName , aMeth . PasName , ParamLine ] )
    AddLn ( '' )
    Indent
    Addln ( 'Procedure DoSuccess(Sender : TObject; const aResult : JSValue);' )
    AddLn ( '' )
    Addln ( 'begin' )
    indent
    Addln ( 'If Assigned(aOnSuccess) then' )
    Indent
    if ( ccoForceJSValueResult in options ) then:
        Addln ( 'aOnSuccess(aResult)' )
    else:
        if ( aMeth . PasReturnType = '' ) then:
            Addln ( '// Return type is unknown, this will likely result in a compiler error. Set return type in API definition' )
        Addln ( 'aOnSuccess(%s(aResult))' , [ aMeth . PasReturnType ] )
    undent
    undent
    Addln ( 'end;' )
    Undent
    AddLn ( '' )
    Addln ( 'Var' )
    Indent
    Addln ( '_Params : JSValue;' )
    Undent
    AddLn ( '' )
    Addln ( 'begin' )
    Indent
    Addln ( 'StartParams;' )
    For I := 0 to aMeth . Params . Count - 1 do:
        aParam := aMeth . Params [ i ]
        AddLn ( 'AddParam(''%s'',%s);' , [ aParam . Name , aParam . PasName ] )
    Addln ( '_Params:=EndParams;' )
    AddLn ( 'Result:=ExecuteRequest(RPCClassName,''%s'',_Params,@DoSuccess,aOnFailure);' , [ aMeth . Name ] )
    Undent
    Addln ( 'end;' )
    AddLn ( '' )
    AddLn ( '' )

procedure TAPIClientCodeGen . GenerateServiceDeclaration ( aService : TAPIService ):

    var
        I : integer

    ClassHeader ( aService . PasName )
    AddLn ( '%s = Class(TRPCCustomService)' , [ aService . PasName ] )
    Addln ( 'Protected' )
    Indent
    AddLn ( 'Function RPCClassName : string; override;' )
    Undent
    Addln ( 'Public' )
    Indent
    For I := 0 to aService . Methods . Count - 1 do:
        GenerateServiceMethodDeclaration ( aService , aService . Methods [ i ] )
    Undent
    Addln ( 'end;' )

procedure TAPIClientCodeGen . GenerateRPCClassNameImplementation ( aService : TAPIService ):

    Addln ( 'Function %s.RPCClassName : string;' , [ aService . PasName ] )
    Addln ( '' )
    AddLn ( 'begin' )
    indent
    AddLn ( 'Result:=''%s'';' , [ aService . Name ] )
    undent
    Addln ( 'end;' )
    Addln ( '' )
    Addln ( '' )

procedure TAPIClientCodeGen . GenerateServiceImplementation ( aService : TAPIService ):

    var
        I : integer

    ClassHeader ( aService . PasName )
    Addln ( '' )
    GenerateRPCClassNameImplementation ( aService )
    For I := 0 to aService . Methods . Count - 1 do:
        GenerateServiceMethodImplementation ( aService , aService . Methods [ i ] )
    Addln ( '' )

function TAPIClientCodeGen . BaseUnits : String:

    Result := 'js, fprpcclient'

end.
