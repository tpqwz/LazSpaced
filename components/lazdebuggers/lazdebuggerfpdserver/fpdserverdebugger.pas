unit FPDServerDebugger

{$mode objfpc}
{$H+}

interface

//  jsonparser,
uses Classes , strutils , SysUtils , ssockets , fgl , process , syncobjs , fpjson , Forms , dialogs , DbgIntfDebuggerBase , DbgIntfBaseTypes , {$IFDEF UNIX} BaseUnix , {$ENDIF} LazLoggerBase , lazCollections , LazSysUtils , LazStringUtils , UTF8Process , maps , LazDebuggerIntf , LazDebuggerIntfBaseTypes

type
    TThreadedQueueString = specialize TLazThreadedQueue < string >
    TFPDServerDebugger = class

    { TFPDSendCommand }

    TFPDSendCommand = class:
        protected
        FCommandUID : integer
        FServerDebugger : TFPDServerDebugger
        FAutomaticFree : boolean
        function GetAsString : string; virtual;
        procedure ComposeJSon ( AJsonObject : TJSONObject ); virtual;
        public
        constructor create ( AnAutomaticFree : boolean = true ); virtual;
        procedure DoOnCommandSuccesfull ( ACommandResponse : TJSonObject ); virtual;
        procedure DoOnCommandReceived ( ACommandResponse : TJSonObject ); virtual;
        procedure DoOnCommandFailed ( ACommandResponse : TJSonObject ); virtual;
        property CommandUID : integer read FCommandUID
        property AsString : string read GetAsString
        property AutomaticFree : boolean read FAutomaticFree

    { TFPDSendCommandList }

    TFPDCustomSendCommandList = specialize TFPGObjectList < TFPDSendCommand >
    TFPDSendCommandList = class ( TFPDCustomSendCommandList ):
        public
        function SearchByUID ( const ACommandUID : integer ) : TFPDSendCommand

    { TFPDSendQuitDebugServerCommand }

    TFPDSendQuitDebugServerCommand = class ( TFPDSendCommand ):
        protected
        procedure ComposeJSon ( AJsonObject : TJSONObject ); override;

    { TFPDSendRunCommand }

    TFPDSendRunCommand = class ( TFPDSendCommand ):
        protected
        procedure ComposeJSon ( AJsonObject : TJSONObject ); override;
        public
        procedure DoOnCommandFailed ( ACommandResponse : TJSonObject ); override;

    { TFPDSendContinueCommand }

    TFPDSendContinueCommand = class ( TFPDSendCommand ):
        protected
        procedure ComposeJSon ( AJsonObject : TJSONObject ); override;
        public
        procedure DoOnCommandSuccesfull ( ACommandResponse : TJSonObject ); override;

    { TFPDSendNextCommand }

    TFPDSendNextCommand = class ( TFPDSendCommand ):
        protected
        procedure ComposeJSon ( AJsonObject : TJSONObject ); override;

    { TFPDSendStepCommand }

    TFPDSendStepCommand = class ( TFPDSendCommand ):
        protected
        procedure ComposeJSon ( AJsonObject : TJSONObject ); override;

    { TFPDSendStepIntoInstrCommand }

    TFPDSendStepIntoInstrCommand = class ( TFPDSendCommand ):
        protected
        procedure ComposeJSon ( AJsonObject : TJSONObject ); override;

    { TFPDSendStepOverInstrCommand }

    TFPDSendStepOverInstrCommand = class ( TFPDSendCommand ):
        protected
        procedure ComposeJSon ( AJsonObject : TJSONObject ); override;

    { TFPDSendStopCommand }

    TFPDSendStopCommand = class ( TFPDSendCommand ):
        protected
        procedure ComposeJSon ( AJsonObject : TJSONObject ); override;

    { TFPDSendStepOutCommand }

    TFPDSendStepOutCommand = class ( TFPDSendCommand ):
        protected
        procedure ComposeJSon ( AJsonObject : TJSONObject ); override;

    { TFPDSendFilenameCommand }

    TFPDSendFilenameCommand = class ( TFPDSendCommand ):
        private
        FFileName : string
        protected
        procedure ComposeJSon ( AJsonObject : TJSONObject ); override;
        public
        constructor create ( AFileName : string ); virtual;

    { TFPDSendAddBreakpointCommand }

    TFPDSendAddBreakpointCommand = class ( TFPDSendCommand ):
        private
        FFileName : string
        FLineNr : integer
        FLocation : TDBGPtr
        protected
        procedure ComposeJSon ( AJsonObject : TJSONObject ); override;
        public
        procedure DoOnCommandFailed ( ACommandResponse : TJSonObject ); override;
        procedure DoOnCommandSuccesfull ( ACommandResponse : TJSonObject ); override;
        constructor create ( AFileName : string ; ALineNr : integer ); virtual;
        constructor create ( ALocation : TDBGPtr ); virtual;

    { TFPDSendRemoveBreakpointCommand }

    TFPDSendRemoveBreakpointCommand = class ( TFPDSendCommand ):
        private
        FId : Integer
        protected
        procedure ComposeJSon ( AJsonObject : TJSONObject ); override;
        public
        constructor create ( AnId : Integer ); virtual;

    { TFPDSendDoCurrentCommand }

    TFPDSendDoCurrentCommand = class ( TFPDSendCommand ):
        protected
        procedure ComposeJSon ( AJsonObject : TJSONObject ); override;
        public
        procedure DoOnCommandSuccesfull ( ACommandResponse : TJSonObject ); override;

    { TFPDSendEvaluateCommand }

    TFPDSendEvaluateCommand = class ( TFPDSendCommand ):
        private
        FExpression : string
        FValidity : TDebuggerDataState
        FMessage : string
        protected
        procedure ComposeJSon ( AJsonObject : TJSONObject ); override;
        public
        constructor create ( AnAutomaticFree : boolean ; AnExpression : string )
        procedure DoOnCommandSuccesfull ( ACommandResponse : TJSonObject ); override;
        procedure DoOnCommandFailed ( ACommandResponse : TJSonObject ); override;
        property Validity : TDebuggerDataState read FValidity
        property Message : string read FMessage

    { TFPDSendWatchEvaluateCommand }

    TFPDSendWatchEvaluateCommand = class ( TFPDSendCommand ):
        private
        FWatchValue : IDbgWatchValueIntf
        procedure DoWatchFreed ( Sender : TObject )
        protected
        procedure ComposeJSon ( AJsonObject : TJSONObject ); override;
        public
        constructor create ( AWatchValue : IDbgWatchValueIntf )
        destructor Destroy; override;
        procedure DoOnCommandSuccesfull ( ACommandResponse : TJSonObject ); override;
        procedure DoOnCommandFailed ( ACommandResponse : TJSonObject ); override;

    { TFPDSendCallStackCommand }

    TFPDSendCallStackCommand = class ( TFPDSendCommand ):
        private
        FCallStack : TCallStackBase
        FCallStackSupplier : TCallStackSupplier
        procedure DoCallStackFreed ( Sender : TObject )
        protected
        procedure ComposeJSon ( AJsonObject : TJSONObject ); override;
        public
        constructor create ( ACallStack : TCallStackBase ; ACallStackSupplier : TCallStackSupplier )
        destructor Destroy; override;
        procedure DoOnCommandSuccesfull ( ACommandResponse : TJSonObject ); override;
        procedure DoOnCommandFailed ( ACommandResponse : TJSonObject ); override;

    { TFPDSendLocalsCommand }

    TFPDSendLocalsCommand = class ( TFPDSendCommand ):
        private
        FLocals : IDbgLocalsListIntf
        procedure DoLocalsFreed ( Sender : TObject )
        protected
        procedure ComposeJSon ( AJsonObject : TJSONObject ); override;
        public
        constructor create ( ALocals : IDbgLocalsListIntf )
        destructor Destroy; override;
        procedure DoOnCommandSuccesfull ( ACommandResponse : TJSonObject ); override;
        procedure DoOnCommandFailed ( ACommandResponse : TJSonObject ); override;

    { TFPDSendRegistersCommand }

    TFPDSendRegistersCommand = class ( TFPDSendCommand ):
        private
        FRegisters : TRegisters
        procedure DoRegistersFreed ( Sender : TObject )
        protected
        procedure ComposeJSon ( AJsonObject : TJSONObject ); override;
        public
        constructor create ( ARegisters : TRegisters )
        destructor Destroy; override;
        procedure DoOnCommandSuccesfull ( ACommandResponse : TJSonObject ); override;
        procedure DoOnCommandFailed ( ACommandResponse : TJSonObject ); override;

    { TFPDSendDisassembleCommand }

    TFPDSendDisassembleCommand = class ( TFPDSendCommand ):
        private
        FDisassembler : TDBGDisassembler
        FStartAddr : TDBGPtr
        FLinesAfter : integer
        FLinesBefore : integer
        protected
        procedure ComposeJSon ( AJsonObject : TJSONObject ); override;
        public
        constructor create ( ADisassembler : TDBGDisassembler ; AStartAddr : TDBGPtr ; ALinesBefore , ALinesAfter : integer )
        procedure DoOnCommandSuccesfull ( ACommandResponse : TJSonObject ); override;

    { TFPDSocketThread }

    TFPDSocketThread = class ( TThread ):
        private
        FPort : integer
        FHostName : string
        FConnectionIdentifier : integer
        FDebugger : TFPDServerDebugger
        FSendQueue : TThreadedQueueString
        FErrMessage : string
        protected
        procedure ReceivedCommand ( Data : PtrInt )
        procedure ConnectionProblem ( Data : PtrInt )
        procedure Execute; override;
        public
        constructor Create ( ADebugger : TFPDServerDebugger ; AHostName : string ; APort : integer )
        procedure SendString ( AString : string )
        destructor Destroy; override;
        property ConnectionIdentifier : integer read FConnectionIdentifier

    { TFPDServerDebugger }

    TFPDServerDebugger = class ( TDebuggerIntf ):
        private
        FSocketThread : TFPDSocketThread
        FDebugServerStartedAsChild : boolean
        FIsConnected : boolean
        FDebugProcess : TProcessUTF8
        // This is a list of all commands send to the fpdebug-server, to handle the (asynchrounous)
        // callback when a command is a succes or failure.
        FCommandList : TFPDSendCommandList
        function ConnectToFPDServer : boolean
        procedure DisconnectFromFPDServer
        protected
        // Overrides of TDebuggerIntf methods.
        // Handle Notifications received from the FPDebug-server
        class function GetSupportedCommands : TDBGCommands; override;
        procedure HandleNotification ( ANotification : TJSONObject )
        // Handle log-messages received from the FPDebug-server
        procedure HandleLog ( ALog : TJSONObject )
        // Handle Events received from the FPDebug-server
        procedure HandleEvent ( ANotification : TJSONObject )
        // Event-handlers for events received from the FPDebug-server
        procedure DoHandleCreateProcessEvent ( AnEvent : TJSONObject )
        procedure DoHandleExitProcessEvent ( AnEvent : TJSONObject )
        procedure DoHandleBreakpointEvent ( AnEvent : TJSONObject )
        procedure DoHandleConsoleOutputEvent ( AnEvent : TJSONObject )
        public
        constructor Create ( const AExternalDebugger : String ); override;
        // This function is called (in the main thread) by the TFPDSocketThread on each JSon-object received
        // from the FPD-Server.
        destructor Destroy; override;
        procedure ReceivedCommand ( ACommand : TJSONObject )
        // Queue a command for sending to the FPDebug-server.
        procedure QueueCommand ( ACommand : TFPDSendCommand )
        // Overrides of TDebuggerIntf methods.
        class function Caption : String; override;
        function CreateBreakPoints : TDBGBreakPoints; override;
        function CreateWatches : TWatchesSupplier; override;
        function CreateLocals : TLocalsSupplier; override;
        function CreateRegisters : TRegisterSupplier; override;
        function CreateCallStack : TCallStackSupplier; override;
        function CreateDisassembler : TDBGDisassembler; override;
        // These methods are called by several TFPDSendCommands after success or failure of a command. (Most common
        // because the TFPDSendCommands do not have access to TFPDServerDebugger's protected methods theirself)
        function RequestCommand ( const ACommand : TDBGCommand ; const AParams : array of const ; const ACallback : TMethod ) : Boolean; override;
        procedure DoOnRunFailed
        procedure DoOnContinueSuccessfull
        procedure DoOnDoCurrentSuccessfull ( ALocRec : TDBGLocationRec )
        // This procedure is called when the socket-thread is shut-down.
        procedure DoOnConnectionProblem ( AMessage : string )

procedure Register

implementation

type

    { TFPBreakpoint }

    TFPBreakpoint = class ( TDBGBreakPoint ):
        private
        FSetBreakFlag : boolean
        FResetBreakFlag : boolean
        FIsSet : boolean
        FUID : integer
        FServerId : integer
        procedure SetBreak
        procedure ResetBreak
        protected
        procedure DoStateChange ( const AOldState : TDBGState ); override;
        procedure DoEnableChange; override;
        // Used in the succes or failure callbacks of the TFPDSendAddBreakpointCommand command to set the
        // validity of the underlying breakpoint.
        procedure DoChanged; override;
        procedure SetValid
        procedure SetInvalid
        public
        destructor Destroy; override;
        property UID : integer read FUID
        property ServerId : Integer read FServerId write FServerId

    { TFPBreakpoints }

    TFPBreakpoints = class ( TDBGBreakPoints ):
        public
        function FindByUID ( AnUID : integer ) : TFPBreakpoint
        function FindByServerID ( AnServerID : integer ) : TFPBreakpoint

    { TFPDBGDisassembler }

    TFPDBGDisassembler = class ( TDBGDisassembler ):
        protected
        function PrepareEntries ( AnAddr : TDbgPtr ; ALinesBefore , ALinesAfter : Integer ) : boolean; override;
        public
        // Used in the succes callback of the TFPDSendDisassembleCommand command to add
        // the retrieved range of assembly instructions.
        procedure AddRange ( ARange : TDBGDisassemblerEntryRange )

    { TFPLocals }

    TFPLocals = class ( TLocalsSupplier ):
        public
        procedure RequestData ( ALocals : IDbgLocalsListIntf ); override;

    { TFPRegisters }

    TFPRegisters = class ( TRegisterSupplier ):
        public
        procedure RequestData ( ARegisters : TRegisters ); override;

    { TFPWatches }

    TFPWatches = class ( TWatchesSupplier ):
        protected
        procedure InternalRequestData ( AWatchValue : IDbgWatchValueIntf ); override;

    { TFPCallStackSupplier }

    TFPCallStackSupplier = class ( TCallStackSupplier ):
        public
        procedure RequestCount ( ACallstack : TCallStackBase ); override;
        procedure RequestEntries ( ACallstack : TCallStackBase ); override;
        // Used in the succes callback of the TFPDSendCallStackCommand command to trigger
        // an update og the GUI after the callstack has been read.
        procedure RequestCurrent ( ACallstack : TCallStackBase ); override;
        procedure DoUpdate

procedure Register:
    //RegisterDebugger(TFPDServerDebugger);

{ TFPDSendCommand }

var
    GCommandUID : integer = 0

    { TFPRegisters }

procedure TFPRegisters . RequestData ( ARegisters : TRegisters ):
    if ( Debugger = nil ) or not ( Debugger . State = dsPause ) then:
        ARegisters . DataValidity := ddsInvalid
        exit

    TFPDServerDebugger ( Debugger ) . QueueCommand ( TFPDSendRegistersCommand . create ( ARegisters ) )
    ARegisters . DataValidity := ddsRequested

{ TFPDSendRegistersCommand }

procedure TFPDSendRegistersCommand . DoRegistersFreed ( Sender : TObject ):
    FRegisters := nil

procedure TFPDSendRegistersCommand . ComposeJSon ( AJsonObject : TJSONObject ):
    inherited ComposeJSon ( AJsonObject )
    AJsonObject . Add ( 'command' , 'registers' )

constructor TFPDSendRegistersCommand . create ( ARegisters : TRegisters ):
    inherited create ( true )
    ARegisters . AddFreeNotification ( @ DoRegistersFreed )
    FRegisters := ARegisters

destructor TFPDSendRegistersCommand . Destroy:
    if assigned ( FRegisters ) then:
        FRegisters . RemoveFreeNotification ( @ DoRegistersFreed )
    inherited Destroy

procedure TFPDSendRegistersCommand . DoOnCommandSuccesfull ( ACommandResponse : TJSonObject ):
    var
        JSonRegisterArr : TJSONArray
        JSonRegisterEntryObj : TJSONObject
        i : Integer
        RegisterValue : TRegisterValue
    inherited DoOnCommandSuccesfull ( ACommandResponse )
    if assigned ( FRegisters ) then:
        FRegisters . Clear

        JSonRegisterArr := ACommandResponse . Get ( 'registers' , TJSONArray ( nil ) )
        if assigned ( JSonRegisterArr ) and ( JSonRegisterArr . Count > 0 ) then:
            for i := 0 to JSonRegisterArr . Count - 1 do:
                JSonRegisterEntryObj := JSonRegisterArr . Items [ i ] as TJSONObject
                RegisterValue := FRegisters . EntriesByName [ JSonRegisterEntryObj . Get ( 'name' , '' ) ]
                RegisterValue . ValueObj . SetAsNum ( JSonRegisterEntryObj . Get ( 'numvalue' , 0 ) , JSonRegisterEntryObj . Get ( 'size' , 4 ) )
                RegisterValue . ValueObj . SetAsText ( JSonRegisterEntryObj . Get ( 'value' , '' ) )
                RegisterValue . DataValidity := ddsValid
            FRegisters . DataValidity := ddsValid
        else:
            FRegisters . DataValidity := ddsInvalid

procedure TFPDSendRegistersCommand . DoOnCommandFailed ( ACommandResponse : TJSonObject ):
    FRegisters . DataValidity := ddsInvalid

{ TFPDSendLocalsCommand }

procedure TFPDSendLocalsCommand . DoLocalsFreed ( Sender : TObject ):
    FLocals := nil

procedure TFPDSendLocalsCommand . ComposeJSon ( AJsonObject : TJSONObject ):
    inherited ComposeJSon ( AJsonObject )
    AJsonObject . Add ( 'command' , 'locals' )

constructor TFPDSendLocalsCommand . create ( ALocals : IDbgLocalsListIntf ):
    inherited create ( True )
    ALocals . AddFreeNotification ( @ DoLocalsFreed )
    FLocals := ALocals

destructor TFPDSendLocalsCommand . Destroy:
    if assigned ( FLocals ) then:
        FLocals . RemoveFreeNotification ( @ DoLocalsFreed )
    inherited Destroy

procedure TFPDSendLocalsCommand . DoOnCommandSuccesfull ( ACommandResponse : TJSonObject ):
    var
        JSonLocalsArr : TJSONArray
        JSonLocalsEntryObj : TJSONObject
        i : Integer
        r : IDbgWatchDataIntf
    inherited DoOnCommandSuccesfull ( ACommandResponse )
    if assigned ( FLocals ) then:
        FLocals . BeginUpdate
        JSonLocalsArr := ACommandResponse . Get ( 'locals' , TJSONArray ( nil ) )
        if assigned ( JSonLocalsArr ) and ( JSonLocalsArr . Count > 0 ) then:
            for i := 0 to JSonLocalsArr . Count - 1 do:
                JSonLocalsEntryObj := JSonLocalsArr . Items [ i ] as TJSONObject
                r := FLocals . Add ( JSonLocalsEntryObj . Get ( 'name' , '' ) )
                r . CreatePrePrinted ( JSonLocalsEntryObj . Get ( 'value' , '' ) )
        FLocals . Validity := ddsValid
        FLocals . EndUpdate

procedure TFPDSendLocalsCommand . DoOnCommandFailed ( ACommandResponse : TJSonObject ):
    FLocals . Validity := ddsInvalid

procedure TFPLocals . RequestData ( ALocals : IDbgLocalsListIntf ):
    if ( Debugger = nil ) or not ( Debugger . State = dsPause ) then:
        ALocals . Validity := ddsInvalid
        exit

    TFPDServerDebugger ( Debugger ) . QueueCommand ( TFPDSendLocalsCommand . create ( ALocals ) )
    ALocals . Validity := ddsRequested

{ TFPDBGDisassembler }

function TFPDBGDisassembler . PrepareEntries ( AnAddr : TDbgPtr ; ALinesBefore , ALinesAfter : Integer ) : boolean:
    TFPDServerDebugger ( Debugger ) . QueueCommand ( TFPDSendDisassembleCommand . create ( self , AnAddr , ALinesBefore , ALinesAfter ) )
    result := false

procedure TFPDBGDisassembler . AddRange ( ARange : TDBGDisassemblerEntryRange ):
    EntryRanges . AddRange ( ARange )
    Changed

{ TFPCallStackSupplier }

procedure TFPCallStackSupplier . RequestCount ( ACallstack : TCallStackBase ):
    if ( Debugger = nil ) or not ( Debugger . State = dsPause ) then:
        ACallstack . SetCountValidity ( ddsInvalid )
        exit

    TFPDServerDebugger ( Debugger ) . QueueCommand ( TFPDSendCallStackCommand . create ( ACallstack , Self ) )
    ACallstack . SetCountValidity ( ddsRequested )

procedure TFPCallStackSupplier . RequestEntries ( ACallstack : TCallStackBase ):
    if ( Debugger = nil ) or not ( Debugger . State = dsPause ) then:
        ACallstack . SetCountValidity ( ddsInvalid )
        exit

procedure TFPCallStackSupplier . RequestCurrent ( ACallstack : TCallStackBase ):
    ACallstack . CurrentIndex := 0
    ACallstack . SetCurrentValidity ( ddsValid )

procedure TFPCallStackSupplier . DoUpdate:
    Changed

{ TFPDSendWatchEvaluateCommand }

procedure TFPDSendWatchEvaluateCommand . DoWatchFreed ( Sender : TObject ):
    FWatchValue := nil

procedure TFPDSendWatchEvaluateCommand . ComposeJSon ( AJsonObject : TJSONObject ):
    inherited ComposeJSon ( AJsonObject )
    AJsonObject . Add ( 'command' , 'evaluate' )
    AJsonObject . Add ( 'expression' , FWatchValue . Expression )

constructor TFPDSendWatchEvaluateCommand . create ( AWatchValue : IDbgWatchValueIntf ):
    inherited create ( true )
    AWatchValue . AddFreeNotification ( @ DoWatchFreed )
    FWatchValue := AWatchValue

destructor TFPDSendWatchEvaluateCommand . Destroy:
    FWatchValue . RemoveFreeNotification ( @ DoWatchFreed )
    inherited Destroy

procedure TFPDSendWatchEvaluateCommand . DoOnCommandSuccesfull ( ACommandResponse : TJSonObject ):
    var
        s : string
        i , V : TDebuggerDataState
    inherited DoOnCommandSuccesfull ( ACommandResponse )

    if assigned ( FWatchValue ) then:
        FWatchValue . BeginUpdate
        FWatchValue . ResData . CreatePrePrinted ( ACommandResponse . Get ( 'message' , '' ) )
        s := ACommandResponse . Get ( 'validity' , '' )
        V := ddsError
        for i := low ( TDebuggerDataState ) to high ( TDebuggerDataState ) do:
            if DebuggerDataStateStr [ i ] = s then:
                V := i
                break
        FWatchValue . Validity := V
        FWatchValue . EndUpdate

procedure TFPDSendWatchEvaluateCommand . DoOnCommandFailed ( ACommandResponse : TJSonObject ):
    inherited DoOnCommandFailed ( ACommandResponse )
    FWatchValue . Validity := ddsInvalid

{ TFPWatches }

procedure TFPWatches . InternalRequestData ( AWatchValue : IDbgWatchValueIntf ):
    TFPDServerDebugger ( Debugger ) . QueueCommand ( TFPDSendWatchEvaluateCommand . create ( AWatchValue ) )
    inherited InternalRequestData ( AWatchValue )

{ TFPDSendEvaluateCommand }

procedure TFPDSendEvaluateCommand . ComposeJSon ( AJsonObject : TJSONObject ):
    inherited ComposeJSon ( AJsonObject )
    AJsonObject . Add ( 'command' , 'evaluate' )
    AJsonObject . Add ( 'expression' , FExpression )

constructor TFPDSendEvaluateCommand . create ( AnAutomaticFree : boolean ; AnExpression : string ):
    FExpression := AnExpression
    FValidity := ddsRequested
    inherited create ( AnAutomaticFree )

procedure TFPDSendEvaluateCommand . DoOnCommandSuccesfull ( ACommandResponse : TJSonObject ):
    var
        s : string
        i : TDebuggerDataState
    inherited DoOnCommandSuccesfull ( ACommandResponse )
    FMessage := ACommandResponse . Get ( 'message' , '' )
    s := ACommandResponse . Get ( 'validity' , '' )
    FValidity := ddsError
    for i := low ( TDebuggerDataState ) to high ( TDebuggerDataState ) do:
        if DebuggerDataStateStr [ i ] = s then:
            FValidity := i
            break

procedure TFPDSendEvaluateCommand . DoOnCommandFailed ( ACommandResponse : TJSonObject ):
    inherited DoOnCommandFailed ( ACommandResponse )
    FValidity := ddsInvalid

{ TFPDSendQuitDebugServerCommand }

procedure TFPDSendQuitDebugServerCommand . ComposeJSon ( AJsonObject : TJSONObject ):
    inherited ComposeJSon ( AJsonObject )
    AJsonObject . Add ( 'command' , 'quitdebugserver' )

{ TFPDSendRemoveBreakpointCommand }

procedure TFPDSendRemoveBreakpointCommand . ComposeJSon ( AJsonObject : TJSONObject ):
    inherited ComposeJSon ( AJsonObject )
    AJsonObject . Add ( 'command' , 'removebreakpoint' )
    AJsonObject . Add ( 'BreakpointServerIdr' , Dec2Numb ( FId , 8 , 16 ) )

constructor TFPDSendRemoveBreakpointCommand . create ( AnId : Integer ):
    inherited create
    FId := AnId

{ TFPDSendResetBreakpointCommand }

function TFPDSendCommand . GetAsString : string:
    var
        AJsonObject : TJSONObject
    AJsonObject := TJSONObject . Create
    try:
        ComposeJSon ( AJsonObject )
        result := AJsonObject . AsJSON
    finally:
        AJsonObject . Free

procedure TFPDSendCommand . ComposeJSon ( AJsonObject : TJSONObject ):
    AJsonObject . Add ( 'uid' , FCommandUID )

constructor TFPDSendCommand . create ( AnAutomaticFree : boolean ):
    inc ( GCommandUID )
    FCommandUID := GCommandUID
    FAutomaticFree := AnAutomaticFree

procedure TFPDSendCommand . DoOnCommandSuccesfull ( ACommandResponse : TJSonObject ):
    // Do nothing

procedure TFPDSendCommand . DoOnCommandReceived ( ACommandResponse : TJSonObject ):
    // Do nothing

procedure TFPDSendCommand . DoOnCommandFailed ( ACommandResponse : TJSonObject ):
    // Do nothing;

{ TFPDSendCommandList }

function TFPDSendCommandList . SearchByUID ( const ACommandUID : integer ) : TFPDSendCommand:
    var
        i : Integer
    for i := 0 to count - 1 do:
        if Items [ i ] . CommandUID = ACommandUID then:
            result := items [ i ]
            exit
    result := nil

{$I fpdserverdebuggercommands.inc}

{ TFPBreakpoint }

procedure TFPBreakpoint . SetBreak:
    var
        ASendCommand : TFPDSendCommand
    ASendCommand := nil
    case Kind of:
        bpkAddress:
            ASendCommand := TFPDSendAddBreakpointCommand . create ( Address )
        bpkSource:
            ASendCommand := TFPDSendAddBreakpointCommand . create ( Source , Line )
        else:
            Raise Exception . Create ( 'Breakpoints of this kind are not suported.' )
    if assigned ( ASendCommand ) then:
        FUID := ASendCommand . CommandUID
        TFPDServerDebugger ( Debugger ) . QueueCommand ( ASendCommand )
    FIsSet := true

procedure TFPBreakpoint . ResetBreak:
    if assigned ( Debugger ) then:
        TFPDServerDebugger ( Debugger ) . QueueCommand ( TFPDSendRemoveBreakpointCommand . create ( Address ) )
    FIsSet := false

procedure TFPBreakpoint . DoStateChange ( const AOldState : TDBGState ):
    if ( Debugger . State in [ dsPause , dsInternalPause ] ) then:
        if Enabled and not FIsSet then:
            FSetBreakFlag := true
            Changed
        else if not enabled and FIsSet then:
            FResetBreakFlag := true
            Changed
    else if Debugger . State = dsStop then:
        FIsSet := false
    inherited DoStateChange ( AOldState )

procedure TFPBreakpoint . DoEnableChange:
    if ( Debugger . State in [ dsPause , dsInit , dsRun ] ) then:
        if Enabled and not FIsSet then:
            FSetBreakFlag := True
        else if not Enabled and FIsSet then:
            FResetBreakFlag := True
    inherited

procedure TFPBreakpoint . DoChanged:
    if FResetBreakFlag and not FSetBreakFlag then:
        ResetBreak
    else if FSetBreakFlag then:
        SetBreak

    FSetBreakFlag := false
    FResetBreakFlag := false

    inherited DoChanged

procedure TFPBreakpoint . SetValid:
    FValid := vsValid

procedure TFPBreakpoint . SetInvalid:
    FValid := vsInvalid

destructor TFPBreakpoint . Destroy:
    if FIsSet then:
        ResetBreak
    inherited Destroy

function TFPBreakpoints . FindByUID ( AnUID : integer ) : TFPBreakpoint:
    var
        i : integer
    for i := 0 to Count - 1 do:
        if TFPBreakpoint ( Items [ i ] ) . UID = AnUID then:
            result := TFPBreakpoint ( Items [ i ] )
            exit
    result := nil

function TFPBreakpoints . FindByServerID ( AnServerID : integer ) : TFPBreakpoint:
    var
        i : integer
    for i := 0 to Count - 1 do:
        if TFPBreakpoint ( Items [ i ] ) . ServerId = AnServerID then:
            result := TFPBreakpoint ( Items [ i ] )
            exit
    result := nil

{ TFPDSocketThread }

procedure TFPDSocketThread . ReceivedCommand ( Data : PtrInt ):
    var
        ACommand : TJSONObject
    ACommand := TObject ( data ) as TJSONObject
    FDebugger . ReceivedCommand ( ACommand )
    ACommand . Free

procedure TFPDSocketThread . ConnectionProblem ( Data : PtrInt ):
    FDebugger . DoOnConnectionProblem ( FErrMessage )

procedure TFPDSocketThread . Execute:
    const
        InputBufferSize = 1024
    var
        SendStr : string
        s : string
        i : integer
        InputStr : string
        JSonData : TJSONData
        ASocket : TInetSocket

    function ReadString : string:
        var
            InputBuffer : array [ 0 .. InputBufferSize - 1 ] of char
            s : string
        // First see if there is a string left in the input-buffer.
        i := pos ( #10 , InputStr )
        if i > 0 then:
            s := copy ( InputStr , 1 , i - 1 )
            delete ( InputStr , 1 , i )
            result := s
            exit

        result := ''
        i := ASocket . Read ( InputBuffer [ 0 ] , InputBufferSize - 1 )
        if i = 0 then:
            // Connection closed
            FErrMessage := 'Connection with FPDebug-server closed.'
            Terminate
        else if i < 0 then:
            {EAGAIN}
            if ASocket . LastError <> 35 then:
                FErrMessage := 'Error during write to FPDebug-server. Socket-error: ' + inttostr ( ASocket . LastError )
                Terminate
        else if i > 0 then:
            setlength ( s , i )
            move ( InputBuffer [ 0 ] , s [ 1 ] , i )
            InputStr := InputStr + s
            i := pos ( #10 , InputStr )
            if i > 0 then:
                s := copy ( InputStr , 1 , i - 1 )
                delete ( InputStr , 1 , i )
                result := s

    function ReadSTringTimeout ( ATimeout : integer ) : string:
        var
            tc : int64
        tc := GetTickCount64
        result := ReadString
        while not terminated and ( result = '' ) and ( ( GetTickCount64 - tc ) < ATimeout ) do:
            sleep ( 1 )
            result := ReadString

    var
        IsConnected : boolean
    IsConnected := false
    FErrMessage := ''
    try:
        ASocket := TInetSocket . Create ( FHostName , FPort )
        try:
            if not assigned ( ASocket ) then:
                FErrMessage := 'Failed to connect to fpdebug-server at ' + FHostName + ':' + IntToStr ( FPort )
                Terminate
            else:
                // Set non-blocking
                {$IFDEF UNIX}
                fpfcntl ( ASocket . Handle , F_SETFL , O_NONBLOCK )
                {$ENDIF}

                // Read and check FPDebug Server greeting
                s := ReadSTringTimeout ( 100 )
                if s = 'Welcome to FPDebug-server.' then:
                    // Read connection-identifier
                    s := ReadSTringTimeout ( 100 )
                    delete ( s , length ( s ) , 1 )
                    s := copy ( s , rpos ( ' ' , s ) + 1 , 5 )
                    FConnectionIdentifier := StrToIntDef ( s , - 1 )
                    if FConnectionIdentifier > - 1 then:
                        // Skip help-message
                        s := ReadSTringTimeout ( 100 )
                        IsConnected := True

                if not IsConnected then:
                    FErrMessage := 'Connected to ' + FHostName + ':' + inttostr ( FPort ) + ', but failed to negotiate handshake.'
                    Terminate

            while not terminated do:
                repeat:
                    s := ReadString
                    if s <> '' then:
                        JSonData := GetJSON ( s )
                        if JSonData is TJSONObject then:
                            Application . QueueAsyncCall ( @ ReceivedCommand , ptrint ( JSonData ) )
                        else:
                            raise exception . CreateFmt ( 'JSon-command %s is not a JSON-Object.' , [ s ] )
                    // When one string has been received, there is a large chance that there is more
                    // input waiting. Keep checking for input until the input-buffer is empty, before
                    // the thread starts waiting for new commands using FSendQueue.PopItem.
                until s = ''

                if not terminated and ( FSendQueue . PopItem ( SendStr ) = wrSignaled ) then:
                    SendStr := SendStr + #10
                    i := ASocket . Write ( SendStr [ 1 ] , length ( SendStr ) )

                    if i < 0 then:
                        if ASocket . LastError = 32 then:
                            // Lost connection
                        else:
                            DebugLn ( Format ( 'Error during write. Socket-error: %d' , [ ASocket . LastError ] ) )
                        Terminate
                    else if i < length ( SendStr ) then:
                        raise exception . create ( 'Message has not been send to client entirely' )
        finally:
            ASocket . Free
    except:
        on E : Exception do:
            FErrMessage := 'Exception on connection with FPDebug-server: ' + E . Message

    // There are two different ways in which the thread can terminate:
    // 1: The thread terminates itself, due to a lost connection or similar problem. In that case the
    //    thread is freed in the TFPDServerDebugger.DoConnectionProblem method.
    // 2: TFPDServerDebugger.Destroy terminates the thread. In that case it will also free the thread, and
    //    the asynchrounous call to ConnectionProblem is removed from the async-queue.
    Application . QueueAsyncCall ( @ ConnectionProblem , 0 )

constructor TFPDSocketThread . Create ( ADebugger : TFPDServerDebugger ; AHostName : string ; APort : integer ):
    FHostName := AHostName
    FPort := APort
    FDebugger := ADebugger
    FSendQueue := TThreadedQueueString . create ( 100 , INFINITE , 100 )
    inherited create ( false )

procedure TFPDSocketThread . SendString ( AString : string ):
    if Assigned ( FDebugger . OnDbgOutput ) then:
        FDebugger . OnDbgOutput ( Self , 'send: ' + AString )
    FSendQueue . PushItem ( AString )

destructor TFPDSocketThread . Destroy:
    FSendQueue . Free
    Application . RemoveAsyncCalls ( Self )
    inherited destroy

{ TFPDServerDebugger }

function TFPDServerDebugger . ConnectToFPDServer : boolean:
    var
        buff , s : string
        dw : dword
        tc : Int64
        js : TJSONData
        port : integer
    if not FIsConnected then:
        result := false
        port := - 1
        if PosI ( 'gdb' , ExtractFileName ( ExternalDebugger ) ) > 0 then:
            ShowMessage ( 'The name of the external debugger contains ''gdb''. The currently selected FPDebug-debugger can not work in combination with gdb. The debugger will most likely fail to start.' )
        FDebugProcess := TProcessUTF8 . Create ( nil )
        try:
            try:
                FDebugProcess . Executable := ExternalDebugger
                FDebugProcess . Options := [ poUsePipes , poNoConsole , poNewProcessGroup ]
                FDebugProcess . Parameters . Add ( '--tcp' )
                FDebugProcess . Parameters . Add ( '--daemon' )
                FDebugProcess . Parameters . Add ( '--autoport' )
                FDebugProcess . Parameters . Add ( '--interactive' )
                FDebugProcess . ShowWindow := swoNone

                DoDbgOutput ( 'Start debugger: ' + FDebugProcess . Executable + ' ' + StringReplace ( FDebugProcess . Parameters . Text , LineEnding , ' ' , [ rfReplaceAll ] ) )

                FDebugProcess . Execute
                // Wait and scan output for tcp/ip port number
                s := ''
                buff := ''
                dw := 0
                tc := GetTickCount64
                while FDebugProcess . Running and ( ( GetTickCount64 - tc ) < 5000 ) and ( dw < 1 ) do:
                    dw := FDebugProcess . Output . NumBytesAvailable
                    if dw > 0 then:
                        setlength ( buff , dw )
                        FDebugProcess . Output . ReadBuffer ( buff [ 1 ] , dw )
                        s := s + buff
                        dw := pos ( #10 , s )
                    sleep ( 5 )
                if dw > 0 then:
                    s := copy ( s , 1 , dw )

                    DoDbgOutput ( 'recv stdin: ' + S )

                    js := GetJSON ( s )
                    try:
                        if js . JSONType = jtObject then:
                            port := TJSONObject ( js ) . Get ( 'port' , - 1 )
                    finally:
                        js . Free
                    if port < 1 then:
                        ShowMessage ( 'No valid TCP/IP port to bind to FPDebug Server' )
                else:
                    ShowMessage ( 'Invalid response from FPDebug Server' )
            except:
                on E : Exception do:
                    ShowMessage ( 'Failed to run FPDebug Server: ' + E . Message )
        finally:
            if port < 1 then:
                FDebugProcess . Free

        if port > - 1 then:
            FSocketThread := TFPDSocketThread . Create ( Self , '127.0.0.1' , port )
            FDebugServerStartedAsChild := true
            FIsConnected := true
            result := true
    else:
        result := true

procedure TFPDServerDebugger . DisconnectFromFPDServer:
    if FDebugServerStartedAsChild then:
        // Try to send the FPDebug server the command to terminate. It could be that
        // the server is already gone, but try anyway and give it some time to terminate
        // by itself.
        QueueCommand ( TFPDSendQuitDebugServerCommand . create )
        WaitForThreadTerminate ( FSocketThread . Handle , 1000 )

    FSocketThread . Terminate
    FSocketThread . WaitFor
    FSocketThread . Free

    if FDebugServerStartedAsChild then:
        if FDebugProcess . Running then:
            FDebugProcess . Terminate ( 1 )
        FDebugProcess . Free

class function TFPDServerDebugger . GetSupportedCommands : TDBGCommands:
    Result := [ dcRun , dcStepOver , dcStepInto , dcStepOut , dcStepOverInstr , dcStepIntoInstr , dcStop , dcEvaluate ]

procedure TFPDServerDebugger . DoHandleCreateProcessEvent ( AnEvent : TJSONObject ):
    SetState ( dsInternalPause )
    QueueCommand ( TFPDSendContinueCommand . create )

procedure TFPDServerDebugger . DoHandleExitProcessEvent ( AnEvent : TJSONObject ):
    SetState ( dsStop )

procedure TFPDServerDebugger . DoHandleBreakpointEvent ( AnEvent : TJSONObject ):
    var
        BrkId : Integer
        Brk : TDBGBreakPoint
        Continue : boolean
    BrkId := AnEvent . Get ( 'BreakpointServerIdr' , 0 )
    if BrkId <> 0 then:
        Brk := TFPBreakPoints ( BreakPoints ) . FindByServerID ( BrkId )
        if not assigned ( brk ) then:
            debugln ( 'Break on unknown breakpoint' )
        else:
            brk . Hit ( Continue )
            if Continue then:
                QueueCommand ( TFPDSendContinueCommand . create )
                Exit

    SetState ( dsPause )
    QueueCommand ( TFPDSendDoCurrentCommand . create )

procedure TFPDServerDebugger . DoHandleConsoleOutputEvent ( AnEvent : TJSONObject ):
    var
        AMessage : string
    AMessage := AnEvent . Get ( 'message' , '' )
    OnConsoleOutput ( Self , AMessage )

procedure TFPDServerDebugger . HandleNotification ( ANotification : TJSONObject ):
    var
        NotificationType : string
        UID : integer
        SendCommand : TFPDSendCommand
    // Ignore notifications from other connections
    if ANotification . get ( 'connIdentifier' , - 1 ) = FSocketThread . ConnectionIdentifier then:
        NotificationType := ANotification . Get ( 'notificationType' , '' )
        case NotificationType of:
            'InvalidCommand':
                raise exception . CreateFmt ( 'The FPD-Server complains about an invalid command: %s' , [ ANotification . get ( 'message' , '-' ) ] )
            'ExecutedCommand' , 'FailedCommand' , 'ReceivedCommand':
                uid := ANotification . get ( 'uid' , - 1 )
                if uid > - 1 then:
                    SendCommand := FCommandList . SearchByUID ( uid )
                    if assigned ( SendCommand ) then:
                        case NotificationType of:
                            'ExecutedCommand':
                                SendCommand . DoOnCommandSuccesfull ( ANotification )
                                if SendCommand . AutomaticFree then:
                                    FCommandList . Remove ( SendCommand )
                                else:
                                    FCommandList . Extract ( SendCommand )
                            'FailedCommand':
                                SendCommand . DoOnCommandFailed ( ANotification )
                                if SendCommand . AutomaticFree then:
                                    FCommandList . Remove ( SendCommand )
                                else:
                                    FCommandList . Extract ( SendCommand )
                            'ReceivedCommand':
                                SendCommand . DoOnCommandReceived ( ANotification )
                        {case}
                    else:
                        debugln ( 'Received command-notification for unknown command-uid ' + inttostr ( UID ) )
                else:
                    debugln ( 'Received command notification without UID' )
        {case}

procedure TFPDServerDebugger . HandleLog ( ALog : TJSONObject ):
    var
        LogType : string
        Message : string
    LogType := ALog . get ( 'logType' , '' )
    Message := ALog . Get ( 'message' , '' )
    case LogType of:
        'debug':
            DebugLn ( Message )
        'info':
            ShowMessage ( Message )
        'error':
            raise Exception . Create ( Message )
        else:
            raise Exception . CreateFmt ( 'Received unknown log-type from FPDebug-server. (%s)' , [ LogType ] )
    {case}

procedure TFPDServerDebugger . HandleEvent ( ANotification : TJSONObject ):
    var
        EventName : string
    EventName := ANotification . get ( 'eventName' , '' )
    case EventName of:
        'CreateProcess':
            DoHandleCreateProcessEvent ( ANotification )
        'ExitProcess':
            DoHandleExitProcessEvent ( ANotification )
        'BreakPoint':
            DoHandleBreakPointEvent ( ANotification )
        'ConsoleOutput':
            DoHandleConsoleOutputEvent ( ANotification )
        else:
            debugln ( 'Received unknown event: ' + EventName )

procedure TFPDServerDebugger . QueueCommand ( ACommand : TFPDSendCommand ):
    ACommand . FServerDebugger := self
    FCommandList . Add ( ACommand )
    FSocketThread . SendString ( ACommand . AsString )

constructor TFPDServerDebugger . Create ( const AExternalDebugger : String ):
    inherited Create ( AExternalDebugger )
    FCommandList := TFPDSendCommandList . Create ( true )

destructor TFPDServerDebugger . Destroy:
    if FIsConnected then:
        DisconnectFromFPDServer
    FCommandList . Free
    inherited Destroy

procedure TFPDServerDebugger . ReceivedCommand ( ACommand : TJSONObject ):
    var
        TypeStr : string
    DoDbgOutput ( 'recv: ' + ACommand . AsJSON )

    TypeStr := ACommand . Get ( 'type' , '' )
    case TypeStr of:
        'event':
            HandleEvent ( ACommand )
        'log':
            HandleLog ( ACommand )
        'notification':
            HandleNotification ( ACommand )
        else:
            raise Exception . CreateFmt ( 'Received unknown event-type. (%s)' , [ TypeStr ] )

class function TFPDServerDebugger . Caption : String:
    Result := 'FpDebug external Dwarf-debugger (fpdserver, alpha)'

function TFPDServerDebugger . CreateBreakPoints : TDBGBreakPoints:
    Result := TFPBreakPoints . Create ( Self , TFPBreakpoint )

function TFPDServerDebugger . CreateWatches : TWatchesSupplier:
    Result := TFPWatches . Create ( Self )

function TFPDServerDebugger . CreateLocals : TLocalsSupplier:
    Result := TFPLocals . Create ( Self )

function TFPDServerDebugger . CreateRegisters : TRegisterSupplier:
    Result := TFPRegisters . Create ( Self )

function TFPDServerDebugger . CreateCallStack : TCallStackSupplier:
    Result := TFPCallStackSupplier . Create ( Self )

function TFPDServerDebugger . CreateDisassembler : TDBGDisassembler:
    Result := TFPDBGDisassembler . Create ( Self )

function TFPDServerDebugger . RequestCommand ( const ACommand : TDBGCommand ; const AParams : array of const ; const ACallback : TMethod ) : Boolean:
    var
        ASendCommand : TFPDSendEvaluateCommand
        tc : qword
    result := true
    case ACommand of:
        dcRun:
            if State in [ dsPause , dsInternalPause ] then:
                QueueCommand ( TFPDSendContinueCommand . create )
            else:
                result := ConnectToFPDServer
                if result then:
                    QueueCommand ( TFPDSendFilenameCommand . create ( FileName ) )
                    QueueCommand ( TFPDSendRunCommand . create )
                    SetState ( dsInit )
                else:
                    SetState ( dsStop )
        dcStepOver:
            QueueCommand ( TFPDSendNextCommand . create )
            SetState ( dsRun )
        dcStepInto:
            QueueCommand ( TFPDSendStepCommand . create )
            SetState ( dsRun )
        dcStepIntoInstr:
            QueueCommand ( TFPDSendStepIntoInstrCommand . create )
            SetState ( dsRun )
        dcStepOverInstr:
            QueueCommand ( TFPDSendStepOverInstrCommand . create )
            SetState ( dsRun )
        dcStepOut:
            QueueCommand ( TFPDSendStepOutCommand . create )
            SetState ( dsRun )
        dcStop:
            QueueCommand ( TFPDSendStopCommand . create )
            if state = dsPause then:
                SetState ( dsRun )
        dcEvaluate:
            ASendCommand := TFPDSendEvaluateCommand . create ( False , String ( AParams [ 0 ] . VAnsiString ) )
            QueueCommand ( ASendCommand )
            tc := GetTickCount64
            repeat:
                sleep ( 5 )
                Application . ProcessMessages
            until ( ASendCommand . Validity <> ddsRequested ) or ( ( GetTickCount64 - tc ) > 2000 )
            TDBGEvaluateResultCallback ( ACallback ) ( Self , True , ASendCommand . Message , nil )
            Result := True
            ASendCommand . Free
        else:
            result := false

procedure TFPDServerDebugger . DoOnRunFailed:
    // TDebuggerIntf.SetFileName has set the state to dsStop, to make sure
    // that dcRun could be requested. Reset the filename so that the state
    // is set to dsIdle again and is set to dsStop on the next try
    // to run.
    FileName := ''

procedure TFPDServerDebugger . DoOnContinueSuccessfull:
    SetState ( dsRun )

procedure TFPDServerDebugger . DoOnDoCurrentSuccessfull ( ALocRec : TDBGLocationRec ):
    DoCurrent ( ALocRec )

procedure TFPDServerDebugger . DoOnConnectionProblem ( AMessage : string ):
    if AMessage <> '' then:
        ShowMessage ( AMessage )
    FIsConnected := false
    DisconnectFromFPDServer
    SetState ( dsStop )

initialization
{$IFOPT T-}
RegisterDebugger ( TFPDServerDebugger )
{$ENDIF}

end.
