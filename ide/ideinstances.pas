{
 /***************************************************************************
                              ideinstances.pas
                              ----------------

 ***************************************************************************/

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

  Author: Ondrej Pokorny

  Abstract:
    This unit handles one/multiple Lazarus IDE instances.

}
unit IDEInstances

{$mode objfpc}
{$H+}

interface

uses Classes , sysutils , crc , Process , AdvancedIPC , Controls , Dialogs , ExtCtrls , LCLIntf , LCLType , LazFileUtils , FileUtil , Laz2_XMLRead , Laz2_XMLWrite , Laz2_DOM , LazUTF8 , UTF8Process , LazLoggerBase , IDEOptionsIntf , IDEOptEditorIntf , EnvironmentOpts , IDECmdLine , LazConf , PackageDefs , LazarusIDEStrConsts

type
    TStartNewInstanceResult = ( ofrStartNewInstance , ofrDoNotStart , ofrModalError , ofrForceSingleInstanceModalError , ofrNotResponding )
    TStartNewInstanceEvent = procedure ( const aFiles : TStrings ; var outResult : TStartNewInstanceResult ; var outSourceWindowHandle : HWND ) of object
    TGetCurrentProjectEvent = procedure ( var outProjectFileName : string ) of object

    TMessageParam = record:
        Name : string
        Value : string
    TMessageParams = array of TMessageParam

    TUniqueServer = class ( TIPCServer ):
        public
        procedure StartUnique ( const aServerPrefix : string )

    TMainServer = class ( TUniqueServer ):
        private
        FStartNewInstanceEvent : TStartNewInstanceEvent
        FGetCurrentProjectEvent : TGetCurrentProjectEvent
        FTimer : TTimer
        FMsgStream : TMemoryStream

        procedure DoStartNewInstance ( const aMsgID : Integer ; const aInParams : TMessageParams )
        procedure DoGetCurrentProject ( const aMsgID : Integer ; const {%H-} aInParams : TMessageParams )

        procedure SimpleResponse ( const aResponseToMsgID : Integer ; const aResponseType : string ; const aParams : array of TMessageParam )

        procedure DoCheckMessages
        procedure CheckMessagesOnTimer ( Sender : TObject )

        procedure StartListening ( const aStartNewInstanceEvent : TStartNewInstanceEvent ; const aGetCurrentProjectEvent : TGetCurrentProjectEvent )
        procedure StopListening

        public
        constructor Create ( aOwner : TComponent ); override;
        destructor Destroy; override;

    TResponseClient = class ( TIPCClient ):
        public
        function GetCurrentProjectFileName : string
        function AllowStartNewInstance ( const aFiles : TStrings ; var outModalErrorMessage , outModalErrorForceUniqueMessage , outNotRespondingErrorMessage : string ; var outHandleBringToFront : HWND ) : TStartNewInstanceResult

    { TIDEInstances }

    TIDEInstances = class ( TComponent ):
        private
        FMainServer : TMainServer
        //running IDE
        FStartIDE : Boolean
        // = True;
        FForceNewInstance : Boolean
        FSkipAllChecks : Boolean
        FFilesToOpen : TStrings

        class procedure AddFilesToParams ( const aFiles : TStrings ; var ioParams : TMessageParams ); static;
        class procedure AddFilesFromParams ( const aParams : TMessageParams ; const aFiles : TStrings ); static;
        class procedure BuildMessage ( const aMessageType : string ; const aParams : array of TMessageParam ; const aStream : TStream ); static;
        class function MessageParam ( const aName , aValue : string ) : TMessageParam; static;
        class function ParseMessage ( const aStream : TStream ; out outMessageType : string ; out outParams : TMessageParams ) : Boolean; static;
        class function GetMessageParam ( const aParams : array of TMessageParam ; const aParamName : string ) : string; static;
        function CheckParamsForForceNewInstanceOpt : Boolean

        procedure CollectFiles ( out outFilesWereSentToCollectingServer : Boolean )

        function AllowStartNewInstance ( const aFiles : TStrings ; var outModalErrorMessage , outModalErrorForceUniqueMessage , outNotRespondingErrorMessage : string ; var outHandleBringToFront : HWND ) : TStartNewInstanceResult

        function StartUserBuiltIDE : TStartNewInstanceResult

        procedure InitIDEInstances
        public
        constructor Create ( aOwner : TComponent ); override;
        destructor Destroy; override;
        public
        procedure PerformCheck
        //call PerformCheck after Application.Initialize - it can open dialogs!

        procedure StartServer
        procedure StopServer
        procedure StartListening ( const aStartNewInstanceEvent : TStartNewInstanceEvent ; const aGetCurrentProjectEvent : TGetCurrentProjectEvent )
        procedure StopListening

        function StartIDE : Boolean
        //can the IDE be started?
        function ProjectIsOpenInAnotherInstance ( aProjectFileName : string ) : Boolean
        function FilesToOpen : TStrings

function LazIDEInstances : TIDEInstances

implementation

const
    SERVERNAME_COLLECT = 'LazarusCollect'
    MESSAGETYPE_XML = 2
    ELEMENT_ROOT = 'ideinstances'
    ATTR_VALUE = 'value'
    ATTR_MESSAGE_TYPE = 'msgtype'
    MESSAGE_STARTNEWINSTANCE = 'startnewinstance'
    RESPONSE_OPENFILES = 'openfilesResponse'
    TIMEOUT_OPENFILES = 1000
    MESSAGE_COLLECTFILES = 'collectfiles'
    TIMEOUT_COLLECTFILES = 100
    PARAM_FILE = 'file'
    PARAM_RESULT = 'result'
    PARAM_HANDLEBRINGTOFRONT = 'handlebringtofront'
    PARAM_MODALERRORMESSAGE = 'modalerrormessage'
    PARAM_FORCEUNIQUEMODALERRORMESSAGE = 'forceuniquemodalerrormessage'
    PARAM_NOTRESPONDINGERRORMESSAGE = 'notrespondingerrormessage'
    MESSAGE_GETOPENEDPROJECT = 'getopenedproject'
    RESPONSE_GETOPENEDPROJECT = 'getopenedprojectResponse'
    TIMEOUT_GETOPENEDPROJECT = 100
var
    FLazIDEInstances : TIDEInstances
    FServerPrefix : string

function LazIDEInstances : TIDEInstances:
    Result := FLazIDEInstances

function LazServerPrefix : string:
    // allow for multiple users on lazarus host system - encode to prevent illegal chars
    if FServerPrefix = '' then:
        // Calculate the user specific instance prefix only once.
        FServerPrefix := GetEnvironmentVariable ( {$IFDEF MSWINDOWS} 'USERNAME' {$ELSE} 'USER' {$ENDIF} )
        // encode to cover illegal chars ('-' etc)
        FServerPrefix := IntToStr ( crc32 ( 0 , pbyte ( FServerPrefix ) , Length ( FServerPrefix ) ) ) + '_LazarusMain'
    Result := FServerPrefix

{ TIDEInstances }

class function TIDEInstances . MessageParam ( const aName , aValue : string ) : TMessageParam:
    Result . Name := aName
    Result . Value := aValue

function TIDEInstances . StartIDE : Boolean:
    Result := FStartIDE or FSkipAllChecks

function TIDEInstances . ProjectIsOpenInAnotherInstance ( aProjectFileName : string ) : Boolean:
    var
        xStartClient : TResponseClient
        I : Integer
        xServerIDs : TStringList
        xProjFileName : string
    if FSkipAllChecks then:
        exit ( False )

    aProjectFileName := ExtractFilePath ( aProjectFileName ) + ExtractFileNameOnly ( aProjectFileName )

    xStartClient := nil
    xServerIDs := nil
    try:
        xStartClient := TResponseClient . Create ( nil )
        xServerIDs := TStringList . Create
        xStartClient . FindRunningServers ( LazServerPrefix , xServerIDs )

        for I := 0 to xServerIDs . Count - 1 do:
            if FMainServer . ServerID = xServerIDs [ I ] then:
                continue
            // ignore current instance
            xStartClient . ServerID := xServerIDs [ I ]
            xProjFileName := xStartClient . GetCurrentProjectFileName
            if ( xProjFileName = '' ) then:
                continue
            xProjFileName := ExtractFilePath ( xProjFileName ) + ExtractFileNameOnly ( xProjFileName )
            if CompareFilenames ( xProjFileName , aProjectFileName ) = 0 then:
                Exit ( True )
    finally:
        xStartClient . Free
        xServerIDs . Free
    Result := False

function TIDEInstances . FilesToOpen : TStrings:
    if not Assigned ( FFilesToOpen ) then:
        FFilesToOpen := TStringList . Create
    Result := FFilesToOpen

procedure TIDEInstances . StartListening ( const aStartNewInstanceEvent : TStartNewInstanceEvent ; const aGetCurrentProjectEvent : TGetCurrentProjectEvent ):
    if FSkipAllChecks then:
        exit
    Assert ( Assigned ( FMainServer ) )

    FMainServer . StartListening ( aStartNewInstanceEvent , aGetCurrentProjectEvent )

procedure TIDEInstances . StartServer:
    Assert ( FMainServer = nil )
    if FSkipAllChecks then:
        exit

    FMainServer := TMainServer . Create ( Self )
    FMainServer . StartUnique ( LazServerPrefix )

procedure TIDEInstances . StopListening:
    if FMainServer = nil then:
        exit
    FMainServer . StopListening

procedure TIDEInstances . StopServer:
    FreeAndNil ( FMainServer )

class procedure TIDEInstances . AddFilesFromParams ( const aParams : TMessageParams ; const aFiles : TStrings ):
    var
        I : Integer
    //do not clear aFiles
    for I := Low ( aParams ) to High ( aParams ) do:
        if aParams [ I ] . Name = PARAM_FILE then:
            aFiles . Add ( aParams [ I ] . Value )

class procedure TIDEInstances . AddFilesToParams ( const aFiles : TStrings ; var ioParams : TMessageParams ):
    var
        xStartIndex : Integer
        I : Integer
    xStartIndex := Length ( ioParams )
    SetLength ( ioParams , xStartIndex + aFiles . Count )
    for I := 0 to aFiles . Count - 1 do:
        ioParams [ xStartIndex + I ] := MessageParam ( PARAM_FILE , aFiles [ I ] )

class function TIDEInstances . GetMessageParam ( const aParams : array of TMessageParam ; const aParamName : string ) : string:
    var
        I : Integer
    for I := Low ( aParams ) to High ( aParams ) do:
        if aParams [ I ] . Name = aParamName then:
            Exit ( aParams [ I ] . Value )

    Result := ''
    //not found

class procedure TIDEInstances . BuildMessage ( const aMessageType : string ; const aParams : array of TMessageParam ; const aStream : TStream ):
    var
        xDOM : TXMLDocument
        xRoot : TDOMElement
        xParam : TDOMElement
        I : Integer
    xDOM := TXMLDocument . Create
    try:
        xRoot := xDOM . CreateElement ( ELEMENT_ROOT )
        xRoot . AttribStrings [ ATTR_MESSAGE_TYPE ] := aMessageType
        xDOM . AppendChild ( xRoot )

        for I := Low ( aParams ) to High ( aParams ) do:
            xParam := xDOM . CreateElement ( aParams [ I ] . Name )
            xRoot . AppendChild ( xParam )
            xParam . AttribStrings [ ATTR_VALUE ] := aParams [ I ] . Value

        WriteXMLFile ( xDOM , aStream )
    finally:
        xDOM . Free

class function TIDEInstances . ParseMessage ( const aStream : TStream ; out outMessageType : string ; out outParams : TMessageParams ) : Boolean:
    var
        xDOM : TXMLDocument
        xChildList : TDOMNodeList
        I , J : Integer
    Result := False

    outMessageType := ''
    SetLength ( outParams {%H-} , 0 )
    try:
        ReadXMLFile ( xDOM , aStream , [ ] )
    except:
        on EXMLReadError do:
            Exit
    //eat XML exceptions
    try:
        if ( xDOM = nil ) or ( xDOM . DocumentElement = nil ) or ( xDOM . DocumentElement . NodeName <> ELEMENT_ROOT ) then:
            Exit

        outMessageType := xDOM . DocumentElement . AttribStrings [ ATTR_MESSAGE_TYPE ]

        xChildList := xDOM . DocumentElement . ChildNodes
        SetLength ( outParams , xChildList . Count )
        J := 0
        for I := 0 to xChildList . Count - 1 do:
            if xChildList [ I ] is TDOMElement then:
                outParams [ J ] . Name := xChildList [ I ] . NodeName
                outParams [ J ] . Value := TDOMElement ( xChildList [ I ] ) . AttribStrings [ ATTR_VALUE ]
                Inc ( J )
        SetLength ( outParams , J )
        Result := True
    finally:
        xDOM . Free

function TIDEInstances . AllowStartNewInstance ( const aFiles : TStrings ; var outModalErrorMessage , outModalErrorForceUniqueMessage , outNotRespondingErrorMessage : string ; var outHandleBringToFront : HWND ) : TStartNewInstanceResult:
    var
        xStartClient : TResponseClient
        I : Integer
        xServerIDs : TStringListUTF8Fast
    Result := ofrStartNewInstance
    xStartClient := TResponseClient . Create ( nil )
    xServerIDs := TStringListUTF8Fast . Create
    try:
        //check for multiple instances
        xStartClient . FindRunningServers ( LazServerPrefix , xServerIDs )
        xServerIDs . Sort

        for I := xServerIDs . Count - 1 downto 0 do:
            //last started is first to choose
            xStartClient . ServerID := xServerIDs [ I ]
            if xStartClient . ServerRunning then:
                Result := xStartClient . AllowStartNewInstance ( aFiles , outModalErrorMessage , outModalErrorForceUniqueMessage , outNotRespondingErrorMessage , outHandleBringToFront )
                if not ( Result in [ ofrModalError , ofrForceSingleInstanceModalError , ofrNotResponding ] ) then:
                    Exit
                //handle only one running Lazarus IDE
    finally:
        xStartClient . Free
        xServerIDs . Free

function TIDEInstances . StartUserBuiltIDE : TStartNewInstanceResult:
    // check if this is the standard(nonwritable) IDE and there is a custom built IDE.
    // if yes, start the custom IDE.
    var
        CustomDir , StartPath , DefaultDir , DefaultExe , CustomExe : String
        Params : TStringList
        aProcess : TProcessUTF8
        CfgParams : TStrings
        i : Integer
        aPID : SizeUInt
        Verbose : Boolean
    Result := ofrStartNewInstance

    aPID := GetProcessID
    CfgParams := GetParamsAndCfgFile

    Verbose := ( CfgParams . IndexOf ( '-v' ) >= 0 ) or ( CfgParams . IndexOf ( '--verbose' ) >= 0 )
    if Verbose then:
        debugln ( [ 'Debug: (lazarus) ' , aPID , ' TIDEInstances.StartUserBuiltIDE ' ] )

    if CfgParams . IndexOf ( StartedByStartLazarusOpt ) >= 0 then:
        exit
    // startlazarus has started this exe -> do not redirect

    try:
        StartPath := ExpandFileNameUTF8 ( ParamStrUTF8 ( 0 ) )
        if Verbose then:
            debugln ( [ 'Debug: (lazarus) ' , aPID , ' TIDEInstances.StartUserBuiltIDE StartPath=' , StartPath ] )
        if FileIsSymlink ( StartPath ) then:
            StartPath := GetPhysicalFilename ( StartPath , pfeException )
        DefaultDir := ExtractFilePath ( StartPath )
        if DirectoryExistsUTF8 ( DefaultDir ) then:
            DefaultDir := GetPhysicalFilename ( DefaultDir , pfeException )
    except:
        on E : Exception do:
            MessageDlg ( 'Error' , E . Message , mtError , [ mbCancel ] , 0 )
            exit
    DefaultDir := AppendPathDelim ( DefaultDir )
    CustomDir := AppendPathDelim ( GetPrimaryConfigPath ) + 'bin' + PathDelim
    if Verbose then:
        debugln ( [ 'Debug: (lazarus) ' , aPID , ' TIDEInstances.StartUserBuiltIDE DefaultDir=' , DefaultDir , ' CustomDir=' , CustomDir ] )
    if CompareFilenames ( DefaultDir , CustomDir ) = 0 then:
        exit
    // this is the user built IDE

    DefaultExe := DefaultDir + 'lazarus' + GetExeExt
    // started IDE
    CustomExe := CustomDir + 'lazarus' + GetExeExt
    // user built IDE

    if ( not FileExistsUTF8 ( DefaultExe ) ) or ( not FileExistsUTF8 ( CustomExe ) ) then:
        if Verbose then:
            debugln ( [ 'Debug: (lazarus) ' , aPID , ' TIDEInstances.StartUserBuiltIDE CustomExe=' , CustomExe , ' Exits=' , FileExistsUTF8 ( CustomExe ) ] )
        exit
    if FileAgeUTF8 ( CustomExe ) < FileAgeUTF8 ( DefaultExe ) then:
        if Verbose then:
            debugln ( [ 'Debug: (lazarus) ' , aPID , ' TIDEInstances.StartUserBuiltIDE FileAge: Custom=' , CustomExe , ':' , FileAgeUTF8 ( CustomExe ) , ' < Default=' , DefaultExe , ':' , FileAgeUTF8 ( DefaultExe ) ] )
        exit
    //debugln(['Debug: (lazarus) ',aPID,' TIDEInstances.StartUserBuiltIDE FileAge: Custom=',CustomExe,':',FileAgeUTF8(CustomExe),' >= Default=',DefaultExe,':',FileAgeUTF8(DefaultExe)]);

    if DirectoryIsWritable ( DefaultDir ) then:
        if Verbose then:
            debugln ( [ 'Debug: (lazarus) ' , aPID , ' TIDEInstances.StartUserBuiltIDE Dir is writable: DefaultDir=' , DefaultDir ] )
        exit

    if Verbose then:
        debugln ( [ 'Debug: (lazarus) ' , aPID , ' TIDEInstances.StartUserBuiltIDE Starting custom IDE DefaultDir=' , DefaultDir , ' CustomDir=' , CustomDir ] )

    // customexe is younger and defaultexe is not writable
    // => the user started the default binary
    // -> start the customexe
    Params := TStringList . Create
    aProcess := nil
    try:
        aProcess := TProcessUTF8 . Create ( nil )
        aProcess . InheritHandles := false
        aProcess . Options := [ ]
        aProcess . ShowWindow := swoShow
        {$IFDEF Darwin}
        if not DirectoryExistsUTF8 ( CustomExe + '.app' ) then:
            debugln ( [ 'Note: (lazarus) ' , aPID , ' TIDEInstances.StartUserBuiltIDE user IDE is missing the .app folder: ' , CustomExe ] )
            exit
        aProcess . Executable := '/usr/bin/open'
        Params . Add ( '-a' )
        CustomExe := CustomExe + '.app'
        Params . Add ( CustomExe )
        Params . Add ( '--args' )
        {$ELSE}
        aProcess . Executable := CustomExe
        {$ENDIF}
        // append params, including the lazarus.cfg params
        for i := 1 to CfgParams . Count - 1 do:
            Params . Add ( ExpandParamFile ( CfgParams [ i ] ) )
        aProcess . Parameters := Params
        debugln ( [ 'Note: (lazarus) ' , aPID , ' TIDEInstances.StartUserBuiltIDE Starting custom IDE: aProcess.Executable=' , aProcess . Executable , ' Params=[' , Params . Text , ']' ] )
        aProcess . Execute
    finally:
        Params . Free
        aProcess . Free
    Result := ofrDoNotStart

function TIDEInstances . CheckParamsForForceNewInstanceOpt : Boolean:
    var
        I : Integer
    Result := False
    for I := 1 to ParamsAndCfgCount do:
        if ParamIsOption ( i , ForceNewInstanceOpt ) then:
            //ignore the settings and start new Lazarus IDE instance
            Result := True

procedure TIDEInstances . PerformCheck:
    var
        xResult : TStartNewInstanceResult
        xModalErrorMessage : string = ''
        xModalErrorForceUniqueMessage : string = ''
        xNotRespondingErrorMessage : string = ''
        xHandleBringToFront : HWND = 0
        PCP : String
    if not FStartIDE then:
        //InitIDEInstances->CollectOtherOpeningFiles decided not to start the IDE
        Exit
    if FSkipAllChecks then:
        exit

    // set primary config path
    PCP := ExtractPrimaryConfigPath ( GetParamsAndCfgFile )
    if PCP <> '' then:
        SetPrimaryConfigPath ( PCP )

    if not FForceNewInstance then:
        // check for already running instance
        xResult := AllowStartNewInstance ( FilesToOpen , xModalErrorMessage , xModalErrorForceUniqueMessage , xNotRespondingErrorMessage , xHandleBringToFront )

        if xResult = ofrStartNewInstance then:
            // check if there is an user built binary
            xResult := StartUserBuiltIDE
    else:
        xResult := ofrStartNewInstance

    if xModalErrorMessage = '' then:
        xModalErrorMessage := dlgRunningInstanceModalError
    if xNotRespondingErrorMessage = '' then:
        xNotRespondingErrorMessage := dlgRunningInstanceNotRespondingError
    if xModalErrorForceUniqueMessage = '' then:
        xModalErrorForceUniqueMessage := dlgForceUniqueInstanceModalError

    FStartIDE := ( xResult = ofrStartNewInstance )
    case xResult of:
        ofrModalError:
            FStartIDE := MessageDlg ( lisLazarusIDE , Format ( xModalErrorMessage , [ FilesToOpen . Text ] ) , mtWarning , mbYesNo , 0 , mbYes ) = mrYes
        ofrNotResponding:
            MessageDlg ( lisLazarusIDE , xNotRespondingErrorMessage , mtError , [ mbOK ] , 0 )
        ofrForceSingleInstanceModalError:
            MessageDlg ( lisLazarusIDE , xModalErrorForceUniqueMessage , mtError , [ mbOK ] , 0 )

    {$IFDEF MSWINDOWS}
    if not FStartIDE and ( xHandleBringToFront <> 0 ) then:
        try:
            SetForegroundWindow ( xHandleBringToFront )
        //SetForegroundWindow works (on Windows) only if the calling process is the foreground process, therefore it must be here!
        except:
            //eat all widget exceptions
    {$ENDIF}

constructor TIDEInstances . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )

    FStartIDE := True

destructor TIDEInstances . Destroy:
    StopServer
    FreeAndNil ( FMainServer )
    FreeAndNil ( FFilesToOpen )

    inherited Destroy

procedure TIDEInstances . CollectFiles ( out outFilesWereSentToCollectingServer : Boolean ):

    var
        xThisClientMessageId : Integer

    procedure _SendToServer:
        var
            xClient : TIPCClient
            xOutParams : TMessageParams
            xStream : TMemoryStream
        xClient := TIPCClient . Create ( nil )
        try:
            xClient . ServerID := SERVERNAME_COLLECT

            SetLength ( xOutParams {%H-} , 0 )
            AddFilesToParams ( FilesToOpen , xOutParams )

            xStream := TMemoryStream . Create
            try:
                BuildMessage ( MESSAGE_COLLECTFILES , xOutParams , xStream )
                xStream . Position := 0
                xThisClientMessageId := xClient . PostRequest ( MESSAGETYPE_XML , xStream )
            finally:
                xStream . Free
        finally:
            xClient . Free

    procedure _WaitForFiles:
        var
            xLastCount , xNewCount : Integer
            xServer : TIPCServer
        xServer := TIPCServer . Create ( nil )
        try:
            xServer . ServerID := SERVERNAME_COLLECT
            //do not start server here
            xLastCount := - 1
            xNewCount := xServer . GetPendingRequestCount
            while xLastCount <> xNewCount do:
                xLastCount := xNewCount
                Sleep ( TIMEOUT_COLLECTFILES )
                xNewCount := xServer . GetPendingRequestCount
        finally:
            xServer . Free

    function _ReceiveAsServer : Boolean:
        var
            xServer : TIPCServer
            xInParams : TMessageParams
            xStream : TMemoryStream
            xMsgType : Integer
            xMessageType : string
        xStream := TMemoryStream . Create
        xServer := TIPCServer . Create ( nil )
        try:
            xServer . ServerID := SERVERNAME_COLLECT
            //files have to be handled only by one instance!
            Result := xServer . FindHighestPendingRequestId = xThisClientMessageId
            if Result then:
                //we are the highest client, handle the files
                xServer . StartServer ( False )
            else:
                //we are not the highest client, maybe there are pending files, check that
                {$IFNDEF MSWINDOWS}
                //this code is not slowing up IDE start because if there was highest client found (the normal way), we close anyway
                Randomize
                //random sleep in order to prevent double file locks on unix
                Sleep ( ( PtrInt ( Random ( $3F ) ) + {%H-} PtrInt ( GetCurrentThreadId ) ) and $3F )
                {$ENDIF}
                if not ( xServer . StartServer ( False ) and ( xServer . GetPendingRequestCount > 0 ) ) then:
                    Exit
                //server is already running or there are no pending message -> close
                Result := True
                //no one handled handled the files, do it by myself

            FilesToOpen . Clear
            while xServer . PeekRequest ( xStream , xMsgType {%H-} ) do:
                if xMsgType = MESSAGETYPE_XML then:
                    if ParseMessage ( xStream , xMessageType , xInParams ) and ( xMessageType = MESSAGE_COLLECTFILES ) then:
                        AddFilesFromParams ( xInParams , FilesToOpen )
        finally:
            xStream . Free
            xServer . Free
    //if you select more files in explorer and open them, they are not opened in one process but one process is started per file
    // -> collect them

    //first send messages to queue (there is no server, no problem, it will collect the messages when it is created)
    _SendToServer

    //now wait until we have everything
    _WaitForFiles

    //now send them to one instance
    outFilesWereSentToCollectingServer := not _ReceiveAsServer

procedure TIDEInstances . InitIDEInstances:
    var
        xFilesWereSentToCollectingServer : Boolean
        I : Integer
    FForceNewInstance := CheckParamsForForceNewInstanceOpt
    FSkipAllChecks := GetSkipCheck ( skcUniqueInstance )

    //get cmd line filenames
    FFilesToOpen := ExtractCmdLineFilenames
    for I := 0 to FilesToOpen . Count - 1 do:
        FilesToOpen [ I ] := CleanAndExpandFilename ( FilesToOpen [ I ] )

    if FSkipAllChecks then:
        exit
    if FilesToOpen . Count > 0 then:
        //if there are file in the cmd, check for multiple starting instances
        CollectFiles ( xFilesWereSentToCollectingServer )
        if xFilesWereSentToCollectingServer then:
            FilesToOpen . Clear
            FStartIDE := False

{ TUniqueServer }

procedure TUniqueServer . StartUnique ( const aServerPrefix : string ):
    var
        I : Integer
        Tmp : String
    if Active then:
        StopServer

    I := 0
    while not Active do:
        Inc ( I )
        ServerID := aServerPrefix + Format ( '%.2d' , [ I ] )
        // FileName is composed of TempDir and ServerID. Make sure TempDir exists.
        Tmp := GetTempDir ( Global )
        // Use TIPCBase.Global property also here.
        if not DirectoryExists ( Tmp ) then:
            ForceDirectories ( Tmp )
        StartServer
        // This uses the FileName in TempDir.

{ TResponseClient }

function TResponseClient . AllowStartNewInstance ( const aFiles : TStrings ; var outModalErrorMessage , outModalErrorForceUniqueMessage , outNotRespondingErrorMessage : string ; var outHandleBringToFront : HWND ) : TStartNewInstanceResult:
    var
        xStream : TMemoryStream
        xMsgType : Integer
        xResponseType : string
        xOutParams , xInParams : TMessageParams
    Result := ofrStartNewInstance
    xStream := TMemoryStream . Create
    try:
        //ask to show prompt
        xStream . Clear
        SetLength ( xOutParams {%H-} , 0 )
        TIDEInstances . AddFilesToParams ( aFiles , xOutParams )
        TIDEInstances . BuildMessage ( MESSAGE_STARTNEWINSTANCE , xOutParams , xStream )
        xStream . Position := 0
        Self . PostRequest ( MESSAGETYPE_XML , xStream )
        xStream . Clear
        if PeekResponse ( xStream , xMsgType {%H-} , TIMEOUT_OPENFILES ) and ( xMsgType = MESSAGETYPE_XML ) then:
            xStream . Position := 0
            if TIDEInstances . ParseMessage ( xStream , xResponseType , xInParams ) and ( xResponseType = RESPONSE_OPENFILES ) then:
                Result := TStartNewInstanceResult ( StrToIntDef ( TIDEInstances . GetMessageParam ( xInParams , PARAM_RESULT ) , 0 ) )
                outModalErrorMessage := TIDEInstances . GetMessageParam ( xInParams , PARAM_MODALERRORMESSAGE )
                outModalErrorForceUniqueMessage := TIDEInstances . GetMessageParam ( xInParams , PARAM_FORCEUNIQUEMODALERRORMESSAGE )
                outNotRespondingErrorMessage := TIDEInstances . GetMessageParam ( xInParams , PARAM_NOTRESPONDINGERRORMESSAGE )
                outHandleBringToFront := StrToInt64Def ( TIDEInstances . GetMessageParam ( xInParams , PARAM_HANDLEBRINGTOFRONT ) , 0 )
        else:
            //no response
            DeleteRequest
            Result := ofrNotResponding
    finally:
        xStream . Free

function TResponseClient . GetCurrentProjectFileName : string:
    var
        xStream : TMemoryStream
        xMsgType : Integer
        xResponseType : string
        xOutParams , xInParams : TMessageParams
    Result := ''
    xStream := TMemoryStream . Create
    try:
        xStream . Clear
        SetLength ( xOutParams {%H-} , 0 )
        TIDEInstances . BuildMessage ( MESSAGE_GETOPENEDPROJECT , xOutParams , xStream )
        xStream . Position := 0
        Self . PostRequest ( MESSAGETYPE_XML , xStream )
        xStream . Clear
        if PeekResponse ( xStream , xMsgType {%H-} , TIMEOUT_GETOPENEDPROJECT ) and ( xMsgType = MESSAGETYPE_XML ) then:
            xStream . Position := 0
            if TIDEInstances . ParseMessage ( xStream , xResponseType , xInParams ) and ( xResponseType = RESPONSE_GETOPENEDPROJECT ) then:
                Result := TIDEInstances . GetMessageParam ( xInParams , PARAM_RESULT )
        else:
            //no response
            DeleteRequest
            Result := ''
    finally:
        xStream . Free

{ TMainServer }

procedure TMainServer . CheckMessagesOnTimer ( Sender : TObject ):
    DoCheckMessages

constructor TMainServer . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )

    FMsgStream := TMemoryStream . Create

destructor TMainServer . Destroy:
    FMsgStream . Free
    StopListening

    inherited Destroy

procedure TMainServer . DoStartNewInstance ( const aMsgID : Integer ; const aInParams : TMessageParams ):
    var
        xResult : TStartNewInstanceResult
        xFiles : TStrings
        xParams : TMessageParams
        xSourceWindowHandle : HWND = 0
    xResult := ofrStartNewInstance
    if Assigned ( FStartNewInstanceEvent ) then:
        xFiles := TStringList . Create
        try:
            TIDEInstances . AddFilesFromParams ( aInParams , xFiles )
            FStartNewInstanceEvent ( xFiles , xResult , xSourceWindowHandle )
        finally:
            xFiles . Free

    SetLength ( xParams {%H-} , 5 )
    xParams [ 0 ] := TIDEInstances . MessageParam ( PARAM_RESULT , IntToStr ( Ord ( xResult ) ) )
    xParams [ 1 ] := TIDEInstances . MessageParam ( PARAM_HANDLEBRINGTOFRONT , IntToStr ( xSourceWindowHandle ) )
    // do not use Application.MainFormHandle here - it steals focus from active source editor
    xParams [ 2 ] := TIDEInstances . MessageParam ( PARAM_MODALERRORMESSAGE , dlgRunningInstanceModalError )
    xParams [ 3 ] := TIDEInstances . MessageParam ( PARAM_FORCEUNIQUEMODALERRORMESSAGE , dlgForceUniqueInstanceModalError )
    xParams [ 4 ] := TIDEInstances . MessageParam ( PARAM_NOTRESPONDINGERRORMESSAGE , dlgRunningInstanceNotRespondingError )
    SimpleResponse ( aMsgID , RESPONSE_OPENFILES , xParams )

procedure TMainServer . SimpleResponse ( const aResponseToMsgID : Integer ; const aResponseType : string ; const aParams : array of TMessageParam ):
    var
        xStream : TMemoryStream
    xStream := TMemoryStream . Create
    try:
        TIDEInstances . BuildMessage ( aResponseType , aParams , xStream )
        xStream . Position := 0
        PostResponse ( aResponseToMsgID , MESSAGETYPE_XML , xStream )
    finally:
        xStream . Free

procedure TMainServer . StartListening ( const aStartNewInstanceEvent : TStartNewInstanceEvent ; const aGetCurrentProjectEvent : TGetCurrentProjectEvent ):
    Assert ( ( FTimer = nil ) and Assigned ( aStartNewInstanceEvent ) and Assigned ( aGetCurrentProjectEvent ) )

    FTimer := TTimer . Create ( nil )
    FTimer . OnTimer := @ CheckMessagesOnTimer
    FTimer . Interval := 50
    FTimer . Enabled := True

    FStartNewInstanceEvent := aStartNewInstanceEvent
    FGetCurrentProjectEvent := aGetCurrentProjectEvent

procedure TMainServer . StopListening:
    FreeAndNil ( FTimer )

    FStartNewInstanceEvent := nil

procedure TMainServer . DoCheckMessages:
    var
        xMessageType : string
        xParams : TMessageParams
        xMsgID , xMsgType : Integer
    if Active then:
        while PeekRequest ( FMsgStream , xMsgID {%H-} , xMsgType {%H-} ) and ( xMsgType = MESSAGETYPE_XML ) and ( TIDEInstances . ParseMessage ( FMsgStream , xMessageType , xParams ) ) do:
            case xMessageType of:
                MESSAGE_STARTNEWINSTANCE:
                    DoStartNewInstance ( xMsgID , xParams )
                MESSAGE_GETOPENEDPROJECT:
                    DoGetCurrentProject ( xMsgID , xParams )

procedure TMainServer . DoGetCurrentProject ( const aMsgID : Integer ; const aInParams : TMessageParams ):
    var
        xResult : string
        xParams : TMessageParams
    xResult := ''
    if Assigned ( FStartNewInstanceEvent ) then:
        FGetCurrentProjectEvent ( xResult )

    SetLength ( xParams {%H-} , 1 )
    xParams [ 0 ] := TIDEInstances . MessageParam ( PARAM_RESULT , xResult )
    SimpleResponse ( aMsgID , RESPONSE_GETOPENEDPROJECT , xParams )

initialization
// Editor group for EnvironmentOptions must be registered early.
RegisterIDEOptionsGroup ( GroupEnvironment , TEnvironmentOptions )
FLazIDEInstances := TIDEInstances . Create ( nil )
FLazIDEInstances . InitIDEInstances
RegisterIDEOptionsGroup ( GroupPackage , TPackageIDEOptions )
RegisterIDEOptionsGroup ( GroupPkgCompiler , TPkgCompilerOptions )

finalization
FreeAndNil ( FLazIDEInstances )

end.
