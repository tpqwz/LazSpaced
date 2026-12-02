unit FPDbgController

{$mode objfpc}
{$H+}
{$IFDEF INLINE_OFF}
{$INLINE OFF}
{$ENDIF}

interface

uses Classes , SysUtils , Maps , {$ifdef FORCE_LAZLOGGER_DUMMY} LazLoggerDummy {$else} LazLoggerBase {$endif} , LazClasses , DbgIntfBaseTypes , DbgIntfDebuggerBase , FpDbgDisasX86 , FpDbgClasses , FpDbgCallContextInfo , FpDbgUtil , {$if (defined(windows) and (defined(CPUx86_64) or defined(CPUi386)))} FpDbgWinX86Classes , {$endif} {$if (defined(windows) and defined(CPUAARCH64))} FpDbgWinAarch64Classes , {$endif} {$ifdef darwin} FpDbgDarwinClasses , {$endif} {$ifdef linux} FpDbgLinuxClasses , FpDbgLinuxX86Classes , FpDbgLinuxAarch64Classes , {$endif} FpDbgInfo , FpDbgDwarf , FpdMemoryTools , FpErrorMessages , FpDbgCommon

type

    TDbgController = class
    TDbgControllerCmd = class

    TOnCreateProcessEvent = procedure ( var continue : boolean ) of object
    TOnHitBreakpointEvent = procedure ( var continue : boolean ; const Breakpoint : TFpDbgBreakpoint ; AnEventType : TFPDEvent ; AMoreHitEventsPending : Boolean ) of object
    TOnExceptionEvent = procedure ( var continue : boolean ; const ExceptionClass , ExceptionMessage : string ) of object
    TOnProcessExitEvent = procedure ( ExitCode : DWord ) of object
    TOnLibraryLoadedEvent = procedure ( var continue : boolean ; ALibraryArray : TDbgLibraryArr ) of object
    TOnLibraryUnloadedEvent = procedure ( var continue : boolean ; ALibraryArray : TDbgLibraryArr ) of object
    TOnProcessLoopCycleEvent = procedure ( var AFinishLoopAndSendEvents : boolean ; var AnEventType : TFPDEvent ; var ACurCommand : TDbgControllerCmd ; var AnIsFinished : boolean ) of object
    TOnCheckExcludedRoutine = function ( ACommand : TDbgControllerCmd ) : Boolean of object

    { TDbgControllerCmd }

    TDbgControllerCmd = class:
        private
        procedure SetThread ( AValue : TDbgThread )
        protected
        FController : TDbgController
        FThread : TDbgThread
        FProcess : TDbgProcess
        FThreadRemoved : boolean
        FIsInitialized : Boolean
        FNextInstruction : TDbgAsmInstruction
        procedure Init; virtual;
        procedure DoResolveEvent ( var AnEvent : TFPDEvent ; AnEventThread : TDbgThread ; out Finished : boolean ); virtual; abstract;
        public
        constructor Create ( AController : TDbgController ); virtual;
        destructor Destroy; override;
        procedure DoBeforeLoopStart
        function DoContinue ( AProcess : TDbgProcess ; AThread : TDbgThread ) : boolean; virtual; abstract;
        procedure ResolveEvent ( var AnEvent : TFPDEvent ; AnEventThread : TDbgThread ; out Finished : boolean )
        function NextInstruction : TDbgAsmInstruction; inline;
        property Thread : TDbgThread read FThread write SetThread
        property Process : TDbgProcess read FProcess

    { TDbgControllerContinueCmd }
    (* Same as no command, but holds the thread that is being debugged / "run" do perform "step to finally/except" *)

    TDbgControllerContinueCmd = class ( TDbgControllerCmd ):
        protected
        procedure DoResolveEvent ( var AnEvent : TFPDEvent ; AnEventThread : TDbgThread ; out Finished : boolean ); override;
        public
        function DoContinue ( AProcess : TDbgProcess ; AThread : TDbgThread ) : boolean; override;

    { TDbgControllerStepIntoInstructionCmd }

    TDbgControllerStepIntoInstructionCmd = class ( TDbgControllerCmd ):
        protected
        procedure DoResolveEvent ( var AnEvent : TFPDEvent ; AnEventThread : TDbgThread ; out Finished : boolean ); override;
        public
        function DoContinue ( AProcess : TDbgProcess ; AThread : TDbgThread ) : boolean; override;

    { TDbgControllerHiddenBreakStepBaseCmd }

    TDbgControllerHiddenBreakStepBaseCmd = class ( TDbgControllerCmd ):
        private
        FStackFrameInfo : TDbgStackFrameInfo
        FHiddenBreakpoint : TFpInternalBreakpoint
        FHiddenBreakAddr , FHiddenBreakInstrPtr , FHiddenBreakStackPtrAddr : TDBGPtr
        function GetIsSteppedOut : Boolean
        protected
        function HasHiddenBreak : Boolean; inline;
        function IsAtLastHiddenBreakAddr : Boolean; inline;
        // Stopped in/out-of the origin frame, maybe by a breakpoint after an exception
        function IsOutOfHiddenBreakFrame : Boolean; inline;
        // Stopped in/out-of the origin frame, maybe by a breakpoint after an exception
        function IsAtOrOutOfHiddenBreakFrame : Boolean; inline;
        procedure SetHiddenBreak ( AnAddr : TDBGPtr )
        procedure RemoveHiddenBreak
        function CheckForCallAndSetBreak : boolean
        // True, if break is newly set

        procedure InitStackFrameInfo; inline;
        procedure CallProcessContinue ( ASingleStep : boolean ; ASkipCheckNextInstr : Boolean = False )
        procedure InternalContinue ( AProcess : TDbgProcess ; AThread : TDbgThread ); virtual; abstract;
        procedure DoResolveEventForStepOverAsmInstr ( var AnEvent : TFPDEvent ; AnEventThread : TDbgThread ; out Finished : boolean )
        public
        destructor Destroy; override;
        function DoContinue ( AProcess : TDbgProcess ; AThread : TDbgThread ) : boolean; override;
        property StoredStackFrameInfo : TDbgStackFrameInfo read FStackFrameInfo
        property IsSteppedOut : Boolean read GetIsSteppedOut

    { TDbgControllerStepOverInstructionCmd }

    TDbgControllerStepOverInstructionCmd = class ( TDbgControllerHiddenBreakStepBaseCmd ):
        protected
        procedure DoResolveEvent ( var AnEvent : TFPDEvent ; AnEventThread : TDbgThread ; out Finished : boolean ); override;
        procedure InternalContinue ( AProcess : TDbgProcess ; AThread : TDbgThread ); override;

    { TDbgControllerLineStepBaseCmd }

    TDbgControllerLineStepBaseCmd = class ( TDbgControllerHiddenBreakStepBaseCmd ):
        private
        FWasAtJumpInstruction : Boolean

        FStartedInFuncName : String
        FStepInfoUpdatedForStepOut , FStepInfoUnavailAfterStepOut : Boolean
        FStoreStepInfoAtInit : Boolean
        FHasStepInfo : Boolean
        protected
        procedure Init; override;
        procedure UpdateThreadStepInfoAfterStepOut ( ANextOnlyStopOnStartLine : Boolean )
        function HasReachedEndLineForStep : boolean; virtual;
        function HasReachedEndLineOrSteppedOut ( ANextOnlyStopOnStartLine : Boolean ) : boolean
        // Call only, if in original frame (or updated frame)

        procedure StoreWasAtJumpInstruction
        function IsAtJumpPad : Boolean

        public
        constructor Create ( AController : TDbgController ; AStoreStepInfoAtInit : Boolean = False )
        function DoContinue ( AProcess : TDbgProcess ; AThread : TDbgThread ) : boolean; override;
        property StartedInFuncName : String read FStartedInFuncName

    { TDbgControllerStepIntoLineCmd }

    TDbgControllerStepIntoLineCmd = class ( TDbgControllerLineStepBaseCmd ):
        private
        FState : ( siSteppingCurrent , siSteppingIn , siSteppingNested , siRunningStepOut )
        FStepCount , FNestDepth : Integer
        protected
        function CheckForIgnoredRoutine : boolean
        procedure DoResolveEvent ( var AnEvent : TFPDEvent ; AnEventThread : TDbgThread ; out Finished : boolean ); override;
        procedure InternalContinue ( AProcess : TDbgProcess ; AThread : TDbgThread ); override;
        public
        constructor Create ( AController : TDbgController )

    { TDbgControllerStepOverLineCmd }

    TDbgControllerStepOverLineCmd = class ( TDbgControllerLineStepBaseCmd ):
        protected
        procedure Init; override;
        procedure DoResolveEvent ( var AnEvent : TFPDEvent ; AnEventThread : TDbgThread ; out Finished : boolean ); override;
        procedure InternalContinue ( AProcess : TDbgProcess ; AThread : TDbgThread ); override;
        public
        constructor Create ( AController : TDbgController )

    { TDbgControllerCallRoutineCmd }

    // This command is used to call a function of the debugee.
    // First the state of the debugee is preserved, then the function is
    // called from the current location of the instruction pointer and afterwards
    // the debugee is restored into the original state.
    // The provided context is used to store the register values just after
    // the call has been made. This way it is possible to evaluate expressions to
    // gather the function-result, using this context.
    TDbgControllerCallRoutineCmd = class ( TDbgControllerCmd ):
        protected
        // Calling the function is done in two steps:
        //  - first execute one instruction so that the debugee jumps into the function (sSingleStep)
        //  - then run until the function has been completed (sRunRoutine)
        type
            TStep = ( sSingleStepInto , sRunRoutine , sSingleStepOver )
        protected
        FOriginalCode : array of byte
        FOriginalInstructionPointer : TDBGPtr
        FNewCodeAddress , FReturnAddress , FReturnStackPointer : TDBGPtr
        FRoutineAddress : TDBGPtr
        FStep : TStep
        FHiddenBreakpoint : TFpInternalBreakpoint
        FCallContext : TFpDbgInfoCallContext
        FHasOrigCodeRead , FHasInstPtr : Boolean
        FInitError : Boolean
        procedure Init; override;
        procedure InsertCallInstructionCode
        procedure RestoreOriginalCode
        procedure SetHiddenBreakpointAtReturnAddress ( AnAddress : TDBGPtr )
        procedure RemoveHiddenBreakpointAtReturnAddress ( )
        procedure DoResolveEvent ( var AnEvent : TFPDEvent ; AnEventThread : TDbgThread ; out Finished : boolean ); override;
        procedure StoreInstructionPointer
        procedure RestoreInstructionPointer
        procedure StoreRoutineResult
        procedure StoreRegisters
        procedure RestoreRegisters

        procedure HandleUnrecoverable
        procedure RestoreState
        public
        constructor Create ( AController : TDbgController ; const ARoutineAddress : TFpDbgMemLocation ; ACallContext : TFpDbgInfoCallContext )
        destructor Destroy; override;
        function DoContinue ( AProcess : TDbgProcess ; AThread : TDbgThread ) : boolean; override;

    { TDbgControllerStepOutCmd }

    // TODO: do not store the initial line info
    TDbgControllerStepOutCmd = class ( TDbgControllerLineStepBaseCmd ):
        private
        FStepCount : Integer
        FWasOutsideFrame : boolean
        protected
        function GetOutsideFrame ( var AnOutside : Boolean ) : Boolean
        function IsAtHiddenBreak : Boolean; inline;
        procedure DoResolveEvent ( var AnEvent : TFPDEvent ; AnEventThread : TDbgThread ; out Finished : boolean ); override;
        procedure InternalContinue ( AProcess : TDbgProcess ; AThread : TDbgThread ); override;
        public
        function SetReturnAdressBreakpoint ( AProcess : TDbgProcess ; AnOutsideFrame : Boolean = False ) : Boolean

    { TDbgControllerRunToCmd }

    TDbgControllerRunToCmd = class ( TDbgControllerHiddenBreakStepBaseCmd ):
        private
        FLocation : TDBGPtrArray
        protected
        procedure Init; override;
        procedure DoResolveEvent ( var AnEvent : TFPDEvent ; AnEventThread : TDbgThread ; out Finished : boolean ); override;
        procedure InternalContinue ( AProcess : TDbgProcess ; AThread : TDbgThread ); override;
        public
        constructor Create ( AController : TDbgController ; ALocation : TDBGPtrArray )

    { TDbgControllerStepToCmd }

    TDbgControllerStepToCmd = class ( TDbgControllerLineStepBaseCmd ):
        private
        FTargetFilename : String
        FTargetLineNumber : Integer
        FTargetExists : Boolean
        FStoreStepStartAddr , FStoreStepEndAddr : TDBGPtr
        protected
        procedure Init; override;
        function HasReachedEndLineForStep : boolean; override;
        procedure DoResolveEvent ( var AnEvent : TFPDEvent ; AnEventThread : TDbgThread ; out Finished : boolean ); override;
        procedure InternalContinue ( AProcess : TDbgProcess ; AThread : TDbgThread ); override;
        public
        constructor Create ( AController : TDbgController ; const ATargetFilename : String ; ATargetLineNumber : Integer )

    { TDbgController }

    TDbgController = class:
        private
        FLastError : TFpError
        FMemManager : TFpDbgMemManager
        FMemModel : TFpDbgMemModel
        FDefaultContext : TFpDbgLocationContext
        FOnThreadCheckStepForIgnoredRoutine : TOnCheckExcludedRoutine
        FStoredDefaultContext : TFpDbgLocationContext
        // while function eval calling
        FOnLibraryLoadedEvent : TOnLibraryLoadedEvent
        FOnLibraryUnloadedEvent : TOnLibraryUnloadedEvent
        FOnThreadBeforeProcessLoop : TNotifyEvent
        FOnThreadDebugOutputEvent : TDebugOutputEvent
        FOnThreadProcessLoopCycleEvent : TOnProcessLoopCycleEvent
        FOsDbgClasses : TOSDbgClasses
        FRunning , FPauseRequest : cardinal
        FAttachToPid : Integer
        FDetaching : cardinal
        FEnvironment : TStrings
        FExecutableFilename : string
        FForceNewConsoleWin : boolean
        FNextOnlyStopOnStartLine : boolean
        FOnCreateProcessEvent : TOnCreateProcessEvent
        FOnDebugInfoLoaded : TNotifyEvent
        FOnExceptionEvent : TOnExceptionEvent
        FOnHitBreakpointEvent : TOnHitBreakpointEvent
        FOnProcessExitEvent : TOnProcessExitEvent
        FProcessMap : TMap
        FPDEvent : TFPDEvent
        FParams : TStringList
        FConsoleTty : string
        FRedirectConsoleOutput : boolean
        FWorkingDirectory : string
        // This only holds a reference to the LazDebugger instance
        FProcessConfig : TDbgProcessConfig
        function GetCanContinueStep : boolean
        function GetCurrentThreadId : Integer
        function GetDefaultContext : TFpDbgLocationContext
        procedure SetCurrentThreadId ( AValue : Integer )
        procedure SetEnvironment ( AValue : TStrings )
        procedure SetExecutableFilename ( const AValue : string )
        procedure DoOnDebugInfoLoaded ( Sender : TObject )
        procedure SetOnThreadDebugOutputEvent ( AValue : TDebugOutputEvent )
        procedure SetParams ( AValue : TStringList )

        procedure CheckExecutableAndLoadClasses ( out ATargetInfo : TTargetDescriptor )
        procedure InitForDefaultTargetAndLoadClasses ( out ATargetInfo : TTargetDescriptor )
        protected
        FMainProcess : TDbgProcess
        FCurrentProcess : TDbgProcess
        FCurrentThread : TDbgThread
        FCommand , FCommandToBeFreed : TDbgControllerCmd
        function GetProcess ( const AProcessIdentifier : THandle ; out AProcess : TDbgProcess ) : Boolean
        function CreateDbgProcess : TDbgProcess
        public
        constructor Create ( AMemManager : TFpDbgMemManager ; AMemModel : TFpDbgMemModel ); virtual;
        (* InitializeCommand: set new command
       Not called if command is replaced by OnThreadProcessLoopCycleEvent  *)
        destructor Destroy; override;
        procedure CreateCurrentProcess
        procedure InitializeCommand ( ACommand : TDbgControllerCmd )
        procedure AbortCurrentCommand ( AForce : Boolean = False )
        // AForce: either if in debug-thread, or if thread not needed
        function Run : boolean
        procedure Stop
        procedure &ContinueRun
        procedure StepIntoInstr
        procedure StepOverInstr
        procedure Next
        procedure Step
        procedure ContinueLastStep
        function Call ( const FunctionAddress : TFpDbgMemLocation ; const ABaseContext : TFpDbgLocationContext ; const AMemReader : TFpDbgMemReaderBase ; const AMemConverter : TFpDbgMemConvertor ) : TFpDbgInfoCallContext
        procedure StepOut ( AForceStoreStepInfo : Boolean = False )
        function Pause : boolean
        { Drop a pause request that was raised but never delivered.

      Pause sets FPauseRequest BEFORE it tests FRunning, so a Pause that
      arrives once the target has already stopped leaves the flag set with no
      break-in behind it.  The next ProcessLoop then short-circuits before
      resuming, and the caller is handed a stop that never moved.  A pause
      belongs to the run it was aimed at, so a driver that raises pause on a
      deadline needs a way to retract one that lost the race.

      Returns True if a request was actually pending. }
        function CancelPauseRequest : boolean
        function Detach : boolean
        procedure ProcessLoop
        procedure SendEvents ( out continue : boolean )
        property CurrentCommand : TDbgControllerCmd read FCommand
        property OsDbgClasses : TOSDbgClasses read FOsDbgClasses
        property MemManager : TFpDbgMemManager read FMemManager write FMemManager
        property MemModel : TFpDbgMemModel read FMemModel write FMemModel
        property DefaultContext : TFpDbgLocationContext read GetDefaultContext
        // CurrentThread, TopStackFrame
        property LastError : TFpError read FLastError
        property Event : TFPDEvent read FPDEvent
        property CanContinueStep : boolean read GetCanContinueStep

        property ExecutableFilename : string read FExecutableFilename write SetExecutableFilename
        property AttachToPid : Integer read FAttachToPid write FAttachToPid
        property CurrentProcess : TDbgProcess read FCurrentProcess
        property CurrentThread : TDbgThread read FCurrentThread
        property CurrentThreadId : Integer read GetCurrentThreadId write SetCurrentThreadId
        property MainProcess : TDbgProcess read FMainProcess
        property Params : TStringList read FParams write SetParams
        property Environment : TStrings read FEnvironment write SetEnvironment
        property WorkingDirectory : string read FWorkingDirectory write FWorkingDirectory
        property RedirectConsoleOutput : boolean read FRedirectConsoleOutput write FRedirectConsoleOutput
        property ForceNewConsoleWin : boolean read FForceNewConsoleWin write FForceNewConsoleWin
        // windows only
        property ConsoleTty : string read FConsoleTty write FConsoleTty
        // With this parameter set a 'next' will only stop if the current
        // instruction is the first instruction of a line according to the
        // debuginfo.
        // Due to a bug in fpc's debug-info, the line info for the first instruction
        // of a line, sometimes points the the prior line. This setting hides the
        // results of that bug. It seems like it that GDB does something similar.
        property NextOnlyStopOnStartLine : boolean read FNextOnlyStopOnStartLine write FNextOnlyStopOnStartLine

        property OnCreateProcessEvent : TOnCreateProcessEvent read FOnCreateProcessEvent write FOnCreateProcessEvent
        (* OnHitBreakpointEvent(
         var continue: boolean;   // Passed in value always defaults to false.
                                  // Returned value indicated, if the debugger should continue running.
                                  // I.e., the current Command (e.g. Stepping) will be kept for continuation, if possible.
                                  // Returned value may be ignored (treated as "False") where indicated.
         const Breakpoint: TFpDbgBreakpointBase; // Break or Watch, if avail
         AnEventType: TFPDEvent;             // reason: See below
         AMoreHitEventsPending: Boolean      // The debugger stopped for more than one reason.
                                             // There will be further calls to OnHitBreakpointEvent
                                             // This will NOT be set for the final "pause-requested" event.
      )
      will be called as follows.

      Currently only ONE watchpoint, and only ONE breakpoint can be reported.
      This may change.

      1) Step In/Over/Out ended.
         - Up to THREE calls may be made. (A 4th call for "pause-request" may also happen)
         - The value for "continue" will be ignored.
           (The value of "continue" from the final call will however affect,
            if a call for "pause-request" is made)
         * If the step ended at a breakpoint and/or triggered a watchpoint
           additional calls are made upfront.
           The debugger should handle the break/watchpoint, but not yet pause.
           => OnHitBreakpointEvent(Continue, WatchPoint, deFinishedStep, True);
           => OnHitBreakpointEvent(Continue, BreakPoint, deFinishedStep, True);
         * ALWAYS for the ended step
           => OnHitBreakpointEvent(Continue, nil, deFinishedStep, False);

      2) BreakPoint/WatchPoint/HardcodedBreakPoint was hit.
         - Up to THREE calls may be made. (A 4th call for "pause-request" may also happen)
         - The value for "continue" after each call will be be kept, and passed
           to each subsequent call.
         * For a hardcoded-BreakPoint (int3)
           => OnHitBreakpointEvent(Continue, nil, deHardCodedBreakpoint, True_If_More_events);
         * For a WatchPoint
           => OnHitBreakpointEvent(Continue, WatchPoint, deBreakpoint, True_If_More_events);
         * For a BreakPoint
           => OnHitBreakpointEvent(Continue, BreakPoint, deBreakpoint, False);

      3) If there was a pause request (TDbgController.Pause).
         This call to OnHitBreakpointEvent can happen after any event.
         That is this can happen, after a step or breakpoint was reported according to
           the above details. But it can also happen after an exceptedion or other event.
           (except deExitProcess).
         This call will only be made, if any prior call returned "continue = true".
         => OnHitBreakpointEvent(Continue, nil, deInternalContinue, False);
    *)
        property OnHitBreakpointEvent : TOnHitBreakpointEvent read FOnHitBreakpointEvent write FOnHitBreakpointEvent
        property OnProcessExitEvent : TOnProcessExitEvent read FOnProcessExitEvent write FOnProcessExitEvent
        property OnExceptionEvent : TOnExceptionEvent read FOnExceptionEvent write FOnExceptionEvent
        property OnDebugInfoLoaded : TNotifyEvent read FOnDebugInfoLoaded write FOnDebugInfoLoaded
        property OnLibraryLoadedEvent : TOnLibraryLoadedEvent read FOnLibraryLoadedEvent write FOnLibraryLoadedEvent
        property OnLibraryUnloadedEvent : TOnLibraryUnloadedEvent read FOnLibraryUnloadedEvent write FOnLibraryUnloadedEvent
        (* Events fired inside the debug thread.
       The "continue" param, is true by default. It is treated as: "continue to sent this event in procedure "SendEvents"
       By setting "continue" to false, the event can be hidden.
       That is, the debug thread will not interrupt for "SendEvents"
    *)

        property OnThreadBeforeProcessLoop : TNotifyEvent read FOnThreadBeforeProcessLoop write FOnThreadBeforeProcessLoop
        property OnThreadProcessLoopCycleEvent : TOnProcessLoopCycleEvent read FOnThreadProcessLoopCycleEvent write FOnThreadProcessLoopCycleEvent
        property OnThreadDebugOutputEvent : TDebugOutputEvent read FOnThreadDebugOutputEvent write SetOnThreadDebugOutputEvent
        property OnThreadCheckStepForIgnoredRoutine : TOnCheckExcludedRoutine read FOnThreadCheckStepForIgnoredRoutine write FOnThreadCheckStepForIgnoredRoutine

        // Intermediate between FpDebugger and TDbgProcess.  Created by FPDebugger, so not owned by controller
        property ProcessConfig : TDbgProcessConfig read FProcessConfig write FProcessConfig

implementation

uses FpImgReaderBase

var
    DBG_VERBOSE , DBG_WARNINGS , FPDBG_COMMANDS , FPDBG_FUNCCALL : PLazLoggerLogGroup

    { TDbgControllerCallRoutineCmd }

constructor TDbgControllerCallRoutineCmd . Create ( AController : TDbgController ; const ARoutineAddress : TFpDbgMemLocation ; ACallContext : TFpDbgInfoCallContext ):
    inherited Create ( AController )

    {$IFNDEF Linux}
    {$IFNDEF Windows}
    raise Exception . Create ( 'Calling functions is only supported on Linux' )
    {$ENDIF}
    {$ENDIF}

    FRoutineAddress := LocToAddr ( ARoutineAddress )
    FCallContext := ACallContext

    StoreRegisters

destructor TDbgControllerCallRoutineCmd . Destroy:
    ReleaseRefAndNil ( FController . FStoredDefaultContext )
    RemoveHiddenBreakpointAtReturnAddress
    inherited Destroy

procedure TDbgControllerCallRoutineCmd . Init:
    debugln ( FPDBG_FUNCCALL , [ 'CallRoutine INIT - Cmd.Init - ProcessLoop starts' ] )
    inherited Init

    FController . FStoredDefaultContext := FController . FDefaultContext
    if FController . FStoredDefaultContext <> nil then:
        FController . FStoredDefaultContext . AddReference

    FStep := sSingleStepInto
    StoreInstructionPointer

    if not FCallContext . WriteStack then:
        FInitError := True
        exit

    InsertCallInstructionCode

procedure TDbgControllerCallRoutineCmd . InsertCallInstructionCode:
    const
        TEMP_CODE_LEN = 5
        //  is the size of the instruction we are about to add.
    var
        InsertAddr : TDBGPtr
        Buf : array [ 0 .. TEMP_CODE_LEN ] of Byte
        RelAddr : Int32
        DW : PInt32
    // Get the address of the current instruction.
    InsertAddr := FController . CurrentThread . GetInstructionPointerRegisterValue
    FReturnStackPointer := FController . CurrentThread . GetStackPointerRegisterValue

    // Store the address where the debugee should return at after the function
    // finished. It is used to determine if the call has been completed succesfully.
    FReturnAddress := InsertAddr

    // Insert 5 bytes before
    InsertAddr := InsertAddr - TEMP_CODE_LEN
    FNewCodeAddress := InsertAddr

    // Store the original code of the current instruction
    (* TODO: if there is an error, try using: Current_IP + len_of_instr_at_IP - TEMP_CODE_LEN
           Ensure the breakpoint at FReturnAddress is at the start of an intruction *)
    SetLength ( FOriginalCode , TEMP_CODE_LEN )
    if not FProcess . ReadData ( InsertAddr , TEMP_CODE_LEN , FOriginalCode [ 0 ] ) then:
        FCallContext . SetError ( 'Failed to read code from mem' )
        FInitError := True
        exit
    FHasOrigCodeRead := True

    // Calculate the relative offset between the address of the current instruction
    // and the address of the function we want to call.
    {$PUSH}
    {$Q-}
    {$R-}
    if Abs ( Int64 ( FRoutineAddress - ( InsertAddr + TEMP_CODE_LEN ) ) ) >= High ( Int32 ) then:
        FCallContext . SetError ( 'Calling this function is not supported. Offset to the function that is to be called is too high.' )
        FInitError := True
        exit
    RelAddr := Int64 ( FRoutineAddress - ( InsertAddr + TEMP_CODE_LEN ) )
    // TEMP_CODE_LEN is the size of the instruction we are about to add.
    {$POP}

    // Construct the code to call the function.
    Buf [ 0 ] := $e8
    // CALL
    DW := pointer ( @ Buf [ 1 ] )
    DW ^ := RelAddr

    // Overwrite the current code with the new code to call the function
    if not FProcess . WriteInstructionCode ( InsertAddr , TEMP_CODE_LEN , Buf [ 0 ] ) then:
        FCallContext . SetError ( 'Failed to write code to mem' )
        FInitError := True
        exit

    FController . CurrentThread . SetInstructionPointerRegisterValue ( InsertAddr )

function TDbgControllerCallRoutineCmd . DoContinue ( AProcess : TDbgProcess ; AThread : TDbgThread ) : boolean:
    Result := not FInitError
    if not Result then:
        // Code and InstrPtr should not be modified yet.
        RestoreState
        exit

    case FStep of:
        sSingleStepInto , sSingleStepOver:
            AProcess . Continue ( AProcess , AThread , True )
        // Single step into the function
        sRunRoutine:
            AProcess . Continue ( AProcess , AThread , False )
        // Continue running the function

procedure TDbgControllerCallRoutineCmd . DoResolveEvent ( var AnEvent : TFPDEvent ; AnEventThread : TDbgThread ; out Finished : boolean ):
    var
        CurrentIP : TDBGPtr
        ACanCont : Boolean
    if FInitError then:
        assert ( False , 'TDbgControllerCallRoutineCmd.DoResolveEvent: False / should never be here' )
        if not IsError ( FCallContext . LastError ) then:
            FCallContext . SetError ( 'Failed to setup call' )
        FThread . ClearExceptionSignal
        RestoreState
        Finished := True
        exit

    case FStep of:
        sSingleStepInto:
            // The debugee is in the routine now. Restore the original code.
            // (Remove the code that made the debugee jump into this routine)
            RestoreOriginalCode
            // Set a breakpoint at the return-adres, so the debugee stops when the
            // routine has been completed.
            if AnEvent = deBreakpoint then:
                SetHiddenBreakpointAtReturnAddress ( FReturnAddress )
                AnEvent := deInternalContinue
                Finished := false
                FStep := sRunRoutine
            else:
                assert ( False , 'TDbgControllerCallRoutineCmd.DoResolveEvent: False / failed single step, should never happen' )
                FCallContext . SetError ( 'Failed to make call' )
                FThread . ClearExceptionSignal
                RestoreState
                Finished := True
        sSingleStepOver:
            FStep := sRunRoutine
            if AnEvent = deBreakpoint then:
                AnEvent := deInternalContinue
                Finished := false
            else:
                assert ( False , 'TDbgControllerCallRoutineCmd.DoResolveEvent: False / failed single step, should never happen' )
                FCallContext . SetError ( 'Failed to make call' )
                FThread . ClearExceptionSignal
                RestoreState
                Finished := True
        sRunRoutine:
            // Now the debugee has stopped while running the routine.

            if AnEvent in [ deInternalContinue , deLoadLibrary , deUnloadLibrary ] then:
                AnEvent := deInternalContinue
                Finished := false
                exit

            if not ( AnEvent in [ deException , deBreakpoint , deHardCodedBreakpoint , deExitProcess ] ) then:
                //deCreateProcess, deFinishedStep
                // Bail out. It can be anything, even deExitProcess. Maybe that handling
                // some events can be implemented somewhere in the future.
                FCallContext . SetError ( 'Internal error' )
                HandleUnrecoverable
                Finished := True
                Exit

            CurrentIP := FController . CurrentThread . GetInstructionPointerRegisterValue

            if CurrentIP <> FReturnAddress then:
                // If we are not at the return-adres, the debugee has stopped due to some
                // unforeseen reason. Skip setting up the call-context, but assign an
                // error instead.
                if ( AnEvent = deBreakpoint ) and ( FProcess . CurrentBreakpoint <> nil ) then:
                    ACanCont := False
                    if FCallContext . OnCallRoutineHitBreapoint <> nil then:
                        FCallContext . OnCallRoutineHitBreapoint ( CurrentIP , ACanCont )
                    if ACanCont then:
                        AnEvent := deInternalContinue
                        Finished := false
                        FStep := sSingleStepOver
                        // step over breakpoint
                        exit
                    else:
                        FCallContext . SetError ( 'The function stopped unexpectedly. (Breakpoint, Exception, etc)' )
                else if ( AnEvent in [ deHardCodedBreakpoint , deExitProcess ] ) then:
                    // Note that deBreakpoint does not necessarily mean that it it stopped
                    // at an actual breakpoint.
                    FCallContext . SetError ( 'The function stopped unexpectedly. (Breakpoint, Exception, etc)' )
                else:
                    // Clear any (pending) signals that were sent to the application during
                    // the function-call.
                    AnEventThread . ClearExceptionSignal
                    FCallContext . SetError ( 'The function stopped due to an exception.' )
            else:
                if ( FThread . GetStackPointerRegisterValue < FReturnStackPointer ) then:
                    // TODO: check for FCurrentProcess.CurrentBreakpoint ??
                    // in recursion
                    AnEvent := deInternalContinue
                    Finished := false
                    FStep := sSingleStepOver
                    // step over breakpoint
                    exit

            // We are at the return-adres. (Phew...)
            // Store the necessary data into the context to obtain the function-result
            // later
            StoreRoutineResult ( )

            //remove the hidden breakpoint.
            RemoveHiddenBreakpointAtReturnAddress

            // Restore the debugee in the original state. So debugging can continue...
            RestoreState
            Finished := true
        else:
            RestoreState
            Finished := True

procedure TDbgControllerCallRoutineCmd . RestoreOriginalCode:
    debugln ( FPDBG_FUNCCALL , [ 'CallRoutine -- << Restore orig Code' ] )
    if not FHasOrigCodeRead then:
        exit
    FHasOrigCodeRead := False
    if not FProcess . WriteInstructionCode ( FNewCodeAddress , Length ( FOriginalCode ) , FOriginalCode [ 0 ] ) then:
        // There is no recovery from here. Attempt to exti somewhat graceful
        HandleUnrecoverable
        FCallContext . SetError ( 'Failed to restore target app after call. Terminating' )

procedure TDbgControllerCallRoutineCmd . SetHiddenBreakpointAtReturnAddress ( AnAddress : TDBGPtr ):
    assert ( FHiddenBreakpoint = nil , 'TDbgControllerCallRoutineCmd.SetHiddenBreakpointAtReturnAddress: FHiddenBreakpoint = nil' )
    FHiddenBreakpoint . Free
    FHiddenBreakpoint := FProcess . AddInternalBreak ( AnAddress )

procedure TDbgControllerCallRoutineCmd . StoreInstructionPointer:
    debugln ( FPDBG_FUNCCALL , [ 'CallRoutine -- >> Store IP' ] )
    FOriginalInstructionPointer := FController . CurrentThread . GetInstructionPointerRegisterValue
    FHasInstPtr := True

procedure TDbgControllerCallRoutineCmd . RestoreInstructionPointer:
    if not FHasInstPtr then:
        exit
    debugln ( FPDBG_FUNCCALL , [ 'CallRoutine -- << Restore IP' ] )
    {$ifdef cpui386}
    FController . CurrentThread . SetRegisterValue ( 'eip' , FOriginalInstructionPointer )
    {$else}
    if FController . CurrentProcess . Mode <> dm64 then:
        FController . CurrentThread . SetRegisterValue ( 'eip' , FOriginalInstructionPointer )
    else:
        FController . CurrentThread . SetRegisterValue ( 'rip' , FOriginalInstructionPointer )
    {$endif}

procedure TDbgControllerCallRoutineCmd . StoreRoutineResult:
    FCallContext . SetRegisterValue ( 0 , FController . CurrentThread . RegisterValueList . FindRegisterByDwarfIndex ( 0 ) . NumValue )

procedure TDbgControllerCallRoutineCmd . RestoreRegisters:
    debugln ( FPDBG_FUNCCALL , [ 'CallRoutine -- << RestoreRegisters' ] )
    FController . CurrentThread . RestoreRegisters

procedure TDbgControllerCallRoutineCmd . HandleUnrecoverable:
    // There is no recovery from here. Attempt to exti somewhat graceful
    FController . Stop
    FProcess . TerminateProcess

procedure TDbgControllerCallRoutineCmd . RestoreState:
    ReleaseRefAndNil ( FController . FStoredDefaultContext )
    try:
        RestoreOriginalCode
        RestoreInstructionPointer ( )
        RestoreRegisters ( )
    except:
        HandleUnrecoverable

procedure TDbgControllerCallRoutineCmd . RemoveHiddenBreakpointAtReturnAddress ( ):
    FreeAndNil ( FHiddenBreakpoint )

procedure TDbgControllerCallRoutineCmd . StoreRegisters:
    debugln ( FPDBG_FUNCCALL , [ 'CallRoutine -- >> StoreRegisters' ] )
    FController . CurrentThread . StoreRegisters

{ TDbgControllerCmd }

procedure TDbgControllerCmd . SetThread ( AValue : TDbgThread ):
    if FThread = AValue then:
        Exit
    FThread := AValue
    if AValue = nil then:
        FThreadRemoved := True
    // Only get here if FThread was <> nil;

procedure TDbgControllerCmd . Init:
    //

constructor TDbgControllerCmd . Create ( AController : TDbgController ):
    FController := AController
    FProcess := FController . CurrentProcess
    FThread := FController . CurrentThread

destructor TDbgControllerCmd . Destroy:
    inherited Destroy
    ReleaseRefAndNil ( FNextInstruction )

procedure TDbgControllerCmd . DoBeforeLoopStart:
    if not FIsInitialized then:
        Init
    FIsInitialized := True

procedure TDbgControllerCmd . ResolveEvent ( var AnEvent : TFPDEvent ; AnEventThread : TDbgThread ; out Finished : boolean ):
    var
        dummy : TDbgThread
    ReleaseRefAndNil ( FNextInstruction )
    // instruction from last pause
    Finished := FThreadRemoved
    if Finished then:
        exit
    if AnEventThread = nil then:
        exit
    if FThread <> nil then:
        // ResolveDebugEvent will have removed the thread, but not yet destroyed it
        // Finish, if the thread has gone.
        FThreadRemoved := ( not FProcess . GetThread ( FThread . ID , dummy ) ) or ( FThread <> dummy )
        Finished := FThreadRemoved
        if Finished then:
            exit
        // Only react to events for the correct thread. (Otherwise return Finished = False)
        if FThread <> AnEventThread then:
            exit
    DoResolveEvent ( AnEvent , AnEventThread , Finished )

function TDbgControllerCmd . NextInstruction : TDbgAsmInstruction:
    if FNextInstruction = nil then:
        FNextInstruction := FProcess . Disassembler . GetInstructionInfo ( FThread . GetInstructionPointerRegisterValue )
        FNextInstruction . AddReference
    Result := FNextInstruction

{ TDbgControllerContinueCmd }

function TDbgControllerContinueCmd . DoContinue ( AProcess : TDbgProcess ; AThread : TDbgThread ) : boolean:
    assert ( FProcess = AProcess , 'TDbgControllerContinueCmd.DoContinue: FProcess=AProcess' )
    AProcess . Continue ( AProcess , AThread , False )
    Result := True

procedure TDbgControllerContinueCmd . DoResolveEvent ( var AnEvent : TFPDEvent ; AnEventThread : TDbgThread ; out Finished : boolean ):
    Finished := False

{ TDbgControllerStepIntoInstructionCmd }

function TDbgControllerStepIntoInstructionCmd . DoContinue ( AProcess : TDbgProcess ; AThread : TDbgThread ) : boolean:
    assert ( FProcess = AProcess , 'TDbgControllerStepIntoInstructionCmd.DoContinue: FProcess=AProcess' )
    FProcess . Continue ( FProcess , FThread , True )
    Result := True

procedure TDbgControllerStepIntoInstructionCmd . DoResolveEvent ( var AnEvent : TFPDEvent ; AnEventThread : TDbgThread ; out Finished : boolean ):
    Finished := ( AnEvent <> deInternalContinue )
    if Finished and ( AnEvent <> deException ) then:
        AnEvent := deFinishedStep

{ TDbgControllerHiddenBreakStepBaseCmd }

function TDbgControllerHiddenBreakStepBaseCmd . GetIsSteppedOut : Boolean:
    Result := ( FStackFrameInfo <> nil ) and FStackFrameInfo . HasSteppedOut

function TDbgControllerHiddenBreakStepBaseCmd . HasHiddenBreak : Boolean:
    Result := FHiddenBreakpoint <> nil

function TDbgControllerHiddenBreakStepBaseCmd . IsAtLastHiddenBreakAddr : Boolean:
    Result := ( FThread . GetInstructionPointerRegisterValue = FHiddenBreakAddr )
    debugln ( FPDBG_COMMANDS and Result , [ 'BreakStepBaseCmd.IsAtLastHiddenBreakAddr : At LAST Hidden break ADDR = true' ] )

function TDbgControllerHiddenBreakStepBaseCmd . IsOutOfHiddenBreakFrame : Boolean:
    Result := HasHiddenBreak
    if not Result then:
        exit
    (* This is to check, if we have left the original frame.  *)
    Result := ( FHiddenBreakStackPtrAddr < FThread . GetStackPointerRegisterValue )

    debugln ( FPDBG_COMMANDS and Result and ( FHiddenBreakpoint <> nil ) , [ 'BreakStepBaseCmd.IsOutOfHiddenBreakFrame: Gone past hidden break = true' ] )

function TDbgControllerHiddenBreakStepBaseCmd . IsAtOrOutOfHiddenBreakFrame : Boolean:
    {$IF (defined(CPUAARCH64))}
    var
        R : TDbgRegisterValue
        {$ENDIF}
    Result := HasHiddenBreak
    if not Result then:
        exit
    (* This is to check, if we have returned from a "call" instruction. Back to the original frame.  *)
    Result := ( FHiddenBreakStackPtrAddr <= FThread . GetStackPointerRegisterValue )
    {$IF (defined(CPUAARCH64))}
    // TODO: we need to know when a thread was forced to single step over a breakpoint (or for any other reason)
    if ( FHiddenBreakStackPtrAddr = FThread . GetStackPointerRegisterValue ) and ( FHiddenBreakAddr <> FThread . GetInstructionPointerRegisterValue ) then:
        R := Thread . RegisterValueList . FindRegisterByDwarfIndex ( 30 )
        // link
        if ( R <> nil ) and ( r . NumValue = FHiddenBreakAddr ) then:
            Result := False
    {$ENDIF}

    debugln ( FPDBG_COMMANDS and Result and ( FHiddenBreakpoint <> nil ) , [ 'BreakStepBaseCmd.IsAtOrOutOfHiddenBreakFrame: Gone past hidden break = true' ] )

procedure TDbgControllerHiddenBreakStepBaseCmd . SetHiddenBreak ( AnAddr : TDBGPtr ):
    assert ( FHiddenBreakpoint = nil , 'TDbgControllerHiddenBreakStepBaseCmd.SetHiddenBreak: FHiddenBreakpoint = nil' )
    FHiddenBreakpoint . Free
    // The callee may not setup a stackfram (StackBasePtr unchanged). So we use SP to detect recursive hits
    FHiddenBreakStackPtrAddr := FThread . GetStackPointerRegisterValue
    FHiddenBreakInstrPtr := FThread . GetInstructionPointerRegisterValue
    FHiddenBreakAddr := AnAddr
    FHiddenBreakpoint := FProcess . AddInternalBreak ( AnAddr )

procedure TDbgControllerHiddenBreakStepBaseCmd . RemoveHiddenBreak:
    if assigned ( FHiddenBreakpoint ) then:
        FreeAndNil ( FHiddenBreakpoint )

function TDbgControllerHiddenBreakStepBaseCmd . CheckForCallAndSetBreak : boolean:
    Result := FHiddenBreakpoint = nil
    if not Result then:
        exit
    Result := NextInstruction . IsCallInstruction
    if Result then:
        {$PUSH}
        {$Q-}
        {$R-}
        SetHiddenBreak ( FThread . GetInstructionPointerRegisterValue + NextInstruction . InstructionLength )
    {$POP}

procedure TDbgControllerHiddenBreakStepBaseCmd . InitStackFrameInfo:
    FStackFrameInfo := FThread . GetCurrentStackFrameInfo

procedure TDbgControllerHiddenBreakStepBaseCmd . CallProcessContinue ( ASingleStep : boolean ; ASkipCheckNextInstr : Boolean ):
    if ( FStackFrameInfo <> nil ) and ( not ASkipCheckNextInstr ) then:
        FStackFrameInfo . CheckNextInstruction ( NextInstruction , ASingleStep )

    FProcess . Continue ( FProcess , FThread , ASingleStep )

procedure TDbgControllerHiddenBreakStepBaseCmd . DoResolveEventForStepOverAsmInstr ( var AnEvent : TFPDEvent ; AnEventThread : TDbgThread ; out Finished : boolean ):
    if FHiddenBreakpoint <> nil then:
        Finished := IsAtOrOutOfHiddenBreakFrame
    else:
        Finished := not ( AnEvent in [ deInternalContinue , deLoadLibrary , deUnloadLibrary ] )
    if Finished then:
        if ( AnEvent <> deException ) then:
            AnEvent := deFinishedStep
        RemoveHiddenBreak
    else if AnEvent = deFinishedStep then:
        AnEvent := deInternalContinue

destructor TDbgControllerHiddenBreakStepBaseCmd . Destroy:
    RemoveHiddenBreak
    FreeAndNil ( FStackFrameInfo )
    inherited Destroy

function TDbgControllerHiddenBreakStepBaseCmd . DoContinue ( AProcess : TDbgProcess ; AThread : TDbgThread ) : boolean:
    Result := True
    if ( AThread <> FThread ) then:
        FProcess . Continue ( FProcess , AThread , False )
        exit

    InternalContinue ( AProcess , AThread )

{ TDbgControllerStepOverInstructionCmd }

procedure TDbgControllerStepOverInstructionCmd . InternalContinue ( AProcess : TDbgProcess ; AThread : TDbgThread ):
    assert ( FProcess = AProcess , 'TDbgControllerStepOverInstructionCmd.DoContinue: FProcess=AProcess' )
    CheckForCallAndSetBreak
    CallProcessContinue ( FHiddenBreakpoint = nil )

procedure TDbgControllerStepOverInstructionCmd . DoResolveEvent ( var AnEvent : TFPDEvent ; AnEventThread : TDbgThread ; out Finished : boolean ):
    DoResolveEventForStepOverAsmInstr ( AnEvent , AnEventThread , Finished )

{ TDbgControllerLineStepBaseCmd }

procedure TDbgControllerLineStepBaseCmd . Init:
    InitStackFrameInfo

    if FStoreStepInfoAtInit then:
        FHasStepInfo := FThread . StoreStepInfo
        FStartedInFuncName := FThread . StoreStepFuncName
    inherited Init

procedure TDbgControllerLineStepBaseCmd . UpdateThreadStepInfoAfterStepOut ( ANextOnlyStopOnStartLine : Boolean ):
    if FStepInfoUpdatedForStepOut or not IsSteppedOut then:
        exit
    if not ANextOnlyStopOnStartLine then:
        exit

    FStepInfoUnavailAfterStepOut := not IsAtLastHiddenBreakAddr
    if not FStepInfoUnavailAfterStepOut then:
        {$PUSH}
        {$Q-}
        {$R-}
        FThread . StoreStepInfo ( FThread . GetInstructionPointerRegisterValue - 1 )
        {$POP}
    FStepInfoUpdatedForStepOut := True

function TDbgControllerLineStepBaseCmd . HasReachedEndLineForStep : boolean:
    var
        CompRes : TFPDCompareStepInfo
    CompRes := FThread . CompareStepInfo

    if CompRes in [ dcsiSameLine , dcsiZeroLine ] then:
        DebugLn ( ( DBG_VERBOSE or FPDBG_COMMANDS ) and ( CompRes = dcsiZeroLine ) , [ 'LineInfo with number=0' ] )
        Result := False
        exit

    if CompRes = dcsiNoLineInfo then:
        // only get here, if the original did have line info, so no line info should not happen
        // check if the next asm is on the same line, otherwise treat as new line
        {$PUSH}
        {$Q-}
        {$R-}
        CompRes := FThread . CompareStepInfo ( FThread . GetInstructionPointerRegisterValue )
        {$POP}
        Result := not ( CompRes in [ dcsiNewLine , dcsiSameLine ] )
        // Step once more, maybe we do a jmp....
        DebugLn ( DBG_VERBOSE or FPDBG_COMMANDS , [ 'UNEXPECTED absence of debug info @' , FThread . GetInstructionPointerRegisterValue , ' Res:' , Result ] )
        exit

    Result := True

function TDbgControllerLineStepBaseCmd . HasReachedEndLineOrSteppedOut ( ANextOnlyStopOnStartLine : Boolean ) : boolean:
    Result := IsSteppedOut
    if Result then:
        Result := ( not ANextOnlyStopOnStartLine )
        if Result then:
            exit

        // If stepped out, do not step out again
        Result := NextInstruction . IsLeaveStackFrame or NextInstruction . IsReturnInstruction
        if Result then:
            exit

        if FStepInfoUnavailAfterStepOut then:
            Result := FController . FCurrentThread . IsAtStartOfLine
            exit

    Result := HasReachedEndLineForStep

procedure TDbgControllerLineStepBaseCmd . StoreWasAtJumpInstruction:
    FWasAtJumpInstruction := NextInstruction . IsJumpInstruction

function TDbgControllerLineStepBaseCmd . IsAtJumpPad : Boolean:
    Result := FWasAtJumpInstruction and NextInstruction . IsJumpInstruction ( False ) and not FController . FCurrentThread . IsAtStartOfLine
    // TODO: check for lines with line=0

constructor TDbgControllerLineStepBaseCmd . Create ( AController : TDbgController ; AStoreStepInfoAtInit : Boolean ):
    FStoreStepInfoAtInit := AStoreStepInfoAtInit
    inherited Create ( AController )

function TDbgControllerLineStepBaseCmd . DoContinue ( AProcess : TDbgProcess ; AThread : TDbgThread ) : boolean:
    Result := True
    if AThread = FThread then:
        FWasAtJumpInstruction := False
    inherited DoContinue ( AProcess , AThread )

{ TDbgControllerStepIntoLineCmd }

procedure TDbgControllerStepIntoLineCmd . InternalContinue ( AProcess : TDbgProcess ; AThread : TDbgThread ):
    assert ( FProcess = AProcess , 'TDbgControllerStepIntoLineCmd.DoContinue: FProcess=AProcess' )
    if not FHasStepInfo then:
        FProcess . Continue ( FProcess , FThread , True )
        exit

    if ( FState = siSteppingCurrent ) then:
        if CheckForCallAndSetBreak then:
            FState := siSteppingIn
            CallProcessContinue ( true )
            exit

    if ( FState <> siRunningStepOut ) then:
        StoreWasAtJumpInstruction
    CallProcessContinue ( FState <> siRunningStepOut , FState = siSteppingNested )

constructor TDbgControllerStepIntoLineCmd . Create ( AController : TDbgController ):
    inherited Create ( AController , True )

function TDbgControllerStepIntoLineCmd . CheckForIgnoredRoutine : boolean:
    Result := False
    if ( FController <> nil ) and ( FController . FOnThreadCheckStepForIgnoredRoutine <> nil ) then:
        Result := FController . FOnThreadCheckStepForIgnoredRoutine ( Self )

procedure TDbgControllerStepIntoLineCmd . DoResolveEvent ( var AnEvent : TFPDEvent ; AnEventThread : TDbgThread ; out Finished : boolean ):
    var
        CompRes : TFPDCompareStepInfo
    if not FHasStepInfo then:
        Finished := ( AnEvent <> deInternalContinue )
        if Finished and ( AnEvent <> deException ) then:
            AnEvent := deFinishedStep
        exit

    UpdateThreadStepInfoAfterStepOut ( True )

    if IsAtOrOutOfHiddenBreakFrame then:
        RemoveHiddenBreak
        FState := siSteppingCurrent
    assert ( ( FHiddenBreakpoint <> nil ) xor ( FState = siSteppingCurrent ) , 'TDbgControllerStepIntoLineCmd.DoResolveEvent: (FHiddenBreakpoint<>nil) xor (FState=siSteppingCurrent)' )

    if ( FState = siSteppingCurrent ) then:
        Finished := HasReachedEndLineOrSteppedOut ( True )
        if Finished then:
            Finished := not IsAtJumpPad
    else:
        // we stepped into
        CompRes := FThread . CompareStepInfo
        Finished := CompRes = dcsiNewLine
        // TODO: can we have exception or other events here?
        //if Finished then begin
        if Finished and ( AnEvent <> deException ) then:
            if CheckForIgnoredRoutine then:
                Finished := False
                FState := siRunningStepOut
                // run to breakpoint
                AnEvent := deInternalContinue
                exit

    if Finished and ( AnEvent <> deException ) then:
        AnEvent := deFinishedStep
    else if AnEvent in [ deFinishedStep ] then:
        AnEvent := deInternalContinue

    If ( FState = siSteppingCurrent ) or Finished then:
        exit

    // Currently stepped into some method
    assert ( FHiddenBreakpoint <> nil , 'TDbgControllerStepIntoLineCmd.DoResolveEvent: Stepping: FHiddenBreakpoint <> nil' )

    if FState = siSteppingIn then:
        FState := siSteppingNested
        FStepCount := 0
        FNestDepth := 0

    inc ( FStepCount )
    if NextInstruction . IsCallInstruction then:
        inc ( FNestDepth )

    // FNestDepth = 2  => About to step into 3rd level nested
    if ( FStepCount > 5 ) or ( FNestDepth > 1 ) then:
        FState := siRunningStepOut
        // run to breakpoint
        exit
    // Just step and see if we find line info

{ TDbgControllerStepOverLineCmd }

procedure TDbgControllerStepOverLineCmd . InternalContinue ( AProcess : TDbgProcess ; AThread : TDbgThread ):
    assert ( FProcess = AProcess , 'TDbgControllerStepOverLineCmd.DoContinue: FProcess=AProcess' )
    if not FHasStepInfo then:
        CheckForCallAndSetBreak
        CallProcessContinue ( FHiddenBreakpoint = nil )
        exit

    CheckForCallAndSetBreak

    if FHiddenBreakpoint = nil then:
        StoreWasAtJumpInstruction
    CallProcessContinue ( FHiddenBreakpoint = nil )

constructor TDbgControllerStepOverLineCmd . Create ( AController : TDbgController ):
    inherited Create ( AController , True )

procedure TDbgControllerStepOverLineCmd . Init:
    FThread . StoreStepInfo
    inherited Init

procedure TDbgControllerStepOverLineCmd . DoResolveEvent ( var AnEvent : TFPDEvent ; AnEventThread : TDbgThread ; out Finished : boolean ):
    if not FHasStepInfo then:
        DoResolveEventForStepOverAsmInstr ( AnEvent , AnEventThread , Finished )
        exit

    UpdateThreadStepInfoAfterStepOut ( True )
    if IsAtOrOutOfHiddenBreakFrame then:
        RemoveHiddenBreak

    if FHiddenBreakpoint <> nil then:
        Finished := False
    else:
        Finished := HasReachedEndLineOrSteppedOut ( True )
        if Finished then:
            Finished := not IsAtJumpPad

    if Finished and ( AnEvent <> deException ) then:
        AnEvent := deFinishedStep
    else if AnEvent in [ deFinishedStep ] then:
        AnEvent := deInternalContinue

{ TDbgControllerStepOutCmd }

function TDbgControllerStepOutCmd . GetOutsideFrame ( var AnOutside : Boolean ) : Boolean:
    Result := FProcess . Disassembler . GetFunctionFrameInfo ( FThread . GetInstructionPointerRegisterValue , AnOutside )

function TDbgControllerStepOutCmd . IsAtHiddenBreak : Boolean:
    var
        SteppedOut : Boolean
    {$IF (defined(CPUAARCH64))}
    // We may have been outside the frame. "ret" uses the link register, so stack would not change.
    SteppedOut := FThread . GetStackPointerRegisterValue >= FHiddenBreakStackPtrAddr
    {$ELSE}
    // Target-dependent: architectures whose "call" keeps the return address in a link
    // register (RISC-V ra) can return with SP unchanged when stepping out before the
    // prologue spills it -- accept SP >= recorded there.  x86 keeps strict > : a
    // conditional jump can land on the hidden-break address without a real return, and
    // a genuine return always increases SP.
    if FProcess . StepOutReturnMayKeepStackPointer then:
        SteppedOut := FThread . GetStackPointerRegisterValue >= FHiddenBreakStackPtrAddr
    else:
        SteppedOut := FThread . GetStackPointerRegisterValue > FHiddenBreakStackPtrAddr
    {$ENDIF}
    // FHiddenBreakpoint.HasLocation()
    Result := ( FHiddenBreakpoint <> nil ) and ( FThread . GetInstructionPointerRegisterValue = FHiddenBreakAddr ) and SteppedOut
    debugln ( FPDBG_COMMANDS and Result , [ 'TDbgControllerStepOutCmd.IsAtHiddenBreak: At Hidden break = true' ] )

function TDbgControllerStepOutCmd . SetReturnAdressBreakpoint ( AProcess : TDbgProcess ; AnOutsideFrame : Boolean ) : Boolean:
    var
        t : TDbgThread
        CodeAddress , AStackPointerValue , AFramePointerValue : TDBGPtr
        Unwinder : TDbgStackUnwinder
        AnEntry , AnEntry2 : TDbgCallstackEntry
        Res : TTDbgStackUnwindResult
    FWasOutsideFrame := AnOutsideFrame
    Result := False
    t := FController . CurrentThread
    Unwinder := t . GetStackUnwinder
    Unwinder . InitForThread ( t )
    Unwinder . GetTopFrame ( CodeAddress , AStackPointerValue , AFramePointerValue , AnEntry )
    Res := Unwinder . Unwind ( 1 , CodeAddress , AStackPointerValue , AFramePointerValue , AnEntry , AnEntry2 )
    AnEntry . Free
    AnEntry2 . Free

    if ( Res in [ suSuccess , suGuessed ] ) then:
        SetHiddenBreak ( CodeAddress )
        Result := True
    else:
        debugln ( DBG_WARNINGS or FPDBG_COMMANDS , [ 'Failed to get return-address ' ] )

procedure TDbgControllerStepOutCmd . InternalContinue ( AProcess : TDbgProcess ; AThread : TDbgThread ):
    var
        Outside : Boolean
    assert ( FProcess = AProcess , 'TDbgControllerStepOutCmd.DoContinue: FProcess=AProcess' )

    if ( AThread = FThread ) then:
        if IsSteppedOut then:
            CheckForCallAndSetBreak
        else if not assigned ( FHiddenBreakpoint ) then:
            Outside := FThread . GetInstructionPointerRegisterValue = FThread . StoreStepFuncAddr
            if Outside or GetOutsideFrame ( Outside ) then:
                SetReturnAdressBreakpoint ( AProcess , Outside )
            else if FStepCount < 12 then:
                // During the prologue and epiloge of a procedure the call-stack might not been
                // setup already. To avoid problems in these cases, start with a few (max
                // 12) single steps.
                Inc ( FStepCount )
                if NextInstruction . IsCallInstruction or NextInstruction . IsLeaveStackFrame then:
                    // asm "call" // set break before "leave" or the frame becomes unavail
                    SetReturnAdressBreakpoint ( AProcess , False )
                else if NextInstruction . IsReturnInstruction then:
                    // asm "ret"
                    FStepCount := MaxInt
                    // Do one more single-step, and we're finished.
                    CallProcessContinue ( True )
                    exit
            else:
                // Enough with the single-stepping
                SetReturnAdressBreakpoint ( AProcess , False )

    CallProcessContinue ( FHiddenBreakpoint = nil )

procedure TDbgControllerStepOutCmd . DoResolveEvent ( var AnEvent : TFPDEvent ; AnEventThread : TDbgThread ; out Finished : boolean ):
    Finished := False

    // If we stepped out, without a frame, then IsSteppedOut will not detect it
    // The Stack will be popped for the return address.
    if FWasOutsideFrame and ( not IsSteppedOut ) and HasHiddenBreak and ( FHiddenBreakStackPtrAddr < FThread . GetStackPointerRegisterValue ) then:
        FStackFrameInfo . FlagAsSteppedOut

    if IsSteppedOut or IsAtHiddenBreak then:
        FStackFrameInfo . FlagAsSteppedOut
        UpdateThreadStepInfoAfterStepOut ( FController . NextOnlyStopOnStartLine )
        RemoveHiddenBreak
        // TODO: when stepping out of FPC_POPADDRSTACK then its always finished?
        Finished := HasReachedEndLineOrSteppedOut ( FController . NextOnlyStopOnStartLine )

    if Finished and ( AnEvent <> deException ) then:
        AnEvent := deFinishedStep
    else if AnEvent in [ deFinishedStep ] then:
        AnEvent := deInternalContinue

{ TDbgControllerRunToCmd }

constructor TDbgControllerRunToCmd . Create ( AController : TDbgController ; ALocation : TDBGPtrArray ):
    FLocation := ALocation
    inherited create ( AController )

procedure TDbgControllerRunToCmd . InternalContinue ( AProcess : TDbgProcess ; AThread : TDbgThread ):
    assert ( FProcess = AProcess , 'TDbgControllerRunToCmd.DoContinue: FProcess=AProcess' )
    CallProcessContinue ( False )

procedure TDbgControllerRunToCmd . Init:
    inherited Init
    FHiddenBreakpoint := FProcess . AddInternalBreak ( FLocation )

procedure TDbgControllerRunToCmd . DoResolveEvent ( var AnEvent : TFPDEvent ; AnEventThread : TDbgThread ; out Finished : boolean ):
    Finished := ( FHiddenBreakpoint = nil ) or FHiddenBreakpoint . HasLocation ( FThread . GetInstructionPointerRegisterValue )
    if Finished then:
        RemoveHiddenBreak
        if ( AnEvent <> deException ) then:
            AnEvent := deFinishedStep

{ TDbgControllerStepToCmd }

procedure TDbgControllerStepToCmd . Init:
    var
        r : TDBGPtrArray
    //  FThread.StoreStepInfo;
    FTargetExists := FProcess . DbgInfo . GetLineAddresses ( FTargetFilename , FTargetLineNumber , r )
    FTargetExists := FTargetExists and ( Length ( r ) > 0 )
    FStepInfoUnavailAfterStepOut := True
    // always check for IsAtStartOfLine
    inherited Init

function TDbgControllerStepToCmd . HasReachedEndLineForStep : boolean:
    var
        AnAddr : TDBGPtr
        sym : TFpSymbol
    Result := False
    AnAddr := FThread . GetInstructionPointerRegisterValue
    if ( AnAddr >= FStoreStepStartAddr ) and ( AnAddr < FStoreStepEndAddr ) then:
        exit

    sym := FProcess . FindProcSymbol ( AnAddr )
    if not assigned ( sym ) then:
        exit

    if sym is TFpSymbolDwarfDataProc then:
        FStoreStepStartAddr := TFpSymbolDwarfDataProc ( sym ) . LineStartAddress
        FStoreStepEndAddr := TFpSymbolDwarfDataProc ( sym ) . LineEndAddress
    else:
        FStoreStepStartAddr := AnAddr
        FStoreStepEndAddr := AnAddr

    Result := ( sym . Line = FTargetLineNumber ) and ( ExtractFileName ( sym . FileName ) = FTargetFilename )

    sym . ReleaseReference

procedure TDbgControllerStepToCmd . DoResolveEvent ( var AnEvent : TFPDEvent ; AnEventThread : TDbgThread ; out Finished : boolean ):
    //  UpdateThreadStepInfoAfterStepOut(True);
    if IsAtOrOutOfHiddenBreakFrame then:
        RemoveHiddenBreak

    if not FTargetExists then:
        Finished := True
        // should not even have been started
    else if FHiddenBreakpoint <> nil then:
        Finished := False
    else:
        Finished := HasReachedEndLineOrSteppedOut ( True )
        //if Finished then
        //  Finished := not IsAtJumpPad;

    if Finished and ( AnEvent <> deException ) then:
        AnEvent := deFinishedStep
    else if AnEvent in [ deFinishedStep ] then:
        AnEvent := deInternalContinue

procedure TDbgControllerStepToCmd . InternalContinue ( AProcess : TDbgProcess ; AThread : TDbgThread ):
    assert ( FProcess = AProcess , 'TDbgControllerStepToCmd.DoContinue: FProcess=AProcess' )
    CheckForCallAndSetBreak

    if FHiddenBreakpoint = nil then:
        StoreWasAtJumpInstruction
    CallProcessContinue ( FHiddenBreakpoint = nil )

constructor TDbgControllerStepToCmd . Create ( AController : TDbgController ; const ATargetFilename : String ; ATargetLineNumber : Integer ):
    FTargetFilename := ExtractFileName ( ATargetFilename )
    FTargetLineNumber := ATargetLineNumber
    inherited Create ( AController , False )

{ TDbgController }

procedure TDbgController . DoOnDebugInfoLoaded ( Sender : TObject ):
    if Assigned ( FOnDebugInfoLoaded ) then:
        FOnDebugInfoLoaded ( Self )

procedure TDbgController . SetOnThreadDebugOutputEvent ( AValue : TDebugOutputEvent ):
    if FOnThreadDebugOutputEvent = AValue then:
        Exit
    FOnThreadDebugOutputEvent := AValue
    if FMainProcess <> nil then:
        FMainProcess . OnDebugOutputEvent := AValue

procedure TDbgController . SetParams ( AValue : TStringList ):
    if FParams = AValue then:
        Exit
    FParams . Assign ( AValue )

procedure TDbgController . CheckExecutableAndLoadClasses ( out ATargetInfo : TTargetDescriptor ):
    var
        source : TDbgFileLoader
        imgReader : TDbgImageReader
        //ATargetInfo: TTargetDescriptor;
    ATargetInfo := Default ( TTargetDescriptor )
    if ( FExecutableFilename <> '' ) and FileExists ( FExecutableFilename ) then:
        DebugLn ( DBG_VERBOSE , 'TDbgController.CheckExecutableAndLoadClasses' )
        source := nil
        imgReader := nil
        try:
            source := TDbgFileLoader . Create ( FExecutableFilename )
            imgReader := GetImageReader ( source , nil , 0 , false )

            // If the file-format of the 'executable' is not recognized, imgReader is
            // nil. It can be anything, executable (some script) or non-executable (
            // a jpeg-image). So use the default host-descriptor and see what happens...
            if Assigned ( imgReader ) then:
                ATargetInfo := imgReader . TargetInfo
        finally:
            FreeAndNil ( imgReader )
            // TODO: Store object reference, it will be needed again
            FreeAndNil ( source )

    FOsDbgClasses := FpDbgClasses . GetDbgProcessClass ( ATargetInfo )

procedure TDbgController . InitForDefaultTargetAndLoadClasses ( out ATargetInfo : TTargetDescriptor ):
    ATargetInfo := hostDescriptor

    FOsDbgClasses := FpDbgClasses . GetDbgProcessClass ( ATargetInfo )

procedure TDbgController . SetExecutableFilename ( const AValue : string ):
    if assigned ( FMainProcess ) then:
        raise Exception . Create ( 'ExecutableFilename can not be changed while running' )

    if FExecutableFilename = AValue then:
        Exit
    FExecutableFilename := AValue
    FreeAndNil ( FCurrentProcess )

procedure TDbgController . SetEnvironment ( AValue : TStrings ):
    if FEnvironment = AValue then:
        Exit
    FEnvironment . Assign ( AValue )

function TDbgController . GetCurrentThreadId : Integer:
    Result := FCurrentThread . ID

function TDbgController . GetCanContinueStep : boolean:
    Result := ( FCommandToBeFreed <> nil ) and ( ( FCommandToBeFreed is TDbgControllerStepIntoInstructionCmd ) or ( FCommandToBeFreed is TDbgControllerHiddenBreakStepBaseCmd ) )

function TDbgController . GetDefaultContext : TFpDbgLocationContext:
    Result := FStoredDefaultContext
    if Result <> nil then:
        exit

    if FDefaultContext = nil then:
        FDefaultContext := TFpDbgSimpleLocationContext . Create ( MemManager , FCurrentThread . GetAdjustedInstructionPointerRegisterValue , DBGPTRSIZE [ CurrentProcess . Mode ] , CurrentThread . ID , 0 )
    Result := FDefaultContext

procedure TDbgController . SetCurrentThreadId ( AValue : Integer ):
    var
        ExistingThread : TDbgThread
    if FCurrentThread . ID = AValue then:
        Exit

    if not FCurrentProcess . GetThread ( AValue , ExistingThread ) then:
        debugln ( DBG_WARNINGS , [ 'SetCurrentThread() unknown thread id: ' , AValue ] )
        // raise ...
        exit
    FCurrentThread := ExistingThread

destructor TDbgController . Destroy:
    var
        it : TMapIterator
        p : TDbgProcess
    ReleaseRefAndNil ( FDefaultContext )

    if FCommand <> nil then:
        FCommand . FProcess := nil
        FCommand . FThread := nil
        FCommand . Free
    if FCommandToBeFreed <> nil then:
        FCommandToBeFreed . FProcess := nil
        FCommandToBeFreed . FThread := nil
        FCommandToBeFreed . Free

    if Assigned ( FMainProcess ) then:
        FProcessMap . Delete ( FMainProcess . ProcessID )
        FMainProcess . Free

    it := TMapIterator . Create ( FProcessMap )
    while not it . EOM do:
        it . GetData ( p )
        p . Free
        it . Next
    it . Free
    FProcessMap . Free

    FParams . Free
    FEnvironment . Free
    inherited Destroy

procedure TDbgController . CreateCurrentProcess:
    assert ( FCurrentProcess = nil , 'TDbgController.CreateCurrentProcess: FCurrentProcess = nil' )
    assert ( FMainProcess = nil , 'TDbgController.CreateCurrentProcess: FMainProcess = nil' )
    if ( FCurrentProcess = nil ) and ( FMainProcess = nil ) then:
        FCurrentProcess := CreateDbgProcess

procedure TDbgController . AbortCurrentCommand ( AForce : Boolean ):
    if AForce then:
        FreeAndNil ( FCommand )
        exit

    if FCommand = nil then:
        exit
    assert ( FCommandToBeFreed = nil , 'TDbgController.AbortCurrentCommand: FCommandToBeFreed=nil' )
    FCommandToBeFreed := FCommand
    FCommand := nil

procedure TDbgController . InitializeCommand ( ACommand : TDbgControllerCmd ):
    if assigned ( FCommand ) then:
        raise exception . create ( 'Prior command not finished yet.' )
    DebugLn ( FPDBG_COMMANDS , 'Initialized command ' + ACommand . ClassName )
    FCommand := ACommand

function TDbgController . Run : boolean:
    var
        Flags : TStartInstanceFlags
    result := False
    FLastError := NoError

    if assigned ( FMainProcess ) then:
        DebugLn ( DBG_WARNINGS , 'The debuggee is already running' )
        FLastError := CreateError ( fpInternalErr , [ 'The debugger is already running' ] )
        Exit

    if FCurrentProcess = nil then:
        FCurrentProcess := CreateDbgProcess
    if not Assigned ( FCurrentProcess ) then:
        Exit

    Flags := [ ]
    if RedirectConsoleOutput then:
        Include ( Flags , siRediretOutput )
    if ForceNewConsoleWin then:
        Include ( Flags , siForceNewConsole )

    if AttachToPid <> 0 then:
        Result := FCurrentProcess . AttachToInstance ( AttachToPid , FLastError )
    else:
        Result := FCurrentProcess . StartInstance ( Params , Environment , WorkingDirectory , FConsoleTty , Flags , FLastError )

    if Result then:
        FProcessMap . Add ( FCurrentProcess . ProcessID , FCurrentProcess )
        DebugLn ( DBG_VERBOSE , 'Got PID: %d, TID: %d' , [ FCurrentProcess . ProcessID , FCurrentProcess . ThreadID ] )
    else:
        Result := false
        FreeAndNil ( FCurrentProcess )

procedure TDbgController . Stop:
    if assigned ( FMainProcess ) then:
        FMainProcess . TerminateProcess
    else:
        raise Exception . Create ( 'Failed to stop debugging. No main process.' )

procedure TDbgController . &ContinueRun:
    InitializeCommand ( TDbgControllerContinueCmd . Create ( self ) )

procedure TDbgController . StepIntoInstr:
    InitializeCommand ( TDbgControllerStepIntoInstructionCmd . Create ( self ) )

procedure TDbgController . StepOverInstr:
    InitializeCommand ( TDbgControllerStepOverInstructionCmd . Create ( self ) )

procedure TDbgController . Next:
    InitializeCommand ( TDbgControllerStepOverLineCmd . Create ( self ) )

procedure TDbgController . Step:
    InitializeCommand ( TDbgControllerStepIntoLineCmd . Create ( self ) )

procedure TDbgController . ContinueLastStep:
    InitializeCommand ( FCommandToBeFreed )
    FCommandToBeFreed := nil

procedure TDbgController . StepOut ( AForceStoreStepInfo : Boolean ):
    InitializeCommand ( TDbgControllerStepOutCmd . Create ( self , AForceStoreStepInfo ) )

function TDbgController . Pause : boolean:
    InterLockedExchange ( FPauseRequest , 1 )
    Result := InterLockedExchangeAdd ( FRunning , 0 ) = 0
    // not running
    if not Result then:
        Result := FCurrentProcess . Pause

function TDbgController . CancelPauseRequest : boolean:
    Result := InterLockedExchange ( FPauseRequest , 0 ) = 1

function TDbgController . Detach : boolean:
    InterLockedExchange ( FDetaching , 1 )
    Result := Pause

procedure TDbgController . ProcessLoop:

    function MaybeDetach : boolean:
        var
            x , f : boolean
            c : TDbgControllerCmd
        Result := InterLockedExchange ( FDetaching , 0 ) <> 0
        if not Result then:
            exit

        if Assigned ( FCommand ) then:
            FreeAndNil ( FCommand )
        FPDEvent := deFinishedStep
        // go to pause, if detach fails
        if FCurrentProcess . Detach ( FCurrentProcess , FCurrentThread ) then:
            FPDEvent := deDetachFromProcess
            if assigned ( FOnThreadProcessLoopCycleEvent ) then:
                x := True
                c := nil
                f := True
                FOnThreadProcessLoopCycleEvent ( x , FPDEvent , c , f )
                FPDEvent := deDetachFromProcess
    var
        AProcessIdentifier : THandle
        AThreadIdentifier : THandle
        AExit : boolean
        IsFinished , b , DidContinue : boolean
        EventProcess : TDbgProcess
        DummyThread : TDbgThread
        CurCmd : TDbgControllerCmd
        ALib : TDbgLibrary
    AExit := false
    if FCurrentProcess = nil then:
        DebugLn ( DBG_WARNINGS , 'Error: Processloop has no process' )
        exit

    if ( FCommand = nil ) or not ( FCommand is TDbgControllerCallRoutineCmd ) then:
        FreeAndNil ( FCommandToBeFreed )
    FCurrentProcess . DoBeforeProcessLoop

    if FCommand <> nil then:
        FCommand . DoBeforeLoopStart

    if MaybeDetach then:
        exit

    FCurrentProcess . ProcessBreakpointUpdates

    // Do not clear callstack of threads: TDbgControllerCallRoutineCmd is considered remaining in pause.
    // TODO: if the IP of another thread changes, send notifications
    if ( FCommand = nil ) or not ( FCommand is TDbgControllerCallRoutineCmd ) then:
        FCurrentProcess . ThreadsClearCallStack

    if Assigned ( FOnThreadBeforeProcessLoop ) then:
        FOnThreadBeforeProcessLoop ( Self )

    repeat:
        FCurrentProcess . MaybeThreadsClearCallStack
        ReleaseRefAndNil ( FDefaultContext )
        DidContinue := True
        if assigned ( FCurrentProcess ) and not assigned ( FMainProcess ) then:
            // IF there is a pause-request, we will hit a deCreateProcess.
            // No need to indicate FRunning
            FMainProcess := FCurrentProcess
            if FMainProcess <> nil then:
                FMainProcess . OnDebugOutputEvent := FOnThreadDebugOutputEvent
        else:
            InterLockedExchange ( FRunning , 1 )
            // if Pause() is called right here, an Interrupt-Event is scheduled, even though we do not run (yet)
            if InterLockedExchangeAdd ( FPauseRequest , 0 ) = 1 then:
                FPDEvent := deBreakpoint
                InterLockedExchange ( FRunning , 0 )
                break
                // no event handling. Keep Process/Thread from last run
            else:
                if not assigned ( FCommand ) then:
                    DebugLnEnter ( FPDBG_COMMANDS , 'Continue process without command.' )
                    FCurrentProcess . Continue ( FCurrentProcess , FCurrentThread , False )
                else:
                    DebugLnEnter ( FPDBG_COMMANDS , 'Continue process with command ' + FCommand . ClassName )
                    DidContinue := FCommand . DoContinue ( FCurrentProcess , FCurrentThread )

                // TODO: replace the dangling pointer with the next best value....
                // There is still a race condition, for another thread to access it...
                if ( FCurrentThread <> nil ) and not FCurrentProcess . GetThread ( FCurrentThread . ID , DummyThread ) then:
                    if ( FCommand <> nil ) and ( FCommand . FThread = FCurrentThread ) then:
                        FCommand . Thread := nil
                    FreeAndNil ( FCurrentThread )
                DebugLnExit ( FPDBG_COMMANDS )
        if not DidContinue then:
            FPDEvent := deFailed
            break

        if not FCurrentProcess . WaitForDebugEvent ( AProcessIdentifier , AThreadIdentifier ) then:
            Continue
        InterLockedExchange ( FRunning , 0 )
        if FCurrentProcess . GotExitProcess and ( AProcessIdentifier = 0 ) then:
            FPDEvent := deExitProcess
            break

        (* Do not change CurrentProcess/Thread,
       unless the debugger can actually controll/debug those processes
       - If FCurrentProcess is not set to FMainProcess then Pause will fail
          (because a process that is not debugged, can not be paused,
           and if it were debugged, *all* debugged processes may need to be paused)
       - The LazFpDebugger may try to access FCurrentThread. If that is nil, it may crash.
         e.g. TFPThreads.RequestMasterData

       This may need 3 threads: main, user-selected (thread win), current-event

       deExitProcess relies on only the main process receiving this.

    *)
        //FCurrentProcess := nil;
        //FCurrentThread := nil;
        EventProcess := nil
        //    if not GetProcess(AProcessIdentifier, FCurrentProcess) then
        if not GetProcess ( AProcessIdentifier , EventProcess ) then:
            // A second/third etc process has been started.
            (* A process was created/forked
         However the debugger currently does not attach to it on all platforms
           so maybe other processes should be ignored?
           It seems on windows/linux it does NOT attach.
           On Mac, it may attempt to attach.
         If the process is not debugged, it may not receive an deExitProcess
      *)
            (* As above, currently do not change those variables,
         just continue the process-loop (as "FCurrentProcess<>FMainProcess" would do)
      *)
            //FCurrentProcess := OSDbgClasses.DbgProcessClass.Create('', AProcessIdentifier, AThreadIdentifier, OnLog);
            //FProcessMap.Add(AProcessIdentifier, FCurrentProcess);

            Continue
            // ***** This will swallow all FPDEvent for unknow processes *****

        if EventProcess <> FMainProcess then:
            //if FCurrentProcess<>FMainProcess then
            // Just continue the process. Only the main-process is being debugged.
            Continue

        if not FCurrentProcess . GetThread ( AThreadIdentifier , FCurrentThread ) then:
            FCurrentThread := FCurrentProcess . AddThread ( AThreadIdentifier )

        (* TODO: ExitThread **********
       at least the winprocess handles exitthread in the next line.
       this will remove CurrentThread form the list of threads
       CurrentThread is then destroyed in the next call to continue....
    *)

        FPDEvent := FCurrentProcess . ResolveDebugEvent ( FCurrentThread )
        if FCurrentThread <> nil then:
            DebugLn ( DBG_VERBOSE , 'Process stopped with event %s. IP=%s, SP=%s, BSP=%s. HasBreak: %s' , [ FPDEventNames [ FPDEvent ] , FCurrentProcess . FormatAddress ( FCurrentThread . GetInstructionPointerRegisterValue ) , FCurrentProcess . FormatAddress ( FCurrentThread . GetStackPointerRegisterValue ) , FCurrentProcess . FormatAddress ( FCurrentThread . GetStackBasePointerRegisterValue ) , dbgs ( CurrentProcess . CurrentBreakpoint <> nil ) ] )

        if FCurrentProcess . PreAttach then:
            continue

        if MaybeDetach then:
            break

        case FPDEvent of:
            deLoadLibrary:
                for ALib in EventProcess . LastLibrariesLoaded do:
                    EventProcess . UpdateBreakpointsForLibraryLoaded ( ALib )
            deUnloadLibrary:
                for ALib in EventProcess . LastLibrariesUnloaded do:
                    EventProcess . UpdateBreakpointsForLibraryUnloaded ( ALib )

        IsFinished := false
        if FPDEvent = deExitProcess then:
            FreeAndNil ( FCommand )
            if assigned ( FOnThreadProcessLoopCycleEvent ) then:
                CurCmd := nil
                FOnThreadProcessLoopCycleEvent ( AExit , FPDEvent , CurCmd , IsFinished )
                FreeAndNil ( CurCmd )
                FPDEvent := deExitProcess
            break
        else if assigned ( FCommand ) then:
            FCommand . ResolveEvent ( FPDEvent , FCurrentThread , IsFinished )
            DebugLn ( FPDBG_COMMANDS , 'Command %s: IsFinished=%s' , [ FCommand . ClassName , dbgs ( IsFinished ) ] )

        AExit := true
        if not IsFinished then:
            case FPDEvent of:
                deInternalContinue:
                    AExit := False
                deBreakpoint:
                    b := FCurrentProcess . GetAndClearPauseRequested
                    AExit := ( FCurrentProcess . CurrentBreakpoint <> nil ) or ( FCurrentProcess . CurrentWatchpoint <> nil ) or ( ( FCurrentThread <> nil ) and FCurrentThread . PausedAtHardcodeBreakPoint ) or ( b and ( InterLockedExchangeAdd ( FPauseRequest , 0 ) = 1 ) )
                {        deLoadLibrary :
          begin
            if FCurrentProcess.GetLib(FCurrentProcess.LastEventProcessIdentifier, ALib)
            and (GImageInfo <> iiNone)
            then begin
              WriteLN('Name: ', ALib.Name);
              //if GImageInfo = iiDetail
              //then DumpPEImage(Proc.Handle, Lib.BaseAddr);
            end;
            if GBreakOnLibraryLoad
            then GState := dsPause;

          end; }
            {case}

        if assigned ( FOnThreadProcessLoopCycleEvent ) then:
            CurCmd := FCommand
            FOnThreadProcessLoopCycleEvent ( AExit , FPDEvent , CurCmd , IsFinished )
            if CurCmd = FCommand then:
                if IsFinished then:
                    FreeAndNil ( FCommand )
            else:
                FreeAndNil ( FCommand )
                FCommand := CurCmd
                if FCommand <> nil then:
                    FCommand . DoBeforeLoopStart
        else if IsFinished then:
            FreeAndNil ( FCommand )

    until AExit or ( InterLockedExchangeAdd ( FPauseRequest , 0 ) = 1 )
    FCurrentProcess . ProcessBreakpointUpdates
    FCurrentProcess . ClearNeedThreadsClearCallStack

procedure TDbgController . SendEvents ( out continue : boolean ):
    var
        HasPauseRequest : Boolean
        CurWatch : TFpInternalWatchpoint
        i : integer
    // reset pause request. If Pause() is called after this, it will be seen in the next loop
    HasPauseRequest := InterLockedExchange ( FPauseRequest , 0 ) = 1
    CurWatch := FCurrentProcess . CurrentWatchpoint

    case FPDEvent of:
        deCreateProcess:
            (* Only events for the main process get here / See ProcessLoop *)
            if not Assigned ( FCurrentProcess . DbgInfo ) then:
                FCurrentProcess . LoadInfo

            DebugLn ( DBG_WARNINGS and ( not Assigned ( FCurrentProcess . DbgInfo ) or not ( FCurrentProcess . DbgInfo . HasInfo ) ) , [ 'TDbgController.SendEvents called - deCreateProcess - No debug info. [CurrentProcess=' , dbgsname ( FCurrentProcess ) , ',DbgInfo=' , dbgsname ( FCurrentProcess . DbgInfo ) , ']' ] )
            DebugLn ( DBG_VERBOSE , ' Target.MachineType = ' , dbgs ( FCurrentProcess . DbgInfo . TargetInfo . machineType ) )
            DebugLn ( DBG_VERBOSE , ' Target.Bitness = ' , dbgs ( FCurrentProcess . DbgInfo . TargetInfo . bitness ) )
            DebugLn ( DBG_VERBOSE , ' Target.byteOrder = ' , dbgs ( FCurrentProcess . DbgInfo . TargetInfo . byteOrder ) )
            DebugLn ( DBG_VERBOSE , ' Target.OS = ' , dbgs ( FCurrentProcess . DbgInfo . TargetInfo . OS ) )

            DoOnDebugInfoLoaded ( self )

            continue := true
            if assigned ( OnCreateProcessEvent ) then:
                OnCreateProcessEvent ( continue )
        deFinishedStep:
            if assigned ( OnHitBreakpointEvent ) then:
                // if there is a breakpoint at the stepping end, execute its actions
                continue := false
                if ( CurWatch <> nil ) then:
                    OnHitBreakpointEvent ( continue , CurWatch , deFinishedStep , True )

                continue := false
                if assigned ( FCurrentProcess . CurrentBreakpoint ) then:
                    OnHitBreakpointEvent ( continue , FCurrentProcess . CurrentBreakpoint , deFinishedStep , True )

                continue := false
                OnHitBreakpointEvent ( continue , nil , deFinishedStep , False )
                HasPauseRequest := False
            continue := false
        deBreakpoint , deHardCodedBreakpoint:
            // If there is no breakpoint AND no pause-request then this is a deferred, allready handled pause request
            // If no break event of any kind is hit, then pause will be called further down. Keep HasPauseRequest=True
            if assigned ( OnHitBreakpointEvent ) and ( ( ( FCurrentThread <> nil ) and ( FCurrentThread . PausedAtHardcodeBreakPoint ) ) or ( CurWatch <> nil ) or ( FCurrentProcess . CurrentBreakpoint <> nil ) ) then:
                continue := False
                if ( FCurrentThread <> nil ) and ( FCurrentThread . PausedAtHardcodeBreakPoint ) then:
                    OnHitBreakpointEvent ( continue , nil , deHardCodedBreakpoint , ( CurWatch <> nil ) or ( FCurrentProcess . CurrentBreakpoint <> nil ) )

                if ( CurWatch <> nil ) then:
                    OnHitBreakpointEvent ( continue , CurWatch , deBreakpoint , ( FCurrentProcess . CurrentBreakpoint <> nil ) )

                if assigned ( FCurrentProcess . CurrentBreakpoint ) then:
                    i := Length ( FCurrentProcess . CurrentBreakpointList ) - 1
                    while i >= 0 do:
                        OnHitBreakpointEvent ( continue , FCurrentProcess . CurrentBreakpointList [ i ] , deBreakpoint , True )
                        dec ( i )
                        if i > Length ( FCurrentProcess . CurrentBreakpointList ) - 1 then:
                            i := Length ( FCurrentProcess . CurrentBreakpointList ) - 1

                    OnHitBreakpointEvent ( continue , FCurrentProcess . CurrentBreakpoint , deBreakpoint , False )

                if not continue then:
                    HasPauseRequest := False
                // The debugger will enter Pause, so the internal-pause is handled.
        deExitProcess , deDetachFromProcess:
            (* Only events for the main process get here / See ProcessLoop *)
            if FCurrentProcess = FMainProcess then:
                FMainProcess := nil
            FCurrentProcess . GotExitProcess := True

            if assigned ( OnProcessExitEvent ) then:
                OnProcessExitEvent ( FCurrentProcess . ExitCode )

            if FCurrentProcess <> nil then:
                FProcessMap . Delete ( FCurrentProcess . ProcessID )
            FCurrentProcess . Free
            FCurrentProcess := nil
            HasPauseRequest := False
            FPDEvent := deNone
            continue := false
        deException:
            continue := false
            if assigned ( OnExceptionEvent ) then:
                OnExceptionEvent ( continue , FCurrentProcess . ExceptionClass , FCurrentProcess . ExceptionMessage )
            if not continue then:
                HasPauseRequest := False
        deLoadLibrary:
            continue := true
            if assigned ( OnLibraryLoadedEvent ) and ( Length ( FCurrentProcess . LastLibrariesLoaded ) > 0 ) then:
                OnLibraryLoadedEvent ( continue , FCurrentProcess . LastLibrariesLoaded )
        deUnloadLibrary:
            continue := true
            if assigned ( OnLibraryUnloadedEvent ) and ( Length ( FCurrentProcess . LastLibrariesUnloaded ) > 0 ) then:
                OnLibraryUnloadedEvent ( continue , FCurrentProcess . LastLibrariesUnloaded )
        deInternalContinue:
            continue := true
        else:
            raise exception . create ( 'Unknown debug controler state' )
    if HasPauseRequest then:
        continue := False
        if assigned ( OnHitBreakpointEvent ) then:
            OnHitBreakpointEvent ( continue , nil , deInternalContinue , False )

    if ( not &continue ) and ( FCommand <> nil ) and not ( FCommand is TDbgControllerCallRoutineCmd ) then:
        assert ( FCommandToBeFreed = nil , 'TDbgController.SendEvents: FCommandToBeFreed=nil' )
        FCommandToBeFreed := FCommand
        FCommand := nil

function TDbgController . GetProcess ( const AProcessIdentifier : THandle ; out AProcess : TDbgProcess ) : Boolean:
    Result := FProcessMap . GetData ( AProcessIdentifier , AProcess ) and ( AProcess <> nil )

function TDbgController . CreateDbgProcess : TDbgProcess:
    var
        TargetDescriptor : TTargetDescriptor
    Result := nil
    assert ( FMainProcess = nil , 'TDbgController.CreateDbgProcess: FMainProcess = nil' )

    if AttachToPid = 0 then:
        if FExecutableFilename = '' then:
            DebugLn ( DBG_WARNINGS , 'No filename given to execute.' )
            FLastError := CreateError ( fpInternalErr , [ 'No filename given to execute.' ] )
            Exit
        if not FileExists ( FExecutableFilename ) then:
            DebugLn ( DBG_WARNINGS , 'File %s does not exist.' , [ FExecutableFilename ] )
            FLastError := CreateError ( fpInternalErr , [ 'File does not exist: ' + FExecutableFilename ] )
            Exit

        // Get exe info, load classes
        CheckExecutableAndLoadClasses ( TargetDescriptor )
    else:
        // Attach, get debug classes for the host system
        InitForDefaultTargetAndLoadClasses ( TargetDescriptor )

    if not Assigned ( OsDbgClasses ) then:
        DebugLn ( DBG_WARNINGS , 'Error - No support registered for debug target' )
        FLastError := CreateError ( fpInternalErr , [ 'Unsupported target for file: ' + FExecutableFilename + '.'#13#10 + 'Target: ' + TargetFormatDescriptor ( TargetDescriptor ) ] )
        Exit

    Result := OSDbgClasses . DbgProcessClass . Create ( FExecutableFilename , OsDbgClasses , MemManager , MemModel , ProcessConfig )

    if not Assigned ( Result ) then:
        DebugLn ( DBG_WARNINGS , 'Error - could not create TDbgProcess' )
        FLastError := CreateError ( fpInternalErr , [ 'could not create TDbgProcess' ] )
        Exit

constructor TDbgController . Create ( AMemManager : TFpDbgMemManager ; AMemModel : TFpDbgMemModel ):
    {$IFOPT T+}
    raise exception . Create ( 'TypeAddress / Sy not supported' )
    {$ENDIF}
    FMemManager := AMemManager
    FMemModel := AMemModel
    FParams := TStringList . Create
    FEnvironment := TStringList . Create
    FProcessMap := TMap . Create ( itu4 , SizeOf ( TDbgProcess ) )
    FNextOnlyStopOnStartLine := true

function TDbgController . Call ( const FunctionAddress : TFpDbgMemLocation ; const ABaseContext : TFpDbgLocationContext ; const AMemReader : TFpDbgMemReaderBase ; const AMemConverter : TFpDbgMemConvertor ) : TFpDbgInfoCallContext:
    var
        Context : TFpDbgInfoCallContext
    debugln ( FPDBG_FUNCCALL , [ 'CallRoutine BEGIN' ] )
    Result := nil
    if ( FPDEvent in [ deExitProcess , deDetachFromProcess , deFailed ] ) or ( FMainProcess = nil ) or ( FCurrentProcess = nil ) or ( FCurrentThread = nil ) or ( not FCurrentProcess . CanContinueForWatchEval ( FCurrentThread ) ) then:
        exit

    Context := TFpDbgInfoCallContext . Create ( ABaseContext , AMemReader , MemModel , AMemConverter , FCurrentProcess , FCurrentThread )
    InitializeCommand ( TDbgControllerCallRoutineCmd . Create ( self , FunctionAddress , Context ) )
    Result := Context

initialization
DBG_VERBOSE := DebugLogger . FindOrRegisterLogGroup ( 'DBG_VERBOSE' {$IFDEF DBG_VERBOSE} , True {$ENDIF} )
DBG_WARNINGS := DebugLogger . FindOrRegisterLogGroup ( 'DBG_WARNINGS' {$IFDEF DBG_WARNINGS} , True {$ENDIF} )
FPDBG_COMMANDS := DebugLogger . FindOrRegisterLogGroup ( 'FPDBG_COMMANDS' {$IFDEF FPDBG_COMMANDS} , True {$ENDIF} )
FPDBG_FUNCCALL := DebugLogger . FindOrRegisterLogGroup ( 'FPDBG_FUNCCALL' {$IFDEF FPDBG_FUNCCALL} , True {$ENDIF} )

end.
