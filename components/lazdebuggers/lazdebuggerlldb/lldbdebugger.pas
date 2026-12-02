(*  This program is free software: you can redistribute it and/or modify
    it under the terms of the GNU General Public License as published by
    the Free Software Foundation, either version 2, 3 or any later version
    of the License (at your option).

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
    GNU General Public License for more details.

    You should have received a copy of the GNU General Public License
    along with this program.  If not, see <https://www.gnu.org/licenses/>.
*)

(*
  settings set target.output-path /tmp/out.txt
*)
unit LldbDebugger

{$mode objfpc}
{$H+}

interface

// LazUtils
// DebuggerIntf
// CmdLineDebuggerBase
// LazDebuggerLldb
uses Classes , SysUtils , strutils , math , LazClasses , LazFileUtils , {$ifdef FORCE_LAZLOGGER_DUMMY} LazLoggerDummy {$else} LazLoggerBase {$endif} , LazStringUtils , Maps , DbgIntfDebuggerBase , DbgIntfBaseTypes , RegExpr , DebugProcess , LldbInstructions , LldbHelper , LazDebuggerIntf , LazDebuggerIntfBaseTypes , LazDebuggerIntfExcludedRoutines , LazDebuggerIntfExceptions

type

    (*
   *  Commands
   *)

    TLldbDebugger = class
    TLldbDebuggerCommand = class

    { TLldbDebuggerCommandQueue }

    TLldbDebuggerCommandQueue = class ( TRefCntObjList ):
        private
        FDebugger : TLldbDebugger
        FLockQueueRun : Integer
        function Get ( Index : Integer ) : TLldbDebuggerCommand
        procedure Put ( Index : Integer ; const AValue : TLldbDebuggerCommand )
        private
        FRunningCommand : TLldbDebuggerCommand
        procedure Run
        // Call Debugger.OnIdle // set IsIdle
        protected
        procedure CommandFinished ( ACommand : TLldbDebuggerCommand )
        public
        constructor Create ( ADebugger : TLldbDebugger )
        destructor Destroy; override;
        procedure CancelAll
        procedure CancelForRun
        procedure LockQueueRun
        procedure UnLockQueueRun
        property Items [ Index : Integer ] : TLldbDebuggerCommand read Get write Put
        default
        procedure QueueCommand ( AValue : TLldbDebuggerCommand )
        procedure DoLineDataReceived ( var ALine : String )
        property RunningCommand : TLldbDebuggerCommand read FRunningCommand

    { TLldbDebuggerCommand }

    TLldbDebuggerCommand = class ( TRefCountedObject ):
        private
        FCancelableForRun : Boolean
        FOwner : TLldbDebugger
        FIsRunning : Boolean
        function GetDebuggerState : TDBGState
        function GetCommandQueue : TLldbDebuggerCommandQueue
        function GetInstructionQueue : TLldbInstructionQueue
        protected
        procedure DoLineDataReceived ( var ALine : String ); virtual;
        procedure DoExecute; virtual; abstract;
        procedure DoCancel; virtual;
        procedure Finished

        procedure InstructionSucceeded ( AnInstruction : TObject )
        procedure InstructionFailed ( AnInstruction : TObject )

        procedure QueueInstruction ( AnInstruction : TLldbInstruction )
        procedure SetDebuggerState ( const AValue : TDBGState )
        property Debugger : TLldbDebugger read FOwner
        property CommandQueue : TLldbDebuggerCommandQueue read GetCommandQueue
        property InstructionQueue : TLldbInstructionQueue read GetInstructionQueue
        property DebuggerState : TDBGState read GetDebuggerState
        public
        constructor Create ( AOwner : TLldbDebugger )
        destructor Destroy; override;
        procedure Execute
        procedure Cancel
        property CancelableForRun : Boolean read FCancelableForRun write FCancelableForRun

    { TLldbDebuggerCommandInit }

    TLldbDebuggerCommandInit = class ( TLldbDebuggerCommand ):
        private
        FGotLLDB : Boolean
        protected
        procedure DoExecute; override;
        procedure DoLineDataReceived ( var ALine : String ); override;

    { TLldbDebuggerCommandRun }

    TLldbDebuggerCommandRun = class ( specialize TDbgTargetExceptionInfoTemplate < TLldbDebuggerCommand > , IDbgTargetExceptionInfo ):
        private
        type
            TExceptionInfoCommand = ( exiReg0 , exiReg2 , exiClass , exiMsg )
            TExceptionInfoCommands = set of TExceptionInfoCommand
        private
        // IDbgTargetExceptionInfo
        FExceptionClassName : String
        FExceptionMessage : String
        function GetExceptionAddress : TDBGPtr
        function GetExceptionClassName : String
        function GetExceptionMessage ( out AMessage : String ) : boolean
        private
        FMode : ( cmRun , cmRunToCatch , cmRunAfterCatch , cmRunToTmpBrk )
        FState : ( crRunning , crReadingThreads , crStopped , crStoppedRaise , crDone )
        FNextStepAction : TLldbInstructionProcessStepAction
        FWaitToResume : Boolean
        FCurBrkId , FTmpBreakId : Integer
        FUnknownStopReason : String
        FThreadInstr : TLldbInstructionThreadList
        // cleared in Setstate
        FCurrentExceptionInfo : record FHasCommandData : TExceptionInfoCommands ; FObjAddress , FFramePtr : TDBGPtr ; FExceptClass : String ; FExceptMsg : String ; end
        FFramePtrAtStart : TDBGPtr
        FFramesDescending : Boolean
        procedure ThreadInstructionSucceeded ( Sender : TObject )
        procedure ExceptionReadReg0Success ( Sender : TObject )
        procedure ExceptionReadReg2Success ( Sender : TObject )
        procedure ExceptionReadClassSuccess ( Sender : TObject )
        procedure ExceptionReadMsgSuccess ( Sender : TObject )
        procedure CatchesStackInstructionFinished ( Sender : TObject )
        procedure SearchFpStackInstructionFinished ( Sender : TObject )
        procedure SearchExceptFpStackInstructionFinished ( Sender : TObject )
        procedure TempBreakPointSet ( Sender : TObject )
        procedure RunInstructionSucceeded ( AnInstruction : TObject )
        procedure ResetStateToRun
        procedure SetNextStepCommand ( AStepAction : TLldbInstructionProcessStepAction )
        procedure ResumeWithNextStepCommand
        procedure SetTempBreakPoint ( AnAddr : TDBGPtr )
        procedure DeleteTempBreakPoint
        Procedure SetDebuggerLocation ( AnAddr , AFrame : TDBGPtr ; AFuncName , AFile , AFullFile : String ; SrcLine : integer )
        protected
        FStepAction : TLldbInstructionProcessStepAction
        procedure DoLineDataReceived ( var ALine : String ); override;
        procedure DoCancel; override;
        procedure DoInitialExecute; virtual; abstract;
        procedure DoExecute; override;
        public
        constructor Create ( AOwner : TLldbDebugger )
        destructor Destroy; override;

    { TLldbDebuggerCommandRunStep }

    TLldbDebuggerCommandRunStep = class ( TLldbDebuggerCommandRun ):
        private
        protected
        procedure DoInitialExecute; override;
        public
        constructor Create ( AOwner : TLldbDebugger ; AStepAction : TLldbInstructionProcessStepAction )

    { TLldbDebuggerCommandRunLaunch }

    TLldbDebuggerCommandRunLaunch = class ( TLldbDebuggerCommandRun ):
        private
        FRunInstr : TLldbInstruction
        FLaunchWarnings : String
        procedure CollectDwarfLoadErrors ( Sender : TObject )
        procedure ExceptBreakInstructionFinished ( Sender : TObject )
        procedure LaunchInstructionSucceeded ( Sender : TObject )
        procedure TargetCreated ( Sender : TObject )
        protected
        procedure DoInitialExecute; override;
        public
        constructor Create ( AOwner : TLldbDebugger )

    { TLldbDebuggerCommandStop }

    TLldbDebuggerCommandStop = class ( TLldbDebuggerCommand ):
        private
        procedure StopInstructionSucceeded ( Sender : TObject )
        protected
        procedure DoExecute; override;

    { TLldbDebuggerCommandLocals }

    TLldbDebuggerCommandLocals = class ( TLldbDebuggerCommand ):
        private
        FLocals : IDbgLocalsListIntf
        FLocalsInstr : TLldbInstructionLocals
        procedure DoLocalsFreed ( Sender : TObject )
        procedure LocalsInstructionFinished ( Sender : TObject )
        protected
        procedure DoExecute; override;
        public
        constructor Create ( AOwner : TLldbDebugger ; ALocals : IDbgLocalsListIntf )
        destructor Destroy; override;

    { TLldbDebuggerCommandEvaluate }

    TLldbDebuggerCommandEvaluate = class ( TLldbDebuggerCommand ):
        private
        FInstr : TLldbInstructionExpression
        FWatchValue : IDbgWatchValueIntf
        FExpr : String
        FFlags : TWatcheEvaluateFlags
        FCallback : TDBGEvaluateResultCallback
        procedure DoWatchFreed ( Sender : TObject )
        procedure EvalInstructionFailed ( Sender : TObject )
        procedure EvalInstructionSucceeded ( Sender : TObject )
        protected
        procedure DoExecute; override;
        public
        // TODO: Pass FCurrentStackFrame to create
        constructor Create ( AOwner : TLldbDebugger ; AWatchValue : IDbgWatchValueIntf )
        constructor Create ( AOwner : TLldbDebugger ; AnExpr : String ; AFlags : TWatcheEvaluateFlags ; ACallback : TDBGEvaluateResultCallback )
        destructor Destroy; override;

    { TlldbInternalBreakPoint }

    TlldbInternalBreakPoint = class:
        private
        FDwarfLoadErrors : String
        FName : String
        FBeforePrologue : Boolean
        FId : Integer
        FDebugger : TLldbDebugger
        FOnFail : TNotifyEvent
        FOnFinish : TNotifyEvent
        procedure BreakSetSuccess ( Sender : TObject )
        procedure DoFailed ( Sender : TObject )
        procedure DoFinished ( Sender : TObject )
        procedure QueueInstruction ( AnInstr : TLldbInstruction )
        public
        constructor Create ( AName : String ; ADebugger : TLldbDebugger ; ABeforePrologue : Boolean = False )
        destructor Destroy; override;
        procedure Enable
        procedure Disable
        procedure Remove
        property BreakId : Integer read FId
        property OnFail : TNotifyEvent read FOnFail write FOnFail
        property OnFinish : TNotifyEvent read FOnFinish write FOnFinish
        property DwarfLoadErrors : String read FDwarfLoadErrors

    { TLldbDebuggerCommandRegister }

    TLldbDebuggerCommandRegister = class ( TLldbDebuggerCommand ):
        private
        FRegisters : TRegisters
        procedure RegisterInstructionFinished ( Sender : TObject )
        protected
        procedure DoExecute; override;
        procedure DoCancel; override;
        public
        constructor Create ( AOwner : TLldbDebugger ; ARegisters : TRegisters )
        destructor Destroy; override;
        property Registers : TRegisters read FRegisters

    (*
   *  Debugger
   *)
    { TLldbDebugger }

    { TLldbDebuggerProperties }

    TLldbDebuggerProperties = class ( TDebuggerProperties ):
        private
        FLaunchNewTerminal : Boolean
        FSkipGDBDetection : Boolean
        FIgnoreLaunchWarnings : Boolean
        public
        constructor Create; override;
        procedure Assign ( Source : TPersistent ); override;
        published
        property LaunchNewTerminal : Boolean read FLaunchNewTerminal write FLaunchNewTerminal default False
        property SkipGDBDetection : Boolean read FSkipGDBDetection write FSkipGDBDetection default False
        property IgnoreLaunchWarnings : Boolean read FIgnoreLaunchWarnings write FIgnoreLaunchWarnings default False

    TLldbDebugger = class ( TDebuggerIntf ):
        private
        FDebugProcess : TDebugProcess
        FDebugInstructionQueue : TLldbInstructionQueue
        FCommandQueue : TLldbDebuggerCommandQueue
        FInIdle : Boolean
        FCurrentLocation : TDBGLocationRec
        FCurrentStackFrame : Integer
        FCurrentThreadId : Integer
        FCurrentThreadFramePtr : TDBGPtr
        FBreakErrorBreak : TlldbInternalBreakPoint
        FRunErrorBreak : TlldbInternalBreakPoint
        FExceptionBreak : TlldbInternalBreakPoint
        FPopExceptStack , FCatchesBreak , FReRaiseBreak : TlldbInternalBreakPoint
        FTargetWidth : Byte
        FTargetRegisters : array [ 0 .. 2 ] of String
        FLldbMissingBreakSetDisable : Boolean
        FMirroredExcludedRoutines : TDbgExeProcSelectorSyncTargetList
        // cleared in Setstate
        FExceptionInfo : record FReg0Cmd , FReg2Cmd , FExceptClassCmd , FExceptMsgCmd : String ; FAtExcepiton : Boolean ; end
        (* DoAfterLineReceived is called after DebugInstruction.ProcessInputFromDbg
         (but not if ProcessInputFromDbg already handled the Line)
       DoAfterLineReceived will first call CommandQueue.DoLineDataReceived
    *)
        procedure DoAfterLineReceived ( var ALine : String )
        //
        procedure DoBeforeLineReceived ( var ALine : String )
        // Before DebugInstruction.ProcessInputFromDbg
        procedure DoCmdLineDebuggerTerminated ( Sender : TObject )
        procedure DoLineSentToDbg ( Sender : TObject ; ALine : String )

        function LldbRun : Boolean
        function LldbStep ( AStepAction : TLldbInstructionProcessStepAction ) : Boolean
        function LldbStop : Boolean
        function LldbPause : Boolean
        function LldbEvaluate ( const AExpression : String ; EvalFlags : TWatcheEvaluateFlags ; ACallback : TDBGEvaluateResultCallback ) : Boolean
        function LldbEnvironment ( const AVariable : String ; const ASet : Boolean ) : Boolean
        procedure TerminateLldb
        // Kills external debugger
        protected
        procedure DoBeforeLaunch; virtual;
        procedure DoAfterLaunch ( var LaunchWarnings : string ); virtual;
        procedure DoBeginReceivingLines ( Sender : TObject )
        procedure DoEndReceivingLines ( Sender : TObject )
        procedure LockRelease; override;
        procedure UnlockRelease; override;
        procedure QueueCommand ( const ACommand : TLldbDebuggerCommand )
        //procedure DoBeforeState(const OldState: TDBGState); override;
        procedure DoState ( const OldState : TDBGState ); override;
        procedure SetErrorState ( const AMsg : String ; const AInfo : String = '' )
        function DoExceptionHit ( AExcClass , AExcMsg : String ) : Boolean
        function DoBreakpointHit ( BrkId : Integer ) : Boolean
        procedure ClearExcludedRoutines
        procedure UpdateExcludedRoutines ( AForce : Boolean = False )

        property CurrentThreadId : Integer read FCurrentThreadId
        property CurrentStackFrame : Integer read FCurrentStackFrame
        property CurrentLocation : TDBGLocationRec read FCurrentLocation
        property DebugInstructionQueue : TLldbInstructionQueue read FDebugInstructionQueue
        property CommandQueue : TLldbDebuggerCommandQueue read FCommandQueue
        protected
        function CreateBreakPoints : TDBGBreakPoints; override;
        //function  CreateLineInfo: TDBGLineInfo; override;
        function CreateLocals : TLocalsSupplier; override;
        function CreateRegisters : TRegisterSupplier; override;
        //function  CreateDisassembler: TDBGDisassembler; override;
        function CreateCallStack : TCallStackSupplier; override;
        function CreateWatches : TWatchesSupplier; override;
        function CreateThreads : TThreadsSupplier; override;
        function GetTargetWidth : Byte; override;
        procedure DoExcludedRoutinesChanged; override;
        function GetIsIdle : Boolean; override;
        //function  GetCommands: TDBGCommands; override;
        class function GetSupportedCommands : TDBGCommands; override;
        function RequestCommand ( const ACommand : TDBGCommand ; const AParams : array of const ; const ACallback : TMethod ) : Boolean; override;
        public
        // Creates debuggerproperties
        class function CreateProperties : TDebuggerProperties; override;
        class function ExeBaseName : String; override;
        class function Caption : String; override;
        class function ExePaths : String; override;
        class function ExePathsMruGroup : TDebuggerClass; override;
        constructor Create ( const AExternalDebugger : String ); override;
        destructor Destroy; override;
        // Initializes external debugger
        procedure Init; override;
        // Kills external debugger
        procedure Done; override;
        class function RequiredCompilerOpts ( ATargetCPU , ATargetOS : String ) : TDebugCompilerRequirements; override;
        //    function GetProcessList({%H-}AList: TRunningProcessInfoList): boolean; override;
        function GetLocation : TDBGLocationRec; override;
        function NeedReset : Boolean; override;
        procedure TestCmd ( const ACommand : String ); override;

procedure Register

implementation

var
    DBG_VERBOSE : PLazLoggerLogGroup

type
    TQuoteType = ( qtNone , qtDouble , qtSingle )

function EscapeText ( ATxt : String ; AQuoteType : TQuoteType ) : String:
    var
        q : String
        s , d : Integer
    Result := ATxt
    if ( pos ( ' ' , ATxt ) < 1 ) and ( pos ( '\' , ATxt ) < 1 ) then:
        exit

    case AQuoteType of:
        qtDouble:
            q := '"'
        qtSingle:
            q := ''''
        otherwise:
            q := ''

    SetLength ( Result , Length ( ATxt ) * 2 + 2 )

    s := 0
    d := 1

    if q <> '' then:
        Result [ d ] := q [ 1 ]
        inc ( d )

    while s < Length ( ATxt ) do:
        inc ( s )
        case ATxt [ s ] of:
            '\' , #10 , #13:
                Result [ d ] := '\'
                inc ( d )
            '''' , '"':
                if ( q = '' ) or ( q = ATxt [ s ] ) then:
                    Result [ d ] := '\'
                    inc ( d )
            ' ' , #9:
                if q = '' then:
                    Result [ d ] := '\'
                    inc ( d )
        Result [ d ] := ATxt [ s ]
        inc ( d )

    if q <> '' then:
        Result [ d ] := q [ 1 ]
        inc ( d )

    SetLength ( Result , d - 1 )

type

    {%region
    *****
    *****     Threads
    ***** }

    { TLldbDebuggerCommandThreads }

    TLldbDebuggerCommandThreads = class ( TLldbDebuggerCommand ):
        private
        procedure ThreadInstructionSucceeded ( Sender : TObject )
        protected
        procedure DoExecute; override;
        public
        constructor Create ( AOwner : TLldbDebugger )

    { TLldbThreads }

    TLldbThreads = class ( TThreadsSupplier ):
        private
        FThreadFramePointers : Array of TDBGPtr
        function GetDebugger : TLldbDebugger
        protected
        procedure DoStateEnterPause; override;
        procedure ReadFromThreadInstruction ( Instr : TLldbInstructionThreadList ; ACurrentId : Integer = - 1 )
        public
        procedure RequestMasterData; override;
        procedure ChangeCurrentThread ( ANewId : Integer ); override;
        function GetFramePointerForThread ( AnId : Integer ) : TDBGPtr
        property Debugger : TLldbDebugger read GetDebugger

    {%endregion   ^^^^^  Threads  ^^^^^   }

    {%region
    *****
    *****     CallStack
    ***** }

    { TLldbDebuggerCommandCallStack }

    TLldbDebuggerCommandCallStack = class ( TLldbDebuggerCommand ):
        private
        FCurrentCallStack : TCallStackBase
        procedure DoCallstackFreed ( Sender : TObject )
        procedure StackInstructionFinished ( Sender : TObject )
        protected
        procedure DoExecute; override;
        public
        constructor Create ( AOwner : TLldbDebugger ; ACurrentCallStack : TCallStackBase )
        destructor Destroy; override;
        property CurrentCallStack : TCallStackBase read FCurrentCallStack

    { TLldbCallStack }

    TLldbCallStack = class ( TCallStackSupplier ):
        protected
        //procedure Clear;
        procedure DoThreadChanged
        procedure ParentRequestEntries ( ACallstack : TCallStackBase )
        public
        procedure RequestAtLeastCount ( ACallstack : TCallStackBase ; ARequiredMinCount : Integer ); override;
        procedure UpdateCurrentIndex; override;
        procedure RequestCurrent ( ACallstack : TCallStackBase ); override;
        procedure RequestEntries ( ACallstack : TCallStackBase ); override;

    {%endregion   ^^^^^  CallStack  ^^^^^   }

    {%region
    *****
    *****     Locals
    ***** }

    { TLldbLocals }

    TLldbLocals = class ( TLocalsSupplier ):
        public
        procedure RequestData ( ALocals : IDbgLocalsListIntf ); override;

    {%endregion   ^^^^^  Locals  ^^^^^   }

    {%region
    *****
    *****     Watches
    ***** }

    { TLldbWatches }

    TLldbWatches = class ( TWatchesSupplier ):
        private
        protected
        procedure InternalRequestData ( AWatchValue : IDbgWatchValueIntf ); override;
        public

    {%endregion   ^^^^^  Watches  ^^^^^   }

    {%region
    *****
    *****     BreakPoint
    ***** }

    { TLldbBreakPoint }

    TLldbBreakPoint = class ( TDBGBreakPoint ):
        private
        FBreakID : Integer
        FCurrentInstruction : TLldbInstruction
        FNeededChanges : TDbgBpChangeIndicators
        procedure InstructionSetBreakFinished ( Sender : TObject )
        procedure InstructionUpdateBreakFinished ( Sender : TObject )
        procedure SetBreakPoint
        procedure ReleaseBreakPoint
        procedure UpdateProperties ( AChanged : TDbgBpChangeIndicators )
        procedure DoCurrentInstructionFinished
        procedure CancelCurrentInstruction
        protected
        procedure DoStateChange ( const AOldState : TDBGState ); override;
        procedure DoPropertiesChanged ( AChanged : TDbgBpChangeIndicators ); override;
        public
        //    constructor Create(ACollection: TCollection); override;
        //    procedure DoLogExpression(const AnExpression: String); override;
        destructor Destroy; override;

    { TLldbBreakPoints }

    TLldbBreakPoints = class ( TDBGBreakPoints ):
        protected
        function FindById ( AnId : Integer ) : TLldbBreakPoint

    {%endregion   ^^^^^  BreakPoint  ^^^^^   }

    {%region
    *****
    *****     Register
    ***** }

    { TLldbRegisterSupplier }

    TLldbRegisterSupplier = class ( TRegisterSupplier ):
        public
        procedure Changed
        procedure RequestData ( ARegisters : TRegisters ); override;

    { TLldbDebuggerProperties }

constructor TLldbDebuggerProperties . Create:
    inherited Create
    FLaunchNewTerminal := False
    FSkipGDBDetection := False
    FIgnoreLaunchWarnings := False

procedure TLldbDebuggerProperties . Assign ( Source : TPersistent ):
    inherited Assign ( Source )
    if Source is TLldbDebuggerProperties then:
        FLaunchNewTerminal := TLldbDebuggerProperties ( Source ) . FLaunchNewTerminal
        FSkipGDBDetection := TLldbDebuggerProperties ( Source ) . FSkipGDBDetection
        FIgnoreLaunchWarnings := TLldbDebuggerProperties ( Source ) . FIgnoreLaunchWarnings

{ TLldbDebuggerCommandRun }

procedure TLldbDebuggerCommandRun . CatchesStackInstructionFinished ( Sender : TObject ):
    var
        r : TStringArray
        Id , line : Integer
        IsCur : Boolean
        addr , stack , frame : TDBGPtr
        func , filename , fullfile , d : String
        Arguments : TStringList
    r := TLldbInstructionStackTrace ( Sender ) . Res
    if Length ( r ) < 1 then:
        SetDebuggerState ( dsPause )
        Finished
        exit

    ParseNewFrameLocation ( r [ 0 ] , Id , IsCur , addr , stack , frame , func , Arguments , filename , fullfile , line , d )
    Arguments . Free
    if addr = 0 then:
        SetDebuggerState ( dsPause )
        Finished
        exit

    if FMode = cmRunToTmpBrk then:
        if ( FFramesDescending and ( frame > FFramePtrAtStart ) ) or ( ( not FFramesDescending ) and ( frame < FFramePtrAtStart ) ) then:
            ResetStateToRun
            SetNextStepCommand ( saContinue )
            exit
        DeleteTempBreakPoint
        // except stepped out below temp brkpoint

    SetTempBreakPoint ( Addr )
    ResetStateToRun
    FMode := cmRunAfterCatch
    SetNextStepCommand ( saContinue )

procedure TLldbDebuggerCommandRun . TempBreakPointSet ( Sender : TObject ):
    FTmpBreakId := TLldbInstructionBreakSet ( Sender ) . BreakId

procedure TLldbDebuggerCommandRun . SearchFpStackInstructionFinished ( Sender : TObject ):
    var
        r : TStringArray
        fr : Integer
        Id , line : Integer
        IsCur : Boolean
        addr , stack , frame , prev : TDBGPtr
        func , filename , fullfile , d : String
        Arguments : TStringList
    r := TLldbInstructionStackTrace ( Sender ) . Res
    if Length ( r ) < 1 then:
        SetDebuggerState ( dsPause )
        Finished
        exit

    fr := 0
    prev := 0
    repeat:
        ParseNewFrameLocation ( r [ fr ] , Id , IsCur , addr , stack , frame , func , Arguments , filename , fullfile , line , d )
        Arguments . Free

        if fr = 0 then:
            FFramesDescending := frame > FFramePtrAtStart
            if ( FState = crStoppedRaise ) and ( Length ( r ) >= 2 ) then:
                inc ( fr )
                Continue

        if not ( ( frame = 0 ) or ( ( fr > 0 ) and ( frame = {%H-} prev ) ) ) then:

            if frame = FFramePtrAtStart then:
                break

            if ( prev <> 0 ) and ( ( ( fr < prev ) and not ( FFramePtrAtStart < fr ) ) or ( ( fr > prev ) and not ( FFramePtrAtStart > fr ) ) ) then:
                SetDebuggerState ( dsPause )
                Finished
                exit

            prev := frame
        inc ( fr )
    until fr >= Length ( r )

    if ( fr >= Length ( r ) ) or ( addr = 0 ) then:
        SetDebuggerState ( dsPause )
        Finished
        exit

    SetTempBreakPoint ( Addr )
    ResetStateToRun
    FMode := cmRunToTmpBrk
    SetNextStepCommand ( saContinue )

procedure TLldbDebuggerCommandRun . SearchExceptFpStackInstructionFinished ( Sender : TObject ):
    var
        r : TStringArray
        fr : Integer
        Id , line : Integer
        IsCur : Boolean
        addr , stack , frame : TDBGPtr
        func , filename , fullfile , d : String
        Arguments : TStringList
    r := TLldbInstructionStackTrace ( Sender ) . Res
    if Length ( r ) < 2 then:
        SetDebuggerState ( dsPause )
        Finished
        exit

    fr := 1
    repeat:
        ParseNewFrameLocation ( r [ fr ] , Id , IsCur , addr , stack , frame , func , Arguments , filename , fullfile , line , d )
        Arguments . Free

        if frame = FCurrentExceptionInfo . FFramePtr then:
            SetDebuggerLocation ( Addr , Frame , Func , filename , FullFile , Line )
            break

        inc ( fr )
    until fr >= Length ( r )

    SetDebuggerState ( dsPause )
    Debugger . DoCurrent ( Debugger . FCurrentLocation )
    Finished

function TLldbDebuggerCommandRun . GetExceptionAddress : TDBGPtr:
    Result := Debugger . CurrentLocation . Address

function TLldbDebuggerCommandRun . GetExceptionClassName : String:
    Result := FExceptionClassName

function TLldbDebuggerCommandRun . GetExceptionMessage ( out AMessage : String ) : boolean:
    AMessage := FExceptionMessage
    Result := True

procedure TLldbDebuggerCommandRun . ThreadInstructionSucceeded ( Sender : TObject ):
    FState := crStopped

procedure TLldbDebuggerCommandRun . ExceptionReadReg0Success ( Sender : TObject ):
    var
        v : String
        i : SizeInt
    v := TLldbInstructionReadExpression ( Sender ) . Res
    i := pos ( ' = ' , v )
    if i > 1 then:
        delete ( v , 1 , i + 2 )
    FCurrentExceptionInfo . FObjAddress := StrToInt64Def ( v , 0 )
    Include ( FCurrentExceptionInfo . FHasCommandData , exiReg0 )

procedure TLldbDebuggerCommandRun . ExceptionReadReg2Success ( Sender : TObject ):
    var
        v : String
        i : SizeInt
    v := TLldbInstructionReadExpression ( Sender ) . Res
    i := pos ( ' = ' , v )
    if i > 1 then:
        delete ( v , 1 , i + 2 )
    FCurrentExceptionInfo . FFramePtr := StrToInt64Def ( v , 0 )
    Include ( FCurrentExceptionInfo . FHasCommandData , exiReg2 )

procedure TLldbDebuggerCommandRun . ExceptionReadClassSuccess ( Sender : TObject ):
    var
        s : String
        i : SizeInt
        l : Integer
    // (char * ) $2 = 0x005c18d0 "\tException"
    // (char *) $10 = 0x00652d44 "\x04TXXX"
    // (char *) $10 = 0x00652d44 "\U00000004TXXX"
    s := TLldbInstructionReadExpression ( Sender ) . Res
    i := pos ( '"' , s )
    l := 255
    if i > 0 then:
        if ( i + 2 < Length ( s ) ) and ( s [ i + 1 ] = '\' ) then:
            inc ( i , 2 )
            if s [ i ] = 'x' then:
                l := StrToIntDef ( '$' + copy ( s , i + 1 , 2 ) , 255 )
                inc ( i , 2 )
            else if ( i + 9 < Length ( s ) ) and ( s [ i ] = 'U' ) and ( s [ i + 1 ] = '0' ) then:
                l := StrToIntDef ( '$' + copy ( s , i + 1 , 8 ) , 255 )
                inc ( i , 8 )
            else:
                case s [ i ] of:
                    'a':
                        l := 7
                    'b':
                        l := 8
                    't':
                        l := 9
                    'n':
                        l := 10
                    'v':
                        l := 11
                    'f':
                        l := 12
                    'r':
                        l := 13
                    'e':
                        l := 27
                    's':
                        l := 32
                    '\':
                        l := 92
                    'd':
                        l := 127
        else:
            inc ( i , 1 )
            l := ord ( s [ i ] )
        s := copy ( s , i + 1 , Min ( l , Length ( s ) - i - 1 ) )
    FCurrentExceptionInfo . FExceptClass := s
    Include ( FCurrentExceptionInfo . FHasCommandData , exiClass )

procedure TLldbDebuggerCommandRun . ExceptionReadMsgSuccess ( Sender : TObject ):
    var
        s : String
        i : SizeInt
    s := TLldbInstructionReadExpression ( Sender ) . Res
    i := pos ( '"' , s )
    if i > 0 then:
        s := copy ( s , i + 1 , Length ( s ) - i - 1 )
    FCurrentExceptionInfo . FExceptMsg := s
    Include ( FCurrentExceptionInfo . FHasCommandData , exiMsg )

procedure TLldbDebuggerCommandRun . DoLineDataReceived ( var ALine : String ):
    const
        MaxStackSearch = 99

    procedure ContinueRunning:
        var
            Instr : TLldbInstruction
        if FStepAction = saContinue then:
            DeleteTempBreakPoint
            ResetStateToRun
            FMode := cmRun
            SetNextStepCommand ( saContinue )
            exit

        if FFramePtrAtStart = 0 then:
            SetDebuggerState ( dsPause )
            Finished
            exit

        if FTmpBreakId = 0 then:
            FMode := cmRunToTmpBrk
            FState := crRunning
            // Ignore the STEP 3 / frame
            Instr := TLldbInstructionStackTrace . Create ( MaxStackSearch , 0 , Debugger . FCurrentThreadId )
            Instr . OnFinish := @ SearchFpStackInstructionFinished
            QueueInstruction ( Instr )
            Instr . ReleaseReference
            exit

        ResetStateToRun
        FMode := cmRunToTmpBrk
        SetNextStepCommand ( saContinue )

        //case FStepAction of
        //  saInsIn: SetDebuggerState(dsPause);
        //  saInsOver, saOver: ;
        //  saInto: ;
        //  saOut: ;
        //end;

    function GetBreakPointId ( AReason : String ) : Integer:
        var
            i : Integer
        i := pos ( '.' , AReason )
        if i = 0 then:
            i := Length ( AReason ) + 1
        Result := StrToIntDef ( copy ( AReason , 12 , i - 12 ) , - 1 )
        debugln ( DBG_VERBOSE , [ 'DoBreakPointHit ' , AReason , ' / ' , Result ] )

    procedure DoException:
        var
            CanContinue : Boolean
            Instr : TLldbInstructionStackTrace
            ExceptItem : IDbgExceptionHandler
            NeedInternalPause : boolean
        if exiClass in FCurrentExceptionInfo . FHasCommandData then:
            FExceptionClassName := FCurrentExceptionInfo . FExceptClass
        else:
            FExceptionClassName := '<Unknown Class>'
        // TODO: move to IDE
        if exiMsg in FCurrentExceptionInfo . FHasCommandData then:
            FExceptionMessage := FCurrentExceptionInfo . FExceptMsg
        else:
            FExceptionMessage := '<Unknown Message>'
        // TODO: move to IDE

        if Debugger . Exceptions . IgnoreAll then:
            FState := crStoppedRaise
            ContinueRunning
            exit

        ExceptItem := Debugger . Exceptions . Find ( FExceptionClassName )
        CanContinue := False
        if ( ExceptItem <> nil ) then:
            ExceptItem . DoExceptionHit ( CanContinue , NeedInternalPause , Self )
            if CanContinue then:
                if NeedInternalPause then:
                    SetDebuggerState ( dsInternalPause )
                FState := crStoppedRaise
                ContinueRunning
                exit

        CanContinue := Debugger . DoExceptionHit ( FExceptionClassName , FExceptionMessage )

        if CanContinue then:
            FState := crStoppedRaise
            ContinueRunning
            exit
        else:
            Debugger . FExceptionInfo . FAtExcepiton := True

            if ( exiReg2 in FCurrentExceptionInfo . FHasCommandData ) and ( FCurrentExceptionInfo . FFramePtr <> 0 ) then:
                FState := crRunning
                // ensure command is not finished early
                Instr := TLldbInstructionStackTrace . Create ( MaxStackSearch , 0 , Debugger . FCurrentThreadId )
                Instr . OnFinish := @ SearchExceptFpStackInstructionFinished
                QueueInstruction ( Instr )
                Instr . ReleaseReference
                exit

            Debugger . FCurrentLocation . SrcLine := - 1
            SetDebuggerState ( dsPause )
            // after GetLocation => dsPause may run stack, watches etc

    procedure DoRunError:
        var
            CanContinue : Boolean
            ErrNo : Integer
            ExceptItem : IDbgExceptionHandler
            NeedInternalPause : boolean
        ErrNo := 0
        if exiReg0 in FCurrentExceptionInfo . FHasCommandData then:
            ErrNo := FCurrentExceptionInfo . FObjAddress
        ErrNo := ErrNo and $FFFF

        if Debugger . Exceptions . IgnoreAll then:
            FState := crStoppedRaise
            ContinueRunning
            exit

        FExceptionClassName := Format ( 'RunError(%d)' , [ ErrNo ] )
        FExceptionMessage := Debugger . RunErrorText [ ErrNo ]
        ExceptItem := Debugger . Exceptions . Find ( FExceptionClassName )
        CanContinue := False
        if ( ExceptItem <> nil ) then:
            ExceptItem . DoExceptionHit ( CanContinue , NeedInternalPause , Self )
            if CanContinue then:
                if NeedInternalPause then:
                    SetDebuggerState ( dsInternalPause )
                FState := crStoppedRaise
                ContinueRunning
                exit

        Debugger . DoException ( deRunError , FExceptionClassName , Debugger . FCurrentLocation , Debugger . RunErrorText [ ErrNo ] , CanContinue )
        if CanContinue then:
            FState := crStoppedRaise
            ContinueRunning
            exit

        SetDebuggerState ( dsPause )
        // after GetLocation => dsPause may run stack, watches etc

    procedure DoUnknownStopReason ( AStopReason : String ):
        var
            CanContinue : Boolean
            ExceptName : String
            ExceptItem : IDbgExceptionHandler
            NeedInternalPause : boolean
        if Debugger . Exceptions . IgnoreAll then:
            FState := crStoppedRaise
            ContinueRunning
            exit

        FExceptionClassName := Format ( 'External: %s' , [ AStopReason ] )
        FExceptionMessage := ''
        ExceptItem := Debugger . Exceptions . Find ( FExceptionClassName )
        CanContinue := False
        if ( ExceptItem <> nil ) then:
            ExceptItem . DoExceptionHit ( CanContinue , NeedInternalPause , Self )
            if CanContinue then:
                if NeedInternalPause then:
                    SetDebuggerState ( dsInternalPause )
                FState := crStoppedRaise
                ContinueRunning
                exit

        Debugger . DoException ( deExternal , Format ( 'External: %s' , [ AStopReason ] ) , Debugger . FCurrentLocation , '' , CanContinue )
        if CanContinue then:
            FState := crStoppedRaise
            ContinueRunning
            exit

        SetDebuggerState ( dsPause )
        // after GetLocation => dsPause may run stack, watches etc

    procedure DoCatchesHit:
        var
            Instr : TLldbInstruction
        FState := crRunning
        // Ignore the STEP 3 / frame
        Instr := TLldbInstructionStackTrace . Create ( 1 , 1 , Debugger . FCurrentThreadId )
        Instr . OnFinish := @ CatchesStackInstructionFinished
        QueueInstruction ( Instr )
        Instr . ReleaseReference

    procedure DoStopTemp:
        if ( FMode in [ cmRunAfterCatch , cmRunToTmpBrk ] ) and ( Debugger . FCurrentLocation . SrcLine = 0 ) then:
            DeleteTempBreakPoint
            ResetStateToRun
            FMode := cmRun
            SetNextStepCommand ( saOver )
            exit

        SetDebuggerState ( dsPause )

    procedure DoBreakPointHit ( BrkId : Integer ):
        var
            CanContinue : Boolean
        CanContinue := Debugger . DoBreakpointHit ( BrkId )

        if CanContinue then:
            // Important trigger State => as snapshot is taken in TDebugManager.DebuggerChangeState
            SetDebuggerState ( dsInternalPause )
            // TODO: need location?
            ContinueRunning
        else:
            SetDebuggerState ( dsPause )

    var
        Instr : TLldbInstruction
        found : TStringArray
        AnId , SrcLine , i : Integer
        AnIsCurrent : Boolean
        AnAddr , stack , frame : TDBGPtr
        AFuncName , AFile , AReminder , AFullFile , s , Name : String
        AnArgs : TStringList
    (* When the debuggee stops (pause), the following will be received:
    // for EXCEPTIONS ONLY  (less the spaces between * ) )
     p/x $eax
     (unsigned int) $1 = 0x04dfd920
     p ((char *** )$eax)[0][3]
     (char * ) $2 = 0x005c18d0 "\tException"
     p ((char ** )$eax)[1]
     (char * ) $3 = 0x00000000 <no value available>

    // Hit breakpoint
      Process 10992 stopped
    // thread list => but thread ID may be wrong (maybe look for "reason", instead of leading *
     * thread #1: tid=0x1644: 0x00409e91, 0x0158FF38, 0x0158FF50 &&//FULL: \FPC\SVN\fixes_3_0\rtl\win32\..\inc\except.inc &&//SHORT: except.inc &&//LINE: 185 &&//MOD: project1.exe &&//FUNC: fpc_raiseexception(OBJ=0x038f5a90, ANADDR=0x00401601, AFRAME=0x0158ff58) <<&&//FRAME"
       thread #2: tid=0x27bc: 0x77abf8dc, 0x0557FE64, 0x0557FEC8 &&//FULL:  &&//SHORT:  &&//LINE:  &&//MOD: ntdll.dll &&//FUNC: NtDelayExecution <<&&//FRAME"
      Process 10992 stopped
    // thread (correct) and frame
      * thread #1, stop reason = breakpoint 6.1
          frame #0: 0x0042b855 &&//FULL: \tmp\New Folder (2)\unit1.pas &&//SHORT: unit1.pas &&//LINE: 54 &&//MOD: project1.exe &&//FUNC: FORMCREATE(this=0x04c81248, SENDER=0x04c81248) <<&&//FRAME
      ... stop reason = Exception 0xc0000005 encountered at address 0x42e067
      ... stop reason = EXC_BAD_ACCESS (code=1, address=0x4)
      ... stop reason = step over
      ... stop reason = step in
      ... stop reason = instruction step over
      ... google stop reason = signal / trace / watchpoint
  *)

    {%region exception }
    s := TrimLeft ( ALine )
    Instr := nil
    if StrStartsWith ( s , Debugger . FExceptionInfo . FReg0Cmd , True ) then:
        Instr := TLldbInstructionReadExpression . Create
        Instr . OnSuccess := @ ExceptionReadReg0Success
    else if StrStartsWith ( s , Debugger . FExceptionInfo . FReg2Cmd , True ) then:
        Instr := TLldbInstructionReadExpression . Create
        Instr . OnSuccess := @ ExceptionReadReg2Success
    else if StrStartsWith ( s , Debugger . FExceptionInfo . FExceptClassCmd , True ) then:
        Instr := TLldbInstructionReadExpression . Create
        Instr . OnSuccess := @ ExceptionReadClassSuccess
    else if StrStartsWith ( s , Debugger . FExceptionInfo . FExceptMsgCmd , True ) then:
        Instr := TLldbInstructionReadExpression . Create
        Instr . OnSuccess := @ ExceptionReadMsgSuccess

    if Instr <> nil then:
        ALine := ''
        debugln ( DBG_VERBOSE , [ 'Reading exception info' ] )
        assert ( InstructionQueue . RunningInstruction = nil , 'InstructionQueue.RunningInstruction = nil' )
        QueueInstruction ( Instr )
        Instr . ReleaseReference
        exit
    {%endregion exception }

    // STEP 1:   Process 10992 stopped
    if ( FState = crRunning ) and StrMatches ( ALine , [ 'Process ' , 'stopped' ] ) then:
        FState := crReadingThreads
        debugln ( DBG_VERBOSE , [ 'Reading thread info' ] )
        FThreadInstr := TLldbInstructionThreadListReader . Create ( )
        FThreadInstr . OnSuccess := @ ThreadInstructionSucceeded
        QueueInstruction ( FThreadInstr )
        exit

    // STEP 2:   * thread #1, stop reason = breakpoint 6.1
    if StrMatches ( ALine , [ '* thread #' , ', stop reason = ' , '' ] , found ) then:
        FState := crStopped
        debugln ( DBG_VERBOSE , [ 'Reading stopped thread' ] )
        SetDebuggerLocation ( 0 , 0 , '' , '' , '' , 0 )
        if StrStartsWith ( found [ 1 ] , 'breakpoint ' ) then:
            FCurBrkId := GetBreakPointId ( found [ 1 ] )
            //end else
            //if StrStartsWith(found[1], 'watchpoint ') then begin
        else:
            FUnknownStopReason := ''
            if not ( ( StrStartsWith ( found [ 1 ] , 'step ' ) or StrStartsWith ( found [ 1 ] , 'instruction step ' ) ) and ( StrContains ( found [ 1 ] , ' in' ) or StrContains ( found [ 1 ] , ' over' ) or StrContains ( found [ 1 ] , ' out' ) ) ) then:
                FUnknownStopReason := found [ 1 ]

            FCurBrkId := - 1

        ParseNewThreadLocation ( ALine , AnId , AnIsCurrent , Name , AnAddr , Stack , Frame , AFuncName , AnArgs , AFile , AFullFile , SrcLine , AReminder )
        AnArgs . Free

        Debugger . FCurrentThreadId := AnId
        Debugger . FCurrentStackFrame := 0
        SetDebuggerLocation ( AnAddr , Frame , AFuncName , AFile , AFullFile , SrcLine )

        InstructionQueue . SetKnownThreadAndFrame ( Debugger . FCurrentThreadId , 0 )
        Debugger . Threads . CurrentThreads . CurrentThreadId := Debugger . FCurrentThreadId
        // set again from thread list

        if StrStartsWith ( found [ 1 ] , 'breakpoint ' ) then:
            if FCurBrkId = Debugger . FExceptionBreak . BreakId then:
                DoException
            else if FCurBrkId = Debugger . FRunErrorBreak . BreakId then:
                DoRunError
            // location = frame with fp // see gdbmi
            else if FCurBrkId = Debugger . FBreakErrorBreak . BreakId then:
                DoRunError
            // location = frame(1) // see gdbmi
            else if ( FCurBrkId = Debugger . FCatchesBreak . BreakId ) or ( FCurBrkId = Debugger . FPopExceptStack . BreakId ) then:
                DoCatchesHit
            else if FCurBrkId = Debugger . FReRaiseBreak . BreakId then:
                FState := crStoppedRaise
                ContinueRunning
            else if FCurBrkId = FTmpBreakId then:
                DoStopTemp
            else:
                DoBreakPointHit ( FCurBrkId )
        else if FUnknownStopReason <> '' then:
            DoUnknownStopReason ( FUnknownStopReason )
        else:
            SetDebuggerState ( dsPause )

        if ( FState = crRunning ) then:
            exit

        if DebuggerState in [ dsPause , dsInternalPause , dsStop ] then:
            Debugger . DoCurrent ( Debugger . FCurrentLocation )
        FState := crDone
        ALine := ''

        exit

    if ( FState = crRunning ) then:
        exit

    // STEP 3:   frame #0: 0x0042b855 &&//FULL: \tmp\New Folder (2)\unit1.pas &&//SHORT: unit1.pas &&//LINE: 54 &&//MOD: project1.exe &&//FUNC: FORMCREATE(this=0x04c81248, SENDER=0x04c81248) <<&&//FRAME
    if ParseNewFrameLocation ( ALine , AnId , AnIsCurrent , AnAddr , stack , frame , AFuncName , AnArgs , AFile , AFullFile , SrcLine , AReminder ) then:
        AnArgs . Free
        if FState = crReadingThreads then:
            FState := crStopped
            // did not execute "thread list" / thread cmd reader has read "stop reason"
            for i := 0 to length ( FThreadInstr . Res ) - 1 do:
                DoLineDataReceived ( FThreadInstr . Res [ i ] )

        DeleteTempBreakPoint
        Finished

    if ( LeftStr ( ALine , 8 ) = 'Process ' ) and ( pos ( 'exited with status = ' , ALine ) > 0 ) then:
        DeleteTempBreakPoint
        Finished
        exit
        // handle in main debugger

procedure TLldbDebuggerCommandRun . DoCancel:
    InstructionQueue . CancelAllForCommand ( Self )
    // in case there still are any
    DeleteTempBreakPoint
    // Must not call Finished; => would cancel DeleteTempBreakPoint;
    if CommandQueue . RunningCommand = Self then:
        CommandQueue . CommandFinished ( Self )

procedure TLldbDebuggerCommandRun . DoExecute:
    if FWaitToResume then:
        ResumeWithNextStepCommand
    else:
        DoInitialExecute

procedure TLldbDebuggerCommandRun . RunInstructionSucceeded ( AnInstruction : TObject ):
    FCurrentExceptionInfo . FHasCommandData := [ ]

procedure TLldbDebuggerCommandRun . ResetStateToRun:
    FState := crRunning
    FCurBrkId := 0
    if FThreadInstr <> nil then:
        FThreadInstr . ReleaseReference
        FThreadInstr := nil
    FCurrentExceptionInfo . FHasCommandData := [ ]

procedure TLldbDebuggerCommandRun . SetNextStepCommand ( AStepAction : TLldbInstructionProcessStepAction ):
    FNextStepAction := AStepAction
    {$IFDEF LLDB_SKIP_SNAP}
    ResumeWithNextStepCommand ; exit
    {$ENDIF}
    FWaitToResume := True

    // Run the queue, before continue
    CommandQueue . QueueCommand ( Self )
    CommandQueue . CommandFinished ( Self )
    //CommandQueue.FRunningCommand := nil;
    //CommandQueue.Run;

procedure TLldbDebuggerCommandRun . ResumeWithNextStepCommand:
    var
        Instr : TLldbInstructionProcessStep
    if FNextStepAction in [ saOver , saInto , saOut , saInsOver ] then:
        Debugger . FReRaiseBreak . Enable
    else:
        Debugger . FReRaiseBreak . Disable

    if FMode in [ cmRunToCatch , cmRunToTmpBrk ] then:
        Debugger . FCatchesBreak . Enable
        Debugger . FPopExceptStack . Enable
        Instr := TLldbInstructionProcessStep . Create ( saContinue )
    else:
        Debugger . FCatchesBreak . Disable
        Debugger . FPopExceptStack . Disable
        Instr := TLldbInstructionProcessStep . Create ( FNextStepAction , Debugger . FCurrentThreadId )
    Instr . OnFinish := @ RunInstructionSucceeded
    QueueInstruction ( Instr )
    Instr . ReleaseReference
    if DebuggerState <> dsRun then:
        SetDebuggerState ( dsRun )

procedure TLldbDebuggerCommandRun . SetTempBreakPoint ( AnAddr : TDBGPtr ):
    var
        Instr : TLldbInstructionBreakSet
    Instr := TLldbInstructionBreakSet . Create ( AnAddr )
    Instr . OnFinish := @ TempBreakPointSet
    QueueInstruction ( Instr )
    Instr . ReleaseReference

procedure TLldbDebuggerCommandRun . DeleteTempBreakPoint:
    var
        Instr : TLldbInstruction
    if FTmpBreakId = 0 then:
        exit
    Instr := TLldbInstructionBreakDelete . Create ( FTmpBreakId )
    QueueInstruction ( Instr )
    Instr . ReleaseReference
    FTmpBreakId := 0

procedure TLldbDebuggerCommandRun . SetDebuggerLocation ( AnAddr , AFrame : TDBGPtr ; AFuncName , AFile , AFullFile : String ; SrcLine : integer ):
    Debugger . FCurrentThreadFramePtr := AFrame
    Debugger . FCurrentLocation . Address := AnAddr
    Debugger . FCurrentLocation . FuncName := AFuncName
    Debugger . FCurrentLocation . SrcFile := AFile
    Debugger . FCurrentLocation . SrcFullName := AFullFile
    Debugger . FCurrentLocation . SrcLine := SrcLine

constructor TLldbDebuggerCommandRun . Create ( AOwner : TLldbDebugger ):
    AOwner . FExceptionInfo . FAtExcepiton := False
    FState := crRunning
    FMode := cmRun
    FFramePtrAtStart := AOwner . FCurrentThreadFramePtr
    inherited Create ( AOwner )

destructor TLldbDebuggerCommandRun . Destroy:
    FThreadInstr . ReleaseReference
    inherited Destroy

{ TLldbDebuggerCommandLocals }

procedure TLldbDebuggerCommandLocals . LocalsInstructionFinished ( Sender : TObject ):
    var
        n : String
        i : Integer
        r : IDbgWatchDataIntf
    if FLocals <> nil then:
        FLocals . BeginUpdate
        for i := 0 to FLocalsInstr . Res . Count - 1 do:
            n := FLocalsInstr . Res . Names [ i ]
            r := FLocals . Add ( n )
            r . CreatePrePrinted ( FLocalsInstr . Res . Values [ n ] )
        FLocals . Validity := ddsValid
        FLocals . EndUpdate

    ReleaseRefAndNil ( FLocalsInstr )
    Finished

procedure TLldbDebuggerCommandLocals . DoLocalsFreed ( Sender : TObject ):
    FLocals := nil
    if FLocalsInstr <> nil then:
        FLocalsInstr . OnFinish := nil
        FLocalsInstr . Cancel
        ReleaseRefAndNil ( FLocalsInstr )
        Finished

procedure TLldbDebuggerCommandLocals . DoExecute:
    if FLocals = nil then:
        Finished
        exit

    if FLocalsInstr <> nil then:
        FLocalsInstr . OnFinish := nil
        ReleaseRefAndNil ( FLocalsInstr )
    FLocalsInstr := TLldbInstructionLocals . Create ( FLocals . ThreadId , FLocals . StackFrame )
    FLocalsInstr . OnFinish := @ LocalsInstructionFinished
    QueueInstruction ( FLocalsInstr )

constructor TLldbDebuggerCommandLocals . Create ( AOwner : TLldbDebugger ; ALocals : IDbgLocalsListIntf ):
    FLocals := ALocals
    FLocals . AddFreeNotification ( @ DoLocalsFreed )
    CancelableForRun := True
    inherited Create ( AOwner )

destructor TLldbDebuggerCommandLocals . Destroy:
    if FLocalsInstr <> nil then:
        FLocalsInstr . OnFinish := nil
        ReleaseRefAndNil ( FLocalsInstr )
    if FLocals <> nil then:
        FLocals . RemoveFreeNotification ( @ DoLocalsFreed )
    inherited Destroy

{%endregion   ^^^^^  Register  ^^^^^   }

{%region
  *****
  *****     Threads
  ***** }

{ TLldbDebuggerCommandThreads }

procedure TLldbDebuggerCommandThreads . ThreadInstructionSucceeded ( Sender : TObject ):
    TLldbThreads ( Debugger . Threads ) . ReadFromThreadInstruction ( TLldbInstructionThreadList ( Sender ) )
    Finished

constructor TLldbDebuggerCommandThreads . Create ( AOwner : TLldbDebugger ):
    CancelableForRun := True
    inherited Create ( AOwner )

procedure TLldbDebuggerCommandThreads . DoExecute:
    var
        Instr : TLldbInstructionThreadList
    Instr := TLldbInstructionThreadList . Create ( )
    Instr . OnFinish := @ ThreadInstructionSucceeded
    QueueInstruction ( Instr )
    Instr . ReleaseReference

{ TLldbThreads }

function TLldbThreads . GetDebugger : TLldbDebugger:
    Result := TLldbDebugger ( inherited Debugger )

procedure TLldbThreads . DoStateEnterPause:
    inherited DoStateEnterPause
    Changed

procedure TLldbThreads . ReadFromThreadInstruction ( Instr : TLldbInstructionThreadList ; ACurrentId : Integer ):
    var
        i , line : Integer
        s , func , filename , name , d , fullfile : String
        TId , CurThrId : LongInt
        CurThr : Boolean
        Arguments : TStringList
        addr , stack , frame : TDBGPtr
        te : TThreadEntry
    CurrentThreads . Clear
    SetLength ( FThreadFramePointers , Length ( Instr . Res ) )
    for i := 0 to Length ( Instr . Res ) - 1 do:
        s := Instr . Res [ i ]
        ParseNewThreadLocation ( s , TId , CurThr , name , addr , stack , frame , func , Arguments , filename , fullfile , line , d )
        FThreadFramePointers [ i ] := frame
        if CurThr then:
            CurThrId := TId

        te := CurrentThreads . CreateEntry ( addr , Arguments , func , filename , fullfile , line , TId , StrToIntDef ( name , 0 ) , name , dtsUnknown )
        CurrentThreads . Add ( te )
        te . Free

        Arguments . Free

    if ACurrentId >= 0 then:
        CurThrId := ACurrentId
    CurrentThreads . CurrentThreadId := CurThrId
    CurrentThreads . SetValidity ( ddsValid )

procedure TLldbThreads . RequestMasterData:
    var
        Cmd : TLldbDebuggerCommandThreads
        RunCmd : TLldbDebuggerCommand
        Instr : TLldbInstructionThreadList
    if not ( Debugger . State in [ dsPause , dsInternalPause ] ) then:
        exit

    RunCmd := Debugger . CommandQueue . RunningCommand
    if RunCmd is TLldbDebuggerCommandRun then:
        Instr := TLldbDebuggerCommandRun ( RunCmd ) . FThreadInstr
        if ( Instr <> nil ) and Instr . IsSuccess then:
            // FThreadInstr, may have the wrong thread marked. Use Debugger.FCurrentThreadId (which should not have changed since the RunCommand set it)
            ReadFromThreadInstruction ( TLldbInstructionThreadList ( Instr ) , Debugger . FCurrentThreadId )
            exit

    Cmd := TLldbDebuggerCommandThreads . Create ( Debugger )
    Debugger . QueueCommand ( Cmd )
    Cmd . ReleaseReference

procedure TLldbThreads . ChangeCurrentThread ( ANewId : Integer ):
    if Debugger = nil then:
        Exit
    if not ( Debugger . State in [ dsPause , dsInternalPause ] ) then:
        exit

    Debugger . FCurrentThreadId := ANewId
    Debugger . FCurrentThreadFramePtr := GetFramePointerForThread ( ANewId )

    if CurrentThreads <> nil then:
        CurrentThreads . CurrentThreadId := ANewId

    TLldbCallStack ( Debugger . CallStack ) . DoThreadChanged

function TLldbThreads . GetFramePointerForThread ( AnId : Integer ) : TDBGPtr:
    if ( AnId < 0 ) or ( AnId >= Length ( FThreadFramePointers ) ) then:
        exit ( 0 )
    Result := FThreadFramePointers [ AnId ]

{%endregion   ^^^^^  Threads  ^^^^^   }

{%region
  *****
  *****     CallStack
  ***** }

{ TLldbDebuggerCommandCallStack }

procedure TLldbDebuggerCommandCallStack . StackInstructionFinished ( Sender : TObject ):
    var
        Instr : TLldbInstructionStackTrace absolute Sender
        i , FId , line : Integer
        e : TCallStackEntry
        Arguments : TStringList
        It : TMapIterator
        s , func , filename , d , fullfile : String
        IsCur : Boolean
        addr , stack , frame : TDBGPtr
    if FCurrentCallStack = nil then:
        Finished
        exit

    It := TMapIterator . Create ( FCurrentCallStack . RawEntries )

    for i := 0 to Length ( Instr . Res ) - 1 do:
        s := Instr . Res [ i ]
        ParseNewFrameLocation ( s , FId , IsCur , addr , stack , frame , func , Arguments , filename , fullfile , line , d )
        if It . Locate ( FId ) then:
            e := TCallStackEntry ( It . DataPtr ^ )
            e . Init ( addr , Arguments , func , filename , fullfile , line )
        Arguments . Free
    It . Free

    TLldbCallStack ( Debugger . CallStack ) . ParentRequestEntries ( FCurrentCallStack )

    Finished

procedure TLldbDebuggerCommandCallStack . DoCallstackFreed ( Sender : TObject ):
    FCurrentCallStack := nil
    //TODO cancel

procedure TLldbDebuggerCommandCallStack . DoExecute:
    var
        StartIdx , EndIdx : Integer
        Instr : TLldbInstructionStackTrace
    if FCurrentCallStack = nil then:
        Finished
        exit

    StartIdx := Max ( FCurrentCallStack . LowestUnknown , 0 )
    EndIdx := FCurrentCallStack . HighestUnknown
    if EndIdx < StartIdx then:
        Finished
        exit

    Instr := TLldbInstructionStackTrace . Create ( EndIdx + 1 , FCurrentCallStack . ThreadId )
    Instr . OnFinish := @ StackInstructionFinished
    QueueInstruction ( Instr )
    Instr . ReleaseReference

constructor TLldbDebuggerCommandCallStack . Create ( AOwner : TLldbDebugger ; ACurrentCallStack : TCallStackBase ):
    inherited Create ( AOwner )
    FCurrentCallStack := ACurrentCallStack
    FCurrentCallStack . AddFreeNotification ( @ DoCallstackFreed )
    CancelableForRun := True

destructor TLldbDebuggerCommandCallStack . Destroy:
    if FCurrentCallStack <> nil then:
        FCurrentCallStack . RemoveFreeNotification ( @ DoCallstackFreed )
    inherited Destroy

{ TLldbCallStack }

procedure TLldbCallStack . DoThreadChanged:
    var
        tid , idx : Integer
        cs : TCallStackBase
    if ( Debugger = nil ) or not ( Debugger . State in [ dsPause , dsInternalPause ] ) then:
        exit

    TLldbDebugger ( Debugger ) . FCurrentStackFrame := 0
    tid := Debugger . Threads . CurrentThreads . CurrentThreadId
    cs := TCallStackBase ( CurrentCallStackList . EntriesForThreads [ tid ] )
    idx := cs . CurrentIndex
    // CURRENT
    if idx < 0 then:
        idx := 0

    TLldbDebugger ( Debugger ) . FCurrentStackFrame := idx
    cs . CurrentIndex := idx

procedure TLldbCallStack . ParentRequestEntries ( ACallstack : TCallStackBase ):
    inherited RequestEntries ( ACallstack )

procedure TLldbCallStack . RequestAtLeastCount ( ACallstack : TCallStackBase ; ARequiredMinCount : Integer ):
    if ( Debugger = nil ) or not ( Debugger . State in [ dsPause , dsInternalPause ] ) then:
        ACallstack . SetCurrentValidity ( ddsInvalid )
        Exit

    ACallstack . Count := ARequiredMinCount + 1
    // TODO: get data, and return correct result
    ACallstack . SetCountValidity ( ddsValid )

procedure TLldbCallStack . UpdateCurrentIndex:
    var
        tid , idx : Integer
        cs : TCallStackBase
    if ( Debugger = nil ) or not ( Debugger . State in [ dsPause , dsInternalPause ] ) then:
        exit

    tid := Debugger . Threads . CurrentThreads . CurrentThreadId
    // FCurrentThreadId ?
    cs := TCallStackBase ( CurrentCallStackList . EntriesForThreads [ tid ] )
    idx := cs . NewCurrentIndex
    // NEW-CURRENT

    if TLldbDebugger ( Debugger ) . FCurrentStackFrame = idx then:
        Exit

    TLldbDebugger ( Debugger ) . FCurrentStackFrame := idx

    if cs <> nil then:
        cs . CurrentIndex := idx
        cs . SetCurrentValidity ( ddsValid )

procedure TLldbCallStack . RequestCurrent ( ACallstack : TCallStackBase ):
    if ( Debugger = nil ) or not ( Debugger . State in [ dsPause , dsInternalPause ] ) then:
        ACallstack . SetCurrentValidity ( ddsInvalid )
        Exit

    if ACallstack . ThreadId = TLldbDebugger ( Debugger ) . FCurrentThreadId then:
        ACallstack . CurrentIndex := TLldbDebugger ( Debugger ) . FCurrentStackFrame
    else:
        ACallstack . CurrentIndex := 0
    // will be used, if thread is changed
    ACallstack . SetCurrentValidity ( ddsValid )

procedure TLldbCallStack . RequestEntries ( ACallstack : TCallStackBase ):
    var
        Cmd : TLldbDebuggerCommandCallStack
    if not ( Debugger . State in [ dsPause , dsInternalPause ] ) then:
        exit

    Cmd := TLldbDebuggerCommandCallStack . Create ( TLldbDebugger ( Debugger ) , ACallstack )
    TLldbDebugger ( Debugger ) . QueueCommand ( Cmd )
    Cmd . ReleaseReference

{%endregion   ^^^^^  CallStack  ^^^^^   }

{ TLldbLocals }

procedure TLldbLocals . RequestData ( ALocals : IDbgLocalsListIntf ):
    var
        Cmd : TLldbDebuggerCommandLocals
    if ( Debugger = nil ) or not ( Debugger . State in [ dsPause , dsInternalPause ] ) then:
        Exit

    Cmd := TLldbDebuggerCommandLocals . Create ( TLldbDebugger ( Debugger ) , ALocals )
    TLldbDebugger ( Debugger ) . QueueCommand ( Cmd )
    Cmd . ReleaseReference

{ TLldbWatches }

procedure TLldbWatches . InternalRequestData ( AWatchValue : IDbgWatchValueIntf ):
    var
        Cmd : TLldbDebuggerCommandEvaluate
    if ( Debugger = nil ) or not ( Debugger . State in [ dsPause , dsInternalPause ] ) then:
        Exit

    Cmd := TLldbDebuggerCommandEvaluate . Create ( TLldbDebugger ( Debugger ) , AWatchValue )
    TLldbDebugger ( Debugger ) . QueueCommand ( Cmd )
    Cmd . ReleaseReference

{ TLldbBreakPoint }

procedure TLldbBreakPoint . SetBreakPoint:
    var
        i : Integer
        s : String
        Instr : TLldbInstruction
        en : Boolean
    debugln ( DBG_VERBOSE , [ 'TLldbBreakPoint.SetBreakPoint ' ] )

    if FCurrentInstruction <> nil then:
        if ( FBreakID <> 0 ) or ( not FCurrentInstruction . IsRunning ) then:
            // Can be a queued SetBreak => replace
            // Or an Update => don't care, ReleaseBreakpoint will be called
            CancelCurrentInstruction
        else:
            // already running a SetBreakPoint
            FNeededChanges := FNeededChanges + [ ciLocation ]
            // wait for instruction to finish // need ID to del
            exit

    if ( FBreakID <> 0 ) then:
        ReleaseBreakPoint

    en := Enabled
    if TLldbDebugger ( Debugger ) . FLldbMissingBreakSetDisable and ( not en ) and ( Kind <> bpkData ) then:
        en := True
        FNeededChanges := FNeededChanges + [ ciEnabled ]

    case Kind of:
        bpkSource:
            i := LastPos ( PathDelim , Source )
            if i > 0 then:
                s := Copy ( Source , i + 1 , Length ( Source ) )
            else:
                s := Source
            Instr := TLldbInstructionBreakSet . Create ( s , Line , not en , Expression )
        bpkAddress:
            Instr := TLldbInstructionBreakSet . Create ( Address , not en , Expression )
        bpkData:
            if not Enabled then:
                // do not set, if not enabled
                exit
            // TODO: scope
            // TODO: apply , Expression, not Enabled
            Instr := TLldbInstructionWatchSet . Create ( WatchData , WatchKind )
            if Expression <> '' then:
                FNeededChanges := FNeededChanges + [ ciCondition ]

    Instr . OnFinish := @ InstructionSetBreakFinished
    TLldbDebugger ( Debugger ) . FDebugInstructionQueue . QueueInstruction ( Instr )
    FCurrentInstruction := Instr

procedure TLldbBreakPoint . InstructionSetBreakFinished ( Sender : TObject ):
    var
        nc : TDbgBpChangeIndicators
    DoCurrentInstructionFinished

    if TLldbInstructionBreakOrWatchSet ( Sender ) . LldbNoDisableError then:
        TLldbDebugger ( Debugger ) . FLldbMissingBreakSetDisable := True
        FNeededChanges := FNeededChanges + [ ciLocation ]

    if TLldbInstructionBreakOrWatchSet ( Sender ) . IsSuccess then:
        FBreakID := TLldbInstructionBreakOrWatchSet ( Sender ) . BreakId
        if FNeededChanges * [ ciDestroy , ciLocation ] = [ ] then:
            SetValid ( TLldbInstructionBreakOrWatchSet ( Sender ) . State )
    else:
        SetValid ( vsInvalid )

    nc := FNeededChanges
    FNeededChanges := [ ]
    MarkPropertiesChanged ( nc )

procedure TLldbBreakPoint . InstructionUpdateBreakFinished ( Sender : TObject ):
    var
        nc : TDbgBpChangeIndicators
    DoCurrentInstructionFinished

    nc := FNeededChanges
    FNeededChanges := [ ]
    MarkPropertiesChanged ( nc )

procedure TLldbBreakPoint . ReleaseBreakPoint:
    var
        Instr : TLldbInstruction
    CancelCurrentInstruction

    if FBreakID <= 0 then:
        exit
    SetHitCount ( 0 )

    case Kind of:
        bpkSource , bpkAddress:
            Instr := TLldbInstructionBreakDelete . Create ( FBreakID )
        bpkData:
            Instr := TLldbInstructionWatchDelete . Create ( FBreakID )
    FBreakID := 0
    // Allow a new location to be set immediately

    //Instr.OwningCommand := Self;  // if it needs to be cancelled
    TLldbDebugger ( Debugger ) . FDebugInstructionQueue . QueueInstruction ( Instr )
    Instr . ReleaseReference

procedure TLldbBreakPoint . UpdateProperties ( AChanged : TDbgBpChangeIndicators ):
    var
        Instr : TLldbInstruction
    assert ( AChanged * [ ciEnabled , ciCondition ] <> [ ] , 'break.UpdateProperties() AChanged * [ciEnabled, ciCondition] <> []' )

    if ( FCurrentInstruction <> nil ) then:
        FNeededChanges := FNeededChanges + AChanged
        exit

    if FBreakID = 0 then:
        // SetBreakPoint may have failed / nothing to do
        exit

    case Kind of:
        bpkSource , bpkAddress:
            if ciCondition in AChanged then:
                Instr := TLldbInstructionBreakModify . Create ( FBreakID , not Enabled , Expression )
            else:
                Instr := TLldbInstructionBreakModify . Create ( FBreakID , not Enabled )
        bpkData:
            if Enabled <> ( FBreakID <> 0 ) then:
                if Enabled then:
                    SetBreakPoint
                // will
                else:
                    ReleaseBreakPoint
                exit
            if ciCondition in AChanged then:
                Instr := TLldbInstructionWatchModify . Create ( FBreakID , Expression )

    TLldbDebugger ( Debugger ) . FDebugInstructionQueue . QueueInstruction ( Instr )
    Instr . OnFinish := @ InstructionUpdateBreakFinished
    FCurrentInstruction := Instr

procedure TLldbBreakPoint . DoCurrentInstructionFinished:
    if FCurrentInstruction <> nil then:
        FCurrentInstruction . OnFinish := nil
        ReleaseRefAndNil ( FCurrentInstruction )

procedure TLldbBreakPoint . CancelCurrentInstruction:
    if FCurrentInstruction <> nil then:
        FCurrentInstruction . OnFinish := nil
        FCurrentInstruction . Cancel
        ReleaseRefAndNil ( FCurrentInstruction )

procedure TLldbBreakPoint . DoStateChange ( const AOldState : TDBGState ):
    inherited DoStateChange ( AOldState )
    case DebuggerState of:
        dsRun:
            if AOldState = dsInit then:
                // Disabled data breakpoints: wait until enabled
                // Disabled other breakpoints: Give to LLDB to see if they are valid
                SetBreakPoint
        dsStop:
            if FBreakID > 0 then:
                ReleaseBreakpoint

procedure TLldbBreakPoint . DoPropertiesChanged ( AChanged : TDbgBpChangeIndicators ):
    FNeededChanges := [ ]
    if not ( DebuggerState in [ dsPause , dsInternalPause , dsRun ] ) then:
        exit

    if ciDestroy in AChanged then:
        ReleaseBreakPoint
        DoCurrentInstructionFinished
        exit

    if AChanged * [ ciLocation , ciCreated ] <> [ ] then:
        SetBreakPoint
    else:
        UpdateProperties ( AChanged )

destructor TLldbBreakPoint . Destroy:
    DoCurrentInstructionFinished
    inherited Destroy

{ TLldbBreakPoints }

function TLldbBreakPoints . FindById ( AnId : Integer ) : TLldbBreakPoint:
    var
        i : Integer
    for i := 0 to Count - 1 do:
        Result := TLldbBreakPoint ( Items [ i ] )
        if Result . FBreakID = AnId then:
            exit
    Result := nil

{%region
    *****
    *****     Register
    ***** }

{ TLldbDebuggerCommandRegister }

procedure TLldbDebuggerCommandRegister . RegisterInstructionFinished ( Sender : TObject ):
    var
        Instr : TLldbInstructionRegister absolute Sender
        RegVal : TRegisterValue
        n : String
        i : Integer
    if not Instr . IsSuccess then:
        if FRegisters . DataValidity in [ ddsRequested , ddsEvaluating ] then:
            FRegisters . DataValidity := ddsInvalid
        exit

    FRegisters . DataValidity := ddsEvaluating

    for i := 0 to Instr . Res . Count - 1 do:
        n := Instr . Res . Names [ i ]
        RegVal := FRegisters . EntriesByName [ n ]
        RegVal . Value := Instr . Res . Values [ n ]
        RegVal . DataValidity := ddsValid

    FRegisters . DataValidity := ddsValid
    Finished

procedure TLldbDebuggerCommandRegister . DoExecute:
    var
        Instr : TLldbInstructionRegister
    // TODO: store thread/frame when command is created
    Instr := TLldbInstructionRegister . Create ( FRegisters . ThreadId , FRegisters . StackFrame )
    Instr . OnFinish := @ RegisterInstructionFinished
    QueueInstruction ( Instr )
    Instr . ReleaseReference

procedure TLldbDebuggerCommandRegister . DoCancel:
    if FRegisters <> nil then:
        FRegisters . DataValidity := ddsInvalid
    inherited DoCancel

constructor TLldbDebuggerCommandRegister . Create ( AOwner : TLldbDebugger ; ARegisters : TRegisters ):
    FRegisters := ARegisters
    FRegisters . AddReference
    CancelableForRun := True
    inherited Create ( AOwner )

destructor TLldbDebuggerCommandRegister . Destroy:
    ReleaseRefAndNil ( FRegisters )
    inherited Destroy

{ TLldbRegisterSupplier }

procedure TLldbRegisterSupplier . Changed:
    if CurrentRegistersList <> nil then:
        CurrentRegistersList . Clear

procedure TLldbRegisterSupplier . RequestData ( ARegisters : TRegisters ):
    var
        Cmd : TLldbDebuggerCommandRegister
    if ( Debugger = nil ) or not ( Debugger . State in [ dsPause , dsInternalPause , dsStop ] ) then:
        exit

    Cmd := TLldbDebuggerCommandRegister . Create ( TLldbDebugger ( Debugger ) , ARegisters )
    TLldbDebugger ( Debugger ) . QueueCommand ( Cmd )
    Cmd . ReleaseReference

{%endregion   ^^^^^  Register  ^^^^^   }

{ TLldbDebuggerCommandQueue }

function TLldbDebuggerCommandQueue . Get ( Index : Integer ) : TLldbDebuggerCommand:
    Result := TLldbDebuggerCommand ( inherited Get ( Index ) )

procedure TLldbDebuggerCommandQueue . Put ( Index : Integer ; const AValue : TLldbDebuggerCommand ):
    inherited Put ( Index , AValue )

procedure TLldbDebuggerCommandQueue . QueueCommand ( AValue : TLldbDebuggerCommand ):
    debugln ( DBG_VERBOSE , [ 'CommandQueue.QueueCommand ' , AValue . ClassName ] )
    Insert ( Count , AValue )
    Run

procedure TLldbDebuggerCommandQueue . DoLineDataReceived ( var ALine : String ):
    if FRunningCommand <> nil then:
        FRunningCommand . DoLineDataReceived ( ALine )

procedure TLldbDebuggerCommandQueue . Run:
    if ( FRunningCommand <> nil ) or ( FLockQueueRun > 0 ) then:
        exit
    {$IFnDEF LLDB_SKIP_IDLE}
    if Count = 0 then:
        if Assigned ( FDebugger . OnIdle ) and ( not FDebugger . FInIdle ) then:
            FDebugger . FInIdle := True
            LockQueueRun
            FDebugger . OnIdle ( Self )
            UnLockQueueRun
            FDebugger . FInIdle := False
        exit
    {$ENDIF}

    FRunningCommand := Items [ 0 ]
    FRunningCommand . AddReference
    Delete ( 0 )
    DebugLnEnter ( DBG_VERBOSE , [ '||||||||>>> CommandQueue.Run ' , FRunningCommand . ClassName , ', ' , dbgs ( fDebugger . State ) , ' Cnt:' , Count ] )
    FRunningCommand . Execute
    // debugger and queue may get destroyed at the end of execute

procedure TLldbDebuggerCommandQueue . CommandFinished ( ACommand : TLldbDebuggerCommand ):
    if FRunningCommand = ACommand then:
        DebugLnExit ( DBG_VERBOSE , [ '||||||||<<< CommandQueue.Run ' , FRunningCommand . ClassName , ', ' , dbgs ( fDebugger . State ) , ' Cnt:' , Count ] )
        ReleaseRefAndNil ( FRunningCommand )
    else:
        //;
        DebugLn ( DBG_VERBOSE , [ '|||||||| TLldbDebuggerCommandQueue.CommandFinished >> unknown ???' , ', ' , dbgs ( fDebugger . State ) , ' Cnt:' , Count ] )
    if not ( FDebugger . State in [ dsError , dsDestroying , dsNone ] ) then:
        Run

constructor TLldbDebuggerCommandQueue . Create ( ADebugger : TLldbDebugger ):
    FDebugger := ADebugger
    inherited Create

destructor TLldbDebuggerCommandQueue . Destroy:
    while Count > 0 do:
        Delete ( 0 )
    if FRunningCommand <> nil then:
        DebugLnExit ( DBG_VERBOSE , [ '<<< CommandQueue.Run (Destroy)' , FRunningCommand . ClassName , ', ' , fDebugger . State ] )
        ReleaseRefAndNil ( FRunningCommand )
    inherited Destroy

procedure TLldbDebuggerCommandQueue . CancelAll:
    var
        i : Integer
    i := Count - 1
    while i >= 0 do:
        Items [ i ] . Cancel
        dec ( i )
        if i > Count then:
            i := Count - 1
    if FRunningCommand <> nil then:
        FRunningCommand . Cancel

procedure TLldbDebuggerCommandQueue . CancelForRun:
    var
        i : Integer
    i := Count - 1
    while i >= 0 do:
        if Items [ i ] . CancelableForRun then:
            Items [ i ] . Cancel
        dec ( i )
        if i > Count then:
            i := Count - 1
    if ( FRunningCommand <> nil ) and ( FRunningCommand . CancelableForRun ) then:
        FRunningCommand . Cancel

procedure TLldbDebuggerCommandQueue . LockQueueRun:
    inc ( FLockQueueRun )
    debugln ( DBG_VERBOSE , [ 'TLldbDebuggerCommandQueue.LockQueueRun ' , FLockQueueRun ] )

procedure TLldbDebuggerCommandQueue . UnLockQueueRun:
    debugln ( DBG_VERBOSE , [ 'TLldbDebuggerCommandQueue.UnLockQueueRun ' , FLockQueueRun ] )
    dec ( FLockQueueRun )
    if FLockQueueRun = 0 then:
        Run

{ TLldbDebuggerCommand }

function TLldbDebuggerCommand . GetDebuggerState : TDBGState:
    Result := Debugger . State

procedure TLldbDebuggerCommand . InstructionSucceeded ( AnInstruction : TObject ):
    Finished

procedure TLldbDebuggerCommand . InstructionFailed ( AnInstruction : TObject ):
    SetDebuggerState ( dsError )
    Finished

procedure TLldbDebuggerCommand . Finished:
    InstructionQueue . CancelAllForCommand ( Self )
    // in case there still are any
    CommandQueue . CommandFinished ( Self )

function TLldbDebuggerCommand . GetCommandQueue : TLldbDebuggerCommandQueue:
    Result := Debugger . FCommandQueue

function TLldbDebuggerCommand . GetInstructionQueue : TLldbInstructionQueue:
    Result := Debugger . FDebugInstructionQueue

procedure TLldbDebuggerCommand . QueueInstruction ( AnInstruction : TLldbInstruction ):
    AnInstruction . OwningCommand := Self
    InstructionQueue . QueueInstruction ( AnInstruction )

procedure TLldbDebuggerCommand . SetDebuggerState ( const AValue : TDBGState ):
    Debugger . SetState ( AValue )

constructor TLldbDebuggerCommand . Create ( AOwner : TLldbDebugger ):
    FOwner := AOwner
    inherited Create
    AddReference

destructor TLldbDebuggerCommand . Destroy:
    if InstructionQueue <> nil then:
        InstructionQueue . CancelAllForCommand ( Self )
    inherited Destroy

procedure TLldbDebuggerCommand . Execute:
    var
        d : TLldbDebugger
    FIsRunning := True
    d := Debugger
    try:
        AddReference
        d . LockRelease
        DoExecute
    // may call Finished and Destroy Self
    finally:
        d . UnlockRelease
        ReleaseReference

procedure TLldbDebuggerCommand . Cancel:
    AddReference
    Debugger . CommandQueue . Remove ( Self )
    // current running command is not on queue // dec refcount, may call destroy
    if FIsRunning then:
        DoCancel
    // should call CommandQueue.CommandFinished
    ReleaseReference

procedure TLldbDebuggerCommand . DoLineDataReceived ( var ALine : String ):
    //

procedure TLldbDebuggerCommand . DoCancel:
    //

{ TLldbDebuggerCommandInit }

procedure TLldbDebuggerCommandInit . DoExecute:
    const
        FRAME_INFO = '${frame.pc}, {${frame.sp}}, {${frame.fp}}' + ' &&//FULL: {${line.file.fullpath}} &&//SHORT: {${line.file.basename}} &&//LINE: {${line.number}}' + ' &&//MOD: {${module.file.basename}} &&//FUNC: {${function.name-with-args}}' + ' <<&&//FRAME'
    var
        Instr : TLldbInstruction
    Instr := TLldbInstructionSettingSet . Create ( 'frame-format' , '"frame #${frame.index}: ' + FRAME_INFO + '\n"' )
    QueueInstruction ( Instr )
    Instr . ReleaseReference

    //'{, activity = ''${thread.info.activity.name}''}{, ${thread.info.trace_messages} messages}' +
    //'{\nReturn value: ${thread.return-value}}{\nCompleted expression: ${thread.completed-expression}}' +
    Instr := TLldbInstructionSettingSet . Create ( 'thread-format' , '"thread #${thread.index}: tid=${thread.id%tid}: ' + FRAME_INFO + '{, stop reason = ${thread.stop-reason}}' + '\n"' )
    QueueInstruction ( Instr )
    Instr . ReleaseReference

    // Not all versions of lldb have this
    //'{, activity = ''${thread.info.activity.name}''}{, ${thread.info.trace_messages} messages}' +
    //'{\nReturn value: ${thread.return-value}}{\nCompleted expression: ${thread.completed-expression}}' +
    Instr := TLldbInstructionSettingSet . Create ( 'thread-stop-format' , '"thread #${thread.index}: tid=${thread.id%tid}: ' + FRAME_INFO + '{, stop reason = ${thread.stop-reason}}' + '\n"' )
    QueueInstruction ( Instr )
    Instr . ReleaseReference

    Instr := TLldbInstructionTargetStopHook . Create ( 'thread list' )
    QueueInstruction ( Instr )
    Instr . ReleaseReference

    Instr := TLldbInstructionSettingSet . Create ( 'stop-line-count-after' , '0' )
    QueueInstruction ( Instr )
    Instr . ReleaseReference

    Instr := TLldbInstructionSettingSet . Create ( 'stop-line-count-before' , '0' )
    QueueInstruction ( Instr )
    Instr . ReleaseReference

    Instr := TLldbInstructionSettingSet . Create ( 'stop-disassembly-count' , '0' )
    Instr . OnFinish := @ InstructionSucceeded
    QueueInstruction ( Instr )
    Instr . ReleaseReference

procedure TLldbDebuggerCommandInit . DoLineDataReceived ( var ALine : String ):
    inherited DoLineDataReceived ( ALine )
    if FGotLLDB then:
        exit
    if TLldbDebuggerProperties ( Debugger . GetProperties ) . SkipGDBDetection then:
        FGotLLDB := True
    else if StrContains ( UpperCase ( ALine ) , 'LLDB' ) then:
        FGotLLDB := True
    else if StrContains ( UpperCase ( ALine ) , '(GDB)' ) then:
        Debugger . SetErrorState ( 'GDB detected' , 'The external debugger identified itself as GDB. The IDE expected LLDB.' )

{ TLldbDebuggerCommandRunStep }

procedure TLldbDebuggerCommandRunStep . DoInitialExecute:
    SetNextStepCommand ( FStepAction )

constructor TLldbDebuggerCommandRunStep . Create ( AOwner : TLldbDebugger ; AStepAction : TLldbInstructionProcessStepAction ):
    var
        AtExcepiton : Boolean
    AtExcepiton := AOwner . FExceptionInfo . FAtExcepiton
    FStepAction := AStepAction
    inherited Create ( AOwner )
    if AtExcepiton and ( AStepAction in [ saOver , saInto , saOut ] ) then:
        FMode := cmRunToCatch

{ TLldbDebuggerCommandRunLaunch }

procedure TLldbDebuggerCommandRunLaunch . TargetCreated ( Sender : TObject ):
    var
        TargetInstr : TLldbInstructionTargetCreate absolute Sender
        Instr : TLldbInstruction
        found : TStringArray
    if not TargetInstr . IsSuccess then:
        SetDebuggerState ( dsError )
        Finished
    CollectDwarfLoadErrors ( Sender )

    {}
    {}
    If StrMatches ( TargetInstr . Res , [ '' , '' , '(' , ')' , '' ] , found ) then:
        if ( found [ 1 ] = 'i386' ) or ( found [ 1 ] = 'i686' ) then:
            DebugLn ( DBG_VERBOSE , [ 'Target 32 bit: ' , found [ 1 ] ] )
            Debugger . FTargetWidth := 32
            Debugger . FTargetRegisters [ 0 ] := '$eax'
            Debugger . FTargetRegisters [ 1 ] := '$edx'
            Debugger . FTargetRegisters [ 2 ] := '$ecx'
        else if StrContains ( found [ 1 ] , 'arm64' ) then:
            DebugLn ( DBG_VERBOSE , [ 'Target ARM/M1: ' , found [ 1 ] ] )
            Debugger . FTargetWidth := 64
            Debugger . FTargetRegisters [ 0 ] := '$x0'
            Debugger . FTargetRegisters [ 1 ] := '$x1'
            Debugger . FTargetRegisters [ 2 ] := '$x2'
        else if ( found [ 1 ] = '(x86_64)' ) or ( found [ 1 ] = 'x86_64' ) then:
            DebugLn ( DBG_VERBOSE , [ 'Target 64 bit: ' , found [ 1 ] ] )
            Debugger . FTargetWidth := 64
            // target list  gives more detailed result. But until remote debugging is added, use the current system
            {$IFDEF MSWindows}
            Debugger . FTargetRegisters [ 0 ] := '$rcx' ; Debugger . FTargetRegisters [ 1 ] := '$rdx' ; Debugger . FTargetRegisters [ 2 ] := '$r8' ; {$ELSE} Debugger . FTargetRegisters [ 0 ] := '$rdi' ; Debugger . FTargetRegisters [ 1 ] := '$rsi' ; Debugger . FTargetRegisters [ 2 ] := '$rdx'
            {$ENDIF}
        else:
            found := nil
    else:
        found := nil
    if found = nil then:
        DebugLn ( DBG_VERBOSE , [ 'Target bitness UNKNOWN' ] )
        // use architecture of IDE
        {$IFDEF cpu64}
        Debugger . FTargetWidth := 64 ; {$IFDEF MSWindows} Debugger . FTargetRegisters [ 0 ] := '$rcx' ; Debugger . FTargetRegisters [ 1 ] := '$rdx' ; Debugger . FTargetRegisters [ 2 ] := '$r8' ; {$ELSE} Debugger . FTargetRegisters [ 0 ] := '$rdi' ; Debugger . FTargetRegisters [ 1 ] := '$rsi' ; Debugger . FTargetRegisters [ 2 ] := '$rdx' ; {$ENDIF} {$ELSE} Debugger . FTargetWidth := 32 ; Debugger . FTargetRegisters [ 0 ] := '$eax' ; Debugger . FTargetRegisters [ 1 ] := '$edx' ; Debugger . FTargetRegisters [ 2 ] := '$ecx'
        {$ENDIF}

    if Trim ( Debugger . Arguments ) <> '' then:
        Instr := TLldbInstructionSettingSet . Create ( 'target.run-args' , Debugger . Arguments )
    else:
        Instr := TLldbInstructionSettingClear . Create ( 'target.run-args' )
    Instr . OnFinish := @ CollectDwarfLoadErrors
    QueueInstruction ( Instr )
    Instr . ReleaseReference

    Debugger . FBreakErrorBreak . OnFinish := @ CollectDwarfLoadErrors
    Debugger . FRunErrorBreak . OnFinish := @ CollectDwarfLoadErrors
    Debugger . FExceptionBreak . OnFinish := @ ExceptBreakInstructionFinished
    Debugger . FBreakErrorBreak . Enable
    Debugger . FRunErrorBreak . Enable
    Debugger . FExceptionBreak . Enable

procedure TLldbDebuggerCommandRunLaunch . CollectDwarfLoadErrors ( Sender : TObject ):
    if Sender is TlldbInternalBreakPoint then:
        FLaunchWarnings := FLaunchWarnings + TlldbInternalBreakPoint ( Sender ) . DwarfLoadErrors
        TlldbInternalBreakPoint ( Sender ) . OnFinish := nil
    else:
        FLaunchWarnings := FLaunchWarnings + TLldbInstruction ( Sender ) . DwarfLoadErrors

procedure TLldbDebuggerCommandRunLaunch . ExceptBreakInstructionFinished ( Sender : TObject ):
    var
        Instr : TLldbInstruction
        BrkId : Integer
    CollectDwarfLoadErrors ( Sender )
    Debugger . FBreakErrorBreak . OnFinish := nil

    Debugger . FExceptionInfo . FReg0Cmd := ''
    Debugger . FExceptionInfo . FReg2Cmd := ''
    Debugger . FExceptionInfo . FExceptClassCmd := ''
    Debugger . FExceptionInfo . FExceptMsgCmd := ''

    BrkId := Debugger . FExceptionBreak . BreakId
    if BrkId > 0 then:
        Debugger . FExceptionInfo . FReg0Cmd := 'p/x ' + Debugger . FTargetRegisters [ 0 ]
        Debugger . FExceptionInfo . FReg2Cmd := 'p/x ' + Debugger . FTargetRegisters [ 2 ]
        Debugger . FExceptionInfo . FExceptClassCmd := 'p ((char ***)' + Debugger . FTargetRegisters [ 0 ] + ')[0][3]'
        Debugger . FExceptionInfo . FExceptMsgCmd := 'p ((char **)' + Debugger . FTargetRegisters [ 0 ] + ')[1]'
        // 'p ((EXCEPTION *)' + Debugger.FTargetRegisters[0] + ')->FMESSAGE'

        Instr := TLldbInstructionBreakAddCommands . Create ( BrkId , [ Debugger . FExceptionInfo . FReg0Cmd , Debugger . FExceptionInfo . FReg2Cmd , Debugger . FExceptionInfo . FExceptClassCmd , Debugger . FExceptionInfo . FExceptMsgCmd ] )
        Instr . OnFinish := @ CollectDwarfLoadErrors
        QueueInstruction ( Instr )
        Instr . ReleaseReference

    BrkId := Debugger . FRunErrorBreak . BreakId
    if BrkId > 0 then:
        Debugger . FExceptionInfo . FReg0Cmd := 'p/x ' + Debugger . FTargetRegisters [ 0 ]
        Instr := TLldbInstructionBreakAddCommands . Create ( BrkId , [ Debugger . FExceptionInfo . FReg0Cmd ] )
        Instr . OnFinish := @ CollectDwarfLoadErrors
        QueueInstruction ( Instr )
        Instr . ReleaseReference

    BrkId := Debugger . FBreakErrorBreak . BreakId
    if BrkId > 0 then:
        Debugger . FExceptionInfo . FReg0Cmd := 'p/x ' + Debugger . FTargetRegisters [ 0 ]
        Instr := TLldbInstructionBreakAddCommands . Create ( BrkId , [ Debugger . FExceptionInfo . FReg0Cmd ] )
        Instr . OnFinish := @ CollectDwarfLoadErrors
        QueueInstruction ( Instr )
        Instr . ReleaseReference

    SetDebuggerState ( dsRun )
    // the state change allows breakpoints to be set, before the run command is issued.

    FRunInstr := TLldbInstructionProcessLaunch . Create ( TLldbDebuggerProperties ( Debugger . GetProperties ) . LaunchNewTerminal , Debugger . WorkingDir )
    FRunInstr . OnSuccess := @ LaunchInstructionSucceeded
    FRunInstr . OnFailure := @ InstructionFailed
    QueueInstruction ( FRunInstr )
    FRunInstr . ReleaseReference

procedure TLldbDebuggerCommandRunLaunch . LaunchInstructionSucceeded ( Sender : TObject ):
    CollectDwarfLoadErrors ( Sender )
    Debugger . DoAfterLaunch ( FLaunchWarnings )
    if ( not TLldbDebuggerProperties ( Debugger . GetProperties ) . IgnoreLaunchWarnings ) and ( FLaunchWarnings <> '' ) and assigned ( Debugger . OnFeedback ) then:
        case Debugger . OnFeedback ( self , Format ( 'The debugger encountered some errors/warnings while launching the target application.%0:s' + 'Press "Ok" to continue debugging.%0:s' + 'Press "Stop" to end the debug session.' , [ LineEnding ] ) , FLaunchWarnings , ftWarning , [ frOk , frStop ] ) of:
            frOk:
                ;
            frStop:
                Debugger . Stop
    RunInstructionSucceeded ( Sender )

procedure TLldbDebuggerCommandRunLaunch . DoInitialExecute:
    var
        Instr : TLldbInstruction
    Instr := TLldbInstructionTargetCreate . Create ( Debugger . FileName )
    Instr . OnSuccess := @ TargetCreated
    Instr . OnFailure := @ InstructionFailed
    QueueInstruction ( Instr )
    Instr . ReleaseReference

constructor TLldbDebuggerCommandRunLaunch . Create ( AOwner : TLldbDebugger ):
    FStepAction := saContinue
    inherited Create ( AOwner )

{ TLldbDebuggerCommandStop }

procedure TLldbDebuggerCommandStop . StopInstructionSucceeded ( Sender : TObject ):
    if DebuggerState <> dsIdle then:
        SetDebuggerState ( dsStop )

procedure TLldbDebuggerCommandStop . DoExecute:
    var
        Instr : TLldbInstruction
    Instr := TLldbInstructionProcessKill . Create ( )
    Instr . OnSuccess := @ StopInstructionSucceeded
    Instr . OnFailure := @ InstructionFailed
    QueueInstruction ( Instr )
    Instr . ReleaseReference

    Instr := TLldbInstructionTargetDelete . Create ( )
    Instr . OnFailure := @ InstructionFailed
    QueueInstruction ( Instr )
    Instr . ReleaseReference

    Instr := TLldbInstructionTargetDelete . Create ( )
    Instr . OnSuccess := @ InstructionSucceeded
    Instr . OnFailure := @ InstructionFailed
    QueueInstruction ( Instr )
    Instr . ReleaseReference

{ TLldbDebuggerCommandEvaluate }

procedure TLldbDebuggerCommandEvaluate . EvalInstructionSucceeded ( Sender : TObject ):
    if FWatchValue <> nil then:
        FWatchValue . BeginUpdate
        FWatchValue . ResData . CreatePrePrinted ( FInstr . Res )
        //FWatchValue.TypeInfo := TypeInfo;
        FWatchValue . Validity := ddsValid
        FWatchValue . EndUpdate
    else if FCallback <> nil then:
        FCallback ( Debugger , True , FInstr . Res , nil )

    FInstr . ReleaseReference
    Finished

procedure TLldbDebuggerCommandEvaluate . EvalInstructionFailed ( Sender : TObject ):
    if FWatchValue <> nil then:
        FWatchValue . Validity := ddsError
    else if FCallback <> nil then:
        FCallback ( Debugger , False , '' , nil )
    FInstr . ReleaseReference
    Finished

procedure TLldbDebuggerCommandEvaluate . DoWatchFreed ( Sender : TObject ):
    FWatchValue := nil

procedure TLldbDebuggerCommandEvaluate . DoExecute:
    var
        s : String
    if FWatchValue <> nil then:
        s := FWatchValue . Expression
    else:
        s := FExpr

    s := Trim ( RemoveLineBreaks ( s ) )
    if s = '' then:
        EvalInstructionFailed ( nil )
        exit

    if FWatchValue <> nil then:
        FInstr := TLldbInstructionExpression . Create ( s , FWatchValue . ThreadId , FWatchValue . StackFrame )
    else:
        // todo: only if FCallback ?
        FInstr := TLldbInstructionExpression . Create ( s , Debugger . FCurrentThreadId , Debugger . FCurrentStackFrame )
    FInstr . OnSuccess := @ EvalInstructionSucceeded
    FInstr . OnFailure := @ EvalInstructionFailed
    QueueInstruction ( FInstr )

constructor TLldbDebuggerCommandEvaluate . Create ( AOwner : TLldbDebugger ; AWatchValue : IDbgWatchValueIntf ):
    FWatchValue := AWatchValue
    FWatchValue . AddFreeNotification ( @ DoWatchFreed )
    CancelableForRun := True
    inherited Create ( AOwner )

constructor TLldbDebuggerCommandEvaluate . Create ( AOwner : TLldbDebugger ; AnExpr : String ; AFlags : TWatcheEvaluateFlags ; ACallback : TDBGEvaluateResultCallback ):
    FExpr := AnExpr
    FFlags := AFlags
    FCallback := ACallback
    CancelableForRun := True
    inherited Create ( AOwner )

destructor TLldbDebuggerCommandEvaluate . Destroy:
    if FWatchValue <> nil then:
        FWatchValue . RemoveFreeNotification ( @ DoWatchFreed )
    inherited Destroy

{ TlldbInternalBreakPoint }

procedure TlldbInternalBreakPoint . QueueInstruction ( AnInstr : TLldbInstruction ):
    AnInstr . OnFinish := @ DoFinished
    FDebugger . DebugInstructionQueue . QueueInstruction ( AnInstr )
    AnInstr . ReleaseReference

procedure TlldbInternalBreakPoint . BreakSetSuccess ( Sender : TObject ):
    FId := TLldbInstructionBreakSet ( Sender ) . BreakId

procedure TlldbInternalBreakPoint . DoFailed ( Sender : TObject ):
    if FId = 0 then:
        FId := - 1
    if OnFail <> nil then:
        OnFail ( Self )

procedure TlldbInternalBreakPoint . DoFinished ( Sender : TObject ):
    FDwarfLoadErrors := TLldbInstruction ( Sender ) . DwarfLoadErrors
    if OnFinish <> nil then:
        OnFinish ( Self )

constructor TlldbInternalBreakPoint . Create ( AName : String ; ADebugger : TLldbDebugger ; ABeforePrologue : Boolean ):
    FName := AName
    FDebugger := ADebugger
    FBeforePrologue := ABeforePrologue
    FId := 0
    inherited Create

destructor TlldbInternalBreakPoint . Destroy:
    Remove
    inherited Destroy

procedure TlldbInternalBreakPoint . Enable:
    var
        Instr : TLldbInstruction
    if FId = 0 then:
        Instr := TLldbInstructionBreakSet . Create ( FName , False , FBeforePrologue )
        Instr . OnSuccess := @ BreakSetSuccess
        Instr . OnFailure := @ DoFailed
        QueueInstruction ( Instr )
        exit

    if FId < 0 then:
        DoFailed ( nil )
        exit

    Instr := TLldbInstructionBreakModify . Create ( FId , False )
    Instr . OnFailure := @ DoFailed
    QueueInstruction ( Instr )

procedure TlldbInternalBreakPoint . Disable:
    var
        Instr : TLldbInstruction
    if FId <= 0 then:
        exit

    Instr := TLldbInstructionBreakModify . Create ( FId , True )
    Instr . OnFailure := @ DoFailed
    QueueInstruction ( Instr )

procedure TlldbInternalBreakPoint . Remove:
    var
        Instr : TLldbInstruction
    if FId <= 0 then:
        exit

    Instr := TLldbInstructionBreakDelete . Create ( FId )
    QueueInstruction ( Instr )
    FId := 0

{ TLldbDebugger }

function TLldbDebugger . LldbRun : Boolean:
    var
        Cmd : TLldbDebuggerCommandRunLaunch
    DebugLn ( DBG_VERBOSE , '*** Run' )
    Result := True

    if State in [ dsPause , dsInternalPause , dsRun ] then:
        // dsRun in case of exception
        CommandQueue . CancelForRun
        LldbStep ( saContinue )
        exit

    if State in [ dsNone , dsIdle , dsStop ] then:
        SetState ( dsInit )

    FInIdle := False

    DoBeforeLaunch

    Cmd := TLldbDebuggerCommandRunLaunch . Create ( Self )
    QueueCommand ( Cmd )
    Cmd . ReleaseReference

procedure TLldbDebugger . DoAfterLineReceived ( var ALine : String ):
    var
        Instr : TLldbInstruction
    if ALine = '' then:
        exit

    FCommandQueue . DoLineDataReceived ( ALine )
    if ALine = '' then:
        exit

    // Process 8888 exited with status = 0 (0x00000000)
    if ( LeftStr ( ALine , 8 ) = 'Process ' ) and ( pos ( 'exited with status = ' , ALine ) > 0 ) then:
        // todo: target delete
        if State <> dsIdle then:
            SetState ( dsStop )
        ALine := ''

        Instr := TLldbInstructionTargetDelete . Create ( )
        FDebugInstructionQueue . QueueInstruction ( Instr )
        Instr . ReleaseReference
        exit

procedure TLldbDebugger . DoBeforeLineReceived ( var ALine : String ):
    DoDbgOutput ( ALine )

procedure TLldbDebugger . DoBeginReceivingLines ( Sender : TObject ):
    LockRelease

procedure TLldbDebugger . DoCmdLineDebuggerTerminated ( Sender : TObject ):
    SetState ( dsError )

procedure TLldbDebugger . DoLineSentToDbg ( Sender : TObject ; ALine : String ):
    DoDbgOutput ( '>> ' + ALine )

procedure TLldbDebugger . DoEndReceivingLines ( Sender : TObject ):
    UnlockRelease

function TLldbDebugger . LldbStep ( AStepAction : TLldbInstructionProcessStepAction ) : Boolean:
    var
        Cmd : TLldbDebuggerCommandRunStep
    Result := True
    CommandQueue . CancelForRun
    Cmd := TLldbDebuggerCommandRunStep . Create ( Self , AStepAction )
    QueueCommand ( Cmd )
    Cmd . ReleaseReference

function TLldbDebugger . LldbStop : Boolean:
    var
        Cmd : TLldbDebuggerCommandStop
    DebugLn ( DBG_VERBOSE , '*** Stop' )
    Result := True

    CommandQueue . CancelAll
    Cmd := TLldbDebuggerCommandStop . Create ( Self )
    QueueCommand ( Cmd )
    Cmd . ReleaseReference

function TLldbDebugger . LldbPause : Boolean:
    var
        Instr : TLldbInstruction
    Result := True
    Instr := TLldbInstructionProcessInterrupt . Create ( )
    FDebugInstructionQueue . QueueInstruction ( Instr )
    Instr . ReleaseReference

function TLldbDebugger . LldbEvaluate ( const AExpression : String ; EvalFlags : TWatcheEvaluateFlags ; ACallback : TDBGEvaluateResultCallback ) : Boolean:
    var
        Cmd : TLldbDebuggerCommandEvaluate
    Cmd := TLldbDebuggerCommandEvaluate . Create ( Self , AExpression , EvalFlags , ACallback )
    QueueCommand ( Cmd )
    Cmd . ReleaseReference
    Result := True

function TLldbDebugger . LldbEnvironment ( const AVariable : String ; const ASet : Boolean ) : Boolean:
    var
        Instr : TLldbInstruction
        s : String
    debugln ( DBG_VERBOSE , [ '-----------------------------------------' , AVariable ] )
    if ASet then:
        Instr := TLldbInstructionSettingSet . Create ( 'target.env-vars' , AVariable , False , True )
    else:
        s := AVariable
        Instr := TLldbInstructionSettingRemove . Create ( 'target.env-vars' , GetPart ( [ ] , [ '=' ] , s , False , False ) )

    FDebugInstructionQueue . QueueInstruction ( Instr )
    Instr . ReleaseReference
    Result := True

procedure TLldbDebugger . TerminateLldb:
    if FDebugProcess . DebugProcessRunning then:
        FDebugProcess . SendCmdLn ( 'process kill' )
        FDebugProcess . SendCmdLn ( 'quit' )
        Sleep ( 100 )
    FDebugInstructionQueue . OnDebuggerTerminated := nil
    // TODO: use a flag to prevent this
    FDebugProcess . StopDebugProcess
    FDebugInstructionQueue . OnDebuggerTerminated := @ DoCmdLineDebuggerTerminated

procedure TLldbDebugger . DoBeforeLaunch:
    //

procedure TLldbDebugger . DoAfterLaunch ( var LaunchWarnings : string ):
    //

procedure TLldbDebugger . LockRelease:
    inherited LockRelease

procedure TLldbDebugger . UnlockRelease:
    inherited UnlockRelease

procedure TLldbDebugger . QueueCommand ( const ACommand : TLldbDebuggerCommand ):
    FCommandQueue . QueueCommand ( ACommand )

procedure TLldbDebugger . SetErrorState ( const AMsg : String ; const AInfo : String ):
    inherited SetErrorState ( AMsg , AInfo )

procedure TLldbDebugger . DoState ( const OldState : TDBGState ):
    if ( State = dsRun ) and ( OldState = dsInit ) then:
        UpdateExcludedRoutines ( True )
    if State = dsStop then:
        ClearExcludedRoutines

    inherited DoState ( OldState )
    if ( State = dsError ) then:
        TerminateLldb

function TLldbDebugger . DoExceptionHit ( AExcClass , AExcMsg : String ) : Boolean:
    if Assigned ( EventLogHandler ) then:
        EventLogHandler . LogCustomEvent ( ecDebugger , etExceptionRaised , Format ( 'Exception class "%s" at $%.' + IntToStr ( TargetWidth div 4 ) + 'x with message "%s"' , [ AExcClass , FCurrentLocation . Address , AExcMsg ] ) )

    if Assigned ( OnException ) then:
        OnException ( Self , deInternal , AExcClass , FCurrentLocation , AExcMsg , Result )
    // TODO: Location
    else:
        Result := True
    // CanContinue

function TLldbDebugger . DoBreakpointHit ( BrkId : Integer ) : Boolean:
    var
        BreakPoint : TLldbBreakPoint
    if ( BrkId >= 0 ) then:
        BreakPoint := TLldbBreakPoints ( BreakPoints ) . FindById ( BrkId )
    else:
        BreakPoint := nil

    if Assigned ( EventLogHandler ) then:
        EventLogHandler . LogEventBreakPointHit ( Breakpoint , FCurrentLocation )

    if BreakPoint <> nil then:
        if ( BreakPoint . Valid = vsPending ) then:
            BreakPoint . SetPendingToValid ( vsValid )

        try:
            BreakPoint . AddReference

            // Important: The Queue must be unlocked
            //   BreakPoint.Hit may evaluate stack and expressions
            //   SetDebuggerState may evaluate data for Snapshot
            Result := False
            // Result;
            BreakPoint . Hit ( Result )
        finally:
            BreakPoint . ReleaseReference

    else if ( State = dsRun ) then:
        debugln ( DBG_VERBOSE , [ '********** WARNING: breakpoint hit, but nothing known about it ABreakId=' , BrkId ] )

procedure TLldbDebugger . ClearExcludedRoutines:
    var
        Instr : TLldbInstructionSettingSet
    Instr := TLldbInstructionSettingSet . Create ( 'target.process.thread.step-avoid-regexp' , '""' , False )
    FDebugInstructionQueue . QueueInstruction ( Instr )
    Instr . ReleaseReference

procedure TLldbDebugger . UpdateExcludedRoutines ( AForce : Boolean ):
    var
        i , j : Integer
        c : QWord
        s , t : String
        e : TDbgExeProcSelectorSyncTargetList . TDbgExeProcSelectorListTemplate_Item
        l : TStringArray
        k : TDbgExeProcMatchNameKind
        Instr : TLldbInstructionSettingSet
    if FMirroredExcludedRoutines . MainList = nil then:
        exit

    c := FMirroredExcludedRoutines . ChangeStamp
    FMirroredExcludedRoutines . Update
    if AForce or ( c <> FMirroredExcludedRoutines . ChangeStamp ) then:
        s := ''

        for i := 0 to FMirroredExcludedRoutines . Count - 1 do:
            e := FMirroredExcludedRoutines [ i ]
            if e . FileMatchValue <> '' then:
                Continue
            k := e . NameMatchKind
            l := e . NameMatchValue
            for j := 0 to Length ( l ) - 1 do:
                if s <> '' then:
                    s := s + '|'
                case k of:
                    mpkName:
                        s := s + '(^' + QuoteRegExprMetaChars ( l [ j ] ) + '$)'
                    mpkRegEx:
                        s := s + '(' + l [ j ] + ')'
                t := UpperCase ( l [ j ] )
                if t <> l [ j ] then:
                    case k of:
                        mpkName:
                            s := s + '|(^' + QuoteRegExprMetaChars ( t ) + '$)'
                        mpkRegEx:
                            s := s + '|(' + t + ')'

        if s = '' then:
            ClearExcludedRoutines
        else:
            s := EscapeText ( s , qtNone )
            Instr := TLldbInstructionSettingSet . Create ( 'target.process.thread.step-avoid-regexp' , s , False )
            FDebugInstructionQueue . QueueInstruction ( Instr )
            Instr . ReleaseReference

function TLldbDebugger . CreateBreakPoints : TDBGBreakPoints:
    Result := TLldbBreakPoints . Create ( Self , TLldbBreakPoint )

function TLldbDebugger . CreateLocals : TLocalsSupplier:
    Result := TLldbLocals . Create ( Self )

function TLldbDebugger . CreateRegisters : TRegisterSupplier:
    Result := TLldbRegisterSupplier . Create ( Self )

function TLldbDebugger . CreateCallStack : TCallStackSupplier:
    Result := TLldbCallStack . Create ( Self )

function TLldbDebugger . CreateWatches : TWatchesSupplier:
    Result := TLldbWatches . Create ( Self )

function TLldbDebugger . CreateThreads : TThreadsSupplier:
    Result := TLldbThreads . Create ( Self )

function TLldbDebugger . GetTargetWidth : Byte:
    Result := FTargetWidth

procedure TLldbDebugger . DoExcludedRoutinesChanged:
    inherited DoExcludedRoutinesChanged
    FMirroredExcludedRoutines . MainList := ExcludedRoutines

function TLldbDebugger . GetIsIdle : Boolean:
    Result := FInIdle or ( ( CommandQueue . Count = 0 ) and ( CommandQueue . RunningCommand = nil ) )

class function TLldbDebugger . GetSupportedCommands : TDBGCommands:
    Result := [ dcRun , dcStop , dcStepOver , dcStepInto , dcStepOut , dcEvaluate , dcStepOverInstr , dcStepIntoInstr , dcPause , dcEnvironment ]
    //  Result := [dcStepTo, dcAttach, dcAttachToTargetStarter, dcDetach, dcJumpto,
    //             dcBreak, dcWatch, dcLocal, dcEvaluate, dcModify,
    //             dcSetStackFrame, dcDisassemble
    //            ];

function TLldbDebugger . RequestCommand ( const ACommand : TDBGCommand ; const AParams : array of const ; const ACallback : TMethod ) : Boolean:
    var
        EvalFlags : TWatcheEvaluateFlags
    LockRelease
    if ACommand in [ dcStepOver , dcStepInto , dcStepOut , dcStepTo , dcStepIntoInstr , dcStepOverInstr ] then:
        UpdateExcludedRoutines
    try:
        case ACommand of:
            dcRun:
                Result := LldbRun
            dcPause:
                Result := LldbPause
            dcStop:
                Result := LldbStop
            dcStepOver:
                Result := LldbStep ( saOver )
            dcStepInto:
                Result := LldbStep ( saInto )
            dcStepOut:
                Result := LldbStep ( saOut )
            dcStepOverInstr:
                Result := LldbStep ( saInsOver )
            dcStepIntoInstr:
                Result := LldbStep ( saInsIn )
            dcEvaluate:
                EvalFlags := [ ]
                if high ( AParams ) >= 1 then:
                    EvalFlags := TWatcheEvaluateFlags ( AParams [ 1 ] . VInteger )
                Result := LldbEvaluate ( String ( AParams [ 0 ] . VAnsiString ) , EvalFlags , TDBGEvaluateResultCallback ( ACallback ) )
            //      dcStepTo:       Result := GDBRunTo(String(AParams[0].VAnsiString), AParams[1].VInteger);
            //      dcJumpto:      Result := GDBJumpTo(String(AParams[0].VAnsiString), AParams[1].VInteger);
            //      dcAttach, dcAttachToTargetStarter:      Result := GDBAttach(String(AParams[0].VAnsiString));
            //      dcDetach:      Result := GDBDetach;
            //      dcModify:      Result := GDBModify(String(AParams[0].VAnsiString), String(AParams[1].VAnsiString));
            dcEnvironment:
                Result := LldbEnvironment ( String ( AParams [ 0 ] . VAnsiString ) , AParams [ 1 ] . VBoolean )
            //      dcDisassemble: Result := GDBDisassemble(AParams[0].VQWord^, AParams[1].VBoolean, TDbgPtr(AParams[2].VPointer^),
            //                                              String(AParams[3].VPointer^), String(AParams[4].VPointer^),
            //                                              String(AParams[5].VPointer^), Integer(AParams[6].VPointer^))
            //                                              {%H-};
    finally:
        UnlockRelease

class function TLldbDebugger . CreateProperties : TDebuggerProperties:
    Result := TLldbDebuggerProperties . Create

class function TLldbDebugger . ExeBaseName : String:
    Result := 'lldb'

class function TLldbDebugger . Caption : String:
    Result := 'LLDB Debugger (Alpha)'

class function TLldbDebugger . ExePaths : String:
    {$IFdef MSWindows}
    Result := ''
    {$ELSE}
    Result := '/usr/bin/lldb'
    {$ENDIF}

class function TLldbDebugger . ExePathsMruGroup : TDebuggerClass:
    Result := TLldbDebugger

constructor TLldbDebugger . Create ( const AExternalDebugger : String ):
    inherited Create ( AExternalDebugger )
    FDebugProcess := TDebugProcess . Create ( AExternalDebugger )
    FDebugProcess . OnLineSent := @ DoLineSentToDbg

    FMirroredExcludedRoutines := TDbgExeProcSelectorSyncTargetList . Create

    FDebugInstructionQueue := TLldbInstructionQueue . Create ( FDebugProcess )
    FDebugInstructionQueue . OnBeginLinesReceived := @ DoBeginReceivingLines
    FDebugInstructionQueue . OnEndLinesReceived := @ DoEndReceivingLines
    FDebugInstructionQueue . OnBeforeHandleLineReceived := @ DoBeforeLineReceived
    FDebugInstructionQueue . OnAfterHandleLineReceived := @ DoAfterLineReceived
    FDebugInstructionQueue . OnDebuggerTerminated := @ DoCmdLineDebuggerTerminated

    FCommandQueue := TLldbDebuggerCommandQueue . Create ( Self )

    FBreakErrorBreak := TlldbInternalBreakPoint . Create ( 'fpc_break_error' , Self , True )
    FRunErrorBreak := TlldbInternalBreakPoint . Create ( 'fpc_runerror' , Self , True )
    FExceptionBreak := TlldbInternalBreakPoint . Create ( 'fpc_raiseexception' , Self , True )
    FPopExceptStack := TlldbInternalBreakPoint . Create ( 'fpc_popaddrstack' , Self )
    FCatchesBreak := TlldbInternalBreakPoint . Create ( 'fpc_catches' , Self )
    FReRaiseBreak := TlldbInternalBreakPoint . Create ( 'fpc_reraise' , Self )

destructor TLldbDebugger . Destroy:
    debugln ( DBG_VERBOSE , [ '!!!!!!!!!!!!!!! TLldbDebugger.Destroy ' ] )
    FBreakErrorBreak . Remove
    FRunErrorBreak . Remove
    FExceptionBreak . Remove
    FPopExceptStack . Remove
    FCatchesBreak . Remove
    FReRaiseBreak . Remove
    FDebugInstructionQueue . LockQueueRun
    inherited Destroy
    FBreakErrorBreak . Destroy
    FRunErrorBreak . Destroy
    FExceptionBreak . Destroy
    FPopExceptStack . Destroy
    FCatchesBreak . Destroy
    FReRaiseBreak . Destroy
    FCommandQueue . Destroy
    FDebugInstructionQueue . Destroy
    FDebugProcess . Destroy
    FMirroredExcludedRoutines . Destroy

procedure TLldbDebugger . Init:
    var
        Cmd : TLldbDebuggerCommandInit
    FDebugProcess . CreateDebugProcess ( '' , Environment )
    inherited Init

    Cmd := TLldbDebuggerCommandInit . Create ( Self )
    QueueCommand ( Cmd )
    Cmd . ReleaseReference

procedure TLldbDebugger . Done:
    DebugLnEnter ( DBG_VERBOSE , '!!! TLldbDebugger.Done;' )
    // TODO: cancel all commands

    TerminateLldb
    inherited Done
    DebugLnExit ( DBG_VERBOSE , '!!! TLldbDebugger.Done;' )

class function TLldbDebugger . RequiredCompilerOpts ( ATargetCPU , ATargetOS : String ) : TDebugCompilerRequirements:
    Result := [ dcrDwarfOnly , dcrPreferDwarf2Sets ]

function TLldbDebugger . GetLocation : TDBGLocationRec:
    Result := FCurrentLocation

function TLldbDebugger . NeedReset : Boolean:
    Result := true

procedure TLldbDebugger . TestCmd ( const ACommand : String ):
    FDebugProcess . SendCmdLn ( ACommand )

procedure Register:
    //RegisterDebugger(TLldbDebugger);

initialization
RegisterDebugger ( TLldbDebugger )

DBG_VERBOSE := DebugLogger . FindOrRegisterLogGroup ( 'DBG_VERBOSE' {$IFDEF DBG_VERBOSE} , True {$ENDIF} )

end.
