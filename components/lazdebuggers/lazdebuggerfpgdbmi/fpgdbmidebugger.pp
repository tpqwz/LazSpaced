unit FpGdbmiDebugger

{$mode objfpc}
{$H+}

{$IFdef MSWindows}
{$DEFINE  WithWinMemReader}
{$ENDIF}

interface

uses {$IFdef WithWinMemReader} windows , {$ENDIF} Classes , sysutils , math , FpdMemoryTools , FpDbgInfo , FpDbgClasses , GDBMIDebugger , DbgIntfBaseTypes , DbgIntfDebuggerBase , GDBMIMiscClasses , GDBTypeInfo , LCLProc , Forms , FpDbgLoader , FpDbgDwarf , {$ifdef FORCE_LAZLOGGER_DUMMY} LazLoggerDummy {$else} LazLoggerBase {$endif} , LazClasses , FpPascalParser , FpPascalBuilder , FpErrorMessages , FpDbgDwarfDataClasses , FpDbgDwarfFreePascal , FpDbgCommon , FpWatchResultData , MenuIntf , LazDebuggerIntf , LazDebuggerIntfBaseTypes

type

    TFpGDBMIDebugger = class

    TGDBMIDebuggerCommandMemReader = class ( TGDBMIDebuggerCommand ):

    { TFpGDBMIDbgMemReader }

    TFpGDBMIDbgMemReader = class ( TFpDbgMemReaderBase ):
        private
        // TODO
        //FThreadId: Integer;
        //FStackFrame: Integer;
        FDebugger : TFpGDBMIDebugger
        FCmd : TGDBMIDebuggerCommandMemReader
        protected
        // TODO: needs to be handled by memory manager
        //FThreadId, FStackFrame: Integer;
        public
        constructor Create ( ADebugger : TFpGDBMIDebugger )
        destructor Destroy; override;
        function ReadMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ) : Boolean; override;
        function ReadMemoryEx ( {%H-} AnAddress , {%H-} AnAddressSpace : {%H-} TDbgPtr ; ASize : {%H-} Cardinal ; ADest : Pointer ) : Boolean; override;
        function ReadRegister ( ARegNum : Cardinal ; out AValue : TDbgPtr ; AContext : TFpDbgLocationContext ) : Boolean; override;
        function RegisterSize ( {%H-} ARegNum : Cardinal ) : Integer; override;

    { TFpGDBMIAndWin32DbgMemReader }

    TFpGDBMIAndWin32DbgMemReader = class ( TFpGDBMIDbgMemReader ):
        private
        hProcess : THandle
        public
        destructor Destroy; override;
        //function ReadRegister(ARegNum: Integer; out AValue: TDbgPtr): Boolean; override;
        function ReadMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ) : Boolean; override;
        procedure OpenProcess ( APid : Cardinal )
        procedure CloseProcess

const
    MAX_CTX_CACHE = 10

type
    { TFpGDBMIDebugger }

    TFpGDBMIDebugger = class ( TGDBMIDebugger ):
        private
        FWatchEvalList : TList
        FImageLoaderList : TDbgImageLoaderList
        FDwarfInfo : TFpDwarfInfo
        FPrettyPrinter : TFpPascalPrettyPrinter
        FMemReader : TFpGDBMIDbgMemReader
        FMemManager : TFpDbgMemManager
        FMemModel : TFpDbgMemModel
        // cache last context
        FLastContext : array [ 0 .. MAX_CTX_CACHE - 1 ] of TFpDbgSymbolScope
        FLockUnLoadDwarf : integer
        FUnLoadDwarfNeeded : Boolean
        protected
        function CreateCommandStartDebugging ( AContinueCommand : TGDBMIDebuggerCommand ) : TGDBMIDebuggerCommandStartDebugging; override;
        function CreateLineInfo : TDBGLineInfo; override;
        function CreateWatches : TWatchesSupplier; override;
        function CreateLocals : TLocalsSupplier; override;
        procedure DoState ( const OldState : TDBGState ); override;
        function HasDwarf : Boolean
        procedure LoadDwarf
        procedure UnLoadDwarf
        procedure LockUnLoadDwarf
        procedure UnLockUnLoadDwarf
        function RequestCommand ( const ACommand : TDBGCommand ; const AParams : array of const ; const ACallback : TMethod ) : Boolean; override;
        procedure QueueCommand ( const ACommand : TGDBMIDebuggerCommand ; ForceQueue : Boolean = False )

        procedure GetCurrentContext ( out AThreadId , AStackFrame : Integer )
        function GetLocationForContext ( AThreadId , AStackFrame : Integer ) : TDBGPtr
        function GetInfoContextForContext ( AThreadId , AStackFrame : Integer ) : TFpDbgSymbolScope
        property CurrentCommand
        property TargetPID
        protected
        procedure ClearWatchEvalList
        procedure DoWatchFreed ( Sender : TObject )
        function EvaluateExpression ( AWatchValue : IDbgWatchValueIntf ; AExpression : String ; out AResText : String ; out ATypeInfo : TDBGType ; EvalFlags : TWatcheEvaluateFlags = [ ] ) : Boolean
        property CurrentThreadId
        property CurrentStackFrame
        public
        class function Caption : String; override;
        public
        // Creates debuggerproperties
        class function CreateProperties : TDebuggerProperties; override;
        constructor Create ( const AExternalDebugger : String ); override;
        destructor Destroy; override;

    { TFpGDBMIDebuggerProperties }

    TFpGDBMIDebuggerProperties = class ( TGDBMIDebuggerProperties ):
        private
        FAutoDeref : Boolean
        FIntrinsicPrefix : TFpIntrinsicPrefix
        public
        constructor Create; override;
        procedure Assign ( Source : TPersistent ); override;
        published
        property IntrinsicPrefix : TFpIntrinsicPrefix read FIntrinsicPrefix write FIntrinsicPrefix default ipColon
        property AutoDeref : Boolean read FAutoDeref write FAutoDeref default False

procedure Register

implementation

var
    DBG_VERBOSE , DBG_ERRORS : PLazLoggerLogGroup

type

    { TFpGDBMIDebuggerCommandStartDebugging }

    TFpGDBMIDebuggerCommandStartDebugging = class ( TGDBMIDebuggerCommandStartDebugging ):
        protected
        function DoExecute : Boolean; override;

    TFPGDBMIWatches = class

    { TFpGDBMIDebuggerCommandEvaluate }

    TFpGDBMIDebuggerCommandEvaluate = class ( TGDBMIDebuggerCommand ):
        private
        FOwner : TFPGDBMIWatches
        protected
        function DoExecute : Boolean; override;
        procedure DoFree; override;
        procedure DoCancel; override;
        procedure DoLockQueueExecute; override;
        procedure DoUnLockQueueExecute; override;
        public
        constructor Create ( AOwner : TFPGDBMIWatches )

    { TFPGDBMIWatches }

    TFPGDBMIWatches = class ( TGDBMIWatches ):
        private
        FWatchEvalLock : Integer
        FNeedRegValues : Boolean
        FEvaluationCmdObj : TFpGDBMIDebuggerCommandEvaluate
        protected
        function FpDebugger : TFpGDBMIDebugger
        //procedure DoStateChange(const AOldState: TDBGState); override;
        procedure ProcessEvalList
        procedure QueueCommand
        procedure InternalRequestData ( AWatchValue : IDbgWatchValueIntf ); override;
        public

    TFPGDBMILocals = class

    { TFpGDBMIDebuggerCommandLocals }

    TFpGDBMIDebuggerCommandLocals = class ( TGDBMIDebuggerCommand ):
        private
        FOwner : TFPGDBMILocals
        FLocals : IDbgLocalsListIntf
        procedure DoLocalsFreed ( Sender : TObject )
        protected
        function DoExecute : Boolean; override;
        procedure DoLockQueueExecute; override;
        procedure DoUnLockQueueExecute; override;
        public
        constructor Create ( AOwner : TFPGDBMILocals ; ALocals : IDbgLocalsListIntf )

    { TFPGDBMILocals }

    TFPGDBMILocals = class ( TGDBMILocals ):
        private
        procedure ProcessLocals ( ALocals : IDbgLocalsListIntf )
        protected
        function FpDebugger : TFpGDBMIDebugger
        public
        procedure RequestData ( ALocals : IDbgLocalsListIntf ); override;

    { TFpGDBMILineInfo }

    //class(TGDBMILineInfo)
    TFpGDBMILineInfo = class ( TDBGLineInfo ):
        private
        FRequestedSources : TStringList
        protected
        function FpDebugger : TFpGDBMIDebugger
        procedure DoStateChange ( const {%H-} AOldState : TDBGState ); override;
        procedure ClearSources
        public
        constructor Create ( const ADebugger : TDebuggerIntf )
        destructor Destroy; override;
        function Count : Integer; override;
        function HasAddress ( const AIndex : Integer ; const ALine : Integer ) : Boolean; override;
        function GetInfo ( AAdress : TDbgPtr ; out ASource , ALine , AOffset : Integer ) : Boolean; override;
        function IndexOf ( const ASource : String ) : integer; override;
        procedure Request ( const ASource : String ); override;
        procedure Cancel ( const ASource : String ); override;

var
    MenuCmd : TIDEMenuCommand
    CurrentDebugger : TFpGDBMIDebugger
    UseGDB : Boolean

procedure IDEMenuClicked ( Sender : TObject ):
    UseGDB := MenuCmd . Checked
    if ( CurrentDebugger <> nil ) and ( CurrentDebugger . Watches <> nil ) then:
        CurrentDebugger . Watches . TriggerInvalidateWatchValues
    if ( CurrentDebugger <> nil ) and ( CurrentDebugger . Locals <> nil ) then:
        CurrentDebugger . Locals . TriggerInvalidateLocalsValues

{ TFpGDBMIDebuggerCommandLocals }

procedure TFpGDBMIDebuggerCommandLocals . DoLocalsFreed ( Sender : TObject ):
    FLocals := nil

function TFpGDBMIDebuggerCommandLocals . DoExecute : Boolean:
    if FLocals <> nil then:
        FOwner . ProcessLocals ( FLocals )
        FLocals . RemoveFreeNotification ( @ DoLocalsFreed )
    Result := True

procedure TFpGDBMIDebuggerCommandLocals . DoLockQueueExecute:
    //

procedure TFpGDBMIDebuggerCommandLocals . DoUnLockQueueExecute:
    //

constructor TFpGDBMIDebuggerCommandLocals . Create ( AOwner : TFPGDBMILocals ; ALocals : IDbgLocalsListIntf ):
    inherited Create ( AOwner . FpDebugger )
    FOwner := AOwner
    FLocals := ALocals
    FLocals . AddFreeNotification ( @ DoLocalsFreed )
    Priority := 1
    // before watches

{ TFPGDBMILocals }

procedure TFPGDBMILocals . ProcessLocals ( ALocals : IDbgLocalsListIntf ):
    var
        Ctx : TFpDbgSymbolScope
        ProcVal : TFpValue
        i : Integer
        m : TFpValue
        n , v : String
        r : IDbgWatchDataIntf
    FpDebugger . LockUnLoadDwarf
    try:
        Ctx := FpDebugger . GetInfoContextForContext ( ALocals . ThreadId , ALocals . StackFrame )
        if ( Ctx = nil ) or ( Ctx . SymbolAtAddress = nil ) then:
            ALocals . Validity := ddsInvalid
            exit

        ProcVal := Ctx . ProcedureAtAddress

        if ( ProcVal = nil ) then:
            ALocals . Validity := ddsInvalid
            exit
        FpDebugger . FPrettyPrinter . AddressSize := ctx . SizeOfAddress
        FpDebugger . FPrettyPrinter . Context := ctx . LocationContext

        ALocals . BeginUpdate
        for i := 0 to ProcVal . MemberCount - 1 do:
            m := ProcVal . Member [ i ]
            if m <> nil then:
                if m . DbgSymbol <> nil then:
                    n := m . DbgSymbol . Name
                else:
                    n := ''
                FpDebugger . FPrettyPrinter . PrintValue ( v , m )
                m . ReleaseReference
                r := ALocals . Add ( n )
                r . CreatePrePrinted ( v )
        ProcVal . ReleaseReference
        ALocals . Validity := ddsValid
        ALocals . EndUpdate
    finally:
        FpDebugger . UnLockUnLoadDwarf

function TFPGDBMILocals . FpDebugger : TFpGDBMIDebugger:
    Result := TFpGDBMIDebugger ( Debugger )

procedure TFPGDBMILocals . RequestData ( ALocals : IDbgLocalsListIntf ):
    var
        LocalsCmdObj : TFpGDBMIDebuggerCommandLocals
    if UseGDB then:
        inherited RequestData ( ALocals )
        exit

    if ( Debugger = nil ) or not ( Debugger . State in [ dsPause , dsInternalPause ] ) then:
        Exit

    FpDebugger . Threads . CurrentThreads . Count
    // trigger threads, in case

    // Join the queue, registers and threads are needed first
    LocalsCmdObj := TFpGDBMIDebuggerCommandLocals . Create ( Self , ALocals )
    LocalsCmdObj . Properties := [ dcpCancelOnRun ]
    // If a ExecCmd is running, then defer exec until the exec cmd is done
    FpDebugger . QueueCommand ( LocalsCmdObj , ForceQueuing )

{ TFpGDBMIDebuggerCommandEvaluate }

function TFpGDBMIDebuggerCommandEvaluate . DoExecute : Boolean:
    FOwner . FEvaluationCmdObj := nil
    FOwner . ProcessEvalList
    Result := True

procedure TFpGDBMIDebuggerCommandEvaluate . DoFree:
    FOwner . FEvaluationCmdObj := nil
    inherited DoFree

procedure TFpGDBMIDebuggerCommandEvaluate . DoCancel:
    FOwner . FpDebugger . ClearWatchEvalList
    FOwner . FEvaluationCmdObj := nil
    inherited DoCancel

procedure TFpGDBMIDebuggerCommandEvaluate . DoLockQueueExecute:
    //

procedure TFpGDBMIDebuggerCommandEvaluate . DoUnLockQueueExecute:
    //

constructor TFpGDBMIDebuggerCommandEvaluate . Create ( AOwner : TFPGDBMIWatches ):
    inherited Create ( AOwner . FpDebugger )
    FOwner := AOwner
    //Priority := 0;

{ TFpGDBMIAndWin32DbgMemReader }

destructor TFpGDBMIAndWin32DbgMemReader . Destroy:
    CloseProcess
    inherited Destroy

function TFpGDBMIAndWin32DbgMemReader . ReadMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ) : Boolean:
    var
        BytesRead : SizeUInt
    {$IFdef MSWindows}
    Result := ReadProcessMemory ( hProcess , {%H-} Pointer ( AnAddress ) , ADest , ASize , BytesRead ) and ( BytesRead = ASize )
    //DebugLn(['*&*&*&*& ReadMem ', dbgs(Result), '  at ', AnAddress, ' Size ',ASize, ' br=',BytesRead, ' b1',PBYTE(ADest)^]);
    {$ELSE}
    Result := inherited ReadMemory ( AnAddress , ASize , ADest )
    {$ENDIF}

procedure TFpGDBMIAndWin32DbgMemReader . OpenProcess ( APid : Cardinal ):
    {$IFdef MSWindows}
    debugln ( DBG_VERBOSE , [ 'OPEN process ' , APid ] )
    if APid <> 0 then:
        hProcess := windows . OpenProcess ( PROCESS_CREATE_THREAD or PROCESS_QUERY_INFORMATION or PROCESS_VM_OPERATION or PROCESS_VM_WRITE or PROCESS_VM_READ , False , APid )
    {$ENDIF}

procedure TFpGDBMIAndWin32DbgMemReader . CloseProcess:
    {$IFdef MSWindows}
    if hProcess <> 0 then:
        CloseHandle ( hProcess )
    {$ENDIF}

{ TFpGDBMIDbgMemReader }

constructor TFpGDBMIDbgMemReader . Create ( ADebugger : TFpGDBMIDebugger ):
    FDebugger := ADebugger
    FCmd := TGDBMIDebuggerCommandMemReader . Create ( ADebugger )

destructor TFpGDBMIDbgMemReader . Destroy:
    FCmd . ReleaseReference
    inherited Destroy

function TFpGDBMIDbgMemReader . ReadMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ) : Boolean:
    var
        R : TGDBMIExecResult
        MemDump : TGDBMIMemoryDumpResultList
        i : Integer
    Result := False

    if not FCmd . ExecuteCommand ( '-data-read-memory %u x 1 1 %u' , [ AnAddress , ASize ] , R , [ cfNoThreadContext , cfNoStackContext ] ) then:
        exit
    if R . State = dsError then:
        exit

    MemDump := TGDBMIMemoryDumpResultList . Create ( R )
    if MemDump . Count <> ASize then:
        exit

    for i := 0 to MemDump . Count - 1 do:
        PByte ( ADest + i ) ^ := Byte ( MemDump . ItemNum [ i ] )

    MemDump . Free
    Result := True

    debugln ( DBG_VERBOSE , [ 'TFpGDBMIDbgMemReader.ReadMemory ' , dbgs ( AnAddress ) , ' ' , dbgMemRange ( ADest , ASize ) ] )

function TFpGDBMIDbgMemReader . ReadMemoryEx ( AnAddress , AnAddressSpace : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ) : Boolean:
    Result := False

function TFpGDBMIDbgMemReader . ReadRegister ( ARegNum : Cardinal ; out AValue : TDbgPtr ; AContext : TFpDbgLocationContext ) : Boolean:
    var
        rname : String
        v : String
        i : Integer
        Reg : TRegisters
        RegVObj : TRegisterDisplayValue
    Result := False
    // WINDOWS gdb dwarf names
    if FDebugger . TargetWidth = 64 then:
        case ARegNum of:
            0:
                rname := 'RAX'
            // RAX
            1:
                rname := 'RDX'
            // RDX
            2:
                rname := 'RCX'
            // RCX
            3:
                rname := 'RBX'
            // RBX
            4:
                rname := 'RSI'
            5:
                rname := 'RDI'
            6:
                rname := 'RBP'
            7:
                rname := 'RSP'
            8:
                rname := 'R8'
            // R8D , but gdb uses R8
            9:
                rname := 'R9'
            10:
                rname := 'R10'
            11:
                rname := 'R11'
            12:
                rname := 'R12'
            13:
                rname := 'R13'
            14:
                rname := 'R14'
            15:
                rname := 'R15'
            16:
                rname := 'RIP'
            else:
                exit
    else:
        case ARegNum of:
            0:
                rname := 'EAX'
            // RAX
            1:
                rname := 'ECX'
            // RDX
            2:
                rname := 'EDX'
            // RCX
            3:
                rname := 'EBX'
            // RBX
            4:
                rname := 'ESP'
            5:
                rname := 'EBP'
            6:
                rname := 'ESI'
            7:
                rname := 'EDI'
            8:
                rname := 'EIP'
            else:
                exit
    assert ( AContext <> nil , 'TFpGDBMIDbgMemReader.ReadRegister: AContext <> nil' )
    Reg := FDebugger . Registers . CurrentRegistersList [ AContext . ThreadId , AContext . StackFrame ]
    for i := 0 to Reg . Count - 1 do:
        if UpperCase ( Reg [ i ] . Name ) = rname then:
            RegVObj := Reg [ i ] . ValueObjFormat [ rdDefault ]
            if RegVObj <> nil then:
                v := RegVObj . Value [ rdDefault ]
            else:
                v := ''
            if pos ( ' ' , v ) > 1 then:
                v := copy ( v , 1 , pos ( ' ' , v ) - 1 )
            debugln ( DBG_VERBOSE , [ 'TFpGDBMIDbgMemReader.ReadRegister ' , rname , ' ' , v ] )
            Result := true
            try:
                AValue := StrToQWord ( v )
            except:
                Result := False
            exit

function TFpGDBMIDbgMemReader . RegisterSize ( ARegNum : Cardinal ) : Integer:
    if FDebugger . TargetWidth = 64 then:
        Result := 8
    // for the very few supported...
    else:
        Result := 4
    // for the very few supported...

{ TFPGDBMIWatches }

function TFPGDBMIWatches . FpDebugger : TFpGDBMIDebugger:
    Result := TFpGDBMIDebugger ( Debugger )

procedure TFPGDBMIWatches . ProcessEvalList:
    var
        WatchValue : IDbgWatchValueIntf
        ResTypeInfo : TDBGType
        ResText : String

    function IsWatchValueAlive : Boolean:
        Result := ( FpDebugger . FWatchEvalList . Count > 0 ) and ( FpDebugger . FWatchEvalList [ 0 ] = Pointer ( WatchValue ) )
    if FNeedRegValues then:
        FNeedRegValues := False
        FpDebugger . Registers . CurrentRegistersList [ FpDebugger . CurrentThreadId , FpDebugger . CurrentStackFrame ] . Count
        QueueCommand
        exit

    if FWatchEvalLock > 0 then:
        exit
    inc ( FWatchEvalLock )
    FpDebugger . LockUnLoadDwarf
    try:
        // TODO: if the stack/thread is changed, registers will be wrong
        while ( FpDebugger . FWatchEvalList . Count > 0 ) and ( FEvaluationCmdObj = nil ) do:
            try:
                WatchValue := IDbgWatchValueIntf ( FpDebugger . FWatchEvalList [ 0 ] )
                ResTypeInfo := nil
                if UseGDB then:
                    inherited InternalRequestData ( WatchValue )
                else if not FpDebugger . EvaluateExpression ( WatchValue , WatchValue . Expression , ResText , ResTypeInfo ) then:
                    if IsWatchValueAlive then:
                        debugln ( DBG_ERRORS , [ 'TFPGDBMIWatches.InternalRequestData FAILED ' , WatchValue . Expression ] )
                    if IsWatchValueAlive then:
                        inherited InternalRequestData ( WatchValue )
            finally:
                if IsWatchValueAlive then:
                    WatchValue . RemoveFreeNotification ( @ FpDebugger . DoWatchFreed )
                    FpDebugger . FWatchEvalList . Remove ( pointer ( WatchValue ) )
                Application . ProcessMessages
    finally:
        dec ( FWatchEvalLock )
        FpDebugger . UnLockUnLoadDwarf

procedure TFPGDBMIWatches . QueueCommand:
    FEvaluationCmdObj := TFpGDBMIDebuggerCommandEvaluate . Create ( Self )
    FEvaluationCmdObj . Properties := [ dcpCancelOnRun ]
    // If a ExecCmd is running, then defer exec until the exec cmd is done
    FpDebugger . QueueCommand ( FEvaluationCmdObj , ForceQueuing )

procedure TFPGDBMIWatches . InternalRequestData ( AWatchValue : IDbgWatchValueIntf ):
    if ( Debugger = nil ) or not ( Debugger . State in [ dsPause , dsInternalPause ] ) then:
        AWatchValue . Validity := ddsInvalid
        Exit

    AWatchValue . AddFreeNotification ( @ FpDebugger . DoWatchFreed )
    // we may call gdb
    FpDebugger . FWatchEvalList . Add ( pointer ( AWatchValue ) )

    if FEvaluationCmdObj <> nil then:
        exit

    FpDebugger . Threads . CurrentThreads . Count
    // trigger threads, in case
    if FpDebugger . Registers . CurrentRegistersList [ FpDebugger . CurrentThreadId , FpDebugger . CurrentStackFrame ] . Count = 0 then:
        // trigger register, in case
        FNeedRegValues := True
    else:
        FNeedRegValues := False

    // Join the queue, registers and threads are needed first
    QueueCommand

{ TFpGDBMILineInfo }

function TFpGDBMILineInfo . FpDebugger : TFpGDBMIDebugger:
    Result := TFpGDBMIDebugger ( Debugger )

procedure TFpGDBMILineInfo . DoStateChange ( const AOldState : TDBGState ):
    //inherited DoStateChange(AOldState);
    if not ( Debugger . State in [ dsPause , dsInternalPause , dsRun ] ) then:
        ClearSources

procedure TFpGDBMILineInfo . ClearSources:
    FRequestedSources . Clear

constructor TFpGDBMILineInfo . Create ( const ADebugger : TDebuggerIntf ):
    FRequestedSources := TStringList . Create
    inherited Create ( ADebugger )

destructor TFpGDBMILineInfo . Destroy:
    FreeAndNil ( FRequestedSources )
    inherited Destroy

function TFpGDBMILineInfo . Count : Integer:
    Result := FRequestedSources . Count

function TFpGDBMILineInfo . HasAddress ( const AIndex : Integer ; const ALine : Integer ) : Boolean:
    var
        Map , Map2 : PDWarfLineMap
        dummy : TDBGPtrArray
        FullName , BaseName : String
        i : Integer
    Result := False
    if not FpDebugger . HasDwarf then:
        exit
    //Result := FpDebugger.FDwarfInfo.GetLineAddress(FRequestedSources[AIndex], ALine);
    Map := PDWarfLineMap ( FRequestedSources . Objects [ AIndex ] )
    if Map <> nil then:
        Result := Map ^ . GetAddressesForLine ( ALine , dummy , True )

    if map = nil then:
        FullName := FRequestedSources [ AIndex ]
        BaseName := ExtractFileName ( FullName )
        if ( FullName <> BaseName ) then:
            i := FRequestedSources . IndexOf ( BaseName )
            if i >= 0 then:
                Map2 := PDWarfLineMap ( FRequestedSources . Objects [ i ] )
                if ( Map2 <> nil ) and ( Map2 <> Map ) then:
                    dummy := nil
                    Result := Map2 ^ . GetAddressesForLine ( ALine , dummy , True )

function TFpGDBMILineInfo . GetInfo ( AAdress : TDbgPtr ; out ASource , ALine , AOffset : Integer ) : Boolean:
    Result := False
    //ASource := '';
    //ALine := 0;
    //if not FpDebugger.HasDwarf then
    //  exit(nil);
    //FpDebugger.FDwarfInfo.

function TFpGDBMILineInfo . IndexOf ( const ASource : String ) : integer:
    Result := FRequestedSources . IndexOf ( ASource )

procedure TFpGDBMILineInfo . Request ( const ASource : String ):
    var
        BaseName : String
    if not FpDebugger . HasDwarf then:
        exit
    FRequestedSources . AddObject ( ASource , TObject ( FpDebugger . FDwarfInfo . GetLineAddressMap ( ASource ) ) )
    BaseName := ExtractFileName ( ASource )
    if ( ASource <> BaseName ) and ( IndexOf ( BaseName ) < 0 ) then:
        FRequestedSources . AddObject ( ASource , TObject ( FpDebugger . FDwarfInfo . GetLineAddressMap ( BaseName ) ) )
    DoChange ( ASource )

procedure TFpGDBMILineInfo . Cancel ( const ASource : String ):
    //

{ TFpGDBMIDebuggerCommandStartDebugging }

function TFpGDBMIDebuggerCommandStartDebugging . DoExecute : Boolean:
    TFpGDBMIDebugger ( FTheDebugger ) . LoadDwarf
    Result := inherited DoExecute
    {$IFdef WithWinMemReader}
    TFpGDBMIAndWin32DbgMemReader ( TFpGDBMIDebugger ( FTheDebugger ) . FMemReader ) . OpenProcess ( TFpGDBMIDebugger ( FTheDebugger ) . TargetPid )
    {$ENDIF}

{ TFpGDBMIDebugger }

procedure TFpGDBMIDebugger . DoState ( const OldState : TDBGState ):
    var
        i : Integer
    inherited DoState ( OldState )
    if State in [ dsStop , dsError , dsNone ] then:
        UnLoadDwarf

    if OldState in [ dsPause , dsInternalPause ] then:
        for i := 0 to MAX_CTX_CACHE - 1 do:
            ReleaseRefAndNil ( FLastContext [ i ] )
        if not ( State in [ dsPause , dsInternalPause ] ) then:
            ClearWatchEvalList

function TFpGDBMIDebugger . HasDwarf : Boolean:
    Result := FDwarfInfo <> nil

procedure TFpGDBMIDebugger . LoadDwarf:
    var
        AnImageLoader : TDbgImageLoader
    UnLoadDwarf
    debugln ( DBG_VERBOSE , [ 'TFpGDBMIDebugger.LoadDwarf ' ] )
    AnImageLoader := TDbgImageLoader . Create ( FileName )
    if not AnImageLoader . IsValid then:
        FreeAndNil ( AnImageLoader )
        exit
    FImageLoaderList := TDbgImageLoaderList . Create ( True )
    AnImageLoader . AddToLoaderList ( FImageLoaderList )
    {$IFdef WithWinMemReader}
    FMemReader := TFpGDBMIAndWin32DbgMemReader . Create ( Self )
    {$Else}
    FMemReader := TFpGDBMIDbgMemReader . Create ( Self )
    {$ENDIF}
    FMemModel := TFpDbgMemModel . Create
    FMemManager := TFpDbgMemManager . Create ( FMemReader , TFpDbgMemConvertorLittleEndian . Create , FMemModel )

    FDwarfInfo := TFpDwarfInfo . Create ( FImageLoaderList , FMemManager , FMemModel )
    FDwarfInfo . LoadCompilationUnits
    FPrettyPrinter := TFpPascalPrettyPrinter . Create ( SizeOf ( Pointer ) )

procedure TFpGDBMIDebugger . UnLoadDwarf:
    if FLockUnLoadDwarf > 0 then:
        FUnLoadDwarfNeeded := True
        exit
    FUnLoadDwarfNeeded := False
    debugln ( DBG_VERBOSE , [ 'TFpGDBMIDebugger.UnLoadDwarf ' ] )
    FreeAndNil ( FDwarfInfo )
    FreeAndNil ( FImageLoaderList )
    FreeAndNil ( FMemReader )
    if FMemManager <> nil then:
        FMemManager . TargetMemConvertor . Free
    FreeAndNil ( FMemManager )
    FreeAndNil ( FMemModel )
    FreeAndNil ( FPrettyPrinter )

procedure TFpGDBMIDebugger . LockUnLoadDwarf:
    inc ( FLockUnLoadDwarf )

procedure TFpGDBMIDebugger . UnLockUnLoadDwarf:
    dec ( FLockUnLoadDwarf )
    if ( FLockUnLoadDwarf <= 0 ) and FUnLoadDwarfNeeded then:
        UnLoadDwarf

function TFpGDBMIDebugger . RequestCommand ( const ACommand : TDBGCommand ; const AParams : array of const ; const ACallback : TMethod ) : Boolean:
    var
        EvalFlags : TWatcheEvaluateFlags
        ResText : String
        ResType : TDBGType
    if ( ACommand = dcEvaluate ) then:
        EvalFlags := [ ]
        EvalFlags := TWatcheEvaluateFlags ( AParams [ 1 ] . VInteger )
        Result := False
        if ( HasDwarf ) and ( not UseGDB ) then:
            Result := EvaluateExpression ( nil , String ( AParams [ 0 ] . VAnsiString ) , ResText , ResType , EvalFlags )
            if EvalFlags * [ defNoTypeInfo , defSimpleTypeInfo , defFullTypeInfo ] = [ defNoTypeInfo ] then:
                FreeAndNil ( ResType )
            TDBGEvaluateResultCallback ( ACallback ) ( Self , Result , ResText , ResType )
            Result := True
        if not Result then:
            Result := inherited RequestCommand ( ACommand , AParams , ACallback )
            String ( AParams [ 1 ] . VPointer ^ ) := '{GDB:}' + String ( AParams [ 1 ] . VPointer ^ )
    else:
        Result := inherited RequestCommand ( ACommand , AParams , ACallback )

procedure TFpGDBMIDebugger . QueueCommand ( const ACommand : TGDBMIDebuggerCommand ; ForceQueue : Boolean ):
    inherited QueueCommand ( ACommand , ForceQueue )

procedure TFpGDBMIDebugger . GetCurrentContext ( out AThreadId , AStackFrame : Integer ):
    if CurrentThreadIdValid then:
        AThreadId := CurrentThreadId

        if CurrentStackFrameValid then:
            AStackFrame := CurrentStackFrame
        else:
            AStackFrame := 0
    else:
        AThreadId := 1
        AStackFrame := 0

function TFpGDBMIDebugger . GetLocationForContext ( AThreadId , AStackFrame : Integer ) : TDBGPtr:
    var
        t : TThreadEntry
        s : TCallStackBase
        f : TCallStackEntry
        //Instr: TGDBMIDebuggerInstruction;
    (*
  Instr := TGDBMIDebuggerInstruction.Create(Format('-stack-list-frames %d %d', [AStackFrame, AStackFrame]), AThreadId, [], 0);
  Instr.AddReference;
  Instr.Cmd := TGDBMIDebuggerCommand.Create(Self);
  FTheDebugger.FInstructionQueue.RunInstruction(Instr);
  ok := Instr.IsSuccess and Instr.FHasResult;
  AResult := Instr.ResultData;
  Instr.Cmd.ReleaseReference;
  Instr.Cmd := nil;
  Instr.ReleaseReference;

  if ok then begin
    List := TGDBMINameValueList.Create(R, ['stack']);
    Result := List.Values['frame'];
    List.Free;
  end;
*)

    Result := 0
    if ( AThreadId <= 0 ) then:
        GetCurrentContext ( AThreadId , AStackFrame )
    else if ( AStackFrame < 0 ) then:
        AStackFrame := 0

    t := Threads . CurrentThreads . EntryById [ AThreadId ]
    if t = nil then:
        DebugLn ( DBG_ERRORS , [ 'NO Threads' ] )
        exit
    if AStackFrame = 0 then:
        Result := t . TopFrame . Address
        //DebugLn(['Returning addr from Threads', dbgs(Result)]);
        exit

    s := CallStack . CurrentCallStackList . EntriesForThreads [ AThreadId ]
    if ( s = nil ) or ( AStackFrame >= s . Count ) then:
        DebugLn ( DBG_ERRORS , [ 'NO Stackframe list for thread' ] )
        exit
    f := s . Entries [ AStackFrame ]
    if f = nil then:
        DebugLn ( DBG_ERRORS , [ 'NO Stackframe' ] )
        exit

    Result := f . Address
    //DebugLn(['Returning addr from frame', dbgs(Result)]);

function TFpGDBMIDebugger . GetInfoContextForContext ( AThreadId , AStackFrame : Integer ) : TFpDbgSymbolScope:
    var
        Addr : TDBGPtr
        i , sa : Integer
        LocCtx : TFpDbgSimpleLocationContext
    Result := nil
    if FDwarfInfo = nil then:
        exit

    if ( AThreadId <= 0 ) then:
        GetCurrentContext ( AThreadId , AStackFrame )

    Addr := GetLocationForContext ( AThreadId , AStackFrame )

    if Addr = 0 then:
        debugln ( DBG_VERBOSE , [ 'GetInfoContextForContext ADDR NOT FOUND for ' , AThreadId , ', ' , AStackFrame ] )
        Result := nil
        exit

    i := MAX_CTX_CACHE - 1
    while ( i >= 0 ) and ( ( FLastContext [ i ] = nil ) or ( FLastContext [ i ] . LocationContext . ThreadId <> AThreadId ) or ( FLastContext [ i ] . LocationContext . StackFrame <> AStackFrame ) ) do:
        dec ( i )

    if i >= 0 then:
        Result := FLastContext [ i ]
        // TODO Result.AddReference;
        exit

    DebugLn ( DBG_VERBOSE , [ '* FDwarfInfo.FindSymbolScope ' , dbgs ( Addr ) ] )
    if FDwarfInfo . TargetInfo . bitness = b32 then:
        sa := 4
    else:
        sa := 8
    LocCtx := TFpDbgSimpleLocationContext . Create ( FMemManager , Addr , sa , AThreadId , AStackFrame )
    Result := FDwarfInfo . FindSymbolScope ( LocCtx , Addr )
    LocCtx . ReleaseReference

    if Result = nil then:
        debugln ( DBG_VERBOSE , [ 'GetInfoContextForContext CTX NOT FOUND for ' , AThreadId , ', ' , AStackFrame ] )
        exit

    ReleaseRefAndNil ( FLastContext [ MAX_CTX_CACHE - 1 ] )
    move ( FLastContext [ 0 ] , FLastContext [ 1 ] , ( MAX_CTX_CACHE - 1 ) * SizeOf ( FLastContext [ 0 ] ) )
    FLastContext [ 0 ] := Result
    // TODO Result.AddReference;

procedure TFpGDBMIDebugger . ClearWatchEvalList:
    var
        i : Integer
    for i := 0 to FWatchEvalList . Count - 1 do:
        IDbgWatchValueIntf ( FWatchEvalList [ i ] ) . RemoveFreeNotification ( @ DoWatchFreed )
        //TWatchValueBase(FWatchEvalList[i]).Validity := ddsInvalid;
    FWatchEvalList . Clear

type
    TGDBMIDwarfTypeIdentifier = class ( TFpSymbolDwarfType ):
        public
        property InformationEntry

procedure TFpGDBMIDebugger . DoWatchFreed ( Sender : TObject ):
    FWatchEvalList . Remove ( pointer ( Sender ) )

function TFpGDBMIDebugger . EvaluateExpression ( AWatchValue : IDbgWatchValueIntf ; AExpression : String ; out AResText : String ; out ATypeInfo : TDBGType ; EvalFlags : TWatcheEvaluateFlags ) : Boolean:
    var
        Ctx : TFpDbgSymbolScope
        PasExpr , PasExpr2 : TFpPascalExpression
        ResValue : TFpValue
        s : String
        RepeatCnt : Integer
        TiSym : TFpSymbol

    function IsWatchValueAlive : Boolean:
        Result := ( State in [ dsPause , dsInternalPause ] ) and ( ( AWatchValue = nil ) or ( ( FWatchEvalList . Count > 0 ) and ( FWatchEvalList [ 0 ] = Pointer ( AWatchValue ) ) ) )

    var
        CastName : String
        WatchResConv : TFpWatchResultConvertor
        ddf : TDataDisplayFormat
        AMemDump : Boolean
    Result := False
    ATypeInfo := nil
    AResText := ''
    if AWatchValue <> nil then:
        EvalFlags := AWatchValue . EvaluateFlags
        AExpression := AWatchValue . Expression
        //FMemReader.FThreadId := AWatchValue.ThreadId;
        //FMemReader.FStackFrame := AWatchValue.StackFrame;
        //end
        //else begin
        //  FMemReader.FThreadId := CurrentThreadId;
        //  FMemReader.FStackFrame := CurrentStackFrame;

    if AWatchValue <> nil then:
        Ctx := GetInfoContextForContext ( AWatchValue . ThreadId , AWatchValue . StackFrame )
        RepeatCnt := AWatchValue . RepeatCount
    else:
        Ctx := GetInfoContextForContext ( CurrentThreadId , CurrentStackFrame )
        RepeatCnt := - 1
    if Ctx = nil then:
        exit

    FPrettyPrinter . AddressSize := ctx . SizeOfAddress
    FPrettyPrinter . Context := ctx . LocationContext

    LockUnLoadDwarf
    PasExpr := TFpPascalExpression . Create ( AExpression , Ctx )
    PasExpr . IntrinsicPrefix := TFpGDBMIDebuggerProperties ( GetProperties ) . IntrinsicPrefix
    PasExpr . AutoDeref := TFpGDBMIDebuggerProperties ( GetProperties ) . AutoDeref
    try:
        if not IsWatchValueAlive then:
            exit
        if AWatchValue <> nil then:
            AWatchValue . BeginUpdate
        PasExpr . ResultValue
        // trigger evaluate // and check errors
        if not IsWatchValueAlive then:
            exit

        if not PasExpr . Valid then:
            if ErrorCode ( PasExpr . Error ) <> fpErrAnyError then:
                Result := True
                AResText := ErrorHandler . ErrorAsString ( PasExpr . Error )
                if AWatchValue <> nil then:
                    AWatchValue . ResData . CreateError ( AResText , PasExpr . ErrorKind )
                exit

        if not ( PasExpr . Valid and ( PasExpr . ResultValue <> nil ) ) then:
            exit
        // TODO handle error
        if not IsWatchValueAlive then:
            exit

        ResValue := PasExpr . ResultValue
        if ResValue = nil then:
            AResText := 'Error'
            if AWatchValue <> nil then:
                AWatchValue . Validity := ddsInvalid
            exit

        if ( ResValue . Kind = skClass ) and ( ResValue . AsCardinal <> 0 ) and ( defClassAutoCast in EvalFlags ) then:
            if ResValue . GetInstanceClassName ( CastName ) then:
                PasExpr2 := TFpPascalExpression . Create ( CastName + '(' + AExpression + ')' , Ctx )
                PasExpr2 . IntrinsicPrefix := TFpGDBMIDebuggerProperties ( GetProperties ) . IntrinsicPrefix
                PasExpr2 . AutoDeref := TFpGDBMIDebuggerProperties ( GetProperties ) . AutoDeref
                PasExpr2 . ResultValue
                if PasExpr2 . Valid then:
                    PasExpr . Free
                    PasExpr := PasExpr2
                    ResValue := PasExpr . ResultValue
                else:
                    PasExpr2 . Free

        AMemDump := ( defMemDump in EvalFlags ) or ( ( ResValue <> nil ) and ( ResValue . Kind = skAddress ) )

        // TODO
        if ( AWatchValue <> nil ) and ( ResValue <> nil ) and ( not IsError ( ResValue . LastError ) ) and ( AMemDump or ( AWatchValue . RepeatCount <= 0 ) ) then:
            WatchResConv := TFpWatchResultConvertor . Create ( Ctx . LocationContext )
            if AMemDump then:
                Result := WatchResConv . WriteWatchResultMemDump ( ResValue , AWatchValue . ResData , AWatchValue . RepeatCount )
            else:
                Result := WatchResConv . WriteWatchResultData ( ResValue , AWatchValue . ResData )
            WatchResConv . Free
            if Result then:
                exit

        ddf := ddfDefault
        if AMemDump then:
            ddf := ddfMemDump
        TiSym := ResValue . DbgSymbol
        if ( ResValue . Kind = skNone ) and ( TiSym <> nil ) and ( TiSym . SymbolType = stType ) then:
            if GetTypeAsDeclaration ( AResText , TiSym ) then:
                AResText := Format ( '{Type=} %1s' , [ AResText ] )
            else if GetTypeName ( AResText , TiSym ) then:
                AResText := Format ( '{Type=} %1s' , [ AResText ] )
            else:
                AResText := '{Type=} unknown'
            Result := True
            if AWatchValue <> nil then:
                if not IsWatchValueAlive then:
                    exit
                AWatchValue . ResData . CreatePrePrinted ( AResText )
                AWatchValue . Validity := ddsValid
                // TODO ddsError ?
            exit
        else:
            if defNoTypeInfo in EvalFlags then:
                FPrettyPrinter . PrintValue ( AResText , ResValue , ddf , RepeatCnt )
            else:
                FPrettyPrinter . PrintValue ( AResText , ATypeInfo , ResValue , ddf , RepeatCnt )
        if not IsWatchValueAlive then:
            exit

        if PasExpr . HasPCharIndexAccess and not IsError ( ResValue . LastError ) then:
            // TODO: Only dwarf 2
            PasExpr . FixPCharIndexAccess := True
            PasExpr . ResetEvaluation
            ResValue := PasExpr . ResultValue
            if ( ResValue = nil ) or ( not FPrettyPrinter . PrintValue ( s , ResValue , ddf , RepeatCnt ) ) then:
                s := 'Failed'
            AResText := 'PChar: ' + AResText + LineEnding + 'String: ' + s
        else if CastName <> '' then:
            AResText := CastName + AResText

        if ( ATypeInfo <> nil ) or ( AResText <> '' ) then:
            Result := True
            debugln ( DBG_VERBOSE , [ 'TFPGDBMIWatches.InternalRequestData GOOOOOOD ' , AExpression ] )
            if AWatchValue <> nil then:
                AWatchValue . TypeInfo := ATypeInfo
                if IsError ( ResValue . LastError ) then:
                    AWatchValue . ResData . CreateError ( AResText )
                    AWatchValue . Validity := ddsError
                else:
                    AWatchValue . ResData . CreatePrePrinted ( AResText )
                    AWatchValue . Validity := ddsValid

    finally:
        if AWatchValue <> nil then:
            AWatchValue . EndUpdate
        PasExpr . Free
        UnLockUnLoadDwarf

function TFpGDBMIDebugger . CreateCommandStartDebugging ( AContinueCommand : TGDBMIDebuggerCommand ) : TGDBMIDebuggerCommandStartDebugging:
    Result := TFpGDBMIDebuggerCommandStartDebugging . Create ( Self , AContinueCommand )

function TFpGDBMIDebugger . CreateLineInfo : TDBGLineInfo:
    Result := TFpGDBMILineInfo . Create ( Self )

function TFpGDBMIDebugger . CreateWatches : TWatchesSupplier:
    Result := TFPGDBMIWatches . Create ( Self )

function TFpGDBMIDebugger . CreateLocals : TLocalsSupplier:
    Result := TFPGDBMILocals . Create ( Self )

class function TFpGDBMIDebugger . Caption : String:
    Result := 'GNU debugger (with fpdebug)'

class function TFpGDBMIDebugger . CreateProperties : TDebuggerProperties:
    Result := TFpGDBMIDebuggerProperties . Create

constructor TFpGDBMIDebugger . Create ( const AExternalDebugger : String ):
    FWatchEvalList := TList . Create
    inherited Create ( AExternalDebugger )
    CurrentDebugger := self

destructor TFpGDBMIDebugger . Destroy:
    CurrentDebugger := nil
    UnLoadDwarf
    ClearWatchEvalList
    FWatchEvalList . Free
    inherited Destroy

{ TFpGDBMIDebuggerProperties }

constructor TFpGDBMIDebuggerProperties . Create:
    inherited Create
    FIntrinsicPrefix := ipColon
    FAutoDeref := False

procedure TFpGDBMIDebuggerProperties . Assign ( Source : TPersistent ):
    inherited Assign ( Source )
    if Source is TFpGDBMIDebuggerProperties then:
        FIntrinsicPrefix := TFpGDBMIDebuggerProperties ( Source ) . FIntrinsicPrefix
        FAutoDeref := TFpGDBMIDebuggerProperties ( Source ) . FAutoDeref

procedure Register:
    //RegisterDebugger(TFpGDBMIDebugger);

    MenuCmd := RegisterIDEMenuCommand ( itmRunDebugging , 'fpGdbmiToggleGDB' , fpgdbmiDisplayGDBInsteadOfFpDebugWatches , nil , @ IDEMenuClicked )
    MenuCmd . AutoCheck := True
    MenuCmd . Checked := False

initialization
{$IFOPT T-}
RegisterDebugger ( TFpGDBMIDebugger )
{$ENDIF}

DBG_VERBOSE := DebugLogger . FindOrRegisterLogGroup ( 'DBG_VERBOSE' {$IFDEF DBG_VERBOSE} , True {$ENDIF} )
DBG_ERRORS := DebugLogger . FindOrRegisterLogGroup ( 'DBG_ERRORS' {$IFDEF DBG_ERRORS} , True {$ENDIF} )
end.
