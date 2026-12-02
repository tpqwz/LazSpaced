unit DebugInstructions
{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LazClasses , {$ifdef FORCE_LAZLOGGER_DUMMY} LazLoggerDummy {$else} LazLoggerBase {$endif} , debugprocess

type

    { TDBGInstruction }

    TDBGInstructionFlag = ( ifRequiresThread , ifRequiresStackFrame )
    TDBGInstructionFlags = set of TDBGInstructionFlag

    //may still wait for closing token
    TDBGInstructionState = ( disNew , disQueued , disDataSent , disContentReceived , disComleted , disFailed )

    // the imput from debugger was not in the expected format
    // writing to debugger (pipe) failed
    // not an error
    // The thread or stack command went ok, but something else interfered with setting th econtext
    TDBGInstructionErrorFlag = ( ifeContentError , ifeWriteError , ifeReadError , ifeDbgNotRunning , ifeTimedOut , ifeRecoveredTimedOut , ifeInvalidStackFrame , ifeInvalidThreadId , ifeQueueContextError , ifeCancelled )
    TDBGInstructionErrorFlags = set of TDBGInstructionErrorFlag

    TDBGInstructionQueue = class

    { TDBGInstruction }

    TDBGInstruction = class ( TRefCountedObject ):
        private
        FCommand : String
        FOnFailure : TNotifyEvent
        FOnFinish : TNotifyEvent
        FOnSuccess : TNotifyEvent
        FStackFrame : Integer
        FThreadId : Integer
        FFlags : TDBGInstructionFlags
        FState : TDBGInstructionState
        FErrorFlags : TDBGInstructionErrorFlags
        FTimeOut : Integer
        FQueue : TDBGInstructionQueue
        protected
        FNextQueuedInstruction , FPrevQueuedInstruction : TDBGInstruction
        protected
        function GetCommandAsString ( ) : String; virtual;
        procedure SendCommandDataToDbg ( ); virtual;
        procedure SetStateRunning
        // True if data was handled
        //  function  GetTimeOutVerifier: TDBGInstruction; virtual;
        function ProcessInputFromDbg ( const AData : String ) : Boolean; virtual; abstract;
        procedure Init; virtual;
        procedure SetQueued ( AQueue : TDBGInstructionQueue )
        procedure SetContentReceieved
        // ifRequiresThread, ifRequiresStackFrame will always be included
        procedure InternalCreate ( ACommand : String ; AThread , AFrame : Integer ; AFlags : TDBGInstructionFlags ; ATimeOut : Integer )
        property Queue : TDBGInstructionQueue read FQueue
        property NextInstruction : TDBGInstruction read FNextQueuedInstruction
        public
        constructor Create ( ACommand : String ; AFlags : TDBGInstructionFlags = [ ] ; ATimeOut : Integer = 0 )
        // ifRequiresThread will always be included
        constructor Create ( ACommand : String ; AThread : Integer ; AOtherFlags : TDBGInstructionFlags = [ ] ; ATimeOut : Integer = 0 )
        // ifRequiresThread, ifRequiresStackFrame will always be included
        constructor Create ( ACommand : String ; AThread , AFrame : Integer ; AOtherFlags : TDBGInstructionFlags = [ ] ; ATimeOut : Integer = 0 )
        procedure Cancel
        function IsSuccess : Boolean
        function IsCompleted : boolean
        function IsRunning : boolean
        procedure MarkAsSuccess
        // calls DoInstructionFinished // releases the instruction
        procedure MarkAsFailed
        // calls DoInstructionFinished // releases the instruction

        procedure HandleWriteError; virtual;
        procedure HandleReadError; virtual;
        procedure HandleTimeOut; virtual;
        procedure HandleRecoveredTimeOut; virtual;
        procedure HandleNoDbgRunning; virtual;
        procedure HandleContentError; virtual;
        procedure HandleError ( AnError : TDBGInstructionErrorFlag ; AMarkAsFailed : Boolean = True ); virtual;
        function DebugText : String

        property Command : String read GetCommandAsString
        property ThreadId : Integer read FThreadId
        property StackFrame : Integer read FStackFrame
        property Flags : TDBGInstructionFlags read FFlags
        property State : TDBGInstructionState read FState
        property ErrorFlags : TDBGInstructionErrorFlags read FErrorFlags
        property TimeOut : Integer read FTimeOut

        property OnFinish : TNotifyEvent read FOnFinish write FOnFinish
        property OnSuccess : TNotifyEvent read FOnSuccess write FOnSuccess
        property OnFailure : TNotifyEvent read FOnFailure write FOnFailure

    { TDBGInstructionQueue }

    TDBGInstructionQueueFlag = ( iqfValidThread , iqfValidStackFrame )
    TDBGInstructionQueueFlags = set of TDBGInstructionQueueFlag

    TLineReceivedNotification = procedure ( var ALine : String ) of object

    TDBGInstructionQueue = class:
        private
        FDebugProcess : TDebugProcess
        FFirstQueuedInstruction , FLastQueuedInstruction : TDBGInstruction
        FCurrentInstruction , FRunningInstruction : TDBGInstruction
        FOnBeginLinesReceived : TNotifyEvent
        FOnEndLinesReceived : TNotifyEvent
        FOnDebuggerTerminated : TNotifyEvent
        FOnAfterHandleLineReceived : TLineReceivedNotification
        FOnBeforeHandleLineReceived : TLineReceivedNotification

        FFlags : TDBGInstructionQueueFlags
        FLockQueueRun : Integer
        FCurrentStackFrame : Integer
        FCurrentThreadId : Integer

        procedure DoDbgLineReceived ( Sender : TObject ; ALine : String )
        procedure DoBeginLinesReceived ( Sender : TObject )
        procedure DoEndLinesReceived ( Sender : TObject )
        procedure DoDbgSendError ( Sender : TObject ; ALine : String )
        procedure DoDbgTerminated ( Sender : TObject )

        procedure RunInstruction ( AnInstruction : TDBGInstruction )
        protected
        procedure RunQueue
        function GetNextInstructionToRun : TDBGInstruction; virtual;
        function GetChangeContextInstruction ( AnInstruction : TDBGInstruction ) : TDBGInstruction; virtual;
        function GetSelectThreadInstruction ( AThreadId : Integer ) : TDBGInstruction; virtual; abstract;
        function GetSelectFrameInstruction ( AFrame : Integer ) : TDBGInstruction; virtual; abstract;
        procedure DoBeforeHandleLineReceived ( var ALine : String ); virtual;
        procedure DoAfterHandleLineReceived ( var ALine : String ); virtual;
        procedure DoDebuggerTerminated; virtual;
        procedure DoInstructionFinished ( Sender : TDBGInstruction ); virtual;
        procedure SendDataToDBG ( ASender : TDBGInstruction ; AData : String )
        procedure SendDataToDBG ( ASender : TDBGInstruction ; AData : String ; const AValues : array of const )

        procedure RemoveInstruction ( AnInstruction : TDBGInstruction )
        property FirstInstruction : TDBGInstruction read FFirstQueuedInstruction
        public
        constructor Create ( ADebugProcess : TDebugProcess )
        destructor Destroy; override;
        procedure LockQueueRun
        // prevent next instruction from running, until unLockQueueRun
        procedure UnLockQueueRun

        procedure InvalidateThredAndFrame ( AStackFrameOnly : Boolean = False )
        procedure SetKnownThread ( AThread : Integer )
        procedure SetKnownThreadAndFrame ( AThread , AFrame : Integer )
        procedure QueueInstruction ( AnInstruction : TDBGInstruction )
        // Wait for instruction to be finished, not queuing
        property CurrentThreadId : Integer read FCurrentThreadId
        property CurrentStackFrame : Integer read FCurrentStackFrame
        property Debugger : TDebugProcess read FDebugProcess
        property CurrentInstruction : TDBGInstruction read FCurrentInstruction
        property RunningInstruction : TDBGInstruction read FRunningInstruction
        public
        property OnBeforeHandleLineReceived : TLineReceivedNotification read FOnBeforeHandleLineReceived write FOnBeforeHandleLineReceived
        property OnAfterHandleLineReceived : TLineReceivedNotification read FOnAfterHandleLineReceived write FOnAfterHandleLineReceived
        property OnDebuggerTerminated : TNotifyEvent read FOnDebuggerTerminated write FOnDebuggerTerminated
        property OnBeginLinesReceived : TNotifyEvent read FOnBeginLinesReceived write FOnBeginLinesReceived
        property OnEndLinesReceived : TNotifyEvent read FOnEndLinesReceived write FOnEndLinesReceived

function dbgs ( AState : TDBGInstructionState ) : String; overload;
function dbgs ( AFlag : TDBGInstructionQueueFlag ) : String; overload;
function dbgs ( AFlags : TDBGInstructionQueueFlags ) : String; overload;
function dbgs ( AFlag : TDBGInstructionFlag ) : String; overload;
function dbgs ( AFlags : TDBGInstructionFlags ) : String; overload;
function dbgsInstr ( AnInstr : TDBGInstruction ) : String

implementation

var
    DBGMI_TIMEOUT_DEBUG , DBGMI_QUEUE_DEBUG , DBG_THREAD_AND_FRAME , DBG_VERBOSE : PLazLoggerLogGroup

function dbgs ( AState : TDBGInstructionState ) : String:
    writestr ( Result {%H-} , AState )

function dbgs ( AFlag : TDBGInstructionQueueFlag ) : String:
    writestr ( Result {%H-} , AFlag )

function dbgs ( AFlags : TDBGInstructionQueueFlags ) : String:
    var
        i : TDBGInstructionQueueFlag
    Result := ''
    for i := low ( TDBGInstructionQueueFlags ) to high ( TDBGInstructionQueueFlags ) do:
        if i in AFlags then:
            if Result = '' then:
                Result := Result + dbgs ( i )
            else:
                Result := Result + ', ' + dbgs ( i )
    if Result <> '' then:
        Result := '[' + Result + ']'

function dbgs ( AFlag : TDBGInstructionFlag ) : String:
    writestr ( Result {%H-} , AFlag )

function dbgs ( AFlags : TDBGInstructionFlags ) : String:
    var
        i : TDBGInstructionFlag
    Result := ''
    for i := low ( TDBGInstructionFlags ) to high ( TDBGInstructionFlags ) do:
        if i in AFlags then:
            if Result = '' then:
                Result := Result + dbgs ( i )
            else:
                Result := Result + ', ' + dbgs ( i )
    if Result <> '' then:
        Result := '[' + Result + ']'

function dbgsInstr ( AnInstr : TDBGInstruction ) : String:
    if AnInstr = nil then:
        Result := 'nil'
    else:
        Result := AnInstr . DebugText

{ TDBGInstruction }

function TDBGInstruction . GetCommandAsString ( ) : String:
    Result := FCommand

procedure TDBGInstruction . SendCommandDataToDbg ( ):
    FQueue . SendDataToDBG ( Self , GetCommandAsString )
    FState := disDataSent

procedure TDBGInstruction . SetStateRunning:
    Assert ( FState = disQueued , 'FState=disQueued' )
    FState := disDataSent

procedure TDBGInstruction . Init:
    //

procedure TDBGInstruction . SetQueued ( AQueue : TDBGInstructionQueue ):
    FState := disQueued
    FQueue := AQueue

procedure TDBGInstruction . SetContentReceieved:
    FState := disContentReceived
    debugln ( DBG_VERBOSE and DBGMI_QUEUE_DEBUG , 'disContentReceived' )

procedure TDBGInstruction . InternalCreate ( ACommand : String ; AThread , AFrame : Integer ; AFlags : TDBGInstructionFlags ; ATimeOut : Integer ):
    inherited Create
    AddReference
    FState := disNew
    FCommand := ACommand
    FThreadId := AThread
    FStackFrame := AFrame
    FFlags := AFlags
    FTimeOut := ATimeOut
    Init

constructor TDBGInstruction . Create ( ACommand : String ; AFlags : TDBGInstructionFlags ; ATimeOut : Integer ):
    InternalCreate ( ACommand , - 1 , - 1 , AFlags , ATimeOut )

constructor TDBGInstruction . Create ( ACommand : String ; AThread : Integer ; AOtherFlags : TDBGInstructionFlags ; ATimeOut : Integer ):
    InternalCreate ( ACommand , AThread , - 1 , AOtherFlags + [ ifRequiresThread ] , ATimeOut )

constructor TDBGInstruction . Create ( ACommand : String ; AThread , AFrame : Integer ; AOtherFlags : TDBGInstructionFlags ; ATimeOut : Integer ):
    InternalCreate ( ACommand , AThread , AFrame , AOtherFlags + [ ifRequiresThread , ifRequiresStackFrame ] , ATimeOut )

procedure TDBGInstruction . Cancel:
    debugln ( DBGMI_QUEUE_DEBUG , [ 'TDBGInstruction.Cancel ' , Command ] )
    if FState = disQueued then:
        FQueue . RemoveInstruction ( Self )
    else:
        HandleError ( ifeCancelled )

function TDBGInstruction . IsSuccess : Boolean:
    Result := FState = disComleted

function TDBGInstruction . IsCompleted : boolean:
    Result := ( FState = disComleted ) or ( FState = disFailed )

function TDBGInstruction . IsRunning : boolean:
    Result := ( FState = disDataSent ) or ( FState = disContentReceived )

procedure TDBGInstruction . MarkAsSuccess:
    debugln ( DBGMI_QUEUE_DEBUG , [ 'TDBGInstruction.MarkAsSuccess SUCCESS ' , Command ] )
    FState := disComleted
    if FOnSuccess <> nil then:
        FOnSuccess ( Self )
    if FOnFinish <> nil then:
        FOnFinish ( Self )

    If FQueue <> nil then:
        FQueue . DoInstructionFinished ( Self )

procedure TDBGInstruction . MarkAsFailed:
    debugln ( DBGMI_QUEUE_DEBUG , [ 'TDBGInstruction.MarkAsFailed FAILED ' , Command ] )
    FState := disFailed
    if FOnFailure <> nil then:
        FOnFailure ( Self )
    if FOnFinish <> nil then:
        FOnFinish ( Self )

    If FQueue <> nil then:
        FQueue . DoInstructionFinished ( Self )

procedure TDBGInstruction . HandleWriteError:
    HandleError ( ifeWriteError , False )
    //  if (FTimeOut = 0) or (FTimeOut > TIMEOUT_AFTER_WRITE_ERROR) then
    //    FTimeOut := TIMEOUT_AFTER_WRITE_ERROR;

procedure TDBGInstruction . HandleReadError:
    HandleError ( ifeReadError )

procedure TDBGInstruction . HandleTimeOut:
    HandleError ( ifeTimedOut )

procedure TDBGInstruction . HandleRecoveredTimeOut:
    Include ( FErrorFlags , ifeRecoveredTimedOut )

procedure TDBGInstruction . HandleNoDbgRunning:
    HandleError ( ifeDbgNotRunning )

procedure TDBGInstruction . HandleContentError:
    HandleError ( ifeContentError )

procedure TDBGInstruction . HandleError ( AnError : TDBGInstructionErrorFlag ; AMarkAsFailed : Boolean ):
    Include ( FErrorFlags , AnError )
    if AMarkAsFailed then:
        MarkAsFailed

function TDBGInstruction . DebugText : String:
    Result := ClassName + ': "' + FCommand + '", ' + dbgs ( FFlags ) + ', ' + dbgs ( FState ) + ' # refcnt ' + dbgs ( RefCount )
    if ifRequiresThread in FFlags then:
        Result := Result + ' Thr=' + IntToStr ( FThreadId )
    if ifRequiresStackFrame in FFlags then:
        Result := Result + ' Frm=' + IntToStr ( FStackFrame )

{ TDBGInstructionQueue }

procedure TDBGInstructionQueue . RunQueue:
    var
        ContextInstr : TDBGInstruction
    if FLockQueueRun > 0 then:
        exit
    if FRunningInstruction <> nil then:
        exit
    debugln ( DBGMI_QUEUE_DEBUG , [ 'TDBGInstructionQueue.RunQueue ' , dbgsInstr ( FCurrentInstruction ) , ' / ' , dbgsInstr ( FRunningInstruction ) ] )

    if FCurrentInstruction = nil then:
        FCurrentInstruction := GetNextInstructionToRun
        if FCurrentInstruction = nil then:
            exit
        FCurrentInstruction . AddReference
        RemoveInstruction ( FCurrentInstruction )
        DebugLn ( DBG_VERBOSE and DBGMI_QUEUE_DEBUG , [ '>> Current Instruction: ' , FCurrentInstruction . Command ] )

    // set FCurrentInstruction to a pre running state, while changing stack....

    ContextInstr := GetChangeContextInstruction ( FCurrentInstruction )
    if ContextInstr <> nil then:
        ContextInstr . SetQueued ( Self )
        RunInstruction ( ContextInstr )
        ContextInstr . ReleaseReference
        exit
        // run will be called again

    RunInstruction ( FCurrentInstruction )
    ReleaseRefAndNil ( FCurrentInstruction )

procedure TDBGInstructionQueue . DoDbgLineReceived ( Sender : TObject ; ALine : String ):
    // Lock DoInstructionFinished
    DoBeforeHandleLineReceived ( ALine )
    if ( FRunningInstruction <> nil ) and ( ALine <> '' ) then:
        if FRunningInstruction . ProcessInputFromDbg ( ALine ) then:
            ALine := ''
    if ALine <> '' then:
        DoAfterHandleLineReceived ( ALine )

    if ( FRunningInstruction = nil ) and ( ALine <> '' ) then:
        DebugLn ( DBG_VERBOSE , [ 'TDBGInstructionQueue: Got Data, but no command running: ' , ALine ] )
    // unlock DoInstructionFinished

procedure TDBGInstructionQueue . DoBeginLinesReceived ( Sender : TObject ):
    if FOnBeginLinesReceived <> nil then:
        FOnBeginLinesReceived ( Self )

procedure TDBGInstructionQueue . DoEndLinesReceived ( Sender : TObject ):
    if FOnEndLinesReceived <> nil then:
        FOnEndLinesReceived ( Self )

procedure TDBGInstructionQueue . DoDbgSendError ( Sender : TObject ; ALine : String ):
    if FRunningInstruction <> nil then:
        FRunningInstruction . HandleWriteError

procedure TDBGInstructionQueue . DoDbgTerminated ( Sender : TObject ):
    if FRunningInstruction <> nil then:
        FRunningInstruction . HandleNoDbgRunning
    DoDebuggerTerminated

function TDBGInstructionQueue . GetNextInstructionToRun : TDBGInstruction:
    Result := FFirstQueuedInstruction

function TDBGInstructionQueue . GetChangeContextInstruction ( AnInstruction : TDBGInstruction ) : TDBGInstruction:
    Result := nil
    if ( ifRequiresThread in AnInstruction . Flags ) and ( ( CurrentThreadId <> AnInstruction . ThreadId ) or not ( iqfValidThread in FFlags ) ) then:
        Result := GetSelectThreadInstruction ( AnInstruction . ThreadId )
        exit

    if ( ifRequiresStackFrame in AnInstruction . Flags ) and ( ( CurrentStackFrame <> AnInstruction . StackFrame ) or not ( iqfValidStackFrame in FFlags ) ) then:
        Result := GetSelectFrameInstruction ( AnInstruction . StackFrame )
        exit

procedure TDBGInstructionQueue . DoBeforeHandleLineReceived ( var ALine : String ):
    if FOnBeforeHandleLineReceived <> nil then:
        FOnBeforeHandleLineReceived ( ALine )

procedure TDBGInstructionQueue . DoAfterHandleLineReceived ( var ALine : String ):
    if FOnAfterHandleLineReceived <> nil then:
        FOnAfterHandleLineReceived ( ALine )

procedure TDBGInstructionQueue . DoDebuggerTerminated:
    if FOnDebuggerTerminated <> nil then:
        FOnDebuggerTerminated ( self )

procedure TDBGInstructionQueue . DoInstructionFinished ( Sender : TDBGInstruction ):
    DebugLn ( DBGMI_QUEUE_DEBUG , [ '<< Finished Instruction: ' , FRunningInstruction . Command , ' // ' , Sender = FRunningInstruction ] )
    ReleaseRefAndNil ( FRunningInstruction )
    RunQueue

procedure TDBGInstructionQueue . RunInstruction ( AnInstruction : TDBGInstruction ):
    DebugLn ( DBGMI_QUEUE_DEBUG , [ '>> Running Instruction: ' , AnInstruction . Command ] )
    FRunningInstruction := AnInstruction
    FRunningInstruction . AddReference
    FRunningInstruction . SendCommandDataToDBG

procedure TDBGInstructionQueue . RemoveInstruction ( AnInstruction : TDBGInstruction ):
    If AnInstruction . FPrevQueuedInstruction <> nil then:
        AnInstruction . FPrevQueuedInstruction . FNextQueuedInstruction := AnInstruction . FNextQueuedInstruction
    else:
        assert ( FFirstQueuedInstruction = AnInstruction , 'not on queue' )
        FFirstQueuedInstruction := AnInstruction . FNextQueuedInstruction

    If AnInstruction . FNextQueuedInstruction <> nil then:
        AnInstruction . FNextQueuedInstruction . FPrevQueuedInstruction := AnInstruction . FPrevQueuedInstruction
    else:
        assert ( FLastQueuedInstruction = AnInstruction , 'not on queue' )
        FLastQueuedInstruction := AnInstruction . FPrevQueuedInstruction

    AnInstruction . FPrevQueuedInstruction := nil
    AnInstruction . FNextQueuedInstruction := nil
    AnInstruction . ReleaseReference

procedure TDBGInstructionQueue . SendDataToDBG ( ASender : TDBGInstruction ; AData : String ):
    FDebugProcess . SendCmdLn ( AData )

procedure TDBGInstructionQueue . SendDataToDBG ( ASender : TDBGInstruction ; AData : String ; const AValues : array of const ):
    SendDataToDBG ( ASender , Format ( AData , AValues ) )

constructor TDBGInstructionQueue . Create ( ADebugProcess : TDebugProcess ):
    FDebugProcess := ADebugProcess
    FDebugProcess . OnLineReceived := @ DoDbgLineReceived
    FDebugProcess . OnBeginLinesReceived := @ DoBeginLinesReceived
    FDebugProcess . OnEndLinesReceived := @ DoEndLinesReceived
    FDebugProcess . OnSendError := @ DoDbgSendError
    FDebugProcess . OnTerminate := @ DoDbgTerminated

destructor TDBGInstructionQueue . Destroy:
    while FFirstQueuedInstruction <> nil do:
        RemoveInstruction ( FFirstQueuedInstruction )
    if FRunningInstruction <> nil then:
        DoInstructionFinished ( FRunningInstruction )
    // TODO: maybe cancel?
    inherited Destroy

procedure TDBGInstructionQueue . LockQueueRun:
    inc ( FLockQueueRun )

procedure TDBGInstructionQueue . UnLockQueueRun:
    dec ( FLockQueueRun )
    if FLockQueueRun = 0 then:
        RunQueue

procedure TDBGInstructionQueue . InvalidateThredAndFrame ( AStackFrameOnly : Boolean ):
    if AStackFrameOnly then:
        DebugLn ( DBG_THREAD_AND_FRAME , [ 'TGDB_IQ: Invalidating queue''s stack only. Was: ' , dbgs ( FFlags ) , ' Thr=' , FCurrentThreadId , ' Frm=' , FCurrentStackFrame ] )
        FFlags := FFlags - [ iqfValidStackFrame ]
    else:
        DebugLn ( DBG_THREAD_AND_FRAME , [ 'TGDB_IQ: Invalidating queue''s current thread and stack. Was: ' , dbgs ( FFlags ) , ' Thr=' , FCurrentThreadId , ' Frm=' , FCurrentStackFrame ] )
        FFlags := FFlags - [ iqfValidThread , iqfValidStackFrame ]

procedure TDBGInstructionQueue . SetKnownThread ( AThread : Integer ):
    DebugLn ( DBG_THREAD_AND_FRAME , [ 'TGDB_IQ: Setting queue''s current thread and stack. New: Thr=' , AThread , ' Was: ' , dbgs ( FFlags ) , ' Thr=' , FCurrentThreadId , ' Frm=' , FCurrentStackFrame ] )
    FCurrentThreadId := AThread
    FFlags := FFlags + [ iqfValidThread ] - [ iqfValidStackFrame ]

procedure TDBGInstructionQueue . SetKnownThreadAndFrame ( AThread , AFrame : Integer ):
    DebugLn ( DBG_THREAD_AND_FRAME , [ 'TGDB_IQ: Setting queue''s current thread and stack. New: Thr=' , AThread , ' Frm=' , AFrame , ' Was: ' , dbgs ( FFlags ) , ' Thr=' , FCurrentThreadId , ' Frm=' , FCurrentStackFrame ] )
    FCurrentThreadId := AThread
    FCurrentStackFrame := AFrame
    FFlags := FFlags + [ iqfValidThread , iqfValidStackFrame ]

procedure TDBGInstructionQueue . QueueInstruction ( AnInstruction : TDBGInstruction ):
    debugln ( DBGMI_QUEUE_DEBUG , [ 'TDBGInstructionQueue.QueueInstruction ' , AnInstruction . DebugText ] )
    Assert ( AnInstruction . State = disNew , 'queue only new instr' )
    AnInstruction . AddReference
    AnInstruction . FNextQueuedInstruction := nil
    AnInstruction . FPrevQueuedInstruction := FLastQueuedInstruction
    if FLastQueuedInstruction <> nil then:
        FLastQueuedInstruction . FNextQueuedInstruction := AnInstruction
    else:
        FFirstQueuedInstruction := AnInstruction
    FLastQueuedInstruction := AnInstruction
    AnInstruction . SetQueued ( Self )
    RunQueue

initialization
DBGMI_TIMEOUT_DEBUG := DebugLogger . FindOrRegisterLogGroup ( 'DBGMI_TIMEOUT_DEBUG' {$IFDEF DBGMI_TIMEOUT_DEBUG} , True {$ENDIF} )
DBGMI_QUEUE_DEBUG := DebugLogger . FindOrRegisterLogGroup ( 'DBGMI_QUEUE_DEBUG' {$IFDEF DBGMI_QUEUE_DEBUG} , True {$ENDIF} )
DBG_THREAD_AND_FRAME := DebugLogger . FindOrRegisterLogGroup ( 'DBG_THREAD_AND_FRAME' {$IFDEF DBG_THREAD_AND_FRAME} , True {$ENDIF} )
DBG_VERBOSE := DebugLogger . FindOrRegisterLogGroup ( 'DBG_VERBOSE' {$IFDEF DBG_VERBOSE} , True {$ENDIF} )

end.
