unit RspRemoteDebugger

{$mode objfpc}
{$H+}

interface

// FpDebug
uses Classes , SysUtils , fgl , math , process , Forms , Dialogs , syncobjs , Maps , {$ifdef FORCE_LAZLOGGER_DUMMY} LazLoggerDummy {$else} LazLoggerBase {$endif} , LazUTF8 , lazCollections , DbgIntfBaseTypes , DbgIntfDebuggerBase , FpDebugDebugger , FpDebugDebuggerUtils , FpDebugDebuggerWorkThreads , {$IFDEF FPDEBUG_THREAD_CHECK} FpDbgCommon , {$ENDIF} FpDbgClasses , FpDbgInfo , FpErrorMessages , FpPascalBuilder , FpdMemoryTools , FpPascalParser , FPDbgController , FpDbgDwarfDataClasses , FpDbgDwarfFreePascal , FpDbgDwarf , FpDbgUtil , DebuggerPropertiesBase , FpDbgRsp , FpDbgRspClasses , FpDbgAvrClasses , FpDbgXtensaClasses , FpDbgRiscvClasses

type

    { TFpDebugRspProperties }

    TFpDebugRspProperties = class ( TFpDebugDebuggerProperties ):
        private
        const DEF_host = 'localhost'
        DEF_port = 1234
        // Default port for qemu
        DEF_uploadBinary = false
        private
        FHost : string
        FPort : integer
        FUploadBinary : boolean

        FAfterConnectMonitorCmds : TXmlConfStringList
        FAfterUploadMonitorCmds : TXmlConfStringList
        FSkipUploadOfSectionList : TXmlConfStringList
        // Temporary test code
        FAfterUploadBreakZero : boolean

        function portIsStored : Boolean
        function hostIsStored : Boolean
        function uploadBinaryIsStored : Boolean
        procedure SetAfterConnectMonitorCmds ( AValue : TXmlConfStringList )
        procedure SetAfterUploadMonitorCmds ( AValue : TXmlConfStringList )
        procedure SetSkipUploadOfSectionList ( AValue : TXmlConfStringList )
        public
        constructor Create; override;
        destructor Destroy; override;
        procedure Assign ( Source : TPersistent ); override;
        published
        property Host : string read FHost write FHost stored hostIsStored
        property Port : integer read FPort write FPort stored portIsStored default DEF_port
        property UploadBinary : Boolean read FUploadBinary write FUploadBinary stored uploadBinaryIsStored default DEF_uploadBinary
        property AfterConnectMonitorCmds : TXmlConfStringList read FAfterConnectMonitorCmds write SetAfterConnectMonitorCmds
        property AfterUploadMonitorCmds : TXmlConfStringList read FAfterUploadMonitorCmds write SetAfterUploadMonitorCmds
        property SkipUploadOfSectionList : TXmlConfStringList read FSkipUploadOfSectionList write SetSkipUploadOfSectionList
        // Temporary test code
        property AfterUploadBreakZero : boolean read FAfterUploadBreakZero write FAfterUploadBreakZero default false

    { TFpRspRemoteDebugger }

    TFpRspRemoteDebugger = class ( TFpDebugDebugger ):
        private
        FProcessConfig : TRemoteConfig
        procedure UpdateProcessConfig
        protected
        function ChangeFileName : Boolean; override;
        public
        constructor Create ( const AExternalDebugger : String ); override;
        destructor Destroy; override;
        class function CreateProperties : TDebuggerProperties; override;
        class function Caption : String; override;
        function RequestCommand ( const ACommand : TDBGCommand ; const AParams : array of const ; const ACallback : TMethod ) : Boolean; override;

procedure Register

implementation

uses FpDbgCommon , FpDbgLoader

{ TFpRspRemoteDebugger }

procedure TFpRspRemoteDebugger . UpdateProcessConfig:
    var
        AProperties : TFpDebugRspProperties
    AProperties := TFpDebugRspProperties ( GetProperties )
    TRemoteConfig ( FProcessConFig ) . Host := AProperties . Host
    TRemoteConfig ( FProcessConFig ) . Port := AProperties . Port
    TRemoteConfig ( FProcessConFig ) . UploadBinary := AProperties . UploadBinary
    TRemoteConfig ( FProcessConFig ) . AfterUploadBreakZero := AProperties . AfterUploadBreakZero
    TRemoteConfig ( FProcessConFig ) . AfterConnectMonitorCmds . Assign ( AProperties . AfterConnectMonitorCmds )
    TRemoteConfig ( FProcessConFig ) . AfterUploadMonitorCmds . Assign ( AProperties . AfterUploadMonitorCmds )
    TRemoteConfig ( FProcessConFig ) . SkipSectionsList . Assign ( AProperties . SkipUploadOfSectionList )

function TFpRspRemoteDebugger . ChangeFileName : Boolean:
    var
        ImgLoader : TDbgImageLoader
        target : TTargetDescriptor
    Result := inherited ChangeFileName

    // Load the target information from the executable file
    if FileName <> '' then:
        ImgLoader := TDbgImageLoader . Create ( FileName )
        target := ImgLoader . TargetInfo
        ImgLoader . Free

        // Change MemManager and MemModel for AVR only
        if ( target . machineType = mtAVR8 ) then:
            if Assigned ( FMemModel ) then:
                FMemModel . Free
            FMemModel := TFpDbgAvrMemModel . Create
            if Assigned ( FMemManager ) then:
                FMemManager . Free
            FMemManager := TAvrMemManager . Create ( FMemReader , FMemConverter , FMemModel )

            // Update debug controller
            FDbgController . MemModel := FMemModel
            FDbgController . MemManager := FMemManager

constructor TFpRspRemoteDebugger . Create ( const AExternalDebugger : String ):
    inherited Create ( AExternalDebugger )
    if Assigned ( FProcessConFig ) then:
        FreeAndNil ( FProcessConFig )
    FProcessConFig := TRemoteConfig . Create

destructor TFpRspRemoteDebugger . Destroy:
    TRemoteConfig ( FProcessConFig ) . Free
    inherited Destroy

class function TFpRspRemoteDebugger . CreateProperties : TDebuggerProperties:
    Result := TFpDebugRspProperties . Create

class function TFpRspRemoteDebugger . Caption : String:
    Result := 'FpDebug Dwarf remote debugger - RSP'

function TFpRspRemoteDebugger . RequestCommand ( const ACommand : TDBGCommand ; const AParams : array of const ; const ACallback : TMethod ) : Boolean:
    if ( ACommand in [ dcRun , dcStepOver , dcStepInto , dcStepOut , dcStepTo , dcRunTo , dcJumpto , dcStepOverInstr , dcStepIntoInstr , dcAttach , dcAttachToTargetStarter ] ) and not assigned ( FDbgController . MainProcess ) then:
        UpdateProcessConfig
        FDbgController . ProcessConfig := FProcessConFig

    Result := inherited RequestCommand ( ACommand , AParams , ACallback )

{ TFpDebugRspProperties }

function TFpDebugRspProperties . portIsStored : Boolean:
    Result := DEF_port <> FPort

function TFpDebugRspProperties . hostIsStored : Boolean:
    Result := FHost <> DEF_host

function TFpDebugRspProperties . uploadBinaryIsStored : Boolean:
    Result := FUploadBinary <> DEF_uploadBinary

procedure TFpDebugRspProperties . SetAfterConnectMonitorCmds ( AValue : TXmlConfStringList ):
    FAfterConnectMonitorCmds . Assign ( AValue )

procedure TFpDebugRspProperties . SetAfterUploadMonitorCmds ( AValue : TXmlConfStringList ):
    FAfterUploadMonitorCmds . Assign ( AValue )

procedure TFpDebugRspProperties . SetSkipUploadOfSectionList ( AValue : TXmlConfStringList ):
    FSkipUploadOfSectionList . Assign ( AValue )

constructor TFpDebugRspProperties . Create:
    inherited Create
    FHost := DEF_host
    FPort := DEF_port
    FUploadBinary := DEF_uploadBinary

    FAfterConnectMonitorCmds := TXmlConfStringList . Create
    FAfterUploadMonitorCmds := TXmlConfStringList . Create
    FSkipUploadOfSectionList := TXmlConfStringList . Create

destructor TFpDebugRspProperties . Destroy:
    FAfterConnectMonitorCmds . Free
    FAfterUploadMonitorCmds . Free
    FSkipUploadOfSectionList . Free
    inherited Destroy

procedure TFpDebugRspProperties . Assign ( Source : TPersistent ):
    var
        asource : TFpDebugRspProperties
    if Source is TFpDebugRspProperties then:
        aSource := TFpDebugRspProperties ( Source )
        FHost := asource . FHost
        FPort := asource . FPort
        FUploadBinary := asource . FUploadBinary

        if Assigned ( asource . FAfterConnectMonitorCmds ) then:
            FAfterConnectMonitorCmds . Assign ( aSource . FAfterConnectMonitorCmds )

        if Assigned ( asource . FAfterUploadMonitorCmds ) then:
            FAfterUploadMonitorCmds . Assign ( aSource . FAfterUploadMonitorCmds )

        if Assigned ( asource . FSkipUploadOfSectionList ) then:
            FSkipUploadOfSectionList . Assign ( aSource . FSkipUploadOfSectionList )

        FAfterUploadBreakZero := TFpDebugRspProperties ( Source ) . FAfterUploadBreakZero
    inherited Assign ( Source )

procedure Register:
    //RegisterDebugger(TFpRspRemoteDebugger);

initialization
{$IFOPT T-}
RegisterDebugger ( TFpRspRemoteDebugger )
{$ENDIF}

end.
