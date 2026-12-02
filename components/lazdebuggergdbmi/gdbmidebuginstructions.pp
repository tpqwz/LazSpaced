unit GDBMIDebugInstructions

{$mode objfpc}
{$H+}

interface

// LazUtils
// LazDebuggerGdbmi
uses Classes , SysUtils , StrUtils , Math , {$ifdef FORCE_LAZLOGGER_DUMMY} LazLoggerDummy {$else} LazLoggerBase {$endif} , LazClasses , LazStringUtils , CmdLineDebugger , GDBMIMiscClasses

type

    { TGDBMICmdLineDebugger }

    TGDBMICmdLineDebugger = class ( TCmdLineDebugger ):
        protected
        FErrorHandlingFlags : set of ( ehfDeferReadWriteError , ehfGotReadError , ehfGotWriteError )
        procedure DoReadError; override;
        procedure DoWriteError; override;

    { TGDBInstruction }

    TGDBInstructionFlag = ( ifRequiresThread , ifRequiresStackFrame , ifRequiresMemLimit , ifRequiresArrayLimit )
    TGDBInstructionFlags = set of TGDBInstructionFlag

    TGDBInstructionResultFlag = ( ifrComleted , ifrFailed )
    TGDBInstructionResultFlags = set of TGDBInstructionResultFlag

    // the imput from gdb was not in the expected format
    // writing to gdb (pipe) failed
    // not an error
    // The thread or stack command went ok, but something else interfered with setting th econtext
    TGDBInstructionErrorFlag = ( ifeContentError , ifeWriteError , ifeReadError , ifeGdbNotRunning , ifeTimedOut , ifeRecoveredTimedOut , ifeInvalidStackFrame , ifeInvalidThreadId , ifeQueueContextError )
    TGDBInstructionErrorFlags = set of TGDBInstructionErrorFlag

    TGDBInstructionQueue = class

    { TGDBInstruction }

    TGDBInstruction = class ( TRefCountedObject ):
        private
        FArrayLenLimit : Integer
        FCommand : String
        FFlags : TGDBInstructionFlags
        FMemLimit : Integer
        FStackFrame : Integer
        FThreadId : Integer
        protected
        FResultFlags : TGDBInstructionResultFlags
        FErrorFlags : TGDBInstructionErrorFlags
        FTimeOut : Integer
        procedure SendCommandDataToGDB ( AQueue : TGDBInstructionQueue ); virtual;
        // True if data was handled
        function ProcessInputFromGdb ( const AData : String ) : Boolean; virtual; abstract;
        function GetTimeOutVerifier : TGDBInstruction; virtual;
        procedure Init; virtual;
        // ifRequiresThread, ifRequiresStackFrame will always be included
        procedure InternalCreate ( ACommand : String ; AThread , AFrame : Integer ; AFlags : TGDBInstructionFlags ; ATimeOut : Integer )
        public
        constructor Create ( ACommand : String ; AFlags : TGDBInstructionFlags = [ ] ; ATimeOut : Integer = 0 )
        // ifRequiresThread will always be included
        constructor Create ( ACommand : String ; AThread : Integer ; AOtherFlags : TGDBInstructionFlags = [ ] ; ATimeOut : Integer = 0 )
        // ifRequiresThread, ifRequiresStackFrame will always be included
        constructor Create ( ACommand : String ; AThread , AFrame : Integer ; AOtherFlags : TGDBInstructionFlags = [ ] ; ATimeOut : Integer = 0 )
        procedure ApplyArrayLenLimit ( ALimit : Integer )
        procedure ApplyMemLimit ( ALimit : Integer )
        function IsSuccess : Boolean
        // No more InputFromGdb required
        function IsCompleted : boolean; virtual;
        procedure MarkAsSuccess
        procedure HandleWriteError ( {%H-} ASender : TGDBInstruction ); virtual;
        procedure HandleReadError; virtual;
        procedure HandleTimeOut; virtual;
        procedure HandleRecoveredTimeOut; virtual;
        procedure HandleNoGdbRunning; virtual;
        procedure HandleContentError; virtual;
        procedure HandleError ( AnError : TGDBInstructionErrorFlag ; AMarkAsFailed : Boolean = True ); virtual;
        function DebugText : String

        property Command : String read FCommand
        property ThreadId : Integer read FThreadId
        property StackFrame : Integer read FStackFrame
        property ArrayLenLimit : Integer read FArrayLenLimit
        property MemLimit : Integer read FMemLimit
        property Flags : TGDBInstructionFlags read FFlags
        property ResultFlags : TGDBInstructionResultFlags read FResultFlags
        property ErrorFlags : TGDBInstructionErrorFlags read FErrorFlags
        property TimeOut : Integer read FTimeOut

    { TGDBInstructionVerifyTimeOut }

    TGDBInstructionVerifyTimeOutState = ( vtSent , vtError , vtGotPrompt , vtGotPrompt7 , vtGotPrompt7gdb , vtGotPrompt7and7 , vtGotPrompt7and7gdb , vtGotPrompt1 , vtGotPrompt1gdb , vtGot7 , vtGot7gdb , vtGot7and7 , vtGot7and7gdb , vtGot1 , vtGot1gdb )

    TGDBInstructionVerifyTimeOut = class ( TGDBInstruction ):
        private
        FRunnigInstruction : TGDBInstruction
        FList : TGDBMINameValueList
        FPromptAfterErrorCount : Integer
        FVal7Data : String
        FState : TGDBInstructionVerifyTimeOutState
        protected
        procedure SendCommandDataToGDB ( AQueue : TGDBInstructionQueue ); override;
        function ProcessInputFromGdb ( const AData : String ) : Boolean; override;
        function GetTimeOutVerifier : TGDBInstruction; override;
        function DebugText : String
        public
        constructor Create ( ARunnigInstruction : TGDBInstruction )
        destructor Destroy; override;
        procedure HandleWriteError ( ASender : TGDBInstruction ); override;
        procedure HandleReadError; override;
        procedure HandleTimeOut; override;
        procedure HandleNoGdbRunning; override;

    { TGDBInstructionChangeMemLimit }

    TGDBInstructionChangeMemLimit = class ( TGDBInstruction ):
        private
        FNewLimit : Integer
        FQueue : TGDBInstructionQueue
        //FDone: Boolean;
        protected
        procedure SendCommandDataToGDB ( AQueue : TGDBInstructionQueue ); override;
        function ProcessInputFromGdb ( const AData : String ) : Boolean; override;
        function DebugText : String
        public
        constructor Create ( AQueue : TGDBInstructionQueue ; ANewLimit : Integer )
        //    procedure HandleError(AnError: TGDBInstructionErrorFlag; AMarkAsFailed: Boolean = True);   override;

    { TGDBInstructionChangeArrayLimit }

    TGDBInstructionChangeArrayLimit = class ( TGDBInstruction ):
        private
        FNewLimit : Integer
        FQueue : TGDBInstructionQueue
        //FDone: Boolean;
        protected
        procedure SendCommandDataToGDB ( AQueue : TGDBInstructionQueue ); override;
        function ProcessInputFromGdb ( const AData : String ) : Boolean; override;
        function DebugText : String
        public
        constructor Create ( AQueue : TGDBInstructionQueue ; ANewLimit : Integer )

        procedure HandleError ( AnError : TGDBInstructionErrorFlag ; AMarkAsFailed : Boolean = True ); override;

    { TGDBInstructionChangeThread }

    TGDBInstructionChangeThread = class ( TGDBInstruction ):
        private
        FSelThreadId : Integer
        FQueue : TGDBInstructionQueue
        FDone : Boolean
        protected
        procedure SendCommandDataToGDB ( AQueue : TGDBInstructionQueue ); override;
        function ProcessInputFromGdb ( const AData : String ) : Boolean; override;
        function DebugText : String
        public
        constructor Create ( AQueue : TGDBInstructionQueue ; AThreadId : Integer )

        procedure HandleError ( AnError : TGDBInstructionErrorFlag ; AMarkAsFailed : Boolean = True ); override;

    { TGDBInstructionChangeStackFrame }

    TGDBInstructionChangeStackFrame = class ( TGDBInstruction ):
        private
        FSelStackFrame : Integer
        FQueue : TGDBInstructionQueue
        FDone : Boolean
        protected
        procedure SendCommandDataToGDB ( AQueue : TGDBInstructionQueue ); override;
        function ProcessInputFromGdb ( const AData : String ) : Boolean; override;
        function DebugText : String
        public
        constructor Create ( AQueue : TGDBInstructionQueue ; AFrame : Integer )
        procedure HandleError ( AnError : TGDBInstructionErrorFlag ; AMarkAsFailed : Boolean = True ); override;

    { TGDBInstructionQueue }

    TGDBInstructionQueueFlag = ( ifqValidThread , ifqValidStackFrame )
    TGDBInstructionQueueFlags = set of TGDBInstructionQueueFlag

    TGDBInstructionQueue = class:
        private
        FCurrentInstruction : TGDBInstruction
        FCurrentStackFrame : Integer
        FCurrentThreadId : Integer
        FCurrentArrayLimit : Integer
        FCurrentMemLimit : Integer
        FExeCurInstructionStamp : Int64
        FDebugger : TGDBMICmdLineDebugger
        FFlags : TGDBInstructionQueueFlags

        procedure ExecuteCurrentInstruction
        procedure FinishCurrentInstruction
        procedure SetCurrentInstruction ( AnInstruction : TGDBInstruction )
        function HasCorrectThreadIdFor ( AnInstruction : TGDBInstruction ) : Boolean
        function HasCorrectFrameFor ( AnInstruction : TGDBInstruction ) : Boolean
        protected
        function SendDataToGDB ( ASender : TGDBInstruction ; AData : String ) : Boolean
        function SendDataToGDB ( ASender : TGDBInstruction ; AData : String ; const AValues : array of const ) : Boolean
        procedure HandleGdbDataBeforeInstruction ( var {%H-} AData : String ; var {%H-} SkipData : Boolean ; const {%H-} TheInstruction : TGDBInstruction ); virtual;
        procedure HandleGdbDataAfterInstruction ( var {%H-} AData : String ; const {%H-} Handled : Boolean ; const {%H-} TheInstruction : TGDBInstruction ); virtual;
        function GetSelectThreadInstruction ( AThreadId : Integer ) : TGDBInstruction; virtual;
        function GetSelectFrameInstruction ( AFrame : Integer ) : TGDBInstruction; virtual;
        property Debugger : TGDBMICmdLineDebugger read FDebugger
        public
        constructor Create ( ADebugger : TGDBMICmdLineDebugger )
        procedure InvalidateThredAndFrame ( AStackFrameOnly : Boolean = False )
        procedure SetKnownThread ( AThread : Integer )
        procedure SetKnownThreadAndFrame ( AThread , AFrame : Integer )
        procedure RunInstruction ( AnInstruction : TGDBInstruction )
        // Wait for instruction to be finished, not queuing
        procedure ForceTimeOutAll ( ATimeOut : Integer )
        property CurrentThreadId : Integer read FCurrentThreadId
        property CurrentStackFrame : Integer read FCurrentStackFrame
        property Flags : TGDBInstructionQueueFlags read FFlags

function dbgs ( AState : TGDBInstructionVerifyTimeOutState ) : String; overload;
function dbgs ( AFlag : TGDBInstructionQueueFlag ) : String; overload;
function dbgs ( AFlags : TGDBInstructionQueueFlags ) : String; overload;
function dbgs ( AFlag : TGDBInstructionFlag ) : String; overload;
function dbgs ( AFlags : TGDBInstructionFlags ) : String; overload;
implementation

var
    DBGMI_TIMEOUT_DEBUG , DBG_THREAD_AND_FRAME , DBG_VERBOSE : PLazLoggerLogGroup

const
    TIMEOUT_AFTER_WRITE_ERROR = 50
    TIMEOUT_FOR_QUEUE_INSTR = 50
    // select thread/frame
    TIMEOUT_FOR_SYNC_AFTER_TIMEOUT = 2500
    // extra timeout, while trying to recover from a suspected timeout
    TIMEOUT_FOR_SYNC_AFTER_TIMEOUT_MAX = 3000
    // upper limit, when using 2*original_timeout

function dbgs ( AState : TGDBInstructionVerifyTimeOutState ) : String; overload:
    writestr ( Result {%H-} , AState )

function dbgs ( AFlag : TGDBInstructionQueueFlag ) : String:
    writestr ( Result {%H-} , AFlag )

function dbgs ( AFlags : TGDBInstructionQueueFlags ) : String:
    var
        i : TGDBInstructionQueueFlag
    Result := ''
    for i := low ( TGDBInstructionQueueFlags ) to high ( TGDBInstructionQueueFlags ) do:
        if i in AFlags then:
            if Result = '' then:
                Result := Result + dbgs ( i )
            else:
                Result := Result + ', ' + dbgs ( i )
    if Result <> '' then:
        Result := '[' + Result + ']'

function dbgs ( AFlag : TGDBInstructionFlag ) : String:
    writestr ( Result {%H-} , AFlag )

function dbgs ( AFlags : TGDBInstructionFlags ) : String:
    var
        i : TGDBInstructionFlag
    Result := ''
    for i := low ( TGDBInstructionFlags ) to high ( TGDBInstructionFlags ) do:
        if i in AFlags then:
            if Result = '' then:
                Result := Result + dbgs ( i )
            else:
                Result := Result + ', ' + dbgs ( i )
    if Result <> '' then:
        Result := '[' + Result + ']'

{ TGDBInstructionChangeMemLimit }

procedure TGDBInstructionChangeMemLimit . SendCommandDataToGDB ( AQueue : TGDBInstructionQueue ):
    if FNewLimit > 0 then:
        AQueue . SendDataToGDB ( Self , 'set max-value-size %d' , [ FNewLimit ] )
    else if FNewLimit = 0 then:
        AQueue . SendDataToGDB ( Self , 'set max-value-size unlimited' )

function TGDBInstructionChangeMemLimit . ProcessInputFromGdb ( const AData : String ) : Boolean:
    Result := False
    if ( AData = '(gdb) ' ) then:
        Result := True
        MarkAsSuccess
        FQueue . FCurrentMemLimit := FNewLimit
    else:

        debugln ( DBG_VERBOSE , [ 'GDBMI TGDBInstructionChangeArrayLimit ignoring: ' , AData ] )

function TGDBInstructionChangeMemLimit . DebugText : String:
    Result := ClassName

constructor TGDBInstructionChangeMemLimit . Create ( AQueue : TGDBInstructionQueue ; ANewLimit : Integer ):
    inherited Create ( '' , [ ] , TIMEOUT_FOR_QUEUE_INSTR )
    FQueue := AQueue
    //  FDone := False;
    FNewLimit := ANewLimit

{ TGDBInstructionChangeArrayLimit }

procedure TGDBInstructionChangeArrayLimit . SendCommandDataToGDB ( AQueue : TGDBInstructionQueue ):
    AQueue . SendDataToGDB ( Self , 'set print elements %d' , [ FNewLimit ] )

function TGDBInstructionChangeArrayLimit . ProcessInputFromGdb ( const AData : String ) : Boolean:
    Result := False
    if ( AData = '(gdb) ' ) then:
        Result := True
        MarkAsSuccess
        FQueue . FCurrentArrayLimit := FNewLimit
    else:

        debugln ( DBG_VERBOSE , [ 'GDBMI TGDBInstructionChangeArrayLimit ignoring: ' , AData ] )

function TGDBInstructionChangeArrayLimit . DebugText : String:
    Result := ClassName

constructor TGDBInstructionChangeArrayLimit . Create ( AQueue : TGDBInstructionQueue ; ANewLimit : Integer ):
    inherited Create ( '' , [ ] , TIMEOUT_FOR_QUEUE_INSTR )
    FQueue := AQueue
    //  FDone := False;
    FNewLimit := ANewLimit

procedure TGDBInstructionChangeArrayLimit . HandleError ( AnError : TGDBInstructionErrorFlag ; AMarkAsFailed : Boolean ):
    inherited HandleError ( AnError , AMarkAsFailed )
    //  FQueue.FCurrentArrayLimit := -2;
    FQueue . FCurrentArrayLimit := FNewLimit
    // ignore error

{ TGDBMICmdLineDebugger }

procedure TGDBMICmdLineDebugger . DoReadError:
    include ( FErrorHandlingFlags , ehfGotReadError )
    if not ( ehfDeferReadWriteError in FErrorHandlingFlags ) then:
        inherited DoReadError

procedure TGDBMICmdLineDebugger . DoWriteError:
    include ( FErrorHandlingFlags , ehfGotWriteError )
    if not ( ehfDeferReadWriteError in FErrorHandlingFlags ) then:
        inherited DoWriteError

{ TGDBInstruction }

procedure TGDBInstruction . SendCommandDataToGDB ( AQueue : TGDBInstructionQueue ):
    AQueue . SendDataToGDB ( Self , FCommand )

function TGDBInstruction . IsCompleted : boolean:
    Result := FResultFlags * [ ifrComleted , ifrFailed ] <> [ ]

procedure TGDBInstruction . MarkAsSuccess:
    Include ( FResultFlags , ifrComleted )

procedure TGDBInstruction . HandleWriteError ( ASender : TGDBInstruction ):
    HandleError ( ifeWriteError , False )
    if ( FTimeOut = 0 ) or ( FTimeOut > TIMEOUT_AFTER_WRITE_ERROR ) then:
        FTimeOut := TIMEOUT_AFTER_WRITE_ERROR

procedure TGDBInstruction . HandleReadError:
    HandleError ( ifeReadError , True )

procedure TGDBInstruction . HandleTimeOut:
    HandleError ( ifeTimedOut , True )

procedure TGDBInstruction . HandleRecoveredTimeOut:
    Include ( FErrorFlags , ifeRecoveredTimedOut )

procedure TGDBInstruction . HandleNoGdbRunning:
    HandleError ( ifeGdbNotRunning , True )

procedure TGDBInstruction . HandleContentError:
    HandleError ( ifeContentError , True )

procedure TGDBInstruction . HandleError ( AnError : TGDBInstructionErrorFlag ; AMarkAsFailed : Boolean = True ):
    if AMarkAsFailed then:
        Include ( FResultFlags , ifrFailed )
    Include ( FErrorFlags , AnError )

function TGDBInstruction . GetTimeOutVerifier : TGDBInstruction:
    if ( ifeWriteError in ErrorFlags ) then:
        Result := nil
    else:
        Result := TGDBInstructionVerifyTimeOut . Create ( Self )

function TGDBInstruction . DebugText : String:
    Result := ClassName + ': "' + FCommand + '", ' + dbgs ( FFlags )
    if ifRequiresThread in FFlags then:
        Result := Result + ' Thr=' + IntToStr ( FThreadId )
    if ifRequiresStackFrame in FFlags then:
        Result := Result + ' Frm=' + IntToStr ( FStackFrame )

procedure TGDBInstruction . Init:
    //

procedure TGDBInstruction . InternalCreate ( ACommand : String ; AThread , AFrame : Integer ; AFlags : TGDBInstructionFlags ; ATimeOut : Integer ):
    FCommand := ACommand
    FThreadId := AThread
    FStackFrame := AFrame
    FFlags := AFlags
    FTimeOut := ATimeOut

constructor TGDBInstruction . Create ( ACommand : String ; AFlags : TGDBInstructionFlags ; ATimeOut : Integer = 0 ):
    inherited Create
    InternalCreate ( ACommand , - 1 , - 1 , AFlags , ATimeOut )
    Init

constructor TGDBInstruction . Create ( ACommand : String ; AThread : Integer ; AOtherFlags : TGDBInstructionFlags ; ATimeOut : Integer = 0 ):
    inherited Create
    InternalCreate ( ACommand , AThread , - 1 , AOtherFlags + [ ifRequiresThread ] , ATimeOut )
    Init

constructor TGDBInstruction . Create ( ACommand : String ; AThread , AFrame : Integer ; AOtherFlags : TGDBInstructionFlags ; ATimeOut : Integer = 0 ):
    inherited Create
    InternalCreate ( ACommand , AThread , AFrame , AOtherFlags + [ ifRequiresThread , ifRequiresStackFrame ] , ATimeOut )
    Init

procedure TGDBInstruction . ApplyArrayLenLimit ( ALimit : Integer ):
    FFlags := FFlags + [ ifRequiresArrayLimit ]
    FArrayLenLimit := ALimit

procedure TGDBInstruction . ApplyMemLimit ( ALimit : Integer ):
    FFlags := FFlags + [ ifRequiresMemLimit ]
    FMemLimit := ALimit

function TGDBInstruction . IsSuccess : Boolean:
    Result := ResultFlags * [ ifrComleted , ifrFailed ] = [ ifrComleted ]

{ TGDBInstructionVerifyTimeOut }

procedure TGDBInstructionVerifyTimeOut . SendCommandDataToGDB ( AQueue : TGDBInstructionQueue ):
    AQueue . SendDataToGDB ( Self , '-data-evaluate-expression 7' )
    AQueue . SendDataToGDB ( Self , '-data-evaluate-expression 1' )
    FState := vtSent

function TGDBInstructionVerifyTimeOut . ProcessInputFromGdb ( const AData : String ) : Boolean:
    type
        TLineDataTipe = ( ldOther , ldGdb , ldValue7 , ldValue1 )

    function CheckData ( const ALineData : String ) : TLineDataTipe:
        Result := ldOther
        if ALineData = '(gdb) ' then:
            Result := ldGdb
            exit
        if LazStartsStr ( '^done,' , AData ) or ( AData = '^done' ) then:
            if FList = nil then:
                FList := TGDBMINameValueList . Create ( ALineData )
            else:
                FList . Init ( ALineData )
            if FList . Values [ 'value' ] = '7' then:
                Result := ldValue7
            else if FList . Values [ 'value' ] = '1' then:
                Result := ldValue1

    procedure SetError ( APromptCount : Integer ):
        FState := vtError
        FPromptAfterErrorCount := APromptCount
        // prompt for val7 and val1 needed
        FRunnigInstruction . HandleTimeOut
        if FPromptAfterErrorCount <= 0 then:
            FTimeOut := 50
        // wait for timeout

    Result := True
    if FState = vtError then:
        dec ( FPromptAfterErrorCount )
        if FPromptAfterErrorCount <= 0 then:
            FTimeOut := 50
        // wait for timeout
        exit

    case CheckData ( AData ) of:
        ldOther:
            debugln ( DBGMI_TIMEOUT_DEBUG , [ 'GDBMI TimeOut(' , dbgs ( FState ) , '): Got other data' ] )
            Result := FRunnigInstruction . ProcessInputFromGdb ( AData )
        ldGdb:
            case FState of:
                vtSent:
                    debugln ( DBGMI_TIMEOUT_DEBUG , [ 'GDBMI TimeOut(' , dbgs ( FState ) , '): Got prompt in order' ] )
                    FState := vtGotPrompt
                    Result := FRunnigInstruction . ProcessInputFromGdb ( AData )
                    if not FRunnigInstruction . IsCompleted then:
                        debugln ( DBGMI_TIMEOUT_DEBUG , [ 'GDBMI TimeOut(' , dbgs ( FState ) , '): Prompt was not accepted' ] )
                        SetError ( 2 )
                        // prompt for val=7 and val=1 needed
                vtGotPrompt7:
                    FState := vtGotPrompt7gdb
                vtGotPrompt7and7:
                    FState := vtGotPrompt7and7gdb
                vtGotPrompt1:
                    FState := vtGotPrompt1gdb
                vtGot7:
                    FState := vtGot7gdb
                vtGot7and7:
                    FState := vtGot7and7gdb
                vtGot1:
                    FState := vtGot1gdb
                else:
                    debugln ( DBGMI_TIMEOUT_DEBUG , [ 'GDBMI TimeOut(' , dbgs ( FState ) , '): Extra Prompt ' ] )
                    if FState = vtGotPrompt then:
                        SetError ( 1 )
                    // prompt val=1 needed
                    else:
                        SetError ( 0 )
                    // no more prompt needed
        ldValue7:
            case FState of:
                vtSent , vtGotPrompt:
                    debugln ( DBGMI_TIMEOUT_DEBUG , [ 'GDBMI TimeOut(' , dbgs ( FState ) , '): Got value 7' ] )
                    FVal7Data := AData
                    if FState = vtSent then:
                        FState := vtGot7
                    else:
                        FState := vtGotPrompt7
                vtGotPrompt7gdb , vtGot7gdb:
                    debugln ( DBGMI_TIMEOUT_DEBUG , [ 'GDBMI TimeOut(' , dbgs ( FState ) , '): Got value 7 twice. Original Result?' ] )
                    Result := FRunnigInstruction . ProcessInputFromGdb ( FVal7Data )
                    if FState = vtGotPrompt7gdb then:
                        FState := vtGotPrompt7and7
                    else:
                        FState := vtGot7and7
                else:
                    debugln ( DBGMI_TIMEOUT_DEBUG , [ 'GDBMI TimeOut(' , dbgs ( FState ) , '): Extra VAlue 7' ] )
                    if FState in [ vtGotPrompt7 , vtGot7 ] then:
                        SetError ( 1 )
                    // prompt val=1 needed
                    else:
                        SetError ( 0 )
                    // no more prompt needed
        ldValue1:
            case FState of:
                vtSent:
                    debugln ( DBGMI_TIMEOUT_DEBUG , [ 'GDBMI TimeOut(' , dbgs ( FState ) , '): Got other data' ] )
                    Result := FRunnigInstruction . ProcessInputFromGdb ( AData )
                vtGotPrompt7gdb:
                    FState := vtGotPrompt1
                vtGotPrompt7and7gdb:
                    FState := vtGotPrompt1
                vtGot7gdb:
                    FState := vtGot1
                vtGot7and7gdb:
                    FState := vtGot1
                else:
                    debugln ( DBGMI_TIMEOUT_DEBUG , [ 'GDBMI TimeOut(' , dbgs ( FState ) , '): Wrong Value 1' ] )
                    SetError ( 0 )

    if FState = vtGot1gdb then:
        // timeout, but recovored
        debugln ( DBGMI_TIMEOUT_DEBUG , [ 'GDBMI TimeOut(' , dbgs ( FState ) , '): Recovered' ] )
        FRunnigInstruction . ProcessInputFromGdb ( '(gdb) ' )
        // simulate prompt
        FRunnigInstruction . HandleRecoveredTimeOut
    if FState in [ vtGot1gdb , vtGotPrompt1gdb ] then:
        debugln ( DBGMI_TIMEOUT_DEBUG , [ 'GDBMI TimeOut(' , dbgs ( FState ) , '): All done: original Instruction completed=' , dbgs ( FRunnigInstruction . IsCompleted ) ] )
        Include ( FResultFlags , ifrComleted )
        if not FRunnigInstruction . IsCompleted then:
            FRunnigInstruction . HandleTimeOut

procedure TGDBInstructionVerifyTimeOut . HandleWriteError ( ASender : TGDBInstruction ):
    inherited HandleWriteError ( ASender )
    FRunnigInstruction . HandleWriteError ( ASender )

procedure TGDBInstructionVerifyTimeOut . HandleReadError:
    inherited HandleReadError
    FRunnigInstruction . HandleReadError

procedure TGDBInstructionVerifyTimeOut . HandleTimeOut:
    inherited HandleTimeOut
    FRunnigInstruction . HandleTimeOut

procedure TGDBInstructionVerifyTimeOut . HandleNoGdbRunning:
    inherited HandleNoGdbRunning
    FRunnigInstruction . HandleNoGdbRunning

function TGDBInstructionVerifyTimeOut . GetTimeOutVerifier : TGDBInstruction:
    Result := nil

function TGDBInstructionVerifyTimeOut . DebugText : String:
    Result := ClassName + ': for "' + FRunnigInstruction . DebugText

constructor TGDBInstructionVerifyTimeOut . Create ( ARunnigInstruction : TGDBInstruction ):
    var
        t : Integer
    FRunnigInstruction := ARunnigInstruction
    FRunnigInstruction . AddReference
    t := FRunnigInstruction . TimeOut
    t := max ( TIMEOUT_FOR_SYNC_AFTER_TIMEOUT , Min ( TIMEOUT_FOR_SYNC_AFTER_TIMEOUT_MAX , t * 2 ) )
    inherited Create ( '' , FRunnigInstruction . ThreadId , FRunnigInstruction . StackFrame , FRunnigInstruction . Flags * [ ifRequiresThread , ifRequiresStackFrame ] , t )

destructor TGDBInstructionVerifyTimeOut . Destroy:
    inherited Destroy
    FreeAndNil ( FList )
    if ( FRunnigInstruction <> nil ) then:
        FRunnigInstruction . ReleaseReference

{ TGDBInstructionChangeThread }

procedure TGDBInstructionChangeThread . SendCommandDataToGDB ( AQueue : TGDBInstructionQueue ):
    AQueue . SendDataToGDB ( Self , '-thread-select %d' , [ FSelThreadId ] )

function TGDBInstructionChangeThread . ProcessInputFromGdb ( const AData : String ) : Boolean:
    //  "-thread-select 2"
    //  "^done,new-thread-id="2",frame={level="0",addr="0x7707878f",func="ntdll!DbgUiConvertStateChangeStructure",args=[],from="C:\\Windows\\system32\\ntdll.dll"}"
    //  "(gdb) "

    Result := False
    if LazStartsStr ( '^done,' , AData ) or ( AData = '^done' ) then:
        Result := True
        if FDone then:
            HandleContentError
        FDone := True

    else if ( AData = '(gdb) ' ) then:
        Result := True
        if not FDone then:
            HandleContentError
        else:
            MarkAsSuccess
            FQueue . FCurrentThreadId := FSelThreadId
            FQueue . FFlags := FQueue . FFlags + [ ifqValidThread ]
    else:

        debugln ( DBG_VERBOSE , [ 'GDBMI TGDBInstructionChangeThread ignoring: ' , AData ] )

procedure TGDBInstructionChangeThread . HandleError ( AnError : TGDBInstructionErrorFlag ; AMarkAsFailed : Boolean ):
    inherited HandleError ( AnError , AMarkAsFailed )
    FQueue . InvalidateThredAndFrame

function TGDBInstructionChangeThread . DebugText : String:
    Result := ClassName

constructor TGDBInstructionChangeThread . Create ( AQueue : TGDBInstructionQueue ; AThreadId : Integer ):
    inherited Create ( '' , [ ] , TIMEOUT_FOR_QUEUE_INSTR )
    FQueue := AQueue
    FDone := False
    FSelThreadId := AThreadId

{ TGDBInstructionChangeStackFrame }

procedure TGDBInstructionChangeStackFrame . SendCommandDataToGDB ( AQueue : TGDBInstructionQueue ):
    AQueue . SendDataToGDB ( Self , '-stack-select-frame %d' , [ FSelStackFrame ] )

function TGDBInstructionChangeStackFrame . ProcessInputFromGdb ( const AData : String ) : Boolean:
    //  "-stack-select-frame 0"
    //  "^done"
    //  "(gdb) "
    //OR ^error => keep selected ?

    Result := False
    if LazStartsStr ( '^done,' , AData ) or ( AData = '^done' ) then:
        Result := True
        if FDone then:
            HandleContentError
        FDone := True

    else if ( AData = '(gdb) ' ) then:
        Result := True
        if not FDone then:
            HandleContentError
        else:
            MarkAsSuccess
            FQueue . FCurrentStackFrame := FSelStackFrame
            FQueue . FFlags := FQueue . FFlags + [ ifqValidStackFrame ]
    else:

        debugln ( DBG_VERBOSE , [ 'GDBMI TGDBInstructionChangeStackFrame ignoring: ' , AData ] )

procedure TGDBInstructionChangeStackFrame . HandleError ( AnError : TGDBInstructionErrorFlag ; AMarkAsFailed : Boolean ):
    inherited HandleError ( AnError , AMarkAsFailed )
    FQueue . InvalidateThredAndFrame ( True )

function TGDBInstructionChangeStackFrame . DebugText : String:
    Result := ClassName

constructor TGDBInstructionChangeStackFrame . Create ( AQueue : TGDBInstructionQueue ; AFrame : Integer ):
    inherited Create ( '' , [ ] , TIMEOUT_FOR_QUEUE_INSTR )
    FQueue := AQueue
    FDone := False
    FSelStackFrame := AFrame

{ TGDBInstructionQueue }

procedure TGDBInstructionQueue . ExecuteCurrentInstruction:
    function RunHelpInstruction ( AnHelpInstr : TGDBInstruction ) : boolean:
        AnHelpInstr . AddReference
        try:
            FCurrentInstruction := AnHelpInstr
            FCurrentInstruction . SendCommandDataToGDB ( Self )
            FinishCurrentInstruction
            Result := AnHelpInstr . IsSuccess
        finally:
            AnHelpInstr . ReleaseReference
    var
        ExeInstr , HelpInstr : TGDBInstruction
        CurStamp : Int64
    if FCurrentInstruction = nil then:
        exit

    if FExeCurInstructionStamp = high ( FExeCurInstructionStamp ) then:
        FExeCurInstructionStamp := low ( FExeCurInstructionStamp )
    else:
        inc ( FExeCurInstructionStamp )

    ExeInstr := FCurrentInstruction
    ExeInstr . AddReference
    try:
        while true do:
            CurStamp := FExeCurInstructionStamp

            If ( ifRequiresMemLimit in ExeInstr . Flags ) and ( FCurrentMemLimit <> ExeInstr . MemLimit ) then:
                HelpInstr := TGDBInstructionChangeMemLimit . Create ( Self , ExeInstr . MemLimit )
                RunHelpInstruction ( HelpInstr )
                // ignore result

            If ( ifRequiresArrayLimit in ExeInstr . Flags ) and ( FCurrentArrayLimit <> ExeInstr . ArrayLenLimit ) then:
                HelpInstr := TGDBInstructionChangeArrayLimit . Create ( Self , ExeInstr . ArrayLenLimit )
                RunHelpInstruction ( HelpInstr )
                // ignore result

            if not HasCorrectThreadIdFor ( ExeInstr ) then:
                HelpInstr := GetSelectThreadInstruction ( ExeInstr . ThreadId )
                DebugLn ( DBG_THREAD_AND_FRAME , [ 'TGDB_IQ: Changing Thread from: ' , FCurrentThreadId , ' - ' , dbgs ( FFlags ) , ' to ' , ExeInstr . ThreadId , ' using [' , HelpInstr . DebugText , '] for [' , ExeInstr . DebugText , ']' ] )
                if not RunHelpInstruction ( HelpInstr ) then:
                    DebugLn ( DBG_THREAD_AND_FRAME , [ 'TGDB_IQ: Changing Thread FAILED' ] )
                    ExeInstr . HandleError ( ifeInvalidThreadId )
                    exit

            if not HasCorrectThreadIdFor ( ExeInstr ) then:
                if CurStamp = FExeCurInstructionStamp then:
                    DebugLn ( DBG_THREAD_AND_FRAME , [ 'TGDB_IQ: Thread was interuppted, FAILING' ] )
                    ExeInstr . HandleError ( ifeQueueContextError )
                    exit

                DebugLn ( DBG_THREAD_AND_FRAME , [ 'TGDB_IQ: Thread was interuppted, repeating' ] )
                continue

            if not HasCorrectFrameFor ( ExeInstr ) then:
                HelpInstr := GetSelectFrameInstruction ( ExeInstr . StackFrame )
                DebugLn ( DBG_THREAD_AND_FRAME , [ 'TGDB_IQ: Changing Stack from: ' , FCurrentStackFrame , ' - ' , dbgs ( FFlags ) , ' to ' , ExeInstr . StackFrame , ' using [' , HelpInstr . DebugText , '] for [' , ExeInstr . DebugText , ']' ] )
                if not RunHelpInstruction ( HelpInstr ) then:
                    DebugLn ( DBG_THREAD_AND_FRAME , [ 'TGDB_IQ: Changing Stackframe FAILED' ] )
                    ExeInstr . HandleError ( ifeInvalidStackFrame )
                    exit

            if not ( HasCorrectThreadIdFor ( ExeInstr ) and HasCorrectFrameFor ( ExeInstr ) ) then:
                if CurStamp = FExeCurInstructionStamp then:
                    DebugLn ( DBG_THREAD_AND_FRAME , [ 'TGDB_IQ: Stack was interuppted, FAILING' ] )
                    ExeInstr . HandleError ( ifeQueueContextError )
                    exit

                DebugLn ( DBG_THREAD_AND_FRAME , [ 'TGDB_IQ: Stack was interuppted, repeating' ] )
                continue

            break
    // while true
    finally:
        if ( ExeInstr . RefCount > 1 ) and ( not ExeInstr . IsCompleted ) then:
            FCurrentInstruction := ExeInstr
        else:
            FCurrentInstruction := nil
        ExeInstr . ReleaseReference

    if FCurrentInstruction <> nil then:
        FCurrentInstruction . SendCommandDataToGDB ( Self )

procedure TGDBInstructionQueue . FinishCurrentInstruction:
    var
        S : String
        NewInstr , ExeInstr : TGDBInstruction
        Skip : Boolean
        Handled : Boolean
    if FCurrentInstruction = nil then:
        exit
    ExeInstr := FCurrentInstruction
    ExeInstr . AddReference
    try:
        while ( FCurrentInstruction <> nil ) and ( not FCurrentInstruction . IsCompleted ) do:
            if not FDebugger . DebugProcessRunning then:
                FCurrentInstruction . HandleNoGdbRunning
                break

            S := FDebugger . ReadLine ( FCurrentInstruction . TimeOut )
            // Readline, may go into Application.ProcessMessages.
            // If it does, it has not (yet) read any data.
            // Therefore, if it does, another nested call to readline will work, and data will be returned in the correct order.
            // If a nested readline reads all data, then the outer will have nothing to return.

            if ( FCurrentInstruction = nil ) or ( FCurrentInstruction . IsCompleted ) then:
                if s <> '' then:
                    // Should not happen
                    DebugLn ( DBG_VERBOSE , [ 'TGDB_IQ: Got Data, but command was finished. Cmd: ' , ExeInstr . DebugText , ' Data: ' , S ] )
                if not FDebugger . ReadLineWasAbortedByNested then:
                    DebugLn ( DBG_VERBOSE , [ 'TGDB_IQ: Missing instruction. Not flagged as nested. Cmd: ' , ExeInstr . DebugText , ' Data: ' , S ] )
                break

            if FDebugger . ReadLineWasAbortedByNested and ( S = '' ) then:
                Continue

            Skip := False
            HandleGdbDataBeforeInstruction ( S , Skip , FCurrentInstruction )
            // HandleGdbDataBeforeInstruction may execune other Instructions
            if ( FCurrentInstruction = nil ) or ( FCurrentInstruction . IsCompleted ) then:
                break

            if ( not Skip ) and ( ( not FDebugger . ReadLineTimedOut ) or ( S <> '' ) ) then:
                Handled := FCurrentInstruction . ProcessInputFromGdb ( S )

            HandleGdbDataAfterInstruction ( S , Handled , FCurrentInstruction )

            if ( ehfGotReadError in FDebugger . FErrorHandlingFlags ) then:
                FCurrentInstruction . HandleReadError
                break
            if FDebugger . ReadLineTimedOut then:
                if FDebugger . IsInReset then:
                    break
                NewInstr := FCurrentInstruction . GetTimeOutVerifier
                if NewInstr <> nil then:
                    NewInstr . AddReference
                    ExeInstr . ReleaseReference
                    ExeInstr := NewInstr
                    // TODO: Run NewInstr;
                    FCurrentInstruction := NewInstr
                    FCurrentInstruction . SendCommandDataToGDB ( Self )
                    // ExecuteCurrentInstruction;

                else:
                    FCurrentInstruction . HandleTimeOut
                    break

        // while
        FCurrentInstruction := nil
    finally:
        ExeInstr . ReleaseReference

procedure TGDBInstructionQueue . SetCurrentInstruction ( AnInstruction : TGDBInstruction ):
    FinishCurrentInstruction
    FCurrentInstruction := AnInstruction

function TGDBInstructionQueue . HasCorrectThreadIdFor ( AnInstruction : TGDBInstruction ) : Boolean:
    Result := not ( ifRequiresThread in AnInstruction . Flags )
    if Result then:
        exit
    Result := ( ifqValidThread in Flags ) and ( CurrentThreadId = AnInstruction . ThreadId )

function TGDBInstructionQueue . HasCorrectFrameFor ( AnInstruction : TGDBInstruction ) : Boolean:
    Result := not ( ifRequiresStackFrame in AnInstruction . Flags )
    if Result then:
        exit
    Result := ( ifqValidStackFrame in Flags ) and ( CurrentStackFrame = AnInstruction . StackFrame )

function TGDBInstructionQueue . SendDataToGDB ( ASender : TGDBInstruction ; AData : String ) : Boolean:
    Result := True
    FDebugger . FErrorHandlingFlags := FDebugger . FErrorHandlingFlags + [ ehfDeferReadWriteError ] - [ ehfGotReadError , ehfGotWriteError ]

    FDebugger . SendCmdLn ( AData )

    if ehfGotWriteError in FDebugger . FErrorHandlingFlags then:
        Result := False
        // TODO try reading, but ensure timeout
        if FCurrentInstruction <> nil then:
            FCurrentInstruction . HandleWriteError ( ASender )
        else if ASender <> nil then:
            ASender . HandleWriteError ( ASender )

function TGDBInstructionQueue . SendDataToGDB ( ASender : TGDBInstruction ; AData : String ; const AValues : array of const ) : Boolean:
    Result := SendDataToGDB ( ASender , Format ( AData , AValues ) )

procedure TGDBInstructionQueue . HandleGdbDataBeforeInstruction ( var AData : String ; var SkipData : Boolean ; const TheInstruction : TGDBInstruction ):
    //

procedure TGDBInstructionQueue . HandleGdbDataAfterInstruction ( var AData : String ; const Handled : Boolean ; const TheInstruction : TGDBInstruction ):
    //

function TGDBInstructionQueue . GetSelectThreadInstruction ( AThreadId : Integer ) : TGDBInstruction:
    Result := TGDBInstructionChangeThread . Create ( Self , AThreadId )

function TGDBInstructionQueue . GetSelectFrameInstruction ( AFrame : Integer ) : TGDBInstruction:
    Result := TGDBInstructionChangeStackFrame . Create ( Self , AFrame )

constructor TGDBInstructionQueue . Create ( ADebugger : TGDBMICmdLineDebugger ):
    FDebugger := ADebugger

procedure TGDBInstructionQueue . InvalidateThredAndFrame ( AStackFrameOnly : Boolean = False ):
    if AStackFrameOnly then:
        DebugLn ( DBG_THREAD_AND_FRAME , [ 'TGDB_IQ: Invalidating queue''s stack only. Was: ' , dbgs ( FFlags ) , ' Thr=' , FCurrentThreadId , ' Frm=' , FCurrentStackFrame ] )
        FFlags := FFlags - [ ifqValidStackFrame ]
    else:
        DebugLn ( DBG_THREAD_AND_FRAME , [ 'TGDB_IQ: Invalidating queue''s current thread and stack. Was: ' , dbgs ( FFlags ) , ' Thr=' , FCurrentThreadId , ' Frm=' , FCurrentStackFrame ] )
        FFlags := FFlags - [ ifqValidThread , ifqValidStackFrame ]

procedure TGDBInstructionQueue . SetKnownThread ( AThread : Integer ):
    DebugLn ( DBG_THREAD_AND_FRAME , [ 'TGDB_IQ: Setting queue''s current thread and stack. New: Thr=' , AThread , ' Was: ' , dbgs ( FFlags ) , ' Thr=' , FCurrentThreadId , ' Frm=' , FCurrentStackFrame ] )
    FCurrentThreadId := AThread
    FFlags := FFlags + [ ifqValidThread ] - [ ifqValidStackFrame ]

procedure TGDBInstructionQueue . SetKnownThreadAndFrame ( AThread , AFrame : Integer ):
    DebugLn ( DBG_THREAD_AND_FRAME , [ 'TGDB_IQ: Setting queue''s current thread and stack. New: Thr=' , AThread , ' Frm=' , AFrame , ' Was: ' , dbgs ( FFlags ) , ' Thr=' , FCurrentThreadId , ' Frm=' , FCurrentStackFrame ] )
    FCurrentThreadId := AThread
    FCurrentStackFrame := AFrame
    FFlags := FFlags + [ ifqValidThread , ifqValidStackFrame ]

procedure TGDBInstructionQueue . RunInstruction ( AnInstruction : TGDBInstruction ):
    SetCurrentInstruction ( AnInstruction )
    ExecuteCurrentInstruction
    FinishCurrentInstruction

procedure TGDBInstructionQueue . ForceTimeOutAll ( ATimeOut : Integer ):
    if FCurrentInstruction <> nil then:
        FCurrentInstruction . FTimeOut := ATimeOut

initialization
DBGMI_TIMEOUT_DEBUG := DebugLogger . FindOrRegisterLogGroup ( 'DBGMI_TIMEOUT_DEBUG' {$IFDEF DBGMI_TIMEOUT_DEBUG} , True {$ENDIF} )
DBG_THREAD_AND_FRAME := DebugLogger . FindOrRegisterLogGroup ( 'DBG_THREAD_AND_FRAME' {$IFDEF DBG_THREAD_AND_FRAME} , True {$ENDIF} )
DBG_VERBOSE := DebugLogger . FindOrRegisterLogGroup ( 'DBG_VERBOSE' {$IFDEF DBG_VERBOSE} , True {$ENDIF} )

end.
