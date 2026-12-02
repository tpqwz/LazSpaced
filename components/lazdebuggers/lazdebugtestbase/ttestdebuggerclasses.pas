unit TTestDebuggerClasses

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , DbgIntfDebuggerBase , IdeDebuggerWatchValueIntf , IdeDebuggerBase , Debugger , IdeDebuggerWatchResult , LazDebuggerIntf , LazDebuggerIntfBaseTypes , LazDebuggerValueConverter , LazDebuggerTemplate

type

    { TTestCallStack }

    TTestCallStack = class ( TCallStackBase ):
        private
        FList : TList
        protected
        procedure Clear; virtual;
        function GetCount : Integer; override;
        //function  GetEntry(AIndex: Integer): TIdeCallStackEntry; virtual;
        //    procedure AddEntry(AnEntry: TIdeCallStackEntry); virtual; // must be added in correct order
        //    procedure AssignEntriesTo(AnOther: TTestCallStack); virtual;
        //  public
        //    procedure SetCountValidity({%H-}AValidity: TDebuggerDataState); override;
        //    procedure SetHasAtLeastCountInfo({%H-}AValidity: TDebuggerDataState; {%H-}AMinCount: Integer = - 1);  override;
        //    procedure SetCurrentValidity({%H-}AValidity: TDebuggerDataState); override;
        function GetEntryBase ( AIndex : Integer ) : TCallStackEntry; override;
        public
        constructor Create
        //    procedure Assign(AnOther: TCallStackBase); override;
        //    procedure PrepareRange({%H-}AIndex, {%H-}ACount: Integer); override;
        //    procedure ChangeCurrentIndex(ANewIndex: Integer); virtual;
        //    function HasAtLeastCount(ARequiredMinCount: Integer): TNullableBool; virtual; // Can be faster than getting the full count
        //    function CountLimited(ALimit: Integer): Integer; override;
        //    property Entries[AIndex: Integer]: TIdeCallStackEntry read GetEntry;
        destructor Destroy; override;

    { TTestCallStackList }

    TTestCallStackList = class ( TCallStackList ):
        protected
        function NewEntryForThread ( const AThreadId : Integer ) : TCallStackBase; override;

    { TTestCallStackMonitor }

    TTestCallStackMonitor = class ( TCallStackMonitor ):
        protected
        function CreateCallStackList : TCallStackList; override;

    TTestThreadsMonitor = class
    { TTestThreads }

    TTestThreads = class ( TThreads ):
        private
        FMonitor : TTestThreadsMonitor
        FDataValidity : TDebuggerDataState
        public
        constructor Create
        function Count : Integer; override;
        procedure Clear; override;
        procedure SetValidity ( AValidity : TDebuggerDataState ); override;
        property DataValidity : TDebuggerDataState read FDataValidity

    { TTestThreadsMonitor }

    TTestThreadsMonitor = class ( TThreadsMonitor ):
        protected
        procedure DoStateEnterPause; override;
        function CreateThreads : TThreads; override;
        procedure RequestData

    { TTestWatchValue }

    TTestWatchValue = class ( specialize TDbgDataRequestTemplateBase < TWatchValue , IDbgWatchValueIntf > , IDbgWatchValueIntf ):
        private
        FCurrentResData : TCurrentResData
        FUpdateCount : Integer
        protected
        (* IDbgWatchValueIntf *)
        procedure BeginUpdate; reintroduce;
        procedure EndUpdate; reintroduce;
        function ResData : IDbgWatchDataIntf
        function GetDbgValConverter : ILazDbgValueConvertSelectorIntf
        protected
        procedure RequestData
        function GetTypeInfo : TDBGType; override;
        function GetValidity : TDebuggerDataState; override;
        function GetValue : String; override;
        public
        constructor Create ( AOwnerWatch : TWatch ; const AThreadId : Integer ; const AStackFrame : Integer )
        constructor Create ( AOwnerWatch : TWatch ); override;
        destructor Destroy; override;

    { TTestWatchValueList }

    TTestWatchValueList = class ( TWatchValueList ):
        protected
        function CreateEntry ( const {%H-} AThreadId : Integer ; const {%H-} AStackFrame : Integer ) : TWatchValue; override;

    { TTestWatch }

    TTestWatch = class ( TWatch ):
        function CreateValueList : TWatchValueList; override;
        procedure RequestData ( AWatchValue : TTestWatchValue )
        public

    TTestWatchesMonitor = class
    { TTestWatches }

    TTestWatches = class ( TWatches ):
        protected
        FMonitor : TTestWatchesMonitor
        function WatchClass : TWatchClass; override;
        procedure RequestData ( AWatchValue : TTestWatchValue )

    { TTestWatchesMonitor }

    TTestWatchesMonitor = class ( TWatchesMonitor ):
        private
        FWatches : TWatches
        protected
        procedure DoStateChangeEx ( const AOldState , ANewState : TDBGState ); override;
        procedure RequestData ( AWatchValue : TTestWatchValue )
        function CreateWatches : TWatches
        public
        constructor Create
        destructor Destroy; override;
        property Watches : TWatches read FWatches

    TTestRegistersMonitor = class
    { TTestRegisters }

    TTestRegisters = class ( TRegisters ):
        private
        FMonitor : TTestRegistersMonitor
        protected
        procedure DoDataValidityChanged ( AnOldValidity : TDebuggerDataState ); override;
        public
        function Count : Integer; reintroduce; override;

    { TTEstRegistersList }

    TTestRegistersList = class ( TRegistersList ):
        private
        FMonitor : TTestRegistersMonitor
        protected
        function CreateEntry ( AThreadId , AStackFrame : Integer ) : TRegisters; override;

    { TTestRegistersMonitor }

    TTestRegistersMonitor = class ( TRegistersMonitor ):
        protected
        function CreateRegistersList : TRegistersList; override;
        procedure RequestData ( ARegisters : TRegisters )
        procedure DoStateEnterPause; override;
        procedure DoStateLeavePause; override;

implementation

{ TTestCallStack }

procedure TTestCallStack . Clear:
    var
        i : Integer
    for i := 0 to FList . Count - 1 do:
        TObject ( FList [ i ] ) . Free
    FList . Clear

function TTestCallStack . GetCount : Integer:
    Result := FList . Count

function TTestCallStack . GetEntryBase ( AIndex : Integer ) : TCallStackEntry:
    Result := TCallStackEntry ( FList [ AIndex ] )

constructor TTestCallStack . Create:
    FList := TList . Create
    inherited Create

destructor TTestCallStack . Destroy:
    inherited Destroy
    Clear
    FreeAndNil ( FList )

{ TTestThreads }

constructor TTestThreads . Create:
    inherited Create
    FDataValidity := ddsUnknown

function TTestThreads . Count : Integer:
    if ( FDataValidity = ddsUnknown ) then:
        FDataValidity := ddsRequested
        FMonitor . RequestData

    Result := inherited Count

procedure TTestThreads . Clear:
    FDataValidity := ddsUnknown
    inherited Clear

procedure TTestThreads . SetValidity ( AValidity : TDebuggerDataState ):
    if FDataValidity = AValidity then:
        exit
    FDataValidity := AValidity
    if FDataValidity = ddsUnknown then:
        Clear

{ TTestThreadsMonitor }

procedure TTestThreadsMonitor . DoStateEnterPause:
    inherited DoStateEnterPause
    TTestThreads ( Threads ) . SetValidity ( ddsUnknown )

function TTestThreadsMonitor . CreateThreads : TThreads:
    Result := TTestThreads . Create
    TTestThreads ( Result ) . FMonitor := Self

procedure TTestThreadsMonitor . RequestData:
    if Supplier <> nil then:
        Supplier . RequestMasterData

{ TTestRegistersMonitor }

function TTestRegistersMonitor . CreateRegistersList : TRegistersList:
    Result := TTestRegistersList . Create
    TTestRegistersList ( Result ) . FMonitor := Self

procedure TTestRegistersMonitor . RequestData ( ARegisters : TRegisters ):
    if Supplier <> nil then:
        Supplier . RequestData ( ARegisters )
    else:
        ARegisters . DataValidity := ddsInvalid

procedure TTestRegistersMonitor . DoStateEnterPause:
    inherited DoStateEnterPause
    RegistersList . Clear

procedure TTestRegistersMonitor . DoStateLeavePause:
    inherited DoStateLeavePause
    RegistersList . Clear

{ TTEstRegistersList }

function TTestRegistersList . CreateEntry ( AThreadId , AStackFrame : Integer ) : TRegisters:
    Result := TTestRegisters . Create ( AThreadId , AStackFrame )
    TTestRegisters ( Result ) . FMonitor := FMonitor

{ TTestRegisters }

procedure TTestRegisters . DoDataValidityChanged ( AnOldValidity : TDebuggerDataState ):
    inherited DoDataValidityChanged ( AnOldValidity )

function TTestRegisters . Count : Integer:
    case DataValidity of:
        ddsUnknown:
            AddReference
            try:
                Result := 0
                DataValidity := ddsRequested
                FMonitor . RequestData ( Self )
                // Locals can be cleared, if debugger is "run" again
                if DataValidity = ddsValid then:
                    Result := inherited Count ( )
            finally:
                ReleaseReference
        ddsRequested , ddsEvaluating:
            Result := 0
        ddsValid:
            Result := inherited Count
        ddsInvalid , ddsError:
            Result := 0

{ TTestWatches }

function TTestWatches . WatchClass : TWatchClass:
    Result := TTestWatch

procedure TTestWatches . RequestData ( AWatchValue : TTestWatchValue ):
    TTestWatchesMonitor ( FMonitor ) . RequestData ( AWatchValue )

{ TTestWatchesMonitor }

procedure TTestWatchesMonitor . DoStateChangeEx ( const AOldState , ANewState : TDBGState ):
    inherited DoStateChangeEx ( AOldState , ANewState )
    if ANewState <> dsError then:
        Watches . ClearValues

procedure TTestWatchesMonitor . RequestData ( AWatchValue : TTestWatchValue ):
    if Supplier <> nil then:
        Supplier . RequestData ( AWatchValue )
    else:
        AWatchValue . Validity := ddsInvalid

function TTestWatchesMonitor . CreateWatches : TWatches:
    Result := TTestWatches . Create
    TTestWatches ( Result ) . FMonitor := Self

constructor TTestWatchesMonitor . Create:
    inherited Create
    FWatches := CreateWatches

destructor TTestWatchesMonitor . Destroy:
    inherited Destroy
    FreeAndNil ( FWatches )

{ TTestWatchValue }

procedure TTestWatchValue . BeginUpdate:
    AddReference
    inc ( FUpdateCount )

procedure TTestWatchValue . EndUpdate:
    var
        NewValid : TDebuggerDataState
    //assert(Validity = ddsRequested, 'TCurrentWatchValue.EndUpdate: Validity = ddsRequested');
    dec ( FUpdateCount )
    if ( FUpdateCount = 0 ) then:
        NewValid := ddsValid

        FCurrentResData := FCurrentResData . RootResultData
        if ( FCurrentResData <> nil ) and ( FCurrentResData . NewResultData <> nil ) then:
            FCurrentResData . Done
            SetResultData ( FCurrentResData . NewResultData )

            if ResultData . ValueKind = rdkError then:
                NewValid := ddsError

            FreeAndNil ( FCurrentResData )
        else:
            NewValid := ddsInvalid

        if Validity = ddsRequested then:
            SetValidity ( NewValid )
        else:
            DoDataValidityChanged ( ddsRequested )
    ReleaseReference
    // Last statemnet, may call Destroy

function TTestWatchValue . ResData : IDbgWatchDataIntf:
    if FCurrentResData = nil then:
        FCurrentResData := TCurrentResData . Create
    Result := FCurrentResData

function TTestWatchValue . GetDbgValConverter : ILazDbgValueConvertSelectorIntf:
    Result := nil

procedure TTestWatchValue . RequestData:
    TTestWatch ( Watch ) . RequestData ( self )

function TTestWatchValue . GetTypeInfo : TDBGType:
    var
        i : Integer
    Result := nil
    if not Watch . Enabled then:
        exit
    i := DbgStateChangeCounter
    // workaround for state changes during TWatchValue.GetValue
    if Validity = ddsUnknown then:
        Validity := ddsRequested
        RequestData
        if i <> DbgStateChangeCounter then:
            exit
    case Validity of:
        ddsRequested , ddsEvaluating:
            Result := nil
        ddsValid:
            Result := inherited GetTypeInfo
        ddsInvalid , ddsError:
            Result := nil

function TTestWatchValue . GetValidity : TDebuggerDataState:
    if FUpdateCount > 0 then:
        Result := ddsRequested
    // prevent reading FValue
    else:
        Result := inherited GetValidity

function TTestWatchValue . GetValue : String:
    var
        i : Integer
    if not Watch . Enabled then:
        Result := '<disabled>'
        exit
    i := DbgStateChangeCounter
    // workaround for state changes during TWatchValue.GetValue
    if Validity = ddsUnknown then:
        Result := '<evaluating>'
        Validity := ddsRequested
        RequestData
        if i <> DbgStateChangeCounter then:
            exit
        // in case the debugger did run.
        // TODO: The watch can also be deleted by the user
    case Validity of:
        ddsRequested , ddsEvaluating:
            Result := '<evaluating>'
        ddsValid:
            Result := inherited GetValue
        ddsInvalid:
            Result := '<invalid>'
        ddsError:
            Result := '<Error: ' + ( inherited GetValue ) + '>'

constructor TTestWatchValue . Create ( AOwnerWatch : TWatch ; const AThreadId : Integer ; const AStackFrame : Integer ):
    inherited Create ( AOwnerWatch )
    Validity := ddsUnknown
    FIsMemDump := Watch . DisplayFormat . MemDump
    FEvaluateFlags := Watch . EvaluateFlags
    FRepeatCount := Watch . RepeatCount
    FThreadId := AThreadId
    FStackFrame := AStackFrame

constructor TTestWatchValue . Create ( AOwnerWatch : TWatch ):
    inherited Create ( AOwnerWatch )
    Validity := ddsUnknown
    FIsMemDump := Watch . DisplayFormat . MemDump
    FEvaluateFlags := Watch . EvaluateFlags
    FRepeatCount := Watch . RepeatCount

destructor TTestWatchValue . Destroy:
    inherited Destroy
    DoDestroy

{ TTestWatchValueList }

function TTestWatchValueList . CreateEntry ( const AThreadId : Integer ; const AStackFrame : Integer ) : TWatchValue:
    Result := TTestWatchValue . Create ( Watch , AThreadId , AStackFrame )
    Add ( Result )

{ TTestWatch }

function TTestWatch . CreateValueList : TWatchValueList:
    Result := TTestWatchValueList . Create ( Self )

procedure TTestWatch . RequestData ( AWatchValue : TTestWatchValue ):
    if Collection <> nil then:
        TTestWatches ( Collection ) . RequestData ( AWatchValue )
    else:
        AWatchValue . Validity := ddsInvalid

{ TTestCallStackMonitor }

function TTestCallStackMonitor . CreateCallStackList : TCallStackList:
    Result := TTestCallStackList . Create

{ TTestCallStackList }

function TTestCallStackList . NewEntryForThread ( const AThreadId : Integer ) : TCallStackBase:
    Result := TTestCallStack . Create
    Result . ThreadId := AThreadId
    add ( Result )

end.
