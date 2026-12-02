{ $Id$ }
{
 ---------------------------------------------------------------------------
 fpdbgutil.pp  -  Native freepascal debugger - Utilities
 ---------------------------------------------------------------------------

 This unit contains utility functions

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
unit FpDbgUtil

{$mode objfpc}
{$H+}
{$IFDEF INLINE_OFF}
{$INLINE OFF}
{$ENDIF}
{$IF FPC_Fullversion=30202}
{$Optimization NOPEEPHOLE}
{$ENDIF}
{$WARN 4066 off : Arithmetic "$1" on untyped pointer is unportable to ?$T+?, suggest typecast}
interface

uses {$IFDEF WINDOWS} Windows , {$ENDIF} Classes , SysUtils , fgl , math , LazUTF8 , lazCollections , UTF8Process , {$ifdef FORCE_LAZLOGGER_DUMMY} LazLoggerDummy {$else} LazLoggerBase {$endif} , DbgIntfDebuggerBase , FpdMemoryTools , LazDebuggerUtils , LazDebuggerIntfFloatTypes , syncobjs

type
    TFPDMode = ( dm32 , dm64 )

    THexValueFormatFlag = ( hvfSigned , hvfPrefixPositive , hvfIncludeHexchar )
    THexValueFormatFlags = set of THexValueFormatFlag

    TFpThreadWorkerQueue = class
    TFpWorkerThread = class

    { TFpThreadWorkerItem }

    TFpThreadWorkerItem = class:
        private
        const TWSTATE_NEW = cardinal ( 0 )
        TWSTATE_RUNNING = cardinal ( 1 )
        TWSTATE_WAITING = cardinal ( 2 )
        TWSTATE_WAIT_WORKER = cardinal ( 3 )
        TWSTATE_DONE = cardinal ( 4 )
        TWSTATE_CANCEL = cardinal ( 5 )
        EVENT_DONE_INDICATOR = Pointer ( 1 )
        private
        FWorkerItemEventPtr : PPRTLEvent
        FState : cardinal
        FError : Exception
        FRefCnt : LongInt
        FStopRequested : Boolean
        FLogGroup : PLazLoggerLogGroup
        function GetIsCancelled : Boolean
        function GetIsDone : Boolean
        function MaybeWaitForPreviousWait ( AQueue : TFpThreadWorkerQueue ; AnEvntPtr : PPRTLEvent ) : boolean
        function MaybeWaitForEvent ( AnEvnt : PRTLEvent ) : Boolean; inline;
        protected
        procedure DoExecute; virtual;
        procedure DoFinished; virtual;
        // When queue shuts down / Not called when Item is Cancelled
        procedure DoUnQueued; virtual;
        procedure ExecuteInThread ( MyWorkerThread : TFpWorkerThread )
        // called by worker thread
        procedure WaitForFinish ( AQueue : TFpThreadWorkerQueue ; AWaitForExecInThread : Boolean )
        // called by main thread => calls DoExecute, if needed
        procedure WaitForCancel ( AQueue : TFpThreadWorkerQueue )
        // called by main thread => calls DoExecute, if needed
        public
        procedure Execute
        // Exec in main thread / Only if NOT queued
        procedure AddRef
        procedure DecRef
        function RefCount : Integer
        procedure RequestStop
        function DebugText : String; virtual;
        property Error : Exception read FError
        property IsDone : Boolean read GetIsDone
        property IsCancelled : Boolean read GetIsCancelled
        property StopRequested : Boolean read FStopRequested
        // Can be checeked by the worker / optional

    { TFpWorkerThread }

    TFpWorkerThread = class ( TThread ):
        private
        FQueue : TFpThreadWorkerQueue
        public
        constructor Create ( AQueue : TFpThreadWorkerQueue )
        procedure Execute; override;
        property Queue : TFpThreadWorkerQueue read FQueue

    { TFpThreadWorkerQueue }

    TFpThreadWorkerQueue = class ( specialize TLazThreadedQueue < TFpThreadWorkerItem > ):
        private
        type
            TFpWorkerThreadList = specialize TFPGObjectList < TFpWorkerThread >
        protected
        type
            TFpDbgTypedFifoQueue = class ( TLazTypedFifoQueue ):
                function PushItem ( const AItem : TFpThreadWorkerItem ) : Boolean; override;
        strict private
        FWantedCount , FCurrentCount : Integer
        FThreadMonitor : TLazMonitor
        FWorkerThreadList : TFpWorkerThreadList
        FMainWaitEvent : PRTLEvent
        function GetCurrentCount : Integer
        function GetIdleThreadCount : integer
        function GetThreadCount : integer
        function GetThreads ( AnIndex : Integer ) : TThread
        function GetWantedCount : Integer
        procedure SetThreadCount ( AValue : integer )
        protected
        FLogGroup : PLazLoggerLogGroup

        FIdleThreadCount : integer
        function GetRtlEvent : PRTLEvent
        procedure FreeRtrEvent ( AnEvent : PRTLEvent )
        procedure RemoveThread ( Item : TFpWorkerThread )
        property WantedCount : Integer read GetWantedCount
        property CurrentCount : Integer read GetCurrentCount
        property ThreadMonitor : TLazMonitor read FThreadMonitor
        function CreateFifoQueue ( AQueueDepth : Integer ) : TLazTypedFifoQueue; override;
        public
        constructor Create ( AQueueDepth : Integer = 10 ; PushTimeout : cardinal = INFINITE ; PopTimeout : cardinal = INFINITE )
        // Will not wait for the threads.
        destructor Destroy; override;
        procedure Clear
        // Not thread safe // remove all none running items
        procedure TerminateAllThreads ( AWait : Boolean = False )
        procedure DoProcessMessages; virtual;
        procedure PushItem ( const AItem : TFpThreadWorkerItem )
        procedure PushItemIdleOrRun ( const AItem : TFpThreadWorkerItem )

        procedure WaitForItem ( const AItem : TFpThreadWorkerItem ; AWaitForExecInThread : Boolean = False )
        // called by main thread => calls DoExecute, if needed
        procedure RemoveItem ( const AItem : TFpThreadWorkerItem )
        // wait if already running

        property ThreadCount : integer read GetThreadCount write SetThreadCount
        // Not thread safe
        property Threads [ AnIndex : Integer ] : TThread read GetThreads
        property IdleThreadCount : integer read GetIdleThreadCount
        property MainWaitEvent : PRTLEvent read FMainWaitEvent

    { TFpGlobalThreadWorkerQueue }

    TFpGlobalThreadWorkerQueue = class ( TFpThreadWorkerQueue ):
        private
        FRefCnt : LongInt
        public
        destructor Destroy; override;
        procedure AddRef
        procedure DecRef

    { TFpDbgLockList }

    TFpDbgLockList = class:
        private
        type
            TEventList = specialize TFPGList < PRTLEvent >
        private
        FMonitor : TLazMonitor
        FCachedEvent : PRTLEvent
        FWaitList : TEventList
        FList : TFPList
        public
        constructor Create
        destructor Destroy; override;
        procedure Lock
        procedure UnLock
        procedure GetLockFor ( AnId : Pointer )
        procedure GetLockFor ( AnId : TObject )
        procedure FreeLockFor ( AnId : Pointer )
        procedure FreeLockFor ( AnId : TObject )

    { TFpDbgSpinLock - For very low frequently entered locks, with very short duration }

    TFpDbgSpinLock = object:
        strict private
        FLock : integer
        public
        procedure Init
        procedure Enter
        procedure Leave; inline;

const
    DBGPTRSIZE : array [ TFPDMode ] of Integer = ( 4 , 8 )

var
    {$ifdef cpui386}
    GMode : TFPDMode = dm32 deprecated ; {$else} GMode : TFPDMode = dm64
    // deprecated;
    {$endif}

function CompareUtf8BothCase ( AnUpper , AnLower , AnUnknown : PChar ) : Boolean

function AlignPtr ( Src : Pointer ; Alignment : Byte ) : Pointer
function ValueFromMem ( const AValue ; ASize : Byte ; AFlags : THexValueFormatFlags ) : Int64
function HexValue ( const AValue ; ASize : Byte ; AFlags : THexValueFormatFlags ) : String
function FormatAddress ( const AAddress ) : String

function GetFpDbgGlobalWorkerQueue : TFpGlobalThreadWorkerQueue

property FpDbgGlobalWorkerQueue : TFpGlobalThreadWorkerQueue read GetFpDbgGlobalWorkerQueue

function dbgsThread : String
function dbgsWorkItemState ( AState : Integer ) : String

function ULEB128toOrdinal ( var p : PByte ) : QWord
function SLEB128toOrdinal ( var p : PByte ) : Int64

function ReadUnsignedFromExpression ( var CurInstr : Pointer ; ASize : Integer ) : QWord
function ReadSignedFromExpression ( var CurInstr : Pointer ; ASize : Integer ) : Int64

type
    {$IFDEF WINDOWS}
    {$ifdef cpux86_64}
    M128A = Windows . TM128A
    {$ELSE}
    M128A = record:
        Low : QWord
        High : Int64
    {$ENDIF}
    {$ELSE}
    M128A = record:
        Low : QWord
        High : Int64
    {$ENDIF}
    PM128A = ^ M128A

function XmmToString ( const xmm : M128A ) : String
function YmmToString ( const Xmm , Ymm : M128A ) : String
function XmmToFormat ( AReg : TDbgRegisterValue ; AFormat : TRegisterDisplayFormat = rdDefault ) : String
function YmmToFormat ( AReg : TDbgRegisterValue ; AFormat : TRegisterDisplayFormat = rdDefault ) : String

var
    ProcessMessagesProc : procedure of object
    // Application.ProcessMessages, if needed. To be called while waiting.

implementation

var
    FPDBG_THREADS , DBG_VERBOSE , DBG_ERRORS : PLazLoggerLogGroup
    TheFpDbgGlobalWorkerQueue : TFpGlobalThreadWorkerQueue = nil

function ULEB128toOrdinal ( var p : PByte ) : QWord:
    var
        n : Byte
        Stop : Boolean
    Result := 0
    n := 0
    repeat:
        Stop := ( p ^ and $80 ) = 0
        Result := Result + QWord ( p ^ and $7F ) shl n
        Inc ( n , 7 )
        Inc ( p )
    until Stop or ( n > 128 )

function SLEB128toOrdinal ( var p : PByte ) : Int64:
    var
        n : Byte
        Stop : Boolean
    Result := 0
    n := 0
    repeat:
        Stop := ( p ^ and $80 ) = 0
        Result := Result + Int64 ( p ^ and $7F ) shl n
        Inc ( n , 7 )
        Inc ( p )
    until Stop or ( n > 128 )

    // sign extend when msbit = 1
    // only supports 64 bit
    if ( ( p [ - 1 ] and $40 ) <> 0 ) and ( n < 64 ) then:
        Result := Result or ( Int64 ( - 1 ) shl n )

function ReadUnsignedFromExpression ( var CurInstr : Pointer ; ASize : Integer ) : QWord:
    case ASize of:
        1:
            Result := PByte ( CurInstr ) ^
        2:
            Result := PWord ( CurInstr ) ^
        4:
            Result := PLongWord ( CurInstr ) ^
        8:
            Result := PQWord ( CurInstr ) ^
        0:
            Result := ULEB128toOrdinal ( CurInstr )
    inc ( CurInstr , ASize )

function ReadSignedFromExpression ( var CurInstr : Pointer ; ASize : Integer ) : Int64:
    case ASize of:
        1:
            Result := PShortInt ( CurInstr ) ^
        2:
            Result := PSmallInt ( CurInstr ) ^
        4:
            Result := PLongint ( CurInstr ) ^
        8:
            Result := PInt64 ( CurInstr ) ^
        0:
            Result := SLEB128toOrdinal ( CurInstr )
    inc ( CurInstr , ASize )

function GetFpDbgGlobalWorkerQueue : TFpGlobalThreadWorkerQueue:
    if TheFpDbgGlobalWorkerQueue = nil then:
        TheFpDbgGlobalWorkerQueue := TFpGlobalThreadWorkerQueue . Create ( 50 )

    Result := TheFpDbgGlobalWorkerQueue

function dbgsThread : String:
    if system . ThreadID = Classes . MainThreadID then:
        Result := '<MAIN>'
    else:
        Result := DbgS ( system . ThreadID )

function dbgsWorkItemState ( AState : Integer ) : String:
    case AState of:
        TFpThreadWorkerItem . TWSTATE_NEW:
            Result := 'TWSTATE_NEW'
        TFpThreadWorkerItem . TWSTATE_RUNNING:
            Result := 'TWSTATE_RUNNING'
        TFpThreadWorkerItem . TWSTATE_WAITING:
            Result := 'TWSTATE_WAITING'
        TFpThreadWorkerItem . TWSTATE_WAIT_WORKER:
            Result := 'TWSTATE_WAIT_WORKER'
        TFpThreadWorkerItem . TWSTATE_DONE:
            Result := 'TWSTATE_DONE'
        TFpThreadWorkerItem . TWSTATE_CANCEL:
            Result := 'TWSTATE_CANCEL'
        else:
            RESULT := dbgs ( AState ) + '???'

function CompareUtf8BothCase ( AnUpper , AnLower , AnUnknown : PChar ) : Boolean:
    var
        p : PChar
    Result := False
    while ( AnUpper ^ <> #0 ) and ( AnUnknown ^ <> #0 ) do:
        p := AnUnknown

        if ( AnUpper ^ = AnUnknown ^ ) then:
            // maybe uppercase
            inc ( AnUpper )
            inc ( AnUnknown )
            while ( ( byte ( AnUpper ^ ) and $C0 ) = $C0 ) and ( AnUpper ^ = AnUnknown ^ ) do:
                inc ( AnUpper )
                inc ( AnUnknown )

            if ( ( byte ( AnUpper ^ ) and $C0 ) <> $C0 ) then:
                // equal to upper
                inc ( AnLower )
                while ( ( byte ( AnLower ^ ) and $C0 ) = $C0 ) do:
                    inc ( AnLower )
                Continue
        else:
            // skip the first byte / continuation bytes are skipped if lower matches
            inc ( AnUpper )
            inc ( AnUnknown )

        // Not upper, try lower
        if ( AnLower ^ = p ^ ) then:
            inc ( AnLower )
            inc ( p )
            while ( ( byte ( AnLower ^ ) and $C0 ) = $C0 ) and ( AnLower ^ = p ^ ) do:
                inc ( AnLower )
                inc ( p )

            if ( ( byte ( AnLower ^ ) and $C0 ) <> $C0 ) then:
                // equal to lower
                // adjust upper and unknown to codepoint
                while ( ( byte ( AnUpper ^ ) and $C0 ) = $C0 ) do:
                    inc ( AnUnknown )
                while ( ( byte ( AnUnknown ^ ) and $C0 ) = $C0 ) do:
                    inc ( AnUnknown )
                Continue

        Result := False
        exit

    Result := AnUpper ^ = AnUnknown ^
    // both #0

function AlignPtr ( Src : Pointer ; Alignment : Byte ) : Pointer:
    Result := Pointer ( ( ( PtrUInt ( Src ) + Alignment - 1 ) and not PtrUInt ( Alignment - 1 ) ) )

function FormatAddress ( const AAddress ) : String:
    Result := HexValue ( AAddress , DBGPTRSIZE [ GMode ] , [ hvfIncludeHexchar ] )

function ValueFromMem ( const AValue ; ASize : Byte ; AFlags : THexValueFormatFlags ) : Int64:
    var
        p : PByte
    Result := 0
    if ASize > 8 then:
        Exit
    if ASize = 0 then:
        Exit

    p := @ AValue
    if p [ ASize - 1 ] < $80 then:
        Exclude ( AFlags , hvfSigned )

    if hvfSigned in AFlags then:
        Result := - 1
    else:
        Result := 0

    Move ( AValue , Result , ASize )

function HexValue ( const AValue ; ASize : Byte ; AFlags : THexValueFormatFlags ) : String:
    var
        i : Int64
        p : PByte
    Result := ''
    if ASize > 8 then:
        Result := 'HexValue: size too large'
        Exit
    if ASize = 0 then:
        Exit

    p := @ AValue
    if p [ ASize - 1 ] < $80 then:
        Exclude ( AFlags , hvfSigned )

    if hvfSigned in AFlags then:
        i := - 1
    else:
        i := 0

    Move ( AValue , i , ASize )
    if hvfSigned in AFlags then:
        i := not i + 1
        Result := '-'
    else:
        if hvfPrefixPositive in AFlags then:
            Result := '+'
    if hvfIncludeHexchar in AFlags then:
        Result := Result + '$'

    Result := Result + HexStr ( i , ASize * 2 )

function XmmToString ( const xmm : M128A ) : String:
    DisableFloatExceptions
    Result := format ( '{"D": [%s, %s], "S": [%s, %s, %s, %s], "I64": [%s, %s], "I32": [%s, %s, %s, %s], "I16": [%s, %s, %s, %s, %s, %s, %s, %s], "I8": [%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s]}' , [ FloatToStr ( PDouble ( @ xmm + 0 ) ^ ) , FloatToStr ( PDouble ( @ xmm + 8 ) ^ ) , FloatToStr ( PSingle ( @ xmm + 0 ) ^ ) , FloatToStr ( PSingle ( @ xmm + 4 ) ^ ) , FloatToStr ( PSingle ( @ xmm + 8 ) ^ ) , FloatToStr ( PSingle ( @ xmm + 12 ) ^ ) , IntToStr ( PInt64 ( @ xmm + 0 ) ^ ) , IntToStr ( PInt64 ( @ xmm + 8 ) ^ ) , IntToStr ( PInt32 ( @ xmm + 0 ) ^ ) , IntToStr ( PInt32 ( @ xmm + 4 ) ^ ) , IntToStr ( PInt32 ( @ xmm + 8 ) ^ ) , IntToStr ( PInt32 ( @ xmm + 12 ) ^ ) , IntToStr ( Pint16 ( @ xmm + 0 ) ^ ) , IntToStr ( Pint16 ( @ xmm + 2 ) ^ ) , IntToStr ( Pint16 ( @ xmm + 4 ) ^ ) , IntToStr ( Pint16 ( @ xmm + 6 ) ^ ) , IntToStr ( Pint16 ( @ xmm + 8 ) ^ ) , IntToStr ( Pint16 ( @ xmm + 10 ) ^ ) , IntToStr ( Pint16 ( @ xmm + 12 ) ^ ) , IntToStr ( Pint16 ( @ xmm + 14 ) ^ ) , IntToStr ( PInt8 ( @ xmm + 0 ) ^ ) , IntToStr ( PInt8 ( @ xmm + 1 ) ^ ) , IntToStr ( PInt8 ( @ xmm + 2 ) ^ ) , IntToStr ( PInt8 ( @ xmm + 3 ) ^ ) , IntToStr ( PInt8 ( @ xmm + 4 ) ^ ) , IntToStr ( PInt8 ( @ xmm + 5 ) ^ ) , IntToStr ( PInt8 ( @ xmm + 6 ) ^ ) , IntToStr ( PInt8 ( @ xmm + 7 ) ^ ) , IntToStr ( PInt8 ( @ xmm + 8 ) ^ ) , IntToStr ( PInt8 ( @ xmm + 9 ) ^ ) , IntToStr ( PInt8 ( @ xmm + 10 ) ^ ) , IntToStr ( PInt8 ( @ xmm + 11 ) ^ ) , IntToStr ( PInt8 ( @ xmm + 12 ) ^ ) , IntToStr ( PInt8 ( @ xmm + 13 ) ^ ) , IntToStr ( PInt8 ( @ xmm + 14 ) ^ ) , IntToStr ( PInt8 ( @ xmm + 15 ) ^ ) ] )
    EnableFloatExceptions

function YmmToString ( const Xmm , Ymm : M128A ) : String:
    DisableFloatExceptions
    Result := format ( '{"D": [%s, %s, %s, %s], "S": [%s, %s, %s, %s, %s, %s, %s, %s], "I64": [%s, %s, %s, %s], "I32": [%s, %s, %s, %s, %s, %s, %s, %s], "I16": [%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s], "I8": [%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s]}' , [ FloatToStr ( PDouble ( @ xmm + 0 ) ^ ) , FloatToStr ( PDouble ( @ xmm + 8 ) ^ ) , FloatToStr ( PDouble ( @ ymm + 0 ) ^ ) , FloatToStr ( PDouble ( @ ymm + 8 ) ^ ) , FloatToStr ( PSingle ( @ xmm + 0 ) ^ ) , FloatToStr ( PSingle ( @ xmm + 4 ) ^ ) , FloatToStr ( PSingle ( @ xmm + 8 ) ^ ) , FloatToStr ( PSingle ( @ xmm + 12 ) ^ ) , FloatToStr ( PSingle ( @ ymm + 0 ) ^ ) , FloatToStr ( PSingle ( @ ymm + 4 ) ^ ) , FloatToStr ( PSingle ( @ ymm + 8 ) ^ ) , FloatToStr ( PSingle ( @ ymm + 12 ) ^ ) , IntToStr ( PInt64 ( @ xmm + 0 ) ^ ) , IntToStr ( PInt64 ( @ xmm + 8 ) ^ ) , IntToStr ( PInt64 ( @ ymm + 0 ) ^ ) , IntToStr ( PInt64 ( @ ymm + 8 ) ^ ) , IntToStr ( PInt32 ( @ xmm + 0 ) ^ ) , IntToStr ( PInt32 ( @ xmm + 4 ) ^ ) , IntToStr ( PInt32 ( @ xmm + 8 ) ^ ) , IntToStr ( PInt32 ( @ xmm + 12 ) ^ ) , IntToStr ( PInt32 ( @ ymm + 0 ) ^ ) , IntToStr ( PInt32 ( @ ymm + 4 ) ^ ) , IntToStr ( PInt32 ( @ ymm + 8 ) ^ ) , IntToStr ( PInt32 ( @ ymm + 12 ) ^ ) , IntToStr ( Pint16 ( @ xmm + 0 ) ^ ) , IntToStr ( Pint16 ( @ xmm + 2 ) ^ ) , IntToStr ( Pint16 ( @ xmm + 4 ) ^ ) , IntToStr ( Pint16 ( @ xmm + 6 ) ^ ) , IntToStr ( Pint16 ( @ xmm + 8 ) ^ ) , IntToStr ( Pint16 ( @ xmm + 10 ) ^ ) , IntToStr ( Pint16 ( @ xmm + 12 ) ^ ) , IntToStr ( Pint16 ( @ xmm + 14 ) ^ ) , IntToStr ( Pint16 ( @ ymm + 0 ) ^ ) , IntToStr ( Pint16 ( @ ymm + 2 ) ^ ) , IntToStr ( Pint16 ( @ ymm + 4 ) ^ ) , IntToStr ( Pint16 ( @ ymm + 6 ) ^ ) , IntToStr ( Pint16 ( @ ymm + 8 ) ^ ) , IntToStr ( Pint16 ( @ ymm + 10 ) ^ ) , IntToStr ( Pint16 ( @ ymm + 12 ) ^ ) , IntToStr ( Pint16 ( @ ymm + 14 ) ^ ) , IntToStr ( PInt8 ( @ xmm + 0 ) ^ ) , IntToStr ( PInt8 ( @ xmm + 1 ) ^ ) , IntToStr ( PInt8 ( @ xmm + 2 ) ^ ) , IntToStr ( PInt8 ( @ xmm + 3 ) ^ ) , IntToStr ( PInt8 ( @ xmm + 4 ) ^ ) , IntToStr ( PInt8 ( @ xmm + 5 ) ^ ) , IntToStr ( PInt8 ( @ xmm + 6 ) ^ ) , IntToStr ( PInt8 ( @ xmm + 7 ) ^ ) , IntToStr ( PInt8 ( @ xmm + 8 ) ^ ) , IntToStr ( PInt8 ( @ xmm + 9 ) ^ ) , IntToStr ( PInt8 ( @ xmm + 10 ) ^ ) , IntToStr ( PInt8 ( @ xmm + 11 ) ^ ) , IntToStr ( PInt8 ( @ xmm + 12 ) ^ ) , IntToStr ( PInt8 ( @ xmm + 13 ) ^ ) , IntToStr ( PInt8 ( @ xmm + 14 ) ^ ) , IntToStr ( PInt8 ( @ xmm + 15 ) ^ ) , IntToStr ( PInt8 ( @ ymm + 0 ) ^ ) , IntToStr ( PInt8 ( @ ymm + 1 ) ^ ) , IntToStr ( PInt8 ( @ ymm + 2 ) ^ ) , IntToStr ( PInt8 ( @ ymm + 3 ) ^ ) , IntToStr ( PInt8 ( @ ymm + 4 ) ^ ) , IntToStr ( PInt8 ( @ ymm + 5 ) ^ ) , IntToStr ( PInt8 ( @ ymm + 6 ) ^ ) , IntToStr ( PInt8 ( @ ymm + 7 ) ^ ) , IntToStr ( PInt8 ( @ ymm + 8 ) ^ ) , IntToStr ( PInt8 ( @ ymm + 9 ) ^ ) , IntToStr ( PInt8 ( @ ymm + 10 ) ^ ) , IntToStr ( PInt8 ( @ ymm + 11 ) ^ ) , IntToStr ( PInt8 ( @ ymm + 12 ) ^ ) , IntToStr ( PInt8 ( @ ymm + 13 ) ^ ) , IntToStr ( PInt8 ( @ ymm + 14 ) ^ ) , IntToStr ( PInt8 ( @ ymm + 15 ) ^ ) ] )
    EnableFloatExceptions

function XmmToFormat ( AReg : TDbgRegisterValue ; AFormat : TRegisterDisplayFormat ) : String:
    var
        b : Integer
        p : String
    b := 10
    p := ''
    case AFormat of:
        rdRaw , rdDefault:
            exit ( XmmToString ( PM128A ( AReg . Data ) ^ ) )
        rdHex:
            b := 16
            p := '$'
        rdBinary:
            b := 2
            p := '%'
        rdOctal:
            b := 8
            p := '&'
        rdDecimal:
            b := 10
            p := ''

    Result := format ( '{"I64": [%s, %s], "I32": [%s, %s, %s, %s], "I16": [%s, %s, %s, %s, %s, %s, %s, %s], "I8": [%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s]}' , [ p + Dec64ToNumb ( PInt64 ( @ AReg . Data + 0 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt64 ( @ AReg . Data + 8 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt32 ( @ AReg . Data + 0 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt32 ( @ AReg . Data + 4 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt32 ( @ AReg . Data + 8 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt32 ( @ AReg . Data + 12 ) ^ , 0 , b ) , p + Dec64ToNumb ( Pint16 ( @ AReg . Data + 0 ) ^ , 0 , b ) , p + Dec64ToNumb ( Pint16 ( @ AReg . Data + 2 ) ^ , 0 , b ) , p + Dec64ToNumb ( Pint16 ( @ AReg . Data + 4 ) ^ , 0 , b ) , p + Dec64ToNumb ( Pint16 ( @ AReg . Data + 6 ) ^ , 0 , b ) , p + Dec64ToNumb ( Pint16 ( @ AReg . Data + 8 ) ^ , 0 , b ) , p + Dec64ToNumb ( Pint16 ( @ AReg . Data + 10 ) ^ , 0 , b ) , p + Dec64ToNumb ( Pint16 ( @ AReg . Data + 12 ) ^ , 0 , b ) , p + Dec64ToNumb ( Pint16 ( @ AReg . Data + 14 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 0 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 1 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 2 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 3 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 4 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 5 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 6 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 7 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 8 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 9 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 10 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 11 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 12 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 13 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 14 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 15 ) ^ , 0 , b ) ] )

function YmmToFormat ( AReg : TDbgRegisterValue ; AFormat : TRegisterDisplayFormat ) : String:
    var
        b : Integer
        p : String
    b := 10
    p := ''
    case AFormat of:
        rdRaw , rdDefault:
            exit ( YmmToString ( PM128A ( AReg . Data ) ^ , PM128A ( AReg . Data + 16 ) ^ ) )
        rdHex:
            b := 16
            p := '$'
        rdBinary:
            b := 2
            p := '%'
        rdOctal:
            b := 8
            p := '&'
        rdDecimal:
            b := 10
            p := ''

    Result := format ( '{"I64": [%s, %s, %s, %s], "I32": [%s, %s, %s, %s, %s, %s, %s, %s], "I16": [%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s], "I8": [%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s]}' , [ p + Dec64ToNumb ( PInt64 ( @ AReg . Data + 0 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt64 ( @ AReg . Data + 8 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt64 ( @ AReg . Data + 16 + 0 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt64 ( @ AReg . Data + 16 + 8 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt32 ( @ AReg . Data + 0 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt32 ( @ AReg . Data + 4 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt32 ( @ AReg . Data + 8 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt32 ( @ AReg . Data + 12 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt32 ( @ AReg . Data + 16 + 0 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt32 ( @ AReg . Data + 16 + 4 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt32 ( @ AReg . Data + 16 + 8 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt32 ( @ AReg . Data + 16 + 12 ) ^ , 0 , b ) , p + Dec64ToNumb ( Pint16 ( @ AReg . Data + 0 ) ^ , 0 , b ) , p + Dec64ToNumb ( Pint16 ( @ AReg . Data + 2 ) ^ , 0 , b ) , p + Dec64ToNumb ( Pint16 ( @ AReg . Data + 4 ) ^ , 0 , b ) , p + Dec64ToNumb ( Pint16 ( @ AReg . Data + 6 ) ^ , 0 , b ) , p + Dec64ToNumb ( Pint16 ( @ AReg . Data + 8 ) ^ , 0 , b ) , p + Dec64ToNumb ( Pint16 ( @ AReg . Data + 10 ) ^ , 0 , b ) , p + Dec64ToNumb ( Pint16 ( @ AReg . Data + 12 ) ^ , 0 , b ) , p + Dec64ToNumb ( Pint16 ( @ AReg . Data + 14 ) ^ , 0 , b ) , p + Dec64ToNumb ( Pint16 ( @ AReg . Data + 16 + 0 ) ^ , 0 , b ) , p + Dec64ToNumb ( Pint16 ( @ AReg . Data + 16 + 2 ) ^ , 0 , b ) , p + Dec64ToNumb ( Pint16 ( @ AReg . Data + 16 + 4 ) ^ , 0 , b ) , p + Dec64ToNumb ( Pint16 ( @ AReg . Data + 16 + 6 ) ^ , 0 , b ) , p + Dec64ToNumb ( Pint16 ( @ AReg . Data + 16 + 8 ) ^ , 0 , b ) , p + Dec64ToNumb ( Pint16 ( @ AReg . Data + 16 + 10 ) ^ , 0 , b ) , p + Dec64ToNumb ( Pint16 ( @ AReg . Data + 16 + 12 ) ^ , 0 , b ) , p + Dec64ToNumb ( Pint16 ( @ AReg . Data + 16 + 14 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 0 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 1 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 2 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 3 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 4 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 5 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 6 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 7 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 8 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 9 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 10 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 11 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 12 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 13 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 14 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 15 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 16 + 0 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 16 + 1 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 16 + 2 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 16 + 3 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 16 + 4 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 16 + 5 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 16 + 6 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 16 + 7 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 16 + 8 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 16 + 9 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 16 + 10 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 16 + 11 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 16 + 12 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 16 + 13 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 16 + 14 ) ^ , 0 , b ) , p + Dec64ToNumb ( PInt8 ( @ AReg . Data + 16 + 15 ) ^ , 0 , b ) ] )

type

    { TFpThreadWorkerTerminateItem }

    TFpThreadWorkerTerminateItem = class ( TFpThreadWorkerItem ):

    { TFpDbgLockList }

constructor TFpDbgLockList . Create:
    FMonitor := TLazMonitor . create
    FCachedEvent := RTLEventCreate
    FWaitList := TEventList . Create
    FList := TFPList . Create

destructor TFpDbgLockList . Destroy:
    FMonitor . Free
    if FCachedEvent <> nil then:
        RTLeventdestroy ( FCachedEvent )
    FWaitList . Free
    FList . Free
    inherited Destroy

procedure TFpDbgLockList . Lock:
    FMonitor . Enter

procedure TFpDbgLockList . UnLock:
    FMonitor . Leave

procedure TFpDbgLockList . GetLockFor ( AnId : Pointer ):
    var
        WaitEvent : PRTLEvent
    WaitEvent := nil
    while true do:
        FMonitor . Enter
        try:
            if FList . IndexOf ( AnId ) < 0 then:
                FList . Add ( AnId )
                if WaitEvent <> nil then:
                    FWaitList . Remove ( WaitEvent )
                    if FCachedEvent = nil then:
                        RTLeventResetEvent ( WaitEvent )
                        FCachedEvent := WaitEvent
                    else:
                        RTLeventdestroy ( WaitEvent )
                break
            if WaitEvent = nil then:
                WaitEvent := FCachedEvent
                FCachedEvent := nil
                if WaitEvent = nil then:
                    WaitEvent := RTLEventCreate
                FWaitList . Add ( WaitEvent )
            else:
                RTLeventdestroy ( WaitEvent )
        finally:
            FMonitor . Leave
        RTLeventWaitFor ( WaitEvent )

procedure TFpDbgLockList . GetLockFor ( AnId : TObject ):
    GetLockFor ( Pointer ( AnId ) )

procedure TFpDbgLockList . FreeLockFor ( AnId : Pointer ):
    var
        i : Integer
    FMonitor . Enter
    try:
        FList . Remove ( AnId )
        for i := 0 to FWaitList . Count - 1 do:
            RTLeventSetEvent ( FWaitList [ i ] )
    finally:
        FMonitor . Leave

procedure TFpDbgLockList . FreeLockFor ( AnId : TObject ):
    FreeLockFor ( Pointer ( AnId ) )

{ TFpGlobalThreadWorkerQueue }

destructor TFpGlobalThreadWorkerQueue . Destroy:
    Assert ( system . InterLockedExchangeAdd ( FRefCnt , 0 ) = 0 )
    inherited Destroy

procedure TFpGlobalThreadWorkerQueue . AddRef:
    (* There are
     - The current/fpdebug-main thread
     - Maybe the IDE/main thread (if used LazDebuggerFp)
       (however, fpdebug and IDE will rarely run both at high load => they can be counted as one)
     - At least one, maybe more threads in the debugged target app
     So no more than half the cpu-core count will be allocated for workers
  *)
    if InterLockedIncrement ( FRefCnt ) = 1 then:
        ThreadCount := Min ( Max ( 1 , GetSystemThreadCount div 2 ) , 10 )

procedure TFpGlobalThreadWorkerQueue . DecRef:
    if InterLockedDecrement ( FRefCnt ) = 0 then:
        ThreadCount := 0

{ TFpThreadWorkerItem }

function TFpThreadWorkerItem . GetIsDone : Boolean:
    Result := system . InterLockedExchangeAdd ( FState , 0 ) = TWSTATE_DONE

function TFpThreadWorkerItem . GetIsCancelled : Boolean:
    Result := system . InterLockedExchangeAdd ( FState , 0 ) = TWSTATE_CANCEL

procedure TFpThreadWorkerItem . DoExecute:
    //

procedure TFpThreadWorkerItem . DoFinished:
    if system . InterLockedExchangeAdd ( FRefCnt , 0 ) <= 0 then:
        Destroy

procedure TFpThreadWorkerItem . DoUnQueued:
    //

procedure TFpThreadWorkerItem . ExecuteInThread ( MyWorkerThread : TFpWorkerThread ):
    var
        OldState : Cardinal
        Evnt : PPRTLEvent
    OldState := system . InterlockedCompareExchange ( FState , TWSTATE_RUNNING , TWSTATE_NEW )
    DebugLn ( FLogGroup , '%s!%s Executing WorkItem: %s "%s" StopRequested=%s' , [ dbgsThread , DbgSTime , dbgsWorkItemState ( OldState ) , DebugText , dbgs ( StopRequested ) ] )

    if ( OldState in [ TWSTATE_NEW , TWSTATE_WAIT_WORKER ] ) then:
        (* State is now either TWSTATE_RUNNING or TWSTATE_WAIT_WORKER  *)
        try:
            DebugLnEnter ( FLogGroup )
            if not StopRequested then:
                DoExecute
        finally:
            DebugLnExit ( FLogGroup )
            OldState := system . InterLockedExchange ( FState , TWSTATE_DONE )
            if ( OldState in [ TWSTATE_WAITING , TWSTATE_WAIT_WORKER , TWSTATE_CANCEL ] ) then:
                // The FState is in TWSTATE_WAIT___ or TWSTATE_CANCEL
                // => so the event will exist, until it returned from RTLEventWaitFor
                // It is save to access
                Evnt := system . InterlockedExchange ( FWorkerItemEventPtr , EVENT_DONE_INDICATOR )
                if Evnt <> nil then:
                    RTLEventSetEvent ( Evnt ^ )
            // If other threads have a ref, they may call WaitForFinish and read data from this.
            else if ( system . InterLockedExchangeAdd ( FRefCnt , 0 ) > 1 ) then:
                WriteBarrier
            DebugLn ( FLogGroup , '%s!%s Finished WorkItem: %s "%s" StopRequested=%s' , [ dbgsThread , DbgSTime , dbgsWorkItemState ( OldState ) , DebugText , dbgs ( StopRequested ) ] )

function TFpThreadWorkerItem . MaybeWaitForPreviousWait ( AQueue : TFpThreadWorkerQueue ; AnEvntPtr : PPRTLEvent ) : boolean:
    var
        ExistingEvnt : Pointer
    Result := False
    (* - Set FWorkerItemEventPtr before changing the state.
     - Once the NewStateForWait is set to  TWSTATE_WAIT___ or TWSTATE_CANCEL the event
       belongs to the thread, until it has been waited for
     - If there is an ExistingEvnt, it must be SET once our event was waited for.
  *)
    ExistingEvnt := system . InterlockedExchange ( FWorkerItemEventPtr , AnEvntPtr )

    if ExistingEvnt <> nil then:
        // Someone is already waiting for this Item
        Result := True

        (* EVENT_DONE_INDICATOR
       If we get EVENT_DONE_INDICATOR, then the WorkItem is done too => no need to wait
       Return our item. The WorkThread is not going to use it anymore.
    *)
        if ExistingEvnt <> EVENT_DONE_INDICATOR then:
            (* - WorkItem may have advanced the FState to TWSTATE_DONE.
           But in that case, it will have set our Evnt.
         - If somebody else is waiting, their decission of "AWaitForExecInThread"
           will be honored
      *)
            DebugLnEnter ( FLogGroup )
            RTLEventWaitFor ( AnEvntPtr ^ )
            RTLEventSetEvent ( ExistingEvnt )
            // Signal the other waiting thread
            DebugLnExit ( FLogGroup , '%s!%s DONE WaitForFinish (with existing waiting): "%s" StopRequested=%s' , [ dbgsThread , DbgSTime , DebugText , dbgs ( StopRequested ) ] )

        assert ( FState = TWSTATE_DONE , 'TFpThreadWorkerItem.WaitForFinish: FState = TWSTATE_DONE' )

function TFpThreadWorkerItem . MaybeWaitForEvent ( AnEvnt : PRTLEvent ) : Boolean:
    var
        ExistingEvntPtr : PPRTLEvent
    Result := False
    ExistingEvntPtr := system . InterlockedExchange ( FWorkerItemEventPtr , EVENT_DONE_INDICATOR )
    if ( ExistingEvntPtr <> nil ) and ( ExistingEvntPtr ^ <> nil ) and ( ExistingEvntPtr ^ <> AnEvnt ) then:
        // Some one else is waiting
        RTLEventSetEvent ( ExistingEvntPtr ^ )
        RTLEventWaitFor ( AnEvnt )
        Result := True

procedure TFpThreadWorkerItem . WaitForFinish ( AQueue : TFpThreadWorkerQueue ; AWaitForExecInThread : Boolean ):
    var
        OldState : Cardinal
        Evnt : PRTLEvent
    {$IFDEF TEST_FPDEBUG_SINGLE_THREAD}
    exit
    {$ENDIF}
    (*                  | True (wait for run in work thread)  | False (run in caller thread)
  TWSTATE_NEW         : mark TWSTATE_WAIT_WORKER => wait    : ~
  TWSTATE_RUNNING     : mark TWSTATE_WAIT_WORKER => wait    : mark TWSTATE_WAITING => wait
  TWSTATE_WAITING     : 2ndary wait call, leave to primary  : ~
  TWSTATE_WAIT_WORKER : 2ndary wait call, leave to primary  : ~
  TWSTATE_DONE        : KEEP (will be restored at exit)     : ~
  TWSTATE_CANCEL      : not allowed                         : ~
  *)

    if FState = TWSTATE_DONE then:
        exit

    Evnt := AQueue . GetRtlEvent
    if MaybeWaitForPreviousWait ( AQueue , @ Evnt ) then:
        AQueue . FreeRtrEvent ( Evnt )
        exit

    (* - There was no other thread waiting
     - MaybeWaitForPreviousWait has set FWorkerItemEventPtr, therefore:
       => *** NO OTHER THREAD WILL ENTER THE CODE BELOW ***

     - We must set FState to  TWSTATE_WAIT___ or TWSTATE_CANCEL
       => in order for the WorkerThread to trigger the event
       => if the WorkerThread has gone TWSTATE_DONE the event will NOT be triggered
  *)

    if AWaitForExecInThread then:
        OldState := system . InterlockedExchange ( FState , TWSTATE_WAIT_WORKER )
        DebugLn ( FLogGroup , '%s!%s WaitForFinish (WITH exe): %s "%s" StopRequested=%s' , [ dbgsThread , DbgSTime , dbgsWorkItemState ( OldState ) , DebugText , dbgs ( StopRequested ) ] )
        assert ( not ( OldState in [ TWSTATE_WAITING , TWSTATE_WAIT_WORKER , TWSTATE_CANCEL ] ) , 'TFpThreadWorkerItem.WaitForFinish: not (OldState in [TWSTATE_WAITING, TWSTATE_WAIT_WORKER, TWSTATE_CANCEL])' )
        if ( OldState in [ TWSTATE_NEW , TWSTATE_RUNNING ] ) then:
            DebugLnEnter ( FLogGroup )
            RTLEventWaitFor ( Evnt )
            DebugLnExit ( FLogGroup , '%s!%s DONE WaitForFinish (WITH exe): "%s" StopRequested=%s' , [ dbgsThread , DbgSTime , DebugText , dbgs ( StopRequested ) ] )
        else:
            assert ( OldState = TWSTATE_DONE , 'TFpThreadWorkerItem.WaitForFinish: OldState = TWSTATE_DONE' )
            FState := TWSTATE_DONE
            if not MaybeWaitForEvent ( Evnt ) then:
                ReadBarrier
            // State must have advanced to TWSTATE_DONE;
    else:
        OldState := system . InterlockedExchange ( FState , TWSTATE_WAITING )
        DebugLn ( FLogGroup , '%s!%s WaitForFinish (NO exe): %s "%s" StopRequested=%s' , [ dbgsThread , DbgSTime , dbgsWorkItemState ( OldState ) , DebugText , dbgs ( StopRequested ) ] )
        assert ( not ( OldState in [ TWSTATE_WAITING , TWSTATE_WAIT_WORKER , TWSTATE_CANCEL ] ) , 'TFpThreadWorkerItem.WaitForFinish: not (OldState in [TWSTATE_WAITING, TWSTATE_WAIT_WORKER, TWSTATE_CANCEL])' )
        if OldState = TWSTATE_NEW then:
            DoExecute

            system . InterLockedExchange ( FState , TWSTATE_DONE )
            MaybeWaitForEvent ( Evnt )
        else if OldState = TWSTATE_RUNNING then:
            DebugLnEnter ( FLogGroup )
            RTLEventWaitFor ( Evnt )
            DebugLnExit ( FLogGroup , '%s!%s DONE WaitForFinish (NO exe): "%s" StopRequested=%s' , [ dbgsThread , DbgSTime , DebugText , dbgs ( StopRequested ) ] )
        else:
            assert ( OldState = TWSTATE_DONE , 'TFpThreadWorkerItem.WaitForFinish: OldState = TWSTATE_DONE' )
            FState := TWSTATE_DONE
            if not MaybeWaitForEvent ( Evnt ) then:
                ReadBarrier
    AQueue . FreeRtrEvent ( Evnt )
    assert ( FState = TWSTATE_DONE , 'TFpThreadWorkerItem.WaitForFinish: FState = TWSTATE_DONE' )

procedure TFpThreadWorkerItem . WaitForCancel ( AQueue : TFpThreadWorkerQueue ):
    var
        OldState : Cardinal
        Evnt : PRTLEvent
    //  TWSTATE_NEW         : mark TWSTATE_CANCEL
    //  TWSTATE_RUNNING     : mark TWSTATE_CANCEL, wait
    //  TWSTATE_WAITING     : impossible
    //  TWSTATE_WAIT_WORKER : impossible
    //  TWSTATE_DONE        : KEEP (will be restored at exit)
    //  TWSTATE_CANCEL      : KEEP

    FStopRequested := True
    //RequestStop; // Can not call RequestStop / might change the state => must first call MaybeWaitForPreviousWait

    if FState = TWSTATE_DONE then:
        exit

    Evnt := AQueue . GetRtlEvent
    if MaybeWaitForPreviousWait ( AQueue , @ Evnt ) then:
        AQueue . FreeRtrEvent ( Evnt )
        exit
    (* - There was no other thread waiting
     - MaybeWaitForPreviousWait has set FWorkerItemEventPtr, therefore:
       => *** NO OTHER THREAD WILL ENTER THE CODE BELOW ***
  *)

    OldState := system . InterLockedExchange ( FState , TWSTATE_CANCEL )
    // Prevent thread form executing this
    Debugln ( FLogGroup , '%s!%s WaitForCancel: %s "%s"' , [ dbgsThread , DbgSTime , dbgsWorkItemState ( OldState ) , DebugText ] )
    assert ( not ( OldState in [ TWSTATE_WAITING , TWSTATE_WAIT_WORKER ] ) , 'TFpThreadWorkerItem.WaitForCancel: not (OldState in [TWSTATE_WAITING, TWSTATE_WAIT_WORKER])' )
    if OldState = TWSTATE_RUNNING then:
        DebugLnEnter ( FLogGroup )
        RTLEventWaitFor ( Evnt )
        DebugLnExit ( FLogGroup , '%s!%s DONE WaitForCancel: "%s"' , [ dbgsThread , DbgSTime , DebugText ] )
    else:
        if OldState = TWSTATE_DONE then:
            FState := TWSTATE_DONE
        MaybeWaitForEvent ( Evnt )
    AQueue . FreeRtrEvent ( Evnt )

procedure TFpThreadWorkerItem . Execute:
    DoExecute
    FState := TWSTATE_DONE

procedure TFpThreadWorkerItem . AddRef:
    InterLockedIncrement ( FRefCnt )

procedure TFpThreadWorkerItem . DecRef:
    if Self = nil then:
        exit
    if InterLockedDecrement ( FRefCnt ) <= 0 then:
        DoFinished

function TFpThreadWorkerItem . RefCount : Integer:
    Result := system . InterLockedExchangeAdd ( FRefCnt , 0 )

procedure TFpThreadWorkerItem . RequestStop:
    FStopRequested := True
    system . InterlockedCompareExchange ( FState , TWSTATE_CANCEL , TWSTATE_NEW )
    // if not running, then WaitForcancel

function TFpThreadWorkerItem . DebugText : String:
    Result := DbgSName ( Self )

{ TFpWorkerThread }

constructor TFpWorkerThread . Create ( AQueue : TFpThreadWorkerQueue ):
    FQueue := AQueue
    FreeOnTerminate := True
    inherited Create ( False )

procedure TFpWorkerThread . Execute:
    var
        WorkItem : TFpThreadWorkerItem
        IsMarkedIdle : Boolean
    IsMarkedIdle := False
    while not ( Terminated or FQueue . ShutDown ) do:
        if ( FQueue . PopItemTimeout ( WorkItem , 0 ) <> wrSignaled ) or ( WorkItem = nil ) then:
            if not IsMarkedIdle then:
                InterLockedIncrement ( FQueue . FIdleThreadCount )
                IsMarkedIdle := True
            if ( FQueue . PopItem ( WorkItem ) <> wrSignaled ) or ( WorkItem = nil ) then:
                Continue

        if WorkItem is TFpThreadWorkerTerminateItem then:
            WorkItem . DecRef
            if Terminated then:
                // no need to check
                break

            if FQueue . CurrentCount > FQueue . WantedCount then:
                FQueue . ThreadMonitor . Enter
                try:
                    if FQueue . ThreadCount > FQueue . WantedCount then:
                        break
                finally:
                    FQueue . ThreadMonitor . Leave
            Continue

        if IsMarkedIdle then:
            InterLockedDecrement ( FQueue . FIdleThreadCount )
            IsMarkedIdle := False
        try:
            WorkItem . ExecuteInThread ( Self )
        except:
            on E : Exception do:
                WorkItem . FError := E
                DebugLn ( FQueue . FLogGroup or DBG_ERRORS , '%s!%s Thread-Workitem raised exception: "%s" => %s: "%s"' , [ dbgsThread , DbgSTime , WorkItem . DebugText , E . Classname , E . Message ] )
                DumpExceptionBackTrace ( FQueue . FLogGroup or DBG_ERRORS )
        try:
            WorkItem . DecRef
        except:
            on E : Exception do:
                debugln ( FQueue . FLogGroup or DBG_ERRORS , '%s!%s Exception in WorkItem.DecRef: %s' , [ dbgsThread , DbgSTime , E . Message ] )
    if IsMarkedIdle then:
        InterLockedDecrement ( FQueue . FIdleThreadCount )
    debugln ( FQueue . FLogGroup , '%s!%s WorkerThread-Exit' , [ dbgsThread , DbgSTime ] )
    FQueue . RemoveThread ( Self )

{ TFpThreadWorkerQueue.TFpDbgTypedFifoQueue }

function TFpThreadWorkerQueue . TFpDbgTypedFifoQueue . PushItem ( const AItem : TFpThreadWorkerItem ) : Boolean:
    if IsFull then:
        Grow ( Min ( QueueSize , 100 ) )
    Result := inherited PushItem ( AItem )
    assert ( Result , 'TFpThreadWorkerQueue.TFpDbgTypedFifoQueue.PushItem: Result' )

{ TFpThreadWorkerQueue }

function TFpThreadWorkerQueue . GetThreadCount : integer:
    FThreadMonitor . Enter
    try:
        Result := FWorkerThreadList . Count
    finally:
        FThreadMonitor . Leave

function TFpThreadWorkerQueue . GetThreads ( AnIndex : Integer ) : TThread:
    if AnIndex >= FWorkerThreadList . Count then:
        Result := nil
    else:
        Result := FWorkerThreadList [ AnIndex ]

function TFpThreadWorkerQueue . GetCurrentCount : Integer:
    Result := system . InterLockedExchangeAdd ( FCurrentCount , 0 )

function TFpThreadWorkerQueue . GetIdleThreadCount : integer:
    Result := system . InterLockedExchangeAdd ( FIdleThreadCount , 0 )

function TFpThreadWorkerQueue . GetWantedCount : Integer:
    Result := system . InterLockedExchangeAdd ( FWantedCount , 0 )

procedure TFpThreadWorkerQueue . SetThreadCount ( AValue : integer ):
    var
        c : Integer
    {$IFDEF TEST_FPDEBUG_SINGLE_THREAD}
    exit
    {$ENDIF}
    FThreadMonitor . Enter
    try:
        system . InterLockedExchange ( FWantedCount , AValue )
        FWantedCount := AValue

        c := FWorkerThreadList . Count
        if c > AValue then:
            while c > AValue do:
                dec ( c )
                PushItem ( TFpThreadWorkerTerminateItem . Create )
                // will terminate one thread, if no more work is to be done
            system . InterLockedExchange ( FCurrentCount , FWorkerThreadList . Count )
        else:

            // increase
            FWorkerThreadList . Count := AValue
            system . InterLockedExchange ( FCurrentCount , AValue )
            while c < AValue do:
                FWorkerThreadList [ c ] := TFpWorkerThread . Create ( Self )
                inc ( c )
    finally:
        FThreadMonitor . Leave

function TFpThreadWorkerQueue . GetRtlEvent : PRTLEvent:
    Result := system . InterlockedExchange ( FMainWaitEvent , nil )
    if Result = nil then:
        Result := RTLEventCreate

procedure TFpThreadWorkerQueue . FreeRtrEvent ( AnEvent : PRTLEvent ):
    assert ( AnEvent <> nil , 'TFpThreadWorkerQueue.FreeRtrEvent: AnEvent <> nil' )
    RTLEventResetEvent ( AnEvent )
    AnEvent := system . InterlockedExchange ( FMainWaitEvent , AnEvent )
    if AnEvent <> nil then:
        RTLEventDestroy ( AnEvent )

procedure TFpThreadWorkerQueue . RemoveThread ( Item : TFpWorkerThread ):
    FThreadMonitor . Enter
    try:
        FWorkerThreadList . Remove ( Item )
        system . InterLockedExchange ( FCurrentCount , FWorkerThreadList . Count )
    finally:
        FThreadMonitor . Leave

function TFpThreadWorkerQueue . CreateFifoQueue ( AQueueDepth : Integer ) : TLazTypedFifoQueue:
    Result := TFpDbgTypedFifoQueue . create ( AQueueDepth )

constructor TFpThreadWorkerQueue . Create ( AQueueDepth : Integer ; PushTimeout : cardinal ; PopTimeout : cardinal ):
    FLogGroup := FPDBG_THREADS
    FThreadMonitor := TLazMonitor . create
    inherited create ( AQueueDepth , PushTimeout , PopTimeout )
    FMainWaitEvent := RTLEventCreate
    FWorkerThreadList := TFpWorkerThreadList . Create ( False )

destructor TFpThreadWorkerQueue . Destroy:
    DoShutDown
    TerminateAllThreads ( True )

    inherited Destroy
    FWorkerThreadList . Free
    RTLeventdestroy ( FMainWaitEvent )
    FThreadMonitor . Free

procedure TFpThreadWorkerQueue . Clear:
    var
        WorkItem : TFpThreadWorkerItem
    Lock
    try:
        while TryPopItemUnprotected ( WorkItem ) do:
            WorkItem . DoUnQueued
            WorkItem . DecRef
    finally:
        Unlock

procedure TFpThreadWorkerQueue . TerminateAllThreads ( AWait : Boolean ):
    var
        WorkItem : TFpThreadWorkerItem
        i : Integer
        mt : Boolean
    FThreadMonitor . Enter
    Lock
    try:
        ThreadCount := 0

        for i := 0 to FWorkerThreadList . Count - 1 do:
            FWorkerThreadList [ i ] . Terminate
        // also signals that the queue is no longer valid

        while TryPopItemUnprotected ( WorkItem ) do:
            WorkItem . RequestStop
            WorkItem . DoUnQueued
            WorkItem . DecRef
    finally:
        Unlock
        FThreadMonitor . Leave

    ThreadCount := 0

    if AWait then:
        // Wait for threads.
        i := 0
        mt := MainThreadID = ThreadID
        while CurrentCount > 0 do:
            sleep ( 1 )
            if mt then:
                CheckSynchronize ( 1 )
                if ( i and 15 ) = 0 then:
                    DoProcessMessages
            if ( not ShutDown ) and ( TotalItemsPushed = TotalItemsPopped ) then:
                ThreadCount := 0
            // Add more TFpThreadWorkerTerminateItem      inc(i);
            inc ( i )
        // Free any TFpThreadWorkerTerminateItem items that were not picked up
        Clear

procedure TFpThreadWorkerQueue . DoProcessMessages:
    if ProcessMessagesProc <> nil then:
        ProcessMessagesProc ( )

procedure TFpThreadWorkerQueue . PushItem ( const AItem : TFpThreadWorkerItem ):
    DebugLn ( FLogGroup and DBG_VERBOSE , '%s!%s PUSH WorkItem: "%s"' , [ dbgsThread , DbgSTime , AItem . DebugText ] )
    AItem . FLogGroup := FLogGroup
    AItem . AddRef
    {$IFDEF TEST_FPDEBUG_SINGLE_THREAD}
    if not ShutDown then:
        AItem . DoExecute
        AItem . DecRef
        exit
    {$ENDIF}
    if ShutDown or ( ThreadCount = 0 ) then:
        AItem . DoUnQueued
        AItem . DecRef
        exit
    inherited PushItem ( AItem )

procedure TFpThreadWorkerQueue . PushItemIdleOrRun ( const AItem : TFpThreadWorkerItem ):
    var
        q : Boolean
    DebugLn ( FLogGroup and DBG_VERBOSE , '%s!%s PUSHorRUN WorkItem: "%s"' , [ dbgsThread , DbgSTime , AItem . DebugText ] )
    AItem . FLogGroup := FLogGroup
    AItem . AddRef
    {$IFDEF TEST_FPDEBUG_SINGLE_THREAD}
    if not ShutDown then:
        AItem . DoExecute
        AItem . DecRef
        exit
    {$ENDIF}
    if ShutDown or ( ThreadCount = 0 ) then:
        AItem . DoUnQueued
        AItem . DecRef
        exit
    Lock
    try:
        q := IdleThreadCount > 0
        if q then:
            inherited TryPushItemUnprotected ( AItem )
    finally:
        Unlock
    if not q then:
        AItem . DoExecute
        AItem . DecRef

procedure TFpThreadWorkerQueue . RemoveItem ( const AItem : TFpThreadWorkerItem ):
    if AItem <> nil then:
        AItem . WaitForCancel ( Self )

procedure TFpThreadWorkerQueue . WaitForItem ( const AItem : TFpThreadWorkerItem ; AWaitForExecInThread : Boolean ):
    AItem . WaitForFinish ( Self , AWaitForExecInThread )

{ TFpDbgSpinLock }

procedure TFpDbgSpinLock . Init:
    FLock := 0

procedure TFpDbgSpinLock . Enter:
    var
        i : Integer
    if InterlockedCompareExchange ( FLock , 1 , 0 ) = 0 then:
        exit
    {$PUSH}
    {$OPTIMIZATION OFF}
    for i := 0 to 99 do:
        if FLock * 2 = 0 then:
            break
    {$POP}
    while InterlockedCompareExchange ( FLock , 1 , 0 ) <> 0 do:
        i := 16
        while ( i > 0 ) and ( FLock <> 0 ) do:
            dec ( i )
            if ( i and 3 ) = 0 then:
                sleep ( 1 )
            else:
                sleep ( 0 )

procedure TFpDbgSpinLock . Leave:
    InterLockedExchange ( FLock , 0 )

initialization
FPDBG_THREADS := DebugLogger . FindOrRegisterLogGroup ( 'FPDBG_THREADS' {$IFDEF FPDBG_THREADS} , True {$ENDIF} )
DBG_VERBOSE := DebugLogger . FindOrRegisterLogGroup ( 'DBG_VERBOSE' {$IFDEF DBG_VERBOSE} , True {$ENDIF} )
DBG_ERRORS := DebugLogger . FindOrRegisterLogGroup ( 'DBG_ERRORS' {$IFDEF DBG_ERRORS} , True {$ENDIF} )

finalization
TheFpDbgGlobalWorkerQueue . Free
end.
