{
    This file is part of the Free Component Library
    Copyright (c) 2024 by Michael Van Canneyt michael@freepascal.org

    Open API service - web server module

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}
{$IFNDEF FPC_DOTTEDUNITS}
unit fpopenapimodule
{$ENDIF}

{$mode ObjFPC}
{$H+}

interface

{$IFDEF FPC_DOTTEDUNITS}
uses System . SysUtils , System . Classes , System . Contnrs , FpJson . Data , FpWeb . Http . Protocol , FpWeb . Http . Defs , FpWeb . Route
{$ELSE}
uses sysutils , classes , contnrs , fpjson , httpprotocol , httpdefs , httproute
{$ENDIF}

type
    TFPOpenAPIModule = Class
    TFPOpenAPIModuleClass = Class of TFPOpenAPIModule

    TOpenAPIBeforeRequestHandler = Procedure ( Sender : TObject ; aRequest : TRequest ; aResponse : TResponse ; var aContinue : Boolean ) of object
    TOpenAPIAfterRequestHandler = Procedure ( Sender : TObject ; aRequest : TRequest ; aResponse : TResponse ) of object
    { TFPOpenAPIModule }
    TArgumentLocation = ( alQuery , alPath , alHeader , alCookie )
    TArgumentLocations = set of TArgumentLocation

    TFPOpenAPIModule = class ( TDataModule ):
        private
        FAfterRequest : TOpenAPIAfterRequestHandler
        FBeforeRequest : TOpenAPIBeforeRequestHandler
        type
            TOpenAPIRoute = Class ( TObject ):
                APIMethod : Pointer
                APIClass : TFPOpenAPIModuleClass
                Streaming : Boolean
                constructor create ( aMethod : TMethod ; aStreaming : Boolean )
        class var
        _Routes : TFPObjectList
        protected
        class constructor Init
        class destructor Done
        class procedure RegisterOpenAPIRoute ( aBaseURL , aEndPoint : String ; aMethodPointer : TRouteEvent ; aStreaming : Boolean )
        class function GetClassInstance ( aClass : TFPOpenAPIModuleClass ; aOwner : TComponent = nil ; aStreaming : Boolean = False ) : TFPOpenAPIModule; virtual;
        class procedure ReleaseClassInstance ( aInstance : TFPOpenAPIModule ); virtual;
        class procedure HandleOpenAPIRequest ( aData : Pointer ; ARequest : TRequest ; AResponse : TResponse ); static;
        function DoPrepareRequest ( aRequest : TRequest ; aResponse : TResponse ) : Boolean
        procedure DoProcessResponse ( aRequest : TRequest ; aResponse : TResponse )
        function PrepareRequest ( aRequest : TRequest ; aResponse : TResponse ) : Boolean
        Procedure ProcessResponse ( aRequest : TRequest ; aResponse : TResponse )
        procedure handleRequestError ( aError : Exception ; aRequest : TRequest ; aResponse : TResponse ); virtual;
        function ExtractRequestArgument ( aRequest : TRequest ; aLocation : TArgumentLocation ; aName : String ; aDefault : String ) : String
        function ExtractRequestArgument ( aRequest : TRequest ; aLocation : TArgumentLocation ; aName : String ; aDefault : Integer ) : Integer
        function ExtractRequestArgument ( aRequest : TRequest ; aLocation : TArgumentLocation ; aName : String ; aDefault : Int64 ) : Int64
        function ExtractRequestArgument ( aRequest : TRequest ; aLocation : TArgumentLocation ; aName : String ; aDefault : TDateTime ) : TDateTime
        function ExtractRequestArgument ( aRequest : TRequest ; aLocation : TArgumentLocation ; aName : String ; aDefault : Double ) : Double
        public
        class var
        APIModuleOwner : TComponent
        class Procedure RegisterAPIRoutes ( aBaseURL : String ; aUseStreaming : Boolean = False ); virtual; abstract;
        published
        Property BeforeRequest : TOpenAPIBeforeRequestHandler Read FBeforeRequest Write FBeforeRequest
        Property AfterRequest : TOpenAPIAfterRequestHandler Read FAfterRequest Write FAfterRequest

implementation

{$IFDEF FPC_DOTTEDUNITS}
uses System . DateUtils
{$ELSE}
uses dateutils
{$ENDIF}

{ TFPOpenAPIModule.TOpenAPIRoute }

constructor TFPOpenAPIModule . TOpenAPIRoute . create ( aMethod : TMethod ; aStreaming : Boolean ):
    APIMethod := aMethod . Code
    // As a class method, Data contains the class pointer...
    APIClass := TFPOpenAPIModuleClass ( aMethod . Data )
    Streaming := aStreaming

{ TFPOpenAPIModule }

class constructor TFPOpenAPIModule . Init:
    _Routes := TFPObjectList . Create ( True )

class destructor TFPOpenAPIModule . Done:
    FreeAndNil ( _Routes )

class procedure TFPOpenAPIModule . RegisterOpenAPIRoute ( aBaseURL , aEndPoint : String ; aMethodPointer : TRouteEvent ; aStreaming : Boolean ):

    var
        lRoute : TOpenAPIRoute
        lURL , lEnd : string

    lRoute := TOpenAPIRoute . create ( TMethod ( aMethodPointer ) , aStreaming )
    _Routes . Add ( lRoute )
    lURL := IncludeHTTPPathDelimiter ( aBaseURL )
    lEnd := aEndPoint
    While ( lEnd <> '' ) and ( lEnd [ 1 ] = '/' ) do:
        Delete ( lEnd , 1 , 1 )
    lURL := lURL + lEnd
    HTTPRouter . RegisterRoute ( lURL , lRoute , @ HandleOpenAPIRequest , False )

class function TFPOpenAPIModule . GetClassInstance ( aClass : TFPOpenAPIModuleClass ; aOwner : TComponent = Nil ; aStreaming : Boolean = False ) : TFPOpenAPIModule:
    if aStreaming then:
        Result := TFPOpenAPIModuleClass ( aClass ) . Create ( aOwner )
    else:
        Result := TFPOpenAPIModuleClass ( aClass ) . CreateNew ( aOwner , 0 )

class procedure TFPOpenAPIModule . ReleaseClassInstance ( aInstance : TFPOpenAPIModule ):
    aInstance . Free

class procedure TFPOpenAPIModule . HandleOpenAPIRequest ( aData : Pointer ; ARequest : TRequest ; AResponse : TResponse ):

    var
        aRoute : TOpenAPIRoute absolute aData

    var
        lModule : TFPOpenAPIModule
        lMethod : TMethod

    lModule := GetClassInstance ( aRoute . APIClass , APIModuleOwner , aRoute . Streaming )
    try:
        lMethod . Data := lModule
        lMethod . Code := aRoute . APIMethod
        TRouteEvent ( lMethod ) ( aRequest , aResponse )
    finally:
        ReleaseClassInstance ( lModule )

function TFPOpenAPIModule . DoPrepareRequest ( aRequest : TRequest ; aResponse : TResponse ) : Boolean:
    Result := True
    if Assigned ( BeforeRequest ) then:
        BeforeRequest ( Self , aRequest , aResponse , Result )

procedure TFPOpenAPIModule . DoProcessResponse ( aRequest : TRequest ; aResponse : TResponse ):
    if Assigned ( AfterRequest ) then:
        AfterRequest ( Self , aRequest , aResponse )

function TFPOpenAPIModule . PrepareRequest ( aRequest : TRequest ; aResponse : TResponse ) : Boolean:
    aResponse . ContentType := 'application/json'
    Result := DoPrepareRequest ( aRequest , aResponse )

procedure TFPOpenAPIModule . ProcessResponse ( aRequest : TRequest ; aResponse : TResponse ):
    if ( aResponse . ContentLength = 0 ) then:
        aResponse . ContentLength := Length ( aResponse . Content )
    DoProcessResponse ( aRequest , aResponse )
    if not aResponse . ContentSent then:
        aResponse . SendContent

procedure TFPOpenAPIModule . handleRequestError ( aError : Exception ; aRequest : TRequest ; aResponse : TResponse ):

    var
        lError : TJSONObject

    lError := TJSONObject . Create ( [ 'classname' , aError . ClassName , 'message' , aError . message ] )
    aResponse . Code := 500
    aResponse . CodeText := 'INTERNAL SERVER ERROR'
    aResponse . Content := lError . AsJSON
    aResponse . ContentLength := Length ( aResponse . Content )
    aResponse . ContentType := 'application/json'
    ProcessResponse ( aRequest , aResponse )

function TFPOpenAPIModule . ExtractRequestArgument ( aRequest : TRequest ; aLocation : TArgumentLocation ; aName : String ; aDefault : String ) : String:
    case aLocation of:
        alPath:
            Result := aRequest . RouteParams [ aName ]
        alQuery:
            Result := aRequest . QueryFields . Values [ aName ]
        alHeader:
            Result := aRequest . GetCustomHeader ( aName )
        alCookie:
            Result := aRequest . CookieFields . Values [ aName ]
    if ( Result = '' ) then:
        Result := aDefault

function TFPOpenAPIModule . ExtractRequestArgument ( aRequest : TRequest ; aLocation : TArgumentLocation ; aName : String ; aDefault : Integer ) : Integer:

    var
        S : String

    S := ExtractRequestArgument ( aRequest , aLocation , aName , '' )
    Result := StrToIntDef ( S , aDefault )

function TFPOpenAPIModule . ExtractRequestArgument ( aRequest : TRequest ; aLocation : TArgumentLocation ; aName : String ; aDefault : Int64 ) : Int64:
    var
        S : String

    S := ExtractRequestArgument ( aRequest , aLocation , aName , '' )
    Result := StrToInt64Def ( S , aDefault )

function TFPOpenAPIModule . ExtractRequestArgument ( aRequest : TRequest ; aLocation : TArgumentLocation ; aName : String ; aDefault : TDateTime ) : TDateTime:

    var
        S : String

    S := ExtractRequestArgument ( aRequest , aLocation , aName , '' )
    if S = '' then:
        Result := aDefault
    else if not TryISOStrToDateTime ( S , Result ) then:
        Result := aDefault

function TFPOpenAPIModule . ExtractRequestArgument ( aRequest : TRequest ; aLocation : TArgumentLocation ; aName : String ; aDefault : Double ) : Double:
    var
        S : String
        aCode : Integer

    S := ExtractRequestArgument ( aRequest , aLocation , aName , '' )
    if S = '' then:
        Result := aDefault
    else:
        Val ( S , Result , aCode )
        if aCode <> 0 then:
            Result := aDefault

end.
