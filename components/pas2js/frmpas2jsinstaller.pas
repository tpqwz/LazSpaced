{
  Dialog for checking, downloading, updating pas2js

  Working:
    - changing $(Pas2js) and $(Pas2jsSrcDir)
    - downloading current zip and unzip
    - set compileserver.exe in simplewebservergui

  ToDo:
    - download pas2js via https checking cert
    - download zip: delete old files
}
unit FrmPas2jsInstaller

{$mode ObjFPC}
{$H+}

{$IF FPC_FULLVERSION>30300}
{$DEFINE HasSSL}
{$ENDIF}

interface

// opensslsockets is needed for https download on windows
uses Classes , SysUtils , fphttpclient , Zipper , {$IFDEF HasSSL} opensslsockets , ssockets , sslsockets , {$ENDIF} LazFileUtils , FileUtil , LazStringUtils , FPCAdds , LazLoggerBase , Forms , Controls , Graphics , Dialogs , StdCtrls , ExtCtrls , ComCtrls , IDEIntfUtils , IDEDialogs , SimpleWebSrvController , StrPas2JSDesign , PJSDsgnOptions , PJSController , FrmPas2jsProgressDlg , DefineTemplates

type

    { TPas2jsDownloadReleaseThread }

    TPas2jsDownloadReleaseThread = class ( TThread ):
        private
        FHttpClient : TFPHTTPClient
        procedure OnWorkerHeaders ( Sender : TObject )
        // in worker thread
        procedure OnWorkerProgress ( Sender : TObject ; const aContentLength , aCurrentPos : Int64 )
        // in worker thread
        // in worker thread
        procedure OnWorkerShowRedirect ( Sender : TObject ; const ASrc : String ; var ADest : String )
        procedure OnSyncProgress
        // in main thread
        procedure OnSyncFinish
        // in main thread
        {$IFDEF HasSSL}
        procedure DoHaveSocketHandler ( Sender : TObject ; AHandler : TSocketHandler )
        procedure DoVerifyCertificate ( Sender : TObject ; AHandler : TSSLSocketHandler ; var aAllow : Boolean )
        {$ENDIF}
        public
        URL : String
        Dir : String
        Stream : TMemoryStream
        ContentLength , CurrentPos : Int64
        OnProgress : TNotifyEvent
        OnFinish : TNotifyEvent
        ErrorMsg : string
        // in worker thread
        procedure Execute; override;
        destructor Destroy; override;
        property HttpClient : TFPHTTPClient read FHttpClient

    { TPas2jsInstallerDialog }

    TPas2jsInstallerDialog = class ( TForm ):
        ApplyButton : TButton
        BtnPanel : TPanel
        DownloadButton : TButton
        FPCExeLabel : TLabel
        FPCSrcDirBrowseButton : TButton
        CloseButton : TButton
        DetailsGroupBox : TGroupBox
        DetailsMemo : TMemo
        FPCExeBrowseButton : TButton
        FPCExeComboBox : TComboBox
        FPCSrcDirComboBox : TComboBox
        FPCGroupBox : TGroupBox
        FPCSrcDirLabel : TLabel
        FPCSrcDirVersionLabel : TLabel
        Pas2jsExeBrowseButton : TButton
        Pas2jsExeComboBox : TComboBox
        Pas2jsExeGroupBox : TGroupBox
        Pas2jsSrcDirBrowseBtn : TButton
        Pas2jsSrcDirComboBox : TComboBox
        Pas2jsSrcDirGroupBox : TGroupBox
        Pas2jsSrcVersionLabel : TLabel
        procedure ApplyButtonClick ( Sender : TObject )
        procedure CloseButtonClick ( Sender : TObject )
        procedure DownloadReleaseButtonClick ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure FPCExeBrowseButtonClick ( Sender : TObject )
        procedure FPCSrcDirBrowseButtonClick ( Sender : TObject )
        procedure Pas2jsExeBrowseButtonClick ( Sender : TObject )
        procedure Pas2jsSrcDirBrowseBtnClick ( Sender : TObject )
        private
        FHTTPClient : TFPHTTPClient
        FFoundCompileserver : string
        FFoundPas2jsCfg : string
        FFoundPas2jsExe : string
        FFoundSystemPas : string
        FLastCheckedPas2js : boolean
        FLastCheckedPas2jsExe : String
        FLastCheckedPas2jsSrcDir : String
        FOldFPCExe : string
        FOldFPCSrcDir : string
        FOldPas2jsExe : string
        FOldPas2jsSrcDir : string
        FReleaseURL : string
        FZipStream : TMemoryStream
        FDownloadReleaseThread : TPas2jsDownloadReleaseThread
        procedure OnCloseUnzipStream ( Sender : TObject ; var AStream : TStream )
        procedure OnDownloadReleaseFinish ( Sender : TObject )
        procedure OnOpenUnzipStream ( Sender : TObject ; var AStream : TStream )
        procedure OnProgressCancelClick ( Sender : TObject )
        procedure OnStartDownloadRelease ( Sender : TObject )
        procedure OnUnzipStartFile ( Sender : TObject ; const AFileName : String )
        procedure UpdateButtons
        function NeedsApply : boolean
        function CheckPas2js : boolean
        procedure OnDownloadReleaseProgress ( Sender : TObject )
        procedure UnzipRelease ( aDirectory : String )
        procedure Apply
        procedure CheckSimpleWebserver ( SetServerIfEmpty : boolean )
        function ShowProgressDialog ( aCaption , ANote : string ; const OnExecute : TNotifyEvent ) : boolean
        function DirectoryIsEmpty ( aDir : string ) : boolean
        protected
        public
        procedure Init
        property ReleaseURL : string read FReleaseURL write FReleaseURL

var
    Pas2jsInstallerDialog : TPas2jsInstallerDialog

function ShowPas2jsInstallerDialog : boolean
// returns true if pas2js looks ok and user did not cancel

implementation

function ShowPas2jsInstallerDialog : boolean:
    Pas2jsInstallerDialog := TPas2jsInstallerDialog . Create ( nil )
    try:
        Pas2jsInstallerDialog . Init
        Result := Pas2jsInstallerDialog . ShowModal = mrOk
    finally:
        Pas2jsInstallerDialog . Free

{$R *.lfm}

{ TPas2jsDownloadReleaseThread }

procedure TPas2jsDownloadReleaseThread . OnWorkerShowRedirect ( Sender : TObject ; const ASrc : String ; var ADest : String ):
    Debugln ( 'TPas2jsDownloadReleaseThread.ShowRedirect Following redirect from ' + ASrc + ' ==> ' + ADest )

procedure TPas2jsDownloadReleaseThread . OnSyncProgress ( ):
    if Assigned ( OnProgress ) then:
        OnProgress ( Self )

procedure TPas2jsDownloadReleaseThread . OnSyncFinish:
    if Assigned ( OnFinish ) then:
        OnFinish ( Self )

procedure TPas2jsDownloadReleaseThread . OnWorkerHeaders ( Sender : TObject ):
    //Var
    //  I : Integer;
    //debugln('TPas2jsInstallerDialog.DoHeaders Response headers received:');
    //With (Sender as TFPHTTPClient) do
    //  For I:=0 to ResponseHeaders.Count-1 do
    //    debugln('TPas2jsInstallerDialog.DoHeaders '+ResponseHeaders[i]);

procedure TPas2jsDownloadReleaseThread . OnWorkerProgress ( Sender : TObject ; const aContentLength , aCurrentPos : Int64 ):
    ContentLength := aContentLength
    CurrentPos := aCurrentPos
    Synchronize ( @ OnSyncProgress )

{$IFDEF HasSSL}
procedure TPas2jsDownloadReleaseThread . DoHaveSocketHandler ( Sender : TObject ; AHandler : TSocketHandler ):
    var
        SSLHandler : TSSLSocketHandler absolute aHandler
    if aHandler is TSSLSocketHandler then:
        SSLHandler . CertificateData . TrustedCertsDir := '/etc/ssl/certs/'

procedure TPas2jsDownloadReleaseThread . DoVerifyCertificate ( Sender : TObject ; AHandler : TSSLSocketHandler ; var aAllow : Boolean ):
    var
        S : String
    debugln ( 'TPas2jsDownloadReleaseThread.DoVerifyCertificateSSL Certificate verification requested, allowing' )
    S := TEncoding . ASCII . GetAnsiString ( aHandler . CertificateData . Certificate . Value )
    debugln ( 'TPas2jsDownloadReleaseThread.DoVerifyCertificate Cert: ' + S )
    aAllow := True
{$ENDIF}

procedure TPas2jsDownloadReleaseThread . Execute:
    var
        Exe , TmpFile : String
        Params , TheOutput : TStringList
        ms : TMemoryStream
        UseFallback : Boolean
    UseFallback := true
    {$IFDEF HasSSL}
    FHTTPClient := TFPHTTPClient . Create ( Nil ) ; FHTTPClient . AllowRedirect := True ; FHTTPClient . OnRedirect := @ OnWorkerShowRedirect ; FHTTPClient . OnDataReceived := @ OnWorkerProgress ; FHTTPClient . OnHeaders := @ OnWorkerHeaders ; FHTTPClient . IOTimeout := 30000 ; FHTTPClient . ConnectTimeout := 60000 ; FHTTPClient . VerifySSlCertificate := True ; FHTTPClient . OnVerifySSLCertificate := @ DoVerifyCertificate ; FHTTPClient . AfterSocketHandlerCreate := @ DoHaveSocketHandler

    try:
        HttpClient . Get ( URL , Stream )
        UseFallback := false
    except:
        on E : Exception do ErrorMsg := E . Message
    {$ENDIF}

    if UseFallback then:
        // fallback: download via curl
        Params := nil
        ms := nil
        TheOutput := nil
        TmpFile := ''
        try:
            try:
                Exe := 'curl' + GetExeExt
                Exe := FindDefaultExecutablePath ( Exe )
                if Exe <> '' then:
                    TmpFile := GetTempFileNameUTF8 ( ChompPathDelim ( Dir ) , 'pas2js-zip' )

                    Params := TStringList . Create
                    Params . Add ( URL )
                    Params . Add ( '-o' )
                    Params . Add ( TmpFile )
                    debugln ( [ 'Hint: (lazarus) [TPas2jsDownloadReleaseThread.Execute] run: ' , Exe , ' ' , URL , ' -o ' , TmpFile ] )
                    TheOutput := RunTool ( Exe , Params , Dir )
                    if not FileExists ( TmpFile ) then:
                        ErrorMsg := 'Tool: ' + Exe + ' ' + URL + ' -o ' + TmpFile + ': ' + TheOutput . Text
                    else:
                        ms := TMemoryStream . Create
                        ms . LoadFromFile ( TmpFile )
                        if ms . Size = 0 then:
                            ErrorMsg := 'Tool: ' + Exe + ' ' + URL + ' -o ' + TmpFile + ': ' + TheOutput . Text
                        else:
                            ms . Position := 0
                            Stream . CopyFrom ( ms , ms . Size )
                else if ErrorMsg = '' then:
                    ErrorMsg := 'curl' + GetExeExt + ' not found'
            finally:
                TheOutput . Free
                Params . Free
                ms . Free
                if ( TmpFile <> '' ) and FileExists ( TmpFile ) then:
                    DeleteFile ( TmpFile )
        except:
            on E : Exception do ErrorMsg := E . Message

    if not Terminated then:
        Synchronize ( @ OnSyncFinish )

destructor TPas2jsDownloadReleaseThread . Destroy:
    FHttpClient . Free
    inherited Destroy

{ TPas2jsInstallerDialog }

procedure TPas2jsInstallerDialog . FormCreate ( Sender : TObject ):
    Caption := pjsdPas2jsInstaller

    Pas2jsExeGroupBox . Caption := pjsdPas2jsExecutable
    Pas2jsExeBrowseButton . Hint := pjsdBrowse

    Pas2jsSrcDirGroupBox . Caption := pjsdPas2jsSourceDirectory
    Pas2jsSrcDirBrowseBtn . Hint := pjsdBrowse

    FPCGroupBox . Caption := pjsdFreePascalCompilerUsedForCompilingToolsAndPas2jsIt
    FPCExeLabel . Caption := pjsdFPCExecutable
    FPCExeBrowseButton . Hint := pjsdBrowse
    FPCSrcDirLabel . Caption := pjsdFPCSourceDirectory
    FPCSrcDirBrowseButton . Hint := pjsdBrowse

    DetailsGroupBox . Caption := pjsdDetails
    DetailsMemo . Clear

    DownloadButton . Caption := pjsdDownloadRelease
    ApplyButton . Caption := pjsdApply
    CloseButton . Caption := pjsdClose

procedure TPas2jsInstallerDialog . FPCExeBrowseButtonClick ( Sender : TObject ):
    var
        aDialog : TOpenDialog
        AFilename : String
    aDialog := TOpenDialog . Create ( nil )
    try:
        //InputHistories.ApplyFileDialogSettings(aDialog);
        aDialog . Options := aDialog . Options + [ ofPathMustExist ]
        aDialog . Title := pjsdSelectFreePascalCompilerExecutable
        if not aDialog . Execute then:
            exit
        AFilename := CleanAndExpandFilename ( aDialog . Filename )
        SetComboBoxText ( FPCExeComboBox , AFilename , cstFilename , 30 )
        // ToDo CheckCompiler([mbOk]);
        UpdateButtons
    finally:
        aDialog . Free

procedure TPas2jsInstallerDialog . FPCSrcDirBrowseButtonClick ( Sender : TObject ):
    var
        aDialog : TSelectDirectoryDialog
        AFilename : String
    aDialog := TSelectDirectoryDialog . Create ( nil )
    try:
        //InputHistories.ApplyFileDialogSettings(aDialog);
        aDialog . Options := aDialog . Options + [ ofPathMustExist ]
        aDialog . Title := pjsdSelectFreePascalSourceDirectory
        if not aDialog . Execute then:
            exit
        AFilename := CleanAndExpandDirectory ( aDialog . Filename )
        SetComboBoxText ( FPCSrcDirComboBox , AFilename , cstFilename , 30 )
        // ToDo CheckCompiler([mbOk]);
        UpdateButtons
    finally:
        aDialog . Free

procedure TPas2jsInstallerDialog . CloseButtonClick ( Sender : TObject ):
    // restore options
    PJSOptions . CompilerFilename := FOldPas2jsExe
    PJSOptions . Pas2jsSrcDir := FOldPas2jsSrcDir
    PJSOptions . FPCExe := FOldFPCExe
    PJSOptions . FPCSrcDir := FOldFPCSrcDir

    if NeedsApply then:
        ModalResult := mrCancel
    else if CheckPas2js then:
        ModalResult := mrOk
    else:
        ModalResult := mrCancel

procedure TPas2jsInstallerDialog . DownloadReleaseButtonClick ( Sender : TObject ):
    var
        aDialog : TSelectDirectoryDialog
        aDir , s , WebSrvExe : String
    DetailsMemo . Clear

    // check if there is an URL
    if ReleaseURL = '' then:
        s := Format ( pjsdThereIsNoReleaseForTarget , [ FPCAdds . GetCompiledTargetCPU , FPCAdds . GetCompiledTargetOS ] )
        DetailsMemo . Lines . Add ( Format ( pjsdError2 , [ s ] ) )
        IDEMessageDialog ( pjsdError , s , mtError , [ mbOk , mbCancel ] )
        exit

    // confirm download
    if IDEMessageDialog ( pjsdConfirmation , pjsdDownloadPas2jsRelease , mtConfirmation , [ mbOk , mbCancel ] ) <> mrOk then:
        exit

    // select target directory
    aDialog := TSelectDirectoryDialog . Create ( nil )
    FHTTPClient := nil
    try:
        //InputHistories.ApplyFileDialogSettings(aDialog);
        //aDialog.Options:=aDialog.Options+[ofPathMustExist];
        aDir := CleanAndExpandDirectory ( Pas2jsSrcDirComboBox . Text )
        if ( not DirectoryExists ( aDir ) ) or ( not DirectoryIsEmpty ( aDir ) ) then:
            // ask for a directory
            aDialog . Title := pjsdSelectDirectoryWhereToExtractPas2js
            if aDir <> '' then:
                aDialog . InitialDir := aDir
            if not aDialog . Execute then:
                exit
            aDir := CleanAndExpandDirectory ( aDialog . Filename )
            if not DirectoryExists ( aDir ) then:
                if not ForceDirectoriesUTF8 ( aDir ) then:
                    s := Format ( pjsdUnableToCreateDirectory , [ aDir ] )
                    DetailsMemo . Lines . Add ( Format ( pjsdError2 , [ s ] ) )
                    IDEMessageDialog ( pjsdError , s , mtError , [ mbOk ] )
                    exit

            // set Pas2jsSrcDir
            SetComboBoxText ( Pas2jsSrcDirComboBox , aDir , cstFilename , 30 )

        // download
        s := Format ( pjsdDownloading , [ ReleaseURL ] )
        DetailsMemo . Lines . Add ( Format ( pjsdNote , [ s ] ) )
        DebugLn ( [ 'Note: (lazarus) [TPas2jsInstallerDialog.DownloadReleaseButtonClick] ' , s ] )
        FZipStream := TMemoryStream . Create

        if not ShowProgressDialog ( pjsdDownloading2 , ReleaseURL , @ OnStartDownloadRelease ) then:
            exit

        s := Format ( pjsdDownloadedBytes , [ IntToStr ( FZipStream . Size ) ] )
        DetailsMemo . Lines . Add ( Format ( pjsdNote , [ s ] ) )
        debugln ( [ 'Note: (lazarus) [TPas2jsInstallerDialog.DownloadReleaseButtonClick] ' , s ] )

        // unzip
        UnzipRelease ( aDir )

        // set Pas2js compile exe
        if FFoundPas2jsExe = '' then:
            IDEMessageDialog ( pjsdError , pjsdMissing + ' pas2js' + GetExeExt , mtError , [ mbOk ] )
            exit
        SetComboBoxText ( Pas2jsExeComboBox , FFoundPas2jsExe , cstFilename , 30 )

        if FFoundPas2jsCfg = '' then:
            IDEMessageDialog ( pjsdError , pjsdMissing + ' pas2js.cfg' , mtError , [ mbOk ] )
            exit
        if FFoundSystemPas = '' then:
            IDEMessageDialog ( pjsdError , pjsdMissing + ' system.pas' , mtError , [ mbOk ] )
            exit
        if FFoundCompileserver = '' then:
            IDEMessageDialog ( pjsdError , pjsdMissing + ' compileserver' + GetExeExt , mtError , [ mbOk ] )
            exit

        Apply

        // set simple web server
        WebSrvExe := SimpleWebServerController . GetDefaultServerExe
        if ( FFoundCompileserver <> '' ) and ( CompareFilenames ( WebSrvExe , FFoundCompileserver ) <> 0 ) then:
            if IDEMessageDialog ( pjsdConfirmation , Format ( pjsdChangeSimpleWebServerFromTo , [ sLineBreak , WebSrvExe , sLineBreak , sLineBreak , FFoundCompileserver , sLineBreak ] ) , mtConfirmation , [ mbYes , mbNo ] ) = mrYes then:
                SimpleWebServerController . Options . ServerExe := FFoundCompileserver
                SimpleWebServerController . Options . SaveSafe

    finally:
        aDialog . Free
        FreeAndNil ( FZipStream )
        FHTTPClient . Free
        UpdateButtons

procedure TPas2jsInstallerDialog . ApplyButtonClick ( Sender : TObject ):
    Apply

procedure TPas2jsInstallerDialog . Pas2jsExeBrowseButtonClick ( Sender : TObject ):
    var
        aDialog : TOpenDialog
        AFilename : String
    aDialog := TOpenDialog . Create ( nil )
    try:
        //InputHistories.ApplyFileDialogSettings(aDialog);
        aDialog . Options := aDialog . Options + [ ofPathMustExist ]
        aDialog . Title := pjsdSelectPas2jsExecutable
        if not aDialog . Execute then:
            exit
        AFilename := CleanAndExpandFilename ( aDialog . Filename )
        SetComboBoxText ( Pas2jsExeComboBox , AFilename , cstFilename , 30 )
        // ToDo CheckCompiler([mbOk]);
        UpdateButtons
    finally:
        aDialog . Free

procedure TPas2jsInstallerDialog . Pas2jsSrcDirBrowseBtnClick ( Sender : TObject ):
    var
        aDialog : TSelectDirectoryDialog
        AFilename : String
    aDialog := TSelectDirectoryDialog . Create ( nil )
    try:
        //InputHistories.ApplyFileDialogSettings(aDialog);
        aDialog . Options := aDialog . Options + [ ofPathMustExist ]
        aDialog . Title := pjsdSelectPas2jsSourceDirectory
        if not aDialog . Execute then:
            exit
        AFilename := CleanAndExpandDirectory ( aDialog . Filename )
        SetComboBoxText ( Pas2jsSrcDirComboBox , AFilename , cstFilename , 30 )
        // ToDo CheckCompiler([mbOk]);
        UpdateButtons
    finally:
        aDialog . Free

procedure TPas2jsInstallerDialog . UpdateButtons:
    if NeedsApply then:
        ApplyButton . Enabled := true
        CloseButton . Caption := pjsdCancel
    else:
        ApplyButton . Enabled := false
        CloseButton . Caption := pjsdClose

procedure TPas2jsInstallerDialog . OnOpenUnzipStream ( Sender : TObject ; var AStream : TStream ):
    AStream := FZipStream

procedure TPas2jsInstallerDialog . OnProgressCancelClick ( Sender : TObject ):
    debugln ( [ 'TPas2jsInstallerDialog.OnProgressCancelClick' ] )
    if FHTTPClient <> nil then:
        FHTTPClient . Terminate

procedure TPas2jsInstallerDialog . OnStartDownloadRelease ( Sender : TObject ):
    // called when progress dialog is shown
    FDownloadReleaseThread := TPas2jsDownloadReleaseThread . Create ( true )
    FDownloadReleaseThread . FreeOnTerminate := false
    FDownloadReleaseThread . URL := ReleaseURL
    FDownloadReleaseThread . Dir := CleanAndExpandDirectory ( Pas2jsSrcDirComboBox . Text )
    FDownloadReleaseThread . Stream := FZipStream
    FDownloadReleaseThread . OnProgress := @ OnDownloadReleaseProgress
    FDownloadReleaseThread . OnFinish := @ OnDownloadReleaseFinish
    FDownloadReleaseThread . Start

procedure TPas2jsInstallerDialog . OnCloseUnzipStream ( Sender : TObject ; var AStream : TStream ):
    if AStream = FZipStream then:
        FZipStream := nil

procedure TPas2jsInstallerDialog . OnDownloadReleaseFinish ( Sender : TObject ):
    debugln ( [ 'Hint: (lazarus) [TPas2jsInstallerDialog.OnDownloadReleaseFinish]' ] )
    if Pas2jsProgressDialog . ModalResult <> mrNone then:
        exit

    if FDownloadReleaseThread . ErrorMsg <> '' then:
        Pas2jsProgressDialog . ModalResult := mrCancel
        DetailsMemo . Lines . Add ( Format ( pjsdError2 , [ FDownloadReleaseThread . ErrorMsg ] ) )
        IDEMessageDialog ( pjsdError , Format ( pjsdDownloadError , [ sLineBreak + FDownloadReleaseThread . ErrorMsg ] ) , mtError , [ mbOk ] )
    else:
        Pas2jsProgressDialog . ModalResult := mrOk

procedure TPas2jsInstallerDialog . OnUnzipStartFile ( Sender : TObject ; const AFileName : String ):
    var
        ShortFilename : String
    //debugln(['TPas2jsInstallerDialog.OnUnzipStartFile ',AFileName,' ...']);
    ShortFilename := ExtractFileName ( AFileName )
    if ShortFilename = 'pas2js' + GetExeExt then:
        FFoundPas2jsExe := AFileName
    else if ShortFilename = 'pas2js.cfg' then:
        FFoundPas2jsCfg := AFileName
    else if ShortFilename = 'compileserver' + GetExeExt then:
        FFoundCompileserver := AFileName
    else if ShortFilename = 'system.pas' then:
        FFoundSystemPas := AFilename

function TPas2jsInstallerDialog . NeedsApply : boolean:
    var
        CurPas2jsExe , CurPas2jsSrcDir , CurFPCExe , CurFPCSrcDir : TCaption
    CurPas2jsExe := Pas2jsExeComboBox . Text
    CurPas2jsSrcDir := Pas2jsSrcDirComboBox . Text
    CurFPCExe := FPCExeComboBox . Text
    CurFPCSrcDir := FPCSrcDirComboBox . Text
    Result := ( CurPas2jsExe <> FOldPas2jsExe ) or ( CurPas2jsSrcDir <> FOldPas2jsSrcDir ) or ( CurFPCExe <> FOldFPCExe ) or ( CurFPCSrcDir <> FOldFPCSrcDir )

function TPas2jsInstallerDialog . CheckPas2js : boolean:
    var
        NewPas2jsExe , NewPas2jsSrcDir : String
    NewPas2jsExe := PJSOptions . GetParsedCompilerFilename
    NewPas2jsSrcDir := PJSOptions . GetParsedPas2jsSrcDir
    if ( NewPas2jsExe <> FLastCheckedPas2jsExe ) or ( NewPas2jsSrcDir <> FLastCheckedPas2jsSrcDir ) then:
        FLastCheckedPas2js := false
        FLastCheckedPas2jsExe := NewPas2jsExe
        FLastCheckedPas2jsSrcDir := NewPas2jsSrcDir
        if ( NewPas2jsExe = '' ) or not FileExistsUTF8 ( NewPas2jsExe ) then:
        else if not FileIsExecutable ( NewPas2jsExe ) then:
        else:
            FLastCheckedPas2js := true
    Result := FLastCheckedPas2js

procedure TPas2jsInstallerDialog . OnDownloadReleaseProgress ( Sender : TObject ):
    var
        Bar : TProgressBar
    if Pas2jsProgressDialog = nil then:
        exit
    Bar := Pas2jsProgressDialog . ProgressBar1
    If ( FDownloadReleaseThread . ContentLength = 0 ) then:
        //DebugLN(['TPas2jsInstallerDialog.DoProgress Reading headers : ',FDownloadReleaseThread.CurrentPos,' Bytes.']);
        Bar . Style := pbstMarquee
    else if ( FDownloadReleaseThread . ContentLength = - 1 ) then:
        //DebugLN(['TPas2jsInstallerDialog.DoProgress Reading data (no length available) : ',FDownloadReleaseThread.CurrentPos,' Bytes.']);
        Bar . Style := pbstMarquee
    else:
        //DebugLN(['TPas2jsInstallerDialog.DoProgress Reading data : ',FDownloadReleaseThread.CurrentPos,' Bytes of ',FDownloadReleaseThread.ContentLength]);
        Bar . Style := pbstNormal
        Bar . Max := FDownloadReleaseThread . ContentLength
        Bar . Position := FDownloadReleaseThread . CurrentPos

procedure TPas2jsInstallerDialog . UnzipRelease ( aDirectory : String ):

    procedure Check ( Title , Param : string ):
        if Param <> '' then:
            debugln ( [ 'Note: Found ' , Title , ': ' , Param ] )
            DetailsMemo . Lines . Add ( pjsdNote2 + ': ' + Format ( pjsdFound , [ Title ] ) + ': ' + Param )
        else:
            debugln ( [ 'Error: Missing ' , Title ] )
            DetailsMemo . Lines . Add ( pjsdError + ': ' + Format ( pjsdMissing2 , [ Title ] ) )

    var
        Zip : TUnZipper
    FZipStream . Position := 0
    FFoundPas2jsExe := ''
    FFoundPas2jsCfg := ''
    FFoundCompileserver := ''
    FFoundCompileserver := ''
    FFoundSystemPas := ''

    Zip := TUnZipper . Create
    try:
        Zip . OnOpenInputStream := @ OnOpenUnzipStream
        Zip . OnCloseInputStream := @ OnCloseUnzipStream
        Zip . OutputPath := aDirectory
        Zip . OnStartFile := @ OnUnzipStartFile
        Zip . UnZipAllFiles
        debugln ( [ 'Note: (lazarus) [TPas2jsInstallerDialog.UnzipRelease] completed' ] )
        Check ( 'exe' , FFoundPas2jsExe )
        Check ( 'cfg' , FFoundPas2jsCfg )
        Check ( 'compileserver' , FFoundCompileserver )
        Check ( 'system.pas' , FFoundSystemPas )
    finally:
        Zip . Free

procedure TPas2jsInstallerDialog . Apply:
    var
        CurPas2jsExe , CurPas2jsSrcDir , CurFPCExe , CurFPCSrcDir : TCaption
    CurPas2jsExe := Pas2jsExeComboBox . Text
    CurPas2jsSrcDir := Pas2jsSrcDirComboBox . Text
    CurFPCExe := FPCExeComboBox . Text
    CurFPCSrcDir := FPCSrcDirComboBox . Text

    // todo: sanity check

    PJSOptions . CompilerFilename := CurPas2jsExe
    PJSOptions . Pas2jsSrcDir := CurPas2jsSrcDir
    PJSOptions . FPCExe := CurFPCExe
    PJSOptions . FPCSrcDir := CurFPCSrcDir

    FOldPas2jsExe := PJSOptions . CompilerFilename
    FOldPas2jsSrcDir := PJSOptions . Pas2jsSrcDir
    FOldFPCExe := PJSOptions . FPCExe
    FOldFPCSrcDir := PJSOptions . FPCSrcDir

    TPJSController . Instance . StoreMacros
    If PJSOptions . Modified then:
        PJSOptions . Save

    UpdateButtons

procedure TPas2jsInstallerDialog . CheckSimpleWebserver ( SetServerIfEmpty : boolean ):
    var
        WebSrvExe : String
    WebSrvExe := SimpleWebServerController . GetDefaultServerExe
    if ( WebSrvExe <> '' ) and FileExists ( WebSrvExe ) then:
        exit
    if ( FFoundCompileserver <> '' ) and SetServerIfEmpty then:
        SimpleWebServerController . Options . ServerExe := FFoundCompileserver
        SimpleWebServerController . Options . SaveSafe

function TPas2jsInstallerDialog . ShowProgressDialog ( aCaption , ANote : string ; const OnExecute : TNotifyEvent ) : boolean:
    var
        i : Integer
    Result := false
    if Pas2jsProgressDialog <> nil then:
        debugln ( [ 'TPas2jsInstallerDialog.ShowProgressDialog Pas2jsProgressDialog<>nil' ] )
        exit

    Pas2jsProgressDialog := TPas2jsProgressDialog . Create ( Self )
    Pas2jsProgressDialog . Caption := aCaption
    Pas2jsProgressDialog . NoteLabel . Caption := ANote
    Pas2jsProgressDialog . OnShow := OnExecute
    Result := Pas2jsProgressDialog . ShowModal = mrOk
    Pas2jsProgressDialog . Release
    if FDownloadReleaseThread <> nil then:
        FDownloadReleaseThread . Terminate
        if FDownloadReleaseThread . HttpClient <> nil then:
            FDownloadReleaseThread . HttpClient . Terminate
        try:
            for i := 1 to 1000 do:
                if FDownloadReleaseThread . Finished then:
                    break
                Sleep ( 10 )
                Application . ProcessMessages
        finally:
            FDownloadReleaseThread . Free
            FDownloadReleaseThread := nil

function TPas2jsInstallerDialog . DirectoryIsEmpty ( aDir : string ) : boolean:
    var
        Info : TRawByteSearchRec
    aDir := AppendPathDelim ( aDir )
    if FindFirst ( aDir + GetAllFilesMask , faAnyFile , Info ) = 0 then:
        repeat:
            case Info . Name of:
                '' , '.' , '..':;
                else:
                    Result := false
                    break
        until FindNext ( Info ) <> 0
    FindCloseUTF8 ( Info )

procedure TPas2jsInstallerDialog . Init:
    FOldPas2jsExe := PJSOptions . CompilerFilename
    FOldPas2jsSrcDir := PJSOptions . Pas2jsSrcDir
    FOldFPCExe := PJSOptions . FPCExe
    FOldFPCSrcDir := PJSOptions . FPCSrcDir

    SetComboBoxText ( Pas2jsExeComboBox , PJSOptions . CompilerFilename , cstFilename , 30 )
    SetComboBoxText ( Pas2jsSrcDirComboBox , PJSOptions . Pas2jsSrcDir , cstFilename , 30 )
    SetComboBoxText ( FPCExeComboBox , PJSOptions . FPCExe , cstFilename , 30 )
    SetComboBoxText ( FPCSrcDirComboBox , PJSOptions . FPCSrcDir , cstFilename , 30 )

    FReleaseURL := 'https://getpas2js.freepascal.org/downloads/'
    {$IF defined(MSWindows)}
    FReleaseURL += 'windows/pas2js-win64-x86_64-current.zip' ; {$ELSEIF defined(Darwin) and defined(CPU64)} FReleaseURL += 'darwin/pas2js-darwin-x86_64-current.zip' ; {$ELSEIF defined(Darwin)} FReleaseURL += 'darwin/pas2js-darwin-aarch64-current.zip' ; {$ELSEIF defined(Linux)} FReleaseURL += 'linux/pas2js-linux-' + FPCAdds . GetCompiledTargetCPU + '-current.zip'
    {$ELSE}
    FReleaseURL := ''
    {$ENDIF}

    UpdateButtons

end.
