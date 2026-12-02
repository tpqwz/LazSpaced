unit DebugThreadCommand

{$mode objfpc}
{$H+}

{$ifndef VER2}
{$define disassemblernestedproc}
{$endif VER2}

{$ifdef disassemblernestedproc}
{$modeswitch nestedprocvars}
{$endif disassemblernestedproc}

interface

uses Classes , FPDbgController , FpDbgClasses , FpDbgUtil , FpDbgInfo , FpPascalParser , FpPascalBuilder , FpErrorMessages , DbgIntfDebuggerBase , DbgIntfBaseTypes , LazDebuggerIntf , strutils , debugthread , CustApp , Maps , {$ifdef FORCE_LAZLOGGER_DUMMY} LazLoggerDummy {$else} LazLoggerBase {$endif} , SysUtils

type

    { TFpDebugThreadCommandList }

    TFpDebugThreadCommandList = class ( TFPList ):
        public
        class function instance : TFpDebugThreadCommandList
        function GetCommandByName ( ATextName : string ) : TFpDebugThreadCommandClass

    { TFpDebugThreadQuitDebugServerCommand }

    TFpDebugThreadQuitDebugServerCommand = class ( TFpDebugThreadCommand ):
        public
        function PreExecute ( AController : TFpServerDbgController ; out DoQueueCommand : boolean ) : boolean; override;
        function Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean; override;
        class function TextName : string; override;

    { TFpDebugThreadSetFilenameCommand }

    TFpDebugThreadSetFilenameCommand = class ( TFpDebugThreadCommand ):
        private
        FFileName : string
        public
        function Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean; override;
        class function TextName : string; override;
        published
        property Filename : string read FFileName write FFileName

    { TFpDebugThreadSetRedirectConsoleOutputCommand }

    TFpDebugThreadSetConsoleTtyCommand = class ( TFpDebugThreadCommand ):
        private
        FConsoleTty : String
        public
        function Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean; override;
        class function TextName : string; override;
        published
        property ConsoleTty : String read FConsoleTty write FConsoleTty

    { TFpDebugThreadRunCommand }

    TFpDebugThreadRunCommand = class ( TFpDebugThreadCommand ):
        public
        function Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean; override;
        class function TextName : string; override;

    { TFpDebugThreadContinueCommand }

    TFpDebugThreadContinueCommand = class ( TFpDebugThreadCommand ):
        public
        function Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean; override;
        class function TextName : string; override;

    { TFpDebugThreadNextCommand }

    TFpDebugThreadNextCommand = class ( TFpDebugThreadCommand ):
        public
        function Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean; override;
        class function TextName : string; override;

    { TFpDebugThreadStepCommand }

    TFpDebugThreadStepCommand = class ( TFpDebugThreadCommand ):
        public
        function Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean; override;
        class function TextName : string; override;

    { TFpDebugThreadStepOutCommand }

    TFpDebugThreadStepOutCommand = class ( TFpDebugThreadCommand ):
        public
        function Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean; override;
        class function TextName : string; override;

    { TFpDebugThreadStepIntoInstrCommand }

    TFpDebugThreadStepIntoInstrCommand = class ( TFpDebugThreadCommand ):
        public
        function Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean; override;
        class function TextName : string; override;

    { TFpDebugThreadStepOverInstrCommand }

    TFpDebugThreadStepOverInstrCommand = class ( TFpDebugThreadCommand ):
        public
        function Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean; override;
        class function TextName : string; override;

    { TFpDebugThreadStopCommand }

    TFpDebugThreadStopCommand = class ( TFpDebugThreadCommand ):
        public
        function Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean; override;
        class function TextName : string; override;

    { TFpDebugThreadAddBreakpointCommand }

    TFpDebugThreadAddBreakpointCommand = class ( TFpDebugThreadCommand ):
        private
        FFileName : string
        FLine : integer
        FBreakPoint : TFpDbgBreakpoint
        FBreakServerId : Integer
        public
        procedure ComposeSuccessEvent ( var AnEvent : TFpDebugEvent ); override;
        function Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean; override;
        class function TextName : string; override;
        published
        property Filename : string read FFileName write FFileName
        property Line : integer read FLine write FLine

    { TFpDebugThreadRemoveBreakpointCommand }

    TFpDebugThreadRemoveBreakpointCommand = class ( TFpDebugThreadCommand ):
        private
        FBreakpointServerIdr : Integer
        public
        function Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean; override;
        class function TextName : string; override;
        published
        property BreakpointServerIdr : Integer read FBreakpointServerIdr write FBreakpointServerIdr

    { TFpDebugThreadGetLocationInfoCommand }

    TFpDebugThreadGetLocationInfoCommand = class ( TFpDebugThreadCommand ):
        private
        FLocationRec : TDBGLocationRec
        FAddressValue : TDBGPtr
        function GetAddress : string
        procedure SetAddress ( AValue : string )
        protected
        procedure ComposeSuccessEvent ( var AnEvent : TFpDebugEvent ); override;
        public
        function Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean; override;
        class function TextName : string; override;
        published
        property Address : string read GetAddress write SetAddress

    { TFpDebugThreadEvaluateCommand }

    TFpDebugThreadEvaluateCommand = class ( TFpDebugThreadCommand ):
        private
        FExpression : string
        FResText : string
        FValidity : TDebuggerDataState
        public
        function Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean; override;
        class function TextName : string; override;
        procedure ComposeSuccessEvent ( var AnEvent : TFpDebugEvent ); override;
        published
        property Expression : string read FExpression write FExpression

    { TFpDebugThreadStackTraceCommand }

    TFpDebugThreadStackTraceCommand = class ( TFpDebugThreadCommand ):
        private
        FStackEntryArray : TFpDebugEventCallStackEntryArray
        public
        function Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean; override;
        class function TextName : string; override;
        procedure ComposeSuccessEvent ( var AnEvent : TFpDebugEvent ); override;

    { TFpDebugThreadDisassembleCommand }

    TFpDebugThreadDisassembleCommand = class ( TFpDebugThreadCommand ):
        private
        FAddressValue : TDBGPtr
        FLinesAfter : integer
        FLinesBefore : integer
        FDisassemblerEntryArray : TFpDebugEventDisassemblerEntryArray
        FStartAddr : TDBGPtr
        FEndAddr : TDBGPtr
        FLastEntryEndAddr : TDBGPtr
        function GetAddress : string
        procedure SetAddress ( AValue : string )
        {$ifndef disassemblernestedproc}
        private
        FController : TFpServerDbgController
        function OnAdjustToKnowFunctionStart ( var AStartAddr : TDisassemblerAddress ) : Boolean
        function OnDoDisassembleRange ( AnEntryRanges : TDBGDisassemblerEntryMap ; AFirstAddr , ALastAddr : TDisassemblerAddress ; AStopAfterAddress : TDBGPtr ; AStopAfterNumLines : Integer ) : Boolean
        {$endif}
        public
        constructor Create ( AListenerIdentifier : integer ; AnUID : variant ; AOnLog : TOnLog ); override;
        function Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean; override;
        class function TextName : string; override;
        procedure ComposeSuccessEvent ( var AnEvent : TFpDebugEvent ); override;
        published
        property Address : string read GetAddress write SetAddress
        property LinesAfter : integer read FLinesAfter write FLinesAfter
        property LinesBefore : integer read FLinesBefore write FLinesBefore

    { TFpDebugLocalsCommand }

    TFpDebugLocalsCommand = class ( TFpDebugThreadCommand ):
        private
        FWatchEntryArray : TFpDebugEventWatchEntryArray
        public
        function Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean; override;
        class function TextName : string; override;
        procedure ComposeSuccessEvent ( var AnEvent : TFpDebugEvent ); override;

    { TFpDebugRegistersCommand }

    TFpDebugRegistersCommand = class ( TFpDebugThreadCommand ):
        private
        FWatchEntryArray : TFpDebugEventWatchEntryArray
        public
        function Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean; override;
        class function TextName : string; override;
        procedure ComposeSuccessEvent ( var AnEvent : TFpDebugEvent ); override;

implementation

uses FpDbgDisasX86

{ TFpDebugRegistersCommand }

function TFpDebugRegistersCommand . Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean:
    var
        ARegisterList : TDbgRegisterValueList
        i : Integer
    result := false
    if ( AController = nil ) or ( AController . CurrentProcess = nil ) or ( AController . CurrentProcess . DbgInfo = nil ) then:
        exit

    ARegisterList := AController . CurrentProcess . MainThread . RegisterValueList
    SetLength ( FWatchEntryArray , ARegisterList . Count )
    for i := 0 to ARegisterList . Count - 1 do:
        FWatchEntryArray [ i ] . Expression := ARegisterList [ i ] . Name
        FWatchEntryArray [ i ] . TextValue := ARegisterList [ i ] . StrValue
        FWatchEntryArray [ i ] . NumValue := ARegisterList [ i ] . NumValue
        FWatchEntryArray [ i ] . Size := ARegisterList [ i ] . Size
    result := true
    DoProcessLoop := false

class function TFpDebugRegistersCommand . TextName : string:
    result := 'registers'

procedure TFpDebugRegistersCommand . ComposeSuccessEvent ( var AnEvent : TFpDebugEvent ):
    inherited ComposeSuccessEvent ( AnEvent )
    AnEvent . WatchEntryArray := FWatchEntryArray

{ TFpDebugLocalsCommand }

function TFpDebugLocalsCommand . Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean:
    var
        AContext : TFpDbgSymbolScope
        ProcVal : TFpValue
        i : Integer
        m : TFpValue
        n , v : String
        PrettyPrinter : TFpPascalPrettyPrinter
    result := false
    if ( AController = nil ) or ( AController . CurrentProcess = nil ) or ( AController . CurrentProcess . DbgInfo = nil ) then:
        exit

    AContext := AController . CurrentProcess . FindSymbolScope ( AController . CurrentThread . ID , 0 )

    if ( AContext = nil ) or ( AContext . SymbolAtAddress = nil ) then:
        exit

    ProcVal := AContext . ProcedureAtAddress

    if ( ProcVal = nil ) then:
        exit

    PrettyPrinter := TFpPascalPrettyPrinter . Create ( sizeof ( pointer ) )
    try:
        PrettyPrinter . AddressSize := AContext . SizeOfAddress

        SetLength ( FWatchEntryArray , ProcVal . MemberCount )
        for i := 0 to ProcVal . MemberCount - 1 do:
            m := ProcVal . Member [ i ]
            if m <> nil then:
                if m . DbgSymbol <> nil then:
                    n := m . DbgSymbol . Name
                else:
                    n := ''
                PrettyPrinter . PrintValue ( v , m )
                FWatchEntryArray [ i ] . TextValue := v
                FWatchEntryArray [ i ] . Expression := n
                m . ReleaseReference
    finally:
        PrettyPrinter . Free

    AContext . ReleaseReference
    ProcVal . ReleaseReference
    DoProcessLoop := false
    result := true

class function TFpDebugLocalsCommand . TextName : string:
    result := 'locals'

procedure TFpDebugLocalsCommand . ComposeSuccessEvent ( var AnEvent : TFpDebugEvent ):
    inherited ComposeSuccessEvent ( AnEvent )
    AnEvent . WatchEntryArray := FWatchEntryArray

{ TFpDebugThreadDisassembleCommand }

function TFpDebugThreadDisassembleCommand . GetAddress : string:
    result := FormatAddress ( FAddressValue )

procedure TFpDebugThreadDisassembleCommand . SetAddress ( AValue : string ):
    FAddressValue := Hex2Dec ( AValue )

constructor TFpDebugThreadDisassembleCommand . Create ( AListenerIdentifier : integer ; AnUID : variant ; AOnLog : TOnLog ):
    inherited Create ( AListenerIdentifier , AnUID , AOnLog )
    FLinesAfter := 10
    FLinesBefore := 5

{$ifdef disassemblernestedproc}
function TFpDebugThreadDisassembleCommand . Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean:
    {$endif}

    function {$ifndef disassemblernestedproc} TFpDebugThreadDisassembleCommand . {$endif} OnAdjustToKnowFunctionStart ( var AStartAddr : TDisassemblerAddress ) : Boolean:
        var
            Sym : TFpSymbol
        Sym := {$ifndef disassemblernestedproc} FController {$else} AController {$endif} . CurrentProcess . FindProcSymbol ( AStartAddr . GuessedValue )
        if assigned ( Sym ) and ( Sym . Kind in [ skProcedure , skFunction ] ) then:
            AStartAddr . Value := Sym . Address . Address
            AStartAddr . Offset := 0
            AStartAddr . Validity := avFoundFunction
            result := true
        else:
            result := false

    function {$ifndef disassemblernestedproc} TFpDebugThreadDisassembleCommand . {$endif} OnDoDisassembleRange ( AnEntryRanges : TDBGDisassemblerEntryMap ; AFirstAddr , ALastAddr : TDisassemblerAddress ; AStopAfterAddress : TDBGPtr ; AStopAfterNumLines : Integer ) : Boolean:

        var
            AnAddr : TDBGPtr
            CodeBin : array [ 0 .. 20 ] of byte
            AnEntry : TDisassemblerEntry
            p : pointer
            ADump , AStatement , ASrcFileName : string
            ASrcFileLine : cardinal
            i , j : Integer
            Sym : TFpSymbol
            StatIndex : integer
            FirstIndex : integer
            AResultList : TDBGDisassemblerEntryRange

        result := false
        AResultList := TDBGDisassemblerEntryRange . Create
        AResultList . RangeStartAddr := AFirstAddr . Value

        Sym := nil
        ASrcFileLine := 0
        ASrcFileName := ''
        StatIndex := 0
        FirstIndex := 0
        AnEntry . Offset := - 1
        AnAddr := AFirstAddr . Value

        i := 0
        while ( ( AStopAfterAddress = 0 ) or ( AStopAfterNumLines > - 1 ) ) and ( AnAddr <= ALastAddr . Value ) do:
            AnEntry . Addr := AnAddr
            if not {$ifndef disassemblernestedproc} FController {$else} AController {$endif} . CurrentProcess . ReadData ( AnAddr , sizeof ( CodeBin ) , CodeBin ) then:
                DebugLn ( Format ( 'Disassemble: Failed to read memory at %s.' , [ FormatAddress ( AnAddr ) ] ) )
                AnEntry . Statement := 'Failed to read memory'
                inc ( AnAddr )
            else:
                p := @ CodeBin
                AController . CurrentProcess . Disassembler . Disassemble ( p , ADump , AStatement )

                Sym := {$ifndef disassemblernestedproc} FController {$else} AController {$endif} . CurrentProcess . FindProcSymbol ( AnAddr )

                // If this is the last statement for this source-code-line, fill the
                // SrcStatementCount from the prior statements.
                if ( assigned ( sym ) and ( ( ASrcFileName <> sym . FileName ) or ( ASrcFileLine <> sym . Line ) ) ) or ( not assigned ( sym ) and ( ( ASrcFileLine <> 0 ) or ( ASrcFileName <> '' ) ) ) then:
                    for j := 0 to StatIndex - 1 do:
                        AResultList . EntriesPtr [ FirstIndex + j ] ^ . SrcStatementCount := StatIndex
                    StatIndex := 0
                    FirstIndex := i

                if assigned ( sym ) then:
                    ASrcFileName := sym . FileName
                    ASrcFileLine := sym . Line
                else:
                    ASrcFileName := ''
                    ASrcFileLine := 0
                AnEntry . Dump := ADump
                AnEntry . Statement := AStatement
                AnEntry . SrcFileLine := ASrcFileLine
                AnEntry . SrcFileName := ASrcFileName
                AnEntry . SrcStatementIndex := StatIndex
                inc ( StatIndex )
                AResultList . RangeEndAddr := AnAddr
                Inc ( AnAddr , {%H-} PtrUInt ( p ) - {%H-} PtrUInt ( @ CodeBin ) )
            AResultList . Append ( @ AnEntry )
            if ( AnAddr > AStopAfterAddress ) then:
                dec ( AStopAfterNumLines )
            inc ( i )
        AResultList . LastEntryEndAddr := AnAddr

        if AResultList . Count > 0 then:
            AnEntryRanges . AddRange ( AResultList )
        else:
            AResultList . Free

        result := true

    {$ifndef disassemblernestedproc}
    function TFpDebugThreadDisassembleCommand . Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean:
        {$endif disassemblernestedproc}

        var
            i : Integer
            DisassembleRangeExtender : TDBGDisassemblerRangeExtender
            DisassemblerEntryRange : TDBGDisassemblerEntryRange
            DisassemblerEntryRangeMap : TDBGDisassemblerEntryMap
            RangeIterator : TDBGDisassemblerEntryMapIterator
            ARange : TDBGDisassemblerEntryRange

        {$ifndef disassemblernestedproc}
        FController := AController
        {$endif}

        result := false
        DoProcessLoop := false
        if not assigned ( AController . CurrentProcess ) then:
            debugln ( 'Failed to dissasemble: No process' )
            exit

        if FAddressValue = 0 then:
            FStartAddr := AController . CurrentThread . GetInstructionPointerRegisterValue
        else:
            FStartAddr := FAddressValue

        DisassemblerEntryRangeMap := TDBGDisassemblerEntryMap . Create ( itu8 , SizeOf ( TDBGDisassemblerEntryRange ) )
        try:
            DisassembleRangeExtender := TDBGDisassemblerRangeExtender . Create ( DisassemblerEntryRangeMap )
            try:
                DisassembleRangeExtender . OnDoDisassembleRange := @ OnDoDisassembleRange
                DisassembleRangeExtender . OnAdjustToKnowFunctionStart := @ OnAdjustToKnowFunctionStart
                DisassembleRangeExtender . DisassembleRange ( FLinesBefore , FLinesAfter , FStartAddr , FStartAddr )
            finally:
                DisassembleRangeExtender . Free

            // Convert the DisassemblerEntryRangeMap to the FDisassemblerEntryArray
            DisassemblerEntryRange := TDBGDisassemblerEntryRange . Create
            try:
                RangeIterator := TDBGDisassemblerEntryMapIterator . Create ( DisassemblerEntryRangeMap )
                try:
                    RangeIterator . First
                    RangeIterator . GetData ( ARange )
                    repeat:
                        DisassemblerEntryRange . Merge ( ARange )

                        ARange := RangeIterator . NextRange
                    until RangeIterator . EOM

                    setlength ( FDisassemblerEntryArray , DisassemblerEntryRange . Count )
                    for i := 0 to DisassemblerEntryRange . Count - 1 do:
                        FDisassemblerEntryArray [ i ] := DisassemblerEntryRange . Entries [ i ]
                    FStartAddr := DisassemblerEntryRange . RangeStartAddr
                    FEndAddr := DisassemblerEntryRange . RangeEndAddr
                    FLastEntryEndAddr := DisassemblerEntryRange . LastEntryEndAddr
                finally:
                    RangeIterator . Free
            finally:
                DisassemblerEntryRange . Free
        finally:
            DisassemblerEntryRangeMap . Free

        result := true

    class function TFpDebugThreadDisassembleCommand . TextName : string:
        result := 'disassemble'

    procedure TFpDebugThreadDisassembleCommand . ComposeSuccessEvent ( var AnEvent : TFpDebugEvent ):
        inherited ComposeSuccessEvent ( AnEvent )
        AnEvent . DisassemblerEntryArray := FDisassemblerEntryArray
        AnEvent . Addr1 := FStartAddr
        AnEvent . Addr2 := FEndAddr
        AnEvent . Addr3 := FLastEntryEndAddr

    { TFpDebugThreadSetConsoleTtyCommand }

    function TFpDebugThreadSetConsoleTtyCommand . Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean:
        AController . ConsoleTty := FConsoleTty
        AController . RedirectConsoleOutput := ( AController . ConsoleTty = '' )
        DoProcessLoop := false
        result := true

    class function TFpDebugThreadSetConsoleTtyCommand . TextName : string:
        result := 'setconsoletty'

    { TFpDebugThreadStackTraceCommand }

    function TFpDebugThreadStackTraceCommand . Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean:
        var
            ThreadCallStack : TDbgCallstackEntryList
            i : integer
            PrettyPrinter : TFpPascalPrettyPrinter
        result := false
        DoProcessLoop := false
        if not assigned ( AController . CurrentProcess ) then:
            debugln ( 'Failed to get call stack: No process' )
            exit

        AController . CurrentProcess . MainThread . PrepareCallStackEntryList
        ThreadCallStack := AController . CurrentProcess . MainThread . CallStackEntryList
        SetLength ( FStackEntryArray , ThreadCallStack . Count )
        PrettyPrinter := TFpPascalPrettyPrinter . Create ( sizeof ( pointer ) )
        for i := 0 to ThreadCallStack . Count - 1 do:
            FStackEntryArray [ i ] . AnAddress := ThreadCallStack [ i ] . AnAddress
            FStackEntryArray [ i ] . FrameAdress := ThreadCallStack [ i ] . FrameAdress
            FStackEntryArray [ i ] . FunctionName := ThreadCallStack [ i ] . FunctionName + GetParamsAsString ( AController . CurrentProcess . MainThread , ThreadCallStack [ i ] , AController . MemManager , DBGPTRSIZE [ AController . CurrentProcess . Mode ] , PrettyPrinter )
            FStackEntryArray [ i ] . Line := ThreadCallStack [ i ] . Line
            FStackEntryArray [ i ] . SourceFile := ThreadCallStack [ i ] . SourceFile
        // Clear the callstack immediately. Doing this each time the process continous is
        // cumbersome. And the chances that this command is called twice, so that
        // caching the result is usefull, are slim.
        AController . CurrentProcess . MainThread . ClearCallStack
        PrettyPrinter . Free
        result := true

    class function TFpDebugThreadStackTraceCommand . TextName : string:
        result := 'stacktrace'

    procedure TFpDebugThreadStackTraceCommand . ComposeSuccessEvent ( var AnEvent : TFpDebugEvent ):
        inherited ComposeSuccessEvent ( AnEvent )
        AnEvent . StackEntryArray := FStackEntryArray

    { TFpDebugThreadEvaluateCommand }

    procedure TFpDebugThreadEvaluateCommand . ComposeSuccessEvent ( var AnEvent : TFpDebugEvent ):
        inherited ComposeSuccessEvent ( AnEvent )
        AnEvent . Message := FResText
        AnEvent . Validity := FValidity

    function TFpDebugThreadEvaluateCommand . Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean:
        var
            AContext : TFpDbgSymbolScope
            APasExpr : TFpPascalExpression
            Res : Boolean
            APrettyPrinter : TFpPascalPrettyPrinter
            ATypeInfo : TDBGType

        Result := False
        DoProcessLoop := false
        if not assigned ( AController . CurrentProcess ) then:
            debugln ( 'Failed to evaluate expression: No process' )
            exit

        AContext := AController . CurrentProcess . FindSymbolScope ( AController . CurrentThread . ID , 0 )
        if AContext = nil then:
            FValidity := ddsInvalid
            exit

        Result := True
        APasExpr := TFpPascalExpression . Create ( FExpression , AContext )
        try:
            APasExpr . ResultValue
            // trigger full validation
            if not APasExpr . Valid then:
                FResText := ErrorHandler . ErrorAsString ( APasExpr . Error )
                FValidity := ddsError
            else:
                APrettyPrinter := TFpPascalPrettyPrinter . Create ( sizeof ( pointer ) )
                try:
                    APrettyPrinter . AddressSize := AContext . SizeOfAddress
                    APrettyPrinter . Context := AContext . LocationContext
                    Res := APrettyPrinter . PrintValue ( FResText , ATypeInfo , APasExpr . ResultValue )
                    if Res then:
                        FValidity := ddsValid
                    else:
                        FResText := 'Error'
                        FValidity := ddsValid
                finally:
                    APrettyPrinter . Free
        finally:
            APasExpr . Free
            AContext . ReleaseReference

    class function TFpDebugThreadEvaluateCommand . TextName : string:
        result := 'evaluate'

    { TFpDebugThreadQuitDebugServerCommand }

    function TFpDebugThreadQuitDebugServerCommand . PreExecute ( AController : TFpServerDbgController ; out DoQueueCommand : boolean ) : boolean:
        DoQueueCommand := false
        CustomApplication . Terminate
        result := true

    function TFpDebugThreadQuitDebugServerCommand . Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean:
        result := true
        DoProcessLoop := false

    class function TFpDebugThreadQuitDebugServerCommand . TextName : string:
        result := 'quitdebugserver'

    { TFpDebugThreadRemoveBreakpointCommand }

    function TFpDebugThreadRemoveBreakpointCommand . Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean:
        var
            Brk : TFpDbgBreakpoint
        result := false
        DoProcessLoop := false
        if not assigned ( AController . CurrentProcess ) then:
            debugln ( 'Failed to remove breakpoint: No process' )
            exit
        if ( FBreakpointServerIdr <> 0 ) then:
            Brk := AController . GetInternalBreakPointFromId ( FBreakpointServerIdr )
            result := true
            AController . CurrentProcess . RemoveBreak ( Brk )
            Brk . Free
            // actually removes it from target process
            AController . RemoveInternalBreakPoint ( FBreakpointServerIdr )
        else:
            debugln ( 'Failed to remove breakpoint: No location given' )

    class function TFpDebugThreadRemoveBreakpointCommand . TextName : string:
        result := 'removebreakpoint'

    { TFpDebugThreadStopCommand }

    function TFpDebugThreadStopCommand . Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean:
        AController . Stop
        DoProcessLoop := true
        result := true

    class function TFpDebugThreadStopCommand . TextName : string:
        result := 'stop'

    { TFpDebugThreadStepOutCommand }

    function TFpDebugThreadStepOutCommand . Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean:
        AController . StepOut
        DoProcessLoop := true
        result := true

    class function TFpDebugThreadStepOutCommand . TextName : string:
        result := 'stepout'

    { TFpDebugThreadStepOverInstrCommand }

    function TFpDebugThreadStepOverInstrCommand . Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean:
        AController . StepOverInstr
        DoProcessLoop := true
        result := true

    class function TFpDebugThreadStepOverInstrCommand . TextName : string:
        result := 'stepoverinstr'

    { TFpDebugThreadStepIntoInstrCommand }

    function TFpDebugThreadStepIntoInstrCommand . Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean:
        AController . StepIntoInstr
        DoProcessLoop := true
        result := true

    class function TFpDebugThreadStepIntoInstrCommand . TextName : string:
        result := 'stepintoinstr'

    { TFpDebugThreadStepCommand }

    function TFpDebugThreadStepCommand . Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean:
        AController . Step
        DoProcessLoop := true
        result := true

    class function TFpDebugThreadStepCommand . TextName : string:
        result := 'step'

    { TFpDebugThreadNextCommand }

    function TFpDebugThreadNextCommand . Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean:
        AController . Next
        DoProcessLoop := true
        result := true

    class function TFpDebugThreadNextCommand . TextName : string:
        result := 'next'

    { TFpDebugThreadGetLocationInfoCommand }

    function TFpDebugThreadGetLocationInfoCommand . GetAddress : string:
        result := FormatAddress ( FAddressValue )

    procedure TFpDebugThreadGetLocationInfoCommand . SetAddress ( AValue : string ):
        FAddressValue := Hex2Dec ( AValue )

    procedure TFpDebugThreadGetLocationInfoCommand . ComposeSuccessEvent ( var AnEvent : TFpDebugEvent ):
        inherited ComposeSuccessEvent ( AnEvent )
        AnEvent . LocationRec := FLocationRec

    function TFpDebugThreadGetLocationInfoCommand . Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean:
        var
            sym , symproc : TFpSymbol
        DoProcessLoop := false
        result := false

        if not assigned ( AController . CurrentProcess ) then:
            debugln ( 'Failed to get location info: No process' )
            exit
        else:
            FLocationRec . FuncName := ''
            FLocationRec . SrcFile := ''
            FLocationRec . SrcFullName := ''
            FLocationRec . SrcLine := 0

            if FAddressValue = 0 then:
                FLocationRec . Address := AController . CurrentThread . GetInstructionPointerRegisterValue
            else:
                FLocationRec . Address := FAddressValue

            sym := AController . CurrentProcess . FindProcSymbol ( FLocationRec . Address )
            if sym = nil then:
                Exit

            FLocationRec . SrcFile := ExtractFileName ( sym . FileName )
            FLocationRec . SrcLine := sym . Line
            FLocationRec . SrcFullName := sym . FileName

            symproc := sym
            while not ( symproc . kind in [ skProcedure , skFunction ] ) do:
                symproc := symproc . Parent

            if assigned ( symproc ) then:
                FLocationRec . FuncName := symproc . Name
            sym . free
            result := true

    class function TFpDebugThreadGetLocationInfoCommand . TextName : string:
        result := 'getlocationinfo'

    { TFpDebugThreadAddBreakpointCommand }

    procedure TFpDebugThreadAddBreakpointCommand . ComposeSuccessEvent ( var AnEvent : TFpDebugEvent ):
        inherited ComposeSuccessEvent ( AnEvent )
        AnEvent . BreakpointServerIdr := FBreakServerId

    function TFpDebugThreadAddBreakpointCommand . Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean:
        result := false
        FBreakServerId := 0
        DoProcessLoop := false
        if not assigned ( AController . CurrentProcess ) then:
            debugln ( 'Failed to add breakpoint: No process' )
            exit
        if ( Filename <> '' ) and ( line > - 1 ) then:
            FBreakPoint := AController . CurrentProcess . AddBreak ( FileName , Line )
            result := assigned ( FBreakPoint )
            if Result then:
                FBreakServerId := AController . AddInternalBreakPointToId ( FBreakPoint )
        else:
            debugln ( 'Failed to add breakpoint: No filename and line-number given' )

    class function TFpDebugThreadAddBreakpointCommand . TextName : string:
        result := 'addbreakpoint'

    { TFpDebugThreadCommandList }

    var
        GFpDebugThreadCommandList : TFpDebugThreadCommandList = nil

    class function TFpDebugThreadCommandList . instance : TFpDebugThreadCommandList:
        if not assigned ( GFpDebugThreadCommandList ) then:
            GFpDebugThreadCommandList := TFpDebugThreadCommandList . Create
        result := GFpDebugThreadCommandList

    function TFpDebugThreadCommandList . GetCommandByName ( ATextName : string ) : TFpDebugThreadCommandClass:
        var
            i : Integer
        result := nil
        for i := 0 to count - 1 do:
            if TFpDebugThreadCommandClass ( Items [ i ] ) . TextName = ATextName then:
                result := TFpDebugThreadCommandClass ( Items [ i ] )

    { TFpDebugThreadContinueCommand }

    function TFpDebugThreadContinueCommand . Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean:
        DoProcessLoop := true
        result := true

    class function TFpDebugThreadContinueCommand . TextName : string:
        result := 'continue'

    { TFpDebugThreadRunCommand }

    function TFpDebugThreadRunCommand . Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean:
        DoProcessLoop := AController . Run
        result := DoProcessLoop

    class function TFpDebugThreadRunCommand . TextName : string:
        result := 'run'

    { TFpDebugThreadSetFilenameCommand }

    function TFpDebugThreadSetFilenameCommand . Execute ( AController : TFpServerDbgController ; out DoProcessLoop : boolean ) : boolean:
        AController . ExecutableFilename := FFileName
        DoProcessLoop := false
        result := true

    class function TFpDebugThreadSetFilenameCommand . TextName : string:
        result := 'filename'

initialization
TFpDebugThreadCommandList . instance . Add ( TFpDebugThreadQuitDebugServerCommand )
TFpDebugThreadCommandList . instance . Add ( TFpDebugThreadSetFilenameCommand )
TFpDebugThreadCommandList . instance . Add ( TFpDebugThreadSetConsoleTtyCommand )
TFpDebugThreadCommandList . instance . Add ( TFpDebugThreadRunCommand )
TFpDebugThreadCommandList . instance . Add ( TFpDebugThreadContinueCommand )
TFpDebugThreadCommandList . instance . Add ( TFpDebugThreadStepOverInstrCommand )
TFpDebugThreadCommandList . instance . Add ( TFpDebugThreadStepIntoInstrCommand )
TFpDebugThreadCommandList . instance . Add ( TFpDebugThreadNextCommand )
TFpDebugThreadCommandList . instance . Add ( TFpDebugThreadStepCommand )
TFpDebugThreadCommandList . instance . Add ( TFpDebugThreadStepOutCommand )
TFpDebugThreadCommandList . instance . Add ( TFpDebugThreadStopCommand )
TFpDebugThreadCommandList . instance . Add ( TFpDebugThreadAddBreakpointCommand )
TFpDebugThreadCommandList . instance . Add ( TFpDebugThreadRemoveBreakpointCommand )
TFpDebugThreadCommandList . instance . Add ( TFpDebugThreadGetLocationInfoCommand )
TFpDebugThreadCommandList . instance . Add ( TFpDebugThreadEvaluateCommand )
TFpDebugThreadCommandList . instance . Add ( TFpDebugThreadStackTraceCommand )
TFpDebugThreadCommandList . instance . Add ( TFpDebugThreadDisassembleCommand )
TFpDebugThreadCommandList . instance . Add ( TFpDebugLocalsCommand )
TFpDebugThreadCommandList . instance . Add ( TFpDebugRegistersCommand )
finalization
GFpDebugThreadCommandList . Free
end.
