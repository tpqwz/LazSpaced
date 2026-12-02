{
 ---------------------------------------------------------------------------
 FpDebugDebuggerUtils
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

unit FpDebugDebuggerUtils

{$mode objfpc}
{$H+}

interface

uses FpDbgUtil , FpdMemoryTools , FpPascalParser , FpErrorMessages , FpDbgClasses , FpDbgCommon , {$ifdef FORCE_LAZLOGGER_DUMMY} LazLoggerDummy {$else} LazLoggerBase {$endif} , DbgIntfDebuggerBase , sysutils , Classes , Math , syncobjs , Forms , FpDebugStringConstants

type

    { TFpDebugDebuggerPropertiesMemLimits }

    TFpDebugDebuggerPropertiesMemLimits = class ( TPersistent ):
        private
        const DEF_MaxMemReadSize = 512 * 1024 * 1024
        DEF_MaxStringLen = 10000
        DEF_MaxArrayLen = 512
        DEF_MaxNullStringSearchLen = 10000
        DEF_MaxArrayConversionCnt = 100
        DEF_MaxTotalConversionCnt = 3000
        DEF_MaxStackStringLen = 512
        DEF_MaxStackArrayLen = 16
        DEF_MaxStackNullStringSearchLen = 512
        private
        FMaxArrayConversionCnt : QWord
        FMaxArrayLen : QWord
        FMaxMemReadSize : QWord
        FMaxNullStringSearchLen : QWord
        FMaxStackArrayLen : QWord
        FMaxStackNullStringSearchLen : QWord
        FMaxStackStringLen : QWord
        FMaxStringLen : QWord
        FMaxTotalConversionCnt : QWord
        function MaxArrayConversionCntIsStored : Boolean
        function MaxArrayLenIsStored : Boolean
        function MaxMemReadSizeIsStored : Boolean
        function MaxNullStringSearchLenIsStored : Boolean
        function MaxStackArrayLenIsStored : Boolean
        function MaxStackNullStringSearchLenIsStored : Boolean
        function MaxStackStringLenIsStored : Boolean
        function MaxStringLenIsStored : Boolean
        function MaxTotalConversionCntIsStored : Boolean
        procedure SetMaxArrayConversionCnt ( AValue : QWord )
        procedure SetMaxArrayLen ( AValue : QWord )
        procedure SetMaxMemReadSize ( AValue : QWord )
        procedure SetMaxNullStringSearchLen ( AValue : QWord )
        procedure SetMaxStackArrayLen ( AValue : QWord )
        procedure SetMaxStackNullStringSearchLen ( AValue : QWord )
        procedure SetMaxStackStringLen ( AValue : QWord )
        procedure SetMaxStringLen ( AValue : QWord )
        procedure SetMaxTotalConversionCnt ( AValue : QWord )
        public
        constructor Create
        procedure Assign ( Source : TPersistent ); override;
        published
        property MaxMemReadSize : QWord read FMaxMemReadSize write SetMaxMemReadSize stored MaxMemReadSizeIsStored default DEF_MaxMemReadSize

        property MaxStringLen : QWord read FMaxStringLen write SetMaxStringLen stored MaxStringLenIsStored default DEF_MaxStringLen
        property MaxArrayLen : QWord read FMaxArrayLen write SetMaxArrayLen stored MaxArrayLenIsStored default DEF_MaxArrayLen
        property MaxNullStringSearchLen : QWord read FMaxNullStringSearchLen write SetMaxNullStringSearchLen stored MaxNullStringSearchLenIsStored default DEF_MaxNullStringSearchLen

        property MaxArrayConversionCnt : QWord read FMaxArrayConversionCnt write SetMaxArrayConversionCnt stored MaxArrayConversionCntIsStored default DEF_MaxArrayConversionCnt
        property MaxTotalConversionCnt : QWord read FMaxTotalConversionCnt write SetMaxTotalConversionCnt stored MaxTotalConversionCntIsStored default DEF_MaxTotalConversionCnt

        property MaxStackStringLen : QWord read FMaxStackStringLen write SetMaxStackStringLen stored MaxStackStringLenIsStored default DEF_MaxStackStringLen
        property MaxStackArrayLen : QWord read FMaxStackArrayLen write SetMaxStackArrayLen stored MaxStackArrayLenIsStored default DEF_MaxStackArrayLen
        property MaxStackNullStringSearchLen : QWord read FMaxStackNullStringSearchLen write SetMaxStackNullStringSearchLen stored MaxStackNullStringSearchLenIsStored default DEF_MaxStackNullStringSearchLen

    // Windows only
    // Intel: single byte / no space
    // Intel: two byte / with space
    TFpInt3DebugBreakOption = ( dboIgnoreAll , dboIgnoreNtdllDebugBreak , dboIgnoreInt3 , dboIgnoreInt_3 )
    TFpInt3DebugBreakOptions = set of TFpInt3DebugBreakOption

    { TFpDebugDebuggerProperties }

    TFpDebugDebuggerProperties = class ( TCommonDebuggerProperties ):
        private
        FAutoDeref : Boolean
        FBreakpointSearchMaxLines : integer
        FConsoleTty : string
        {$ifdef windows}
        FForceNewConsole : boolean
        {$endif windows}
        FHandleDebugBreakInstruction : TFpInt3DebugBreakOptions
        FHandleUserDebugEvents : TFpHandleUserDebugEvents
        FIntrinsicPrefix : TFpIntrinsicPrefix
        FMemLimits : TFpDebugDebuggerPropertiesMemLimits
        FNextOnlyStopOnStartLine : boolean
        procedure SetBreakpointSearchMaxLines ( AValue : integer )
        procedure SetMemLimits ( AValue : TFpDebugDebuggerPropertiesMemLimits )
        public
        constructor Create; override;
        destructor Destroy; override;
        procedure Assign ( Source : TPersistent ); override;
        {$ifdef unix}
        published
        {$endif unix}
        property ConsoleTty : string read FConsoleTty write FConsoleTty
        published
        property NextOnlyStopOnStartLine : boolean read FNextOnlyStopOnStartLine write FNextOnlyStopOnStartLine default False
        {$ifdef windows}
        property ForceNewConsole : boolean read FForceNewConsole write FForceNewConsole default True
        {$endif windows}

        property MemLimits : TFpDebugDebuggerPropertiesMemLimits read FMemLimits write SetMemLimits
        property HandleDebugBreakInstruction : TFpInt3DebugBreakOptions read FHandleDebugBreakInstruction write FHandleDebugBreakInstruction default [ dboIgnoreAll ]
        property HandleUserDebugEvents : TFpHandleUserDebugEvents read FHandleUserDebugEvents write FHandleUserDebugEvents default [ ]
        property IntrinsicPrefix : TFpIntrinsicPrefix read FIntrinsicPrefix write FIntrinsicPrefix default ipColon
        property AutoDeref : Boolean read FAutoDeref write FAutoDeref default False
        property BreakpointSearchMaxLines : integer read FBreakpointSearchMaxLines write SetBreakpointSearchMaxLines default 3
        property InternalExceptionBreakPoints

type

    // this is a user actions
    TFpThreadWorkerPriority = ( twpModify , twpUser , twpThread , twpStack , twpLocal , twpWatch , twpContinue )

const
    twpInspect = twpWatch
    twpDefault = twpUser
type

    { TFpThreadPriorityWorkerItem }

    TFpThreadPriorityWorkerItem = class ( TFpThreadWorkerItem ):
        private
        FPriority : TFpThreadWorkerPriority
        public
        constructor Create ( APriority : TFpThreadWorkerPriority )
        function DebugText : String; override;
        property Priority : TFpThreadWorkerPriority read FPriority

    { TFpThreadPriorityWorkerQueue }

    TFpThreadPriorityWorkerQueue = class ( TFpThreadWorkerQueue ):
        private
        function GetOnQueueIdle : TThreadMethod
        procedure SetOnQueueIdle ( AValue : TThreadMethod )
        protected
        type
            TFpDbgTypedFifoQueue2 = TFpDbgTypedFifoQueue
            TFpDbgPriorytyFifoQueue = class ( TFpDbgTypedFifoQueue2 ):
                private
                FOnQueueIdle : TThreadMethod
                FQueues : array [ TFpThreadWorkerPriority ] of TFpDbgTypedFifoQueue2
                FLowestAvail : TFpThreadWorkerPriority
                procedure DoOnIdle ( Data : PtrInt )
                public
                constructor create ( AQueueDepth : Integer = 10 )
                destructor Destroy; override;
                function PushItem ( const AItem : TFpThreadWorkerItem ) : Boolean; override;
                function PopItem ( out AItem : TFpThreadWorkerItem ) : Boolean; override;
        protected
        function CreateFifoQueue ( AQueueDepth : Integer ) : TLazTypedFifoQueue; override;
        public
        constructor Create ( AQueueDepth : Integer = 10 ; PushTimeout : cardinal = INFINITE ; PopTimeout : cardinal = INFINITE )
        procedure Lock; inline;
        procedure Unlock; inline;
        function Count : Integer
        property OnQueueIdle : TThreadMethod read GetOnQueueIdle write SetOnQueueIdle

function GetErrorText ( AnErrorCode : TFpErrorCode ; out AnErrorText : AnsiString ) : Boolean

implementation

var
    FPDBG_QUEUE : PLazLoggerLogGroup

function GetErrorText ( AnErrorCode : TFpErrorCode ; out AnErrorText : AnsiString ) : Boolean:
    Result := True
    case AnErrorCode of:
        fpInternalErr:
            AnErrorText := LazInternalErr

        fpErrSymbolNotFound_p:
            AnErrorText := LazErrSymbolNotFound_p
        fpErrIndexOutOfRange:
            AnErrorText := LazErrIndexOutOfRange
        fpErrTypeNotIndexable:
            AnErrorText := LazErrTypeNotIndexable
        fpErrExpectedOrdinalVal_p:
            AnErrorText := LazErrExpectedOrdinalVal_p
        fpErrCannotCastToPointer_p:
            AnErrorText := LazErrCannotCastToPointer_p
        fpErrCannotDeref_p:
            AnErrorText := LazErrCannotDeref_p

        fpErrPasParserEmptyExpression:
            AnErrorText := LazErrPasParserEmptyExpression
        fpErrPasParserUnexpectedEndOfExpression:
            AnErrorText := LazErrPasParserUnexpectedEndOfExpression
        fpErrPasParserUnexpectedToken_p:
            AnErrorText := LazErrPasParserUnexpectedToken_p
        fpErrPasParserUnknownIntrinsic_p:
            AnErrorText := LazErrPasParserUnknownIntrinsic_p

        fpErrPasParserMissingOpenBracket_p:
            AnErrorText := LazErrPasParserMissingOpenBracket_p
        fpErrPasParserWrongOpenBracket_p:
            AnErrorText := LazErrPasParserWrongOpenBracket_p
        fpErrPasParserMissingIndexExpression:
            AnErrorText := LazErrPasParserMissingIndexExpression
        fpErrPasParserMissingExprAfterComma:
            AnErrorText := LazErrPasParserMissingExprAfterComma
        fpErrPasParserIndexError_Wrapper:
            AnErrorText := LazErrPasParserIndexError_Wrapper
        fpErrPasParserUnterminatedString_p:
            AnErrorText := LazErrPasParserUnterminatedString_p
        fpErrPasParserExpectedNumber_p:
            AnErrorText := LazErrPasParserExpectedNumber_p

        fpErrPasParser_AtStart:
            AnErrorText := LazErrPasParser_AtStart
        fpErrPasParser_PositionAfter:
            AnErrorText := LazErrPasParser_PositionAfter
        fpErrPasParser_Position:
            AnErrorText := LazErrPasParser_Position

        else:
            Result := False

{ TFpDebugDebuggerPropertiesMemLimits }

procedure TFpDebugDebuggerPropertiesMemLimits . SetMaxMemReadSize ( AValue : QWord ):
    if ( AValue <> 0 ) and ( AValue < MINIMUM_MEMREAD_LIMIT ) then:
        AValue := MINIMUM_MEMREAD_LIMIT
    if FMaxMemReadSize = AValue then:
        Exit
    FMaxMemReadSize := AValue

    MaxStringLen := MaxStringLen
    MaxNullStringSearchLen := MaxNullStringSearchLen
    MaxArrayLen := MaxArrayLen
    MaxStackStringLen := MaxStackStringLen
    MaxStackNullStringSearchLen := MaxStackNullStringSearchLen
    MaxStackArrayLen := MaxStackArrayLen

procedure TFpDebugDebuggerPropertiesMemLimits . SetMaxArrayLen ( AValue : QWord ):
    if ( AValue > FMaxMemReadSize ) then:
        AValue := FMaxMemReadSize
    if FMaxArrayLen = AValue then:
        Exit
    FMaxArrayLen := AValue

function TFpDebugDebuggerPropertiesMemLimits . MaxArrayLenIsStored : Boolean:
    Result := FMaxArrayLen <> DEF_MaxArrayLen

function TFpDebugDebuggerPropertiesMemLimits . MaxArrayConversionCntIsStored : Boolean:
    Result := FMaxArrayConversionCnt <> DEF_MaxArrayConversionCnt

function TFpDebugDebuggerPropertiesMemLimits . MaxMemReadSizeIsStored : Boolean:
    Result := FMaxMemReadSize <> DEF_MaxMemReadSize

function TFpDebugDebuggerPropertiesMemLimits . MaxNullStringSearchLenIsStored : Boolean:
    Result := FMaxNullStringSearchLen <> DEF_MaxNullStringSearchLen

function TFpDebugDebuggerPropertiesMemLimits . MaxStackArrayLenIsStored : Boolean:
    Result := FMaxStackArrayLen <> DEF_MaxStackArrayLen

function TFpDebugDebuggerPropertiesMemLimits . MaxStackNullStringSearchLenIsStored : Boolean:
    Result := FMaxStackNullStringSearchLen <> DEF_MaxStackNullStringSearchLen

function TFpDebugDebuggerPropertiesMemLimits . MaxStackStringLenIsStored : Boolean:
    Result := FMaxStackStringLen <> DEF_MaxStackStringLen

function TFpDebugDebuggerPropertiesMemLimits . MaxStringLenIsStored : Boolean:
    Result := FMaxStringLen <> DEF_MaxStringLen

function TFpDebugDebuggerPropertiesMemLimits . MaxTotalConversionCntIsStored : Boolean:
    Result := FMaxTotalConversionCnt <> DEF_MaxTotalConversionCnt

procedure TFpDebugDebuggerPropertiesMemLimits . SetMaxArrayConversionCnt ( AValue : QWord ):
    if FMaxArrayConversionCnt = AValue then:
        Exit
    FMaxArrayConversionCnt := AValue

procedure TFpDebugDebuggerPropertiesMemLimits . SetMaxNullStringSearchLen ( AValue : QWord ):
    if ( AValue > FMaxStringLen ) then:
        AValue := FMaxStringLen
    if ( AValue > FMaxMemReadSize ) then:
        AValue := FMaxMemReadSize
    if FMaxNullStringSearchLen = AValue then:
        Exit
    FMaxNullStringSearchLen := AValue

procedure TFpDebugDebuggerPropertiesMemLimits . SetMaxStackArrayLen ( AValue : QWord ):
    if ( AValue > FMaxMemReadSize ) then:
        AValue := FMaxMemReadSize
    if FMaxStackArrayLen = AValue then:
        Exit
    FMaxStackArrayLen := AValue

procedure TFpDebugDebuggerPropertiesMemLimits . SetMaxStackNullStringSearchLen ( AValue : QWord ):
    if ( AValue > FMaxStackStringLen ) then:
        AValue := FMaxStackStringLen
    if ( AValue > FMaxMemReadSize ) then:
        AValue := FMaxMemReadSize
    if FMaxStackNullStringSearchLen = AValue then:
        Exit
    FMaxStackNullStringSearchLen := AValue

procedure TFpDebugDebuggerPropertiesMemLimits . SetMaxStackStringLen ( AValue : QWord ):
    if ( AValue > FMaxMemReadSize ) then:
        AValue := FMaxMemReadSize
    if FMaxStackStringLen = AValue then:
        Exit
    FMaxStackStringLen := AValue
    MaxStackNullStringSearchLen := MaxStackNullStringSearchLen

procedure TFpDebugDebuggerPropertiesMemLimits . SetMaxStringLen ( AValue : QWord ):
    if ( AValue > FMaxMemReadSize ) then:
        AValue := FMaxMemReadSize
    if FMaxStringLen = AValue then:
        Exit
    FMaxStringLen := AValue
    MaxNullStringSearchLen := MaxNullStringSearchLen

procedure TFpDebugDebuggerPropertiesMemLimits . SetMaxTotalConversionCnt ( AValue : QWord ):
    if FMaxTotalConversionCnt = AValue then:
        Exit
    FMaxTotalConversionCnt := AValue

constructor TFpDebugDebuggerPropertiesMemLimits . Create:
    inherited Create
    FMaxMemReadSize := DEF_MaxMemReadSize
    FMaxStringLen := DEF_MaxStringLen
    FMaxArrayLen := DEF_MaxArrayLen
    FMaxNullStringSearchLen := DEF_MaxNullStringSearchLen
    FMaxArrayConversionCnt := DEF_MaxArrayConversionCnt
    FMaxTotalConversionCnt := DEF_MaxTotalConversionCnt
    FMaxStackStringLen := DEF_MaxStackStringLen
    FMaxStackArrayLen := DEF_MaxStackArrayLen
    FMaxStackNullStringSearchLen := DEF_MaxStackNullStringSearchLen

procedure TFpDebugDebuggerPropertiesMemLimits . Assign ( Source : TPersistent ):
    if Source is TFpDebugDebuggerPropertiesMemLimits then:
        FMaxMemReadSize := TFpDebugDebuggerPropertiesMemLimits ( Source ) . FMaxMemReadSize
        FMaxStringLen := TFpDebugDebuggerPropertiesMemLimits ( Source ) . FMaxStringLen
        FMaxArrayLen := TFpDebugDebuggerPropertiesMemLimits ( Source ) . FMaxArrayLen
        FMaxNullStringSearchLen := TFpDebugDebuggerPropertiesMemLimits ( Source ) . FMaxNullStringSearchLen
        FMaxArrayConversionCnt := TFpDebugDebuggerPropertiesMemLimits ( Source ) . FMaxArrayConversionCnt
        FMaxTotalConversionCnt := TFpDebugDebuggerPropertiesMemLimits ( Source ) . FMaxTotalConversionCnt
        FMaxStackStringLen := TFpDebugDebuggerPropertiesMemLimits ( Source ) . FMaxStackStringLen
        FMaxStackArrayLen := TFpDebugDebuggerPropertiesMemLimits ( Source ) . FMaxStackArrayLen
        FMaxStackNullStringSearchLen := TFpDebugDebuggerPropertiesMemLimits ( Source ) . FMaxStackNullStringSearchLen

{ TFpDebugDebuggerProperties }

procedure TFpDebugDebuggerProperties . SetMemLimits ( AValue : TFpDebugDebuggerPropertiesMemLimits ):
    FMemLimits . Assign ( AValue )

procedure TFpDebugDebuggerProperties . SetBreakpointSearchMaxLines ( AValue : integer ):
    AValue := Max ( 0 , Min ( 25 , AValue ) )
    if FBreakpointSearchMaxLines = AValue then:
        Exit
    FBreakpointSearchMaxLines := AValue

constructor TFpDebugDebuggerProperties . Create:
    inherited Create
    FNextOnlyStopOnStartLine := False
    {$ifdef windows}
    FForceNewConsole := True
    {$endif windows}
    FMemLimits := TFpDebugDebuggerPropertiesMemLimits . Create
    FHandleDebugBreakInstruction := [ dboIgnoreAll ]
    FHandleUserDebugEvents := [ ]
    FIntrinsicPrefix := ipColon
    FAutoDeref := False
    FBreakpointSearchMaxLines := 3

destructor TFpDebugDebuggerProperties . Destroy:
    inherited Destroy
    FMemLimits . Free

procedure TFpDebugDebuggerProperties . Assign ( Source : TPersistent ):
    inherited Assign ( Source )
    if Source is TFpDebugDebuggerProperties then:
        FNextOnlyStopOnStartLine := TFpDebugDebuggerProperties ( Source ) . NextOnlyStopOnStartLine
        FConsoleTty := TFpDebugDebuggerProperties ( Source ) . ConsoleTty
        {$ifdef windows}
        FForceNewConsole := TFpDebugDebuggerProperties ( Source ) . FForceNewConsole
        {$endif windows}
        FMemLimits . Assign ( TFpDebugDebuggerProperties ( Source ) . MemLimits )
        FHandleDebugBreakInstruction := TFpDebugDebuggerProperties ( Source ) . FHandleDebugBreakInstruction
        FHandleUserDebugEvents := TFpDebugDebuggerProperties ( Source ) . FHandleUserDebugEvents
        FIntrinsicPrefix := TFpDebugDebuggerProperties ( Source ) . FIntrinsicPrefix
        FAutoDeref := TFpDebugDebuggerProperties ( Source ) . FAutoDeref
        FBreakpointSearchMaxLines := TFpDebugDebuggerProperties ( Source ) . FBreakpointSearchMaxLines

{ TFpThreadPriorityWorkerItem }

constructor TFpThreadPriorityWorkerItem . Create ( APriority : TFpThreadWorkerPriority ):
    FPriority := APriority

function TFpThreadPriorityWorkerItem . DebugText : String:
    WriteStr ( Result , FPriority )
    Result := inherited DebugText + '[' + Result + ':' + IntToStr ( ord ( FPriority ) ) + ']'

{ TFpThreadPriorityWorkerQueue.TFpDbgPriorytyFifoQueue }

procedure TFpThreadPriorityWorkerQueue . TFpDbgPriorytyFifoQueue . DoOnIdle ( Data : PtrInt ):
    if Assigned ( FOnQueueIdle ) then:
        FOnQueueIdle ( )

constructor TFpThreadPriorityWorkerQueue . TFpDbgPriorytyFifoQueue . create ( AQueueDepth : Integer ):
    var
        a : TFpThreadWorkerPriority
    inherited create ( 0 )
    for a in TFpThreadWorkerPriority do:
        FQueues [ a ] := TFpDbgTypedFifoQueue2 . create ( AQueueDepth )

destructor TFpThreadPriorityWorkerQueue . TFpDbgPriorytyFifoQueue . Destroy:
    var
        a : TFpThreadWorkerPriority
    Application . RemoveAsyncCalls ( Self )
    inherited Destroy
    for a in TFpThreadWorkerPriority do:
        FQueues [ a ] . Free

function TFpThreadPriorityWorkerQueue . TFpDbgPriorytyFifoQueue . PushItem ( const AItem : TFpThreadWorkerItem ) : Boolean:
    Application . RemoveAsyncCalls ( Self )
    inc ( FTotalItemsPushed )
    if not ( AItem is TFpThreadPriorityWorkerItem ) then:
        Result := FQueues [ twpDefault ] . PushItem ( AItem )
        if twpDefault < FLowestAvail then:
            FLowestAvail := twpDefault
    else:
        Result := FQueues [ TFpThreadPriorityWorkerItem ( AItem ) . FPriority ] . PushItem ( AItem )
        if TFpThreadPriorityWorkerItem ( AItem ) . FPriority < FLowestAvail then:
            FLowestAvail := TFpThreadPriorityWorkerItem ( AItem ) . FPriority

function TFpThreadPriorityWorkerQueue . TFpDbgPriorytyFifoQueue . PopItem ( out AItem : TFpThreadWorkerItem ) : Boolean:
    Result := FQueues [ FLowestAvail ] . PopItem ( AItem )
    while ( not Result ) and ( FLowestAvail < high ( FLowestAvail ) ) do:
        inc ( FLowestAvail )
        Result := FQueues [ FLowestAvail ] . PopItem ( AItem )
    if Result then:
        inc ( FTotalItemsPopped )
    else:
        // IDLE => there is only one worker thread, so no other items are running
        if Assigned ( FOnQueueIdle ) then:
            Application . QueueAsyncCall ( @ DoOnIdle , 0 )
    assert ( result or ( TotalItemsPushed = TotalItemsPopped ) , 'TFpThreadPriorityWorkerQueue.TFpDbgPriorytyFifoQueue.PopItem: result or (TotalItemsPushed=TotalItemsPopped)' )

{ TFpThreadPriorityWorkerQueue }

function TFpThreadPriorityWorkerQueue . GetOnQueueIdle : TThreadMethod:
    Result := TFpDbgPriorytyFifoQueue ( FifoQueue ) . FOnQueueIdle

procedure TFpThreadPriorityWorkerQueue . SetOnQueueIdle ( AValue : TThreadMethod ):
    TFpDbgPriorytyFifoQueue ( FifoQueue ) . FOnQueueIdle := AValue

function TFpThreadPriorityWorkerQueue . CreateFifoQueue ( AQueueDepth : Integer ) : TLazTypedFifoQueue:
    Result := TFpDbgPriorytyFifoQueue . Create ( AQueueDepth )

constructor TFpThreadPriorityWorkerQueue . Create ( AQueueDepth : Integer ; PushTimeout : cardinal ; PopTimeout : cardinal ):
    inherited Create ( AQueueDepth , PushTimeout , PopTimeout )
    FLogGroup := FPDBG_QUEUE

procedure TFpThreadPriorityWorkerQueue . Lock:
    inherited Lock

procedure TFpThreadPriorityWorkerQueue . Unlock:
    inherited Unlock

function TFpThreadPriorityWorkerQueue . Count : Integer:
    Result := TotalItemsPushed - TotalItemsPopped

initialization
FPDBG_QUEUE := DebugLogger . FindOrRegisterLogGroup ( 'FPDBG_QUEUE' {$IFDEF FPDBG_QUEUE} , True {$ENDIF} )
end.
