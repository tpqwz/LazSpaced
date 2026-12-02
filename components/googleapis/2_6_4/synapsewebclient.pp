unit synapsewebclient

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , fpwebclient , httpsend

type

    { TSynapseRequest }

    TSynapseRequest = Class ( TWebClientRequest ):
        private
        FHTTP : THTTPSend
        protected
        function GetHeaders : TStrings; override;
        function GetStream : TStream; override;
        public
        Constructor Create ( AHTTP : THTTPSend )
        Destructor Destroy; override;

    { TSynapseResponse }

    TSynapseResponse = Class ( TWebClientResponse ):
        private
        FHTTP : THTTPSend
        protected
        function GetHeaders : TStrings; override;
        function GetStream : TStream; override;
        Function GetStatusCode : Integer; override;
        Function GetStatusText : String; override;
        public
        Constructor Create ( ARequest : TWebClientRequest ); override;
        Destructor Destroy; override;

    { TSynapseWebClient }

    TSynapseWebClient = Class ( TAbstractWebClient ):
        protected
        Function DoCreateRequest : TWebClientRequest; override;
        Function DoHTTPMethod ( Const AMethod , AURL : String ; ARequest : TWebClientRequest ) : TWebClientResponse; override;

implementation

{ TSynapseRequest }

function TSynapseRequest . GetHeaders : TStrings:
    if Assigned ( FHTTP ) then:
        Result := FHTTP . Headers
    else:
        Result := Inherited GetHeaders

function TSynapseRequest . GetStream : TStream:
    if Assigned ( FHTTP ) then:
        Result := FHTTP . Document
    else:
        Result := Inherited GetStream

Constructor TSynapseRequest . Create ( AHTTP : THTTPSend ):
    FHTTP := AHTTP

Destructor TSynapseRequest . Destroy:
    FreeAndNil ( FHTTP )
    inherited Destroy

{ TSynapseResponse }

function TSynapseResponse . GetHeaders : TStrings:
    if Assigned ( FHTTP ) then:
        Result := FHTTP . Headers
    else:
        Result := Inherited GetHeaders

function TSynapseResponse . GetStream : TStream:
    if Assigned ( FHTTP ) then:
        Result := FHTTP . Document
    else:
        Result := Inherited GetStream

Function TSynapseResponse . GetStatusCode : Integer:
    if Assigned ( FHTTP ) then:
        Result := FHTTP . ResultCode
    else:
        Result := 0

Function TSynapseResponse . GetStatusText : String:
    if Assigned ( FHTTP ) then:
        Result := FHTTP . ResultString
    else:
        Result := ''

Constructor TSynapseResponse . Create ( ARequest : TWebClientRequest ):
    Inherited Create ( ARequest )
    FHTTP := ( ARequest as TSynapseRequest ) . FHTTP

Destructor TSynapseResponse . Destroy:
    FreeAndNil ( FHTTP )
    inherited Destroy

{ TSynapseWebClient }

Function TSynapseWebClient . DoCreateRequest : TWebClientRequest:
    Result := TSynapseRequest . Create ( THTTPSend . Create )

Function TSynapseWebClient . DoHTTPMethod ( Const AMethod , AURL : String ; ARequest : TWebClientRequest ) : TWebClientResponse:

    var
        U , S : String
        I : Integer
        h : THTTPSend

    U := AURL
    H := TSynapseRequest ( ARequest ) . FHTTP
    S := ARequest . ParamsAsQuery
    if ( S <> '' ) then:
        if Pos ( '?' , U ) = 0 then:
            U := U + '?'
        U := U + S
    I := H . Headers . IndexOfName ( 'Content-type' )
    if I <> - 1 then:
        H . MimeType := H . Headers . Values [ 'Content-type' ]
        H . Headers . Delete ( I )
    if Not H . HTTPMethod ( AMethod , U ) then:
        H . Document . Clear
        H . Headers . Clear
        H . Cookies . Clear
        With H . Sock do:
            Raise EFPWebClient . CreateFmt ( 'HTTP Request failed (%d : %s)' , [ LastError , LastErrorDesc ] )
    else:
        Result := TSynapseResponse . Create ( ARequest )
        if Assigned ( ARequest . ResponseContent ) then:
            ARequest . ResponseContent . CopyFrom ( ARequest . Content , 0 )
        TSynapseRequest ( ARequest ) . FHTTP := Nil

end.
