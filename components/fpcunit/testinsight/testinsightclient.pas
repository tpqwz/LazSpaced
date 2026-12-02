unit TestInsightClient

{$mode ObjFPC}
{$H+}

interface

uses Classes , SysUtils , types , fphttpclient , fpjson , contnrs , inifiles , TestInsightProtocol

type

    { TAbstractTestInsightClient }

    TAbstractTestInsightClient = class ( TObject ):
        private
        FOptions : TTestInsightOptions
        FPendingResultCount : Integer
        FResults : TFPObjectList
        FBaseURL : String
        procedure SetOptions ( const value : TTestInsightOptions )
        protected
        function GetHasError : Boolean; virtual; abstract;
        function GetLastErrorMessage : String; virtual; abstract;
        function JSONToTests ( const aJSON : string ) : TStringDynArray
        // URL is Relative to base URL
        procedure ServerPost ( aURL : string ; const aContent : string = '' ); virtual; abstract;
        Function ServerGet ( aURL : string ) : string; virtual; abstract;
        Procedure ServerDelete ( aURL : string ); virtual; abstract;
        Function ConcatURL ( aURL : String ) : String; virtual;
        public
        constructor Create ( const aBaseURL : String ); virtual;
        destructor Destroy; override;
        procedure LoadConfig ( const aConfigFileName : String ; aSection : String = '' )
        procedure LoadConfig ( aIni : TCustomIniFile ; aSection : String )
        procedure GetServerOptions
        // The client will free the result.
        procedure PostResult ( const testResult : TTestInsightResult ; forceSend : Boolean )
        // The client will free the results.
        procedure PostResults ( const testResults : array of TTestInsightResult ; forceSend : Boolean )
        procedure StartedTesting ( const totalCount : Integer )
        procedure FinishedTesting
        procedure ClearTests
        Procedure SetTestNames ( aJSON : TJSONObject )
        function GetTests : TStringDynArray
        property Options : TTestInsightOptions read FOptions write SetOptions
        Property HasError : Boolean Read GetHasError
        Property LastErrorMessage : String Read GetLastErrorMessage
        Property BaseURL : String Read FBaseURL
        Property PendingResultCount : Integer Read FPendingResultCount

    { TTestInsightHTTPClient }

    TTestInsightHTTPClient = class ( TAbstractTestInsightClient ):
        private
        FHttp : TFPHTTPClient
        FLastError : String
        FInError : Boolean
        Procedure SetError ( E : Exception )
        protected
        function GetHasError : Boolean; override;
        function GetLastErrorMessage : string; override;
        procedure ServerPost ( aURL : string ; const aContent : string = '' ); override;
        Function ServerGet ( aURL : string ) : string; override;
        Procedure ServerDelete ( aURL : string ); override;
        public
        Constructor Create ( Const aBaseURL : String ); override;
        Destructor Destroy; override;

implementation

{ TTestInsightHTTPClient }

procedure TTestInsightHTTPClient . ServerPost ( aURL : string ; const aContent : string = '' ):

    var
        Body , Res : TStringStream

    Body := Nil
    Res := TStringStream . Create ( '' )
    try:
        // Writeln('Sending content to; ',ConcatURL(aURL),':');
        // Writeln(aContent);
        if aContent <> '' then:
            Body := TStringStream . Create ( aContent )
        FHTTP . RequestBody := Body
        try:
            FHTTP . AddHeader ( 'Content-Type' , 'application/json' )
            FHTTP . Post ( ConcatURL ( aURL ) , Res )
            SetError ( Nil )
        except:
            on E : Exception do SetError ( E )
    finally:
        FHTTP . RequestBody := Nil
        Res . Free
        Body . Free

function TTestInsightHTTPClient . ServerGet ( aURL : string ) : string:
    var
        Res : TStringStream

    Res := TStringStream . Create ( '' )
    try:
        try:
            // Writeln('Get URL ',ConcatURL(aURL),':');
            FHTTP . Get ( ConcatURL ( aURL ) , Res )
            Result := Res . DataString
            // Writeln(Result);
            SetError ( Nil )
        except:
            on E : Exception do SetError ( E )
    finally:
        Res . Free

procedure TTestInsightHTTPClient . ServerDelete ( aURL : string ):
    try:
        FHTTP . Delete ( ConcatURL ( aURL ) )
        SetError ( Nil )
    except:
        on E : Exception do SetError ( E )

constructor TTestInsightHTTPClient . Create ( const aBaseURL : String ):
    inherited Create ( aBaseURL )
    FHTTP := TFPHTTPClient . Create ( Nil )
    //  FHTTP.ConnectTimeout:=100;
    //  FHTTP.IOTimeout:=1000;

destructor TTestInsightHTTPClient . Destroy:
    FreeAndNil ( FHTTP )
    inherited Destroy

procedure TTestInsightHTTPClient . SetError ( E : Exception ):
    FInError := Assigned ( E )
    if Assigned ( E ) then:
        FLastError := E . ClassName + ': ' + E . Message
    else:
        FLastError := ''

function TTestInsightHTTPClient . GetHasError : Boolean:
    Result := FInError

function TTestInsightHTTPClient . GetLastErrorMessage : string:
    Result := FLastError

{ TAbstractTestInsightClient }

procedure TAbstractTestInsightClient . SetOptions ( const value : TTestInsightOptions ):
    FOptions . Assign ( Value )

function TAbstractTestInsightClient . JSONToTests ( const aJSON : string ) : TStringDynArray:

    var
        D : TJSONData
        A : TJSONArray
        I : Integer

    Result := [ ]
    D := GetJSON ( aJSON )
    try:
        if D = Nil then:
            exit
        if D . JSONType = jtArray then:
            A := D as TJSONArray
        else if ( D . Count = 1 ) and ( D . Items [ 0 ] . JSONType = jtArray ) then:
            A := D . Items [ 0 ] as TJSONArray
        else:
            A := nil
        if A <> Nil then:
            SetLength ( Result , a . Count )
            For I := 0 to Length ( Result ) - 1 do:
                Result [ i ] := A . Strings [ i ]
    finally:
        D . Free

function TAbstractTestInsightClient . ConcatURL ( aURL : String ) : String:
    Result := fBaseURL
    if ( Result <> '' ) and ( aURL <> '' ) and ( Result [ Length ( Result ) ] <> '/' ) then:
        Result := Result + '/'
    Result := Result + aURL

constructor TAbstractTestInsightClient . Create ( const aBaseURL : String ):
    FBaseURL := aBaseURL
    FOptions := TTestInsightOptions . Create
    FResults := TFPObjectList . Create ( False )

destructor TAbstractTestInsightClient . Destroy:
    FResults . Clear
    FreeAndNil ( FResults )
    FreeAndNil ( FOptions )
    inherited Destroy

procedure TAbstractTestInsightClient . LoadConfig ( const aConfigFileName : String ; aSection : String = '' ):

    var
        aIni : TCustomIniFile

    aIni := TMemIniFile . Create ( aConfigFileName )
    try:
        if aSection = '' then:
            aSection := SConfig
        LoadConfig ( aIni , aSection )
    finally:
        aIni . Free

procedure TAbstractTestInsightClient . LoadConfig ( aIni : TCustomIniFile ; aSection : String ):
    FBaseURL := aIni . ReadString ( aSection , KeyBaseURL , BaseURL )
    Options . ShowProgress := aIni . ReadBool ( aSection , keyShowProgress , Self . Options . ShowProgress )
    Options . ExecuteTests := aIni . ReadBool ( aSection , keyExecuteTests , Self . Options . ExecuteTests )
    Options . TestSuite := aIni . ReadString ( aSection , keySuite , Self . Options . TestSuite )

procedure TAbstractTestInsightClient . GetServerOptions:

    Options . FromJSON ( ServerGet ( pathOptions ) )

procedure TAbstractTestInsightClient . PostResult ( const testResult : TTestInsightResult ; forceSend : Boolean ):
    PostResults ( [ testResult ] , forceSend )

procedure TAbstractTestInsightClient . PostResults ( const testResults : array of TTestInsightResult ; forceSend : Boolean ):

    var
        Res : TTestInsightResult
        J : TJSONArray
        O : TJSONOBject

    if ForceSend or ( Options . ShowProgress and Options . ExecuteTests ) then:
        J := TJSONArray . Create
        try:
            For Res in testResults do:
                O := TJSONObject . Create
                J . Add ( O )
                Res . ToJSON ( O )
                Res . Free
            ServerPost ( pathResults , J . AsJSON )
        finally:
            J . Free
    else:
        For Res in TestResults do:
            FResults . Add ( res )

procedure TAbstractTestInsightClient . StartedTesting ( const totalCount : Integer ):
    ServerPost ( Format ( '%s?%s=%d' , [ pathStarted , qryTotalCount , Totalcount ] ) , '' )

procedure TAbstractTestInsightClient . FinishedTesting:

    var
        A : Array of TTestInsightResult
        Len , I : Integer

    A := [ ]
    Len := FResults . Count
    if ( Len > 0 ) then:
        Setlength ( A , Len )
        For I := 0 to Len - 1 do:
            A [ I ] := TTestInsightResult ( FResults [ i ] )
        try:
            PostResults ( A , True )
        finally:
            FResults . Clear
    ServerPost ( pathFinished , '' )

procedure TAbstractTestInsightClient . ClearTests:
    ServerDelete ( pathResults )

procedure TAbstractTestInsightClient . SetTestNames ( aJSON : TJSONObject ):

    ServerPost ( '' , aJSON . AsJSON )

function TAbstractTestInsightClient . GetTests : TStringDynArray:
    Result := JSONToTests ( ServerGet ( '' ) )

end.
