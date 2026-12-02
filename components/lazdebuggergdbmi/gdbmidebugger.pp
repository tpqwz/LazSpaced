{ $Id$ }
{                        ----------------------------------------------
                         GDBDebugger.pp  -  Debugger class forGDB
                         ----------------------------------------------

 @created(Wed Feb 23rd WET 2002)
 @lastmod($Date$)
 @author(Marc Weustink <marc@@lazarus.dommelstein.net>)

 This unit contains debugger class for the GDB/MI debugger.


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
unit GDBMIDebugger

{$mode objfpc}
{$MODESWITCH ADVANCEDRECORDS}
{$H+}

{$ifndef VER2}
{$define disassemblernestedproc}
{$endif VER2}

{$ifdef disassemblernestedproc}
{$modeswitch nestedprocvars}
{$endif disassemblernestedproc}

{$IFDEF linux}
{$DEFINE DBG_ENABLE_TERMINAL}
{$ENDIF}

interface

// LCL
// LazUtils
// IdeIntf
// DebuggerIntf
// CmdLineDebuggerBase
// LazDebuggerGdbmi
uses {$IFdef MSWindows} Windows , UTF8Process , {$ENDIF} {$IFDEF UNIX} Unix , BaseUnix , termio , {$ENDIF} Classes , SysUtils , StrUtils , Math , fgl , Variants , process , Controls , Dialogs , Forms , FileUtil , LazUTF8 , LazClasses , {$ifdef FORCE_LAZLOGGER_DUMMY} LazLoggerDummy {$else} LazLoggerBase {$endif} , LazStringUtils , LazFileUtils , Maps , BaseIDEIntf , PropEdits , MacroIntf , DbgIntfBaseTypes , DbgIntfDebuggerBase , DebuggerPropertiesBase , LazDebuggerIntf , LazDebuggerIntfBaseTypes , LazDebuggerIntfExcludedRoutines , LazDebuggerIntfExceptions , {$IFDEF DBG_ENABLE_TERMINAL} DbgIntfPseudoTerminal , {$ENDIF} DebugUtils , GDBTypeInfo , GDBMIDebugInstructions , GDBMIMiscClasses , GdbmiStringConstants

type
    TGDBMIProgramInfo = record:
        State : TDBGState
        BreakPoint : Integer
        // ID of Breakpoint hit
        Signal : Integer
        // Signal no if we hit one
        SignalText : String
        // Signal text if we hit one

    // The internal ExecCommand of the new Commands (object queue)
    // Copy CmdResult to DebuggerState, EXCEPT dsError,dsNone (e.g copy dsRun, dsPause, dsStop, dsIdle)
    // Copy CmdResult to DebuggerState, ONLY if dsError
    // try with " &"
    //used for old commands, TGDBMIDebuggerSimpleCommand.Create
    // ignore the result state of the command
    // ignore errors
    // do not apply either mem limit
    TGDBMICommandFlag = ( cfCheckState , cfCheckError , cfTryAsync , cfNoThreadContext , cfNoStackContext , cfNoTimeoutWarning , cfscIgnoreState , cfscIgnoreError , cfNoMemLimits )
    TGDBMICommandFlags = set of TGDBMICommandFlag

    TGDBMICallback = procedure ( const AResult : TGDBMIExecResult ; const ATag : PtrInt ) of object
    TGDBMIPauseWaitState = ( pwsNone , pwsInternal , pwsInternalCont , pwsExternal )

    // Debug symbols are present
    // the RTL is compiled with RegCall calling convention
    // with dwarf class names are pointer. with stabs they are not
    // TObject has _MonitorData field
    // Can happen, if stabs and dwarf are mixed
    //tfFlagHasTypePShortString,
    //tfFlagHasTypeChar
    TGDBMITargetFlag = ( tfHasSymbols , tfPidDetectionDone , tfRTLUsesRegCall , tfClassIsPointer , tfHasMonitorData , tfExceptionIsPointer , tfFlagHasTypeObject , tfFlagHasTypeException , tfFlagHasTypeShortstring , tfFlagHasTypePointer , tfFlagHasTypeByte , tfFlagMaybeDwarf3 )
    TGDBMITargetFlags = set of TGDBMITargetFlag

    // Debugger supports implicit types (^Type)
    // Debugger supports insertion of not yet known brekpoints
    TGDBMIDebuggerFlags = set of ( dfImplicidTypes , dfForceBreak , dfForceBreakDetected , dfSetBreakFailed , dfSetBreakPending , dfIgnoreInternalError )

    TTargetRegisterIdent = ( r0 , r1 , r2 , rBreakErrNo )
    // Target info
    TGDBMITargetInfo = record:
        TargetPID : Integer
        TargetFlags : TGDBMITargetFlags
        TargetCPU : String
        TargetOS : ( osUnknown , osWindows )
        // osUnix or osLinux, osMac
        TargetRegisters : array [ TTargetRegisterIdent ] of String
        TargetPtrSize : Byte
        // size in bytes
        TargetIsBE : Boolean
    PGDBMITargetInfo = ^ TGDBMITargetInfo

    TConvertToGDBPathType = ( cgptNone , cgptCurDir , cgptExeName )
    TCharsetToGDBType = ( cctEnv , cctExeArgs , cctExeFileName , cctCurDirPath , cctUnknown )

    TGDBMIDebuggerCharsetEncoding = ( gdceDefault , gdceLocale , gdceUtf8 )
    TGDBMIDebuggerFilenameEncoding = ( gdfeNone , gdfeDefault , gdfeEscSpace , gdfeQuote )
    TGDBMIDebuggerQuoteType = ( gdqNone , gdqDouble , gdqSingle )
    TGDBMIDebuggerStartBreak = ( gdsbDefault , gdbsNone , gdsbEntry , gdsbMainAddr , gdsbMain , gdsbAddZero )
    TGDBMIUseNoneMiRunCmdsState = ( gdnmNever , gdnmAlways , gdnmFallback )
    TGDBMIWarnOnSetBreakpointError = ( gdbwNone , gdbwAll , gdbwUserBreakPoint , gdbwExceptionsAndRunError )
    TGDBMIDebuggerCaseSensitivity = ( gdcsSmartOff , gdcsAlwaysOff , gdcsAlwaysOn , gdcsGdbDefault )
    TGDBMIDebuggerAssemblerStyle = ( gdasDefault , gdasIntel , gdasATT )

    {$scopedenums on}
    // need true/false to read old config
    TGDBMIDebuggerShowWarning = ( True , False , OncePerRun )
    {$scopedenums off}

    TInternBrkSetMethod = ( ibmAddrIndirect , ibmAddrDirect , ibmName )

    { TGDBMIDebuggerGdbEventPropertiesBase }

    TGDBMIDebuggerGdbEventPropertiesBase = class ( TDebuggerProperties ):
        private
        FAfterInit : TXmlConfStringList
        procedure SetAfterInit ( AValue : TXmlConfStringList )
        public
        constructor Create; override;
        destructor Destroy; override;
        procedure Assign ( Source : TPersistent ); override;
        public
        property AfterInit : TXmlConfStringList read FAfterInit write SetAfterInit

    { TGDBMIDebuggerPropertiesBase }

    TGDBMIDebuggerPropertiesBase = class ( TCommonDebuggerProperties ):
        private
        FEncodingForEnvironment : TGDBMIDebuggerCharsetEncoding
        FEncodingForExeArgs : TGDBMIDebuggerCharsetEncoding
        FEncodingForExeFileName : TGDBMIDebuggerCharsetEncoding
        FEncodingForCurrentDirPath : TGDBMIDebuggerCharsetEncoding
        FEventProperties : TGDBMIDebuggerGdbEventPropertiesBase
        FAssemblerStyle : TGDBMIDebuggerAssemblerStyle
        FCaseSensitivity : TGDBMIDebuggerCaseSensitivity
        FDisableForcedBreakpoint : Boolean
        FDisableLoadSymbolsForLibraries : Boolean
        FDisableStartupShell : Boolean
        FEncodeCurrentDirPath : TGDBMIDebuggerFilenameEncoding
        FEncodeExeFileName : TGDBMIDebuggerFilenameEncoding
        FFixIncorrectStepOver : Boolean
        FFixStackFrameForFpcAssert : Boolean
        FGdbLocalsValueMemLimit : Integer
        {$IFDEF UNIX}
        FConsoleTty : String
        {$ENDIF}
        FGDBOptions : String
        FGdbValueMemLimit : Integer
        FInternalExceptionBrkSetMethod : TInternBrkSetMethod
        FInternalStartBreak : TGDBMIDebuggerStartBreak
        FMaxDisplayLengthForStaticArray : Integer
        FMaxDisplayLengthForString : Integer
        FMaxLocalsLengthForStaticArray : Integer
        FTimeoutForEval : Integer
        FUseAsyncCommandMode : Boolean
        FUseNoneMiRunCommands : TGDBMIUseNoneMiRunCmdsState
        FWarnOnSetBreakpointError : TGDBMIWarnOnSetBreakpointError
        FWarnOnInternalError : TGDBMIDebuggerShowWarning
        FWarnOnTimeOut : Boolean
        {$IFdef MSWindows}
        FAggressiveWaitTime : Cardinal
        procedure SetAggressiveWaitTime ( AValue : Cardinal )
        {$EndIf}
        procedure SetGdbLocalsValueMemLimit ( AValue : Integer )
        procedure SetMaxDisplayLengthForStaticArray ( AValue : Integer )
        procedure SetMaxDisplayLengthForString ( AValue : Integer )
        procedure SetMaxLocalsLengthForStaticArray ( AValue : Integer )
        procedure SetTimeoutForEval ( const AValue : Integer )
        procedure SetWarnOnTimeOut ( const AValue : Boolean )
        protected
        procedure CreateEventProperties; virtual;
        property InternalEventProperties : TGDBMIDebuggerGdbEventPropertiesBase read FEventProperties write FEventProperties
        public
        constructor Create; override;
        destructor Destroy; override;
        procedure Assign ( Source : TPersistent ); override;
        public
        property Debugger_Startup_Options : String read FGDBOptions write FGDBOptions
        {$IFDEF UNIX}
        property ConsoleTty : String read FConsoleTty write FConsoleTty
        {$ENDIF}
        property MaxDisplayLengthForString : Integer read FMaxDisplayLengthForString write SetMaxDisplayLengthForString default 2500
        property MaxDisplayLengthForStaticArray : Integer read FMaxDisplayLengthForStaticArray write SetMaxDisplayLengthForStaticArray default 500
        property MaxLocalsLengthForStaticArray : Integer read FMaxLocalsLengthForStaticArray write SetMaxLocalsLengthForStaticArray default 25
        property TimeoutForEval : Integer read FTimeoutForEval write SetTimeoutForEval
        property WarnOnTimeOut : Boolean read FWarnOnTimeOut write SetWarnOnTimeOut
        property WarnOnInternalError : TGDBMIDebuggerShowWarning read FWarnOnInternalError write FWarnOnInternalError default TGDBMIDebuggerShowWarning . OncePerRun
        property EncodeCurrentDirPath : TGDBMIDebuggerFilenameEncoding read FEncodeCurrentDirPath write FEncodeCurrentDirPath default gdfeDefault
        property EncodeExeFileName : TGDBMIDebuggerFilenameEncoding read FEncodeExeFileName write FEncodeExeFileName default gdfeDefault
        property EncodingForEnvironment : TGDBMIDebuggerCharsetEncoding read FEncodingForEnvironment write FEncodingForEnvironment default gdceDefault
        property EncodingForExeArgs : TGDBMIDebuggerCharsetEncoding read FEncodingForExeArgs write FEncodingForExeArgs default gdceDefault
        property EncodingForExeFileName : TGDBMIDebuggerCharsetEncoding read FEncodingForExeFileName write FEncodingForExeFileName default gdceDefault
        property EncodingForCurrentDirPath : TGDBMIDebuggerCharsetEncoding read FEncodingForCurrentDirPath write FEncodingForCurrentDirPath default gdceDefault
        property InternalStartBreak : TGDBMIDebuggerStartBreak read FInternalStartBreak write FInternalStartBreak default gdsbDefault
        property UseAsyncCommandMode : Boolean read FUseAsyncCommandMode write FUseAsyncCommandMode
        property UseNoneMiRunCommands : TGDBMIUseNoneMiRunCmdsState read FUseNoneMiRunCommands write FUseNoneMiRunCommands default gdnmFallback
        property CaseSensitivity : TGDBMIDebuggerCaseSensitivity read FCaseSensitivity write FCaseSensitivity default gdcsSmartOff
        property DisableLoadSymbolsForLibraries : Boolean read FDisableLoadSymbolsForLibraries write FDisableLoadSymbolsForLibraries default False
        property DisableForcedBreakpoint : Boolean read FDisableForcedBreakpoint write FDisableForcedBreakpoint default False
        property WarnOnSetBreakpointError : TGDBMIWarnOnSetBreakpointError read FWarnOnSetBreakpointError write FWarnOnSetBreakpointError default gdbwAll
        property GdbValueMemLimit : Integer read FGdbValueMemLimit write FGdbValueMemLimit default $60000000
        property GdbLocalsValueMemLimit : Integer read FGdbLocalsValueMemLimit write SetGdbLocalsValueMemLimit default 32000
        property AssemblerStyle : TGDBMIDebuggerAssemblerStyle read FAssemblerStyle write FAssemblerStyle default gdasDefault
        property DisableStartupShell : Boolean read FDisableStartupShell write FDisableStartupShell default False
        property FixStackFrameForFpcAssert : Boolean read FFixStackFrameForFpcAssert write FFixStackFrameForFpcAssert default True
        property FixIncorrectStepOver : Boolean read FFixIncorrectStepOver write FFixIncorrectStepOver default False
        property InternalExceptionBreakPoints
        property InternalExceptionBrkSetMethod : TInternBrkSetMethod read FInternalExceptionBrkSetMethod write FInternalExceptionBrkSetMethod default ibmAddrDirect
        {$IFdef MSWindows}
        property AggressiveWaitTime : Cardinal read FAggressiveWaitTime write SetAggressiveWaitTime default 100
        {$EndIf}

    TGDBMIDebuggerGdbEventProperties = class ( TGDBMIDebuggerGdbEventPropertiesBase ):
        published
        property AfterInit

    TGDBMIDebuggerProperties = class ( TGDBMIDebuggerPropertiesBase ):
        private
        function GetEventProperties : TGDBMIDebuggerGdbEventProperties
        procedure SetEventProperties ( AValue : TGDBMIDebuggerGdbEventProperties )
        protected
        procedure CreateEventProperties; override;
        published
        property Debugger_Startup_Options
        {$IFDEF UNIX}
        property ConsoleTty
        {$ENDIF}
        property MaxDisplayLengthForString
        property MaxDisplayLengthForStaticArray
        property MaxLocalsLengthForStaticArray
        property TimeoutForEval
        property WarnOnTimeOut
        property WarnOnInternalError
        property EncodeCurrentDirPath
        property EncodeExeFileName
        property EncodingForEnvironment
        property EncodingForExeArgs
        property EncodingForExeFileName
        property EncodingForCurrentDirPath
        property InternalStartBreak
        property UseAsyncCommandMode
        property UseNoneMiRunCommands
        property DisableLoadSymbolsForLibraries
        property DisableForcedBreakpoint
        //property WarnOnSetBreakpointError;
        property CaseSensitivity
        property GdbValueMemLimit
        property GdbLocalsValueMemLimit
        property AssemblerStyle
        property DisableStartupShell
        property FixStackFrameForFpcAssert
        property FixIncorrectStepOver
        property InternalExceptionBreakPoints
        property InternalExceptionBrkSetMethod
        {$IFdef MSWindows}
        property AggressiveWaitTime
        {$EndIf}
        property EventProperties : TGDBMIDebuggerGdbEventProperties read GetEventProperties write SetEventProperties

    TGDBMIDebuggerBase = class
    TGDBMIDebuggerCommand = class

    { TGDBMIDebuggerInstruction }

    TGDBMIDebuggerInstruction = class ( TGDBInstruction ):
        private
        FCmd : TGDBMIDebuggerCommand
        FFullCmdReply : String
        FHasResult : Boolean
        FInLogWarning : Boolean
        FLogWarnings : String
        FResultData : TGDBMIExecResult
        protected
        function ProcessInputFromGdb ( const AData : String ) : Boolean; override;
        function GetTimeOutVerifier : TGDBInstruction; override;
        procedure Init; override;
        public
        procedure HandleNoGdbRunning; override;
        procedure HandleReadError; override;
        procedure HandleTimeOut; override;
        property ResultData : TGDBMIExecResult read FResultData
        property HasResult : Boolean read FHasResult
        // seen a "^foo" msg from gdb
        property FullCmdReply : String read FFullCmdReply
        property LogWarnings : String read FLogWarnings
        property Cmd : TGDBMIDebuggerCommand read FCmd write FCmd

    { TGDBMIDbgInstructionQueue }

    TGDBMIDbgInstructionQueue = class ( TGDBInstructionQueue ):
        protected
        procedure HandleGdbDataBeforeInstruction ( var AData : String ; var SkipData : Boolean ; const TheInstruction : TGDBInstruction ); override;
        function Debugger : TGDBMIDebuggerBase; reintroduce;

    { TGDBMIDebuggerCommand }

    // Initial State
    // [None] => Queued behind other commands
    // [None, Queued] => currently running
    // Final States, those lead to the object being freed, unless it still is referenced (Add/Release-Reference)
    // [Executing] => Finished Execution
    // [Queued] => Never Executed
    // Flags, for Seenstates
    // The internal reference has been released
    TGDBMIDebuggerCommandState = ( dcsNone , dcsQueued , dcsExecuting , dcsFinished , dcsCanceled , dcsInternalRefReleased )
    TGDBMIDebuggerCommandStates = set of TGDBMIDebuggerCommandState

    TGDBMIDebuggerCommandProperty = ( dcpCancelOnRun )
    TGDBMIDebuggerCommandProperts = set of TGDBMIDebuggerCommandProperty

    // -exec-continue
    // -exec-run
    // run to temup breakpoint [Source, Line]
    // -exec-until [Source, Line]
    // -exec-next
    // -exec-finish
    // -exec-step
    // not yet used
    // -exec-next-instruction
    // -exec-step-instruction
    // -exec-return (step out immediately, skip execution)
    TGDBMIExecCommandType = ( ectNone , ectContinue , ectRun , ectRunTo , ectStepTo , ectStepOver , ectStepOut , ectStepInto , ectStepOverInstruction , ectStepIntoInstruction , ectReturn )

    TGDBMIBreakpointReason = ( gbrBreak , gbrWatchTrigger , gbrWatchScope )

    // Do not require/strip the leading #9
    // Workaround, backslash may have been removed already
    // for structures
    TGDBMIProcessResultOpt = ( prNoLeadingTab , prKeepBackSlash , prStripAddressFromString , prMakePrintAble )
    TGDBMIProcessResultOpts = set of TGDBMIProcessResultOpt

    TGDBMICommandContextKind = ( ccNotRequired , ccUseGlobal , ccUseLocal )
    TGDBMICommandContext = record:
        ThreadContext : TGDBMICommandContextKind
        ThreadId : Integer
        StackContext : TGDBMICommandContextKind
        StackFrame : Integer

    TGDBMIDebuggerCommand = class ( TRefCountedObject ):
        private
        FDefaultTimeOut : Integer
        FLastExecwasTimeOut : Boolean
        FOnCancel : TNotifyEvent
        FOnDestroy : TNotifyEvent
        FOnExecuted : TNotifyEvent
        FPriority : Integer
        FProcessResultTimedOut : Boolean
        FProperties : TGDBMIDebuggerCommandProperts
        FQueueRunLevel : Integer
        FState : TGDBMIDebuggerCommandState
        FSeenStates : TGDBMIDebuggerCommandStates
        FLastExecCommand : String
        FLastExecResult : TGDBMIExecResult
        // deprecated;
        FLogWarnings , FFullCmdReply : String
        FGotStopped : Boolean
        // used in ProcessRunning
        function GetDebuggerProperties : TGDBMIDebuggerPropertiesBase
        function GetDebuggerState : TDBGState
        function GetTargetInfo : PGDBMITargetInfo
        protected
        FTheDebugger : TGDBMIDebuggerBase
        // Set during Execute
        FContext : TGDBMICommandContext
        function ContextThreadId : Integer
        // does not check validy, only ccUseGlobal or ccUseLocal
        function ContextStackFrame : Integer
        // does not check validy, only ccUseGlobal or ccUseLocal
        procedure CopyGlobalContextToLocal

        procedure SetDebuggerState ( const AValue : TDBGState )
        procedure SetDebuggerErrorState ( const AMsg : String ; const AInfo : String = '' )
        function ErrorStateMessage : String; virtual;
        function ErrorStateInfo : String; virtual;
        property DebuggerState : TDBGState read GetDebuggerState
        property DebuggerProperties : TGDBMIDebuggerPropertiesBase read GetDebuggerProperties
        property TargetInfo : PGDBMITargetInfo read GetTargetInfo
        protected
        procedure SetCommandState ( NewState : TGDBMIDebuggerCommandState )
        procedure DoStateChanged ( {%H-} OldState : TGDBMIDebuggerCommandState ); virtual;
        procedure DoLockQueueExecute; virtual;
        procedure DoUnLockQueueExecute; virtual;
        procedure DoLockQueueExecuteForInstr; virtual;
        procedure DoUnLockQueueExecuteForInstr; virtual;
        function DoExecute : Boolean; virtual; abstract;
        procedure DoOnExecuted
        procedure DoCancel; virtual;
        procedure DoOnCanceled
        property SeenStates : TGDBMIDebuggerCommandStates read FSeenStates
        property QueueRunLevel : Integer read FQueueRunLevel write FQueueRunLevel
        // if queue is nested
        protected
        // ExecuteCommand does execute direct. It does not use the queue
        function ExecuteCommand ( const ACommand : String ; AFlags : TGDBMICommandFlags = [ ] ; ATimeOut : Integer = - 1 ) : Boolean; overload;
        function ExecuteCommand ( const ACommand : String ; out AResult : TGDBMIExecResult ; AFlags : TGDBMICommandFlags = [ ] ; ATimeOut : Integer = - 1 ) : Boolean; overload;
        function ExecuteCommand ( const ACommand : String ; const AValues : array of const ; AFlags : TGDBMICommandFlags ; ATimeOut : Integer = - 1 ) : Boolean; overload;
        function ExecuteCommand ( const ACommand : String ; const AValues : array of const ; out AResult : TGDBMIExecResult ; AFlags : TGDBMICommandFlags = [ ] ; ATimeOut : Integer = - 1 ) : Boolean; overload;
        function ExecuteUserCommands ( const ACommands : TStrings ) : Boolean
        procedure DoTimeoutFeedback
        function ProcessGDBResultStruct ( S : String ; Opts : TGDBMIProcessResultOpts = [ ] ) : String
        // Must have at least one flag for structs
        function ProcessGDBResultText ( S : String ; Opts : TGDBMIProcessResultOpts = [ ] ) : String
        function GetStackDepth ( MaxDepth : integer ) : Integer
        function FindStackFrame ( FP : TDBGPtr ; StartAt , MaxDepth : Integer ) : Integer
        function GetFrame ( const AIndex : Integer ) : String
        function GetText ( const ALocation : TDBGPtr ) : String; overload;
        function GetText ( const AExpression : String ; const AValues : array of const ) : String; overload;
        function GetChar ( const AExpression : String ; const AValues : array of const ) : String; overload;
        function GetFloat ( const AExpression : String ; const AValues : array of const ) : String
        function GetWideText ( const ALocation : TDBGPtr ) : String
        function GetGDBTypeInfo ( const AExpression : String ; FullTypeInfo : Boolean = False ; AFlags : TGDBTypeCreationFlags = [ ] ; ARepeatCount : Integer = 0 ) : TGDBType
        function GetClassName ( const AClass : TDBGPtr ) : String; overload;
        function GetClassName ( const AExpression : String ; const AValues : array of const ) : String; overload;
        function GetInstanceClassName ( const AInstance : TDBGPtr ) : String; overload;
        function GetInstanceClassName ( const AExpression : String ; const AValues : array of const ) : String; overload;
        function GetData ( const ALocation : TDbgPtr ) : TDbgPtr; overload;
        function GetWordData ( const ALocation : TDbgPtr ) : TDbgPtr; overload;
        function GetDWordData ( const ALocation : TDbgPtr ) : TDbgPtr; overload;
        function GetData ( const AExpression : String ; const AValues : array of const ) : TDbgPtr; overload;
        function GetStrValue ( const AExpression : String ; const AValues : array of const ; AFlags : TGDBMICommandFlags = [ ] ) : String
        function GetIntValue ( const AExpression : String ; const AValues : array of const ) : Integer
        function GetPtrValue ( const AResText : String ) : TDbgPtr; inline;
        function GetPtrValue ( const AExpression : String ; const AValues : array of const ; {%H-} ConvertNegative : Boolean = False ; AFlags : TGDBMICommandFlags = [ ] ) : TDbgPtr
        function CheckHasType ( TypeName : String ; TypeFlag : TGDBMITargetFlag ) : TGDBMIExecResult
        function PointerTypeCast : string
        function FrameToLocation ( const AFrame : String = '' ) : TDBGLocationRec
        procedure ProcessFrame ( ALocation : TDBGLocationRec ; ASeachStackForSource : Boolean = True ); overload;
        procedure ProcessFrame ( const AFrame : String = '' ; ASeachStackForSource : Boolean = True ); overload;
        procedure DoDbgEvent ( const ACategory : TDBGEventCategory ; const AEventType : TDBGEventType ; const AText : String )
        property LastExecResult : TGDBMIExecResult read FLastExecResult
        property DefaultTimeOut : Integer read FDefaultTimeOut write FDefaultTimeOut
        property ProcessResultTimedOut : Boolean read FProcessResultTimedOut
        // single gdb command, took to long.Used to trigger timeout detection
        property LastExecwasTimeOut : Boolean read FLastExecwasTimeOut
        // timeout, was confirmed (additional commands send and returned)
        public
        constructor Create ( AOwner : TGDBMIDebuggerBase )
        // DoQueued:   Called if queued *behind* others
        destructor Destroy; override;
        procedure DoQueued
        // DoFinished: Called after processing is done
        //             defaults to Destroy the object
        procedure DoFinished
        function Execute : Boolean
        procedure Cancel
        function KillNow : Boolean; virtual;
        function DebugText : String; virtual;
        property State : TGDBMIDebuggerCommandState read FState
        property OnExecuted : TNotifyEvent read FOnExecuted write FOnExecuted
        property OnCancel : TNotifyEvent read FOnCancel write FOnCancel
        property OnDestroy : TNotifyEvent read FOnDestroy write FOnDestroy
        property Priority : Integer read FPriority write FPriority
        property Properties : TGDBMIDebuggerCommandProperts read FProperties write FProperties

    { TGDBMIDebuggerCommandList }

    TGDBMIDebuggerCommandList = class ( TRefCntObjList ):
        private
        function Get ( Index : Integer ) : TGDBMIDebuggerCommand
        procedure Put ( Index : Integer ; const AValue : TGDBMIDebuggerCommand )
        public
        property Items [ Index : Integer ] : TGDBMIDebuggerCommand read Get write Put
        default

    {%region       *****  TGDBMIDebuggerCommands  *****   }

    { TGDBMIDebuggerSimpleCommand }

    // not to be used for anything that runs/steps the app
    TGDBMIDebuggerSimpleCommand = class ( TGDBMIDebuggerCommand ):
        private
        FCommand : String
        FFlags : TGDBMICommandFlags
        FCallback : TGDBMICallback
        FTag : PtrInt
        FResult : TGDBMIExecResult
        protected
        function DoExecute : Boolean; override;
        public
        constructor Create ( AOwner : TGDBMIDebuggerBase ; const ACommand : String ; const AValues : array of const ; const AFlags : TGDBMICommandFlags ; const ACallback : TGDBMICallback ; const ATag : PtrInt )
        function DebugText : String; override;
        property Result : TGDBMIExecResult read FResult

    { TGDBMIDebuggerCommandInitDebugger }

    TGDBMIDebuggerCommandInitDebugger = class ( TGDBMIDebuggerCommand ):
        protected
        FSuccess : Boolean
        function DoSetInternalError : Boolean
        function DoExecute : Boolean; override;
        public
        property Success : Boolean read FSuccess

    { TGDBMIDebuggerChangeFilenameBase }

    TGDBMIDebuggerChangeFilenameBase = class ( TGDBMIDebuggerCommand ):
        protected
        FErrorMsg : String
        procedure DoResetInternalBreaks; virtual;
        function DoChangeFilename : Boolean; virtual;
        function DoSetPascal : Boolean
        function DoSetCaseSensitivity : Boolean
        function DoSetMaxValueMemLimit : Boolean
        function DoSetAssemblerStyle : Boolean
        function DoSetDisableStartupShell : Boolean

    { TGDBMIDebuggerCommandChangeFilename }

    TGDBMIDebuggerCommandChangeFilename = class ( TGDBMIDebuggerChangeFilenameBase ):
        private
        FSuccess : Boolean
        FFileName : String
        protected
        function DoExecute : Boolean; override;
        public
        constructor Create ( AOwner : TGDBMIDebuggerBase ; AFileName : String )
        property Success : Boolean read FSuccess
        property ErrorMsg : String read FErrorMsg

    { TGDBMIDebuggerCommandExecuteBase }

    TGDBMIDebuggerCommandExecuteBase = class ( TGDBMIDebuggerChangeFilenameBase ):
        private
        FCanKillNow , FDidKillNow : Boolean
        protected
        function ProcessRunning ( out AStoppedParams : String ; out AResult : TGDBMIExecResult ; ATimeOut : Integer = 0 ) : Boolean
        function ParseBreakInsertError ( var AText : String ; out AnId : Integer ) : Boolean
        function ProcessStopped ( const {%H-} AParams : String ; const {%H-} AIgnoreSigIntState : Boolean ) : Boolean; virtual;
        public
        constructor Create ( AOwner : TGDBMIDebuggerBase )
        function KillNow : Boolean; override;

    { TGDBMIDebuggerCommandStartBase }

    TGDBMIDebuggerCommandStartBase = class ( TGDBMIDebuggerCommandExecuteBase ):
        protected
        procedure SetTargetInfo ( const AFileType : String )
        function CheckFunction ( const AFunction : String ) : Boolean
        procedure RetrieveRegcall
        procedure CheckAvailableTypes
        procedure CommonInit
        // Before any run/exec
        procedure DetectTargetPid ( InAttach : Boolean = False ); virtual;

    { TGDBMIDebuggerCommandStartDebugging }

    TGDBMIDebuggerCommandStartDebugging = class ( TGDBMIDebuggerCommandStartBase ):
        private
        FContinueCommand : TGDBMIDebuggerCommand
        FSuccess : Boolean
        protected
        function DoExecute : Boolean; override;
        function GdbRunCommand : TGDBMIExecCommandType; virtual;
        function DoTargetDownload : boolean; virtual;
        public
        constructor Create ( AOwner : TGDBMIDebuggerBase ; AContinueCommand : TGDBMIDebuggerCommand )
        destructor Destroy; override;
        function DebugText : String; override;
        property ContinueCommand : TGDBMIDebuggerCommand read FContinueCommand
        property Success : Boolean read FSuccess

    { TGDBMIDebuggerCommandAttach }

    TGDBMIDebuggerCommandAttach = class ( TGDBMIDebuggerCommandStartBase ):
        private
        FProcessID : String
        FSuccess : Boolean
        FAttachToStarter : Boolean
        protected
        function DoExecute : Boolean; override;
        public
        constructor Create ( AOwner : TGDBMIDebuggerBase ; AProcessID : String ; AnAttachToStarter : boolean = False )
        function DebugText : String; override;
        property Success : Boolean read FSuccess

    { TGDBMIDebuggerCommandDetach }

    TGDBMIDebuggerCommandDetach = class ( TGDBMIDebuggerCommand ):
        protected
        function DoExecute : Boolean; override;

    TGDBMIExceptionInfo = record:
        ObjAddr : String
        Name : String

    { TGDBMIDebuggerCommandExecute }

    TGDBMIDebuggerCommandExecute = class ( specialize TDbgTargetExceptionInfoTemplate < TGDBMIDebuggerCommandExecuteBase > , IDbgTargetExceptionInfo ):
        private
        private
        // IDbgTargetExceptionInfo
        FExceptInfo : TGDBMIExceptionInfo
        FExceptionAddress : TDBGLocationRec
        FExceptionClassName : String
        FExceptionMessage : String
        FMayHaveExceptionMessage : boolean
        function GetExceptionAddress : TDBGPtr
        function GetExceptionClassName : String
        function GetExceptionMessage ( out AMessage : String ) : boolean
        private
        FNextExecQueued : Boolean
        FResult : TGDBMIExecResult
        FExecType : TGDBMIExecCommandType
        FCurrentExecCmd : TGDBMIExecCommandType
        FCurrentExecArg : String
        FRunToSrc : String
        FRunToLine : Integer
        FStepBreakPoint : Integer
        FForceContinueCheck : Boolean
        FInitialFP : TDBGPtr
        FStepOverFixNeeded : ( sofNotNeeded , sofStepAgain , sofStepOut )
        FStepStartedInFinSub : ( sfsNone , sfsStepStarted , sfsStepExited )
        protected
        procedure DoLockQueueExecute; override;
        procedure DoUnLockQueueExecute; override;
        function GetLocation : TDBGLocationRec
        function GetExceptMessageFromGdb : string
        function ProcessStopped ( const AParams : String ; const AIgnoreSigIntState : Boolean ) : Boolean; override;
        {$IFDEF MSWindows}
        function FixThreadForSigTrap : Boolean
        {$ENDIF}
        function DoExecute : Boolean; override;
        public
        constructor Create ( AOwner : TGDBMIDebuggerBase ; const ExecType : TGDBMIExecCommandType )
        constructor Create ( AOwner : TGDBMIDebuggerBase ; const ExecType : TGDBMIExecCommandType ; Args : array of const )
        function DebugText : String; override;
        property Result : TGDBMIExecResult read FResult
        property NextExecQueued : Boolean read FNextExecQueued

    { TGDBMIDebuggerCommandAttachWaitRun }

    TGDBMIDebuggerCommandAttachWaitRun = class ( TGDBMIDebuggerCommandExecute ):
        protected
        function DoExecute : Boolean; override;

    { TGDBMIDebuggerCommandKill }

    TGDBMIDebuggerCommandKill = class ( TGDBMIDebuggerCommand ):
        protected
        function DoExecute : Boolean; override;

    {%endregion}

    { TGDBMIInternalBreakPoint }

    TGDBMIInternalBreakPoint = class:
        private
        type
            TClearOpt = ( coClearIfSet , coKeepIfSet )
            TBlockOpt = ( boNone , boBlock , boUnblock )
            TInternalBreakLocation = ( iblNamed , iblAddrOfNamed , iblAsterix , iblCustomAddr , iblAddOffset , iblFileLine )
            TInternalBreakData = record:
                BreakGdbId : Integer
                BreakAddr : TDBGPtr
                BreakFunction : String
                BreakFile : String
                BreakLine : String
        private
        FBreaks : array [ TInternalBreakLocation ] of TInternalBreakData
        (*  F...ID: -1 not set,  -2 blocked
    *)
        FEnabled : Boolean
        FName : string
        // The (function) name of the location "main" or "FPC_RAISE"
        FMainAddrFound : TDBGPtr
        // The address found for this named location
        FSetByAddrMethod : TInternBrkSetMethod
        FUseForceFlag : Boolean
        FNoSymErr : Boolean
        function BreakSet ( ACmd : TGDBMIDebuggerCommand ; ABreakLoc : String ; ALoc : TInternalBreakLocation ; AClearIfSet : TClearOpt ) : Boolean
        function GetBreakAddr ( ALoc : TInternalBreakLocation ) : TDBGPtr
        function GetBreakFile ( ALoc : TInternalBreakLocation ) : String
        function GetBreakId ( ALoc : TInternalBreakLocation ) : Integer
        function GetBreakLine ( ALoc : TInternalBreakLocation ) : String
        function GetInfoAddr ( ACmd : TGDBMIDebuggerCommand ) : TDBGPtr
        function HasBreakAtAddr ( AnAddr : TDBGPtr ) : Boolean
        function HasBreakWithId ( AnId : Integer ) : Boolean
        procedure InternalSetAddr ( ACmd : TGDBMIDebuggerCommand ; ALoc : TInternalBreakLocation ; AnAddr : TDBGPtr )
        protected
        procedure Clear ( ACmd : TGDBMIDebuggerCommand ; ALoc : TInternalBreakLocation ; ABlock : TBlockOpt = boNone )
        property BreakId [ ALoc : TInternalBreakLocation ] : Integer read GetBreakId
        property BreakAddr [ ALoc : TInternalBreakLocation ] : TDBGPtr read GetBreakAddr
        property BreakFile [ ALoc : TInternalBreakLocation ] : String read GetBreakFile
        property BreakLine [ ALoc : TInternalBreakLocation ] : String read GetBreakLine
        public
        constructor Create ( AName : string )

        procedure SetBoth ( ACmd : TGDBMIDebuggerCommand )
        procedure SetByName ( ACmd : TGDBMIDebuggerCommand )
        procedure SetByAddr ( ACmd : TGDBMIDebuggerCommand ; SetNamedOnFail : Boolean = False )
        procedure SetAtCustomAddr ( ACmd : TGDBMIDebuggerCommand ; AnAddr : TDBGPtr )
        procedure SetAtLineOffs ( ACmd : TGDBMIDebuggerCommand ; AnOffset : integer )
        procedure SetAtFileLine ( ACmd : TGDBMIDebuggerCommand ; AFile , ALine : String )

        procedure Clear ( ACmd : TGDBMIDebuggerCommand )
        function ClearId ( ACmd : TGDBMIDebuggerCommand ; AnId : Integer ) : Boolean
        // a blocked id can not be set, until after the next clear (clear all)
        function ClearAndBlockId ( ACmd : TGDBMIDebuggerCommand ; AnId : Integer ) : Boolean
        function MatchAddr ( AnAddr : TDBGPtr ) : boolean
        function MatchId ( AnId : Integer ) : boolean
        function IsBreakSet : boolean
        function BreakSetCount : Integer
        procedure EnableOrSetByAddr ( ACmd : TGDBMIDebuggerCommand ; SetNamedOnFail : Boolean = False )
        procedure Enable ( ACmd : TGDBMIDebuggerCommand )
        procedure Disable ( ACmd : TGDBMIDebuggerCommand )
        property MainAddrFound : TDBGPtr read FMainAddrFound
        property UseForceFlag : Boolean read FUseForceFlag write FUseForceFlag
        property Enabled : Boolean read FEnabled
        property SetByAddrMethod : TInternBrkSetMethod read FSetByAddrMethod write FSetByAddrMethod

    { TGDBMIInternalAddrBreakPointList }

    TGDBMIInternalAddrBreakPointList = class:
        private
        type
            { TGDBMIInternalAddrBreakPointListEntry }

            TGDBMIInternalAddrBreakPointListEntry = record:
                FAddr : TDBGPtr
                FId : Integer
                FCount : Integer
                FBasePointer : Array of TDBGPtr
                class Operator = ( a , b : TGDBMIInternalAddrBreakPointListEntry ) c : Boolean
                procedure AddBasePointer ( ABp : TDBGPtr )
                function IndexOfBasePointer ( ABp : TDBGPtr ) : integer
                procedure DeleteBasePointer ( AnIndex : Integer )

            { TBPEntryList }

            TBPEntryList = class ( specialize TFPGList < TGDBMIInternalAddrBreakPointListEntry > )
        private
        FList : TBPEntryList
        function IndexOfAddr ( AnAddr : TDBGPtr ) : Integer
        function IndexOfId ( AnId : integer ) : Integer
        procedure RemoveIndex ( ACmd : TGDBMIDebuggerCommand ; AnIndex : Integer )
        function SetBreak ( ACmd : TGDBMIDebuggerCommand ; AnAddr : TDBGPtr ) : Integer; virtual;
        public
        constructor Create
        destructor Destroy; override;
        procedure AddAddr ( ACmd : TGDBMIDebuggerCommand ; AnAddr : TDBGPtr ; ABasePtr : TDBGPtr = 0 )
        procedure RemoveAddr ( ACmd : TGDBMIDebuggerCommand ; AnAddr : TDBGPtr )
        procedure RemoveId ( ACmd : TGDBMIDebuggerCommand ; AnId : Integer )
        procedure RemoveFrameFromId ( ACmd : TGDBMIDebuggerCommand ; AnId : Integer ; ABasePtr : TDBGPtr )
        function IndexOfAddrWithFrame ( AnAddr : TDBGPtr ; ABasePtr : TDBGPtr ) : Integer
        procedure ClearAll ( ACmd : TGDBMIDebuggerCommand )
        function HasBreakId ( AnId : Integer ) : boolean

    { TGDBMIInternalSehFinallyBreakPointList }

    TGDBMIInternalSehFinallyBreakPointList = class ( TGDBMIInternalAddrBreakPointList ):
        private
        function SetBreak ( ACmd : TGDBMIDebuggerCommand ; AnAddr : TDBGPtr ) : Integer; override;

    { TGDBMIWatches }

    TGDBMIDebuggerParentFrameCache = record:
        ThreadId : Integer
        // empty=unknown / '-'=evaluated-no-data
        ParentFPList : Array of record fp , parentfp : string ; end
    PGDBMIDebuggerParentFrameCache = ^ TGDBMIDebuggerParentFrameCache

    TGDBMIWatches = class ( TWatchesSupplier ):
        private
        FCommandList : TList
        FParentFPList : Array of TGDBMIDebuggerParentFrameCache
        FParentFPListChangeStamp : Integer
        procedure DoEvaluationDestroyed ( Sender : TObject )
        protected
        function GetParentFPList ( AThreadId : Integer ) : PGDBMIDebuggerParentFrameCache
        procedure DoStateChange ( const AOldState : TDBGState ); override;
        procedure Changed
        procedure Clear
        function ForceQueuing : Boolean
        procedure InternalRequestData ( AWatchValue : IDbgWatchValueIntf ); override;
        property ParentFPListChangeStamp : Integer read FParentFPListChangeStamp
        public
        constructor Create ( const ADebugger : TDebuggerIntf )
        destructor Destroy; override;

    { TGDBMILocals }

    TGDBMILocals = class ( TLocalsSupplier ):
        private
        FCommandList : TList
        procedure CancelEvaluation; deprecated;
        procedure DoEvaluationDestroyed ( Sender : TObject )
        protected
        procedure CancelAllCommands
        function ForceQueuing : Boolean
        public
        procedure Changed
        constructor Create ( const ADebugger : TDebuggerIntf )
        destructor Destroy; override;
        procedure RequestData ( ALocals : IDbgLocalsListIntf ); override;

    { TGDBMIDebuggerCommandExcludedRoutineSet }

    TGDBMIDebuggerCommandExcludedRoutineSet = class ( TGDBMIDebuggerCommand ):
        private
        FProcSelector : TDbgExeProcSelectorSyncTargetList . TDbgExeProcSelectorListTemplate_Item
        protected
        function DoExecute : Boolean; override;
        public
        constructor Create ( AnOwner : TGDBMIDebuggerBase ; AProcSelector : TDbgExeProcSelectorSyncTargetList . TDbgExeProcSelectorListTemplate_Item )
        property ProcSelector : TDbgExeProcSelectorSyncTargetList . TDbgExeProcSelectorListTemplate_Item read FProcSelector

    { TGDBMIDebuggerCommandExcludedRoutineClearAll }

    TGDBMIDebuggerCommandExcludedRoutineClearAll = class ( TGDBMIDebuggerCommand ):
        protected
        function DoExecute : Boolean; override;

    { TGDBMIDebuggerBase }

    // TODO: inherit from TDebugger direct
    TGDBMIDebuggerBase = class ( TGDBMICmdLineDebugger ):
        private
        FInstructionQueue : TGDBMIDbgInstructionQueue
        FCommandQueue : TGDBMIDebuggerCommandList
        FCurrentCommand : TGDBMIDebuggerCommand
        FCommandQueueExecLock : Integer
        FCommandProcessingLock : Integer

        FMainAddrBreak : TGDBMIInternalBreakPoint
        FPasMainAddrBreak : TGDBMIInternalBreakPoint
        FBreakAtMain : TDBGBreakPoint
        FBreakErrorBreak : TGDBMIInternalBreakPoint
        FRunErrorBreak : TGDBMIInternalBreakPoint
        FExceptionBreak : TGDBMIInternalBreakPoint
        FPopExceptStack , FCatchesBreak , FReRaiseBreak : TGDBMIInternalBreakPoint
        FRtlUnwindExBreak , FFpcSpecificHandler , FFpcSpecificHandlerCallFin : TGDBMIInternalBreakPoint
        // SEH, win64
        FSehFinallyBreaks , FSehCatchesBreaks : TGDBMIInternalAddrBreakPointList
        FPauseWaitState : TGDBMIPauseWaitState
        FStoppedReason : ( srNone , srRaiseExcept , srReRaiseExcept , srPopExceptStack , srCatches , srRtlUnwind , srSehFpcSpecificHndl , srSeh64CallFinally , srSehFinally , srSehCatches )
        FInExecuteCount : Integer
        FInIdle : Boolean
        FRunQueueOnUnlock : Boolean
        FDebuggerFlags : TGDBMIDebuggerFlags
        FSourceNames : TStringListUTF8Fast
        // Objects[] -> TMap[Integer|Integer] -> TDbgPtr
        FInProcessStopped : Boolean
        // paused, but maybe state run
        FCommandNoneMiState : Array [ TGDBMIExecCommandType ] of Boolean
        FCommandAsyncState : Array [ TGDBMIExecCommandType ] of Boolean
        FCurrentCmdIsAsync : Boolean
        FAsyncModeEnabled : Boolean
        FWasDisableLoadSymbolsForLibraries : Boolean
        FMirroredExcludedRoutines : TDbgExeProcSelectorSyncTargetList

        // Internal Current values
        FCurrentStackFrame , FCurrentThreadId : Integer
        // User set values
        FCurrentStackFrameValid , FCurrentThreadIdValid : Boolean
        // Internal (update for every temporary change)
        FCurrentLocation : TDBGLocationRec

        // GDB info (move to ?)
        FGDBVersion : String
        FGDBVersionMajor , FGDBVersionMinor , FGDBVersionRev : Integer
        FGDBFullTarget : String
        FGDBCPU : String
        FGDBPtrSize : integer
        // PointerSize of the GDB-cpu
        FGDBOS : String
        FIsCygWin , FIsUnicodeBuild : Boolean

        // Target info (move to record ?)
        FTargetInfo : TGDBMITargetInfo

        FThreadGroups : TStringList
        FTypeRequestCache : TGDBPTypeRequestCache
        FMaxLineForUnitCache : TStringList

        procedure DoPseudoTerminalRead ( Sender : TObject )
        // Implementation of external functions
        function GDBEnvironment ( const AVariable : String ; const ASet : Boolean ) : Boolean
        function GDBEvaluate ( const AExpression : String ; EvalFlags : TWatcheEvaluateFlags ; ACallback : TDBGEvaluateResultCallback ) : Boolean
        procedure GDBEvaluateCommandCancelled ( Sender : TObject )
        procedure GDBEvaluateCommandExecuted ( Sender : TObject )
        function GDBModify ( const AExpression , ANewValue : String ) : Boolean
        procedure GDBModifyDone ( const {%H-} AResult : TGDBMIExecResult ; const {%H-} ATag : PtrInt )
        function GDBRun : Boolean
        function GDBPause ( const AInternal : Boolean ; const AContinueCmd : Boolean = False ) : Boolean
        function GDBStop : Boolean
        function GDBStepOver : Boolean
        function GDBStepInto : Boolean
        function GDBStepOverInstr : Boolean
        function GDBStepIntoInstr : Boolean
        function GDBStepOut : Boolean
        function GDBStepTo ( const ASource : String ; const ALine : Integer ) : Boolean
        function GDBRunTo ( const ASource : String ; const ALine : Integer ) : Boolean
        function GDBJumpTo ( const {%H-} ASource : String ; const {%H-} ALine : Integer ) : Boolean
        function GDBAttach ( AProcessID : String ; AnAttachToStarter : boolean = False ) : Boolean
        function GDBDetach : Boolean
        function GDBDisassemble ( AAddr : TDbgPtr ; ABackward : Boolean ; out ANextAddr : TDbgPtr ; out ADump , AStatement , AFile : String ; out ALine : Integer ) : Boolean; deprecated;
        function GDBSourceAdress ( const ASource : String ; ALine , {%H-} AColumn : Integer ; out AAddr : TDbgPtr ) : Boolean

        // ---
        procedure ClearSourceInfo
        function FindBreakpoint ( const ABreakpoint : Integer ) : TDBGBreakPoint

        // All ExecuteCommand functions are wrappers for the real (full) implementation
        // ExecuteCommandFull is never called directly
        function ExecuteCommand ( const ACommand : String ; const AValues : array of const ; const AFlags : TGDBMICommandFlags ) : Boolean; overload;
        function ExecuteCommand ( const ACommand : String ; const AValues : array of const ; const AFlags : TGDBMICommandFlags ; var AResult : TGDBMIExecResult ) : Boolean; overload;
        function ExecuteCommandFull ( const ACommand : String ; const AValues : array of const ; const AFlags : TGDBMICommandFlags ; const ACallback : TGDBMICallback ; const ATag : PtrInt ; var AResult : TGDBMIExecResult ) : Boolean; overload;
        procedure RunQueue
        procedure CancelAllQueued
        procedure CancelBeforeRun
        procedure CancelAfterStop
        procedure RunQueueASync
        procedure RemoveRunQueueASync
        procedure DoRunQueueFromASync ( {%H-} Data : PtrInt )
        procedure DoWaitRunningAsync ( Data : PtrInt )
        function StartDebugging ( AContinueCommand : TGDBMIExecCommandType ) : Boolean
        function StartDebugging ( AContinueCommand : TGDBMIExecCommandType ; AValues : array of const ) : Boolean
        function StartDebugging ( AContinueCommand : TGDBMIDebuggerCommand = nil ) : Boolean
        procedure TerminateGDB
        protected
        FNeedStateToIdle , FNeedReset , FWarnedOnInternal : Boolean
        {$IFDEF MSWindows}
        FPauseRequestInThreadID : Cardinal ; {$ENDIF} {$IFDEF DBG_ENABLE_TERMINAL} FPseudoTerminal : TPseudoTerminal
        procedure ProcessWhileWaitForHandles; override;
        function GetPseudoTerminal : TPseudoTerminal; override; {$ENDIF}
        procedure QueueExecuteLock
        procedure QueueExecuteUnlock
        procedure QueueCommand ( const ACommand : TGDBMIDebuggerCommand ; ForceQueue : Boolean = False )
        procedure UnQueueCommand ( const ACommand : TGDBMIDebuggerCommand )

        procedure ClearExcludedRoutines
        procedure UpdateExcludedRoutines ( AForce : Boolean = False )
        function EscapeText ( ATxt : String ; AQuoteType : TGDBMIDebuggerQuoteType ) : String
        function ConvertPathFromGdbToLaz ( APath : string ; UnEscapeBackslash : Boolean = True ) : string
        function ConvertToGDBPath ( APath : string ; ConvType : TConvertToGDBPathType = cgptNone ) : string
        function EncodeCharsetForGDB ( AString : string ; ConvType : TCharsetToGDBType ) : string
        function ChangeFileName : Boolean; override;
        function CreateBreakPoints : TDBGBreakPoints; override;
        function CreateLocals : TLocalsSupplier; override;
        function CreateLineInfo : TDBGLineInfo; override;
        function CreateRegisters : TRegisterSupplier; override;
        function CreateCallStack : TCallStackSupplier; override;
        function CreateDisassembler : TDBGDisassembler; override;
        function CreateWatches : TWatchesSupplier; override;
        function CreateThreads : TThreadsSupplier; override;
        class function GetSupportedCommands : TDBGCommands; override;
        function GetCommands : TDBGCommands; override;
        function GetTargetWidth : Byte; override;
        procedure InterruptTarget; virtual;
        procedure ProcessLineWhileRunning ( const ALine : String ; AnInLogWarning : boolean ; var AHandled , AForceStop : Boolean ; var AStoppedParams : String ; var AResult : TGDBMIExecResult ); virtual;
        function ParseInitialization : Boolean; virtual;
        function CreateCommandInit : TGDBMIDebuggerCommandInitDebugger; virtual;
        function CreateCommandStartDebugging ( AContinueCommand : TGDBMIDebuggerCommand ) : TGDBMIDebuggerCommandStartDebugging; virtual;
        function RequestCommand ( const ACommand : TDBGCommand ; const AParams : array of const ; const ACallback : TMethod ) : Boolean; override;
        property CurrentCmdIsAsync : Boolean read FCurrentCmdIsAsync
        property CurrentCommand : TGDBMIDebuggerCommand read FCurrentCommand

        procedure ClearCommandQueue
        function GetIsIdle : Boolean; override;
        procedure ResetStateToIdle; override;
        procedure DoState ( const OldState : TDBGState ); override;
        procedure DoBeforeState ( const OldState : TDBGState ); override;
        function LineEndPos ( const s : string ; out LineEndLen : integer ) : integer; override;
        procedure DoThreadChanged
        property TargetPID : Integer read FTargetInfo . TargetPID
        property TargetPtrSize : Byte read FTargetInfo . TargetPtrSize
        property TargetFlags : TGDBMITargetFlags read FTargetInfo . TargetFlags write FTargetInfo . TargetFlags
        property PauseWaitState : TGDBMIPauseWaitState read FPauseWaitState
        property DebuggerFlags : TGDBMIDebuggerFlags read FDebuggerFlags
        procedure DoUnknownException ( Sender : TObject ; AnException : Exception )
        procedure DoExcludedRoutinesChanged; override;
        function CanForceBreakPoints : Boolean
        function CheckForInternalError ( ALine , ACurCommandText : String ) : Boolean
        procedure DoNotifyAsync ( Line : String )
        procedure DoDbgBreakpointEvent ( ABreakpoint : TDBGBreakPoint ; ALocation : TDBGLocationRec ; AReason : TGDBMIBreakpointReason ; AOldVal : String = '' ; ANewVal : String = '' )
        procedure AddThreadGroup ( const S : String )
        procedure RemoveThreadGroup ( const {%H-} S : String )
        function ParseLibraryLoaded ( const S : String ) : String
        function ParseLibraryUnLoaded ( const S : String ) : String
        function ParseThread ( const S , EventText : String ) : String

        property CurrentStackFrame : Integer read FCurrentStackFrame
        property CurrentThreadId : Integer read FCurrentThreadId
        property CurrentStackFrameValid : Boolean read FCurrentStackFrameValid
        property CurrentThreadIdValid : Boolean read FCurrentThreadIdValid

        function CreateTypeRequestCache : TGDBPTypeRequestCache; virtual;
        property TypeRequestCache : TGDBPTypeRequestCache read FTypeRequestCache
        property InternalFilename
        public
        // Creates debuggerproperties
        class function CreateProperties : TDebuggerProperties; override;
        class function Caption : String; override;
        class function ExePaths : String; override;
        class function ExeBaseName : String; override;
        class function ExePathsMruGroup : TDebuggerClass; override;
        constructor Create ( const AExternalDebugger : String ); override;
        destructor Destroy; override;
        // Initializes external debugger
        procedure Init; override;
        // Kills external debugger
        procedure Done; override;
        procedure BeginReset; override;
        function GetLocation : TDBGLocationRec; override;
        //LockCommandProcessing is more than just QueueExecuteLock
        //LockCommandProcessing also takes care to run the queue, if unlocked and not already running
        function GetProcessList ( {%H-} AList : TRunningProcessInfoList ) : boolean; override;
        procedure LockCommandProcessing; override;
        procedure UnLockCommandProcessing; override;
        property AsyncModeEnabled : Boolean read FAsyncModeEnabled

        // internal testing
        procedure TestCmd ( const ACommand : String ); override;
        function NeedReset : Boolean; override;

    TGDBMIDebugger = class ( TGDBMIDebuggerBase ):
        private
        {$IFDEF MSWindows}
        FDbgControlProcess : TProcessUTF8
        procedure MaybeStartDebugControl ( Sender : TObject )
        function ReadFromDebugControlProcess ( ATimeOut : Integer = 100 ) : String
        {$ENDIF}
        protected
        function CreateCommandStartDebugging ( AContinueCommand : TGDBMIDebuggerCommand ) : TGDBMIDebuggerCommandStartDebugging; override;
        {$IFDEF MSWindows}
        procedure InterruptTarget; override; {$ENDIF}
        public
        {$IFDEF MSWindows}
        destructor Destroy; override; {$ENDIF}
        class function SupportedFeatures : TDBGFeatures; override;

    {%region       *****  TGDBMINameValueList and Parsers  *****   }

    { TGDBMINameValueBasedList }

    TGDBMINameValueBasedList = class:
        protected
        FNameValueList : TGDBMINameValueList
        procedure PreParse; virtual; abstract;
        public
        constructor Create
        constructor Create ( const AResultValues : String )
        constructor Create ( AResult : TGDBMIExecResult )
        destructor Destroy; override;
        procedure Init ( AResultValues : string )
        procedure Init ( AResult : TGDBMIExecResult )

    { TGDBMIMemoryDumpResultList }

    TGDBMIMemoryDumpResultList = class ( TGDBMINameValueBasedList ):
        private
        FAddr : TDBGPtr
        function GetDWordAtIdx ( Index : Integer ) : Cardinal
        function GetItem ( Index : Integer ) : TPCharWithLen
        function GetItemNum ( Index : Integer ) : Integer
        function GetItemTxt ( Index : Integer ) : string
        function GetQWordAtIdx ( Index : Integer ) : Cardinal
        function GetWordAtIdx ( Index : Integer ) : Cardinal
        protected
        procedure PreParse; override;
        public
        // Expected input format: 1 row with hex values
        function Count : Integer
        property Item [ Index : Integer ] : TPCharWithLen read GetItem
        property ItemTxt [ Index : Integer ] : string read GetItemTxt
        property ItemNum [ Index : Integer ] : Integer read GetItemNum
        property WordAtIdx [ Index : Integer ] : Cardinal read GetWordAtIdx
        property DWordAtIdx [ Index : Integer ] : Cardinal read GetDWordAtIdx
        property QWordAtIdx [ Index : Integer ] : Cardinal read GetQWordAtIdx
        property Addr : TDBGPtr read FAddr
        function AsText ( AStartOffs , ACount : Integer ; AAddrWidth : Integer ) : string
        function AsRawString ( AStartOffs , ACount : Integer ) : RawByteString

    {%endregion    *^^^*  TGDBMINameValueList and Parsers  *^^^*   }

procedure Register

implementation

var
    DBGMI_QUEUE_DEBUG , DBGMI_STRUCT_PARSER , DBG_VERBOSE , DBG_WARNINGS , DBG_DISASSEMBLER , DBG_THREAD_AND_FRAME : PLazLoggerLogGroup

const
    GDBMIBreakPointReasonNames : Array [ TGDBMIBreakpointReason ] of string = ( 'Breakpoint' , 'Watchpoint' , 'Watchpoint (scope)' )

    // ectNone
    // ectContinue,
    // ectRun,
    // ectRunTo,
    // ectStepTo,  // [Source, Line]
    // ectStepOver,
    // ectStepOut,
    // ectStepInto,
    // ectStepOverInstruction,
    // ectStepIntoInstruction,
    // ectReturn      // (step out immediately, skip execution)
    GDBMIExecCommandMap : array [ TGDBMIExecCommandType ] of string = ( '' , '-exec-continue' , '-exec-run' , '-exec-continue' , '-exec-until' , '-exec-next' , '-exec-finish' , '-exec-step' , '-exec-next-instruction' , '-exec-step-instruction' , '-exec-return' )
    // ectNone
    // ectContinue,
    // ectRun,
    // ectRunTo,
    // ectStepTo,  // [Source, Line]
    // ectStepOver,
    // ectStepOut,
    // ectStepInto,
    // ectStepOverInstruction,
    // ectStepIntoInstruction,
    // ectReturn      // (step out immediately, skip execution)
    GDBMIExecCommandMapNoneMI : array [ TGDBMIExecCommandType ] of string = ( '' , 'continue' , 'run' , 'continue' , 'until' , 'next' , 'finish' , 'step' , 'nexti' , 'stepi' , 'return' )

type
    THackDBGType = class ( TGDBType ):

const
    // priorities for commands
    GDCMD_PRIOR_IMMEDIATE = 999
    // run immediate (request without callback)
    GDCMD_PRIOR_LINE_INFO = 100
    // Line info should run asap
    GDCMD_PRIOR_DISASS = 30
    // Run before watches
    GDCMD_PRIOR_USER_ACT = 10
    // set/change/remove brkpoint
    GDCMD_PRIOR_THREAD = 5
    // Run before watches, stack or locals
    GDCMD_PRIOR_STACK = 2
    // Run before watches
    GDCMD_PRIOR_LOCALS = 1
    // Run before watches (also registers etc)

type

    {%region      *****  Locals  *****   }

    { TGDBMIDebuggerCommandLocals }

    TGDBMIDebuggerCommandLocals = class ( TGDBMIDebuggerCommand ):
        private
        FLocals : IDbgLocalsListIntf
        protected
        procedure DoLockQueueExecute; override;
        procedure DoUnLockQueueExecute; override;
        procedure DoLockQueueExecuteForInstr; override;
        procedure DoUnLockQueueExecuteForInstr; override;
        function DoExecute : Boolean; override;
        public
        constructor Create ( AOwner : TGDBMIDebuggerBase ; ALocals : IDbgLocalsListIntf )
        destructor Destroy; override;
        function DebugText : String; override;

    {%endregion   ^^^^^  Locals  ^^^^^   }

    {%region      *****  LineSymbolInfo  *****   }

    { TGDBMIDebuggerCommandLineSymbolInfo }

    TGDBMIDebuggerCommandLineSymbolInfo = class ( TGDBMIDebuggerCommand ):
        private
        FResult : TGDBMIExecResult
        FSource : string
        protected
        function DoExecute : Boolean; override;
        public
        constructor Create ( AOwner : TGDBMIDebuggerBase ; Source : string )
        function DebugText : String; override;
        property Result : TGDBMIExecResult read FResult
        property Source : string read FSource

    { TGDBMILineInfo }

    TGDBMILineInfo = class ( TDBGLineInfo ):
        private
        FSourceIndex : TStringList
        FRequestedSources : TStringList
        FSourceMaps : array of record Source : String ; Map : TMap ; end
        FGetLineSymbolsCmdObj : TGDBMIDebuggerCommandLineSymbolInfo
        procedure DoGetLineSymbolsDestroyed ( Sender : TObject )
        procedure ClearSources
        procedure AddInfo ( const ASource : String ; const AResult : TGDBMIExecResult )
        procedure DoGetLineSymbolsFinished ( Sender : TObject )
        protected
        function GetSource ( const AIndex : integer ) : String; override;
        procedure DoStateChange ( const {%H-} AOldState : TDBGState ); override;
        public
        constructor Create ( const ADebugger : TDebuggerIntf )
        destructor Destroy; override;
        function Count : Integer; override;
        function HasAddress ( const AIndex : Integer ; const ALine : Integer ) : Boolean; override;
        function GetAddress ( const AIndex : Integer ; const ALine : Integer ) : TDbgPtr
        function GetInfo ( {%H-} AAdress : TDbgPtr ; out {%H-} ASource , {%H-} ALine , {%H-} AOffset : Integer ) : Boolean; override;
        function IndexOf ( const ASource : String ) : integer; override;
        procedure Request ( const ASource : String ); override;
        procedure Cancel ( const ASource : String ); override;

    {%endregion   ^^^^^  LineSymbolInfo  ^^^^^   }

    {%region      *****  BreakPoints  *****  }

    { TGDBMIDebuggerCommandBreakPointBase }

    TGDBMIDebuggerCommandBreakPointBase = class ( TGDBMIDebuggerCommand ):
        protected
        function ExecCheckLineInUnit ( ASource : string ; ALine : Integer ) : Boolean
        function ExecBreakDelete ( ABreakId : Integer ) : Boolean
        function ExecBreakEnabled ( ABreakId : Integer ; AnEnabled : Boolean ) : Boolean
        function ExecBreakCondition ( ABreakId : Integer ; AnExpression : string ) : Boolean

    { TGDBMIDebuggerCommandBreakInsert }

    TGDBMIDebuggerCommandBreakInsert = class ( TGDBMIDebuggerCommandBreakPointBase ):
        private
        FKind : TDBGBreakPointKind
        FAddress : TDBGPtr
        FSource : string
        FLine : Integer
        FEnabled : Boolean
        FExpression : string
        FReplaceId : Integer

        FAddr : TDBGPtr
        FBreakID : Integer
        FHitCnt : Integer
        FValid : TValidState
        FBaseValid : TValidState
        // insert-state / without condition or other attribs
        FWatchData : String
        FWatchKind : TDBGWatchPointKind
        FWatchScope : TDBGWatchPointScope
        protected
        function ExecBreakInsert ( out ABreakId , AHitCnt : Integer ; out AnAddr : TDBGPtr ; out APending : Boolean ) : Boolean
        function DoExecute : Boolean; override;
        public
        constructor Create ( AOwner : TGDBMIDebuggerBase ; ASource : string ; ALine : Integer ; AEnabled : Boolean ; AnExpression : string ; AReplaceId : Integer ); overload;
        constructor Create ( AOwner : TGDBMIDebuggerBase ; AAddress : TDBGPtr ; AEnabled : Boolean ; AnExpression : string ; AReplaceId : Integer ); overload;
        constructor Create ( AOwner : TGDBMIDebuggerBase ; AData : string ; AScope : TDBGWatchPointScope ; AKind : TDBGWatchPointKind ; AEnabled : Boolean ; AnExpression : string ; AReplaceId : Integer ); overload;
        function DebugText : String; override;
        property Kind : TDBGBreakPointKind read FKind write FKind
        property Address : TDBGPtr read FAddress write FAddress
        property Source : string read FSource write FSource
        property Line : Integer read FLine write FLine
        property WatchData : String read FWatchData write FWatchData
        property WatchScope : TDBGWatchPointScope read FWatchScope write FWatchScope
        property WatchKind : TDBGWatchPointKind read FWatchKind write FWatchKind
        property Enabled : Boolean read FEnabled write FEnabled
        property Expression : string read FExpression write FExpression
        property ReplaceId : Integer read FReplaceId write FReplaceId
        // result values
        property Addr : TDBGPtr read FAddr
        property BreakID : Integer read FBreakID
        property HitCnt : Integer read FHitCnt
        property Valid : TValidState read FValid

    { TGDBMIDebuggerCommandBreakRemove }

    TGDBMIDebuggerCommandBreakRemove = class ( TGDBMIDebuggerCommandBreakPointBase ):
        private
        FBreakId : Integer
        protected
        function DoExecute : Boolean; override;
        public
        constructor Create ( AOwner : TGDBMIDebuggerBase ; ABreakId : Integer )
        function DebugText : String; override;

    { TGDBMIDebuggerCommandBreakUpdate }

    TGDBMIDebuggerCommandBreakUpdate = class ( TGDBMIDebuggerCommandBreakPointBase ):
        private
        FBreakID : Integer
        FEnabled : Boolean
        FExpression : string
        FUpdateEnabled : Boolean
        FUpdateExpression : Boolean
        FValid : TValidState
        protected
        function DoExecute : Boolean; override;
        public
        constructor Create ( AOwner : TGDBMIDebuggerBase ; ABreakId : Integer )
        constructor Create ( AOwner : TGDBMIDebuggerBase ; ABreakId : Integer ; AnEnabled : Boolean )
        constructor Create ( AOwner : TGDBMIDebuggerBase ; ABreakId : Integer ; AnExpression : string )
        constructor Create ( AOwner : TGDBMIDebuggerBase ; ABreakId : Integer ; AnEnabled : Boolean ; AnExpression : string )
        function DebugText : String; override;
        property UpdateEnabled : Boolean read FUpdateEnabled write FUpdateEnabled
        property UpdateExpression : Boolean read FUpdateExpression write FUpdateExpression
        property Enabled : Boolean read FEnabled write FEnabled
        property Expression : string read FExpression write FExpression

    { TGDBMIBreakPoint       *****  BreakPoints  *****   }

    TGDBMIBreakPointUpdateFlag = ( bufSetBreakPoint , bufEnabled , bufCondition )
    TGDBMIBreakPointUpdateFlags = set of TGDBMIBreakPointUpdateFlag

    TGDBMIBreakPoint = class ( TDBGBreakPoint ):
        private
        FParsedExpression : String
        FCurrentCmd : TGDBMIDebuggerCommandBreakPointBase
        FUpdateFlags : TGDBMIBreakPointUpdateFlags
        FBaseValid : TValidState
        // insert-state / without condition or other attribs
        procedure DoLogExpressionCallback ( Sender : TObject ; ASuccess : Boolean ; ResultText : String ; ResultDBGType : TDBGType )
        procedure SetBreakPoint
        procedure ReleaseBreakPoint
        procedure UpdateProperties ( AFlags : TGDBMIBreakPointUpdateFlags )
        procedure DoCommandDestroyed ( Sender : TObject )
        procedure DoCommandExecuted ( Sender : TObject )
        protected
        FBreakID : Integer
        procedure DoEndUpdate; override;
        procedure DoEnableChange; override;
        procedure DoExpressionChange; override;
        procedure DoStateChange ( const AOldState : TDBGState ); override;
        procedure MakeInvalid
        public
        constructor Create ( ACollection : TCollection ); override;
        destructor Destroy; override;
        procedure DoLogExpression ( const AnExpression : String ); override;
        procedure SetLocation ( const ASource : String ; const ALine : Integer ); override;
        procedure SetWatch ( const AData : String ; const AScope : TDBGWatchPointScope ; const AKind : TDBGWatchPointKind ); override;
        procedure SetAddress ( const AValue : TDBGPtr ); override;

    { TGDBMIBreakPoints }

    TGDBMIBreakPoints = class ( TDBGBreakPoints ):
        protected
        function FindById ( AnId : Integer ) : TGDBMIBreakPoint
    {%endregion   ^^^^^  BreakPoints  ^^^^^   }

    {%region      *****  Register  *****   }

    TGDBMIRegisterSupplier = class

    { TGDBMIDebuggerCommandRegisterUpdate }

    TGDBMIDebuggerCommandRegisterUpdate = class ( TGDBMIDebuggerCommand ):
        private
        FRegisters : TRegisters
        FGDBMIRegSupplier : TGDBMIRegisterSupplier
        protected
        function DoExecute : Boolean; override;
        procedure DoCancel; override;
        public
        constructor Create ( AOwner : TGDBMIDebuggerBase ; AGDBMIRegSupplier : TGDBMIRegisterSupplier ; ARegisters : TRegisters )
        //function DebugText: String; override;
        destructor Destroy; override;

    { TGDBMIRegisterSupplier }

    TGDBMIRegisterSupplier = class ( TRegisterSupplier ):
        private
        FRegNamesCache : TStringArray
        protected
        procedure DoStateChange ( const AOldState : TDBGState ); override;
        public
        procedure Changed
        procedure RequestData ( ARegisters : TRegisters ); override;

    {%endregion   ^^^^^  Register  ^^^^^   }

    {%region      *****  Watches  *****   }

    { TGDBMIDebuggerCommandEvaluate }

    TGDBMIDebuggerCommandEvaluate = class ( TGDBMIDebuggerCommand ):
        private
        FCallback : TDBGEvaluateResultCallback
        FEvalFlags : TWatcheEvaluateFlags
        FExpression : String
        FWatchValue : IDbgWatchValueIntf
        FTextValue : String
        FMemDumpValue : RawByteString
        FAddr : TDBGPtr
        FNumValue : TDBGPtr
        FHasNumValue : ( nvNone , nvUnsigned , nvSigned )
        FTypeInfo : TGDBType
        FValidity : TDebuggerDataState
        FErrorKind : TLzDbgErrorKind
        FTypeInfoAutoDestroy : Boolean
        FLockFlag : Boolean
        function GetTypeInfo : TGDBType
        procedure DoWatchFreed ( Sender : TObject )
        protected
        procedure DoLockQueueExecute; override;
        procedure DoUnLockQueueExecute; override;
        procedure DoLockQueueExecuteForInstr; override;
        procedure DoUnLockQueueExecuteForInstr; override;
        function DoExecute : Boolean; override;
        function SelectContext : Boolean
        procedure UnSelectContext
        public
        constructor Create ( AOwner : TGDBMIDebuggerBase ; AExpression : String )
        constructor Create ( AOwner : TGDBMIDebuggerBase ; AWatchValue : IDbgWatchValueIntf )
        destructor Destroy; override;
        function DebugText : String; override;
        property Expression : String read FExpression
        property EvalFlags : TWatcheEvaluateFlags read FEvalFlags write FEvalFlags
        property TextValue : String read FTextValue
        property TypeInfo : TGDBType read GetTypeInfo
        property TypeInfoAutoDestroy : Boolean read FTypeInfoAutoDestroy write FTypeInfoAutoDestroy
        property Callback : TDBGEvaluateResultCallback read FCallback write FCallback

    {%endregion   ^^^^^  Watches  ^^^^^   }

    {%region      *****  Stack  *****   }

    TGDBMINameValueListArray = array of TGDBMINameValueList

    { TGDBMIDebuggerCommandStack }

    TGDBMIDebuggerCommandStack = class ( TGDBMIDebuggerCommand ):
        private
        procedure DoCallstackFreed ( Sender : TObject )
        protected
        FCallstack : TCallStackBase
        procedure DoLockQueueExecute; override;
        procedure DoUnLockQueueExecute; override;
        procedure DoLockQueueExecuteForInstr; override;
        procedure DoUnLockQueueExecuteForInstr; override;
        public
        constructor Create ( AOwner : TGDBMIDebuggerBase ; ACallstack : TCallStackBase )
        destructor Destroy; override;
        property Callstack : TCallStackBase read FCallstack

    { TGDBMIDebuggerCommandStackFrames }

    TGDBMIDebuggerCommandStackFrames = class ( TGDBMIDebuggerCommandStack ):
        protected
        function DoExecute : Boolean; override;

    { TGDBMIDebuggerCommandStackDepth }

    TGDBMIDebuggerCommandStackDepth = class ( TGDBMIDebuggerCommandStack ):
        private
        FDepth : Integer
        FLimit : Integer
        protected
        function DoExecute : Boolean; override;
        public
        constructor Create ( AOwner : TGDBMIDebuggerBase ; ACallstack : TCallStackBase )
        function DebugText : String; override;
        property Depth : Integer read FDepth
        property Limit : Integer read FLimit write FLimit

    { TGDBMICallStack }

    TGDBMICallStack = class ( TCallStackSupplier ):
        private
        FCommandList : TList
        FDepthEvalCmdObj : TGDBMIDebuggerCommandStackDepth
        FLimitSeen : Integer
        procedure DoDepthCommandExecuted ( Sender : TObject )
        //procedure DoFramesCommandExecuted(Sender: TObject);
        procedure DoCommandDestroyed ( Sender : TObject )
        protected
        procedure Clear
        procedure DoThreadChanged
        public
        constructor Create ( const ADebugger : TDebuggerIntf )
        destructor Destroy; override;
        procedure RequestCount ( ACallstack : TCallStackBase ); override;
        procedure RequestAtLeastCount ( ACallstack : TCallStackBase ; ARequiredMinCount : Integer ); override;
        procedure RequestCurrent ( ACallstack : TCallStackBase ); override;
        procedure RequestEntries ( ACallstack : TCallStackBase ); override;
        procedure UpdateCurrentIndex; override;

    {%endregion   ^^^^^  Stack  ^^^^^   }

    {%region      *****  Disassembler  *****   }

const
    (*  Some values to calculate how many bytes to disassemble for a given amount of lines
      Those values are only guesses *)
    // Max possible len of a statement in byte. Only used for up to 5 lines
    DAssBytesPerCommandMax = 24
    // Maximum alignment between to procedures (for detecion of gaps, after dis-ass with source)
    DAssBytesPerCommandAlign = 16

type

    { TGDBMIDisassembleResultList }

    TGDBMIDisassembleResultList = class ( TGDBMINameValueBasedList ):
        private
        FDbg : TGDBMIDebuggerBase
        FCount : Integer
        FHasSourceInfo : Boolean
        FItems : array of record AsmEntry : TPCharWithLen ; SrcFile : TPCharWithLen ; SrcLine : TPCharWithLen ; ParsedInfo : TDisassemblerEntry ; end
        HasItemPointerList : Boolean
        ItemPointerList : Array of PDisassemblerEntry
        function GetItem ( Index : Integer ) : PDisassemblerEntry
        function GetLastItem : PDisassemblerEntry
        procedure ParseItem ( Index : Integer )
        procedure SetCount ( const AValue : Integer )
        procedure SetItem ( Index : Integer ; const AValue : PDisassemblerEntry )
        procedure SetLastItem ( const AValue : PDisassemblerEntry )
        protected
        procedure PreParse; override;
        public
        property Count : Integer read FCount write SetCount
        property HasSourceInfo : Boolean read FHasSourceInfo
        property Item [ Index : Integer ] : PDisassemblerEntry read GetItem write SetItem
        property LastItem : PDisassemblerEntry read GetLastItem write SetLastItem
        function SortByAddress : Boolean
        public
        // only valid as long a src object exists, and not modified
        constructor Create ( AResult : TGDBMIExecResult ; ADbg : TGDBMIDebuggerBase )
        constructor CreateSubList ( ASource : TGDBMIDisassembleResultList ; AStartIdx , ACount : Integer ; ADbg : TGDBMIDebuggerBase )
        procedure InitSubList ( ASource : TGDBMIDisassembleResultList ; AStartIdx , ACount : Integer )

    { TGDBMIDisassembleResultFunctionIterator }

    TGDBMIDisassembleResultFunctionIterator = class:
        private
        FCurIdx : Integer
        FIndexOfLocateAddress : Integer
        FOffsetOfLocateAddress : Integer
        FIndexOfCounterAddress : Integer
        FList : TGDBMIDisassembleResultList
        FStartedAtIndex : Integer
        FStartIdx , FMaxIdx : Integer
        FLastSubListEndAddr : TDBGPtr
        FAddressToLocate , FAddForLineAfterCounter : TDBGPtr
        FSublistNumber : Integer
        public
        constructor Create ( AList : TGDBMIDisassembleResultList ; AStartIdx : Integer ; ALastSubListEndAddr : TDBGPtr ; AnAddressToLocate , AnAddForLineAfterCounter : TDBGPtr )
        function EOL : Boolean
        function NextSubList ( var AResultList : TGDBMIDisassembleResultList ; ADbg : TGDBMIDebuggerBase ) : Boolean

        // Current SubList
        function IsFirstSubList : Boolean
        function CurrentFixedAddr ( AOffsLimit : Integer ) : TDBGPtr
        // Addr[0] - Offs[0]
        // About the next SubList
        function NextStartAddr : TDBGPtr
        function NextStartOffs : Integer
        // Overall
        function CountLinesAfterCounterAddr : Integer
        // count up to Start of Current SubList

        property CurrentIndex : Integer read FCurIdx
        property NextIndex : Integer read FStartIdx
        property SublistNumber : Integer read FSublistNumber
        // running count of sublists found

        property StartedAtIndex : Integer read FStartedAtIndex
        property IndexOfLocateAddress : Integer read FIndexOfLocateAddress
        property OffsetOfLocateAddress : Integer read FOffsetOfLocateAddress
        property IndexOfCounterAddress : Integer read FIndexOfCounterAddress
        property List : TGDBMIDisassembleResultList read FList

    { TGDBMIDebuggerCommandDisassemble }

    TGDBMIDisAssAddrRange = record:
        FirstAddr , LastAddr : TDBGPtr

    TGDBMIDebuggerCommandDisassemble = class ( TGDBMIDebuggerCommand ):
        private
        FEndAddr : TDbgPtr
        FLinesAfter : Integer
        FLinesBefore : Integer
        FOnProgress : TNotifyEvent
        FStartAddr : TDbgPtr
        FKnownRanges : TDBGDisassemblerEntryMap
        FRangeIterator : TDBGDisassemblerEntryMapIterator
        FMemDumpsNeeded : array of TGDBMIDisAssAddrRange
        procedure DoProgress
        {$ifndef disassemblernestedproc}
        function AdjustToKnowFunctionStart ( var AStartAddr : TDisassemblerAddress ) : Boolean
        function DoDisassembleRange ( AnEntryRanges : TDBGDisassemblerEntryMap ; AFirstAddr , ALastAddr : TDisassemblerAddress ; StopAfterAddress : TDBGPtr ; StopAfterNumLines : Integer ) : Boolean
        function ExecDisassmble ( AStartAddr , AnEndAddr : TDbgPtr ; WithSrc : Boolean ; AResultList : TGDBMIDisassembleResultList = nil ; ACutBeforeEndAddr : Boolean = False ) : TGDBMIDisassembleResultList
        function OnCheckCancel : boolean
        {$endif}
        protected
        function DoExecute : Boolean; override;
        public
        constructor Create ( AOwner : TGDBMIDebuggerBase ; AKnownRanges : TDBGDisassemblerEntryMap ; AStartAddr , AEndAddr : TDbgPtr ; ALinesBefore , ALinesAfter : Integer )
        destructor Destroy; override;
        function DebugText : String; override;
        property StartAddr : TDbgPtr read FStartAddr write FStartAddr
        property EndAddr : TDbgPtr read FEndAddr write FEndAddr
        property LinesBefore : Integer read FLinesBefore write FLinesBefore
        property LinesAfter : Integer read FLinesAfter write FLinesAfter
        property OnProgress : TNotifyEvent read FOnProgress write FOnProgress

    TGDBMIDisassembler = class ( TDBGDisassembler ):
        private
        FDisassembleEvalCmdObj : TGDBMIDebuggerCommandDisassemble
        FLastExecAddr , FCancelledAddr : TDBGPtr
        FIsCancelled : Boolean
        procedure DoDisassembleExecuted ( Sender : TObject )
        procedure DoDisassembleProgress ( Sender : TObject )
        procedure DoDisassembleDestroyed ( Sender : TObject )
        protected
        function PrepareEntries ( AnAddr : TDbgPtr ; ALinesBefore , ALinesAfter : Integer ) : Boolean; override;
        function HandleRangeWithInvalidAddr ( ARange : TDBGDisassemblerEntryRange ; AnAddr : TDbgPtr ; var ALinesBefore , ALinesAfter : Integer ) : boolean; override;
        public
        procedure Clear; override;
        function PrepareRange ( AnAddr : TDbgPtr ; ALinesBefore , ALinesAfter : Integer ) : Boolean; override;

    {%endregion   ^^^^^  Disassembler  ^^^^^   }

    {%region      *****  Threads  *****   }

    { TGDBMIDebuggerCommandThreads }

    TGDBMIDebuggerCommandThreads = class ( TGDBMIDebuggerCommand ):
        private
        FCurrentThreadId : Integer
        FCurrentThreads : TThreads
        FSuccess : Boolean
        FThreads : Array of TThreadEntry
        function GetThread ( AnIndex : Integer ) : TThreadEntry
        protected
        function DoExecute : Boolean; override;
        public
        constructor Create ( AOwner : TGDBMIDebuggerBase )
        //function DebugText: String; override;
        destructor Destroy; override;
        function Count : Integer
        property Threads [ AnIndex : Integer ] : TThreadEntry read GetThread
        property CurrentThreadId : Integer read FCurrentThreadId
        property Success : Boolean read FSuccess
        property CurrentThreads : TThreads read FCurrentThreads write FCurrentThreads

    { TGDBMIThreads }

    TGDBMIThreads = class ( TThreadsSupplier ):
        private
        FGetThreadsCmdObj : TGDBMIDebuggerCommandThreads

        function GetDebugger : TGDBMIDebuggerBase
        procedure ThreadsNeeded
        procedure CancelEvaluation
        procedure DoThreadsDestroyed ( Sender : TObject )
        procedure DoThreadsFinished ( Sender : TObject )
        protected
        property Debugger : TGDBMIDebuggerBase read GetDebugger
        procedure DoCleanAfterPause; override;
        public
        destructor Destroy; override;
        procedure RequestMasterData; override;
        procedure ChangeCurrentThread ( ANewId : Integer ); override;

    {%endregion   ^^^^^  Threads  ^^^^^   }

    { TGDBStringIterator }

    TGDBStringIterator = class:
        protected
        FDataSize : Integer
        FReadPointer : Integer
        FParsableData : String
        public
        constructor Create ( const AParsableData : String )
        function ParseNext ( out ADecomposable : Boolean ; out APayload : String ; out ACharStopper : Char ) : Boolean

    { =========================================================================== }
    { Some win32 stuff }
    { =========================================================================== }
    {$IFdef MSWindows}
var
    DebugBreakAddr : Pointer = nil
    // use our own version. Win9x doesn't support this, so it is a nice check
    _CreateRemoteThread : function ( hProcess : THandle ; lpThreadAttributes : Pointer ; dwStackSize : DWORD ; lpStartAddress : TFNThreadStartRoutine ; lpParameter : Pointer ; dwCreationFlags : DWORD ; var lpThreadId : DWORD ) : THandle
    stdcall = nil

procedure InitWin32:
    var
        hMod : THandle
    // Check if we already are initialized
    if DebugBreakAddr <> nil then:
        Exit

    // normally you would load a lib, but since kernel32 is
    // always loaded we can use this (and we don't have to free it
    hMod := GetModuleHandle ( kernel32 )
    if hMod = 0 then:
        Exit
    //????

    DebugBreakAddr := GetProcAddress ( hMod , 'DebugBreak' )
    Pointer ( _CreateRemoteThread ) := GetProcAddress ( hMod , 'CreateRemoteThread' )
{$ENDIF}

{ =========================================================================== }
{ Helpers }
{ =========================================================================== }

function CpuNameToPtrSize ( const CpuName : String ) : Integer:
    var
        lcCpu : String
    //'x86', 'i386', 'i486', 'i586', 'i686',
    //'ia64', 'x86_64', 'powerpc', aarch64
    //'sparc', 'arm', 'xtensa', 'wasm32'
    Result := 4
    lcCpu := LowerCase ( CpuName )
    if ( lcCpu = 'ia64' ) or ( lcCpu = 'x86_64' ) or ( lcCpu = 'aarch64' ) or ( lcCpu = 'powerpc64' ) or ( lcCpu = 'loongarch64' ) then:
        Result := 8
    if ( lcCpu = 'avr' ) then:
        Result := 2

{ TGDBMIDebuggerGdbEventPropertiesBase }

procedure TGDBMIDebuggerGdbEventPropertiesBase . SetAfterInit ( AValue : TXmlConfStringList ):
    FAfterInit . Assign ( AValue )

procedure TGDBMIDebuggerGdbEventPropertiesBase . Assign ( Source : TPersistent ):
    var
        aSource : TGDBMIDebuggerGdbEventPropertiesBase
    inherited Assign ( Source )
    if Source is TGDBMIDebuggerGdbEventPropertiesBase then:
        aSource := TGDBMIDebuggerGdbEventPropertiesBase ( Source )
        FAfterInit . Assign ( aSource . FAfterInit )

constructor TGDBMIDebuggerGdbEventPropertiesBase . Create:
    FAfterInit := TXmlConfStringList . Create
    inherited Create

destructor TGDBMIDebuggerGdbEventPropertiesBase . Destroy:
    FAfterInit . Free
    inherited Destroy

{ TGDBMIDebuggerProperties }

function TGDBMIDebuggerProperties . GetEventProperties : TGDBMIDebuggerGdbEventProperties:
    Result := TGDBMIDebuggerGdbEventProperties ( InternalEventProperties )

procedure TGDBMIDebuggerProperties . SetEventProperties ( AValue : TGDBMIDebuggerGdbEventProperties ):
    InternalEventProperties . Assign ( AValue )

procedure TGDBMIDebuggerProperties . CreateEventProperties:
    InternalEventProperties := TGDBMIDebuggerGdbEventProperties . Create

{$IFDEF MSWindows}
procedure TGDBMIDebugger . MaybeStartDebugControl ( Sender : TObject ):
    var
        s : String
    s := ExtractFilePath ( ExternalDebugger ) + DirectorySeparator + 'LazGDeBugControl.exe'
    if FDbgControlProcess <> nil then:
        if ( FTargetInfo . TargetPtrSize = SizeOf ( Pointer ) ) or ( FDbgControlProcess . Executable <> s ) then:
            FDbgControlProcess . Terminate ( 0 )
            FreeAndNil ( FDbgControlProcess )

    if ( FTargetInfo . TargetPtrSize = SizeOf ( Pointer ) ) or ( FDbgControlProcess <> nil ) then:
        exit

    if FileExists ( s ) then:

        FDbgControlProcess := TProcessUTF8 . Create ( nil )
        try:
            FDbgControlProcess . Executable := s
            FDbgControlProcess . Options := [ poUsePipes , poNoConsole , poStdErrToOutPut , poNewProcessGroup ]
            FDbgControlProcess . ShowWindow := swoNone
        except:
            FreeAndNil ( FDbgControlProcess )
        if FDbgControlProcess = nil then:
            exit

        try:
            FDbgControlProcess . Execute
        except:
            FDbgControlProcess . Free
            DebugLn ( 'Exception while executing debugger controller' )
    if ( FDbgControlProcess <> nil ) and ( ReadFromDebugControlProcess ( 1500 ) <> 'Ready' ) then:
        FDbgControlProcess . Terminate ( 0 )
        FreeAndNil ( FDbgControlProcess )

function TGDBMIDebugger . ReadFromDebugControlProcess ( ATimeOut : Integer ) : String:
    var
        TotalBytesAvailable : dword
        i : Integer
    Result := ''
    if FDbgControlProcess = nil then:
        exit
    TotalBytesAvailable := 0
    i := 0
    while ( ATimeOut > 0 ) and ( FDbgControlProcess . Running ) do:
        if Windows . PeekNamedPipe ( FDbgControlProcess . Output . Handle , nil , 0 , nil , @ TotalBytesAvailable , nil ) and ( TotalBytesAvailable > 0 ) then:
            break
        sleep ( 20 )
        ATimeOut := ATimeOut - 20
        TotalBytesAvailable := 0
        inc ( i )
        if ( i and 7 ) = 0 then:
            Application . ProcessMessages

    if TotalBytesAvailable > 0 then:
        SetLength ( Result , TotalBytesAvailable + 1 )
        FDbgControlProcess . Output . Read ( Result [ 1 ] , TotalBytesAvailable )
        while ( TotalBytesAvailable > 0 ) and ( Result [ TotalBytesAvailable ] in [ #10 , #13 ] ) do:
            dec ( TotalBytesAvailable )
        SetLength ( Result , TotalBytesAvailable )
    debugln ( DBG_VERBOSE , [ 'ReadFromDebugControlProcess ' , Length ( Result ) , ' ' , Result , ' ' , ATimeOut ] )

procedure TGDBMIDebugger . InterruptTarget:
    var
        s : string
    if ( FDbgControlProcess <> nil ) and ( FDbgControlProcess . Running ) then:
        s := IntToStr ( TargetPID ) + LineEnding
        FDbgControlProcess . Input . Write ( s [ 1 ] , Length ( s ) )
        if ReadFromDebugControlProcess ( 750 ) = 'OK' then:
            exit
        FDbgControlProcess . Terminate ( 0 )
        FreeAndNil ( FDbgControlProcess )
    inherited InterruptTarget

destructor TGDBMIDebugger . Destroy:
    if FDbgControlProcess <> nil then:
        FDbgControlProcess . Terminate ( 0 )
        FreeAndNil ( FDbgControlProcess )
    inherited Destroy
{$ENDIF}

class function TGDBMIDebugger . SupportedFeatures : TDBGFeatures:
    Result := inherited SupportedFeatures
    {$IFDEF linux}
    Result := Result + [ dfAttachToExecStarter ]
    {$ENDIF}

function TGDBMIDebugger . CreateCommandStartDebugging ( AContinueCommand : TGDBMIDebuggerCommand ) : TGDBMIDebuggerCommandStartDebugging:
    Result := inherited CreateCommandStartDebugging ( AContinueCommand )
    {$IFDEF MSWindows}
    Result . OnExecuted := @ MaybeStartDebugControl
    {$ENDIF}

{ TGDBMIDebuggerCommandRegisterUpdate }

function TGDBMIDebuggerCommandRegisterUpdate . DoExecute : Boolean:
    procedure UpdateFormat ( AFormat : TRegisterDisplayFormat ):
        const
            // rdDefault, rdHex, rdBinary, rdOctal, rdDecimal, rdRaw
            FormatChar : array [ TRegisterDisplayFormat ] of string = ( 'N' , 'x' , 't' , 'o' , 'd' , 'r' )
        var
            i , idx : Integer
            Num : QWord
            List , ValList : TGDBMINameValueList
            Item : PGDBMINameValue
            RegVal : TRegisterValue
            RegValObj : TRegisterDisplayValue
            t : String
            NumErr : word
            R : TGDBMIExecResult
        if ( not ExecuteCommand ( '-data-list-register-values %s' , [ FormatChar [ AFormat ] ] , R ) ) or ( R . State = dsError ) then:
            for i := 0 to FRegisters . Count - 1 do:
                if FRegisters [ i ] . DataValidity in [ ddsRequested , ddsEvaluating ] then:
                    FRegisters [ i ] . DataValidity := ddsInvalid
            Exit

        ValList := TGDBMINameValueList . Create ( '' )
        List := TGDBMINameValueList . Create ( R , [ 'register-values' ] )
        for i := 0 to List . Count - 1 do:
            Item := List . Items [ i ]
            ValList . Init ( Item ^ . Name )
            idx := StrToIntDef ( Unquote ( ValList . Values [ 'number' ] ) , - 1 )
            if ( idx < 0 ) or ( idx > High ( FGDBMIRegSupplier . FRegNamesCache ) ) then:
                Continue
            RegVal := FRegisters . EntriesByName [ FGDBMIRegSupplier . FRegNamesCache [ idx ] ]
            if ( RegVal . DataValidity = ddsValid ) and ( RegVal . HasValueFormat [ AFormat ] ) then:
                continue

            t := Unquote ( ValList . Values [ 'value' ] )
            RegValObj := RegVal . ValueObjFormat [ AFormat ]
            if ( AFormat in [ rdDefault , rdRaw ] ) or ( RegValObj . SupportedDispFormats = [ AFormat ] ) then:
                RegValObj . SetAsText ( t )
            Val ( t , Num , NumErr )
            if NumErr <> 0 then:
                RegValObj . SetAsText ( t )
            else:
                RegValObj . SetAsNum ( Num , FTheDebugger . TargetPtrSize )
                RegValObj . AddFormats ( [ rdBinary , rdDecimal , rdOctal , rdHex ] )
            {Has current required disp-format}
            if ( AFormat = RegVal . DisplayFormat ) or RegVal . HasValue then:
                RegVal . DataValidity := ddsValid
        FreeAndNil ( List )
        FreeAndNil ( ValList )

    var
        R : TGDBMIExecResult
        List : TGDBMINameValueList
        i , idx : Integer
        ChangedRegList : TGDBMINameValueList
    Result := True
    if FRegisters . DataValidity = ddsEvaluating then:
        // in process
        exit

    FContext . ThreadContext := ccUseLocal
    FContext . StackContext := ccUseLocal
    FContext . ThreadId := FRegisters . ThreadId
    FContext . StackFrame := FRegisters . StackFrame

    FGDBMIRegSupplier . BeginUpdate
    try:
        if length ( FGDBMIRegSupplier . FRegNamesCache ) = 0 then:
            if ( not ExecuteCommand ( '-data-list-register-names' , R , [ cfNoThreadContext , cfNoStackContext ] ) ) or ( R . State = dsError ) then:
                if FRegisters . DataValidity in [ ddsRequested , ddsEvaluating ] then:
                    FRegisters . DataValidity := ddsInvalid
                exit

            List := TGDBMINameValueList . Create ( R , [ 'register-names' ] )
            SetLength ( FGDBMIRegSupplier . FRegNamesCache , List . Count )
            for i := 0 to List . Count - 1 do:
                FGDBMIRegSupplier . FRegNamesCache [ i ] := UnQuote ( List . GetString ( i ) )
            FreeAndNil ( List )

        for i := 0 to Length ( FGDBMIRegSupplier . FRegNamesCache ) - 1 do:
            if FRegisters . EntriesByName [ FGDBMIRegSupplier . FRegNamesCache [ i ] ] . DataValidity = ddsUnknown then:
                FRegisters . EntriesByName [ FGDBMIRegSupplier . FRegNamesCache [ i ] ] . DataValidity := ddsRequested

        if FRegisters . DataValidity = ddsRequested then:
            ChangedRegList := nil
            // need modified, run before all others
            if ( FRegisters . StackFrame = 0 ) and ExecuteCommand ( '-data-list-changed-registers' , R , [ cfscIgnoreError ] ) and ( R . State <> dsError ) then:
                ChangedRegList := TGDBMINameValueList . Create ( R , [ 'changed-registers' ] )

            // Need all registers
            FRegisters . DataValidity := ddsEvaluating
            UpdateFormat ( rdDefault )

            if ChangedRegList <> nil then:
                for i := 0 to FRegisters . Count - 1 do:
                    FRegisters [ i ] . Modified := False
                for i := 0 to ChangedRegList . Count - 1 do:
                    idx := StrToIntDef ( Unquote ( ChangedRegList . GetString ( i ) ) , - 1 )
                    if ( idx < 0 ) or ( idx > High ( FGDBMIRegSupplier . FRegNamesCache ) ) then:
                        Continue
                    FRegisters . EntriesByName [ FGDBMIRegSupplier . FRegNamesCache [ idx ] ] . Modified := True
                FreeAndNil ( ChangedRegList )

            FRegisters . DataValidity := ddsValid

        // check for individual updates / displayformat
        for i := 0 to FRegisters . Count - 1 do:
            if ( not FRegisters [ i ] . HasValue ) and ( FRegisters [ i ] . DataValidity = ddsRequested ) then:
                UpdateFormat ( FRegisters [ i ] . DisplayFormat )
    finally:
        FGDBMIRegSupplier . EndUpdate

procedure TGDBMIDebuggerCommandRegisterUpdate . DoCancel:
    if FRegisters . DataValidity in [ ddsRequested , ddsEvaluating ] then:
        FRegisters . DataValidity := ddsInvalid
    inherited DoCancel

constructor TGDBMIDebuggerCommandRegisterUpdate . Create ( AOwner : TGDBMIDebuggerBase ; AGDBMIRegSupplier : TGDBMIRegisterSupplier ; ARegisters : TRegisters ):
    inherited Create ( AOwner )
    FGDBMIRegSupplier := AGDBMIRegSupplier
    FRegisters := ARegisters
    FRegisters . AddReference

destructor TGDBMIDebuggerCommandRegisterUpdate . Destroy:
    inherited Destroy
    FRegisters . ReleaseReference

{ TGDBMIRegisterSupplier }

procedure TGDBMIRegisterSupplier . DoStateChange ( const AOldState : TDBGState ):
    if not ( ( AOldState in [ dsPause , dsInternalPause ] ) and ( Debugger . State in [ dsPause , dsInternalPause ] ) ) then:
        SetLength ( FRegNamesCache , 0 )
    inherited DoStateChange ( AOldState )

procedure TGDBMIRegisterSupplier . Changed:
    if CurrentRegistersList <> nil then:
        CurrentRegistersList . Clear

procedure TGDBMIRegisterSupplier . RequestData ( ARegisters : TRegisters ):
    var
        ForceQueue : Boolean
        Cmd : TGDBMIDebuggerCommandRegisterUpdate
    if ( Debugger = nil ) or not ( Debugger . State in [ dsPause , dsStop ] ) then:
        exit

    Cmd := TGDBMIDebuggerCommandRegisterUpdate . Create ( TGDBMIDebuggerBase ( Debugger ) , Self , ARegisters )
    //Cmd.OnExecuted := @DoGetRegisterNamesFinished;
    //Cmd.OnDestroy   := @DoGetRegisterNamesDestroyed;
    Cmd . Priority := GDCMD_PRIOR_LOCALS
    Cmd . Properties := [ dcpCancelOnRun ]
    ForceQueue := ( TGDBMIDebuggerBase ( Debugger ) . FCurrentCommand <> nil ) and ( TGDBMIDebuggerBase ( Debugger ) . FCurrentCommand is TGDBMIDebuggerCommandExecute ) and ( not TGDBMIDebuggerCommandExecute ( TGDBMIDebuggerBase ( Debugger ) . FCurrentCommand ) . NextExecQueued ) and ( Debugger . State <> dsInternalPause )
    TGDBMIDebuggerBase ( Debugger ) . QueueCommand ( Cmd , ForceQueue )

{ TGDBMIDebuggerChangeFilenameBase }

procedure TGDBMIDebuggerChangeFilenameBase . DoResetInternalBreaks:
    FContext . ThreadContext := ccNotRequired
    FContext . StackContext := ccNotRequired

    //Cleanup our own breakpoints
    FTheDebugger . FExceptionBreak . Clear ( Self )
    FTheDebugger . FBreakErrorBreak . Clear ( Self )
    FTheDebugger . FRunErrorBreak . Clear ( Self )
    FTheDebugger . FPopExceptStack . Clear ( Self )
    FTheDebugger . FCatchesBreak . Clear ( Self )
    FTheDebugger . FReRaiseBreak . Clear ( Self )
    FTheDebugger . FRtlUnwindExBreak . Clear ( Self )
    FTheDebugger . FFpcSpecificHandlerCallFin . Clear ( Self )
    FTheDebugger . FFpcSpecificHandler . Clear ( Self )
    FTheDebugger . FSehFinallyBreaks . ClearAll ( Self )
    FTheDebugger . FSehCatchesBreaks . ClearAll ( Self )
    if DebuggerState = dsError then:
        Exit

function TGDBMIDebuggerChangeFilenameBase . DoChangeFilename : Boolean:
    var
        R : TGDBMIExecResult
        S , FileName : String

    procedure SetErrorMsg:
        var
            List : TGDBMINameValueList
        if ( FErrorMsg = '' ) or ( PosI ( 'no such file' , FErrorMsg ) > 0 ) or ( PosI ( 'not exist' , FErrorMsg ) < 0 ) then:
            List := TGDBMINameValueList . Create ( R )
            FErrorMsg := DeleteEscapeChars ( ( List . Values [ 'msg' ] ) )
            List . Free
        Result := False

    Result := False
    FErrorMsg := ''
    FContext . ThreadContext := ccNotRequired
    FContext . StackContext := ccNotRequired

    FileName := FTheDebugger . FileName
    S := FTheDebugger . ConvertToGDBPath ( FileName , cgptExeName )
    Result := ExecuteCommand ( '-file-exec-and-symbols %s' , [ S ] , R )
    if not Result then:
        exit
    {$IFDEF darwin}
    if ( R . State = dsError ) and ( FileName <> '' ) then:
        SetErrorMsg

        S := FTheDebugger . InternalFilename + '/Contents/MacOS/' + ExtractFileNameOnly ( Filename )
        S := FTheDebugger . ConvertToGDBPath ( S , cgptExeName )
        Result := ExecuteCommand ( '-file-exec-and-symbols %s' , [ S ] , R )
        if not Result then:
            exit
    {$ENDIF}
    if ( R . State = dsError ) and ( FileName <> '' ) then:
        SetErrorMsg

        FTheDebugger . InternalFilename := Filename + '.elf'
        S := FTheDebugger . ConvertToGDBPath ( FTheDebugger . FileName , cgptExeName )
        Result := ExecuteCommand ( '-file-exec-and-symbols %s' , [ S ] , R )
        if not Result then:
            exit

    if ( R . State = dsError ) and ( FTheDebugger . FileName <> '' ) then:
        SetErrorMsg
        Exit

function TGDBMIDebuggerChangeFilenameBase . DoSetPascal : Boolean:
    Result := True

    FContext . ThreadContext := ccNotRequired
    FContext . StackContext := ccNotRequired
    // Force setting language
    // Setting extensions dumps GDB (bug #508)
    Result := ExecuteCommand ( '-gdb-set language pascal' , [ ] , [ cfCheckError ] )
    Result := Result and ( DebuggerState <> dsError )
    (*
    ExecuteCommand('-gdb-set extension-language .lpr pascal', False);
    if not FHasSymbols then Exit; // file-exec-and-symbols not allways result in no symbols
    ExecuteCommand('-gdb-set extension-language .lrs pascal', False);
    ExecuteCommand('-gdb-set extension-language .dpr pascal', False);
    ExecuteCommand('-gdb-set extension-language .pas pascal', False);
    ExecuteCommand('-gdb-set extension-language .pp pascal', False);
    ExecuteCommand('-gdb-set extension-language .inc pascal', False);
*)

function TGDBMIDebuggerChangeFilenameBase . DoSetCaseSensitivity : Boolean:
    case TGDBMIDebuggerProperties ( FTheDebugger . GetProperties ) . CaseSensitivity of:
        gdcsSmartOff:
            if ( FTheDebugger . FGDBVersionMajor > 7 ) or ( ( FTheDebugger . FGDBVersionMajor = 7 ) and ( FTheDebugger . FGDBVersionMinor >= 4 ) ) then:
                ExecuteCommand ( '-gdb-set case-sensitive off' , [ ] , [ ] )
        gdcsAlwaysOff:
            ExecuteCommand ( '-gdb-set case-sensitive off' , [ ] , [ ] )
        gdcsAlwaysOn:
            ExecuteCommand ( '-gdb-set case-sensitive on' , [ ] , [ ] )
        gdcsGdbDefault:;
        // do nothing
    Result := true

function TGDBMIDebuggerChangeFilenameBase . DoSetMaxValueMemLimit : Boolean:
    var
        i : Integer
    if ( FTheDebugger . FGDBVersionMajor < 7 ) then:
        exit ( false )
    // available from GDB 7.11
    i := TGDBMIDebuggerProperties ( FTheDebugger . GetProperties ) . GdbValueMemLimit
    if i > 0 then:
        ExecuteCommand ( 'set max-value-size %d' , [ i ] , [ ] )
    else if i = 0 then:
        ExecuteCommand ( 'set max-value-size unlimited' , [ ] , [ ] )
    Result := true

function TGDBMIDebuggerChangeFilenameBase . DoSetAssemblerStyle : Boolean:
    case TGDBMIDebuggerProperties ( FTheDebugger . GetProperties ) . AssemblerStyle of:
        gdasIntel:
            ExecuteCommand ( '-gdb-set disassembly-flavor intel' , [ ] , [ ] )
        gdasATT:
            ExecuteCommand ( '-gdb-set disassembly-flavor att' , [ ] , [ ] )
    Result := true

function TGDBMIDebuggerChangeFilenameBase . DoSetDisableStartupShell : Boolean:
    if TGDBMIDebuggerProperties ( FTheDebugger . GetProperties ) . DisableStartupShell then:
        ExecuteCommand ( 'set startup-with-shell off' , [ ] , [ ] )
    Result := true

{ TGDBMIDbgInstructionQueue }

procedure TGDBMIDbgInstructionQueue . HandleGdbDataBeforeInstruction ( var AData : String ; var SkipData : Boolean ; const TheInstruction : TGDBInstruction ):

    procedure DoConsoleStream ( Line : String ):
        // check for symbol info
        if Pos ( 'no debugging symbols' , Line ) > 0 then:
            Debugger . TargetFlags := Debugger . TargetFlags - [ tfHasSymbols ]
            Debugger . DoDbgEvent ( ecDebugger , etDefault , Format ( gdbmiEventLogNoSymbols , [ Debugger . FileName ] ) )

    procedure DoLogStream ( const Line : String ):
        // check for symbol info
        if Pos ( 'No symbol table is loaded. Use the \"file\" command.' , Line ) > 0 then:
            Debugger . TargetFlags := Debugger . TargetFlags - [ tfHasSymbols ]
            Debugger . DoDbgEvent ( ecDebugger , etDefault , Format ( gdbmiEventLogNoSymbols , [ Debugger . FileName ] ) )

        // check internal error
        Debugger . CheckForInternalError ( Line , TheInstruction . DebugText )

    var
        s : String
    if AData <> '' then:
        case AData [ 1 ] of:
            '~':
                DoConsoleStream ( AData )
            //'@': DoTargetStream(AData);
            '&':
                DoLogStream ( AData )
            //'*': DoExecAsync(AData);
            //'+': DoStatusAsync(AData);
            //'=': DoMsgAsync(AData);

    if not ( tfPidDetectionDone in TGDBMIDebugger ( Debugger ) . FTargetInfo . TargetFlags ) then:
        s := GetPart ( [ 'Switching to process ' ] , [ ' local' , ']' ] , AData , True )
        TGDBMIDebugger ( Debugger ) . FTargetInfo . TargetPID := StrToIntDef ( s , 0 )
        if TGDBMIDebugger ( Debugger ) . FTargetInfo . TargetPID <> 0 then:
            Include ( TGDBMIDebugger ( Debugger ) . FTargetInfo . TargetFlags , tfPidDetectionDone )

    inherited HandleGdbDataBeforeInstruction ( AData , SkipData , TheInstruction )

function TGDBMIDbgInstructionQueue . Debugger : TGDBMIDebuggerBase:
    Result := TGDBMIDebuggerBase ( inherited Debugger )

{ TGDBMIDebuggerInstruction }

function TGDBMIDebuggerInstruction . ProcessInputFromGdb ( const AData : String ) : Boolean:

    function DoResultRecord ( Line : String ; CurRes : Boolean ) : Boolean:
        var
            ResultClass : String
            OldResult : Boolean
        ResultClass := GetPart ( '^' , ',' , Line )

        if Line = '' then:
            if FResultData . Values <> '' then:
                Include ( FResultData . Flags , rfNoMI )
        else:
            FResultData . Values := Line

        OldResult := CurRes
        Result := True
        case StringCase ( ResultClass , [ 'done' , 'running' , 'exit' , 'error' , 'stopped' ] ) of:
            0:
                // done
                ;
            1:
                // running
                FResultData . State := dsRun
            2:
                // exit
                FResultData . State := dsIdle
            3:
                // error
                DebugLn ( DBG_WARNINGS , 'TGDBMIDebuggerBase.ProcessResult Error: ' , Line )
                // todo: implement with values
                if ( pos ( 'msg=' , Line ) > 0 ) and ( pos ( 'not being run' , Line ) > 0 ) then:
                    FResultData . State := dsStop
                else:
                    FResultData . State := dsError
            4:
                FCmd . FGotStopped := True
                //AStoppedParams := Line;
            else:
                //TODO: should that better be dsError ?
                if OldResult and ( FResultData . State in [ dsError , dsStop ] ) and ( copy ( ResultClass , 1 , 6 ) = 'error"' ) then:
                    // Gdb 6.3.5 on Mac, does sometime return a 2nd mis-formatted error line
                    // The line seems truncated, it simply is (note the misplaced quote): ^error"
                    DebugLn ( DBG_WARNINGS , '[WARNING] Debugger: Unknown result class (IGNORING): ' , ResultClass )
                else:
                    Result := False
                    DebugLn ( DBG_WARNINGS , '[WARNING] Debugger: Unknown result class: ' , ResultClass )

    procedure DoConsoleStream ( Line : String ):
        var
            len : Integer
        // Strip surrounding ~" "
        len := Length ( Line ) - 3
        if len < 0 then:
            Exit
        Line := Copy ( Line , 3 , len )
        // strip trailing \n (unless it is escaped \\n)
        if ( len >= 2 ) and ( Line [ len - 1 ] = '\' ) and ( Line [ len ] = 'n' ) then:
            if len = 2 then:
                Line := LineEnding
            else if Line [ len - 2 ] <> '\' then:
                SetLength ( Line , len - 2 )
                Line := Line + LineEnding

        FResultData . Values := FResultData . Values + Line

    procedure DoTargetStream ( const Line : String ):
        DebugLn ( DBG_VERBOSE , '[Debugger] Target output: ' , Line )

    procedure DoLogStream ( const Line : String ):
        //const
        //  LogWarning = '&"warning:"';
        DebugLn ( DBG_VERBOSE , '[Debugger] Log output: ' , Line )
        if Line = '&"kill\n"' then:
            FResultData . State := dsStop
        else if LazStartsText ( '&"Error ' , Line ) then:
            FResultData . State := dsError
        if LazStartsText ( FLogWarnings , Line ) then:
            FInLogWarning := True
        if FInLogWarning then:
            FLogWarnings := FLogWarnings + copy ( Line , 3 , length ( Line ) - 5 ) + LineEnding
        if Line = '&"\n"' then:
            FInLogWarning := False

    procedure DoExecAsync ( Line : String ):
        var
            S : String
            ct : TThreads
            i : Integer
            t : TThreadEntry
        S := GetPart ( [ '*' ] , [ ',' ] , Line )
        if S = 'running' then:
            if ( FCmd . FTheDebugger . Threads . CurrentThreads <> nil ) then:
                ct := FCmd . FTheDebugger . Threads . CurrentThreads
                S := GetPart ( 'thread-id="' , '"' , Line )
                if s = 'all' then:
                    for i := 0 to ct . Count - 1 do:
                        ct [ i ] . ThreadState := dtsRunning
                    // TODO enum?
                else:
                    S := S + ','
                    while s <> '' do:
                        i := StrToIntDef ( GetPart ( '' , ',' , s ) , - 1 )
                        if ( s <> '' ) and ( s [ 1 ] = ',' ) then:
                            delete ( s , 1 , 1 )
                        else:
                            debugln ( DBG_WARNINGS , 'GDBMI: Error parsing threads' )
                            break
                        if i < 0 then:
                            Continue
                        t := ct . EntryById [ i ]
                        if t <> nil then:
                            t . ThreadState := dtsRunning
                        // TODO enum?
                FCmd . FTheDebugger . Threads . Changed

            FCmd . DoDbgEvent ( ecProcess , etProcessStart , Format ( gdbmiEventLogProcessStart , [ FCmd . FTheDebugger . FileName ] ) )
        else if S = 'stopped' then:
            FCmd . FGotStopped := True
            // StoppedParam ??
        else:
            DebugLn ( DBG_WARNINGS , '[WARNING] Debugger: Unexpected async-record: ' , Line )

    procedure DoMsgAsync ( Line : String ):
        FCmd . FTheDebugger . DoNotifyAsync ( Line )

    procedure DoStatusAsync ( const Line : String ):
        DebugLn ( DBG_WARNINGS , '[WARNING] Debugger: Unexpected async-record: ' , Line )

    Result := True
    FFullCmdReply := FFullCmdReply + AData + LineEnding
    if AData = '(gdb) ' then:
        MarkAsSuccess
        exit
    //if (AData = '^exit') and (FCmd = '-gdb-exit') then begin
    //  // no (gdb) expected
    //  MarkAsSuccess;
    //end;

    if AData <> '' then:
        if AData [ 1 ] <> '&' then:
            FInLogWarning := False
        case AData [ 1 ] of:
            '^':
                FHasResult := DoResultRecord ( AData , Result )
            '~':
                DoConsoleStream ( AData )
            '@':
                DoTargetStream ( AData )
            '&':
                DoLogStream ( AData )
            '*':
                DoExecAsync ( AData )
            '+':
                DoStatusAsync ( AData )
            '=':
                DoMsgAsync ( AData )
            else:
                DebugLn ( DBG_WARNINGS , '[WARNING] Debugger: Unknown record: ' , AData )
    {$IFDEF VerboseIDEToDo}
    {$message warning condition should also check end-of-file reached for process output stream}
    {$ENDIF}

procedure TGDBMIDebuggerInstruction . HandleNoGdbRunning:
    if FHasResult and ( Command = '-gdb-exit' ) then:
        // no (gdb) expected
        MarkAsSuccess
    else:
        inherited HandleNoGdbRunning

procedure TGDBMIDebuggerInstruction . HandleReadError:
    if FHasResult and ( Command = '-gdb-exit' ) then:
        // no (gdb) expected
        MarkAsSuccess
    else:
        inherited HandleReadError

procedure TGDBMIDebuggerInstruction . HandleTimeOut:
    if FHasResult and ( Command = '-gdb-exit' ) then:
        // no (gdb) expected
        MarkAsSuccess
    else:
        inherited HandleTimeOut

function TGDBMIDebuggerInstruction . GetTimeOutVerifier : TGDBInstruction:
    if FHasResult and ( Command = '-gdb-exit' ) then:
        Result := nil
    else:
        Result := inherited GetTimeOutVerifier

procedure TGDBMIDebuggerInstruction . Init:
    inherited Init
    FHasResult := False
    FResultData . Values := ''
    FResultData . Flags := [ ]
    FResultData . State := dsNone
    FFullCmdReply := ''
    FLogWarnings := ''
    FInLogWarning := False

{ TGDBMIDebuggerCommandStartBase }

procedure TGDBMIDebuggerCommandStartBase . SetTargetInfo ( const AFileType : String ):
    var
        FoundPtrSize , UseWin64ABI : Boolean
        r : TTargetRegisterIdent
    UseWin64ABI := False
    // assume some defaults
    TargetInfo ^ . TargetPtrSize := GetIntValue ( 'sizeof(%s)' , [ PointerTypeCast ] )
    FoundPtrSize := ( FLastExecResult . State <> dsError ) and ( TargetInfo ^ . TargetPtrSize > 0 )
    if not FoundPtrSize then:
        TargetInfo ^ . TargetPtrSize := 4
    TargetInfo ^ . TargetIsBE := False

    if LeftStr ( AFileType , 4 ) = 'pei-' then:
        TargetInfo ^ . TargetOS := osWindows

    case StringCase ( AFileType , [ 'efi-app-ia32' , 'elf32-i386' , 'pei-i386' , 'elf32-i386-freebsd' , 'elf64-x86-64' , 'pei-x86-64' , 'mach-o-be' , 'mach-o-le' , 'pei-arm-little' , 'pei-arm-big' , 'elf64-littleaarch64' , 'elf64-bigaarch64' , 'elf32-avr' , 'elf64-loongarch' , 'pei-loongarch64' ] , True , False ) of:
        0 .. 3:
            TargetInfo ^ . TargetCPU := 'x86'
        4:
            TargetInfo ^ . TargetCPU := 'x86_64'
        //TODO: should we check, PtrSize must be 8, but what if not?
        5:
            TargetInfo ^ . TargetCPU := 'x86_64'
            //TODO: should we check, PtrSize must be 8, but what if not?
            UseWin64ABI := True
        6:
            //mach-o-be
            TargetInfo ^ . TargetIsBE := True
            if FTheDebugger . FGDBCPU <> '' then:
                TargetInfo ^ . TargetCPU := FTheDebugger . FGDBCPU
            else:
                TargetInfo ^ . TargetCPU := 'powerpc'
            // guess
        7:
            //mach-o-le
            if FoundPtrSize then:
                if FTheDebugger . FGDBPtrSize = TargetInfo ^ . TargetPtrSize then:
                    TargetInfo ^ . TargetCPU := FTheDebugger . FGDBCPU
                else:
                    // guess
                    case TargetInfo ^ . TargetPtrSize of:
                        4:
                            TargetInfo ^ . TargetCPU := 'x86'
                        // guess
                        8:
                            TargetInfo ^ . TargetCPU := 'x86_64'
                        // guess
                        else:
                            TargetInfo ^ . TargetCPU := 'x86'
                        // guess
            else:
                if FTheDebugger . FGDBCPU <> '' then:
                    TargetInfo ^ . TargetCPU := FTheDebugger . FGDBCPU
                else:
                    TargetInfo ^ . TargetCPU := 'x86'
                // guess
        8:
            TargetInfo ^ . TargetCPU := 'arm'
        9:
            TargetInfo ^ . TargetIsBE := True
            TargetInfo ^ . TargetCPU := 'arm'
        10:
            TargetInfo ^ . TargetCPU := 'aarch64'
        11:
            TargetInfo ^ . TargetIsBE := True
            TargetInfo ^ . TargetCPU := 'aarch64'
        12:
            TargetInfo ^ . TargetCPU := 'avr'
        13 , 14:
            TargetInfo ^ . TargetCPU := 'loongarch64'
            TargetInfo ^ . TargetOS := osUnknown
        else:
            // Unknown filetype, use GDB cpu
            DebugLn ( DBG_WARNINGS , '[WARNING] [Debugger.TargetInfo] Unknown FileType: %s, using GDB cpu' , [ AFileType ] )

            TargetInfo ^ . TargetCPU := FTheDebugger . FGDBCPU
            // Todo: check PtrSize and downgrade 64 bit cpu to 32 bit cpu, if required

    if not FoundPtrSize then:
        TargetInfo ^ . TargetPtrSize := CpuNameToPtrSize ( TargetInfo ^ . TargetCPU )

    for r := low ( TTargetRegisterIdent ) to high ( TTargetRegisterIdent ) do:
        TargetInfo ^ . TargetRegisters [ r ] := ''
    case StringCase ( TargetInfo ^ . TargetCPU , [ 'x86' , 'i386' , 'i486' , 'i586' , 'i686' , 'ia64' , 'x86_64' , 'powerpc' , 'powerpc64' , 'sparc' , 'arm' , 'aarch64' , 'avr' ] , True , False ) of:
        0 .. 4:
            // x86
            TargetInfo ^ . TargetRegisters [ r0 ] := '$eax'
            TargetInfo ^ . TargetRegisters [ r1 ] := '$edx'
            TargetInfo ^ . TargetRegisters [ r2 ] := '$ecx'
        5 , 6:
            // ia64, x86_64
            if TargetInfo ^ . TargetPtrSize = 4 then:
                TargetInfo ^ . TargetRegisters [ r0 ] := '$eax'
                TargetInfo ^ . TargetRegisters [ r1 ] := '$edx'
                TargetInfo ^ . TargetRegisters [ r2 ] := '$ecx'
            else if UseWin64ABI then:
                TargetInfo ^ . TargetRegisters [ r0 ] := '$rcx'
                TargetInfo ^ . TargetRegisters [ r1 ] := '$rdx'
                TargetInfo ^ . TargetRegisters [ r2 ] := '$r8'
            else:
                TargetInfo ^ . TargetRegisters [ r0 ] := '$rdi'
                TargetInfo ^ . TargetRegisters [ r1 ] := '$rsi'
                TargetInfo ^ . TargetRegisters [ r2 ] := '$rdx'
        7 , 8:
            // powerpc,powerpc64
            TargetInfo ^ . TargetIsBE := True
            // alltough darwin can start with r2, it seems that all OS start with r3
            //        if UpperCase(FTargetInfo.TargetOS) = 'DARWIN'
            //        then begin
            //          FTargetInfo.TargetRegisters[r0] := '$r2';
            //          FTargetInfo.TargetRegisters[r1] := '$r3';
            //          FTargetInfo.TargetRegisters[r2] := '$r4';
            //        end
            //        else begin
            TargetInfo ^ . TargetRegisters [ r0 ] := '$r3'
            TargetInfo ^ . TargetRegisters [ r1 ] := '$r4'
            TargetInfo ^ . TargetRegisters [ r2 ] := '$r5'
            //        end;
        9:
            // sparc
            TargetInfo ^ . TargetIsBE := True
            TargetInfo ^ . TargetRegisters [ r0 ] := '$g1'
            TargetInfo ^ . TargetRegisters [ r1 ] := '$o0'
            TargetInfo ^ . TargetRegisters [ r2 ] := '$o1'
        10:
            // arm
            TargetInfo ^ . TargetRegisters [ r0 ] := '$r0'
            TargetInfo ^ . TargetRegisters [ r1 ] := '$r1'
            TargetInfo ^ . TargetRegisters [ r2 ] := '$r2'
        11:
            // aarch64
            //TargetInfo^.TargetRegisters[r0] := '$r0';
            //TargetInfo^.TargetRegisters[r1] := '$r1';
            //TargetInfo^.TargetRegisters[r2] := '$r2';
            TargetInfo ^ . TargetRegisters [ r0 ] := '$x0'
            TargetInfo ^ . TargetRegisters [ r1 ] := '$x1'
            TargetInfo ^ . TargetRegisters [ r2 ] := '$x2'
        12:
            // avr
            TargetInfo ^ . TargetRegisters [ r0 ] := '$r24+$r25*256'
            // Not valid for FPC_BREAK_ERROR
            TargetInfo ^ . TargetRegisters [ rBreakErrNo ] := '$r22+$r23*256+$r24*65536+$r25*16777216'
            TargetInfo ^ . TargetRegisters [ r1 ] := '0'
            TargetInfo ^ . TargetRegisters [ r2 ] := '0'
        13 , 14:
            // loongarch64 ... todo
            TargetInfo ^ . TargetRegisters [ r0 ] := ''
            TargetInfo ^ . TargetRegisters [ rBreakErrNo ] := ''
            TargetInfo ^ . TargetRegisters [ r1 ] := ''
            TargetInfo ^ . TargetRegisters [ r2 ] := ''
        else:
            TargetInfo ^ . TargetRegisters [ r0 ] := ''
            TargetInfo ^ . TargetRegisters [ r1 ] := ''
            TargetInfo ^ . TargetRegisters [ r2 ] := ''
            DebugLn ( DBG_WARNINGS , '[WARNING] [Debugger] Unknown target CPU: ' , TargetInfo ^ . TargetCPU )

function TGDBMIDebuggerCommandStartBase . CheckFunction ( const AFunction : String ) : Boolean:
    var
        R : TGDBMIExecResult
        idx : Integer
    ExecuteCommand ( 'info functions %s' , [ AFunction ] , R , [ cfCheckState ] )
    idx := Pos ( AFunction , R . Values )
    if idx <> 0 then:
        // Strip first
        Delete ( R . Values , 1 , idx + Length ( AFunction ) - 1 )
        idx := Pos ( AFunction , R . Values )
    Result := idx <> 0

procedure TGDBMIDebuggerCommandStartBase . RetrieveRegcall:
    var
        R : TGDBMIExecResult
    // Assume it is
    Include ( TargetInfo ^ . TargetFlags , tfRTLUsesRegCall )

    ExecuteCommand ( '-data-evaluate-expression FPC_THREADVAR_RELOCATE_PROC' , R )
    if R . State <> dsError then:
        Exit
    // guessed right

    // next attempt, posibly no symbols, try functions
    if CheckFunction ( 'FPC_CPUINIT' ) then:
        Exit
    // function present --> not 1.0

    // this runerror is only defined for < 1.1 ?
    if not CheckFunction ( '$$_RUNERROR$' ) then:
        Exit

    // We are here in 2 cases
    // 1) there are no symbols at all
    //    We do not have to know the calling convention
    // 2) target is compiled with an earlier version than 1.9.2
    //    params are passes by stack
    Exclude ( TargetInfo ^ . TargetFlags , tfRTLUsesRegCall )

procedure TGDBMIDebuggerCommandStartBase . CheckAvailableTypes:
    var
        HadTimeout : Boolean
        R : TGDBMIExecResult
    // collect timeouts
    HadTimeout := False
    // check whether we need class cast dereference
    R := CheckHasType ( 'TObject' , tfFlagHasTypeObject )
    HadTimeout := HadTimeout and LastExecwasTimeOut
    if R . State <> dsError then:
        if LazStartsText ( 'type = ^TOBJECT' , R . Values ) then:
            include ( TargetInfo ^ . TargetFlags , tfClassIsPointer )
        if PosI ( '_MONITORDATA' , UpperCase ( R . Values ) ) > 1 then:
            include ( TargetInfo ^ . TargetFlags , tfHasMonitorData )
    R := CheckHasType ( 'Exception' , tfFlagHasTypeException )
    HadTimeout := HadTimeout and LastExecwasTimeOut
    if R . State <> dsError then:
        if LazStartsStr ( 'type = ^Exception' , R . Values ) then:
            include ( TargetInfo ^ . TargetFlags , tfFlagMaybeDwarf3 )
        if LazStartsText ( 'type = ^EXCEPTION' , R . Values ) then:
            include ( TargetInfo ^ . TargetFlags , tfExceptionIsPointer )
    if FTheDebugger . FGDBVersionMajor < 10 then:
        // causes internal error in gdb 10  // Maybe use dfIgnoreInternalError
        CheckHasType ( 'Shortstring' , tfFlagHasTypeShortstring )
        HadTimeout := HadTimeout and LastExecwasTimeOut
    //CheckHasType('PShortstring', tfFlagHasTypePShortString);
    //HadTimeout := HadTimeout and LastExecwasTimeOut;
    CheckHasType ( 'pointer' , tfFlagHasTypePointer )
    HadTimeout := HadTimeout and LastExecwasTimeOut
    CheckHasType ( 'byte' , tfFlagHasTypeByte )
    HadTimeout := HadTimeout and LastExecwasTimeOut
    //CheckHasType('char', tfFlagHasTypeChar);
    //HadTimeout := HadTimeout and LastExecwasTimeOut;

    if HadTimeout then:
        DoTimeoutFeedback

procedure TGDBMIDebuggerCommandStartBase . CommonInit:
    var
        i : TGDBMIExecCommandType
    for i := low ( TGDBMIExecCommandType ) to high ( TGDBMIExecCommandType ) do:
        FTheDebugger . FCommandAsyncState [ i ] := True
        FTheDebugger . FCommandNoneMiState [ i ] := DebuggerProperties . UseNoneMiRunCommands = gdnmAlways
    FTheDebugger . FCurrentCmdIsAsync := False
    ExecuteCommand ( 'set print elements %d' , [ TGDBMIDebuggerPropertiesBase ( FTheDebugger . GetProperties ) . MaxDisplayLengthForString ] , [ ] )

    if DebuggerProperties . DisableLoadSymbolsForLibraries then:
        ExecuteCommand ( 'set auto-solib-add off' , [ cfscIgnoreState , cfscIgnoreError ] )
        FTheDebugger . FWasDisableLoadSymbolsForLibraries := True
    else:
        // Only unset, if it was set due to this property
        if FTheDebugger . FWasDisableLoadSymbolsForLibraries then:
            ExecuteCommand ( 'set auto-solib-add on' , [ cfscIgnoreState , cfscIgnoreError ] )
        FTheDebugger . FWasDisableLoadSymbolsForLibraries := False

procedure TGDBMIDebuggerCommandStartBase . DetectTargetPid ( InAttach : Boolean ):
    var
        R : TGDBMIExecResult
        s : String
        List : TGDBMINameValueList
    if ( TargetInfo ^ . TargetPID <> 0 ) or ( tfPidDetectionDone in TargetInfo ^ . TargetFlags ) then:
        exit

    Include ( TargetInfo ^ . TargetFlags , tfPidDetectionDone )
    (* PID via "info program"

       Somme linux, gdb 7.1
         ~"\tUsing the running image of child Thread 0xb7fd8820 (LWP 2125).\n"

       On FreeBSD LWP may differ from PID
       FreeBSD 9.0 GDB 6.1 (modified ?, supplied by FreeBSD)
       PID is not equal to LWP.
         Using the running image of child Thread 807407400 (LWP 100229/project1).

       Win GDB 7.4
         ~"\tUsing the running image of child Thread 8876.0x21c0.\n"
*)
    if not InAttach then:
        // "info program" may crash after attach
        if ExecuteCommand ( 'info program' , [ ] , R , [ cfCheckState ] ) then:
            s := GetPart ( [ 'child process ' , 'child thread ' , 'lwp ' ] , [ ' ' , '.' , ')' ] , R . Values , True )
            TargetInfo ^ . TargetPID := StrToIntDef ( s , 0 )
            if TargetInfo ^ . TargetPID <> 0 then:
                exit

    // apple
    if ExecuteCommand ( 'info pid' , [ ] , R , [ cfCheckState ] ) and ( R . State <> dsError ) then:
        List := TGDBMINameValueList . Create ( R )
        TargetInfo ^ . TargetPID := StrToIntDef ( List . Values [ 'process-id' ] , 0 )
        List . Free
        if TargetInfo ^ . TargetPID <> 0 then:
            exit

    if not InAttach then:
        // gdb server
        if ExecuteCommand ( 'info proc' , [ ] , R , [ cfCheckState ] ) and ( R . State <> dsError ) then:
            s := GetPart ( [ 'process ' ] , [ #10 , #13#10 ] , R . Values , True )
            TargetInfo ^ . TargetPID := StrToIntDef ( s , 0 )
            if TargetInfo ^ . TargetPID <> 0 then:
                exit

    // apple / MacPort 7.1 / 32 bit dwarf
    if ExecuteCommand ( 'info threads' , [ ] , R , [ cfCheckState ] ) and ( R . State <> dsError ) then:
        s := GetPart ( [ 'of process ' ] , [ ' ' ] , R . Values , True )
        TargetInfo ^ . TargetPID := StrToIntDef ( s , 0 )
        if TargetInfo ^ . TargetPID <> 0 then:
            exit

        // returned by gdb server (maybe others)
        s := GetPart ( [ 'Thread ' ] , [ ' ' , '.' ] , R . Values , True )
        TargetInfo ^ . TargetPID := StrToIntDef ( s , 0 )
        if TargetInfo ^ . TargetPID <> 0 then:
            exit

    // no PID found
    if not InAttach then:
        SetDebuggerErrorState ( Format ( gdbmiCommandStartMainRunNoPIDError , [ LineEnding ] ) )

{ TGDBMIDebuggerCommandExecuteBase }

function TGDBMIDebuggerCommandExecuteBase . ProcessRunning ( out AStoppedParams : String ; out AResult : TGDBMIExecResult ; ATimeOut : Integer ) : Boolean:
    var
        InLogWarning , ForceStop : Boolean

    function DoExecAsync ( var Line : String ) : Boolean:
        var
            S : String
            i : Integer
            ct : TThreads
            t : TThreadEntry
        Result := False
        S := GetPart ( '*' , ',' , Line )
        case StringCase ( S , [ 'stopped' , 'started' , 'disappeared' , 'running' ] ) of:
            0:
                // stopped
                AStoppedParams := Line
                FGotStopped := True
            1:;
            // Known, but undocumented classes
            2:
                FGotStopped := True
            3:
                // running,thread-id="1"  // running,thread-id="all"
                if ( FTheDebugger . Threads . CurrentThreads <> nil ) then:
                    ct := FTheDebugger . Threads . CurrentThreads
                    S := GetPart ( 'thread-id="' , '"' , Line )
                    if s = 'all' then:
                        for i := 0 to ct . Count - 1 do:
                            ct [ i ] . ThreadState := dtsRunning
                        // TODO enum?
                    else:
                        S := S + ','
                        while s <> '' do:
                            i := StrToIntDef ( GetPart ( '' , ',' , s ) , - 1 )
                            if ( s <> '' ) and ( s [ 1 ] = ',' ) then:
                                delete ( s , 1 , 1 )
                            else:
                                debugln ( DBG_WARNINGS , 'GDBMI: Error parsing threads' )
                                break
                            if i < 0 then:
                                Continue
                            t := ct . EntryById [ i ]
                            if t <> nil then:
                                t . ThreadState := dtsRunning
                            // TODO enum?
                    FTheDebugger . Threads . Changed
            else:
                // Assume targetoutput, strip char and continue
                DebugLn ( DBG_VERBOSE , '[DBGTGT] *' )
                Line := S + Line
                Result := True

    procedure DoMsgAsync ( var Line : String ):
        FTheDebugger . DoNotifyAsync ( Line )

    procedure DoStatusAsync ( const Line : String ):
        DebugLn ( DBG_VERBOSE , '[Debugger] Status output: ' , Line )

    procedure DoResultRecord ( Line : String ):
        var
            ResultClass : String
        DebugLn ( DBG_WARNINGS , '[WARNING] Debugger: unexpected result-record: ' , Line )

        ResultClass := GetPart ( '^' , ',' , Line )
        if Line = '' then:
            if AResult . Values <> '' then:
                Include ( AResult . Flags , rfNoMI )
        else:
            AResult . Values := Line

        //Result := True;
        case StringCase ( ResultClass , [ 'done' , 'running' , 'exit' , 'error' ] ) of:
            0:
                // done
                AResult . State := dsIdle
                // just indicate a ressult <> dsNone
            1:
                // running
                AResult . State := dsRun
            2:
                // exit
                AResult . State := dsIdle
            3:
                // error
                DebugLn ( DBG_WARNINGS , 'TGDBMIDebuggerBase.ProcessRunning Error: ' , Line )
                // todo: implement with values
                if ( pos ( 'msg=' , Line ) > 0 ) and ( pos ( 'not being run' , Line ) > 0 ) then:
                    AResult . State := dsStop
                else:
                    AResult . State := dsError
            else:
                //TODO: should that better be dsError ?
                //Result := False;
                AResult . State := dsIdle
                // just indicate a ressult <> dsNone
                DebugLn ( DBG_WARNINGS , '[WARNING] Debugger: Unknown result class: ' , ResultClass )

    procedure DoConsoleStream ( const Line : String ):
        DebugLn ( DBG_VERBOSE , '[Debugger] Console output: ' , Line )

    procedure DoTargetStream ( const Line : String ):
        DebugLn ( DBG_VERBOSE , '[Debugger] Target output: ' , Line )

    procedure DoLogStream ( const Line : String ):
        var
            Warning : String
        DebugLn ( DBG_VERBOSE , '[Debugger] Log output: ' , Line )
        Warning := Line
        if LazStartsStr ( '&"' , Warning ) then:
            Delete ( Warning , 1 , 2 )
        if LazEndsStr ( '\n"' , Warning ) then:
            SetLength ( Warning , Length ( Warning ) - 3 )
        if InLogWarning then:
            Warning := MakePrintable ( UnEscapeBackslashed ( Trim ( Warning ) , [ uefOctal , uefTab , uefNewLine ] ) )
            DoDbgEvent ( ecOutput , etOutputDebugString , Format ( gdbmiEventLogDebugOutput , [ Warning ] ) )
        if InLogWarning then:
            FLogWarnings := FLogWarnings + Warning + LineEnding

        if FTheDebugger . CheckForInternalError ( Line , '' ) then:
            AResult . State := dsStop
            ForceStop := True

        (*
<< TCmdLineDebugger.ReadLn "&"Warning:\n""
  << TCmdLineDebugger.ReadLn "&"Cannot insert breakpoint 11.\n""
  << TCmdLineDebugger.ReadLn "&"Error accessing memory address 0x760: Input/output error.\n""
  << TCmdLineDebugger.ReadLn "&"\n""


  << TCmdLineDebugger.ReadLn "&"warning: Bad debug information detected: Attempt to read 592 bytes from registers.\n""
  << TCmdLineDebugger.ReadLn "^done,stack-args=[frame={level="5",args=[{name="ADDR",value="131"},{name="FUNC",value="']A'#0#131#0#0#0'l'#248#202#7#156#248#202#7#132#245#202#7#140#245#202#7'2kA'#0#6#2#0#0#27#0#0#0'#'#0#0#0'#'#0#0#0" ..(493).. ",{name="PTEXT",value="<value optimized out>"}]},frame={level="8",args=[]},frame={level="9",args=[]}]"

*)

    procedure CheckMultiLineLogWarning ( const Line : String ; var AInLogWarning : Boolean ):
        const
            LogWarning = 'warning:'
        var
            i : Integer
        if ( Line = '' ) or ( Line [ 1 ] <> '&' ) then:
            InLogWarning := False
        if Length ( Line ) < Length ( LogWarning ) then:
            exit

        i := 1
        if ( Line [ 1 ] = '&' ) and ( Line [ 2 ] = '"' ) then:
            i := 3
        if LowerCase ( Copy ( Line , i , Length ( LogWarning ) ) ) = LogWarning then:
            AInLogWarning := True
        //Delete(Line, 1, Length(LogWarning));

        if Line = '&"\n"' then:
            InLogWarning := False

    var
        S , s2 : String
        idx : Integer
        {$IFDEF DBG_ASYNC_WAIT}
        GotPrompt : integer
        {$ENDIF}
        LineHandled : Boolean
    {$IFDEF DBG_ASYNC_WAIT}
    GotPrompt := 0
    {$ENDIF}
    Result := True
    ForceStop := False
    AResult . State := dsNone
    InLogWarning := False
    FGotStopped := False
    FLogWarnings := ''
    AStoppedParams := ''
    while FTheDebugger . DebugProcessRunning and not ( FTheDebugger . State in [ dsError , dsDestroying ] ) do:
        if ATimeOut > 0 then:
            S := FTheDebugger . ReadLine ( ATimeOut )
            if FTheDebugger . ReadLineTimedOut then:
                {$IFDEF DBG_ASYNC_WAIT}
                if GotPrompt = 0 then:
                    {$ENDIF}
                    FProcessResultTimedOut := True
                    break
                    {$IFDEF DBG_ASYNC_WAIT}
                {$ENDIF}
        else:
            S := FTheDebugger . ReadLine ( 50 )

        {$IFDEF DBG_ASYNC_WAIT}
        if GotPrompt > 0 then:
            inc ( GotPrompt )
            if ( GotPrompt > 15 ) or FGotStopped or FDidKillNow then:
                break
            if ( GotPrompt > 5 ) and ( S = '' ) then:
                break
        {$ENDIF}

        if ( S = '(gdb) ' ) or ( ( S = '' ) and FDidKillNow ) then:
            {$IFDEF DBG_ASYNC_WAIT}
            begin:
                if ( not FGotStopped ) and ( not FDidKillNow ) and ( GotPrompt = 0 ) then:
                    GotPrompt := 1
                else:
                    break
            {$ELSE}
            Break
            {$ENDIF}

        while S <> '' do:
            CheckMultiLineLogWarning ( S , InLogWarning )

            LineHandled := False
            FTheDebugger . ProcessLineWhileRunning ( S , InLogWarning , LineHandled , ForceStop , AStoppedParams , AResult )
            if not LineHandled then:
                case S [ 1 ] of:
                    '^':
                        DoResultRecord ( S )
                    '~':
                        DoConsoleStream ( S )
                    '@':
                        DoTargetStream ( S )
                    '&':
                        DoLogStream ( S )
                    '*':
                        if DoExecAsync ( S ) then:
                            Continue
                    '+':
                        DoStatusAsync ( S )
                    '=':
                        DoMsgAsync ( S )
                    else:
                        // since target output isn't prefixed (yet?)
                        // one of our known commands could be part of it.
                        idx := Pos ( '*stopped' , S )
                        if idx > 0 then:
                            DebugLn ( DBG_VERBOSE , '[DBGTGT] ' , Copy ( S , 1 , idx - 1 ) )
                            Delete ( S , 1 , idx - 1 )
                            FGotStopped := True
                            Continue
                        else:
                            // normal target output
                            DebugLn ( DBG_VERBOSE , '[DBGTGT] ' , S )

            if not ( tfPidDetectionDone in FTheDebugger . FTargetInfo . TargetFlags ) then:
                s2 := GetPart ( [ 'Switching to process ' ] , [ ' local' , ']' ] , S , True )
                FTheDebugger . FTargetInfo . TargetPID := StrToIntDef ( s2 , 0 )
                if FTheDebugger . FTargetInfo . TargetPID <> 0 then:
                    Include ( FTheDebugger . FTargetInfo . TargetFlags , tfPidDetectionDone )
            Break

        if ForceStop or ( FTheDebugger . FAsyncModeEnabled and FGotStopped ) then:
            // There should not be a "(gdb) ",
            // but some versions print it, as they run none async, after accepting "run &"
            S := FTheDebugger . ReadLine ( True , 50 )
            if FTheDebugger . ReadLineTimedOut then:
                break
            if ( S = '(gdb) ' ) then:
                FTheDebugger . ReadLine ( 50 )
                // read the extra "(gdb) "
                break
            // since no command was sent, we can loop

function TGDBMIDebuggerCommandExecuteBase . ParseBreakInsertError ( var AText : String ; out AnId : Integer ) : Boolean:
    const
        BreaKErrMsg = 'not insert breakpoint '
        WatchErrMsg = 'not insert hardware watchpoint '
    var
        i , i2 , j : Integer
    Result := False
    AnId := - 1

    i := pos ( BreaKErrMsg , AText )
    if i > 0 then:
        j := i + length ( BreaKErrMsg )
    i2 := pos ( WatchErrMsg , AText )
    if ( i2 > 0 ) and ( ( i2 < i ) or ( i < 1 ) ) then:
        i := i2
        j := i + length ( WatchErrMsg )

    if i <= 0 then:
        exit

    i2 := j
    while ( i2 <= length ( AText ) ) and ( AText [ i2 ] in [ '0' .. '9' ] ) do:
        inc ( i2 )
    if i2 > j then:
        AnId := StrToIntDef ( copy ( AText , j , i2 - j ) , - 1 )

    Delete ( AText , i , i2 - i )
    Result := True

function TGDBMIDebuggerCommandExecuteBase . ProcessStopped ( const AParams : String ; const AIgnoreSigIntState : Boolean ) : Boolean:
    Result := False

constructor TGDBMIDebuggerCommandExecuteBase . Create ( AOwner : TGDBMIDebuggerBase ):
    FCanKillNow := False
    inherited Create ( AOwner )

function TGDBMIDebuggerCommandExecuteBase . KillNow : Boolean:
    var
        StoppedParams : String
        R : TGDBMIExecResult
    Result := False
    if not FCanKillNow then:
        exit
    // only here, if we are in ProcessRunning
    FDidKillNow := True
    // interrupt current ProcessRunning
    FCanKillNow := False
    // Do not allow to re-enter

    FTheDebugger . GDBPause ( True )
    FTheDebugger . CancelAllQueued
    // before ProcessStopped
    FDidKillNow := False
    // allow  ProcessRunning
    Result := ProcessRunning ( StoppedParams , R , 1500 )
    if ProcessResultTimedOut then:
        // the outer Processrunning should stop, due to process no longer running
        FDidKillNow := True
        FTheDebugger . TerminateGDB
        FTheDebugger . FNeedReset := True
        SetDebuggerState ( dsStop )
        //FTheDebugger.CancelAllQueued;  // stop queued new cmd
        Result := True
        exit
    FDidKillNow := True
    if StoppedParams <> '' then:
        ProcessStopped ( StoppedParams , FTheDebugger . PauseWaitState in [ pwsInternal , pwsInternalCont ] )
    FTheDebugger . FPauseWaitState := pwsNone

    ExecuteCommand ( 'kill' , [ cfNoThreadContext ] , 1500 )
    FTheDebugger . FCurrentStackFrameValid := False
    FTheDebugger . FCurrentThreadIdValid := False
    Result := ExecuteCommand ( 'info program' , R , [ cfNoThreadContext ] , 1500 )
    Result := Result and ( Pos ( 'not being run' , R . Values ) > 0 )
    if Result then:
        SetDebuggerState ( dsStop )

    // Now give the ProcessRunning in the current DoExecute something
    //FTheDebugger.SendCmdLn('print 1');

function TGDBMIDebuggerBase . ConvertToGDBPath ( APath : string ; ConvType : TConvertToGDBPathType = cgptNone ) : string:
    // GDB wants forward slashes in its filenames, even on win32.
    var
        esc : TGDBMIDebuggerFilenameEncoding
    // no need to process empty filename
    Result := APath
    if Result = '' then:
        exit

    case ConvType of:
        cgptNone:
            Result := EncodeCharsetForGDB ( APath , cctUnknown )
        cgptCurDir:
            Result := EncodeCharsetForGDB ( APath , cctCurDirPath )
        cgptExeName:
            Result := EncodeCharsetForGDB ( APath , cctExeArgs )
        else:
            Result := EncodeCharsetForGDB ( APath , cctUnknown )

    case ConvType of:
        cgptNone:
            esc := gdfeNone
        cgptCurDir:
            esc := TGDBMIDebuggerPropertiesBase ( GetProperties ) . FEncodeCurrentDirPath
            //TODO: check FGDBOS
            //Unix/Windows can use gdfeEscSpace, but work without too;
            {$IFDEF darwin}
            if esc = gdfeDefault then:
                if ( FGDBVersionMajor >= 7 ) and ( FGDBVersionMinor >= 0 ) then:
                    esc := gdfeNone
                else:
                    esc := gdfeQuote
            {$ELSE}
            if esc = gdfeDefault then:
                esc := gdfeNone
            {$ENDIF}
        cgptExeName:
            esc := TGDBMIDebuggerPropertiesBase ( GetProperties ) . FEncodeExeFileName
            //Unix/Windows can use gdfeEscSpace, but work without too;
            {$IFDEF darwin}
            if esc = gdfeDefault then:
                if ( FGDBVersionMajor >= 7 ) and ( FGDBVersionMinor >= 0 ) then:
                    esc := gdfeNone
                else:
                    esc := gdfeEscSpace
            {$ELSE}
            if esc = gdfeDefault then:
                esc := gdfeNone
            {$ENDIF}

    {$PUSH}
    {$WARNINGS off}
    if DirectorySeparator <> '/' then:
        Result := StringReplace ( Result , DirectorySeparator , '/' , [ rfReplaceAll ] )
    {$POP}
    if esc = gdfeEscSpace then:
        Result := StringReplace ( Result , ' ' , '\ ' , [ rfReplaceAll ] )
    if esc = gdfeQuote then:
        Result := '\"' + Result + '\"'
    Result := '"' + Result + '"'

function TGDBMIDebuggerBase . EncodeCharsetForGDB ( AString : string ; ConvType : TCharsetToGDBType ) : string:
    var
        ct : TGDBMIDebuggerCharsetEncoding
    ct := gdceDefault
    case ConvType of:
        cctEnv:
            ct := TGDBMIDebuggerPropertiesBase ( GetProperties ) . EncodingForEnvironment
        cctExeArgs:
            ct := TGDBMIDebuggerPropertiesBase ( GetProperties ) . EncodingForExeArgs
        cctExeFileName:
            ct := TGDBMIDebuggerPropertiesBase ( GetProperties ) . EncodingForExeFileName
        cctCurDirPath:
            ct := TGDBMIDebuggerPropertiesBase ( GetProperties ) . EncodingForCurrentDirPath

    if ct = gdceDefault then:
        {$IFDEF WINDOWS}
        if FIsCygWin or FIsUnicodeBuild then:
            ct := gdceUtf8
        else:
            ct := gdceLocale
        {$ELSE}
        ct := gdceUtf8
        {$ENDIF}

    case ct of:
        gdceDefault:
            Result := AString
        gdceLocale:
            Result := UTF8ToWinCP ( AString )
        gdceUtf8:
            Result := AString

{ TGDBMIDebuggerCommandChangeFilename }

function TGDBMIDebuggerCommandChangeFilename . DoExecute : Boolean:
    Result := True
    DoResetInternalBreaks
    FSuccess := DoChangeFilename

constructor TGDBMIDebuggerCommandChangeFilename . Create ( AOwner : TGDBMIDebuggerBase ; AFileName : String ):
    FFileName := AFileName
    inherited Create ( AOwner )

{ TGDBMIDebuggerCommandInitDebugger }

function TGDBMIDebuggerCommandInitDebugger . DoSetInternalError : Boolean:
    if ( FTheDebugger . FGDBVersionMajor < 7 ) then:
        exit ( false )
    // available from GDB 7.0
    // On w32, it has no effect until GDB 7.7
    ExecuteCommand ( 'maint set internal-error quit no' , [ ] , [ ] )
    ExecuteCommand ( 'maint set internal-error corefile no' , [ ] , [ ] )
    ExecuteCommand ( 'maint set internal-warning quit no' , [ ] , [ ] )
    ExecuteCommand ( 'maint set internal-warning corefile no' , [ ] , [ ] )
    // available from GDB 7.9
    ExecuteCommand ( 'maint set demangler-warning quit no' , [ ] , [ ] )
    ExecuteCommand ( 'maint set demangler-warning corefile no' , [ ] , [ ] )
    Result := true

function TGDBMIDebuggerCommandInitDebugger . DoExecute : Boolean:
    function StoreGdbVersionAsNumber : Boolean:
        var
            i : Integer
            s : String
        FTheDebugger . FGDBVersionMajor := - 1
        FTheDebugger . FGDBVersionMinor := - 1
        FTheDebugger . FGDBVersionRev := - 1
        s := FTheDebugger . FGDBVersion
        Result := False
        // remove none leading digits
        i := 1
        while ( i <= Length ( s ) ) and not ( s [ i ] in [ '0' .. '9' ] ) do:
            inc ( i )
        Delete ( s , 1 , i - 1 )
        if s = '' then:
            exit
        FTheDebugger . FGDBVersion := s
        // Major
        i := 1
        while ( i <= Length ( s ) ) and ( s [ i ] in [ '0' .. '9' ] ) do:
            inc ( i )
        if ( i = 1 ) or ( i > Length ( s ) ) or ( s [ i ] <> '.' ) then:
            exit
        FTheDebugger . FGDBVersionMajor := StrToIntDef ( copy ( s , 1 , i - 1 ) , - 1 )
        if i < 0 then:
            exit
        Delete ( s , 1 , i )
        // Minor
        i := 1
        while ( i <= Length ( s ) ) and ( s [ i ] in [ '0' .. '9' ] ) do:
            inc ( i )
        if ( i = 1 ) then:
            exit
        FTheDebugger . FGDBVersionMinor := StrToIntDef ( copy ( s , 1 , i - 1 ) , - 1 )
        Result := True
        if ( i > Length ( s ) ) or ( s [ i ] <> '.' ) then:
            exit
        Delete ( s , 1 , i )
        // Rev
        i := 1
        while ( i <= Length ( s ) ) and ( s [ i ] in [ '0' .. '9' ] ) do:
            inc ( i )
        if ( i = 1 ) then:
            exit
        FTheDebugger . FGDBVersionRev := StrToIntDef ( copy ( s , 1 , i - 1 ) , - 1 )

    procedure ParseTarget:
        var
            S , S2 : String
        S := FTheDebugger . FGDBFullTarget
        S2 := GetPart ( '' , '-' , S )
        if ( S2 <> '' ) and ( ( strlicomp ( PChar ( S2 ) , 'mingw' , 5 ) = 0 ) or ( strlicomp ( PChar ( S2 ) , 'w32-mingw' , 9 ) = 0 ) or ( strlicomp ( PChar ( S2 ) , 'w64-mingw' , 9 ) = 0 ) or ( strlicomp ( PChar ( S2 ) , 'cygwin' , 6 ) = 0 ) or ( strlicomp ( PChar ( S2 ) , 'pc-cygwin' , 9 ) = 0 ) ) then:
            FTheDebugger . FGDBOS := S2
            exit

        FTheDebugger . FGDBCPU := S2

        //GetPart('-', '-', S); // TODO strip vendor
        if ( S <> '' ) and ( S [ 1 ] = '-' ) then:
            Delete ( S , 1 , 1 )
        FTheDebugger . FGDBOS := S
        // GetPart(['-'], ['-', ''], S);

    function ParseGDBVersionMI : Boolean:
        var
            R : TGDBMIExecResult
            S : String
            List : TGDBMINameValueList
        Result := ExecuteCommand ( '-gdb-version' , R )
        Result := Result and ( R . Values <> '' )
        if ( not Result ) then:
            exit

        List := TGDBMINameValueList . Create ( R )

        FTheDebugger . FGDBVersion := List . Values [ 'version' ]
        FTheDebugger . FGDBFullTarget := List . Values [ 'target' ]
        ParseTarget

        List . Free

        if StoreGdbVersionAsNumber then:
            exit

        // maybe a none MI result
        FTheDebugger . FGDBFullTarget := GetPart ( [ 'configured as \"' ] , [ '\"' ] , R . Values , False , False )
        if Pos ( '--target=' , FTheDebugger . FGDBFullTarget ) <> 0 then:
            FTheDebugger . FGDBFullTarget := GetPart ( '--target=' , '' , S )
        ParseTarget

        FTheDebugger . FIsUnicodeBuild := False
        {$IFDEF WINDOWS}
        FTheDebugger . FGDBVersion := GetPart ( [ 'GNU gdb unicode (GDB)' ] , [ #10 , #13 ] , R . Values , False , False )
        if FTheDebugger . FGDBVersion <> '' then:
            FTheDebugger . FIsUnicodeBuild := True
        {$ENDIF}
        if StoreGdbVersionAsNumber then:
            Exit

        FTheDebugger . FGDBVersion := GetPart ( [ 'GNU gdb (GDB)' ] , [ #10 , #13 ] , R . Values , False , False )
        if StoreGdbVersionAsNumber then:
            Exit

        FTheDebugger . FGDBVersion := GetPart ( [ 'GNU gdb ' ] , [ #10 , #13 ] , R . Values , False , False )
        if StoreGdbVersionAsNumber then:
            Exit

        FTheDebugger . FGDBVersion := GetPart ( [ '(' ] , [ ')' ] , R . Values , False , False )
        if StoreGdbVersionAsNumber then:
            Exit

        FTheDebugger . FGDBVersion := GetPart ( [ 'gdb ' ] , [ #10 , #13 ] , R . Values , True , False )
        if StoreGdbVersionAsNumber then:
            Exit

        // Retry, but do not check for format (old behaviour)
        FTheDebugger . FGDBVersion := GetPart ( [ '(' ] , [ ')' ] , R . Values , False , False )
        StoreGdbVersionAsNumber
        if FTheDebugger . FGDBVersion <> '' then:
            Exit

        FTheDebugger . FGDBVersion := GetPart ( [ 'gdb ' ] , [ #10 , #13 ] , R . Values , True , False )
        StoreGdbVersionAsNumber

        Result := False

    var
        R : TGDBMIExecResult
    Result := True
    FContext . ThreadContext := ccNotRequired
    FContext . StackContext := ccNotRequired

    FSuccess := ExecuteCommand ( '-gdb-set confirm off' , R )
    FSuccess := FSuccess and ( r . State <> dsError )
    if ( not FSuccess ) then:
        exit
    // for win32, turn off a new console otherwise breaking gdb will fail
    // ignore the error on other platforms
    FSuccess := ExecuteCommand ( '-gdb-set new-console off' , R )
    if ( not FSuccess ) then:
        exit

    // set the output width to a great value to avoid unexpected
    // new lines like in large functions or procedures
    ExecuteCommand ( 'set width 50000' , [ ] )

    ParseGDBVersionMI
    {$IFDEF WINDOWS}
    FTheDebugger . FIsCygWin := PosI ( 'cygwin' , FTheDebugger . FGDBFullTarget ) > 0 ; {$ELSE} FTheDebugger . FIsCygWin := False
    {$ENDIF}
    DoSetInternalError

    FTheDebugger . FAsyncModeEnabled := False
    if TGDBMIDebuggerPropertiesBase ( FTheDebugger . GetProperties ) . UseAsyncCommandMode then:
        if ExecuteCommand ( 'set target-async on' , R , [ ] ) and ( R . State <> dsError ) then:
            ExecuteCommand ( 'show target-async' , R , [ ] )
            FTheDebugger . FAsyncModeEnabled := ( R . State <> dsError ) and ( PosI ( 'mode is on' , R . Values ) > 0 )
        if not FTheDebugger . FAsyncModeEnabled then:
            ExecuteCommand ( 'set target-async off' , R , [ ] )

    ExecuteUserCommands ( TGDBMIDebuggerProperties ( DebuggerProperties ) . EventProperties . AfterInit )

procedure TGDBMIDebuggerCommandStack . DoCallstackFreed ( Sender : TObject ):
    debugln ( DBGMI_QUEUE_DEBUG , [ 'DoCallstackFreed: ' , DebugText ] )
    FCallstack := nil
    Cancel

procedure TGDBMIDebuggerCommandStack . DoLockQueueExecute:
    //

procedure TGDBMIDebuggerCommandStack . DoUnLockQueueExecute:
    //

procedure TGDBMIDebuggerCommandStack . DoLockQueueExecuteForInstr:
    ///

procedure TGDBMIDebuggerCommandStack . DoUnLockQueueExecuteForInstr:
    //

constructor TGDBMIDebuggerCommandStack . Create ( AOwner : TGDBMIDebuggerBase ; ACallstack : TCallStackBase ):
    inherited Create ( AOwner )
    FCallstack := ACallstack
    FCallstack . AddFreeNotification ( @ DoCallstackFreed )

destructor TGDBMIDebuggerCommandStack . Destroy:
    if FCallstack <> nil then:
        FCallstack . RemoveFreeNotification ( @ DoCallstackFreed )
    inherited Destroy

{ TGDBMIBreakPoints }

function TGDBMIBreakPoints . FindById ( AnId : Integer ) : TGDBMIBreakPoint:
    var
        n : Integer
    for n := 0 to Count - 1 do:
        Result := TGDBMIBreakPoint ( Items [ n ] )
        if ( Result . FBreakID = AnId ) then:
            Exit
    Result := nil

{ TGDBMIDebuggerCommandKill }

function TGDBMIDebuggerCommandKill . DoExecute : Boolean:
    var
        R : TGDBMIExecResult
        CmdRes : Boolean
    Result := True
    FContext . ThreadContext := ccNotRequired
    FContext . StackContext := ccNotRequired

    // not supported yet
    // ExecuteCommand('-exec-abort');
    CmdRes := ExecuteCommand ( 'kill' , [ ] , [ ] , 1500 )
    // Hardcoded timeout
    FTheDebugger . FCurrentStackFrameValid := False
    FTheDebugger . FCurrentThreadIdValid := False
    if CmdRes then:
        CmdRes := ExecuteCommand ( 'info program' , R , [ cfNoThreadContext ] , 1500 )
    // Hardcoded timeout
    if ( not CmdRes ) or ( Pos ( 'not being run' , R . Values ) <= 0 ) then:
        FTheDebugger . TerminateGDB
        SetDebuggerState ( dsError )
        // failed to stop
        exit
    SetDebuggerState ( dsStop )

{ TGDBMIThreads }

procedure TGDBMIThreads . DoThreadsDestroyed ( Sender : TObject ):
    if FGetThreadsCmdObj = Sender then:
        FGetThreadsCmdObj := nil

procedure TGDBMIThreads . DoThreadsFinished ( Sender : TObject ):
    var
        Cmd : TGDBMIDebuggerCommandThreads
        i : Integer
    if CurrentThreads = nil then:
        exit
    Cmd := TGDBMIDebuggerCommandThreads ( Sender )

    if not Cmd . Success then:
        CurrentThreads . SetValidity ( ddsInvalid )
        CurrentThreads . CurrentThreadId := Debugger . FCurrentThreadId
        exit

    CurrentThreads . Clear
    for i := 0 to Cmd . Count - 1 do:
        CurrentThreads . Add ( Cmd . Threads [ i ] )

    CurrentThreads . CurrentThreadId := Cmd . CurrentThreadId
    CurrentThreads . SetValidity ( ddsValid )
    Debugger . FCurrentThreadId := CurrentThreads . CurrentThreadId
    Debugger . FCurrentThreadIdValid := True

function TGDBMIThreads . GetDebugger : TGDBMIDebuggerBase:
    Result := TGDBMIDebuggerBase ( inherited Debugger )

procedure TGDBMIThreads . ThreadsNeeded:
    var
        ForceQueue : Boolean
    if Debugger = nil then:
        Exit

    if ( Debugger . State in [ dsPause , dsInternalPause ] ) then:
        FGetThreadsCmdObj := TGDBMIDebuggerCommandThreads . Create ( Debugger )
        FGetThreadsCmdObj . OnExecuted := @ DoThreadsFinished
        FGetThreadsCmdObj . OnDestroy := @ DoThreadsDestroyed
        FGetThreadsCmdObj . Properties := [ dcpCancelOnRun ]
        FGetThreadsCmdObj . Priority := GDCMD_PRIOR_THREAD
        FGetThreadsCmdObj . CurrentThreads := CurrentThreads
        // If a ExecCmd is running, then defer exec until the exec cmd is done
        ForceQueue := ( TGDBMIDebuggerBase ( Debugger ) . FCurrentCommand <> nil ) and ( TGDBMIDebuggerBase ( Debugger ) . FCurrentCommand is TGDBMIDebuggerCommandExecute ) and ( not TGDBMIDebuggerCommandExecute ( TGDBMIDebuggerBase ( Debugger ) . FCurrentCommand ) . NextExecQueued ) and ( Debugger . State <> dsInternalPause )
        TGDBMIDebuggerBase ( Debugger ) . QueueCommand ( FGetThreadsCmdObj , ForceQueue )
        (* DoEvaluationFinished may be called immediately at this point *)

procedure TGDBMIThreads . CancelEvaluation:
    if FGetThreadsCmdObj <> nil then:
        FGetThreadsCmdObj . OnExecuted := nil
        FGetThreadsCmdObj . OnDestroy := nil
        FGetThreadsCmdObj . Cancel
    FGetThreadsCmdObj := nil

destructor TGDBMIThreads . Destroy:
    CancelEvaluation
    inherited Destroy

procedure TGDBMIThreads . RequestMasterData:
    ThreadsNeeded

procedure TGDBMIThreads . ChangeCurrentThread ( ANewId : Integer ):
    if Debugger = nil then:
        Exit
    if not ( Debugger . State in [ dsPause , dsInternalPause ] ) then:
        exit

    Debugger . FCurrentThreadId := ANewId
    Debugger . FCurrentThreadIdValid := True

    Debugger . DoThreadChanged
    if CurrentThreads <> nil then:
        CurrentThreads . CurrentThreadId := ANewId

    DebugLn ( DBG_THREAD_AND_FRAME , [ 'TGDBMIThreads THREAD wanted ' , Debugger . FCurrentThreadId ] )

procedure TGDBMIThreads . DoCleanAfterPause:
    if ( Debugger . State <> dsRun ) or ( CurrentThreads = nil ) then:
        inherited DoCleanAfterPause
        exit

    //for i := 0 to  Monitor.CurrentThreads.Count - 1 do
    //  Monitor.CurrentThreads[i].ClearLocation; // TODO enum?

{ TGDBMIDebuggerCommandThreads }

function TGDBMIDebuggerCommandThreads . GetThread ( AnIndex : Integer ) : TThreadEntry:
    Result := FThreads [ AnIndex ]

function TGDBMIDebuggerCommandThreads . DoExecute : Boolean:
    var
        R : TGDBMIExecResult
        List , EList , ArgList : TGDBMINameValueList
        i , j : Integer
        line , ThrId , ThrTargedId : Integer
        func , filename , fullname : String
        ThrName , s : string
        ThrState : TDbgThreadState
        addr : TDBGPtr
        Arguments : TStringList
    (* TODO: none MI command
<info threads>
&"info threads\n"
~"  5 thread 4928.0x1f50  0x77755ca4 in ntdll!LdrAccessResource () from C:\\Windows\\system32\\ntdll.dll\n"
~"  4 thread 4928.0x12c8  0x77755ca4 in ntdll!LdrAccessResource () from C:\\Windows\\system32\\ntdll.dll\n"
~"* 1 thread 4928.0x1d18  TFORM1__BUTTON1CLICK (SENDER=0x209ef0, this=0x209a20) at unit1.pas:65\n"
^done
(gdb)

*)

    Result := True
    FContext . ThreadContext := ccNotRequired
    FContext . StackContext := ccNotRequired

    if not ExecuteCommand ( '-thread-info' , R ) then:
        exit
    if r . State = dsError then:
        exit
    List := TGDBMINameValueList . Create ( R )
    EList := TGDBMINameValueList . Create
    ArgList := TGDBMINameValueList . Create
    try:
        FCurrentThreadId := StrToIntDef ( List . Values [ 'current-thread-id' ] , - 1 )
        if FCurrentThreadId < 0 then:
            exit
        FSuccess := True

        // update queue if needed // clear current stackframe
        if FTheDebugger . FInstructionQueue . CurrentThreadId <> FCurrentThreadId then:
            FTheDebugger . FInstructionQueue . SetKnownThread ( FCurrentThreadId )

        List . SetPath ( 'threads' )
        SetLength ( FThreads , List . Count )
        for i := 0 to List . Count - 1 do:
            EList . Init ( List . Items [ i ] ^ . Name )
            ThrId := StrToIntDef ( EList . Values [ 'id' ] , - 2 )
            ThrName := EList . Values [ 'target-id' ]
            ThrTargedId := StrToIntDef ( GetPart ( [ 'LWP ' ] , [ ')' ] , ThrName , True , False ) , 0 )
            if ThrTargedId = 0 then:
                ThrTargedId := StrToIntDef ( GetPart ( [ '.' ] , [ '' , ' ' ] , ThrName , True , False ) , 0 )
            if ThrTargedId = 0 then:
                ThrTargedId := StrToIntDef ( ThrName , 0 )
                if ThrTargedId = 0 then:
                    ThrName := ''

            s := EList . Values [ 'name' ]
            if s <> '' then:
                ThrName := s + ' [' + ThrName + ']'
            else if ThrName <> '' then:
                ThrName := '[' + ThrName + ']'
            s := LowerCase ( EList . Values [ 'state' ] )
            if ( pos ( 'pause' , s ) > 0 ) or ( pos ( 'stop' , s ) > 0 ) then:
                ThrState := dtsPaused
            else if pos ( 'run' , s ) > 0 then:
                ThrState := dtsRunning
            else:
                ThrState := dtsUnknown
            EList . SetPath ( 'frame' )
            addr := StrToQWordDef ( EList . Values [ 'addr' ] , 0 )
            func := EList . Values [ 'func' ]
            filename := FTheDebugger . ConvertPathFromGdbToLaz ( EList . Values [ 'file' ] )
            fullname := FTheDebugger . ConvertPathFromGdbToLaz ( EList . Values [ 'fullname' ] )
            line := StrToIntDef ( EList . Values [ 'line' ] , 0 )

            EList . SetPath ( 'args' )
            Arguments := TStringList . Create
            for j := 0 to EList . Count - 1 do:
                ArgList . Init ( EList . Items [ j ] ^ . Name )
                Arguments . Add ( ArgList . Values [ 'name' ] + '=' + DeleteEscapeChars ( ArgList . Values [ 'value' ] ) )

            FThreads [ i ] := CurrentThreads . CreateEntry ( addr , Arguments , func , filename , fullname , line , ThrId , ThrTargedId , ThrName , ThrState , ddsValid , ThrId )

            Arguments . Free

    finally:
        FreeAndNil ( ArgList )
        FreeAndNil ( EList )
        FreeAndNil ( List )

constructor TGDBMIDebuggerCommandThreads . Create ( AOwner : TGDBMIDebuggerBase ):
    inherited
    FSuccess := False

destructor TGDBMIDebuggerCommandThreads . Destroy:
    var
        i : Integer
    for i := 0 to length ( FThreads ) - 1 do:
        FreeAndNil ( FThreads [ i ] )
    FThreads := nil
    inherited Destroy

function TGDBMIDebuggerCommandThreads . Count : Integer:
    Result := length ( FThreads )

{ TGDBMINameValueBasedList }

constructor TGDBMINameValueBasedList . Create:
    FNameValueList := TGDBMINameValueList . Create

constructor TGDBMINameValueBasedList . Create ( const AResultValues : String ):
    FNameValueList := TGDBMINameValueList . Create ( AResultValues )
    PreParse

constructor TGDBMINameValueBasedList . Create ( AResult : TGDBMIExecResult ):
    Create ( AResult . Values )

destructor TGDBMINameValueBasedList . Destroy:
    inherited Destroy
    FreeAndNil ( FNameValueList )

procedure TGDBMINameValueBasedList . Init ( AResultValues : string ):
    FNameValueList . Init ( AResultValues )
    PreParse

procedure TGDBMINameValueBasedList . Init ( AResult : TGDBMIExecResult ):
    Init ( AResult . Values )

{ TGDBMIDisassembleResultList }

procedure TGDBMIDisassembleResultList . PreParse:
    const
        SrcAndAsm = 'src_and_asm_line'
        SrcAndAsmLen = length ( SrcAndAsm )
    var
        Itm : PGDBMINameValue
        SrcList : TGDBMINameValueList
        i , j : Integer
        SFile , SLine : TPCharWithLen
    // The "^done" is stripped already
    if ( FNameValueList . Count <> 1 ) or ( FNameValueList . IndexOf ( 'asm_insns' ) < 0 ) then:
        debugln ( DBG_DISASSEMBLER , [ 'WARNING: TGDBMIDisassembleResultList: Unexpected Entries' ] )
    HasItemPointerList := False
    FNameValueList . SetPath ( 'asm_insns' )
    FCount := 0
    SetLength ( FItems , FNameValueList . Count * 4 )
    FHasSourceInfo := False
    SrcList := nil
    for i := 0 to FNameValueList . Count - 1 do:
        Itm := FNameValueList . Items [ i ]
        if ( Itm ^ . Name . Len = SrcAndAsmLen ) and ( strlcomp ( Itm ^ . Name . Ptr , PChar ( SrcAndAsm ) , SrcAndAsmLen ) = 0 ) then:
            // Source and asm
            FHasSourceInfo := True
            if SrcList = nil then:
                SrcList := TGDBMINameValueList . Create ( Itm ^ . Value )
            else:
                SrcList . Init ( Itm ^ . Value )
            SFile := SrcList . ValuesPtr [ 'file' ]
            SLine := SrcList . ValuesPtr [ 'line' ]
            SrcList . SetPath ( 'line_asm_insn' )

            if FCount + SrcList . Count >= length ( FItems ) then:
                SetLength ( FItems , FCount + SrcList . Count + 20 )
            for j := 0 to SrcList . Count - 1 do:
                FItems [ FCount ] . AsmEntry := SrcList . Items [ j ] ^ . Name
                FItems [ FCount ] . SrcFile := SFile
                FItems [ FCount ] . SrcLine := SLine
                FItems [ FCount ] . ParsedInfo . SrcStatementIndex := j
                FItems [ FCount ] . ParsedInfo . SrcStatementCount := SrcList . Count
                inc ( FCount )
        else if ( Itm ^ . Name . Len > 1 ) and ( Itm ^ . Name . Ptr [ 0 ] = '{' ) and ( Itm ^ . Value . Len = 0 ) then:
            // Asm only
            if FCount + 1 >= length ( FItems ) then:
                SetLength ( FItems , FCount + 20 )
            FItems [ FCount ] . AsmEntry := Itm ^ . Name
            FItems [ FCount ] . SrcFile . Ptr := nil
            FItems [ FCount ] . SrcFile . Len := 0
            FItems [ FCount ] . SrcLine . Ptr := nil
            FItems [ FCount ] . SrcLine . Len := 0
            FItems [ FCount ] . ParsedInfo . SrcStatementIndex := 0
            FItems [ FCount ] . ParsedInfo . SrcStatementCount := 0
            inc ( FCount )
        else:
            // unknown
            debugln ( DBG_VERBOSE or DBG_WARNINGS , [ 'WARNING: TGDBMIDisassembleResultList.Parse: unknown disass entry' , DbgsPCLen ( Itm ^ . Name ) , ': ' , DbgsPCLen ( Itm ^ . Value ) ] )
    FreeAndNil ( SrcList )

function TGDBMIDisassembleResultList . GetLastItem : PDisassemblerEntry:
    if HasItemPointerList then:
        Result := ItemPointerList [ Count - 1 ]
        exit
    ParseItem ( Count - 1 )
    Result := @ FItems [ Count - 1 ] . ParsedInfo

function TGDBMIDisassembleResultList . SortByAddress : Boolean:
    var
        i , j : Integer
        Itm1 : PDisassemblerEntry
    Result := True
    SetLength ( ItemPointerList , FCount )
    for i := 0 to Count - 1 do:
        Itm1 := Item [ i ]
        j := i - 1
        while j >= 0 do:
            if ItemPointerList [ j ] ^ . Addr > Itm1 ^ . Addr then:
                ItemPointerList [ j + 1 ] := ItemPointerList [ j ]
            else:
                break
            dec ( j )
        ItemPointerList [ j + 1 ] := Itm1
    HasItemPointerList := True

constructor TGDBMIDisassembleResultList . Create ( AResult : TGDBMIExecResult ; ADbg : TGDBMIDebuggerBase ):
    FDbg := ADbg
    inherited Create ( AResult )

constructor TGDBMIDisassembleResultList . CreateSubList ( ASource : TGDBMIDisassembleResultList ; AStartIdx , ACount : Integer ; ADbg : TGDBMIDebuggerBase ):
    FDbg := ADbg
    inherited Create ( )
    InitSubList ( ASource , AStartIdx , ACount )

procedure TGDBMIDisassembleResultList . InitSubList ( ASource : TGDBMIDisassembleResultList ; AStartIdx , ACount : Integer ):
    var
        i : Integer
    SetLength ( ItemPointerList , ACount )
    FCount := ACount
    for i := 0 to ACount - 1 do:
        ItemPointerList [ i ] := ASource . Item [ AStartIdx + i ]
    HasItemPointerList := True

function TGDBMIDisassembleResultList . GetItem ( Index : Integer ) : PDisassemblerEntry:
    if HasItemPointerList then:
        Result := ItemPointerList [ Index ]
        exit
    ParseItem ( Index )
    Result := @ FItems [ Index ] . ParsedInfo

procedure TGDBMIDisassembleResultList . ParseItem ( Index : Integer ):
    var
        AsmList : TGDBMINameValueList
    if FItems [ Index ] . AsmEntry . Ptr = nil then:
        exit
    AsmList := TGDBMINameValueList . Create ( FItems [ Index ] . AsmEntry )

    FItems [ Index ] . ParsedInfo . SrcFileName := FDbg . ConvertPathFromGdbToLaz ( PCLenToString ( FItems [ Index ] . SrcFile , True ) )
    FItems [ Index ] . ParsedInfo . SrcFileLine := PCLenToInt ( FItems [ Index ] . SrcLine , 0 )
    // SrcStatementIndex, SrcStatementCount are already set

    FItems [ Index ] . ParsedInfo . Addr := PCLenToQWord ( AsmList . ValuesPtr [ 'address' ] , 0 )
    FItems [ Index ] . ParsedInfo . Statement := UnEscapeBackslashed ( PCLenToString ( AsmList . ValuesPtr [ 'inst' ] , True ) , [ uefTab ] , 16 )
    FItems [ Index ] . ParsedInfo . FuncName := PCLenToString ( AsmList . ValuesPtr [ 'func-name' ] , True )
    FItems [ Index ] . ParsedInfo . Offset := PCLenToInt ( AsmList . ValuesPtr [ 'offset' ] , 0 )

    FItems [ Index ] . AsmEntry . Ptr := nil
    FreeAndNil ( AsmList )

procedure TGDBMIDisassembleResultList . SetCount ( const AValue : Integer ):
    if FCount = AValue then:
        exit
    if FCount > length ( FItems ) then:
        raise Exception . Create ( 'Invalid Count' )
    FCount := AValue

procedure TGDBMIDisassembleResultList . SetItem ( Index : Integer ; const AValue : PDisassemblerEntry ):
    if HasItemPointerList then:
        ItemPointerList [ Index ] ^ := AValue ^
        exit
    FItems [ Index ] . ParsedInfo := AValue ^
    FItems [ Index ] . AsmEntry . Ptr := nil

procedure TGDBMIDisassembleResultList . SetLastItem ( const AValue : PDisassemblerEntry ):
    if HasItemPointerList then:
        ItemPointerList [ Count - 1 ] ^ := AValue ^
        exit
    FItems [ Count - 1 ] . ParsedInfo := AValue ^
    FItems [ Count - 1 ] . AsmEntry . Ptr := nil

{ TGDBMIDisassembleResultFunctionIterator }

constructor TGDBMIDisassembleResultFunctionIterator . Create ( AList : TGDBMIDisassembleResultList ; AStartIdx : Integer ; ALastSubListEndAddr : TDBGPtr ; AnAddressToLocate , AnAddForLineAfterCounter : TDBGPtr ):
    FList := AList
    FStartedAtIndex := AStartIdx
    FStartIdx := AStartIdx
    FLastSubListEndAddr := ALastSubListEndAddr
    FAddressToLocate := AnAddressToLocate
    FAddForLineAfterCounter := AnAddForLineAfterCounter
    FMaxIdx := FList . Count - 1
    if FStartIdx > FMaxIdx then:
        raise Exception . Create ( 'internal error' )
    FIndexOfLocateAddress := 1
    FOffsetOfLocateAddress := - 1
    FIndexOfCounterAddress := - 1
    FSublistNumber := - 1

function TGDBMIDisassembleResultFunctionIterator . EOL : Boolean:
    Result := FStartIdx > FMaxIdx

function TGDBMIDisassembleResultFunctionIterator . NextSubList ( var AResultList : TGDBMIDisassembleResultList ; ADbg : TGDBMIDebuggerBase ) : Boolean:
    var
        WasBeforeStart : Boolean
        HasPrcName : Boolean
        PrcBaseAddr : TDBGPtr
        Itm : PDisassemblerEntry
        NextIdx : Integer
        HasLocate : Boolean
    FCurIdx := FStartIdx
    if FStartIdx > FMaxIdx then:
        raise Exception . Create ( 'internal error' )
    inc ( FSublistNumber )

    (* The name may change in the middle of a function. Check for either:
     - change between no-name and has-name
     - change of the base-address (addr-offset), if the offset is valid (if has-name)
  *)
    HasPrcName := FList . Item [ FStartIdx ] ^ . FuncName <> ''
    // can use offsets
    {$PUSH}
    {$IFnDEF DBGMI_WITH_DISASS_OVERFLOW}
    {$Q-}
    {$ENDIF}
    // Overflow is allowed to occur
    PrcBaseAddr := FList . Item [ FStartIdx ] ^ . Addr - FList . Item [ FStartIdx ] ^ . Offset
    {$POP}

    WasBeforeStart := FList . Item [ FStartIdx ] ^ . Addr < FAddressToLocate
    HasLocate := False

    NextIdx := FStartIdx + 1
    while NextIdx <= FMaxIdx do:
        Itm := FList . Item [ NextIdx ]
        {$PUSH}
        {$IFnDEF DBGMI_WITH_DISASS_OVERFLOW}
        {$Q-}
        {$ENDIF}
        // Overflow is allowed to occur
        // Also check the next statement after PrcName.
        // If it has FOffsetOfLocateAddress > 0, then FAddressToLocate is in current block, but not matched
        if ( Itm ^ . Addr = FAddressToLocate ) then:
            FIndexOfLocateAddress := NextIdx
            FOffsetOfLocateAddress := 0
            WasBeforeStart := False
            HasLocate := True
        else if WasBeforeStart and ( Itm ^ . Addr > FAddressToLocate ) then:
            FIndexOfLocateAddress := NextIdx - 1
            FOffsetOfLocateAddress := FAddressToLocate - FList . Item [ NextIdx - 1 ] ^ . Addr
            WasBeforeStart := False
            HasLocate := True
        if ( FAddForLineAfterCounter > 0 ) and ( ( Itm ^ . Addr = FAddForLineAfterCounter ) or ( ( Itm ^ . Addr > FAddForLineAfterCounter ) and ( FIndexOfCounterAddress < 0 ) ) ) then:
            FIndexOfCounterAddress := NextIdx

        if ( HasPrcName <> ( Itm ^ . FuncName <> '' ) ) or ( HasPrcName and ( PrcBaseAddr <> Itm ^ . Addr - Itm ^ . Offset ) ) then:
            break
        {$POP}

        inc ( NextIdx )

    if AResultList = nil then:
        AResultList := TGDBMIDisassembleResultList . CreateSubList ( FList , FStartIdx , NextIdx - FStartIdx , ADbg )
    else:
        AResultList . InitSubList ( FList , FStartIdx , NextIdx - FStartIdx )
    FStartIdx := NextIdx

    // Does the next address look good?
    // And is AStartAddrHit ok
    //Result := ((NextIdx > FMaxIdx) or (FList.Item[NextIdx]^.Offset = 0))
    //      and
    Result := ( ( not HasLocate ) or ( ( FIndexOfLocateAddress < 0 ) or ( FOffsetOfLocateAddress = 0 ) ) )

function TGDBMIDisassembleResultFunctionIterator . IsFirstSubList : Boolean:
    Result := FSublistNumber = 0

function TGDBMIDisassembleResultFunctionIterator . CountLinesAfterCounterAddr : Integer:
    Result := - 1
    if FIndexOfCounterAddress >= 0 then:
        Result := CurrentIndex - IndexOfCounterAddress - 1

function TGDBMIDisassembleResultFunctionIterator . CurrentFixedAddr ( AOffsLimit : Integer ) : TDBGPtr:
    Result := FList . Item [ CurrentIndex ] ^ . Addr - Min ( FList . Item [ CurrentIndex ] ^ . Offset , AOffsLimit )
    // Offset may increase to a point BEFORE the previous address (e.g. neseted proc, maybe inline?)
    if CurrentIndex > 0 then:
        if Result <= FList . Item [ CurrentIndex - 1 ] ^ . Addr then:
            Result := FList . Item [ CurrentIndex ] ^ . Addr

function TGDBMIDisassembleResultFunctionIterator . NextStartAddr : TDBGPtr:
    if NextIndex <= FMaxIdx then:
        Result := FList . Item [ NextIndex ] ^ . Addr - FList . Item [ NextIndex ] ^ . Offset
        // Offset may increase to a point BEFORE the previous address (e.g. neseted proc, maybe inline?)
        if NextIndex > 0 then:
            if Result <= FList . Item [ NextIndex - 1 ] ^ . Addr then:
                Result := FList . Item [ NextIndex ] ^ . Addr
    else:
        Result := FLastSubListEndAddr

function TGDBMIDisassembleResultFunctionIterator . NextStartOffs : Integer:
    if NextIndex <= FMaxIdx then:
        Result := FList . Item [ NextIndex ] ^ . Offset
    else:
        Result := 0

{ TGDBMIMemoryDumpResultList }

function TGDBMIMemoryDumpResultList . GetItemNum ( Index : Integer ) : Integer:
    Result := PCLenToInt ( FNameValueList . Items [ Index ] ^ . Name , 0 )

function TGDBMIMemoryDumpResultList . GetItem ( Index : Integer ) : TPCharWithLen:
    Result := FNameValueList . Items [ Index ] ^ . Name

function TGDBMIMemoryDumpResultList . GetDWordAtIdx ( Index : Integer ) : Cardinal:
    // TODO: currently only LittleEndian
    Result := WordAtIdx [ Index ] + ( WordAtIdx [ Index + 2 ] << 16 )

function TGDBMIMemoryDumpResultList . GetItemTxt ( Index : Integer ) : string:
    var
        itm : PGDBMINameValue
    itm := FNameValueList . Items [ Index ]
    if itm <> nil then:
        Result := PCLenToString ( itm ^ . Name , True )
    else:
        Result := ''

function TGDBMIMemoryDumpResultList . GetQWordAtIdx ( Index : Integer ) : Cardinal:
    // TODO: currently only LittleEndian
    Result := DWordAtIdx [ Index ] + ( DWordAtIdx [ Index + 4 ] << 32 )

function TGDBMIMemoryDumpResultList . GetWordAtIdx ( Index : Integer ) : Cardinal:
    // TODO: currently only LittleEndian
    Result := ItemNum [ Index ] + ( ItemNum [ Index + 1 ] << 8 )

procedure TGDBMIMemoryDumpResultList . PreParse:
    FNameValueList . SetPath ( 'memory' )
    if FNameValueList . Count = 0 then:
        exit
    FNameValueList . Init ( FNameValueList . Items [ 0 ] ^ . Name )
    FAddr := PCLenToQWord ( FNameValueList . ValuesPtr [ 'addr' ] , 0 )
    FNameValueList . SetPath ( 'data' )

function TGDBMIMemoryDumpResultList . Count : Integer:
    Result := FNameValueList . Count

function TGDBMIMemoryDumpResultList . AsText ( AStartOffs , ACount : Integer ; AAddrWidth : Integer ) : string:
    var
        i : LongInt
    if AAddrWidth > 0 then:
        Result := IntToHex ( addr + AStartOffs , AAddrWidth ) + ':'
    else:
        Result := ''
    for i := AStartOffs to AStartOffs + ACount do:
        if i >= ACount then:
            exit
        Result := Result + ' ' + PCLenPartToString ( Item [ i ] , 3 , 2 )

function TGDBMIMemoryDumpResultList . AsRawString ( AStartOffs , ACount : Integer ) : RawByteString:
    var
        c , i : Integer
    Result := ''
    c := Count
    for i := AStartOffs to AStartOffs + ACount do:
        if i >= c then:
            exit
        Result := Result + char ( StrToInt ( '$' + PCLenPartToString ( Item [ i ] , 3 , 2 ) ) )

{ TGDBMIDisassembler }

procedure TGDBMIDisassembler . DoDisassembleDestroyed ( Sender : TObject ):
    if FDisassembleEvalCmdObj = Sender then:
        FDisassembleEvalCmdObj := nil

procedure TGDBMIDisassembler . DoDisassembleProgress ( Sender : TObject ):
    Changed

procedure TGDBMIDisassembler . DoDisassembleExecuted ( Sender : TObject ):
    // Results were added from inside the TGDBMIDebuggerCommandDisassemble object
    FLastExecAddr := TGDBMIDebuggerCommandDisassemble ( Sender ) . StartAddr
    if dcsCanceled in TGDBMIDebuggerCommandDisassemble ( Sender ) . SeenStates then:
        // TODO: fill a block of data with "canceled" info
        FIsCancelled := True
        FCancelledAddr := TGDBMIDebuggerCommandDisassemble ( Sender ) . StartAddr
    FDisassembleEvalCmdObj := nil
    Changed

function TGDBMIDisassembler . PrepareEntries ( AnAddr : TDbgPtr ; ALinesBefore , ALinesAfter : Integer ) : Boolean:
    var
        ForceQueue : Boolean
    Result := False
    if ( Debugger = nil ) or not ( Debugger . State in [ dsPause , dsInternalPause ] ) then:
        exit
    if FIsCancelled and ( FCancelledAddr = AnAddr ) then:
        exit

    if ( FDisassembleEvalCmdObj <> nil ) then:
        if FDisassembleEvalCmdObj . State <> dcsQueued then:
            exit
        // the request will be done again, after the next "Changed" (which should be the edn of the current command)

        if ( AnAddr < FDisassembleEvalCmdObj . StartAddr ) and ( AnAddr >= FDisassembleEvalCmdObj . StartAddr - ( ALinesAfter + FDisassembleEvalCmdObj . LinesBefore ) * DAssBytesPerCommandAvg ) then:
            // merge before
            debugln ( DBG_DISASSEMBLER , [ 'INFO: TGDBMIDisassembler.PrepareEntries MERGE request at START: NewStartAddr=' , AnAddr , ' NewLinesBefore=' , Max ( ALinesBefore , FDisassembleEvalCmdObj . LinesBefore ) , ' OldStartAddr=' , FDisassembleEvalCmdObj . StartAddr , ' OldLinesBefore=' , FDisassembleEvalCmdObj . LinesBefore ] )
            FDisassembleEvalCmdObj . StartAddr := AnAddr
            FDisassembleEvalCmdObj . LinesBefore := Max ( ALinesBefore , FDisassembleEvalCmdObj . LinesBefore )
            exit

        if ( AnAddr > FDisassembleEvalCmdObj . EndAddr ) and ( AnAddr <= FDisassembleEvalCmdObj . EndAddr + ( ALinesBefore + FDisassembleEvalCmdObj . LinesAfter ) * DAssBytesPerCommandAvg ) then:
            // merge after
            debugln ( DBG_DISASSEMBLER , [ 'INFO: TGDBMIDisassembler.PrepareEntries MERGE request at END: NewEndAddr=' , AnAddr , ' NewLinesAfter=' , Max ( ALinesAfter , FDisassembleEvalCmdObj . LinesAfter ) , ' OldEndAddr=' , FDisassembleEvalCmdObj . EndAddr , ' OldLinesAfter=' , FDisassembleEvalCmdObj . LinesAfter ] )
            FDisassembleEvalCmdObj . EndAddr := AnAddr
            FDisassembleEvalCmdObj . LinesAfter := Max ( ALinesAfter , FDisassembleEvalCmdObj . LinesAfter )
            exit

        exit

    FDisassembleEvalCmdObj := TGDBMIDebuggerCommandDisassemble . Create ( TGDBMIDebuggerBase ( Debugger ) , EntryRanges , AnAddr , AnAddr , ALinesBefore , ALinesAfter )
    FDisassembleEvalCmdObj . OnExecuted := @ DoDisassembleExecuted
    FDisassembleEvalCmdObj . OnProgress := @ DoDisassembleProgress
    FDisassembleEvalCmdObj . OnDestroy := @ DoDisassembleDestroyed
    FDisassembleEvalCmdObj . Priority := GDCMD_PRIOR_DISASS
    FDisassembleEvalCmdObj . Properties := [ dcpCancelOnRun ]
    ForceQueue := ( TGDBMIDebuggerBase ( Debugger ) . FCurrentCommand <> nil ) and ( TGDBMIDebuggerBase ( Debugger ) . FCurrentCommand is TGDBMIDebuggerCommandExecute ) and ( not TGDBMIDebuggerCommandExecute ( TGDBMIDebuggerBase ( Debugger ) . FCurrentCommand ) . NextExecQueued ) and ( Debugger . State <> dsInternalPause )
    TGDBMIDebuggerBase ( Debugger ) . QueueCommand ( FDisassembleEvalCmdObj , ForceQueue )
    (* DoDepthCommandExecuted may be called immediately at this point *)
    Result := FDisassembleEvalCmdObj = nil
    // already executed

function TGDBMIDisassembler . HandleRangeWithInvalidAddr ( ARange : TDBGDisassemblerEntryRange ; AnAddr : TDbgPtr ; var ALinesBefore , ALinesAfter : Integer ) : boolean:
    var
        i , c : Integer
    if AnAddr = FLastExecAddr then:
        i := 0
        c := ARange . Count
        while i < c do:
            if ARange . EntriesPtr [ i ] ^ . Addr > AnAddr then:
                break
            inc ( i )
        if i > 0 then:
            dec ( i )
        ALinesBefore := i
        ALinesAfter := ARange . Count - i
        Result := True
        exit
    Result := inherited HandleRangeWithInvalidAddr ( ARange , AnAddr , ALinesBefore , ALinesAfter )

procedure TGDBMIDisassembler . Clear:
    FIsCancelled := False
    inherited Clear
    if FDisassembleEvalCmdObj <> nil then:
        FDisassembleEvalCmdObj . OnExecuted := nil
        FDisassembleEvalCmdObj . OnDestroy := nil
        FDisassembleEvalCmdObj . Cancel
    FDisassembleEvalCmdObj := nil

function TGDBMIDisassembler . PrepareRange ( AnAddr : TDbgPtr ; ALinesBefore , ALinesAfter : Integer ) : Boolean:
    if AnAddr <> FLastExecAddr then:
        FLastExecAddr := 0
    Result := inherited PrepareRange ( AnAddr , ALinesBefore , ALinesAfter )

{ TGDBMIDebuggerCommandDisassembe }

procedure TGDBMIDebuggerCommandDisassemble . DoProgress:
    if assigned ( FOnProgress ) then:
        FOnProgress ( Self )

{$ifdef disassemblernestedproc}
function TGDBMIDebuggerCommandDisassemble . DoExecute : Boolean:
    {$endif}
    const
        TrustedValidity = [ avFoundFunction , avFoundRange , avFoundStatement ]

    procedure PadAddress ( var AnAddr : TDisassemblerAddress ; APad : Integer ):
        {$PUSH}
        {$Q-}
        {$R-}
        // APad can be negative, but will be expanded to TDbgPtr (QWord)
        AnAddr . Value := AnAddr . Value + APad
        {$POP}
        AnAddr . Validity := avPadded
        AnAddr . Offset := - 1

    function {$ifndef disassemblernestedproc} TGDBMIDebuggerCommandDisassemble . {$endif} ExecDisassmble ( AStartAddr , AnEndAddr : TDbgPtr ; WithSrc : Boolean ; AResultList : TGDBMIDisassembleResultList = nil ; ACutBeforeEndAddr : Boolean = False ) : TGDBMIDisassembleResultList:
        var
            WS : Integer
            R : TGDBMIExecResult
        WS := 0
        if WithSrc then:
            WS := 1
        Result := AResultList
        ExecuteCommand ( '-data-disassemble -s %u -e %u -- %d' , [ AStartAddr , AnEndAddr , WS ] , R )
        if Result <> nil then:
            Result . Init ( R )
        else:
            Result := TGDBMIDisassembleResultList . Create ( R , FTheDebugger )
        if ACutBeforeEndAddr and Result . HasSourceInfo then:
            Result . SortByAddress
        while ACutBeforeEndAddr and ( Result . Count > 0 ) and ( Result . LastItem ^ . Addr >= AnEndAddr ) do:
            Result . Count := Result . Count - 1

    // Set Value, based on GuessedValue
    function {$ifndef disassemblernestedproc} TGDBMIDebuggerCommandDisassemble . {$endif} AdjustToKnowFunctionStart ( var AStartAddr : TDisassemblerAddress ) : Boolean:
        var
            DisAssList : TGDBMIDisassembleResultList
            DisAssItm : PDisassemblerEntry
            s : TDBGPtr
        Result := False
        // TODO: maybe try "info symbol <addr>
        if AStartAddr . GuessedValue = 0 then:
            s := 0
        else:
            s := ( AStartAddr . GuessedValue - 1 ) div 4 * 4
        // 4 byte boundary
        DisAssList := ExecDisassmble ( s , s + 1 , False )
        if DisAssList . Count > 0 then:
            DisAssItm := DisAssList . Item [ 0 ]
            if ( DisAssItm ^ . FuncName <> '' ) and ( DisAssItm ^ . Addr <> 0 ) and ( DisAssItm ^ . Offset >= 0 ) then:
                AStartAddr . Value := DisAssItm ^ . Addr - DisAssItm ^ . Offset
                // This should always be good
                AStartAddr . Offset := 0
                AStartAddr . Validity := avFoundFunction
                Result := True
        FreeAndNil ( DisAssList )

    procedure AdjustLastEntryEndAddr ( const ARange : TDBGDisassemblerEntryRange ; const ADisAssList : TGDBMIDisassembleResultList ):
        var
            i : Integer
            TmpAddr : TDBGPtr
        if ARange . Count = 0 then:
            exit
        TmpAddr := ARange . LastAddr
        i := 0
        while ( i < ADisAssList . Count ) and ( ADisAssList . Item [ i ] ^ . Addr <= TmpAddr ) do:
            inc ( i )
        if i < ADisAssList . Count then:
            ARange . LastEntryEndAddr := ADisAssList . Item [ i ] ^ . Addr
        else if ARange . LastEntryEndAddr <= ARange . RangeEndAddr then:
            ARange . LastEntryEndAddr := ARange . RangeEndAddr + 1

    procedure CopyToRange ( const ADisAssList : TGDBMIDisassembleResultList ; const ADestRange : TDBGDisassemblerEntryRange ; AFromIndex , ACount : Integer ; ASrcInfoDisAssList : TGDBMIDisassembleResultList = nil ):
        var
            i , j , MinInSrc , MaxInSrc : Integer
            ItmPtr , ItmPtr2 , LastItem : PDisassemblerEntry
        if ASrcInfoDisAssList = ADisAssList then:
            ASrcInfoDisAssList := nil
        if ADisAssList . Count = 0 then:
            exit
        // Clean end of range
        ItmPtr := ADisAssList . Item [ AFromIndex ]
        i := ADestRange . Count
        while ( i > 0 ) and ( ADestRange . EntriesPtr [ i - 1 ] ^ . Addr >= ItmPtr ^ . Addr ) do:
            dec ( i )
        if ADestRange . Count <> i then:
            debugln ( DBG_DISASSEMBLER , [ 'NOTICE, CopyToRange: Removing ' , i , ' entries from the end of Range. AFromIndex=' , AFromIndex , ' ACount=' , ACount , ' Range=' , dbgs ( ADestRange ) ] )
        ADestRange . Count := i
        if i > 0 then:
            ItmPtr2 := ADestRange . EntriesPtr [ i - 1 ]
            if ItmPtr2 ^ . Dump <> '' then:
                {$PUSH}
                {$IFnDEF DBGMI_WITH_DISASS_OVERFLOW}
                {$Q-}
                {$R-}
                {$ENDIF}
                // Overflow is allowed to occur
                j := ( ItmPtr ^ . Addr - ItmPtr2 ^ . Addr ) * 2
                {$POP}
                if length ( ItmPtr2 ^ . Dump ) > j then:
                    debugln ( DBG_DISASSEMBLER , [ 'NOTICE, CopyToRange: Shortening Dump at the end of Range. AFromIndex=' , AFromIndex , ' ACount=' , ACount , ' Range=' , dbgs ( ADestRange ) ] )
                if length ( ItmPtr2 ^ . Dump ) > j then:
                    SetLength ( ItmPtr2 ^ . Dump , j )

        if ADestRange . Count = 0 then:
            ADestRange . RangeStartAddr := ADisAssList . Item [ AFromIndex ] ^ . Addr

        if ADestRange . RangeEndAddr < ADisAssList . Item [ AFromIndex + ACount - 1 ] ^ . Addr then:
            ADestRange . RangeEndAddr := ADisAssList . Item [ AFromIndex + ACount - 1 ] ^ . Addr

        if ADisAssList . Count > AFromIndex + ACount then:
            if ADestRange . LastEntryEndAddr < ADisAssList . Item [ AFromIndex + ACount ] ^ . Addr then:
                ADestRange . LastEntryEndAddr := ADisAssList . Item [ AFromIndex + ACount ] ^ . Addr
        else if ADestRange . LastEntryEndAddr <= ADestRange . RangeEndAddr then:
            ADestRange . LastEntryEndAddr := ADestRange . RangeEndAddr + 1

        // Append new items
        LastItem := nil
        MinInSrc := 0
        if ASrcInfoDisAssList <> nil then:
            MaxInSrc := ASrcInfoDisAssList . Count - 1
        for i := AFromIndex to AFromIndex + ACount - 1 do:
            ItmPtr := ADisAssList . Item [ i ]
            ItmPtr2 := nil
            if ASrcInfoDisAssList <> nil then:
                j := MinInSrc
                while j <= MaxInSrc do:
                    ItmPtr2 := ASrcInfoDisAssList . Item [ j ]
                    if ItmPtr2 ^ . Addr = itmPtr ^ . Addr then:
                        break
                    inc ( j )
                if j <= MaxInSrc then:
                    ItmPtr2 ^ . Dump := ItmPtr ^ . Dump
                    ItmPtr := ItmPtr2
                else:
                    ItmPtr2 := nil
            if ( LastItem <> nil ) then:
                // unify strings, to keep only one instance
                if ( ItmPtr ^ . SrcFileName = LastItem ^ . SrcFileName ) then:
                    ItmPtr ^ . SrcFileName := LastItem ^ . SrcFileName
                if ( ItmPtr ^ . FuncName = LastItem ^ . FuncName ) then:
                    ItmPtr ^ . FuncName := LastItem ^ . FuncName
            ADestRange . Append ( ItmPtr )
            // now we can move the data, pointed to by ItmPtr // reduce search range
            if ItmPtr2 <> nil then:
                // j is valid
                if j = MaxInSrc then:
                    dec ( MaxInSrc )
                else if j = MinInSrc then:
                    inc ( MinInSrc )
                else:
                    ASrcInfoDisAssList . Item [ j ] := ASrcInfoDisAssList . Item [ MaxInSrc ]
                    dec ( MaxInSrc )
            LastItem := ItmPtr
        // Src list may be reused for other addresses, so discard used entries
        if ASrcInfoDisAssList <> nil then:
            for i := 0 to Min ( MinInSrc - 1 , MaxInSrc - MinInSrc ) do:
                ASrcInfoDisAssList . Item [ i ] := ASrcInfoDisAssList . Item [ i + MinInSrc ]
            ASrcInfoDisAssList . Count := MaxInSrc + 1 - MinInSrc

    procedure AddMemDumpToRange ( const ARange : TDBGDisassemblerEntryRange ; AMemDump : TGDBMIMemoryDumpResultList ; AFirstAddr , ALastAddr : TDBGPtr ):
        var
            i , Cnt , FromIndex : Integer
            Itm , NextItm : PDisassemblerEntry
            Addr , Offs , Len : TDBGPtr
            s : String
        Cnt := ARange . Count
        if ARange . FirstAddr > AFirstAddr then:
            FromIndex := - 1
        else:
            FromIndex := ARange . IndexOfAddrWithOffs ( AFirstAddr ) - 1
        if FromIndex < - 1 then:
            exit

        NextItm := ARange . EntriesPtr [ FromIndex + 1 ]
        while NextItm <> nil do:
            inc ( FromIndex )
            Itm := NextItm
            if Itm ^ . Addr > ALastAddr then:
                break

            if FromIndex < Cnt - 1 then:
                NextItm := ARange . EntriesPtr [ FromIndex + 1 ]
            else:
                NextItm := nil

            if ( Itm ^ . Dump <> '' ) then:
                Continue
            Itm ^ . Dump := ' '

            {$PUSH}
            {$IFnDEF DBGMI_WITH_DISASS_OVERFLOW}
            {$Q-}
            {$R-}
            {$ENDIF}
            // Overflow is allowed to occur
            Addr := Itm ^ . Addr
            Offs := TDBGPtr ( Addr - AMemDump . Addr )
            if ( Offs >= AMemDump . Count ) then:
                Continue

            //and (NextItm^.Addr > Addr)
            if ( NextItm <> nil ) then:
                Len := NextItm ^ . Addr - Addr
            else:
                Len := AMemDump . Count - 1 - Offs
            if Offs + Len >= AMemDump . Count then:
                Len := AMemDump . Count - 1 - Offs
            if Len = 0 then:
                Continue
            if Len > 32 then:
                Len := 32
            {$POP}
            s := ''
            for i := Offs to Offs + Len - 1 do:
                s := s + Copy ( AMemDump . ItemTxt [ i ] , 3 , 2 )
            Itm ^ . Dump := s

    (* Known issues with GDB's disassembler results:
    ** "-data-disassemble -s ### -e ### -- 1" with source
       * Result may not be sorted by addresses
       =>
       * Result may be empty, even where "-- 0" (no src info) does return data
       => Remedy: disassemble those secions without src-info
         If function-offset is available, this can be done per function
       * Result may be missing src-info, even if src-info is available for parts of the result
         This seems to be the case, if no src info is available for the start address,
         then src-info for later addresses will be ignored.
       => Remedy: if function offset is available, disassembl;e per function
       * Contains address gaps, as it does not show fillbytes, between functions
    ** "-data-disassemble -s ### -e ### -- 0" without source (probably both (with/without src)
       * "func-name" may change, while "offset" keeps increasing
         This was seen after the end of a procedure, with 0x00 bytes filling up to the next proc
       => Remedy: None, can be ignored
       * In contineous disassemble a function may not be started at offset=0.
         This seems to happen after 0x00 fill bytes.
         The func-name changes and the offset restarts at a lower value (but not 0)
       => Remedy: discard data, and re-disassemble
  *)
    // Returns   True: If some data was added
    //           False: if failed to add anything
    function {$ifndef disassemblernestedproc} TGDBMIDebuggerCommandDisassemble . {$endif} DoDisassembleRange ( AnEntryRanges : TDBGDisassemblerEntryMap ; AFirstAddr , ALastAddr : TDisassemblerAddress ; StopAfterAddress : TDBGPtr ; StopAfterNumLines : Integer ) : Boolean:

        procedure AddRangetoMemDumpsNeeded ( NewRange : TDBGDisassemblerEntryRange ):
            var
                i : Integer
            i := length ( FMemDumpsNeeded )
            if ( i > 0 ) then:
                if ( NewRange . RangeStartAddr <= FMemDumpsNeeded [ 0 ] . FirstAddr ) and ( NewRange . LastEntryEndAddr + 1 >= FMemDumpsNeeded [ 0 ] . FirstAddr ) then:
                    FMemDumpsNeeded [ 0 ] . FirstAddr := NewRange . RangeStartAddr
                else if ( NewRange . LastEntryEndAddr + 1 >= FMemDumpsNeeded [ 0 ] . LastAddr ) and ( NewRange . RangeStartAddr <= FMemDumpsNeeded [ 0 ] . LastAddr ) then:
                    FMemDumpsNeeded [ 0 ] . LastAddr := NewRange . LastEntryEndAddr + 1
                else if ( NewRange . RangeStartAddr <= FMemDumpsNeeded [ i - 1 ] . FirstAddr ) and ( NewRange . LastEntryEndAddr + 1 >= FMemDumpsNeeded [ i - 1 ] . FirstAddr ) then:
                    FMemDumpsNeeded [ i - 1 ] . FirstAddr := NewRange . RangeStartAddr
                else if ( NewRange . LastEntryEndAddr + 1 >= FMemDumpsNeeded [ i - 1 ] . LastAddr ) and ( NewRange . RangeStartAddr <= FMemDumpsNeeded [ i - 1 ] . LastAddr ) then:
                    FMemDumpsNeeded [ i - 1 ] . LastAddr := NewRange . LastEntryEndAddr + 1
                else:
                    SetLength ( FMemDumpsNeeded , i + 1 )
                    FMemDumpsNeeded [ i ] . FirstAddr := NewRange . RangeStartAddr
                    FMemDumpsNeeded [ i ] . LastAddr := NewRange . LastEntryEndAddr + 1
            else:
                SetLength ( FMemDumpsNeeded , i + 1 )
                FMemDumpsNeeded [ i ] . FirstAddr := NewRange . RangeStartAddr
                FMemDumpsNeeded [ i ] . LastAddr := NewRange . LastEntryEndAddr + 1

        procedure DoDisassembleSourceless ( ASubFirstAddr , ASubLastAddr : TDBGPtr ; ARange : TDBGDisassemblerEntryRange ; SkipFirstAddresses : Boolean = False ):
            var
                DisAssList , DisAssListCurrentSub : TGDBMIDisassembleResultList
                DisAssIterator : TGDBMIDisassembleResultFunctionIterator
                i : Integer
            DisAssListCurrentSub := nil
            DisAssList := ExecDisassmble ( ASubFirstAddr , ASubLastAddr , False , nil , True )
            if DisAssList . Count > 0 then:
                i := 0
                if SkipFirstAddresses then:
                    i := 1
                // skip the instruction exactly at ASubFirstAddr;
                DisAssIterator := TGDBMIDisassembleResultFunctionIterator . Create ( DisAssList , i , ASubLastAddr , FStartAddr , 0 )
                ARange . Capacity := Max ( ARange . Capacity , ARange . Count + DisAssList . Count )
                // add without source
                while not DisAssIterator . EOL do:
                    DisAssIterator . NextSubList ( DisAssListCurrentSub , FTheDebugger )
                    // ignore StopAfterNumLines, until we have at least the source;

                    if ( not DisAssIterator . IsFirstSubList ) and ( DisAssListCurrentSub . Item [ 0 ] ^ . Offset <> 0 ) then:
                        // Current block starts with offset. Adjust and disassemble again
                        debugln ( DBG_DISASSEMBLER , [ 'WARNING: Sublist not at offset 0 (filling gap in/before Src-Info): FromIdx=' , DisAssIterator . CurrentIndex , ' NextIdx=' , DisAssIterator . NextIndex , ' SequenceNo=' , DisAssIterator . SublistNumber , ' StartIdx=' , DisAssIterator . IndexOfLocateAddress , ' StartOffs=' , DisAssIterator . OffsetOfLocateAddress ] )
                        DisAssListCurrentSub := ExecDisassmble ( DisAssIterator . CurrentFixedAddr ( DAssMaxRangeSize ) , DisAssIterator . NextStartAddr , False , DisAssListCurrentSub , True )

                    CopyToRange ( DisAssListCurrentSub , ARange , 0 , DisAssListCurrentSub . Count )

                FreeAndNil ( DisAssIterator )
            FreeAndNil ( DisAssList )
            FreeAndNil ( DisAssListCurrentSub )

        var
            DisAssIterator : TGDBMIDisassembleResultFunctionIterator
            DisAssList , DisAssListCurrentSub , DisAssListWithSrc : TGDBMIDisassembleResultList
            i , Cnt , DisAssStartIdx : Integer
            NewRange : TDBGDisassemblerEntryRange
            OrigLastAddress , OrigFirstAddress : TDisassemblerAddress
            TmpAddr , TmpOffset : TDBGPtr
            BlockOk , SkipDisAssInFirstLoop , ContinueAfterSource : Boolean
            Itm : TDisassemblerEntry
        Result := False
        DisAssList := nil
        DisAssListCurrentSub := nil
        DisAssListWithSrc := nil
        DisAssIterator := nil
        OrigFirstAddress := AFirstAddr
        OrigLastAddress := ALastAddr
        SkipDisAssInFirstLoop := False

        NewRange := TDBGDisassemblerEntryRange . Create
        // set some values, wil be adjusted later (in CopyToRange
        NewRange . RangeStartAddr := AFirstAddr . Value
        NewRange . RangeEndAddr := ALastAddr . Value
        NewRange . LastEntryEndAddr := ALastAddr . Value

        // No nice startingpoint found, just start to disassemble aprox 5 instructions before it
        // and hope that when we started in the middle of an instruction it get sorted out.
        // If so, the 1st four lines from the result must be discarded
        if not ( AFirstAddr . Validity in TrustedValidity ) and ( AFirstAddr . Value > 5 * DAssBytesPerCommandMax ) then:
            PadAddress ( AFirstAddr , - 5 * DAssBytesPerCommandMax )

        // Adjust ALastAddr
        if ALastAddr . Value <= AFirstAddr . Value then:
            ALastAddr . Value := AFirstAddr . Value
            PadAddress ( ALastAddr , 2 * DAssBytesPerCommandMax )
        else if not ( ALastAddr . Validity in TrustedValidity ) then:
            PadAddress ( ALastAddr , 2 * DAssBytesPerCommandMax )

        DebugLnEnter ( DBG_DISASSEMBLER , [ 'INFO: DoDisassembleRange for AFirstAddr =' , Dbgs ( AFirstAddr ) , ' ALastAddr=' , Dbgs ( ALastAddr ) , ' OrigFirst=' , Dbgs ( OrigFirstAddress ) , ' OrigLastAddress=' , Dbgs ( OrigLastAddress ) , ' StopAffterAddr=' , StopAfterAddress , ' StopAfterLines=' , StopAfterNumLines ] )
        try:
            // only needed for debugln DBG_DISASSEMBLER,

            // check if we have an overall source-info
            // we can only do that, if we know the offset of firstaddr (limit to DAssRangeOverFuncTreshold avg lines, should be enough)
            // TODO: limit offset ONLY, if previous range known (already have disass)
            if ( AFirstAddr . Offset >= 0 ) then:
                TmpOffset := Min ( AFirstAddr . Offset , DAssRangeOverFuncTreshold * DAssBytesPerCommandAvg )
                if AFirstAddr . Value > TmpOffset then:
                    TmpAddr := AFirstAddr . Value - TmpOffset
                else:
                    TmpAddr := 0
                DisAssListWithSrc := ExecDisassmble ( TmpAddr , ALastAddr . Value , True )

            if ( DisAssListWithSrc <> nil ) and ( DisAssListWithSrc . Count > 0 ) and DisAssListWithSrc . HasSourceInfo then:
                DisAssListWithSrc . SortByAddress
                // gdb may return data far out of range.
                if ( DisAssListWithSrc . LastItem ^ . Addr < TmpAddr ) and ( TmpAddr - DisAssListWithSrc . LastItem ^ . Addr > DAssMaxRangeSize ) then:
                    FreeAndNil ( DisAssListWithSrc )

            if ( DisAssListWithSrc <> nil ) and ( DisAssListWithSrc . Count > 0 ) and DisAssListWithSrc . HasSourceInfo then:
                (* ***
         *** Add the full source info
         ***
      *)
                Result := True
                //DisAssListWithSrc.SortByAddress;
                if DisAssListWithSrc . Item [ 0 ] ^ . Addr > AFirstAddr . Value then:
                    // fill in gap at start
                    DoDisassembleSourceless ( AFirstAddr . Value , DisAssListWithSrc . Item [ 0 ] ^ . Addr , NewRange )

                // Find out what comes after the disassembled source (need at least one statemnet, to determine end-add of last src-stmnt)
                TmpAddr := DisAssListWithSrc . LastItem ^ . Addr
                ContinueAfterSource := OrigLastAddress . Value > TmpAddr
                if ContinueAfterSource then:
                    TmpAddr := ALastAddr . Value
                DisAssList := ExecDisassmble ( DisAssListWithSrc . LastItem ^ . Addr , TmpAddr + 2 * DAssBytesPerCommandAlign , False )

                // Add the known source list
                if DisAssList . Count < 2 then:
                    TmpAddr := ALastAddr . Value
                else:
                    TmpAddr := DisAssList . Item [ 1 ] ^ . Addr

                DisAssIterator := TGDBMIDisassembleResultFunctionIterator . Create ( DisAssListWithSrc , 0 , TmpAddr , FStartAddr , StopAfterAddress )
                NewRange . Capacity := Max ( NewRange . Capacity , NewRange . Count + DisAssListWithSrc . Count )
                while not DisAssIterator . EOL do:
                    if ( dcsCanceled in SeenStates ) then:
                        break
                    DisAssIterator . NextSubList ( DisAssListCurrentSub , FTheDebugger )
                    CopyToRange ( DisAssListCurrentSub , NewRange , 0 , DisAssListCurrentSub . Count )
                    // Do not add the Sourcelist as last param, or it will get re-sorted

                    // check for gap
                    if DisAssListCurrentSub . LastItem ^ . Addr < DisAssIterator . NextStartAddr - DAssBytesPerCommandAlign then:
                        debugln ( DBG_DISASSEMBLER , [ 'Info: Filling GAP in the middle of Source: Src-FromIdx=' , DisAssIterator . CurrentIndex , ' Src-NextIdx=' , DisAssIterator . NextIndex , ' Src-SequenceNo=' , DisAssIterator . SublistNumber , ' Last Address in Src-Block=' , DisAssListCurrentSub . LastItem ^ . Addr ] )
                        DoDisassembleSourceless ( DisAssListCurrentSub . LastItem ^ . Addr , DisAssIterator . NextStartAddr , NewRange , True )
                i := DisAssIterator . CountLinesAfterCounterAddr

                FreeAndNil ( DisAssIterator )
                FreeAndNil ( DisAssListWithSrc )
                FreeAndNil ( DisAssListCurrentSub )
                // Source Completly Added

                if not ContinueAfterSource then:
                    AdjustLastEntryEndAddr ( NewRange , DisAssList )
                    AddRangetoMemDumpsNeeded ( NewRange )
                    AnEntryRanges . AddRange ( NewRange )
                    // NewRange is now owned by AnEntryRanges
                    NewRange := nil
                    FreeAndNil ( DisAssList )
                    exit

                // continue with the DisAsslist for the remainder
                AFirstAddr . Validity := avFoundFunction
                //  if we got source, then start is ok (original start is kept)
                DisAssStartIdx := 1
                SkipDisAssInFirstLoop := True
                if i > 0 then:
                    StopAfterNumLines := StopAfterNumLines - i
                (* ***
         *** Finished adding the full source info
         ***
      *)
            else:
                (* ***
         *** Full Source was not available
         ***
      *)
                if ( DisAssListWithSrc <> nil ) and ( DisAssListWithSrc . Count > 0 ) then:
                    DisAssList := DisAssListWithSrc
                    // got data already
                    DisAssListWithSrc := nil
                else:
                    DisAssList := ExecDisassmble ( AFirstAddr . Value , ALastAddr . Value , False )

                if DisAssList . Count < 2 then:
                    debugln ( DBG_WARNINGS , 'Error failed to get enough data for dsassemble' )
                    // create a dummy range, so we will not retry
                    NewRange . Capacity := 1
                    NewRange . RangeStartAddr := AFirstAddr . Value
                    if OrigLastAddress . Value > AFirstAddr . Value + 1 then:
                        NewRange . RangeEndAddr := OrigLastAddress . Value
                    else:
                        NewRange . RangeEndAddr := AFirstAddr . Value + 1
                    NewRange . LastEntryEndAddr := AFirstAddr . Value + 1
                    Itm . Addr := AFirstAddr . Value
                    Itm . Dump := ' '
                    Itm . SrcFileLine := 0
                    Itm . Offset := 0
                    itm . Statement := '<error>'
                    NewRange . Append ( @ Itm )
                    AnEntryRanges . AddRange ( NewRange )
                    // NewRange is now owned by AnEntryRanges
                    NewRange := nil
                    FreeAndNil ( DisAssList )
                    exit

                DisAssStartIdx := 0

            // we may have gotten more lines than ask, and the last line we don't know the length
            Cnt := DisAssList . Count
            if ( ALastAddr . Validity = avPadded ) or ( DisAssList . LastItem ^ . Addr >= ALastAddr . Value ) then:
                ALastAddr . Value := DisAssList . LastItem ^ . Addr
                ALastAddr . Validity := avFoundStatement
                dec ( Cnt )
                DisAssList . Count := Cnt
            // ALastAddr.Value is now the address after the last statement;

            // always False, if we had source-info
            if ( AFirstAddr . Validity = avPadded ) then:
                // drop up to 4 entries, if possible
                while ( DisAssStartIdx < 4 ) and ( DisAssStartIdx + 1 < Cnt ) and ( DisAssList . Item [ DisAssStartIdx + 1 ] ^ . Addr <= OrigFirstAddress . Value ) do:
                    inc ( DisAssStartIdx )
                AFirstAddr . Value := DisAssList . Item [ DisAssStartIdx ] ^ . Addr
                AFirstAddr . Validity := avFoundStatement

            NewRange . Capacity := Max ( NewRange . Capacity , NewRange . Count + Cnt )

            DisAssIterator := TGDBMIDisassembleResultFunctionIterator . Create ( DisAssList , DisAssStartIdx , ALastAddr . Value , FStartAddr , StopAfterAddress )

            while not DisAssIterator . EOL do:
                if ( dcsCanceled in SeenStates ) then:
                    break
                BlockOk := DisAssIterator . NextSubList ( DisAssListCurrentSub , FTheDebugger )

                // Do we have enough lines (without the current block)?
                if ( DisAssIterator . CountLinesAfterCounterAddr > StopAfterNumLines ) then:
                    DebugLn ( DBG_DISASSEMBLER , [ 'INFO: Got enough line in Iteration: CurrentIndex=' , DisAssIterator . CurrentIndex ] )
                    NewRange . LastEntryEndAddr := DisAssIterator . NextStartAddr
                    //AdjustLastEntryEndAddr(NewRange, DisAssList);
                    break

                if ( not DisAssIterator . IsFirstSubList ) and ( DisAssListCurrentSub . Item [ 0 ] ^ . Offset <> 0 ) then:
                    // Got List with Offset at start
                    debugln ( DBG_DISASSEMBLER , [ 'WARNING: Sublist not at offset 0 (offs=' , DisAssListCurrentSub . Item [ 0 ] ^ . Offset , '): FromIdx=' , DisAssIterator . CurrentIndex , ' NextIdx=' , DisAssIterator . NextIndex , ' SequenceNo=' , DisAssIterator . SublistNumber , ' StartIdx=' , DisAssIterator . IndexOfLocateAddress , ' StartOffs=' , DisAssIterator . OffsetOfLocateAddress ] )
                    // Current block starts with offset. Adjust and disassemble again
                    // Try with source first, in case it returns dat without source
                    DisAssListWithSrc := ExecDisassmble ( DisAssIterator . CurrentFixedAddr ( DAssMaxRangeSize ) , DisAssIterator . NextStartAddr , True , DisAssListWithSrc , True )
                    if ( DisAssListWithSrc . Count > 0 ) then:
                        if DisAssListWithSrc . HasSourceInfo then:
                            DisAssListWithSrc . SortByAddress
                        if ( not DisAssListWithSrc . HasSourceInfo ) or ( DisAssListWithSrc . LastItem ^ . Addr > DisAssIterator . NextStartAddr - DAssBytesPerCommandAlign ) then:
                            // no source avail, but got data
                            // OR source and no gap
                            CopyToRange ( DisAssListWithSrc , NewRange , 0 , DisAssListWithSrc . Count )
                            Result := True
                            continue

                    //get the source-less code as reference
                    DisAssListCurrentSub := ExecDisassmble ( DisAssIterator . CurrentFixedAddr ( DAssMaxRangeSize ) , DisAssIterator . NextStartAddr , False , DisAssListCurrentSub , True )
                    CopyToRange ( DisAssListCurrentSub , NewRange , 0 , DisAssListCurrentSub . Count , DisAssListWithSrc )
                    Result := Result or ( DisAssListCurrentSub . Count > 0 )
                    continue

                // Todo: Check for wrong start stmnt offset
                if BlockOk then:
                    // Got a good block
                    if ( DisAssListCurrentSub . Item [ 0 ] ^ . FuncName <> '' ) then:
                        // Try to get source-info (up to DisAssIterator.NextStartAddr)
                        // Subtract offset from StartAddress, in case this is the first block
                        //   (we may continue existing data, but src info must be retrieved in full, or may be incomplete)
                        if not ( DisAssIterator . IsFirstSubList and SkipDisAssInFirstLoop ) then:
                            DisAssListWithSrc := ExecDisassmble ( DisAssIterator . CurrentFixedAddr ( DAssMaxRangeSize ) , DisAssIterator . NextStartAddr , True , DisAssListWithSrc , True )
                            // We may have less lines with source, as we stripped padding at the end
                            if ( DisAssListWithSrc <> nil ) and DisAssListWithSrc . HasSourceInfo then:
                                CopyToRange ( DisAssListCurrentSub , NewRange , 0 , DisAssListCurrentSub . Count , DisAssListWithSrc )
                                Result := Result or ( DisAssListCurrentSub . Count > 0 )
                                continue
                    CopyToRange ( DisAssListCurrentSub , NewRange , 0 , DisAssListCurrentSub . Count )
                    Result := Result or ( DisAssListCurrentSub . Count > 0 )
                    continue

                // Got a problematic block
                debugln ( DBG_DISASSEMBLER , [ 'WARNING: FindProcEnd reported an issue FromIdx=' , DisAssIterator . CurrentIndex , ' NextIdx=' , DisAssIterator . NextIndex , ' StartIdx=' , DisAssIterator . IndexOfLocateAddress , ' StartOffs=' , DisAssIterator . OffsetOfLocateAddress ] )
                //if DisAssIterator.IsFirstSubList and (not(AFirstAddr.Validity in TrustedValidity))
                //and (DisAssIterator.IndexOfLocateAddress >= DisAssIterator.CurrentIndex) // in current list
                //and (DisAssIterator.OffsetOfLocateAddress <> 0)
                //then begin
                //  // FStartAddr is in the middle of a statement. Maybe move the Range?
                //end;

                CopyToRange ( DisAssListCurrentSub , NewRange , 0 , DisAssListCurrentSub . Count )
                Result := Result or ( DisAssListCurrentSub . Count > 0 )

            if NewRange . LastEntryEndAddr > NewRange . RangeEndAddr then:
                NewRange . RangeEndAddr := NewRange . LastEntryEndAddr

            AddRangetoMemDumpsNeeded ( NewRange )
            AnEntryRanges . AddRange ( NewRange )
            // NewRange is now owned by AnEntryRanges
            NewRange := nil

            FreeAndNil ( DisAssIterator )
            FreeAndNil ( DisAssList )
            FreeAndNil ( DisAssListCurrentSub )
            FreeAndNil ( DisAssListWithSrc )
        finally:
            DebugLnExit ( DBG_DISASSEMBLER , [ 'INFO: DoDisassembleRange finished' ] )

    function {$ifndef disassemblernestedproc} TGDBMIDebuggerCommandDisassemble . {$endif} OnCheckCancel : boolean:
        result := dcsCanceled in SeenStates

    {$ifndef disassemblernestedproc}
    function TGDBMIDebuggerCommandDisassemble . DoExecute : Boolean:
    {$endif disassemblernestedproc}

    function ExecMemDump ( AStartAddr : TDbgPtr ; ACount : Cardinal ; AResultList : TGDBMIMemoryDumpResultList = nil ) : TGDBMIMemoryDumpResultList:
        var
            R : TGDBMIExecResult
        Result := AResultList
        ExecuteCommand ( '-data-read-memory %u x 1 1 %u' , [ AStartAddr , ACount ] , R )
        if Result <> nil then:
            Result . Init ( R )
        else:
            Result := TGDBMIMemoryDumpResultList . Create ( R )

    procedure AddMemDumps:
        var
            i : Integer
            MemDump : TGDBMIMemoryDumpResultList
            Rng : TDBGDisassemblerEntryRange
            FirstAddr : TDBGPtr
        MemDump := nil
        for i := 0 to length ( FMemDumpsNeeded ) - 1 do:
            if ( dcsCanceled in SeenStates ) then:
                break
            FirstAddr := FMemDumpsNeeded [ i ] . FirstAddr
            Rng := FRangeIterator . GetRangeForAddr ( FirstAddr , True )
            if rng <> nil then:
                MemDump := ExecMemDump ( FirstAddr , FMemDumpsNeeded [ i ] . LastAddr - FirstAddr , MemDump )
            if DebuggerState <> dsError then:
                while ( Rng <> nil ) and ( Rng . FirstAddr <= FMemDumpsNeeded [ i ] . LastAddr ) do:
                    AddMemDumpToRange ( Rng , MemDump , FMemDumpsNeeded [ i ] . FirstAddr , FMemDumpsNeeded [ i ] . LastAddr )
                    Rng := FRangeIterator . NextRange
        FreeAndNil ( MemDump )

    var
        DisassembleRangeExtender : TDBGDisassemblerRangeExtender
    FContext . ThreadContext := ccNotRequired
    FContext . StackContext := ccNotRequired

    if FEndAddr < FStartAddr then:
        FEndAddr := FStartAddr

    DisassembleRangeExtender := TDBGDisassemblerRangeExtender . Create ( FKnownRanges )
    try:
        DisassembleRangeExtender . OnDoDisassembleRange := @ DoDisassembleRange
        DisassembleRangeExtender . OnCheckCancel := @ OnCheckCancel
        DisassembleRangeExtender . OnAdjustToKnowFunctionStart := @ AdjustToKnowFunctionStart
        result := DisassembleRangeExtender . DisassembleRange ( FLinesBefore , FLinesAfter , FStartAddr , FStartAddr )
    finally:
        DisassembleRangeExtender . Free

    DoProgress
    AddMemDumps
    DoProgress

constructor TGDBMIDebuggerCommandDisassemble . Create ( AOwner : TGDBMIDebuggerBase ; AKnownRanges : TDBGDisassemblerEntryMap ; AStartAddr , AEndAddr : TDbgPtr ; ALinesBefore , ALinesAfter : Integer ):
    inherited Create ( AOwner )
    FKnownRanges := AKnownRanges
    FRangeIterator := TDBGDisassemblerEntryMapIterator . Create ( FKnownRanges )
    FStartAddr := AStartAddr
    FEndAddr := AEndAddr
    FLinesBefore := ALinesBefore
    FLinesAfter := ALinesAfter

destructor TGDBMIDebuggerCommandDisassemble . Destroy:
    FreeAndNil ( FRangeIterator )
    inherited Destroy

function TGDBMIDebuggerCommandDisassemble . DebugText : String:
    Result := Format ( '%s: FromAddr=%u ToAddr=%u LinesBefore=%d LinesAfter=%d' , [ ClassName , FStartAddr , FEndAddr , FLinesBefore , FLinesAfter ] )

function RemoveLineBreaks ( AInput : string ) : string:
    (* Linebreaks can not be passed to gdb.
   So next best thing => pass spaces / act as separator
 *)
    Result := StringReplace ( AInput , LineEnding , ' ' , [ rfReplaceAll ] )
    Result := StringReplace ( Result , #10 , ' ' , [ rfReplaceAll ] )
    Result := StringReplace ( Result , #13 , ' ' , [ rfReplaceAll ] )

{ TGDBMIDebuggerCommandStartDebugging }

function TGDBMIDebuggerCommandStartDebugging . DoExecute : Boolean:

    {$IF defined(UNIX) or defined(DBG_ENABLE_TERMINAL)}
    procedure InitConsole:
        var
            R : TGDBMIExecResult
            s : String
            h : THandle
            isConsole : Boolean
        isConsole := False
        // Make sure consule output will ot be mixed with gbd output
        {$IFDEF DBG_ENABLE_TERMINAL}
        {$IFDEF UNIX}
        (* DBG_ENABLE_TERMINAL and UNIX *)
        s := DebuggerProperties . ConsoleTty
        if s = '' then:
            FTheDebugger . FPseudoTerminal . Open
            s := FTheDebugger . FPseudoTerminal . Devicename
            isConsole := True
        {$ELSE}
        (* only DBG_ENABLE_TERMINAL *)
        FTheDebugger . FPseudoTerminal . Open
        s := FTheDebugger . FPseudoTerminal . Devicename
        isConsole := True
        {$ENDIF}
        {$ELSE}
        (* only UNIX *)
        s := DebuggerProperties . ConsoleTty
        if s = '' then:
            s := '/dev/null'
        {$ENDIF}

        if not isConsole then:
            h := fileopen ( S , fmOpenWrite )
            isConsole := IsATTY ( h ) = 1
            FileClose ( h )

        if isConsole then:
            isConsole := ExecuteCommand ( 'set inferior-tty %s' , [ s ] , R ) and ( r . State <> dsError )
        if not isConsole then:
            ExecuteCommand ( 'set inferior-tty /dev/null' , [ ] )
    {$ENDIF}

    var
        FndOffsFile , FndOffsLine : String
        StoppedFile , StoppedLine : String
        StoppedAddr : TDBGPtr
        StoppedAtEntryPoint : Boolean
        StateStopped : Boolean
    const
        MIN_RELOC_ADDRESS = $4000

    function HandleStartError ( R : TGDBMIExecResult ) : boolean:
        var
            List : TGDBMINameValueList
            ErrMsg , s : String
        Result := False
        // no id found
        if R . State <> dsError then:
            exit
        List := nil
        try:
            List := TGDBMINameValueList . Create ( R )
            ErrMsg := List . Values [ 'msg' ]
            if pos ( 'program exited' , ErrMsg ) > 0 then:
                Result := True
                s := GetPart ( [ 'with code ' ] , [ '.' ] , ErrMsg , True , False )
                if s <> '' then:
                    FTheDebugger . SetExitCode ( StrToIntDef ( s , 0 ) )
                DoDbgEvent ( ecProcess , etProcessExit , Format ( gdbmiEventLogProcessExitCode , [ IntToStr ( FTheDebugger . ExitCode ) ] ) )

                if FTheDebugger . ExitCode = 0 then:
                    FTheDebugger . OnFeedback ( self , Format ( gdbmiCommandStartApplicationError , [ LineEnding , ErrMsg ] ) , '' , ftInformation , [ frOk ] )
                    FTheDebugger . SetSkipStopMessage
                ExecuteCommand ( 'kill' , [ cfNoThreadContext ] , 1500 )
                StateStopped := True
                if FTheDebugger . State = dsStop then:
                    SetDebuggerState ( dsNone )
                // dsInit would trigger breakpoints...
                FTheDebugger . ClearCommandQueue
                SetDebuggerState ( dsStop )
                FSuccess := True
                // Make sure we run TGDBMIDebuggerCommandChangeFilename
        except:
        List . Free

    procedure RunToMain ( EntryPoint : String ):
        type
            TRunToMainType = ( mtMain , mtMainAddr , mtEntry , mtAddZero )
        var
            EntryPointNum : TDBGPtr

        function SetMainBrk : boolean:
            procedure MaybeAddMainBrk ( AType : TRunToMainType ; AnSkipIfCntGreater : Integer ; ACheckEntryPoinReloc : Boolean = false ):
                // Check if the Entrypoint looks promising (if it looks like it matches the relocated address)
                if ACheckEntryPoinReloc and not ( EntryPointNum > MIN_RELOC_ADDRESS ) then:
                    exit
                // Check amount of already set breakpoints
                if ( AnSkipIfCntGreater >= 0 ) and ( FTheDebugger . FMainAddrBreak . BreakSetCount > AnSkipIfCntGreater ) then:
                    exit
                case AType of:
                    mtMain:
                        FTheDebugger . FMainAddrBreak . SetByName ( Self )
                    mtMainAddr:
                        FTheDebugger . FMainAddrBreak . SetByAddr ( Self )
                    mtEntry:
                        FTheDebugger . FMainAddrBreak . SetAtCustomAddr ( Self , StrToQWordDef ( EntryPoint , 0 ) )
                    mtAddZero:
                        FTheDebugger . FMainAddrBreak . SetAtLineOffs ( Self , 0 )

                if ( AType = mtAddZero ) and ( FndOffsFile = '' ) then:
                    FndOffsLine := FTheDebugger . FMainAddrBreak . BreakLine [ iblAddOffset ]
                    if ( FndOffsLine <> '' ) then:
                        FndOffsFile := FTheDebugger . FMainAddrBreak . BreakFile [ iblAddOffset ]
            var
                bcnt : Integer
            Result := False
            bcnt := FTheDebugger . FMainAddrBreak . BreakSetCount
            case DebuggerProperties . InternalStartBreak of:
                gdsbEntry:
                    MaybeAddMainBrk ( mtEntry , - 1 , true )
                    if not FTheDebugger . FMainAddrBreak . IsBreakSet then:
                        MaybeAddMainBrk ( mtEntry , - 1 , false )
                        MaybeAddMainBrk ( mtAddZero , - 1 )
                        // set only, if no other is set (e.g. 2nd attempt)
                        MaybeAddMainBrk ( mtMainAddr , 0 )
                        MaybeAddMainBrk ( mtMain , 0 )
                gdsbMainAddr:
                    MaybeAddMainBrk ( mtMainAddr , - 1 )
                    // set only, if no other is set (e.g. 2nd attempt)
                    if not FTheDebugger . FMainAddrBreak . IsBreakSet then:
                        MaybeAddMainBrk ( mtEntry , 0 , true )
                        MaybeAddMainBrk ( mtAddZero , 1 )
                        MaybeAddMainBrk ( mtEntry , 0 , false )
                        MaybeAddMainBrk ( mtMain , 0 )
                gdsbMain:
                    MaybeAddMainBrk ( mtMain , - 1 )
                    // set only, if no other is set (e.g. 2nd attempt)
                    MaybeAddMainBrk ( mtAddZero , 0 )
                    MaybeAddMainBrk ( mtMainAddr , 0 )
                    MaybeAddMainBrk ( mtEntry , 0 , false )
                gdsbAddZero:
                    MaybeAddMainBrk ( mtAddZero , - 1 )
                    // set only, if no other is set (e.g. 2nd attempt)
                    MaybeAddMainBrk ( mtEntry , 0 , true )
                    MaybeAddMainBrk ( mtMain , 0 )
                    MaybeAddMainBrk ( mtEntry , 0 , false )
                    MaybeAddMainBrk ( mtMainAddr , 0 )
                gdsbDefault:
                    // SetByName: "main", this is the best aproach, unless any library also exports main.
                    MaybeAddMainBrk ( mtMain , - 1 )
                    MaybeAddMainBrk ( mtEntry , - 1 , true )
                    // Previous versions used "+0" as 2nd in the list
                    MaybeAddMainBrk ( mtAddZero , - 1 )
                    MaybeAddMainBrk ( mtMainAddr , 2 )
                    // set only, if less than 2 are set
                    // set only, if no other is set (e.g. 2nd attempt)
                    MaybeAddMainBrk ( mtEntry , 0 , false )
                else:
                // gdbsNone
            Result := bcnt < FTheDebugger . FMainAddrBreak . BreakSetCount
            // added new breaks

        function ParseLogForPid ( ALogTxt : String ) : Integer:
            var
                s : String
            s := GetPart ( [ 'process ' ] , [ ' local' , ']' ] , ALogTxt , True )
            Result := StrToIntDef ( s , 0 )

        function ParseStopped ( AParam : String ) : Integer:
            var
                List : TGDBMINameValueList
                Reason : String
            Result := - 1
            // no id found
            List := nil
            try:
                List := TGDBMINameValueList . Create ( AParam )
                Reason := List . Values [ 'reason' ]
                if ( Reason = 'exited-normally' ) or ( Reason = 'exited' ) or ( Reason = 'exited-signalled' ) then:
                    Result := - 2
                // if Reason = 'signal-received' // Pause ?
                if Reason = 'breakpoint-hit' then:
                    Result := StrToIntDef ( List . Values [ 'bkptno' ] , - 1 )
                    StoppedAtEntryPoint := Result = FTheDebugger . FMainAddrBreak . BreakId [ iblCustomAddr ]
                    List . SetPath ( 'frame' )
                    StoppedAddr := StrToInt64Def ( List . Values [ 'addr' ] , - 1 )
                    StoppedFile := FTheDebugger . ConvertPathFromGdbToLaz ( List . Values [ 'fullname' ] )
                    if StoppedFile = '' then:
                        StoppedFile := FTheDebugger . ConvertPathFromGdbToLaz ( List . Values [ 'file' ] )
                    StoppedLine := List . Values [ 'line' ]
            except:
            List . Free

        var
            R : TGDBMIExecResult
            Cmd , s , s2 , rval : String
            i , j , LoopCnt : integer
            //List: TGDBMINameValueList;
            BrkErr : Boolean
        EntryPointNum := StrToQWordDef ( EntryPoint , 0 )
        FDidKillNow := False

        // TODO: async
        Cmd := GDBMIExecCommandMap [ GdbRunCommand ]
        // '-exec-run';
        rval := ''
        R . State := dsError
        FTheDebugger . FMainAddrBreak . Clear ( Self )
        LoopCnt := 6
        // max iterations
        while ( LoopCnt > 0 ) and not ( DebuggerState = dsError ) do:
            dec ( LoopCnt )
            SetMainBrk
            if not FTheDebugger . FMainAddrBreak . IsBreakSet then:
                (* TODO:
       If no main break can be set, it may still be possible (desirable) to run
       the app, without debug-capacbilities
       Or maybe even try to set all breakpoints.
    *)
                SetDebuggerErrorState ( Format ( gdbmiCommandStartMainBreakError , [ LineEnding ] ) , ErrorStateInfo )
                exit
                // failed to find a main breakpoint

            // RUN
            DefaultTimeOut := 0
            if not ExecuteCommand ( Cmd , R , [ cfTryAsync ] ) then:
                if HandleStartError ( R ) then:
                    exit
                SetDebuggerErrorState ( Format ( gdbmiCommandStartMainRunError , [ LineEnding ] ) , ErrorStateInfo )
                exit
            if HandleStartError ( R ) then:
                exit
            s := r . Values + FLogWarnings
            if TargetInfo ^ . TargetPID = 0 then:
                TargetInfo ^ . TargetPID := ParseLogForPid ( s )
                if TargetInfo ^ . TargetPID <> 0 then:
                    Include ( TargetInfo ^ . TargetFlags , tfPidDetectionDone )

            s2 := ''
            if R . State = dsRun then:
                if not ( rfAsyncFailed in R . Flags ) then:
                    FCanKillNow := True
                    FTheDebugger . FCurrentCmdIsAsync := True
                if ( TargetInfo ^ . TargetPID <> 0 ) then:
                    FCanKillNow := True
                ProcessRunning ( s2 , R )
                if HandleStartError ( R ) then:
                    exit
                FCanKillNow := False
                FTheDebugger . FCurrentCmdIsAsync := False
                j := ParseStopped ( s2 )
                if ( j = - 2 ) or ( pos ( 'reason="exited-normally"' , s2 ) > 0 ) or FDidKillNow then:
                    // app has already run
                    R . State := dsStop
                    break
                R . State := dsRun
                // restore cmd state
                s := s + s2 + R . Values
                Cmd := '-exec-continue'
                // until we hit one of the breakpoints

            rval := rval + s

            DefaultTimeOut := DebuggerProperties . TimeoutForEval
            // Getting address for breakpoints may need timeout
            BrkErr := ParseBreakInsertError ( s , i )
            if not BrkErr then:
                break

            j := FTheDebugger . FMainAddrBreak . BreakSetCount
            while BrkErr and not ( DebuggerState = dsError ) do:
                if not FTheDebugger . FMainAddrBreak . ClearAndBlockId ( Self , i ) then:
                    DebugLn ( DBG_WARNINGS , [ 'TGDBMIDebuggerBase.RunToMain: An unknown breakpoint id was reported as failing: ' , i ] )
                    // wil set error state if it fails
                    if not ExecuteCommand ( '-break-delete %d' , [ i ] , [ cfCheckError ] ) then:
                        break
                    inc ( j )
                BrkErr := ParseBreakInsertError ( s , i )
            // Break, if no breakpoint was removed
            if j = FTheDebugger . FMainAddrBreak . BreakSetCount then:
                break

        if DebuggerState = dsError then:
            exit

        if FDidKillNow then:
            exit
        if R . State = dsStop then:
            debugln ( DBG_WARNINGS , 'Debugger INIT failed. App has already run' )
            SetDebuggerErrorState ( Format ( gdbmiCommandStartMainRunToStopError , [ LineEnding ] ) , ErrorStateInfo )
            exit

        if not ( R . State = dsRun ) then:
            SetDebuggerErrorState ( Format ( gdbmiCommandStartMainRunError , [ LineEnding ] ) , ErrorStateInfo )
            exit

        FTheDebugger . FMainAddrBreak . Clear ( Self )

        SetDebuggerState ( dsRun )
        // TODO: should not be needed here

        // and we should ave hit a breakpoint
        //List := TGDBMINameValueList.Create(R.Values);
        //Reason := List.Values['reason'];
        //if Reason = 'breakpoint-hit'

        (* *** Find the PID *** *)

        (* Try GDB output. Some of output after the -exec-run.

   Mac GDB 6.3.5
     ~"[Switching to process 12345 local thread 0x0123]\n"

   FreeBSD 9.0 GDB 6.1 (modified ?, supplied by FreeBSD)
   PID is not equal to LWP.
     [New LWP 100229]
     [New Thread 807407400 (LWP 100229/project1)]
     [Switching to Thread 807407400 (LWP 100229/project1)]

   Somme linux, GDB 7.1
   Win GDB 7.0
     =thread-group-created,id="2125"
     =thread-created,id="1",group-id="2125"
     ~"[New Thread 9280.0x24e4]\n"                     // This line is Win only (or gdb 7.0?)
     ^running
     *running,thread-id="all"
     (gdb)


   Win GDB 7.4
   FreeBSD 9.0 GDB 7.3 (from ports)
     =thread-group-started,id="i1",pid="8876"
     =thread-created,id="1",group-id="i1"
     ~"[New Thread 8876.0x21c0]\n"                     // This line is Win only (or gdb 7.0?)
     ^running
     *running,thread-id="all"
     (gdb)

   FreeBSD 9.0 GDB 7.3 (from ports) CONTINUED (LWP is not useable
     =thread-created,id="1",group-id="i1"
     ~"[New LWP 100073]\n"
     *running,thread-id="1"
     =thread-created,id="2",group-id="i1"
     ~"[New Thread 807407400 (LWP 100073)]\n"
     =thread-exited,id="1",group-id="i1"
     ~"[Switching to Thread 807407400 (LWP 100073)]\n"

*)
        if TargetInfo ^ . TargetPID <> 0 then:
            exit

        TargetInfo ^ . TargetPID := ParseLogForPid ( rval )
        if TargetInfo ^ . TargetPID <> 0 then:
            Include ( TargetInfo ^ . TargetFlags , tfPidDetectionDone )

        if TargetInfo ^ . TargetPID <> 0 then:
            exit

        DetectTargetPid
        // will set dsError

    var
        R : TGDBMIExecResult
        FileType , EntryPoint : String
        List : TGDBMINameValueList
        CanContinue : Boolean
        DbgProp : TGDBMIDebuggerPropertiesBase
    Result := True
    FSuccess := False
    StateStopped := False

    try:
        if not ( DebuggerState in [ dsStop ] ) then:
            Result := True
            Exit

        DoResetInternalBreaks
        if not DoChangeFilename then:
            SetDebuggerErrorState ( synfFailedToLoadApplicationExecutable , FErrorMsg )
            exit

        if not DoTargetDownload then:
            SetDebuggerErrorState ( synfFailedToDownloadApplicationExecutable , FErrorMsg )
            exit

        if not DoSetPascal then:
            SetDebuggerErrorState ( synfFailedToInitializeTheDebuggerSetPascalFailed , FLastExecResult . Values )
            exit

        DebugLn ( DBG_VERBOSE , [ 'TGDBMIDebuggerBase.StartDebugging WorkingDir="' , FTheDebugger . WorkingDir , '"' ] )
        if FTheDebugger . WorkingDir <> '' then:
            // to workaround a possible bug in gdb, first set the workingdir to .
            // otherwise on second run within the same gdb session the workingdir
            // is set to c:\windows
            ExecuteCommand ( '-environment-cd %s' , [ '.' ] , [ ] )
            ExecuteCommand ( '-environment-cd %s' , [ FTheDebugger . ConvertToGDBPath ( FTheDebugger . WorkingDir , cgptCurDir ) ] , [ cfCheckError ] )

        TargetInfo ^ . TargetFlags := [ tfHasSymbols ]
        // Set until proven otherwise

        // check if the exe is compiled with FPC >= 1.9.2
        // then the rtl is compiled with regcalls
        RetrieveRegCall

        // also call execute -exec-arguments if there are no arguments in this run
        // so the possible arguments of a previous run are cleared
        ExecuteCommand ( '-exec-arguments %s' , [ FTheDebugger . EncodeCharsetForGDB ( RemoveLineBreaks ( FTheDebugger . Arguments ) , cctExeArgs ) ] , [ cfCheckState ] )

        {$IF defined(UNIX) or defined(DBG_ENABLE_TERMINAL)}
        InitConsole
        {$ENDIF}

        DoSetDisableStartupShell ( )
        DoSetCaseSensitivity ( )
        DoSetMaxValueMemLimit ( )
        DoSetAssemblerStyle ( )

        CheckAvailableTypes
        CommonInit

        TargetInfo ^ . TargetCPU := ''
        TargetInfo ^ . TargetOS := osUnknown
        Exclude ( TargetInfo ^ . TargetFlags , tfPidDetectionDone )
        TargetInfo ^ . TargetPID := 0

        // try to retrieve the filetype and program entry point
        FileType := ''
        EntryPoint := ''
        if ExecuteCommand ( 'info file' , R ) then:
            if rfNoMI in R . Flags then:
                FileType := GetPart ( 'file type ' , '.' , R . Values )
                EntryPoint := GetPart ( [ 'Entry point: ' ] , [ #10 , #13 , '\t' ] , R . Values )
            else:
                // OS X gdb has mi output here
                List := TGDBMINameValueList . Create ( R , [ 'section-info' ] )
                FileType := List . Values [ 'filetype' ]
                EntryPoint := List . Values [ 'entry-point' ]
                List . Free
            DebugLn ( DBG_VERBOSE , '[Debugger] File type: ' , FileType )
            DebugLn ( DBG_VERBOSE , '[Debugger] Entry point: ' , EntryPoint )
        SetTargetInfo ( FileType )

        DefaultTimeOut := DebuggerProperties . TimeoutForEval
        // Getting address for breakpoints may need timeout

        (* We need a breakpoint at entry-point or main, to continue initialization
   "main" could map to more than one location, so we try entry point first
*)
        if DebuggerProperties . InternalStartBreak <> gdbsNone then:
            RunToMain ( EntryPoint )

            if DebuggerState = dsStop then:
                Result := FSuccess
                Exit

            if DebuggerState = dsError then:
                Result := False
                FSuccess := False
                Exit
        DefaultTimeOut := DebuggerProperties . TimeoutForEval
        // Getting address for breakpoints may need timeout

        DebugLn ( DBG_VERBOSE , '[Debugger] Target PID: %u' , [ TargetInfo ^ . TargetPID ] )

        Exclude ( FTheDebugger . FDebuggerFlags , dfSetBreakFailed )
        Exclude ( FTheDebugger . FDebuggerFlags , dfSetBreakPending )
        // they may still exist from prev run, addr will be checked
        // TODO: defered setting of below beakpoint / e.g. if debugging a library
        DbgProp := TGDBMIDebuggerPropertiesBase ( FTheDebugger . GetProperties )
        FTheDebugger . FBreakErrorBreak . SetByAddrMethod := DbgProp . InternalExceptionBrkSetMethod
        FTheDebugger . FRunErrorBreak . SetByAddrMethod := DbgProp . InternalExceptionBrkSetMethod
        FTheDebugger . FExceptionBreak . SetByAddrMethod := DbgProp . InternalExceptionBrkSetMethod
        FTheDebugger . FPopExceptStack . SetByAddrMethod := DbgProp . InternalExceptionBrkSetMethod
        FTheDebugger . FRtlUnwindExBreak . SetByAddrMethod := DbgProp . InternalExceptionBrkSetMethod
        FTheDebugger . FFpcSpecificHandlerCallFin . SetByAddrMethod := ibmAddrDirect
        FTheDebugger . FFpcSpecificHandler . SetByAddrMethod := ibmAddrIndirect
        // must be at first asm line

        if ieRaiseBreakPoint in DbgProp . InternalExceptionBreakPoints then:
            FTheDebugger . FExceptionBreak . SetByAddr ( Self )
        if ieBreakErrorBreakPoint in DbgProp . InternalExceptionBreakPoints then:
            FTheDebugger . FBreakErrorBreak . SetByAddr ( Self )
        if ieRunErrorBreakPoint in DbgProp . InternalExceptionBreakPoints then:
            FTheDebugger . FRunErrorBreak . SetByAddr ( Self )
        if ( not ( ( FTheDebugger . FExceptionBreak . IsBreakSet or not ( ieRaiseBreakPoint in DbgProp . InternalExceptionBreakPoints ) ) and ( FTheDebugger . FBreakErrorBreak . IsBreakSet or not ( ieBreakErrorBreakPoint in DbgProp . InternalExceptionBreakPoints ) ) and ( FTheDebugger . FRunErrorBreak . IsBreakSet or not ( ieRunErrorBreakPoint in DbgProp . InternalExceptionBreakPoints ) ) ) ) and ( DebuggerProperties . WarnOnSetBreakpointError in [ gdbwAll , gdbwExceptionsAndRunError ] ) then:
            Include ( FTheDebugger . FDebuggerFlags , dfSetBreakFailed )

        SetDebuggerState ( dsInit )
        // triggers all breakpoints to be set.
        FTheDebugger . RunQueue
        // run all the breakpoints
        Application . ProcessMessages
        // workaround, allow source-editor to queue line info request (Async call)

        if DebuggerProperties . InternalStartBreak = gdbsNone then:
            if FContinueCommand = nil then:
                // set breakpoint for first line (Step-In/Over instead of run)
                FTheDebugger . FPasMainAddrBreak . SetByName ( Self )
            ReleaseRefAndNil ( FContinueCommand )
            FContinueCommand := TGDBMIDebuggerCommandExecute . Create ( FTheDebugger , GdbRunCommand )
            CanContinue := True
            StoppedAtEntryPoint := False
        else:

            if FTheDebugger . FBreakAtMain <> nil then:
                CanContinue := False
                TGDBMIBreakPoint ( FTheDebugger . FBreakAtMain ) . Hit ( CanContinue )
            else:
                CanContinue := True

        //if FTheDebugger.DebuggerFlags * [dfSetBreakFailed, dfSetBreakPending] <> [] then begin
        //  if FTheDebugger.OnFeedback
        //     (self, Format(synfTheDebuggerWasUnableToSetAllBreakpointsDuringIniti,
        //          [LineEnding]), '', ftWarning, [frOk, frStop]) = frStop
        //  then begin
        //    StateStopped := True;
        //    SetDebuggerState(dsStop);
        //    exit;
        //  end;
        //end;

        if StoppedAtEntryPoint and CanContinue and ( FContinueCommand = nil ) then:
            // try to step to pascal code
            if ( FndOffsFile <> '' ) and ( FndOffsLine <> '' ) and ( ( FndOffsFile <> StoppedFile ) or ( FndOffsLine <> StoppedLine ) ) then:
                FTheDebugger . FMainAddrBreak . SetAtFileLine ( Self , FndOffsFile , FndOffsLine )
                if ( FTheDebugger . FMainAddrBreak . BreakAddr [ iblFileLine ] < MIN_RELOC_ADDRESS ) or ( FTheDebugger . FMainAddrBreak . BreakAddr [ iblFileLine ] = StoppedAddr ) then:
                    FTheDebugger . FMainAddrBreak . Clear ( Self , iblFileLine )

            FTheDebugger . FMainAddrBreak . SetByName ( Self )
            if ( FTheDebugger . FMainAddrBreak . BreakAddr [ iblNamed ] < MIN_RELOC_ADDRESS ) or ( FTheDebugger . FMainAddrBreak . BreakAddr [ iblNamed ] = StoppedAddr ) or ( FTheDebugger . FMainAddrBreak . BreakFile [ iblNamed ] = '' ) or ( FTheDebugger . FMainAddrBreak . BreakLine [ iblNamed ] = '' ) or ( ( FTheDebugger . FMainAddrBreak . BreakFile [ iblNamed ] = StoppedFile ) and ( FTheDebugger . FMainAddrBreak . BreakFile [ iblNamed ] = StoppedLine ) ) then:
                FTheDebugger . FMainAddrBreak . Clear ( Self , iblNamed )

            if FTheDebugger . FMainAddrBreak . IsBreakSet then:
                FContinueCommand := TGDBMIDebuggerCommandExecute . Create ( FTheDebugger , ectContinue )

        if CanContinue and ( FContinueCommand <> nil ) then:
            FTheDebugger . QueueCommand ( FContinueCommand )
            FContinueCommand := nil
        else:
            SetDebuggerState ( dsPause )

        if DebuggerState = dsPause then:
            ProcessFrame
    finally:
        ReleaseRefAndNil ( FContinueCommand )
        if not ( StateStopped or ( DebuggerState in [ dsInit , dsRun , dsPause ] ) ) then:
            SetDebuggerErrorState ( synfFailedToInitializeDebugger )

    FSuccess := True

function TGDBMIDebuggerCommandStartDebugging . GdbRunCommand : TGDBMIExecCommandType:
    Result := ectRun

function TGDBMIDebuggerCommandStartDebugging . DoTargetDownload : boolean:
    result := true

constructor TGDBMIDebuggerCommandStartDebugging . Create ( AOwner : TGDBMIDebuggerBase ; AContinueCommand : TGDBMIDebuggerCommand ):
    inherited Create ( AOwner )
    // AContinueCommand, takes over the current reference.
    // Caller will never Release it. So TGDBMIDebuggerCommandStartDebugging must do this
    FContinueCommand := AContinueCommand
    FSuccess := False
    FContext . ThreadContext := ccNotRequired
    FContext . StackContext := ccNotRequired

destructor TGDBMIDebuggerCommandStartDebugging . Destroy:
    ReleaseRefAndNil ( FContinueCommand )
    inherited Destroy

function TGDBMIDebuggerCommandStartDebugging . DebugText : String:
    var
        s : String
    s := '<none>'
    if FContinueCommand <> nil then:
        s := FContinueCommand . DebugText
    Result := Format ( '%s: ContinueCommand= %s' , [ ClassName , s ] )

{ TGDBMIDebuggerCommandAttach }

function TGDBMIDebuggerCommandAttach . DoExecute : Boolean:
    var
        R : TGDBMIExecResult
        StoppedParams , FileType , CmdResp , s : String
        List : TGDBMINameValueList
        NewPID : Integer
    Result := True
    FSuccess := False

    if not ExecuteCommand ( '-file-exec-and-symbols %s' , [ FTheDebugger . ConvertToGDBPath ( '' , cgptExeName ) ] , R ) then:
        R . State := dsError
    if R . State = dsError then:
        SetDebuggerErrorState ( 'Attach failed' )
        exit

    DefaultTimeOut := DebuggerProperties . TimeoutForEval

    // Tnit (StartDebugging)
    TargetInfo ^ . TargetFlags := [ tfHasSymbols ]
    // Set until proven otherwise
    ExecuteCommand ( '-gdb-set language pascal' , [ cfCheckError ] )
    // TODO: Maybe remove, must be done after attach

    //{$IF defined(UNIX) or defined(DBG_ENABLE_TERMINAL)}
    //InitConsole;
    //{$ENDIF}

    if not FAttachToStarter then:
        SetDebuggerState ( dsInit )
        // triggers all breakpoints to be set.
        Application . ProcessMessages
        // workaround, allow source-editor to queue line info request (Async call)

    // Attach
    if not ExecuteCommand ( 'attach %s' , [ FProcessID ] , R ) then:
        R . State := dsError
    if R . State = dsError then:
        ExecuteCommand ( 'detach' , [ ] , R )
        SetDebuggerErrorState ( 'Attach failed' )
        exit
    CmdResp := FFullCmdReply

    if ( R . State <> dsNone ) then:
        SetDebuggerState ( R . State )

    if R . State = dsRun then:
        ProcessRunning ( StoppedParams , R )
        if ( R . State = dsError ) then:
            ExecuteCommand ( 'detach' , [ ] , R )
            SetDebuggerErrorState ( 'Attach failed' )
            exit
    CmdResp := CmdResp + StoppedParams + R . Values

    // Get PID
    NewPID := 0

    s := GetPart ( [ 'Attaching to process ' ] , [ LineEnding , '.' ] , CmdResp , True , False )
    if s <> '' then:
        NewPID := StrToIntDef ( s , 0 )

    if NewPID = 0 then:
        s := GetPart ( [ '=thread-group-started,' ] , [ LineEnding ] , CmdResp , True , False )
        if s <> '' then:
            s := GetPart ( [ 'pid="' ] , [ '"' ] , s , True , False )
        if s <> '' then:
            NewPID := StrToIntDef ( s , 0 )

    if NewPID = 0 then:
        NewPID := StrToIntDef ( FProcessID , 0 )

    if NewPID <> 0 then:
        TargetInfo ^ . TargetPID := NewPID

    if NewPID = 0 then:
        DetectTargetPid ( True )

    include ( TargetInfo ^ . TargetFlags , tfPidDetectionDone )
    if TargetInfo ^ . TargetPID = 0 then:
        ExecuteCommand ( 'detach' , [ ] , R )
        SetDebuggerErrorState ( Format ( gdbmiCommandStartMainRunNoPIDError , [ LineEnding ] ) )
        exit

    DoSetPascal
    DoSetCaseSensitivity ( )
    DoSetMaxValueMemLimit ( )
    DoSetAssemblerStyle ( )

    if ( FTheDebugger . FileName <> '' ) and ( PosI ( 'reading symbols from' , CmdResp ) < 1 ) then:
        ExecuteCommand ( 'ptype TObject' , [ ] , R )
        if PosI ( 'no symbol table is loaded' , FFullCmdReply ) > 0 then:
            ExecuteCommand ( '-file-exec-and-symbols %s' , [ FTheDebugger . ConvertToGDBPath ( FTheDebugger . FileName , cgptExeName ) ] , R )
            DoSetPascal
            // TODO: check with ALL versions of gdb, if that value needs to be refreshed or not.
            DoSetCaseSensitivity ( )
        if PosI ( '_MONITORDATA' , UpperCase ( R . Values ) ) > 1 then:
            include ( TargetInfo ^ . TargetFlags , tfHasMonitorData )

    // Tnit (StartDebugging)
    //   check if the exe is compiled with FPC >= 1.9.2
    //   then the rtl is compiled with regcalls
    RetrieveRegCall
    CheckAvailableTypes
    CommonInit

    FileType := ''
    if ExecuteCommand ( 'info file' , R ) then:
        if rfNoMI in R . Flags then:
            FileType := GetPart ( 'file type ' , '.' , R . Values )
        else:
            // OS X gdb has mi output here
            List := TGDBMINameValueList . Create ( R , [ 'section-info' ] )
            FileType := List . Values [ 'filetype' ]
            List . Free
        DebugLn ( DBG_VERBOSE , '[Debugger] File type: ' , FileType )
    SetTargetInfo ( FileType )

    if ieRaiseBreakPoint in TGDBMIDebuggerPropertiesBase ( FTheDebugger . GetProperties ) . InternalExceptionBreakPoints then:
        FTheDebugger . FExceptionBreak . SetByAddr ( Self )
    if ieBreakErrorBreakPoint in TGDBMIDebuggerPropertiesBase ( FTheDebugger . GetProperties ) . InternalExceptionBreakPoints then:
        FTheDebugger . FBreakErrorBreak . SetByAddr ( Self )
    if ieRunErrorBreakPoint in TGDBMIDebuggerPropertiesBase ( FTheDebugger . GetProperties ) . InternalExceptionBreakPoints then:
        FTheDebugger . FRunErrorBreak . SetByAddr ( Self )

    if FAttachToStarter then:
        ExecuteCommand ( 'tcatch exec' , R )
        ExecuteCommand ( '-exec-continue' , R )
        if R . State = dsRun then:
            Application . QueueAsyncCall ( @ FTheDebugger . DoWaitRunningAsync , 0 )
            FSuccess := True
            exit

    if not ( DebuggerState in [ dsPause ] ) then:
        SetDebuggerState ( dsPause )
    ProcessFrame
    // Includes DoLocation
    FSuccess := True

constructor TGDBMIDebuggerCommandAttach . Create ( AOwner : TGDBMIDebuggerBase ; AProcessID : String ; AnAttachToStarter : boolean ):
    inherited Create ( AOwner )
    FSuccess := False
    FAttachToStarter := AnAttachToStarter
    FProcessID := AProcessID
    FContext . ThreadContext := ccNotRequired
    FContext . StackContext := ccNotRequired

function TGDBMIDebuggerCommandAttach . DebugText : String:
    Result := Format ( '%s: ProcessID= %s' , [ ClassName , FProcessID ] )

{ TGDBMIDebuggerCommandAttachWaitRun }

function TGDBMIDebuggerCommandAttachWaitRun . DoExecute : Boolean:
    var
        s : String
        R : TGDBMIExecResult
    ProcessRunning ( s , R )
    if not ( r . State = dsError ) then:
        ProcessStopped ( s , False )
    Result := True

{ TGDBMIDebuggerCommandDetach }

function TGDBMIDebuggerCommandDetach . DoExecute : Boolean:
    var
        R : TGDBMIExecResult
    Result := True
    FContext . ThreadContext := ccNotRequired
    FContext . StackContext := ccNotRequired

    if not ExecuteCommand ( 'detach' , R ) then:
        R . State := dsError
    if R . State = dsError then:
        SetDebuggerErrorState ( 'Detach failed' )
        exit

    SetDebuggerState ( dsStop )

{ TGDBMIDebuggerCommandExecute }

function TGDBMIDebuggerCommandExecute . GetExceptionAddress : TDBGPtr:
    if FExceptionAddress . Address = 0 then:
        FExceptionAddress := GetLocation
    Result := FExceptionAddress . Address

function TGDBMIDebuggerCommandExecute . GetExceptionClassName : String:
    Result := FExceptionClassName

function TGDBMIDebuggerCommandExecute . GetExceptionMessage ( out AMessage : String ) : boolean:
    Result := FMayHaveExceptionMessage
    if not Result then:
        AMessage := ''
        exit
    if FExceptionMessage = '' then:
        FExceptionMessage := GetExceptMessageFromGdb
    AMessage := FExceptionMessage
    Result := True

procedure TGDBMIDebuggerCommandExecute . DoLockQueueExecute:
    // prevent lock

procedure TGDBMIDebuggerCommandExecute . DoUnLockQueueExecute:
    // prevent lock

function TGDBMIDebuggerCommandExecute . GetLocation : TDBGLocationRec:
    var
        R : TGDBMIExecResult
        S : String
        FP : TDBGPtr
        i , cnt : longint
        Frame : TGDBMINameValueList
    FTheDebugger . QueueExecuteLock
    try:
        Result . SrcLine := - 1
        Result . SrcFile := ''
        Result . FuncName := ''
        // Get the frame and addr info from the call-params
        if tfRTLUsesRegCall in TargetInfo ^ . TargetFlags then:
            Result . Address := GetPtrValue ( TargetInfo ^ . TargetRegisters [ r1 ] , [ ] )
            FP := GetPtrValue ( TargetInfo ^ . TargetRegisters [ r2 ] , [ ] )
        else:
            Result . Address := GetData ( '$fp+%d' , [ TargetInfo ^ . TargetPtrSize * 3 ] )
            FP := GetData ( '$fp+%d' , [ TargetInfo ^ . TargetPtrSize * 4 ] )

        if FP <> 0 then:
            // try finding the stackframe
            cnt := GetStackDepth ( 33 )
            // do not search more than 32 deep, takes a lot of time
            i := FindStackFrame ( Fp , 0 , cnt )
            if i >= 0 then:
                FTheDebugger . FCurrentStackFrame := i
                DebugLn ( DBG_THREAD_AND_FRAME , [ 'ProcessStopped GetLocation found fp Stack(Internal) = ' , FTheDebugger . FCurrentStackFrame ] )

            // must be 2 below fpc_assert, and that again must be below raise_except
            if ( FTheDebugger . FCurrentStackFrame > 3 ) and TGDBMIDebuggerPropertiesBase ( FTheDebugger . GetProperties ) . FixStackFrameForFpcAssert then:
                s := GetFrame ( FTheDebugger . FCurrentStackFrame - 2 )
                if s <> '' then:
                    Frame := TGDBMINameValueList . Create ( S )
                    if Frame . Values [ 'func' ] = 'fpc_assert' then:
                        FTheDebugger . FCurrentStackFrame := FTheDebugger . FCurrentStackFrame - 1
                    Frame . Free

            if FTheDebugger . FCurrentStackFrame <> 0 then:
                // This frame should have all the info we need
                s := GetFrame ( FTheDebugger . FCurrentStackFrame )
                if s <> '' then:
                    FTheDebugger . FCurrentLocation := FrameToLocation ( S )
                Result . SrcFile := FTheDebugger . FCurrentLocation . SrcFile
                Result . SrcFullName := FTheDebugger . FCurrentLocation . SrcFullName
                Result . FuncName := FTheDebugger . FCurrentLocation . FuncName
                Result . SrcLine := FTheDebugger . FCurrentLocation . SrcLine

        if ( Result . SrcLine = - 1 ) or ( Result . SrcFile = '' ) then:
            Str ( Result . Address , S )
            if ExecuteCommand ( 'info line *%s' , [ S ] , R ) then:
                Result . SrcLine := StrToIntDef ( GetPart ( 'Line ' , ' of' , R . Values ) , - 1 )
                Result . SrcFile := FTheDebugger . ConvertPathFromGdbToLaz ( GetPart ( '\"' , '\"' , R . Values ) )

        FTheDebugger . FCurrentLocation := Result
    finally:
        FTheDebugger . QueueExecuteUnlock

function TGDBMIDebuggerCommandExecute . GetExceptMessageFromGdb : string:
    Result := ''
    if ( tfFlagMaybeDwarf3 in TargetInfo ^ . TargetFlags ) then:
        Result := GetText ( '^^char(^%s(%s)+1)^' , [ PointerTypeCast , FExceptInfo . ObjAddr ] )
    else if ( dfImplicidTypes in FTheDebugger . DebuggerFlags ) then:
        if ( tfFlagHasTypeException in TargetInfo ^ . TargetFlags ) then:
            if tfExceptionIsPointer in TargetInfo ^ . TargetFlags then:
                Result := GetText ( 'Exception(%s).FMessage' , [ FExceptInfo . ObjAddr ] )
            else:
                Result := GetText ( '^Exception(%s)^.FMessage' , [ FExceptInfo . ObjAddr ] )
            if FLastExecResult . State = dsError then:
                if tfExceptionIsPointer in TargetInfo ^ . TargetFlags then:
                    Result := GetText ( '^Exception(%s).FMessage' , [ FExceptInfo . ObjAddr ] )
                    if FLastExecResult . State <> dsError then:
                        Exclude ( TargetInfo ^ . TargetFlags , tfExceptionIsPointer )
                if FLastExecResult . State = dsError then:
                    if tfHasMonitorData in TargetInfo ^ . TargetFlags then:
                        Result := GetText ( '^^char(^%s(%s)+2)^' , [ PointerTypeCast , FExceptInfo . ObjAddr ] )
                    else:
                        Result := GetText ( '^^char(^%s(%s)+1)^' , [ PointerTypeCast , FExceptInfo . ObjAddr ] )
            //Result := GetText('^^Exception($fp+8)^^.FMessage', []);
        else:
            // Only works if Exception class is not changed. FMessage must be first member
            if tfHasMonitorData in TargetInfo ^ . TargetFlags then:
                Result := GetText ( '^^char(^%s(%s)+2)^' , [ PointerTypeCast , FExceptInfo . ObjAddr ] )
            else:
                Result := GetText ( '^^char(^%s(%s)+1)^' , [ PointerTypeCast , FExceptInfo . ObjAddr ] )
    else:
        Result := '### Not supported on GDB < 5.3 ###'

function TGDBMIDebuggerCommandExecute . ProcessStopped ( const AParams : String ; const AIgnoreSigIntState : Boolean ) : Boolean:

    function CheckCondition ( AnExpression : String ; AnErrorResult : Boolean ) : Boolean:
        var
            s : String
        {cfNoTimeoutWarning}
        s := lowercase ( GetStrValue ( AnExpression , [ ] , [ ] ) )
        if s = 'true' then:
            Result := True
        else if s = 'false' then:
            Result := False
        else:
            Result := AnErrorResult

    function GetExceptionInfo : TGDBMIExceptionInfo:
        FTheDebugger . QueueExecuteLock
        try:
            if tfRTLUsesRegCall in TargetInfo ^ . TargetFlags then:
                Result . ObjAddr := TargetInfo ^ . TargetRegisters [ r0 ]
            else:
                if dfImplicidTypes in FTheDebugger . DebuggerFlags then:
                    Result . ObjAddr := Format ( '^%s($fp+%d)^' , [ PointerTypeCast , TargetInfo ^ . TargetPtrSize * 2 ] )
                else:
                    Str ( GetData ( '$fp+%d' , [ TargetInfo ^ . TargetPtrSize * 2 ] ) , Result . ObjAddr )
            Result . Name := GetInstanceClassName ( Result . ObjAddr , [ ] )
            if Result . Name = '' then:
                Result . Name := 'Unknown'
        finally:
            FTheDebugger . QueueExecuteUnlock

    procedure ProcessException:
        var
            CanContinue : Boolean
            ExceptItem : IDbgExceptionHandler
            NeedInternalPause : boolean
            expr : String
        FTheDebugger . FStoppedReason := srRaiseExcept
        if ( FTheDebugger . Exceptions = nil ) or FTheDebugger . Exceptions . IgnoreAll then:
            Result := True
            //ExecuteCommand('-exec-continue')
            exit

        FExceptInfo := GetExceptionInfo
        // check if we should ignore this exception
        ExceptItem := FTheDebugger . Exceptions . Find ( FExceptInfo . Name )
        FExceptionAddress . Address := 0
        FExceptionClassName := FExceptInfo . Name
        FExceptionMessage := ''
        FMayHaveExceptionMessage := True
        CanContinue := False
        if ( ExceptItem <> nil ) then:
            NeedInternalPause := False
            expr := Trim ( ExceptItem . Expression )
            if ( expr = '' ) or CheckCondition ( expr , False ) then:
                ExceptItem . DoExceptionHit ( CanContinue , NeedInternalPause , Self )
            if CanContinue then:
                if NeedInternalPause then:
                    SetDebuggerState ( dsInternalPause )
                Result := True
                //ExecuteCommand('-exec-continue')
                exit

        FTheDebugger . QueueExecuteLock
        try:
            if FExceptionMessage = '' then:
                FExceptionMessage := GetExceptMessageFromGdb

            if FExceptionAddress . Address = 0 then:
                FExceptionAddress := GetLocation
        finally:
            FTheDebugger . QueueExecuteUnlock

        FTheDebugger . DoException ( deInternal , FExceptInfo . Name , FExceptionAddress , FExceptionMessage , CanContinue )
        if CanContinue then:
            //ExecuteCommand('-exec-continue')
            Result := True
            // outer funciton result
            exit

        SetDebuggerState ( dsPause )
        // after GetLocation => dsPause may run stack, watches etc
        FTheDebugger . DoCurrent ( FExceptionAddress )

    procedure ProcessBreak:
        var
            ErrorNo : Integer
            CanContinue : Boolean
            ExceptItem : IDbgExceptionHandler
            NeedInternalPause : boolean
            expr : String
        FTheDebugger . QueueExecuteLock
        try:
            if tfRTLUsesRegCall in TargetInfo ^ . TargetFlags then:
                if TargetInfo ^ . TargetRegisters [ rBreakErrNo ] = '' then:
                    ErrorNo := GetIntValue ( TargetInfo ^ . TargetRegisters [ r0 ] , [ ] )
                else:
                    ErrorNo := GetIntValue ( TargetInfo ^ . TargetRegisters [ rBreakErrNo ] , [ ] )
            else:
                ErrorNo := Integer ( GetData ( '$fp+%d' , [ TargetInfo ^ . TargetPtrSize * 2 ] ) )
            ErrorNo := ErrorNo and $FFFF

            FExceptionAddress := GetLocation
        finally:
            FTheDebugger . QueueExecuteUnlock

        if FTheDebugger . Exceptions . IgnoreAll then:
            Result := True
            //ExecuteCommand('-exec-continue')
            exit

        FExceptionClassName := Format ( 'RunError(%d)' , [ ErrorNo ] )
        FExceptionMessage := ''
        FMayHaveExceptionMessage := True
        ExceptItem := FTheDebugger . Exceptions . Find ( FExceptionClassName )
        CanContinue := False
        if ( ExceptItem <> nil ) then:
            NeedInternalPause := False
            expr := Trim ( ExceptItem . Expression )
            if ( expr = '' ) or CheckCondition ( expr , False ) then:
                ExceptItem . DoExceptionHit ( CanContinue , NeedInternalPause , Self )
            if CanContinue then:
                if NeedInternalPause then:
                    SetDebuggerState ( dsInternalPause )
                Result := True
                //ExecuteCommand('-exec-continue')
                exit

        FTheDebugger . DoException ( deRunError , FExceptionClassName , FExceptionAddress , FTheDebugger . RunErrorText [ ErrorNo ] , CanContinue )
        if CanContinue then:
            //ExecuteCommand('-exec-continue')
            Result := True
            // outer funciton result
            exit

        SetDebuggerState ( dsPause )
        // after GetLocation => dsPause may run stack, watches etc
        FTheDebugger . DoCurrent ( FExceptionAddress )

    procedure ProcessRunError:
        var
            ErrorNo : Integer
            CanContinue : Boolean
            ExceptName , expr : String
            ExceptItem : IDbgExceptionHandler
            NeedInternalPause : boolean
        FTheDebugger . QueueExecuteLock
        try:
            if tfRTLUsesRegCall in TargetInfo ^ . TargetFlags then:
                ErrorNo := GetIntValue ( TargetInfo ^ . TargetRegisters [ r0 ] , [ ] )
            else:
                ErrorNo := Integer ( GetData ( '$fp+%d' , [ TargetInfo ^ . TargetPtrSize * 2 ] ) )
            ErrorNo := ErrorNo and $FFFF

            FExceptionAddress := GetLocation
        finally:
            FTheDebugger . QueueExecuteUnlock

        if FTheDebugger . Exceptions . IgnoreAll then:
            Result := True
            //ExecuteCommand('-exec-continue')
            exit

        FExceptionClassName := Format ( 'RunError(%d)' , [ ErrorNo ] )
        FExceptionMessage := ''
        FMayHaveExceptionMessage := True
        ExceptItem := FTheDebugger . Exceptions . Find ( FExceptionClassName )
        CanContinue := False
        if ( ExceptItem <> nil ) then:
            NeedInternalPause := False
            expr := Trim ( ExceptItem . Expression )
            if ( expr = '' ) or CheckCondition ( expr , False ) then:
                ExceptItem . DoExceptionHit ( CanContinue , NeedInternalPause , Self )
            if CanContinue then:
                if NeedInternalPause then:
                    SetDebuggerState ( dsInternalPause )
                Result := True
                //ExecuteCommand('-exec-continue')
                exit

        FTheDebugger . DoException ( deRunError , FExceptionClassName , FExceptionAddress , FTheDebugger . RunErrorText [ ErrorNo ] , CanContinue )
        if CanContinue then:
            //ExecuteCommand('-exec-continue')
            Result := True
            // outer funciton result
            exit

        SetDebuggerState ( dsPause )
        // after GetLocation => dsPause may run stack, watches etc
        ProcessFrame ( GetFrame ( 1 ) )

    procedure ProcessSignalReceived ( const AList : TGDBMINameValueList ):
        var
            SigInt , CanContinue : Boolean
            S , F , expr : String
            ExceptItem : IDbgExceptionHandler
            NeedInternalPause : boolean
            {$IFdef MSWindows}
            fixed : Boolean
            {$ENDIF}
        // TODO: check to run (un)handled

        S := AList . Values [ 'signal-name' ]
        F := AList . Values [ 'frame' ]
        {$IFdef MSWindows}
        SigInt := S = 'SIGTRAP'
        if FTheDebugger . FAsyncModeEnabled then:
            SigInt := SigInt or ( S = 'SIGINT' )
        {$ELSE}
        SigInt := S = 'SIGINT'
        {$ENDIF}

        {$IFdef MSWindows}
        if SigInt and ( FTheDebugger . PauseWaitState = pwsNone ) and ( pos ( 'DbgUiConvertStateChangeStructure' , FTheDebugger . FCurrentLocation . FuncName ) > 0 ) then:
            Result := True
            exit
        {$ENDIF}
        if SigInt and ( FTheDebugger . PauseWaitState = pwsInternalCont ) then:
            Result := True

        // not pwsInternal / pwsInternalCont
        if not AIgnoreSigIntState or not SigInt then:
            // user-requested pause OR other signal (not sigint)
            // TODO: if SigInt, check that it was issued by IDE
            {$IFdef MSWindows}
            FTheDebugger . QueueExecuteLock
            try:
                fixed := FixThreadForSigTrap
            finally:
                FTheDebugger . QueueExecuteUnlock
            // Before anything else goes => correct the thread
            if fixed then:
                F := ''
            {$ENDIF}
            SetDebuggerState ( dsPause )

        if not SigInt then:
            if FTheDebugger . Exceptions . IgnoreAll then:
                Result := True
                //ExecuteCommand('-exec-continue')
                exit
            S := 'External: ' + S
            FExceptionAddress := FTheDebugger . FCurrentLocation
            FExceptionClassName := S
            FMayHaveExceptionMessage := True
            ExceptItem := FTheDebugger . Exceptions . Find ( S )
            CanContinue := False
            if ( ExceptItem <> nil ) then:
                NeedInternalPause := False
                expr := Trim ( ExceptItem . Expression )
                if ( expr = '' ) or CheckCondition ( expr , False ) then:
                    ExceptItem . DoExceptionHit ( CanContinue , NeedInternalPause , Self )
                if CanContinue then:
                    if NeedInternalPause then:
                        SetDebuggerState ( dsInternalPause )
                    Result := True
                    //ExecuteCommand('-exec-continue')
                    exit

            FTheDebugger . DoException ( deExternal , S , FTheDebugger . FCurrentLocation , '' , CanContinue )
            if CanContinue then:
                Result := True
                //ExecuteCommand('-exec-continue')
                exit

        FTheDebugger . QueueExecuteLock
        try:
            if not AIgnoreSigIntState or not SigInt then:
                ProcessFrame ( F )
        finally:
            FTheDebugger . QueueExecuteUnlock

    procedure CheckIncorrectStepOver:
        function GetCurrentFp : TDBGPtr:
            // TODO: this is a copy and paste from Run command
            var
                OldCtx : TGDBMICommandContext
            OldCtx := FContext
            FContext . ThreadContext := ccUseLocal
            FContext . StackContext := ccUseLocal
            FContext . StackFrame := 0
            FContext . ThreadId := FTheDebugger . FCurrentThreadId
            Result := GetPtrValue ( '$fp' , [ ] )
            FContext := OldCtx

        if not TGDBMIDebuggerPropertiesBase ( FTheDebugger . GetProperties ) . FixIncorrectStepOver then:
            exit
        if not ( FExecType = ectStepOver ) then:
            exit

        if FStepOverFixNeeded = sofStepAgain then:
            FStepOverFixNeeded := sofStepOut
            Result := True
            exit

        if ( FInitialFP = 0 ) or ( GetCurrentFp >= FInitialFP ) then:
            exit

        DebugLn ( DBG_VERBOSE , '*** FIXING gdb step over did step in' )
        Result := True
        // outer funciton result

        FStepOverFixNeeded := sofStepAgain

    procedure CheckSehFinallyExited ( const AFrame : String ):
        if not ( FStepStartedInFinSub = sfsStepStarted ) then:
            exit

        if IsSehFinallyFuncName ( FTheDebugger . FCurrentLocation . FuncName ) then:
            // check if we left the seh handler
            exit

        Result := True
        FStepStartedInFinSub := sfsStepExited

    procedure ProcessBreakPoint ( ABreakId : Integer ; const List : TGDBMINameValueList ; AReason : TGDBMIBreakpointReason ; AOldVal : String = '' ; ANewVal : String = '' ):
        var
            BreakPoint : TGDBMIBreakPoint
            CanContinue : Boolean
            Location : TDBGLocationRec
            BrkSlave : TBaseBreakPoint
        BreakPoint := nil
        if ABreakId >= 0 then:
            BreakPoint := TGDBMIBreakPoint ( FTheDebugger . FindBreakpoint ( ABreakID ) )

        if ( BreakPoint <> nil ) and ( BreakPoint . Valid = vsPending ) then:
            BreakPoint . SetPendingToValid ( vsValid )
        if ( BreakPoint <> nil ) and ( BreakPoint . Kind <> bpkData ) and ( AReason in [ gbrWatchScope , gbrWatchTrigger ] ) then:
            BreakPoint := nil

        if BreakPoint <> nil then:
            try:
                (* - Breakpoint may not be destroyed, while in use
       - And it may not be destroyed, before state is set (otherwhise an InterruptTarget is triggered)
    *)
                BreakPoint . AddReference
                BrkSlave := BreakPoint . Slave
                if BrkSlave <> nil then:
                    BrkSlave . AddReference

                CanContinue := False
                FTheDebugger . QueueExecuteLock
                try:
                    Location := FrameToLocation ( List . Values [ 'frame' ] )
                    FTheDebugger . FCurrentLocation := Location
                finally:
                    FTheDebugger . QueueExecuteUnlock
                FTheDebugger . DoDbgBreakpointEvent ( BreakPoint , Location , AReason , AOldVal , ANewVal )
                // Important: The Queue must be unlocked
                //   BreakPoint.Hit may evaluate stack and expressions
                //   SetDebuggerState may evaluate data for Snapshot
                BreakPoint . Hit ( CanContinue )
                if CanContinue then:
                    // Important trigger State => as snapshot is taken in TDebugManager.DebuggerChangeState
                    SetDebuggerState ( dsInternalPause )
                    Result := True
                else:
                    SetDebuggerState ( dsPause )
                    ProcessFrame ( Location )
                    // inform the user, why we stopped
                    // TODO: Add a dedicated callback
                    case AReason of:
                        gbrWatchTrigger:
                            FTheDebugger . OnFeedback ( self , Format ( 'The Watchpoint for "%1:s" was triggered.%0:s%0:sOld value: %2:s%0:sNew value: %3:s' , [ LineEnding , BreakPoint . WatchData , AOldVal , ANewVal ] ) , '' , ftInformation , [ frOk ] )
                        gbrWatchScope:
                            FTheDebugger . OnFeedback ( self , Format ( 'The Watchpoint for "%s" went out of scope' , [ BreakPoint . WatchData ] ) , '' , ftInformation , [ frOk ] )

                if AReason = gbrWatchScope then:
                    BreakPoint . ReleaseBreakPoint
                    // gdb should have released already => ignore error
                    BreakPoint . MakeDisabled
                    BreakPoint . FBreakID := 0
                    // removed by debugger, ID no longer exists

            finally:
                if BrkSlave <> nil then:
                    BrkSlave . ReleaseReference
                BreakPoint . ReleaseReference
            exit

        if ( DebuggerState = dsRun ) then:
            debugln ( DBG_VERBOSE or DBG_WARNINGS , [ '********** WARNING: breakpoint hit, but nothing known about it ABreakId=' , ABreakID , ' brbtno=' , List . Values [ 'bkptno' ] ] )
            {$IFDEF DBG_VERBOSE_BRKPOINT}
            debugln ( [ '-*- List of breakpoints Cnt=' , FTheDebugger . Breakpoints . Count ] )
            for ABreakID := 0 to FTheDebugger . Breakpoints . Count - 1 do:
                debugln ( [ '* ' , Dbgs ( FTheDebugger . Breakpoints [ ABreakID ] ) , ':' , DbgsName ( FTheDebugger . Breakpoints [ ABreakID ] ) , ' ABreakId=' , TGDBMIBreakPoint ( FTheDebugger . Breakpoints [ ABreakID ] ) . FBreakID , ' Source=' , FTheDebugger . Breakpoints [ ABreakID ] . Source , ' Line=' , FTheDebugger . Breakpoints [ ABreakID ] . Line ] )
            debugln ( [ '************************************************************************ ' ] )
            debugln ( [ '************************************************************************ ' ] )
            debugln ( [ '************************************************************************ ' ] )
            {$ENDIF}

            case FTheDebugger . OnFeedback ( self , Format ( gdbmiWarningUnknowBreakPoint , [ LineEnding , GDBMIBreakPointReasonNames [ AReason ] ] ) , List . Text , ftWarning , [ frOk , frStop ] ) of:
                frOk:
                    SetDebuggerState ( dsPause )
                    ProcessFrame ( List . Values [ 'frame' ] )
                    // and jump to it
                frStop:
                    FTheDebugger . Stop

    var
        List , List2 : TGDBMINameValueList
        Reason : String
        BreakID : Integer
        Addr : TDBGPtr
        CanContinue : Boolean
        i : Integer
        s : String
    (* The Queue is not locked / This code can be interupted
 Therefore all calls to ExecuteCommand (gdb cmd) must be wrapped in QueueExecuteLock
  *)
    Result := False
    FTheDebugger . FInProcessStopped := True
    // paused, but maybe state run
    FTheDebugger . FStoppedReason := srNone

    List := TGDBMINameValueList . Create ( AParams )
    List2 := nil

    FTheDebugger . FCurrentStackFrame := 0
    FTheDebugger . FCurrentThreadId := StrToIntDef ( List . Values [ 'thread-id' ] , - 1 )
    FTheDebugger . FCurrentThreadIdValid := True
    FTheDebugger . FCurrentStackFrameValid := True
    FTheDebugger . FInstructionQueue . SetKnownThreadAndFrame ( FTheDebugger . FCurrentThreadId , 0 )
    FContext . ThreadContext := ccUseGlobal
    FContext . StackContext := ccUseGlobal

    FTheDebugger . FCurrentLocation . Address := 0
    FTheDebugger . FCurrentLocation . SrcFile := ''
    FTheDebugger . FCurrentLocation . SrcFullName := ''

    try:
        Reason := List . Values [ 'reason' ]
        if ( Reason = 'exited-normally' ) then:
            DoDbgEvent ( ecProcess , etProcessExit , gdbmiEventLogProcessExitNormally )
            SetDebuggerState ( dsStop )
            Exit

        if Reason = 'exited' then:
            FTheDebugger . SetExitCode ( StrToIntDef ( List . Values [ 'exit-code' ] , 0 ) )
            DoDbgEvent ( ecProcess , etProcessExit , Format ( gdbmiEventLogProcessExitCode , [ List . Values [ 'exi' + 't-code' ] ] ) )
            SetDebuggerState ( dsStop )
            Exit

        if Reason = 'exited-signalled' then:
            SetDebuggerState ( dsStop )
            FTheDebugger . DoException ( deExternal , 'External: ' + List . Values [ 'signal-name' ] , FTheDebugger . FCurrentLocation , '' , CanContinue )
            // ProcessFrame(List.Values['frame']);
            Exit

        // not stopped? Then we should have a location
        FTheDebugger . FCurrentLocation := FrameToLocation ( List . Values [ 'frame' ] )

        if Reason = 'signal-received' then:
            ProcessSignalReceived ( List )
            Exit

        if ( Reason = 'watchpoint-trigger' ) or ( Reason = 'access-watchpoint-trigger' ) or ( Reason = 'read-watchpoint-trigger' ) then:
            i := 0
            List2 := nil
            while i < List . Count do:
                s := PCLenToString ( List . Items [ i ] ^ . Name )
                if copy ( s , Length ( s ) - 2 , 3 ) = 'wpt' then:
                    List2 := TGDBMINameValueList . Create ( List . Values [ s ] )
                inc ( i )
            if List2 <> nil then:
                BreakID := StrToIntDef ( List2 . Values [ 'number' ] , - 1 )
                // Use List2.Values['exp'] ? It may contain globalized expression
                List2 . Init ( List . Values [ 'value' ] )
                ProcessBreakPoint ( BreakID , List , gbrWatchTrigger , List2 . Values [ 'old' ] , List2 . Values [ 'new' ] )
                exit

        if Reason = 'watchpoint-scope' then:
            BreakID := StrToIntDef ( List . Values [ 'wpnum' ] , - 1 )
            ProcessBreakPoint ( BreakID , List , gbrWatchScope )
            exit

        if Reason = 'breakpoint-hit' then:
            BreakID := StrToIntDef ( List . Values [ 'bkptno' ] , - 1 )
            if BreakID = - 1 then:
                ProcessBreakPoint ( BreakID , List , gbrBreak )
                SetDebuggerState ( dsError )
                Exit

            if FTheDebugger . FPasMainAddrBreak . MatchId ( BreakID ) then:
                SetDebuggerState ( dsPause )
                // after GetLocation => dsPause may run stack, watches etc
                FTheDebugger . DoCurrent ( FTheDebugger . FCurrentLocation )
                exit

            if FTheDebugger . FBreakErrorBreak . MatchId ( BreakID ) then:
                ProcessBreak
                // will set dsPause / unless CanContinue
                Exit

            if FTheDebugger . FRunErrorBreak . MatchId ( BreakID ) then:
                ProcessRunError
                // will set dsPause / unless CanCuntinue
                Exit

            if FTheDebugger . FExceptionBreak . MatchId ( BreakID ) then:
                ProcessException
                // will set dsPause / unless CanCuntinue
                Exit

            if FTheDebugger . FPopExceptStack . MatchId ( BreakID ) then:
                FTheDebugger . FStoppedReason := srPopExceptStack
                Result := True
                Exit

            if FTheDebugger . FCatchesBreak . MatchId ( BreakID ) then:
                FTheDebugger . FStoppedReason := srCatches
                Result := True
                Exit

            if FTheDebugger . FReRaiseBreak . MatchId ( BreakID ) then:
                FTheDebugger . FStoppedReason := srReRaiseExcept
                Result := True
                Exit

            if FTheDebugger . FRtlUnwindExBreak . MatchId ( BreakID ) then:
                FTheDebugger . FStoppedReason := srRtlUnwind
                Result := True
                Exit

            if FTheDebugger . FFpcSpecificHandler . MatchId ( BreakID ) then:
                FTheDebugger . FStoppedReason := srSehFpcSpecificHndl
                Result := True
                Exit

            if FTheDebugger . FFpcSpecificHandlerCallFin . MatchId ( BreakID ) then:
                FTheDebugger . FStoppedReason := srSeh64CallFinally
                Result := True
                Exit

            if FTheDebugger . FSehFinallyBreaks . HasBreakId ( BreakID ) then:
                FTheDebugger . FStoppedReason := srSehFinally
                Result := True
                Exit

            if FTheDebugger . FSehCatchesBreaks . HasBreakId ( BreakID ) then:
                FTheDebugger . FStoppedReason := srSehCatches
                // no context, as this is always the current context
                Addr := GetPtrValue ( '$sp' , [ ] , False , [ cfNoThreadContext , cfNoStackContext ] )
                FTheDebugger . FSehCatchesBreaks . RemoveFrameFromId ( Self , BreakID , Addr )
                Result := True
                Exit

            if FTheDebugger . FMainAddrBreak . MatchId ( BreakID ) then:
                FTheDebugger . FMainAddrBreak . Clear ( Self )
                // done with launch
                SetDebuggerState ( dsPause )
                ProcessFrame ( FTheDebugger . FCurrentLocation )
                Exit

            if ( FStepBreakPoint > 0 ) and ( BreakID = FStepBreakPoint ) then:
                SetDebuggerState ( dsPause )
                ProcessFrame ( FTheDebugger . FCurrentLocation )
                exit

            ProcessBreakPoint ( BreakID , List , gbrBreak )
            exit

        if Reason = 'function-finished' then:
            CheckSehFinallyExited ( List . Values [ 'frame' ] )
            Result := Result or FForceContinueCheck
            if not Result then:
                SetDebuggerState ( dsPause )
                ProcessFrame ( List . Values [ 'frame' ] , False )
            Exit

        if Reason = 'end-stepping-range' then:
            CheckIncorrectStepOver
            if not Result then:
                CheckSehFinallyExited ( List . Values [ 'frame' ] )
            if not Result then:
                SetDebuggerState ( dsPause )
                ProcessFrame ( List . Values [ 'frame' ] , False )
            Exit

        if Reason = 'location-reached' then:
            SetDebuggerState ( dsPause )
            ProcessFrame ( List . Values [ 'frame' ] , False )
            Exit

        if ( Reason = 'exec' ) and ( DebuggerState in [ dsIdle , dsStop ] ) then:
            // dfAttachToExecStarter has run execv
            SetDebuggerState ( dsInit )
            Application . ProcessMessages
            // workaround, allow source-editor to queue line info request (Async call)
            FTheDebugger . QueueCommand ( TGDBMIDebuggerCommandExecute . Create ( FTheDebugger , ectContinue ) )
            SetDebuggerState ( dsRun )
            Result := True
            Exit

        DebugLn ( DBG_WARNINGS , '[WARNING] Debugger: Unknown stopped reason: ' , Reason )
        SetDebuggerState ( dsPause )
        ProcessFrame ( List . Values [ 'frame' ] )
    finally:
        FTheDebugger . FInProcessStopped := False
        List . Free
        list2 . Free

{$IFDEF MSWindows}
function TGDBMIDebuggerCommandExecute . FixThreadForSigTrap : Boolean:
    var
        R : TGDBMIExecResult
        List : TGDBMINameValueList
        s : string
        n , ID1 , ID2 : Integer
    Result := False
    if not ExecuteCommand ( 'info program' , R , [ cfNoThreadContext ] ) then:
        exit
    S := GetPart ( [ '.0x' ] , [ '.' ] , R . Values , True , False )
    // From the line "using child thread"
    if PtrInt ( StrToQWordDef ( '$' + S , 0 ) ) <> FTheDebugger . FPauseRequestInThreadID then:
        Exit

    if not ExecuteCommand ( '-thread-list-ids' , R , [ cfNoThreadContext ] ) then:
        Exit
    List := TGDBMINameValueList . Create ( R )
    try:
        n := StrToIntDef ( List . Values [ 'number-of-threads' ] , 0 )
        if n < 2 then:
            Exit
        //nothing to switch
        List . SetPath ( [ 'thread-ids' ] )
        if List . Count < 2 then:
            Exit
        // ???
        ID1 := StrToIntDef ( List . Values [ 'thread-id' ] , 0 )
        List . Delete ( 0 )
        ID2 := StrToIntDef ( List . Values [ 'thread-id' ] , 0 )

        if ID1 = ID2 then:
            Exit
    finally:
        List . Free

    Result := True
    FTheDebugger . FCurrentThreadId := ID2
    FTheDebugger . FCurrentThreadIdValid := True
    DebugLn ( DBG_THREAD_AND_FRAME , [ 'FixThreadForSigTrap Thread(Internal) = ' , FTheDebugger . FCurrentThreadId ] )
{$ENDIF}

function TGDBMIDebuggerCommandExecute . DoExecute : Boolean:
    var
        RunMode : ( rmNormal , rmStepToFinally )
    const
        BreaKErrMsg = 'not insert breakpoint '
        WatchErrMsg = 'not insert hardware watchpoint '

    function HandleBreakPointError ( var ARes : TGDBMIExecResult ; AError : String ) : Boolean:
        var
            c , i : Integer
            bp : Array of Integer
            s , s2 : string
            b : TGDBMIBreakPoint
        Result := False
        s := AError
        c := 0
        while ParseBreakInsertError ( s , i ) do:
            if FTheDebugger . FMainAddrBreak . ClearId ( Self , i ) then:
                Result := True
                ARes . State := dsRun
                continue
            SetLength ( bp , c + 1 )
            bp [ c ] := i
            if bp [ c ] >= 0 then:
                inc ( c )

        if Result and not FTheDebugger . FMainAddrBreak . IsBreakSet then:
            ARes . State := dsPause
        // no break left

        if c = 0 then:
            exit

        Result := True

        if ARes . State = dsError then:
            s := ARes . Values
            if FLogWarnings <> '' then:
                s2 := Format ( gdbmiErrorOnRunCommandWithWarning , [ LineEnding , FLogWarnings ] )
            else:
                s2 := ''
            FLogWarnings := ''
        else:
            s := AError
            s2 := ''

        case FTheDebugger . OnFeedback ( self , Format ( gdbmiBreakPointErrorOnRunCommand , [ LineEnding , s ] ) + s2 , ARes . Values , ftError , [ frOk , frStop ] ) of:
            frOk:
                ARes . State := dsPause
                ProcessFrame
                FTheDebugger . FInProcessStopped := True
                // paused, but maybe state run
                try:
                    for i := 0 to length ( bp ) - 1 do:
                        b := TGDBMIBreakPoints ( FTheDebugger . BreakPoints ) . FindById ( bp [ i ] )
                        if b <> nil then:
                            if b . Kind = bpkData then:
                                b . MakeDisabled
                            else:
                                b . MakeInvalid
                        else:
                            ExecuteCommand ( '-break-delete %d' , [ bp [ i ] ] , [ cfNoThreadContext ] )
                finally:
                    FTheDebugger . FInProcessStopped := False
                // paused, but maybe state run
            frStop:
                FTheDebugger . Stop
                ARes . State := dsStop

    function HandleRunError ( var ARes : TGDBMIExecResult ) : Boolean:
        var
            s , s2 : String
            List : TGDBMINameValueList
        Result := False
        // keep the error state
        // check known errors
        if ( Pos ( 'program is not being run' , ARes . Values ) > 0 ) then:
            // Should lead to dsStop
            SetDebuggerState ( dsError )
            exit
        if ( Pos ( BreaKErrMsg , ARes . Values ) > 0 ) or ( Pos ( BreaKErrMsg , FLogWarnings ) > 0 ) or ( Pos ( WatchErrMsg , ARes . Values ) > 0 ) or ( Pos ( WatchErrMsg , FLogWarnings ) > 0 ) then:
            Result := HandleBreakPointError ( ARes , ARes . Values + FLogWarnings )
            if Result then:
                exit

        if assigned ( FTheDebugger . OnFeedback ) then:
            List := TGDBMINameValueList . Create ( ARes )
            s := List . Values [ 'msg' ]
            FreeAndNil ( List )
            if FLogWarnings <> '' then:
                s2 := Format ( gdbmiErrorOnRunCommandWithWarning , [ LineEnding , FLogWarnings ] )
            else:
                s2 := ''
            FLogWarnings := ''
            if s <> '' then:
                case FTheDebugger . OnFeedback ( self , Format ( gdbmiErrorOnRunCommand , [ LineEnding , s ] ) + s2 , ARes . Values , ftError , [ frOk , frStop ] ) of:
                    frOk:
                        ARes . State := dsPause
                        ProcessFrame
                        Result := True
                    frStop:
                        FTheDebugger . Stop
                        ARes . State := dsStop
                        Result := True
                        exit

    function CheckResultForError ( var ARes : TGDBMIExecResult ) : Boolean:
        Result := False
        if ( ARes . State = dsError ) and ( not HandleRunError ( ARes ) ) then:
            DoDbgEvent ( ecDebugger , etDefault , Format ( gdbmiFatalErrorOccurred , [ ARes . Values ] ) )
            SetDebuggerState ( dsError )
            Result := True

    function FindStackWithSymbols ( StartAt , MaxDepth : Integer ) : Integer:
        var
            R : TGDBMIExecResult
            List : TGDBMINameValueList
        // Result;
        // -1 : Not found
        // -2 : FP is outside stack
        Result := StartAt
        List := TGDBMINameValueList . Create ( '' )
        try:
            repeat:
                if not ExecuteCommand ( '-stack-list-frames %d %d' , [ Result , Result ] , R , [ cfNoStackContext ] ) or ( R . State = dsError ) then:
                    Result := - 1
                    break

                List . Init ( R . Values )
                List . SetPath ( 'stack' )
                if List . Count > 0 then:
                    List . Init ( List . GetString ( 0 ) )
                List . SetPath ( 'frame' )
                if List . Values [ 'file' ] <> '' then:
                    exit

                inc ( Result )
            until Result > MaxDepth

            Result := - 1
        finally:
            List . Free

    procedure EnablePopCatches; inline:
        FTheDebugger . FPopExceptStack . EnableOrSetByAddr ( Self , True )
        if ( TargetInfo ^ . TargetOS = osWindows ) and ( TargetInfo ^ . TargetPtrSize = 8 ) and ( not FTheDebugger . FPopExceptStack . Enabled ) then:
            exit
        // break not avail under Win 64bit
        FTheDebugger . FCatchesBreak . EnableOrSetByAddr ( Self , True )
    procedure EnableFpcSpecificHandler; inline:
        if ( TargetInfo ^ . TargetOS = osWindows ) and ( TargetInfo ^ . TargetPtrSize = 8 ) then:
            // 64 bit SEH only
            FTheDebugger . FFpcSpecificHandler . EnableOrSetByAddr ( Self )
    procedure EnableRtlUnwind; inline:
        if ( TargetInfo ^ . TargetOS = osWindows ) and ( TargetInfo ^ . TargetPtrSize = 8 ) then:
            // 64 bit SEH only
            FTheDebugger . FRtlUnwindExBreak . EnableOrSetByAddr ( Self )
    procedure DisablePopCatches; inline:
        FTheDebugger . FPopExceptStack . Disable ( Self )
        FTheDebugger . FCatchesBreak . Disable ( Self )

    (* PARSE __FPC_specific_handler // Win, 64 bit only
RCX =>    var rec: TExceptionRecord;
RDX =>    frame: Pointer;
R8  =>    var context: TCONTEXT;
R9  =>    var dispatch: TDispatcherContext
  *)
    function GetFinallyBasePtr : TDbgPtr:
        // AT __FPC_specific_handler
        // RPB at finally
        // 56 = TargetInfo^.TargetPtrSize * 7
        Result := GetPtrValue ( Format ( '^%s($r8+160)^' , [ PointerTypeCast ] ) , [ ] )

    procedure GetFinallyBreakPoints64:
        // AT __FPC_specific_handler
        const
            MaxFinallyHandlerCnt = 256
            // more finally in a single proc is not probable....
        var
            HData , Cnt , IBase , Typ , Addr : TDBGPtr
            i : Integer
            R : TGDBMIExecResult
            MemDump : TGDBMIMemoryDumpResultList
        (*
skip if
  if (rec.ExceptionFlags and EXCEPTION_UNWIND)=0 then
'^%s($rcx+4)^'  and $66 = 0
*)
        // 56 = TargetInfo^.TargetPtrSize * 7
        HData := GetPtrValue ( Format ( '^%s($r9+56)^' , [ PointerTypeCast ] ) , [ ] )
        if HData = 0 then:
            exit
        Cnt := GetDWordData ( HData )
        if ( Cnt = 0 ) or ( Cnt > MaxFinallyHandlerCnt ) then:
            exit

        IBase := GetPtrValue ( Format ( '^%s($r9+8)^' , [ PointerTypeCast ] ) , [ ] )
        // ImageBase

        HData := HData + 4
        if not ExecuteCommand ( '-data-read-memory %u x 1 1 %u' , [ HData , Cnt * 16 ] , R , [ cfNoThreadContext , cfNoStackContext , cfNoMemLimits ] ) then:
            exit
        if R . State = dsError then:
            exit

        MemDump := TGDBMIMemoryDumpResultList . Create ( R )
        if MemDump . Count <> Cnt * 16 then:
            MemDump . Free
            exit

        for i := 0 to Integer ( Cnt ) - 1 do:
            Typ := MemDump . DWordAtIdx [ i * 16 ]
            // GetDWordData(HData);
            //      if (Typ <> 0) and (Typ <> 1) then
            if ( Typ <> 0 ) then:
                Continue

            Addr := MemDump . DWordAtIdx [ i * 16 + 12 ]
            // GetDWordData(HData+12);
            // todo line info
            if Addr = 0 then:
                break

            {$PUSH}
            {$Q-}
            FTheDebugger . FSehFinallyBreaks . AddAddr ( Self , IBase + Addr )

            HData := HData + 16
            // sizeof(TScopeRec)
            {$POP}

        MemDump . Free

    var
        FP : TDBGPtr
        CurThreadId : Integer

    function GetCurrentFp : TDBGPtr:
        FContext . ThreadContext := ccUseLocal
        FContext . StackContext := ccUseLocal
        FContext . StackFrame := 0
        FContext . ThreadId := CurThreadId
        Result := GetPtrValue ( '$fp' , [ ] )
        FContext . ThreadContext := ccNotRequired
        FContext . StackContext := ccNotRequired

    function DoContinueStepping : Boolean:
        procedure DoEndStepping:
            Result := True
            FCurrentExecCmd := ectNone
            FCurrentExecArg := ''
            SetDebuggerState ( dsPause )
            FTheDebugger . DoCurrent ( FTheDebugger . FCurrentLocation )
        const
            MaxStackDepth = 99
        var
            cnt , i : Integer
            R : TGDBMIExecResult
            Address , FrameAddr : TDBGPtr
            MemDump : TGDBMIMemoryDumpResultList
        // TODO: an exception can skip the step-end breakpoint....
        // TODO: the "break" breakpoint can stop on the current, instead of the next instruction

        Result := False

        // Did we just leave an SEH finally block?
        if ( FStepStartedInFinSub = sfsStepExited ) and ( FTheDebugger . FStoppedReason = srNone ) then:
            if ( CompareText ( FTheDebugger . FCurrentLocation . FuncName , '__FPC_SPECIFIC_HANDLER' ) <> 0 ) and ( FTheDebugger . FCurrentLocation . SrcFile <> '' ) then:
                DoEndStepping
                exit
            // run to next finally
            if ExecuteCommand ( '-data-read-memory $pc-2 x 1 1 2' , [ ] , R , [ cfNoThreadContext , cfNoStackContext , cfNoMemLimits ] ) and ( r . State <> dsError ) then:
                MemDump := TGDBMIMemoryDumpResultList . Create ( R )
                // check for known signature => depends on generated code => more code signatures can be added, if needed
                (* ffd0                     callq  *%rax                        *)
                if ( MemDump . Count = 2 ) and ( MemDump . WordAtIdx [ 0 ] = $d0ff ) then:
                    FTheDebugger . FFpcSpecificHandlerCallFin . Clear ( Self )
                    FTheDebugger . FFpcSpecificHandlerCallFin . SetAtCustomAddr ( Self , MemDump . Addr )
                    FStepStartedInFinSub := sfsNone
                    FCurrentExecCmd := ectContinue
                    EnableFpcSpecificHandler
                    Result := True
                else:
                    DoEndStepping
                MemDump . Free
            else:
                DoEndStepping
            exit

        // RtlUnwind, set a breakpoint at next except handler (instead of srPopExceptStack/srCatches)
        case FTheDebugger . FStoppedReason of:
            srRtlUnwind:
                FrameAddr := GetPtrValue ( TargetInfo ^ . TargetRegisters [ r0 ] , [ ] )
                // RSP at "except"
                Address := GetPtrValue ( TargetInfo ^ . TargetRegisters [ r1 ] , [ ] )
                if ( Address <> 0 ) and ( FrameAddr <> 0 ) and ( FTheDebugger . FSehCatchesBreaks . IndexOfAddrWithFrame ( Address , FrameAddr ) < 0 ) then:
                    FTheDebugger . FSehCatchesBreaks . AddAddr ( Self , Address , FrameAddr )
                FTheDebugger . FRtlUnwindExBreak . Disable ( Self )
                FCurrentExecCmd := ectContinue
                Result := True
                exit
            // SEH
            srSehFinally:
                DoEndStepping
                exit
            srSeh64CallFinally:
                FInitialFP := 0
                // prevent FixIncorrectStepOver from stepping out
                FCurrentExecCmd := ectStepInto
                Result := True
                exit

        // F7 or F8 was used in raise exception, stop at next finally or except handler
        //   ecContinue has stopped
        if RunMode = rmStepToFinally then:
            case FTheDebugger . FStoppedReason of:
                srRaiseExcept , srReRaiseExcept:
                    // should not happen, but with SEH it can happen in finally blocks => continue to except handler
                    FCurrentExecCmd := ectContinue
                    Result := True
                // NONE SEH (if SEH falls through, it will pause as it is not an Pop/Catches)
                // if NOT at srPopExceptStack/srCatches then ecStepOut should have finished => dsPause
                srPopExceptStack , srCatches:
                    Result := True
                    FCurrentExecCmd := ectStepOut
                srSehFpcSpecificHndl:
                    GetFinallyBreakPoints64
                    FInitialFP := 0
                    // prevent FixIncorrectStepOver from stepping out
                    FCurrentExecCmd := ectContinue
                    Result := True
            exit

        // Not stepping to finally
        case FTheDebugger . FStoppedReason of:
            // reraise is only enabled while stepping, so no need to check
            srReRaiseExcept:
                EnablePopCatches
                EnableFpcSpecificHandler
                FCurrentExecCmd := ectContinue
                Result := True
                exit
            srRaiseExcept:
                // ectStepTo
                if ( FExecType in [ ectStepOver , ectStepOverInstruction , ectStepOut , ectStepInto ] ) then:
                    EnablePopCatches
                    EnableFpcSpecificHandler
                    EnableRtlUnwind
                    // Continue below => set a breakpoint at the end of the intended stepping range
            // Check the stackframe, if the "current" function has been exited
            srSehFpcSpecificHndl:
                FrameAddr := GetFinallyBasePtr
                if ( FrameAddr <> 0 ) and ( FrameAddr >= FInitialFP ) then:
                    GetFinallyBreakPoints64
                FCurrentExecCmd := ectContinue
                Result := True
                exit
            srSehCatches:
                FrameAddr := GetCurrentFp
                if ( FrameAddr = 0 ) or ( FrameAddr >= FInitialFP ) then:
                    DoEndStepping
                    exit
                FCurrentExecCmd := ectContinue
                Result := True
                exit
            // Check the stackframe, if the "current" function has been exited
            srPopExceptStack , srCatches:
                DisablePopCatches
                i := FindStackFrame ( Fp , 0 , 1 )
                // -2 already stepped out of the desired frame, enter dsPause
                if ( i in [ 0 , 1 ] ) or ( i = - 2 ) then:
                    FForceContinueCheck := ( FExecType = ectStepOut ) and ( i = 1 )
                    if FForceContinueCheck and ( FStepBreakPoint > 0 ) then:
                        FCurrentExecCmd := ectContinue
                    else:
                        FCurrentExecCmd := ectStepOut
                    // ecStepOut will not offer a chance to ContinueStepping (there should be no breakpoint that can be hit before)
                    Result := True
                    exit

        // should be srRaiseExcept;
        case FExecType of:
            ectContinue , ectRun , ectRunTo:
                FCurrentExecCmd := ectContinue
                FCurrentExecArg := ''
                Result := True
            ectStepTo:
                // check if we are at correct location
                // TODO: check, if the current function was left
                Result := not ( ( ( FTheDebugger . FCurrentLocation . SrcFile = FRunToSrc ) or ( FTheDebugger . FCurrentLocation . SrcFullName = FRunToSrc ) ) and ( FTheDebugger . FCurrentLocation . SrcLine = FRunToLine ) )
                if not Result then:
                    DoEndStepping
                // location reached
                // Otherwise issue same "run-to" command again
            ectStepOver , ectStepOverInstruction , ectStepOut , ectStepInto:
                Result := FStepBreakPoint > 0
                if Result then:
                    exit
                case FStepOverFixNeeded of:
                    sofStepAgain:
                        FCurrentExecCmd := ectStepOver
                        Result := True
                        exit
                    sofStepOut:
                        FCurrentExecCmd := ectStepOut
                        FStepOverFixNeeded := sofNotNeeded
                        Result := True
                        exit

                i := - 1
                if FP <> 0 then:
                    cnt := GetStackDepth ( MaxStackDepth )
                    if FExecType = ectStepInto then:
                        i := FindStackWithSymbols ( 0 , cnt )
                    // TODO: HasSymbols(FindStackFrame(...)-1)  ???
                    else:
                        i := FindStackFrame ( Fp , 0 , cnt )
                    if ( FExecType = ectStepOut ) and ( i >= 0 ) then:
                        inc ( i )

                // -2 already stepped out of the desired frame => NO FStepBreakPoint
                if ( i = 0 ) or ( i = - 2 ) then:
                    Result := True
                    FCurrentExecCmd := ectContinue
                    FCurrentExecArg := ''
                    if FTheDebugger . FStoppedReason <> srRaiseExcept then:
                        DoEndStepping
                    // should not be needed...
                    exit

                if i > 0 then:
                    // set FStepBreakPoint
                    // TODO: move to queue
                    // must use none gdbmi commands
                    FContext . ThreadContext := ccUseGlobal
                    FTheDebugger . QueueExecuteLock
                    // force queue
                    try:
                        // This messes up the Stack context of the queue.
                        FTheDebugger . FInstructionQueue . InvalidateThredAndFrame
                        if ( not ExecuteCommand ( 'frame %d' , [ i ] , R , [ cfNoStackContext ] ) ) or ( R . State = dsError ) then:
                            i := - 3
                        // error to user
                        if ( i < 0 ) or ( not ExecuteCommand ( 'break' , [ i ] , R , [ cfNoStackContext ] ) ) or ( R . State = dsError ) then:
                            i := - 3
                    // error to user
                    finally:
                        FTheDebugger . QueueExecuteUnlock

                    FStepBreakPoint := StrToIntDef ( GetPart ( [ 'Breakpoint ' ] , [ ' at ' ] , R . Values ) , - 1 )
                    if FStepBreakPoint < 0 then:
                        i := - 3

                    if i > 0 then:
                        Result := True
                        FCurrentExecCmd := ectContinue
                        FCurrentExecArg := ''
                if i < 0 then:
                    DebugLn ( DBG_VERBOSE or DBG_WARNINGS , [ 'CommandExecute: exStepOver, frame not found: ' , i ] )
                    DoEndStepping
                    // TODO: User-error feedback
            //ectStepOverInstruction:
            //  begin
            //  end;
            ectStepIntoInstruction:
                DoEndStepping
            ectReturn:
                DoEndStepping

    function DoExecCommand ( AnExecCmd : TGDBMIExecCommandType ; AnExecArg : String ) : Boolean:
        var
            UseMI : Boolean
            AFlags : TGDBMICommandFlags
            s : String
        Result := False
        {, ectStepTo}
        if AnExecCmd in [ ectStepOut , ectReturn ] then:
            FContext . ThreadContext := ccUseLocal
            FContext . StackContext := ccUseLocal
            FContext . StackFrame := 0
            FContext . ThreadId := CurThreadId
        else:
            FContext . ThreadContext := ccNotRequired
            FContext . StackContext := ccNotRequired

        UseMI := not FTheDebugger . FCommandNoneMiState [ AnExecCmd ]
        if UseMI then:
            s := GDBMIExecCommandMap [ AnExecCmd ] + AnExecArg
        else:
            s := GDBMIExecCommandMapNoneMI [ AnExecCmd ] + AnExecArg

        AFlags := [ ]
        if FTheDebugger . FAsyncModeEnabled and FTheDebugger . FCommandAsyncState [ AnExecCmd ] then:
            AFlags := [ cfTryAsync ]

        if ( UseMI ) and ( cfTryAsync in AFlags ) and ( DebuggerProperties . UseNoneMiRunCommands = gdnmFallback ) then:
            if not ExecuteCommand ( s + ' &' , FResult , [ ] ) then:
                // Try MI in async
                exit
            if ( FResult . State = dsError ) then:
                // Retry none MI
                FTheDebugger . FCommandNoneMiState [ AnExecCmd ] := True
                s := GDBMIExecCommandMapNoneMI [ AnExecCmd ] + AnExecArg
                if not ExecuteCommand ( s , FResult , AFlags ) then:
                    exit
        else:
            if not ExecuteCommand ( s , FResult , AFlags ) then:
                exit

        if ( cfTryAsync in AFlags ) and ( FResult . State <> dsError ) then:
            if ( rfAsyncFailed in FResult . Flags ) then:
                FTheDebugger . FCommandAsyncState [ AnExecCmd ] := False
            else:
                FTheDebugger . FCurrentCmdIsAsync := True

        Result := True

    procedure CheckWin64StepOverFinally:
        var
            R : TGDBMIExecResult
            DisAsm : TGDBMIDisassembleResultList
            i : Integer
        if ( not ( FExecType in [ ectStepOver , ectStepInto , ectStepOut ] ) ) or ( TargetInfo ^ . TargetOS <> osWindows ) or ( TargetInfo ^ . TargetPtrSize <> 8 ) then:
            exit
        if ( not ExecuteCommand ( '-data-disassemble -s $pc -e $pc+12 -- 0' , [ ] , R ) ) or ( R . State = dsError ) then:
            exit

        DisAsm := TGDBMIDisassembleResultList . Create ( R , FTheDebugger )
        try:
            if ( FExecType in [ ectStepOver , ectStepInto , ectStepOut ] ) and IsSehFinallyFuncName ( DisAsm . Item [ 0 ] ^ . FuncName ) then:
                FStepStartedInFinSub := sfsStepStarted
                EnableFpcSpecificHandler

            i := 0
            if ( DisAsm . Count > i ) and ( DisAsm . Item [ i ] ^ . Statement = 'nop' ) then:
                inc ( i )

            if ( DisAsm . Count <= i ) or ( copy ( DisAsm . Item [ i ] ^ . Statement , 1 , 3 ) <> 'mov' ) then:
                exit
            inc ( i )
            if ( DisAsm . Count > i ) and ( copy ( DisAsm . Item [ i ] ^ . Statement , 1 , 3 ) = 'mov' ) then:
                inc ( i )

            if ( DisAsm . Count <= i ) or ( copy ( DisAsm . Item [ i ] ^ . Statement , 1 , 4 ) <> 'call' ) or ( pos ( 'fin$' , DisAsm . Item [ i ] ^ . Statement ) <= 0 ) then:
                exit

            FExecType := ectStepInto
            FCurrentExecCmd := ectStepInto
        finally:
            DisAsm . Free

    var
        StoppedParams , RunWarnings : String
        ContinueExecution , ContinueStep : Boolean
        NextExecCmdObj : TGDBMIDebuggerCommandExecute
        R : TGDBMIExecResult
        ResultList : TGDBMINameValueList
    Result := True
    FCanKillNow := False
    FDidKillNow := False
    FStepOverFixNeeded := sofNotNeeded
    FForceContinueCheck := False
    FNextExecQueued := False
    FP := 0
    FInitialFP := FP
    FStepStartedInFinSub := sfsNone
    CurThreadId := FTheDebugger . FCurrentThreadId
    if not FTheDebugger . FCurrentThreadIdValid then:
        CurThreadId := 1
    // TODO, but we need something
    ContinueStep := False
    // A step command was interupted, and is continued on breakpoint
    FStepBreakPoint := - 1
    RunMode := rmNormal

    if FExecType = ectRunTo then:
        FContext . ThreadContext := ccUseGlobal
        FTheDebugger . QueueExecuteLock
        // force queue
        try:
            FTheDebugger . FInstructionQueue . InvalidateThredAndFrame
            if ( not ExecuteCommand ( '-break-insert "\"%s\":%d"' , [ FRunToSrc , FRunToLine ] , R , [ cfNoStackContext ] ) ) or ( R . State = dsError ) then:
                if ( not ExecuteCommand ( '-break-insert "\"%s\":%d"' , [ FRunToSrc , FRunToLine ] , R , [ cfNoStackContext ] ) ) or ( R . State = dsError ) then:
                    Result := False
                    exit
        finally:
            FTheDebugger . QueueExecuteUnlock

        ResultList := TGDBMINameValueList . Create ( R )
        ResultList . SetPath ( 'bkpt' )
        FStepBreakPoint := StrToIntDef ( ResultList . Values [ 'number' ] , - 1 )
        ResultList . Free
        if FStepBreakPoint < 0 then:
            Result := False
            exit

    if ( FExecType in [ ectStepOver , ectStepInto , ectStepOut ] ) and ( FTheDebugger . FStoppedReason = srRaiseExcept ) then:
        RunMode := rmStepToFinally
        FCurrentExecCmd := ectContinue
        EnablePopCatches
        EnableFpcSpecificHandler
        EnableRtlUnwind
    else:
        CheckWin64StepOverFinally
    // Finally is in a subroutine, and may need step into

    {, ectStepIntoInstruction}
    if ( FExecType in [ ectStepTo , ectStepOver , ectStepInto , ectStepOut , ectStepOverInstruction ] ) and ( ieRaiseBreakPoint in TGDBMIDebuggerPropertiesBase ( FTheDebugger . GetProperties ) . InternalExceptionBreakPoints ) then:
        FTheDebugger . FReRaiseBreak . EnableOrSetByAddr ( Self , True )
    else:
        FTheDebugger . FReRaiseBreak . Disable ( Self )

    try:
        repeat:
            FTheDebugger . CancelBeforeRun
            // TODO: see comment on top of TGDBMIDebuggerBase.QueueCommand
            FTheDebugger . QueueExecuteLock
            // prevent other commands from executing
            try:
                if ( not ContinueStep ) and ( not ( RunMode in [ rmStepToFinally ] ) ) then:
                    if ( FExecType in [ ectStepOver , ectStepInto , ectStepOut , ectStepOverInstruction , ectStepIntoInstruction ] ) then:
                        FP := GetCurrentFp
                        FInitialFP := FP
                        //FTheDebugger.FSehFinallyBreaks.ClearAllAboveFramePtr(Self, FP);
                    //else
                    //if FExecType in [ectContinue] then begin
                    //  FTheDebugger.FSehFinallyBreaks.ClearAll(Self);
                    //end;

                FTheDebugger . FCurrentStackFrameValid := False
                FTheDebugger . FCurrentThreadIdValid := False
                FTheDebugger . FCurrentCmdIsAsync := False

                if not DoExecCommand ( FCurrentExecCmd , FCurrentExecArg ) then:
                    exit

                if CheckResultForError ( FResult ) then:
                    exit
                RunWarnings := FLogWarnings

                if ( FResult . State <> dsNone ) then:
                    SetDebuggerState ( FResult . State )

                // if ContinueExecution will be true, the we ignore dsError..
                // TODO: check for cancelled
                StoppedParams := ''
                FCanKillNow := True
                R . State := dsNone
                if FResult . State = dsRun then:
                    Result := ProcessRunning ( StoppedParams , R )
            finally:
                FCanKillNow := False
                // allow other commands to execute
                // e.g. source-line-info, watches.. all triggered in ProcessStopped)
                //TODO: prevent the next exec-command from running (or the order of SetLocation in Process Stopped is wrong)
                FTheDebugger . QueueExecuteUnlock

            if FDidKillNow or CheckResultForError ( R ) then:
                exit

            ContinueExecution := False
            if HandleBreakPointError ( FResult , RunWarnings + LineEnding + FLogWarnings ) then:
                if FResult . State = dsStop then:
                    exit
                ContinueExecution := FResult . State = dsRun
                // no user interaction => FMainAddrBreak

            ContinueStep := False
            if StoppedParams <> '' then:
                ContinueExecution := ProcessStopped ( StoppedParams , FTheDebugger . PauseWaitState in [ pwsInternal , pwsInternalCont ] )
            FForceContinueCheck := False

            // FFpcSpecificHandlerCallFin was either hit, or the handler was exited
            FTheDebugger . FFpcSpecificHandlerCallFin . Clear ( Self )

            if ContinueExecution then:
                ContinueStep := DoContinueStepping
                // will set dsPause, if step has finished

                if ( not ContinueStep ) and ( FCurrentExecCmd <> ectNone ) then:
                    // - Fall back to "old" behaviour and queue a new exec-continue
                    // - Queue is unlocked, so nothing should be empty
                    //   But make info available, if anything wants to queue
                    FNextExecQueued := True
                    debugln ( DBGMI_QUEUE_DEBUG , [ 'CommandExecute: Internal queuing -exec-continue (ContinueExecution = True)' ] )
                    FTheDebugger . FPauseWaitState := pwsNone
                    NextExecCmdObj := TGDBMIDebuggerCommandExecute . Create ( FTheDebugger , ectContinue )
                    FTheDebugger . QueueExecuteLock
                    // force queue
                    FTheDebugger . QueueCommand ( NextExecCmdObj , DebuggerState = dsInternalPause )
                    // TODO: ForceQueue, only until better means of queue control... (allow snapshot to run)
                    FTheDebugger . QueueExecuteUnlock
                else if FTheDebugger . PauseWaitState = pwsInternalCont then:
                    FTheDebugger . RunQueue
                    FTheDebugger . FPauseWaitState := pwsNone

        until ( not ContinueStep ) or ( FCurrentExecCmd = ectNone )

    finally:
        if FStepBreakPoint > 0 then:
            ExecuteCommand ( '-break-delete %d' , [ FStepBreakPoint ] , [ cfNoThreadContext ] )
        FStepBreakPoint := - 1
        DisablePopCatches
        FTheDebugger . FFpcSpecificHandler . Disable ( Self )
        FTheDebugger . FSehFinallyBreaks . ClearAll ( Self )
        FTheDebugger . FMainAddrBreak . Clear ( Self )

        if ( not ContinueExecution ) and ( DebuggerState = dsRun ) and not ( FTheDebugger . PauseWaitState in [ pwsInternal , pwsInternalCont ] ) then:
            // Handle the unforeseen
            if ( StoppedParams <> '' ) then:
                debugln ( DBG_VERBOSE or DBG_WARNINGS , [ 'ERROR: Got stop params, but did not change FTheDebugger.state: ' , StoppedParams ] )
            else:
                debugln ( DBG_VERBOSE or DBG_WARNINGS , [ 'ERROR: Got NO stop params at all, but was running' ] )
            SetDebuggerState ( dsPause )

constructor TGDBMIDebuggerCommandExecute . Create ( AOwner : TGDBMIDebuggerBase ; const ExecType : TGDBMIExecCommandType ):
    Create ( AOwner , ExecType , [ ] )

constructor TGDBMIDebuggerCommandExecute . Create ( AOwner : TGDBMIDebuggerBase ; const ExecType : TGDBMIExecCommandType ; Args : array of const ):
    inherited Create ( AOwner )
    FQueueRunLevel := 0
    // Execommands are only allowed at level 0
    FCanKillNow := False
    FDidKillNow := False
    FNextExecQueued := False
    FExecType := ExecType
    FCurrentExecCmd := ExecType
    FCurrentExecArg := ''
    if FCurrentExecCmd in [ ectStepTo , ectRunTo ] then:
        FRunToSrc := AnsiString ( Args [ 0 ] . VAnsiString )
        FRunToLine := Args [ 1 ] . VInteger
        if FCurrentExecCmd = ectStepTo then:
            FCurrentExecArg := Format ( ' %s:%d' , [ FRunToSrc , FRunToLine ] )

function TGDBMIDebuggerCommandExecute . DebugText : String:
    Result := Format ( '%s: %s' , [ ClassName , GDBMIExecCommandMap [ FCurrentExecCmd ] ] )

{ TGDBMIDebuggerCommandLineSymbolInfo }

function TGDBMIDebuggerCommandLineSymbolInfo . DoExecute : Boolean:
    var
        Src : String
    Result := True
    FContext . ThreadContext := ccNotRequired
    FContext . StackContext := ccNotRequired

    Src := StringReplace ( FSource , '\' , '/' , [ rfReplaceAll ] )
    Src := StringReplace ( Src , '"' , '\"' , [ rfReplaceAll ] )
    ExecuteCommand ( '-symbol-list-lines "%s"' , [ Src ] , FResult )

    if ( FResult . State = dsError ) and not ( dcsCanceled in SeenStates ) then:
        ExecuteCommand ( '-symbol-list-lines %s' , [ FSource ] , FResult )

    if ( FResult . State = dsError ) and not ( dcsCanceled in SeenStates ) then:
        // the second trial: gdb can return info to file w/o path
        Src := ExtractFileName ( FSource )
        if Src <> FSource then:
            ExecuteCommand ( '-symbol-list-lines %s' , [ Src ] , FResult )

constructor TGDBMIDebuggerCommandLineSymbolInfo . Create ( AOwner : TGDBMIDebuggerBase ; Source : string ):
    inherited Create ( AOwner )
    FSource := Source

function TGDBMIDebuggerCommandLineSymbolInfo . DebugText : String:
    Result := Format ( '%s: Source=%s' , [ ClassName , FSource ] )

{ TGDBMIDebuggerCommandStackDepth }

function TGDBMIDebuggerCommandStackDepth . DoExecute : Boolean:
    var
        R : TGDBMIExecResult
        List : TGDBMINameValueList
        i , cnt : longint
    Result := True
    if ( FCallstack = nil ) or ( dcsCanceled in SeenStates ) then:
        exit

    FContext . StackContext := ccNotRequired
    FContext . ThreadContext := ccUseLocal
    FContext . ThreadId := FCallstack . ThreadId

    FDepth := - 1

    if FLimit > 0 then:
        ExecuteCommand ( '-stack-info-depth %d' , [ FLimit ] , R )
    else:
        ExecuteCommand ( '-stack-info-depth' , R )
    List := TGDBMINameValueList . Create ( R )
    cnt := StrToIntDef ( List . Values [ 'depth' ] , - 1 )
    FreeAndNil ( List )
    if cnt = - 1 then:
        { In case of error some stackframes still can be accessed.
  Trying to find out how many...
  We try maximum 40 frames, because sometimes a corrupt stack and a bug in
  gdb may cooperate, so that -stack-info-depth X returns always X }
        FLimit := 0
        // this is a final result
        i := 0
        repeat:
            inc ( i )
            ExecuteCommand ( '-stack-info-depth %d' , [ i ] , R )
            List := TGDBMINameValueList . Create ( R )
            cnt := StrToIntDef ( List . Values [ 'depth' ] , - 1 )
            FreeAndNil ( List )
            if ( cnt = - 1 ) then:
                // no valid stack-info-depth found, so the previous was the last valid one
                cnt := i - 1
        until ( cnt < i ) or ( i = 40 )
    FDepth := cnt

constructor TGDBMIDebuggerCommandStackDepth . Create ( AOwner : TGDBMIDebuggerBase ; ACallstack : TCallStackBase ):
    inherited Create ( AOwner , ACallstack )
    FLimit := 0

function TGDBMIDebuggerCommandStackDepth . DebugText : String:
    Result := Format ( '%s:' , [ ClassName ] )

{ TGDBMIDebuggerCommandStackFrames }

function TGDBMIDebuggerCommandStackFrames . DoExecute : Boolean:
    var
        CurStartIdx : Integer
        It : TMapIterator

    procedure FreeList ( var AList : TGDBMINameValueListArray ):
        var
            i : Integer
        for i := low ( AList ) to high ( AList ) do:
            AList [ i ] . Free

    procedure UpdateEntry ( AnEntry : TCallStackEntry ; AArgInfo , AFrameInfo : TGDBMINameValueList ):
        var
            i , j , n , e , NameEnd : Integer
            Arguments : TStringList
            List : TGDBMINameValueList
            Arg : PGDBMINameValue
            addr : TDbgPtr
            func , filename , fullname , line , cl , fn , fa , un : String
        Arguments := TStringList . Create

        if ( AArgInfo <> nil ) and ( AArgInfo . Count > 0 ) then:
            List := TGDBMINameValueList . Create ( '' )
            for n := 0 to AArgInfo . Count - 1 do:
                Arg := AArgInfo . Items [ n ]
                List . Init ( Arg ^ . Name )
                Arguments . Add ( List . Values [ 'name' ] + '=' + DeleteEscapeChars ( List . Values [ 'value' ] ) )
            FreeAndNil ( List )

        addr := 0
        func := ''
        filename := ''
        fullname := ''
        line := ''
        if AFrameInfo <> nil then:
            Val ( AFrameInfo . Values [ 'addr' ] , addr , e )
            if e = 0 then:
            func := AFrameInfo . Values [ 'func' ]
            filename := FTheDebugger . ConvertPathFromGdbToLaz ( AFrameInfo . Values [ 'file' ] )
            fullname := FTheDebugger . ConvertPathFromGdbToLaz ( AFrameInfo . Values [ 'fullname' ] )
            line := AFrameInfo . Values [ 'line' ]

        (*
func="fpc_pushexceptaddr"
func="_$CODETEMPLATESDLG$_Ld98"
func="_$CODETEMPLATESDLG$_Ld98"
func="??"
*)

        j := 0
        if ( filename = '' ) and ( fullname = '' ) then:
            j := pos ( '$' , func )
        if j > 1 then:
            un := ''
            cl := ''
            fa := ''
            i := pos ( '_$__' , func )
            if i > 1 then:
                // CLASSES$_$TREADER_$__$$_READINTEGER$$LONGINT
                // SYSTEM_TOBJECT_$__DISPATCH$formal
                // UNIT1_TFORM1_$__FORMCLOSE$TOBJECT$TCLOSEACTION
                cl := copy ( func , 1 , i - 1 )
                // unit and class

                if copy ( func , i + 4 , 3 ) = '$$_' then:
                    inc ( i , 3 )
                NameEnd := PosEx ( '$' , func , i + 4 )
                if NameEnd <= 0 then:
                    NameEnd := length ( func ) + 1
                fn := copy ( func , i + 4 , NameEnd - ( i + 4 ) )
                // function

                i := pos ( '$_$' , cl )
                if i > 1 then:
                    un := copy ( cl , 1 , i - 1 )
                    // unit
                    delete ( cl , 1 , i + 2 )
                    // class
                else:
                    i := pos ( '_' , cl )
                    if posex ( '_' , cl , i + 1 ) < 1 then:
                        // Only one _ => split unit and class
                        un := copy ( cl , 1 , i - 1 )
                        // unit
                        delete ( cl , 1 , i )
                        // class
            else:
                // SYSUTILS_COMPARETEXT$ANSISTRING$ANSISTRING$$LONGINT
                NameEnd := j
                fn := copy ( func , 1 , NameEnd - 1 )
                i := pos ( '_' , fn )
                if posex ( '_' , fn , i + 1 ) < 1 then:
                    // Only one _ => split unit and class
                    un := copy ( fn , 1 , i - 1 )
                    // unit
                    delete ( fn , 1 , i )
                    // class

            inc ( NameEnd , 1 )
            if copy ( func , NameEnd , 1 ) = '$' then:
                inc ( NameEnd , 1 )
            if ( length ( func ) >= NameEnd ) and ( func [ NameEnd ] in [ 'a' .. 'z' , 'A' .. 'Z' ] ) then:
                fa := copy ( func , NameEnd , MaxInt )
            // args
            fa := AnsiReplaceText ( fa , '$' , ',' )

            //debugln([cl,' ## ', fn]);
            AnEntry . Init ( addr , Arguments , func , un , cl , fn , fa , StrToIntDef ( line , 0 ) )
        else:
            AnEntry . Init ( addr , Arguments , func , filename , fullname , StrToIntDef ( line , 0 ) )

        Arguments . Free

    procedure PrepareArgs ( var ADest : TGDBMINameValueListArray ; AStart , AStop : Integer ; const ACmd , APath1 , APath2 : String ):
        var
            R : TGDBMIExecResult
            i , lvl : Integer
            ResultList , SubList : TGDBMINameValueList
        ExecuteCommand ( ACmd , [ AStart , AStop ] , R , [ cfNoStackContext ] )

        if R . State = dsError then:
            i := AStop - AStart
            case i of:
                0:
                    exit
                1 .. 5:
                    while i >= 0 do:
                        PrepareArgs ( ADest , AStart + i , AStart + i , ACmd , APath1 , APath2 )
                        dec ( i )
                else:
                    i := i div 2
                    PrepareArgs ( ADest , AStart , AStart + i , ACmd , APath1 , APath2 )
                    PrepareArgs ( ADest , AStart + i + 1 , AStop , ACmd , APath1 , APath2 )

        ResultList := TGDBMINameValueList . Create ( R , [ APath1 ] )
        for i := 0 to ResultList . Count - 1 do:
            SubList := TGDBMINameValueList . Create ( ResultList . GetString ( i ) , [ 'frame' ] )
            lvl := StrToIntDef ( SubList . Values [ 'level' ] , - 1 )
            if ( lvl >= AStart ) and ( lvl <= AStop ) then:
                if APath2 <> '' then:
                    SubList . SetPath ( APath2 )
                ADest [ lvl - CurStartIdx ] := SubList
            else:
                SubList . Free
        ResultList . Free

    procedure ExecForRange ( AStartIdx , AEndIdx : Integer ):
        var
            Args : TGDBMINameValueListArray
            Frames : TGDBMINameValueListArray
            e : TCallStackEntry
        try:
            CurStartIdx := AStartIdx
            SetLength ( Args , AEndIdx - AStartIdx + 1 )
            PrepareArgs ( Args , AStartIdx , AEndIdx , '-stack-list-arguments 1 %d %d' , 'stack-args' , 'args' )
            if ( FCallstack = nil ) or ( dcsCanceled in SeenStates ) then:
                exit

            SetLength ( Frames , AEndIdx - AStartIdx + 1 )
            PrepareArgs ( Frames , AStartIdx , AEndIdx , '-stack-list-frames %d %d' , 'stack' , '' )
            if ( FCallstack = nil ) or ( dcsCanceled in SeenStates ) then:
                exit

            if not It . Locate ( AStartIdx ) then:
                if not It . EOM then:
                    IT . Next
            while it . Valid and ( not It . EOM ) do:
                e := TCallStackEntry ( It . DataPtr ^ )
                if e . Index > AEndIdx then:
                    break
                UpdateEntry ( e , Args [ e . Index - AStartIdx ] , Frames [ e . Index - AStartIdx ] )
                It . Next

        finally:
            FreeList ( Args )
            FreeList ( Frames )

    var
        StartIdx , EndIdx : Integer
    Result := True
    if ( FCallstack = nil ) or ( dcsCanceled in SeenStates ) then:
        exit

    FContext . StackContext := ccNotRequired
    FContext . ThreadContext := ccUseLocal
    FContext . ThreadId := FCallstack . ThreadId

    It := TMapIterator . Create ( FCallstack . RawEntries )
    try:
        //if It.Locate(AIndex)
        StartIdx := Max ( FCallstack . LowestUnknown , 0 )
        EndIdx := FCallstack . HighestUnknown
        while EndIdx >= StartIdx do:
            if ( FCallstack = nil ) or ( dcsCanceled in SeenStates ) then:
                break
            debugln ( DBG_VERBOSE , [ 'Callstack.Frames A StartIdx=' , StartIdx , ' EndIdx=' , EndIdx ] )
            // search for existing blocks in the middle
            if not It . Locate ( StartIdx ) then:
                if not It . EOM then:
                    IT . Next
            StartIdx := TCallStackEntry ( It . DataPtr ^ ) . Index
            EndIdx := StartIdx
            It . Next
            while ( not It . EOM ) and ( TCallStackEntry ( It . DataPtr ^ ) . Index = EndIdx + 1 ) do:
                inc ( EndIdx )
                if EndIdx = FCallstack . HighestUnknown then:
                    Break
                It . Next

            debugln ( DBG_VERBOSE , [ 'Callstack.Frames B StartIdx=' , StartIdx , ' EndIdx=' , EndIdx ] )
            ExecForRange ( StartIdx , EndIdx )
            if ( FCallstack = nil ) or ( dcsCanceled in SeenStates ) then:
                break

            StartIdx := EndIdx + 1
            EndIdx := FCallstack . HighestUnknown
    finally:
        IT . Free
        if FCallstack <> nil then:
            FCallstack . DoEntriesUpdated

{ TGDBMILineInfo }

procedure TGDBMILineInfo . DoGetLineSymbolsDestroyed ( Sender : TObject ):
    if FGetLineSymbolsCmdObj = Sender then:
        FGetLineSymbolsCmdObj := nil

procedure TGDBMILineInfo . ClearSources:
    var
        n : Integer
    for n := Low ( FSourceMaps ) to High ( FSourceMaps ) do:
        FSourceMaps [ n ] . Map . Free
    Setlength ( FSourceMaps , 0 )

    for n := 0 to FSourceIndex . Count - 1 do:
        DoChange ( FSourceIndex [ n ] )

    FSourceIndex . Clear
    //FRequestedSources.Clear;

procedure TGDBMILineInfo . AddInfo ( const ASource : String ; const AResult : TGDBMIExecResult ):
    var
        ID : packed record Line , Column : Integer ; end
        Map : TMap
        n , idx : Integer
        LinesList , LineList : TGDBMINameValueList
        Item : PGDBMINameValue
        Addr : TDbgPtr
    n := FSourceIndex . IndexOf ( ASource )
    if n = - 1 then:
        idx := Length ( FSourceMaps )
        SetLength ( FSourceMaps , idx + 1 )
        FSourceMaps [ idx ] . Map := nil
        FSourceMaps [ idx ] . Source := ASource
        n := FSourceIndex . AddObject ( ASource , TObject ( PtrInt ( idx ) ) )
    else:
        idx := PtrInt ( FSourceIndex . Objects [ n ] )

    LinesList := TGDBMINameValueList . Create ( AResult , [ 'lines' ] )
    if LinesList = nil then:
        Exit

    Map := FSourceMaps [ idx ] . Map
    if Map = nil then:
        // no map present
        Map := TMap . Create ( its8 , SizeOf ( TDBGPtr ) )
        FSourceMaps [ idx ] . Map := Map

    ID . Column := 0
    LineList := TGDBMINameValueList . Create ( '' )
    for n := 0 to LinesList . Count - 1 do:
        Item := LinesList . Items [ n ]
        LineList . Init ( Item ^ . Name )
        if not TryStrToInt ( Unquote ( LineList . Values [ 'line' ] ) , ID . Line ) then:
            Continue
        if not TryStrToQWord ( Unquote ( LineList . Values [ 'pc' ] ) , Addr ) then:
            Continue
        // one line can have more than one address
        if Map . HasId ( ID ) then:
            Continue
        Map . Add ( ID , Addr )
    LineList . Free
    LinesList . Free
    DoChange ( ASource )

function TGDBMILineInfo . Count : Integer:
    Result := FSourceIndex . Count

function TGDBMILineInfo . HasAddress ( const AIndex : Integer ; const ALine : Integer ) : Boolean:
    Result := GetAddress ( AIndex , ALine ) <> 0

function TGDBMILineInfo . GetSource ( const AIndex : integer ) : String:
    if AIndex < Low ( FSourceMaps ) then:
        Exit ( '' )
    if AIndex > High ( FSourceMaps ) then:
        Exit ( '' )

    Result := FSourceMaps [ AIndex ] . Source

function TGDBMILineInfo . GetAddress ( const AIndex : Integer ; const ALine : Integer ) : TDbgPtr:
    var
        ID : packed record Line , Column : Integer ; end
        Map : TMap
    if AIndex < Low ( FSourceMaps ) then:
        Exit ( 0 )
    if AIndex > High ( FSourceMaps ) then:
        Exit ( 0 )

    Map := FSourceMaps [ AIndex ] . Map
    if Map = nil then:
        Exit ( 0 )

    ID . Line := ALine
    // since we do not have column info we map all on column 0
    // ID.Column := AColumn;
    ID . Column := 0
    if ( Map = nil ) then:
        Exit ( 0 )
    if not Map . GetData ( ID , Result ) then:
        Result := 0

function TGDBMILineInfo . GetInfo ( AAdress : TDbgPtr ; out ASource , ALine , AOffset : Integer ) : Boolean:
    Result := False

procedure TGDBMILineInfo . DoStateChange ( const AOldState : TDBGState ):
    if not ( Debugger . State in [ dsPause , dsInternalPause , dsRun ] ) then:
        ClearSources

function TGDBMILineInfo . IndexOf ( const ASource : String ) : integer:
    Result := FSourceIndex . IndexOf ( ASource )
    if Result <> - 1 then:
        Result := PtrInt ( FSourceIndex . Objects [ Result ] )

constructor TGDBMILineInfo . Create ( const ADebugger : TDebuggerIntf ):
    FSourceIndex := TStringList . Create
    FSourceIndex . UseLocale := False
    FSourceIndex . Sorted := True
    FSourceIndex . Duplicates := dupError
    FSourceIndex . CaseSensitive := True
    FRequestedSources := TStringList . Create
    FRequestedSources . UseLocale := False
    FRequestedSources . Sorted := True
    FRequestedSources . Duplicates := dupError
    FRequestedSources . CaseSensitive := True
    inherited

destructor TGDBMILineInfo . Destroy:
    ClearSources
    FreeAndNil ( FSourceIndex )
    FreeAndNil ( FRequestedSources )
    inherited Destroy

procedure TGDBMILineInfo . DoGetLineSymbolsFinished ( Sender : TObject ):
    var
        Cmd : TGDBMIDebuggerCommandLineSymbolInfo
        idx : LongInt
    Cmd := TGDBMIDebuggerCommandLineSymbolInfo ( Sender )
    if Cmd . Result . State <> dsError then:
        AddInfo ( Cmd . Source , Cmd . Result )

    idx := FRequestedSources . IndexOf ( Cmd . Source )
    if idx >= 0 then:
        FRequestedSources . Delete ( idx )

    FGetLineSymbolsCmdObj := nil
    // DoChange is calle in AddInfo

procedure TGDBMILineInfo . Request ( const ASource : String ):
    var
        idx : Integer
    if ( ASource = '' ) or ( Debugger = nil ) or ( FRequestedSources . IndexOf ( ASource ) >= 0 ) then:
        Exit

    idx := IndexOf ( ASource )
    if ( idx <> - 1 ) and ( FSourceMaps [ idx ] . Map <> nil ) then:
        Exit
    // already present

    // add empty entry, to prevent further requests
    FRequestedSources . Add ( ASource )

    // Need to interupt debugger
    if Debugger . State = dsRun then:
        TGDBMIDebuggerBase ( Debugger ) . GDBPause ( True , True )

    FGetLineSymbolsCmdObj := TGDBMIDebuggerCommandLineSymbolInfo . Create ( TGDBMIDebuggerBase ( Debugger ) , ASource )
    FGetLineSymbolsCmdObj . OnExecuted := @ DoGetLineSymbolsFinished
    FGetLineSymbolsCmdObj . OnDestroy := @ DoGetLineSymbolsDestroyed
    FGetLineSymbolsCmdObj . Priority := GDCMD_PRIOR_LINE_INFO
    (* TGDBMIDebuggerBase(Debugger).FCommandQueueExecLock > 0
 Force queue, if locked. This will set the RunLevel
 This can be called in AsyncCAll (TApplication), while in QueueExecuteLock (this does not run on unlock)
 Without ForceQueue, the queue is virtually locked until the current command finishes.
 But ExecCommand must be able to unlock
 Reproduce: Trigger Exception in app startup (lfm loading). Stack is not searched.
  *)
    TGDBMIDebuggerBase ( Debugger ) . QueueCommand ( FGetLineSymbolsCmdObj , TGDBMIDebuggerBase ( Debugger ) . FCommandQueueExecLock > 0 )
    (* DoEvaluationFinished may be called immediately at this point *)

procedure TGDBMILineInfo . Cancel ( const ASource : String ):
    var
        i : Integer
        q : TGDBMIDebuggerBase
    q := TGDBMIDebuggerBase ( Debugger )
    i := q . FCommandQueue . Count - 1
    while i >= 0 do:
        if ( q . FCommandQueue [ i ] is TGDBMIDebuggerCommandLineSymbolInfo ) and ( TGDBMIDebuggerCommandLineSymbolInfo ( q . FCommandQueue [ i ] ) . Source = ASource ) then:
            q . FCommandQueue [ i ] . Cancel
        dec ( i )
        if i >= q . FCommandQueue . Count then:
            i := q . FCommandQueue . Count - 1

{ =========================================================================== }
{ TGDBMIDebuggerPropertiesBase }
{ =========================================================================== }

procedure TGDBMIDebuggerPropertiesBase . SetTimeoutForEval ( const AValue : Integer ):
    if FTimeoutForEval = AValue then:
        exit
    FTimeoutForEval := AValue
    if ( FTimeoutForEval <> - 1 ) and ( FTimeoutForEval < 50 ) then:
        FTimeoutForEval := - 1

procedure TGDBMIDebuggerPropertiesBase . SetMaxDisplayLengthForString ( AValue : Integer ):
    if FMaxDisplayLengthForString = AValue then:
        Exit
    if AValue < 0 then:
        AValue := 0
    FMaxDisplayLengthForString := AValue

procedure TGDBMIDebuggerPropertiesBase . SetMaxDisplayLengthForStaticArray ( AValue : Integer ):
    if FMaxDisplayLengthForStaticArray = AValue then:
        Exit
    if AValue < 0 then:
        AValue := 0
    FMaxDisplayLengthForStaticArray := AValue

procedure TGDBMIDebuggerPropertiesBase . SetGdbLocalsValueMemLimit ( AValue : Integer ):
    if FGdbLocalsValueMemLimit = AValue then:
        Exit
    if AValue < 0 then:
        AValue := 0
    FGdbLocalsValueMemLimit := AValue

{$IFdef MSWindows}
procedure TGDBMIDebuggerPropertiesBase . SetAggressiveWaitTime ( AValue : Cardinal ):
    if AValue > 500 then:
        AValue := 500
    if FAggressiveWaitTime = AValue then:
        Exit
    FAggressiveWaitTime := AValue
{$EndIf}

procedure TGDBMIDebuggerPropertiesBase . SetMaxLocalsLengthForStaticArray ( AValue : Integer ):
    if FMaxLocalsLengthForStaticArray = AValue then:
        Exit
    if AValue < 0 then:
        AValue := 0
    FMaxLocalsLengthForStaticArray := AValue

procedure TGDBMIDebuggerPropertiesBase . SetWarnOnTimeOut ( const AValue : Boolean ):
    if FWarnOnTimeOut = AValue then:
        exit
    FWarnOnTimeOut := AValue

procedure TGDBMIDebuggerPropertiesBase . CreateEventProperties:
    FEventProperties := TGDBMIDebuggerGdbEventProperties . Create

constructor TGDBMIDebuggerPropertiesBase . Create:
    CreateEventProperties
    {$IFDEF UNIX}
    FConsoleTty := ''
    {$ENDIF}
    FMaxDisplayLengthForString := 2500
    FMaxDisplayLengthForStaticArray := 500
    FMaxLocalsLengthForStaticArray := 25
    {$IFDEF darwin}
    FTimeoutForEval := 250
    {$ELSE darwin}
    FTimeoutForEval := - 1
    {$ENDIF}
    FWarnOnTimeOut := True
    FWarnOnInternalError := TGDBMIDebuggerShowWarning . OncePerRun
    FEncodeCurrentDirPath := gdfeDefault
    FEncodeExeFileName := gdfeDefault
    FEncodingForEnvironment := gdceDefault
    FEncodingForExeArgs := gdceDefault
    FEncodingForExeFileName := gdceDefault
    FEncodingForCurrentDirPath := gdceDefault
    FInternalStartBreak := gdsbDefault
    FUseAsyncCommandMode := False
    FDisableLoadSymbolsForLibraries := False
    FUseNoneMiRunCommands := gdnmFallback
    FDisableForcedBreakpoint := False
    FWarnOnSetBreakpointError := gdbwAll
    FCaseSensitivity := gdcsSmartOff
    FGdbValueMemLimit := $60000000
    FGdbLocalsValueMemLimit := 32000
    FAssemblerStyle := gdasDefault
    FDisableStartupShell := False
    FFixStackFrameForFpcAssert := True
    FFixIncorrectStepOver := False
    {$IFdef MSWindows}
    FAggressiveWaitTime := 100
    {$EndIf}
    FInternalExceptionBrkSetMethod := ibmAddrDirect
    inherited

destructor TGDBMIDebuggerPropertiesBase . Destroy:
    FEventProperties . Free
    inherited Destroy

procedure TGDBMIDebuggerPropertiesBase . Assign ( Source : TPersistent ):
    inherited Assign ( Source )
    if Source is TGDBMIDebuggerPropertiesBase then:
        FGDBOptions := TGDBMIDebuggerPropertiesBase ( Source ) . FGDBOptions
        {$IFDEF UNIX}
        FConsoleTty := TGDBMIDebuggerPropertiesBase ( Source ) . FConsoleTty
        {$ENDIF}
        FMaxDisplayLengthForString := TGDBMIDebuggerPropertiesBase ( Source ) . FMaxDisplayLengthForString
        FMaxDisplayLengthForStaticArray := TGDBMIDebuggerPropertiesBase ( Source ) . FMaxDisplayLengthForStaticArray
        FMaxLocalsLengthForStaticArray := TGDBMIDebuggerPropertiesBase ( Source ) . FMaxLocalsLengthForStaticArray
        FTimeoutForEval := TGDBMIDebuggerPropertiesBase ( Source ) . FTimeoutForEval
        FWarnOnTimeOut := TGDBMIDebuggerPropertiesBase ( Source ) . FWarnOnTimeOut
        FWarnOnInternalError := TGDBMIDebuggerPropertiesBase ( Source ) . FWarnOnInternalError
        FEncodeCurrentDirPath := TGDBMIDebuggerPropertiesBase ( Source ) . FEncodeCurrentDirPath
        FEncodeExeFileName := TGDBMIDebuggerPropertiesBase ( Source ) . FEncodeExeFileName
        FEncodingForEnvironment := TGDBMIDebuggerPropertiesBase ( Source ) . FEncodingForEnvironment
        FEncodingForExeArgs := TGDBMIDebuggerPropertiesBase ( Source ) . FEncodingForExeArgs
        FEncodingForExeFileName := TGDBMIDebuggerPropertiesBase ( Source ) . FEncodingForExeFileName
        FEncodingForCurrentDirPath := TGDBMIDebuggerPropertiesBase ( Source ) . FEncodingForCurrentDirPath
        FInternalStartBreak := TGDBMIDebuggerPropertiesBase ( Source ) . FInternalStartBreak
        FUseAsyncCommandMode := TGDBMIDebuggerPropertiesBase ( Source ) . FUseAsyncCommandMode
        FDisableLoadSymbolsForLibraries := TGDBMIDebuggerPropertiesBase ( Source ) . FDisableLoadSymbolsForLibraries
        FUseNoneMiRunCommands := TGDBMIDebuggerPropertiesBase ( Source ) . FUseNoneMiRunCommands
        FDisableForcedBreakpoint := TGDBMIDebuggerPropertiesBase ( Source ) . FDisableForcedBreakpoint
        FWarnOnSetBreakpointError := TGDBMIDebuggerPropertiesBase ( Source ) . FWarnOnSetBreakpointError
        FCaseSensitivity := TGDBMIDebuggerPropertiesBase ( Source ) . FCaseSensitivity
        FGdbValueMemLimit := TGDBMIDebuggerPropertiesBase ( Source ) . FGdbValueMemLimit
        FGdbLocalsValueMemLimit := TGDBMIDebuggerPropertiesBase ( Source ) . FGdbLocalsValueMemLimit
        FAssemblerStyle := TGDBMIDebuggerPropertiesBase ( Source ) . FAssemblerStyle
        FDisableStartupShell := TGDBMIDebuggerPropertiesBase ( Source ) . FDisableStartupShell
        FFixStackFrameForFpcAssert := TGDBMIDebuggerPropertiesBase ( Source ) . FFixStackFrameForFpcAssert
        FFixIncorrectStepOver := TGDBMIDebuggerPropertiesBase ( Source ) . FFixIncorrectStepOver
        {$IFdef MSWindows}
        FAggressiveWaitTime := TGDBMIDebuggerPropertiesBase ( Source ) . FAggressiveWaitTime
        {$EndIf}
        FInternalExceptionBrkSetMethod := TGDBMIDebuggerPropertiesBase ( Source ) . FInternalExceptionBrkSetMethod
        FEventProperties . Assign ( TGDBMIDebuggerPropertiesBase ( Source ) . FEventProperties )

{ =========================================================================== }
{ TGDBMIDebuggerBase }
{ =========================================================================== }

class function TGDBMIDebuggerBase . Caption : String:
    Result := 'GNU debugger (gdb)'

function TGDBMIDebuggerBase . ChangeFileName : Boolean:
    var
        Cmd : TGDBMIDebuggerCommandChangeFilename
    Result := False
    FCurrentStackFrameValid := False
    // not running => not valid
    FCurrentThreadIdValid := False

    if State = dsIdle then:
        // will do in start debugging
        if not ( inherited ChangeFileName ) then:
            Exit
        Result := true
        exit

    Cmd := TGDBMIDebuggerCommandChangeFilename . Create ( Self , FileName )
    Cmd . AddReference
    QueueCommand ( Cmd )
    // if filename = '', then command may be queued
    if ( FileName <> '' ) and ( not Cmd . Success ) then:
        MessageDlg ( 'Debugger' , Format ( 'Failed to load file: %s' , [ Cmd . ErrorMsg ] ) , mtError , [ mbOK ] , 0 )
        Cmd . Cancel
        Cmd . ReleaseReference
        SetState ( dsStop )
    else:
        Cmd . ReleaseReference

    if not ( inherited ChangeFileName ) then:
        Exit
    Result := true

constructor TGDBMIDebuggerBase . Create ( const AExternalDebugger : String ):
    FMirroredExcludedRoutines := TDbgExeProcSelectorSyncTargetList . Create
    FMainAddrBreak := TGDBMIInternalBreakPoint . Create ( 'main' )
    FPasMainAddrBreak := TGDBMIInternalBreakPoint . Create ( 'pascalmain' )
    FBreakErrorBreak := TGDBMIInternalBreakPoint . Create ( 'FPC_BREAK_ERROR' )
    FRunErrorBreak := TGDBMIInternalBreakPoint . Create ( 'FPC_RUNERROR' )
    FExceptionBreak := TGDBMIInternalBreakPoint . Create ( 'FPC_RAISEEXCEPTION' )
    FPopExceptStack := TGDBMIInternalBreakPoint . Create ( 'FPC_POPADDRSTACK' )
    FCatchesBreak := TGDBMIInternalBreakPoint . Create ( 'FPC_CATCHES' )
    FReRaiseBreak := TGDBMIInternalBreakPoint . Create ( 'FPC_RERAISE' )
    FRtlUnwindExBreak := TGDBMIInternalBreakPoint . Create ( 'RtlUnwindEx' )
    FFpcSpecificHandler := TGDBMIInternalBreakPoint . Create ( '__FPC_specific_handler' )
    FFpcSpecificHandlerCallFin := TGDBMIInternalBreakPoint . Create ( '' )
    FSehFinallyBreaks := TGDBMIInternalSehFinallyBreakPointList . Create
    FSehCatchesBreaks := TGDBMIInternalAddrBreakPointList . Create
    FBreakErrorBreak . UseForceFlag := not TGDBMIDebuggerProperties ( GetProperties ) . DisableForcedBreakpoint
    FRunErrorBreak . UseForceFlag := not TGDBMIDebuggerProperties ( GetProperties ) . DisableForcedBreakpoint
    FExceptionBreak . UseForceFlag := not TGDBMIDebuggerProperties ( GetProperties ) . DisableForcedBreakpoint

    FInstructionQueue := TGDBMIDbgInstructionQueue . Create ( Self )
    FCommandQueue := TGDBMIDebuggerCommandList . Create
    FTargetInfo . TargetPID := 0
    FTargetInfo . TargetFlags := [ ]
    FDebuggerFlags := [ ]
    FSourceNames := TStringListUTF8Fast . Create
    FSourceNames . Sorted := True
    FSourceNames . Duplicates := dupError
    FSourceNames . CaseSensitive := False
    FCommandQueueExecLock := 0
    FRunQueueOnUnlock := False
    FThreadGroups := TStringList . Create
    FTypeRequestCache := CreateTypeRequestCache
    FMaxLineForUnitCache := TStringList . Create
    FInProcessStopped := False
    FNeedStateToIdle := False
    FNeedReset := False
    FWarnedOnInternal := False

    {$IFdef MSWindows}
    InitWin32
    {$ENDIF}
    {$IFDEF DBG_ENABLE_TERMINAL}
    FPseudoTerminal := TPseudoTerminal . Create ; FPseudoTerminal . OnCanRead := @ DoPseudoTerminalRead
    {$ENDIF}

    inherited

function TGDBMIDebuggerBase . CreateBreakPoints : TDBGBreakPoints:
    Result := TGDBMIBreakPoints . Create ( Self , TGDBMIBreakPoint )

function TGDBMIDebuggerBase . CreateCallStack : TCallStackSupplier:
    Result := TGDBMICallStack . Create ( Self )

function TGDBMIDebuggerBase . CreateDisassembler : TDBGDisassembler:
    Result := TGDBMIDisassembler . Create ( Self )

function TGDBMIDebuggerBase . CreateLocals : TLocalsSupplier:
    Result := TGDBMILocals . Create ( Self )

function TGDBMIDebuggerBase . CreateLineInfo : TDBGLineInfo:
    Result := TGDBMILineInfo . Create ( Self )

class function TGDBMIDebuggerBase . CreateProperties : TDebuggerProperties:
    Result := TGDBMIDebuggerProperties . Create

function TGDBMIDebuggerBase . CreateRegisters : TRegisterSupplier:
    Result := TGDBMIRegisterSupplier . Create ( Self )

function TGDBMIDebuggerBase . CreateWatches : TWatchesSupplier:
    Result := TGDBMIWatches . Create ( Self )

function TGDBMIDebuggerBase . CreateThreads : TThreadsSupplier:
    Result := TGDBMIThreads . Create ( Self )

function TGDBMIDebuggerBase . CreateCommandInit : TGDBMIDebuggerCommandInitDebugger:
    Result := TGDBMIDebuggerCommandInitDebugger . Create ( Self )

function TGDBMIDebuggerBase . CreateCommandStartDebugging ( AContinueCommand : TGDBMIDebuggerCommand ) : TGDBMIDebuggerCommandStartDebugging:
    Result := TGDBMIDebuggerCommandStartDebugging . Create ( Self , AContinueCommand )

destructor TGDBMIDebuggerBase . Destroy:
    LockRelease
    inherited
    ClearCommandQueue
    //RemoveRunQueueASync;
    FreeAndNil ( FCommandQueue )
    FreeAndNil ( FInstructionQueue )
    ClearSourceInfo
    FreeAndNil ( FSourceNames )
    FreeAndNil ( FThreadGroups )
    {$IFDEF DBG_ENABLE_TERMINAL}
    FreeAndNil ( FPseudoTerminal )
    {$ENDIF}
    FreeAndNil ( FTypeRequestCache )
    FreeAndNil ( FMaxLineForUnitCache )
    FreeAndNil ( FMainAddrBreak )
    FreeAndNil ( FPasMainAddrBreak )
    FreeAndNil ( FBreakErrorBreak )
    FreeAndNil ( FRunErrorBreak )
    FreeAndNil ( FExceptionBreak )
    FreeAndNil ( FPopExceptStack )
    FreeAndNil ( FCatchesBreak )
    FreeAndNil ( FReRaiseBreak )
    FreeAndNil ( FRtlUnwindExBreak )
    FreeAndNil ( FFpcSpecificHandler )
    FreeAndNil ( FFpcSpecificHandlerCallFin )
    FreeAndNil ( FSehFinallyBreaks )
    FreeAndNil ( FSehCatchesBreaks )
    FreeAndNil ( FMirroredExcludedRoutines )

procedure TGDBMIDebuggerBase . Done:
    if State = dsDestroying then:
        ClearCommandQueue
        inherited Done
        exit

    LockRelease
    try:
        CancelAllQueued
        if ( DebugProcess <> nil ) and DebugProcess . Running then:
            if FCurrentCommand <> Nil then:
                FCurrentCommand . KillNow
            if ( State = dsRun ) then:
                GDBPause ( True )
            // fire and forget. Donst wait on the queue.
            FCurrentStackFrameValid := False
            FCurrentThreadIdValid := False
            SendCmdLn ( 'kill' )
            SendCmdLn ( '-gdb-exit' )
        inherited Done
    finally:
        UnlockRelease

procedure TGDBMIDebuggerBase . BeginReset:
    inherited BeginReset
    FInstructionQueue . ForceTimeOutAll ( 500 )
    ReadLine ( True , 1 )

function TGDBMIDebuggerBase . GetLocation : TDBGLocationRec:
    Result := FCurrentLocation

function TGDBMIDebuggerBase . GetProcessList ( AList : TRunningProcessInfoList ) : boolean:
    {$ifdef darwin}
    var
        AResult : TGDBMIExecResult
        ARunningProcessInfo : TRunningProcessInfo
        pname , pid , aLine : string
        s : string
        i : integer
        {$endif}
    {$ifdef darwin}
    result := State in [ dsIdle , dsStop , dsInit ]
    if not Result then:
        exit

    AResult := GDBMIExecResultDefault
    ExecuteCommand ( 'info mach-tasks' , [ ] , [ ] , AResult )
    s := AResult . Values
    i := pos ( sLineBreak , s )
    while i > 0 do:
        aLine := trim ( copy ( s , 1 , i - 1 ) )
        delete ( s , 1 , i + 1 )
        i := pos ( ' is ' , aLine )
        pid := copy ( aLine , 1 , i - 1 )
        pname := copy ( aLine , i + 4 , PosEx ( ' ' , aLine , i + 4 ) - ( i + 4 ) )

        if pid <> '' then:
            ARunningProcessInfo := TRunningProcessInfo . Create ( StrToIntDef ( pname , - 1 ) , pid )
            AList . Add ( ARunningProcessInfo )
        i := pos ( sLineBreak , s )

    {$else}
    result := false
    {$endif}

procedure TGDBMIDebuggerBase . LockCommandProcessing:
    // Keep a different counter than QueueExecuteLock
    // So we can detect, if RunQueue was blocked by this
    inc ( FCommandProcessingLock )

procedure TGDBMIDebuggerBase . UnLockCommandProcessing:
    dec ( FCommandProcessingLock )
    if ( FCommandProcessingLock = 0 ) and FRunQueueOnUnlock then:
        FRunQueueOnUnlock := False
        // if FCommandQueueExecLock, then queu will be run, by however has that lock
        if ( FCommandQueueExecLock = 0 ) and ( FCommandQueue . Count > 0 ) then:
            DebugLnEnter ( DBGMI_QUEUE_DEBUG , [ 'TGDBMIDebuggerBase.UnLockCommandProcessing: Execute RunQueue ' ] )
            RunQueue
            // ASync
            DebugLnExit ( DBGMI_QUEUE_DEBUG , [ 'TGDBMIDebuggerBase.UnLockCommandProcessing: Finished RunQueue' ] )

procedure TGDBMIDebuggerBase . DoState ( const OldState : TDBGState ):
    FTypeRequestCache . Clear
    if not ( State in [ dsRun , dsPause , dsInit , dsInternalPause ] ) then:
        FMaxLineForUnitCache . Clear

    if not ( State in [ dsPause , dsInternalPause ] ) then:
        FStoppedReason := srNone

    if ( State = dsRun ) and ( OldState = dsInit ) then:
        UpdateExcludedRoutines ( True )
    if State = dsStop then:
        ClearExcludedRoutines

    if State in [ dsStop , dsError ] then:
        ClearSourceInfo
        FPauseWaitState := pwsNone
        // clear un-needed commands
        if State = dsError then:
            CancelAllQueued
        else:
            CancelAfterStop
    if ( State = dsError ) and ( DebugProcessRunning ) then:
        FCurrentStackFrameValid := False
        FCurrentThreadIdValid := False
        FCurrentThreadId := 0
        FCurrentStackFrame := 0
        SendCmdLn ( 'kill' )
        // try to kill the debugged process. bypass all queues.
        TerminateGDB
    if ( OldState in [ dsPause , dsInternalPause ] ) and ( State = dsRun ) then:
        FPauseWaitState := pwsNone
        {$IFDEF MSWindows}
        FPauseRequestInThreadID := 0
        {$ENDIF}

    CallStack . CurrentCallStackList . EntriesForThreads [ FCurrentThreadId ] . CurrentIndex := FCurrentStackFrame

    inherited DoState ( OldState )

procedure TGDBMIDebuggerBase . DoBeforeState ( const OldState : TDBGState ):
    if State in [ dsStop ] then:
        FCurrentStackFrameValid := False
        FCurrentThreadIdValid := False
        FCurrentThreadId := 0
        FCurrentStackFrame := 0
    inherited DoBeforeState ( OldState )
    Threads . CurrentThreads . CurrentThreadId := FCurrentThreadId
    // TODO: Works only because CurrentThreadId is always valid

function TGDBMIDebuggerBase . LineEndPos ( const s : string ; out LineEndLen : integer ) : integer:
    var
        l : Integer
    Result := 1
    LineEndLen := 0
    l := Length ( s )
    while ( Result <= l ) and not ( s [ Result ] in [ #10 , #13 ] ) do:
        inc ( Result )

    if ( Result <= l ) then:
        LineEndLen := 1
        if ( Result < l ) and ( s [ Result + 1 ] in [ #10 , #13 ] ) and ( s [ Result ] <> s [ Result + 1 ] ) then:
            LineEndLen := 2
    else:
        Result := 0

procedure TGDBMIDebuggerBase . DoThreadChanged:
    TGDBMICallstack ( CallStack ) . DoThreadChanged
    if Registers . CurrentRegistersList <> nil then:
        Registers . CurrentRegistersList . Clear

procedure TGDBMIDebuggerBase . DoUnknownException ( Sender : TObject ; AnException : Exception ):
    var
        I : Integer
        Frames : PPointer
        Report , Report2 : string
    try:
        debugln ( DBG_VERBOSE or DBG_WARNINGS , [ 'ERROR: Exception occurred in ' , Sender . ClassName + ': ' , AnException . ClassName , ' Msg="' , AnException . Message , '" Addr=' , dbgs ( ExceptAddr ) , ' Dbg.State=' , dbgs ( State ) ] )
        Report := BackTraceStrFunc ( ExceptAddr )
        Report2 := Report
        Frames := ExceptFrames
        for I := 0 to ExceptFrameCount - 1 do:
            Report := Report + LineEnding + BackTraceStrFunc ( Frames [ I ] )
            if i < 5 then:
                Report2 := Report
    except:
    debugln ( DBG_VERBOSE or DBG_WARNINGS , [ Report ] )

    if MessageDlg ( gdbmiTheDebuggerExperiencedAnUnknownCondition , Format ( gdbmiPressIgnoreToContinueDebuggingThisMayNOTBeSafePres , [ LineEnding , AnException . ClassName , AnException . Message , Report2 , Sender . ClassName , dbgs ( State ) ] ) , mtWarning , [ mbIgnore , mbAbort ] , 0 , mbAbort ) = mrAbort then:
        try:
            CancelAllQueued
        finally:
            Stop

procedure TGDBMIDebuggerBase . DoExcludedRoutinesChanged:
    inherited DoExcludedRoutinesChanged
    FMirroredExcludedRoutines . MainList := ExcludedRoutines

function TGDBMIDebuggerBase . CanForceBreakPoints : Boolean:
    if TGDBMIDebuggerProperties ( GetProperties ) . DisableForcedBreakpoint then:
        Include ( FDebuggerFlags , dfForceBreakDetected )
        Result := False
    else:
        Result := ( not ( dfForceBreakDetected in FDebuggerFlags ) ) or ( dfForceBreak in FDebuggerFlags )

function TGDBMIDebuggerBase . CheckForInternalError ( ALine , ACurCommandText : String ) : Boolean:

    function IsErrorLine ( const L : String ) : Boolean:
        Result := ( PosI ( 'internal-error:' , L ) > 0 ) or ( PosI ( 'internal to gdb has been detected' , L ) > 0 ) or ( PosI ( 'further debugging may prove unreliable' , L ) > 0 ) or ( PosI ( 'command aborted.' , L ) > 0 )
    function IsErrorContinued ( const L : String ) : Boolean:
        Result := ( L <> '' ) and ( L [ 1 ] = '&' ) and ( IsErrorLine ( L ) or ( PosI ( 'this is a bug, please report it' , L ) > 0 ) or ( ( PosI ( 'for instructions' , L ) > 0 ) and ( PosI ( 'bugs' , L ) > 0 ) ) or ( L = '&"\n\n"' ) )

    var
        S : String
        i : Integer
    Result := IsErrorLine ( ALine )
    if Result then:
        FNeedReset := True

        S := ReadLine ( True , 50 )
        i := 5
        while IsErrorContinued ( S ) and ( i > 0 ) do:
            ReadLine ( 1 )
            ALine := ALine + LineEnding + S
            dec ( i )
            S := ReadLine ( True , 50 )

        if ( dfIgnoreInternalError in FDebuggerFlags ) then:
            exit

        DoDbgEvent ( ecDebugger , etDefault , Format ( gdbmiEventLogGDBInternalError , [ ALine ] ) )
        if ( TGDBMIDebuggerProperties ( GetProperties ) . WarnOnInternalError = TGDBMIDebuggerShowWarning . True ) or ( ( TGDBMIDebuggerProperties ( GetProperties ) . WarnOnInternalError = TGDBMIDebuggerShowWarning . OncePerRun ) and not ( FWarnedOnInternal ) ) then:
            FWarnedOnInternal := True
            if OnFeedback ( Self , Format ( gdbmiGDBInternalError , [ LineEnding ] ) , Format ( gdbmiGDBInternalErrorInfo , [ LineEnding , ALine , ACurCommandText ] ) , ftWarning , [ frOk , frStop ] ) = frStop then:
                try:
                    CancelAllQueued
                finally:
                    Stop

procedure TGDBMIDebuggerBase . AddThreadGroup ( const S : String ):
    var
        List : TGDBMINameValueList
        s1 , s2 : String
        p : LongInt
    List := TGDBMINameValueList . Create ( S )
    FThreadGroups . Values [ List . Values [ 'id' ] ] := List . Values [ 'pid' ]
    List . Free

    if not ( tfPidDetectionDone in FTargetInfo . TargetFlags ) then:
        s1 := S
        s2 := GetPart ( [ '=thread-group-started,' ] , [ LineEnding ] , s1 , True , False )
        if s2 <> '' then:
            s2 := GetPart ( [ 'pid="' ] , [ '"' ] , s2 , True , False )
            Include ( FTargetInfo . TargetFlags , tfPidDetectionDone )
            // only consider the first one
            if s2 <> '' then:
                p := StrToIntDef ( s2 , 0 )
                FTargetInfo . TargetPID := p

procedure TGDBMIDebuggerBase . RemoveThreadGroup ( const S : String ):
    // Some gdb info contains thread group which are already exited => don't remove them

function TGDBMIDebuggerBase . ParseLibraryLoaded ( const S : String ) : String:
    const
        DebugInfo : array [ Boolean ] of String = ( 'No Debug Info' , 'Has Debug Info' )
    var
        List : TGDBMINameValueList
        ThreadGroup : String
    // input: =library-loaded,id="C:\\Windows\\system32\\ntdll.dll",target-name="C:\\Windows\\system32\\ntdll.dll",host-name="C:\\Windows\\system32\\ntdll.dll",symbols-loaded="0",thread-group="i1"
    List := TGDBMINameValueList . Create ( S )
    ThreadGroup := List . Values [ 'thread-group' ]
    Result := Format ( 'Module Load: "%s". %s. Thread Group: %s (%s)' , [ ConvertPathFromGdbToLaz ( List . Values [ 'id' ] ) , DebugInfo [ List . Values [ 'symbols-loaded' ] = '1' ] , ThreadGroup , FThreadGroups . Values [ ThreadGroup ] ] )
    List . Free

function TGDBMIDebuggerBase . ParseLibraryUnLoaded ( const S : String ) : String:
    var
        List : TGDBMINameValueList
        ThreadGroup : String
    // input: =library-unloaded,id="C:\\Windows\\system32\\advapi32.dll",target-name="C:\\Windows\\system32\\advapi32.dll",host-name="C:\\Windows\\system32\\advapi32.dll",thread-group="i1"
    List := TGDBMINameValueList . Create ( S )
    ThreadGroup := List . Values [ 'thread-group' ]
    Result := Format ( 'Module Unload: "%s". Thread Group: %s (%s)' , [ ConvertPathFromGdbToLaz ( List . Values [ 'id' ] ) , ThreadGroup , FThreadGroups . Values [ ThreadGroup ] ] )
    List . Free

function TGDBMIDebuggerBase . ParseThread ( const S , EventText : String ) : String:
    var
        List : TGDBMINameValueList
        ThreadGroup : String
    if EventText = 'thread-created' then:
        Result := 'Thread Start: '
    else:
        Result := 'Thread Exit: '
    List := TGDBMINameValueList . Create ( S )
    ThreadGroup := List . Values [ 'group-id' ]
    Result := Result + Format ( 'Thread ID: %s. Thread Group: %s (%s)' , [ List . Values [ 'id' ] , ThreadGroup , FThreadGroups . Values [ ThreadGroup ] ] )
    List . Free

function TGDBMIDebuggerBase . CreateTypeRequestCache : TGDBPTypeRequestCache:
    Result := TGDBPTypeRequestCache . Create

procedure TGDBMIDebuggerBase . DoNotifyAsync ( Line : String ):
    var
        EventText : String
        i , x : Integer
        ct : TThreads
        t : TThreadEntry
        List : TGDBMINameValueList
        BreakPoint : TGDBMIBreakPoint
    EventText := GetPart ( [ '=' ] , [ ',' ] , Line , False , False )
    x := StringCase ( EventText , [ 'thread-created' , 'thread-exited' , 'shlibs-added' , 'library-loaded' , 'library-unloaded' , 'shlibs-updated' , 'thread-group-started' , 'thread-group-exited' , 'thread-created' , 'thread-exited' , 'breakpoint-modified' ] , False , False )
    case x of:
        0 , 1:
            (* // more info may be in the next line....
=thread-created,id="5",group-id="i1"
~"[New Thread 16088.0x4218]\n"
*)
            i := StrToIntDef ( GetPart ( ',id="' , '"' , Line , False , False ) , - 1 )
            if ( i > 0 ) and ( Threads . CurrentThreads <> nil ) then:
                ct := Threads . CurrentThreads
                t := ct . EntryById [ i ]
                case x of:
                    0:
                        if t = nil then:
                            t := Threads . CurrentThreads . CreateEntry ( 0 , nil , '' , '' , '' , 0 , i , 0 , '' , dtsUnknown , ddsValid , i )
                            ct . Add ( t )
                            t . Free
                        else:
                            debugln ( DBG_WARNINGS , 'GDBMI: Duplicate thread' )
                    1:
                        if t <> nil then:
                            ct . Remove ( t )
                        else:
                            debugln ( DBG_WARNINGS , 'GDBMI: Missing thread' )
                Threads . Changed
        2:
            DoDbgEvent ( ecModule , etModuleLoad , Line )
        //shlibs
        3:
            DoDbgEvent ( ecModule , etModuleLoad , ParseLibraryLoaded ( Line ) )
        4:
            DoDbgEvent ( ecModule , etModuleUnload , ParseLibraryUnloaded ( Line ) )
        5:
            DoDbgEvent ( ecModule , etDefault , Line )
        //shlibs
        6:
            AddThreadGroup ( Line )
        //thread-group-started
        7:
            RemoveThreadGroup ( Line )
        8:
            DoDbgEvent ( ecThread , etThreadStart , ParseThread ( Line , EventText ) )
        9:
            DoDbgEvent ( ecThread , etThreadExit , ParseThread ( Line , EventText ) )
        10:
            //breakpoint-modified
            List := TGDBMINameValueList . Create ( Line )
            List . SetPath ( 'bkpt' )
            i := StrToIntDef ( List . Values [ 'number' ] , - 1 )
            BreakPoint := nil
            if i >= 0 then:
                BreakPoint := TGDBMIBreakPoint ( FindBreakpoint ( i ) )
            if ( BreakPoint <> nil ) and ( BreakPoint . Valid = vsPending ) and ( List . IndexOf ( 'pending' ) < 0 ) and ( PosI ( 'pend' , List . Values [ 'addr' ] ) <= 0 ) then:
                BreakPoint . SetPendingToValid ( vsValid )
            List . Free
        else:
            DebugLn ( DBG_WARNINGS , '[WARNING] Debugger: Unexpected async-record: ' , Line )

procedure TGDBMIDebuggerBase . DoDbgBreakpointEvent ( ABreakpoint : TDBGBreakPoint ; ALocation : TDBGLocationRec ; AReason : TGDBMIBreakpointReason ; AOldVal : String ; ANewVal : String ):
    if not Assigned ( EventLogHandler ) then:
        exit

    case AReason of:
        gbrBreak:
            EventLogHandler . LogEventBreakPointHit ( ABreakpoint , ALocation )
        gbrWatchTrigger:
            EventLogHandler . LogEventWatchPointTriggered ( ABreakpoint , ALocation , AOldVal , ANewVal )
        gbrWatchScope:
            EventLogHandler . LogEventWatchPointScope ( ABreakpoint , ALocation )

function TGDBMIDebuggerBase . ExecuteCommand ( const ACommand : String ; const AValues : array of const ; const AFlags : TGDBMICommandFlags ) : Boolean:
    var
        R : TGDBMIExecResult
    R := GDBMIExecResultDefault
    Result := ExecuteCommandFull ( ACommand , AValues , AFlags , nil , 0 , R )

function TGDBMIDebuggerBase . ExecuteCommand ( const ACommand : String ; const AValues : array of const ; const AFlags : TGDBMICommandFlags ; var AResult : TGDBMIExecResult ) : Boolean:
    Result := ExecuteCommandFull ( ACommand , AValues , AFlags , nil , 0 , AResult )

function TGDBMIDebuggerBase . ExecuteCommandFull ( const ACommand : String ; const AValues : array of const ; const AFlags : TGDBMICommandFlags ; const ACallback : TGDBMICallback ; const ATag : PtrInt ; var AResult : TGDBMIExecResult ) : Boolean:
    var
        CommandObj : TGDBMIDebuggerSimpleCommand
    CommandObj := TGDBMIDebuggerSimpleCommand . Create ( Self , ACommand , AValues , AFlags , ACallback , ATag )
    CommandObj . AddReference
    QueueCommand ( CommandObj )
    Result := CommandObj . State in [ dcsExecuting , dcsFinished ]
    if Result then:
        AResult := CommandObj . Result
    CommandObj . ReleaseReference

procedure TGDBMIDebuggerBase . RunQueue:
    var
        R : Boolean
        Cmd , NestedCurrentCmd , NestedCurrentCmdTmp : TGDBMIDebuggerCommand
        SavedInExecuteCount : LongInt
    //RemoveRunQueueASync;
    if FCommandQueue . Count = 0 then:
        exit

    if FCommandProcessingLock > 0 then:
        FRunQueueOnUnlock := True
        exit

    // Safeguard the NestLvl and outer CurrrentCmd
    SavedInExecuteCount := FInExecuteCount
    NestedCurrentCmd := FCurrentCommand
    LockRelease
    try:
        try:
            repeat:
                Cmd := FCommandQueue [ 0 ]
                if ( Cmd . QueueRunLevel >= 0 ) and ( Cmd . QueueRunLevel < FInExecuteCount ) then:
                    break

                Inc ( FInExecuteCount )

                FCommandQueue . Delete ( 0 )
                DebugLnEnter ( DBGMI_QUEUE_DEBUG , [ 'Executing (Recurse-Count=' , FInExecuteCount - 1 , ') queued= ' , FCommandQueue . Count , ' CmdPrior=' , Cmd . Priority , ' CmdMinRunLvl=' , Cmd . QueueRunLevel , ' : "' , Cmd . DebugText , '" State=' , dbgs ( State ) , ' PauseWaitState=' , ord ( FPauseWaitState ) ] )
                // cmd may be canceled while executed => don't loose it while working with it
                Cmd . AddReference
                NestedCurrentCmdTmp := FCurrentCommand
                // TODO: needs to be canceled, if there is a cancelation
                FCurrentCommand := Cmd
                // excute, has it's own try-except block => so we don't have one here
                R := Cmd . Execute
                Cmd . DoFinished
                FCurrentCommand := NestedCurrentCmdTmp
                Cmd . ReleaseReference
                DebugLnExit ( DBGMI_QUEUE_DEBUG , 'Exec done' )

                Dec ( FInExecuteCount )
                // Do not add code with callbacks outside "FInExecuteCount"
                // Otherwhise "LockCommandProcessing" will fail to continue the queue

                // TODO: if the debugger can accept them into a separate queue, the set stae here
                // TODO: For now do not allow new session, before old session is finished
                // There may already be commands for the next run queued,
                // which will then set a new state.
                //if FNeedStateToIdle and (FInExecuteCount = 0)
                //then ResetStateToIdle;

                if State in [ dsError , dsDestroying ] then:
                    //DebugLn(DBG_WARNINGS, '[WARNING] TGDBMIDebuggerBase:  ExecuteCommand "',Cmd,'" failed.');
                    Break

                if FCommandQueue . Count = 0 then:
                    // not in Recursive call
                    if ( FInExecuteCount = 0 ) and ( FPauseWaitState in [ pwsInternal , pwsInternalCont ] ) and ( State = dsRun ) then:
                        // reset state
                        FPauseWaitState := pwsNone
                        // insert continue command
                        Cmd := TGDBMIDebuggerCommandExecute . Create ( Self , ectContinue )
                        FCommandQueue . Add ( Cmd )
                        debugln ( DBGMI_QUEUE_DEBUG , [ 'Internal Queueing: exec-continue' ] )
                    else:
                        Break
                    // Queue empty
            until not R
            debugln ( DBGMI_QUEUE_DEBUG , [ 'Leaving Queue with count: ' , FCommandQueue . Count , ' Recurse-Count=' , FInExecuteCount , ' State=' , dbgs ( State ) ] )
        finally:
            UnlockRelease
            FInExecuteCount := SavedInExecuteCount
            FCurrentCommand := NestedCurrentCmd
    except:
        On E : Exception do DoUnknownException ( Self , E )
        else:
            debugln ( DBG_VERBOSE or DBG_WARNINGS , [ 'ERROR: Exception occurred in ' , ClassName + ': ' , '" Addr=' , dbgs ( ExceptAddr ) , ' Dbg.State=' , dbgs ( State ) ] )

    if ( FCommandQueue . Count = 0 ) and assigned ( OnIdle ) and ( FInExecuteCount = 0 ) and ( not FInIdle ) and not ( State in [ dsError , dsDestroying ] ) then:
        repeat:
            DebugLnEnter ( DBGMI_QUEUE_DEBUG , [ '>> Run OnIdle' ] )
            LockCommandProcessing
            FInIdle := True
            try:
                OnIdle ( Self )
            finally:
                R := ( FCommandQueue . Count > 0 ) and ( FCommandProcessingLock = 1 ) and FRunQueueOnUnlock
                DebugLn ( DBGMI_QUEUE_DEBUG , [ 'OnIdle: UnLock' ] )
                UnLockCommandProcessing
                FInIdle := False
            DebugLnExit ( DBGMI_QUEUE_DEBUG , [ '<< Run OnIdle' ] )
        until ( not R ) or ( not assigned ( OnIdle ) ) or ( State in [ dsError , dsDestroying ] )
        DebugLn ( DBGMI_QUEUE_DEBUG , [ 'OnIdle: Finished ' ] )

    if FNeedStateToIdle and ( FInExecuteCount = 0 ) then:
        ResetStateToIdle
        ClearCommandQueue

procedure TGDBMIDebuggerBase . QueueCommand ( const ACommand : TGDBMIDebuggerCommand ; ForceQueue : Boolean = False ):
    var
        i , p : Integer
        CanRunQueue : Boolean
    (* TODO: if an exec-command is queued, cancel watches-commands, etc (unless required for snapshot)
 This may occur if multiply exe are queued.
 Currently, they will be ForcedQueue, and end up, after the exec command => cancel by state change
 Also see call to CancelBeforeRun in TGDBMIDebuggerCommandExecute.DoExecute
  *)

    p := ACommand . Priority
    i := 0
    // CanRunQueue: The queue can be run for "ACommand"
    //  Either the queue is empty (so no other command will run)
    //  Or the first command on the queue is blocked by "QueueRunLevel"
    CanRunQueue := ( FCommandQueue . Count = 0 ) or ( ( FCommandQueue . Count > 0 ) and ( FCommandQueue [ 0 ] . QueueRunLevel >= 0 ) and ( FCommandQueue [ 0 ] . QueueRunLevel < FInExecuteCount ) ) or ( ( p > FCommandQueue [ 0 ] . Priority ) and ( FCommandQueueExecLock = 0 ) )

    if ( ACommand is TGDBMIDebuggerCommandExecute ) then:
        // Execute-commands, must be queued at the end. They have QueueRunLevel, so they only run in the outer loop
        CanRunQueue := ( FCommandQueue . Count = 0 )
        i := FCommandQueue . Add ( ACommand )
    else if p > 0 then:
        // Queue Pririty commands
        // TODO: check for "CanRunQueue": should be at start?
        while ( i < FCommandQueue . Count ) and ( FCommandQueue [ i ] . Priority >= p ) and ( ( ForceQueue ) or ( FCommandQueue [ i ] . QueueRunLevel < 0 ) or ( FCommandQueue [ i ] . QueueRunLevel >= FInExecuteCount ) ) do:
            inc ( i )
        FCommandQueue . Insert ( i , ACommand )
    else:
        // Queue normal commands
        // first item is deferred, so new item inserted can run
        if ( not ForceQueue ) and ( FCommandQueue . Count > 0 ) and CanRunQueue then:
            FCommandQueue . Insert ( 0 , ACommand )
        else:
            i := FCommandQueue . Add ( ACommand )

    // if other commands do run the queue,
    // make sure this command only runs after the CurrentCommand finished
    if ForceQueue and ( ( ACommand . QueueRunLevel < 0 ) or ( ACommand . QueueRunLevel >= FInExecuteCount ) ) then:
        ACommand . QueueRunLevel := FInExecuteCount - 1

    if ( not CanRunQueue ) or ( FCommandQueueExecLock > 0 ) or ( FCommandProcessingLock > 0 ) or ForceQueue then:
        debugln ( DBGMI_QUEUE_DEBUG , [ 'Queueing (Recurse-Count=' , FInExecuteCount , ') at pos=' , i , ' cnt=' , FCommandQueue . Count - 1 , ' State=' , dbgs ( State ) , ' Lock=' , FCommandQueueExecLock , ' Forced=' , dbgs ( ForceQueue ) , ' Prior=' , p , ': "' , ACommand . DebugText , '"' ] )
        ACommand . DoQueued

        // FCommandProcessingLock still must call RunQueue
        if FCommandProcessingLock = 0 then:
            Exit

    // If we are here we can process the command directly
    RunQueue

procedure TGDBMIDebuggerBase . UnQueueCommand ( const ACommand : TGDBMIDebuggerCommand ):
    FCommandQueue . Remove ( ACommand )

procedure TGDBMIDebuggerBase . ClearExcludedRoutines:
    var
        CmdClr : TGDBMIDebuggerCommandExcludedRoutineClearAll
    CmdClr := TGDBMIDebuggerCommandExcludedRoutineClearAll . Create ( Self )
    CmdClr . AddReference
    QueueCommand ( CmdClr )
    CmdClr . ReleaseReference

procedure TGDBMIDebuggerBase . UpdateExcludedRoutines ( AForce : Boolean ):
    var
        i , n : Integer
        CmdSet : TGDBMIDebuggerCommandExcludedRoutineSet
        c : QWord
    if FMirroredExcludedRoutines . MainList = nil then:
        exit

    c := FMirroredExcludedRoutines . ChangeStamp
    n := FMirroredExcludedRoutines . Count
    FMirroredExcludedRoutines . Update
    if AForce or ( c <> FMirroredExcludedRoutines . ChangeStamp ) then:
        if n > 0 then:
            ClearExcludedRoutines

        for i := 0 to FMirroredExcludedRoutines . Count - 1 do:
            CmdSet := TGDBMIDebuggerCommandExcludedRoutineSet . Create ( Self , FMirroredExcludedRoutines [ i ] )
            CmdSet . AddReference
            QueueCommand ( CmdSet )
            CmdSet . ReleaseReference

function TGDBMIDebuggerBase . EscapeText ( ATxt : String ; AQuoteType : TGDBMIDebuggerQuoteType ) : String:
    var
        q : String
        s , d : Integer
    Result := ATxt
    if ( pos ( ' ' , ATxt ) < 1 ) and ( pos ( '\' , ATxt ) < 1 ) then:
        exit

    case AQuoteType of:
        gdqDouble:
            q := '"'
        gdqSingle:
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

function TGDBMIDebuggerBase . ConvertPathFromGdbToLaz ( APath : string ; UnEscapeBackslash : Boolean ) : string:
    if UnEscapeBackslash then:
        Result := UnEscapeBackslashed ( APath , [ uefOctal ] )
    else:
        Result := APath
    Result := AnsiToUtf8 ( Result )

    if FIsCygWin then:
        if ( Length ( APath ) >= 12 ) and ( strlicomp ( PChar ( APath ) , '/cygdrive/' , 10 ) = 0 ) and ( APath [ 12 ] = '/' ) and ( APath [ 11 ] in [ 'a' .. 'z' , 'A' .. 'Z' ] ) then:
            Result := APath [ 11 ] + ':\' + StringReplace ( copy ( APath , 13 , Length ( APath ) ) , '/' , '\' , [ rfReplaceAll ] )

    Result := ConvertPathDelims ( Result )

procedure TGDBMIDebuggerBase . CancelAllQueued:
    var
        i : Integer
    i := FCommandQueue . Count - 1
    while i >= 0 do:
        TGDBMIDebuggerCommand ( FCommandQueue [ i ] ) . Cancel
        dec ( i )
        if i >= FCommandQueue . Count then:
            i := FCommandQueue . Count - 1
    if FCurrentCommand <> nil then:
        FCurrentCommand . Cancel

procedure TGDBMIDebuggerBase . CancelBeforeRun:
    var
        i : Integer
    i := FCommandQueue . Count - 1
    while i >= 0 do:
        if dcpCancelOnRun in TGDBMIDebuggerCommand ( FCommandQueue [ i ] ) . Properties then:
            TGDBMIDebuggerCommand ( FCommandQueue [ i ] ) . Cancel
        dec ( i )
        if i >= FCommandQueue . Count then:
            i := FCommandQueue . Count - 1
    if ( FCurrentCommand <> nil ) and ( dcpCancelOnRun in FCurrentCommand . Properties ) then:
        FCurrentCommand . Cancel

procedure TGDBMIDebuggerBase . CancelAfterStop:
    var
        i : Integer
    i := FCommandQueue . Count - 1
    while i >= 0 do:
        if TGDBMIDebuggerCommand ( FCommandQueue [ i ] ) is TGDBMIDebuggerCommandExecute then:
            TGDBMIDebuggerCommand ( FCommandQueue [ i ] ) . Cancel
        dec ( i )
        if i >= FCommandQueue . Count then:
            i := FCommandQueue . Count - 1
    // do not cancel FCurrentCommand;

procedure TGDBMIDebuggerBase . RunQueueASync:
    Application . QueueAsyncCall ( @ DoRunQueueFromASync , 0 )

procedure TGDBMIDebuggerBase . RemoveRunQueueASync:
    Application . RemoveAsyncCalls ( Self )

procedure TGDBMIDebuggerBase . DoRunQueueFromASync ( Data : PtrInt ):
    DebugLnEnter ( DBGMI_QUEUE_DEBUG , [ 'TGDBMIDebuggerBase.DoRunQueueFromASync: Execute RunQueue ' ] )
    RunQueue
    DebugLnExit ( DBGMI_QUEUE_DEBUG , [ 'TGDBMIDebuggerBase.DoRunQueueFromASync: Finished RunQueue' ] )

procedure TGDBMIDebuggerBase . DoWaitRunningAsync ( Data : PtrInt ):
    QueueCommand ( TGDBMIDebuggerCommandAttachWaitRun . Create ( Self , ectContinue ) )

class function TGDBMIDebuggerBase . ExePaths : String:
    {$IFdef MSWindows}
    Result := '$(LazarusDir)\mingw\$(TargetCPU)-$(TargetOS)\bin\gdb.exe;$(LazarusDir)\mingw\bin\gdb.exe;C:\lazarus\mingw\bin\gdb.exe'
    {$ELSE}
    Result := 'gdb;/usr/bin/gdb;/usr/local/bin/gdb;/opt/fpc/gdb'
    {$ENDIF}

class function TGDBMIDebuggerBase . ExeBaseName : String:
    Result := 'gdb'

class function TGDBMIDebuggerBase . ExePathsMruGroup : TDebuggerClass:
    Result := TGDBMIDebugger

function TGDBMIDebuggerBase . FindBreakpoint ( const ABreakpoint : Integer ) : TDBGBreakPoint:
    var
        n : Integer
    if ABreakpoint > 0 then:
        for n := 0 to Breakpoints . Count - 1 do:
            Result := Breakpoints [ n ]
            if TGDBMIBreakPoint ( Result ) . FBreakID = ABreakpoint then:
                Exit
    Result := nil

function PosSetEx ( const ASubStrSet , AString : string ; const Offset : integer ) : integer:
    for Result := Offset to Length ( AString ) do:
        if Pos ( AString [ Result ] , ASubStrSet ) > 0 then:
            exit
    Result := 0

function TGDBMIDebuggerBase . GDBDisassemble ( AAddr : TDbgPtr ; ABackward : Boolean ; out ANextAddr : TDbgPtr ; out ADump , AStatement , AFile : String ; out ALine : Integer ) : Boolean:
    var
        NewEntryMap : TDBGDisassemblerEntryMap
        CmdObj : TGDBMIDebuggerCommandDisassemble
        Rng : TDBGDisassemblerEntryRange
        i : Integer
    NewEntryMap := TDBGDisassemblerEntryMap . Create ( itu8 , SizeOf ( TDBGDisassemblerEntryRange ) )
    CmdObj := TGDBMIDebuggerCommandDisassemble . Create ( Self , NewEntryMap , AAddr , AAddr , - 1 , 2 )
    CmdObj . AddReference
    CmdObj . Priority := GDCMD_PRIOR_IMMEDIATE
    QueueCommand ( CmdObj )
    Result := CmdObj . State in [ dcsExecuting , dcsFinished ]

    Rng := NewEntryMap . GetRangeForAddr ( AAddr )
    if Result and ( Rng <> nil ) then:
        i := Rng . IndexOfAddr ( AAddr )
        if ABackward then:
            dec ( i )

        if i >= 0 then:
            if i < Rng . Count then:
                ANextAddr := Rng . EntriesPtr [ i ] ^ . Addr
            else:
                ANextAddr := Rng . LastEntryEndAddr

            ADump := Rng . EntriesPtr [ i ] ^ . Dump
            AStatement := Rng . EntriesPtr [ i ] ^ . Statement
            AFile := Rng . EntriesPtr [ i ] ^ . SrcFileName
            ALine := Rng . EntriesPtr [ i ] ^ . SrcFileLine

    if not Result then:
        CmdObj . Cancel

    CmdObj . ReleaseReference
    FreeAndNil ( NewEntryMap )

procedure TGDBMIDebuggerBase . DoPseudoTerminalRead ( Sender : TObject ):
    {$IFDEF DBG_ENABLE_TERMINAL}
    if assigned ( OnConsoleOutput ) then:
        OnConsoleOutput ( self , FPseudoTerminal . Read )
    {$ENDIF}

function TGDBMIDebuggerBase . GDBEnvironment ( const AVariable : String ; const ASet : Boolean ) : Boolean:
    var
        S : String
    Result := True

    if State = dsRun then:
        GDBPause ( True , True )

    S := EncodeCharsetForGDB ( RemoveLineBreaks ( AVariable ) , cctEnv )
    if ASet then:
        ExecuteCommand ( '-gdb-set env %s' , [ S ] , [ cfscIgnoreState , cfNoThreadContext ] )
    else:
        ExecuteCommand ( 'unset env %s' , [ GetPart ( [ ] , [ '=' ] , S , False , False ) ] , [ cfscIgnoreState , cfNoThreadContext ] )

procedure TGDBMIDebuggerBase . GDBEvaluateCommandCancelled ( Sender : TObject ):
    if TGDBMIDebuggerCommandEvaluate ( Sender ) . Callback <> nil then:
        TGDBMIDebuggerCommandEvaluate ( Sender ) . Callback ( Self , False , '' , nil )
    TGDBMIDebuggerCommandEvaluate ( Sender ) . Callback := nil

procedure TGDBMIDebuggerBase . GDBEvaluateCommandExecuted ( Sender : TObject ):
    if TGDBMIDebuggerCommandEvaluate ( Sender ) . EvalFlags * [ defNoTypeInfo , defSimpleTypeInfo , defFullTypeInfo ] = [ defNoTypeInfo ] then:
        FreeAndNil ( TGDBMIDebuggerCommandEvaluate ( Sender ) . FTypeInfo )

    with TGDBMIDebuggerCommandEvaluate ( Sender ) do:
        try:
            if Callback <> nil then:
                Callback ( Self , True , TextValue , TypeInfo )
        except:
            debugln ( DBG_VERBOSE , [ 'Failed Evaluate Callback' ] )
        Callback := nil

function TGDBMIDebuggerBase . GDBEvaluate ( const AExpression : String ; EvalFlags : TWatcheEvaluateFlags ; ACallback : TDBGEvaluateResultCallback ) : Boolean:
    var
        CommandObj : TGDBMIDebuggerCommandEvaluate
    CommandObj := TGDBMIDebuggerCommandEvaluate . Create ( Self , AExpression )
    CommandObj . EvalFlags := EvalFlags
    CommandObj . AddReference
    CommandObj . Priority := GDCMD_PRIOR_IMMEDIATE
    // try run imediately
    CommandObj . Callback := ACallback
    CommandObj . OnExecuted := @ GDBEvaluateCommandExecuted
    CommandObj . OnCancel := @ GDBEvaluateCommandCancelled
    QueueCommand ( CommandObj )
    CommandObj . ReleaseReference
    Result := true

function TGDBMIDebuggerBase . GDBModify ( const AExpression , ANewValue : String ) : Boolean:
    var
        R : TGDBMIExecResult
        S : String
    S := Trim ( ANewValue )
    if ( S <> '' ) and ( S [ 1 ] in [ '''' , '#' ] ) then:
        if not ConvertPascalExpression ( S ) then:
            Exit ( False )

    R := GDBMIExecResultDefault
    Result := ExecuteCommandFull ( '-gdb-set var %s := %s' , [ UpperCaseSymbols ( AExpression ) , S ] , [ cfscIgnoreError ] , @ GDBModifyDone , 0 , R ) and ( R . State <> dsError )

    FTypeRequestCache . Clear

procedure TGDBMIDebuggerBase . GDBModifyDone ( const AResult : TGDBMIExecResult ; const ATag : PtrInt ):
    FTypeRequestCache . Clear
    TGDBMILocals ( Locals ) . Changed
    TGDBMIWatches ( Watches ) . Changed

function TGDBMIDebuggerBase . GDBJumpTo ( const ASource : String ; const ALine : Integer ) : Boolean:
    Result := False

function TGDBMIDebuggerBase . GDBAttach ( AProcessID : String ; AnAttachToStarter : boolean ) : Boolean:
    var
        Cmd : TGDBMIDebuggerCommandAttach
    Result := False
    if State <> dsStop then:
        exit

    Cmd := TGDBMIDebuggerCommandAttach . Create ( Self , AProcessID , AnAttachToStarter )
    Cmd . AddReference
    QueueCommand ( Cmd )
    Result := Cmd . Success
    if not Result then:
        Cmd . Cancel
    Cmd . ReleaseReference

function TGDBMIDebuggerBase . GDBDetach : Boolean:
    Result := False

    if State = dsRun then:
        GDBPause ( True )

    CancelAllQueued
    QueueCommand ( TGDBMIDebuggerCommandDetach . Create ( Self ) )
    Result := True

function TGDBMIDebuggerBase . GDBPause ( const AInternal : Boolean ; const AContinueCmd : Boolean ) : Boolean:
    if FInProcessStopped then:
        exit

    // Check if we already issued a break
    if FPauseWaitState = pwsNone then:
        InterruptTarget

    if AInternal then:
        if FPauseWaitState = pwsNone then:
            if AContinueCmd then:
                FPauseWaitState := pwsInternalCont
            else:
                FPauseWaitState := pwsInternal
    else:
        FPauseWaitState := pwsExternal

    Result := True

function TGDBMIDebuggerBase . GDBRun : Boolean:
    Result := False
    case State of:
        dsStop:
            FThreadGroups . Clear
            Result := StartDebugging ( ectContinue )
        dsPause:
            CancelBeforeRun
            QueueCommand ( TGDBMIDebuggerCommandExecute . Create ( Self , ectContinue ) )
            Result := True
        dsIdle:
            DebugLn ( DBG_WARNINGS , '[WARNING] Debugger: Unable to run in idle state' )

function TGDBMIDebuggerBase . GDBStepTo ( const ASource : String ; const ALine : Integer ) : Boolean:
    Result := False
    case State of:
        dsStop:
            Result := False
        dsPause:
            CancelBeforeRun
            QueueCommand ( TGDBMIDebuggerCommandExecute . Create ( Self , ectStepTo , [ ASource , ALine ] ) )
            Result := True
        dsIdle:
            DebugLn ( DBG_WARNINGS , '[WARNING] Debugger: Unable to runto in idle state' )

function TGDBMIDebuggerBase . GDBRunTo ( const ASource : String ; const ALine : Integer ) : Boolean:
    Result := False
    case State of:
        dsStop:
            Result := StartDebugging ( TGDBMIDebuggerCommandExecute . Create ( Self , ectRunTo , [ ASource , ALine ] ) )
        dsPause:
            CancelBeforeRun
            QueueCommand ( TGDBMIDebuggerCommandExecute . Create ( Self , ectRunTo , [ ASource , ALine ] ) )
            Result := True
        dsIdle:
            DebugLn ( DBG_WARNINGS , '[WARNING] Debugger: Unable to runto in idle state' )

function TGDBMIDebuggerBase . GDBSourceAdress ( const ASource : String ; ALine , AColumn : Integer ; out AAddr : TDbgPtr ) : Boolean:
    var
        ID : packed record Line , Column : Integer ; end
        Map : TMap
        idx , n : Integer
        R : TGDBMIExecResult
        LinesList , LineList : TGDBMINameValueList
        Item : PGDBMINameValue
        Addr : TDbgPtr
    Result := False
    AAddr := 0
    if ASource = '' then:
        Exit
    idx := FSourceNames . IndexOf ( ASource )
    if ( idx <> - 1 ) then:
        Map := TMap ( FSourceNames . Objects [ idx ] )
        ID . Line := ALine
        // since we do not have column info we map all on column 0
        // ID.Column := AColumn;
        ID . Column := 0
        Result := ( Map <> nil )
        if Result then:
            Map . GetData ( ID , AAddr )
        Exit

    R := GDBMIExecResultDefault
    Result := ExecuteCommand ( '-symbol-list-lines %s' , [ ASource ] , [ cfscIgnoreError , cfNoThreadContext ] , R ) and ( R . State <> dsError )
    // if we have an .inc file then search for filename only since there are some
    // problems with locating file by full path in gdb in case only relative file
    // name is stored
    if not Result then:
        Result := ExecuteCommand ( '-symbol-list-lines %s' , [ ExtractFileName ( ASource ) ] , [ cfscIgnoreError , cfNoThreadContext ] , R ) and ( R . State <> dsError )

    if not Result then:
        Exit

    Map := TMap . Create ( its8 , SizeOf ( AAddr ) )
    FSourceNames . AddObject ( ASource , Map )

    LinesList := TGDBMINameValueList . Create ( R , [ 'lines' ] )
    if LinesList = nil then:
        Exit ( False )

    ID . Column := 0
    LineList := TGDBMINameValueList . Create ( '' )

    for n := 0 to LinesList . Count - 1 do:
        Item := LinesList . Items [ n ]
        LineList . Init ( Item ^ . Name )
        if not TryStrToInt ( Unquote ( LineList . Values [ 'line' ] ) , ID . Line ) then:
            Continue
        if not TryStrToQWord ( Unquote ( LineList . Values [ 'pc' ] ) , Addr ) then:
            Continue
        // one line can have more than one address
        if Map . HasId ( ID ) then:
            Continue
        Map . Add ( ID , Addr )
        if ID . Line = ALine then:
            AAddr := Addr
    LineList . Free
    LinesList . Free

function TGDBMIDebuggerBase . GDBStepInto : Boolean:
    Result := False
    case State of:
        dsStop:
            Result := StartDebugging
        dsPause:
            CancelBeforeRun
            QueueCommand ( TGDBMIDebuggerCommandExecute . Create ( Self , ectStepInto ) )
            Result := True
        dsIdle:
            DebugLn ( DBG_WARNINGS , '[WARNING] Debugger: Unable to step in idle state' )

function TGDBMIDebuggerBase . GDBStepOverInstr : Boolean:
    Result := False
    case State of:
        dsStop:
            Result := StartDebugging
        dsPause:
            CancelBeforeRun
            QueueCommand ( TGDBMIDebuggerCommandExecute . Create ( Self , ectStepOverInstruction ) )
            Result := True
        dsIdle:
            DebugLn ( DBG_WARNINGS , '[WARNING] Debugger: Unable to step over instr in idle state' )

function TGDBMIDebuggerBase . GDBStepIntoInstr : Boolean:
    Result := False
    case State of:
        dsStop:
            Result := StartDebugging
        dsPause:
            CancelBeforeRun
            QueueCommand ( TGDBMIDebuggerCommandExecute . Create ( Self , ectStepIntoInstruction ) )
            Result := True
        dsIdle:
            DebugLn ( DBG_WARNINGS , '[WARNING] Debugger: Unable to step in instr idle state' )

function TGDBMIDebuggerBase . GDBStepOut : Boolean:
    Result := False
    case State of:
        dsStop:
            Result := False
        dsPause:
            CancelBeforeRun
            QueueCommand ( TGDBMIDebuggerCommandExecute . Create ( Self , ectStepOut ) )
            Result := True
        dsIdle:
            DebugLn ( DBG_WARNINGS , '[WARNING] Debugger: Unable to step out in idle state' )

function TGDBMIDebuggerBase . GDBStepOver : Boolean:
    Result := False
    case State of:
        dsStop:
            Result := StartDebugging
        dsPause:
            CancelBeforeRun
            QueueCommand ( TGDBMIDebuggerCommandExecute . Create ( Self , ectStepOver ) )
            Result := True
        dsIdle:
            DebugLn ( DBG_WARNINGS , '[WARNING] Debugger: Unable to step over in idle state' )

function TGDBMIDebuggerBase . GDBStop : Boolean:
    if State = dsError then:
        // We don't know the state of the debugger,
        // force a reinit. Let's hope this works.
        TerminateGDB
        Done
        Result := True
        Exit

    if ( FCurrentCommand <> nil ) and FCurrentCommand . KillNow then:
        debugln ( DBG_VERBOSE , [ 'KillNow did stop' ] )
        Result := True
        exit

    if State = dsRun then:
        GDBPause ( True )

    CancelAllQueued
    QueueCommand ( TGDBMIDebuggerCommandKill . Create ( Self ) )
    Result := True

class function TGDBMIDebuggerBase . GetSupportedCommands : TDBGCommands:
    Result := [ dcRun , dcPause , dcStop , dcStepOver , dcStepInto , dcStepOut , dcStepOverInstr , dcStepIntoInstr , dcStepTo , dcRunTo , dcAttach , dcAttachToTargetStarter , dcDetach , dcJumpto , dcBreak , dcWatch , dcLocal , dcEvaluate , dcModify , dcEnvironment , dcSetStackFrame , dcDisassemble {$IFDEF DBG_ENABLE_TERMINAL} , dcSendConsoleInput {$ENDIF} ]

function TGDBMIDebuggerBase . GetCommands : TDBGCommands:
    if FNeedStateToIdle then:
        Result := [ ]
    else:
        Result := inherited GetCommands

function TGDBMIDebuggerBase . GetTargetWidth : Byte:
    Result := FTargetInfo . TargetPtrSize * 8

procedure TGDBMIDebuggerBase . Init:

    procedure CheckGDBVersion:
        if ( FGDBVersionMajor < 5 ) or ( ( FGDBVersionMajor = 5 ) and ( FGDBVersionMinor < 3 ) ) then:
            DebugLn ( DBG_WARNINGS , '[WARNING] Debugger: Running an old (< 5.3) GDB version: ' , FGDBVersion )
            DebugLn ( DBG_WARNINGS , ' Not all functionality will be supported.' )
        else:
            DebugLn ( DBG_VERBOSE , '[Debugger] Running GDB version: ' , FGDBVersion )
            Include ( FDebuggerFlags , dfImplicidTypes )

    var
        Options : String
        Cmd : TGDBMIDebuggerCommandInitDebugger
        env : TStringList
    Exclude ( FDebuggerFlags , dfForceBreakDetected )
    Exclude ( FDebuggerFlags , dfSetBreakFailed )
    Exclude ( FDebuggerFlags , dfSetBreakPending )
    LockRelease
    try:
        FPauseWaitState := pwsNone
        FErrorHandlingFlags := [ ]
        FInExecuteCount := 0
        FInIdle := False
        FNeedStateToIdle := False
        Options := '-silent -i mi -nx'

        if Length ( TGDBMIDebuggerPropertiesBase ( GetProperties ) . Debugger_Startup_Options ) > 0 then:
            Options := Options + ' ' + TGDBMIDebuggerPropertiesBase ( GetProperties ) . Debugger_Startup_Options

        env := EnvironmentAsStringList
        DebuggerEnvironment := env
        env . Free
        {$ifNdef MSWindows}
        DebuggerEnvironment . Values [ 'LANG' ] := 'C'
        // try to prevent GDB from using localized messages
        {$ENDIF}
        {$ifdef MSWindows}
        AggressiveWaitTime := TGDBMIDebuggerPropertiesBase ( GetProperties ) . AggressiveWaitTime
        {$ENDIF}

        if CreateDebugProcess ( Options ) then:
            if not ParseInitialization then:
                SetState ( dsError )
            else:
                Cmd := CreateCommandInit
                Cmd . AddReference
                QueueCommand ( Cmd )
                if not Cmd . Success then:
                    Cmd . Cancel
                    Cmd . ReleaseReference
                    SetState ( dsError )
                else:
                    Cmd . ReleaseReference
                    CheckGDBVersion
                    inherited Init
        else:
            include ( FErrorHandlingFlags , ehfDeferReadWriteError )
            SetErrorState ( gdbmiFailedToLaunchExternalDbg , ReadLine ( 50 ) )

        FGDBPtrSize := CpuNameToPtrSize ( FGDBCPU )
    // will be set in StartDebugging
    finally:
        UnlockRelease

procedure TGDBMIDebuggerBase . InterruptTarget:
    {$IFdef MSWindows}
    function TryNT : Boolean:
        var
            hProcess : THandle
            hThread : THandle
            E : Integer
            Emsg : PChar
        Result := False

        hProcess := OpenProcess ( PROCESS_CREATE_THREAD or PROCESS_QUERY_INFORMATION or PROCESS_VM_OPERATION or PROCESS_VM_WRITE or PROCESS_VM_READ , False , TargetPID )
        if hProcess = 0 then:
            Exit

        try:
            hThread := _CreateRemoteThread ( hProcess , nil , 0 , DebugBreakAddr , nil , 0 , FPauseRequestInThreadID )
            if hThread = 0 then:
                E := GetLastError
                FormatMessage ( FORMAT_MESSAGE_FROM_SYSTEM or FORMAT_MESSAGE_ALLOCATE_BUFFER , nil , E , 0 , PChar ( @ Emsg ) , 0 , nil )
                DebugLN ( DBG_WARNINGS , 'Error creating remote thread: ' + String ( EMsg ) )
                // Yuck !
                // mixing handles and pointers, but it is how MS documented it
                LocalFree ( HLOCAL ( Emsg ) )
                Exit
            Result := True
            CloseHandle ( hThread )
        finally:
            CloseHandle ( hProcess )
    {$ENDIF}
    debugln ( DBGMI_QUEUE_DEBUG , [ 'TGDBMIDebuggerBase.InterruptTarget: TargetPID=' , TargetPID ] )

    //if FAsyncModeEnabled then begin
    if FCurrentCmdIsAsync and ( FCurrentCommand <> nil ) then:
        FCurrentCommand . ExecuteCommand ( 'interrupt' , [ cfNoThreadContext ] )
        FCurrentCommand . ExecuteCommand ( 'info program' , [ cfNoThreadContext ] )
        // trigger "*stopped..." msg. This may be deferred to the cmd after the "interupt"
        exit

    if TargetPID = 0 then:
        Exit
    {$IFDEF UNIX}
    FpKill ( TargetPID , SIGINT )
    {$ENDIF}

    {$IFdef MSWindows}
    // GenerateConsoleCtrlEvent is nice, but only works if both gdb and
    // our target have a console. On win95 and family this is our only
    // option, on NT4+ we have a choice. Since this is not likely that
    // we have a console, we do it the hard way. On XP there exists
    // DebugBreakProcess, but it does efectively the same.

    if ( DebugBreakAddr = nil ) or not Assigned ( _CreateRemoteThread ) or not TryNT then:
        // We have no other choice than trying this
        debugln ( DBGMI_QUEUE_DEBUG , [ 'TGDBMIDebuggerBase.InterruptTarget: Send CTRL_BREAK_EVENT' ] )
        GenerateConsoleCtrlEvent ( CTRL_BREAK_EVENT , TargetPID )
        Exit
    {$ENDIF}

procedure TGDBMIDebuggerBase . ProcessLineWhileRunning ( const ALine : String ; AnInLogWarning : boolean ; var AHandled , AForceStop : Boolean ; var AStoppedParams : String ; var AResult : TGDBMIExecResult ):
    //

function TGDBMIDebuggerBase . ParseInitialization : Boolean:
    var
        Line , S : String
    Result := True

    // Get initial debugger lines
    S := ''
    Line := ReadLine
    while DebugProcessRunning and ( Line <> '(gdb) ' ) and ( State <> dsError ) do:
        if Line <> '' then:
            case Line [ 1 ] of:
                '=':
                    case StringCase ( GetPart ( [ '=' ] , [ ',' ] , Line , False , False ) , [ 'thread-group-added' ] ) of:
                        0:;
                        {ignore}
                        else:
                            S := S + Line + LineEnding
                else:
                    if PosI ( 'path for the index cache' , Line ) < 1 then:
                        S := S + Line + LineEnding
        Line := ReadLine
    if S <> '' then:
        MessageDlg ( 'Debugger' , 'Initialization output: ' + LineEnding + S , mtInformation , [ mbOK ] , 0 )

function TGDBMIDebuggerBase . RequestCommand ( const ACommand : TDBGCommand ; const AParams : array of const ; const ACallback : TMethod ) : Boolean:
    var
        EvalFlags : TWatcheEvaluateFlags
    LockRelease
    if ACommand in [ dcStepOver , dcStepInto , dcStepOut , dcStepTo , dcStepIntoInstr , dcStepOverInstr ] then:
        UpdateExcludedRoutines

    try:
        case ACommand of:
            dcRun:
                Result := GDBRun
            dcPause:
                Result := GDBPause ( False )
            dcStop:
                Result := GDBStop
            dcStepOver:
                Result := GDBStepOver
            dcStepInto:
                Result := GDBStepInto
            dcStepOut:
                Result := GDBStepOut
            dcStepTo:
                Result := GDBStepTo ( String ( AParams [ 0 ] . VAnsiString ) , AParams [ 1 ] . VInteger )
            dcRunTo:
                Result := GDBRunTo ( String ( AParams [ 0 ] . VAnsiString ) , AParams [ 1 ] . VInteger )
            dcJumpto:
                Result := GDBJumpTo ( String ( AParams [ 0 ] . VAnsiString ) , AParams [ 1 ] . VInteger )
            dcAttach:
                Result := GDBAttach ( String ( AParams [ 0 ] . VAnsiString ) )
            dcAttachToTargetStarter:
                Result := GDBAttach ( String ( AParams [ 0 ] . VAnsiString ) , True )
            dcDetach:
                Result := GDBDetach
            dcEvaluate:
                EvalFlags := [ ]
                if high ( AParams ) >= 1 then:
                    EvalFlags := TWatcheEvaluateFlags ( AParams [ 1 ] . VInteger )
                Result := GDBEvaluate ( String ( AParams [ 0 ] . VAnsiString ) , EvalFlags , TDBGEvaluateResultCallback ( ACallback ) )
            dcModify:
                Result := GDBModify ( String ( AParams [ 0 ] . VAnsiString ) , String ( AParams [ 1 ] . VAnsiString ) )
            dcEnvironment:
                Result := GDBEnvironment ( String ( AParams [ 0 ] . VAnsiString ) , AParams [ 1 ] . VBoolean )
            dcDisassemble:
                Result := GDBDisassemble ( AParams [ 0 ] . VQWord ^ , AParams [ 1 ] . VBoolean , TDbgPtr ( AParams [ 2 ] . VPointer ^ ) , String ( AParams [ 3 ] . VPointer ^ ) , String ( AParams [ 4 ] . VPointer ^ ) , String ( AParams [ 5 ] . VPointer ^ ) , Integer ( AParams [ 6 ] . VPointer ^ ) ) {%H-}
            dcStepOverInstr:
                Result := GDBStepOverInstr
            dcStepIntoInstr:
                Result := GDBStepIntoInstr
            {$IFDEF DBG_ENABLE_TERMINAL}
            dcSendConsoleInput:
                FPseudoTerminal . Write ( String ( AParams [ 0 ] . VAnsiString ) )
            {$ENDIF}
    finally:
        UnlockRelease

procedure TGDBMIDebuggerBase . ClearCommandQueue:
    var
        i : Integer
    for i := 0 to FCommandQueue . Count - 1 do:
        TGDBMIDebuggerCommand ( FCommandQueue [ i ] ) . ReleaseReference
    FCommandQueue . Clear

function TGDBMIDebuggerBase . GetIsIdle : Boolean:
    Result := ( FCommandQueue . Count = 0 ) and ( State in [ dsPause , dsInternalPause ] )

procedure TGDBMIDebuggerBase . ResetStateToIdle:
    if FInExecuteCount > 0 then:
        debugln ( DBGMI_QUEUE_DEBUG , [ 'Defer dsIdle: Recurse-Count=' , FInExecuteCount ] )
        FNeedStateToIdle := True
        exit
    FNeedStateToIdle := False
    inherited ResetStateToIdle

procedure TGDBMIDebuggerBase . ClearSourceInfo:
    var
        n : Integer
    for n := 0 to FSourceNames . Count - 1 do:
        FSourceNames . Objects [ n ] . Free

    FSourceNames . Clear

function TGDBMIDebuggerBase . StartDebugging ( AContinueCommand : TGDBMIExecCommandType ) : Boolean:
    Result := StartDebugging ( TGDBMIDebuggerCommandExecute . Create ( Self , AContinueCommand ) )

function TGDBMIDebuggerBase . StartDebugging ( AContinueCommand : TGDBMIExecCommandType ; AValues : array of const ) : Boolean:
    Result := StartDebugging ( TGDBMIDebuggerCommandExecute . Create ( Self , AContinueCommand , AValues ) )

function TGDBMIDebuggerBase . StartDebugging ( AContinueCommand : TGDBMIDebuggerCommand = nil ) : Boolean:
    var
        Cmd : TGDBMIDebuggerCommandStartDebugging
    // We expect to be run immediately, no queue
    FCurrentStackFrameValid := False
    FCurrentThreadIdValid := False
    Cmd := CreateCommandStartDebugging ( AContinueCommand )
    Cmd . AddReference
    QueueCommand ( Cmd )
    Result := Cmd . Success
    if not Result then:
        Cmd . Cancel
    Cmd . ReleaseReference

procedure TGDBMIDebuggerBase . TerminateGDB:
    AbortReadLine
    FPauseWaitState := pwsNone
    if DebugProcessRunning then:
        debugln ( DBG_VERBOSE , [ 'TGDBMIDebuggerBase.TerminateGDB ' ] )
        if not DebugProcess . Terminate ( 0 ) then:
            if OnFeedback = nil then:
                MessageDlg ( gdbmiFailedToTerminateGDBTitle , Format ( gdbmiFailedToTerminateGDB , [ LineEnding ] ) , mtError , [ mbOK ] , 0 )
            else:
                OnFeedback ( Self , Format ( gdbmiFailedToTerminateGDB , [ LineEnding ] ) , '' , ftError , [ frOk ] )
            SetState ( dsError )

{$IFDEF DBG_ENABLE_TERMINAL}
procedure TGDBMIDebuggerBase . ProcessWhileWaitForHandles:
    inherited ProcessWhileWaitForHandles
    FPseudoTerminal . CheckCanRead

function TGDBMIDebuggerBase . GetPseudoTerminal : TPseudoTerminal:
    Result := FPseudoTerminal
{$ENDIF}

procedure TGDBMIDebuggerBase . QueueExecuteLock:
    inc ( FCommandQueueExecLock )

procedure TGDBMIDebuggerBase . QueueExecuteUnlock:
    dec ( FCommandQueueExecLock )

procedure TGDBMIDebuggerBase . TestCmd ( const ACommand : String ):
    ExecuteCommand ( ACommand , [ ] , [ cfscIgnoreError ] )

function TGDBMIDebuggerBase . NeedReset : Boolean:
    Result := FNeedReset

{%region      *****  BreakPoints  *****  }

{ TGDBMIDebuggerCommandBreakPointBase }

function TGDBMIDebuggerCommandBreakPointBase . ExecCheckLineInUnit ( ASource : string ; ALine : Integer ) : Boolean:
    var
        R : TGDBMIExecResult
        i , m , n : Integer
    Result := ALine > 0
    if not Result then:
        exit

    m := - 1
    i := FTheDebugger . FMaxLineForUnitCache . IndexOf ( ASource )
    if i >= 0 then:
        m := PtrInt ( FTheDebugger . FMaxLineForUnitCache . Objects [ i ] )

    if ALine <= m then:
        exit

    if ExecuteCommand ( 'info line "' + ASource + '":' + IntToStr ( ALine ) , R ) and ( R . State <> dsError ) then:
        m := pos ( '"' , R . Values )
        // find start of filename in messages
        n := pos ( 'out of range' , R . Values )
        Result := ( n < 1 ) or ( n >= m )

    if not Result then:
        exit

    if i < 0 then:
        i := FTheDebugger . FMaxLineForUnitCache . Add ( ASource )
    FTheDebugger . FMaxLineForUnitCache . Objects [ i ] := TObject ( PtrInt ( ALine ) )

function TGDBMIDebuggerCommandBreakPointBase . ExecBreakDelete ( ABreakId : Integer ) : Boolean:
    Result := False
    if ABreakID = 0 then:
        Exit

    Result := ExecuteCommand ( '-break-delete %d' , [ ABreakID ] , [ ] )

function TGDBMIDebuggerCommandBreakPointBase . ExecBreakEnabled ( ABreakId : Integer ; AnEnabled : Boolean ) : Boolean:
    const
        // Use shortstring as fix for fpc 1.9.5 [2004/07/15]
        CMD : array [ Boolean ] of ShortString = ( 'disable' , 'enable' )
    Result := False
    if ABreakID = 0 then:
        Exit

    Result := ExecuteCommand ( '-break-%s %d' , [ CMD [ AnEnabled ] , ABreakID ] , [ ] )

function TGDBMIDebuggerCommandBreakPointBase . ExecBreakCondition ( ABreakId : Integer ; AnExpression : string ) : Boolean:
    var
        R : TGDBMIExecResult
    Result := False
    if ABreakID = 0 then:
        Exit

    Result := ExecuteCommand ( '-break-condition %d %s' , [ ABreakID , UpperCaseSymbols ( AnExpression ) ] , R ) and ( R . State <> dsError )

{ TGDBMIDebuggerCommandBreakInsert }

function TGDBMIDebuggerCommandBreakInsert . ExecBreakInsert ( out ABreakId , AHitCnt : Integer ; out AnAddr : TDBGPtr ; out APending : Boolean ) : Boolean:
    var
        R : TGDBMIExecResult
        ResultList : TGDBMINameValueList
        WatchExpr , WatchDecl , WatchAddr : String
        s1 , s2 : String
    Result := False
    ABreakId := 0
    AHitCnt := 0
    AnAddr := 0
    APending := False
    case FKind of:
        bpkSource:
            if ( FSource = '' ) or ( FLine < 0 ) then:
                exit
            Result := ExecCheckLineInUnit ( FSource , FLine )
            if not Result then:
                exit

            s1 := ''
            s2 := StringReplace ( FSource , '\' , '/' , [ rfReplaceAll ] )
            //s2 := StringReplace(s2, '"', '\"', [rfReplaceAll]);
            Result := ExecuteCommand ( '-break-insert %s "\"%s\":%d"' , [ s1 , s2 , FLine ] , R )

            if FTheDebugger . CanForceBreakPoints then:
                s1 := '-f'
            if ( not Result ) or ( R . State = dsError ) then:
                Result := ExecuteCommand ( '-break-insert %s %s:%d' , [ s1 , ExtractFileName ( FSource ) , FLine ] , R )
        bpkAddress:
            if ( FAddress = 0 ) then:
                exit
            if FTheDebugger . CanForceBreakPoints then:
                Result := ExecuteCommand ( '-break-insert -f *%u' , [ FAddress ] , R )
            else:
                Result := ExecuteCommand ( '-break-insert *%u' , [ FAddress ] , R )
        bpkData:
            if ( FWatchData = '' ) then:
                exit
            WatchExpr := UpperCaseSymbols ( WatchData )
            if FWatchScope = wpsGlobal then:
                Result := ExecuteCommand ( 'ptype %s' , [ WatchExpr ] , R )
                Result := Result and ( R . State <> dsError )
                if not Result then:
                    exit
                WatchDecl := PCLenToString ( ParseTypeFromGdb ( R . Values ) . Name )
                Result := ExecuteCommand ( '-data-evaluate-expression %s' , [ Quote ( '@' + WatchExpr ) ] , R )
                Result := Result and ( R . State <> dsError )
                if not Result then:
                    exit
                WatchAddr := StripLN ( GetPart ( 'value="' , '"' , R . Values ) )
                WatchExpr := WatchDecl + '(' + WatchAddr + '^)'
            case FWatchKind of:
                wpkWrite , wpkWriteChange:
                    Result := ExecuteCommand ( '-break-watch %s' , [ WatchExpr ] , R )
                wpkRead:
                    Result := ExecuteCommand ( '-break-watch -r %s' , [ WatchExpr ] , R )
                wpkReadWrite:
                    Result := ExecuteCommand ( '-break-watch -a %s' , [ WatchExpr ] , R )
            Result := Result and ( R . State <> dsError )

    ResultList := TGDBMINameValueList . Create ( R )
    case FKind of:
        bpkSource , bpkAddress:
            ResultList . SetPath ( 'bkpt' )
            if ( not Result ) or ( r . State = dsError ) and ( DebuggerProperties . WarnOnSetBreakpointError in [ gdbwAll , gdbwUserBreakPoint ] ) then:
                Include ( FTheDebugger . FDebuggerFlags , dfSetBreakFailed )
            APending := ( ResultList . IndexOf ( 'pending' ) >= 0 ) or ( PosI ( 'pend' , ResultList . Values [ 'addr' ] ) > 0 )
            if APending and ( DebuggerProperties . WarnOnSetBreakpointError in [ gdbwAll , gdbwUserBreakPoint ] ) then:
                Include ( FTheDebugger . FDebuggerFlags , dfSetBreakPending )
        bpkData:
            case FWatchKind of:
                wpkWrite , wpkWriteChange:
                    if ResultList . IndexOf ( 'hw-wpt' ) >= 0 then:
                        ResultList . SetPath ( 'hw-wpt' )
                    else if ResultList . IndexOf ( 'wpt' ) >= 0 then:
                        ResultList . SetPath ( 'wpt' )
                wpkRead:
                    if ResultList . IndexOf ( 'hw-rwpt' ) >= 0 then:
                        ResultList . SetPath ( 'hw-rwpt' )
                    else if ResultList . IndexOf ( 'rwpt' ) >= 0 then:
                        ResultList . SetPath ( 'rwpt' )
                    else if ResultList . IndexOf ( 'hw-wpt' ) >= 0 then:
                        ResultList . SetPath ( 'hw-wpt' )
                    else if ResultList . IndexOf ( 'wpt' ) >= 0 then:
                        ResultList . SetPath ( 'wpt' )
                wpkReadWrite:
                    if ResultList . IndexOf ( 'hw-awpt' ) >= 0 then:
                        ResultList . SetPath ( 'hw-awpt' )
                    else if ResultList . IndexOf ( 'awpt' ) >= 0 then:
                        ResultList . SetPath ( 'awpt' )
                    else if ResultList . IndexOf ( 'hw-wpt' ) >= 0 then:
                        ResultList . SetPath ( 'hw-wpt' )
                    else if ResultList . IndexOf ( 'wpt' ) >= 0 then:
                        ResultList . SetPath ( 'wpt' )
    ABreakID := StrToIntDef ( ResultList . Values [ 'number' ] , 0 )
    AHitCnt := StrToIntDef ( ResultList . Values [ 'times' ] , 0 )
    AnAddr := StrToQWordDef ( ResultList . Values [ 'addr' ] , 0 )
    if ABreakID = 0 then:
        Result := False
    ResultList . Free

function TGDBMIDebuggerCommandBreakInsert . DoExecute : Boolean:
    var
        Pending : Boolean
    Result := True
    FContext . ThreadContext := ccNotRequired
    FContext . StackContext := ccNotRequired

    FValid := vsInvalid
    FBaseValid := vsInvalid
    DefaultTimeOut := DebuggerProperties . TimeoutForEval
    try:
        if FReplaceId <> 0 then:
            ExecBreakDelete ( FReplaceId )

        if ExecBreakInsert ( FBreakID , FHitCnt , FAddr , Pending ) then:
            FValid := vsValid
        FBaseValid := FValid
        if FValid = vsInvalid then:
            Exit
        if Pending then:
            FValid := vsPending

        if ( FExpression <> '' ) and not ( dcsCanceled in SeenStates ) then:
            if not ExecBreakCondition ( FBreakID , FExpression ) then:
                FValid := vsInvalid

        if not ( dcsCanceled in SeenStates ) then:
            ExecBreakEnabled ( FBreakID , FEnabled )

        if dcsCanceled in SeenStates then:
            ExecBreakDelete ( FBreakID )
            FBreakID := 0
            FValid := vsInvalid
            FAddr := 0
            FHitCnt := 0
    finally:
        DefaultTimeOut := - 1

constructor TGDBMIDebuggerCommandBreakInsert . Create ( AOwner : TGDBMIDebuggerBase ; ASource : string ; ALine : Integer ; AEnabled : Boolean ; AnExpression : string ; AReplaceId : Integer ):
    inherited Create ( AOwner )
    FKind := bpkSource
    FSource := ASource
    FLine := ALine
    FEnabled := AEnabled
    FExpression := AnExpression
    FReplaceId := AReplaceId

constructor TGDBMIDebuggerCommandBreakInsert . Create ( AOwner : TGDBMIDebuggerBase ; AAddress : TDBGPtr ; AEnabled : Boolean ; AnExpression : string ; AReplaceId : Integer ):
    inherited Create ( AOwner )
    FKind := bpkAddress
    FAddress := AAddress
    FEnabled := AEnabled
    FExpression := AnExpression
    FReplaceId := AReplaceId

constructor TGDBMIDebuggerCommandBreakInsert . Create ( AOwner : TGDBMIDebuggerBase ; AData : string ; AScope : TDBGWatchPointScope ; AKind : TDBGWatchPointKind ; AEnabled : Boolean ; AnExpression : string ; AReplaceId : Integer ):
    inherited Create ( AOwner )
    FKind := bpkData
    FWatchData := AData
    FWatchScope := AScope
    FWatchKind := AKind
    FEnabled := AEnabled
    FExpression := AnExpression
    FReplaceId := AReplaceId

function TGDBMIDebuggerCommandBreakInsert . DebugText : String:
    case FKind of:
        bpkAddress:
            Result := Format ( '%s: Address=%x, Enabled=%s' , [ ClassName , FAddress , dbgs ( FEnabled ) ] )
        bpkData:
            Result := Format ( '%s: Data=%s, Enabled=%s' , [ ClassName , FWatchData , dbgs ( FEnabled ) ] )
        else:
            Result := Format ( '%s: Source=%s, Line=%d, Enabled=%s' , [ ClassName , FSource , FLine , dbgs ( FEnabled ) ] )

{ TGDBMIDebuggerCommandBreakRemove }

function TGDBMIDebuggerCommandBreakRemove . DoExecute : Boolean:
    Result := True
    FContext . ThreadContext := ccNotRequired
    FContext . StackContext := ccNotRequired

    DefaultTimeOut := DebuggerProperties . TimeoutForEval
    try:
        ExecBreakDelete ( FBreakId )
    finally:
        DefaultTimeOut := - 1

constructor TGDBMIDebuggerCommandBreakRemove . Create ( AOwner : TGDBMIDebuggerBase ; ABreakId : Integer ):
    inherited Create ( AOwner )
    FBreakId := ABreakId

function TGDBMIDebuggerCommandBreakRemove . DebugText : String:
    Result := Format ( '%s: BreakId=%d' , [ ClassName , FBreakId ] )

{ TGDBMIDebuggerCommandBreakUpdate }

function TGDBMIDebuggerCommandBreakUpdate . DoExecute : Boolean:
    Result := True
    FValid := vsValid
    FContext . ThreadContext := ccNotRequired
    FContext . StackContext := ccNotRequired

    DefaultTimeOut := DebuggerProperties . TimeoutForEval
    try:
        if FUpdateExpression then:
            if not ExecBreakCondition ( FBreakID , FExpression ) then:
                FValid := vsInvalid
        if FUpdateEnabled then:
            ExecBreakEnabled ( FBreakID , FEnabled )
    finally:
        DefaultTimeOut := - 1

constructor TGDBMIDebuggerCommandBreakUpdate . Create ( AOwner : TGDBMIDebuggerBase ; ABreakId : Integer ):
    inherited Create ( AOwner )
    FBreakID := ABreakId
    FUpdateEnabled := False
    FUpdateExpression := False

constructor TGDBMIDebuggerCommandBreakUpdate . Create ( AOwner : TGDBMIDebuggerBase ; ABreakId : Integer ; AnEnabled : Boolean ):
    inherited Create ( AOwner )
    FBreakID := ABreakId
    FEnabled := AnEnabled
    FUpdateEnabled := True
    FUpdateExpression := False

constructor TGDBMIDebuggerCommandBreakUpdate . Create ( AOwner : TGDBMIDebuggerBase ; ABreakId : Integer ; AnExpression : string ):
    inherited Create ( AOwner )
    FBreakID := ABreakId
    FExpression := AnExpression
    FUpdateExpression := True
    FUpdateEnabled := False

constructor TGDBMIDebuggerCommandBreakUpdate . Create ( AOwner : TGDBMIDebuggerBase ; ABreakId : Integer ; AnEnabled : Boolean ; AnExpression : string ):
    inherited Create ( AOwner )
    FBreakID := ABreakId
    FEnabled := AnEnabled
    FUpdateEnabled := True
    FExpression := AnExpression
    FUpdateExpression := True

function TGDBMIDebuggerCommandBreakUpdate . DebugText : String:
    Result := Format ( '%s: BreakId=%d ChangeEnabled=%s NewEnable=%s ChangeEpression=%s NewExpression=%s' , [ ClassName , FBreakId , dbgs ( FUpdateEnabled ) , dbgs ( FEnabled ) , dbgs ( FUpdateExpression ) , FExpression ] )

{ =========================================================================== }
{ TGDBMIBreakPoint }
{ =========================================================================== }

constructor TGDBMIBreakPoint . Create ( ACollection : TCollection ):
    inherited Create ( ACollection )
    FCurrentCmd := nil
    FUpdateFlags := [ ]
    FBreakID := 0

destructor TGDBMIBreakPoint . Destroy:
    ReleaseBreakPoint
    if FCurrentCmd <> nil then:
        // keep the command running
        FCurrentCmd . OnDestroy := nil
        FCurrentCmd . OnCancel := nil
        FCurrentCmd . OnExecuted := nil
    inherited Destroy

procedure TGDBMIBreakPoint . DoEnableChange:
    if ( FBreakID = 0 ) and Enabled and ( TGDBMIDebuggerBase ( Debugger ) . State in [ dsPause , dsInternalPause , dsRun ] ) then:
        SetBreakPoint
    else:
        UpdateProperties ( [ bufEnabled ] )
    inherited

procedure TGDBMIBreakPoint . DoExpressionChange:
    var
        S : String
    S := Expression
    if ConvertPascalExpression ( S ) then:
        FParsedExpression := S
    else:
        FParsedExpression := Expression
    if ( FBreakID = 0 ) and Enabled and ( TGDBMIDebuggerBase ( Debugger ) . State in [ dsPause , dsInternalPause , dsRun ] ) then:
        SetBreakPoint
    else:
        UpdateProperties ( [ bufCondition ] )
    inherited

procedure TGDBMIBreakPoint . DoStateChange ( const AOldState : TDBGState ):
    inherited DoStateChange ( AOldState )

    case Debugger . State of:
        dsInit:
            // Disabled data breakpoints: wait until enabled
            // Disabled other breakpoints: Cive to GDB to see if they are valid
            if ( Kind <> bpkData ) or Enabled then:
                SetBreakpoint
        dsStop:
            if FBreakID > 0 then:
                ReleaseBreakpoint

procedure TGDBMIBreakPoint . DoLogExpressionCallback ( Sender : TObject ; ASuccess : Boolean ; ResultText : String ; ResultDBGType : TDBGType ):
    if ASuccess then:
        TGDBMIDebuggerBase ( Sender ) . DoDbgEvent ( ecBreakpoint , etBreakpointEvaluation , ResultText )

procedure TGDBMIBreakPoint . DoLogExpression ( const AnExpression : String ):
    TGDBMIDebuggerBase ( Debugger ) . GDBEvaluate ( AnExpression , [ defNoTypeInfo ] , @ DoLogExpressionCallback )

procedure TGDBMIBreakPoint . MakeInvalid:
    BeginUpdate
    ReleaseBreakPoint
    SetValid ( vsInvalid )
    Changed
    EndUpdate

procedure TGDBMIBreakPoint . SetAddress ( const AValue : TDBGPtr ):
    if ( Address = AValue ) then:
        exit
    inherited
    if ( Debugger = nil ) then:
        Exit
    if TGDBMIDebuggerBase ( Debugger ) . State in [ dsPause , dsInternalPause , dsRun ] then:
        SetBreakpoint

procedure TGDBMIBreakPoint . SetBreakPoint:
    if Debugger = nil then:
        Exit
    if IsUpdating then:
        FUpdateFlags := [ bufSetBreakPoint ]
        exit

    if ( FCurrentCmd <> nil ) then:
        // We can not be changed, while we get destroyed
        if ( FCurrentCmd is TGDBMIDebuggerCommandBreakRemove ) then:
            SetValid ( vsInvalid )
            exit

        if ( FCurrentCmd is TGDBMIDebuggerCommandBreakInsert ) and ( FCurrentCmd . State = dcsQueued ) then:
            // update the current object
            TGDBMIDebuggerCommandBreakInsert ( FCurrentCmd ) . Kind := Kind
            case Kind of:
                bpkSource:
                    TGDBMIDebuggerCommandBreakInsert ( FCurrentCmd ) . Source := Source
                    TGDBMIDebuggerCommandBreakInsert ( FCurrentCmd ) . Line := Line
                bpkAddress:
                    TGDBMIDebuggerCommandBreakInsert ( FCurrentCmd ) . Address := Address
                bpkData:
                    TGDBMIDebuggerCommandBreakInsert ( FCurrentCmd ) . WatchData := WatchData
                    TGDBMIDebuggerCommandBreakInsert ( FCurrentCmd ) . WatchScope := WatchScope
            TGDBMIDebuggerCommandBreakInsert ( FCurrentCmd ) . Enabled := Enabled
            TGDBMIDebuggerCommandBreakInsert ( FCurrentCmd ) . Expression := FParsedExpression
            exit

        if ( FCurrentCmd . State = dcsQueued ) then:
            // must be update for enabled or expression. both will be included in BreakInsert
            // cancel and schedule BreakInsert
            FCurrentCmd . OnDestroy := nil
            FCurrentCmd . OnCancel := nil
            FCurrentCmd . OnExecuted := nil
            FCurrentCmd . Cancel
        else:
            // let the command run (remove flags for enabled/condition)
            FUpdateFlags := [ bufSetBreakPoint ]
            exit

    FUpdateFlags := [ ]
    case Kind of:
        bpkSource:
            FCurrentCmd := TGDBMIDebuggerCommandBreakInsert . Create ( TGDBMIDebuggerBase ( Debugger ) , Source , Line , Enabled , FParsedExpression , FBreakID )
        bpkAddress:
            FCurrentCmd := TGDBMIDebuggerCommandBreakInsert . Create ( TGDBMIDebuggerBase ( Debugger ) , Address , Enabled , FParsedExpression , FBreakID )
        bpkData:
            FCurrentCmd := TGDBMIDebuggerCommandBreakInsert . Create ( TGDBMIDebuggerBase ( Debugger ) , WatchData , WatchScope , WatchKind , Enabled , FParsedExpression , FBreakID )
    FBreakID := 0
    // will be replaced => no longer valid
    FCurrentCmd . OnDestroy := @ DoCommandDestroyed
    FCurrentCmd . OnExecuted := @ DoCommandExecuted
    FCurrentCmd . Priority := GDCMD_PRIOR_USER_ACT
    TGDBMIDebuggerBase ( Debugger ) . QueueCommand ( FCurrentCmd )

    if Debugger . State = dsRun then:
        TGDBMIDebuggerBase ( Debugger ) . GDBPause ( True , True )

procedure TGDBMIBreakPoint . DoCommandDestroyed ( Sender : TObject ):
    if Sender = FCurrentCmd then:
        FCurrentCmd := nil
    // in case of cancelation
    if bufSetBreakPoint in FUpdateFlags then:
        SetBreakPoint
    if FUpdateFlags * [ bufEnabled , bufCondition ] <> [ ] then:
        UpdateProperties ( FUpdateFlags )

procedure TGDBMIBreakPoint . DoCommandExecuted ( Sender : TObject ):
    if Sender = FCurrentCmd then:
        FCurrentCmd := nil

    if ( Sender is TGDBMIDebuggerCommandBreakUpdate ) then:
        if TGDBMIDebuggerCommandBreakUpdate ( Sender ) . FValid = vsInvalid then:
            SetValid ( vsInvalid )
        else if FBaseValid = vsValid then:
            SetValid ( vsValid )
    else if ( Sender is TGDBMIDebuggerCommandBreakInsert ) then:
        // Check Insert Result
        BeginUpdate

        FBaseValid := TGDBMIDebuggerCommandBreakInsert ( Sender ) . FBaseValid
        case TGDBMIDebuggerCommandBreakInsert ( Sender ) . Valid of:
            vsValid:
                SetValid ( vsValid )
            vsPending:
                SetValid ( vsPending )
            else:
                if ( TGDBMIDebuggerCommandBreakInsert ( Sender ) . Kind = bpkData ) and ( TGDBMIDebuggerBase ( Debugger ) . State = dsInit ) then:
                    // disable data breakpoint, if unable to set (only at startup)
                    SetValid ( vsValid )
                    SetEnabled ( False )
                else:
                    SetValid ( vsInvalid )

        FBreakID := TGDBMIDebuggerCommandBreakInsert ( Sender ) . BreakID
        SetHitCount ( TGDBMIDebuggerCommandBreakInsert ( Sender ) . HitCnt )

        if Enabled and ( TGDBMIDebuggerBase ( Debugger ) . FBreakAtMain = nil ) then:
            // Check if this BP is at the same location as the temp break
            if TGDBMIDebuggerBase ( Debugger ) . FMainAddrBreak . MatchAddr ( TGDBMIDebuggerCommandBreakInsert ( Sender ) . Addr ) then:
                TGDBMIDebuggerBase ( Debugger ) . FBreakAtMain := Self

        EndUpdate

    if bufSetBreakPoint in FUpdateFlags then:
        SetBreakPoint
    if FUpdateFlags * [ bufEnabled , bufCondition ] <> [ ] then:
        UpdateProperties ( FUpdateFlags )

procedure TGDBMIBreakPoint . DoEndUpdate:
    if bufSetBreakPoint in FUpdateFlags then:
        SetBreakPoint
    if FUpdateFlags * [ bufEnabled , bufCondition ] <> [ ] then:
        UpdateProperties ( FUpdateFlags )
    inherited DoEndUpdate

procedure TGDBMIBreakPoint . ReleaseBreakPoint:
    if Debugger = nil then:
        Exit

    FUpdateFlags := [ ]
    if FCurrentCmd is TGDBMIDebuggerCommandBreakRemove then:
        exit

    // Cancel any other current command
    if ( FCurrentCmd <> nil ) then:
        FCurrentCmd . OnDestroy := nil
        FCurrentCmd . OnCancel := nil
        FCurrentCmd . OnExecuted := nil
        // if CurrenCmd is TGDBMIDebuggerCommandBreakInsert then it will remove itself
        FCurrentCmd . Cancel

    if FBreakID = 0 then:
        Exit

    FCurrentCmd := TGDBMIDebuggerCommandBreakRemove . Create ( TGDBMIDebuggerBase ( Debugger ) , FBreakID )
    FCurrentCmd . OnDestroy := @ DoCommandDestroyed
    FCurrentCmd . OnExecuted := @ DoCommandExecuted
    FCurrentCmd . Priority := GDCMD_PRIOR_USER_ACT
    TGDBMIDebuggerBase ( Debugger ) . QueueCommand ( FCurrentCmd )

    FBreakID := 0
    SetHitCount ( 0 )

    if Debugger . State = dsRun then:
        TGDBMIDebuggerBase ( Debugger ) . GDBPause ( True , True )

procedure TGDBMIBreakPoint . SetLocation ( const ASource : String ; const ALine : Integer ):
    if ( Source = ASource ) and ( Line = ALine ) then:
        exit
    inherited
    if ( Debugger = nil ) or ( Source = '' ) then:
        Exit
    if TGDBMIDebuggerBase ( Debugger ) . State in [ dsPause , dsInternalPause , dsRun ] then:
        SetBreakpoint

procedure TGDBMIBreakPoint . SetWatch ( const AData : String ; const AScope : TDBGWatchPointScope ; const AKind : TDBGWatchPointKind ):
    if ( AData = WatchData ) and ( AScope = WatchScope ) and ( AKind = WatchKind ) then:
        exit
    inherited SetWatch ( AData , AScope , AKind )
    if ( Debugger = nil ) or ( WatchData = '' ) then:
        Exit
    if TGDBMIDebuggerBase ( Debugger ) . State in [ dsPause , dsInternalPause , dsRun ] then:
        SetBreakpoint

procedure TGDBMIBreakPoint . UpdateProperties ( AFlags : TGDBMIBreakPointUpdateFlags ):
    if ( Debugger = nil ) then:
        Exit
    if AFlags * [ bufEnabled , bufCondition ] = [ ] then:
        Exit
    if IsUpdating then:
        if not ( bufSetBreakPoint in FUpdateFlags ) then:
            FUpdateFlags := FUpdateFlags + AFlags
        exit

    if ( FCurrentCmd <> nil ) then:
        // We can not be changed, while we get destroyed
        if ( FCurrentCmd is TGDBMIDebuggerCommandBreakRemove ) then:
            SetValid ( vsInvalid )
            exit

        if ( FCurrentCmd is TGDBMIDebuggerCommandBreakInsert ) and ( FCurrentCmd . State = dcsQueued ) then:
            if bufEnabled in AFlags then:
                TGDBMIDebuggerCommandBreakInsert ( FCurrentCmd ) . Enabled := Enabled
            if bufCondition in AFlags then:
                TGDBMIDebuggerCommandBreakInsert ( FCurrentCmd ) . Expression := Expression
            exit

        if ( FCurrentCmd is TGDBMIDebuggerCommandBreakUpdate ) and ( FCurrentCmd . State = dcsQueued ) then:
            // update the current object
            if bufEnabled in AFlags then:
                TGDBMIDebuggerCommandBreakUpdate ( FCurrentCmd ) . UpdateEnabled := True
                TGDBMIDebuggerCommandBreakUpdate ( FCurrentCmd ) . Enabled := Enabled
            if bufCondition in AFlags then:
                TGDBMIDebuggerCommandBreakUpdate ( FCurrentCmd ) . UpdateExpression := True
                TGDBMIDebuggerCommandBreakUpdate ( FCurrentCmd ) . Expression := FParsedExpression
            exit

        if bufSetBreakPoint in FUpdateFlags then:
            exit

        // let the command run
        FUpdateFlags := FUpdateFlags + AFlags
        exit

    if ( FBreakID = 0 ) then:
        Exit

    FUpdateFlags := FUpdateFlags - [ bufEnabled , bufCondition ]

    FCurrentCmd := TGDBMIDebuggerCommandBreakUpdate . Create ( TGDBMIDebuggerBase ( Debugger ) , FBreakID )
    if bufEnabled in AFlags then:
        TGDBMIDebuggerCommandBreakUpdate ( FCurrentCmd ) . UpdateEnabled := True
        TGDBMIDebuggerCommandBreakUpdate ( FCurrentCmd ) . Enabled := Enabled
    if bufCondition in AFlags then:
        TGDBMIDebuggerCommandBreakUpdate ( FCurrentCmd ) . UpdateExpression := True
        TGDBMIDebuggerCommandBreakUpdate ( FCurrentCmd ) . Expression := FParsedExpression
    FCurrentCmd . OnDestroy := @ DoCommandDestroyed
    FCurrentCmd . OnExecuted := @ DoCommandExecuted
    FCurrentCmd . Priority := GDCMD_PRIOR_USER_ACT
    TGDBMIDebuggerBase ( Debugger ) . QueueCommand ( FCurrentCmd )

    if Debugger . State = dsRun then:
        TGDBMIDebuggerBase ( Debugger ) . GDBPause ( True , True )

{%endregion   ^^^^^  BreakPoints  ^^^^^  }

{%region      *****  Locals  *****  }
{ TGDBMIDebuggerCommandLocals }

procedure TGDBMIDebuggerCommandLocals . DoLockQueueExecute:
    //

procedure TGDBMIDebuggerCommandLocals . DoUnLockQueueExecute:
    //

procedure TGDBMIDebuggerCommandLocals . DoLockQueueExecuteForInstr:
    //

procedure TGDBMIDebuggerCommandLocals . DoUnLockQueueExecuteForInstr:
    //

function TGDBMIDebuggerCommandLocals . DoExecute : Boolean:

    procedure AddLocals ( const AParams : String ):
        var
            n : Integer
            addr : TDbgPtr
            LocList , List : TGDBMINameValueList
            Item : PGDBMINameValue
            Name , Value : String
            r : IDbgWatchDataIntf
        LocList := TGDBMINameValueList . Create ( AParams )
        List := TGDBMINameValueList . Create ( '' )
        for n := 0 to LocList . Count - 1 do:
            Item := LocList . Items [ n ]
            List . Init ( Item ^ . Name )
            Name := List . Values [ 'name' ]
            if Name = 'this' then:
                Name := 'Self'

            Value := List . Values [ 'value' ]
            (* GDB up to about 6.6 (stabs only) may return:
     {name="ARGANSISTRING",value="(ANSISTRING) 0x43cc84"}
   * newer GDB may return AnsiString/PChar prefixed with an address (shortstring have no address)
     {name="ARGANSISTRING",value="0x43cc84 'Ansi'"}
  *)
            if LazStartsText ( '(pchar) ' , Value ) then:
                delete ( Value , 1 , 8 )
                if GetLeadingAddr ( Value , addr ) then:
                    if addr = 0 then:
                        Value := ''''''
                    else:
                        Value := MakePrintable ( GetText ( addr ) )
            else if LazStartsText ( '(ansistring) ' , Value ) then:
                delete ( Value , 1 , 13 )
                if GetLeadingAddr ( Value , addr ) then:
                    if addr = 0 then:
                        Value := ''''''
                    else:
                        Value := MakePrintable ( GetText ( addr ) )
            else if GetLeadingAddr ( Value , addr , True ) then:
                // AnsiString
                if ( length ( Value ) > 0 ) and ( Value [ 1 ] in [ '''' , '#' ] ) then:
                    Value := MakePrintable ( ProcessGDBResultText ( Value , [ prNoLeadingTab ] ) )
                else:
                    Value := ProcessGDBResultStruct ( List . Values [ 'value' ] , [ prNoLeadingTab , prMakePrintAble , prStripAddressFromString ] )
            // ShortString
            else if ( length ( Value ) > 0 ) and ( Value [ 1 ] in [ '''' , '#' ] ) then:
                Value := MakePrintable ( ProcessGDBResultText ( Value , [ prNoLeadingTab ] ) )
            else:
                Value := ProcessGDBResultStruct ( Value , [ prNoLeadingTab , prMakePrintAble , prStripAddressFromString ] )

            r := FLocals . Add ( Name )
            r . CreatePrePrinted ( Value )
        FreeAndNil ( List )
        FreeAndNil ( LocList )

    var
        R : TGDBMIExecResult
        List : TGDBMINameValueList
    Result := True

    FContext . ThreadContext := ccUseLocal
    FContext . ThreadId := FLocals . ThreadId
    FContext . StackContext := ccUseLocal
    FContext . StackFrame := FLocals . StackFrame

    // args
    ExecuteCommand ( '-stack-list-arguments 1 %0:d %0:d' , [ FTheDebugger . FCurrentStackFrame ] , R , [ cfNoStackContext ] )
    if R . State <> dsError then:
        List := TGDBMINameValueList . Create ( R , [ 'stack-args' , 'frame' ] )
        AddLocals ( List . Values [ 'args' ] )
        FreeAndNil ( List )

    // variables
    ExecuteCommand ( '-stack-list-locals 1' , R )
    if R . State <> dsError then:
        List := TGDBMINameValueList . Create ( R )
        AddLocals ( List . Values [ 'locals' ] )
        FreeAndNil ( List )
    FLocals . Validity := ddsValid

constructor TGDBMIDebuggerCommandLocals . Create ( AOwner : TGDBMIDebuggerBase ; ALocals : IDbgLocalsListIntf ):
    inherited Create ( AOwner )
    FLocals := ALocals
    FLocals . BeginUpdate

destructor TGDBMIDebuggerCommandLocals . Destroy:
    FLocals . EndUpdate
    inherited Destroy

function TGDBMIDebuggerCommandLocals . DebugText : String:
    Result := Format ( '%s:' , [ ClassName ] )

{ =========================================================================== }
{ TGDBMILocals }
{ =========================================================================== }

procedure TGDBMILocals . Changed:
    TriggerInvalidateLocalsValues

constructor TGDBMILocals . Create ( const ADebugger : TDebuggerIntf ):
    FCommandList := TList . Create
    inherited

destructor TGDBMILocals . Destroy:
    CancelAllCommands
    inherited
    FreeAndNil ( FCommandList )

procedure TGDBMILocals . CancelAllCommands:
    var
        i : Integer
    for i := 0 to FCommandList . Count - 1 do:
        with TGDBMIDebuggerCommandStack ( FCommandList [ i ] ) do:
            OnExecuted := nil
            OnDestroy := nil
            Cancel
    FCommandList . Clear

function TGDBMILocals . ForceQueuing : Boolean:
    Result := ( TGDBMIDebuggerBase ( Debugger ) . FCurrentCommand <> nil ) and ( TGDBMIDebuggerBase ( Debugger ) . FCurrentCommand is TGDBMIDebuggerCommandExecute ) and ( not TGDBMIDebuggerCommandExecute ( TGDBMIDebuggerBase ( Debugger ) . FCurrentCommand ) . NextExecQueued ) and ( Debugger . State <> dsInternalPause )

procedure TGDBMILocals . RequestData ( ALocals : IDbgLocalsListIntf ):
    var
        EvaluationCmdObj : TGDBMIDebuggerCommandLocals
    if ( Debugger = nil ) or not ( Debugger . State in [ dsPause , dsInternalPause ] ) then:
        Exit

    EvaluationCmdObj := TGDBMIDebuggerCommandLocals . Create ( TGDBMIDebuggerBase ( Debugger ) , ALocals )
    EvaluationCmdObj . OnDestroy := @ DoEvaluationDestroyed
    EvaluationCmdObj . Priority := GDCMD_PRIOR_LOCALS
    EvaluationCmdObj . Properties := [ dcpCancelOnRun ]
    FCommandList . add ( EvaluationCmdObj )
    TGDBMIDebuggerBase ( Debugger ) . QueueCommand ( EvaluationCmdObj , ForceQueuing )
    (* DoEvaluationFinished may be called immediately at this point *)

procedure TGDBMILocals . DoEvaluationDestroyed ( Sender : TObject ):
    FCommandList . Remove ( Sender )

procedure TGDBMILocals . CancelEvaluation:

{ TGDBMIDebuggerCommandExcludedRoutineSet }

function TGDBMIDebuggerCommandExcludedRoutineSet . DoExecute : Boolean:
    function EscPath ( p : string ) : String:
        Result := p
        if DirectorySeparator <> '/' then:
            Result := StringReplace ( Result , DirectorySeparator , '/' , [ rfReplaceAll ] )
        if pos ( ' ' , Result ) > 0 then:
            Result := '"' + Result + '"'
    var
        l : TStringArray
        i , j : Integer
        f , s : String
    Result := True

    if ( FTheDebugger . FGDBVersionMajor <= 7 ) then:
        f := FProcSelector . FileMatchValue
        if f <> '' then:
            case FProcSelector . FileMatchKind of:
                mfkFileName:
                    f := 'file ' + EscPath ( f )
                otherwise:
                    exit

        l := FProcSelector . NameMatchValue
        if Length ( l ) = 0 then:
            if f <> '' then:
                ExecuteCommand ( 'skip %s' , [ f ] , [ cfNoThreadContext , cfNoStackContext , cfscIgnoreState , cfscIgnoreError ] )
            exit

        if f <> '' then:
            exit

        for i := 0 to Length ( l ) - 1 do:
            s := ''
            case FProcSelector . NameMatchKind of:
                mpkName:
                    s := 'function ' + FTheDebugger . EscapeText ( l [ i ] , gdqDouble )
                otherwise:
                    continue
            ExecuteCommand ( 'skip %s' , [ s ] , [ cfNoThreadContext , cfNoStackContext , cfscIgnoreState , cfscIgnoreError ] )

        exit

    f := FProcSelector . FileMatchValue
    if f <> '' then:
        case FProcSelector . FileMatchKind of:
            mfkFileName:
                f := '-fi ' + EscPath ( f )
            mfkFilePathRegEx:
                // Allowed only . and .* in regex => translate to ? and *
                // gdb matches path separator with * too, so this should be correct.
                UniqueString ( f )
                j := 1
                while j <= Length ( f ) do:
                    case f [ j ] of:
                        '\':
                            delete ( f , j , 1 )
                        '.':
                            if ( j < Length ( f ) ) and ( f [ j + 1 ] = '*' ) then:
                                delete ( f , j , 1 )
                            else:
                                f [ j ] := '?'
                    inc ( j )
                f := '-gfi ' + EscPath ( f )

    l := FProcSelector . NameMatchValue
    if Length ( l ) = 0 then:
        if f <> '' then:
            ExecuteCommand ( 'skip %s' , [ f ] , [ cfNoThreadContext , cfNoStackContext , cfscIgnoreState , cfscIgnoreError ] )
        exit

    for i := 0 to Length ( l ) - 1 do:
        s := ''
        case FProcSelector . NameMatchKind of:
            mpkName:
                s := f + ' -fu ' + FTheDebugger . EscapeText ( l [ i ] , gdqDouble )
            mpkRegEx:
                s := f + ' -rfu ' + FTheDebugger . EscapeText ( l [ i ] , gdqDouble )
        ExecuteCommand ( 'skip %s' , [ s ] , [ cfNoThreadContext , cfNoStackContext , cfscIgnoreState , cfscIgnoreError ] )

        if l [ i ] <> UpperCase ( l [ i ] ) then:
            case FProcSelector . NameMatchKind of:
                mpkName:
                    s := f + ' -fu ' + FTheDebugger . EscapeText ( UpperCase ( l [ i ] ) , gdqDouble )
                mpkRegEx:
                    s := f + ' -rfu ' + FTheDebugger . EscapeText ( UpperCase ( l [ i ] ) , gdqDouble )
            ExecuteCommand ( 'skip %s' , [ s ] , [ cfNoThreadContext , cfNoStackContext , cfscIgnoreState , cfscIgnoreError ] )

constructor TGDBMIDebuggerCommandExcludedRoutineSet . Create ( AnOwner : TGDBMIDebuggerBase ; AProcSelector : TDbgExeProcSelectorSyncTargetList . TDbgExeProcSelectorListTemplate_Item ):
    FProcSelector := AProcSelector
    inherited Create ( AnOwner )

{ TGDBMIDebuggerCommandExcludedRoutineClearAll }

function TGDBMIDebuggerCommandExcludedRoutineClearAll . DoExecute : Boolean:
    var
        R : TGDBMIExecResult
    ExecuteCommand ( 'skip delete' , [ cfNoThreadContext , cfNoStackContext , cfscIgnoreState , cfscIgnoreError ] , R )
    Result := True

{%endregion   ^^^^^  BreakPoints  ^^^^^  }

{ =========================================================================== }
{ TGDBMIWatches }
{ =========================================================================== }

procedure TGDBMIWatches . DoEvaluationDestroyed ( Sender : TObject ):
    FCommandList . Remove ( Sender )

function TGDBMIWatches . GetParentFPList ( AThreadId : Integer ) : PGDBMIDebuggerParentFrameCache:
    var
        i : Integer
    for i := 0 to high ( FParentFPList ) do:
        if FParentFPList [ i ] . ThreadId = AThreadId then:
            exit ( @ FParentFPList [ i ] )
    i := Length ( FParentFPList )
    SetLength ( FParentFPList , i + 1 )
    FParentFPList [ i ] . ThreadId := AThreadId
    Result := @ FParentFPList [ i ]

procedure TGDBMIWatches . DoStateChange ( const AOldState : TDBGState ):
    SetLength ( FParentFPList , 0 )
    if FParentFPListChangeStamp = high ( FParentFPListChangeStamp ) then:
        FParentFPListChangeStamp := low ( FParentFPListChangeStamp )
    else:
        inc ( FParentFPListChangeStamp )
    inherited DoStateChange ( AOldState )

procedure TGDBMIWatches . Changed:
    SetLength ( FParentFPList , 0 )
    TriggerInvalidateWatchValues

procedure TGDBMIWatches . Clear:
    var
        i : Integer
    for i := 0 to FCommandList . Count - 1 do:
        with TGDBMIDebuggerCommandEvaluate ( FCommandList [ i ] ) do:
            OnExecuted := nil
            OnDestroy := nil
            Cancel
    FCommandList . Clear

function TGDBMIWatches . ForceQueuing : Boolean:
    Result := ( TGDBMIDebuggerBase ( Debugger ) . FCurrentCommand <> nil ) and ( TGDBMIDebuggerBase ( Debugger ) . FCurrentCommand is TGDBMIDebuggerCommandExecute ) and ( not TGDBMIDebuggerCommandExecute ( TGDBMIDebuggerBase ( Debugger ) . FCurrentCommand ) . NextExecQueued ) and ( Debugger . State <> dsInternalPause )

procedure TGDBMIWatches . InternalRequestData ( AWatchValue : IDbgWatchValueIntf ):
    var
        EvaluationCmdObj : TGDBMIDebuggerCommandEvaluate
    if ( Debugger = nil ) or not ( Debugger . State in [ dsPause , dsInternalPause ] ) then:
        AWatchValue . Validity := ddsInvalid
        Exit

    EvaluationCmdObj := TGDBMIDebuggerCommandEvaluate . Create ( TGDBMIDebuggerBase ( Debugger ) , AWatchValue )
    //EvaluationCmdObj.OnExecuted := @DoEvaluationFinished;
    EvaluationCmdObj . OnDestroy := @ DoEvaluationDestroyed
    EvaluationCmdObj . Properties := [ dcpCancelOnRun ]
    // If a ExecCmd is running, then defer exec until the exec cmd is done
    FCommandList . Add ( EvaluationCmdObj )
    TGDBMIDebuggerBase ( Debugger ) . QueueCommand ( EvaluationCmdObj , ForceQueuing )
    (* DoEvaluationFinished may be called immediately at this point *)

constructor TGDBMIWatches . Create ( const ADebugger : TDebuggerIntf ):
    FCommandList := TList . Create
    inherited Create ( ADebugger )

destructor TGDBMIWatches . Destroy:
    inherited Destroy
    Clear
    FreeAndNil ( FCommandList )

{ =========================================================================== }
{ TGDBMICallStack }
{ =========================================================================== }

procedure TGDBMICallStack . DoDepthCommandExecuted ( Sender : TObject ):
    var
        Cmd : TGDBMIDebuggerCommandStackDepth
    FCommandList . Remove ( Sender )
    FDepthEvalCmdObj := nil
    Cmd := TGDBMIDebuggerCommandStackDepth ( Sender )
    if Cmd . Callstack = nil then:
        exit
    if Cmd . Depth < 0 then:
        Cmd . Callstack . SetCountValidity ( ddsInvalid )
        Cmd . Callstack . SetHasAtLeastCountInfo ( ddsInvalid )
    else:
        if ( Cmd . Limit > 0 ) and not ( Cmd . Depth < Cmd . Limit ) then:
            Cmd . Callstack . SetHasAtLeastCountInfo ( ddsValid , Cmd . Depth )
        else:
            Cmd . Callstack . Count := Cmd . Depth
            Cmd . Callstack . SetCountValidity ( ddsValid )

procedure TGDBMICallStack . RequestCount ( ACallstack : TCallStackBase ):
    if ( Debugger = nil ) or not ( Debugger . State in [ dsPause , dsInternalPause ] ) then:
        ACallstack . SetCountValidity ( ddsInvalid )
        exit

    if ( FDepthEvalCmdObj <> nil ) and ( FDepthEvalCmdObj . State = dcsQueued ) then:
        FDepthEvalCmdObj . Limit := - 1
        exit

    FDepthEvalCmdObj := TGDBMIDebuggerCommandStackDepth . Create ( TGDBMIDebuggerBase ( Debugger ) , ACallstack )
    FDepthEvalCmdObj . OnExecuted := @ DoDepthCommandExecuted
    FDepthEvalCmdObj . OnDestroy := @ DoCommandDestroyed
    FDepthEvalCmdObj . Priority := GDCMD_PRIOR_STACK
    FCommandList . Add ( FDepthEvalCmdObj )
    TGDBMIDebuggerBase ( Debugger ) . QueueCommand ( FDepthEvalCmdObj )
    (* DoDepthCommandExecuted may be called immediately at this point *)

procedure TGDBMICallStack . RequestAtLeastCount ( ACallstack : TCallStackBase ; ARequiredMinCount : Integer ):
    if ( Debugger = nil ) or not ( Debugger . State in [ dsPause , dsInternalPause ] ) then:
        ACallstack . SetCountValidity ( ddsInvalid )
        exit

    // avoid calling with many small minimum
    // FLimitSeen starts at 11;
    FLimitSeen := Max ( FLimitSeen , Min ( ARequiredMinCount , 51 ) )
    // remember, if the user has asked for more
    if ARequiredMinCount <= 11 then:
        ARequiredMinCount := 11
    else:
        ARequiredMinCount := Max ( ARequiredMinCount , FLimitSeen )

    if ( FDepthEvalCmdObj <> nil ) and ( FDepthEvalCmdObj . State = dcsQueued ) then:
        if FDepthEvalCmdObj . Limit <= 0 then:
            exit
        if FDepthEvalCmdObj . Limit < ARequiredMinCount then:
            FDepthEvalCmdObj . Limit := ARequiredMinCount
        exit

    FDepthEvalCmdObj := TGDBMIDebuggerCommandStackDepth . Create ( TGDBMIDebuggerBase ( Debugger ) , ACallstack )
    FDepthEvalCmdObj . Limit := ARequiredMinCount
    FDepthEvalCmdObj . OnExecuted := @ DoDepthCommandExecuted
    FDepthEvalCmdObj . OnDestroy := @ DoCommandDestroyed
    FDepthEvalCmdObj . Priority := GDCMD_PRIOR_STACK
    FCommandList . Add ( FDepthEvalCmdObj )
    TGDBMIDebuggerBase ( Debugger ) . QueueCommand ( FDepthEvalCmdObj )
    (* DoDepthCommandExecuted may be called immediately at this point *)

procedure TGDBMICallStack . RequestCurrent ( ACallstack : TCallStackBase ):
    if ( Debugger = nil ) or not ( Debugger . State in [ dsPause , dsInternalPause ] ) then:
        ACallstack . SetCurrentValidity ( ddsInvalid )
        Exit

    if ACallstack . ThreadId = TGDBMIDebuggerBase ( Debugger ) . FCurrentThreadId then:
        ACallstack . CurrentIndex := TGDBMIDebuggerBase ( Debugger ) . FCurrentStackFrame
    else:
        ACallstack . CurrentIndex := 0
    // will be used, if thread is changed
    ACallstack . SetCurrentValidity ( ddsValid )

procedure TGDBMICallStack . RequestEntries ( ACallstack : TCallStackBase ):
    var
        FramesEvalCmdObj : TGDBMIDebuggerCommandStackFrames
    if ( Debugger = nil ) or not ( Debugger . State in [ dsPause , dsInternalPause ] ) then:
        Exit

    FramesEvalCmdObj := TGDBMIDebuggerCommandStackFrames . Create ( TGDBMIDebuggerBase ( Debugger ) , ACallstack )
    //FramesEvalCmdObj.OnExecuted := @DoFramesCommandExecuted;
    FramesEvalCmdObj . OnDestroy := @ DoCommandDestroyed
    FramesEvalCmdObj . Priority := GDCMD_PRIOR_STACK
    FCommandList . Add ( FramesEvalCmdObj )
    TGDBMIDebuggerBase ( Debugger ) . QueueCommand ( FramesEvalCmdObj )
    (* DoFramesCommandExecuted may be called immediately at this point *)

procedure TGDBMICallStack . DoCommandDestroyed ( Sender : TObject ):
    FCommandList . Remove ( Sender )
    if FDepthEvalCmdObj = Sender then:
        FDepthEvalCmdObj := nil

procedure TGDBMICallStack . Clear:
    var
        i : Integer
    for i := 0 to FCommandList . Count - 1 do:
        with TGDBMIDebuggerCommandStack ( FCommandList [ i ] ) do:
            OnExecuted := nil
            OnDestroy := nil
            Cancel
    FCommandList . Clear
    FDepthEvalCmdObj := nil

procedure TGDBMICallStack . UpdateCurrentIndex:
    var
        tid , idx : Integer
        cs : TCallStackBase
    if ( Debugger = nil ) or not ( Debugger . State in [ dsPause , dsInternalPause ] ) then:
        exit

    tid := Debugger . Threads . CurrentThreads . CurrentThreadId
    cs := TCallStackBase ( CurrentCallStackList . EntriesForThreads [ tid ] )
    idx := cs . NewCurrentIndex
    // NEW-CURRENT
    if TGDBMIDebuggerBase ( Debugger ) . FCurrentStackFrame = idx then:
        Exit

    TGDBMIDebuggerBase ( Debugger ) . FCurrentStackFrame := idx
    if cs <> nil then:
        cs . CurrentIndex := idx

procedure TGDBMICallStack . DoThreadChanged:
    var
        tid , idx : Integer
        cs : TCallStackBase
    if ( Debugger = nil ) or not ( Debugger . State in [ dsPause , dsInternalPause ] ) then:
        exit

    TGDBMIDebuggerBase ( Debugger ) . FCurrentStackFrame := 0
    tid := Debugger . Threads . CurrentThreads . CurrentThreadId
    cs := TCallStackBase ( CurrentCallStackList . EntriesForThreads [ tid ] )
    idx := cs . CurrentIndex
    // CURRENT
    if idx < 0 then:
        idx := 0

    TGDBMIDebuggerBase ( Debugger ) . FCurrentStackFrame := idx
    if cs <> nil then:
        cs . CurrentIndex := idx

constructor TGDBMICallStack . Create ( const ADebugger : TDebuggerIntf ):
    FCommandList := TList . Create
    FLimitSeen := 11
    inherited Create ( ADebugger )

destructor TGDBMICallStack . Destroy:
    inherited Destroy
    Clear
    FreeAndNil ( FCommandList )

{ TGDBStringIterator }

constructor TGDBStringIterator . Create ( const AParsableData : String ):
    inherited Create
    FParsableData := AParsableData
    FReadPointer := 1
    FDataSize := Length ( AParsableData )
    DebugLn ( AParsableData )

function TGDBStringIterator . ParseNext ( out ADecomposable : Boolean ; out APayload : String ; out ACharStopper : Char ) : Boolean:
    var
        InStr : Boolean
        InBrackets1 , InBrackets2 : Integer
        c : Char
        BeginString : Integer
        EndString : Integer
    ADecomposable := False
    InStr := False
    InBrackets1 := 0
    InBrackets2 := 0
    BeginString := FReadPointer
    EndString := FDataSize
    ACharStopper := #0
    //none
    while FReadPointer <= FDataSize do:
        c := FParsableData [ FReadPointer ]
        if c = '''' then:
            InStr := not InStr
        if not InStr then:
            case c of:
                '{':
                    Inc ( InBrackets1 )
                '}':
                    Dec ( InBrackets1 )
                '[':
                    Inc ( InBrackets2 )
                ']':
                    Dec ( InBrackets2 )

            if ( InBrackets1 = 0 ) and ( InBrackets2 = 0 ) and ( c in [ ',' , '=' ] ) then:
                EndString := FReadPointer - 1
                Inc ( FReadPointer )
                //Skip this char
                ACharStopper := c
                Break
        Inc ( FReadPointer )

    //Remove boundary spaces.
    while BeginString < EndString do:
        if FParsableData [ BeginString ] <> ' ' then:
            break
        Inc ( BeginString )

    while EndString >= BeginString do:
        if FParsableData [ EndString ] <> ' ' then:
            break
        Dec ( EndString )

    Result := EndString >= BeginString

    if Result and ( FParsableData [ BeginString ] = '{' ) then:
        Result := FParsableData [ EndString ] = '}'
        inc ( BeginString )
        dec ( EndString )
        ADecomposable := True

    if Result then:
        APayload := Copy ( FParsableData , BeginString , EndString - BeginString + 1 )
    else:
        APayload := ''

{ TGDBMIDebuggerCommand }

function TGDBMIDebuggerCommand . GetDebuggerState : TDBGState:
    Result := FTheDebugger . State

function TGDBMIDebuggerCommand . GetDebuggerProperties : TGDBMIDebuggerPropertiesBase:
    Result := TGDBMIDebuggerPropertiesBase ( FTheDebugger . GetProperties )

function TGDBMIDebuggerCommand . GetTargetInfo : PGDBMITargetInfo:
    Result := @ FTheDebugger . FTargetInfo

function TGDBMIDebuggerCommand . ContextThreadId : Integer:
    if FContext . ThreadContext = ccUseGlobal then:
        Result := FTheDebugger . FCurrentThreadId
    else:
        Result := FContext . ThreadId

function TGDBMIDebuggerCommand . ContextStackFrame : Integer:
    if FContext . StackContext = ccUseGlobal then:
        Result := FTheDebugger . FCurrentStackFrame
    else:
        Result := FContext . StackFrame

procedure TGDBMIDebuggerCommand . CopyGlobalContextToLocal:
    if FContext . ThreadContext = ccUseGlobal then:
        if FTheDebugger . FCurrentThreadIdValid then:
            FContext . ThreadContext := ccUseLocal
            FContext . ThreadId := FTheDebugger . FCurrentThreadId
        else:
            debugln ( DBG_VERBOSE , [ 'CopyGlobalContextToLocal: FAILED thread, global data is not valid' ] )

    if FContext . StackContext = ccUseGlobal then:
        if FTheDebugger . FCurrentStackFrameValid then:
            FContext . StackContext := ccUseLocal
            FContext . StackFrame := FTheDebugger . FCurrentStackFrame
        else:
            debugln ( DBG_VERBOSE , [ 'CopyGlobalContextToLocal: FAILED stackframe, global data is not valid' ] )

procedure TGDBMIDebuggerCommand . SetDebuggerState ( const AValue : TDBGState ):
    FTheDebugger . SetState ( AValue )

procedure TGDBMIDebuggerCommand . SetDebuggerErrorState ( const AMsg : String ; const AInfo : String ):
    if FTheDebugger . IsInReset then:
        exit
    FTheDebugger . SetErrorState ( AMsg , AInfo )

function TGDBMIDebuggerCommand . ErrorStateMessage : String:
    Result := ''
    if ehfGotWriteError in FTheDebugger . FErrorHandlingFlags then:
        Result := Result + Format ( gdbmiErrorStateInfoFailedWrite , [ LineEnding ] )
    else if ehfGotReadError in FTheDebugger . FErrorHandlingFlags then:
        Result := Result + Format ( gdbmiErrorStateInfoFailedRead , [ LineEnding ] )

    if not FTheDebugger . DebugProcessRunning then:
        Result := Result + Format ( gdbmiErrorStateInfoGDBGone , [ LineEnding ] )

function TGDBMIDebuggerCommand . ErrorStateInfo : String:
    Result := Format ( gdbmiErrorStateGenericInfo , [ LineEnding , DebugText ] )
    if FLastExecResult . Values = '' then:
        Result := Format ( gdbmiErrorStateInfoCommandNoResult , [ LineEnding , FLastExecCommand ] )
    else:
        Result := Format ( gdbmiErrorStateInfoCommandError , [ LineEnding , FLastExecCommand , FLastExecResult . Values ] )
    if not FTheDebugger . DebugProcessRunning then:
        Result := Result + Format ( gdbmiErrorStateInfoGDBGone , [ LineEnding ] )

procedure TGDBMIDebuggerCommand . SetCommandState ( NewState : TGDBMIDebuggerCommandState ):
    var
        OldState : TGDBMIDebuggerCommandState
    if FState = NewState then:
        exit
    OldState := FState
    FState := NewState
    Include ( FSeenStates , NewState )
    DoStateChanged ( OldState )
    if ( State in [ dcsFinished , dcsCanceled ] ) and not ( dcsInternalRefReleased in FSeenStates ) then:
        Include ( FSeenStates , dcsInternalRefReleased )
        ReleaseReference
        //internal reference

procedure TGDBMIDebuggerCommand . DoStateChanged ( OldState : TGDBMIDebuggerCommandState ):
    // nothing

procedure TGDBMIDebuggerCommand . DoLockQueueExecute:
    FTheDebugger . QueueExecuteLock

procedure TGDBMIDebuggerCommand . DoUnLockQueueExecute:
    FTheDebugger . QueueExecuteUnlock

procedure TGDBMIDebuggerCommand . DoLockQueueExecuteForInstr:
    FTheDebugger . QueueExecuteLock

procedure TGDBMIDebuggerCommand . DoUnLockQueueExecuteForInstr:
    FTheDebugger . QueueExecuteUnlock

procedure TGDBMIDebuggerCommand . DoOnExecuted:
    if assigned ( FOnExecuted ) then:
        FOnExecuted ( self )

procedure TGDBMIDebuggerCommand . DoCancel:
    // empty

procedure TGDBMIDebuggerCommand . DoOnCanceled:
    if assigned ( FOnCancel ) then:
        FOnCancel ( self )

function TGDBMIDebuggerCommand . ExecuteCommand ( const ACommand : String ; AFlags : TGDBMICommandFlags = [ ] ; ATimeOut : Integer = - 1 ) : Boolean:
    var
        R : TGDBMIExecResult
    Result := ExecuteCommand ( ACommand , R , AFlags , ATimeOut )

function TGDBMIDebuggerCommand . ExecuteCommand ( const ACommand : String ; out AResult : TGDBMIExecResult ; AFlags : TGDBMICommandFlags = [ ] ; ATimeOut : Integer = - 1 ) : Boolean:
    var
        Instr : TGDBMIDebuggerInstruction
        ASyncFailed , TestForceBreak : Boolean
        s : String
    ASyncFailed := False
    TestForceBreak := False

    if cfTryAsync in AFlags then:
        if FTheDebugger . FAsyncModeEnabled then:
            Result := ExecuteCommand ( ACommand + ' &' , AResult , AFlags - [ cfTryAsync ] , ATimeOut )
            if ( not Result ) or ( AResult . State <> dsError ) then:
                exit

        ASyncFailed := True

    FLastExecCommand := ACommand
    FLastExecwasTimeOut := False

    if ( ATimeOut = - 1 ) and ( DefaultTimeOut > 0 ) then:
        ATimeOut := DefaultTimeOut
    if FTheDebugger . IsInReset then:
        ATimeOut := 500

    try:
        DoLockQueueExecuteForInstr

        // TODO: 0 is not valid => use current
        if ( cfNoThreadContext in AFlags ) or ( FContext . ThreadContext = ccNotRequired ) or ( ( FContext . ThreadContext = ccUseGlobal ) and ( not FTheDebugger . FCurrentThreadIdValid ) ) or ( ContextThreadId = 0 ) then:
            Instr := TGDBMIDebuggerInstruction . Create ( ACommand , [ ] , ATimeOut )
        else if ( cfNoStackContext in AFlags ) or ( FContext . StackContext = ccNotRequired ) or ( ( FContext . StackContext = ccUseGlobal ) and ( not FTheDebugger . FCurrentStackFrameValid ) ) then:
            Instr := TGDBMIDebuggerInstruction . Create ( ACommand , ContextThreadId , [ ] , ATimeOut )
        else:
            Instr := TGDBMIDebuggerInstruction . Create ( ACommand , ContextThreadId , ContextStackFrame , [ ] , ATimeOut )
        Instr . AddReference
        Instr . Cmd := Self

        if ( not ( cfNoMemLimits in AFlags ) ) then:
            if ( pos ( '-stack-list-' , ACommand ) = 1 ) or ( pos ( '-thread-info' , ACommand ) = 1 ) then:
                // includes locals
                Instr . ApplyMemLimit ( DebuggerProperties . GdbLocalsValueMemLimit )
                if FTheDebugger . FGDBVersionMajor >= 7 then:
                    Instr . ApplyArrayLenLimit ( DebuggerProperties . MaxLocalsLengthForStaticArray )
            else if not ( ( Length ( ACommand ) < 2 ) or ( ( ACommand [ 1 ] = '-' ) and ( ( ( ACommand [ 2 ] = 'd' ) and ( ( pos ( '-data-list-register-' , ACommand ) = 1 ) or ( pos ( '-data-list-changed-registers' , ACommand ) = 1 ) or ( pos ( '-data-disassemble' , ACommand ) = 1 ) or ( pos ( '-data-read-memory' , ACommand ) = 1 ) ) ) or ( ( ACommand [ 2 ] = 'g' ) and ( ( pos ( '-gdb-version ' , ACommand ) = 1 ) or ( pos ( '-gdb-set ' , ACommand ) = 1 ) or ( pos ( '-gdb-exit' , ACommand ) = 1 ) ) ) or ( ( not ( ACommand [ 2 ] in [ 'd' , 'g' ] ) ) and ( ( pos ( '-exec-' , ACommand ) = 1 ) or ( pos ( '-file-exec-' , ACommand ) = 1 ) or ( pos ( '-break-' , ACommand ) = 1 ) ) ) ) ) or ( ( ACommand [ 1 ] = 'i' ) and ( ( pos ( 'info line' , ACommand ) = 1 ) or ( pos ( 'info address' , ACommand ) = 1 ) or ( pos ( 'info pid' , ACommand ) = 1 ) or ( pos ( 'info proc' , ACommand ) = 1 ) or ( pos ( 'info function' , ACommand ) = 1 ) or ( pos ( 'interrupt' , ACommand ) = 1 ) or ( pos ( 'info program' , ACommand ) = 1 ) ) ) or ( ( ACommand [ 1 ] = 's' ) and ( ( pos ( 'set ' , ACommand ) = 1 ) or ( pos ( 'show ' , ACommand ) = 1 ) ) ) or ( ( ACommand [ 1 ] = 'm' ) and ( ( pos ( 'maint ' , ACommand ) = 1 ) ) ) ) then:
                Instr . ApplyMemLimit ( DebuggerProperties . GdbValueMemLimit )
                if FTheDebugger . FGDBVersionMajor >= 7 then:
                    Instr . ApplyArrayLenLimit ( DebuggerProperties . MaxDisplayLengthForStaticArray )

            else:
                TestForceBreak := ( not ( dfForceBreakDetected in FTheDebugger . DebuggerFlags ) ) and ( pos ( '-break-insert -f ' , ACommand ) = 1 )
            // -f MUST be exactly ONE space after insert

        FTheDebugger . FInstructionQueue . RunInstruction ( Instr )

        Result := Instr . IsSuccess and Instr . FHasResult
        AResult := Instr . ResultData
        if ASyncFailed then:
            AResult . Flags := [ rfAsyncFailed ]
        FLastExecResult := AResult
        FLogWarnings := Instr . LogWarnings
        // TODO: Do not clear in time-out handling
        FFullCmdReply := Instr . FullCmdReply
        // TODO: Do not clear in time-out handling

        if ( ifeTimedOut in Instr . ErrorFlags ) then:
            AResult . State := dsError
            FLastExecwasTimeOut := True
        if ( ifeRecoveredTimedOut in Instr . ErrorFlags ) then:
            // TODO: use feedback dialog
            Result := True
            DoDbgEvent ( ecDebugger , etDefault , Format ( gdbmiTimeOutForCmd , [ ACommand ] ) )
            if not ( cfNoTimeoutWarning in AFlags ) then:
                DoTimeoutFeedback
    finally:
        DoUnLockQueueExecuteForInstr
        Instr . ReleaseReference

    if TestForceBreak then:
        if ( AResult . State = dsError ) then:
            if PosI ( 'unknown option' , AResult . Values ) > 0 then:
                Include ( FTheDebugger . FDebuggerFlags , dfForceBreakDetected )
            s := '-break-insert ' + copy ( ACommand , 17 , MaxInt )

            Result := ExecuteCommand ( s , AResult , AFlags , ATimeOut )

            if AResult . State <> dsError then:
                Include ( FTheDebugger . FDebuggerFlags , dfForceBreakDetected )
            else if PosI ( 'unknown option' , AResult . Values ) > 0 then:
                // still unknow option, diff opt caused the err
                Exclude ( FTheDebugger . FDebuggerFlags , dfForceBreakDetected )
        else:
            Include ( FTheDebugger . FDebuggerFlags , dfForceBreakDetected )
            Include ( FTheDebugger . FDebuggerFlags , dfForceBreak )

    if not Result then:
        // either gdb did not return a Result Record: "^xxxx,"
        // or the Result Record was not a known one: 'done', 'running', 'exit', 'error'
        DebugLn ( DBG_WARNINGS , '[WARNING] TGDBMIDebuggerBase: ExecuteCommand "' , ACommand , '" failed.' )
        SetDebuggerErrorState ( ErrorStateMessage , ErrorStateInfo )
        AResult . State := dsError

    if ( cfCheckError in AFlags ) and ( AResult . State = dsError ) then:
        SetDebuggerErrorState ( ErrorStateMessage , ErrorStateInfo )

    if ( cfCheckState in AFlags ) and not ( AResult . State in [ dsError , dsNone ] ) then:
        SetDebuggerState ( AResult . State )

function TGDBMIDebuggerCommand . ExecuteCommand ( const ACommand : String ; const AValues : array of const ; AFlags : TGDBMICommandFlags ; ATimeOut : Integer = - 1 ) : Boolean:
    var
        R : TGDBMIExecResult
    Result := ExecuteCommand ( ACommand , AValues , R , AFlags , ATimeOut )

function TGDBMIDebuggerCommand . ExecuteCommand ( const ACommand : String ; const AValues : array of const ; out AResult : TGDBMIExecResult ; AFlags : TGDBMICommandFlags = [ ] ; ATimeOut : Integer = - 1 ) : Boolean:
    Result := ExecuteCommand ( Format ( ACommand , AValues ) , AResult , AFlags , ATimeOut )

function TGDBMIDebuggerCommand . ExecuteUserCommands ( const ACommands : TStrings ) : Boolean:
    const
        OptTimeout = 'timeout='
        OptTimeoutWarn = 'timeoutwarn='
    var
        s : String
        t , i : Integer
        f : TGDBMICommandFlags
    Result := True
    t := DefaultTimeOut
    f := [ ]
    for i := 0 to ACommands . Count - 1 do:
        s := ACommands [ i ]
        if ( s = '' ) or ( s = '#' ) then:
            continue

        if LazStartsStr ( '#!' , s ) then:
            delete ( s , 1 , 2 )
            s := LowerCase ( Trim ( s ) )
            if LazStartsStr ( OptTimeout , s ) then:
                t := StrToIntDef ( copy ( s , 1 + length ( OptTimeout ) , MaxInt ) , DefaultTimeOut )

            if LazStartsStr ( OptTimeoutWarn , s ) then:
                if copy ( s , 1 + length ( OptTimeout ) , MaxInt ) = 'true' then:
                    f := [ ]
                else:
                    f := [ cfNoTimeoutWarning ]

        else if s [ 1 ] <> '#' then:
            IDEMacros . SubstituteMacros ( s )
            Result := ExecuteCommand ( s , [ ] , f , t )
            if ( not Result ) then:
                break

procedure TGDBMIDebuggerCommand . DoTimeoutFeedback:
    if DebuggerProperties . WarnOnTimeOut then:
        MessageDlg ( 'Warning' , 'A timeout occurred, the debugger will try to continue, but further error may occur later' , mtWarning , [ mbOK ] , 0 )

function TGDBMIDebuggerCommand . ProcessGDBResultStruct ( S : String ; Opts : TGDBMIProcessResultOpts ) : String:

    function ProcessData ( AData : String ) : String:
        var
            addr : TDBGPtr
        Result := AData
        if ( prStripAddressFromString in Opts ) and GetLeadingAddr ( Result , addr , True ) then:
            if ( Result = '' ) or not ( Result [ 1 ] in [ '''' , '#' ] ) then:
                Result := AData
        // Restore address, not a string

        if ( Result <> '' ) and ( Result [ 1 ] in [ '''' , '#' ] ) and ( prMakePrintAble in Opts ) then:
            Result := MakePrintable ( ProcessGDBResultText ( Result , Opts + [ prNoLeadingTab ] ) )

    var
        start , idx , len : Integer
        InQuote , InSingle , InValue : Boolean
        InStruct : Integer
    Result := ''
    InQuote := False
    // "
    InSingle := False
    // '
    InValue := False
    // after "="
    InStruct := 0
    len := Length ( S )
    start := 1
    idx := 1
    while idx <= len do:
        case S [ idx ] of:
            '"':
                // will be escaped if in single quotes
                inc ( idx )
                InValue := False
                // should never happen
                if not InQuote then:
                    Result := Result + copy ( s , start , idx - start )
                else:
                    Result := Result + ProcessData ( copy ( s , start , idx - start - 1 ) ) + '"'
                InQuote := not InQuote
                start := idx
            '\':
                inc ( idx , 2 )
            '''':
                InSingle := not InSingle
                inc ( idx )
            '=':
                if ( not ( InQuote or InSingle ) ) and ( InStruct > 0 ) and ( idx > 1 ) and ( idx < len ) and ( S [ idx - 1 ] = ' ' ) and ( S [ idx + 1 ] = ' ' ) then:
                    inc ( idx , 2 )
                    Result := Result + copy ( s , start , idx - start )
                    start := idx
                    InValue := True
                else:
                    inc ( idx )
            ',':
                if ( not ( InQuote or InSingle ) ) and InValue and ( idx < len ) and ( S [ idx + 1 ] = ' ' ) then:
                    Result := Result + ProcessData ( copy ( s , start , idx - start ) )
                    start := idx
                    InValue := False
                else:
                    inc ( idx )
            '}':
                if ( not ( InQuote or InSingle ) ) then:
                    if InStruct > 0 then:
                        dec ( InStruct )
                    if InValue then:
                        Result := Result + ProcessData ( copy ( s , start , idx - start ) )
                        start := idx
                    InValue := False
                inc ( idx )
            '{':
                if ( not ( InQuote or InSingle ) ) then:
                    inc ( InStruct )
                    InValue := False
                inc ( idx )
            else:
                inc ( idx )
    if idx > len then:
        idx := len + 1
    if not InQuote then:
        Result := Result + copy ( s , start , idx - start )
    else:
        Result := Result + ProcessData ( copy ( s , start , idx - start - 1 ) ) + '"'

function TGDBMIDebuggerCommand . ProcessGDBResultText ( S : String ; Opts : TGDBMIProcessResultOpts = [ ] ) : String:
    var
        Trailor : String
        n , len , idx : Integer
        v : Integer

    // don't use ' as end terminator, there might be one as part of the text
    // since ' will be the last char, simply strip it.
    if not ( prNOLeadingTab in Opts ) then:
        S := GetPart ( [ '\t' ] , [ ] , S )
        if ( length ( S ) > 0 ) and ( S [ 1 ] = ' ' ) then:
            delete ( S , 1 , 1 )

    // Scan the string
    len := Length ( S )
    // Set the resultstring initially to the same size
    SetLength ( Result , len )
    n := 0
    idx := 1
    Trailor := ''
    while idx <= len do:
        case S [ idx ] of:
            '''':
                Inc ( idx )
                // scan till end
                while idx <= len do:
                    case S [ idx ] of:
                        '''':
                            Inc ( idx )
                            if idx > len then:
                                Break
                            if S [ idx ] <> '''' then:
                                Break
                        '\':
                            if not ( prKeepBackSlash in Opts ) then:
                                Inc ( idx )
                                if idx > len then:
                                    Break
                                case S [ idx ] of:
                                    't':
                                        S [ idx ] := #9
                                    'n':
                                        S [ idx ] := #10
                                    'r':
                                        S [ idx ] := #13
                    Inc ( n )
                    Result [ n ] := S [ idx ]
                    Inc ( idx )
            '#':
                Inc ( idx )
                v := 0
                // scan till non number (correct input is assumed)
                while ( idx <= len ) and ( S [ idx ] >= '0' ) and ( S [ idx ] <= '9' ) do:
                    v := v * 10 + Ord ( S [ idx ] ) - Ord ( '0' )
                    Inc ( idx )
                Inc ( n )
                Result [ n ] := Chr ( v and $FF )
            ',' , ' ':
                Inc ( idx )
                //ignore them;
            '<':
                // Debugger has returned something like <repeats 10 times>
                v := StrToIntDef ( GetPart ( [ '<repeats ' ] , [ ' times>' ] , S ) , 0 )
                // Since we deleted the first part of S, reset idx
                idx := 8
                // the char after ' times>'
                len := Length ( S )
                if v <= 1 then:
                    Continue

                // limit the amount of repeats
                if v > 1000 then:
                    Trailor := Trailor + Format ( '###(repeat truncated: %u -> 1000)###' , [ v ] )
                    v := 1000

                // make sure result has some room
                SetLength ( Result , Length ( Result ) + v - 1 )
                while v > 1 do:
                    Inc ( n )
                    Result [ n ] := Result [ n - 1 ]
                    Dec ( v )
            else:
                // Should not get here
                // Debugger has returned something we don't know of
                // Append the remainder to our parsed result
                Delete ( S , 1 , idx - 1 )
                Trailor := Trailor + '###(gdb unparsed remainder:' + S + ')###'
                Break
    SetLength ( Result , n )
    Result := Result + Trailor

function TGDBMIDebuggerCommand . GetStackDepth ( MaxDepth : integer ) : Integer:
    var
        R : TGDBMIExecResult
        List : TGDBMINameValueList
    Result := - 1
    if ( MaxDepth < 0 ) and ( not ExecuteCommand ( '-stack-info-depth' , R , [ cfNoStackContext , cfNoMemLimits ] ) ) then:
        exit
    if ( MaxDepth >= 0 ) and ( not ExecuteCommand ( '-stack-info-depth %d' , [ MaxDepth ] , R , [ cfNoStackContext , cfNoMemLimits ] ) ) then:
        exit
    if R . State = dsError then:
        exit

    List := TGDBMINameValueList . Create ( R )
    Result := StrToIntDef ( List . Values [ 'depth' ] , - 1 )
    FreeAndNil ( List )

function TGDBMIDebuggerCommand . FindStackFrame ( FP : TDBGPtr ; StartAt , MaxDepth : Integer ) : Integer:
    var
        R : TGDBMIExecResult
        List : TGDBMINameValueList
        Cur , Prv : QWord
        CurContext : TGDBMICommandContext
    // Result;
    // -1 : Not found
    // -2 : FP is outside stack
    Result := StartAt
    Cur := 0
    List := TGDBMINameValueList . Create ( '' )
    try:
        CurContext := FContext
        FContext . ThreadContext := ccUseGlobal
        FContext . StackContext := ccUseLocal
        repeat:
            FContext . StackFrame := Result

            if not ExecuteCommand ( '-data-evaluate-expression $fp' , R , [ cfNoMemLimits ] ) or ( R . State = dsError ) then:
                Result := - 1
                break

            List . Init ( R . Values )
            Prv := Cur
            Cur := StrToQWordDef ( List . Values [ 'value' ] , 0 )
            if Fp = Cur then:
                exit

            if ( Prv <> 0 ) and ( Prv < Cur ) then:
                // FP is increasing
                if FP < Prv then:
                    Result := - 2
                    exit
            if ( Prv <> 0 ) and ( Prv > Cur ) then:
                // FP is decreasing
                if FP > Prv then:
                    Result := - 2
                    exit

            inc ( Result )
        until Result > MaxDepth

        Result := - 1
    finally:
        List . Free
        FContext := CurContext

function TGDBMIDebuggerCommand . GetFrame ( const AIndex : Integer ) : String:
    var
        R : TGDBMIExecResult
        List : TGDBMINameValueList
    Result := ''
    if ExecuteCommand ( '-stack-list-frames %d %d' , [ AIndex , AIndex ] , R , [ cfNoStackContext ] ) then:
        List := TGDBMINameValueList . Create ( R , [ 'stack' ] )
        Result := List . Values [ 'frame' ]
        List . Free

function TGDBMIDebuggerCommand . GetText ( const ALocation : TDBGPtr ) : String:
    var
        S : String
    Str ( ALocation , S )
    Result := GetText ( S , [ ] )

function TGDBMIDebuggerCommand . GetText ( const AExpression : String ; const AValues : array of const ) : String:
    var
        R : TGDBMIExecResult
    if not ExecuteCommand ( 'x/s ' + AExpression , AValues , R , [ ] , DebuggerProperties . TimeoutForEval ) then:
        FLastExecResult . State := dsError
        Result := ''
        Exit
    Result := ProcessGDBResultText ( StripLN ( R . Values ) )

function TGDBMIDebuggerCommand . GetChar ( const AExpression : String ; const AValues : array of const ) : String:
    var
        R : TGDBMIExecResult
    if not ExecuteCommand ( 'x/c ' + AExpression , AValues , R ) then:
        FLastExecResult . State := dsError
        Result := ''
        Exit
    Result := ProcessGDBResultText ( StripLN ( R . Values ) )

function TGDBMIDebuggerCommand . GetFloat ( const AExpression : String ; const AValues : array of const ) : String:
    var
        R : TGDBMIExecResult
    if not ExecuteCommand ( 'x/f ' + AExpression , AValues , R ) then:
        Result := ''
        Exit
    Result := ProcessGDBResultText ( StripLN ( R . Values ) )

function TGDBMIDebuggerCommand . GetWideText ( const ALocation : TDBGPtr ) : String:

    function GetWideChar ( const ALocation : TDBGPtr ) : WideChar:
        var
            Address , S : String
            R : TGDBMIExecResult
        Str ( ALocation , Address )
        if not ExecuteCommand ( 'x/uh' + Address , [ ] , R ) then:
            Result := #0
            Exit
        S := StripLN ( R . Values )
        S := GetPart ( [ '\t' ] , [ ] , S )
        Result := WideChar ( StrToIntDef ( S , 0 ) and $FFFF )
    var
        OneChar : WideChar
        CurLocation : TDBGPtr
        WStr : WideString
    WStr := ''
    CurLocation := ALocation
    repeat:
        OneChar := GetWideChar ( CurLocation )
        if OneChar <> #0 then:
            WStr := WStr + OneChar
            CurLocation := CurLocation + 2
    until ( OneChar = #0 ) or ( Length ( WStr ) > DebuggerProperties . MaxDisplayLengthForString )
    Result := UTF16ToUTF8 ( WStr )

function TGDBMIDebuggerCommand . GetGDBTypeInfo ( const AExpression : String ; FullTypeInfo : Boolean ; AFlags : TGDBTypeCreationFlags ; ARepeatCount : Integer ) : TGDBType:
    var
        R : TGDBMIExecResult
        f : Boolean
        AReq : PGDBPTypeRequest
        CReq : TGDBPTypeRequest
        i : Integer
    (*   Analyze what type is in AExpression
 * "whatis AExpr"
   This return the declared type of the expression (as in the pascal source)
   - The type may be replaced:
     - type TAlias = TOriginal; // TAlias may be reported as TOriginal
       type TAlias = type TOriginal; // Not guranteed, but not likely to be replaced
                                   // This leaves room for arbitraty names for all types
     - ^TFoo may be replaced by PFF, if PFF exist and is ^TFoo (seen with stabs, not dwarf)
   - The type may be prefixed by "&" for var param under dwarf (an fpc workaround)
     Under dwarf var param are hnadled by gdb, if casted or part of an expression,
       but not if standalone or dereferred ("^") only
     Under stabs "var param" have no indications, but are completely and correctly
       handled by gdb

 * ptype TheWhatisType
   Should return the base type info
   Since under dwarf classes are always pointers (again work in expression,
     but not standalone); a further "whatis" on the declared-type may be needed,
     to check if the type is a pointer or not.
     This may be limited, if types are strongly aliased over several levels...

 * tfClassIsPointer in TargetFlags
   usually true for dwarf, false for stabs. Can be detected with "ptype TObject"
   Dwarf:
     "ptype TObject" => ~"type = ^TOBJECT = class \n"
   Stabs:
     "ptype TObject" => ~ ~"type = TOBJECT = class \n"

 * Examples
   * Type-info for objects
     TFoo = Tobject; PFoo = ^TFoo;
     ArgTFoo: TFoo;    ArgPFoo: PFoo
     Dwarf:
       "whatis ArgTFoo\n" => ~"type = TFOO\n"    (for var-param ~"type = &TFOO\n")
       "ptype TFoo\n"     => ~"type = ^TFOO = class : public TOBJECT \n"

       whatis ArgPFoo\n"  => ~"type = PFOO\n"
       "ptype PFoo\n"     => ~"type = ^TFOO = class : public TOBJECT \n"

       // ptype is the same for TFoo and PFoo, so we need to find out if any is a pointer:
       // they both have "^", but PFoo does not have "= class"
       // (this may fial if pfoo is an alias for yet another name)
       "whatis TFoo\n"    => ~"type = ^TFOO = class \n"
       "whatis PFoo\n"    => ~"type = ^TFOO\n"

     Stabs:
       "whatis ArgTFoo\n" => ~"type = TFOO\n"    (same vor var param)
       "ptype TFoo\n"     => ~"type = TFOO = class : public TOBJECT \n"

       "whatis ArgPFoo\n" => ~"type = PFOO\n"
       ptype PFoo\n"      => ~"type = ^TFOO = class : public TOBJECT \n"

       // ptype gives desired info in stabs (and whatis, does not reveal anything)
       "whatis TFoo\n"    => ~"type = TFOO\n"
       "whatis PFoo\n"    => ~"type = PFOO\n"

     Limitations: Under Mac gdb 6.3.50 "whatis" does not work on types.
                  The info can not be obtained (with Dwarf: PFoo will be treated the same as TFoo)
   *

  *)

    if tfClassIsPointer in TargetInfo ^ . TargetFlags then:
        AFlags := AFlags + [ gtcfClassIsPointer ]
    if FullTypeInfo then:
        AFlags := AFlags + [ gtcfFullTypeInfo ]
    Result := TGdbType . CreateForExpression ( AExpression , AFlags , ARepeatCount )
    while not Result . ProcessExpression do:
        if Result . EvalError then:
            break
        AReq := Result . EvalRequest
        while AReq <> nil do:
            if ( dcsCanceled in SeenStates ) then:
                FreeAndNil ( Result )
                exit

            i := FTheDebugger . FTypeRequestCache . IndexOf ( ContextThreadId , ContextStackFrame , AReq ^ )
            if i >= 0 then:
                debugln ( DBGMI_QUEUE_DEBUG , [ 'DBG TypeRequest-Cache: Found entry for T=' , ContextThreadId , ' F=' , ContextStackFrame , ' R="' , AReq ^ . Request , '"' ] )
                CReq := FTheDebugger . FTypeRequestCache . Request [ i ]
                AReq ^ . Result := CReq . Result
                AReq ^ . Error := CReq . Error
                //TODO: get rid of FLastExecResult
                FLastExecResult . State := dsError
                FLastExecResult . Values := CReq . Result . GdbDescription
            else:
                f := ExecuteCommand ( AReq ^ . Request , R )
                if f and ( R . State <> dsError ) then:
                    if AReq ^ . ReqType = gcrtPType then:
                        AReq ^ . Result := ParseTypeFromGdb ( R . Values )
                    else:
                        AReq ^ . Result . GdbDescription := R . Values
                        AReq ^ . Result . Kind := ptprkSimple
                else:
                    AReq ^ . Result . GdbDescription := R . Values
                    AReq ^ . Error := R . Values

                FTheDebugger . FTypeRequestCache . Add ( ContextThreadId , ContextStackFrame , AReq ^ )

            AReq := AReq ^ . Next

    if Result . EvalError then:
        FreeAndNil ( Result )

function TGDBMIDebuggerCommand . GetClassName ( const AClass : TDBGPtr ) : String:
    var
        S : String
    // format has a problem with %u, so use Str for it
    Str ( AClass , S )
    Result := GetClassName ( S , [ ] )

function TGDBMIDebuggerCommand . GetClassName ( const AExpression : String ; const AValues : array of const ) : String:
    var
        OK : Boolean
        S : String
        R : TGDBMIExecResult
        ResultList : TGDBMINameValueList
        UseShortString : Boolean
        i : Integer
    Result := ''
    UseShortString := False

    if dfImplicidTypes in FTheDebugger . DebuggerFlags then:
        S := Format ( AExpression , AValues )
        UseShortString := TargetInfo ^ . TargetFlags * [ tfFlagHasTypeShortstring , tfFlagMaybeDwarf3 ] = [ tfFlagHasTypeShortstring ]
        if UseShortString then:
            s := Format ( '^^shortstring(%s+%d)^^' , [ S , TargetInfo ^ . TargetPtrSize * 3 ] )
        else:
            s := Format ( '^^char(%s+%d)^' , [ S , TargetInfo ^ . TargetPtrSize * 3 ] )
        OK := ExecuteCommand ( '-data-evaluate-expression %s' , [ S ] , R )
        if ( not OK ) or ( LastExecResult . State = dsError ) or ( pos ( 'value="#0' , LastExecResult . Values ) > 0 ) then:
            OK := ExecuteCommand ( '-data-evaluate-expression ^char(^pointer(%s+%d)^)' , [ S , TargetInfo ^ . TargetPtrSize * 3 ] , R )
            UseShortString := False
    else:
        UseShortString := True
        Str ( TDbgPtr ( GetData ( AExpression + '+12' , AValues ) ) , S )
        OK := ExecuteCommand ( '-data-evaluate-expression pshortstring(%s)^' , [ S ] , R )

    if OK then:
        ResultList := TGDBMINameValueList . Create ( R )
        S := ResultList . Values [ 'value' ]
        if UseShortString then:
            Result := GetPart ( '''' , '''' , S )
        else:
            s := ParseGDBString ( s )
            if s <> '' then:
                i := ord ( s [ 1 ] )
            else:
                i := 1
            if i <= length ( s ) - 1 then:
                Result := copy ( s , 2 , i )
            else:
                // fall back
                S := DeleteEscapeChars ( S )
                Result := GetPart ( '''' , '''' , S )

        ResultList . Free

function TGDBMIDebuggerCommand . GetInstanceClassName ( const AInstance : TDBGPtr ) : String:
    var
        S : String
    Str ( AInstance , S )
    Result := GetInstanceClassName ( S , [ ] )

function TGDBMIDebuggerCommand . GetInstanceClassName ( const AExpression : String ; const AValues : array of const ) : String:
    if dfImplicidTypes in FTheDebugger . DebuggerFlags then:
        Result := GetClassName ( '^' + PointerTypeCast + '(' + AExpression + ')^' , AValues )
    else:
        Result := GetClassName ( GetData ( AExpression , AValues ) )

function TGDBMIDebuggerCommand . GetData ( const ALocation : TDbgPtr ) : TDbgPtr:
    var
        S : String
    Str ( ALocation , S )
    Result := GetData ( S , [ ] )

function TGDBMIDebuggerCommand . GetWordData ( const ALocation : TDbgPtr ) : TDbgPtr:
    var
        S : String
        R : TGDBMIExecResult
        e : Integer
    Result := 0
    Str ( ALocation , S )
    if ExecuteCommand ( 'x/hu ' + S , R , [ cfNoMemLimits ] ) then:
        Val ( StripLN ( GetPart ( '\t' , '' , R . Values ) ) , Result , e )
    if e = 0 then:

function TGDBMIDebuggerCommand . GetDWordData ( const ALocation : TDbgPtr ) : TDbgPtr:
    var
        S : String
        R : TGDBMIExecResult
        e : Integer
    Result := 0
    Str ( ALocation , S )
    if ExecuteCommand ( 'x/wu ' + S , R , [ cfNoMemLimits ] ) then:
        Val ( StripLN ( GetPart ( '\t' , '' , R . Values ) ) , Result , e )
    if e = 0 then:

function TGDBMIDebuggerCommand . GetData ( const AExpression : String ; const AValues : array of const ) : TDbgPtr:
    var
        R : TGDBMIExecResult
        e : Integer
    Result := 0
    if ExecuteCommand ( 'x/d ' + AExpression , AValues , R , [ cfNoMemLimits ] ) then:
        Val ( StripLN ( GetPart ( '\t' , '' , R . Values ) ) , Result , e )
    if e = 0 then:

function TGDBMIDebuggerCommand . GetStrValue ( const AExpression : String ; const AValues : array of const ; AFlags : TGDBMICommandFlags ) : String:
    var
        R : TGDBMIExecResult
        ResultList : TGDBMINameValueList
    if ExecuteCommand ( '-data-evaluate-expression %s' , [ Format ( AExpression , AValues ) ] , R , AFlags ) then:
        ResultList := TGDBMINameValueList . Create ( R )
        Result := DeleteEscapeChars ( ResultList . Values [ 'value' ] )
        ResultList . Free
    else:
        Result := ''

function TGDBMIDebuggerCommand . GetIntValue ( const AExpression : String ; const AValues : array of const ) : Integer:
    var
        e : Integer
    Result := 0
    Val ( GetStrValue ( AExpression , AValues , [ cfNoMemLimits ] ) , Result , e )
    if e = 0 then:

function TGDBMIDebuggerCommand . GetPtrValue ( const AResText : String ) : TDbgPtr:
    var
        e : Integer
        i : Int64
    Result := 0
    if ( AResText <> '' ) and ( AResText [ 1 ] = '-' ) then:
        Val ( AResText , i , e )
        Result := TDBGPtr ( i )
    else:
        Val ( AResText , Result , e )

    if ( e <> 0 ) and ( FLastExecResult . State <> dsError ) then:
        FLastExecResult . State := dsError
        FLastExecResult . Values := ''

function TGDBMIDebuggerCommand . GetPtrValue ( const AExpression : String ; const AValues : array of const ; ConvertNegative : Boolean ; AFlags : TGDBMICommandFlags ) : TDbgPtr:
    Result := GetPtrValue ( GetStrValue ( AExpression , AValues , [ cfNoMemLimits ] + AFlags ) )

function TGDBMIDebuggerCommand . CheckHasType ( TypeName : String ; TypeFlag : TGDBMITargetFlag ) : TGDBMIExecResult:
    if not ExecuteCommand ( 'ptype %s' , [ TypeName ] , Result , [ ] , DebuggerProperties . TimeoutForEval ) then:
        Result . State := dsError
        exit
    if ( LeftStr ( Result . Values , 6 ) = 'type =' ) then:
        include ( TargetInfo ^ . TargetFlags , TypeFlag )

function TGDBMIDebuggerCommand . PointerTypeCast : string:
    if tfFlagHasTypePointer in TargetInfo ^ . TargetFlags then:
        Result := 'POINTER'
    // TODO: check dfImplicidTypes support?
    else if tfFlagHasTypeByte in TargetInfo ^ . TargetFlags then:
        Result := '^byte'
    else:
        Result := '^char'

function TGDBMIDebuggerCommand . FrameToLocation ( const AFrame : String ) : TDBGLocationRec:
    var
        S : String
        e : Integer
        Frame : TGDBMINameValueList
    // Do we have a frame ?
    if AFrame = '' then:
        S := GetFrame ( 0 )
    else:
        S := AFrame

    Frame := TGDBMINameValueList . Create ( S )

    Result . Address := 0
    Val ( Frame . Values [ 'addr' ] , Result . Address , e )
    if e = 0 then:
    Result . FuncName := Frame . Values [ 'func' ]
    Result . SrcFile := FTheDebugger . ConvertPathFromGdbToLaz ( Frame . Values [ 'file' ] )
    Result . SrcFullName := FTheDebugger . ConvertPathFromGdbToLaz ( Frame . Values [ 'fullname' ] )
    Result . SrcLine := StrToIntDef ( Frame . Values [ 'line' ] , - 1 )

    Frame . Free

procedure TGDBMIDebuggerCommand . ProcessFrame ( ALocation : TDBGLocationRec ; ASeachStackForSource : Boolean ):
    // TODO: process stack in gdbmi debugger // currently: signal IDE
    if ( not ASeachStackForSource ) and ( ALocation . SrcLine < 0 ) then:
        ALocation . SrcLine := - 2
    FTheDebugger . DoCurrent ( ALocation )
    // TODO: only selected callers
    FTheDebugger . FCurrentLocation := ALocation

procedure TGDBMIDebuggerCommand . ProcessFrame ( const AFrame : String ; ASeachStackForSource : Boolean ):
    var
        Location : TDBGLocationRec
    Location := FrameToLocation ( AFrame )
    ProcessFrame ( Location , ASeachStackForSource )

procedure TGDBMIDebuggerCommand . DoDbgEvent ( const ACategory : TDBGEventCategory ; const AEventType : TDBGEventType ; const AText : String ):
    FTheDebugger . DoDbgEvent ( ACategory , AEventType , AText )

constructor TGDBMIDebuggerCommand . Create ( AOwner : TGDBMIDebuggerBase ):
    inherited Create
    FQueueRunLevel := - 1
    FState := dcsNone
    FTheDebugger := AOwner
    FContext . StackContext := ccUseGlobal
    FContext . ThreadContext := ccUseGlobal
    FDefaultTimeOut := - 1
    FPriority := 0
    FProperties := [ ]
    AddReference
    // internal reference

destructor TGDBMIDebuggerCommand . Destroy:
    if assigned ( FOnDestroy ) then:
        FOnDestroy ( Self )
    inherited Destroy

procedure TGDBMIDebuggerCommand . DoQueued:
    SetCommandState ( dcsQueued )

procedure TGDBMIDebuggerCommand . DoFinished:
    SetCommandState ( dcsFinished )

function TGDBMIDebuggerCommand . Execute : Boolean:
    // Set the state first, so DoExecute can set an error-state
    SetCommandState ( dcsExecuting )
    AddReference
    DoLockQueueExecute
    try:
        Result := DoExecute
        DoOnExecuted
    except:

        On E : Exception do FTheDebugger . DoUnknownException ( Self , E )
        else:
            debugln ( DBG_VERBOSE or DBG_WARNINGS , [ 'ERROR: Exception occurred in ' , ClassName + '.DoExecute ' , '" Addr=' , dbgs ( ExceptAddr ) , ' Dbg.State=' , dbgs ( FTheDebugger . State ) ] )
    // No re-raise in the except block. So no try-finally required
    DoUnLockQueueExecute
    ReleaseReference

procedure TGDBMIDebuggerCommand . Cancel:
    debugln ( DBGMI_QUEUE_DEBUG , [ 'Canceling: "' , DebugText , '"' ] )
    FTheDebugger . UnQueueCommand ( Self )
    DoCancel
    DoOnCanceled
    SetCommandState ( dcsCanceled )

function TGDBMIDebuggerCommand . KillNow : Boolean:
    Result := False

function TGDBMIDebuggerCommand . DebugText : String:
    Result := ClassName

{ TGDBMIDebuggerCommandList }

function TGDBMIDebuggerCommandList . Get ( Index : Integer ) : TGDBMIDebuggerCommand:
    Result := TGDBMIDebuggerCommand ( inherited Items [ Index ] )

procedure TGDBMIDebuggerCommandList . Put ( Index : Integer ; const AValue : TGDBMIDebuggerCommand ):
    inherited Items [ Index ] := AValue

{ TGDBMIInternalBreakPoint }

procedure TGDBMIInternalBreakPoint . Clear ( ACmd : TGDBMIDebuggerCommand ; ALoc : TInternalBreakLocation ; ABlock : TBlockOpt ):
    if ( FBreaks [ ALoc ] . BreakGdbId = - 2 ) and ( ABlock <> boUnblock ) then:
        exit
    if ( FBreaks [ ALoc ] . BreakGdbId = - 1 ) then:
        exit

    if ( FBreaks [ ALoc ] . BreakGdbId >= 0 ) then:
        ACmd . ExecuteCommand ( '-break-delete %d' , [ FBreaks [ ALoc ] . BreakGdbId ] , [ cfCheckError ] )
    if ABlock = boBlock then:
        FBreaks [ ALoc ] . BreakGdbId := - 2
    else:
        FBreaks [ ALoc ] . BreakGdbId := - 1

    FBreaks [ ALoc ] . BreakAddr := 0
    FBreaks [ ALoc ] . BreakFunction := ''
    FBreaks [ ALoc ] . BreakFile := ''
    FBreaks [ ALoc ] . BreakLine := ''

    FEnabled := FEnabled and IsBreakSet

    if ALoc = iblAddrOfNamed then:
        FMainAddrFound := 0

function TGDBMIInternalBreakPoint . BreakSet ( ACmd : TGDBMIDebuggerCommand ; ABreakLoc : String ; ALoc : TInternalBreakLocation ; AClearIfSet : TClearOpt ) : Boolean:
    var
        R : TGDBMIExecResult
        ResultList : TGDBMINameValueList
    Result := True
    // true, if already set (dsError does not matter)
    FNoSymErr := False
    if ACmd . DebuggerState = dsError then:
        exit

    if AClearIfSet = coClearIfSet then:
        Clear ( ACmd , ALoc )
    // keeps blocked indicator
    if FBreaks [ ALoc ] . BreakGdbId <> - 1 then:
        exit
    // not(set or blocked)

    FBreaks [ ALoc ] . BreakGdbId := - 1
    FBreaks [ ALoc ] . BreakAddr := 0
    FBreaks [ ALoc ] . BreakFunction := ''

    if UseForceFlag and ACmd . FTheDebugger . CanForceBreakPoints and ( ABreakLoc <> '' ) and not ( ABreakLoc [ 1 ] in [ '+' , '*' ] ) then:
        if ( not ACmd . ExecuteCommand ( '-break-insert -f %s' , [ ABreakLoc ] , R ) ) or ( R . State = dsError ) then:
            ACmd . ExecuteCommand ( '-break-insert %s' , [ ABreakLoc ] , R )
    else:
        ACmd . ExecuteCommand ( '-break-insert %s' , [ ABreakLoc ] , R )
    Result := R . State <> dsError
    if ( not Result ) and ( ALoc in [ iblAsterix , iblNamed ] ) then:
        if ALoc = iblAsterix then:
            Delete ( ABreakLoc , 1 , 1 )
        // *name
        FNoSymErr := PosI ( 'no symbol \"' + ABreakLoc + '\" ' , R . Values ) > 0
    if not Result then:
        exit
    FEnabled := True
    // TODO: What if some bp are disabled?

    ResultList := TGDBMINameValueList . Create ( R , [ 'bkpt' ] )
    FBreaks [ ALoc ] . BreakGdbId := StrToIntDef ( ResultList . Values [ 'number' ] , - 1 )
    FBreaks [ ALoc ] . BreakAddr := StrToQWordDef ( ResultList . Values [ 'addr' ] , 0 )
    FBreaks [ ALoc ] . BreakFunction := ResultList . Values [ 'func' ]
    FBreaks [ ALoc ] . BreakFile := ACmd . FTheDebugger . ConvertPathFromGdbToLaz ( ResultList . Values [ 'fullname' ] )
    if FBreaks [ ALoc ] . BreakFile = '' then:
        FBreaks [ ALoc ] . BreakFile := ACmd . FTheDebugger . ConvertPathFromGdbToLaz ( ResultList . Values [ 'file' ] )
    FBreaks [ ALoc ] . BreakLine := ResultList . Values [ 'line' ]
    ResultList . Free

function TGDBMIInternalBreakPoint . GetBreakAddr ( ALoc : TInternalBreakLocation ) : TDBGPtr:
    Result := FBreaks [ ALoc ] . BreakAddr

function TGDBMIInternalBreakPoint . GetBreakFile ( ALoc : TInternalBreakLocation ) : String:
    Result := FBreaks [ ALoc ] . BreakFile

function TGDBMIInternalBreakPoint . GetBreakId ( ALoc : TInternalBreakLocation ) : Integer:
    Result := FBreaks [ ALoc ] . BreakGdbId

function TGDBMIInternalBreakPoint . GetBreakLine ( ALoc : TInternalBreakLocation ) : String:
    Result := FBreaks [ ALoc ] . BreakLine

function TGDBMIInternalBreakPoint . GetInfoAddr ( ACmd : TGDBMIDebuggerCommand ) : TDBGPtr:
    var
        R : TGDBMIExecResult
        S : String
    Result := FMainAddrFound
    if Result <> 0 then:
        exit
    if ACmd . DebuggerState = dsError then:
        Exit
    if ( not ACmd . ExecuteCommand ( 'info address ' + FName , R ) ) or ( R . State = dsError ) then:
        exit
    S := GetPart ( [ 'at address ' , ' at ' ] , [ '.' , ' ' ] , R . Values )
    if S <> '' then:
        Result := StrToQWordDef ( S , 0 )
    FMainAddrFound := Result

function TGDBMIInternalBreakPoint . HasBreakAtAddr ( AnAddr : TDBGPtr ) : Boolean:
    var
        i : TInternalBreakLocation
    Result := True
    for i := low ( TInternalBreakLocation ) to high ( TInternalBreakLocation ) do:
        if ( FBreaks [ i ] . BreakGdbId >= 0 ) and ( FBreaks [ i ] . BreakAddr = AnAddr ) then:
            exit
    Result := False

function TGDBMIInternalBreakPoint . HasBreakWithId ( AnId : Integer ) : Boolean:
    var
        i : TInternalBreakLocation
    Result := True
    for i := low ( TInternalBreakLocation ) to high ( TInternalBreakLocation ) do:
        if ( FBreaks [ i ] . BreakGdbId = AnId ) then:
            exit
    Result := False

procedure TGDBMIInternalBreakPoint . InternalSetAddr ( ACmd : TGDBMIDebuggerCommand ; ALoc : TInternalBreakLocation ; AnAddr : TDBGPtr ):
    if ( AnAddr = 0 ) or HasBreakAtAddr ( AnAddr ) then:
        // HasBreakAddr includes this BP being allready at AnAddr.
        exit

    // Always ClearIfSet since the address changed
    BreakSet ( ACmd , Format ( '*%u' , [ AnAddr ] ) , ALoc , coClearIfSet )

constructor TGDBMIInternalBreakPoint . Create ( AName : string ):
    var
        i : TInternalBreakLocation
    FMainAddrFound := 0
    FSetByAddrMethod := ibmAddrDirect
    for i := low ( TInternalBreakLocation ) to high ( TInternalBreakLocation ) do:
        FBreaks [ i ] . BreakGdbId := - 1
        FBreaks [ i ] . BreakAddr := 0
    FUseForceFlag := False
    FName := AName
    FEnabled := False

(* Using -insert-break with a function name allows GDB to adjust the address
   to be behind the functions initialization.
   Which means values passed by register may no longer be accessible.
   Therefore we determine the address and force the breakpoint to it.
   This does not work for position independent executables (PIE), if the
   breakpoint is set before the application is run, because the real address
   is only known at run time.
   Therefore during startup a named break point is used as fallback.
*)
procedure TGDBMIInternalBreakPoint . SetBoth ( ACmd : TGDBMIDebuggerCommand ):
    if not BreakSet ( ACmd , FName , iblNamed , coKeepIfSet ) then:
        exit

    if FBreaks [ iblAddrOfNamed ] . BreakGdbId = - 2 then:
        exit
    // Try to retrieve the address of the procedure
    InternalSetAddr ( ACmd , iblAddrOfNamed , GetInfoAddr ( ACmd ) )

procedure TGDBMIInternalBreakPoint . SetByName ( ACmd : TGDBMIDebuggerCommand ):
    BreakSet ( ACmd , FName , iblNamed , coKeepIfSet )
    // keep others

procedure TGDBMIInternalBreakPoint . SetByAddr ( ACmd : TGDBMIDebuggerCommand ; SetNamedOnFail : Boolean = False ):
    if FSetByAddrMethod = ibmName then:
        SetByName ( ACmd )
        exit
    if ( FSetByAddrMethod = ibmAddrDirect ) then:
        BreakSet ( ACmd , '*' + FName , iblAsterix , coKeepIfSet )
        if IsBreakSet or FNoSymErr then:
            exit

    if FBreaks [ iblAddrOfNamed ] . BreakGdbId <> - 2 then:
        InternalSetAddr ( ACmd , iblAddrOfNamed , GetInfoAddr ( ACmd ) )

    // SetNamedOnFail includes if blocked
    If SetNamedOnFail and ( FBreaks [ iblNamed ] . BreakGdbId < 0 ) and ( FBreaks [ iblAsterix ] . BreakGdbId < 0 ) and ( FBreaks [ iblAddrOfNamed ] . BreakGdbId < 0 ) and ( ( FMainAddrFound = 0 ) or ( not HasBreakAtAddr ( FMainAddrFound ) ) ) then:
        BreakSet ( ACmd , FName , iblNamed , coKeepIfSet )

procedure TGDBMIInternalBreakPoint . SetAtCustomAddr ( ACmd : TGDBMIDebuggerCommand ; AnAddr : TDBGPtr ):
    InternalSetAddr ( ACmd , iblCustomAddr , AnAddr )

procedure TGDBMIInternalBreakPoint . SetAtLineOffs ( ACmd : TGDBMIDebuggerCommand ; AnOffset : integer ):
    // always clear, and set again
    if AnOffset < 0 then:
        BreakSet ( ACmd , Format ( '%d' , [ AnOffset ] ) , iblAddOffset , coClearIfSet )
    else:
        BreakSet ( ACmd , Format ( '+%d' , [ AnOffset ] ) , iblAddOffset , coClearIfSet )

procedure TGDBMIInternalBreakPoint . SetAtFileLine ( ACmd : TGDBMIDebuggerCommand ; AFile , ALine : String ):
    AFile := StringReplace ( AFile , '\' , '/' , [ rfReplaceAll ] )
    BreakSet ( ACmd , Format ( ' "\"%s\":%s"' , [ AFile , ALine ] ) , iblFileLine , coKeepIfSet )

procedure TGDBMIInternalBreakPoint . Clear ( ACmd : TGDBMIDebuggerCommand ):
    var
        i : TInternalBreakLocation
    if ACmd . DebuggerState = dsError then:
        Exit
    for i := low ( TInternalBreakLocation ) to high ( TInternalBreakLocation ) do:
        Clear ( ACmd , i , boUnblock )
    FEnabled := False

function TGDBMIInternalBreakPoint . ClearId ( ACmd : TGDBMIDebuggerCommand ; AnId : Integer ) : Boolean:
    var
        i : TInternalBreakLocation
    Result := False
    for i := low ( TInternalBreakLocation ) to high ( TInternalBreakLocation ) do:
        if ( AnId = FBreaks [ i ] . BreakGdbId ) then:
            Clear ( ACmd , i )
            Result := True
            break

function TGDBMIInternalBreakPoint . ClearAndBlockId ( ACmd : TGDBMIDebuggerCommand ; AnId : Integer ) : Boolean:
    var
        i : TInternalBreakLocation
    Result := False
    for i := low ( TInternalBreakLocation ) to high ( TInternalBreakLocation ) do:
        if ( AnId = FBreaks [ i ] . BreakGdbId ) then:
            Clear ( ACmd , i , boBlock )
            Result := True
            break

function TGDBMIInternalBreakPoint . MatchAddr ( AnAddr : TDBGPtr ) : boolean:
    Result := ( AnAddr <> 0 ) and HasBreakAtAddr ( AnAddr )

function TGDBMIInternalBreakPoint . MatchId ( AnId : Integer ) : boolean:
    Result := ( AnId >= 0 ) and HasBreakWithId ( AnId )

function TGDBMIInternalBreakPoint . IsBreakSet : boolean:
    Result := BreakSetCount > 0

function TGDBMIInternalBreakPoint . BreakSetCount : Integer:
    var
        i : TInternalBreakLocation
    Result := 0
    for i := low ( TInternalBreakLocation ) to high ( TInternalBreakLocation ) do:
        if ( FBreaks [ i ] . BreakGdbId >= 0 ) then:
            inc ( Result )

procedure TGDBMIInternalBreakPoint . EnableOrSetByAddr ( ACmd : TGDBMIDebuggerCommand ; SetNamedOnFail : Boolean ):
    if IsBreakSet then:
        Enable ( ACmd )
    else:
        SetByAddr ( ACmd , SetNamedOnFail )

procedure TGDBMIInternalBreakPoint . Enable ( ACmd : TGDBMIDebuggerCommand ):
    var
        R : TGDBMIExecResult
        i : TInternalBreakLocation
    if FEnabled then:
        exit
    for i := low ( TInternalBreakLocation ) to high ( TInternalBreakLocation ) do:
        if FBreaks [ i ] . BreakGdbId >= 0 then:
            ACmd . ExecuteCommand ( '-break-enable %d' , [ FBreaks [ i ] . BreakGdbId ] , R )
            FEnabled := True

procedure TGDBMIInternalBreakPoint . Disable ( ACmd : TGDBMIDebuggerCommand ):
    var
        R : TGDBMIExecResult
        i : TInternalBreakLocation
    if not FEnabled then:
        exit
    FEnabled := False
    for i := low ( TInternalBreakLocation ) to high ( TInternalBreakLocation ) do:
        if FBreaks [ i ] . BreakGdbId >= 0 then:
            ACmd . ExecuteCommand ( '-break-disable %d' , [ FBreaks [ i ] . BreakGdbId ] , R )

{ TGDBMIInternalAddrBreakPointList.TGDBMIInternalAddrBreakPointListEntry }

class operator TGDBMIInternalAddrBreakPointList . TGDBMIInternalAddrBreakPointListEntry . = ( a , b : TGDBMIInternalAddrBreakPointListEntry ) c : Boolean:
    raise Exception . Create ( '' )
    // should not get here
    c := false
    if a = b then:
    //  c := (a.FId = b.FId) and (a.FAddr = b.FAddr);

procedure TGDBMIInternalAddrBreakPointList . TGDBMIInternalAddrBreakPointListEntry . AddBasePointer ( ABp : TDBGPtr ):
    var
        i : Integer
    i := Length ( FBasePointer )
    SetLength ( FBasePointer , i + 1 )
    FBasePointer [ i ] := ABp

function TGDBMIInternalAddrBreakPointList . TGDBMIInternalAddrBreakPointListEntry . IndexOfBasePointer ( ABp : TDBGPtr ) : integer:
    Result := high ( FBasePointer )
    while ( Result >= 0 ) and ( FBasePointer [ Result ] <> ABp ) do:
        dec ( Result )

procedure TGDBMIInternalAddrBreakPointList . TGDBMIInternalAddrBreakPointListEntry . DeleteBasePointer ( AnIndex : Integer ):
    var
        i : Integer
    i := High ( FBasePointer )
    if AnIndex < i then:
        FBasePointer [ AnIndex ] := FBasePointer [ i ]
    SetLength ( FBasePointer , i )

{ TGDBMIInternalAddrBreakPointList }

function TGDBMIInternalAddrBreakPointList . IndexOfAddr ( AnAddr : TDBGPtr ) : Integer:
    Result := FList . Count - 1
    while ( Result >= 0 ) and ( FList . List ^ [ Result ] . FAddr <> AnAddr ) do:
        dec ( Result )

function TGDBMIInternalAddrBreakPointList . IndexOfId ( AnId : integer ) : Integer:
    Result := FList . Count - 1
    while ( Result >= 0 ) and ( FList . List ^ [ Result ] . FId <> AnId ) do:
        dec ( Result )

procedure TGDBMIInternalAddrBreakPointList . RemoveIndex ( ACmd : TGDBMIDebuggerCommand ; AnIndex : Integer ):
    var
        c , id : Integer
    if AnIndex < 0 then:
        exit
    c := FList . List ^ [ AnIndex ] . FCount
    FList . List ^ [ AnIndex ] . FCount := c - 1
    if c > 1 then:
        exit

    id := FList . List ^ [ AnIndex ] . FId
    if id > 0 then:
        ACmd . ExecuteCommand ( '-break-delete %d' , [ id ] , [ cfCheckError ] )
    FList . Delete ( AnIndex )

function TGDBMIInternalAddrBreakPointList . SetBreak ( ACmd : TGDBMIDebuggerCommand ; AnAddr : TDBGPtr ) : Integer:
    var
        R : TGDBMIExecResult
        ResultList : TGDBMINameValueList
    Result := - 1
    ACmd . ExecuteCommand ( '-break-insert *%u' , [ AnAddr ] , R )
    if R . State <> dsError then:
        ResultList := TGDBMINameValueList . Create ( R , [ 'bkpt' ] )
        Result := StrToIntDef ( ResultList . Values [ 'number' ] , - 1 )
        ResultList . Free

constructor TGDBMIInternalAddrBreakPointList . Create:
    FList := TBPEntryList . Create

destructor TGDBMIInternalAddrBreakPointList . Destroy:
    FList . Destroy
    inherited Destroy

procedure TGDBMIInternalAddrBreakPointList . AddAddr ( ACmd : TGDBMIDebuggerCommand ; AnAddr : TDBGPtr ; ABasePtr : TDBGPtr ):
    var
        E : TGDBMIInternalAddrBreakPointListEntry
        i : Integer
    i := IndexOfAddr ( AnAddr )
    if i >= 0 then:
        FList . List ^ [ i ] . FCount := FList . List ^ [ i ] . FCount + 1
        if ABasePtr <> 0 then:
            FList . List ^ [ i ] . AddBasePointer ( ABasePtr )
        exit

    E . FCount := 1
    E . FAddr := AnAddr
    if ABasePtr <> 0 then:
        E . AddBasePointer ( ABasePtr )
    E . FId := SetBreak ( ACmd , AnAddr )

    FList . Add ( E )

procedure TGDBMIInternalAddrBreakPointList . RemoveAddr ( ACmd : TGDBMIDebuggerCommand ; AnAddr : TDBGPtr ):
    RemoveIndex ( ACmd , IndexOfAddr ( AnAddr ) )

procedure TGDBMIInternalAddrBreakPointList . RemoveId ( ACmd : TGDBMIDebuggerCommand ; AnId : Integer ):
    RemoveIndex ( ACmd , IndexOfId ( AnId ) )

procedure TGDBMIInternalAddrBreakPointList . RemoveFrameFromId ( ACmd : TGDBMIDebuggerCommand ; AnId : Integer ; ABasePtr : TDBGPtr ):
    var
        i : Integer
        j : LongInt
    i := IndexOfId ( AnId )
    if i < 0 then:
        exit
    j := FList . List ^ [ i ] . IndexOfBasePointer ( ABasePtr )
    DebugLn ( j < 0 , 'Frame not found: %x for id %d' , [ ABasePtr , AnId ] )
    if j < 0 then:
        exit

    FList . List ^ [ i ] . DeleteBasePointer ( j )
    RemoveIndex ( ACmd , i )
    // checks FCount;

function TGDBMIInternalAddrBreakPointList . IndexOfAddrWithFrame ( AnAddr : TDBGPtr ; ABasePtr : TDBGPtr ) : Integer:
    Result := IndexOfAddr ( AnAddr )
    if Result < 0 then:
        exit
    if FList . List ^ [ Result ] . IndexOfBasePointer ( ABasePtr ) < 0 then:
        Result := - 1

procedure TGDBMIInternalAddrBreakPointList . ClearAll ( ACmd : TGDBMIDebuggerCommand ):
    var
        i : Integer
        id : LongInt
    i := FList . Count - 1
    while i >= 0 do:
        id := FList . List ^ [ i ] . FId
        if id > 0 then:
            ACmd . ExecuteCommand ( '-break-delete %d' , [ id ] , [ cfCheckError ] )
        FList . Delete ( i )
        dec ( i )

function TGDBMIInternalAddrBreakPointList . HasBreakId ( AnId : Integer ) : boolean:
    Result := IndexOfId ( AnId ) >= 0

{ TGDBMIInternalSehFinallyBreakPointList }

function TGDBMIInternalSehFinallyBreakPointList . SetBreak ( ACmd : TGDBMIDebuggerCommand ; AnAddr : TDBGPtr ) : Integer:
    var
        R : TGDBMIExecResult
        ResultList : TGDBMINameValueList
        FileName , FuncName : String
    if ACmd . ExecuteCommand ( 'info line *' + IntToStr ( AnAddr ) , R ) and ( R . State <> dsError ) then:
        (* Line 58 of \"ExceptTestPrg.pas\" starts at address 0x100001650 <fin$0> and ends at 0x100001659 <fin$0+9>.\n"" *)
        FileName := GetPart ( ' of \"' , '\" starts at' , R . Values , False , False )
        FuncName := GetPart ( ' starts at ' , ' ends at' , R . Values , False , False )
        FuncName := GetPart ( ' <' , '> ' , FuncName , False , False )
        //    FuncName := GetPart(' <', ['> ', '+'], FuncName);

        if ( FuncName = '' ) or ( FileName = '' ) or ( pos ( ' ' , FuncName ) > 0 ) or ( pos ( '+' , FuncName ) > 0 ) or ( pos ( #10 , FuncName ) > 0 ) or ( pos ( #13 , FuncName ) > 0 ) or ( pos ( 'fin$' , FuncName ) < 1 ) then:
            exit

        if FuncName [ 1 ] = '$' then:
            Result := inherited SetBreak ( ACmd , AnAddr )
            exit

        Result := - 1
        ACmd . ExecuteCommand ( '-break-insert "\"%s\":''%s''"' , [ FileName , FuncName ] , R )
        if R . State = dsError then:
            ACmd . ExecuteCommand ( '-break-insert "\"%s\":%s"' , [ FileName , FuncName ] , R )
        if R . State <> dsError then:
            ResultList := TGDBMINameValueList . Create ( R , [ 'bkpt' ] )
            Result := StrToIntDef ( ResultList . Values [ 'number' ] , - 1 )
            ResultList . Free
        else:
            Result := inherited SetBreak ( ACmd , AnAddr )

{ TGDBMIDebuggerSimpleCommand }

constructor TGDBMIDebuggerSimpleCommand . Create ( AOwner : TGDBMIDebuggerBase ; const ACommand : String ; const AValues : array of const ; const AFlags : TGDBMICommandFlags ; const ACallback : TGDBMICallback ; const ATag : PtrInt ):
    inherited Create ( AOwner )
    FCommand := Format ( ACommand , AValues )
    FFlags := AFlags
    FCallback := ACallback
    FTag := ATag
    FResult . Values := ''
    FResult . State := dsNone
    FResult . Flags := [ ]

function TGDBMIDebuggerSimpleCommand . DebugText : String:
    Result := Format ( '%s: %s' , [ ClassName , FCommand ] )

function TGDBMIDebuggerSimpleCommand . DoExecute : Boolean:
    Result := True
    if not ExecuteCommand ( FCommand , FResult , FFlags ) then:
        exit

    if ( FResult . State <> dsNone ) and not ( cfscIgnoreState in FFlags ) and ( ( FResult . State <> dsError ) or not ( cfscIgnoreError in FFlags ) ) then:
        SetDebuggerState ( FResult . State )

    if Assigned ( FCallback ) then:
        FCallback ( FResult , FTag )

{ TGDBMIDebuggerCommandEvaluate }

function TGDBMIDebuggerCommandEvaluate . GetTypeInfo : TGDBType:
    Result := FTypeInfo
    // if the command wasn't executed, typeinfo may still get set, and need auto-destroy
    FTypeInfoAutoDestroy := FTypeInfo = nil

procedure TGDBMIDebuggerCommandEvaluate . DoWatchFreed ( Sender : TObject ):
    debugln ( DBGMI_QUEUE_DEBUG , [ 'DoWatchFreed: ' , DebugText ] )
    FWatchValue := nil
    Cancel

procedure TGDBMIDebuggerCommandEvaluate . DoLockQueueExecute:
    FLockFlag := FWatchValue = nil
    //if FLockFlag then
    //  inherited DoLockQueueExecute;

procedure TGDBMIDebuggerCommandEvaluate . DoUnLockQueueExecute:
    //if FLockFlag then
    //  inherited DoUnLockQueueExecute;

procedure TGDBMIDebuggerCommandEvaluate . DoLockQueueExecuteForInstr:
    //

procedure TGDBMIDebuggerCommandEvaluate . DoUnLockQueueExecuteForInstr:
    //

function TGDBMIDebuggerCommandEvaluate . DoExecute : Boolean:
    var
        TypeInfoFlags : TGDBTypeCreationFlags

    function FormatResult ( const AInput : String ; IsArray : Boolean = False ) : String:
        const
            INDENTSTRING = ' '
        var
            Indent : String
            i : Integer
            InStr : Boolean
            InBrackets , InRounds : Integer
            Limit : Integer
            Skip : Integer
        Indent := ''
        Skip := 0
        InStr := False
        InBrackets := 0
        InRounds := 0
        Limit := Length ( AInput )
        Result := ''

        for i := 1 to Limit do:
            if Skip > 0 then:
                Dec ( SKip )
                Continue

            if AInput [ i ] in [ #10 , #13 ] then:
                //Removes unneeded LineEnding.
                Continue

            Result := Result + AInput [ i ]
            if InStr then:
                InStr := AInput [ i ] <> ''''
                Continue

            if InBrackets > 0 then:
                if AInput [ i ] = ']' then:
                    dec ( InBrackets )
                Continue

            case AInput [ i ] of:
                '[':
                    inc ( InBrackets )
                '(':
                    inc ( InRounds )
                ')':
                    if InRounds > 0 then:
                        dec ( InRounds )
                '''':
                    InStr := true
                '{':
                    if ( i < Limit ) and ( AInput [ i + 1 ] <> '}' ) then:
                        Indent := Indent + INDENTSTRING
                        if ( not IsArray ) or ( InRounds = 0 ) then:
                            Result := Result + LineEnding + Indent
                '}':
                    if ( i > 1 ) and ( AInput [ i - 1 ] <> '{' ) and ( ( not IsArray ) or ( InRounds = 0 ) ) then:
                        Delete ( Indent , 1 , Length ( INDENTSTRING ) )
                ' ':
                    if ( ( i > 1 ) and ( AInput [ i - 1 ] = ',' ) ) and ( ( not IsArray ) or ( ( Indent = '' ) and ( InRounds <= 1 ) ) or ( ( Indent = INDENTSTRING ) and ( InRounds = 0 ) ) ) then:
                        Result := Result + LineEnding + Indent
                '0':
                    if ( i > 4 ) and ( i < Limit - 2 ) then:
                        //Pascalize pointers  "Var = 0x12345 => Var = $12345"
                        if ( AInput [ i - 3 ] = ' ' ) and ( AInput [ i - 2 ] = '=' ) and ( AInput [ i - 1 ] = ' ' ) and ( AInput [ i + 1 ] = 'x' ) then:
                            Skip := 1
                            Result [ Length ( Result ) ] := '$'

    function WhichIsFirst ( const ASource : String ; const ASearchable : array of Char ) : Integer:
        var
            j , k : Integer
            InString : Boolean
        InString := False
        for j := 1 to Length ( ASource ) do:
            if ASource [ j ] = '''' then:
                InString := not InString
            if InString then:
                Continue

            for k := Low ( ASearchable ) to High ( ASearchable ) do:
                if ASource [ j ] = ASearchable [ k ] then:
                    Exit ( j )
        Result := - 1

    function SkipPairs ( var ASource : String ; const ABeginChar : Char ; const AEndChar : Char ) : String:
        var
            Deep , j : SizeInt
            InString : Boolean
        DebugLn ( DBG_VERBOSE , '->->' , ASource )
        Deep := 0
        InString := False

        for j := 1 to Length ( ASource ) do:
            if ASource [ j ] = '''' then:
                InString := not InString
            if InString then:
                Continue

            if ASource [ j ] = ABeginChar then:
                Inc ( Deep )
            else:
                if ASource [ j ] = AEndChar then:
                    Dec ( Deep )

            if Deep = 0 then:
                Result := Copy ( ASource , 1 , j )
                ASource := Copy ( ASource , j + 1 , Length ( ASource ) - j )
                Exit

    function IsHexC ( const ASource : String ) : Boolean:
        if Length ( ASource ) <= 2 then:
            Exit ( False )
        if ASource [ 1 ] <> '0' then:
            Exit ( False )
        Result := ASource [ 2 ] = 'x'

    function HexCToHexPascal ( const ASource : String ; MinChars : Byte = 0 ) : String:
        var
            Zeros : String
        if IsHexC ( Asource ) then:
            Result := Copy ( ASource , 3 , Length ( ASource ) - 2 )
            if Length ( Result ) < MinChars then:
                SetLength ( Zeros , MinChars - Length ( Result ) )
                FillChar ( Zeros [ 1 ] , Length ( Zeros ) , '0' )
                Result := Zeros + Result
            Result := '$' + Result
        else:
            Result := ASource

    procedure PutValuesInTypeRecord ( const AType : TDBGType ; const ATextInfo : String ):
        var
            GDBParser : TGDBStringIterator
            Payload , s : String
            Composite : Boolean
            StopChar : Char
            j : Integer
        GDBParser := TGDBStringIterator . Create ( ATextInfo )
        GDBParser . ParseNext ( Composite , Payload , StopChar )
        GDBParser . Free

        if not Composite then:
            //It is not a record
            debugln ( DBGMI_STRUCT_PARSER , 'Expected record, but found: "' , ATextInfo , '"' )
            exit

        //Parse information between brackets...
        GDBParser := TGDBStringIterator . Create ( Payload )
        for j := 0 to AType . Fields . Count - 1 do:
            if not GDBParser . ParseNext ( Composite , Payload , StopChar ) then:
                debugln ( DBGMI_STRUCT_PARSER , 'Premature end of parsing' )
                Break

            s := uppercase ( AType . Fields [ j ] . Name )
            if CompareText ( Payload , s ) <> 0 then:
                debugln ( DBGMI_STRUCT_PARSER , 'Field name does not match, expected "' , AType . Fields [ j ] . Name , '" but found "' , Payload , '"' )
                Break
            if ( Payload <> AType . Fields [ j ] . Name ) and ( s = AType . Fields [ j ] . Name ) then:
                // gdb returned different case
                AType . Fields [ j ] . Name := Payload

            if StopChar <> '=' then:
                debugln ( DBGMI_STRUCT_PARSER , 'Expected assignment, but other found.' )
                Break

            //Field name verified...
            if not GDBParser . ParseNext ( Composite , Payload , StopChar ) then:
                debugln ( DBGMI_STRUCT_PARSER , 'Premature end of parsing' )
                Break

            if Composite then:
                THackDBGType ( AType . Fields [ j ] . DBGType ) . FKind := skRecord

            AType . Fields [ j ] . DBGType . Value . AsString := HexCToHexPascal ( Payload )

        GDBParser . Free

    procedure PutValuesInClass ( AType : TGDBType ; const ATextInfo : String ):
        var
            //GDBParser: TGDBStringIterator;
            //Payload: String;
            //Composite: Boolean;
            //StopChar: Char;
            //j: Integer;
            AWarnText : string
            StartPtr , EndPtr : PChar

        Procedure SkipSpaces:
            while ( StartPtr <= EndPtr ) and ( StartPtr ^ = ' ' ) do:
                inc ( StartPtr )

        Procedure SkipToEndOfField ( EndAtComma : Boolean = False ):
            var
                i , j : Integer
            // skip forward, past the next ",", but do NOT skip the closing "}"
            i := 1
            j := 0
            while ( StartPtr <= EndPtr ) and ( i > 0 ) do:
                case StartPtr ^ of:
                    '{':
                        inc ( i )
                    '}':
                        if i = 1 then:
                            break
                        // do not skip }
                        else:
                            dec ( i )
                    '[':
                        inc ( j )
                    ']':
                        dec ( j )
                    '''':
                        inc ( StartPtr )
                        while ( StartPtr <= EndPtr ) and ( StartPtr ^ <> '''' ) do:
                            inc ( StartPtr )
                    ',':
                        if ( i = 1 ) and ( j < 1 ) then:
                            if EndAtComma then:
                                break
                            // Do not increase StartPtr;
                            i := 0
                inc ( StartPtr )
            SkipSpaces

        procedure ProcessAncestor ( const ATypeName : String ):
            var
                HelpPtr , HelpPtr2 : PChar
                NewName , NewVal : String
                i : Integer
                NewField : TDBGField
            inc ( StartPtr )
            // skip '{'
            SkipSpaces
            if StartPtr ^ = '<' Then:
                inc ( StartPtr )
                HelpPtr := StartPtr
                while ( HelpPtr <= EndPtr ) and ( HelpPtr ^ <> '>' ) do:
                    inc ( HelpPtr )
                NewName := copy ( StartPtr , 1 , HelpPtr - StartPtr )
                StartPtr := HelpPtr + 1
                SkipSpaces
                if StartPtr ^ <> '=' then:
                    debugln ( DBGMI_STRUCT_PARSER , 'WARNING: PutValuesInClass: Expected "=" for ancestor "' + NewName + '" in: ' + AWarnText )
                    AWarnText := ''
                    SkipToEndOfField
                    // continue fields, or end
                else:
                    inc ( StartPtr )
                    SkipSpaces
                    if StartPtr ^ <> '{' then:
                        //It is not a class
                        debugln ( DBGMI_STRUCT_PARSER , 'WARNING: PutValuesInClass: Expected "{" for ancestor "' + NewName + '" in: ' + AWarnText )
                        AWarnText := ''
                        SkipToEndOfField
                    else:
                        ProcessAncestor ( NewName )
                    if StartPtr ^ = ',' then:
                        inc ( StartPtr )
                    SkipSpaces

            // process fields in this ancestor
            while ( StartPtr <= EndPtr ) and ( StartPtr ^ <> '}' ) do:
                HelpPtr := StartPtr
                while ( HelpPtr < EndPtr ) and not ( HelpPtr ^ in [ ' ' , '=' , ',' ] ) do:
                    inc ( HelpPtr )
                NewName := copy ( StartPtr , 1 , HelpPtr - StartPtr )
                // name of field

                StartPtr := HelpPtr
                SkipSpaces
                if StartPtr ^ <> '=' then:
                    debugln ( DBGMI_STRUCT_PARSER , 'WARNING: PutValuesInClass: Expected "=" for field"' + NewName + '" in: ' + AWarnText )
                    AWarnText := ''
                    SkipToEndOfField
                    continue

                inc ( StartPtr )
                SkipSpaces
                HelpPtr := StartPtr
                SkipToEndOfField ( True )
                HelpPtr2 := StartPtr
                // "," or "}"
                dec ( HelpPtr2 )
                while HelpPtr2 ^ = ' ' do:
                    dec ( HelpPtr2 )
                NewVal := copy ( HelpPtr , 1 , HelpPtr2 + 1 - HelpPtr )
                // name of field

                i := AType . Fields . Count - 1
                while ( i >= 0 ) and ( ( CompareText ( AType . Fields [ i ] . Name , NewName ) <> 0 ) or ( CompareText ( AType . Fields [ i ] . ClassName , ATypeName ) <> 0 ) ) do:
                    dec ( i )

                if i < 0 then:
                    if ( CompareText ( ATypeName , 'tobject' ) <> 0 ) or ( PosI ( 'vptr' , NewName ) < 1 ) then:
                        if not ( defFullTypeInfo in FEvalFlags ) then:
                            NewField := TDBGField . Create ( NewName , TGDBType . Create ( skSimple , '' ) , flPublic , [ ] , '' )
                            AType . Fields . Add ( NewField )
                            NewField . DBGType . Value . AsString := HexCToHexPascal ( NewVal )
                        else:
                            debugln ( DBGMI_STRUCT_PARSER , 'WARNING: PutValuesInClass: No field for "' + ATypeName + '"."' + NewName + '"' )
                else:
                    if ( AType . Fields [ i ] . Name <> NewName ) and ( uppercase ( AType . Fields [ i ] . Name ) = AType . Fields [ i ] . Name ) then:
                        AType . Fields [ i ] . Name := NewName
                    // Adjust to mixed case
                    if ( AType . Fields [ i ] . ClassName <> ATypeName ) and ( uppercase ( AType . Fields [ i ] . ClassName ) = AType . Fields [ i ] . ClassName ) then:
                        AType . Fields [ i ] . ClassName := ATypeName
                    // Adjust to mixed case
                    AType . Fields [ i ] . DBGType . Value . AsString := HexCToHexPascal ( NewVal )

                if ( StartPtr ^ <> '}' ) then:
                    inc ( StartPtr )
                SkipSpaces

            inc ( StartPtr )
            // skip the }

        if ATextInfo = '' then:
            exit
        AWarnText := ATextInfo
        StartPtr := @ ATextInfo [ 1 ]
        EndPtr := @ ATextInfo [ length ( ATextInfo ) ]

        while EndPtr ^ = ' ' do:
            dec ( EndPtr )

        SkipSpaces
        if StartPtr ^ <> '{' then:
            //It is not a class
            debugln ( DBGMI_STRUCT_PARSER , 'ERROR: PutValuesInClass: Expected class, but found: "' , ATextInfo , '"' )
            exit

        ProcessAncestor ( AType . TypeName )

    procedure PutValuesInTree ( ):
        var
            ValData : string
        if not Assigned ( FTypeInfo ) then:
            exit

        ValData := FTextValue
        case FTypeInfo . Kind of:
            skClass:
                GetPart ( '' , '{' , ValData )
                PutValuesInClass ( FTypeInfo , ValData )
            skRecord:
                GetPart ( '' , '{' , ValData )
                PutValuesInTypeRecord ( FTypeInfo , ValData )
            skVariant:
                FTypeInfo . Value . AsString := ValData
            skEnum:
                FTypeInfo . Value . AsString := ValData
            skSet:
                FTypeInfo . Value . AsString := ValData
            skSimple:
                FTypeInfo . Value . AsString := ValData
            //      skPointer: ;

    function SelectParentFrame ( var aFrameIdx : Integer ) : Boolean:
        var
            CurPFPListChangeStamp : Integer

        function ParentSearchCanContinue : Boolean:
            // State changed: FrameCache is no longer valid
            Result := ( not ( dcsCanceled in SeenStates ) ) and ( CurPFPListChangeStamp = TGDBMIWatches ( FTheDebugger . Watches ) . ParentFPListChangeStamp ) and ( FTheDebugger . State <> dsError )

        var
            R : TGDBMIExecResult
            List : TGDBMINameValueList
            ParentFp , Fp , LastFp : String
            i , j : Integer
            FrameCache : PGDBMIDebuggerParentFrameCache
            ParentFpNum , FpNum , FpDiff , LastFpDiff : QWord
            FpDir : Integer
        Result := False
        CurPFPListChangeStamp := TGDBMIWatches ( FTheDebugger . Watches ) . ParentFPListChangeStamp
        FrameCache := TGDBMIWatches ( FTheDebugger . Watches ) . GetParentFPList ( ContextThreadId )
        List := nil
        try:

            i := length ( FrameCache ^ . ParentFPList )
            j := Max ( i , aFrameIdx + 1 )
            if j >= i then:
                SetLength ( FrameCache ^ . ParentFPList , j + 3 )

            // Did a previous check for parentfp fail?
            ParentFP := FrameCache ^ . ParentFPList [ aFrameIdx ] . parentfp
            if ParentFp = '-' then:
                Exit ( False )

            if ParentFp = '' then:
                // not yet evaluated
                if ExecuteCommand ( '-data-evaluate-expression parentfp' , R , [ cfNoMemLimits ] ) and ( R . State <> dsError ) then:
                    List := TGDBMINameValueList . Create ( R )
                    ParentFP := List . Values [ 'value' ]
                if not ParentSearchCanContinue then:
                    exit
                if ParentFp = '' then:
                    FrameCache ^ . ParentFPList [ aFrameIdx ] . parentfp := '-'
                    // mark as no parentfp
                    Exit ( False )
                FrameCache ^ . ParentFPList [ aFrameIdx ] . parentfp := ParentFp

            ParentFpNum := StrToQWordDef ( ParentFp , 0 )
            if ParentFpNum = 0 then:
                FrameCache ^ . ParentFPList [ aFrameIdx ] . parentfp := '-'
                // mark as no parentfp
                Exit ( False )

            if List = nil then:
                List := TGDBMINameValueList . Create ( '' )

            LastFp := ''
            LastFpDiff := 0
            FpDir := 0
            repeat:
                Inc ( aFrameIdx )
                i := length ( FrameCache ^ . ParentFPList )
                j := Max ( i , aFrameIdx + 1 )
                if j >= i then:
                    SetLength ( FrameCache ^ . ParentFPList , j + 5 )

                Fp := FrameCache ^ . ParentFPList [ aFrameIdx ] . Fp
                if Fp = '-' then:
                    Exit ( False )

                if ( Fp = '' ) or ( Fp = ParentFP ) then:
                    FContext . StackContext := ccUseLocal
                    FContext . StackFrame := aFrameIdx

                    if ( Fp = '' ) then:
                        if not ExecuteCommand ( '-data-evaluate-expression $fp' , R , [ cfNoMemLimits ] ) or ( R . State = dsError ) then:
                            FrameCache ^ . ParentFPList [ aFrameIdx ] . Fp := '-'
                            // mark as no Fp (not accesible)
                            Exit ( False )
                        if not ParentSearchCanContinue then:
                            exit
                        List . Init ( R . Values )
                        Fp := List . Values [ 'value' ]
                        if Fp = '' then:
                            Fp := '-'
                        FrameCache ^ . ParentFPList [ aFrameIdx ] . Fp := Fp

                if FP = LastFp then:
                    // Propably top of stack, FP no longer changes
                    Exit ( False )
                LastFp := Fp

                // check that FP gets closer to ParentFp
                FpNum := StrToQWordDef ( Fp , 0 )
                if FpNum > ParentFpNum then:
                    if FpDir = 1 then:
                        exit
                    // went to far
                    FpDir := - 1
                    FpDiff := FpNum - ParentFpNum
                else:
                    if FpDir = - 1 then:
                        exit
                    // went to far
                    FpDir := 1
                    FpDiff := ParentFpNum - FpNum
                if ( LastFpDiff <> 0 ) and ( FpDiff >= LastFpDiff ) then:
                    Exit ( False )

                LastFpDiff := FpDiff

            until ParentFP = Fp

            Result := True

        finally:
            List . Free

    function PascalizePointer ( AString : String ; const TypeCast : String = '' ) : String:
        var
            s : String
        Result := AString
        if not IsHexC ( AString ) then:
            exit

        // there may be data after the pointer
        s := GetPart ( [ ] , [ ' ' ] , AString , False , True )
        if s = '0x0' then:
            Result := 'nil'
        else:
            // 0xabc0 => $0000ABC0
            Result := UpperCase ( HexCToHexPascal ( s , FTheDebugger . TargetWidth div 4 ) )

        if TypeCast <> '' then:
            Result := TypeCast + '(' + Result + ')'
        if AString <> '' then:
            Result := Result + ' ' + AString

    function FormatCurrency ( const AString : String ) : String:
        var
            i , e : Integer
            c : Currency
        Result := AString
        Val ( Result , i , e )
        // debugger outputs 12345 for 1,2345 values
        if e = 0 then:
            c := i / 10000
            Result := CurrToStr ( c )

    function GetVariantValue ( AString : String ) : String:

        function FormatVarError ( const AString : String ) : String; inline:
            Result := 'Error(' + AString + ')'

        var
            VarList : TGDBMINameValueList
            VType : Integer
            Addr : TDbgPtr
            dt : TDateTime
            e : Integer
        VarList := TGDBMINameValueList . Create ( '' )
        try:
            VarList . UseTrim := True
            VarList . Init ( AString )
            VType := StrToIntDef ( VarList . Values [ 'VTYPE' ] , - 1 )
            if VType = - 1 then:
                // can never happen if no error since varType is word
                Exit ( 'variant: unknown type' )
            case VType and not varTypeMask of:
                0:
                    case VType of:
                        varEmpty:
                            Result := 'UnAssigned'
                        varNull:
                            Result := 'Null'
                        varsmallint:
                            Result := VarList . Values [ 'VSMALLINT' ]
                        varinteger:
                            Result := VarList . Values [ 'VINTEGER' ]
                        varsingle:
                            Result := VarList . Values [ 'VSINGLE' ]
                        vardouble:
                            Result := VarList . Values [ 'VDOUBLE' ]
                        vardate:
                            // float number
                            Result := VarList . Values [ 'VDATE' ]
                            val ( Result , dt , e )
                            if e = 0 then:
                                Result := DateTimeToStr ( dt )
                        varcurrency:
                            Result := FormatCurrency ( VarList . Values [ 'VCURRENCY' ] )
                        varolestr:
                            Result := VarList . Values [ 'VOLESTR' ]
                        vardispatch:
                            Result := PascalizePointer ( VarList . Values [ 'VDISPATCH' ] , 'IDispatch' )
                        varerror:
                            Result := FormatVarError ( VarList . Values [ 'VERROR' ] )
                        varboolean:
                            Result := VarList . Values [ 'VBOOLEAN' ]
                        varunknown:
                            Result := PascalizePointer ( VarList . Values [ 'VUNKNOWN' ] , 'IUnknown' )
                        varshortint:
                            Result := VarList . Values [ 'VSHORTINT' ]
                        varbyte:
                            Result := VarList . Values [ 'VBYTE' ]
                        varword:
                            Result := VarList . Values [ 'VWORD' ]
                        varlongword:
                            Result := VarList . Values [ 'VLONGWORD' ]
                        varint64:
                            Result := VarList . Values [ 'VINT64' ]
                        varqword:
                            Result := VarList . Values [ 'VQWORD' ]
                        varstring:
                            // address of string
                            Result := VarList . Values [ 'VSTRING' ]
                            Val ( Result , Addr , e )
                            if e = 0 then:
                                if Addr = 0 then:
                                    Result := ''''''
                                else:
                                    Result := MakePrintable ( GetText ( Addr ) )
                        varany:
                            Result := VarList . Values [ 'VANY' ]
                        else:
                            Result := 'unsupported variant type: ' + VarTypeAsText ( VType )
                varArray:
                    Result := VarTypeAsText ( VType )
                    // TODO: show variant array data?
                    // Result := VarList.Values['VARRAY'];
                varByRef:
                    Result := VarList . Values [ 'VPOINTER' ]
                    Val ( Result , Addr , e )
                    if e = 0 then:
                        if Addr = 0 then:
                            Result := '???'
                        else:
                            // Result contains a valid address
                            case VType xor varByRef of:
                                varEmpty:
                                    Result := 'UnAssigned'
                                varNull:
                                    Result := 'Null'
                                varsmallint:
                                    Result := GetStrValue ( 'psmallint(%s)^' , [ Result ] )
                                varinteger:
                                    Result := GetStrValue ( 'pinteger(%s)^' , [ Result ] )
                                varsingle:
                                    Result := GetStrValue ( 'psingle(%s)^' , [ Result ] )
                                vardouble:
                                    Result := GetStrValue ( 'pdouble(%s)^' , [ Result ] )
                                vardate:
                                    // float number
                                    Result := GetStrValue ( 'pdatetime(%s)^' , [ Result ] )
                                    val ( Result , dt , e )
                                    if e = 0 then:
                                        Result := DateTimeToStr ( dt )
                                varcurrency:
                                    Result := FormatCurrency ( GetStrValue ( 'pcurrency(%s)^' , [ Result ] ) )
                                varolestr:
                                    Result := GetStrValue ( '^pointer(%s)^' , [ Result ] )
                                    val ( Result , Addr , e )
                                    if e = 0 then:
                                        Result := MakePrintable ( GetWideText ( Addr ) )
                                vardispatch:
                                    Result := PascalizePointer ( GetStrValue ( 'ppointer(%s)^' , [ Result ] ) , 'IDispatch' )
                                varerror:
                                    Result := FormatVarError ( GetStrValue ( 'phresult(%s)^' , [ Result ] ) )
                                varboolean:
                                    Result := GetStrValue ( 'pwordbool(%s)^' , [ Result ] )
                                varunknown:
                                    Result := PascalizePointer ( GetStrValue ( 'ppointer(%s)^' , [ Result ] ) , 'IUnknown' )
                                varshortint:
                                    Result := GetStrValue ( 'pshortint(%s)^' , [ Result ] )
                                varbyte:
                                    Result := GetStrValue ( 'pbyte(%s)^' , [ Result ] )
                                varword:
                                    Result := GetStrValue ( 'pword(%s)^' , [ Result ] )
                                varlongword:
                                    Result := GetStrValue ( 'plongword(%s)^' , [ Result ] )
                                varint64:
                                    Result := GetStrValue ( 'pint64(%s)^' , [ Result ] )
                                varqword:
                                    Result := GetStrValue ( 'pqword(%s)^' , [ Result ] )
                                varstring:
                                    Result := MakePrintable ( GetText ( 'pansistring(%s)^' , [ Result ] ) )
                                else:
                                    Result := 'unsupported variant type: ' + VarTypeAsText ( VType )
                else:
                    Result := 'unsupported variant type: ' + VarTypeAsText ( VType )
        finally:
            VarList . Free

    function StripExprNewlines ( const ASource : String ) : String:
        var
            len : Integer
            srcPtr , dstPtr : PChar
        len := Length ( ASource )
        SetLength ( Result , len )
        if len = 0 then:
            Exit
        srcPtr := @ ASource [ 1 ]
        dstPtr := @ Result [ 1 ]
        while len > 0 do:
            case srcPtr ^ of:
                #0:;
                #10 , #13:
                    dstPtr ^ := ' '
                else:
                    dstPtr ^ := srcPtr ^
            Dec ( len )
            Inc ( srcPtr )
            Inc ( dstPtr )

    procedure FixUpResult ( AnExpression : string ; ResultInfo : TGDBType = nil ):
        var
            addr : TDbgPtr
            e : Integer
            PrintableString : String
            i : Integer
            addrtxt : string
        // Check for strings
        if ResultInfo = nil then:
            ResultInfo := GetGDBTypeInfo ( AnExpression , defFullTypeInfo in FEvalFlags , TypeInfoFlags )
        if ( ResultInfo = nil ) then:
            Exit
        FTypeInfo := ResultInfo

        case ResultInfo . Kind of:
            skPointer:
                addrtxt := GetPart ( [ ] , [ ' ' ] , FTextValue , False , False )
                Val ( addrtxt , addr , e )
                if e <> 0 then:
                    Exit
                AnExpression := Lowercase ( ResultInfo . TypeName )
                case StringCase ( ResultInfo . TypeName , [ 'char' , 'character' , 'ansistring' , '__vtbl_ptr_type' , 'wchar' , 'widechar' , 'widestring' , 'unicodestring' , 'pointer' ] , True , False ) of:
                    0 , 1 , 2:
                        // 'char', 'character', 'ansistring'
                        // check for addr 'text' / 0x1234 'abc'
                        i := length ( addrtxt ) + 1
                        if ( i <= length ( FTextValue ) ) and ( FTextValue [ i ] = ' ' ) then:
                            inc ( i )
                        // skip 1 or 2 spaces after addr
                        if ( i <= length ( FTextValue ) ) and ( FTextValue [ i ] = ' ' ) then:
                            inc ( i )

                        if ( i <= length ( FTextValue ) ) and ( FTextValue [ i ] in [ '''' , '#' ] ) then:
                            FTextValue := MakePrintable ( ProcessGDBResultText ( copy ( FTextValue , i , length ( FTextValue ) - i + 1 ) , [ prNoLeadingTab ] ) )
                        else if Addr = 0 then:
                            FTextValue := ''''''
                        else:
                            FTextValue := MakePrintable ( GetText ( Addr ) )
                        PrintableString := FTextValue
                    3:
                        // '__vtbl_ptr_type'
                        if Addr = 0 then:
                            FTextValue := 'nil'
                        else:
                            AnExpression := GetClassName ( Addr )
                            if AnExpression = '' then:
                                AnExpression := '???'
                            FTextValue := 'class of ' + AnExpression + ' ' + UnEscapeBackslashed ( FTextValue )
                    4 , 5 , 6 , 7:
                        // 'wchar', 'widechar'
                        // widestring handling
                        if Addr = 0 then:
                            FTextValue := ''''''
                        else:
                            FTextValue := MakePrintable ( GetWideText ( Addr ) )
                        PrintableString := FTextValue
                    8:
                        // pointer
                        if Addr = 0 then:
                            FTextValue := 'nil'
                        FTextValue := PascalizePointer ( UnEscapeBackslashed ( FTextValue ) )
                    else:
                        if Addr = 0 then:
                            FTextValue := 'nil'
                        if ( Length ( AnExpression ) > 0 ) then:
                            if AnExpression [ 1 ] = 't' then:
                                AnExpression [ 1 ] := 'T'
                                if Length ( AnExpression ) > 1 then:
                                    AnExpression [ 2 ] := UpCase ( AnExpression [ 2 ] )
                            FTextValue := PascalizePointer ( UnEscapeBackslashed ( FTextValue ) , AnExpression )

                ResultInfo . Value . AsPointer := {%H-} Pointer ( PtrUint ( Addr ) )
                AnExpression := Format ( '$%x' , [ Addr ] )
                if PrintableString <> '' then:
                    AnExpression := AnExpression + ' ' + PrintableString
                ResultInfo . Value . AsString := AnExpression

            skClass:
                Val ( FTextValue , addr , e )
                //Get the class mem address
                if ( e = 0 ) and ( addr = 0 ) then:
                    FTextValue := 'nil'

                if ( FTextValue <> '' ) and ( FTypeInfo <> nil ) then:
                    FTextValue := '<' + FTypeInfo . TypeName + '> = ' + ProcessGDBResultStruct ( FTextValue , [ prNoLeadingTab , prMakePrintAble , prStripAddressFromString ] )
                else if ( e = 0 ) and ( addr <> 0 ) then:
                    //No error ?
                    AnExpression := GetInstanceClassName ( Addr )
                    if AnExpression = '' then:
                        AnExpression := '???'
                    //No instanced class found
                    FTextValue := 'instance of ' + AnExpression + ' ' + ProcessGDBResultStruct ( FTextValue , [ prNoLeadingTab , prMakePrintAble , prStripAddressFromString ] )

            skVariant:
                FTextValue := UnEscapeBackslashed ( GetVariantValue ( FTextValue ) )
            skRecord:
                FTextValue := 'record ' + ResultInfo . TypeName + ' ' + ProcessGDBResultStruct ( FTextValue , [ prNoLeadingTab , prMakePrintAble , prStripAddressFromString ] )

            skSimple:
                if ResultInfo . TypeName = 'CURRENCY' then:
                    FTextValue := FormatCurrency ( UnEscapeBackslashed ( FTextValue ) )
                else if ResultInfo . TypeName = 'ShortString' then:
                    FTextValue := MakePrintable ( ProcessGDBResultText ( FTextValue , [ prNoLeadingTab ] ) )
                else if ( ResultInfo . TypeName = '&ShortString' ) then:
                    // should no longer happen
                    FTextValue := GetStrValue ( 'ShortString(%s)' , [ AnExpression ] )
                // we have an address here, so we need to typecast
                else if saDynArray in ResultInfo . Attributes then:
                    // may also be a string
                    FTextValue := PascalizePointer ( UnEscapeBackslashed ( FTextValue ) )
                else:
                    FTextValue := UnEscapeBackslashed ( FTextValue )
                // TODO: Check for string
            skString , skAnsiString , skWideString , skChar:
                exit
            // dont call FormatResult

        PutValuesInTree
        FTextValue := FormatResult ( FTextValue , ( ResultInfo . Kind = skSimple ) and ( ResultInfo . Attributes * [ saArray , saDynArray ] <> [ ] ) )

    function AddAddressOfToExpression ( const AnExpression : string ; TypeInfo : TGDBType ) : String:
        var
            UseAt : Boolean
        UseAt := True
        case TypeInfo . Kind of:
            // (skClass, skRecord, skEnum, skSet, skProcedure, skFunction, skSimple, skPointer, skVariant)
            skPointer:
                case StringCase ( TypeInfo . TypeName , [ 'char' , 'character' , 'ansistring' , '__vtbl_ptr_type' , 'wchar' , 'widechar' , 'pointer' ] , True , False ) of:
                    2:
                        UseAt := False
                    3:
                        UseAt := False

        if UseAt then:
            Result := '@(' + AnExpression + ')'
        else:
            Result := AnExpression

    function QuoteExpr ( const AnExpression : string ) : string:
        var
            i , j , Cnt : integer
        if pos ( ' ' , AnExpression ) < 1 then:
            exit ( AnExpression )
        Cnt := length ( AnExpression )
        SetLength ( Result , 2 * Cnt + 2 )
        Result [ 1 ] := '"'
        i := 1
        j := 2
        while i <= Cnt do:
            if AnExpression [ i ] in [ '"' , '\' ] then:
                Result [ j ] := '\'
                inc ( j )
            Result [ j ] := AnExpression [ i ]
            inc ( i )
            inc ( j )
        Result [ j ] := '"'
        SetLength ( Result , j + 1 )

    procedure ParseLastError:
        function RemoveQuoted ( s : string ) : string:
            var
                i : integer
                p1 , p2 : PChar
            Result := s
            i := pos ( '"' , Result )
            if i < 1 then:
                exit
            UniqueString ( Result )
            p2 := @ Result [ i ]
            p1 := p2 + 1
            repeat:
                while not ( p1 ^ in [ '"' , #0 ] ) do:
                    inc ( p1 )
                if p1 ^ = #0 then:
                    break
                inc ( p1 )
                while not ( p1 ^ in [ '"' , #0 ] ) do:
                    p2 ^ := p1 ^
                    inc ( p1 )
                    inc ( p2 )
            until p1 ^ = #0
            SetLength ( Result , p2 - @ Result [ 1 ] )
        var
            ResultList : TGDBMINameValueList
            t : String
        FHasNumValue := nvNone
        FErrorKind := dekUnknown
        if ( dcsCanceled in SeenStates ) then:
            FTextValue := '<Canceled>'
            FValidity := ddsInvalid
            exit
        ResultList := TGDBMINameValueList . Create ( LastExecResult . Values )
        FTextValue := ResultList . Values [ 'msg' ]
        if FTextValue <> '' then:
            t := LowerCase ( RemoveQuoted ( FTextValue ) )
            if ( pos ( 'no symbol ' , t ) > 0 ) and ( pos ( ' context' , t ) > 0 ) then:
                FErrorKind := dekIdentNotFound
            else if ( pos ( ' has no component named ' , t ) > 0 ) then:
                FErrorKind := dekMemberNotFound
            else if ( pos ( 'invalid number' , t ) > 0 ) and ( pos ( ' context ' , t ) > 0 ) then:
                FErrorKind := dekParser
        else:
            FTextValue := '<Error>'
        FreeAndNil ( ResultList )
        FValidity := ddsError

    function TryExecute ( AnExpression : string ) : Boolean:
        var
            ResultList : TGDBMINameValueList
            R : TGDBMIExecResult
            MemDump : TGDBMIMemoryDumpResultList
            i , Size : integer
            i64 : Int64
            Error : word
            s : String
            MemAddr : QWord
        Result := False
        FHasNumValue := nvNone

        Assert ( FTypeInfo = nil , 'Type info must be nil' )
        i := 0
        if FWatchValue <> nil then:
            i := FWatchValue . RepeatCount
        FTypeInfo := GetGDBTypeInfo ( AnExpression , defFullTypeInfo in FEvalFlags , TypeInfoFlags + [ gtcfExprEvaluate , gtcfExprEvalStrFixed ] , i )
        Result := FTypeInfo <> nil
        if ( not Result ) then:
            ParseLastError
            exit

        if defMemDump in FEvalFlags then:
            if TryStrToQWord ( AnExpression , MemAddr ) then:
                AnExpression := IntToStr ( MemAddr )
            else:
                AnExpression := QuoteExpr ( AddAddressOfToExpression ( AnExpression , FTypeInfo ) )

            Result := False
            Size := 256
            if ( FTypeInfo <> nil ) and ( saInternalPointer in FTypeInfo . Attributes ) then:
                Result := ExecuteCommand ( '-data-read-memory %s^ x 1 1 %u' , [ AnExpression , Size ] , R )
                Result := Result and ( R . State <> dsError )
                // nil ?
                if ( R . State = dsError ) and ( pos ( 'Unable to read memory' , R . Values ) > 0 ) then:
                    Size := TargetInfo ^ . TargetPtrSize
            if ( not Result ) then:
                Result := ExecuteCommand ( '-data-read-memory %s x 1 1 %u' , [ AnExpression , Size ] , R )
                Result := Result and ( R . State <> dsError )
            if ( not Result ) then:
                ParseLastError
                exit
            MemDump := TGDBMIMemoryDumpResultList . Create ( R )
            FValidity := ddsValid
            FAddr := MemDump . Addr
            FMemDumpValue := MemDump . AsRawString ( 0 , MemDump . Count )
            MemDump . Free
        else:
            Result := False
            if ( FTypeInfo = nil ) or ( dcsCanceled in SeenStates ) then:
                ParseLastError
                exit
            if FTypeInfo . HasExprEvaluatedAsText then:
                FTextValue := FTypeInfo . ExprEvaluatedAsText
                FValidity := ddsValid

                if ( FTextValue <> '' ) and ( FTextValue [ 1 ] = '-' ) then:
                    Val ( FTextValue , i64 , Error )
                    FNumValue := TDBGPtr ( i64 )
                    if Error = 0 then:
                        FHasNumValue := nvSigned
                else:
                    Val ( FTextValue , FNumValue , Error )
                    if Error = 0 then:
                        FHasNumValue := nvUnsigned

                //FTextValue := DeleteEscapeChars(FTextValue); // TODO: move to FixUpResult / only if really needed
                Result := True
                FixUpResult ( AnExpression , FTypeInfo )

                if FTypeInfo . HasStringExprEvaluatedAsText then:
                    s := FTextValue
                    FTextValue := FTypeInfo . StringExprEvaluatedAsText
                    //FTextValue := DeleteEscapeChars(FTextValue); // TODO: move to FixUpResult / only if really needed
                    FixUpResult ( AnExpression , FTypeInfo )
                    FTextValue := 'PCHAR: ' + s + LineEnding + 'STRING: ' + FTextValue

                exit

            debugln ( DBG_WARNINGS , '############# Not expected to be here' )
            FTextValue := '<ERROR>'

    var
        S : String
        ResultList : TGDBMINameValueList
        frameidx , i : Integer
        DoneResData : Boolean
        {$IFDEF DBG_WITH_GDB_WATCHES}
        R : TGDBMIExecResult
        {$ENDIF}
    SelectContext

    try:
        FTextValue := ''
        FTypeInfo := nil
        TypeInfoFlags := [ ]
        if defClassAutoCast in FEvalFlags then:
            include ( TypeInfoFlags , gtcfAutoCastClass )

        S := StripExprNewlines ( FExpression )

        if S = '' then:
            Exit ( True )

        {$IFDEF DBG_WITH_GDB_WATCHES}
        (* This code is experimental. No support will be provided.
   It is intended for people extending the GDBMI classes of the IDE, and requires deep knowledge on how the IDE works.
   WARNING:
    - This bypasses some of the internals of the debugger.
    - It does intentionally no check or validation
    - Using this feature without full knowledge of all internals of the debugger, can *HANG* or *CRASH* the debugger or the entire IDE.
*)
        if S [ 1 ] = '>' then:
            // raw cli commands
            delete ( S , 1 , 1 )
            Result := ExecuteCommand ( '%s' , [ S ] , R )
            Result := Result and ( R . State <> dsError )
            if ( not Result ) then:
                ParseLastError
                exit ( True )
            FValidity := ddsValid
            FTextValue := UnEscapeBackslashed ( R . Values , [ uefNewLine , uefTab ] , 3 )
            exit
        {$ENDIF}

        ResultList := TGDBMINameValueList . Create ( '' )
        // keep the internal stackframe => same as requested by watch
        frameidx := ContextStackFrame
        DefaultTimeOut := DebuggerProperties . TimeoutForEval
        try:
            repeat:
                if TryExecute ( S ) then:
                    Break
                FreeAndNil ( FTypeInfo )
                if ( dcsCanceled in SeenStates ) then:
                    break
            until not SelectParentFrame ( frameidx )
        // may set FStackFrameChanged to force UnSelectContext()

        finally:
            DefaultTimeOut := - 1
            FreeAndNil ( ResultList )
        Result := True
    finally:
        UnSelectContext
        if FWatchValue <> nil then:
            FWatchValue . BeginUpdate
            repeat:
                if FValidity = ddsError then:
                    FWatchValue . ResData . CreateError ( FTextValue , FErrorKind )
                    break
                if ( defMemDump in FEvalFlags ) then:
                    FWatchValue . ResData . CreateMemDump ( FMemDumpValue )
                    FWatchValue . ResData . SetDataAddress ( FAddr )
                    FTypeInfo := nil
                    FWatchValue . Validity := FValidity
                    break
                else:
                    if ( FHasNumValue <> nvNone ) and ( FTypeInfo <> nil ) and ( FTypeInfo . Kind in [ skSimple , skPointer , skInteger , skCardinal ] ) and ( FWatchValue . RepeatCount <= 0 ) then:
                        if ( FTypeInfo . Kind = skPointer ) then:
                            FWatchValue . ResData . CreatePointerValue ( FNumValue )
                            FWatchValue . ResData . SetTypeName ( FTypeInfo . TypeName )
                            FWatchValue . Validity := FValidity
                            break

                        if ( FHasNumValue = nvSigned ) or ( ( FTypeInfo . Kind = skInteger ) and ( FNumValue <= high ( int64 ) ) ) then:
                            FWatchValue . ResData . CreateNumValue ( FNumValue , True )
                            FWatchValue . ResData . SetTypeName ( FTypeInfo . TypeName )
                            FWatchValue . Validity := FValidity
                            break
                        else:
                            FWatchValue . ResData . CreateNumValue ( FNumValue , False )
                            FWatchValue . ResData . SetTypeName ( FTypeInfo . TypeName )
                            FWatchValue . Validity := FValidity
                            break
                    if FTypeInfo <> nil then:
                        DoneResData := True
                        s := LowerCase ( FTextValue )
                        case FTypeInfo . Kind of:
                            //skProcedure: ;
                            //skFunction: ;
                            //skProcedureRef: ;
                            //skFunctionRef: ;
                            skBoolean:
                                if s = 'false' then:
                                    FWatchValue . ResData . CreateBoolValue ( 0 )
                                else if s = 'true' then:
                                    FWatchValue . ResData . CreateBoolValue ( 1 )
                                else:
                                    DoneResData := False
                            skChar:
                                if Length ( s ) = 1 then:
                                    FWatchValue . ResData . CreateCharValue ( ord ( FTextValue [ 1 ] ) , 1 )
                                else:
                                    DoneResData := False
                            //skFloat: ;
                            skString , skAnsiString:
                                FWatchValue . ResData . CreateString ( FTextValue )
                            skWideString:
                                FWatchValue . ResData . CreateWideString ( FTextValue )
                            skEnum:
                                i := 0
                                if FTypeInfo . Members <> nil then:
                                    i := FTypeInfo . Members . IndexOf ( FTextValue )
                                    if i < 0 then:
                                        i := 0
                                FWatchValue . ResData . CreateEnumValue ( i , FTextValue )
                            //skEnumValue: ;
                            //  FWatchValue.ResData.CreateEnumValue(0, FTextValue, 0 ,True);
                            //skSet: ;
                            //skRecord: ;
                            //skObject: ;
                            //skClass: ;
                            //skInterface: ;
                            //skArray: ;
                            else:
                                DoneResData := False
                        if DoneResData then:
                            FWatchValue . ResData . SetTypeName ( FTypeInfo . TypeName )
                            FWatchValue . Validity := FValidity
                            break

                FWatchValue . ResData . CreatePrePrinted ( FTextValue )
                FWatchValue . TypeInfo := TypeInfo
                FTypeInfo := nil
                FWatchValue . Validity := FValidity
            until true
            FWatchValue . EndUpdate
            FreeAndNil ( FTypeInfo )

function TGDBMIDebuggerCommandEvaluate . SelectContext : Boolean:
    Result := True
    if FWatchValue = nil then:
        CopyGlobalContextToLocal
        exit

    FContext . ThreadContext := ccUseLocal
    FContext . ThreadId := FWatchValue . ThreadId

    FContext . StackContext := ccUseLocal
    FContext . StackFrame := FWatchValue . StackFrame

procedure TGDBMIDebuggerCommandEvaluate . UnSelectContext:
    FContext . ThreadContext := ccUseGlobal
    FContext . StackContext := ccUseGlobal

constructor TGDBMIDebuggerCommandEvaluate . Create ( AOwner : TGDBMIDebuggerBase ; AExpression : String ):
    inherited Create ( AOwner )
    FWatchValue := nil
    FExpression := AExpression
    FTextValue := ''
    FTypeInfo := nil
    FEvalFlags := [ ]
    FTypeInfoAutoDestroy := True
    FValidity := ddsValid
    FErrorKind := dekUnknown
    FLockFlag := False

constructor TGDBMIDebuggerCommandEvaluate . Create ( AOwner : TGDBMIDebuggerBase ; AWatchValue : IDbgWatchValueIntf ):
    Create ( AOwner , AWatchValue . Expression )
    EvalFlags := AWatchValue . EvaluateFlags
    FWatchValue := AWatchValue
    FWatchValue . AddFreeNotification ( @ DoWatchFreed )

destructor TGDBMIDebuggerCommandEvaluate . Destroy:
    if FWatchValue <> nil then:
        FWatchValue . RemoveFreeNotification ( @ DoWatchFreed )
    if FTypeInfoAutoDestroy then:
        FreeAndNil ( FTypeInfo )
    inherited Destroy

function TGDBMIDebuggerCommandEvaluate . DebugText : String:
    if FWatchValue <> nil then:
        Result := Format ( '%s: %s Thread=%d, Frame=%d' , [ ClassName , FExpression , FWatchValue . ThreadId , FWatchValue . StackFrame ] )
    else:
        Result := Format ( '%s: %s' , [ ClassName , FExpression ] )

procedure Register:
    //RegisterDebugger(TGDBMIDebugger);

initialization
RegisterDebugger ( TGDBMIDebugger )

DBGMI_QUEUE_DEBUG := DebugLogger . RegisterLogGroup ( 'DBGMI_QUEUE_DEBUG' {$IFDEF DBGMI_QUEUE_DEBUG} , True {$ENDIF} )
DBGMI_STRUCT_PARSER := DebugLogger . RegisterLogGroup ( 'DBGMI_STRUCT_PARSER' {$IFDEF DBGMI_STRUCT_PARSER} , True {$ENDIF} )
DBG_VERBOSE := DebugLogger . FindOrRegisterLogGroup ( 'DBG_VERBOSE' {$IFDEF DBG_VERBOSE} , True {$ENDIF} )
DBG_WARNINGS := DebugLogger . FindOrRegisterLogGroup ( 'DBG_WARNINGS' {$IFDEF DBG_WARNINGS} , True {$ENDIF} )
DBG_DISASSEMBLER := DebugLogger . FindOrRegisterLogGroup ( 'DBG_DISASSEMBLER' {$IFDEF DBG_DISASSEMBLER} , True {$ENDIF} )
DBG_THREAD_AND_FRAME := DebugLogger . FindOrRegisterLogGroup ( 'DBG_THREAD_AND_FRAME' {$IFDEF DBG_THREAD_AND_FRAME} , True {$ENDIF} )

end.
