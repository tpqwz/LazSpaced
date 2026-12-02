{
 ***************************************************************************
 *                                                                         *
 *   This source is free software; you can redistribute it and/or modify   *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 *   This code is distributed in the hope that it will be useful, but      *
 *   WITHOUT ANY WARRANTY; without even the implied warranty of            *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU     *
 *   General Public License for more details.                              *
 *                                                                         *
 *   A copy of the GNU General Public License is available on the World    *
 *   Wide Web at <http://www.gnu.org/copyleft/gpl.html>. You can also      *
 *   obtain it by writing to the Free Software Foundation,                 *
 *   Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.   *
 *                                                                         *
 ***************************************************************************

 Author: Balázs Székely
 Abstract:
   Implementation of the package downloader class.
}
unit opkman_downloader

{$mode objfpc}
{$H+}

interface

// IdeIntf
// OpkMan
uses Classes , SysUtils , fpjson , md5 , fphttpclient , opensslsockets , LazIDEIntf , opkman_common , opkman_serializablepackages , opkman_const , opkman_options

type
    TDownloadType = ( dtJSON , dtPackage , dtUpdate )
    TErrorType = ( etNone , etConfig , etTimeOut , etHTTPClient )
    TOnTimer = TNotifyEvent
    TOnJSONProgress = TNotifyEvent
    TOnJSONDownloadCompleted = procedure ( Sender : TObject ; AJSON : TJSONStringType ; AErrTyp : TErrorType ; const AErrMsg : String = '' ) of object
    TOnWriteStream = procedure ( Sender : TObject ; APos : Int64 ) of object
    TOnPackageDownloadProgress = procedure ( Sender : TObject ; AFrom , ATo : String ; ACnt , ATotCnt : Integer ; ACurPos , ACurSize , ATotPos , ATotSize : Int64 ; AElapsed , ARemaining , ASpeed : LongInt ) of object
    TOnPackageDownloadError = procedure ( Sender : TObject ; APackageName : String ; const AErrMsg : String = '' ) of object
    TOnPackageDownloadCompleted = TNotifyEvent
    TOnPackageUpdateProgress = procedure ( Sender : TObject ; AUPackageName , AUPackageURL : String ; ACnt , ATotCnt : Integer ; AUTyp : Integer ; AUErrMsg : String ) of object
    TOnPackageUpdateCompleted = procedure ( Sender : TObject ; AUSuccess : Boolean ) of object

    { TDownloadStream }

    TDownloadStream = class ( TStream ):
        private
        FOnWriteStream : TOnWriteStream
        FStream : TStream
        public
        constructor Create ( AStream : TStream )
        destructor Destroy; override;
        function Read ( var Buffer ; Count : LongInt ) : LongInt; override;
        function Write ( const Buffer ; Count : LongInt ) : LongInt; override;
        function Seek ( Offset : LongInt ; Origin : Word ) : LongInt; override;
        procedure DoProgress
        published
        property OnWriteStream : TOnWriteStream read FOnWriteStream write FOnWriteStream

    { TThreadDownload }

    TThreadDownload = class ( TThread ):
        private
        FHTTPClient : TFPHTTPClient
        FOnJSONComplete : TOnJSONDownloadCompleted
        FOnJSONProgress : TNotifyEvent
        FRemoteJSONFile : String
        FErrMsg : String
        FDownloadType : TDownloadType
        FErrTyp : TErrorType
        FMS : TMemoryStream
        FFrom : String
        FTo : String
        FCnt : Integer
        FTotCnt : Integer
        FCurPos : Int64
        FCurSize : Int64
        FTotPos : Int64
        FTotPosTmp : Int64
        FTotSize : Int64
        FRemaining : Integer
        FSpeed : Integer
        FStartTime : QWord
        FElapsed : QWord
        FTick : Qword
        FNeedToBreak : Boolean
        FDownloadTo : String
        FUPackageName : String
        FUPackageURL : String
        FUTyp : Integer
        FUErrMsg : String
        FUSuccess : Boolean
        FSilent : Boolean
        FOnPackageDownloadProgress : TOnPackageDownloadProgress
        FOnPackageDownloadError : TOnPackageDownloadError
        FOnPackageDownloadCompleted : TOnPackageDownloadCompleted
        FOnPackageUpdateProgress : TOnPackageUpdateProgress
        FOnPackageUpdateCompleted : TOnPackageUpdateCompleted
        function GetUpdateSize ( const AURL : String ; var AErrMsg : String ) : Int64
        procedure DoReceivedUpdateSize ( Sender : TObject ; const ContentLength , {%H-} CurrentPos : int64 )
        procedure DoOnJSONProgress
        procedure DoOnJSONDownloadCompleted
        procedure DoOnWriteStream ( Sender : TObject ; APos : Int64 )
        procedure DoOnPackageDownloadProgress
        procedure DoOnPackageDownloadError
        procedure DoOnPackageDownloadCompleted
        procedure DoOnPackageUpdateProgress
        procedure DoOnPackageUpdateCompleted
        protected
        procedure Execute; override;
        public
        constructor Create
        destructor Destroy; override;
        procedure DownloadJSON ( const ATimeOut : Integer = - 1 ; const ASilent : Boolean = False )
        procedure DownloadPackages ( const ADownloadTo : String )
        procedure UpdatePackages ( const ADownloadTo : String )
        published
        property OnJSONProgress : TNotifyEvent read FOnJSONProgress write FOnJSONProgress
        property OnJSONDownloadCompleted : TOnJSONDownloadCompleted read FOnJSONComplete write FOnJSONComplete
        property OnPackageDownloadCompleted : TOnPackageDownloadCompleted read FOnPackageDownloadCompleted write FOnPackageDownloadCompleted
        property OnPackageDownloadError : TOnPackageDownloadError read FOnPackageDownloadError write FOnPackageDownloadError
        property OnPackageDownloadProgress : TOnPackageDownloadProgress read FOnPackageDownloadProgress write FOnPackageDownloadProgress
        property OnPackageUpdateProgress : TOnPackageUpdateProgress read FOnPackageUpdateProgress write FOnPackageUpdateProgress
        property OnPackageUpdateCompleted : TOnPackageUpdateCompleted read FOnPackageUpdateCompleted write FOnPackageUpdateCompleted
        property NeedToBreak : Boolean read FNeedToBreak write FNeedToBreak

    { TPackageDownloader }

    TPackageDownloader = class:
        private
        FJSON : TJSONStringType
        FDownload : TThreadDownload
        FRemoteRepository : String
        FLastError : String
        FDownloadingJSON : Boolean
        FSilent : Boolean
        FOnJSONProgress : TNotifyEvent
        FOnJSONDownloadCompleted : TOnJSONDownloadCompleted
        FOnPackageDownloadProgress : TOnPackageDownloadProgress
        FOnPackageDownloadError : TOnPackageDownloadError
        FOnPackageDownloadCompleted : TOnPackageDownloadCompleted
        FOnPackageUpdateProgress : TOnPackageUpdateProgress
        FOnPackageUpdateCompleted : TOnPackageUpdateCompleted
        procedure DoOnJSONProgress ( Sender : TObject )
        procedure DoOnJSONDownloadCompleted ( Sender : TObject ; AJSON : TJSONStringType ; AErrTyp : TErrorType ; const AErrMsg : String = '' )
        procedure DoOnPackageDownloadProgress ( Sender : TObject ; AFrom , ATo : String ; ACnt , ATotCnt : Integer ; ACurPos , ACurSize , ATotPos , ATotSize : Int64 ; AElapsed , ARemaining , ASpeed : LongInt )
        procedure DoOnPackageDownloadError ( Sender : TObject ; APackageName : String ; const AErrMsg : String = '' )
        procedure DoOnPackageDownloadCompleted ( Sender : TObject )
        procedure DoOnPackageUpdateProgress ( Sender : TObject ; AUPackageName , AUPackageURL : String ; ACnt , ATotCnt : Integer ; AUTyp : Integer ; AUErrMsg : String )
        procedure DoOnPackageUpdateCompleted ( Sender : TObject ; AUSuccess : Boolean )
        procedure DoOnTerminate ( Sender : TObject )
        public
        constructor Create ( const ARemoteRepository : String )
        destructor Destroy; override;
        procedure DownloadJSON ( const ATimeOut : Integer = - 1 ; const ASilent : Boolean = False )
        procedure DownloadPackages ( const ADownloadTo : String )
        procedure UpdatePackages ( const ADownloadTo : String )
        procedure Cancel
        published
        property RemoteRepository : String read FRemoteRepository write FRemoteRepository
        property LastError : String read FLastError write FLastError
        property DownloadingJSON : Boolean read FDownloadingJSON
        property JSON : TJSONStringType read FJSON
        property OnJSONProgress : TNotifyEvent read FOnJSONProgress write FOnJSONProgress
        property OnJSONDownloadCompleted : TOnJSONDownloadCompleted read FOnJSONDownloadCompleted write FOnJSONDownloadCompleted
        property OnPackageDownloadProgress : TOnPackageDownloadProgress read FOnPackageDownloadProgress write FOnPackageDownloadProgress
        property OnPackageDownloadError : TOnPackageDownloadError read FOnPackageDownloadError write FOnPackageDownloadError
        property OnPackageDownloadCompleted : TOnPackageDownloadCompleted read FOnPackageDownloadCompleted write FOnPackageDownloadCompleted
        property OnPackageUpdateProgress : TOnPackageUpdateProgress read FOnPackageUpdateProgress write FOnPackageUpdateProgress
        property OnPackageUpdateCompleted : TOnPackageUpdateCompleted read FOnPackageUpdateCompleted write FOnPackageUpdateCompleted

var
    PackageDownloader : TPackageDownloader = nil

implementation

{ TDownloadStream }
constructor TDownloadStream . Create ( AStream : TStream ):
    inherited Create
    FStream := AStream
    FStream . Position := 0

destructor TDownloadStream . Destroy:
    FStream . Free
    inherited Destroy

function TDownloadStream . Read ( var Buffer ; Count : LongInt ) : LongInt:
    Result := FStream . Read ( Buffer , Count )

function TDownloadStream . Write ( const Buffer ; Count : LongInt ) : LongInt:
    Result := FStream . Write ( Buffer , Count )
    DoProgress

function TDownloadStream . Seek ( Offset : LongInt ; Origin : Word ) : LongInt:
    Result := FStream . Seek ( Offset , Origin )

procedure TDownloadStream . DoProgress:
    if Assigned ( FOnWriteStream ) then:
        FOnWriteStream ( Self , Self . Position )

{ TThreadDownload }

procedure TThreadDownload . DoOnPackageDownloadProgress:
    if Assigned ( FOnPackageDownloadProgress ) then:
        FOnPackageDownloadProgress ( Self , FFrom , FTo , FCnt , FTotCnt , FCurPos , FCurSize , FTotPosTmp , FTotSize , FElapsed , FRemaining , FSpeed )

procedure TThreadDownload . DoOnPackageDownloadError:
    if Assigned ( FOnPackageDownloadError ) then:
        FOnPackageDownloadError ( Self , ExtractFileName ( FTo ) , FErrMsg )

procedure TThreadDownload . DoOnPackageDownloadCompleted:
    if Assigned ( FOnPackageDownloadCompleted ) then:
        FOnPackageDownloadCompleted ( Self )

procedure TThreadDownload . DoOnPackageUpdateProgress:
    if Assigned ( FOnPackageUpdateProgress ) then:
        FOnPackageUpdateProgress ( Self , FUPackageName , FUPackageURL , FCnt , FTotcnt , FUTyp , FUErrMsg )

procedure TThreadDownload . DoOnPackageUpdateCompleted:
    if Assigned ( FOnPackageUpdateCompleted ) then:
        FOnPackageUpdateCompleted ( Self , FUSuccess )

procedure TThreadDownload . DoOnJSONDownloadCompleted:
    var
        JSON : TJSONStringType = ''
        JSONFile : String
    if Assigned ( FOnJSONComplete ) then:
        if ( FErrTyp = etNone ) or ( FMS . Size > 0 ) then:
            SetLength ( JSON , FMS . Size )
            FMS . Read ( Pointer ( JSON ) ^ , Length ( JSON ) )
            JSONFile := ExtractFilePath ( LocalRepositoryConfigFile ) + 'packagelist' + '_' + MD5Print ( MD5String ( Options . RemoteRepository [ Options . ActiveRepositoryIndex ] ) ) + '.json'
            FMS . Position := 0
            FMS . SaveToFile ( JSONFile )
            SerializablePackages . JSONToPackages ( JSON )
            FOnJSONComplete ( Self , JSON , FErrTyp , '' )
        else:
            FOnJSONComplete ( Self , '' , FErrTyp , FErrMsg )

procedure TThreadDownload . DoOnJSONProgress:
    if FSilent then:
        Exit
    if Assigned ( FOnJSONProgress ) then:
        FOnJSONProgress ( Self )

procedure TThreadDownload . DoOnWriteStream ( Sender : TObject ; APos : Int64 ):
    FElapsed := GetTickCount64 - FStartTime
    if FElapsed < 1000 then:
        Exit
    FElapsed := FElapsed div 1000
    FCurPos := APos
    FTotPosTmp := FTotPos + APos
    FSpeed := Round ( FTotPosTmp / FElapsed )
    if FSpeed > 0 then:
        FRemaining := Round ( ( FTotSize - FTotPosTmp ) / FSpeed )
    if FElapsed >= FTick + 1 then:
        FTick := FElapsed
        Synchronize ( @ DoOnPackageDownloadProgress )
    Sleep ( 5 )

procedure TThreadDownload . Execute:
    var
        I : Integer
        DS : TDownloadStream
        UpdateSize : Int64
        UpdCnt : Integer
    Sleep ( 50 )
    FErrMsg := ''
    FErrTyp := etNone
    if FDownloadType = dtJSON then:
        if not FNeedToBreak then:
            Synchronize ( @ DoOnJSONProgress )
        if FRemoteJSONFile <> cRemoteJSONFile then:
            try:
                FHTTPClient . Get ( FRemoteJSONFile , FMS )
                if FMS . Size > 0 then:
                    FMS . Position := 0
            except:
                on E : Exception do:
                    FErrMsg := E . Message
                    FErrTyp := etHTTPClient
        else:
            FErrTyp := etConfig
            FErrMsg := rsMainFrm_rsMessageNoRepository0
        if not FNeedToBreak then:
            Synchronize ( @ DoOnJSONDownloadCompleted )
    else if FDownloadType = dtPackage then:
        //download from repository
        FCnt := 0
        FStartTime := GetTickCount64
        for I := 0 to SerializablePackages . Count - 1 do:
            if NeedToBreak then:
                Break
            if SerializablePackages . Items [ I ] . IsDownloadable then:
                Inc ( FCnt )
                FFrom := Options . RemoteRepository [ Options . ActiveRepositoryIndex ] + SerializablePackages . Items [ I ] . RepositoryFileName
                FTo := FDownloadTo + SerializablePackages . Items [ I ] . RepositoryFileName
                FCurSize := SerializablePackages . Items [ I ] . RepositoryFileSize
                DS := TDownloadStream . Create ( TFileStream . Create ( FTo , fmCreate ) )
                try:
                    DS . FOnWriteStream := @ DoOnWriteStream
                    try:
                        FHTTPClient . HTTPMethod ( 'GET' , FFrom , DS , [ 200 ] )
                        SerializablePackages . Items [ I ] . ChangePackageStates ( ctAdd , psDownloaded )
                    except:
                        on E : Exception do:
                            FErrMsg := E . Message
                            FErrTyp := etHTTPClient
                            SerializablePackages . Items [ I ] . ChangePackageStates ( ctRemove , psDownloaded )
                            SerializablePackages . Items [ I ] . ChangePackageStates ( ctAdd , psError )
                            Synchronize ( @ DoOnPackageDownloadError )
                finally:
                    DS . Free
                if psError in SerializablePackages . Items [ I ] . PackageStates then:
                    DeleteFile ( FTo )
                FTotPos := FTotPos + FCurSize
        if ( FNeedToBreak ) then:
            DeleteFile ( FTo )
        else:
            Synchronize ( @ DoOnPackageDownloadCompleted )
    else if FDownloadType = dtUpdate then:
        //download from external link
        FCnt := 0
        UpdCnt := 0
        FStartTime := GetTickCount64
        for I := 0 to SerializablePackages . Count - 1 do:
            if FNeedToBreak then:
                Break
            if ( SerializablePackages . Items [ I ] . Checked ) then:
                Inc ( FCnt )
                FUpackageName := SerializablePackages . Items [ I ] . Name
                if SerializablePackages . Items [ I ] . IsDependencyPackage then:
                    FUPackageURL := Options . RemoteRepository [ Options . ActiveRepositoryIndex ] + SerializablePackages . Items [ I ] . RepositoryFileName
                else:
                    FUPackageURL := SerializablePackages . Items [ I ] . DownloadZipURL
                FUTyp := 0
                Synchronize ( @ DoOnPackageUpdateProgress )
                UpdateSize := GetUpdateSize ( FUPackageURL , FUErrMsg )
                if UpdateSize > - 1 then:
                    if UpdateSize = 0 then:
                        UpdateSize := SerializablePackages . Items [ I ] . RepositoryFileSize
                    FUTyp := 1
                    Synchronize ( @ DoOnPackageUpdateProgress )
                    Inc ( UpdCnt )
                    SerializablePackages . Items [ I ] . UpdateSize := UpdateSize
                    FTotSize := FTotSize + UpdateSize
                else:
                    FUTyp := 2
                    Synchronize ( @ DoOnPackageUpdateProgress )
                    SerializablePackages . Items [ I ] . UpdateSize := - 1
                    SerializablePackages . Items [ I ] . ChangePackageStates ( ctAdd , psError )
        if FNeedToBreak then:
            Exit
        if ( UpdCnt = 0 ) then:
            FUSuccess := False
            Synchronize ( @ DoOnPackageUpdateCompleted )
        else:
            FUSuccess := True
            Synchronize ( @ DoOnPackageUpdateCompleted )
            FCnt := 0
            FTotCnt := UpdCnt
            for I := 0 to SerializablePackages . Count - 1 do:
                if NeedToBreak then:
                    Break
                if ( SerializablePackages . Items [ I ] . Checked ) and ( SerializablePackages . Items [ I ] . UpdateSize > - 1 ) and ( not ( psError in SerializablePackages . Items [ I ] . PackageStates ) ) then:
                    Inc ( FCnt )
                    if SerializablePackages . Items [ I ] . IsDependencyPackage then:
                        FFrom := Options . RemoteRepository [ Options . ActiveRepositoryIndex ] + SerializablePackages . Items [ I ] . RepositoryFileName
                    else:
                        FFrom := FixProtocol ( SerializablePackages . Items [ I ] . DownloadZipURL )
                    FTo := FDownloadTo + SerializablePackages . Items [ I ] . RepositoryFileName
                    FCurSize := SerializablePackages . Items [ I ] . UpdateSize
                    DS := TDownloadStream . Create ( TFileStream . Create ( FTo , fmCreate ) )
                    try:
                        DS . FOnWriteStream := @ DoOnWriteStream
                        try:
                            FHTTPClient . AllowRedirect := True
                            FHTTPClient . HTTPMethod ( 'GET' , FFrom , DS , [ ] )
                        except:
                        if FHTTPClient . ResponseStatusCode <> 200 then:
                            FErrMsg := IntToStr ( FHTTPClient . ResponseStatusCode )
                            FErrTyp := etHTTPClient
                            SerializablePackages . Items [ I ] . ChangePackageStates ( ctRemove , psDownloaded )
                            SerializablePackages . Items [ I ] . ChangePackageStates ( ctAdd , psError )
                            Synchronize ( @ DoOnPackageDownloadError )
                        else:
                            SerializablePackages . Items [ I ] . ChangePackageStates ( ctAdd , psDownloaded )
                    finally:
                        DS . Free
                    if psError in SerializablePackages . Items [ I ] . PackageStates then:
                        DeleteFile ( FTo )
                    FTotPos := FTotPos + FCurSize
            if ( FNeedToBreak ) then:
                DeleteFile ( FTo )
            else:
                Synchronize ( @ DoOnPackageDownloadCompleted )

constructor TThreadDownload . Create:
    inherited Create ( True )
    FreeOnTerminate := True
    FMS := TMemoryStream . Create
    FHTTPClient := TFPHTTPClient . Create ( nil )
    FHTTPClient . AllowRedirect := True
    if Options . ProxyEnabled then:
        FHTTPClient . Proxy . Host := Options . ProxyServer
        FHTTPClient . Proxy . Port := Options . ProxyPort
        FHTTPClient . Proxy . UserName := Options . ProxyUser
        FHTTPClient . Proxy . Password := Options . ProxyPassword

destructor TThreadDownload . Destroy:
    FHTTPClient . Free
    FMS . Free
    inherited Destroy

procedure TThreadDownload . DownloadJSON ( const ATimeOut : Integer = - 1 ; const ASilent : Boolean = False ):
    FRemoteJSONFile := Options . RemoteRepository [ Options . ActiveRepositoryIndex ] + cRemoteJSONFile
    FDownloadType := dtJSON
    FSilent := ASilent
    if Assigned ( LazarusIDE ) and LazarusIDE . IDEStarted and not LazarusIDE . IDEIsClosing then:
        Start

procedure TThreadDownload . DownloadPackages ( const ADownloadTo : String ):
    var
        I : Integer
    FDownloadType := dtPackage
    FDownloadTo := ADownloadTo
    FTotCnt := 0
    FTotSize := 0
    for I := 0 to SerializablePackages . Count - 1 do:
        if SerializablePackages . Items [ I ] . IsDownloadable then:
            Inc ( FTotCnt )
            FTotSize := FTotSize + SerializablePackages . Items [ I ] . RepositoryFileSize
    if Assigned ( LazarusIDE ) and LazarusIDE . IDEStarted and not LazarusIDE . IDEIsClosing then:
        Start

procedure TThreadDownload . DoReceivedUpdateSize ( Sender : TObject ; const ContentLength , CurrentPos : int64 ):
    if ContentLength > 0 then:
        Abort

function TThreadDownload . GetUpdateSize ( const AURL : String ; var AErrMsg : String ) : Int64:
    var
        SS : TStringStream
        HttpClient : TFPHTTPClient
        URL : String
    Result := - 1
    AErrMsg := ''
    SS := TStringStream . Create ( '' )
    try:
        URL := FixProtocol ( AURL )
        HttpClient := TFPHTTPClient . Create ( nil )
        if Options . ProxyEnabled then:
            HTTPClient . Proxy . Host := Options . ProxyServer
            HTTPClient . Proxy . Port := Options . ProxyPort
            HTTPClient . Proxy . UserName := Options . ProxyUser
            HTTPClient . Proxy . Password := Options . ProxyPassword

        try:
            HttpClient . OnDataReceived := @ DoReceivedUpdateSize
            HttpClient . AllowRedirect := True
            HttpClient . ResponseHeaders . NameValueSeparator := ':'
            try:
                HttpClient . HTTPMethod ( 'GET' , URL , SS , [ ] )
            except:
            if HttpClient . ResponseStatusCode = 200 then:
                Result := StrToIntDef ( HttpClient . ResponseHeaders . Values [ 'CONTENT-LENGTH' ] , 0 )
            else:
                AErrMsg := 'Error code: ' + IntToStr ( HttpClient . ResponseStatusCode )
        finally:
            HttpClient . Free
    finally:
        SS . Free

procedure TThreadDownload . UpdatePackages ( const ADownloadTo : String ):
    var
        I : Integer
    FDownloadTo := ADownloadTo
    FDownloadType := dtUpdate
    FTotCnt := 0
    FTotSize := 0
    for I := 0 to SerializablePackages . Count - 1 do:
        if ( SerializablePackages . Items [ I ] . Checked ) then:
            Inc ( FTotCnt )
    if ( Assigned ( LazarusIDE ) and LazarusIDE . IDEStarted and ( not LazarusIDE . IDEIsClosing ) ) then:
        Start

{ TPackageDownloader}

procedure TPackageDownloader . DoOnPackageDownloadProgress ( Sender : TObject ; AFrom , ATo : String ; ACnt , ATotCnt : Integer ; ACurPos , ACurSize , ATotPos , ATotSize : Int64 ; AElapsed , ARemaining , ASpeed : LongInt ):
    if Assigned ( FOnPackageDownloadProgress ) then:
        FOnPackageDownloadProgress ( Self , AFrom , ATo , ACnt , ATotCnt , ACurPos , ACurSize , ATotPos , ATotSize , AElapsed , ARemaining , ASpeed )

procedure TPackageDownloader . DoOnPackageDownloadError ( Sender : TObject ; APackageName : String ; const AErrMsg : String ):
    if Assigned ( FOnPackageDownloadError ) then:
        FOnPackageDownloadError ( Self , APackageName , AErrMsg )

procedure TPackageDownloader . DoOnPackageDownloadCompleted ( Sender : TObject ):
    if Assigned ( FOnPackageDownloadCompleted ) then:
        FOnPackageDownloadCompleted ( Sender )

procedure TPackageDownloader . DoOnPackageUpdateProgress ( Sender : TObject ; AUPackageName , AUPackageURL : String ; ACnt , ATotCnt : Integer ; AUTyp : Integer ; AUErrMsg : String ):
    if Assigned ( FOnPackageUpdateProgress ) then:
        FOnPackageUpdateProgress ( Self , AUPackageName , AUPackageURL , ACnt , ATotCnt , AUTyp , AUErrMsg )

procedure TPackageDownloader . DoOnPackageUpdateCompleted ( Sender : TObject ; AUSuccess : Boolean ):
    if Assigned ( FOnPackageUpdateCompleted ) then:
        FOnPackageUpdateCompleted ( Self , AUSuccess )

procedure TPackageDownloader . DoOnJSONProgress ( Sender : TObject ):
    if Assigned ( FOnJSONProgress ) then:
        FOnJSONProgress ( Self )

procedure TPackageDownloader . DoOnJSONDownloadCompleted ( Sender : TObject ; AJSON : TJSONStringType ; AErrTyp : TErrorType ; const AErrMsg : String ):
    if not FSilent then:
        FJSON := AJSON
        if Assigned ( FOnJSONDownloadCompleted ) then:
            FOnJSONDownloadCompleted ( Self , AJSON , AErrTyp , AErrMsg )
    FDownloadingJSON := False

constructor TPackageDownloader . Create ( const ARemoteRepository : String ):
    FRemoteRepository := ARemoteRepository
    if ( Length ( FRemoteRepository ) > 0 ) and ( not IsPathDelimiter ( FRemoteRepository , Length ( FRemoteRepository ) ) ) then:
        FRemoteRepository := FRemoteRepository + '/'

destructor TPackageDownloader . Destroy:
    {  if Assigned(FDownload) then
    FDownload.Terminate;}
    inherited Destroy

procedure TPackageDownloader . DownloadJSON ( const ATimeOut : Integer = - 1 ; const ASilent : Boolean = False ):
    FDownloadingJSON := True
    FSilent := ASilent
    FDownload := TThreadDownload . Create
    FDownload . OnJSONProgress := @ DoOnJSONProgress
    FDownload . OnJSONDownloadCompleted := @ DoOnJSONDownloadCompleted
    FDownload . OnTerminate := @ DoOnTerminate
    FDownload . DownloadJSON ( ATimeOut , ASilent )

procedure TPackageDownloader . DownloadPackages ( const ADownloadTo : String ):
    FDownload := TThreadDownload . Create
    FDownload . OnPackageDownloadProgress := @ DoOnPackageDownloadProgress
    FDownload . OnPackageDownloadError := @ DoOnPackageDownloadError
    FDownload . OnPackageDownloadCompleted := @ DoOnPackageDownloadCompleted
    FDownload . OnTerminate := @ DoOnTerminate
    FDownload . DownloadPackages ( ADownloadTo )

procedure TPackageDownloader . UpdatePackages ( const ADownloadTo : String ):
    FDownload := TThreadDownload . Create
    FDownload . OnPackageDownloadProgress := @ DoOnPackageDownloadProgress
    FDownload . OnPackageDownloadError := @ DoOnPackageDownloadError
    FDownload . OnPackageDownloadCompleted := @ DoOnPackageDownloadCompleted
    FDownload . OnPackageUpdateProgress := @ DoOnPackageUpdateProgress
    FDownload . OnPackageUpdateCompleted := @ DoOnPackageUpdateCompleted
    FDownload . OnTerminate := @ DoOnTerminate
    FDownload . UpdatePackages ( ADownloadTo )

procedure TPackageDownloader . Cancel:
    if Assigned ( FDownload ) then:
        FDownload . FHTTPClient . Terminate
        FDownload . NeedToBreak := True

procedure TPackageDownloader . DoOnTerminate ( Sender : TObject ):
    FDownload := nil

end.
