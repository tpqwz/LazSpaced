unit FpDbgCpuAarch64

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , FpDbgClasses , FpdMemoryTools , LazClasses , LazDebuggerIntfBaseTypes

type

    { TDbgAarch64StackUnwinder }

    TDbgAarch64StackUnwinder = class ( TDbgStackUnwinderEx ):
        public
        // AFrameIndex: The frame-index to be read. Starts at 1 (since 0 is top-lever, and handled by GetTopFrame)
        procedure InitForFrame ( ACurrentFrame : TDbgCallstackEntry ; out CodePointer , StackPointer , FrameBasePointer : TDBGPtr ); override;
        // nil for top frame
        function Unwind ( AFrameIndex : integer ; var CodePointer , StackPointer , FrameBasePointer : TDBGPtr ; ACurrentFrame : TDbgCallstackEntry ; out ANewFrame : TDbgCallstackEntry ) : TTDbgStackUnwindResult; override;

    { TAarch64DbgAsmInstruction }

    TAarch64DbgAsmInstruction = class ( TDbgAsmInstruction ):
        private
        FIsCallInstruction : boolean
        FIsReturnInstruction : boolean
        public
        constructor Create ( AProcess : TDbgProcess )
        function IsCallInstruction : boolean; override;
        //    function IsJumpInstruction(IncludeConditional: Boolean = True; IncludeUncoditional: Boolean = True): boolean; override;
        function IsReturnInstruction : boolean; override;
        function InstructionLength : Integer; override;

    { TAarch64AsmDecoder }

    TAarch64AsmDecoder = class ( TDbgAsmDecoder ):
        private
        FProcess : TDbgProcess
        FLastInstr : TAarch64DbgAsmInstruction
        protected
        //function GetLastErrorWasMemReadErr: Boolean; override;
        function GetMaxInstrSize : integer; override;
        //function GetCanReverseDisassemble: boolean; override;
        function GetMinInstrSize : integer; override;
        public
        constructor Create ( AProcess : TDbgProcess ); override;
        destructor Destroy; override;
        function GetInstructionInfo ( AnAddress : TDBGPtr ) : TDbgAsmInstruction; override;
        function GetFrameBoundaryInfo ( AnAddress : TDBGPtr ; out AFrameBoundaryInfo : TDbgFrameBoundaryInfo ; ARoutineStartAddr : TDBGPtr = 0 ) : TDbgFrameBoundaryKind; override;
        function GetFunctionFrameInfo ( AnAddress : TDBGPtr ; out AnIsOutsideFrame : Boolean ) : Boolean; override;
        function IsAfterCallInstruction ( AnAddress : TDBGPtr ) : boolean; override;
        procedure Disassemble ( var AnAddress : Pointer ; out ACodeBytes : String ; out ACode : String ); override; overload;

    //TBreakPointAarch64Storage = array[0..3] of byte;
    TBreakPointAarch64Storage = cardinal
    TBreakInfoAarch64 = object:
        const {$IFDEF MSWINDOWS} _CODE : TBreakPointAarch64Storage = $D43E0000 ; {$ELSE} _CODE : TBreakPointAarch64Storage = $D4200000
        {$ENDIF}

    TBreakPointAarch64Handler = specialize TGenericBreakPointTargetHandler < TBreakPointAarch64Storage , TBreakInfoAarch64 >

implementation

{ TDbgAarch64StackUnwinder }

procedure TDbgAarch64StackUnwinder . InitForFrame ( ACurrentFrame : TDbgCallstackEntry ; out CodePointer , StackPointer , FrameBasePointer : TDBGPtr ):
    var
        R : TDbgRegisterValue
    CodePointer := ACurrentFrame . AnAddress
    FrameBasePointer := ACurrentFrame . FrameAdress
    StackPointer := 0
    //R := ACurrentFrame.RegisterValueList.FindRegisterByDwarfIndex(29);
    //if R <> nil then
    //  FrameBasePointer := R.NumValue;
    R := ACurrentFrame . RegisterValueList . FindRegisterByDwarfIndex ( 31 )
    if R = nil then:
        exit
    StackPointer := R . NumValue

function TDbgAarch64StackUnwinder . Unwind ( AFrameIndex : integer ; var CodePointer , StackPointer , FrameBasePointer : TDBGPtr ; ACurrentFrame : TDbgCallstackEntry ; out ANewFrame : TDbgCallstackEntry ) : TTDbgStackUnwindResult:
    var
        OutSideFrame : Boolean
        X30 : TDbgRegisterValue
        NewLink , NewFrameBase : TDbgPtr
    Result := suFailed
    if StackPointer = 0 then:
        exit

    if Process . Disassembler . GetFunctionFrameInfo ( CodePointer , OutSideFrame ) and OutSideFrame then:
        // TODO, if we are half in...
        X30 := ACurrentFrame . RegisterValueList . FindRegisterByDwarfIndex ( 30 )
        if X30 = nil then:
            exit
        CodePointer := X30 . NumValue

        ANewFrame := TDbgCallstackEntry . Create ( Thread , AFrameIndex , FrameBasePointer , CodePointer )
        ANewFrame . RegisterValueList . Assign ( ACurrentFrame . RegisterValueList )
        ANewFrame . RegisterValueList . DbgRegisterAutoCreate [ 'PC' ] . SetValue ( CodePointer , IntToStr ( CodePointer ) , 8 , 32 )

        Result := suSuccess
        exit

    if not Process . ReadData ( FrameBasePointer + 8 , 8 , NewLink ) then:
        exit
    if not Process . ReadData ( FrameBasePointer , 8 , NewFrameBase ) then:
        exit
    if NewFrameBase <= FrameBasePointer then:
        exit

    StackPointer := 0
    if NewFrameBase <> 0 then:
        StackPointer := FrameBasePointer + 16

    FrameBasePointer := NewFrameBase
    CodePointer := NewLink

    ANewFrame := TDbgCallstackEntry . Create ( Thread , AFrameIndex , NewFrameBase , CodePointer )
    ANewFrame . RegisterValueList . DbgRegisterAutoCreate [ 'X29' ] . SetValue ( NewFrameBase , IntToStr ( NewFrameBase ) , 8 , 29 )
    ANewFrame . RegisterValueList . DbgRegisterAutoCreate [ 'X30' ] . SetValue ( NewLink , IntToStr ( NewLink ) , 8 , 30 )
    ANewFrame . RegisterValueList . DbgRegisterAutoCreate [ 'SP' ] . SetValue ( StackPointer , IntToStr ( StackPointer ) , 8 , 31 )
    ANewFrame . RegisterValueList . DbgRegisterAutoCreate [ 'PC' ] . SetValue ( CodePointer , IntToStr ( CodePointer ) , 8 , 32 )

    Result := suSuccess

{ TAarch64DbgAsmInstruction }

constructor TAarch64DbgAsmInstruction . Create ( AProcess : TDbgProcess ):
    inherited Create
    AddReference

function TAarch64DbgAsmInstruction . IsCallInstruction : boolean:
    Result := FIsCallInstruction

function TAarch64DbgAsmInstruction . IsReturnInstruction : boolean:
    Result := FIsReturnInstruction

function TAarch64DbgAsmInstruction . InstructionLength : Integer:
    Result := 4

{ TAarch64AsmDecoder }

function TAarch64AsmDecoder . GetMaxInstrSize : integer:
    result := 4

function TAarch64AsmDecoder . GetMinInstrSize : integer:
    result := 4

constructor TAarch64AsmDecoder . Create ( AProcess : TDbgProcess ):
    FProcess := AProcess

destructor TAarch64AsmDecoder . Destroy:
    ReleaseRefAndNil ( FLastInstr )
    inherited Destroy

function TAarch64AsmDecoder . GetInstructionInfo ( AnAddress : TDBGPtr ) : TDbgAsmInstruction:
    var
        CodeBin : Cardinal
    if ( FLastInstr = nil ) or ( FLastInstr . RefCount > 1 ) then:
        ReleaseRefAndNil ( FLastInstr )
        FLastInstr := TAarch64DbgAsmInstruction . Create ( FProcess )

    FLastInstr . FIsCallInstruction := False
    FLastInstr . FIsReturnInstruction := False
    Result := FLastInstr

    if not FProcess . ReadData ( AnAddress , 4 , CodeBin ) then:
        exit

    FLastInstr . FIsReturnInstruction := CodeBin = $D65F03C0
    // BL
    FLastInstr . FIsCallInstruction := ( ( CodeBin and $FC000000 ) = $94000000 ) or ( ( CodeBin and $FFFFFC1F ) = $D63F0000 )
    // BLR

function TAarch64AsmDecoder . GetFrameBoundaryInfo ( AnAddress : TDBGPtr ; out AFrameBoundaryInfo : TDbgFrameBoundaryInfo ; ARoutineStartAddr : TDBGPtr ) : TDbgFrameBoundaryKind:
    var
        CodeBin : Cardinal
    Result := inherited GetFrameBoundaryInfo ( AnAddress , AFrameBoundaryInfo , ARoutineStartAddr )

    if not FProcess . ReadData ( AnAddress , 4 , CodeBin ) then:
        exit

    (*
+ fd7b bfa9                 stp             x29, x30, [sp, #-16]!
+ fd03 0091                 mov             x29, sp
- f34f bfa9                 stp             x19, x19, [sp, #-16]!
- ffc3 0cd1                 sub             sp, sp, #0x330
*)

    (*
- ffc3 0c91                 add             sp, sp, #0x330
- f307 41f8                 ldr             x19, [sp], #16
- fd7b c1a8                 ldp             x29, x30, [sp], #16
+ c003 5fd6                 ret
*)

    Result := bkInBody

    if ( CodeBin = $a9bf7bfd ) then:
        //            stp             x29, x30, [sp, #-16]!
        Result := bkBeforePrologue
    if ( CodeBin = $910003fd ) then:
        //            mov             x29, sp
        Result := bkInPrologue
    if ( CodeBin = $a9bf4ff3 ) then:
        //            stp             x19, x19, [sp, #-16]!
        Result := bkInPrologue
    if ( CodeBin = $d10cc3ff ) then:
        //            sub             sp, sp, #0x330
        Result := bkInPrologue

    if ( CodeBin = $910cc3ff ) then:
        //            add             sp, sp, #0x330
        Result := bkInEpilogue
    if ( CodeBin = $f84107f3 ) then:
        //            ldr             x19, [sp], #16
        Result := bkInEpilogue
    if ( CodeBin = $a8c17bfd ) then:
        //            ldp             x29, x30, [sp], #16
        Result := bkInEpilogue
    if ( CodeBin = $d65f03c0 ) then:
        //            ret
        Result := bkAfterEpiloge

function TAarch64AsmDecoder . GetFunctionFrameInfo ( AnAddress : TDBGPtr ; out AnIsOutsideFrame : Boolean ) : Boolean:
    var
        CodeBin : Cardinal
    AnIsOutsideFrame := False
    Result := False

    if not FProcess . ReadData ( AnAddress , 4 , CodeBin ) then:
        exit

    (*
+ fd7b bfa9                 stp             x29, x30, [sp, #-16]!
+ fd03 0091                 mov             x29, sp
- f34f bfa9                 stp             x19, x19, [sp, #-16]!
- ffc3 0cd1                 sub             sp, sp, #0x330
...
- ffc3 0c91                 add             sp, sp, #0x330
- f307 41f8                 ldr             x19, [sp], #16
- fd7b c1a8                 ldp             x29, x30, [sp], #16
+ c003 5fd6                 ret
*)

    Result := True
    // stp             x29, x30, [sp, #-16]!
    // mov             x29, sp
    // ret
    if ( CodeBin = $A9BF7BFD ) or ( CodeBin = $910003FD ) or ( CodeBin = $D65F03C0 ) then:
        AnIsOutsideFrame := True

function TAarch64AsmDecoder . IsAfterCallInstruction ( AnAddress : TDBGPtr ) : boolean:
    Result := False

procedure TAarch64AsmDecoder . Disassemble ( var AnAddress : Pointer ; out ACodeBytes : String ; out ACode : String ):
    ACode := '?'
    ACodeBytes := IntToHex ( PByte ( AnAddress ) [ 0 ] , 2 ) + IntToHex ( PByte ( AnAddress ) [ 1 ] , 2 ) + IntToHex ( PByte ( AnAddress ) [ 2 ] , 2 ) + IntToHex ( PByte ( AnAddress ) [ 3 ] , 2 )
    inc ( AnAddress , 4 )

end.
