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
unit FpLldbDebugger

{$mode objfpc}
{$H+}

{$IFdef MSWindows}
{//$DEFINE  WithWinMemReader}
{$ENDIF}

interface

uses {$IFdef WithWinMemReader} windows , {$ENDIF} Classes , sysutils , math , FpdMemoryTools , FpDbgInfo , LldbDebugger , LldbInstructions , LldbHelper , LazDebuggerIntf , DbgIntfBaseTypes , LazDebuggerIntfBaseTypes , DbgIntfDebuggerBase , LCLProc , Forms , FpDbgLoader , FpDbgDwarf , {$ifdef FORCE_LAZLOGGER_DUMMY} LazLoggerDummy {$else} LazLoggerBase {$endif} , LazClasses , FpPascalParser , FpPascalBuilder , FpErrorMessages , FpDbgDwarfDataClasses , FpDbgDwarfFreePascal , FpDbgCommon , FpWatchResultData

type

    TFpLldbDebugger = class

    //TLldbDebuggerCommandMemReader = class(TLldbDebuggerCommand)
    //end;

    { TFpLldbDbgMemReader }

    TFpLldbDbgMemReader = class ( TFpDbgMemReaderBase ):
        private
        // TODO
        //FThreadId: Integer;
        //FStackFrame: Integer;
        FDebugger : TFpLldbDebugger
        FEnabled : Boolean
        //FCmd: TLldbDebuggerCommandMemReader;
        protected
        // TODO: needs to be handled by memory manager
        //FThreadId, FStackFrame: Integer;
        property Enabled : Boolean read FEnabled write FEnabled
        public
        constructor Create ( ADebugger : TFpLldbDebugger )
        destructor Destroy; override;
        function ReadMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ) : Boolean; override;
        function ReadMemoryEx ( {%H-} AnAddress , {%H-} AnAddressSpace : {%H-} TDbgPtr ; ASize : {%H-} Cardinal ; ADest : Pointer ) : Boolean; override;
        function ReadRegister ( ARegNum : Cardinal ; out AValue : TDbgPtr ; AContext : TFpDbgLocationContext ) : Boolean; override;
        function RegisterSize ( {%H-} ARegNum : Cardinal ) : Integer; override;

    {$IFdef WithWinMemReader}
    { TFpLldbAndWin32DbgMemReader }

    TFpLldbAndWin32DbgMemReader = class ( TFpLldbDbgMemReader ):
        private
        hProcess : THandle
        public
        destructor Destroy; override;
        //function ReadRegister(ARegNum: Integer; out AValue: TDbgPtr): Boolean; override;
        function ReadMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ) : Boolean; override;
        procedure OpenProcess ( APid : Cardinal )
        procedure CloseProcess
    {$EndIf}

    { TFpLldbDbgMemCacheManagerSimple }

    TFpLldbDbgMemCacheManagerSimple = class ( TFpDbgMemCacheManagerSimple ):
        private
        FList : TList
        public
        constructor Create
        destructor Destroy; override;
        function ReadMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ) : Boolean; override;
        procedure Clear

    { TDwarfLoaderThread }

    TDwarfLoaderThread = class ( TThread ):
        private
        FFileName : String
        FDebugger : TFpLldbDebugger
        FImageLoaderList : TDbgImageLoaderList
        FDwarfInfo : TFpDwarfInfo
        FIsSuccess : Boolean
        FMemReader : TFpLldbDbgMemReader
        FMemManager : TFpDbgMemManager
        FMemModel : TFpDbgMemModel
        FReaderErrors : String
        public
        procedure Execute; override;
        constructor Create ( AFileName : String ; ADebugger : TFpLldbDebugger )
        procedure FreeDwarf

        property ImageLoaderList : TDbgImageLoaderList read FImageLoaderList
        property DwarfInfo : TFpDwarfInfo read FDwarfInfo
        property MemReader : TFpLldbDbgMemReader read FMemReader
        property MemManager : TFpDbgMemManager read FMemManager
        property MemModel : TFpDbgMemModel read FMemModel
        property ReaderErrors : String read FReaderErrors
        property IsSuccess : Boolean read FIsSuccess

const
    MAX_CTX_CACHE = 30

type

    { TFpLldbDebugDebuggerPropertiesMemLimits }

    TFpLldbDebugDebuggerPropertiesMemLimits = class ( TPersistent ):
        private
        const DEF_MaxMemReadSize = 512 * 1024
        DEF_MaxStringLen = 10000
        DEF_MaxArrayLen = 400
        DEF_MaxNullStringSearchLen = 4000
        private
        FMaxMemReadSize : QWord
        FMaxStringLen : QWord
        FMaxArrayLen : QWord
        FMaxNullStringSearchLen : QWord

        function MaxMemReadSizeIsStored : Boolean
        function MaxStringLenIsStored : Boolean
        function MaxArrayLenIsStored : Boolean
        function MaxNullStringSearchLenIsStored : Boolean
        procedure SetMaxMemReadSize ( AValue : QWord )
        procedure SetMaxStringLen ( AValue : QWord )
        procedure SetMaxArrayLen ( AValue : QWord )
        procedure SetMaxNullStringSearchLen ( AValue : QWord )
        public
        constructor Create
        procedure Assign ( Source : TPersistent ); override;
        published
        property MaxMemReadSize : QWord read FMaxMemReadSize write SetMaxMemReadSize stored MaxMemReadSizeIsStored default DEF_MaxMemReadSize

        property MaxStringLen : QWord read FMaxStringLen write SetMaxStringLen stored MaxStringLenIsStored default DEF_MaxStringLen
        property MaxArrayLen : QWord read FMaxArrayLen write SetMaxArrayLen stored MaxArrayLenIsStored default DEF_MaxArrayLen
        property MaxNullStringSearchLen : QWord read FMaxNullStringSearchLen write SetMaxNullStringSearchLen stored MaxNullStringSearchLenIsStored default DEF_MaxNullStringSearchLen

    { TFpLldbDebuggerProperties }

    TFpLldbDebuggerProperties = class ( TLldbDebuggerProperties ):
        private
        FAutoDeref : Boolean
        FIntrinsicPrefix : TFpIntrinsicPrefix
        FMemLimits : TFpLldbDebugDebuggerPropertiesMemLimits
        procedure SetMemLimits ( AValue : TFpLldbDebugDebuggerPropertiesMemLimits )
        public
        constructor Create; override;
        destructor Destroy; override;
        procedure Assign ( Source : TPersistent ); override;
        published
        property MemLimits : TFpLldbDebugDebuggerPropertiesMemLimits read FMemLimits write SetMemLimits
        property IntrinsicPrefix : TFpIntrinsicPrefix read FIntrinsicPrefix write FIntrinsicPrefix default ipColon
        property AutoDeref : Boolean read FAutoDeref write FAutoDeref default False

    { TFpLldbDebugger }

    TFpLldbDebugger = class ( TLldbDebugger ):
        private
        FWatchEvalList : TList
        FImageLoaderList : TDbgImageLoaderList
        FDwarfInfo : TFpDwarfInfo
        FPrettyPrinter : TFpPascalPrettyPrinter
        FMemReader : TFpLldbDbgMemReader
        FMemManager : TFpDbgMemManager
        FMemModel : TFpDbgMemModel
        FDwarfLoaderThread : TDwarfLoaderThread
        // cache last context
        FLastContext : array [ 0 .. MAX_CTX_CACHE - 1 ] of TFpDbgSymbolScope
        FLockUnLoadDwarf : integer
        FUnLoadDwarfNeeded : Boolean
        procedure DoBeginReceivingLines ( Sender : TObject )
        procedure DoEndReceivingLines ( Sender : TObject )
        protected
        procedure DoBeforeLaunch; override;
        procedure DoAfterLaunch ( var LaunchWarnings : string ); override;
        function CreateLineInfo : TDBGLineInfo; override;
        function CreateWatches : TWatchesSupplier; override;
        function CreateLocals : TLocalsSupplier; override;
        function CreateDisassembler : TDBGDisassembler; override;
        procedure DoState ( const OldState : TDBGState ); override;
        function HasDwarf : Boolean
        function LoadDwarf : String
        procedure UnLoadDwarf
        procedure LockUnLoadDwarf
        procedure UnLockUnLoadDwarf
        function RequestCommand ( const ACommand : TDBGCommand ; const AParams : array of const ; const ACallback : TMethod ) : Boolean; override;
        procedure QueueCommand ( const ACommand : TLldbDebuggerCommand ; ForceQueue : Boolean = False )

        procedure GetCurrentContext ( out AThreadId , AStackFrame : Integer )
        function GetLocationForContext ( AThreadId , AStackFrame : Integer ) : TDBGPtr
        function GetInfoContextForContext ( AThreadId , AStackFrame : Integer ) : TFpDbgSymbolScope
        {$IFdef WithWinMemReader}
        property TargetPID
        {$EndIf}
        property DebugInstructionQueue
        property MemReader : TFpLldbDbgMemReader read FMemReader
        protected
        procedure DoWatchFreed ( Sender : TObject )
        function EvaluateExpression ( AWatchValue : IDbgWatchValueIntf ; AExpression : String ; out AResText : String ; out ATypeInfo : TDBGType ; EvalFlags : TWatcheEvaluateFlags = [ ] ) : Boolean
        property CurrentThreadId
        property CurrentStackFrame
        property CommandQueue
        public
        class function CreateProperties : TDebuggerProperties; override;
        class function Caption : String; override;
        class function ExeBaseName : String; override;
        class function RequiredCompilerOpts ( ATargetCPU , ATargetOS : String ) : TDebugCompilerRequirements; override;
        public
        constructor Create ( const AExternalDebugger : String ); override;
        destructor Destroy; override;

procedure Register

implementation

var
    DBG_VERBOSE , DBG_ERRORS : PLazLoggerLogGroup

type
    TFPLldbWatches = class

    { TFpLldbDebuggerCommandEvaluate }

    TFpLldbDebuggerCommandEvaluate = class ( TLldbDebuggerCommand ):
        private
        FOwner : TFPLldbWatches
        protected
        procedure DoExecute; override;
        procedure DoFree; override;
        procedure DoCancel; override;
        public
        constructor Create ( AOwner : TFPLldbWatches )

    { TFPLldbWatches }

    TFPLldbWatches = class ( TWatchesSupplier ):
        private
        FWatchEvalLock : Integer
        FEvaluationCmdObj : TFpLldbDebuggerCommandEvaluate
        FWatchEvalCancel : Boolean
        protected
        function FpDebugger : TFpLldbDebugger
        procedure DoStateChange ( const AOldState : TDBGState ); override;
        procedure ProcessEvalList
        procedure QueueCommand
        procedure InternalRequestData ( AWatchValue : IDbgWatchValueIntf ); override;
        public

    TFPLldbLocals = class

    { TFpLldbDebuggerCommandLocals }

    TFpLldbDebuggerCommandLocals = class ( TLldbDebuggerCommand ):
        private
        FOwner : TFPLldbLocals
        FLocals : IDbgLocalsListIntf
        procedure DoLocalsFreed ( Sender : TObject )
        protected
        procedure DoExecute; override;
        procedure DoCancel; override;
        public
        constructor Create ( AOwner : TFPLldbLocals ; ALocals : IDbgLocalsListIntf )

    { TFPLldbLocals }

    TFPLldbLocals = class ( TLocalsSupplier ):
        private
        FLocalsEvalCancel : Boolean
        procedure ProcessLocals ( ALocals : IDbgLocalsListIntf )
        protected
        function FpDebugger : TFpLldbDebugger
        procedure DoStateChange ( const AOldState : TDBGState ); override;
        public
        procedure RequestData ( ALocals : IDbgLocalsListIntf ); override;

    { TFpLldbLineInfo }

    TFpLldbLineInfo = class ( TDBGLineInfo ):
        private
        FRequestedSources : TStringList
        protected
        function FpDebugger : TFpLldbDebugger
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

    TFpLldbDBGDisassembler = class

    TFpLldbDebuggerCommandDisassemble = class ( TLldbDebuggerCommand ):
        private
        FOwner : TFpLldbDBGDisassembler
        FAddr : TDBGPtr
        FBeforeAddr : TDBGPtr
        FLinesAfter : Cardinal
        protected
        procedure InstrFinished ( Sender : TObject )
        procedure CmdFinished ( Sender : TObject )
        procedure DoExecute; override;
        public
        constructor Create ( AOwner : TFpLldbDBGDisassembler ; AnAddr : TDBGPtr ; ALinesBefore , ALinesAfter : Cardinal )

    { TLldbDBGDisassembler }

    TFpLldbDBGDisassembler = class ( TDBGDisassembler ):
        private
        FIsDisassembling : Boolean
        protected
        function FpDebugger : TFpLldbDebugger
        function PrepareEntries ( AnAddr : TDbgPtr ; ALinesBefore , ALinesAfter : Integer ) : boolean; override;
        public
        constructor Create ( const ADebugger : TDebuggerIntf )
        procedure EntriesFinished
        property EntryRanges

    { TFpLldbDebugDebuggerPropertiesMemLimits }

function TFpLldbDebugDebuggerPropertiesMemLimits . MaxMemReadSizeIsStored : Boolean:
    Result := FMaxMemReadSize <> DEF_MaxMemReadSize

function TFpLldbDebugDebuggerPropertiesMemLimits . MaxStringLenIsStored : Boolean:
    Result := FMaxStringLen <> DEF_MaxStringLen

function TFpLldbDebugDebuggerPropertiesMemLimits . MaxArrayLenIsStored : Boolean:
    Result := FMaxArrayLen <> DEF_MaxArrayLen

function TFpLldbDebugDebuggerPropertiesMemLimits . MaxNullStringSearchLenIsStored : Boolean:
    Result := FMaxNullStringSearchLen <> DEF_MaxNullStringSearchLen

procedure TFpLldbDebugDebuggerPropertiesMemLimits . SetMaxMemReadSize ( AValue : QWord ):
    if ( AValue <> 0 ) and ( AValue < MINIMUM_MEMREAD_LIMIT ) then:
        AValue := MINIMUM_MEMREAD_LIMIT
    if FMaxMemReadSize = AValue then:
        Exit
    FMaxMemReadSize := AValue

    MaxStringLen := MaxStringLen
    MaxArrayLen := MaxArrayLen
    MaxNullStringSearchLen := MaxNullStringSearchLen

procedure TFpLldbDebugDebuggerPropertiesMemLimits . SetMaxStringLen ( AValue : QWord ):
    if ( AValue > FMaxMemReadSize ) then:
        AValue := FMaxMemReadSize
    if FMaxStringLen = AValue then:
        Exit
    FMaxStringLen := AValue
    MaxNullStringSearchLen := MaxNullStringSearchLen

procedure TFpLldbDebugDebuggerPropertiesMemLimits . SetMaxArrayLen ( AValue : QWord ):
    if ( AValue > FMaxMemReadSize ) then:
        AValue := FMaxMemReadSize
    if FMaxArrayLen = AValue then:
        Exit
    FMaxArrayLen := AValue

procedure TFpLldbDebugDebuggerPropertiesMemLimits . SetMaxNullStringSearchLen ( AValue : QWord ):
    if ( AValue > FMaxStringLen ) then:
        AValue := FMaxStringLen
    if ( AValue > FMaxMemReadSize ) then:
        AValue := FMaxMemReadSize
    if FMaxNullStringSearchLen = AValue then:
        Exit
    FMaxNullStringSearchLen := AValue

constructor TFpLldbDebugDebuggerPropertiesMemLimits . Create:
    inherited Create
    FMaxMemReadSize := DEF_MaxMemReadSize
    FMaxStringLen := DEF_MaxStringLen
    FMaxArrayLen := DEF_MaxArrayLen
    FMaxNullStringSearchLen := DEF_MaxNullStringSearchLen

procedure TFpLldbDebugDebuggerPropertiesMemLimits . Assign ( Source : TPersistent ):
    if Source is TFpLldbDebugDebuggerPropertiesMemLimits then:
        FMaxMemReadSize := TFpLldbDebugDebuggerPropertiesMemLimits ( Source ) . FMaxMemReadSize
        FMaxStringLen := TFpLldbDebugDebuggerPropertiesMemLimits ( Source ) . FMaxStringLen
        FMaxArrayLen := TFpLldbDebugDebuggerPropertiesMemLimits ( Source ) . FMaxArrayLen
        FMaxNullStringSearchLen := TFpLldbDebugDebuggerPropertiesMemLimits ( Source ) . FMaxNullStringSearchLen

{ TFpLldbDebuggerProperties }

procedure TFpLldbDebuggerProperties . SetMemLimits ( AValue : TFpLldbDebugDebuggerPropertiesMemLimits ):
    FMemLimits . Assign ( AValue )

constructor TFpLldbDebuggerProperties . Create:
    inherited Create
    FMemLimits := TFpLldbDebugDebuggerPropertiesMemLimits . Create
    FIntrinsicPrefix := ipColon
    FAutoDeref := False

destructor TFpLldbDebuggerProperties . Destroy:
    inherited Destroy
    FMemLimits . Free

procedure TFpLldbDebuggerProperties . Assign ( Source : TPersistent ):
    inherited Assign ( Source )
    if Source is TFpLldbDebuggerProperties then:
        FMemLimits . Assign ( TFpLldbDebuggerProperties ( Source ) . MemLimits )
        FIntrinsicPrefix := TFpLldbDebuggerProperties ( Source ) . FIntrinsicPrefix
        FAutoDeref := TFpLldbDebuggerProperties ( Source ) . FAutoDeref

{ TDwarfLoaderThread }

procedure TDwarfLoaderThread . Execute:
    var
        AnImageLoader : TDbgImageLoader
    debugln ( DBG_VERBOSE , [ 'THREAD TFpLldbDebugger.LoadDwarf ' ] )
    try:
        AnImageLoader := TDbgImageLoader . Create ( FFileName )
        if not AnImageLoader . IsValid then:
            FreeAndNil ( AnImageLoader )
            exit
        if Terminated then:
            exit

        FImageLoaderList := TDbgImageLoaderList . Create ( True )
        AnImageLoader . AddToLoaderList ( FImageLoaderList )
        FReaderErrors := AnImageLoader . ReaderErrors
        if Terminated then:
            exit

        {$IFdef WithWinMemReader}
        FMemReader := TFpLldbAndWin32DbgMemReader . Create ( FDebugger )
        {$Else}
        FMemReader := TFpLldbDbgMemReader . Create ( FDebugger )
        {$ENDIF}
        FMemModel := TFpDbgMemModel . Create
        FMemManager := TFpDbgMemManager . Create ( FMemReader , TFpDbgMemConvertorLittleEndian . Create , FMemModel )
        FMemManager . SetCacheManager ( TFpLldbDbgMemCacheManagerSimple . Create )
        if Terminated then:
            exit

        FDwarfInfo := TFpDwarfInfo . Create ( FImageLoaderList , FMemManager , FMemManager . MemModel )
        if Terminated then:
            exit

        FDwarfInfo . LoadCompilationUnits
        debugln ( DBG_VERBOSE , [ 'finish THREAD TFpLldbDebugger.LoadDwarf ' ] )

        FIsSuccess := True
    except:
        on E : Exception do:
            FReaderErrors := FReaderErrors + E . Message
            debugln ( DBG_ERRORS , [ 'LoaderThread failed ' , E . ClassName , ', ' , E . Message ] )

constructor TDwarfLoaderThread . Create ( AFileName : String ; ADebugger : TFpLldbDebugger ):
    FFileName := AFileName
    FDebugger := ADebugger
    inherited Create ( False )

procedure TDwarfLoaderThread . FreeDwarf:
    FreeAndNil ( FDwarfInfo )
    FreeAndNil ( FImageLoaderList )
    FreeAndNil ( FMemReader )
    if FMemManager <> nil then:
        FMemManager . TargetMemConvertor . Free
    FreeAndNil ( FMemManager )
    FreeAndNil ( FMemModel )

{ TFpLldbDebuggerCommandLocals }

procedure TFpLldbDebuggerCommandLocals . DoLocalsFreed ( Sender : TObject ):
    FLocals := nil

procedure TFpLldbDebuggerCommandLocals . DoExecute:
    if FLocals <> nil then:
        FOwner . ProcessLocals ( FLocals )
        FLocals . RemoveFreeNotification ( @ DoLocalsFreed )
    if TFpLldbDebugger ( Debugger ) . MemReader <> nil then:
        TFpLldbDebugger ( Debugger ) . MemReader . Enabled := True
    Finished

procedure TFpLldbDebuggerCommandLocals . DoCancel:
    inherited DoCancel
    FOwner . FLocalsEvalCancel := True
    if TFpLldbDebugger ( Debugger ) . MemReader <> nil then:
        TFpLldbDebugger ( Debugger ) . MemReader . Enabled := False

constructor TFpLldbDebuggerCommandLocals . Create ( AOwner : TFPLldbLocals ; ALocals : IDbgLocalsListIntf ):
    inherited Create ( AOwner . FpDebugger )
    FOwner := AOwner
    FLocals := ALocals
    FLocals . AddFreeNotification ( @ DoLocalsFreed )
    CancelableForRun := True
    //////  Priority := 1; // before watches

{ TFPLldbLocals }

procedure TFPLldbLocals . ProcessLocals ( ALocals : IDbgLocalsListIntf ):
    var
        Ctx : TFpDbgSymbolScope
        ProcVal : TFpValue
        i : Integer
        m : TFpValue
        n , v : String
        r : IDbgWatchDataIntf
    if FLocalsEvalCancel then:
        ALocals . Validity := ddsInvalid
        exit

    FpDebugger . LockUnLoadDwarf
    Ctx := FpDebugger . GetInfoContextForContext ( ALocals . ThreadId , ALocals . StackFrame )
    ProcVal := nil
    try:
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
            if FLocalsEvalCancel then:
                ALocals . Validity := ddsInvalid
                ALocals . EndUpdate
                exit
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
        ALocals . Validity := ddsValid
        ALocals . EndUpdate
    finally:
        Ctx . ReleaseReference
        ProcVal . ReleaseReference
        FpDebugger . UnLockUnLoadDwarf

function TFPLldbLocals . FpDebugger : TFpLldbDebugger:
    Result := TFpLldbDebugger ( Debugger )

procedure TFPLldbLocals . DoStateChange ( const AOldState : TDBGState ):
    inherited DoStateChange ( AOldState )
    FLocalsEvalCancel := False

procedure TFPLldbLocals . RequestData ( ALocals : IDbgLocalsListIntf ):
    var
        LocalsCmdObj : TFpLldbDebuggerCommandLocals
    if ( Debugger = nil ) or not ( Debugger . State in [ dsPause , dsInternalPause ] ) then:
        Exit

    FpDebugger . Threads . CurrentThreads . Count
    // trigger threads, in case
    FpDebugger . Registers . CurrentRegistersList [ FpDebugger . CurrentThreadId , FpDebugger . CurrentStackFrame ] . Count

    // Join the queue, registers and threads are needed first
    LocalsCmdObj := TFpLldbDebuggerCommandLocals . Create ( Self , ALocals )
    //  LocalsCmdObj.Properties := [dcpCancelOnRun];
    // If a ExecCmd is running, then defer exec until the exec cmd is done
    //  FpDebugger.QueueCommand(LocalsCmdObj, ForceQueuing);
    FpDebugger . QueueCommand ( LocalsCmdObj )
    LocalsCmdObj . ReleaseReference

{ TFpLldbDebuggerCommandEvaluate }

procedure TFpLldbDebuggerCommandEvaluate . DoExecute:
    FOwner . FEvaluationCmdObj := nil
    FOwner . ProcessEvalList
    Finished
    if TFpLldbDebugger ( Debugger ) . FMemReader <> nil then:
        TFpLldbDebugger ( Debugger ) . FMemReader . Enabled := True

procedure TFpLldbDebuggerCommandEvaluate . DoFree:
    FOwner . FEvaluationCmdObj := nil
    inherited DoFree

procedure TFpLldbDebuggerCommandEvaluate . DoCancel:
    inherited DoCancel
    FOwner . FWatchEvalCancel := True
    if TFpLldbDebugger ( Debugger ) . FMemReader <> nil then:
        TFpLldbDebugger ( Debugger ) . FMemReader . Enabled := False

//procedure TFpLldbDebuggerCommandEvaluate.DoCancel;
//begin
//  FOwner.FpDebugger.FWatchEvalList.Clear;
//  FOwner.FEvaluationCmdObj := nil;
//  inherited DoCancel;
//end;

constructor TFpLldbDebuggerCommandEvaluate . Create ( AOwner : TFPLldbWatches ):
    inherited Create ( AOwner . FpDebugger )
    FOwner := AOwner
    CancelableForRun := True
    //Priority := 0;

{$IFdef WithWinMemReader}
{ TFpLldbAndWin32DbgMemReader }

destructor TFpLldbAndWin32DbgMemReader . Destroy:
    CloseProcess
    inherited Destroy

function TFpLldbAndWin32DbgMemReader . ReadMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ) : Boolean:
    var
        BytesRead : SizeUInt
    {$IFdef MSWindows}
    Result := ReadProcessMemory ( hProcess , Pointer ( AnAddress ) , ADest , ASize , BytesRead ) and ( BytesRead = ASize )
    //DebugLn(['*&*&*&*& ReadMem ', dbgs(Result), '  at ', AnAddress, ' Size ',ASize, ' br=',BytesRead, ' b1',PBYTE(ADest)^]);
    {$ELSE}
    Result := inherited ReadMemory ( AnAddress , ASize , ADest )
    {$ENDIF}

procedure TFpLldbAndWin32DbgMemReader . OpenProcess ( APid : Cardinal ):
    {$IFdef MSWindows}
    debugln ( DBG_VERBOSE , [ 'OPEN process ' , APid ] )
    if APid <> 0 then:
        hProcess := windows . OpenProcess ( PROCESS_CREATE_THREAD or PROCESS_QUERY_INFORMATION or PROCESS_VM_OPERATION or PROCESS_VM_WRITE or PROCESS_VM_READ , False , APid )
    {$ENDIF}

procedure TFpLldbAndWin32DbgMemReader . CloseProcess:
    {$IFdef MSWindows}
    if hProcess <> 0 then:
        CloseHandle ( hProcess )
    {$ENDIF}
{$ENDIF}

{ TFpLldbDbgMemReader }

constructor TFpLldbDbgMemReader . Create ( ADebugger : TFpLldbDebugger ):
    FDebugger := ADebugger
    FEnabled := True
    //FCmd := TLldbDebuggerCommandMemReader.Create(ADebugger);

destructor TFpLldbDbgMemReader . Destroy:
    //FCmd.ReleaseReference;
    inherited Destroy

function TFpLldbDbgMemReader . ReadMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ) : Boolean:
    var
        i : Integer
        InStr : TLldbInstructionMemory
    Result := False
    if not Enabled then:
        Exit
    InStr := TLldbInstructionMemory . Create ( AnAddress , ASize )
    try:
        FDebugger . DebugInstructionQueue . QueueInstruction ( InStr )
        while not InStr . IsCompleted do:
            Application . ProcessMessages
            sleep ( 30 )

        debugln ( DBG_VERBOSE , [ 'TFpLldbDbgMemReader.ReadMemory got mem ' , AnAddress , ' ' , ASize , ' ' , Length ( InStr . Res ) ] )

        if Length ( InStr . Res ) <> ASize then:
            exit

        for i := 0 to ASize - 1 do:
            PByte ( ADest + i ) ^ := InStr . Res [ i ]

    finally:
        InStr . ReleaseReference
    Result := True

function TFpLldbDbgMemReader . ReadMemoryEx ( AnAddress , AnAddressSpace : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ) : Boolean:
    Result := False

function TFpLldbDbgMemReader . ReadRegister ( ARegNum : Cardinal ; out AValue : TDbgPtr ; AContext : TFpDbgLocationContext ) : Boolean:
    var
        rname : String
        v : String
        i : Integer
        Reg : TRegisters
        RegVObj : TRegisterDisplayValue
        CmdQueue : TLldbDebuggerCommandQueue
        QItem : TLldbDebuggerCommand
    Result := False
    if not Enabled then:
        Exit

    if FDebugger . FDwarfInfo . TargetInfo . machineType in [ mtARM , mtARM64 ] then:
        case ARegNum of:
            0 .. 28:
                rname := 'X' + inttostr ( ARegNum )
            29:
                rname := 'FP'
            30:
                rname := 'LR'
            31:
                rname := 'SP'
            32:
                rname := 'PC'
            else:
                exit

    // WINDOWS gdb dwarf names
    else if FDebugger . FDwarfInfo . TargetInfo . bitness = b64 then:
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
    assert ( AContext <> nil , 'TFpLldbDbgMemReader.ReadRegister: AContext <> nil' )

    Reg := FDebugger . Registers . CurrentRegistersList [ AContext . ThreadId , AContext . StackFrame ]
    Reg . Count
    // trigger
    if ( reg . DataValidity = ddsRequested ) then:
        CmdQueue := FDebugger . CommandQueue
        if CmdQueue . Count > 0 then:
            QItem := CmdQueue . Items [ CmdQueue . Count - 1 ]
            if ( QItem is TLldbDebuggerCommandRegister ) and ( TLldbDebuggerCommandRegister ( QItem ) . Registers = Reg ) then:
                QItem . AddReference
                CmdQueue . Delete ( CmdQueue . Count - 1 )
                QItem . Execute
                while Reg . DataValidity = ddsRequested do:
                    Application . ProcessMessages
                    CheckSynchronize ( 25 )
                QItem . ReleaseReference

    if ( reg . Count = 0 ) or ( reg . DataValidity <> ddsValid ) then:
        DebugLn ( DBG_VERBOSE , [ 'Cant get Registers for context ' , AContext . ThreadId , ', ' , AContext . StackFrame , ', ' , dbgs ( Reg . DataValidity ) , ' Reg:' , rname ] )
        exit

    for i := 0 to Reg . Count - 1 do:
        if UpperCase ( Reg [ i ] . Name ) = rname then:
            RegVObj := Reg [ i ] . ValueObjFormat [ rdDefault ]
            if RegVObj <> nil then:
                v := RegVObj . Value [ rdDefault ]
            else:
                v := ''
            if pos ( ' ' , v ) > 1 then:
                v := copy ( v , 1 , pos ( ' ' , v ) - 1 )
            Result := true
            try:
                AValue := StrToQWord ( v )
            except:
                Result := False
            exit

function TFpLldbDbgMemReader . RegisterSize ( ARegNum : Cardinal ) : Integer:
    if FDebugger . FDwarfInfo . TargetInfo . bitness = b64 then:
        Result := 8
    // for the very few supported...
    else:
        Result := 4
    // for the very few supported...

{ TFpLldbDbgMemCacheManagerSimple }

constructor TFpLldbDbgMemCacheManagerSimple . Create:
    FList := TList . Create
    inherited Create

destructor TFpLldbDbgMemCacheManagerSimple . Destroy:
    Clear
    inherited Destroy
    FList . Free

function TFpLldbDbgMemCacheManagerSimple . ReadMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ) : Boolean:
    var
        i : Integer
    i := - 1
    if not HasMemory ( AnAddress , ASize ) then:
        i := FList . Add ( AddCache ( AnAddress , ASize ) )
    Result := inherited ReadMemory ( AnAddress , ASize , ADest )

    // Only auto add caches, if success. May get a request for a subset later (pchar)
    if ( not Result ) and ( i >= 0 ) then:
        RemoveCache ( TFpDbgMemCacheBase ( FList [ i ] ) )
        FList . Delete ( i )

procedure TFpLldbDbgMemCacheManagerSimple . Clear:
    var
        i : Integer
    for i := 0 to FList . Count - 1 do:
        RemoveCache ( TFpDbgMemCacheBase ( FList [ i ] ) )
    FList . Clear

{ TFPLldbWatches }

function TFPLldbWatches . FpDebugger : TFpLldbDebugger:
    Result := TFpLldbDebugger ( Debugger )

procedure TFPLldbWatches . DoStateChange ( const AOldState : TDBGState ):
    inherited DoStateChange ( AOldState )
    FWatchEvalCancel := False

procedure TFPLldbWatches . ProcessEvalList:
    var
        WatchValue : IDbgWatchValueIntf
        ResTypeInfo : TDBGType
        ResText : String

    function IsWatchValueAlive : Boolean:
        Result := ( FpDebugger . FWatchEvalList . Count > 0 ) and ( FpDebugger . FWatchEvalList [ 0 ] = Pointer ( WatchValue ) )
    if ( FpDebugger . FWatchEvalList . Count = 0 ) or ( FWatchEvalLock > 0 ) or FWatchEvalCancel then:
        exit

    debugln ( DBG_VERBOSE , [ 'ProcessEvalList ' ] )
    inc ( FWatchEvalLock )
    FpDebugger . LockUnLoadDwarf
    try:
        // TODO: if the stack/thread is changed, registers will be wrong
        while ( FpDebugger . FWatchEvalList . Count > 0 ) and ( FEvaluationCmdObj = nil ) and ( not FWatchEvalCancel ) do:
            WatchValue := IDbgWatchValueIntf ( FpDebugger . FWatchEvalList [ 0 ] )
            if FpDebugger . Registers . CurrentRegistersList [ WatchValue . ThreadId , WatchValue . StackFrame ] . Count = 0 then:
                // trigger register
                FpDebugger . Registers . CurrentRegistersList [ FpDebugger . CurrentThreadId , FpDebugger . CurrentStackFrame ] . Count
                QueueCommand
                exit

            try:
                ResTypeInfo := nil
                if not FpDebugger . EvaluateExpression ( WatchValue , WatchValue . Expression , ResText , ResTypeInfo ) then:
                    if IsWatchValueAlive then:
                        debugln ( DBG_VERBOSE or DBG_ERRORS , [ 'TFPLldbWatches.InternalRequestData FAILED ' , WatchValue . Expression ] )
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

procedure TFPLldbWatches . QueueCommand:
    FEvaluationCmdObj := TFpLldbDebuggerCommandEvaluate . Create ( Self )
    //  FEvaluationCmdObj.Properties := [dcpCancelOnRun];
    // If a ExecCmd is running, then defer exec until the exec cmd is done
    FpDebugger . QueueCommand ( FEvaluationCmdObj )
    FEvaluationCmdObj . ReleaseReference

procedure TFPLldbWatches . InternalRequestData ( AWatchValue : IDbgWatchValueIntf ):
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
    // TODO currentframe should not be needed?
    FpDebugger . Registers . CurrentRegistersList [ FpDebugger . CurrentThreadId , FpDebugger . CurrentStackFrame ] . Count
    // trigger register, in case
    FpDebugger . Registers . CurrentRegistersList [ AWatchValue . ThreadId , AWatchValue . StackFrame ] . Count
    // trigger register, in case

    // Join the queue, registers and threads are needed first
    QueueCommand

{ TFpLldbLineInfo }

function TFpLldbLineInfo . FpDebugger : TFpLldbDebugger:
    Result := TFpLldbDebugger ( Debugger )

procedure TFpLldbLineInfo . DoStateChange ( const AOldState : TDBGState ):
    //inherited DoStateChange(AOldState);
    if not ( Debugger . State in [ dsPause , dsInternalPause , dsRun ] ) then:
        ClearSources

procedure TFpLldbLineInfo . ClearSources:
    FRequestedSources . Clear

constructor TFpLldbLineInfo . Create ( const ADebugger : TDebuggerIntf ):
    FRequestedSources := TStringList . Create
    inherited Create ( ADebugger )

destructor TFpLldbLineInfo . Destroy:
    FreeAndNil ( FRequestedSources )
    inherited Destroy

function TFpLldbLineInfo . Count : Integer:
    Result := FRequestedSources . Count

function TFpLldbLineInfo . HasAddress ( const AIndex : Integer ; const ALine : Integer ) : Boolean:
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

function TFpLldbLineInfo . GetInfo ( AAdress : TDbgPtr ; out ASource , ALine , AOffset : Integer ) : Boolean:
    Result := False
    //ASource := '';
    //ALine := 0;
    //if not FpDebugger.HasDwarf then
    //  exit(nil);
    //FpDebugger.FDwarfInfo.

function TFpLldbLineInfo . IndexOf ( const ASource : String ) : integer:
    Result := FRequestedSources . IndexOf ( ASource )

procedure TFpLldbLineInfo . Request ( const ASource : String ):
    var
        BaseName : String
    if not FpDebugger . HasDwarf then:
        exit
    FRequestedSources . AddObject ( ASource , TObject ( FpDebugger . FDwarfInfo . GetLineAddressMap ( ASource ) ) )
    BaseName := ExtractFileName ( ASource )
    if ( ASource <> BaseName ) and ( IndexOf ( BaseName ) < 0 ) then:
        FRequestedSources . AddObject ( ASource , TObject ( FpDebugger . FDwarfInfo . GetLineAddressMap ( BaseName ) ) )

    DoChange ( ASource )

procedure TFpLldbLineInfo . Cancel ( const ASource : String ):
    //

{ TFpLldbDebuggerCommandDissassemble }

constructor TFpLldbDebuggerCommandDisassemble . Create ( AOwner : TFpLldbDBGDisassembler ; AnAddr : TDBGPtr ; ALinesBefore , ALinesAfter : Cardinal ):
    inherited Create ( AOwner . FpDebugger )
    FOwner := AOwner
    FAddr := AnAddr
    FBeforeAddr := FAddr - Min ( ALinesBefore * DAssBytesPerCommandAvg , DAssMaxRangeSize )
    FLinesAfter := ALinesAfter
    CancelableForRun := True

procedure TFpLldbDebuggerCommandDisassemble . CmdFinished ( Sender : TObject ):
    InstrFinished ( Sender )
    Fowner . EntriesFinished
    Finished

procedure TFpLldbDebuggerCommandDisassemble . InstrFinished ( Sender : TObject ):
    var
        Instr : TLldbInstructionDisassem absolute Sender
        Range : TDBGDisassemblerEntryRange
        AnEntry : TDisassemblerEntry
        SrcFileName , LineAddrStr : String
        i , j , StatIndex , FirstIndex , SrcFileLine : Integer
        Sym : TFpSymbol
        ALastAddr , LineAddr : TDBGPtr
    StatIndex := 0
    FirstIndex := 0
    SrcFileLine := 0
    SrcFileName := ''
    Sym := nil
    ALastAddr := 0
    Range := TDBGDisassemblerEntryRange . Create

    i := 0
    while ( i < Instr . Res . Count ) do:
        if AnsiStrPos ( PAnsiChar ( Instr . Res [ i ] ) , '0x' ) = nil then:
            Instr . Res . Delete ( i )
        else:
            Inc ( i )

    For i := 0 to Instr . Res . Count - 1 do:

        SScanf ( Instr . Res [ i ] , '%s0xsx %s' , [ @ LineAddrStr ] )
        if ( LineAddrStr <> '' ) and ( LineAddrStr [ Length ( LineAddrStr ) ] = ':' ) then:
            Delete ( LineAddrStr , Length ( LineAddrStr ) , 1 )
        LineAddr := StrToInt64 ( LineAddrStr )
        if i = 0 then:
            Range . RangeStartAddr := LineAddr
        Sym := FOwner . FpDebugger . FDwarfInfo . FindProcSymbol ( LineAddr )

        // If this is the last statement for this source-code-line, fill the
        // SrcStatementCount from the prior statements.
        if ( assigned ( Sym ) and ( ( SrcFileName <> Sym . FileName ) or ( SrcFileLine <> Sym . Line ) ) ) or ( not assigned ( Sym ) and ( ( SrcFileLine <> 0 ) or ( SrcFileName <> '' ) ) ) then:
            for j := 0 to StatIndex - 1 do:
                Range . EntriesPtr [ FirstIndex + j ] ^ . SrcStatementCount := StatIndex
            StatIndex := 0
            FirstIndex := i

        if assigned ( Sym ) then:
            SrcFileName := Sym . FileName
            SrcFileLine := Sym . Line
            Sym . ReleaseReference
        else:
            SrcFileName := ''
            SrcFileLine := 0

        AnEntry . Addr := LineAddr
        AnEntry . Dump := ''
        AnEntry . Statement := AnsiStrPos ( PAnsiChar ( Instr . Res [ i ] ) , ':' )
        AnEntry . SrcFileLine := SrcFileLine
        AnEntry . SrcFileName := SrcFileName
        AnEntry . SrcStatementIndex := StatIndex
        Range . Append ( @ AnEntry )

        Inc ( StatIndex )
        ALastAddr := LineAddr

    if Range . Count > 0 then:
        Range . RangeEndAddr := ALastAddr
        Range . LastEntryEndAddr := ALastAddr
        FOwner . EntryRanges . AddRange ( Range )
    else:
        Range . Free

procedure TFpLldbDebuggerCommandDisassemble . DoExecute:
    var
        DInstr : TLldbInstructionDisassem
        Sym : TFpSymbol
        StartRange , EndRange : TDBGPtr

    Sym := FOwner . FpDebugger . FDwarfInfo . FindProcSymbol ( FBeforeAddr )
    if Sym <> nil then:
        StartRange := Sym . Address . Address
    else:
        StartRange := FBeforeAddr

    EndRange := FAddr + $20
    // Make sure ranges overlap;

    DInstr := TLldbInstructionDisassem . CreateRange ( StartRange , EndRange )
    DInstr . OnFinish := @ InstrFinished
    QueueInstruction ( DInstr )
    DInstr . ReleaseReference

    // Make sure FlinesAfter returned is slightly bigger than requested
    // so that FindRange() will return true
    DInstr := TLldbInstructionDisassem . Create ( FAddr , FLinesAfter + 5 )
    DInstr . OnFinish := @ CmdFinished
    QueueInstruction ( DInstr )
    DInstr . ReleaseReference

{ TFpLldbDBGDisassembler }

constructor TFpLldbDBGDisassembler . Create ( const ADebugger : TDebuggerIntf ):
    inherited Create ( ADebugger )
    FIsDisassembling := False

procedure TFpLldbDBGDisassembler . EntriesFinished:
    OnChange ( self )
    FIsDisassembling := False

function TFpLldbDBGDisassembler . FpDebugger : TFpLldbDebugger:
    Result := TFpLldbDebugger ( Debugger )

function TFpLldbDBGDisassembler . PrepareEntries ( AnAddr : TDbgPtr ; ALinesBefore , ALinesAfter : Integer ) : boolean:
    var
        cmd : TFpLldbDebuggerCommandDisassemble
    Result := False
    if ( Debugger = nil ) or not ( Debugger . State = dsPause ) or FIsDisassembling or ( TFpLldbDebugger ( Debugger ) . FDwarfInfo = nil ) then:
        exit
    FIsDisassembling := True
    cmd := TFpLldbDebuggerCommandDisassemble . Create ( self , AnAddr , ALinesBefore , ALinesAfter )
    TFpLldbDebugger ( Debugger ) . QueueCommand ( cmd )
    cmd . ReleaseReference
    Result := True

{ TFpLldbDebugger }

procedure TFpLldbDebugger . DoState ( const OldState : TDBGState ):
    var
        i : Integer
    if FMemReader <> nil then:
        FMemReader . Enabled := True
    inherited DoState ( OldState )
    if State in [ dsStop , dsError , dsNone ] then:
        UnLoadDwarf

    if OldState in [ dsPause , dsInternalPause ] then:
        for i := 0 to MAX_CTX_CACHE - 1 do:
            ReleaseRefAndNil ( FLastContext [ i ] )
        if not ( State in [ dsPause , dsInternalPause ] ) then:
            for i := 0 to FWatchEvalList . Count - 1 do:
                IDbgWatchValueIntf ( FWatchEvalList [ i ] ) . RemoveFreeNotification ( @ DoWatchFreed )
                //TWatchValueBase(FWatchEvalList[i]).Validity := ddsInvalid;
            FWatchEvalList . Clear
    if ( State = dsRun ) and ( FMemManager <> nil ) then:
        TFpLldbDbgMemCacheManagerSimple ( FMemManager . CacheManager ) . Clear

function TFpLldbDebugger . HasDwarf : Boolean:
    Result := FDwarfInfo <> nil

function TFpLldbDebugger . LoadDwarf : String:
    var
        AnImageLoader : TDbgImageLoader
        Loader : TDwarfLoaderThread
    Result := ''
    // no errors/warnings
    Loader := FDwarfLoaderThread
    FDwarfLoaderThread := nil

    UnLoadDwarf

    if Loader <> nil then:
        debugln ( DBG_VERBOSE , [ 'Getting dwarf from FDwarfLoaderThread ' ] )
        Loader . WaitFor
        Result := Loader . ReaderErrors
        if not Loader . IsSuccess then:
            Result := 'Failed loading Dwarf debug info'
            Loader . FreeDwarf
            Loader . Free
            exit

        FImageLoaderList := Loader . ImageLoaderList
        FMemReader := Loader . MemReader
        FMemModel := Loader . MemModel
        FMemManager := Loader . MemManager
        FDwarfInfo := Loader . DwarfInfo
        Loader . Free

        if FDwarfInfo . TargetInfo . bitness = b64 then:
            FPrettyPrinter := TFpPascalPrettyPrinter . Create ( 8 )
        else:
            FPrettyPrinter := TFpPascalPrettyPrinter . Create ( 4 )
        exit

    debugln ( DBG_VERBOSE , [ 'TFpLldbDebugger.LoadDwarf ' ] )
    try:
        AnImageLoader := TDbgImageLoader . Create ( FileName )
        if not AnImageLoader . IsValid then:
            FreeAndNil ( AnImageLoader )
            exit
        FImageLoaderList := TDbgImageLoaderList . Create ( True )
        AnImageLoader . AddToLoaderList ( FImageLoaderList )
        Result := AnImageLoader . ReaderErrors
        {$IFdef WithWinMemReader}
        FMemReader := TFpLldbAndWin32DbgMemReader . Create ( Self )
        {$Else}
        FMemReader := TFpLldbDbgMemReader . Create ( Self )
        {$ENDIF}
        FMemModel := TFpDbgMemModel . Create
        FMemManager := TFpDbgMemManager . Create ( FMemReader , TFpDbgMemConvertorLittleEndian . Create , FMemModel )
        FMemManager . SetCacheManager ( TFpLldbDbgMemCacheManagerSimple . Create )

        FMemManager . MemLimits . MaxMemReadSize := TFpLldbDebuggerProperties ( GetProperties ) . MemLimits . MaxMemReadSize
        FMemManager . MemLimits . MaxArrayLen := TFpLldbDebuggerProperties ( GetProperties ) . MemLimits . MaxArrayLen
        FMemManager . MemLimits . MaxStringLen := TFpLldbDebuggerProperties ( GetProperties ) . MemLimits . MaxStringLen
        FMemManager . MemLimits . MaxNullStringSearchLen := TFpLldbDebuggerProperties ( GetProperties ) . MemLimits . MaxNullStringSearchLen

        FDwarfInfo := TFpDwarfInfo . Create ( FImageLoaderList , FMemManager , FMemManager . MemModel )
        FDwarfInfo . LoadCompilationUnits

        if FDwarfInfo . TargetInfo . bitness = b64 then:
            FPrettyPrinter := TFpPascalPrettyPrinter . Create ( 8 )
        else:
            FPrettyPrinter := TFpPascalPrettyPrinter . Create ( 4 )
    except:
        on E : Exception do:
            Result := Result + E . Message
            debugln ( DBG_ERRORS , [ 'LoaderThread failed ' , E . ClassName , ', ' , E . Message ] )
            UnLoadDwarf

procedure TFpLldbDebugger . UnLoadDwarf:
    if FLockUnLoadDwarf > 0 then:
        FUnLoadDwarfNeeded := True
        exit
    FUnLoadDwarfNeeded := False
    debugln ( DBG_VERBOSE , [ 'TFpLldbDebugger.UnLoadDwarf ' ] )
    FreeAndNil ( FDwarfInfo )
    FreeAndNil ( FImageLoaderList )
    FreeAndNil ( FMemReader )
    if FMemManager <> nil then:
        FMemManager . TargetMemConvertor . Free
    FreeAndNil ( FMemManager )
    FreeAndNil ( FMemModel )
    FreeAndNil ( FPrettyPrinter )

    if FDwarfLoaderThread <> nil then:
        debugln ( DBG_VERBOSE , [ 'Terminate FDwarfLoaderThread ' ] )
        FDwarfLoaderThread . Terminate
        FDwarfLoaderThread . WaitFor
        // This may take a while, but normally the thread should never exist in UnLoadDwarf
        FDwarfLoaderThread . FreeDwarf
        FreeAndNil ( FDwarfLoaderThread )

procedure TFpLldbDebugger . LockUnLoadDwarf:
    inc ( FLockUnLoadDwarf )

procedure TFpLldbDebugger . UnLockUnLoadDwarf:
    dec ( FLockUnLoadDwarf )
    if ( FLockUnLoadDwarf <= 0 ) and FUnLoadDwarfNeeded then:
        UnLoadDwarf

function TFpLldbDebugger . RequestCommand ( const ACommand : TDBGCommand ; const AParams : array of const ; const ACallback : TMethod ) : Boolean:
    var
        EvalFlags : TWatcheEvaluateFlags
        ResText : String
        ResType : TDBGType
    if ( ACommand = dcEvaluate ) then:
        EvalFlags := [ ]
        EvalFlags := TWatcheEvaluateFlags ( AParams [ 1 ] . VInteger )
        Result := False
        if ( HasDwarf ) then:
            Threads . CurrentThreads . Count
            // trigger threads, in case
            if Registers . CurrentRegistersList [ CurrentThreadId , CurrentStackFrame ] . Count = 0 then:
                // trigger register, in case
                Registers . CurrentRegistersList [ CurrentThreadId , CurrentStackFrame ] . Count
                while DebugInstructionQueue . RunningInstruction <> nil do:
                    // TODO: use a callback
                    Application . ProcessMessages
                    sleep ( 30 )
            Result := EvaluateExpression ( nil , String ( AParams [ 0 ] . VAnsiString ) , ResText , ResType , EvalFlags )
            if EvalFlags * [ defNoTypeInfo , defSimpleTypeInfo , defFullTypeInfo ] = [ defNoTypeInfo ] then:
                FreeAndNil ( ResType )
            TDBGEvaluateResultCallback ( ACallback ) ( Self , Result , ResText , ResType )
            Result := True
    else:
        Result := inherited RequestCommand ( ACommand , AParams , ACallback )

procedure TFpLldbDebugger . QueueCommand ( const ACommand : TLldbDebuggerCommand ; ForceQueue : Boolean ):
    inherited QueueCommand ( ACommand )
    //, ForceQueue);

procedure TFpLldbDebugger . GetCurrentContext ( out AThreadId , AStackFrame : Integer ):
    AThreadId := CurrentThreadId
    AStackFrame := CurrentStackFrame
    //  if CurrentThreadIdValid then begin
    //    AThreadId := CurrentThreadId;
    //
    //    if CurrentStackFrameValid then
    //      AStackFrame := CurrentStackFrame
    //    else
    //      AStackFrame := 0;
    //  end
    //  else begin
    //    AThreadId := 1;
    //    AStackFrame := 0;
    //  end;

function TFpLldbDebugger . GetLocationForContext ( AThreadId , AStackFrame : Integer ) : TDBGPtr:
    var
        s : TCallStackBase
        f : TCallStackEntry
        r : TRegisters
        v : string
        //Instr: TLldbDebuggerInstruction;
    (*
  Instr := TLldbDebuggerInstruction.Create(Format('-stack-list-frames %d %d', [AStackFrame, AStackFrame]), AThreadId, [], 0);
  Instr.AddReference;
  Instr.Cmd := TLldbDebuggerCommand.Create(Self);
  FTheDebugger.FInstructionQueue.RunInstruction(Instr);
  ok := Instr.IsSuccess and Instr.FHasResult;
  AResult := Instr.ResultData;
  Instr.Cmd.ReleaseReference;
  Instr.Cmd := nil;
  Instr.ReleaseReference;

  if ok then begin
    List := TLldbNameValueList.Create(R, ['stack']);
    Result := List.Values['frame'];
    List.Free;
  end;
*)

    Result := 0
    if ( AThreadId <= 0 ) then:
        GetCurrentContext ( AThreadId , AStackFrame )
    else if ( AStackFrame < 0 ) then:
        AStackFrame := 0

    //  t := Threads.CurrentThreads.EntryById[AThreadId];
    //  if t = nil then begin
    //    DebugLn(DBG_ERRORS, ['NO Threads']);
    //    exit;
    //  end;

    r := Registers . CurrentRegistersList [ AThreadId , AStackFrame ]
    if ( r <> nil ) and ( r . DataValidity = ddsValid ) then:
        try:
            if FDwarfInfo . TargetInfo . machineType in [ mtARM , mtARM64 ] then:
                v := r . EntriesByName [ 'PC' ] . ValueObjFormat [ rdDefault ] . Value [ rdDefault ]
            else if TargetWidth = 64 then:
                v := r . EntriesByName [ 'RIP' ] . ValueObjFormat [ rdDefault ] . Value [ rdDefault ]
            else:
                v := r . EntriesByName [ 'EIP' ] . ValueObjFormat [ rdDefault ] . Value [ rdDefault ]
            if pos ( ' ' , v ) > 1 then:
                v := copy ( v , 1 , pos ( ' ' , v ) - 1 )
            Result := StrToQWord ( v )
            exit
        except:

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

function TFpLldbDebugger . GetInfoContextForContext ( AThreadId , AStackFrame : Integer ) : TFpDbgSymbolScope:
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
        Result . AddReference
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
    Result . AddReference

procedure TFpLldbDebugger . DoWatchFreed ( Sender : TObject ):
    FWatchEvalList . Remove ( pointer ( Sender ) )

function TFpLldbDebugger . EvaluateExpression ( AWatchValue : IDbgWatchValueIntf ; AExpression : String ; out AResText : String ; out ATypeInfo : TDBGType ; EvalFlags : TWatcheEvaluateFlags ) : Boolean:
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
        ClassAddr , CNameAddr : TFpDbgMemLocation
        NameLen : QWord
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
    PasExpr . IntrinsicPrefix := TFpLldbDebuggerProperties ( GetProperties ) . IntrinsicPrefix
    PasExpr . AutoDeref := TFpLldbDebuggerProperties ( GetProperties ) . AutoDeref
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
            CastName := ''
            if ctx . LocationContext . ReadAddress ( ResValue . DataAddress , SizeVal ( Ctx . SizeOfAddress ) , ClassAddr ) then:
                {$PUSH}
                {$R-}
                {$Q-}
                ClassAddr . Address := ClassAddr . Address + 3 * Ctx . SizeOfAddress
                {$POP}
                if ctx . LocationContext . ReadAddress ( ClassAddr , SizeVal ( Ctx . SizeOfAddress ) , CNameAddr ) then:
                    if ( ctx . LocationContext . ReadUnsignedInt ( CNameAddr , SizeVal ( 1 ) , NameLen ) ) then:
                        if NameLen > 0 then:
                            if FMemManager . SetLength ( CastName , NameLen ) then:
                                {$PUSH}
                                {$R-}
                                {$Q-}
                                CNameAddr . Address := CNameAddr . Address + 1
                                {$POP}
                                ctx . LocationContext . ReadMemory ( CNameAddr , SizeVal ( NameLen ) , @ CastName [ 1 ] )
                                PasExpr2 := TFpPascalExpression . Create ( CastName + '(' + AExpression + ')' , Ctx )
                                PasExpr2 . IntrinsicPrefix := TFpLldbDebuggerProperties ( GetProperties ) . IntrinsicPrefix
                                PasExpr2 . AutoDeref := TFpLldbDebuggerProperties ( GetProperties ) . AutoDeref
                                PasExpr2 . ResultValue
                                if PasExpr2 . Valid then:
                                    PasExpr . Free
                                    PasExpr := PasExpr2
                                    ResValue := PasExpr . ResultValue
                                else:
                                    PasExpr2 . Free

        AMemDump := ( defMemDump in EvalFlags ) or ( ( ResValue <> nil ) and ( ResValue . Kind = skAddress ) )

        // TODO
        if ( AWatchValue <> nil ) and ( ResValue <> nil ) and ( not IsError ( ResValue . LastError ) ) and ( ( AWatchValue . RepeatCount <= 0 ) or AMemDump ) then:
            WatchResConv := TFpWatchResultConvertor . Create ( Ctx . LocationContext )
            if AMemDump then:
                Result := WatchResConv . WriteWatchResultMemDump ( ResValue , AWatchValue . ResData , AWatchValue . RepeatCount )
            else:
                Result := WatchResConv . WriteWatchResultData ( ResValue , AWatchValue . ResData , AWatchValue . RepeatCount )
            WatchResConv . Free
            if Result then:
                exit

        ddf := ddfDefault
        if AMemDump then:
            ddf := ddfMemDump
        case ResValue . Kind of:
            skNone:
                // maybe type
                TiSym := ResValue . DbgSymbol
                if ( TiSym <> nil ) and ( TiSym . SymbolType = stType ) then:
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
            debugln ( DBG_VERBOSE , [ 'TFPLldbWatches.InternalRequestData GOOOOOOD ' , AExpression ] )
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
        Ctx . ReleaseReference
        UnLockUnLoadDwarf

class function TFpLldbDebugger . CreateProperties : TDebuggerProperties:
    Result := TFpLldbDebuggerProperties . Create

procedure TFpLldbDebugger . DoBeginReceivingLines ( Sender : TObject ):
    inherited DoBeginReceivingLines ( Sender )
    CommandQueue . LockQueueRun

procedure TFpLldbDebugger . DoEndReceivingLines ( Sender : TObject ):
    CommandQueue . UnLockQueueRun
    inherited DoEndReceivingLines ( Sender )

procedure TFpLldbDebugger . DoBeforeLaunch:
    inherited DoBeforeLaunch
    if FDwarfInfo = nil then:
        FDwarfLoaderThread := TDwarfLoaderThread . Create ( FileName , Self )

procedure TFpLldbDebugger . DoAfterLaunch ( var LaunchWarnings : string ):
    inherited DoAfterLaunch ( LaunchWarnings )
    LaunchWarnings := LaunchWarnings + LoadDwarf
    {$IFdef WithWinMemReader}
    TFpLldbAndWin32DbgMemReader ( FMemReader ) . OpenProcess ( TargetPid )
    {$ENDIF}

function TFpLldbDebugger . CreateLineInfo : TDBGLineInfo:
    Result := TFpLldbLineInfo . Create ( Self )

function TFpLldbDebugger . CreateWatches : TWatchesSupplier:
    Result := TFPLldbWatches . Create ( Self )

function TFpLldbDebugger . CreateLocals : TLocalsSupplier:
    Result := TFPLldbLocals . Create ( Self )

function TFpLldbDebugger . CreateDisassembler : TDBGDisassembler:
    Result := TFpLldbDBGDisassembler . Create ( Self )

class function TFpLldbDebugger . Caption : String:
    Result := 'LLDB debugger (with fpdebug)'

class function TFpLldbDebugger . ExeBaseName : String:
    Result := 'lldb'

class function TFpLldbDebugger . RequiredCompilerOpts ( ATargetCPU , ATargetOS : String ) : TDebugCompilerRequirements:
    {$ifdef CD_Cocoa}
    Result := [ dcrDwarfOnly ]
    {$ELSE}
    {$IFDEF DARWIN}
    Result := [ dcrDwarfOnly ]
    {$ELSE}
    Result := [ dcrNoExternalDbgInfo , dcrDwarfOnly ]
    {$ENDIF}
    {$ENDIF}
    Result := Result + [ dcrPreferDwarf3 ]

constructor TFpLldbDebugger . Create ( const AExternalDebugger : String ):
    FWatchEvalList := TList . Create
    inherited Create ( AExternalDebugger )
    DebugInstructionQueue . OnBeginLinesReceived := @ DoBeginReceivingLines
    DebugInstructionQueue . OnEndLinesReceived := @ DoEndReceivingLines

destructor TFpLldbDebugger . Destroy:
    UnLoadDwarf
    inherited Destroy
    FWatchEvalList . Free

procedure Register:
    //RegisterDebugger(TFpLldbDebugger);

initialization
{$IFOPT T-}
RegisterDebugger ( TFpLldbDebugger )
{$ENDIF}

DBG_VERBOSE := DebugLogger . FindOrRegisterLogGroup ( 'DBG_VERBOSE' {$IFDEF DBG_VERBOSE} , True {$ENDIF} )
DBG_ERRORS := DebugLogger . FindOrRegisterLogGroup ( 'DBG_ERRORS' {$IFDEF DBG_ERRORS} , True {$ENDIF} )
end.
