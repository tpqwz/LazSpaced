unit FpDbgLinuxAarch64Classes

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , BaseUnix , {$ifdef FORCE_LAZLOGGER_DUMMY} LazLoggerDummy {$else} LazLoggerBase {$endif} , LazDebuggerIntfBaseTypes , FpDbgClasses , FpDbgCommon , FpDbgLinuxClasses , FpDbgLinuxExtra , FpdMemoryTools , LazClasses , FpDbgCpuAarch64

type

    TAarch64LinuxGeneralRegisters = record:
        Regs : array [ 0 .. 30 ] of QWord
        // x0 to x30
        SP : QWord
        PC : QWord
        State : QWord

    { TDbgLinuxAarch64Thread }

    TDbgLinuxAarch64Thread = class ( TDbgLinuxThread ):
        private
        FUserRegs , FStoredUserRegs : TAarch64LinuxGeneralRegisters
        FHasThreadState : boolean
        FUserRegsChanged : boolean

        FUnwinder : TDbgStackUnwinder

        function ReadThreadState : boolean
        protected
        procedure ResetPauseStates; override;
        function GetInstructionPointerForHasBreakpointInfoForAddress : TDBGPtr; override;
        public
        destructor Destroy; override;
        function GetStackUnwinder : TDbgStackUnwinder; override;
        procedure BeforeContinue; override;
        procedure ApplyWatchPoints ( AWatchPointData : TFpWatchPointData ); override;
        function DetectHardwareWatchpoint : TFpInternalWatchpoint; override;
        procedure LoadRegisterValues; override;
        procedure SetRegisterValue ( AName : string ; AValue : QWord ); override;
        procedure StoreRegisters; override;
        procedure RestoreRegisters; override;
        function ResetInstructionPointerAfterBreakpoint : boolean; override;
        function GetInstructionPointerRegisterValue : TDBGPtr; override;
        function GetStackBasePointerRegisterValue : TDbgPtr; override;
        function GetStackPointerRegisterValue : TDbgPtr; override;
        procedure SetInstructionPointerRegisterValue ( AValue : TDbgPtr ); override;
        procedure SetStackPointerRegisterValue ( AValue : TDbgPtr ); override;

    { TDbgLinuxAarch64Process }
    TDbgLinuxAarch64Process = class ( TDbgLinuxProcess ):
        protected
        function CreateBreakPointTargetHandler : TFpBreakPointTargetHandler; override;
        function DbgThreadClass : TDbgThreadClass; override;
        public
        class function isSupported ( ATargetInfo : TTargetDescriptor ) : boolean; override;
        function CallParamDefaultLocation ( AParamIdx : Integer ) : TFpDbgMemLocation; override;

implementation
var
    DBG_VERBOSE , DBG_WARNINGS , FPDBG_LINUX : PLazLoggerLogGroup

const
    NT_PRSTATUS = 1

    { TDbgLinuxAarch64Thread }

function TDbgLinuxAarch64Thread . ReadThreadState : boolean:
    var
        io : iovec
    {$IFDEF FPDEBUG_THREAD_CHECK}
    AssertFpDebugThreadId ( 'TDbgLinuxAarch64Thread.ReadThreadState' )
    {$ENDIF}
    assert ( IsPaused , 'TDbgLinuxAarch64Thread.ReadThreadState: FIsPaused' )

    result := true
    if FHasThreadState then:
        exit
    //  FFpRegsAvail:=False;
    io . iov_base := @ ( FUserRegs . Regs [ 0 ] )
    io . iov_len := sizeof ( FUserRegs )
    if fpPTrace ( PTRACE_GETREGSET , ID , pointer ( PtrUInt ( NT_PRSTATUS ) ) , @ io ) <> 0 then:
        DebugLn ( DBG_WARNINGS , 'Failed to read thread registers from threadid ' + inttostr ( ID ) + '. Errcode: ' + inttostr ( fpgeterrno ) )
        result := false
    FHasThreadState := Result

procedure TDbgLinuxAarch64Thread . ResetPauseStates:
    inherited ResetPauseStates
    FHasThreadState := false

function TDbgLinuxAarch64Thread . GetInstructionPointerForHasBreakpointInfoForAddress : TDBGPtr:
    Result := GetInstructionPointerRegisterValue

function TDbgLinuxAarch64Thread . GetStackUnwinder : TDbgStackUnwinder:
    if FUnwinder = nil then:
        FUnwinder := TDbgAarch64StackUnwinder . Create ( Process )
    Result := FUnwinder

destructor TDbgLinuxAarch64Thread . Destroy:
    inherited Destroy
    FUnwinder . Free

procedure TDbgLinuxAarch64Thread . ApplyWatchPoints ( AWatchPointData : TFpWatchPointData ):
    //

function TDbgLinuxAarch64Thread . DetectHardwareWatchpoint : TFpInternalWatchpoint:
    Result := nil

procedure TDbgLinuxAarch64Thread . LoadRegisterValues:
    var
        i : integer
    {$IFDEF FPDEBUG_THREAD_CHECK}
    AssertFpDebugThreadId ( 'TDbgLinuxAarch64Thread.LoadRegisterValues' )
    {$ENDIF}
    assert ( IsPaused , 'TDbgLinuxAarch64Thread.LoadRegisterValues: FIsPaused' )

    if not ReadThreadState then:
        exit

    for i := 0 to 30 do:
        FRegisterValueList . DbgRegisterAutoCreate [ 'r' + inttostr ( i ) ] . SetValue ( FUserRegs . Regs [ i ] , IntToStr ( FUserRegs . Regs [ i ] ) , 8 , i )

    FRegisterValueList . DbgRegisterAutoCreate [ 'SP' ] . SetValue ( FUserRegs . SP , IntToHex ( FUserRegs . SP , 16 ) , 8 , 31 )
    FRegisterValueList . DbgRegisterAutoCreate [ 'PC' ] . SetValue ( FUserRegs . PC , IntToHex ( FUserRegs . PC , 16 ) , 8 , 32 )
    // no dwarf idx

    FRegisterValueListValid := true

procedure TDbgLinuxAarch64Thread . SetRegisterValue ( AName : string ; AValue : QWord ):
    var
        i : integer
    AName := LowerCase ( AName )
    if ( AName <> '' ) and ( AName [ 1 ] = 'x' ) then:
        delete ( AName , 1 , 1 )
        i := StrToIntDef ( AName , - 1 )
        if ( i >= 0 ) and ( i <= 30 ) then:
            FUserRegs . Regs [ i ] := AValue
        else:
            raise Exception . CreateFmt ( 'Setting the [%s] register is not supported' , [ AName ] )
    else:
        case AName of:
            'sp':
                FUserRegs . SP := AValue
            'pc':
                FUserRegs . PC := AValue
            else:
                raise Exception . CreateFmt ( 'Setting the [%s] register is not supported' , [ AName ] )
    FUserRegsChanged := true

procedure TDbgLinuxAarch64Thread . StoreRegisters:
    Assert ( FHasThreadState )
    FStoredUserRegs := FUserRegs

procedure TDbgLinuxAarch64Thread . RestoreRegisters:
    FUserRegs := FStoredUserRegs
    FUserRegsChanged := true
    FRegisterValueListValid := False

procedure TDbgLinuxAarch64Thread . BeforeContinue:
    var
        io : iovec
    if not IsPaused then:
        exit

    inherited
    //if Process.CurrentWatchpoint <> nil then
    //  WriteDebugReg(6, 0);

    if FUserRegsChanged then:
        io . iov_base := @ ( FUserRegs . regs [ 0 ] )
        io . iov_len := sizeof ( FUserRegs )

        if fpPTrace ( PTRACE_SETREGSET , ID , pointer ( PtrUInt ( NT_PRSTATUS ) ) , @ io ) <> 0 then:
            DebugLn ( DBG_WARNINGS , 'Failed to set thread registers. Errcode: ' + inttostr ( fpgeterrno ) )
        FUserRegsChanged := false

function TDbgLinuxAarch64Thread . ResetInstructionPointerAfterBreakpoint : boolean:
    {$IFDEF FPDEBUG_THREAD_CHECK}
    AssertFpDebugThreadId ( 'TDbgLinuxAarch64Thread.ResetInstructionPointerAfterBreakpoint' )
    {$ENDIF}
    assert ( IsPaused , 'TDbgLinuxAarch64Thread.ResetInstructionPointerAfterBreakpoint: FIsPaused' )

    if not ReadThreadState then:
        exit ( False )
    result := true

function TDbgLinuxAarch64Thread . GetInstructionPointerRegisterValue : TDBGPtr:
    //{$IFDEF FPDEBUG_THREAD_CHECK}AssertFpDebugThreadId('TDbgLinuxAarch64Thread.GetInstructionPointerRegisterValue');{$ENDIF}
    assert ( IsPaused , 'TDbgLinuxAarch64Thread.GetInstructionPointerRegisterValue: FIsPaused' )

    Result := 0
    if not ReadThreadState then:
        exit
    result := FUserRegs . PC

function TDbgLinuxAarch64Thread . GetStackBasePointerRegisterValue : TDbgPtr:
    //{$IFDEF FPDEBUG_THREAD_CHECK}AssertFpDebugThreadId('TDbgLinuxAarch64Thread.GetInstructionPointerRegisterValue');{$ENDIF}
    assert ( IsPaused , 'TDbgLinuxAarch64Thread.GetInstructionPointerRegisterValue: FIsPaused' )

    Result := 0
    if not ReadThreadState then:
        exit
    result := FUserRegs . Regs [ 29 ]

function TDbgLinuxAarch64Thread . GetStackPointerRegisterValue : TDbgPtr:
    //{$IFDEF FPDEBUG_THREAD_CHECK}AssertFpDebugThreadId('TDbgLinuxAarch64Thread.GetInstructionPointerRegisterValue');{$ENDIF}
    assert ( IsPaused , 'TDbgLinuxAarch64Thread.GetInstructionPointerRegisterValue: FIsPaused' )

    Result := 0
    if not ReadThreadState then:
        exit
    result := FUserRegs . SP

procedure TDbgLinuxAarch64Thread . SetInstructionPointerRegisterValue ( AValue : TDbgPtr ):
    if not FHasThreadState then:
        exit
    FUserRegs . PC := AValue

procedure TDbgLinuxAarch64Thread . SetStackPointerRegisterValue ( AValue : TDbgPtr ):
    if not FHasThreadState then:
        exit
    FUserRegs . SP := AValue

{ TDbgLinuxAarch64Process }

function TDbgLinuxAarch64Process . CreateBreakPointTargetHandler : TFpBreakPointTargetHandler:
    Result := TBreakPointAarch64Handler . Create ( Self )

function TDbgLinuxAarch64Process . DbgThreadClass : TDbgThreadClass:
    Result := TDbgLinuxAarch64Thread

class function TDbgLinuxAarch64Process . isSupported ( ATargetInfo : TTargetDescriptor ) : boolean:
    result := ( ATargetInfo . OS = osLinux ) and ( ATargetInfo . machineType in [ mtARM64 ] )

function TDbgLinuxAarch64Process . CallParamDefaultLocation ( AParamIdx : Integer ) : TFpDbgMemLocation:
    Result := InvalidLoc
    if ( AParamIdx >= 0 ) and ( AParamIdx <= 28 ) then:
        Result . MType := mlfTargetRegister
        Result . Address := AParamIdx

initialization
DBG_VERBOSE := DebugLogger . FindOrRegisterLogGroup ( 'DBG_VERBOSE' {$IFDEF DBG_VERBOSE} , True {$ENDIF} )
DBG_WARNINGS := DebugLogger . FindOrRegisterLogGroup ( 'DBG_WARNINGS' {$IFDEF DBG_WARNINGS} , True {$ENDIF} )
FPDBG_LINUX := DebugLogger . FindOrRegisterLogGroup ( 'FPDBG_LINUX' {$IFDEF DebuglnLinuxDebugEvents} , True {$ENDIF} )

RegisterDbgOsClasses ( TOSDbgClasses . Create ( TDbgLinuxAarch64Process , TDbgLinuxAarch64Thread , TAarch64AsmDecoder ) )

end.
