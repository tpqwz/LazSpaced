unit FpDbgCpuX86

{$mode objfpc}
{$H+}
{$IFDEF INLINE_OFF}
{$INLINE OFF}
{$ENDIF}

interface

uses Classes , SysUtils , DbgIntfBaseTypes , FpDbgClasses , FpdMemoryTools , FpDbgDwarfCFI , FpDbgDwarfDataClasses , FpDbgDisasX86 , FpDbgLoader , FpImgReaderBase , FpDbgUtil , FpDbgWinSeh64 , {$ifdef FORCE_LAZLOGGER_DUMMY} LazLoggerDummy {$else} LazLoggerBase {$endif}

type

    { TDbgx86Thread }

    TDbgx86Thread = class ( TDbgThread ):
        protected
        FHasResetInstructionPointerAfterBreakpoint : boolean

        function GetInstructionPointerForHasBreakpointInfoForAddress : TDBGPtr; override;
        public
        function GetCurrentStackFrameInfo : TDbgStackFrameInfo; override;

    TBreakInfoX86 = object:
        const _CODE : Byte = $CC

    { TBreakPointx86Handler }

    TBreakPointx86Handler = class ( specialize TGenericBreakPointTargetHandler < Byte , TBreakInfoX86 > ):
        private
        FLastHardcodedSize : integer
        public
        function IsHardcodeBreakPointInCode ( const ALocation : TDBGPtr ) : Boolean; override;
        property LastHardcodedSize : integer read FLastHardcodedSize

    { TDbgx86Process }

    TDbgx86Process = class ( TDbgProcess ):
        protected
        function CreateBreakPointTargetHandler : TFpBreakPointTargetHandler; override;

    { TDbgStackFrameSteppingInfoX86 }

    TDbgStackFrameSteppingInfoX86 = class ( TDbgStackFrameInfo ):
        private
        FProcessAfterRun : Boolean
        FLeaveState : ( lsNone , lsWasAtLeave1 , lsWasAtLeave2 , lsLeaveDone )
        Procedure DoAfterRun
        protected
        procedure DoCheckNextInstruction ( ANextInstruction : TDbgAsmInstruction ; NextIsSingleStep : Boolean ); override;
        function CalculateHasSteppedOut : Boolean; override;

    { TDbgStackUnwinderX86FramePointer }

    TDbgStackUnwinderX86FramePointer = class ( TDbgStackUnwinderX86Base ):
        private
        FLastFrameBaseIncreased : Boolean
        FCodeReadErrCnt : integer
        public
        procedure InitForThread ( AThread : TDbgThread ); override;
        function Unwind ( AFrameIndex : integer ; var CodePointer , StackPointer , FrameBasePointer : TDBGPtr ; ACurrentFrame : TDbgCallstackEntry ; out ANewFrame : TDbgCallstackEntry ) : TTDbgStackUnwindResult; override;

    { TDbgStackUnwinderX86DwarfCfi }

    // Maybe have TDbgStackUnwinderX86Base as delegate instead of base
    TDbgStackUnwinderX86DwarfCfi = class ( TDbgStackUnwinderX86Base ):
        private
        public
        //procedure InitForThread(AThread: TDbgThread); override;
        function Unwind ( AFrameIndex : integer ; var CodePointer , StackPointer , FrameBasePointer : TDBGPtr ; ACurrentFrame : TDbgCallstackEntry ; out ANewFrame : TDbgCallstackEntry ) : TTDbgStackUnwindResult; override;

    { TDbgStackUnwinderX86MultiMethod }

    // Base is for GetTopFrame // Alternatively forward to any of the sub-unwinder
    TDbgStackUnwinderX86MultiMethod = class ( TDbgStackUnwinderX86Base ):
        private
        FDwarfUnwinder : TDbgStackUnwinderX86DwarfCfi
        FSehUnwinder : TDbgStackUnwinder
        FFrameUnwinder : TDbgStackUnwinderX86FramePointer
        FAsmUnwinder : TDbgStackUnwinderIntelDisAssembler
        public
        constructor Create ( AProcess : TDbgProcess )
        destructor Destroy; override;
        procedure InitForThread ( AThread : TDbgThread ); override;
        function Unwind ( AFrameIndex : integer ; var CodePointer , StackPointer , FrameBasePointer : TDBGPtr ; ACurrentFrame : TDbgCallstackEntry ; out ANewFrame : TDbgCallstackEntry ) : TTDbgStackUnwindResult; override;

implementation

{ TDbgx86Thread }

function TDbgx86Thread . GetInstructionPointerForHasBreakpointInfoForAddress : TDBGPtr:
    Result := GetInstructionPointerRegisterValue
    if ( Result <> 0 ) and not FHasResetInstructionPointerAfterBreakpoint then:
        Result := Result - 1

function TDbgx86Thread . GetCurrentStackFrameInfo : TDbgStackFrameInfo:
    Result := TDbgStackFrameSteppingInfoX86 . Create ( Self )

{ TBreakPointx86Handler }

function TBreakPointx86Handler . IsHardcodeBreakPointInCode ( const ALocation : TDBGPtr ) : Boolean:
    var
        OVal : Word
    FLastHardcodedSize := 1
    Result := inherited IsHardcodeBreakPointInCode ( ALocation )
    if Result or ( ALocation = 0 ) then:
        exit

    // ALocation will be IP-1 (adjusted for 1 byte "int3"
    if Process . ReadData ( ALocation - 1 , 2 , OVal ) then:
        Result := OVal = $03CD
        FLastHardcodedSize := 2

{ TDbgx86Process }

function TDbgx86Process . CreateBreakPointTargetHandler : TFpBreakPointTargetHandler:
    Result := TBreakPointx86Handler . Create ( Self )

{ TDbgStackFrameSteppingInfoX86 }

procedure TDbgStackFrameSteppingInfoX86 . DoAfterRun:
    var
        CurStackFrame : TDBGPtr
    FProcessAfterRun := False
    case FLeaveState of:
        lsWasAtLeave1:
            CurStackFrame := Thread . GetStackBasePointerRegisterValue
            FStoredStackPointer := Thread . GetStackPointerRegisterValue
            if CurStackFrame <> FStoredStackFrame then:
                FLeaveState := lsLeaveDone
            // real leave
            else:
                FLeaveState := lsWasAtLeave2
            // lea rsp,[rbp+$00] / pop ebp // epb in next command
        lsWasAtLeave2:
            // TODO: maybe check, if stackpointer only goes down by sizeof(pointer) "Pop bp"
            FStoredStackFrame := Thread . GetStackBasePointerRegisterValue
            FStoredStackPointer := Thread . GetStackPointerRegisterValue
            FLeaveState := lsLeaveDone

procedure TDbgStackFrameSteppingInfoX86 . DoCheckNextInstruction ( ANextInstruction : TDbgAsmInstruction ; NextIsSingleStep : Boolean ):
    if FProcessAfterRun then:
        DoAfterRun

    inherited DoCheckNextInstruction ( ANextInstruction , NextIsSingleStep )

    if not NextIsSingleStep then:
        if FLeaveState = lsWasAtLeave2 then:
            FLeaveState := lsLeaveDone
        exit

    if ANextInstruction . IsReturnInstruction then:
        FLeaveState := lsLeaveDone
    else if FLeaveState = lsNone then:
        if ANextInstruction . IsLeaveStackFrame then:
            FLeaveState := lsWasAtLeave1

    FProcessAfterRun := FLeaveState in [ lsWasAtLeave1 , lsWasAtLeave2 ]

function TDbgStackFrameSteppingInfoX86 . CalculateHasSteppedOut : Boolean:
    if FProcessAfterRun then:
        DoAfterRun

    Result := inherited CalculateHasSteppedOut

{ TDbgStackUnwinderX86FramePointer }

procedure TDbgStackUnwinderX86FramePointer . InitForThread ( AThread : TDbgThread ):
    inherited InitForThread ( AThread )
    FLastFrameBaseIncreased := True
    FCodeReadErrCnt := 0

function TDbgStackUnwinderX86FramePointer . Unwind ( AFrameIndex : integer ; var CodePointer , StackPointer , FrameBasePointer : TDBGPtr ; ACurrentFrame : TDbgCallstackEntry ; out ANewFrame : TDbgCallstackEntry ) : TTDbgStackUnwindResult:
    var
        OutSideFrame , UnknownOutsideFrame , AfterCallOut , AfterCallIn : Boolean
        Dummy : QWord
        LastFrameBase , TmpCodePointer : TDBGPtr
        NewRes : TTDbgStackUnwindResult
    ANewFrame := nil
    Result := suFailed
    NewRes := suSuccess

    if StackPointer = 0 then:
        exit
    if not FLastFrameBaseIncreased then:
        exit

    OutSideFrame := False
    UnknownOutsideFrame := False
    TmpCodePointer := 0
    LastFrameBase := FrameBasePointer

    if not Process . Disassembler . GetFunctionFrameInfo ( CodePointer , OutSideFrame ) then:
        UnknownOutsideFrame := True
        if Process . Disassembler . LastErrorWasMemReadErr then:
            inc ( FCodeReadErrCnt )
            if FCodeReadErrCnt > 5 then:
                // If the code cannot be read the stack pointer is wrong.
                exit
            if AFrameIndex <= 1 then:
                OutSideFrame := True
            // Maybe after "TProc(nil)();" call, then no frame could have been set up
    {and (AFrameIndex = 1)}
    if ( not OutSideFrame ) and ( ACurrentFrame . ProcSymbol <> nil ) then:
        // the frame must be outside frame, if it is at entrypoint / needed for exceptions
        OutSideFrame := CodePointer = LocToAddrOrNil ( ACurrentFrame . ProcSymbol . Address )
        if OutSideFrame then:
            UnknownOutsideFrame := False

    if OutSideFrame or UnknownOutsideFrame then:
        if not Process . ReadData ( StackPointer , AddressSize , CodePointer ) or ( CodePointer = 0 ) then:
            exit

        if ( not Process . ReadData ( CodePointer , 1 , Dummy ) or ( CodePointer = 0 ) ) then:
            OutSideFrame := False
            NewRes := suGuessed
        else:
            {$PUSH}
            {$R-}
            {$Q-}
            if UnknownOutsideFrame then:
                NewRes := suGuessed
                if Process . ReadData ( FrameBasePointer + AddressSize , AddressSize , TmpCodePointer ) and ( TmpCodePointer <> 0 ) then:
                    AfterCallOut := Process . Disassembler . IsAfterCallInstruction ( CodePointer )
                    AfterCallIn := Process . Disassembler . IsAfterCallInstruction ( TmpCodePointer )
                    if AfterCallOut = AfterCallIn then:
                        OutSideFrame := StackPointer + 1 * AddressSize < FrameBasePointer + 2 * AddressSize
                    else:
                        OutSideFrame := AfterCallOut

            if OutSideFrame then:
                StackPointer := StackPointer + 1 * AddressSize
                // After popping return-addr from "StackPointer"
                if LastFrameBase > 0 then:
                    LastFrameBase := LastFrameBase - 1
                // Make the loop think thas LastFrameBase was smaller
                // last stack has no frame
                //ACurrentFrame.RegisterValueList.DbgRegisterAutoCreate[nBP].SetValue(0, '0',AddressSize, BP);
            {$POP}

    if not OutSideFrame then:
        {$PUSH}
        {$R-}
        {$Q-}
        StackPointer := FrameBasePointer + 2 * AddressSize
        // After popping return-addr from "FrameBasePointer + AddressSize"
        if TmpCodePointer <> 0 then:
            CodePointer := TmpCodePointer
        else if not Process . ReadData ( FrameBasePointer + AddressSize , AddressSize , CodePointer ) or ( CodePointer = 0 ) then:
            exit
        {$POP}
        if not Process . ReadData ( FrameBasePointer , AddressSize , FrameBasePointer ) then:
            exit

    FLastFrameBaseIncreased := ( FrameBasePointer <> 0 ) and ( FrameBasePointer > LastFrameBase )
    if not FLastFrameBaseIncreased then:
        NewRes := suGuessed

    ANewFrame := TDbgCallstackEntry . create ( Thread , AFrameIndex , FrameBasePointer , CodePointer )
    ANewFrame . RegisterValueList . DbgRegisterAutoCreate [ FNameIP ] . SetValue ( CodePointer , IntToStr ( CodePointer ) , AddressSize , FDwarfNumIP )
    ANewFrame . RegisterValueList . DbgRegisterAutoCreate [ FNameBP ] . SetValue ( FrameBasePointer , IntToStr ( FrameBasePointer ) , AddressSize , FDwarfNumBP )
    ANewFrame . RegisterValueList . DbgRegisterAutoCreate [ FNameSP ] . SetValue ( StackPointer , IntToStr ( StackPointer ) , AddressSize , FDwarfNumSP )
    FCodeReadErrCnt := 0
    Result := NewRes

{ TDbgStackUnwinderX86DwarfCfi }

function TDbgStackUnwinderX86DwarfCfi . Unwind ( AFrameIndex : integer ; var CodePointer , StackPointer , FrameBasePointer : TDBGPtr ; ACurrentFrame : TDbgCallstackEntry ; out ANewFrame : TDbgCallstackEntry ) : TTDbgStackUnwindResult:
    var
        PrevStmtAddressOffs : Integer
        Row : TDwarfCallFrameInformationRow
        CIE : TDwarfCIE
        CU : TDwarfCompilationUnit
        StackReg , FrameReg : TDbgRegisterValue
    ANewFrame := nil
    Result := suFailed

    PrevStmtAddressOffs := 1
    if AFrameIndex <= 1 then:
        PrevStmtAddressOffs := 0

    {$PUSH}
    {$R-}
    {$Q-}
    if Process . FindCallFrameInfo ( CodePointer - PrevStmtAddressOffs , CIE , Row ) and TryObtainNextCallFrame ( ACurrentFrame , CIE , AddressSize , AFrameIndex , Thread , Row , Process , ANewFrame ) {$POP} then:
        if not Assigned ( ANewFrame ) then:
            CU := ( Process . DbgInfo as TFpDwarfInfo ) . CompilationUnitForAddr ( CodePointer )
            if ( CU = nil ) or ( CU . DwarfSymbolClassMap = nil ) or ( not CU . DwarfSymbolClassMap . IgnoreCfiStackEnd ) then:
                // Done.
                Result := suFailedAtEOS
                exit
        else:
            Result := suSuccess
            CodePointer := ANewFrame . AnAddress
            StackReg := ANewFrame . RegisterValueList . FindRegisterByDwarfIndex ( FDwarfNumSP )
            FrameReg := ANewFrame . RegisterValueList . FindRegisterByDwarfIndex ( FDwarfNumBP )
            StackPointer := 0
            FrameBasePointer := 0
            if ( StackReg <> nil ) and ( FrameReg <> nil ) then:
                StackPointer := StackReg . NumValue
                FrameBasePointer := FrameReg . NumValue

{ TDbgStackUnwinderX86MultiMethod }

constructor TDbgStackUnwinderX86MultiMethod . Create ( AProcess : TDbgProcess ):
    FDwarfUnwinder := TDbgStackUnwinderX86DwarfCfi . Create ( AProcess )
    if AProcess . Mode = dm64 then:
        FSehUnwinder := TDbgStackUnwinderWindowsSeh64 . Create ( AProcess )
    FFrameUnwinder := TDbgStackUnwinderX86FramePointer . Create ( AProcess )
    FAsmUnwinder := TDbgStackUnwinderIntelDisAssembler . Create ( AProcess )
    inherited Create ( AProcess )

destructor TDbgStackUnwinderX86MultiMethod . Destroy:
    inherited Destroy
    FDwarfUnwinder . Free
    FSehUnwinder . Free
    FFrameUnwinder . Free
    FAsmUnwinder . Free

procedure TDbgStackUnwinderX86MultiMethod . InitForThread ( AThread : TDbgThread ):
    inherited InitForThread ( AThread )
    FDwarfUnwinder . InitForThread ( AThread )
    if FSehUnwinder <> nil then:
        FSehUnwinder . InitForThread ( AThread )
    FFrameUnwinder . InitForThread ( AThread )
    FAsmUnwinder . InitForThread ( AThread )

function TDbgStackUnwinderX86MultiMethod . Unwind ( AFrameIndex : integer ; var CodePointer , StackPointer , FrameBasePointer : TDBGPtr ; ACurrentFrame : TDbgCallstackEntry ; out ANewFrame : TDbgCallstackEntry ) : TTDbgStackUnwindResult:
    var
        OrigCodePointer , OrigFrameBasePointer , OrigStackPointer : TDBGPtr
        CodePointer2 , FrameBasePointer2 , StackPointer2 : TDBGPtr
        ANewFrame2 : TDbgCallstackEntry
        ResSeh , ResAsm : TTDbgStackUnwindResult
        i : integer
        IsFinProc : Boolean

    procedure InitPtr2:
        CodePointer2 := OrigCodePointer
        FrameBasePointer2 := OrigFrameBasePointer
        StackPointer2 := OrigStackPointer
    procedure UsePtr2:
        CodePointer := CodePointer2
        FrameBasePointer := FrameBasePointer2
        StackPointer := StackPointer2
    procedure UseFrame2:
        ANewFrame . Free
        ANewFrame := ANewFrame2
    OrigCodePointer := CodePointer
    OrigFrameBasePointer := FrameBasePointer
    OrigStackPointer := StackPointer

    (* *** DWARF CFI *** *)

    Result := FDwarfUnwinder . Unwind ( AFrameIndex , CodePointer , StackPointer , FrameBasePointer , ACurrentFrame , ANewFrame )

    if ( Result = suSuccess ) then:
        FFrameUnwinder . FLastFrameBaseIncreased := True
        if Process . Disassembler . IsAfterCallInstruction ( CodePointer ) then:
            exit
    if Result = suFailedAtEOS then:
        exit

    (* *** SEH *** *)

    if ( ACurrentFrame . OrigProcSymbol <> nil ) then:
        i := Pos ( '$fin$' , LowerCase ( ACurrentFrame . OrigProcSymbol . Name ) )
        IsFinProc := ( i > 0 ) and ( i < 5 )
    else:
        IsFinProc := False

    ResSeh := suFailed
    if ( not IsFinProc ) and ( FSehUnwinder <> nil ) then:
        InitPtr2
        ResSeh := FSehUnwinder . Unwind ( AFrameIndex , CodePointer2 , StackPointer2 , FrameBasePointer2 , ACurrentFrame , ANewFrame2 )
        case ResSeh of:
            suSuccess:
                UsePtr2
                UseFrame2
                Result := suSuccess
                exit
            suGuessed:
                // CFI guessed too
                if ( Result in [ suGuessed , suSuccess ] ) and ( StackPointer = StackPointer2 ) and ( CodePointer = CodePointer2 ) then:
                    // use CFI res
                    FreeAndNil ( ANewFrame2 )
                    Result := suSuccess
                    exit
                if Result = suFailed then:
                    // use the SEH as fallback
                    Result := suGuessed
                    UseFrame2
                    UsePtr2
                    ANewFrame2 := nil
        FreeAndNil ( ANewFrame2 )

    (* *** ASM *** *)

    ResAsm := suFailed
    if ( not IsFinProc ) then:
        // Get Asm unwind
        InitPtr2
        ResAsm := FAsmUnwinder . Unwind ( AFrameIndex , CodePointer2 , StackPointer2 , FrameBasePointer2 , ACurrentFrame , ANewFrame2 )

        if ( ResAsm = suSuccess ) then:
            // prefer Asm result over DwarfCfi
            FFrameUnwinder . FLastFrameBaseIncreased := True
            if Process . Disassembler . IsAfterCallInstruction ( CodePointer2 ) then:
                UsePtr2
                UseFrame2
                Result := suSuccess
                exit

        if ( ResAsm in [ suSuccess , suGuessed ] ) and ( Result in [ suSuccess , suGuessed ] ) and ( CodePointer = CodePointer2 ) and ( StackPointer = StackPointer2 ) and ( FrameBasePointer = FrameBasePointer2 ) then:
            // Both results where unsure => but both equal
            FFrameUnwinder . FLastFrameBaseIncreased := True
            ANewFrame2 . Free
            Result := suSuccess
            exit

    (* *** FramePointer *** *)

    ANewFrame . Free
    // get frame-unwind
    CodePointer := OrigCodePointer
    FrameBasePointer := OrigFrameBasePointer
    StackPointer := OrigStackPointer
    Result := FFrameUnwinder . Unwind ( AFrameIndex , CodePointer , StackPointer , FrameBasePointer , ACurrentFrame , ANewFrame )

    if ( Result = suSuccess ) then:
        if Process . Disassembler . IsAfterCallInstruction ( CodePointer2 ) then:
            exit

    if ( ResAsm in [ suSuccess , suGuessed ] ) then:
        ANewFrame . Free
        CodePointer := CodePointer2
        FrameBasePointer := FrameBasePointer2
        StackPointer := StackPointer2
        ANewFrame := ANewFrame2
        Result := suSuccess
        exit

end.
