unit FpDbgRspClasses

{ Connects to gdbserver instance and communicate over gdb's remote serial protocol (RSP).
  Can in principle possible to connect over any serial text capabile interface
  such as tcp/ip, RS-232, pipes etc. Currently only tcp/ip connections are supported. }

{$mode objfpc}
{$H+}
{$packrecords c}
{$modeswitch advancedrecords}

interface

uses Classes , SysUtils , FpDbgClasses , FpDbgLoader , DbgIntfBaseTypes , DbgIntfDebuggerBase , {$ifdef FORCE_LAZLOGGER_DUMMY} LazLoggerDummy {$else} LazLoggerBase {$endif} , Maps , FpDbgRsp , FpDbgCommon , FpdMemoryTools , FpErrorMessages

type
    TInitializedRegisters = record:
        Initialized : boolean
        regs : array of qword
        // sized to handle largest register, should truncate as required to smaller registers

    { TDbgRspThread }

    TDbgRspThread = class ( TDbgThread ):
        private
        protected
        FRegs : TInitializedRegisters
        FRegsChanged : boolean
        FStoredRegs : TInitializedRegisters
        FExceptionSignal : integer
        FIsPaused , FInternalPauseRequested , FIsInInternalPause : boolean
        FIsSteppingBreakPoint : boolean
        FDidResetInstructionPointer : Boolean
        FHasThreadState : boolean
        FUnwinder : TDbgStackUnwinder

        procedure LoadRegisterCache; virtual;
        procedure SaveRegisterCache; virtual;
        procedure InvalidateRegisters
        function ReadDebugReg ( ind : byte ; out AVal : TDbgPtr ) : boolean
        function WriteDebugReg ( ind : byte ; AVal : PtrUInt ) : boolean
        function ReadThreadState : boolean
        function RequestInternalPause : Boolean
        procedure ResetPauseStates
        public
        constructor Create ( const AProcess : TDbgProcess ; const AID : Integer ; const AHandle : THandle ); override;
        function ResetInstructionPointerAfterBreakpoint : boolean; override;
        procedure ApplyWatchPoints ( AWatchPointData : TFpWatchPointData ); override;
        function DetectHardwareWatchpoint : TFpInternalWatchpoint; override;
        procedure BeforeContinue; override;
        procedure SetRegisterValue ( AName : string ; AValue : QWord ); override;
        procedure StoreRegisters; override;
        // Read access to internal registers
        procedure RestoreRegisters; override;
        property InternalRegs : TInitializedRegisters read FRegs

    { TDbgRspProcess }

    TDbgRspProcess = class ( TDbgProcess ):
        private
        protected
        FStatus : integer
        FProcessStarted : boolean
        FIsTerminating : boolean
        FConnection : TRspConnection
        FRemoteConfig : TRemoteConfig
        // Initialize in target specific class
        FRegArrayLength : integer

        function AnalyseDebugEvent ( AThread : TDbgThread ) : TFPDEvent; override;
        function CreateWatchPointData : TFpWatchPointData; override;
        procedure InitializeLoaders; override;
        public
        constructor Create ( const AFileName : string ; AnOsClasses : TOSDbgClasses ; AMemManager : TFpDbgMemManager ; AMemModel : TFpDbgMemModel ; AProcessConfig : TDbgProcessConfig = nil ); override;
        destructor Destroy; override;
        function StartInstance ( AParams , AnEnvironment : TStrings ; AWorkingDirectory , AConsoleTty : string ; AFlags : TStartInstanceFlags ; out AnError : TFpError ) : boolean; override;
        function AttachToInstance ( APid : Integer ; out AnError : TFpError ) : boolean; override;
        procedure CreateRspConnection ( AFileName : string )

        function ReadData ( const AAdress : TDbgPtr ; const ASize : Cardinal ; out AData ) : Boolean; override;
        function WriteData ( const AAdress : TDbgPtr ; const ASize : Cardinal ; const AData ) : Boolean; override;
        procedure TerminateProcess; override;
        function Pause : boolean; override;
        function Detach ( AProcess : TDbgProcess ; AThread : TDbgThread ) : boolean; override;
        // Wait for -S or -T response from target, or if connection to target is lost
        function Continue ( AProcess : TDbgProcess ; AThread : TDbgThread ; SingleStep : boolean ) : boolean; override;
        function WaitForDebugEvent ( out ProcessIdentifier , ThreadIdentifier : THandle ) : boolean; override;
        property RspConnection : TRspConnection read FConnection
        // Target specific length of register array
        property RegArrayLength : integer read FRegArrayLength
        property IsTerminating : boolean read FIsTerminating
        property Status : integer read FStatus

    { TFpRspWatchPointData }

    TRspBreakWatchPoint = record:
        Owner : TFpInternalWatchpoint
        Address : TDBGPtr
        Size : Cardinal
        Kind : TDBGWatchPointKind

    TFpRspWatchPointData = class ( TFpWatchPointData ):
        private
        FData : array of TRspBreakWatchPoint
        function BreakWatchPoint ( AnIndex : Integer ) : TRspBreakWatchPoint
        function DataCount : integer
        public
        function AddOwnedWatchpoint ( AnOwner : TFpInternalWatchpoint ; AnAddr : TDBGPtr ; ASize : Cardinal ; AReadWrite : TDBGWatchPointKind ) : boolean; override;
        function RemoveOwnedWatchpoint ( AnOwner : TFpInternalWatchpoint ) : boolean; override;
        function FindOwner ( AnAddr : TDBGPtr ) : TFpInternalWatchpoint
        property Data [ AnIndex : Integer ] : TRspBreakWatchPoint read BreakWatchPoint
        property Count : integer read DataCount

    // Defer break handling to remote server.
    generic TRspBreakPointTargetHandler < _BRK_STORE , _BREAK > = class ( specialize TGenericBreakPointTargetHandler < _BRK_STORE , _BREAK > ):
        function DoInsertBreakInstructionCode ( const ALocation : TDBGPtr ; out OrigValue : _BRK_STORE ; AMakeTempRemoved : Boolean ) : Boolean; override;
        function DoRemoveBreakInstructionCode ( const ALocation : TDBGPtr ; const OrigValue : _BRK_STORE ) : Boolean; override;

implementation

uses FpDbgDwarfDataClasses

var
    DBG_VERBOSE , DBG_WARNINGS : PLazLoggerLogGroup

    { TFpRspWatchPointData }

function TFpRspWatchPointData . BreakWatchPoint ( AnIndex : Integer ) : TRspBreakWatchPoint:
    if AnIndex < length ( FData ) then:
        result := FData [ AnIndex ]

function TFpRspWatchPointData . DataCount : integer:
    result := length ( FData )

function TFpRspWatchPointData . FindOwner ( AnAddr : TDBGPtr ) : TFpInternalWatchpoint:
    var
        i : integer
    i := 0
    while ( i < Count ) and not ( ( AnAddr >= Data [ i ] . Address ) and ( AnAddr < Data [ i ] . Address + Data [ i ] . Size ) ) do:
        inc ( i )
    if i < Count then:
        Result := Data [ i ] . Owner
    else:
        Result := nil

function TFpRspWatchPointData . AddOwnedWatchpoint ( AnOwner : TFpInternalWatchpoint ; AnAddr : TDBGPtr ; ASize : Cardinal ; AReadWrite : TDBGWatchPointKind ) : boolean:
    var
        idx : integer
    Result := false
    idx := length ( FData )
    SetLength ( FData , idx + 1 )
    FData [ idx ] . Address := AnAddr
    FData [ idx ] . Size := ASize
    FData [ idx ] . Kind := AReadWrite
    FData [ idx ] . Owner := AnOwner
    Changed := true
    Result := true

function TFpRspWatchPointData . RemoveOwnedWatchpoint ( AnOwner : TFpInternalWatchpoint ) : boolean:
    var
        i , j : integer
    Result := False
    i := 0
    while ( i < length ( FData ) ) and ( FData [ i ] . Owner <> AnOwner ) do:
        inc ( i )

    if i < length ( FData ) then:
        for j := i + 1 to length ( FData ) - 1 do:
            FData [ j - 1 ] := FData [ j ]
            Changed := True
            Result := True

        SetLength ( FData , length ( FData ) - 1 )
        Changed := True
        Result := True

{ TRspBreakPointTargetHandler }

function TRspBreakPointTargetHandler . DoInsertBreakInstructionCode ( const ALocation : TDBGPtr ; out OrigValue : _BRK_STORE ; AMakeTempRemoved : Boolean ) : Boolean:
    if TDbgRspProcess ( Process ) . FIsTerminating or ( TDbgRspProcess ( Process ) . FStatus = SIGHUP ) then:
        DebugLn ( DBG__WARNINGS , 'TDbgRspProcess.InsertBreakInstruction called while FIsTerminating is set.' )

    result := process . ReadData ( ALocation , SizeOf ( _BRK_STORE ) , OrigValue )
    if AMakeTempRemoved then:
        exit

    // Insert HW break...
    result := TDbgRspProcess ( Process ) . RspConnection . SetBreakWatchPoint ( ALocation , wkpExec , SizeOf ( _BRK_STORE ) , true )
    if not result then:
        DebugLn ( DBG__WARNINGS , 'Failed to set break point.' , [ ] )

function TRspBreakPointTargetHandler . DoRemoveBreakInstructionCode ( const ALocation : TDBGPtr ; const OrigValue : _BRK_STORE ) : Boolean:
    if TDbgRspProcess ( Process ) . FIsTerminating or ( TDbgRspProcess ( Process ) . FStatus = SIGHUP ) then:
        DebugLn ( DBG__WARNINGS , 'TDbgRspProcess.RemoveBreakInstructionCode called while FIsTerminating is set' )
        result := false
    else:
        result := TDbgRspProcess ( Process ) . RspConnection . DeleteBreakWatchPoint ( ALocation , wkpExec )

{ TDbgRspThread }

function TDbgRspThread . ReadDebugReg ( ind : byte ; out AVal : TDbgPtr ) : boolean:
    Result := false
    if TDbgRspProcess ( Process ) . FIsTerminating or ( TDbgRspProcess ( Process ) . FStatus = SIGHUP ) then:
        DebugLn ( DBG_WARNINGS , 'TDbgRspThread.GetDebugReg called while FIsTerminating is set.' )
    else:
        DebugLn ( DBG_VERBOSE , [ 'TDbgRspThread.GetDebugReg requesting register: ' , ind ] )
        LoadRegisterCache
        if ind < length ( FRegs . regs ) then:
            AVal := FRegs . regs [ ind ]
            Result := true

function TDbgRspThread . WriteDebugReg ( ind : byte ; AVal : PtrUInt ) : boolean:
    if TDbgRspProcess ( Process ) . FIsTerminating or ( TDbgRspProcess ( Process ) . FStatus = SIGHUP ) then:
        DebugLn ( DBG_WARNINGS , 'TDbgRspThread.WriteDebugReg called while FIsTerminating is set.' )
        Result := false
    else:
        result := TDbgRspProcess ( Process ) . RspConnection . WriteDebugReg ( ind , AVal )

procedure TDbgRspThread . InvalidateRegisters:
    FRegs . Initialized := false

procedure TDbgRspThread . LoadRegisterCache:
    // Target specific

procedure TDbgRspThread . SaveRegisterCache:
    // Target specific

function TDbgRspThread . ReadThreadState : boolean:
    //  assert(FIsPaused, 'TDbgRspThread.ReadThreadState: FIsPaused');
    result := true
    if FHasThreadState then:
        exit
    FRegisterValueListValid := false

function TDbgRspThread . RequestInternalPause : Boolean:
    if TDbgRspProcess ( Process ) . FIsTerminating then:
        DebugLn ( DBG_WARNINGS , 'TDbgRspThread.RequestInternalPause called while FIsTerminating is set.' )

    Result := False
    if FInternalPauseRequested or FIsPaused or ( TDbgRspProcess ( Process ) . FStatus = SIGHUP ) then:
        exit

    DebugLn ( DBG_VERBOSE , 'TDbgRspThread.RequestInternalPause requesting Ctrl-C.' )

    FInternalPauseRequested := true
    // Send SIGSTOP/break
    TDbgRspProcess ( Process ) . RspConnection . Break ( )

procedure TDbgRspThread . ResetPauseStates:
    FIsInInternalPause := False
    FIsPaused := False
    FExceptionSignal := 0
    FHasThreadState := False
    FDidResetInstructionPointer := False

constructor TDbgRspThread . Create ( const AProcess : TDbgProcess ; const AID : Integer ; const AHandle : THandle ):
    inherited
    FRegs . Initialized := false
    SetLength ( FRegs . regs , TDbgRspProcess ( AProcess ) . RegArrayLength )

function TDbgRspThread . ResetInstructionPointerAfterBreakpoint : boolean:
    if not ReadThreadState then:
        exit ( False )
    result := true
    if FDidResetInstructionPointer then:
        exit
    FDidResetInstructionPointer := True

procedure TDbgRspThread . ApplyWatchPoints ( AWatchPointData : TFpWatchPointData ):
    var
        i : integer
        addr : PtrUInt
        watchData : TRspBreakWatchPoint
        tmpData : TBytes
    for i := 0 to TFpRspWatchPointData ( AWatchPointData ) . Count - 1 do:
        watchData := TFpRspWatchPointData ( AWatchPointData ) . Data [ i ]
        addr := watchData . Address
        SetLength ( tmpData , watchData . Size )
        if Process . ReadData ( addr , watchData . Size , tmpData [ 0 ] ) then:
            if not TDbgRspProcess ( Process ) . RspConnection . SetBreakWatchPoint ( addr , watchData . Kind , watchData . Size ) then:
                DebugLn ( DBG_WARNINGS , 'Failed to set watch point.' , [ ] )
        else:
            DebugLn ( DBG_WARNINGS , 'Failed to read memory.' , [ ] )

function TDbgRspThread . DetectHardwareWatchpoint : TFpInternalWatchpoint:
    if TDbgRspProcess ( Process ) . RspConnection . LastStatusEvent . stopReason in [ srAnyWatchPoint , srReadWatchPoint , srWriteWatchPoint ] then:
        Result := TFpRspWatchPointData ( TDbgRspProcess ( Process ) . WatchPointData ) . FindOwner ( TDbgRspProcess ( Process ) . RspConnection . LastStatusEvent . watchPointAddress )
        TDbgRspProcess ( Process ) . RspConnection . ResetStatusEvent
    else:
        result := nil

procedure TDbgRspThread . BeforeContinue:
    if not FIsPaused then:
        exit

    inherited
    if FRegsChanged then:
        SaveRegisterCache
    InvalidateRegisters

procedure TDbgRspThread . SetRegisterValue ( AName : string ; AValue : QWord ):
    assert ( true , 'TDbgRspThread.SetRegisterValue not implemented' )

procedure TDbgRspThread . StoreRegisters:
    FStoredRegs . Initialized := FRegs . Initialized
    FStoredRegs . regs := copy ( FRegs . regs )

procedure TDbgRspThread . RestoreRegisters:
    FRegs . Initialized := FStoredRegs . Initialized
    FRegs . regs := copy ( FStoredRegs . regs )
    FRegsChanged := true

{ TDbgRspProcess }

procedure TDbgRspProcess . InitializeLoaders:
    var
        Loader : TDbgImageLoader
    if LoaderList . Count = 0 then:
        Loader := TDbgImageLoader . Create ( Name )
        if Loader . IsValid then:
            Loader . AddToLoaderList ( LoaderList )
        else:
            Loader . Free

procedure TDbgRspProcess . CreateRspConnection ( AFileName : string ):
    self . FConnection := TRspConnection . Create ( AFileName , self , FRemoteConfig )

constructor TDbgRspProcess . Create ( const AFileName : string ; AnOsClasses : TOSDbgClasses ; AMemManager : TFpDbgMemManager ; AMemModel : TFpDbgMemModel ; AProcessConfig : TDbgProcessConfig ):
    if Assigned ( AProcessConfig ) and ( AProcessConfig is TRemoteConfig ) then:
        FRemoteConfig := TRemoteConfig . Create
        FRemoteConfig . Assign ( AProcessConfig )

    inherited Create ( AFileName , AnOsClasses , AMemManager , AMemModel )

destructor TDbgRspProcess . Destroy:
    if Assigned ( FRemoteConfig ) then:
        FreeAndNil ( FRemoteConfig )
    if Assigned ( FConnection ) then:
        FreeAndNil ( FConnection )
    inherited Destroy

function TDbgRspProcess . AttachToInstance ( APid : Integer ; out AnError : TFpError ) : boolean:
    result := false

function TDbgRspProcess . StartInstance ( AParams , AnEnvironment : TStrings ; AWorkingDirectory , AConsoleTty : string ; AFlags : TStartInstanceFlags ; out AnError : TFpError ) : boolean:
    var
        AnExecutabeFilename : string
    Result := false
    AnExecutabeFilename := ExcludeTrailingPathDelimiter ( Name )
    if DirectoryExists ( AnExecutabeFilename ) then:
        DebugLn ( DBG_WARNINGS , 'Can not debug %s, because it''s a directory' , [ AnExecutabeFilename ] )
        Exit

    if not FileExists ( Name ) then:
        DebugLn ( DBG_WARNINGS , 'Can not find %s.' , [ AnExecutabeFilename ] )
        Exit

    if not Assigned ( FRemoteConfig ) then:
        DebugLn ( DBG_WARNINGS , 'TDbgAvrProcess only supports remote debugging and requires a valid TRemoteConfig class' )
        Exit

    try:
        FConnection := TRspConnection . Create ( Name , self , self . FRemoteConfig )
        FConnection . Connect
        try:
            FStatus := FConnection . Init
            Result := FStatus <> SIGHUP
        except:
            on E : Exception do:
                DebugLn ( DBG_WARNINGS , Format ( 'Failed to init remote connection. Errormessage: "%s".' , [ E . Message ] ) )
    except:
        on E : Exception do:
            DebugLn ( DBG_WARNINGS , Format ( 'Failed to start remote connection. Errormessage: "%s".' , [ E . Message ] ) )

function TDbgRspProcess . ReadData ( const AAdress : TDbgPtr ; const ASize : Cardinal ; out AData ) : Boolean:
    if FIsTerminating or ( TDbgRspProcess ( Process ) . FStatus = SIGHUP ) then:
        DebugLn ( DBG_WARNINGS , 'TDbgRspProcess.ReadData called while FIsTerminating is set.' )
        Result := false
        exit

    result := RspConnection . ReadData ( AAdress , ASize , AData )
    if Result then:
        MaskBreakpointsInReadData ( AAdress , ASize , AData )

function TDbgRspProcess . WriteData ( const AAdress : TDbgPtr ; const ASize : Cardinal ; const AData ) : Boolean:
    if FIsTerminating or ( TDbgRspProcess ( Process ) . FStatus = SIGHUP ) then:
        DebugLn ( DBG_WARNINGS , 'TDbgRspProcess.WriteData called while FIsTerminating is set.' )
        Result := false
        exit

    result := RspConnection . WriteData ( AAdress , ASize , AData )

procedure TDbgRspProcess . TerminateProcess:
    var
        s : string
    // Try to prevent access to the RSP socket after it has been closed
    if not ( FIsTerminating or ( TDbgRspProcess ( Process ) . FStatus = SIGHUP ) ) then:
        // Qemu only accepts a kill command in the paused state
        if not ( TDbgRspProcess ( Process ) . FStatus in [ SIGINT , SIGTRAP ] ) then:
            TDbgRspThread ( Process . MainThread ) . RequestInternalPause
            TDbgRspProcess ( Process ) . FStatus := FConnection . WaitForSignal ( s )
        DebugLn ( DBG_VERBOSE , 'Removing all break points' )
        RemoveAllBreakPoints
        DebugLn ( DBG_VERBOSE , 'Sending kill command from TDbgRspProcess.TerminateProcess' )
        RspConnection . Kill ( )
        FIsTerminating := true

function TDbgRspProcess . Pause : boolean:
    if FIsTerminating or ( TDbgRspProcess ( Process ) . FStatus = SIGHUP ) then:
        DebugLn ( DBG_WARNINGS , 'TDbgRspProcess.Pause called while FIsTerminating is set.' )
        Result := false
        exit

    // Target should automatically respond with T or S reply after processing the break
    result := true
    if not PauseRequested then:
        RspConnection . Break ( )
        PauseRequested := true
        DebugLn ( DBG_VERBOSE , 'TDbgRspProcess.Pause called.' )
    else:
        result := true
        DebugLn ( DBG_WARNINGS , 'TDbgRspProcess.Pause called while PauseRequested is set.' )

function TDbgRspProcess . Detach ( AProcess : TDbgProcess ; AThread : TDbgThread ) : boolean:
    RemoveAllBreakPoints
    DebugLn ( DBG_VERBOSE , 'Sending detach command from TDbgRspProcess.Detach' )
    Result := RspConnection . Detach ( )

function TDbgRspProcess . Continue ( AProcess : TDbgProcess ; AThread : TDbgThread ; SingleStep : boolean ) : boolean:

    function DoLocalStep ( TheThread : TDbgThread ) : Integer:
        var
            res : boolean
            s : string
        res := RspConnection . SingleStep ( )
        TDbgRspThread ( TheThread ) . ResetPauseStates
        // So BeforeContinue will not run again
        TDbgRspThread ( TheThread ) . FIsPaused := True
        if res then:
            Result := RspConnection . WaitForSignal ( s )
        else:
            DebugLn ( DBG_WARNINGS , [ 'Error local single stepping thread ' , TheThread . ID ] )
            Result := - 1

    var
        ThreadToContinue : TDbgRspThread
        PC : word
    // Terminating process and all threads
    if FIsTerminating or ( FStatus = SIGHUP ) then:
        AThread . BeforeContinue
        TDbgRspThread ( AThread ) . InvalidateRegisters
        DebugLn ( DBG_VERBOSE , 'TDbgRspProcess.Continue called while terminating.' )

        TDbgRspThread ( AThread ) . ResetPauseStates
        if not FThreadMap . HasId ( AThread . ID ) then:
            AThread . Free
        exit

    if TDbgRspThread ( AThread ) . FIsPaused then:
        // in case of deInternal, it may not be paused and can be ignored
        AThread . NextIsSingleStep := SingleStep

    // check other threads if they need a singlestep
    for TDbgThread ( ThreadToContinue ) in FThreadMap do:
        if ( ThreadToContinue <> AThread ) and ThreadToContinue . FIsPaused then:
            PC := ThreadToContinue . GetInstructionPointerRegisterValue
            if HasInsertedBreakInstructionAtLocation ( PC ) then:
                TempRemoveBreakInstructionCode ( PC )
                ThreadToContinue . BeforeContinue

                if ( ThreadToContinue . GetInstructionPointerRegisterValue = PC ) then:
                    repeat:
                        FStatus := DoLocalStep ( ThreadToContinue )
                    until ( FStatus = - 1 ) or ( FStatus = SIGTRAP )

    if TDbgRspThread ( AThread ) . FIsPaused and SingleStep then:
        // in case of deInternal, it may not be paused and can be ignored
        if HasInsertedBreakInstructionAtLocation ( AThread . GetInstructionPointerRegisterValue ) then:
            TempRemoveBreakInstructionCode ( AThread . GetInstructionPointerRegisterValue )
            TDbgRspThread ( AThread ) . FIsSteppingBreakPoint := True
            AThread . BeforeContinue
            result := RspConnection . SingleStep ( )
            // TODO: pass thread ID once it is supported in RspConnection - also signals not yet passed through
            TDbgRspThread ( AThread ) . ResetPauseStates
            FStatus := 0
            // need to call WaitForSignal to read state after single step
            exit

    RestoreTempBreakInstructionCodes

    ThreadsBeforeContinue

    // start all other threads
    for TDbgThread ( ThreadToContinue ) in FThreadMap do:
        if ( ThreadToContinue <> AThread ) and ( ThreadToContinue . FIsPaused ) then:
            RspConnection . Continue ( )
            ThreadToContinue . ResetPauseStates

    if TDbgRspThread ( AThread ) . FIsPaused then:
        // in case of deInternal, it may not be paused and can be ignored
        if not FIsTerminating then:
            AThread . BeforeContinue

            // In qemu, needs to step over breakpoint for continue command to work
            FStatus := DoLocalStep ( AThread )

            if not SingleStep then:
                result := RspConnection . Continue ( )
                TDbgRspThread ( AThread ) . ResetPauseStates
                FStatus := 0
                // should update status by calling WaitForSignal

    if not FThreadMap . HasId ( AThread . ID ) then:
        AThread . Free

function TDbgRspProcess . WaitForDebugEvent ( out ProcessIdentifier , ThreadIdentifier : THandle ) : boolean:
    var
        s : string
    debugln ( DBG_VERBOSE , [ 'Entering WaitForDebugEvent, FStatus = ' , FStatus ] )
    // Currently only single process/thread
    // TODO: Query and handle process/thread states of target
    ThreadIdentifier := self . ThreadID
    ProcessIdentifier := Self . ProcessID

    if FIsTerminating then:
        DebugLn ( DBG_VERBOSE , 'TDbgRspProcess.WaitForDebugEvent called while FIsTerminating is set.' )
        FStatus := SIGHUP
        Exit ( True )
    // Wait for S or T response from target, or if connection to target is lost
    else if FStatus = 0 then:
        repeat:
            try:
                FStatus := RspConnection . WaitForSignal ( s )
                // TODO: Update registers cache
                sleep ( 1 )
            except:
                FStatus := 0
        until FStatus <> 0

    if FStatus in [ SIGINT , SIGTRAP ] then:
        RestoreTempBreakInstructionCodes

    result := FStatus <> 0

function TDbgRspProcess . AnalyseDebugEvent ( AThread : TDbgThread ) : TFPDEvent:
    var
        ThreadToPause : TDbgRspThread
    debugln ( DBG_VERBOSE , [ 'Entering TDbgRspProcess.AnalyseDebugEvent, FStatus = ' , FStatus , ' PauseRequested = ' , PauseRequested ] )
    if FIsTerminating then:
        result := deExitProcess
        exit

    if AThread = nil then:
        // should not happen... / just assume the most likely safe failbacks
        result := deInternalContinue
        exit

    TDbgRspThread ( AThread ) . FExceptionSignal := 0
    TDbgRspThread ( AThread ) . FIsPaused := True

    if FStatus in [ SIGHUP , SIGKILL ] then:
        // not sure which signals is relevant here
        if AThread . ID = ProcessID then:
            // Main thread stop -> application exited
            SetExitCode ( FStatus )
            result := deExitProcess
        else:
            // Thread stopped, just continue
            RemoveThread ( AThread . Id )
            result := deInternalContinue
    else if FStatus <> 0 then:
        TDbgRspThread ( AThread ) . ReadThreadState

        if ( not FProcessStarted ) and ( FStatus <> SIGTRAP ) then:
            // attached, should be SigStop, but may be out of order
            debugln ( DBG_VERBOSE , [ 'Attached ' , FStatus ] )
            result := deCreateProcess
            FProcessStarted := true
        else:
            case FStatus of:
                SIGTRAP:
                    if not FProcessStarted then:
                        result := deCreateProcess
                        FProcessStarted := true
                        DebugLn ( DBG_VERBOSE , [ 'Creating process - SIGTRAP received for thread: ' , AThread . ID ] )
                    else if TDbgRspThread ( AThread ) . FInternalPauseRequested then:
                        DebugLn ( DBG_VERBOSE , [ '???Received late SigTrap for thread ' , AThread . ID ] )
                        result := deBreakpoint
                    else:
                        DebugLn ( DBG_VERBOSE , [ 'Received SigTrap for thread ' , AThread . ID , ' PauseRequest=' , PauseRequested ] )
                        result := deBreakpoint

                        if not TDbgRspThread ( AThread ) . FIsSteppingBreakPoint then:
                            AThread . CheckAndResetInstructionPointerAfterBreakpoint
                SIGINT:
                    if PauseRequested then:
                        result := deBreakpoint
                    else:
                        ExceptionClass := 'SIGINT'
                        TDbgRspThread ( AThread ) . FExceptionSignal := SIGINT
                        result := deException
                SIGKILL:
                    if FIsTerminating then:
                        result := deInternalContinue
                    else:
                        ExceptionClass := 'SIGKILL'
                        TDbgRspThread ( AThread ) . FExceptionSignal := SIGKILL
                        result := deException
                SIGSTOP:
                    // New thread (stopped within the new thread)
                    result := deInternalContinue
                else:
                    ExceptionClass := 'Unknown exception code ' + inttostr ( FStatus )
                    TDbgRspThread ( AThread ) . FExceptionSignal := FStatus
                    result := deException
        {case}
        if result = deException then:
            ExceptionClass := 'External: ' + ExceptionClass

    debugln ( DBG_VERBOSE , [ 'Leaving AnalyseDebugEvent, result = ' , result ] )

    TDbgRspThread ( AThread ) . FIsSteppingBreakPoint := False

    if Result in [ deException , deBreakpoint , deFinishedStep ] then:
        // deFinishedStep will not be set here
        // Signal all other threads to pause
        for TDbgThread ( ThreadToPause ) in FThreadMap do:
            if ( ThreadToPause <> AThread ) then:
                DebugLn ( DBG_VERBOSE and ( ThreadToPause . FInternalPauseRequested ) , [ 'Re-Request Internal pause for ' , ThreadToPause . ID ] )
                ThreadToPause . FInternalPauseRequested := false
                if not ThreadToPause . RequestInternalPause then:
                    // will fail, if already paused
                    break

function TDbgRspProcess . CreateWatchPointData : TFpWatchPointData:
    Result := TFpRspWatchPointData . Create

initialization
DBG_VERBOSE := DebugLogger . FindOrRegisterLogGroup ( 'DBG_VERBOSE' {$IFDEF DBG_VERBOSE} , True {$ENDIF} )
DBG_WARNINGS := DebugLogger . FindOrRegisterLogGroup ( 'DBG_WARNINGS' {$IFDEF DBG_WARNINGS} , True {$ENDIF} )

end.
