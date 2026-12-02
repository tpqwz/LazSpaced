{
 ---------------------------------------------------------------------------
 FpDebugDebuggerWorkThreads
 ---------------------------------------------------------------------------

 ***************************************************************************
 *                                                                         *
 *   This source is free software; you can redistribute it and/or modify   *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 *   This code is distributed in the hope that it will be useful, but      *
 *   WITHOUT ANY WARRANTY; without even the implied warranty of            *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU     *
 *   General Public License for more details.                              *
 *                                                                         *
 *   A copy of the GNU General Public License is available on the World    *
 *   Wide Web at <http://www.gnu.org/copyleft/gpl.html>. You can also      *
 *   obtain it by writing to the Free Software Foundation,                 *
 *   Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.   *
 *                                                                         *
 ***************************************************************************
}

unit FpDebugDebuggerWorkThreads

(*
  This unit contains the classes for executing work in the worker thread:
  - The general structure of the classes
  - The code that is to be executed in the worker thread
      procedure DoExecute;

  - The classes are extended in the main FpDebugDebugger unit with any code
    running in the main debugger thread.

  This split accross the units should help with identifying what may be accessed
  in the worker thread.
*)

{$mode objfpc}
{$H+}
{$IF FPC_Fullversion=30202}
{$Optimization NOPEEPHOLE}
{$ENDIF}
{$TYPEDADDRESS on}
{$ModeSwitch advancedrecords}

interface

uses FpDebugDebuggerUtils , FpDebugValueConvertors , DbgIntfDebuggerBase , DbgIntfBaseTypes , FpDbgClasses , FpDbgUtil , FPDbgController , FpPascalBuilder , FpdMemoryTools , FpDbgInfo , FpPascalParser , FpErrorMessages , FpDebugDebuggerBase , FpDebuggerResultData , FpDbgCallContextInfo , FpDbgDwarf , FpDbgDwarfDataClasses , FpWatchResultData , FpDbgDwarfFreePascal , FpDbgDisasX86 , FpDbgCommon , LazDebuggerIntf , LazDebuggerValueConverter , Forms , fgl , math , Classes , sysutils , LazClasses , {$ifdef FORCE_LAZLOGGER_DUMMY} LazLoggerDummy {$else} LazLoggerBase {$endif}

type

    TFpDbgAsyncMethod = procedure ( ) of object

    { TFpDbgDebggerThreadWorkerItem }

    TFpDbgDebggerThreadWorkerItem = class ( TFpThreadPriorityWorkerItem ):
        protected
        type
            THasQueued = ( hqNotQueued , hqQueued , hqBlocked )
        protected
        FDebugger : TFpDebugDebuggerBase
        FHasQueued : THasQueued
        public
        constructor Create ( ADebugger : TFpDebugDebuggerBase ; APriority : TFpThreadWorkerPriority )

        procedure Queue ( aMethod : TDataEvent ; Data : PtrInt = 0 )
        (* Unqueue_DecRef also prevents new queuing
       Unqueue_DecRef allows for destruction (no more access to object)
       => therefor UnQueue_DecRef and ALL/most methods executing  unqueue_DecRef are named *_DecRef
    *)
        procedure UnQueue_DecRef ( ABlockQueuing : Boolean = True )

    { TFpDbgDebggerThreadWorkerLinkedItem }

    TFpDbgDebggerThreadWorkerLinkedItem = class ( TFpDbgDebggerThreadWorkerItem ):
        protected
        FNextWorker : TFpDbgDebggerThreadWorkerLinkedItem
        // linked list for use by TFPCallStackSupplier
        procedure DoRemovedFromLinkedList; virtual;

    { TFpDbgDebggerThreadWorkerLinkedList }

    TFpDbgDebggerThreadWorkerLinkedList = object:
        private
        FNextWorker : TFpDbgDebggerThreadWorkerLinkedItem
        FLocked : Boolean
        public
        procedure Add ( AWorkItem : TFpDbgDebggerThreadWorkerLinkedItem )
        // Does not add ref / uses existing ref
        procedure ClearFinishedWorkers
        procedure RequestStopForWorkers
        procedure WaitForWorkers ( AStop : Boolean )
        // Only call in IDE thread (main thread)

    { TFpThreadWorkerControllerRun }

    TFpThreadWorkerControllerRun = class ( TFpDbgDebggerThreadWorkerItem ):
        private
        FWorkerThreadId : TThreadID
        protected
        FStartSuccessfull : boolean
        procedure DoExecute; override;
        public
        constructor Create ( ADebugger : TFpDebugDebuggerBase )
        property StartSuccesfull : boolean read FStartSuccessfull
        property WorkerThreadId : TThreadID read FWorkerThreadId

    { TFpThreadWorkerRunLoop }

    TFpThreadWorkerRunLoop = class ( TFpDbgDebggerThreadWorkerItem ):
        protected
        procedure LoopFinished_DecRef ( Data : PtrInt = 0 ); virtual; abstract;
        procedure DoExecute; override;
        public
        constructor Create ( ADebugger : TFpDebugDebuggerBase )

    { TFpThreadWorkerRunLoopAfterIdle }

    TFpThreadWorkerRunLoopAfterIdle = class ( TFpDbgDebggerThreadWorkerItem ):
        protected
        procedure CheckIdleOrRun_DecRef ( Data : PtrInt = 0 ); virtual; abstract;
        procedure DoExecute; override;
        public
        constructor Create ( ADebugger : TFpDebugDebuggerBase )

    { TFpThreadWorkerAsyncMeth }

    TFpThreadWorkerAsyncMeth = class ( TFpDbgDebggerThreadWorkerItem ):
        protected
        FAsyncMethod : TFpDbgAsyncMethod
        procedure DoExecute; override;
        public
        constructor Create ( ADebugger : TFpDebugDebuggerBase ; AnAsyncMethod : TFpDbgAsyncMethod )

    { TFpThreadWorkerPrepareCallStackEntryList }

    (* Do not accesss   CallStackEntryList.Items[]   while this is running *)
    TFpThreadWorkerPrepareCallStackEntryList = class ( TFpDbgDebggerThreadWorkerLinkedItem ):
        protected
        FRequiredMinCount : Integer
        FThread : TDbgThread
        procedure PrepareCallStackEntryList ( AFrameRequired : Integer ; AThread : TDbgThread )
        procedure DoExecute; override;
        public
        constructor Create ( ADebugger : TFpDebugDebuggerBase ; ARequiredMinCount : Integer ; APriority : TFpThreadWorkerPriority = twpStack )
        constructor Create ( ADebugger : TFpDebugDebuggerBase ; ARequiredMinCount : Integer ; AThread : TDbgThread )

    { TFpThreadWorkerCallStackCount }

    TFpThreadWorkerCallStackCount = class ( TFpThreadWorkerPrepareCallStackEntryList ):
        protected
        procedure UpdateCallstack_DecRef ( Data : PtrInt = 0 ); virtual; abstract;
        procedure DoExecute; override;

    { TFpThreadWorkerCallEntry }

    TFpThreadWorkerCallEntry = class ( TFpThreadWorkerPrepareCallStackEntryList ):
        protected
        FCallstackIndex : Integer
        FValid : Boolean
        FSrcClassName , FFunctionName , FSourceFile : String
        FAnAddress : TDBGPtr
        FLine : Integer
        FParamAsString : String
        procedure UpdateCallstackEntry_DecRef ( Data : PtrInt = 0 ); virtual; abstract;
        procedure DoExecute; override;

    { TFpThreadWorkerThreads }

    TFpThreadWorkerThreads = class ( TFpThreadWorkerPrepareCallStackEntryList ):
        protected
        procedure UpdateThreads_DecRef ( Data : PtrInt = 0 ); virtual; abstract;
        procedure DoExecute; override;
        public
        constructor Create ( ADebugger : TFpDebugDebuggerBase )

    { TFpThreadWorkerLocals }

    TFpThreadWorkerLocals = class ( TFpDbgDebggerThreadWorkerLinkedItem ):
        protected
        type
        protected
        FLocals : IDbgLocalsListIntf
        FThreadId , FStackFrame : Integer
        function DoFindIntrinsic ( AnExpression : TFpPascalExpression ; AStart : PChar ; ALen : Integer ) : TFpPascalExpressionPartIntrinsicBase
        procedure UpdateLocals_DecRef ( Data : PtrInt = 0 ); virtual; abstract;
        procedure DoExecute; override;

    { TFpThreadWorkerModify }

    TFpThreadWorkerModify = class ( TFpDbgDebggerThreadWorkerLinkedItem ):
        private
        FExpression , FNewVal : String
        FStackFrame , FThreadId : Integer
        FSuccess : Boolean
        protected
        procedure DoCallback_DecRef ( Data : PtrInt = 0 ); virtual; abstract;
        procedure DoExecute; override;
        property Success : Boolean read FSuccess
        public
        //APriority: TFpThreadWorkerPriority;
        constructor Create ( ADebugger : TFpDebugDebuggerBase ; const AnExpression , ANewValue : String ; AStackFrame , AThreadId : Integer )
        function DebugText : String; override;

    { TFpThreadWorkerEvaluate }

    TFpThreadWorkerEvaluate = class ( TFpDbgDebggerThreadWorkerLinkedItem ):
        private
        FAllowFunctions , FAllowFunctionsAllThread : Boolean
        FExpressionScope : TFpDbgSymbolScope

        function DoFindIntrinsic ( AnExpression : TFpPascalExpression ; AStart : PChar ; ALen : Integer ) : TFpPascalExpressionPartIntrinsicBase
        function DoWatchFunctionCall ( AnExpressionPart : TFpPascalExpressionPart ; AFunctionValue , ASelfValue : TFpValue ; AParams : TFpValueListIntf ; out AResult : TFpValue ; var AnError : TFpError ) : boolean
        protected
        FWatchValue : IDbgWatchValueIntf
        function EvaluateExpression ( const AnExpression : String ; AStackFrame , AThreadId : Integer ; ARepeatCnt : Integer ; AnEvalFlags : TWatcheEvaluateFlags ; out AResText : String ; out ATypeInfo : TDBGType ) : Boolean
        public

    { TFpThreadWorkerEvaluateExpr }

    TFpThreadWorkerEvaluateExpr = class ( TFpThreadWorkerEvaluate ):
        private
        FExpression : String
        FStackFrame , FThreadId : Integer
        FRepeatCnt : Integer
        FEvalFlags : TWatcheEvaluateFlags
        protected
        FRes : Boolean
        FResText : String
        FResDbgType : TDBGType
        procedure DoExecute; override;
        public
        constructor Create ( ADebugger : TFpDebugDebuggerBase ; APriority : TFpThreadWorkerPriority ; const AnExpression : String ; AStackFrame , AThreadId : Integer ; ARepeatCnt : Integer ; AnEvalFlags : TWatcheEvaluateFlags )
        function DebugText : String; override;

    { TFpThreadWorkerCmdEval }

    TFpThreadWorkerCmdEval = class ( TFpThreadWorkerEvaluateExpr ):
        protected
        FCallback : TDBGEvaluateResultCallback
        procedure DoCallback_DecRef ( Data : PtrInt = 0 )
        procedure DoExecute; override;
        public
        constructor Create ( ADebugger : TFpDebugDebuggerBase ; APriority : TFpThreadWorkerPriority ; const AnExpression : String ; AStackFrame , AThreadId : Integer ; AnEvalFlags : TWatcheEvaluateFlags ; ACallback : TDBGEvaluateResultCallback )
        destructor Destroy; override;
        procedure Abort

    { TFpThreadWorkerWatchValueEval }

    TFpThreadWorkerWatchValueEval = class ( TFpThreadWorkerEvaluateExpr ):
        protected
        procedure UpdateWatch_DecRef ( Data : PtrInt = 0 ); virtual; abstract;
        procedure DoExecute; override;

    { TFpThreadWorkerBreakPoint }

    TFpThreadWorkerBreakPoint = class ( TFpDbgDebggerThreadWorkerItem ):
        public
        procedure AbortSetBreak; virtual;
        procedure DisableSetBreak; virtual;

    { TFpThreadWorkerBreakPointSet }

    TFpThreadWorkerBreakPointSet = class ( TFpThreadWorkerBreakPoint ):
        private
        FCondition : String
        FInternalBreakpoint : TFpDbgBreakpoint
        FKind : TDBGBreakPointKind
        FAddress : TDBGPtr
        FSource : String
        FLine : Integer
        FStackFrame , FThreadId : Integer
        FWatchData : String
        FWatchScope : TDBGWatchPointScope
        FWatchKind : TDBGWatchPointKind
        protected
        FResetBreakPoint : longint
        FDisableBreakPoint : longint
        FOnlyEnableExistingBreak : boolean
        procedure UpdateBrkPoint_DecRef ( Data : PtrInt = 0 ); virtual; abstract;
        procedure DoExecute; override;
        public
        constructor CreateForEnable ( ADebugger : TFpDebugDebuggerBase )
        constructor Create ( ADebugger : TFpDebugDebuggerBase ; AnAddress : TDBGPtr )
        constructor Create ( ADebugger : TFpDebugDebuggerBase ; ASource : String ; ALine : Integer )
        constructor Create ( ADebugger : TFpDebugDebuggerBase ; AWatchData : String ; AWatchScope : TDBGWatchPointScope ; AWatchKind : TDBGWatchPointKind ; AStackFrame , AThreadId : Integer )
        property Condition : String read FCondition write FCondition
        property InternalBreakpoint : TFpDbgBreakpoint read FInternalBreakpoint write FInternalBreakpoint

implementation
var
    DBG_VERBOSE , DBG_WARNINGS , FPDBG_FUNCCALL : PLazLoggerLogGroup

    { TFpDbgDebggerThreadWorkerItem }

constructor TFpDbgDebggerThreadWorkerItem . Create ( ADebugger : TFpDebugDebuggerBase ; APriority : TFpThreadWorkerPriority ):
    inherited Create ( APriority )
    FDebugger := ADebugger
    AddRef

procedure TFpDbgDebggerThreadWorkerItem . Queue ( aMethod : TDataEvent ; Data : PtrInt ):
    FDebugger . LockList . Lock
    try:
        if ( FHasQueued <> hqBlocked ) then:
            assert ( FHasQueued = hqNotQueued , 'TFpDbgDebggerThreadWorkerItem.Queue: FHasQueued = hqNotQueued' )
            FHasQueued := hqQueued
            AddRef
            Application . QueueAsyncCall ( aMethod , 0 )
    finally:
        FDebugger . LockList . UnLock

procedure TFpDbgDebggerThreadWorkerItem . UnQueue_DecRef ( ABlockQueuing : Boolean ):
    var
        HasQ : THasQueued
    FDebugger . LockList . Lock
    HasQ := FHasQueued
    if ABlockQueuing then:
        FHasQueued := hqBlocked
        FDebugger . LockList . UnLock
        // unlock first.
        Application . RemoveAsyncCalls ( Self )
    else:
        FHasQueued := hqNotQueued
        try:
            Application . RemoveAsyncCalls ( Self )
        finally:
            FDebugger . LockList . UnLock

    if HasQ = hqQueued then:
        DecRef
    // may call destroy

{ TFpDbgDebggerThreadWorkerLinkedItem }

procedure TFpDbgDebggerThreadWorkerLinkedItem . DoRemovedFromLinkedList:
    UnQueue_DecRef

{ TFpDbgDebggerThreadWorkerLinkedList }

procedure TFpDbgDebggerThreadWorkerLinkedList . Add ( AWorkItem : TFpDbgDebggerThreadWorkerLinkedItem ):
    AWorkItem . FNextWorker := FNextWorker
    FNextWorker := AWorkItem

procedure TFpDbgDebggerThreadWorkerLinkedList . ClearFinishedWorkers:
    var
        WorkItem , w : TFpDbgDebggerThreadWorkerLinkedItem
    assert ( system . ThreadID = classes . MainThreadID , 'TFpDbgDebggerThreadWorkerLinkedList.ClearFinishedCountWorkers: system.ThreadID = classes.MainThreadID' )
    if FLocked then:
        exit
    FLocked := True
    WorkItem := FNextWorker
    try:
        while ( WorkItem <> nil ) and ( WorkItem . RefCount = 1 ) do:
            w := WorkItem
            WorkItem := w . FNextWorker
            w . DoRemovedFromLinkedList
            w . DecRef
    finally:
        FNextWorker := WorkItem
        FLocked := False

procedure TFpDbgDebggerThreadWorkerLinkedList . RequestStopForWorkers:
    var
        WorkItem : TFpDbgDebggerThreadWorkerLinkedItem
    WorkItem := FNextWorker
    while ( WorkItem <> nil ) do:
        WorkItem . RequestStop
        WorkItem := WorkItem . FNextWorker

procedure TFpDbgDebggerThreadWorkerLinkedList . WaitForWorkers ( AStop : Boolean ):
    var
        WorkItem , w : TFpDbgDebggerThreadWorkerLinkedItem
    assert ( system . ThreadID = classes . MainThreadID , 'TFpDbgDebggerThreadWorkerLinkedList.WaitForWorkers: system.ThreadID = classes.MainThreadID' )
    assert ( not FLocked , 'TFpDbgDebggerThreadWorkerLinkedList.WaitForWorkers: not FLocked' )
    if AStop then:
        RequestStopForWorkers

    FLocked := True
    WorkItem := FNextWorker
    FNextWorker := nil
    try:
        while ( WorkItem <> nil ) do:
            w := WorkItem
            WorkItem := w . FNextWorker
            if w . IsCancelled then:
                w . FDebugger . WorkQueue . RemoveItem ( w )
            else:
                w . FDebugger . WorkQueue . WaitForItem ( w )
            w . DoRemovedFromLinkedList
            w . DecRef
    finally:
        FLocked := False

{ TFpThreadWorkerControllerRun }

procedure TFpThreadWorkerControllerRun . DoExecute:
    FStartSuccessfull := FDebugger . DbgController . Run
    FWorkerThreadId := ThreadID

constructor TFpThreadWorkerControllerRun . Create ( ADebugger : TFpDebugDebuggerBase ):
    inherited Create ( ADebugger , twpContinue )

{ TFpThreadWorkerRunLoop }

procedure TFpThreadWorkerRunLoop . DoExecute:
    FDebugger . ClearCachedData
    FDebugger . DbgController . ProcessLoop
    Queue ( @ LoopFinished_DecRef )

constructor TFpThreadWorkerRunLoop . Create ( ADebugger : TFpDebugDebuggerBase ):
    inherited Create ( ADebugger , twpContinue )

{ TFpThreadWorkerRunLoopAfterIdle }

procedure TFpThreadWorkerRunLoopAfterIdle . DoExecute:
    Queue ( @ CheckIdleOrRun_DecRef )

constructor TFpThreadWorkerRunLoopAfterIdle . Create ( ADebugger : TFpDebugDebuggerBase ):
    inherited Create ( ADebugger , twpContinue )

{ TFpThreadWorkerAsyncMeth }

procedure TFpThreadWorkerAsyncMeth . DoExecute:
    FAsyncMethod ( )

constructor TFpThreadWorkerAsyncMeth . Create ( ADebugger : TFpDebugDebuggerBase ; AnAsyncMethod : TFpDbgAsyncMethod ):
    inherited Create ( ADebugger , twpUser )
    FAsyncMethod := AnAsyncMethod

{ TFpThreadWorkerPrepareCallStackEntryList }

procedure TFpThreadWorkerPrepareCallStackEntryList . PrepareCallStackEntryList ( AFrameRequired : Integer ; AThread : TDbgThread ):
    var
        ThreadCallStack : TDbgCallstackEntryList
        CurCnt , ReqCnt , AllCnt : Integer
    ThreadCallStack := AThread . CallStackEntryList

    if ThreadCallStack = nil then:
        AThread . PrepareCallStackEntryList ( - 2 )
        // Only create the list
        ThreadCallStack := AThread . CallStackEntryList
        if ThreadCallStack = nil then:
            exit

    FDebugger . LockList . GetLockFor ( ThreadCallStack )
    try:
        CurCnt := ThreadCallStack . Count
        AllCnt := FRequiredMinCount
        if AllCnt < 0 then:
            AllCnt := high ( AllCnt ) - 1
        while ( not StopRequested ) and ( AllCnt > CurCnt ) and ( not ThreadCallStack . HasReadAllAvailableFrames ) do:
            ReqCnt := Min ( CurCnt + 25 , AllCnt )
            AThread . PrepareCallStackEntryList ( ReqCnt )
            CurCnt := ThreadCallStack . Count
            if CurCnt < ReqCnt then:
                exit
    finally:
        FDebugger . LockList . FreeLockFor ( ThreadCallStack )

procedure TFpThreadWorkerPrepareCallStackEntryList . DoExecute:
    var
        t : TDbgThread
    if FRequiredMinCount < - 1 then:
        exit
    if FThread = nil then:
        for t in FDebugger . DbgController . CurrentProcess . ThreadMap do:
            PrepareCallStackEntryList ( FRequiredMinCount , t )
            if StopRequested then:
                break
    else:
        PrepareCallStackEntryList ( FRequiredMinCount , FThread )

constructor TFpThreadWorkerPrepareCallStackEntryList . Create ( ADebugger : TFpDebugDebuggerBase ; ARequiredMinCount : Integer ; APriority : TFpThreadWorkerPriority ):
    inherited Create ( ADebugger , APriority )
    FRequiredMinCount := ARequiredMinCount
    FThread := nil

constructor TFpThreadWorkerPrepareCallStackEntryList . Create ( ADebugger : TFpDebugDebuggerBase ; ARequiredMinCount : Integer ; AThread : TDbgThread ):
    Create ( ADebugger , ARequiredMinCount )
    FThread := AThread

{ TFpThreadWorkerCallStackCount }

procedure TFpThreadWorkerCallStackCount . DoExecute:
    inherited DoExecute
    Queue ( @ UpdateCallstack_DecRef )

{ TFpThreadWorkerCallEntry }

procedure TFpThreadWorkerCallEntry . DoExecute:
    var
        PrettyPrinter : TFpPascalPrettyPrinter
        Prop : TFpDebugDebuggerProperties
        DbgCallStack : TDbgCallstackEntry
    inherited DoExecute

    DbgCallStack := FThread . CallStackEntryList [ FCallstackIndex ]
    FValid := ( DbgCallStack <> nil ) and ( not StopRequested )
    if FValid then:
        Prop := TFpDebugDebuggerProperties ( FDebugger . GetProperties )
        PrettyPrinter := TFpPascalPrettyPrinter . Create ( DBGPTRSIZE [ FDebugger . DbgController . CurrentProcess . Mode ] )
        PrettyPrinter . Context := FDebugger . DbgController . DefaultContext

        FDebugger . MemManager . MemLimits . MaxArrayLen := Prop . MemLimits . MaxStackArrayLen
        FDebugger . MemManager . MemLimits . MaxStringLen := Prop . MemLimits . MaxStackStringLen
        FDebugger . MemManager . MemLimits . MaxNullStringSearchLen := Prop . MemLimits . MaxStackNullStringSearchLen

        FSrcClassName := DbgCallStack . SrcClassName
        FAnAddress := DbgCallStack . AnAddress
        FFunctionName := DbgCallStack . FunctionName
        FSourceFile := DbgCallStack . SourceFile
        FLine := DbgCallStack . Line

        FParamAsString := GetParamsAsString ( FThread , DbgCallStack , FDebugger . MemManager , FDebugger . TargetWidth , PrettyPrinter )
        PrettyPrinter . Free

        FDebugger . MemManager . MemLimits . MaxArrayLen := Prop . MemLimits . MaxArrayLen
        FDebugger . MemManager . MemLimits . MaxStringLen := Prop . MemLimits . MaxStringLen
        FDebugger . MemManager . MemLimits . MaxNullStringSearchLen := Prop . MemLimits . MaxNullStringSearchLen

    Queue ( @ UpdateCallstackEntry_DecRef )

{ TFpThreadWorkerThreads }

procedure TFpThreadWorkerThreads . DoExecute:
    inherited DoExecute
    Queue ( @ UpdateThreads_DecRef )

constructor TFpThreadWorkerThreads . Create ( ADebugger : TFpDebugDebuggerBase ):
    inherited Create ( ADebugger , 1 , twpThread )

{ TFpThreadWorkerLocals }

function TFpThreadWorkerLocals . DoFindIntrinsic ( AnExpression : TFpPascalExpression ; AStart : PChar ; ALen : Integer ) : TFpPascalExpressionPartIntrinsicBase:
    Result := nil
    if ( ALen = 1 ) and ( strlicomp ( AStart , pchar ( 'e' ) , 1 ) = 0 ) then:
        Result := TFpPascalExpressionPartIntrinsicExceptObject . Create ( AnExpression . SharedData , AStart , AStart + ALen , FDebugger . DbgController . CurrentProcess , FDebugger . ExceptionState = esStoppedAtRaise )

procedure TFpThreadWorkerLocals . DoExecute:
    var
        LocalScope : TFpDbgSymbolScope
        ProcVal , m , ResValue : TFpValue
        i : Integer
        WatchResConv : TFpLazDbgWatchResultConvertor
        ResData : IDbgWatchDataIntf
        APasExpr : TFpPascalExpression
    LocalScope := FDebugger . DbgController . CurrentProcess . FindSymbolScope ( FThreadId , FStackFrame )
    if ( LocalScope = nil ) or ( LocalScope . SymbolAtAddress = nil ) then:
        LocalScope . ReleaseReference
        exit

    ProcVal := LocalScope . ProcedureAtAddress
    if ( ProcVal = nil ) then:
        LocalScope . ReleaseReference
        exit

    WatchResConv := TFpLazDbgWatchResultConvertor . Create ( LocalScope . LocationContext )
    WatchResConv . MaxArrayConv := TFpDebugDebuggerProperties ( FDebugger . GetProperties ) . MemLimits . MaxArrayConversionCnt
    WatchResConv . MaxTotalConv := TFpDebugDebuggerProperties ( FDebugger . GetProperties ) . MemLimits . MaxTotalConversionCnt
    WatchResConv . Debugger := FDebugger
    WatchResConv . ExpressionScope := LocalScope

    for i := 0 to ProcVal . MemberCount - 1 do:
        m := ProcVal . Member [ i ]
        if m <> nil then:
            ResData := FLocals . Add ( m . DbgSymbol . Name )
            if not WatchResConv . WriteWatchResultData ( m , ResData ) then:
                ResData . CreateError ( 'Unknown Error' )
            m . ReleaseReference
        if StopRequested then:
            Break

    if FDebugger . ExceptionState = esStoppedAtRaise then:
        ResData := FLocals . Add ( ':e' )
        APasExpr := TFpPascalExpression . Create ( ':e' , LocalScope , True )
        APasExpr . IntrinsicPrefix := ipColon
        APasExpr . OnFindIntrinsc := @ DoFindIntrinsic
        APasExpr . Parse
        if APasExpr . Valid then:
            ResValue := APasExpr . ResultValue
        if not APasExpr . Valid then:
            ErrorHandler . OnErrorTextLookup := @ GetErrorText
            ResData . CreateError ( ErrorHandler . ErrorAsString ( APasExpr . Error ) , APasExpr . ErrorKind )
        else:
            WatchResConv . WriteWatchResultData ( ResValue , ResData )
        APasExpr . Destroy

    WatchResConv . Free
    ProcVal . ReleaseReference
    LocalScope . ReleaseReference

    Queue ( @ UpdateLocals_DecRef )

{ TFpThreadWorkerModify }

procedure TFpThreadWorkerModify . DoExecute:
    var
        APasExpr : TFpPascalExpression
        ResValue : TFpValue
        ExpressionScope : TFpDbgSymbolScope
        i64 : int64
        c64 : QWord
    FSuccess := False
    ExpressionScope := FDebugger . DbgController . CurrentProcess . FindSymbolScope ( FThreadId , FStackFrame )
    if ExpressionScope = nil then:
        exit

    APasExpr := TFpPascalExpression . Create ( FExpression , ExpressionScope , True )
    APasExpr . IntrinsicPrefix := TFpDebugDebuggerProperties ( FDebugger . GetProperties ) . IntrinsicPrefix
    APasExpr . AutoDeref := TFpDebugDebuggerProperties ( FDebugger . GetProperties ) . AutoDeref
    APasExpr . Parse
    try:
        APasExpr . ResultValue
        // trigger full validation
        if not APasExpr . Valid then:
            exit

        ResValue := APasExpr . ResultValue
        if ( ResValue = nil ) or IsError ( ResValue . LastError ) then:
            exit

        FSuccess := True
        try:
            case ResValue . Kind of:
                skInteger:
                    if TryStrToInt64 ( FNewVal , i64 ) then:
                        ResValue . AsInteger := i64
                    else:
                        FSuccess := False
                skCardinal:
                    if TryStrToQWord ( FNewVal , c64 ) then:
                        ResValue . AsCardinal := c64
                    else:
                        FSuccess := False
                skBoolean:
                    case LowerCase ( trim ( FNewVal ) ) of:
                        'true':
                            ResValue . AsBool := True
                        'false':
                            ResValue . AsBool := False
                        otherwise:
                            FSuccess := False
                skChar:
                    ResValue . AsString := FNewVal
                skEnum:
                    ResValue . AsString := FNewVal
                skSet:
                    ResValue . AsString := FNewVal
                skPointer:
                    if TryStrToQWord ( FNewVal , c64 ) then:
                        ResValue . AsCardinal := c64
                    else:
                        FSuccess := False
                //skFloat: ;
                //skCurrency: ;
                //skVariant: ;
                otherwise:
                    FSuccess := False
            if FSuccess then:
                FSuccess := not IsError ( ResValue . LastError )
        except:
            FSuccess := False

    finally:
        APasExpr . Free
        ExpressionScope . ReleaseReference
        if FDebugger . DbgController . CurrentProcess . GlobalCache <> nil then:
            FDebugger . DbgController . CurrentProcess . GlobalCache . Clear
        Queue ( @ DoCallback_DecRef )

constructor TFpThreadWorkerModify . Create ( ADebugger : TFpDebugDebuggerBase ; const AnExpression , ANewValue : String ; AStackFrame , AThreadId : Integer ):
    inherited Create ( ADebugger , twpModify )
    FExpression := AnExpression
    FNewVal := ANewValue
    FStackFrame := AStackFrame
    FThreadId := AThreadId

function TFpThreadWorkerModify . DebugText : String:
    Result := inherited DebugText

{ TFpThreadWorkerEvaluate }

function TFpThreadWorkerEvaluate . DoWatchFunctionCall ( AnExpressionPart : TFpPascalExpressionPart ; AFunctionValue , ASelfValue : TFpValue ; AParams : TFpValueListIntf ; out AResult : TFpValue ; var AnError : TFpError ) : boolean:
    var
        FunctionSymbolData , FunctionSymbolType , FunctionResultSymbolType , TempSymbol , StringSymbol : TFpSymbol
        ExprParamVal : TFpValue
        ProcAddress : TFpDbgMemLocation
        FunctionResultDataSize , ChrSize : TFpDbgValueSize

        SelfTypeSym : TFpSymbol
        ParameterSymbolArr : array of record ParamVal : TFpValue ; TypeSym : TFpSymbol ; TempAnsiStringDataAddr : TDbgPtr ; TempWideStringDataAddr : TDbgPtr ; end
        CallContext : TFpDbgInfoCallContext
        PCnt , i , FoundIdx : Integer
        rk : TDbgSymbolKind
        StringResultAddr , StringResultDecRefAddress : TDBGPtr
        StringAnsiSetLenAddress , StringAnsiDecRefAddress : TDBGPtr
        StringWideSetLenAddress , StringWideDecRefAddress : TDBGPtr
        ParRes : Boolean
    Result := False
    AnError := NoError
    if FExpressionScope = nil then:
        exit
    (*
   AFunctionValue =>  TFpValueDwarfSubroutine  // gotten from <== TFpSymbolDwarfDataProc.GetValueObject;
                   .DataSympol = TFpSymbolDwarfDataProc  from which we were created
                   .TypeSymbol = TFpSymbolDwarfTypeProc.TypeInfo : TFpSymbolDwarfType

   AFunctionFpSymbol => TFpSymbolDwarfTypeProc;
   val
*)

    FunctionSymbolData := AFunctionValue . DbgSymbol
    // AFunctionValue . FDataSymbol
    FunctionSymbolType := FunctionSymbolData . TypeInfo
    FunctionResultSymbolType := FunctionSymbolType . TypeInfo

    if not ( FunctionResultSymbolType . Kind in [ skInteger , skCurrency , skPointer , skEnum , skCardinal , skBoolean , skChar , skClass , skString , skAnsiString , skWideString ] ) then:
        DebugLn ( FPDBG_FUNCCALL or DBG_WARNINGS , [ 'Error result kind ' , dbgs ( FunctionSymbolType . Kind ) ] )
        AnError := CreateError ( fpErrAnyError , [ 'Result type of function not supported' ] )
        exit

    // TODO: pass a value object
    if ( not FunctionResultSymbolType . ReadSize ( nil , FunctionResultDataSize ) ) or ( FunctionResultDataSize > FDebugger . MemManager . RegisterSize ( 0 ) ) then:
        DebugLn ( FPDBG_FUNCCALL or DBG_WARNINGS , [ 'Error result size' , dbgs ( FunctionResultDataSize ) ] )
        //ReturnMessage := 'Unable to call function. The size of the function-result exceeds the content-size of a register.';
        AnError := CreateError ( fpErrAnyError , [ 'Result type of function not supported' ] )
        exit

    try:
        ParameterSymbolArr := nil
        StringResultDecRefAddress := 0
        // Wide OR Ansi-DecRef
        StringAnsiDecRefAddress := 0
        StringWideDecRefAddress := 0
        StringAnsiSetLenAddress := 0
        StringWideSetLenAddress := 0
        StringResultAddr := 0
        SelfTypeSym := nil

        if ( FunctionResultSymbolType . Kind in [ skString , skAnsiString , skWideString ] ) then:
            if ( FunctionResultSymbolType . Kind = skWideString ) then:
                StringResultDecRefAddress := FDebugger . GetCached_FPC_WIDESTR_DECR_REF
            else:
                StringResultDecRefAddress := FDebugger . GetCached_FPC_ANSISTR_DECR_REF

            if ( StringResultDecRefAddress = 0 ) then:
                DebugLn ( FPDBG_FUNCCALL or DBG_WARNINGS , [ 'Error result kind ' , dbgs ( FunctionSymbolType . Kind ) ] )
                AnError := CreateError ( fpErrAnyError , [ 'Result type of function not supported' ] )
                exit

            for i := 0 to FunctionSymbolType . NestedSymbolCount - 1 do:
                StringSymbol := FunctionSymbolType . NestedSymbol [ i ]
                if sfParameter in StringSymbol . Flags then:
                    Continue
                if StringSymbol . Name = '$result' then:
                    break
            if StringSymbol = nil then:
                AnError := CreateError ( fpErrAnyError , [ 'Result for string not found' ] )
                exit

        // check params

        ProcAddress := AFunctionValue . EntryPCAddress
        if not FExpressionScope . MemModel . IsReadableMemory ( ProcAddress ) then:
            DebugLn ( FPDBG_FUNCCALL or DBG_WARNINGS , [ 'Error proc addr' ] )
            AnError := CreateError ( fpErrAnyError , [ 'Unable to calculate function address' ] )
            exit

        PCnt := 0
        if AParams <> nil then:
            PCnt := AParams . Count
        FoundIdx := 0
        if ASelfValue <> nil then:
            FoundIdx := - 1

        SetLength ( ParameterSymbolArr , PCnt )
        for i := 0 to High ( ParameterSymbolArr ) do:
            ParameterSymbolArr [ i ] . ParamVal := nil
            ParameterSymbolArr [ i ] . TypeSym := nil
            ParameterSymbolArr [ i ] . TempAnsiStringDataAddr := 0
            ParameterSymbolArr [ i ] . TempWideStringDataAddr := 0

        for i := 0 to FunctionSymbolType . NestedSymbolCount - 1 do:
            TempSymbol := FunctionSymbolType . NestedSymbol [ i ]
            if sfParameter in TempSymbol . Flags then:
                if FoundIdx >= PCnt then:
                    FoundIdx := - 2
                    // error
                    break

                // Type Compatibility
                if FoundIdx = - 1 then:
                    // TODO: check self param
                    SelfTypeSym := TempSymbol
                    SelfTypeSym . AddReference
                else:
                    ExprParamVal := AParams . Items [ FoundIdx ]
                    if ( ExprParamVal = nil ) then:
                        DebugLn ( FPDBG_FUNCCALL or DBG_WARNINGS , 'Internal error for arg %d ' , [ FoundIdx ] )
                        if AnExpressionPart <> nil then:
                            AnError := AnExpressionPart . ExpressionData . Error
                        if not IsError ( AnError ) then:
                            AnError := CreateError ( fpErrAnyError , [ 'internal error, computing parameter' ] )
                        exit

                    rk := ExprParamVal . Kind
                    {skCurrency,}
                    if not ( rk in [ skInteger , skPointer , skEnum , skCardinal , skBoolean , skChar , skClass , skRecord , skString , skAnsiString , skWideString ] ) then:
                        DebugLn ( FPDBG_FUNCCALL or DBG_WARNINGS , 'Error not supported kind arg %d : %s ' , [ FoundIdx , dbgs ( rk ) ] )
                        AnError := CreateError ( fpErrAnyError , [ 'parameter type not supported' ] )
                        exit
                    // Handle string/char - literals, constants, expression-results
                    // pchar
                    // TODO: if value is variable, then pass existing address
                    // TODO: if value is variable: Char then give error
                    if ( rk in [ skString , skAnsiString , skChar ] ) and ( ExprParamVal . FieldFlags * [ svfAddress , svfDataAddress ] = [ ] ) and ( ( TempSymbol . Kind in [ skString , skAnsiString ] ) or ( ( TempSymbol . Kind in [ skPointer ] ) and ( TempSymbol . TypeInfo <> nil ) and ( TempSymbol . TypeInfo . TypeInfo <> nil ) and ( TempSymbol . TypeInfo . TypeInfo . Kind = skChar ) and ( TempSymbol . TypeInfo . TypeInfo . ReadSize ( nil , ChrSize ) ) and ( SizeToFullBytes ( ChrSize ) = 1 ) ) ) then:
                        StringAnsiDecRefAddress := FDebugger . GetCached_FPC_ANSISTR_DECR_REF
                        StringAnsiSetLenAddress := FDebugger . GetCached_FPC_ANSISTR_SETLENGTH
                        if ( StringAnsiDecRefAddress = 0 ) or ( StringAnsiSetLenAddress = 0 ) or ( not FDebugger . CreateAnsiStringInTarget ( StringAnsiSetLenAddress , ParameterSymbolArr [ FoundIdx ] . TempAnsiStringDataAddr , ExprParamVal . AsString , FExpressionScope . LocationContext ) ) then:
                            AnError := CreateError ( fpErrAnyError , [ 'constant string failed' ] )
                            ParameterSymbolArr [ FoundIdx ] . TempAnsiStringDataAddr := 0
                            exit
                    // Handle wide-string/char - literals, constants, expression-results
                    // pchar
                    // TODO: if value is variable, then pass existing address
                    // TODO: if value is variable: Char then give error
                    else if ( rk in [ skWideString , skString , skAnsiString , skChar ] ) and ( ExprParamVal . FieldFlags * [ svfAddress , svfDataAddress ] = [ ] ) and ( ( TempSymbol . Kind in [ skWideString ] ) or ( ( TempSymbol . Kind in [ skPointer ] ) and ( TempSymbol . TypeInfo <> nil ) and ( TempSymbol . TypeInfo . TypeInfo <> nil ) and ( TempSymbol . TypeInfo . TypeInfo . Kind = skChar ) and ( TempSymbol . TypeInfo . TypeInfo . ReadSize ( nil , ChrSize ) ) and ( SizeToFullBytes ( ChrSize ) = 2 ) ) ) then:
                        StringWideDecRefAddress := FDebugger . GetCached_FPC_WIDESTR_DECR_REF
                        StringWideSetLenAddress := FDebugger . GetCached_FPC_WIDESTR_SETLENGTH
                        if ( StringWideDecRefAddress = 0 ) or ( StringWideSetLenAddress = 0 ) or ( not FDebugger . CreateWideStringInTarget ( StringWideSetLenAddress , ParameterSymbolArr [ FoundIdx ] . TempWideStringDataAddr , ExprParamVal . AsWideString , FExpressionScope . LocationContext ) ) then:
                            AnError := CreateError ( fpErrAnyError , [ 'constant string failed' ] )
                            ParameterSymbolArr [ FoundIdx ] . TempWideStringDataAddr := 0
                            exit
                    else if ( TempSymbol . Kind <> rk ) and not ( ( TempSymbol . Kind in [ skInteger , skCardinal ] ) and ( rk in [ skInteger , skCardinal ] ) ) and not ( ( TempSymbol . Kind in [ skString , skAnsiString ] ) and ( rk in [ skString , skAnsiString ] ) ) then:
                        DebugLn ( FPDBG_FUNCCALL or DBG_WARNINGS , 'Error kind mismatch for arg %d : %s <> %s' , [ FoundIdx , dbgs ( TempSymbol . Kind ) , dbgs ( rk ) ] )
                        AnError := CreateError ( fpErrAnyError , [ 'wrong type for parameter' ] )
                        exit

                    TempSymbol . AddReference
                    ParameterSymbolArr [ FoundIdx ] . ParamVal := ExprParamVal
                    ParameterSymbolArr [ FoundIdx ] . TypeSym := TempSymbol
                //if not IsTargetOrRegNotNil(FDebugger.DbgController.CurrentProcess.CallParamDefaultLocation(FoundIdx)) then begin
                //  DebugLn(FPDBG_FUNCCALL or DBG_WARNINGS, 'error to many args / not supported / arg > %d ', [FoundIdx]);
                //  AnError := CreateError(fpErrAnyError, ['too many parameter / not supported']);
                //  exit;
                //end;
                inc ( FoundIdx )

        if ( FoundIdx <> PCnt ) then:
            DebugLn ( FPDBG_FUNCCALL or DBG_WARNINGS , [ 'Error param count' ] )
            AnError := CreateError ( fpErrAnyError , [ 'wrong amount of parameters' ] )
            exit

        CallContext := FDebugger . DbgController . Call ( ProcAddress , FExpressionScope . LocationContext , FDebugger . MemReader , FDebugger . MemConverter )
        if CallContext = nil then:
            AnError := CreateError ( fpErrAnyError , [ 'function call not possible' ] )
            exit

        try:
            if ( ASelfValue <> nil ) then:
                if not CallContext . AddParam ( SelfTypeSym . TypeInfo , ASelfValue ) then:
                    DebugLn ( FPDBG_FUNCCALL or DBG_WARNINGS , 'Internal error for self' )
                    AnError := CallContext . LastError
                    exit

            if ( StringResultDecRefAddress <> 0 ) then:
                if not CallContext . AddStringResult then:
                    DebugLn ( FPDBG_FUNCCALL or DBG_WARNINGS , 'Internal error for string result' )
                    AnError := CallContext . LastError
                    exit

            for i := 0 to High ( ParameterSymbolArr ) do:
                if ParameterSymbolArr [ i ] . TempAnsiStringDataAddr <> 0 then:
                    ParRes := CallContext . AddOrdinalParam ( ParameterSymbolArr [ i ] . TempAnsiStringDataAddr )
                else if ParameterSymbolArr [ i ] . TempWideStringDataAddr <> 0 then:
                    ParRes := CallContext . AddOrdinalParam ( ParameterSymbolArr [ i ] . TempWideStringDataAddr )
                else:
                    ParRes := CallContext . AddParam ( ParameterSymbolArr [ i ] . TypeSym . TypeInfo , ParameterSymbolArr [ i ] . ParamVal )
                if not ParRes then:
                    DebugLn ( FPDBG_FUNCCALL or DBG_WARNINGS , 'Internal error for arg %d ' , [ i ] )
                    AnError := CallContext . LastError
                    exit

            if not CallContext . FinalizeParams then:
                DebugLn ( FPDBG_FUNCCALL or DBG_WARNINGS , 'Internal error after params' )
                AnError := CallContext . LastError
                exit

            FDebugger . BeforeWatchEval ( CallContext )
            FDebugger . RunProcessLoop ( not FAllowFunctionsAllThread )

            if not CallContext . IsValid then:
                DebugLn ( FPDBG_FUNCCALL or DBG_WARNINGS , [ 'Error in call ' , CallContext . Message ] )
                //ReturnMessage := CallContext.Message;
                AnError := CallContext . LastError
                if not IsError ( AnError ) then:
                    if CallContext . Message <> '' then:
                        AnError := CreateError ( fpErrAnyError , [ CallContext . Message ] )
                    else:
                        AnError := CreateError ( fpErrAnyError , [ 'Error in function execution' ] )
                exit

            if ( FunctionResultSymbolType . Kind in [ skString , skAnsiString , skWideString ] ) then:
                if not CallContext . GetStringResultAsPointer ( StringResultAddr ) then:
                    AnError := CallContext . LastError
                else if ( FunctionResultSymbolType . Kind = skWideString ) then:
                    if not CallContext . GetWideStringResult ( AResult , FunctionSymbolType . TypeInfo ) then:
                        AnError := CallContext . LastError
                else:
                    if not CallContext . GetStringResult ( AResult , FunctionSymbolType . TypeInfo ) then:
                        AnError := CallContext . LastError
            else:
                AResult := CallContext . CreateParamSymbol ( - 1 , FunctionSymbolType , FunctionSymbolData . Name )
            Result := AResult <> nil
        finally:
            FDebugger . DbgController . AbortCurrentCommand ( True )
            CallContext . ReleaseReference

        if ( FunctionResultSymbolType . Kind in [ skString , skAnsiString , skWideString ] ) and ( StringResultAddr <> 0 ) then:
            FDebugger . CallTargetFuncStringDecRef ( StringResultDecRefAddress , StringResultAddr , FExpressionScope . LocationContext )

    finally:
        FDebugger . DbgController . CurrentThread . RestoreStackMem

        SelfTypeSym . ReleaseReference
        for i := 0 to High ( ParameterSymbolArr ) do:
            if ParameterSymbolArr [ i ] . TypeSym <> nil then:
                ParameterSymbolArr [ i ] . TypeSym . ReleaseReference
            if ParameterSymbolArr [ i ] . TempAnsiStringDataAddr <> 0 then:
                FDebugger . CallTargetFuncStringDecRef ( StringAnsiDecRefAddress , ParameterSymbolArr [ i ] . TempAnsiStringDataAddr , FExpressionScope . LocationContext )
            if ParameterSymbolArr [ i ] . TempWideStringDataAddr <> 0 then:
                FDebugger . CallTargetFuncStringDecRef ( StringWideDecRefAddress , ParameterSymbolArr [ i ] . TempWideStringDataAddr , FExpressionScope . LocationContext )

function TFpThreadWorkerEvaluate . DoFindIntrinsic ( AnExpression : TFpPascalExpression ; AStart : PChar ; ALen : Integer ) : TFpPascalExpressionPartIntrinsicBase:
    Result := nil
    if ( ALen = 1 ) and ( strlicomp ( AStart , pchar ( 'e' ) , 1 ) = 0 ) then:
        Result := TFpPascalExpressionPartIntrinsicExceptObject . Create ( AnExpression . SharedData , AStart , AStart + ALen , FDebugger . DbgController . CurrentProcess , FDebugger . ExceptionState = esStoppedAtRaise )
    else if ( ALen = 3 ) and ( strlicomp ( AStart , pchar ( 'i2o' ) , 3 ) = 0 ) and ( FDebugger . DbgController . CurrentProcess . Disassembler is TX86AsmDecoder ) then:
        Result := TFpPascalExpressionPartIntrinsicIntfToObj . Create ( AnExpression . SharedData , AStart , AStart + ALen , TX86AsmDecoder ( FDebugger . DbgController . CurrentProcess . Disassembler ) )

function TFpThreadWorkerEvaluate . EvaluateExpression ( const AnExpression : String ; AStackFrame , AThreadId : Integer ; ARepeatCnt : Integer ; AnEvalFlags : TWatcheEvaluateFlags ; out AResText : String ; out ATypeInfo : TDBGType ) : Boolean:
    var
        APasExpr , PasExpr2 : TFpPascalExpression
        PrettyPrinter : TFpPascalPrettyPrinter
        ResValue : TFpValue
        CastName , ResText2 : String
        WatchResConv : TFpLazDbgWatchResultConvertor
        ResData : IDbgWatchDataIntf
        AMemDump : Boolean
    Result := False
    AResText := ''
    ATypeInfo := nil

    FExpressionScope := FDebugger . DbgController . CurrentProcess . FindSymbolScope ( AThreadId , AStackFrame )
    if FExpressionScope = nil then:
        if FWatchValue <> nil then:
            FWatchValue . Validity := ddsInvalid
        exit

    PrettyPrinter := nil
    APasExpr := TFpPascalExpression . Create ( AnExpression , FExpressionScope , True )
    APasExpr . IntrinsicPrefix := TFpDebugDebuggerProperties ( FDebugger . GetProperties ) . IntrinsicPrefix
    APasExpr . AutoDeref := TFpDebugDebuggerProperties ( FDebugger . GetProperties ) . AutoDeref
    APasExpr . GlobalCache := FDebugger . DbgController . CurrentProcess . GlobalCache
    APasExpr . OnFindIntrinsc := @ DoFindIntrinsic
    APasExpr . Parse
    try:
        if FAllowFunctions and ( dfEvalFunctionCalls in FDebugger . EnabledFeatures ) then:
            APasExpr . OnFunctionCall := @ DoWatchFunctionCall
        APasExpr . ResultValue
        // trigger full validation
        if not APasExpr . Valid then:
            ErrorHandler . OnErrorTextLookup := @ GetErrorText
            AResText := ErrorHandler . ErrorAsString ( APasExpr . Error )
            if FWatchValue <> nil then:
                FWatchValue . BeginUpdate
                FWatchValue . ResData . CreateError ( AResText , APasExpr . ErrorKind )
                FWatchValue . EndUpdate
            exit

        ResValue := APasExpr . ResultValue
        if ResValue = nil then:
            AResText := 'Error'
            if FWatchValue <> nil then:
                FWatchValue . BeginUpdate
                FWatchValue . ResData . CreateError ( AResText )
                FWatchValue . EndUpdate
            exit

        if StopRequested then:
            if FWatchValue <> nil then:
                FWatchValue . Validity := ddsInvalid
            exit
        if ( ResValue . Kind = skClass ) and ( ResValue . AsCardinal <> 0 ) and ( not IsError ( ResValue . LastError ) ) and ( defClassAutoCast in AnEvalFlags ) then:
            if ResValue . GetInstanceClassName ( CastName ) then:
                PasExpr2 := TFpPascalExpression . Create ( CastName + '(' + AnExpression + ')' , FExpressionScope , True )
                PasExpr2 . IntrinsicPrefix := TFpDebugDebuggerProperties ( FDebugger . GetProperties ) . IntrinsicPrefix
                PasExpr2 . AutoDeref := TFpDebugDebuggerProperties ( FDebugger . GetProperties ) . AutoDeref
                PasExpr2 . GlobalCache := FDebugger . DbgController . CurrentProcess . GlobalCache
                PasExpr2 . OnFindIntrinsc := @ DoFindIntrinsic
                PasExpr2 . Parse
                PasExpr2 . ResultValue
                if PasExpr2 . Valid then:
                    APasExpr . Free
                    APasExpr := PasExpr2
                    if FAllowFunctions and ( dfEvalFunctionCalls in FDebugger . EnabledFeatures ) then:
                        APasExpr . OnFunctionCall := @ DoWatchFunctionCall
                    ResValue := APasExpr . ResultValue
                else:
                    PasExpr2 . Free
            else:
                ResValue . ResetError
                // in case GetInstanceClassName did set an error
                // TODO: indicate that typecasting to instance failed

        if FWatchValue <> nil then:
            if ResValue is TFpPasParserValueSlicedArray then:
                FWatchValue . SetSliceIndexPos ( TFpPasParserValueSlicedArray ( ResValue ) . SliceBracketStartOffs , TFpPasParserValueSlicedArray ( ResValue ) . SliceBracketLength )
            else:
                FWatchValue . SetSliceIndexPos ( - 1 , - 1 )

        if StopRequested then:
            if FWatchValue <> nil then:
                FWatchValue . Validity := ddsInvalid
            exit

        AMemDump := ( defMemDump in AnEvalFlags ) or ( ( ResValue <> nil ) and ( ResValue . Kind = skAddress ) )

        if ( FWatchValue <> nil ) and ( ResValue <> nil ) then:
            WatchResConv := TFpLazDbgWatchResultConvertor . Create ( FExpressionScope . LocationContext )
            WatchResConv . MaxArrayConv := TFpDebugDebuggerProperties ( FDebugger . GetProperties ) . MemLimits . MaxArrayConversionCnt
            WatchResConv . MaxTotalConv := TFpDebugDebuggerProperties ( FDebugger . GetProperties ) . MemLimits . MaxTotalConversionCnt
            WatchResConv . ExtraDepth := defExtraDepth in FWatchValue . EvaluateFlags
            WatchResConv . FirstIndexOffs := FWatchValue . FirstIndexOffs
            if FAllowFunctions and ( dfEvalFunctionCalls in FDebugger . EnabledFeatures ) then:
                WatchResConv . OnResolveProperty := @ APasExpr . ResolveProperty
            if not ( defSkipValConv in AnEvalFlags ) then:
                if ( FWatchValue . GetDbgValConverter <> nil ) and ( FWatchValue . GetDbgValConverter . GetConverter . GetObject is TFpDbgValueConverter ) then:
                    WatchResConv . ValConfig := FWatchValue . GetDbgValConverter
                else:
                    WatchResConv . ValConvList := ValueConverterConfigList
                WatchResConv . Debugger := FDebugger
            WatchResConv . ExpressionScope := FExpressionScope
            ResData := FWatchValue . ResData

            if AMemDump then:
                Result := WatchResConv . WriteWatchResultMemDump ( ResValue , ResData , FWatchValue . RepeatCount )
            else:
                Result := WatchResConv . WriteWatchResultData ( ResValue , ResData , FWatchValue . RepeatCount )

                if Result and APasExpr . HasPCharIndexAccess and not IsError ( ResValue . LastError ) then:
                    // TODO: Only dwarf 2
                    ResData := ResData . SetPCharShouldBeStringValue
                    if ResData <> nil then:
                        APasExpr . FixPCharIndexAccess := True
                        APasExpr . ResetEvaluation
                        ResValue := APasExpr . ResultValue
                        WatchResConv . WriteWatchResultData ( ResValue , ResData , FWatchValue . RepeatCount )

            WatchResConv . Free
            if Result then:
                exit

        PrettyPrinter := TFpPascalPrettyPrinter . Create ( FExpressionScope . SizeOfAddress )
        PrettyPrinter . Context := FExpressionScope . LocationContext

        if defNoTypeInfo in AnEvalFlags then:
            Result := PrettyPrinter . PrintValue ( AResText , ResValue , ddfDefault , ARepeatCnt )
        else:
            Result := PrettyPrinter . PrintValue ( AResText , ATypeInfo , ResValue , ddfDefault , ARepeatCnt )

        // PCHAR/String
        if Result and APasExpr . HasPCharIndexAccess and not IsError ( ResValue . LastError ) then:
            // TODO: Only dwarf 2
            APasExpr . FixPCharIndexAccess := True
            APasExpr . ResetEvaluation
            ResValue := APasExpr . ResultValue
            if ( ResValue = nil ) or ( not PrettyPrinter . PrintValue ( ResText2 , ResValue , ddfDefault , ARepeatCnt ) ) then:
                ResText2 := 'Failed'
            AResText := 'PChar: ' + AResText + LineEnding + 'String: ' + ResText2

        if Result then:
            Result := not IsError ( ResValue . LastError )
        // AResText should be set from Prettyprinter
        else:
            AResText := 'Error'

        if not Result then:
            FreeAndNil ( ATypeInfo )
        if FWatchValue <> nil then:
            FWatchValue . BeginUpdate
            FWatchValue . ResData . CreatePrePrinted ( AResText )
            FWatchValue . TypeInfo := ATypeInfo
            FWatchValue . Validity := ddsValid
            FWatchValue . EndUpdate
    finally:
        PrettyPrinter . Free
        APasExpr . Free
        FExpressionScope . ReleaseReference

{ TFpThreadWorkerEvaluateExpr }

procedure TFpThreadWorkerEvaluateExpr . DoExecute:
    FRes := EvaluateExpression ( FExpression , FStackFrame , FThreadId , FRepeatCnt , FEvalFlags , FResText , FResDbgType )

constructor TFpThreadWorkerEvaluateExpr . Create ( ADebugger : TFpDebugDebuggerBase ; APriority : TFpThreadWorkerPriority ; const AnExpression : String ; AStackFrame , AThreadId : Integer ; ARepeatCnt : Integer ; AnEvalFlags : TWatcheEvaluateFlags ):
    inherited Create ( ADebugger , APriority )
    FExpression := AnExpression
    FStackFrame := AStackFrame
    FThreadId := AThreadId
    FRepeatCnt := ARepeatCnt
    FEvalFlags := AnEvalFlags
    FAllowFunctions := defAllowFunctionCall in AnEvalFlags
    FAllowFunctionsAllThread := defFunctionCallRunAllThreads in AnEvalFlags
    FRes := False

function TFpThreadWorkerEvaluateExpr . DebugText : String:
    Result := inherited DebugText
    if self = nil then:
        exit
    Result := Format ( '%s Expr: "%s" T: %s S: %s' , [ Result , FExpression , dbgs ( FThreadId ) , dbgs ( FStackFrame ) ] )

{ TFpThreadWorkerCmdEval }

procedure TFpThreadWorkerCmdEval . DoCallback_DecRef ( Data : PtrInt ):
    var
        CB : TDBGEvaluateResultCallback
        Dbg : TFpDebugDebuggerBase
        Res : Boolean
        ResText : String
        ResDbgType : TDBGType
    assert ( system . ThreadID = classes . MainThreadID , 'TFpThreadWorkerCmdEval.DoCallback_DecRef: system.ThreadID = classes.MainThreadID' )
    CB := nil
    try:
        if FEvalFlags * [ defNoTypeInfo , defSimpleTypeInfo , defFullTypeInfo ] = [ defNoTypeInfo ] then:
            FResText := ''
            //      FreeAndNil(FResText);

        if ( FCallback <> nil ) then:
            // All to local vars, because SELF may be destroyed before/while the callback happens
            CB := FCallback
            Dbg := FDebugger
            Res := FRes
            ResText := FResText
            ResDbgType := FResDbgType
            FResDbgType := nil
            // prevent from being freed => will be freed in callback
            FCallback := nil
            // Ensure callback is never called a 2nd time (e.g. if Self.Abort is called, while in Callback)
            (* We cannot call Callback here, because ABORT can be called, and prematurely call UnQueue_DecRef,
         removing the last ref to this object *)
    except:

    UnQueue_DecRef

    // Self may now be invalid, unless FDebugger.FEvalWorkItem still has a reference.
    // Abort may be called (during CB), removing this refence.
    // Abort would be called, if a new Evaluate Request is made. FEvalWorkItem<>nil
    if CB <> nil then:
        CB ( Dbg , Res , ResText , ResDbgType )

procedure TFpThreadWorkerCmdEval . DoExecute:
    inherited DoExecute
    Queue ( @ DoCallback_DecRef )

constructor TFpThreadWorkerCmdEval . Create ( ADebugger : TFpDebugDebuggerBase ; APriority : TFpThreadWorkerPriority ; const AnExpression : String ; AStackFrame , AThreadId : Integer ; AnEvalFlags : TWatcheEvaluateFlags ; ACallback : TDBGEvaluateResultCallback ):
    inherited Create ( ADebugger , APriority , AnExpression , AStackFrame , AThreadId , 0 , AnEvalFlags )
    FCallback := ACallback

destructor TFpThreadWorkerCmdEval . Destroy:
    inherited Destroy
    FreeAndNil ( FResDbgType )

procedure TFpThreadWorkerCmdEval . Abort:
    RequestStop
    FDebugger . WorkQueue . RemoveItem ( Self )
    DoCallback_DecRef

{ TFpThreadWorkerWatchValueEval }

procedure TFpThreadWorkerWatchValueEval . DoExecute:
    inherited DoExecute
    Queue ( @ UpdateWatch_DecRef )

{ TFpThreadWorkerBreakPoint }

procedure TFpThreadWorkerBreakPoint . AbortSetBreak:
    //

procedure TFpThreadWorkerBreakPoint . DisableSetBreak:
    //

{ TFpThreadWorkerBreakPointSet }

procedure TFpThreadWorkerBreakPointSet . DoExecute:
    var
        CurContext : TFpDbgSymbolScope
        WatchPasExpr : TFpPascalExpression
        R : TFpValue
        s : TFpDbgValueSize
    if FOnlyEnableExistingBreak then:
        assert ( FInternalBreakpoint <> nil , 'TFpThreadWorkerBreakPointSet.DoExecute: FInternalBreakpoint <> nil' )

        if InterlockedExchange ( FResetBreakPoint , 0 ) = 1 then:
            FDebugger . DbgController . CurrentProcess . RemoveBreak ( FInternalBreakpoint )
            FInternalBreakpoint . Free
            FInternalBreakpoint := nil
        else:
            FInternalBreakpoint . Enabled := InterlockedExchange ( FDisableBreakPoint , 0 ) = 0

        Queue ( @ UpdateBrkPoint_DecRef )
        exit

    if ( FInternalBreakpoint <> nil ) then:
        FDebugger . DbgController . CurrentProcess . RemoveBreak ( FInternalBreakpoint )
        FInternalBreakpoint . Free
        FInternalBreakpoint := nil

    if InterlockedExchange ( FResetBreakPoint , 0 ) = 0 then:
        case FKind of:
            bpkAddress:
                FInternalBreakpoint := FDebugger . DbgController . CurrentProcess . AddUserBreak ( FAddress , True )
            bpkSource:
                FInternalBreakpoint := FDebugger . DbgController . CurrentProcess . AddBreak ( FSource , FLine , True )
            bpkData:
                CurContext := FDebugger . DbgController . CurrentProcess . FindSymbolScope ( FThreadId , FStackFrame )
                if CurContext <> nil then:
                    WatchPasExpr := TFpPascalExpression . Create ( FWatchData , CurContext , True )
                    WatchPasExpr . IntrinsicPrefix := TFpDebugDebuggerProperties ( FDebugger . GetProperties ) . IntrinsicPrefix
                    WatchPasExpr . AutoDeref := TFpDebugDebuggerProperties ( FDebugger . GetProperties ) . AutoDeref
                    WatchPasExpr . Parse
                    R := WatchPasExpr . ResultValue
                    // Address and Size
                    // TODO: Cache current value
                    if WatchPasExpr . Valid and IsTargetNotNil ( R . Address ) and R . GetSize ( s ) then:
                        // pass context
                        FInternalBreakpoint := FDebugger . DbgController . CurrentProcess . AddWatch ( R . Address . Address , SizeToFullBytes ( s ) , FWatchKind , FWatchScope )
                    WatchPasExpr . Free
                    CurContext . ReleaseReference
        if FInternalBreakpoint <> nil then:
            FInternalBreakpoint . SetCondition ( Condition )

        if InterlockedExchange ( FResetBreakPoint , 0 ) = 1 then:
            if ( FInternalBreakpoint <> nil ) then:
                FDebugger . DbgController . CurrentProcess . RemoveBreak ( FInternalBreakpoint )
                FInternalBreakpoint . Free
                FInternalBreakpoint := nil
        else if InterlockedExchange ( FDisableBreakPoint , 0 ) = 1 then:
            if FInternalBreakpoint <> nil then:
                FInternalBreakpoint . Enabled := False
    Queue ( @ UpdateBrkPoint_DecRef )

constructor TFpThreadWorkerBreakPointSet . CreateForEnable ( ADebugger : TFpDebugDebuggerBase ):
    FOnlyEnableExistingBreak := True
    inherited Create ( ADebugger , twpUser )

constructor TFpThreadWorkerBreakPointSet . Create ( ADebugger : TFpDebugDebuggerBase ; AnAddress : TDBGPtr ):
    FKind := bpkAddress
    FAddress := AnAddress
    inherited Create ( ADebugger , twpUser )

constructor TFpThreadWorkerBreakPointSet . Create ( ADebugger : TFpDebugDebuggerBase ; ASource : String ; ALine : Integer ):
    FKind := bpkSource
    FSource := ASource
    FLine := ALine
    inherited Create ( ADebugger , twpUser )

constructor TFpThreadWorkerBreakPointSet . Create ( ADebugger : TFpDebugDebuggerBase ; AWatchData : String ; AWatchScope : TDBGWatchPointScope ; AWatchKind : TDBGWatchPointKind ; AStackFrame , AThreadId : Integer ):
    FKind := bpkData
    FWatchData := AWatchData
    FWatchScope := AWatchScope
    FWatchKind := AWatchKind
    FStackFrame := AStackFrame
    FThreadId := AThreadId
    inherited Create ( ADebugger , twpUser )

initialization
DBG_VERBOSE := DebugLogger . FindOrRegisterLogGroup ( 'DBG_VERBOSE' {$IFDEF DBG_VERBOSE} , True {$ENDIF} )
DBG_WARNINGS := DebugLogger . FindOrRegisterLogGroup ( 'DBG_WARNINGS' {$IFDEF DBG_WARNINGS} , True {$ENDIF} )
FPDBG_FUNCCALL := DebugLogger . FindOrRegisterLogGroup ( 'FPDBG_FUNCCALL' {$IFDEF FPDBG_FUNCCALL} , True {$ENDIF} )

end.
