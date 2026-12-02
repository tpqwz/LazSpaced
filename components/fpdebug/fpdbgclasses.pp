{ $Id$ }
{
 ---------------------------------------------------------------------------
 fpdbgclasses.pp  -  Native freepascal debugger
 ---------------------------------------------------------------------------

 This unit contains debugger classes for a native freepascal debugger

 ---------------------------------------------------------------------------

 @created(Mon Apr 10th WET 2006)
 @lastmod($Date$)
 @author(Marc Weustink <marc@@dommelstein.nl>)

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
unit FpDbgClasses
{$mode objfpc}
{$H+}
{$Interfaces CORBA}
{$ModeSwitch advancedrecords }
{$ModeSwitch typehelpers }
{$TYPEDADDRESS on}
{$IFDEF INLINE_OFF}
{$INLINE OFF}
{$ENDIF}
{$IF FPC_Fullversion=30202}
{$Optimization NOPEEPHOLE}
{$ENDIF}

interface

uses Classes , SysUtils , Maps , FpDbgUtil , FpDbgLoader , FpDbgInfo , FpdMemoryTools , {$ifdef FORCE_LAZLOGGER_DUMMY} LazLoggerDummy {$else} LazLoggerBase {$endif} , LazClasses , LazFileUtils , DbgIntfBaseTypes , fgl , DbgIntfDebuggerBase , fpDbgSymTableContext , FpDbgCommon , FpErrorMessages , FpDbgDwarfCFI , LazDebuggerIntf

type
    TFPDEvent = ( deNone , deExitProcess , deCreateProcess , deLoadLibrary , deUnloadLibrary , deFinishedStep , deBreakpoint , deHardCodedBreakpoint , deException , deInternalContinue , deDetachFromProcess , deFailed )
    TFPDCompareStepInfo = ( dcsiNewLine , dcsiSameLine , dcsiNoLineInfo , dcsiZeroLine )

    TFpHandleUserDebugEvent = ( udeReRaiseWin32ThreadNameException , udeReRaiseExternalWatchPoint , udeKeepExternalWatchPointData )
    TFpHandleUserDebugEvents = set of TFpHandleUserDebugEvent

    TGDbgRegisterValueList = specialize TFPGObjectList < TDbgRegisterValue >

    { TDbgRegisterValueList }

    TDbgRegisterValueList = class ( TGDbgRegisterValueList ):
        private
        FPreviousRegisterValueList : TDbgRegisterValueList

        function GetDbgRegister ( AName : string ) : TDbgRegisterValue
        function GetDbgRegisterAutoCreate ( const AName : string ) : TDbgRegisterValue
        function GetDbgRegisterCreate ( AName : string ) : TDbgRegisterValue
        function GetIsModified ( AReg : TDbgRegisterValue ) : boolean
        public
        procedure Assign ( ASource : TDbgRegisterValueList )
        property DbgRegisterAutoCreate [ AName : string ] : TDbgRegisterValue read GetDbgRegisterAutoCreate
        property DbgRegisterCreate [ AName : string ] : TDbgRegisterValue read GetDbgRegisterCreate
        function FindRegisterByDwarfIndex ( AnIdx : cardinal ) : TDbgRegisterValue
        function FindRegisterByName ( AnName : String ) : TDbgRegisterValue
        property IsModified [ AReg : TDbgRegisterValue ] : boolean read GetIsModified

    { TDbgCallstackEntry }
    TDbgThread = class
    TFPDThreadArray = array of TDbgThread
    TDbgInstance = class
    TDbgLibrary = class
    TOSDbgClasses = class
    TDbgAsmInstruction = class

    TDbgCallstackEntry = class:
        private
        FAnAddress : TDBGPtr
        FAutoFillRegisters : boolean
        FContext : TFpDbgSimpleLocationContext
        FFrameAdress : TDBGPtr
        FThread : TDbgThread
        FIsSymbolResolved : boolean
        FSymbol : TFpSymbol
        FOrigProcSymbol : TFpSymbol
        FRegisterValueList : TDbgRegisterValueList
        FIndex : integer
        function GetContext : TFpDbgSimpleLocationContext
        function GetFunctionName : string
        function GetOrigProcSymbol : TFpSymbol
        function GetProcSymbol : TFpSymbol
        function GetLine : integer
        function GetRegisterValueList : TDbgRegisterValueList
        function GetSourceFile : string
        function GetSrcClassName : string
        procedure SetContext ( AValue : TFpDbgSimpleLocationContext )
        public
        constructor create ( AThread : TDbgThread ; AnIndex : integer ; AFrameAddress , AnAddress : TDBGPtr )
        destructor Destroy; override;
        property AnAddress : TDBGPtr read FAnAddress
        property FrameAdress : TDBGPtr read FFrameAdress
        property SourceFile : string read GetSourceFile
        property FunctionName : string read GetFunctionName
        property SrcClassName : string read GetSrcClassName
        property Line : integer read GetLine
        property RegisterValueList : TDbgRegisterValueList read GetRegisterValueList
        property ProcSymbol : TFpSymbol read GetProcSymbol
        property OrigProcSymbol : TFpSymbol read GetOrigProcSymbol
        property Index : integer read FIndex
        property AutoFillRegisters : boolean read FAutoFillRegisters write FAutoFillRegisters
        property Context : TFpDbgSimpleLocationContext read GetContext write SetContext

    { TDbgCallstackEntryList }

    TDbgCallstackEntryList = class ( specialize TFPGObjectList < TDbgCallstackEntry > ):
        private
        FHasReadAllAvailableFrames : boolean
        protected
        public
        procedure SetHasReadAllAvailableFrames
        procedure Clear
        property HasReadAllAvailableFrames : boolean read FHasReadAllAvailableFrames

    TDbgProcess = class
    TFpWatchPointData = class

    { TDbgMemReader }

    TDbgMemReader = class ( TFpDbgMemReaderBase ):
        protected
        function GetDbgProcess : TDbgProcess; virtual; abstract;
        function GetDbgThread ( AContext : TFpDbgLocationContext ) : TDbgThread; virtual;
        public
        function ReadMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ) : Boolean; override; overload;
        function ReadMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ; out ABytesRead : Cardinal ) : Boolean; override; overload;
        function ReadMemoryEx ( AnAddress , AnAddressSpace : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ) : Boolean; override;
        function WriteMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ; ASource : Pointer ) : Boolean; override; overload;
        function ReadRegister ( ARegNum : Cardinal ; out AValue : TDbgPtr ; AContext : TFpDbgLocationContext ) : Boolean; override;
        function RegisterSize ( ARegNum : Cardinal ) : Integer; override;
        function RegisterNumber ( ARegName : String ; out ARegNum : Cardinal ) : Boolean; override;
        function GetRegister ( const ARegNum : Cardinal ; AContext : TFpDbgLocationContext ) : TDbgRegisterValue; override;
        function WriteRegister ( ARegNum : Cardinal ; const AValue : TDbgPtr ; AContext : TFpDbgLocationContext ) : Boolean; override;

    { TDbgStackFrameInfo
    This can be overridden by each OS dependen class. Or it could be gotten from the Disassemble, if it is CPU specific
    This default assumes an Intel like stack, with StackPointer and FrameBase.
    This default assumes the stack grows by decreasing addresses.
  }

    TDbgStackFrameInfo = class:
        private
        FThread : TDbgThread
        FHasSteppedOut : Boolean
        protected
        FStoredStackFrame , FStoredStackPointer : TDBGPtr

        procedure DoCheckNextInstruction ( ANextInstruction : TDbgAsmInstruction ; NextIsSingleStep : Boolean ); virtual;
        function CalculateHasSteppedOut : Boolean; virtual;
        property Thread : TDbgThread read FThread
        public
        constructor Create ( AThread : TDbgThread )
        procedure CheckNextInstruction ( ANextInstruction : TDbgAsmInstruction ; NextIsSingleStep : Boolean ); inline;
        function HasSteppedOut : Boolean; inline;
        // only for FpLldbDebugger
        procedure FlagAsSteppedOut; inline;
        property StoredStackFrame : TDBGPtr read FStoredStackFrame

    // this is the End Of Stack
    // Got a frame, but may be wrong
    TTDbgStackUnwindResult = ( suSuccess , suFailed , suFailedAtEOS , suGuessed )

    { TDbgStackUnwinder }

    TDbgStackUnwinder = class:
        public
        // FrameBasePointer is optional
        procedure InitForThread ( AThread : TDbgThread ); virtual; abstract;
        procedure GetTopFrame ( out CodePointer , StackPointer , FrameBasePointer : TDBGPtr ; out ANewFrame : TDbgCallstackEntry ); virtual; abstract;
        // AFrameIndex: The frame-index to be read. Starts at 1 (since 0 is top-lever, and handled by GetTopFrame)
        procedure InitForFrame ( ACurrentFrame : TDbgCallstackEntry ; out CodePointer , StackPointer , FrameBasePointer : TDBGPtr ); virtual; abstract;
        // nil for top frame
        function Unwind ( AFrameIndex : integer ; var CodePointer , StackPointer , FrameBasePointer : TDBGPtr ; ACurrentFrame : TDbgCallstackEntry ; out ANewFrame : TDbgCallstackEntry ) : TTDbgStackUnwindResult; virtual; abstract;

    { TDbgStackUnwinderEx }

    TDbgStackUnwinderEx = class ( TDbgStackUnwinder ):
        private
        FThread : TDbgThread
        FProcess : TDbgProcess
        protected
        property Thread : TDbgThread read FThread
        property Process : TDbgProcess read FProcess
        public
        constructor Create ( AProcess : TDbgProcess )
        procedure InitForThread ( AThread : TDbgThread ); override;
        procedure InitForFrame ( ACurrentFrame : TDbgCallstackEntry ; out CodePointer , StackPointer , FrameBasePointer : TDBGPtr ); override;
        procedure GetTopFrame ( out CodePointer , StackPointer , FrameBasePointer : TDBGPtr ; out ANewFrame : TDbgCallstackEntry ); override;

    { TDbgStackUnwinderX86Base }
    // Avoid circular unit refs

    TDbgStackUnwinderX86Base = class ( TDbgStackUnwinderEx ):
        private
        FAddressSize : Integer
        protected
        FDwarfNumIP , FDwarfNumBP , FDwarfNumSP : integer
        FNameIP , FNameBP , FNameSP : String
        property AddressSize : Integer read FAddressSize
        public
        constructor Create ( AProcess : TDbgProcess )
        procedure InitForFrame ( ACurrentFrame : TDbgCallstackEntry ; out CodePointer , StackPointer , FrameBasePointer : TDBGPtr ); override;

    { TDbgThread }
    TFpInternalBreakpoint = class
    TFpInternalWatchpoint = class

    TDbgThread = class ( TObject ):
        private
        FNextIsSingleStep : boolean
        FNum : Integer
        FProcess : TDbgProcess
        FID : Integer
        FHandle : THandle
        {, rbFoundAndDec}
        FStoredBreakpointInfoState : ( rbUnknown , rbNone , rbFound )
        FStoredBreakpointInfoAddress : TDBGPtr
        FPausedAtHardcodeBreakPoint : Boolean
        FSuspendCount : Integer
        FSymbolAtCurrentInstructionPtr : TFpSymbol
        FNoSymbolAtCurrentInstructionPtr : Boolean

        function GetRegisterValueList : TDbgRegisterValueList
        protected
        FCallStackEntryList : TDbgCallstackEntryList
        FRegisterValueListValid : boolean
        FRegisterValueList , FPreviousRegisterValueList : TDbgRegisterValueList
        FStoreStepSrcFilename , FStoreStepFuncName : string
        FStoreStepStartAddr , FStoreStepEndAddr : TDBGPtr
        FStoreStepSrcLineNo : integer
        FStoreStepFuncAddr : TDBGPtr
        FStackBeforeAlloc : TDBGPtr
        FHitExternalWatchPoint : boolean
        // a WatchPoint was triggered that was never requested by FpDebug (probably set be the user code)

        procedure StoreHasBreakpointInfoForAddress ( AnAddr : TDBGPtr ); inline;
        procedure ClearHasBreakpointInfoForAddressMismatch ( AKeepOnlyForAddr : TDBGPtr ); inline;
        procedure ClearHasBreakpointInfoForAddress; inline;
        function HasBreakpointInfoForAddressMismatch ( AnAddr : TDBGPtr ) : boolean; inline;
        procedure LoadRegisterValues; virtual;
        property Process : TDbgProcess read FProcess
        function ResetInstructionPointerAfterBreakpoint : boolean; virtual; abstract;
        procedure DoBeforeBreakLocationMapChange
        // A new location added / or a location removed => memory will change
        procedure ValidateRemovedBreakPointInfo
        (* The "HasBreakpointInfoForAddress" is used if a breakpoint was hit,
       and removed while some DbgThread may still need to know it was there.
       The address of interest is therefore where the breakpoint is.
       Depending on the architecture the IP has to be adjusted.
    *)
        function GetName : String; virtual;
        function GetInstructionPointerForHasBreakpointInfoForAddress : TDBGPtr; virtual;
        public
        constructor Create ( const AProcess : TDbgProcess ; const AID : Integer ; const AHandle : THandle ); virtual;
        procedure DoBeforeProcessLoop
        function HasInsertedBreakInstructionAtLocation ( const ALocation : TDBGPtr ) : Boolean
        // include removed breakpoints that (may have) already triggered
        (* CheckAndResetInstructionPointerAfterBreakpoint
       This will check if the last instruction was a breakpoint (int3).
       It must ONLY be called, if the signal indicated that it should have been.
       Since the previous IP is not known, this assumes the length of the
         previous asm statement to be the same as the length of int3.
       If a longer command would end in the signature of int3, then this would
         detect the int3 (false positive)
    *)
        procedure CheckAndResetInstructionPointerAfterBreakpoint
        function CheckForHardcodeBreakPoint ( AnAddr : TDBGPtr ) : boolean
        procedure BeforeContinue; virtual;
        procedure ApplyWatchPoints ( AWatchPointData : TFpWatchPointData ); virtual;
        // This function changes the value of a register in the debugee.
        function DetectHardwareWatchpoint : TFpInternalWatchpoint; virtual;
        procedure SetRegisterValue ( AName : string ; AValue : QWord ); virtual; abstract;
        function GetInstructionPointerRegisterValue : TDbgPtr; virtual; abstract;
        // maybe replaces GetInstructionPointerForHasBreakpointInfoForAddress
        function GetAdjustedInstructionPointerRegisterValue : TDbgPtr; virtual;
        function GetStackBasePointerRegisterValue : TDbgPtr; virtual; abstract;
        function GetStackPointerRegisterValue : TDbgPtr; virtual; abstract;
        procedure SetStackPointerRegisterValue ( AValue : TDbgPtr ); virtual; abstract;
        procedure SetInstructionPointerRegisterValue ( AValue : TDbgPtr ); virtual; abstract;
        function GetCurrentStackFrameInfo : TDbgStackFrameInfo; virtual;
        function GetSymbolAtCurrentInstructionPtr : TFpSymbol

        function AllocStackMem ( ASize : Integer ) : TDbgPtr; virtual;
        procedure RestoreStackMem

        function GetStackUnwinder : TDbgStackUnwinder; virtual; abstract;
        procedure PrepareCallStackEntryList ( AFrameRequired : Integer = - 1 ); virtual;
        function FindCallStackEntryByBasePointer ( AFrameBasePointer : TDBGPtr ; AMaxFrameToSearch : Integer ; AStartFrame : integer = 0 ) : Integer
        //virtual;
        function FindCallStackEntryByInstructionPointer ( AInstructionPointer : TDBGPtr ; AMaxFrameToSearch : Integer ; AStartFrame : integer = 0 ) : Integer
        //virtual;
        procedure ClearCallStack
        // Use these functions to 'save' the value of all registers, and to reset
        // them to their original values. (Used to be able to restore the original
        // situation after calling functions inside the debugee)
        procedure StoreRegisters; virtual; abstract;
        // It could be that an signal led to an exception, and that this
        // signal is stored to be send to the debuggee again upon continuation.
        // Use ClearExceptionSignal to remove/eat this signal.
        procedure RestoreRegisters; virtual; abstract;
        procedure ClearExceptionSignal; virtual;
        procedure IncSuspendCount
        procedure DecSuspendCount
        property SuspendCount : Integer read FSuspendCount

        destructor Destroy; override;
        function CompareStepInfo ( AnAddr : TDBGPtr = 0 ; ASubLine : Boolean = False ) : TFPDCompareStepInfo
        function IsAtStartOfLine : boolean
        function StoreStepInfo ( AnAddr : TDBGPtr = 0 ) : boolean
        property ID : Integer read FID
        property Num : Integer read FNum
        property Handle : THandle read FHandle
        property Name : String read GetName
        property NextIsSingleStep : boolean read FNextIsSingleStep write FNextIsSingleStep
        property RegisterValueList : TDbgRegisterValueList read GetRegisterValueList
        property CallStackEntryList : TDbgCallstackEntryList read FCallStackEntryList
        property StoreStepFuncName : String read FStoreStepFuncName
        property StoreStepFuncAddr : TDBGPtr read FStoreStepFuncAddr
        property PausedAtHardcodeBreakPoint : Boolean read FPausedAtHardcodeBreakPoint
    TDbgThreadClass = class of TDbgThread

    { TThreadMapUnLockedEnumerator }

    TThreadMapUnLockedEnumerator = class ( TMapIterator ):
        private
        FDoneFirst : Boolean
        function GetCurrent : TDbgThread
        public
        function MoveNext : Boolean
        property Current : TDbgThread read GetCurrent

    { TThreadMapEnumerator }

    TThreadMapEnumerator = class ( TLockedMapIterator ):
        private
        FDoneFirst : Boolean
        function GetCurrent : TDbgThread
        public
        function MoveNext : Boolean
        property Current : TDbgThread read GetCurrent

    { TThreadMap }

    TThreadMap = class ( TMap ):
        private
        FNumCounter : integer
        public
        function GetEnumerator : TThreadMapEnumerator
        procedure Add ( const AId , AData ); reintroduce;

    // Simple array to pass a list of multiple libraries in a parameter. Does
    // not own or do anything other with the libraries.
    TDbgLibraryArr = array of TDbgLibrary

    { TLibraryMapEnumerator }

    TLibraryMapEnumerator = class ( TMapIterator ):
        private
        FDoneFirst : Boolean
        function GetCurrent : TDbgLibrary
        public
        function MoveNext : Boolean
        property Current : TDbgLibrary read GetCurrent

    { TLibraryMap }

    TLibraryMap = class ( TMap ):
        private
        FLibrariesAdded : TDbgLibraryArr
        FLibrariesRemoved : TDbgLibraryArr
        public
        function GetEnumerator : TLibraryMapEnumerator
        procedure Add ( const AId , AData )
        function Delete ( const AId ) : Boolean
        function GetLib ( const AHandle : THandle ; out ALib : TDbgLibrary ) : Boolean
        function GetLib ( const AName : String ; out ALib : TDbgLibrary ; IsFullName : Boolean = True ) : Boolean
        procedure ClearAddedAndRemovedLibraries
        property LibrariesAdded : TDbgLibraryArr read FLibrariesAdded

    TFpInternalBreakpointArray = array of TFpInternalBreakpoint
    PTFpInternalBreakpoint = ^ TFpInternalBreakpoint
    TFpBreakPointTargetHandler = class
    TFpBreakPointTargetHandlerData = record:
    PFpBreakPointTargetHandlerDataPointer = ^ TFpBreakPointTargetHandlerData

    { TFpBreakPointMap }

    TFpBreakPointMap = class ( TMap ):
        strict protected
        type
            { TFpBreakPointMapEntry }
            TFpBreakPointMapEntry = record:
                InternalBreakPoint : Pointer
                // TFpInternalBreakpoint or TFpInternalBreakpointArray
                IsBreakList : ByteBool
                ErrorSetting : ByteBool
                TargetHandlerData : TFpBreakPointTargetHandlerData
                // must be last
                function Count : integer; inline;
                function ListPtr : PTFpInternalBreakpoint; inline;
                procedure Clear; inline;
                procedure Add ( ABrk : TFpInternalBreakpoint ); inline;
                function IndexOf ( ABrk : TFpInternalBreakpoint ) : integer; inline;
                procedure Delete ( AnIndex : integer ); inline;
            PFpBreakPointMapEntry = ^ TFpBreakPointMapEntry

        public
        type
            { TFpBreakPointMapEnumerationData }
            TFpBreakPointMapEnumerationData = record:
                Location : TDBGPtr
                MapDataPtr : PFpBreakPointMapEntry
                TargetHandlerDataPtr : PFpBreakPointTargetHandlerDataPointer

            { TFpBreakPointMapEnumerator }
            TFpBreakPointMapEnumerator = class ( TMapIterator ):
                private
                FDoneFirst : Boolean
                function GetCurrent : TFpBreakPointMapEnumerationData
                public
                function MoveNext : Boolean
                property Current : TFpBreakPointMapEnumerationData read GetCurrent

        strict private
        FProcess : TDbgProcess
        FTargetHandler : TFpBreakPointTargetHandler
        FDataSize : integer
        FTmpDataPtr : PFpBreakPointMapEntry
        strict protected
        property Process : TDbgProcess read FProcess
        property TargetHandler : TFpBreakPointTargetHandler read FTargetHandler
        public
        constructor Create ( AProcess : TDbgProcess ; ATargetHandler : TFpBreakPointTargetHandler )
        destructor Destroy; override;
        procedure Clear; reintroduce;
        procedure AddLocation ( const ALocation : TDBGPtr ; const AnInternalBreak : TFpInternalBreakpoint ; AnIgnoreIfExists : Boolean = True ; AForceRetrySetting : Boolean = False )
        procedure RemoveLocation ( const ALocation : TDBGPtr ; const AnInternalBreak : TFpInternalBreakpoint )
        function HasInsertedBreakInstructionAtLocation ( const ALocation : TDBGPtr ) : Boolean
        function GetInternalBreaksAtLocation ( const ALocation : TDBGPtr ) : TFpInternalBreakpointArray

        function GetDataPtr ( const AId ) : PFpBreakPointMapEntry; reintroduce; inline;
        function GetTargetDataPtr ( const AId ) : PFpBreakPointTargetHandlerDataPointer

        function GetEnumerator : TFpBreakPointMapEnumerator

    { TFpBreakPointTargetHandler }

    TFpBreakPointTargetHandler = class abstract:
        protected
        class var
        DBG__VERBOSE , DBG__WARNINGS , DBG__BREAKPOINTS : PLazLoggerLogGroup
        strict private
        FProcess : TDbgProcess
        FBreakMap : TFpBreakPointMap
        protected
        property Process : TDbgProcess read FProcess
        property BreakMap : TFpBreakPointMap read FBreakMap write FBreakMap
        public
        constructor Create ( AProcess : TDbgProcess )
        function GetDataSize : integer; virtual; abstract;
        function InsertBreakInstructionCode ( const ALocation : TDBGPtr ; const AnInternalBreak : TFpInternalBreakpoint ; AnEntry : PFpBreakPointTargetHandlerDataPointer ) : boolean; virtual; abstract;
        // When the debugger modifies the debuggee's code, it might be that the
        // original value underneeth the breakpoint has to be changed. This function
        // makes this possible.
        procedure RemoveBreakInstructionCode ( const ALocation : TDBGPtr ; const AnInternalBreak : TFpInternalBreakpoint ; AnEntry : PFpBreakPointTargetHandlerDataPointer ); virtual; abstract;
        procedure UpdateMapForNewTargetCode ( const AAdress : TDbgPtr ; const ASize : Cardinal ; const AData ); virtual; abstract;
        // IsHardcodeBreakPointInCode checks even if no TFpInternalBreakpoint is set at the location
        function IsHardcodeBreakPoint ( const ALocation : TDBGPtr ) : Boolean; virtual; abstract;
        function IsHardcodeBreakPointInCode ( const ALocation : TDBGPtr ) : Boolean; virtual; abstract;
        procedure TempRemoveBreakInstructionCode ( const ALocation : TDBGPtr ); virtual; abstract;
        procedure RestoreTempBreakInstructionCodes; virtual; abstract;
        procedure MaskBreakpointsInReadData ( const AAdress : TDbgPtr ; const ASize : Cardinal ; var AData ); virtual; abstract;

    { TGenericBreakPointTargetHandler }

    generic TGenericBreakPointTargetHandler < _BRK_STORE , _BREAK > = class ( TFpBreakPointTargetHandler ):
        strict protected
        type
            { TInternalBreakLocationEntry }
            TInternalBreakLocationEntry = packed record:
                OrigValue : _BRK_STORE
            PInternalBreakLocationEntry = ^ TInternalBreakLocationEntry
            P_BRK_STORE = ^ _BRK_STORE

        private
        FTmpRemovedBreaks : array of TDBGPtr

        strict protected
        function HPtr ( Src : PFpBreakPointTargetHandlerDataPointer ) : PInternalBreakLocationEntry; inline;
        function GetOrigValueAtLocation ( const ALocation : TDBGPtr ) : _BRK_STORE
        // returns break instruction, if there is no break at this location
        procedure AdaptOriginalValueAtLocation ( const ALocation : TDBGPtr ; const NewOrigValue : _BRK_STORE )

        // Default implementation is to write break instruction to memory
        function DoInsertBreakInstructionCode ( const ALocation : TDBGPtr ; out OrigValue : _BRK_STORE ; AMakeTempRemoved : Boolean ) : Boolean; virtual;
        function DoRemoveBreakInstructionCode ( const ALocation : TDBGPtr ; const OrigValue : _BRK_STORE ) : Boolean; virtual;
        public
        function GetDataSize : integer; override;
        function InsertBreakInstructionCode ( const ALocation : TDBGPtr ; const AnInternalBreak : TFpInternalBreakpoint ; AnEntry : PFpBreakPointTargetHandlerDataPointer ) : boolean; override;
        // When the debugger modifies the debuggee's code, it might be that the
        // original value underneeth the breakpoint has to be changed. This function
        // makes this possible.
        procedure RemoveBreakInstructionCode ( const ALocation : TDBGPtr ; const AnInternalBreak : TFpInternalBreakpoint ; AnEntry : PFpBreakPointTargetHandlerDataPointer ); override;
        procedure UpdateMapForNewTargetCode ( const AAdress : TDbgPtr ; const ASize : Cardinal ; const AData ); override;
        function IsHardcodeBreakPoint ( const ALocation : TDBGPtr ) : Boolean; override;
        function IsHardcodeBreakPointInCode ( const ALocation : TDBGPtr ) : Boolean; override;
        procedure TempRemoveBreakInstructionCode ( const ALocation : TDBGPtr ); override;
        procedure RestoreTempBreakInstructionCodes; override;
        procedure MaskBreakpointsInReadData ( const AAdress : TDbgPtr ; const ASize : Cardinal ; var AData ); override;

    TFpDbgBreakpoint = interface
    TFpDbgBreakpointBase = class

    TFpDbgBreakpointState = ( bksUnknown , bksOk , bksFailed , bksPending )
    TFpDbgBreakpointStateChangeEvent = procedure ( Sender : TFpDbgBreakpoint ; ANewState : TFpDbgBreakpointState ) of object
    TFpDbgBreakpointCheckHitEvent = procedure ( Sender : TFpDbgBreakpoint ; AThread : TDbgThread ; var AIsValidHit : Boolean ) of object

    TFpDbgBreakpoint = interface:
        [ '{B044A854-79AE-4289-B905-9A4E6D19FA0A}' ] function __FpDbgBrk : TFpDbgBreakpointBase
        function GetState : TFpDbgBreakpointState; virtual;
        function GetEnabled : boolean
        procedure SetEnabled ( AValue : boolean )
        function GetCondition : String
        function GetOn_Thread_StateChange : TFpDbgBreakpointStateChangeEvent
        procedure SetOn_Thread_StateChange ( AValue : TFpDbgBreakpointStateChangeEvent )
        function GetOn_Thread_CheckHit : TFpDbgBreakpointCheckHitEvent
        procedure SetOn_Thread_CheckHit ( AValue : TFpDbgBreakpointCheckHitEvent )
        function GetOwnerData : Pointer
        procedure SetOwnerData ( AValue : Pointer )
        procedure SetFreeByDbgProcess ( AValue : Boolean ); virtual;
        procedure SetAutoDisable
        procedure SetAutoDestroy
        procedure SetAutoUpdateCondition ( ANewCondition : String )

        procedure Free
        procedure SetBreak
        procedure ResetBreak
        procedure AddAddress ( const ALocation : TDBGPtr )
        procedure RemoveAddress ( const ALocation : TDBGPtr )
        procedure RemoveAllAddresses
        function HasLocation ( const ALocation : TDBGPtr ) : Boolean
        procedure SetCondition ( ANewCondition : String )

        property State : TFpDbgBreakpointState read GetState
        property Enabled : boolean read GetEnabled write SetEnabled
        property Condition : String read GetCondition write SetCondition
        property FreeByDbgProcess : Boolean write SetFreeByDbgProcess
        // Event runs in dbg-thread
        property On_Thread_StateChange : TFpDbgBreakpointStateChangeEvent read GetOn_Thread_StateChange write SetOn_Thread_StateChange
        // Event runs in dbg-thread, when the breakpoint is hit and its Condition
        // (if any) passed. Set AIsValidHit to False to ignore the hit for this
        // breakpoint; the process still pauses if another breakpoint at the same
        // address admits it.
        property On_Thread_CheckHit : TFpDbgBreakpointCheckHitEvent read GetOn_Thread_CheckHit write SetOn_Thread_CheckHit
        // For the owner of the breakpoint. Never read, written, copied or freed by
        // FpDebug, and not cleared when the breakpoint is removed or destroyed.
        property OwnerData : Pointer read GetOwnerData write SetOwnerData

    { TFpDbgBreakpointBase }

    TFpDbgBreakpointBase = class ( TObject , TFpDbgBreakpoint ):
        protected
        type
            TFpBreakUpdateFlag = ( bufDisable , bufDestroy , bufNewCondition )
            TFpBreakUpdateFlags = set of TFpBreakUpdateFlag
        strict private
        FProcess : TDbgProcess
        private
        FUpdateFlags : TFpBreakUpdateFlags
        // managed by update-list inside lock
        FNewCondition : String

        FFreeByDbgProcess : Boolean
        FEnabled : boolean
        FCondition : String
        FOn_Thread_StateChange : TFpDbgBreakpointStateChangeEvent
        FOn_Thread_CheckHit : TFpDbgBreakpointCheckHitEvent
        FOwnerData : Pointer

        function GetOn_Thread_StateChange : TFpDbgBreakpointStateChangeEvent
        procedure SetOn_Thread_StateChange ( AValue : TFpDbgBreakpointStateChangeEvent )
        function GetOn_Thread_CheckHit : TFpDbgBreakpointCheckHitEvent
        procedure SetOn_Thread_CheckHit ( AValue : TFpDbgBreakpointCheckHitEvent )
        function GetOwnerData : Pointer
        procedure SetOwnerData ( AValue : Pointer )
        function __FpDbgBrk : TFpDbgBreakpointBase
        function GetEnabled : boolean
        function GetCondition : String
        procedure SetProcessToNil
        protected
        procedure ProcessAutoUpdate
        procedure SetFreeByDbgProcess ( AValue : Boolean ); virtual;
        procedure SetEnabled ( AValue : boolean )
        function GetState : TFpDbgBreakpointState; virtual;
        procedure UpdateForLibraryLoaded ( ALib : TDbgLibrary ); virtual;
        procedure UpdateForLibraryUnloaded ( ALib : TDbgLibrary ); virtual;
        property Process : TDbgProcess read FProcess
        public
        // Actions that will happen the next time the loop does an event, or pauses
        procedure SetAutoDisable
        procedure SetAutoDestroy
        procedure SetAutoUpdateCondition ( ANewCondition : String )
        public
        constructor Create ( const AProcess : TDbgProcess ); virtual;
        destructor Destroy; override;
        function IsValidHit ( AThread : TDbgThread ) : Boolean; virtual;
        // A breakpoint could also be inside/part of a library.
        function HasLocation ( const ALocation : TDBGPtr ) : Boolean; virtual; abstract;
        procedure AddAddress ( const ALocation : TDBGPtr ); virtual; abstract;
        procedure RemoveAddress ( const ALocation : TDBGPtr ); virtual; abstract;
        procedure RemoveAllAddresses; virtual; abstract;
        procedure SetBreak; virtual; abstract;
        procedure ResetBreak; virtual; abstract;
        procedure SetCondition ( ANewCondition : String )

        // FreeByDbgProcess: The breakpoint will be freed by TDbgProcess.Destroy
        // If the breakpoint does not have a process, it will be destroyed immediately
        property FreeByDbgProcess : Boolean read FFreeByDbgProcess write SetFreeByDbgProcess
        property Enabled : boolean read FEnabled write SetEnabled
        property Condition : String read GetCondition write SetCondition
        property State : TFpDbgBreakpointState read GetState
        // Event runs in dbg-thread
        property On_Thread_StateChange : TFpDbgBreakpointStateChangeEvent read FOn_Thread_StateChange write FOn_Thread_StateChange
        // Documented on TFpDbgBreakpoint
        property On_Thread_CheckHit : TFpDbgBreakpointCheckHitEvent read FOn_Thread_CheckHit write FOn_Thread_CheckHit
        property OwnerData : Pointer read FOwnerData write FOwnerData

    TFpInternalBreakpointList = specialize TFPGObjectList < TFpDbgBreakpointBase >

    { TFpInternalBreakpointUpdateList }

    TFpInternalBreakpointUpdateList = class:
        strict private
        FLock : TFpDbgSpinLock
        FList : TFpInternalBreakpointList
        public
        constructor Create
        destructor Destroy; override;
        procedure SetProcessToNil ( ABreakPoint : TFpDbgBreakpointBase ; var TheProcessField : TDbgProcess )
        function Add ( ABreakPoint : TFpDbgBreakpointBase ; AFlags : TFpDbgBreakpointBase . TFpBreakUpdateFlags ) : boolean
        function AddForCondition ( ABreakPoint : TFpDbgBreakpointBase ; ACond : String ) : boolean
        function Remove ( ABreakPoint : TFpDbgBreakpointBase ) : boolean
        procedure RunUpdates

    { TFpInternalBreakpoint }

    TFpInternalBreakpoint = class ( TFpDbgBreakpointBase ):
        private
        FLocation : TDBGPtrArray
        FInternal : Boolean
        FState : TFpDbgBreakpointState
        FErrorSettingCount : integer
        FUpdateStateLock : integer
        FNeedUpdateState : boolean
        protected
        procedure BeginUpdate
        procedure EndUpdate
        procedure TriggerUpdateState
        procedure AddErrorSetting ( ALocation : TDBGPtr )
        procedure RemoveErrorSetting ( ALocation : TDBGPtr )
        function GetState : TFpDbgBreakpointState; override;
        procedure SetState ( AState : TFpDbgBreakpointState )
        procedure UpdateState; virtual;
        procedure UpdateForLibraryUnloaded ( ALib : TDbgLibrary ); override;
        property Location : TDBGPtrArray read FLocation
        public
        constructor Create ( const AProcess : TDbgProcess ; const ALocation : TDBGPtrArray ; AnEnabled : Boolean ); virtual;
        destructor Destroy; override;
        function HasLocation ( const ALocation : TDBGPtr ) : Boolean; override;
        procedure AddAddress ( const ALocation : TDBGPtr ); override;
        procedure AddAddress ( const ALocations : TDBGPtrArray )
        procedure RemoveAddress ( const ALocation : TDBGPtr ); override;
        procedure RemoveAllAddresses; override;
        procedure SetBreak; override;
        procedure ResetBreak; override;

    { TFpInternalBreakpointAtAddress }

    // single address ONLY
    TFpInternalBreakpointAtAddress = class ( TFpInternalBreakpoint ):
        private
        FRemovedLoc : TDBGPtrArray
        protected
        procedure UpdateState; override;
        procedure UpdateForLibraryLoaded ( ALib : TDbgLibrary ); override;
        // Don't remove from location list
        procedure UpdateForLibraryUnloaded ( ALib : TDbgLibrary ); override;
        public
        destructor Destroy; override;

    { TFpInternalBreakpointAtSymbol }

    TFpInternalBreakpointAtSymbol = class ( TFpInternalBreakpoint ):
        private
        FFuncName : String
        FSymInstance : TDbgInstance
        FSearchFlags : TFpProcSearchFlags
        protected
        procedure UpdateState; override;
        procedure UpdateForLibraryLoaded ( ALib : TDbgLibrary ); override;
        public
        constructor Create ( const AProcess : TDbgProcess ; const AFuncName : String ; AnEnabled : Boolean ; ASymInstance : TDbgInstance = nil ; AFlags : TFpProcSearchFlags = [ ] ); virtual;

    { TFpInternalBreakpointAtFileLine }

    TFpInternalBreakpointAtFileLine = class ( TFpInternalBreakpoint ):
        private
        FFileName : String
        FLine : Cardinal
        FSymInstance : TDbgInstance
        FFoundFileWithoutLine : Boolean
        protected
        procedure UpdateState; override;
        procedure UpdateForLibraryLoaded ( ALib : TDbgLibrary ); override;
        public
        constructor Create ( const AProcess : TDbgProcess ; const AFileName : String ; ALine : Cardinal ; AnEnabled : Boolean ; ASymInstance : TDbgInstance = nil ); virtual;

    { TFpInternalWatchpoint }

    TFpInternalWatchpoint = class ( TFpDbgBreakpointBase ):
        private
        FLocation : TDBGPtr
        FSize : Cardinal
        FReadWrite : TDBGWatchPointKind
        FScope : TDBGWatchPointScope
        FOrigValue : array of byte

        FOtherWatchCount : Integer
        FFirstWatchLocation : TDBGPtr
        FFirstWatchSize , FOtherWatchesSize , FLastWatchSize : Integer
        protected
        property Location : TDBGPtr read FLocation
        property Size : Cardinal read FSize
        property ReadWrite : TDBGWatchPointKind read FReadWrite
        property Scope : TDBGWatchPointScope read FScope
        public
        constructor Create ( const AProcess : TDbgProcess ; const ALocation : TDBGPtr ; ASize : Cardinal ; AReadWrite : TDBGWatchPointKind ; AScope : TDBGWatchPointScope ); virtual;
        destructor Destroy; override;
        function IsValidHit ( AThread : TDbgThread ) : Boolean; override;
        procedure SetBreak; override;
        procedure ResetBreak; override;

    // Container to hold target specific process info
    TDbgProcessConfig = class ( TPersistent ):

    { TDbgConfig }

    TDbgConfig = class:
        private
        FBreakpointSearchMaxLines : integer
        FIntrinsicPrefix : TFpIntrinsicPrefix
        // WindowBounds
        FUseConsoleWinPos : boolean
        FUseConsoleWinSize : boolean
        FUseConsoleWinBuffer : boolean
        FConsoleWinPos : TPoint
        FConsoleWinSize : TPoint
        FConsoleWinBuffer : TPoint
        // Redir
        FStdInRedirFile : String
        FStdOutRedirFile : String
        FStdErrRedirFile : String
        FFileOverwriteStdIn : Boolean
        FFileOverwriteStdOut : Boolean
        FFileOverwriteStdErr : Boolean
        public
        // WindowBounds
        property UseConsoleWinPos : boolean read FUseConsoleWinPos write FUseConsoleWinPos
        property UseConsoleWinSize : boolean read FUseConsoleWinSize write FUseConsoleWinSize
        property UseConsoleWinBuffer : boolean read FUseConsoleWinBuffer write FUseConsoleWinBuffer
        property ConsoleWinPos : TPoint read FConsoleWinPos write FConsoleWinPos
        property ConsoleWinSize : TPoint read FConsoleWinSize write FConsoleWinSize
        property ConsoleWinBuffer : TPoint read FConsoleWinBuffer write FConsoleWinBuffer
        // Redir
        property StdInRedirFile : String read FStdInRedirFile write FStdInRedirFile
        property StdOutRedirFile : String read FStdOutRedirFile write FStdOutRedirFile
        property StdErrRedirFile : String read FStdErrRedirFile write FStdErrRedirFile
        property FileOverwriteStdIn : Boolean read FFileOverwriteStdIn write FFileOverwriteStdIn
        property FileOverwriteStdOut : Boolean read FFileOverwriteStdOut write FFileOverwriteStdOut
        property FileOverwriteStdErr : Boolean read FFileOverwriteStdErr write FFileOverwriteStdErr
        // Breakpoints
        property BreakpointSearchMaxLines : integer read FBreakpointSearchMaxLines write FBreakpointSearchMaxLines
        property IntrinsicPrefix : TFpIntrinsicPrefix read FIntrinsicPrefix write FIntrinsicPrefix

    { TDbgInstance }

    TDbgInstance = class ( TObject ):
        private
        FMemManager : TFpDbgMemManager
        FMemModel : TFpDbgMemModel
        FMode : TFPDMode
        FFileName : String
        FProcess : TDbgProcess
        FSymbolTableInfo : TFpSymbolInfo
        FLoaderList : TDbgImageLoaderList
        FLastLineAddressesFoundFile : Boolean
        function GetOSDbgClasses : TOSDbgClasses
        function GetPointerSize : Integer

        function GetLineAddresses ( AFileName : String ; ALine : Cardinal ; var AResultList : TDBGPtrArray ; AFindSibling : TGetLineAddrFindSibling = fsNone ; AMaxSiblingDistance : integer = 0 ) : Boolean
        function FindProcSymbol ( const AName : String ; AIgnoreCase : Boolean = False ) : TFpSymbol; overload; deprecated 'use FindNamedProcSymbol';
        (* A single instance may eventually hold more than one match for a name -
       overloaded procedures. Only one is returned today. *)
        function FindNamedProcSymbol ( const AName : String ; AFlags : TFpProcSearchFlags = [ ] ) : TFpSymbol; overload;
        procedure FindNamedProcSymbol ( const AName : String ; out ASymList : TFpSymbolArray ; AFlags : TFpProcSearchFlags = [ ] ); overload;
        function FindProcSymbol ( AAdress : TDbgPtr ) : TFpSymbol; overload;
        protected
        FDbgInfo : TDbgInfo
        function GetImageBase : QWord; virtual;
        procedure InitializeLoaders; virtual;
        procedure SetFileName ( const AValue : String )
        procedure SetMode ( AMode : TFPDMode )
        experimental
        // for testcase
        function FindCallFrameInfo ( AnAddress : TDBGPtr ; out CIE : TDwarfCIE ; out Row : TDwarfCallFrameInformationRow ) : Boolean
        public
        constructor Create ( const AProcess : TDbgProcess ); virtual;
        // Returns the addresses at the given source-filename and line-number.
        // Searches the program and all libraries. This can lead to multiple hits,
        // as the application and libraries can share sourcecode but have their own
        // binary code.
        destructor Destroy; override;
        function FindProcStartEndPC ( AAdress : TDbgPtr ; out AStartPC , AEndPC : TDBGPtr ) : boolean

        // Check if a certain (range of) address(es) belongs to a specific Instance
        // (for example a library)
        function EnclosesAddress ( AnAddress : TDBGPtr ) : Boolean
        function EnclosesAddressRange ( AStartAddress , AnEndAddress : TDBGPtr ) : Boolean

        procedure LoadInfo; virtual;
        property Process : TDbgProcess read FProcess
        property OSDbgClasses : TOSDbgClasses read GetOSDbgClasses
        property DbgInfo : TDbgInfo read FDbgInfo
        property SymbolTableInfo : TFpSymbolInfo read FSymbolTableInfo
        property Mode : TFPDMode read FMode
        property PointerSize : Integer read GetPointerSize
        property MemManager : TFpDbgMemManager read FMemManager
        property MemModel : TFpDbgMemModel read FMemModel
        property LoaderList : TDbgImageLoaderList read FLoaderList
        property ImageBase : QWord read GetImageBase

    { TDbgLibrary }

    TDbgLibrary = class ( TDbgInstance ):
        private
        FModuleHandle : THandle
        FBreakUpdateDone : Boolean
        public
        constructor Create ( const AProcess : TDbgProcess ; const ADefaultName : String ; const AModuleHandle : THandle )
        property Name : String read FFileName
        property ModuleHandle : THandle read FModuleHandle

    TStartInstanceFlag = ( siRediretOutput , siForceNewConsole )
    TStartInstanceFlags = set of TStartInstanceFlag

    { TDbgAsmInstruction }

    TDbgAsmInstruction = class ( TRefCountedObject ):
        public
        // returns byte len of call instruction at AAddress // 0 if not a call intruction
        function IsCallInstruction : boolean; virtual;
        function IsReturnInstruction : boolean; virtual;
        //function ModifiesBasePointer: boolean; virtual;
        function IsLeaveStackFrame : boolean; virtual;
        function ModifiesStackPointer : boolean; virtual;
        function IsJumpInstruction ( IncludeConditional : Boolean = True ; IncludeUncoditional : Boolean = True ) : boolean; virtual;
        function InstructionLength : Integer; virtual;

    TDbgInstInfo = record:
        InstrType : ( itAny , itJump , itJumpAbs )
        InstrTargetOffs : Int64
        // offset from the START address of instruction, or absolute offset

    TDbgFrameBoundaryKind = ( bkUnknown , bkBeforePrologue , bkInPrologue , bkMaybeInPrologue , bkInEpilogue , bkMaybeInEpilogue , bkAfterEpiloge , bkInBody )

    // mlfConstantDeref: can be used for the register itself, plus/minus an offset
    TDbgFrameBoundaryInfo = record:
        ReturnAddressLocation : TFpDbgMemLocation
        StackPointerValue : TFpDbgMemLocation
        BasePointerValue : TFpDbgMemLocation

    { TDbgAsmDecoder }

    TDbgAsmDecoder = class:
        protected
        function GetLastErrorWasMemReadErr : Boolean; virtual;
        function GetMaxInstrSize : integer; virtual; abstract;
        function GetMinInstrSize : integer; virtual; abstract;
        function GetCanReverseDisassemble : boolean; virtual;
        public
        constructor Create ( AProcess : TDbgProcess ); virtual; abstract;
        procedure Disassemble ( var AAddress : Pointer ; out ACodeBytes : String ; out ACode : String ; out AnInfo : TDbgInstInfo ); virtual; overload;
        procedure Disassemble ( var AAddress : Pointer ; out ACodeBytes : String ; out ACode : String ); virtual; abstract; overload;
        procedure ReverseDisassemble ( var AAddress : Pointer ; out ACodeBytes : String ; out ACode : String ; out AnInfo : TDbgInstInfo ); virtual;
        function GetInstructionInfo ( AnAddress : TDBGPtr ) : TDbgAsmInstruction; virtual; abstract;
        function GetFrameBoundaryInfo ( AnAddress : TDBGPtr ; out AFrameBoundaryInfo : TDbgFrameBoundaryInfo ; ARoutineStartAddr : TDBGPtr = 0 ) : TDbgFrameBoundaryKind; virtual;
        function GetFunctionFrameInfo ( AnAddress : TDBGPtr ; out AnIsOutsideFrame : Boolean ) : Boolean; virtual; deprecated;
        function IsAfterCallInstruction ( AnAddress : TDBGPtr ) : boolean; virtual;
        function UnwindFrame ( var AnAddress , AStackPtr , AFramePtr : TDBGPtr ; AQuick : boolean ; ARegisterValueList : TDbgRegisterValueList ) : boolean; virtual;
        property LastErrorWasMemReadErr : Boolean read GetLastErrorWasMemReadErr
        property MaxInstructionSize : integer read GetMaxInstrSize
        // abstract
        property MinInstructionSize : integer read GetMinInstrSize
        // abstract
        property CanReverseDisassemble : boolean read GetCanReverseDisassemble
    TDbgDisassemblerClass = class of TDbgAsmDecoder

    TDebugOutputEvent = procedure ( Sender : TObject ; ProcessId , ThreadId : Integer ; AMessage : String ) of object

    TFpDbgDataCache = class ( specialize TFPGMapObject < Pointer , TObject > )

    { TDbgProcess }

    TDbgProcess = class ( TDbgInstance ):
        private
        FCheckingForConsoleOutputThread : TThread
        FDisassembler : TDbgAsmDecoder
        FExceptionClass : string
        FExceptionMessage : string
        FExitCode : DWord
        FGotExitProcess : Boolean
        FLastLibraryUnloaded : TDbgLibrary
        FOnDebugOutputEvent : TDebugOutputEvent
        FOSDbgClasses : TOSDbgClasses
        FPreAttach : boolean
        FProcessID : Integer
        FStopCheckingForConsoleOutputRequested : boolean
        FThreadID : Integer
        FWatchPointData : TFpWatchPointData
        FProcessConfig : TDbgProcessConfig
        FConfig : TDbgConfig
        FGlobalCache : TFpDbgDataCache
        FHandleUserDebugEvents : TFpHandleUserDebugEvents
        FNeedInternalThreadsClearCallStack : Boolean
        function DoGetCfiFrameBase ( AContext : TFpDbgLocationContext ; out AnError : TFpError ) : TDBGPtr
        function DoGetFrameBase ( AContext : TFpDbgLocationContext ; out AnError : TFpError ) : TDBGPtr
        function GetDisassembler : TDbgAsmDecoder
        function GetLastLibrariesLoaded : TDbgLibraryArr
        function GetLastLibrariesUnloaded : TDbgLibraryArr
        function GetPauseRequested : boolean
        procedure SetPauseRequested ( AValue : boolean )
        procedure ThreadDestroyed ( const AThread : TDbgThread )
        protected
        FBreakpointList , FWatchPointList : TFpInternalBreakpointList
        FBreakpointUpdateList : TFpInternalBreakpointUpdateList
        FCurrentBreakpoint : TFpInternalBreakpoint
        // set if we are executing the code at the break
        // if the singlestep is done, set the break again
        FCurrentBreakpointList : TFpInternalBreakpointArray
        // further current breakpoint
        FCurrentWatchpoint : TFpInternalWatchpoint
        // Indicates the owner
        FReEnableBreakStep : Boolean
        // Set when we are reenabling a breakpoint
        // We need a single step, so the IP is after the break to set

        FSymInstances : TList
        // list of dbgInstances with debug info

        FThreadMap : TThreadMap
        // map ThreadID -> ThreadObject
        FLibMap : TLibraryMap
        // map LibAddr -> LibObject
        FBreakMap : TFpBreakPointMap
        // map BreakAddr -> BreakObject
        FBreakTargetHandler : TFpBreakPointTargetHandler
        FPauseRequested : longint

        FMainThread : TDbgThread
        function GetHandle : THandle; virtual;
        procedure SetThreadId ( AThreadId : Integer )
        procedure SetExitCode ( AValue : DWord )
        function GetLastEventProcessIdentifier : THandle; virtual;
        function DoBreak ( BreakpointAddress : TDBGPtr ; AThread : TDbgThread ) : Boolean
        procedure SetLastLibraryUnloaded ( ALib : TDbgLibrary )
        procedure SetLastLibraryUnloadedNil ( ALib : TDbgLibrary )
        procedure AddLibrary ( ALib : TDbgLibrary ; AnID : TDbgPtr )
        function GetRequiresExecutionInDebuggerThread : boolean; virtual;
        procedure BeforeChangingInstructionCode ( const ALocation : TDBGPtr ; ACount : Integer ); virtual;
        procedure AfterChangingInstructionCode ( const ALocation : TDBGPtr ; ACount : Integer ); virtual;
        procedure AfterBreakpointAdded ( ABreak : TFpDbgBreakpointBase )

        procedure MaskBreakpointsInReadData ( const AAdress : TDbgPtr ; const ASize : Cardinal ; var AData )
        // Should create a TDbgThread-instance for the given ThreadIdentifier.
        // Should analyse why the debugger has stopped.
        function CreateThread ( AthreadIdentifier : THandle ; out IsMainThread : boolean ) : TDbgThread; virtual; abstract;
        function AnalyseDebugEvent ( AThread : TDbgThread ) : TFPDEvent; virtual; abstract;
        function CreateWatchPointData : TFpWatchPointData; virtual;
        procedure Init ( const AProcessID , AThreadID : Integer )
        function CreateConfig : TDbgConfig
        function CreateBreakPointTargetHandler : TFpBreakPointTargetHandler; virtual; abstract;
        procedure InitializeLoaders; override;
        property CheckingForConsoleOutputThread : TThread read FCheckingForConsoleOutputThread
        property StopCheckingForConsoleOutputRequested : boolean read FStopCheckingForConsoleOutputRequested
        public
        class function isSupported ( ATargetInfo : TTargetDescriptor ) : boolean; virtual;
        constructor Create ( const AFileName : string ; AnOsClasses : TOSDbgClasses ; AMemManager : TFpDbgMemManager ; AMemModel : TFpDbgMemModel ; AProcessConfig : TDbgProcessConfig = nil ); virtual;
        destructor Destroy; override;
        function StartInstance ( AParams , AnEnvironment : TStrings ; AWorkingDirectory , AConsoleTty : string ; AFlags : TStartInstanceFlags ; out AnError : TFpError ) : boolean; virtual;
        function AttachToInstance ( APid : Integer ; out AnError : TFpError ) : boolean; virtual;
        function AddInternalBreak ( const ALocation : TDBGPtr ) : TFpInternalBreakpoint; overload;
        (* AFlags defaults to the link tables here, and NOT to "all namespaces":
       internal breakpoints are set on RTL entry points by their linker names,
       and a user routine may carry the same source level name. *)
        function AddInternalBreak ( const ALocation : TDBGPtrArray ) : TFpInternalBreakpoint; overload;
        (* ASymInstance: nil = anywhere / TDbgProcess or TDbgLibrary to limit *)
        function AddInternalBreak ( const AFuncName : String ; AnEnabled : Boolean = True ; ASymInstance : TDbgInstance = nil ; AFlags : TFpProcSearchFlags = [ psfLinkTableSym ] ) : TFpInternalBreakpoint; overload;
        function AddBreak ( const ALocation : TDBGPtr ; AnEnabled : Boolean = True ) : TFpDbgBreakpoint; overload;
        function AddBreak ( const ALocation : TDBGPtrArray ; AnEnabled : Boolean = True ) : TFpDbgBreakpoint; overload;
        function AddBreak ( const AFileName : String ; ALine : Cardinal ; AnEnabled : Boolean = True ; ASymInstance : TDbgInstance = nil ) : TFpDbgBreakpoint; overload;
        function AddBreak ( const AFuncName : String ; AnEnabled : Boolean = True ; ASymInstance : TDbgInstance = nil ; AFlags : TFpProcSearchFlags = [ ] ) : TFpDbgBreakpoint; overload;
        function AddUserBreak ( const ALocation : TDBGPtr ; AnEnabled : Boolean = True ) : TFpDbgBreakpoint; overload;
        function AddWatch ( const ALocation : TDBGPtr ; ASize : Cardinal ; AReadWrite : TDBGWatchPointKind ; AScope : TDBGWatchPointScope ) : TFpDbgBreakpoint
        property WatchPointData : TFpWatchPointData read FWatchPointData
        (* FindProcSymbol(Address)
         Search the program and all libraries.
       FindProcSymbol(Name)
         Search ONLY the program.
       FindProcSymbol(Name, ASymInstance)
         Search ASymInstance (process or lib) / if nil, search all
         Names can be ambiguous, as dll can have the same names.
    *)
        function FindProcSymbol ( const AName : String ) : TFpSymbol; overload; deprecated 'use FindNamedProcSymbol';
        function FindProcSymbol ( const AName : String ; ASymInstance : TDbgInstance ) : TFpSymbol; overload; deprecated 'use FindNamedProcSymbol';
        (* FindNamedProcSymbol(Name)
         Search ONLY the program.
       FindNamedProcSymbol(Name, ASymInstance)
         Search ASymInstance (process or lib) / if nil, search all.
       AFlags selects the namespaces; an empty set searches all of them.
    *)
        procedure FindProcSymbol ( const AName : String ; ASymInstance : TDbgInstance ; out ASymList : TFpSymbolArray ; AIgnoreCase : Boolean = False ); deprecated 'use FindNamedProcSymbol';
        function FindNamedProcSymbol ( const AName : String ; AFlags : TFpProcSearchFlags = [ ] ) : TFpSymbol; overload;
        function FindNamedProcSymbol ( const AName : String ; ASymInstance : TDbgInstance ; AFlags : TFpProcSearchFlags = [ ] ) : TFpSymbol; overload;
        procedure FindNamedProcSymbol ( const AName : String ; out ASymList : TFpSymbolArray ; ASymInstance : TDbgInstance = nil ; AFlags : TFpProcSearchFlags = [ ] ); overload;
        function FindProcSymbol ( const AName , ALibraryName : String ; IsFullLibName : Boolean = True ) : TFpSymbol; overload; deprecated 'XXXXXXXXXXXXXXXXXXXXXXXXXX';
        function FindProcSymbol ( AAdress : TDbgPtr ) : TFpSymbol; overload;
        function FindSymbolScope ( AThreadId , AStackFrame : Integer ) : TFpDbgSymbolScope
        function FindProcStartEndPC ( const AAdress : TDbgPtr ; out AStartPC , AEndPC : TDBGPtr ) : boolean
        function FindCallFrameInfo ( AnAddress : TDBGPtr ; out CIE : TDwarfCIE ; out Row : TDwarfCallFrameInformationRow ) : Boolean; reintroduce;
        function GetInstanceForAddress ( AnAddress : TDBGPtr ) : TDbgInstance
        function GetLineAddresses ( AFileName : String ; ALine : Cardinal ; var AResultList : TDBGPtrArray ; ASymInstance : TDbgInstance = nil ; AFindSibling : TGetLineAddrFindSibling = fsNone ; AMaxSiblingDistance : integer = 0 ) : Boolean
        //function  ContextFromProc(AThreadId, AStackFrame: Integer; AProcSym: TFpSymbol): TFpDbgLocationContext; inline; deprecated 'use TFpDbgSimpleLocationContext.Create';
        function GetLib ( const AHandle : THandle ; out ALib : TDbgLibrary ) : Boolean
        property LibMap : TLibraryMap read FLibMap
        property LastLibrariesLoaded : TDbgLibraryArr read GetLastLibrariesLoaded
        property LastLibrariesUnloaded : TDbgLibraryArr read GetLastLibrariesUnloaded
        procedure UpdateBreakpointsForLibraryLoaded ( ALib : TDbgLibrary )
        procedure UpdateBreakpointsForLibraryUnloaded ( ALib : TDbgLibrary )
        procedure ProcessBreakpointUpdates
        function GetThread ( const AID : Integer ; out AThread : TDbgThread ) : Boolean
        procedure RemoveBreak ( const ABreakPoint : TFpDbgBreakpoint )
        procedure DoBeforeBreakLocationMapChange
        function HasBreak ( const ALocation : TDbgPtr ) : Boolean
        // TODO: remove, once an address can have many breakpoints
        procedure RemoveThread ( const AID : DWord )
        function FormatAddress ( const AAddress ) : String
        { Step-Out: may a genuine return leave the stack pointer unchanged?  True for
      architectures whose "call" keeps the return address in a link register (e.g.
      RISC-V ra), so a step-out before the prologue spills it returns with SP
      unchanged.  Default False (x86: a real return always increases SP). }
        function Pause : boolean; virtual;
        function StepOutReturnMayKeepStackPointer : Boolean; virtual;
        function ReadData ( const AAdress : TDbgPtr ; const ASize : Cardinal ; out AData ) : Boolean; virtual;
        function ReadData ( const AAdress : TDbgPtr ; const ASize : Cardinal ; out AData ; out APartSize : Cardinal ) : Boolean; virtual;
        function ReadAddress ( const AAdress : TDbgPtr ; out AData : TDBGPtr ) : Boolean; virtual;
        function ReadOrdinal ( const AAdress : TDbgPtr ; out AData ) : Boolean; virtual;
        function ReadString ( const AAdress : TDbgPtr ; const AMaxSize : Cardinal ; out AData : String ) : Boolean; virtual;
        // Get the default location for parameters in default calling mode // Note functions may take result as argument
        function ReadWString ( const AAdress : TDbgPtr ; const AMaxSize : Cardinal ; out AData : WideString ) : Boolean; virtual;
        //function LocationIsBreakInstructionCode(const ALocation: TDBGPtr): Boolean; // excludes TempRemoved
        function CallParamDefaultLocation ( AParamIdx : Integer ) : TFpDbgMemLocation; virtual;
        procedure TempRemoveBreakInstructionCode ( const ALocation : TDBGPtr )
        procedure RestoreTempBreakInstructionCodes
        function HasInsertedBreakInstructionAtLocation ( const ALocation : TDBGPtr ) : Boolean
        // returns Int3, if there is no break at this location

        function CanContinueForWatchEval ( ACurrentThread : TDbgThread ) : boolean; virtual;
        function Continue ( AProcess : TDbgProcess ; AThread : TDbgThread ; SingleStep : boolean ) : boolean; virtual;
        function WaitForDebugEvent ( out ProcessIdentifier , ThreadIdentifier : THandle ) : boolean; virtual; abstract;
        // Remove (and free if applicable) all breakpoints for this process. When a
        // library is specified as OnlyForLibrary, only breakpoints that belong to this
        // library are cleared.
        function ResolveDebugEvent ( AThread : TDbgThread ) : TFPDEvent; virtual;
        procedure RemoveAllBreakPoints

        (* CheckForConsoleOutput: Waits for Target-App Stdin/Out capture (RedirectConsoleOutput).
       ATimeOutMs must be supplied, but may or may not be used by the function
       Experimental: The function may instead (or additionally) react to "StopCheckingForConsoleOutput".
       - A timeout must always be provided. And the function may (or may not) be blocking for up to that amount of time.
       - The function may or may not return after the timeout, and may have to be called again to continue
    *)
        {TODO: SetCheckingForConsoleOutputThread - create thread inside the relevant sub-classes / remove this setter}
        function CheckForConsoleOutput ( ATimeOutMs : integer ) : integer; virtual;
        procedure SetCheckingForConsoleOutputThread ( AThread : TThread )
        experimental
        procedure StopCheckingForConsoleOutput; virtual;
        procedure ClearStopCheckingForConsoleOutputRequested
        function GetConsoleOutput : string; virtual;
        procedure SendConsoleInput ( AString : string ); virtual;
        procedure ClearAddedAndRemovedLibraries
        procedure DoBeforeProcessLoop
        function AddThread ( AThreadIdentifier : THandle ) : TDbgThread
        function GetThreadArray : TFPDThreadArray
        procedure ThreadsBeforeContinue
        procedure ClearNeedThreadsClearCallStack; inline;
        procedure MaybeThreadsClearCallStack; inline;
        procedure ThreadsClearCallStack
        procedure LoadInfo; override;
        // Modify the debugee's code.
        function WriteData ( const AAdress : TDbgPtr ; const ASize : Cardinal ; const AData ) : Boolean; virtual;
        function WriteInstructionCode ( const AAdress : TDbgPtr ; const ASize : Cardinal ; const AData ) : Boolean; virtual;
        procedure TerminateProcess; virtual; abstract;
        function Detach ( AProcess : TDbgProcess ; AThread : TDbgThread ) : boolean; virtual;
        property PreAttach : boolean read FPreAttach write FPreAttach
        property OSDbgClasses : TOSDbgClasses read FOSDbgClasses
        property RequiresExecutionInDebuggerThread : boolean read GetRequiresExecutionInDebuggerThread
        property Handle : THandle read GetHandle
        property Name : String read FFileName write SetFileName
        property ProcessID : integer read FProcessID
        property ThreadID : integer read FThreadID
        property ExitCode : DWord read FExitCode
        property CurrentBreakpoint : TFpInternalBreakpoint read FCurrentBreakpoint
        property CurrentBreakpointList : TFpInternalBreakpointArray read FCurrentBreakpointList
        experimental
        // need getter
        property CurrentWatchpoint : TFpInternalWatchpoint read FCurrentWatchpoint
        property PauseRequested : boolean read GetPauseRequested write SetPauseRequested
        function GetAndClearPauseRequested : Boolean
        property BreakTargetHandler : TFpBreakPointTargetHandler read FBreakTargetHandler

        // Properties valid when last event was an deException
        property ExceptionMessage : string read FExceptionMessage write FExceptionMessage
        property ExceptionClass : string read FExceptionClass write FExceptionClass
        property OnDebugOutputEvent : TDebugOutputEvent read FOnDebugOutputEvent write FOnDebugOutputEvent

        property LastEventProcessIdentifier : THandle read GetLastEventProcessIdentifier
        property MainThread : TDbgThread read FMainThread
        property GotExitProcess : Boolean read FGotExitProcess write FGotExitProcess
        property Disassembler : TDbgAsmDecoder read GetDisassembler
        property ThreadMap : TThreadMap read FThreadMap
        property Config : TDbgConfig read FConfig
        property GlobalCache : TFpDbgDataCache read FGlobalCache write FGlobalCache
        property HandleUserDebugEvents : TFpHandleUserDebugEvents read FHandleUserDebugEvents write FHandleUserDebugEvents
    TDbgProcessClass = class of TDbgProcess

    { TFpWatchPointData }

    TFpWatchPointData = class:
        private
        FChanged : Boolean
        public
        function AddOwnedWatchpoint ( AnOwner : TFpInternalWatchpoint ; AnAddr : TDBGPtr ; ASize : Cardinal ; AReadWrite : TDBGWatchPointKind ) : boolean; virtual;
        function RemoveOwnedWatchpoint ( AnOwner : TFpInternalWatchpoint ) : boolean; virtual;
        property Changed : Boolean read FChanged write FChanged

    { TFpIntelWatchPointData }

    TFpIntelWatchPointData = class ( TFpWatchPointData ):
        private
        // For Intel: Dr0..Dr3
        FOwners : array [ 0 .. 3 ] of TFpInternalWatchpoint
        FDr03 : array [ 0 .. 3 ] of TDBGPtr
        FDr7 : DWord
        function GetDr03 ( AnIndex : Integer ) : TDBGPtr; inline;
        function GetOwner ( AnIndex : Integer ) : TFpInternalWatchpoint; inline;
        public
        function AddOwnedWatchpoint ( AnOwner : TFpInternalWatchpoint ; AnAddr : TDBGPtr ; ASize : Cardinal ; AReadWrite : TDBGWatchPointKind ) : boolean; override;
        function RemoveOwnedWatchpoint ( AnOwner : TFpInternalWatchpoint ) : boolean; override;
        property Dr03 [ AnIndex : Integer ] : TDBGPtr read GetDr03
        property Dr7 : DWord read FDr7
        property Owner [ AnIndex : Integer ] : TFpInternalWatchpoint read GetOwner

    { TOSDbgClasses }

    TOSDbgClasses = class:
        public
        DbgProcessClass : TDbgProcessClass
        DbgThreadClass : TDbgThreadClass
        DbgDisassemblerClass : TDbgDisassemblerClass
        constructor Create ( ADbgProcessClass : TDbgProcessClass ; ADbgThreadClass : TDbgThreadClass ; ADbgDisassemblerClass : TDbgDisassemblerClass )
        function Equals ( AnOther : TOSDbgClasses ) : Boolean

const
    FPDEventNames : array [ TFPDEvent ] of string = ( 'deNone' , 'deExitProcess' , 'deCreateProcess' , 'deLoadLibrary' , 'deUnloadLibrary' , 'deFinishedStep' , 'deBreakpoint' , 'deHardCodedBreakpoint' , 'deException' , 'deInternalContinue' , 'deDetachFromProcess' , 'deFailed' )

    (* TODO:  refactor those methods to work with a Context, and move (partly) to CFI *)
    // GetCanonicalFrameAddress: Get FrameBase
function GetCanonicalFrameAddress ( RegisterValueList : TDbgRegisterValueList ; Row : TDwarfCallFrameInformationRow ; out FrameBase : TDBGPtr ) : Boolean
function TryObtainNextCallFrame ( CurrentCallStackEntry : TDbgCallstackEntry ; CIE : TDwarfCIE ; Size , NextIdx : Integer ; Thread : TDbgThread ; Row : TDwarfCallFrameInformationRow ; Process : TDbgProcess ; out NewCallStackEntry : TDbgCallstackEntry ) : Boolean

function GetDbgProcessClass ( ATargetInfo : TTargetDescriptor ) : TOSDbgClasses

procedure RegisterDbgOsClasses ( ADbgOsClasses : TOSDbgClasses )

implementation

uses FpDbgDwarfDataClasses , FpDbgDwarf , FpPascalParser

type
    TOSDbgClassesList = class ( specialize TFPGObjectList < TOSDbgClasses > ):
        public
        function Find ( a : TOSDbgClasses ) : Integer
var
    DBG_VERBOSE , DBG_WARNINGS , DBG_BREAKPOINTS , FPDBG_COMMANDS , FPDBG_DWARF_CFI_WARNINGS : PLazLoggerLogGroup
    RegisteredDbgProcessClasses : TOSDbgClassesList

function GetDbgProcessClass ( ATargetInfo : TTargetDescriptor ) : TOSDbgClasses:
    var
        i : Integer
    for i := 0 to RegisteredDbgProcessClasses . Count - 1 do:
        Result := RegisteredDbgProcessClasses [ i ]
        try:
            if Result . DbgProcessClass . isSupported ( ATargetInfo ) then:
                Exit
        except:
            on e : exception do:
                //writeln('exception! WHY? ', e.Message);
    Result := nil

procedure RegisterDbgOsClasses ( ADbgOsClasses : TOSDbgClasses ):
    if not Assigned ( RegisteredDbgProcessClasses ) then:
        RegisteredDbgProcessClasses := TOSDbgClassesList . Create
    if RegisteredDbgProcessClasses . Find ( ADbgOsClasses ) < 0 then:
        // TODO: by content
        RegisteredDbgProcessClasses . Add ( ADbgOsClasses )

{ TDbgCallstackEntryList }

procedure TDbgCallstackEntryList . SetHasReadAllAvailableFrames:
    FHasReadAllAvailableFrames := True

procedure TDbgCallstackEntryList . Clear:
    inherited Clear
    FHasReadAllAvailableFrames := False

{ TOSDbgClasses }

constructor TOSDbgClasses . Create ( ADbgProcessClass : TDbgProcessClass ; ADbgThreadClass : TDbgThreadClass ; ADbgDisassemblerClass : TDbgDisassemblerClass ):
    DbgProcessClass := ADbgProcessClass
    DbgThreadClass := ADbgThreadClass
    DbgDisassemblerClass := ADbgDisassemblerClass

function TOSDbgClasses . Equals ( AnOther : TOSDbgClasses ) : Boolean:
    Result := ( DbgThreadClass = AnOther . DbgThreadClass ) and ( DbgProcessClass = AnOther . DbgProcessClass ) and ( DbgDisassemblerClass = AnOther . DbgDisassemblerClass )

{ TOSDbgClassesList }

function TOSDbgClassesList . Find ( a : TOSDbgClasses ) : Integer:
    Result := Count - 1
    while ( Result >= 0 ) and not ( Items [ Result ] . Equals ( a ) ) do:
        dec ( Result )

{ TThreadMapUnLockedEnumerator }

function TThreadMapUnLockedEnumerator . GetCurrent : TDbgThread:
    GetData ( Result )

function TThreadMapUnLockedEnumerator . MoveNext : Boolean:
    if FDoneFirst then:
        Next
    else:
        First
    FDoneFirst := True
    Result := not EOM

{ TThreadMapEnumerator }

function TThreadMapEnumerator . GetCurrent : TDbgThread:
    GetData ( Result )

function TThreadMapEnumerator . MoveNext : Boolean:
    if FDoneFirst then:
        Next
    else:
        First
    FDoneFirst := True
    Result := not EOM

{ TThreadMap }

function TThreadMap . GetEnumerator : TThreadMapEnumerator:
    Result := TThreadMapEnumerator . Create ( Self )

procedure TThreadMap . Add ( const AId , AData ):
    inc ( FNumCounter )
    TDbgThread ( AData ) . FNum := FNumCounter
    inherited Add ( AId , AData )

{ TLibraryMapEnumerator }

function TLibraryMapEnumerator . GetCurrent : TDbgLibrary:
    GetData ( Result )

function TLibraryMapEnumerator . MoveNext : Boolean:
    if FDoneFirst then:
        Next
    else:
        First
    FDoneFirst := True
    Result := not EOM

{ TLibraryMap }

function TLibraryMap . GetEnumerator : TLibraryMapEnumerator:
    Result := TLibraryMapEnumerator . Create ( Self )

procedure TLibraryMap . Add ( const AId , AData ):
    inherited Add ( AId , AData )
    FLibrariesAdded := Concat ( FLibrariesAdded , [ TDbgLibrary ( AData ) ] )

function TLibraryMap . Delete ( const AId ) : Boolean:
    var
        ALib : TDbgLibrary
    if GetData ( AId , ALib ) then:
        FLibrariesRemoved := Concat ( FLibrariesRemoved , [ TDbgLibrary ( ALib ) ] )
    Result := inherited Delete ( AId )

function TLibraryMap . GetLib ( const AHandle : THandle ; out ALib : TDbgLibrary ) : Boolean:
    var
        Iterator : TMapIterator
        Lib : TDbgLibrary
    Result := False
    Iterator := TMapIterator . Create ( Self )
    while not Iterator . EOM do:
        Iterator . GetData ( Lib )
        Result := Lib . ModuleHandle = AHandle
        if Result then:
            ALib := Lib
            Break
        Iterator . Next
    Iterator . Free

function TLibraryMap . GetLib ( const AName : String ; out ALib : TDbgLibrary ; IsFullName : Boolean ) : Boolean:
    var
        Iterator : TMapIterator
        Lib : TDbgLibrary
        s : String
    Result := False
    Iterator := TMapIterator . Create ( Self )
    while not Iterator . EOM do:
        Iterator . GetData ( Lib )
        if IsFullName then:
            s := Lib . Name
        else:
            s := ExtractFileName ( Lib . Name )
        Result := CompareText ( s , AName ) = 0
        if Result then:
            ALib := Lib
            Break
        Iterator . Next
    Iterator . Free

procedure TLibraryMap . ClearAddedAndRemovedLibraries:
    var
        lib : TDbgLibrary
    for lib in FLibrariesRemoved do:
        lib . Free
    FLibrariesAdded := [ ]
    FLibrariesRemoved := [ ]

{ TFpBreakPointMap.TFpBreakPointMapEntry }

function TFpBreakPointMap . TFpBreakPointMapEntry . Count : integer:
    if InternalBreakPoint = nil then:
        Result := 0
    else if IsBreakList then:
        Result := Length ( TFpInternalBreakpointArray ( InternalBreakPoint ) )
    else:
        Result := 1

function TFpBreakPointMap . TFpBreakPointMapEntry . ListPtr : PTFpInternalBreakpoint:
    if IsBreakList then:
        Result := InternalBreakPoint
    else:
        Result := PTFpInternalBreakpoint ( @ InternalBreakPoint )

procedure TFpBreakPointMap . TFpBreakPointMapEntry . Clear:
    if IsBreakList then:
        TFpInternalBreakpointArray ( InternalBreakPoint ) := nil
        IsBreakList := False
    else:
        InternalBreakPoint := nil

procedure TFpBreakPointMap . TFpBreakPointMapEntry . Add ( ABrk : TFpInternalBreakpoint ):
    var
        l : SizeInt
        b : TFpInternalBreakpointArray
    if InternalBreakPoint = nil then:
        InternalBreakPoint := ABrk
    else if IsBreakList then:
        l := Length ( TFpInternalBreakpointArray ( InternalBreakPoint ) )
        SetLength ( TFpInternalBreakpointArray ( InternalBreakPoint ) , l + 1 )
        TFpInternalBreakpointArray ( InternalBreakPoint ) [ l ] := ABrk
    else:
        SetLength ( b , 2 )
        b [ 0 ] := TFpInternalBreakpoint ( InternalBreakPoint )
        b [ 1 ] := ABrk
        InternalBreakPoint := nil
        TFpInternalBreakpointArray ( InternalBreakPoint ) := b
        IsBreakList := True

function TFpBreakPointMap . TFpBreakPointMapEntry . IndexOf ( ABrk : TFpInternalBreakpoint ) : integer:
    var
        b : PTFpInternalBreakpoint
    Result := - 1
    if IsBreakList then:
        Result := Length ( TFpInternalBreakpointArray ( InternalBreakPoint ) ) - 1
        b := @ TFpInternalBreakpointArray ( InternalBreakPoint ) [ Result ]
        while ( Result >= 0 ) and ( b ^ <> ABrk ) do:
            dec ( b )
            dec ( Result )
    else if InternalBreakPoint = pointer ( ABrk ) then:
        Result := 0

procedure TFpBreakPointMap . TFpBreakPointMapEntry . Delete ( AnIndex : integer ):
    var
        l : SizeInt
        b : TFpInternalBreakpoint
    if IsBreakList then:
        l := Length ( TFpInternalBreakpointArray ( InternalBreakPoint ) ) - 1
        TFpInternalBreakpointArray ( InternalBreakPoint ) [ AnIndex ] := TFpInternalBreakpointArray ( InternalBreakPoint ) [ l ]
        if l = 1 then:
            b := TFpInternalBreakpointArray ( InternalBreakPoint ) [ 0 ]
            TFpInternalBreakpointArray ( InternalBreakPoint ) := nil
            InternalBreakPoint := b
            IsBreakList := False
        else:
            SetLength ( TFpInternalBreakpointArray ( InternalBreakPoint ) , l )
    else:
        InternalBreakPoint := nil

{ TFpBreakPointMap.TFpBreakPointMapEnumerator }

function TFpBreakPointMap . TFpBreakPointMapEnumerator . GetCurrent : TFpBreakPointMapEnumerationData:
    Result . MapDataPtr := DataPtr
    Result . TargetHandlerDataPtr := @ Result . MapDataPtr ^ . TargetHandlerData
    GetID ( Result . Location )

function TFpBreakPointMap . TFpBreakPointMapEnumerator . MoveNext : Boolean:
    if FDoneFirst then:
        Next
    else:
        First
    FDoneFirst := True
    Result := not EOM

{ TFpBreakPointMap }

constructor TFpBreakPointMap . Create ( AProcess : TDbgProcess ; ATargetHandler : TFpBreakPointTargetHandler ):
    FProcess := AProcess
    FTargetHandler := ATargetHandler
    ATargetHandler . BreakMap := Self
    FDataSize := SizeOf ( TFpBreakPointMapEntry ) + ATargetHandler . GetDataSize
    FTmpDataPtr := AllocMem ( FDataSize )
    inherited Create ( itu8 , FDataSize )

destructor TFpBreakPointMap . Destroy:
    Clear
    Freemem ( FTmpDataPtr )
    inherited Destroy

procedure TFpBreakPointMap . Clear:
    var
        MapEnumData : TFpBreakPointMap . TFpBreakPointMapEnumerationData
    debugln ( DBG_VERBOSE or DBG_BREAKPOINTS , [ 'TGenericBreakPointTargetHandler.Clear ' ] )
    for MapEnumData in Self do:
        MapEnumData . MapDataPtr ^ . Clear
    inherited Clear

procedure TFpBreakPointMap . AddLocation ( const ALocation : TDBGPtr ; const AnInternalBreak : TFpInternalBreakpoint ; AnIgnoreIfExists : Boolean ; AForceRetrySetting : Boolean ):
    var
        MapEntryPtr : PFpBreakPointMapEntry
        Len , i : Integer
        BList : PTFpInternalBreakpoint
    {$IFDEF FPDEBUG_THREAD_CHECK}
    AssertFpDebugThreadId ( 'TGenericBreakPointTargetHandler.AddLocation' )
    {$ENDIF}
    MapEntryPtr := GetDataPtr ( ALocation )

    if MapEntryPtr <> nil then:
        Len := MapEntryPtr ^ . Count
        if AnIgnoreIfExists and ( Len > 0 ) then:
            BList := MapEntryPtr ^ . ListPtr
            i := Len - 1
            while ( i >= 0 ) and ( BList ^ <> AnInternalBreak ) do:
                inc ( BList )
                dec ( i )
            if i >= 0 then:
                exit

        MapEntryPtr ^ . Add ( AnInternalBreak )
        inc ( Len )

        if MapEntryPtr ^ . ErrorSetting then:
            if AForceRetrySetting then:
                FProcess . DoBeforeBreakLocationMapChange
                // Only if a new breakpoint is set => memory changed
                MapEntryPtr ^ . ErrorSetting := not TargetHandler . InsertBreakInstructionCode ( ALocation , AnInternalBreak , @ MapEntryPtr ^ . TargetHandlerData )
                if MapEntryPtr ^ . ErrorSetting then:
                    AnInternalBreak . AddErrorSetting ( ALocation )
                else:
                    BList := MapEntryPtr ^ . ListPtr
                    if MapEntryPtr ^ . ErrorSetting then:
                        for i := 0 to Len - 2 do:
                            // Len-1 is AnInternalBreak / don't need to update
                            BList ^ . RemoveErrorSetting ( ALocation )
                            inc ( BList )
            else:
                AnInternalBreak . AddErrorSetting ( ALocation )
        exit

    FillByte ( FTmpDataPtr ^ , FDataSize , 0 )
    FTmpDataPtr ^ . IsBreakList := False
    FTmpDataPtr ^ . InternalBreakPoint := AnInternalBreak

    FProcess . DoBeforeBreakLocationMapChange
    // Only if a new breakpoint is set => memory changed
    FTmpDataPtr ^ . ErrorSetting := not TargetHandler . InsertBreakInstructionCode ( ALocation , AnInternalBreak , @ FTmpDataPtr ^ . TargetHandlerData )
    if FTmpDataPtr ^ . ErrorSetting then:
        AnInternalBreak . AddErrorSetting ( ALocation )

    Add ( ALocation , FTmpDataPtr ^ )

procedure TFpBreakPointMap . RemoveLocation ( const ALocation : TDBGPtr ; const AnInternalBreak : TFpInternalBreakpoint ):
    var
        MapEntryPtr : PFpBreakPointMapEntry
        i : Integer
    {$IFDEF FPDEBUG_THREAD_CHECK}
    AssertFpDebugThreadId ( 'TGenericBreakPointTargetHandler.RemoveLocation' )
    {$ENDIF}
    MapEntryPtr := GetDataPtr ( ALocation )
    if MapEntryPtr = nil then:
        DebugLn ( DBG_WARNINGS or DBG_BREAKPOINTS , [ 'Missing breakpoint for loc ' , FormatAddress ( ALocation ) ] )
        exit

    i := MapEntryPtr ^ . IndexOf ( AnInternalBreak )
    if i < 0 then:
        DebugLn ( DBG_WARNINGS or DBG_BREAKPOINTS , [ 'Wrong break for loc ' , FormatAddress ( ALocation ) ] )
        exit
    MapEntryPtr ^ . Delete ( i )
    if MapEntryPtr ^ . ErrorSetting then:
        AnInternalBreak . RemoveErrorSetting ( ALocation )

    if MapEntryPtr ^ . Count > 0 then:
        exit

    FProcess . DoBeforeBreakLocationMapChange
    // Only if a breakpoint is removed => memory changed
    if not MapEntryPtr ^ . ErrorSetting then:
        TargetHandler . RemoveBreakInstructionCode ( ALocation , AnInternalBreak , @ MapEntryPtr ^ . TargetHandlerData )
    Delete ( ALocation )

function TFpBreakPointMap . HasInsertedBreakInstructionAtLocation ( const ALocation : TDBGPtr ) : Boolean:
    Result := GetDataPtr ( ALocation ) <> nil

function TFpBreakPointMap . GetInternalBreaksAtLocation ( const ALocation : TDBGPtr ) : TFpInternalBreakpointArray:
    var
        MapEntryPtr : PFpBreakPointMapEntry
    MapEntryPtr := GetDataPtr ( ALocation )
    if MapEntryPtr = nil then:
        DebugLn ( DBG_WARNINGS or DBG_BREAKPOINTS , [ 'Missing breakpoint for loc ' , FormatAddress ( ALocation ) ] )
        Result := nil
        exit

    if MapEntryPtr ^ . IsBreakList then:
        Result := TFpInternalBreakpointArray ( MapEntryPtr ^ . InternalBreakPoint )
    else:
        SetLength ( Result , 1 )
        Result [ 0 ] := TFpInternalBreakpoint ( MapEntryPtr ^ . InternalBreakPoint )

function TFpBreakPointMap . GetDataPtr ( const AId ) : PFpBreakPointMapEntry:
    Result := inherited GetDataPtr ( AId )

function TFpBreakPointMap . GetTargetDataPtr ( const AId ) : PFpBreakPointTargetHandlerDataPointer:
    var
        r : PFpBreakPointMapEntry
    r := GetDataPtr ( AId )
    if r = nil then:
        Result := nil
    else:
        Result := @ GetDataPtr ( AId ) ^ . TargetHandlerData

function TFpBreakPointMap . GetEnumerator : TFpBreakPointMapEnumerator:
    {$IFDEF FPDEBUG_THREAD_CHECK}
    AssertFpDebugThreadId ( 'TGenericBreakPointTargetHandler.GetEnumerator' )
    {$ENDIF}
    Result := TFpBreakPointMapEnumerator . Create ( Self )

{ TFpBreakPointTargetHandler }

constructor TFpBreakPointTargetHandler . Create ( AProcess : TDbgProcess ):
    FProcess := AProcess
    inherited Create

{ TGenericBreakPointTargetHandler }

function TGenericBreakPointTargetHandler . GetDataSize : integer:
    Result := SizeOf ( TInternalBreakLocationEntry )

procedure TGenericBreakPointTargetHandler . UpdateMapForNewTargetCode ( const AAdress : TDbgPtr ; const ASize : Cardinal ; const AData ):
    var
        i : Integer
    for i := 0 to ASize - 1 do:
        if BreakMap . HasInsertedBreakInstructionAtLocation ( AAdress + i ) then:
            AdaptOriginalValueAtLocation ( AAdress + i , P_BRK_STORE ( @ AData + i ) ^ )

function TGenericBreakPointTargetHandler . GetOrigValueAtLocation ( const ALocation : TDBGPtr ) : _BRK_STORE:
    var
        LocData : PInternalBreakLocationEntry
    LocData := HPtr ( BreakMap . GetTargetDataPtr ( ALocation ) )
    if LocData = nil then:
        DebugLn ( DBG__WARNINGS or DBG__BREAKPOINTS , [ 'Missing breakpoint for loc ' , FormatAddress ( ALocation ) ] )
        Result := _BREAK . _CODE
        exit
    Result := LocData ^ . OrigValue

function TGenericBreakPointTargetHandler . IsHardcodeBreakPoint ( const ALocation : TDBGPtr ) : Boolean:
    Result := GetOrigValueAtLocation ( ALocation ) = _BREAK . _CODE

function TGenericBreakPointTargetHandler . IsHardcodeBreakPointInCode ( const ALocation : TDBGPtr ) : Boolean:
    var
        OVal : _BRK_STORE
    Result := False
    if Process . ReadData ( ALocation , SizeOf ( _BRK_STORE ) , OVal ) then:
        Result := OVal = _BREAK . _CODE

procedure TGenericBreakPointTargetHandler . TempRemoveBreakInstructionCode ( const ALocation : TDBGPtr ):
    var
        OVal : _BRK_STORE
        l , i : Integer
    DebugLn ( DBG__VERBOSE or DBG__BREAKPOINTS , [ '>>> TempRemoveBreakInstructionCode' ] )
    l := length ( FTmpRemovedBreaks )
    for i := 0 to l - 1 do:
        if FTmpRemovedBreaks [ i ] = ALocation then:
            exit

    OVal := GetOrigValueAtLocation ( ALocation )
    if OVal = _BREAK . _CODE then:
        exit

    SetLength ( FTmpRemovedBreaks , l + 1 )
    FTmpRemovedBreaks [ l ] := ALocation
    DoRemoveBreakInstructionCode ( ALocation , OVal )
    // Do not update FBreakMap
    DebugLn ( DBG__VERBOSE or DBG__BREAKPOINTS , [ '<<< TempRemoveBreakInstructionCode' ] )

procedure TGenericBreakPointTargetHandler . RestoreTempBreakInstructionCodes:
    var
        OVal : _BRK_STORE
        t : array of TDBGPtr
        i : Integer
    if Length ( FTmpRemovedBreaks ) = 0 then:
        exit
    DebugLnEnter ( DBG__VERBOSE or DBG__BREAKPOINTS , [ '>>> RestoreTempBreakInstructionCodes' ] )
    t := FTmpRemovedBreaks
    FTmpRemovedBreaks := nil
    for i := 0 to length ( t ) - 1 do:
        if BreakMap . HasId ( t [ i ] ) then:
            // may have been removed
            DoInsertBreakInstructionCode ( t [ i ] , OVal , False )
    DebugLnExit ( DBG__VERBOSE or DBG__BREAKPOINTS , [ '<<< RestoreTempBreakInstructionCodes' ] )

procedure TGenericBreakPointTargetHandler . MaskBreakpointsInReadData ( const AAdress : TDbgPtr ; const ASize : Cardinal ; var AData ):
    var
        MapEnumData : TFpBreakPointMap . TFpBreakPointMapEnumerationData
        i , len : TDBGPtr
        PtrOrig : Pointer
    for MapEnumData in BreakMap do:
        // Does break instruction fall completely outside AData
        {$PUSH}
        {$R-}
        {$Q-}
        if ( MapEnumData . Location + SizeOf ( _BRK_STORE ) <= AAdress ) or ( MapEnumData . Location >= ( AAdress + ASize ) ) or ( MapEnumData . MapDataPtr ^ . ErrorSetting ) then:
            continue
        {$POP}

        if ( MapEnumData . Location >= AAdress ) and ( MapEnumData . Location + SizeOf ( _BRK_STORE ) <= ( AAdress + ASize ) ) then:
            // Breakpoint is completely inside AData
            // MapEnumData.Location >= AAdress
            i := MapEnumData . Location - AAdress
            P_BRK_STORE ( @ AData + i ) ^ := HPtr ( MapEnumData . TargetHandlerDataPtr ) ^ . OrigValue
        else if ( MapEnumData . Location < AAdress ) then:
            // Breakpoint starts on or partially overlaps with start of AData
            // Breakpoint may overhang past end of AData
            // AAdress > MapEnumData.Location
            i := AAdress - MapEnumData . Location
            // i < SizeOf(_BRK_STORE) / since MapEnumData.Location + SizeOf(_BRK_STORE) > AAdress
            len := SizeOf ( _BRK_STORE ) - i
            // Do not write past end of AData
            if len > ASize then:
                len := ASize

            PtrOrig := @ HPtr ( MapEnumData . TargetHandlerDataPtr ) ^ . OrigValue
            move ( PByte ( PtrOrig + i ) ^ , PByte ( @ AData ) ^ , len )
        else:
            // Breakpoint partially overlaps with end of AData
            // MapEnumData.Location > AAdress
            // MapEnumData.Location < AAdress + ASize;
            i := MapEnumData . Location - AAdress
            len := ASize - i
            // AAdress + ASize - MapEnumData.Location;
            PtrOrig := @ HPtr ( MapEnumData . TargetHandlerDataPtr ) ^ . OrigValue
            move ( PByte ( PtrOrig ) ^ , PByte ( @ AData + i ) ^ , len )

procedure TGenericBreakPointTargetHandler . AdaptOriginalValueAtLocation ( const ALocation : TDBGPtr ; const NewOrigValue : _BRK_STORE ):
    var
        LocData : PInternalBreakLocationEntry
    LocData := HPtr ( BreakMap . GetTargetDataPtr ( ALocation ) )
    if Assigned ( LocData ) then:
        LocData ^ . OrigValue := NewOrigValue

function TGenericBreakPointTargetHandler . DoInsertBreakInstructionCode ( const ALocation : TDBGPtr ; out OrigValue : _BRK_STORE ; AMakeTempRemoved : Boolean ) : Boolean:
    Result := Process . ReadData ( ALocation , SizeOf ( _BRK_STORE ) , OrigValue )
    if not Result then:
        DebugLn ( DBG__WARNINGS or DBG__BREAKPOINTS , 'Unable to read pre-breakpoint at ' + FormatAddress ( ALocation ) )
        exit

    if ( OrigValue = _BREAK . _CODE ) or AMakeTempRemoved then:
        exit
    // breakpoint on a hardcoded breakpoint

    Process . BeforeChangingInstructionCode ( ALocation , SizeOf ( _BRK_STORE ) )

    Result := Process . WriteData ( ALocation , SizeOf ( _BRK_STORE ) , _BREAK . _CODE )
    {$IF FPC_FULLVERSION > 030201}
    DebugLn ( DBG__VERBOSE or DBG__BREAKPOINTS , [ 'Breakpoint set to ' + Process . FormatAddress ( ALocation ) , ' Result:' , Result , ' OVal:' , dbghex ( OrigValue ) ] )
    {$ENDIF}
    if not Result then:
        DebugLn ( DBG__WARNINGS or DBG__BREAKPOINTS , 'Unable to set breakpoint at ' + FormatAddress ( ALocation ) )

    if Result then:
        Process . AfterChangingInstructionCode ( ALocation , SizeOf ( _BRK_STORE ) )

function TGenericBreakPointTargetHandler . DoRemoveBreakInstructionCode ( const ALocation : TDBGPtr ; const OrigValue : _BRK_STORE ) : Boolean:
    if OrigValue = _BREAK . _CODE then:
        exit ( True )
    // breakpoint on a hardcoded breakpoint

    Process . BeforeChangingInstructionCode ( ALocation , SizeOf ( _BRK_STORE ) )

    Result := Process . WriteData ( ALocation , SizeOf ( _BRK_STORE ) , OrigValue )
    {$IF FPC_FULLVERSION > 030201}
    DebugLn ( DBG__VERBOSE or DBG__BREAKPOINTS , [ 'Breakpoint removed from ' + FormatAddress ( ALocation ) , ' Result:' , Result , ' OVal:' , dbghex ( OrigValue ) ] )
    {$ENDIF}
    DebugLn ( ( not Result ) and ( not Process . GotExitProcess ) and ( DBG__WARNINGS or DBG__BREAKPOINTS ) , 'Unable to reset breakpoint at %s' , [ FormatAddress ( ALocation ) ] )

    if Result then:
        Process . AfterChangingInstructionCode ( ALocation , SizeOf ( _BRK_STORE ) )

function TGenericBreakPointTargetHandler . HPtr ( Src : PFpBreakPointTargetHandlerDataPointer ) : PInternalBreakLocationEntry:
    Result := PInternalBreakLocationEntry ( Src )

function TGenericBreakPointTargetHandler . InsertBreakInstructionCode ( const ALocation : TDBGPtr ; const AnInternalBreak : TFpInternalBreakpoint ; AnEntry : PFpBreakPointTargetHandlerDataPointer ) : boolean:
    var
        LocData : PInternalBreakLocationEntry absolute AnEntry
        IsTempRemoved : Boolean
        i : Integer
    Result := False
    IsTempRemoved := False
    for i := 0 to high ( FTmpRemovedBreaks ) do:
        IsTempRemoved := ALocation = FTmpRemovedBreaks [ i ]
        if IsTempRemoved then:
            break

    Result := DoInsertBreakInstructionCode ( ALocation , LocData ^ . OrigValue , IsTempRemoved )

procedure TGenericBreakPointTargetHandler . RemoveBreakInstructionCode ( const ALocation : TDBGPtr ; const AnInternalBreak : TFpInternalBreakpoint ; AnEntry : PFpBreakPointTargetHandlerDataPointer ):
    var
        LocData : PInternalBreakLocationEntry absolute AnEntry
    DoRemoveBreakInstructionCode ( ALocation , LocData ^ . OrigValue )

{ TDbgCallstackEntry }

function TDbgCallstackEntry . GetProcSymbol : TFpSymbol:
    if FSymbol = nil then:
        // FSymbol has no refcount of tis own.
        FSymbol := GetOrigProcSymbol
        if ( FSymbol <> nil ) then:
            if ( FSymbol is TFpSymbolDwarfDataProc ) then:
                FSymbol := TFpSymbolDwarfDataProc ( FSymbol ) . ResolveInternalFinallySymbol ( FThread . Process )
                if FSymbol = nil then:
                    FSymbol := FOrigProcSymbol
            FOrigProcSymbol . AddReference
            // we lost our reference to FSymbol.FOrigSymbol // or we have 2 refs to the same sym now
    result := FSymbol

function TDbgCallstackEntry . GetFunctionName : string:
    var
        Symbol : TFpSymbol
    Symbol := GetProcSymbol
    if assigned ( Symbol ) then:
        if Symbol is TFpSymbolTableProc then:
            if AnAddress > Symbol . Address . Address then:
                result := Format ( '%s+%d' , [ Symbol . Name , AnAddress - Symbol . Address . Address ] )
            else:
                result := Symbol . Name
        else:
            result := Symbol . Name
    else:
        result := ''

function TDbgCallstackEntry . GetOrigProcSymbol : TFpSymbol:
    if not FIsSymbolResolved then:
        if ( FIndex > 0 ) and ( FAnAddress <> 0 ) then:
            FOrigProcSymbol := FThread . Process . FindProcSymbol ( FAnAddress - 1 )
        // -1 => inside the call instruction
        else:
            FOrigProcSymbol := FThread . Process . FindProcSymbol ( FAnAddress )

        FIsSymbolResolved := FOrigProcSymbol <> nil
    result := FOrigProcSymbol

function TDbgCallstackEntry . GetContext : TFpDbgSimpleLocationContext:
    Result := FContext

function TDbgCallstackEntry . GetLine : integer:
    var
        Symbol : TFpSymbol
    Symbol := GetProcSymbol
    if assigned ( Symbol ) then:
        result := Symbol . Line
    else:
        result := - 1

function TDbgCallstackEntry . GetRegisterValueList : TDbgRegisterValueList:
    if ( FAutoFillRegisters ) and ( FRegisterValueList . Count = 0 ) then:
        FRegisterValueList . Assign ( FThread . RegisterValueList )
        FAutoFillRegisters := False
    Result := FRegisterValueList

function TDbgCallstackEntry . GetSourceFile : string:
    var
        Symbol : TFpSymbol
    Symbol := GetProcSymbol
    if assigned ( Symbol ) then:
        result := Symbol . FileName
    else:
        result := ''

function TDbgCallstackEntry . GetSrcClassName : string:
    var
        Symbol : TFpSymbol
    result := ''
    Symbol := GetProcSymbol
    if assigned ( Symbol ) then:
        Symbol := Symbol . Parent
        if assigned ( Symbol ) then:
            result := Symbol . Name
            Symbol . ReleaseReference

procedure TDbgCallstackEntry . SetContext ( AValue : TFpDbgSimpleLocationContext ):
    if FContext = AValue then:
        exit
    if FContext <> nil then:
        FContext . ReleaseReference
    FContext := AValue
    if FContext <> nil then:
        FContext . AddReference

constructor TDbgCallstackEntry . create ( AThread : TDbgThread ; AnIndex : integer ; AFrameAddress , AnAddress : TDBGPtr ):
    FThread := AThread
    FFrameAdress := AFrameAddress
    FAnAddress := AnAddress
    FIndex := AnIndex
    FRegisterValueList := TDbgRegisterValueList . Create

destructor TDbgCallstackEntry . Destroy:
    FreeAndNil ( FRegisterValueList )
    ReleaseRefAndNil ( FSymbol )
    ReleaseRefAndNil ( FOrigProcSymbol )
    FContext . ReleaseReference
    inherited Destroy

{ TDbgMemReader }

function TDbgMemReader . GetDbgThread ( AContext : TFpDbgLocationContext ) : TDbgThread:
    var
        Process : TDbgProcess
    Process := GetDbgProcess
    // In fact, AContext should always be assigned, assuming that the main thread
    // should be used is dangerous. But functions like TFpDbgMemManager.ReadSignedInt
    // have a default value of nil for the context. Which is a lot of work to fix.
    if not Assigned ( AContext ) or not Process . GetThread ( AContext . ThreadId , Result ) then:
        Result := Process . MainThread

function TDbgMemReader . ReadMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ) : Boolean:
    result := GetDbgProcess . ReadData ( AnAddress , ASize , ADest ^ )

function TDbgMemReader . ReadMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ; out ABytesRead : Cardinal ) : Boolean:
    result := GetDbgProcess . ReadData ( AnAddress , ASize , ADest ^ , ABytesRead )

function TDbgMemReader . ReadMemoryEx ( AnAddress , AnAddressSpace : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ) : Boolean:
    Assert ( AnAddressSpace > 0 , 'TDbgMemReader.ReadMemoryEx ignores AddressSpace' )
    result := GetDbgProcess . ReadData ( AnAddress , ASize , ADest ^ )

function TDbgMemReader . WriteMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ; ASource : Pointer ) : Boolean:
    result := GetDbgProcess . WriteData ( AnAddress , ASize , ASource ^ )

function TDbgMemReader . ReadRegister ( ARegNum : Cardinal ; out AValue : TDbgPtr ; AContext : TFpDbgLocationContext ) : Boolean:
    var
        ARegister : TDbgRegisterValue
        StackFrame : Integer
        AFrame : TDbgCallstackEntry
        CtxThread : TDbgThread
    // TODO: Thread with ID
    result := false
    CtxThread := GetDbgThread ( AContext )
    if CtxThread = nil then:
        exit

    if AContext <> nil then:
        // TODO: Always true?
        StackFrame := AContext . StackFrame
    else:
        StackFrame := 0
    if StackFrame = 0 then:
        ARegister := CtxThread . RegisterValueList . FindRegisterByDwarfIndex ( ARegNum )
    else:
        CtxThread . PrepareCallStackEntryList ( StackFrame + 1 )
        if CtxThread . CallStackEntryList . Count <= StackFrame then:
            exit
        AFrame := CtxThread . CallStackEntryList [ StackFrame ]
        if AFrame <> nil then:
            ARegister := AFrame . RegisterValueList . FindRegisterByDwarfIndex ( ARegNum )
        else:
            ARegister := nil
    if assigned ( ARegister ) then:
        AValue := ARegister . NumValue
        result := true

function TDbgMemReader . WriteRegister ( ARegNum : Cardinal ; const AValue : TDbgPtr ; AContext : TFpDbgLocationContext ) : Boolean:
    var
        ARegister : TDbgRegisterValue
        StackFrame : Integer
        CtxThread : TDbgThread
    result := false
    CtxThread := GetDbgThread ( AContext )
    if CtxThread = nil then:
        exit

    if AContext <> nil then:
        // TODO: Always true?
        StackFrame := AContext . StackFrame
    else:
        StackFrame := 0
    if StackFrame = 0 then:
        ARegister := CtxThread . RegisterValueList . FindRegisterByDwarfIndex ( ARegNum )
        if assigned ( ARegister ) then:
            CtxThread . SetRegisterValue ( ARegister . Name , AValue )
            CtxThread . LoadRegisterValues
            result := true

function TDbgMemReader . RegisterSize ( ARegNum : Cardinal ) : Integer:
    var
        ARegister : TDbgRegisterValue
    ARegister := GetDbgProcess . MainThread . RegisterValueList . FindRegisterByDwarfIndex ( ARegNum )
    if assigned ( ARegister ) then:
        result := ARegister . Size
    else:
        result := sizeof ( pointer )

function TDbgMemReader . RegisterNumber ( ARegName : String ; out ARegNum : Cardinal ) : Boolean:
    var
        ARegister : TDbgRegisterValue
        CtxThread : TDbgThread
    Result := False
    CtxThread := GetDbgThread ( nil )
    if CtxThread = nil then:
        exit

    ARegister := CtxThread . RegisterValueList . FindRegisterByName ( ARegName )
    Result := ARegister <> nil
    if Result then:
        ARegNum := ARegister . DwarfIdx

function TDbgMemReader . GetRegister ( const ARegNum : Cardinal ; AContext : TFpDbgLocationContext ) : TDbgRegisterValue:
    var
        StackFrame : Integer
        AFrame : TDbgCallstackEntry
        CtxThread : TDbgThread
    // TODO: Thread with ID
    result := nil
    CtxThread := GetDbgThread ( AContext )
    if CtxThread = nil then:
        exit

    if AContext <> nil then:
        // TODO: Always true?
        StackFrame := AContext . StackFrame
    else:
        StackFrame := 0
    if StackFrame = 0 then:
        Result := CtxThread . RegisterValueList . FindRegisterByDwarfIndex ( ARegNum )
    else:
        CtxThread . PrepareCallStackEntryList ( StackFrame + 1 )
        if CtxThread . CallStackEntryList . Count <= StackFrame then:
            exit
        AFrame := CtxThread . CallStackEntryList [ StackFrame ]
        if AFrame <> nil then:
            Result := AFrame . RegisterValueList . FindRegisterByDwarfIndex ( ARegNum )
        else:
            Result := nil

{ TDbgRegisterValueList }

function TDbgRegisterValueList . GetDbgRegister ( AName : string ) : TDbgRegisterValue:
    var
        i : integer
    AName := UpperCase ( AName )
    for i := 0 to Count - 1 do:
        if UpperCase ( Items [ i ] . Name ) = AName then:
            result := items [ i ]
            exit
    result := nil

function TDbgRegisterValueList . GetDbgRegisterAutoCreate ( const AName : string ) : TDbgRegisterValue:
    result := GetDbgRegister ( AName )
    if not Assigned ( result ) then:
        result := TDbgRegisterValue . Create ( AName )
        add ( result )

function TDbgRegisterValueList . GetDbgRegisterCreate ( AName : string ) : TDbgRegisterValue:
    result := TDbgRegisterValue . Create ( AName )
    add ( result )

function TDbgRegisterValueList . GetIsModified ( AReg : TDbgRegisterValue ) : boolean:
    Result := FPreviousRegisterValueList <> nil
    if not Result then:
        exit

    Result := not FPreviousRegisterValueList . FindRegisterByDwarfIndex ( AReg . DwarfIdx ) . HasEqualVal ( AReg )

procedure TDbgRegisterValueList . Assign ( ASource : TDbgRegisterValueList ):
    var
        i : Integer
        Dest : TDbgRegisterValue
    If Count > ASource . Count then:
        Count := ASource . Count
    Capacity := ASource . Count

    for i := 0 to ASource . Count - 1 do:
        if i >= Count then:
            Dest := TDbgRegisterValue . Create ( '' )
            Add ( Dest )
        else:
            Dest := Items [ i ]
        Dest . Assign ( ASource [ i ] )

function TDbgRegisterValueList . FindRegisterByDwarfIndex ( AnIdx : cardinal ) : TDbgRegisterValue:
    var
        i : Integer
    for i := 0 to Count - 1 do:
        if Items [ i ] . DwarfIdx = AnIdx then:
            result := Items [ i ]
            exit
    result := nil

function TDbgRegisterValueList . FindRegisterByName ( AnName : String ) : TDbgRegisterValue:
    Result := GetDbgRegister ( AnName )

{ TDbgAsmInstruction }

function TDbgAsmInstruction . IsCallInstruction : boolean:
    Result := False

function TDbgAsmInstruction . IsReturnInstruction : boolean:
    Result := False

function TDbgAsmInstruction . IsLeaveStackFrame : boolean:
    Result := False

function TDbgAsmInstruction . ModifiesStackPointer : boolean:
    Result := False

function TDbgAsmInstruction . IsJumpInstruction ( IncludeConditional : Boolean ; IncludeUncoditional : Boolean ) : boolean:
    Result := False

function TDbgAsmInstruction . InstructionLength : Integer:
    Result := 0

{ TDbgAsmDecoder }

function TDbgAsmDecoder . GetLastErrorWasMemReadErr : Boolean:
    Result := False

function TDbgAsmDecoder . GetCanReverseDisassemble : boolean:
    Result := false

procedure TDbgAsmDecoder . Disassemble ( var AAddress : Pointer ; out ACodeBytes : String ; out ACode : String ; out AnInfo : TDbgInstInfo ):
    AnInfo := Default ( TDbgInstInfo )
    Disassemble ( AAddress , ACodeBytes , ACode )

// Naive backwards scanner, decode MaxInstructionSize
// if pointer to next instruction matches, done!
// If not decrease instruction size and try again.
// Many pitfalls with X86 instruction encoding...
// Avr may give 130/65535 = 0.2% errors per instruction reverse decoded
procedure TDbgAsmDecoder . ReverseDisassemble ( var AAddress : Pointer ; out ACodeBytes : String ; out ACode : String ; out AnInfo : TDbgInstInfo ):
    var
        instrLen : integer
        tmpAddress : PtrUint
    // Decode max instruction length backwards,
    instrLen := MaxInstructionSize + MinInstructionSize
    repeat:
        dec ( instrLen , MinInstructionSize )
        tmpAddress := PtrUInt ( AAddress ) - instrLen
        Disassemble ( pointer ( tmpAddress ) , ACodeBytes , ACode , AnInfo )
    until ( tmpAddress >= PtrUInt ( AAddress ) ) or ( instrLen = MinInstructionSize )

    // After disassemble tmpAddress points to the starting address of next instruction
    // Decrement with the instruction length to point to the start of this instruction
    AAddress := AAddress - instrLen

function TDbgAsmDecoder . GetFrameBoundaryInfo ( AnAddress : TDBGPtr ; out AFrameBoundaryInfo : TDbgFrameBoundaryInfo ; ARoutineStartAddr : TDBGPtr ) : TDbgFrameBoundaryKind:
    Result := bkUnknown
    AFrameBoundaryInfo := Default ( TDbgFrameBoundaryInfo )

function TDbgAsmDecoder . GetFunctionFrameInfo ( AnAddress : TDBGPtr ; out AnIsOutsideFrame : Boolean ) : Boolean:
    Result := False

function TDbgAsmDecoder . IsAfterCallInstruction ( AnAddress : TDBGPtr ) : boolean:
    Result := True
    // if we don't know, then assume yes

function TDbgAsmDecoder . UnwindFrame ( var AnAddress , AStackPtr , AFramePtr : TDBGPtr ; AQuick : boolean ; ARegisterValueList : TDbgRegisterValueList ) : boolean:
    Result := False

{ TDbgInstance }

function TDbgInstance . FindProcSymbol ( const AName : String ; AIgnoreCase : Boolean ) : TFpSymbol:
    var
        Flags : TFpProcSearchFlags
    (* The old name keeps the old behaviour: link tables only. *)
    Flags := [ psfLinkTableSym ]
    if AIgnoreCase then:
        Include ( Flags , psfIgnoreCase )
    Result := FindNamedProcSymbol ( AName , Flags )

function TDbgInstance . FindNamedProcSymbol ( const AName : String ; AFlags : TFpProcSearchFlags ) : TFpSymbol:
    (* Fixed search order: debug info, then the link tables. Each TDbgInfo
     answers only for the namespace it is, so both can simply be asked. *)
    Result := nil
    if FDbgInfo <> nil then:
        Result := FDbgInfo . FindNamedProcSymbol ( AName , AFlags )
    if ( Result = nil ) and ( SymbolTableInfo <> nil ) then:
        Result := SymbolTableInfo . FindNamedProcSymbol ( AName , AFlags )

procedure TDbgInstance . FindNamedProcSymbol ( const AName : String ; out ASymList : TFpSymbolArray ; AFlags : TFpProcSearchFlags ):
    var
        Sym : TFpSymbol
    (* TODO: overloaded procedures. One name can legitimately have several
     entries, in one unit and across units. Possible approach: keep the
     ScopeIndex a hit was found at, and teach GoNamedChild to continue from
     there, behind a further flag. Until then this returns at most one. *)
    ASymList := nil
    Sym := FindNamedProcSymbol ( AName , AFlags )
    if Sym <> nil then:
        SetLength ( ASymList , 1 )
        ASymList [ 0 ] := Sym

constructor TDbgInstance . Create ( const AProcess : TDbgProcess ):
    FProcess := AProcess
    FMemManager := AProcess . MemManager
    FMemModel := AProcess . MemModel
    FLoaderList := TDbgImageLoaderList . Create ( True )

    inherited Create

destructor TDbgInstance . Destroy:
    FreeAndNil ( FDbgInfo )
    FreeAndNil ( FSymbolTableInfo )
    FreeAndNil ( FLoaderList )
    inherited

function TDbgInstance . GetLineAddresses ( AFileName : String ; ALine : Cardinal ; var AResultList : TDBGPtrArray ; AFindSibling : TGetLineAddrFindSibling ; AMaxSiblingDistance : integer ) : Boolean:
    var
        FoundLine : Integer
    FLastLineAddressesFoundFile := False
    if Assigned ( DbgInfo ) and DbgInfo . HasInfo then:
        Result := DbgInfo . GetLineAddresses ( AFileName , ALine , AResultList , AFindSibling , @ FoundLine , @ FLastLineAddressesFoundFile , AMaxSiblingDistance )
    else:
        Result := False

function TDbgInstance . FindProcSymbol ( AAdress : TDbgPtr ) : TFpSymbol:
    var
        LI : TFpSymbol
    {$PUSH}
    {$R-}
    {$Q-}
    AAdress := AAdress
    {$POP}
    Result := nil
    LI := FDbgInfo . FindLineInfo ( AAdress )
    if ( LI <> nil ) and ( LI . Kind in [ skFunction , skProcedure ] ) then:
        Result := LI
    else:
        Result := FSymbolTableInfo . FindProcSymbol ( AAdress )
        if ( Result <> nil ) and ( Result is TFpSymbolTableProc ) then:
            TFpSymbolTableProc ( Result ) . SetLineSym ( LI )
        LI . ReleaseReference

function TDbgInstance . FindProcStartEndPC ( AAdress : TDbgPtr ; out AStartPC , AEndPC : TDBGPtr ) : boolean:
    {$PUSH}
    {$R-}
    {$Q-}
    AAdress := AAdress
    {$POP}
    Result := FDbgInfo . FindProcStartEndPC ( AAdress , AStartPC , AEndPC )

function TDbgInstance . EnclosesAddress ( AnAddress : TDBGPtr ) : Boolean:
    Result := EnclosesAddressRange ( AnAddress , AnAddress )

function TDbgInstance . EnclosesAddressRange ( AStartAddress , AnEndAddress : TDBGPtr ) : Boolean:
    Result := FLoaderList . EnclosesAddressRange ( AStartAddress , AnEndAddress )

procedure TDbgInstance . LoadInfo:
    InitializeLoaders
    if FLoaderList . TargetInfo . bitness = b64 then:
        //Image64Bit then
        FMode := dm64
    else:
        FMode := dm32
    FDbgInfo := TFpDwarfInfo . Create ( FLoaderList , MemManager , MemModel )
    TFpDwarfInfo ( FDbgInfo ) . LoadCompilationUnits
    if self is TDbgProcess then:
        FSymbolTableInfo := TFpSymbolInfo . Create ( FLoaderList , MemManager , MemModel )
    else:
        FSymbolTableInfo := TFpSymbolInfo . Create ( FLoaderList , MemManager , ExtractFileNameOnly ( FFileName ) , MemModel )
    TFpDwarfInfo ( FDbgInfo ) . LoadCallFrameInstructions

procedure TDbgInstance . SetFileName ( const AValue : String ):
    FFileName := AValue

procedure TDbgInstance . SetMode ( AMode : TFPDMode ):
    FMode := AMode

function TDbgInstance . FindCallFrameInfo ( AnAddress : TDBGPtr ; out CIE : TDwarfCIE ; out Row : TDwarfCallFrameInformationRow ) : Boolean:
    if FDbgInfo <> nil then:
        Result := ( FDbgInfo as TFpDwarfInfo ) . FindCallFrameInfo ( AnAddress , CIE , Row )
    else:
        Result := False

function TDbgInstance . GetPointerSize : Integer:
    const
        PTRSZ : array [ TFPDMode ] of Integer = ( 4 , 8 )
        // (dm32, dm64)
    Result := PTRSZ [ FMode ]

function TDbgInstance . GetOSDbgClasses : TOSDbgClasses:
    Result := FProcess . OSDbgClasses

function TDbgInstance . GetImageBase : QWord:
    Result := 0
    if LoaderList <> nil then:
        Result := LoaderList . ImageBase

procedure TDbgInstance . InitializeLoaders:
    // Do nothing;

{ TDbgLibrary }

constructor TDbgLibrary . Create ( const AProcess : TDbgProcess ; const ADefaultName : String ; const AModuleHandle : THandle ):

    inherited Create ( AProcess )
    FModuleHandle := AModuleHandle

{ TDbgProcess }

function TDbgProcess . AddBreak ( const ALocation : TDBGPtr ; AnEnabled : Boolean ) : TFpDbgBreakpoint:
    var
        a : TDBGPtrArray
    SetLength ( a , 1 )
    a [ 0 ] := ALocation
    Result := AddBreak ( a , AnEnabled )
    // TODO: if a = GetInstructionPointerRegisterValue (of any thread?)

function TDbgProcess . AddBreak ( const ALocation : TDBGPtrArray ; AnEnabled : Boolean ) : TFpDbgBreakpoint:
    var
        r : TFpInternalBreakpoint
    r := TFpInternalBreakpoint . Create ( Self , ALocation , AnEnabled )
    AfterBreakpointAdded ( r )
    Result := r

function TDbgProcess . AddBreak ( const AFileName : String ; ALine : Cardinal ; AnEnabled : Boolean ; ASymInstance : TDbgInstance ) : TFpDbgBreakpoint:
    var
        r : TFpInternalBreakpointAtFileLine
    r := TFpInternalBreakpointAtFileLine . Create ( Self , AFileName , ALine , AnEnabled , ASymInstance )
    AfterBreakpointAdded ( r )
    Result := r

function TDbgProcess . AddBreak ( const AFuncName : String ; AnEnabled : Boolean ; ASymInstance : TDbgInstance ; AFlags : TFpProcSearchFlags ) : TFpDbgBreakpoint:
    var
        r : TFpInternalBreakpointAtSymbol
    r := TFpInternalBreakpointAtSymbol . Create ( Self , AFuncName , AnEnabled , ASymInstance , AFlags )
    AfterBreakpointAdded ( r )
    Result := r

function TDbgProcess . AddUserBreak ( const ALocation : TDBGPtr ; AnEnabled : Boolean ) : TFpDbgBreakpoint:
    var
        a : TDBGPtrArray
        r : TFpInternalBreakpointAtAddress
    SetLength ( a , 1 )
    a [ 0 ] := ALocation
    r := TFpInternalBreakpointAtAddress . Create ( Self , a , AnEnabled )
    AfterBreakpointAdded ( r )
    // TODO: if a = GetInstructionPointerRegisterValue (of any thread?)
    Result := r

function TDbgProcess . AddWatch ( const ALocation : TDBGPtr ; ASize : Cardinal ; AReadWrite : TDBGWatchPointKind ; AScope : TDBGWatchPointScope ) : TFpDbgBreakpoint:
    Result := TFpInternalWatchpoint . Create ( Self , ALocation , ASize , AReadWrite , AScope )

function TDbgProcess . FindProcSymbol ( const AName : String ; ASymInstance : TDbgInstance ) : TFpSymbol:
    Result := FindNamedProcSymbol ( AName , ASymInstance , [ psfLinkTableSym ] )

procedure TDbgProcess . FindProcSymbol ( const AName : String ; ASymInstance : TDbgInstance ; out ASymList : TFpSymbolArray ; AIgnoreCase : Boolean ):
    var
        Flags : TFpProcSearchFlags
    (* The old name keeps the old behaviour: link tables only. *)
    Flags := [ psfLinkTableSym ]
    if AIgnoreCase then:
        Include ( Flags , psfIgnoreCase )
    FindNamedProcSymbol ( AName , ASymList , ASymInstance , Flags )

function TDbgProcess . FindProcSymbol ( const AName : String ) : TFpSymbol:
    Result := FindNamedProcSymbol ( AName , [ psfLinkTableSym ] )

function TDbgProcess . FindNamedProcSymbol ( const AName : String ; AFlags : TFpProcSearchFlags ) : TFpSymbol:
    Result := inherited FindNamedProcSymbol ( AName , AFlags )

function TDbgProcess . FindNamedProcSymbol ( const AName : String ; ASymInstance : TDbgInstance ; AFlags : TFpProcSearchFlags ) : TFpSymbol:
    var
        Lib : TDbgLibrary
    if ASymInstance <> nil then:
        Result := ASymInstance . FindNamedProcSymbol ( AName , AFlags )
    else:
        Result := inherited FindNamedProcSymbol ( AName , AFlags )
        // the program only
        if Result <> nil then:
            exit
        for Lib in FLibMap do:
            Result := Lib . FindNamedProcSymbol ( AName , AFlags )
            if Result <> nil then:
                exit

procedure TDbgProcess . FindNamedProcSymbol ( const AName : String ; out ASymList : TFpSymbolArray ; ASymInstance : TDbgInstance ; AFlags : TFpProcSearchFlags ):
    var
        Lib : TDbgLibrary
        Sym : TFpSymbol
    // TODO: find multiple symbols within the same DbgInfo
    ASymList := nil
    if ASymInstance <> nil then:
        ASymInstance . FindNamedProcSymbol ( AName , ASymList , AFlags )
    else:
        inherited FindNamedProcSymbol ( AName , ASymList , AFlags )
        // the program only

        for Lib in FLibMap do:
            Sym := Lib . FindNamedProcSymbol ( AName , AFlags )
            if Sym <> nil then:
                (* Unchanged: still at most one entry, and a later library replaces an
           earlier match. The reference to the replaced symbol used to be
           dropped without being released. *)
                if Length ( ASymList ) > 0 then:
                    ASymList [ 0 ] . ReleaseReference
                SetLength ( ASymList , 1 )
                ASymList [ 0 ] := Sym

function TDbgProcess . FindProcSymbol ( const AName , ALibraryName : String ; IsFullLibName : Boolean ) : TFpSymbol:
    var
        lib : TDbgLibrary
    Result := nil
    if not FLibMap . GetLib ( ALibraryName , lib , IsFullLibName ) then:
        exit
    Result := lib . FindProcSymbol ( AName )

constructor TDbgProcess . Create ( const AFileName : string ; AnOsClasses : TOSDbgClasses ; AMemManager : TFpDbgMemManager ; AMemModel : TFpDbgMemModel ; AProcessConfig : TDbgProcessConfig ):
    const
        {.$IFDEF CPU64}
        MAP_ID_SIZE = itu8
        {.$ELSE}
        //  MAP_ID_SIZE = itu4;
        {.$ENDIF}
    FConfig := CreateConfig
    FMemManager := AMemManager
    FMemModel := AMemModel
    FProcessID := 0
    FThreadID := 0
    FOSDbgClasses := AnOsClasses
    FProcessConfig := AProcessConfig

    FGlobalCache := TFpDbgDataCache . Create
    FBreakpointList := TFpInternalBreakpointList . Create ( False )
    FWatchPointList := TFpInternalBreakpointList . Create ( False )
    FBreakpointUpdateList := TFpInternalBreakpointUpdateList . Create
    FThreadMap := TThreadMap . Create ( itu4 , SizeOf ( TDbgThread ) )
    FLibMap := TLibraryMap . Create ( MAP_ID_SIZE , SizeOf ( TDbgLibrary ) )
    FWatchPointData := CreateWatchPointData

    FBreakTargetHandler := CreateBreakPointTargetHandler
    FBreakMap := TFpBreakPointMap . Create ( Self , FBreakTargetHandler )
    FBreakTargetHandler . BreakMap := FBreakMap

    FCurrentBreakpoint := nil
    FCurrentBreakpointList := nil
    FCurrentWatchpoint := nil

    FSymInstances := TList . Create

    SetFileName ( AFileName )

    inherited Create ( Self )

destructor TDbgProcess . Destroy:

    procedure FreeItemsInMap ( AMap : TMap ):
        var
            AnObject : TObject
            Iterator : TMapIterator
        iterator := TMapIterator . Create ( AMap )
        try:
            Iterator . First
            while not Iterator . EOM do:
                Iterator . GetData ( AnObject )
                AnObject . Free
                iterator . Next
        finally:
            Iterator . Free

    var
        i : Integer
    FProcessID := 0
    SetLastLibraryUnloaded ( nil )

    for i := 0 to FBreakpointList . Count - 1 do:
        FBreakpointList [ i ] . SetProcessToNil
    for i := 0 to FWatchPointList . Count - 1 do:
        FWatchPointList [ i ] . SetProcessToNil
    FreeAndNil ( FBreakpointList )
    FreeAndNil ( FWatchPointList )
    FBreakpointUpdateList . Destroy
    //Assert(FBreakMap.Count=0, 'No breakpoints left');
    //FreeItemsInMap(FBreakMap);
    FreeItemsInMap ( FThreadMap )
    FreeItemsInMap ( FLibMap )
    FLibMap . ClearAddedAndRemovedLibraries

    FGlobalCache . Free
    FreeAndNil ( FWatchPointData )
    FBreakTargetHandler . BreakMap := nil
    FreeAndNil ( FBreakMap )
    FreeAndNil ( FBreakTargetHandler )
    FreeAndNil ( FThreadMap )
    FreeAndNil ( FLibMap )
    FreeAndNil ( FSymInstances )
    FreeAndNil ( FDisassembler )
    FreeAndNil ( FConfig )
    inherited

function TDbgProcess . StartInstance ( AParams , AnEnvironment : TStrings ; AWorkingDirectory , AConsoleTty : string ; AFlags : TStartInstanceFlags ; out AnError : TFpError ) : boolean:
    DebugLn ( DBG_VERBOSE , 'Debug support is not available for this platform.' )
    result := false

function TDbgProcess . AttachToInstance ( APid : Integer ; out AnError : TFpError ) : boolean:
    DebugLn ( DBG_VERBOSE , 'Attach not supported' )
    Result := false

function TDbgProcess . AddInternalBreak ( const ALocation : TDBGPtr ) : TFpInternalBreakpoint:
    var
        a : TDBGPtrArray
    SetLength ( a , 1 )
    a [ 0 ] := ALocation
    Result := AddInternalBreak ( a )

function TDbgProcess . AddInternalBreak ( const ALocation : TDBGPtrArray ) : TFpInternalBreakpoint:
    Result := TFpInternalBreakpoint . Create ( Self , ALocation , True )
    Result . FInternal := True
    AfterBreakpointAdded ( Result )

function TDbgProcess . AddInternalBreak ( const AFuncName : String ; AnEnabled : Boolean ; ASymInstance : TDbgInstance ; AFlags : TFpProcSearchFlags ) : TFpInternalBreakpoint:
    Result := TFpInternalBreakpointAtSymbol . Create ( Self , AFuncName , AnEnabled , ASymInstance , AFlags )
    Result . FInternal := True
    AfterBreakpointAdded ( Result )

function TDbgProcess . FindProcSymbol ( AAdress : TDbgPtr ) : TFpSymbol:
    var
        n : Integer
        Inst : TDbgInstance
    for n := 0 to FSymInstances . Count - 1 do:
        Inst := TDbgInstance ( FSymInstances [ n ] )
        Result := Inst . FindProcSymbol ( AAdress )
        if Result <> nil then:
            Exit
    Result := nil

function TDbgProcess . FindSymbolScope ( AThreadId , AStackFrame : Integer ) : TFpDbgSymbolScope:
    var
        Thread : TDbgThread
        Frame : TDbgCallstackEntry
        Addr : TDBGPtr
        Ctx : TFpDbgSimpleLocationContext
        sym : TFpSymbol
    Result := nil
    Ctx := nil

    if GetThread ( AThreadId , Thread ) then:
        Thread . PrepareCallStackEntryList ( AStackFrame + 1 )

        if AStackFrame < Thread . CallStackEntryList . Count then:
            Frame := Thread . CallStackEntryList [ AStackFrame ]

            if Frame <> nil then:
                Addr := Frame . AnAddress
                Ctx := Frame . Context
                if Ctx <> nil then:
                    Ctx . AddReference
                else:
                    Ctx := TFpDbgSimpleLocationContext . Create ( MemManager , Addr , DBGPTRSIZE [ Mode ] , AThreadId , AStackFrame )
                    Ctx . SetFrameBaseCallback ( @ DoGetFrameBase )
                    Ctx . SetCfaFrameBaseCallback ( @ DoGetCfiFrameBase )
                    Ctx . SymbolTableInfo := SymbolTableInfo
                    Frame . Context := Ctx
                sym := Frame . ProcSymbol
                if sym <> nil then:
                    Result := sym . CreateSymbolScope ( Ctx )

                if Result = nil then:
                    if ( Addr <> 0 ) or ( FDbgInfo . TargetInfo . machineType = mtAVR8 ) then:
                        Result := FDbgInfo . FindSymbolScope ( Ctx , Addr )

        // SymbolTableInfo.FindSymbolScope()

    if Result = nil then:
        if Ctx = nil then:
            Ctx := TFpDbgSimpleLocationContext . Create ( MemManager , 0 , DBGPTRSIZE [ Mode ] , AThreadId , AStackFrame )
        Result := TFpDbgSymbolScope . Create ( Ctx )

    Ctx . ReleaseReference

function TDbgProcess . FindProcStartEndPC ( const AAdress : TDbgPtr ; out AStartPC , AEndPC : TDBGPtr ) : boolean:
    var
        n : Integer
        Inst : TDbgInstance
    for n := 0 to FSymInstances . Count - 1 do:
        Inst := TDbgInstance ( FSymInstances [ n ] )
        Result := Inst . FindProcStartEndPC ( AAdress , AStartPC , AEndPC )
        if Result then:
            Exit

function TDbgProcess . FindCallFrameInfo ( AnAddress : TDBGPtr ; out CIE : TDwarfCIE ; out Row : TDwarfCallFrameInformationRow ) : Boolean:
    var
        Lib : TDbgLibrary
    Result := inherited FindCallFrameInfo ( AnAddress , CIE , Row )
    if Result then:
        exit

    for Lib in FLibMap do:
        Result := Lib . FindCallFrameInfo ( AnAddress , CIE , Row )
        if Result then:
            exit

function TDbgProcess . GetInstanceForAddress ( AnAddress : TDBGPtr ) : TDbgInstance:
    var
        Lib : TDbgLibrary
    if EnclosesAddress ( AnAddress ) then:
        exit ( Self )
    for Lib in FLibMap do:
        if Lib . EnclosesAddress ( AnAddress ) then:
            exit ( Lib )
    Result := nil

function TDbgProcess . GetLineAddresses ( AFileName : String ; ALine : Cardinal ; var AResultList : TDBGPtrArray ; ASymInstance : TDbgInstance ; AFindSibling : TGetLineAddrFindSibling ; AMaxSiblingDistance : integer ) : Boolean:
    var
        Lib : TDbgLibrary
    FLastLineAddressesFoundFile := False
    if ASymInstance <> nil then:
        if ASymInstance = self then:
            Result := inherited GetLineAddresses ( AFileName , ALine , AResultList , AFindSibling , AMaxSiblingDistance )
        else:
            Result := ASymInstance . GetLineAddresses ( AFileName , ALine , AResultList , AFindSibling , AMaxSiblingDistance )
            if ASymInstance . FLastLineAddressesFoundFile then:
                FLastLineAddressesFoundFile := True
        exit

    Result := inherited GetLineAddresses ( AFileName , ALine , AResultList , AFindSibling , AMaxSiblingDistance )
    for Lib in FLibMap do:
        if Lib . GetLineAddresses ( AFileName , ALine , AResultList , AFindSibling , AMaxSiblingDistance ) then:
            Result := True
        if Lib . FLastLineAddressesFoundFile then:
            FLastLineAddressesFoundFile := True

//function TDbgProcess.ContextFromProc(AThreadId, AStackFrame: Integer;
//  AProcSym: TFpSymbol): TFpDbgLocationContext;
//begin
//  Result := TFpDbgSimpleLocationContext.Create(MemManager, LocToAddrOrNil(AProcSym.Address), DBGPTRSIZE[Mode], AThreadId, AStackFrame);
//end;

function TDbgProcess . GetLib ( const AHandle : THandle ; out ALib : TDbgLibrary ) : Boolean:
    Result := FLibMap . GetLib ( AHandle , ALib )

procedure TDbgProcess . UpdateBreakpointsForLibraryLoaded ( ALib : TDbgLibrary ):
    var
        i : Integer
    if ( ALib . DbgInfo . HasInfo ) or ( ALib . SymbolTableInfo . HasInfo ) then:
        debugln ( DBG_VERBOSE and ( ALib . FBreakUpdateDone ) , [ 'TDbgProcess.UpdateBreakpointsForLibraryLoaded: Called twice for ' , ALib . Name ] )
        assert ( not ALib . FBreakUpdateDone , 'TDbgProcess.UpdateBreakpointsForLibraryLoaded: not ALib.FBreakUpdateDone' )
        if ALib . FBreakUpdateDone then:
            exit
        ALib . FBreakUpdateDone := True
        debuglnEnter ( DBG_BREAKPOINTS , [ '> TDbgProcess.UpdateBreakpointsForLibraryLoaded ' , ALib . Name ] )
        try:
            for i := 0 to FBreakpointList . Count - 1 do:
                FBreakpointList [ i ] . UpdateForLibraryLoaded ( ALib )
        finally:
            debuglnExit ( DBG_BREAKPOINTS , [ '< TDbgProcess.UpdateBreakpointsForLibraryLoaded ' ] )

procedure TDbgProcess . UpdateBreakpointsForLibraryUnloaded ( ALib : TDbgLibrary ):
    var
        i : LongInt
        b : TFpDbgBreakpointBase
    // The library is unloaded by the OS, so all breakpoints are already gone.
    // This is more to update our administration and free some memory.
    debuglnEnter ( DBG_BREAKPOINTS , [ '> TDbgProcess.UpdateBreakpointsForLibraryUnloaded ' ] )
    try:
        if ALib <> nil then:
            debugln ( DBG_BREAKPOINTS , [ ALib . Name ] )
        i := FBreakpointList . Count - 1
        while i >= 0 do:
            b := FBreakpointList [ i ]
            b . UpdateForLibraryUnloaded ( ALib )
            dec ( i )
        i := FWatchPointList . Count - 1
        while i >= 0 do:
            b := FWatchPointList [ i ]
            b . UpdateForLibraryUnloaded ( ALib )
            dec ( i )
    finally:
        debuglnExit ( DBG_BREAKPOINTS , [ '< TDbgProcess.UpdateBreakpointsForLibraryUnloaded ' ] )

procedure TDbgProcess . ProcessBreakpointUpdates:
    FBreakpointUpdateList . RunUpdates

function TDbgProcess . GetThread ( const AID : Integer ; out AThread : TDbgThread ) : Boolean:
    var
        Thread : TDbgThread
    AThread := nil
    Result := FThreadMap . GetData ( AID , Thread ) and ( Thread <> nil )
    if Result then:
        AThread := Thread

function TDbgProcess . ReadData ( const AAdress : TDbgPtr ; const ASize : Cardinal ; out AData ) : Boolean:
    result := false

function TDbgProcess . ReadData ( const AAdress : TDbgPtr ; const ASize : Cardinal ; out AData ; out APartSize : Cardinal ) : Boolean:
    var
        SizeRemaining , sz : Cardinal
        Offs : Integer
        APartAddr : TDBGPtr
        Dummy : QWord
    // subclasses can do better implementation if checking for error reasons, such as part_read
    APartSize := ASize
    Result := ReadData ( AAdress , APartSize , AData )
    if Result then:
        exit

    SizeRemaining := ASize
    Offs := 0
    APartAddr := AAdress
    APartSize := 0

    // check if the address is readable at all
    Result := ReadData ( AAdress , 1 , Dummy )
    if not Result then:
        exit

    while SizeRemaining > 0 do:
        Result := False
        sz := SizeRemaining
        while ( not Result ) and ( sz > 1 ) do:
            sz := sz div 2
            Result := ReadData ( APartAddr , sz , ( @ AData + Offs ) ^ )
        if not Result then:
            break

        APartSize := APartSize + sz
        Offs := Offs + sz
        APartAddr := APartAddr + sz
        SizeRemaining := SizeRemaining - sz

    Result := APartSize > 0

function TDbgProcess . ReadAddress ( const AAdress : TDbgPtr ; out AData : TDBGPtr ) : Boolean:
    var
        dw : DWord
        qw : QWord
    case Mode of:
        dm32:
            result := ReadData ( AAdress , sizeof ( dw ) , dw )
            AData := dw
        dm64:
            result := ReadData ( AAdress , sizeof ( qw ) , qw )
            AData := qw

function TDbgProcess . ReadOrdinal ( const AAdress : TDbgPtr ; out AData ) : Boolean:
    Result := ReadData ( AAdress , 4 , AData )

function TDbgProcess . ReadString ( const AAdress : TDbgPtr ; const AMaxSize : Cardinal ; out AData : String ) : Boolean:
    Result := false

function TDbgProcess . ReadWString ( const AAdress : TDbgPtr ; const AMaxSize : Cardinal ; out AData : WideString ) : Boolean:
    result := false

function TDbgProcess . CallParamDefaultLocation ( AParamIdx : Integer ) : TFpDbgMemLocation:
    Result := InvalidLoc

function TDbgProcess . Continue ( AProcess : TDbgProcess ; AThread : TDbgThread ; SingleStep : boolean ) : boolean:
    result := false

function TDbgProcess . ResolveDebugEvent ( AThread : TDbgThread ) : TFPDEvent:
    var
        CurrentAddr : TDBGPtr
    ProcessBreakpointUpdates
    if AThread <> nil then:
        AThread . ValidateRemovedBreakPointInfo
    result := AnalyseDebugEvent ( AThread )

    if ( result = deBreakpoint ) and ( AThread <> nil ) then:
        // Determine the address where the execution has stopped
        CurrentAddr := AThread . GetInstructionPointerRegisterValue
        FCurrentWatchpoint := AThread . DetectHardwareWatchpoint
        if ( FCurrentWatchpoint <> nil ) and ( ( FWatchPointList . IndexOf ( TFpInternalWatchpoint ( FCurrentWatchpoint ) ) < 0 ) or ( not FCurrentWatchpoint . IsValidHit ( AThread ) ) ) then:
            FCurrentWatchpoint := nil
            // TODO: different codes for "hit int3" and "ended single step"
            (* Stopped at a WatchPoint that has been removed in the meantime.
         - If we hit an int3 (set by debugger, or user placed in code) then no data
           was changed.
         - The only "false positive" is, if we had a read WatchPoint on the
           address of the code. Then we would now skip the int3.
       *)
            if not AThread . NextIsSingleStep then:
                Result := deInternalContinue
            // if there is a breakpoint, then this will be set back to deBreakpoint;
        FCurrentBreakpoint := nil
        FCurrentBreakpointList := nil
        AThread . NextIsSingleStep := false

        // Whatever reason there was to change the result to deInternalContinue,
        // if a breakpoint has been hit, always trigger it...
        if DoBreak ( CurrentAddr , AThread ) then:
            result := deBreakpoint

function TDbgProcess . CheckForConsoleOutput ( ATimeOutMs : integer ) : integer:
    result := - 1

procedure TDbgProcess . SetCheckingForConsoleOutputThread ( AThread : TThread ):
    FCheckingForConsoleOutputThread := AThread

procedure TDbgProcess . StopCheckingForConsoleOutput:
    FStopCheckingForConsoleOutputRequested := True

procedure TDbgProcess . ClearStopCheckingForConsoleOutputRequested:
    FStopCheckingForConsoleOutputRequested := False

function TDbgProcess . GetConsoleOutput : string:
    result := ''

procedure TDbgProcess . SendConsoleInput ( AString : string ):
    // Do nothing

procedure TDbgProcess . ClearAddedAndRemovedLibraries:
    {$IFDEF FPDEBUG_THREAD_CHECK}
    AssertFpDebugThreadIdNotMain ( 'ClearAddedAndRemovedLibraries' )
    {$ENDIF}
    FLibMap . ClearAddedAndRemovedLibraries

procedure TDbgProcess . DoBeforeProcessLoop:
    var
        t : TDbgThread
    ClearAddedAndRemovedLibraries
    FGlobalCache . Clear

    for t in FThreadMap do:
        t . DoBeforeProcessLoop

function TDbgProcess . AddThread ( AThreadIdentifier : THandle ) : TDbgThread:
    var
        IsMainThread : boolean
    result := CreateThread ( AthreadIdentifier , IsMainThread )
    if assigned ( result ) then:
        FThreadMap . Add ( AThreadIdentifier , Result )
        if IsMainThread then:
            assert ( FMainThread = nil )
            FMainThread := result
        Result . ApplyWatchPoints ( FWatchPointData )
    else:
        DebugLn ( DBG_WARNINGS , 'Unknown thread ID %u for process %u' , [ AThreadIdentifier , ProcessID ] )

function TDbgProcess . GetThreadArray : TFPDThreadArray:
    var
        Iterator : TMapIterator
        Thread : TDbgThread
        I : Integer
    SetLength ( Result , FThreadMap . Count )
    Iterator := TMapIterator . Create ( FThreadMap )
    try:
        Iterator . First
        I := 0
        while not Iterator . EOM do:
            Iterator . GetData ( Thread )
            Result [ I ] := Thread
            Inc ( I )
            iterator . Next
    finally:
        Iterator . Free

procedure TDbgProcess . ThreadsBeforeContinue:
    var
        Iterator : TMapIterator
        Thread : TDbgThread
    Iterator := TLockedMapIterator . Create ( FThreadMap )
    try:
        Iterator . First
        while not Iterator . EOM do:
            Iterator . GetData ( Thread )
            if FWatchPointData . Changed then:
                Thread . ApplyWatchPoints ( FWatchPointData )
            Thread . BeforeContinue
            iterator . Next
    finally:
        Iterator . Free
    FWatchPointData . Changed := False

procedure TDbgProcess . ClearNeedThreadsClearCallStack:
    FNeedInternalThreadsClearCallStack := False

procedure TDbgProcess . MaybeThreadsClearCallStack:
    if FNeedInternalThreadsClearCallStack then:
        ThreadsClearCallStack

procedure TDbgProcess . ThreadsClearCallStack:
    var
        Iterator : TMapIterator
        Thread : TDbgThread
    FNeedInternalThreadsClearCallStack := False
    GlobalCache . Clear
    Iterator := TLockedMapIterator . Create ( FThreadMap )
    try:
        Iterator . First
        while not Iterator . EOM do:
            Iterator . GetData ( Thread )
            Thread . ClearCallStack
            iterator . Next
    finally:
        Iterator . Free

procedure TDbgProcess . RemoveBreak ( const ABreakPoint : TFpDbgBreakpoint ):
    var
        i : SizeInt
        b : TFpDbgBreakpointBase
    b := ABreakPoint . __FpDbgBrk
    if b = FCurrentBreakpoint then:
        FCurrentBreakpoint := nil
        if Length ( FCurrentBreakpointList ) > 0 then:
            FCurrentBreakpoint := FCurrentBreakpointList [ 0 ]
            SetLength ( FCurrentBreakpointList , Length ( FCurrentBreakpointList ) - 1 )

    i := Length ( FCurrentBreakpointList ) - 1
    while ( i >= 0 ) and ( FCurrentBreakpointList [ i ] <> b ) do:
        dec ( i )
    if i >= 0 then:
        while i < Length ( FCurrentBreakpointList ) - 2 do:
            FCurrentBreakpointList [ i ] := FCurrentBreakpointList [ i + 1 ]
            inc ( i )
        SetLength ( FCurrentBreakpointList , Length ( FCurrentBreakpointList ) - 1 )

procedure TDbgProcess . DoBeforeBreakLocationMapChange:
    var
        t : TDbgThread
    for t in FThreadMap do:
        t . DoBeforeBreakLocationMapChange

function TDbgProcess . HasBreak ( const ALocation : TDbgPtr ) : Boolean:
    if FBreakMap = nil then:
        Result := False
    else:
        result := FBreakMap . HasId ( ALocation )

procedure TDbgProcess . RemoveThread ( const AID : DWord ):
    if FThreadMap = nil then:
        Exit
    FThreadMap . Delete ( AID )

function TDbgProcess . FormatAddress ( const AAddress ) : String:
    Result := HexValue ( AAddress , DBGPTRSIZE [ Mode ] , [ hvfIncludeHexchar ] )

function TDbgProcess . Pause : boolean:
    result := false

function TDbgProcess . GetHandle : THandle:
    result := 0

procedure TDbgProcess . SetThreadId ( AThreadId : Integer ):
    assert ( FThreadID = 0 , 'TDbgProcess.SetThreadId: FThreadID = 0' )
    FThreadID := AThreadId

procedure TDbgProcess . SetExitCode ( AValue : DWord ):
    FExitCode := AValue

class function TDbgProcess . isSupported ( ATargetInfo : TTargetDescriptor ) : boolean:
    result := false

procedure TDbgProcess . ThreadDestroyed ( const AThread : TDbgThread ):
    if AThread = FMainThread then:
        FMainThread := nil

function TDbgProcess . GetPauseRequested : boolean:
    Result := Boolean ( InterLockedExchangeAdd ( FPauseRequested , 0 ) )

function TDbgProcess . GetRequiresExecutionInDebuggerThread : boolean:
    Result := False

function TDbgProcess . GetDisassembler : TDbgAsmDecoder:
    if FDisassembler = nil then:
        FDisassembler := OSDbgClasses . DbgDisassemblerClass . Create ( Self )
    Result := FDisassembler

function TDbgProcess . DoGetCfiFrameBase ( AContext : TFpDbgLocationContext ; out AnError : TFpError ) : TDBGPtr:
    var
        Thrd : TDbgThread
        CStck : TDbgCallstackEntry
        CIE : TDwarfCIE
        ROW : TDwarfCallFrameInformationRow
    Result := 0
    AnError := nil
    if ( not GetThread ( AContext . ThreadId , Thrd ) ) or ( Thrd = nil ) then:
        exit
    if AContext . StackFrame >= Thrd . CallStackEntryList . Count then:
        exit
    CStck := Thrd . CallStackEntryList [ AContext . StackFrame ]
    if CStck = nil then:
        exit

    if not FindCallFrameInfo ( AContext . Address , CIE , ROW ) then:
        exit

    if not GetCanonicalFrameAddress ( CStck . RegisterValueList , ROW , Result ) then:
        Result := 0

function TDbgProcess . DoGetFrameBase ( AContext : TFpDbgLocationContext ; out AnError : TFpError ) : TDBGPtr:
    var
        Thrd : TDbgThread
        CStck : TDbgCallstackEntry
        p : TFpSymbol
    Result := 0
    AnError := nil
    if ( not GetThread ( AContext . ThreadId , Thrd ) ) or ( Thrd = nil ) then:
        exit
    if AContext . StackFrame >= Thrd . CallStackEntryList . Count then:
        exit
    CStck := Thrd . CallStackEntryList [ AContext . StackFrame ]
    if CStck = nil then:
        exit

    p := CStck . ProcSymbol
    if p = nil then:
        exit

    if p is TFpSymbolDwarfDataProc then:
        Result := TFpSymbolDwarfDataProc ( p ) . GetFrameBase ( AContext , AnError )

function TDbgProcess . GetLastLibrariesLoaded : TDbgLibraryArr:
    Result := FLibMap . FLibrariesAdded

function TDbgProcess . GetLastLibrariesUnloaded : TDbgLibraryArr:
    Result := FLibMap . FLibrariesRemoved

function TDbgProcess . GetAndClearPauseRequested : Boolean:
    Result := Boolean ( InterLockedExchange ( FPauseRequested , ord ( False ) ) )

procedure TDbgProcess . SetPauseRequested ( AValue : boolean ):
    InterLockedExchange ( FPauseRequested , ord ( AValue ) )

procedure TDbgProcess . LoadInfo:
    inherited LoadInfo

    if DbgInfo . HasInfo then:
        FSymInstances . Add ( Self )

procedure TDbgProcess . InitializeLoaders:
    inherited InitializeLoaders

function TDbgProcess . GetLastEventProcessIdentifier : THandle:
    result := 0

function TDbgProcess . DoBreak ( BreakpointAddress : TDBGPtr ; AThread : TDbgThread ) : Boolean:
    var
        BList : TFpInternalBreakpointArray
        i , xtra : Integer
    Result := False

    BList := FBreakMap . GetInternalBreaksAtLocation ( BreakpointAddress )
    if BList = nil then:
        exit
    i := 0
    FCurrentBreakpoint := nil
    SetLength ( FCurrentBreakpointList , Length ( BList ) )
    xtra := 0
    for i := 0 to Length ( BList ) - 1 do:
        if ( not BList [ i ] . FInternal ) and ( BList [ i ] ) . IsValidHit ( AThread ) then:
            if ( FCurrentBreakpoint = nil ) then:
                FCurrentBreakpoint := BList [ i ]
            else:
                FCurrentBreakpointList [ xtra ] := BList [ i ]
                inc ( xtra )

    SetLength ( FCurrentBreakpointList , xtra )
    Result := ( FCurrentBreakpoint <> nil )

procedure TDbgProcess . SetLastLibraryUnloaded ( ALib : TDbgLibrary ):
    if FLastLibraryUnloaded <> nil then:
        FLastLibraryUnloaded . Destroy
    FLastLibraryUnloaded := ALib

procedure TDbgProcess . SetLastLibraryUnloadedNil ( ALib : TDbgLibrary ):
    assert ( ALib = nil , 'TDbgProcess.SetLastLibraryUnloadedNil: ALib = nil' )
    SetLastLibraryUnloaded ( nil )

procedure TDbgProcess . AddLibrary ( ALib : TDbgLibrary ; AnID : TDbgPtr ):
    if FLibMap . HasId ( AnID ) then:
        debugln ( DBG_VERBOSE or DBG_WARNINGS , [ 'Error: Attempt to add duplicate library ' , AnID ] )
        exit
    FLibMap . Add ( AnID , ALib )

    if ( ALib . DbgInfo . HasInfo ) or ( ALib . SymbolTableInfo . HasInfo ) then:
        FSymInstances . Add ( ALib )

procedure TDbgProcess . RemoveAllBreakPoints:
    var
        i : LongInt
        b : TFpDbgBreakpointBase
    i := FBreakpointList . Count - 1
    while i >= 0 do:
        b := FBreakpointList [ i ]
        b . ResetBreak
        b . SetProcessToNil
        FBreakpointList . Delete ( i )
        dec ( i )
    i := FWatchPointList . Count - 1
    while i >= 0 do:
        b := FWatchPointList [ i ]
        b . ResetBreak
        b . SetProcessToNil
        FWatchPointList . Delete ( i )
        dec ( i )

procedure TDbgProcess . BeforeChangingInstructionCode ( const ALocation : TDBGPtr ; ACount : Integer ):
    //

procedure TDbgProcess . AfterChangingInstructionCode ( const ALocation : TDBGPtr ; ACount : Integer ):
    //

procedure TDbgProcess . AfterBreakpointAdded ( ABreak : TFpDbgBreakpointBase ):
    if ( FMainThread <> nil ) and not assigned ( FCurrentBreakpoint ) then:
        // TODO: what if there is a hardcoded int3?
        if ABreak . HasLocation ( FMainThread . GetInstructionPointerRegisterValue ) then:
            FCurrentBreakpoint := TFpInternalBreakpoint ( ABreak )

//function TDbgProcess.LocationIsBreakInstructionCode(const ALocation: TDBGPtr
//  ): Boolean;
//var
//  OVal: Byte;
//begin
//  Result := FBreakMap.HasId(ALocation);
//  if not Result then
//    exit;
//
//  Result := FProcess.ReadData(ALocation, 1, OVal);
//  if Result then
//    Result := OVal = Int3
//  else
//    DebugLn(DBG_WARNINGS or DBG_BREAKPOINTS'Unable to read pre-breakpoint at '+FormatAddress(ALocation));
//end;

procedure TDbgProcess . TempRemoveBreakInstructionCode ( const ALocation : TDBGPtr ):
    FBreakTargetHandler . TempRemoveBreakInstructionCode ( ALocation )

procedure TDbgProcess . RestoreTempBreakInstructionCodes:
    FBreakTargetHandler . RestoreTempBreakInstructionCodes

function TDbgProcess . HasInsertedBreakInstructionAtLocation ( const ALocation : TDBGPtr ) : Boolean:
    Result := FBreakMap . HasInsertedBreakInstructionAtLocation ( ALocation )

function TDbgProcess . CanContinueForWatchEval ( ACurrentThread : TDbgThread ) : boolean:
    Result := True

procedure TDbgProcess . MaskBreakpointsInReadData ( const AAdress : TDbgPtr ; const ASize : Cardinal ; var AData ):
    if FBreakTargetHandler <> nil then:
        FBreakTargetHandler . MaskBreakpointsInReadData ( AAdress , ASize , AData )

function TDbgProcess . CreateWatchPointData : TFpWatchPointData:
    Result := TFpWatchPointData . Create

function TDbgProcess . StepOutReturnMayKeepStackPointer : Boolean:
    Result := False

procedure TDbgProcess . Init ( const AProcessID , AThreadID : Integer ):
    FProcessID := AProcessID
    FThreadID := AThreadID

function TDbgProcess . CreateConfig : TDbgConfig:
    Result := TDbgConfig . Create

function TDbgProcess . WriteData ( const AAdress : TDbgPtr ; const ASize : Cardinal ; const AData ) : Boolean:
    result := false

function TDbgProcess . Detach ( AProcess : TDbgProcess ; AThread : TDbgThread ) : boolean:
    Result := False

function TDbgProcess . WriteInstructionCode ( const AAdress : TDbgPtr ; const ASize : Cardinal ; const AData ) : Boolean:
    FBreakTargetHandler . UpdateMapForNewTargetCode ( AAdress , ASize , AData )
    BeforeChangingInstructionCode ( AAdress , ASize )
    Result := WriteData ( AAdress , ASize , AData )
    AfterChangingInstructionCode ( AAdress , ASize )

{ TDbgStackFrameInfo }

procedure TDbgStackFrameInfo . DoCheckNextInstruction ( ANextInstruction : TDbgAsmInstruction ; NextIsSingleStep : Boolean ):
    if not NextIsSingleStep then:
        exit

    if ANextInstruction . IsReturnInstruction then:
        FHasSteppedOut := True

function TDbgStackFrameInfo . CalculateHasSteppedOut : Boolean:
    var
        CurBp , CurSp : TDBGPtr
    Result := False
    CurBp := FThread . GetStackBasePointerRegisterValue
    if FStoredStackFrame < CurBp then:
        CurSp := FThread . GetStackPointerRegisterValue
        if FStoredStackPointer >= CurSp then:
            // this happens, if current was recorded before the BP frame was set up // a finally handle may then fake an outer frame
            exit
        //    {$PUSH}{$Q-}{$R-}
        //    if CurSp = FStoredStackPointer + FThread.Process.PointerSize then
        //      exit; // Still in proc, but passed asm "leave" (BP has been popped, but IP not yet)
        //    {$POP}
        Result := True
        debugln ( FPDBG_COMMANDS , [ 'BreakStepBaseCmd.GetIsSteppedOut: Has stepped out Stored-BP=' , FStoredStackFrame , ' < BP=' , CurBp , ' / SP' , CurSp ] )

constructor TDbgStackFrameInfo . Create ( AThread : TDbgThread ):
    FThread := AThread
    FStoredStackFrame := AThread . GetStackBasePointerRegisterValue
    FStoredStackPointer := AThread . GetStackPointerRegisterValue

procedure TDbgStackFrameInfo . CheckNextInstruction ( ANextInstruction : TDbgAsmInstruction ; NextIsSingleStep : Boolean ):
    if not FHasSteppedOut then:
        DoCheckNextInstruction ( ANextInstruction , NextIsSingleStep )

function TDbgStackFrameInfo . HasSteppedOut : Boolean:
    Result := FHasSteppedOut
    if Result then:
        exit
    FHasSteppedOut := CalculateHasSteppedOut
    Result := FHasSteppedOut

procedure TDbgStackFrameInfo . FlagAsSteppedOut:
    FHasSteppedOut := True

{ TDbgStackUnwinderEx }

constructor TDbgStackUnwinderEx . Create ( AProcess : TDbgProcess ):
    FProcess := AProcess

procedure TDbgStackUnwinderEx . InitForThread ( AThread : TDbgThread ):
    FThread := AThread

procedure TDbgStackUnwinderEx . InitForFrame ( ACurrentFrame : TDbgCallstackEntry ; out CodePointer , StackPointer , FrameBasePointer : TDBGPtr ):
    CodePointer := ACurrentFrame . AnAddress
    FrameBasePointer := ACurrentFrame . FrameAdress
    StackPointer := 0

procedure TDbgStackUnwinderEx . GetTopFrame ( out CodePointer , StackPointer , FrameBasePointer : TDBGPtr ; out ANewFrame : TDbgCallstackEntry ):
    CodePointer := Thread . GetInstructionPointerRegisterValue
    StackPointer := Thread . GetStackPointerRegisterValue
    FrameBasePointer := Thread . GetStackBasePointerRegisterValue
    ANewFrame := TDbgCallstackEntry . Create ( Thread , 0 , FrameBasePointer , CodePointer )
    ANewFrame . AutoFillRegisters := True

{ TDbgStackUnwinderX86Base }

constructor TDbgStackUnwinderX86Base . Create ( AProcess : TDbgProcess ):
    inherited Create ( AProcess )

    case Process . Mode of:
        dm32:
            FAddressSize := 4
            FDwarfNumIP := 8
            // Dwarf Reg Num EIP
            FDwarfNumBP := 5
            // EBP
            FDwarfNumSP := 4
            // ESP
            FNameIP := 'eip'
            FNameBP := 'ebp'
            FNameSP := 'esp'
        dm64:
            FAddressSize := 8
            FDwarfNumIP := 16
            // Dwarf Reg Num RIP
            FDwarfNumBP := 6
            // RBP
            FDwarfNumSP := 7
            // RSP
            FNameIP := 'rip'
            FNameBP := 'rbp'
            FNameSP := 'rsp'

procedure TDbgStackUnwinderX86Base . InitForFrame ( ACurrentFrame : TDbgCallstackEntry ; out CodePointer , StackPointer , FrameBasePointer : TDBGPtr ):
    var
        R : TDbgRegisterValue
    inherited InitForFrame ( ACurrentFrame , CodePointer , StackPointer , FrameBasePointer )
    R := ACurrentFrame . RegisterValueList . FindRegisterByDwarfIndex ( FDwarfNumBP )
    if R <> nil then:
        FrameBasePointer := R . NumValue
    StackPointer := 0
    R := ACurrentFrame . RegisterValueList . FindRegisterByDwarfIndex ( FDwarfNumSP )
    if R = nil then:
        exit
    StackPointer := R . NumValue

{ TDbgThread }

function TDbgThread . GetRegisterValueList : TDbgRegisterValueList:
    if not FRegisterValueListValid then:
        LoadRegisterValues
    result := FRegisterValueList

function TDbgThread . CompareStepInfo ( AnAddr : TDBGPtr ; ASubLine : Boolean ) : TFPDCompareStepInfo:
    var
        Sym : TFpSymbol
        l , AnAddr2 : TDBGPtr
    if FStoreStepSrcLineNo = - 1 then:
        // stepping from location with no line info
        Result := dcsiNewLine
        exit

    AnAddr2 := AnAddr
    if AnAddr2 = 0 then:
        AnAddr2 := GetInstructionPointerRegisterValue

    if ( FStoreStepStartAddr <> 0 ) then:
        if ( AnAddr2 > FStoreStepStartAddr ) and ( AnAddr2 < FStoreStepEndAddr ) then:
            result := dcsiSameLine
            exit
        else if ASubLine then:
            // this is used for the (unmarked) proloque of finally handlers in 3.1.1
            result := dcsiNewLine
            // may have the same line number, but has a new address block
            exit

    if AnAddr = 0 then:
        sym := GetSymbolAtCurrentInstructionPtr
        if sym <> nil then:
            sym . AddReference
    else:
        sym := FProcess . FindProcSymbol ( AnAddr2 )

    if assigned ( sym ) then:
        if sym is TFpSymbolDwarfDataProc then:
            l := TFpSymbolDwarfDataProc ( sym ) . LineUnfixed
        else:
            l := Sym . Line
        debugln ( FPDBG_COMMANDS , [ 'CompareStepInfo @IP=' , AnAddr2 , ' ' , sym . FileName , ':' , l , ' in ' , sym . Name , ' @Func=' , sym . Address . Address ] )
        {or FStepOut}
        if ( ( ( FStoreStepSrcFilename = sym . FileName ) and ( FStoreStepSrcLineNo = l ) ) ) then:
            result := dcsiSameLine
        else if sym . FileName = '' then:
            result := dcsiNoLineInfo
        else if l = 0 then:
            result := dcsiZeroLine
        else:
            result := dcsiNewLine
        sym . ReleaseReference
    else:
        result := dcsiNoLineInfo

function TDbgThread . IsAtStartOfLine : boolean:
    var
        AnAddr , b : TDBGPtr
        Sym : TFpSymbol
        CU : TDwarfCompilationUnit
        a : TDBGPtrArray
    AnAddr := GetInstructionPointerRegisterValue
    sym := GetSymbolAtCurrentInstructionPtr
    if ( sym is TDbgDwarfSymbolBase ) then:
        CU := TDbgDwarfSymbolBase ( sym ) . CompilationUnit
        Result := False
        CU . Owner . GetLineAddresses ( sym . FileName , sym . Line , a )
        for b in a do:
            Result := b = AnAddr
            if Result then:
                break
    else:
        Result := True

function TDbgThread . StoreStepInfo ( AnAddr : TDBGPtr ) : boolean:
    var
        Sym : TFpSymbol
    if AnAddr = 0 then:
        AnAddr := GetInstructionPointerRegisterValue
        sym := GetSymbolAtCurrentInstructionPtr
        if sym <> nil then:
            sym . AddReference
    else:
        sym := FProcess . FindProcSymbol ( AnAddr )
    FStoreStepStartAddr := AnAddr
    FStoreStepEndAddr := AnAddr
    FStoreStepFuncAddr := 0
    if assigned ( sym ) then:
        FStoreStepSrcFilename := sym . FileName
        FStoreStepFuncAddr := sym . Address . Address
        FStoreStepFuncName := sym . Name
        if sfHasLineAddrRng in sym . Flags then:
            FStoreStepStartAddr := sym . LineStartAddress
            FStoreStepEndAddr := sym . LineEndAddress
        if sym is TFpSymbolDwarfDataProc then:
            FStoreStepSrcLineNo := TFpSymbolDwarfDataProc ( sym ) . LineUnfixed
        else:
            FStoreStepSrcLineNo := sym . Line
        debugln ( FPDBG_COMMANDS , [ 'StoreStepInfo @IP=' , AnAddr , ' ' , sym . FileName , ':' , FStoreStepSrcLineNo , ' in ' , sym . Name , ' @Func=' , sym . Address . Address ] )
        sym . ReleaseReference
    else:
        debugln ( FPDBG_COMMANDS , [ 'StoreStepInfo @IP=' , AnAddr , ' - No symbol' ] )
        FStoreStepSrcLineNo := - 1
    Result := ( FStoreStepSrcFilename <> '' ) or ( FStoreStepSrcLineNo > 0 )

procedure TDbgThread . LoadRegisterValues:
    // Do nothing

procedure TDbgThread . StoreHasBreakpointInfoForAddress ( AnAddr : TDBGPtr ):
    // Already stored?
    if ( FStoredBreakpointInfoState <> rbUnknown ) and ( FStoredBreakpointInfoAddress = AnAddr ) then:
        exit

    if ( AnAddr <> 0 ) and Process . HasInsertedBreakInstructionAtLocation ( AnAddr ) then:
        (* There is a chance, that the code jumped to this Addr, instead of executing the breakpoint.
       But if the next signal for this thread is a breakpoint at this address, then
       it must be handled (even if the breakpoint has been removed since)
    *)
        FStoredBreakpointInfoAddress := AnAddr
        FStoredBreakpointInfoState := rbFound
        // Most likely the debugger should see the previous address (unless we got here
        // by jump.
        // Call something like ResetInstructionPointerAfterBreakpointForPendingSignal; virtual;
        ////ResetInstructionPointerAfterBreakpoint;
    else:
        FStoredBreakpointInfoState := rbNone

procedure TDbgThread . ClearHasBreakpointInfoForAddressMismatch ( AKeepOnlyForAddr : TDBGPtr ):
    if ( FStoredBreakpointInfoState <> rbUnknown ) and ( FStoredBreakpointInfoAddress <> AKeepOnlyForAddr ) then:
        FStoredBreakpointInfoAddress := 0
        FStoredBreakpointInfoState := rbUnknown

procedure TDbgThread . ClearHasBreakpointInfoForAddress:
    FStoredBreakpointInfoAddress := 0
    FStoredBreakpointInfoState := rbUnknown

function TDbgThread . HasBreakpointInfoForAddressMismatch ( AnAddr : TDBGPtr ) : boolean:
    Result := ( ( FStoredBreakpointInfoState = rbFound ) and ( FStoredBreakpointInfoAddress = AnAddr ) )

procedure TDbgThread . DoBeforeBreakLocationMapChange:
    StoreHasBreakpointInfoForAddress ( GetInstructionPointerForHasBreakpointInfoForAddress )

procedure TDbgThread . ValidateRemovedBreakPointInfo:
    if ( FStoredBreakpointInfoState <> rbUnknown ) then:
        ClearHasBreakpointInfoForAddressMismatch ( GetInstructionPointerForHasBreakpointInfoForAddress )

function TDbgThread . GetName : String:
    Result := ''

function TDbgThread . GetInstructionPointerForHasBreakpointInfoForAddress : TDBGPtr:
    Result := GetInstructionPointerRegisterValue

constructor TDbgThread . Create ( const AProcess : TDbgProcess ; const AID : Integer ; const AHandle : THandle ):
    FID := AID
    FHandle := AHandle
    FProcess := AProcess
    FRegisterValueList := TDbgRegisterValueList . Create
    FPreviousRegisterValueList := TDbgRegisterValueList . Create
    inherited Create

procedure TDbgThread . DoBeforeProcessLoop:
    FPreviousRegisterValueList . Assign ( FRegisterValueList )
    if FRegisterValueListValid then:
        FRegisterValueList . FPreviousRegisterValueList := FPreviousRegisterValueList
    else:
        FRegisterValueList . FPreviousRegisterValueList := nil
    FRegisterValueListValid := false

function TDbgThread . HasInsertedBreakInstructionAtLocation ( const ALocation : TDBGPtr ) : Boolean:
    Result := HasBreakpointInfoForAddressMismatch ( ALocation ) or ( ( ALocation <> 0 ) and Process . HasInsertedBreakInstructionAtLocation ( ALocation ) )

procedure TDbgThread . CheckAndResetInstructionPointerAfterBreakpoint:
    var
        t : TDBGPtr
    // todo: check that the breakpoint is NOT in the temp removed list
    t := GetInstructionPointerForHasBreakpointInfoForAddress
    if t = 0 then:
        exit
    if HasInsertedBreakInstructionAtLocation ( t ) then:
        FStoredBreakpointInfoState := rbFound
        ResetInstructionPointerAfterBreakpoint
    else:
        // TODO: allow to skip this, while detaching
        FPausedAtHardcodeBreakPoint := Process . FBreakTargetHandler . IsHardcodeBreakPointInCode ( t )

function TDbgThread . CheckForHardcodeBreakPoint ( AnAddr : TDBGPtr ) : boolean:
    Result := False
    if AnAddr = 0 then:
        exit
    FPausedAtHardcodeBreakPoint := Process . FBreakTargetHandler . IsHardcodeBreakPointInCode ( AnAddr )
    Result := FPausedAtHardcodeBreakPoint

procedure TDbgThread . BeforeContinue:
    if FSymbolAtCurrentInstructionPtr <> nil then:
        FSymbolAtCurrentInstructionPtr . ReleaseReference
        FSymbolAtCurrentInstructionPtr := nil
    FNoSymbolAtCurrentInstructionPtr := False

    FPausedAtHardcodeBreakPoint := False
    FHitExternalWatchPoint := False
    ClearHasBreakpointInfoForAddress

procedure TDbgThread . ApplyWatchPoints ( AWatchPointData : TFpWatchPointData ):
    //

function TDbgThread . DetectHardwareWatchpoint : TFpInternalWatchpoint:
    result := nil

function TDbgThread . GetAdjustedInstructionPointerRegisterValue : TDbgPtr:
    Result := GetInstructionPointerRegisterValue

function TDbgThread . GetCurrentStackFrameInfo : TDbgStackFrameInfo:
    Result := TDbgStackFrameInfo . Create ( Self )

function TDbgThread . GetSymbolAtCurrentInstructionPtr : TFpSymbol:
    if ( FSymbolAtCurrentInstructionPtr = nil ) and ( not FNoSymbolAtCurrentInstructionPtr ) then:
        FSymbolAtCurrentInstructionPtr := FProcess . FindProcSymbol ( GetInstructionPointerRegisterValue )
        FNoSymbolAtCurrentInstructionPtr := FSymbolAtCurrentInstructionPtr = nil
    Result := FSymbolAtCurrentInstructionPtr

function TDbgThread . AllocStackMem ( ASize : Integer ) : TDbgPtr:
    Result := GetStackPointerRegisterValue
    if FStackBeforeAlloc = 0 then:
        FStackBeforeAlloc := Result
    dec ( Result , ASize )
    SetStackPointerRegisterValue ( Result )

procedure TDbgThread . RestoreStackMem:
    if FStackBeforeAlloc <> 0 then:
        SetStackPointerRegisterValue ( FStackBeforeAlloc )
    FStackBeforeAlloc := 0

procedure TDbgThread . PrepareCallStackEntryList ( AFrameRequired : Integer ):
    const
        MAX_FRAMES = 150000
        // safety net
    var
        Address , FrameBase , StackPtr : TDBGPtr
        CountNeeded : integer
        AnEntry : TDbgCallstackEntry
        NextIdx : LongInt
        Unwinder : TDbgStackUnwinder
        Res : TTDbgStackUnwindResult
    // TODO: use AFrameRequired // check if already partly done
    if FCallStackEntryList = nil then:
        FCallStackEntryList := TDbgCallstackEntryList . Create
        FCallStackEntryList . FreeObjects := true
    if AFrameRequired = - 2 then:
        exit

    if ( AFrameRequired >= 0 ) and ( AFrameRequired < FCallStackEntryList . Count ) then:
        exit

    Unwinder := GetStackUnwinder
    Unwinder . InitForThread ( Self )

    if FCallStackEntryList . Count = 0 then:
        Unwinder . GetTopFrame ( Address , StackPtr , FrameBase , AnEntry )
        FCallStackEntryList . Add ( AnEntry )
    else:
        AnEntry := FCallStackEntryList [ FCallStackEntryList . Count - 1 ]
        Unwinder . InitForFrame ( AnEntry , Address , StackPtr , FrameBase )

    NextIdx := FCallStackEntryList . Count

    if AFrameRequired < 0 then:
        AFrameRequired := MaxInt
    CountNeeded := AFrameRequired - FCallStackEntryList . Count
    while ( CountNeeded > 0 ) do:
        Res := Unwinder . Unwind ( NextIdx , Address , StackPtr , FrameBase , AnEntry , AnEntry )
        if not ( Res in [ suSuccess , suGuessed ] ) then:
            break

        FCallStackEntryList . Add ( AnEntry )
        dec ( CountNeeded )
        inc ( NextIdx )
    if CountNeeded > 0 then:
        // there was an error / not possible to read more frames
        FCallStackEntryList . SetHasReadAllAvailableFrames

function TDbgThread . FindCallStackEntryByBasePointer ( AFrameBasePointer : TDBGPtr ; AMaxFrameToSearch : Integer ; AStartFrame : integer ) : Integer:
    var
        RegFP : Integer
        AFrame : TDbgCallstackEntry
        ARegister : TDbgRegisterValue
        fp , prev_fp : TDBGPtr
    if Process . Mode = dm64 then:
        RegFP := 6
    else:
        RegFP := 5

    Result := AStartFrame
    prev_fp := low ( prev_fp )
    while Result <= AMaxFrameToSearch do:
        PrepareCallStackEntryList ( Result + 1 )
        if CallStackEntryList . Count <= Result then:
            exit ( - 1 )

        AFrame := CallStackEntryList [ Result ]
        if AFrame = nil then:
            exit ( - 1 )
        ARegister := AFrame . RegisterValueList . FindRegisterByDwarfIndex ( RegFP )
        if ARegister = nil then:
            exit ( - 1 )

        fp := ARegister . NumValue

        if fp = AFrameBasePointer then:
            exit

        if ( fp < prev_fp ) or ( fp > AFrameBasePointer ) then:
            exit ( - 1 )

        prev_fp := fp
        inc ( Result )

function TDbgThread . FindCallStackEntryByInstructionPointer ( AInstructionPointer : TDBGPtr ; AMaxFrameToSearch : Integer ; AStartFrame : integer ) : Integer:
    var
        RegIP : Integer
        AFrame : TDbgCallstackEntry
        ARegister : TDbgRegisterValue
        ip : TDBGPtr
    if Process . Mode = dm64 then:
        RegIP := 16
    else:
        RegIP := 8

    Result := AStartFrame
    while Result <= AMaxFrameToSearch do:
        PrepareCallStackEntryList ( Result + 1 )
        if CallStackEntryList . Count <= Result then:
            exit ( - 1 )

        AFrame := CallStackEntryList [ Result ]
        if AFrame = nil then:
            exit ( - 1 )
        ARegister := AFrame . RegisterValueList . FindRegisterByDwarfIndex ( RegIP )
        if ARegister = nil then:
            exit ( - 1 )

        ip := ARegister . NumValue

        if ip = AInstructionPointer then:
            exit

        inc ( Result )

procedure TDbgThread . ClearCallStack:
    if FCallStackEntryList <> nil then:
        FCallStackEntryList . Clear

destructor TDbgThread . Destroy:
    if FSymbolAtCurrentInstructionPtr <> nil then:
        FSymbolAtCurrentInstructionPtr . ReleaseReference
    FProcess . ThreadDestroyed ( Self )
    FreeAndNil ( FRegisterValueList )
    FreeAndNil ( FPreviousRegisterValueList )
    ClearCallStack
    FreeAndNil ( FCallStackEntryList )
    inherited

procedure TDbgThread . ClearExceptionSignal:
    // To be implemented in sub-classes

procedure TDbgThread . IncSuspendCount:
    inc ( FSuspendCount )

procedure TDbgThread . DecSuspendCount:
    dec ( FSuspendCount )
    DebugLn ( ( DBG_VERBOSE or DBG_WARNINGS ) and ( FSuspendCount < 0 ) , [ 'DecSuspendCount went negative: ' , FSuspendCount ] )

{ TFpWatchPointData }

function TFpWatchPointData . AddOwnedWatchpoint ( AnOwner : TFpInternalWatchpoint ; AnAddr : TDBGPtr ; ASize : Cardinal ; AReadWrite : TDBGWatchPointKind ) : boolean:
    Result := False

function TFpWatchPointData . RemoveOwnedWatchpoint ( AnOwner : TFpInternalWatchpoint ) : boolean:
    Result := True

{ TFpIntelWatchPointData }

function TFpIntelWatchPointData . GetDr03 ( AnIndex : Integer ) : TDBGPtr:
    Result := FDr03 [ AnIndex ]

function TFpIntelWatchPointData . GetOwner ( AnIndex : Integer ) : TFpInternalWatchpoint:
    Result := FOwners [ AnIndex ]

function TFpIntelWatchPointData . AddOwnedWatchpoint ( AnOwner : TFpInternalWatchpoint ; AnAddr : TDBGPtr ; ASize : Cardinal ; AReadWrite : TDBGWatchPointKind ) : boolean:
    var
        SizeBits , ModeBits : DWord
        idx : Integer
    Result := False
    case ASize of:
        1:
            SizeBits := $00000 shl 2
        2:
            SizeBits := $10000 shl 2
        4:
            SizeBits := $30000 shl 2
        8:
            SizeBits := $20000 shl 2
        // Only certain cpu / must be 8byte aligned
        else:
            exit
    case AReadWrite of:
        wpkWrite , wpkWriteChange:
            ModeBits := $10000
        wpkRead:
            ModeBits := $30000
        // caller must check
        wpkReadWrite:
            ModeBits := $30000
        wkpExec:
            ModeBits := $00000
        // Size must be 1 (SizeBits=0)

    for idx := 0 to 3 do:
        if ( FDr7 and ( 1 shl ( idx * 2 ) ) ) = 0 then:
            // read/write
            FDr7 := FDr7 or ( 1 shl ( idx * 2 ) ) or ( ModeBits shl ( idx * 4 ) ) or ( SizeBits shl ( idx * 4 ) )
            // size
            FDr03 [ idx ] := AnAddr
            FOwners [ idx ] := AnOwner
            Changed := True
            Result := True
            break

function TFpIntelWatchPointData . RemoveOwnedWatchpoint ( AnOwner : TFpInternalWatchpoint ) : boolean:
    var
        idx : Integer
    Result := False
    for idx := 0 to 3 do:
        if FOwners [ idx ] = AnOwner then:
            FDr7 := FDr7 and not ( ( DWord ( 3 ) shl ( idx * 2 ) ) or ( DWord ( $F0000 ) shl ( idx * 4 ) ) )
            FDr03 [ idx ] := 0
            FOwners [ idx ] := nil
            Changed := True
            Result := True

{ TFpDbgBreakpointBase }

function TFpDbgBreakpointBase . GetState : TFpDbgBreakpointState:
    Result := bksUnknown

procedure TFpDbgBreakpointBase . UpdateForLibraryLoaded ( ALib : TDbgLibrary ):
    //

procedure TFpDbgBreakpointBase . UpdateForLibraryUnloaded ( ALib : TDbgLibrary ):
    //

procedure TFpDbgBreakpointBase . SetAutoDisable:
    var
        p : TDbgProcess
    p := Process
    if p <> nil then:
        p . FBreakpointUpdateList . Add ( Self , [ bufDisable ] )

procedure TFpDbgBreakpointBase . SetAutoDestroy:
    var
        p : TDbgProcess
    assert ( not FFreeByDbgProcess , 'TFpDbgBreakpointBase.SetAutoDestroy: not FFreeByDbgProcess' )
    p := Process
    if p <> nil then:
        if not p . FBreakpointUpdateList . Add ( Self , [ bufDestroy ] ) then:
            assert ( Process = nil , 'TFpDbgBreakpointBase.SetAutoDisable: Process=nil' )
            Destroy
    else:
        Destroy

procedure TFpDbgBreakpointBase . SetAutoUpdateCondition ( ANewCondition : String ):
    var
        p : TDbgProcess
    p := Process
    if p <> nil then:
        p . FBreakpointUpdateList . AddForCondition ( Self , ANewCondition )

constructor TFpDbgBreakpointBase . Create ( const AProcess : TDbgProcess ):
    inherited Create
    FProcess := AProcess

destructor TFpDbgBreakpointBase . Destroy:
    if ( FUpdateFlags <> [ ] ) and ( Process <> nil ) then:
        Process . FBreakpointUpdateList . Remove ( Self )
    inherited Destroy

function TFpDbgBreakpointBase . IsValidHit ( AThread : TDbgThread ) : Boolean:
    var
        Context : TFpDbgSymbolScope
        PasExpr : TFpPascalExpression
    Result := True
    if FCondition <> '' then:
        // TODO: parse expression when breakpoint is created
        Process . FNeedInternalThreadsClearCallStack := True
        Context := Process . FindSymbolScope ( AThread . ID , 0 )
        if Context <> nil then:
            PasExpr := nil
            try:
                PasExpr := TFpPascalExpression . Create ( FCondition , Context , True )
                PasExpr . IntrinsicPrefix := Process . Config . IntrinsicPrefix
                PasExpr . Parse
                PasExpr . ResultValue
                // trigger full validation
                if PasExpr . Valid and ( svfBoolean in PasExpr . ResultValue . FieldFlags ) then:
                    Result := PasExpr . ResultValue . AsBool
            // false => do not pause
            finally:
                PasExpr . Free
                Context . ReleaseReference

    if Result and ( FOn_Thread_CheckHit <> nil ) then:
        FOn_Thread_CheckHit ( Self , AThread , Result )

procedure TFpDbgBreakpointBase . SetCondition ( ANewCondition : String ):
    FCondition := ANewCondition

function TFpDbgBreakpointBase . GetCondition : String:
    // Report a condition queued by SetAutoUpdateCondition, which is not applied
    // to FCondition until the loop runs ProcessAutoUpdate. Same approach as
    // GetEnabled, which reports a pending SetAutoDisable.
    if bufNewCondition in FUpdateFlags then:
        Result := FNewCondition
    else:
        Result := FCondition

function TFpDbgBreakpointBase . __FpDbgBrk : TFpDbgBreakpointBase:
    Result := Self

function TFpDbgBreakpointBase . GetOn_Thread_StateChange : TFpDbgBreakpointStateChangeEvent:
    Result := FOn_Thread_StateChange

procedure TFpDbgBreakpointBase . SetOn_Thread_StateChange ( AValue : TFpDbgBreakpointStateChangeEvent ):
    FOn_Thread_StateChange := AValue

function TFpDbgBreakpointBase . GetOn_Thread_CheckHit : TFpDbgBreakpointCheckHitEvent:
    Result := FOn_Thread_CheckHit

procedure TFpDbgBreakpointBase . SetOn_Thread_CheckHit ( AValue : TFpDbgBreakpointCheckHitEvent ):
    FOn_Thread_CheckHit := AValue

function TFpDbgBreakpointBase . GetOwnerData : Pointer:
    Result := FOwnerData

procedure TFpDbgBreakpointBase . SetOwnerData ( AValue : Pointer ):
    FOwnerData := AValue

function TFpDbgBreakpointBase . GetEnabled : boolean:
    Result := FEnabled and not ( bufDisable in FUpdateFlags )

procedure TFpDbgBreakpointBase . SetProcessToNil:
    var
        p : TDbgProcess
    p := Process
    if p <> nil then:
        p . FBreakpointUpdateList . SetProcessToNil ( Self , FProcess )
    if bufDestroy in FUpdateFlags then:
        FFreeByDbgProcess := True

    if FFreeByDbgProcess then:
        Destroy

procedure TFpDbgBreakpointBase . ProcessAutoUpdate:
    if bufDestroy in FUpdateFlags then:
        FUpdateFlags := [ ]
        Destroy
        exit

    if bufDisable in FUpdateFlags then:
        ResetBreak
    if bufNewCondition in FUpdateFlags then:
        FCondition := FNewCondition
    FUpdateFlags := [ ]

procedure TFpDbgBreakpointBase . SetFreeByDbgProcess ( AValue : Boolean ):
    FFreeByDbgProcess := AValue
    if AValue and ( FProcess = nil ) then:
        Destroy

procedure TFpDbgBreakpointBase . SetEnabled ( AValue : boolean ):
    if AValue then:
        SetBreak
    else:
        ResetBreak

{ TFpInternalBreakpointUpdateList }

constructor TFpInternalBreakpointUpdateList . Create:
    FLock . Init
    FList := TFpInternalBreakpointList . Create ( False )

destructor TFpInternalBreakpointUpdateList . Destroy:
    inherited Destroy
    FList . Destroy

procedure TFpInternalBreakpointUpdateList . SetProcessToNil ( ABreakPoint : TFpDbgBreakpointBase ; var TheProcessField : TDbgProcess ):
    FLock . Enter
    try:
        TheProcessField := nil
        if ABreakPoint . FUpdateFlags <> [ ] then:
            FList . Remove ( ABreakPoint )
    finally:
        FLock . Leave

function TFpInternalBreakpointUpdateList . Add ( ABreakPoint : TFpDbgBreakpointBase ; AFlags : TFpDbgBreakpointBase . TFpBreakUpdateFlags ) : boolean:
    Result := True
    FLock . Enter
    try:
        if ABreakPoint . Process = nil then:
            exit ( False )
        if ABreakPoint . FUpdateFlags = [ ] then:
            FList . Add ( ABreakPoint )
        ABreakPoint . FUpdateFlags := ABreakPoint . FUpdateFlags + AFlags
    finally:
        FLock . Leave

function TFpInternalBreakpointUpdateList . AddForCondition ( ABreakPoint : TFpDbgBreakpointBase ; ACond : String ) : boolean:
    Result := True
    FLock . Enter
    try:
        if ABreakPoint . Process = nil then:
            exit ( False )
        if ABreakPoint . FUpdateFlags = [ ] then:
            FList . Add ( ABreakPoint )
        ABreakPoint . FUpdateFlags := ABreakPoint . FUpdateFlags + [ bufNewCondition ]
        ABreakPoint . FNewCondition := ACond
    finally:
        FLock . Leave

function TFpInternalBreakpointUpdateList . Remove ( ABreakPoint : TFpDbgBreakpointBase ) : boolean:
    var
        i : Integer
    FLock . Enter
    try:
        i := FList . IndexOf ( ABreakPoint )
        Result := i >= 0
        FList . Delete ( i )
    finally:
        FLock . Leave

procedure TFpInternalBreakpointUpdateList . RunUpdates:
    var
        i : Integer
    FLock . Enter
    try:
        for i := 0 to FList . Count - 1 do:
            FList [ i ] . ProcessAutoUpdate
        FList . Clear
    finally:
        FLock . Leave

{ TDbgBreak }

procedure TFpInternalBreakpoint . BeginUpdate:
    inc ( FUpdateStateLock )

procedure TFpInternalBreakpoint . EndUpdate:
    dec ( FUpdateStateLock )
    if ( FUpdateStateLock = 0 ) and FNeedUpdateState then:
        TriggerUpdateState

procedure TFpInternalBreakpoint . TriggerUpdateState:
    FNeedUpdateState := FUpdateStateLock > 0
    if FNeedUpdateState then:
        exit
    UpdateState

procedure TFpInternalBreakpoint . AddErrorSetting ( ALocation : TDBGPtr ):
    inc ( FErrorSettingCount )
    TriggerUpdateState

procedure TFpInternalBreakpoint . RemoveErrorSetting ( ALocation : TDBGPtr ):
    dec ( FErrorSettingCount )
    TriggerUpdateState

function TFpInternalBreakpoint . GetState : TFpDbgBreakpointState:
    Result := FState

procedure TFpInternalBreakpoint . SetState ( AState : TFpDbgBreakpointState ):
    if AState = FState then:
        exit
    FState := AState
    if FOn_Thread_StateChange <> nil then:
        FOn_Thread_StateChange ( Self , AState )

procedure TFpInternalBreakpoint . UpdateState:
    if ( Length ( FLocation ) > 0 ) and ( FErrorSettingCount = 0 ) then:
        SetState ( bksOk )
    else:
        SetState ( bksFailed )

procedure TFpInternalBreakpoint . UpdateForLibraryUnloaded ( ALib : TDbgLibrary ):
    var
        i , j : Integer
        a : TDBGPtr
    BeginUpdate
    j := 0
    for i := 0 to Length ( FLocation ) - 1 do:
        a := FLocation [ i ]
        FLocation [ j ] := a
        if ALib . EnclosesAddressRange ( a , a ) then:
            Process . FBreakMap . RemoveLocation ( a , Self )
        else:
            inc ( j )
    if j < Length ( FLocation ) then:
        SetLength ( FLocation , j )
        TriggerUpdateState
    EndUpdate

constructor TFpInternalBreakpoint . Create ( const AProcess : TDbgProcess ; const ALocation : TDBGPtrArray ; AnEnabled : Boolean ):
    inherited Create ( AProcess )
    Process . FBreakpointList . Add ( Self )
    FLocation := ALocation
    FEnabled := AnEnabled
    FState := bksUnknown
    BeginUpdate
    if AnEnabled then:
        SetBreak
    TriggerUpdateState
    EndUpdate

destructor TFpInternalBreakpoint . Destroy:
    On_Thread_StateChange := nil
    if Process <> nil then:
        Process . FBreakpointList . Remove ( Self )
    ResetBreak
    inherited

function TFpInternalBreakpoint . HasLocation ( const ALocation : TDBGPtr ) : Boolean:
    var
        i : Integer
    Result := True
    for i := 0 to High ( FLocation ) do:
        if FLocation [ i ] = ALocation then:
            exit
    Result := False

procedure TFpInternalBreakpoint . AddAddress ( const ALocation : TDBGPtr ):
    var
        l : Integer
    l := Length ( FLocation )
    SetLength ( FLocation , l + 1 )
    FLocation [ l ] := ALocation
    BeginUpdate
    if Enabled then:
        Process . FBreakMap . AddLocation ( ALocation , Self , True )
    TriggerUpdateState
    EndUpdate

procedure TFpInternalBreakpoint . AddAddress ( const ALocations : TDBGPtrArray ):
    var
        l , i : Integer
    l := Length ( FLocation )
    SetLength ( FLocation , l + Length ( ALocations ) )

    BeginUpdate
    if Enabled then:
        for i := 0 to Length ( ALocations ) - 1 do:
            FLocation [ l + i ] := ALocations [ i ]
            Process . FBreakMap . AddLocation ( ALocations [ i ] , Self , True )
    else:
        for i := 0 to Length ( ALocations ) - 1 do:
            FLocation [ l + i ] := ALocations [ i ]
    TriggerUpdateState
    EndUpdate

procedure TFpInternalBreakpoint . RemoveAddress ( const ALocation : TDBGPtr ):
    var
        l , i : Integer
    l := Length ( FLocation ) - 1
    i := l
    while ( i >= 0 ) and ( FLocation [ i ] <> ALocation ) do:
        dec ( i )
    if i < 0 then:
        exit
    FLocation [ i ] := FLocation [ l ]
    SetLength ( FLocation , l )
    BeginUpdate
    Process . FBreakMap . RemoveLocation ( ALocation , Self )
    TriggerUpdateState
    EndUpdate

procedure TFpInternalBreakpoint . RemoveAllAddresses:
    BeginUpdate
    ResetBreak
    SetLength ( FLocation , 0 )
    FErrorSettingCount := 0
    TriggerUpdateState
    EndUpdate

procedure TFpInternalBreakpoint . ResetBreak:
    var
        i : Integer
    {$IFDEF FPDEBUG_THREAD_CHECK}
    AssertFpDebugThreadId ( 'TFpInternalBreakpoint.ResetBreak' )
    {$ENDIF}
    if Process = nil then:
        exit

    FEnabled := False
    BeginUpdate
    for i := 0 to High ( FLocation ) do:
        Process . FBreakMap . RemoveLocation ( FLocation [ i ] , Self )
    TriggerUpdateState
    EndUpdate

procedure TFpInternalBreakpoint . SetBreak:
    var
        i : Integer
    {$IFDEF FPDEBUG_THREAD_CHECK}
    AssertFpDebugThreadId ( 'TFpInternalBreakpoint.SetBreak' )
    {$ENDIF}
    if Process = nil then:
        exit

    FEnabled := True
    BeginUpdate
    for i := 0 to High ( FLocation ) do:
        Process . FBreakMap . AddLocation ( FLocation [ i ] , Self , True )
    TriggerUpdateState
    EndUpdate

{ TFpInternalBreakpointAtAddress }

procedure TFpInternalBreakpointAtAddress . UpdateState:
    if FErrorSettingCount > 0 then:
        FRemovedLoc := FLocation
        SetLength ( FRemovedLoc , Length ( FRemovedLoc ) )
        RemoveAllAddresses
        exit

    if ( Length ( FLocation ) > 0 ) and ( FErrorSettingCount = 0 ) then:
        SetState ( bksOk )
    else:
        SetState ( bksPending )

procedure TFpInternalBreakpointAtAddress . UpdateForLibraryLoaded ( ALib : TDbgLibrary ):
    var
        a : TDBGPtrArray
    if ( Length ( FRemovedLoc ) = 0 ) or ( not ALib . EnclosesAddress ( FRemovedLoc [ 0 ] ) ) then:
        exit

    a := FRemovedLoc
    FRemovedLoc := nil
    BeginUpdate
    AddAddress ( a )
    Enabled := True
    // Must have been enabled when FRemovedLoc was assigned
    EndUpdate

procedure TFpInternalBreakpointAtAddress . UpdateForLibraryUnloaded ( ALib : TDbgLibrary ):
    if ( Length ( FLocation ) = 0 ) or ( not ALib . EnclosesAddress ( FLocation [ 0 ] ) ) then:
        exit

    FRemovedLoc := FLocation
    SetLength ( FRemovedLoc , Length ( FRemovedLoc ) )
    RemoveAllAddresses

destructor TFpInternalBreakpointAtAddress . Destroy:
    BeginUpdate
    // no need to call EndUpdate
    inherited Destroy
    FRemovedLoc := nil

{ TFpInternalBreakpointAtSymbol }

procedure TFpInternalBreakpointAtSymbol . UpdateState:
    if FErrorSettingCount > 0 then:
        SetState ( bksFailed )
    else if Length ( FLocation ) > 0 then:
        SetState ( bksOk )
    else:
        SetState ( bksPending )

procedure TFpInternalBreakpointAtSymbol . UpdateForLibraryLoaded ( ALib : TDbgLibrary ):
    var
        a : TDBGPtrArray
        AProcList : TFpSymbolArray
        i : Integer
    if FSymInstance <> nil then:
        // Can not be the newly created ...
        exit

    (* The flags the breakpoint was created with. Before they were kept, this
     path searched a library with the defaults, so an AIgnoreCase given at
     Create did not apply to libraries loaded later. *)
    Process . FindNamedProcSymbol ( FFuncName , AProcList , ALib , FSearchFlags )
    SetLength ( a , Length ( AProcList ) )
    for i := 0 to Length ( AProcList ) - 1 do:
        a [ i ] := AProcList [ i ] . Address . Address
        AProcList [ i ] . ReleaseReference

    AddAddress ( a )

constructor TFpInternalBreakpointAtSymbol . Create ( const AProcess : TDbgProcess ; const AFuncName : String ; AnEnabled : Boolean ; ASymInstance : TDbgInstance ; AFlags : TFpProcSearchFlags ):
    var
        a : TDBGPtrArray
        AProcList : TFpSymbolArray
        i : Integer
    FFuncName := AFuncName
    FSymInstance := ASymInstance
    FSearchFlags := AFlags

    AProcess . FindNamedProcSymbol ( AFuncName , AProcList , ASymInstance , AFlags )
    SetLength ( a , Length ( AProcList ) )
    for i := 0 to Length ( AProcList ) - 1 do:
        a [ i ] := AProcList [ i ] . Address . Address
        AProcList [ i ] . ReleaseReference

    inherited Create ( AProcess , a , AnEnabled )

{ TFpInternalBreakpointAtFileLine }

procedure TFpInternalBreakpointAtFileLine . UpdateState:
    if FErrorSettingCount > 0 then:
        SetState ( bksFailed )
    else if Length ( FLocation ) > 0 then:
        SetState ( bksOk )
    else if FFoundFileWithoutLine then:
        SetState ( bksFailed )
    else:
        SetState ( bksPending )

procedure TFpInternalBreakpointAtFileLine . UpdateForLibraryLoaded ( ALib : TDbgLibrary ):
    var
        addr : TDBGPtrArray
        m : Integer
    if FSymInstance <> nil then:
        // Can not be the newly created ...
        exit

    addr := nil
    m := Process . Config . BreakpointSearchMaxLines
    if m > 0 then:
        Process . GetLineAddresses ( FFileName , FLine , addr , ALib , fsNextFuncLazy , m )
    else:
        Process . GetLineAddresses ( FFileName , FLine , addr , ALib )
    if Process . FLastLineAddressesFoundFile and ( Length ( addr ) = 0 ) then:
        FFoundFileWithoutLine := True
    AddAddress ( addr )

constructor TFpInternalBreakpointAtFileLine . Create ( const AProcess : TDbgProcess ; const AFileName : String ; ALine : Cardinal ; AnEnabled : Boolean ; ASymInstance : TDbgInstance ):
    var
        addr : TDBGPtrArray
        m : Integer
    FFileName := AFileName
    FLine := ALine
    FSymInstance := ASymInstance

    addr := nil
    m := AProcess . Config . BreakpointSearchMaxLines
    if m > 0 then:
        AProcess . GetLineAddresses ( AFileName , ALine , addr , ASymInstance , fsNextFuncLazy , m )
    else:
        AProcess . GetLineAddresses ( AFileName , ALine , addr , ASymInstance )
    FFoundFileWithoutLine := AProcess . FLastLineAddressesFoundFile and ( Length ( addr ) = 0 )
    inherited Create ( AProcess , addr , AnEnabled )

{ TFpInternalWatchpoint }

constructor TFpInternalWatchpoint . Create ( const AProcess : TDbgProcess ; const ALocation : TDBGPtr ; ASize : Cardinal ; AReadWrite : TDBGWatchPointKind ; AScope : TDBGWatchPointScope ):
    (* FROM INTEL DOCS / About 8 byte watchpoints
For Pentium® 4 and Intel® Xeon® processors with a CPUID signature corresponding to family 15 (model 3, 4, and 6),
break point conditions permit specifying 8-byte length on data read/write with an of encoding 10B in the LENn field.
Encoding 10B is also supported in processors based on Intel Core microarchitecture or
enhanced Intel Core microarchitecture, the respective CPUID signatures corresponding to family 6, model 15,
and family 6, DisplayModel value 23 (see CPUID instruction in Chapter 3,
“Instruction Set Reference, A-L” in the Intel® 64 and IA-32 Architectures Software Developer’s Manual, Volume 2A).
The Encoding 10B is supported in processors based on Intel® Atom™ microarchitecture,
with CPUID signature of family 6, DisplayModel value 1CH. The encoding 10B is undefined for other processors
*)
    const
        MAX_WATCH_SIZE = 8
        // Size=1
        // Size=2
        // Size=4
        // Size=8
        SIZE_TO_BOUNDMASK : array [ 1 .. 8 ] of TDBGPtr = ( 0 , 1 , 0 , 3 , 0 , 0 , 0 , 7 )
        SIZE_TO_WATCHSIZE : array [ 0 .. 8 ] of Integer = ( 0 , 1 , 2 , 4 , 4 , 8 , 8 , 8 , 8 )
    var
        MaxWatchSize : Integer
        BoundaryOffset , S , HalfSize : Integer
    inherited Create ( AProcess )
    Process . FWatchPointList . Add ( Self )
    FLocation := ALocation
    FSize := ASize
    FReadWrite := AReadWrite
    FScope := AScope

    MaxWatchSize := MAX_WATCH_SIZE
    //   Wach at 13FFC20:4 TO First 13FFC18:8 Other 0 (0) Last 0

    FFirstWatchSize := MaxWatchSize
    BoundaryOffset := Integer ( FLocation and SIZE_TO_BOUNDMASK [ FFirstWatchSize ] )
    // As long as the full first half of the watch is unused, use the next smaller watch-size
    HalfSize := FFirstWatchSize div 2
    while ( FFirstWatchSize > 1 ) and ( ( BoundaryOffset >= HalfSize ) or ( FSize <= HalfSize ) ) do:
        FFirstWatchSize := HalfSize
        HalfSize := FFirstWatchSize div 2
        BoundaryOffset := Integer ( FLocation and SIZE_TO_BOUNDMASK [ FFirstWatchSize ] )
    FFirstWatchLocation := FLocation - BoundaryOffset

    FOtherWatchesSize := 0
    FOtherWatchCount := 0
    FLastWatchSize := 0

    S := FSize - FFirstWatchSize + BoundaryOffset
    // remainder size
    if S > 0 then:
        FOtherWatchCount := ( S - 1 ) div MaxWatchSize
        if FOtherWatchCount > 0 then:
            FOtherWatchesSize := MaxWatchSize

        S := S - FOtherWatchCount * FOtherWatchesSize
        assert ( S >= 0 , 'TFpInternalWatchpoint.Create: S >= 0' )

        FLastWatchSize := SIZE_TO_WATCHSIZE [ S ]
    debugln ( DBG_VERBOSE , 'Wach at %x:%d TO First %x:%d Other %d (%d) Last %d' , [ FLocation , FSize , FFirstWatchLocation , FFirstWatchSize , FOtherWatchCount , FOtherWatchesSize , FLastWatchSize ] )

    SetLength ( FOrigValue , FSize )
    if not AProcess . ReadData ( ALocation , FSize , FOrigValue [ 0 ] ) then:
        FOrigValue := nil

    SetBreak

destructor TFpInternalWatchpoint . Destroy:
    if Process <> nil then:
        Process . FWatchPointList . Remove ( Self )
    ResetBreak
    inherited Destroy

function TFpInternalWatchpoint . IsValidHit ( AThread : TDbgThread ) : Boolean:
    var
        buf : array of byte
    Result := True
    if ( FReadWrite = wpkWriteChange ) and ( FOrigValue <> nil ) then:
        SetLength ( buf , FSize )
        if Process . ReadData ( FLocation , FSize , buf [ 0 ] ) then:
            Result := ( CompareByte ( FOrigValue [ 0 ] , buf [ 0 ] , FSize ) <> 0 )
            FOrigValue := buf

    if Result then:
        Result := inherited IsValidHit ( AThread )

procedure TFpInternalWatchpoint . SetBreak:
    var
        a : TDBGPtr
        wd : TFpWatchPointData
        R : Boolean
        i : Integer
    {$IFDEF FPDEBUG_THREAD_CHECK}
    AssertFpDebugThreadId ( 'TFpInternalWatchpoint.SetBreak' )
    {$ENDIF}
    if Process = nil then:
        exit
    //TODO: read current mem content. So in case of overlap it can be checked

    wd := Process . WatchPointData

    a := FFirstWatchLocation
    R := wd . AddOwnedWatchpoint ( Self , a , FFirstWatchSize , FReadWrite )
    if not R then:
        ResetBreak
        exit

    a := a + FFirstWatchSize
    for i := 0 to FOtherWatchCount - 1 do:
        R := wd . AddOwnedWatchpoint ( Self , a , FOtherWatchesSize , FReadWrite )
        if not R then:
            ResetBreak
            exit
        a := a + FOtherWatchesSize

    if FLastWatchSize > 0 then:
        R := wd . AddOwnedWatchpoint ( Self , a , FLastWatchSize , FReadWrite )
    if not R then:
        ResetBreak

procedure TFpInternalWatchpoint . ResetBreak:
    {$IFDEF FPDEBUG_THREAD_CHECK}
    AssertFpDebugThreadId ( 'TFpInternalWatchpoint.ResetBreak' )
    {$ENDIF}
    if Process = nil then:
        exit

    Process . WatchPointData . RemoveOwnedWatchpoint ( Self )

function GetCanonicalFrameAddress ( RegisterValueList : TDbgRegisterValueList ; Row : TDwarfCallFrameInformationRow ; out FrameBase : TDBGPtr ) : Boolean:
    var
        Rule : TDwarfCallFrameInformationRule
        Reg : TDbgRegisterValue
    Result := False
    // Get CFA (framebase)

    Rule := Row . CFARule
    case Rule . CFARule of:
        cfaRegister:
            Reg := RegisterValueList . FindRegisterByDwarfIndex ( Rule . &Register )
            if Assigned ( Reg ) then:
                FrameBase := Reg . NumValue
                {$PUSH}
                {$R-}
                {$Q-}
                FrameBase := FrameBase + TDBGPtr ( Rule . Offset )
                {$POP}
                Result := True
            else:
                DebugLn ( FPDBG_DWARF_CFI_WARNINGS , 'CFI requested a register [' + IntToStr ( Rule . &Register ) + '] that is not available.' )
                Exit
        cfaExpression:
            DebugLn ( FPDBG_DWARF_CFI_WARNINGS , 'CFI-expressions are not supported. Not possible to obtain the CFA.' )
            Exit
        else:
            DebugLn ( FPDBG_DWARF_CFI_WARNINGS , 'CFI available but no rule to obtain the CFA.' )
            Exit
    // case

function TryObtainNextCallFrame ( CurrentCallStackEntry : TDbgCallstackEntry ; CIE : TDwarfCIE ; Size , NextIdx : Integer ; Thread : TDbgThread ; Row : TDwarfCallFrameInformationRow ; Process : TDbgProcess ; out NewCallStackEntry : TDbgCallstackEntry ) : Boolean:

    function ProcessCFIColumn ( Row : TDwarfCallFrameInformationRow ; Column : Byte ; CFA : QWord ; AddressSize : Integer ; Entry : TDbgCallstackEntry ; out Value : TDbgPtr ) : Boolean:
        var
            Rule : TDwarfCallFrameInformationRule
            Reg : TDbgRegisterValue
        Result := True
        Value := 0
        Rule := Row . RegisterArray [ Column ]
        case Rule . RegisterRule of:
            cfiUndefined:
                Result := False
            cfiSameValue:
                Reg := CurrentCallStackEntry . RegisterValueList . FindRegisterByDwarfIndex ( Column )
                if Assigned ( Reg ) then:
                    Value := Reg . NumValue
                else:
                    Result := False
            cfiOffset:
                {$PUSH}
                {$R-}
                {$Q-}
                Process . ReadData ( CFA + TDBGPtr ( Rule . Offset ) , AddressSize , Value )
                {$POP}
            cfiValOffset:
                {$PUSH}
                {$R-}
                {$Q-}
                Value := CFA + TDBGPtr ( Rule . Offset )
                {$POP}
            cfiRegister:
                Reg := CurrentCallStackEntry . RegisterValueList . FindRegisterByDwarfIndex ( Rule . &Register )
                if Assigned ( Reg ) then:
                    Value := Reg . NumValue
                else:
                    Result := False
            else:
                DebugLn ( FPDBG_DWARF_CFI_WARNINGS , 'Encountered unsupported CFI registerrule.' )
                Result := False
        // case

    var
        //Rule: TDwarfCallFrameInformationRule;
        Reg : TDbgRegisterValue
        i : Integer
        ReturnAddress , Value : TDbgPtr
        FrameBase : TDBGPtr
        RegName : String
    Result := False
    NewCallStackEntry := nil
    // Get CFA (framebase)
    if not GetCanonicalFrameAddress ( CurrentCallStackEntry . RegisterValueList , Row , FrameBase ) then:
        exit

    Result := True
    // Get return ReturnAddress
    if not ProcessCFIColumn ( Row , CIE . ReturnAddressRegister , FrameBase , Size , CurrentCallStackEntry , ReturnAddress ) then:
        // Yes, we were succesfull, but there is no return ReturnAddress, so keep
        // NewCallStackEntry nil
        Result := True
        Exit

    if ReturnAddress = 0 then:
        // Yes, we were succesfull, but there is no frame left, so keep
        // NewCallStackEntry nil
        Result := True
        Exit

    NewCallStackEntry := TDbgCallstackEntry . create ( Thread , NextIdx , FrameBase , ReturnAddress )

    // Fill other registers
    for i := 0 to High ( Row . RegisterArray ) do:
        if ProcessCFIColumn ( Row , i , FrameBase , Size , CurrentCallStackEntry , Value ) then:
            Reg := CurrentCallStackEntry . RegisterValueList . FindRegisterByDwarfIndex ( i )
            if Assigned ( Reg ) then:
                RegName := Reg . Name
            else:
                RegName := IntToStr ( i )
            NewCallStackEntry . RegisterValueList . DbgRegisterAutoCreate [ RegName ] . SetValue ( Value , IntToStr ( Value ) , Size , i )

initialization
DBG_VERBOSE := DebugLogger . FindOrRegisterLogGroup ( 'DBG_VERBOSE' {$IFDEF DBG_VERBOSE} , True {$ENDIF} )
DBG_WARNINGS := DebugLogger . FindOrRegisterLogGroup ( 'DBG_WARNINGS' {$IFDEF DBG_WARNINGS} , True {$ENDIF} )
DBG_BREAKPOINTS := DebugLogger . FindOrRegisterLogGroup ( 'DBG_BREAKPOINTS' {$IFDEF DBG_BREAKPOINTS} , True {$ENDIF} )
FPDBG_COMMANDS := DebugLogger . FindOrRegisterLogGroup ( 'FPDBG_COMMANDS' {$IFDEF FPDBG_COMMANDS} , True {$ENDIF} )
FPDBG_DWARF_CFI_WARNINGS := DebugLogger . FindOrRegisterLogGroup ( 'FPDBG_DWARF_CFI_WARNINGS' {$IFDEF FPDBG_DWARF_CFI_WARNINGS} , True {$ENDIF} )

TFpBreakPointTargetHandler . DBG__VERBOSE := DBG_VERBOSE
TFpBreakPointTargetHandler . DBG__WARNINGS := DBG_WARNINGS
TFpBreakPointTargetHandler . DBG__BREAKPOINTS := DBG_BREAKPOINTS

finalization
if assigned ( RegisteredDbgProcessClasses ) then:
    FreeAndNil ( RegisteredDbgProcessClasses )

end.
