{ $Id$ }
{
 ---------------------------------------------------------------------------
 fpdbgdisasx86.pp  -  Native Freepascal debugger - x86 Disassembler
 ---------------------------------------------------------------------------

 This unit contains a x86 disassembler for the Native Freepascal debugger

 ---------------------------------------------------------------------------

 @created(Mon Apr 22th WET 2006)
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
unit FpDbgDisasX86
{$mode objfpc}
{$H+}
{$IFDEF INLINE_OFF}
{$INLINE OFF}
{$ENDIF}
interface

{.$define debug_OperandSize}
{.$define verbose_string_instructions}

uses SysUtils , math , FpDbgUtil , FpDbgInfo , DbgIntfBaseTypes , FpdMemoryTools , FpDbgClasses , {$ifdef FORCE_LAZLOGGER_DUMMY} LazLoggerDummy {$else} LazLoggerBase {$endif} , LazClasses

{                   
  The function Disassemble decodes the instruction at the given address.
  After decoding, the address increased to the next instruction.
  The following chars are used to indicate problems with instruction
  sequenses:
  ** invalid opcode
  -- reserved opcode
  () ignored opcode
  ?? unspecified
  !! internal error, a group got called for an opcode which wasn't decoded there

  The disassembler starts to decode the first byte according to

  Intel(r) 64 and IA-32 Architectures Software Developer’s Manual Volume 2:
  Table A-2. One-byte Opcode Map: (00H — F7H)
  and
  Table A-2. One-byte Opcode Map: (08H — FFH)

  The 3DNow!(tm) instructions are decoded according to
  AMD64 Architecture Programmer’s Manual Volume 3:
  Table A-13. Immediate Byte for 3DNow!(tm) Opcodes, Low Nibble 0–7h
  and
  Table A-14. Immediate Byte for 3DNow!(tm) Opcodes, Low Nibble 8–Fh

  The routines Addxx use the same abbriviations as used in those tables

}

type
    // rexB, rexX, rexR, rexW see
    // Intel(r) 64 and IA-32 Architectures Software Developer’s Manual Volume 2:
    // Table 2-4. REX Prefix Fields [BITS: 0100WRXB]

    // $4x: set for any $4X
    // $4x bit 0:  Extension of the ModR/M r/m field, SIB base field, or Opcode reg field
    // $4x bit 1:  Extension of the SIB index field
    // $4x bit 2:  Extension of the ModR/M reg field
    // $4x bit 3:  64 Bit Operand Size
    // $66:  	Operand-size override prefix  (32 and 64 bit) or SIMD prefix
    // $67:    Address-size override prefix
    // $F2: Repeat string/input/output or SIMD prefix
    // $F3: Repeat string/input/output or SIMD prefix
    // In 64bit mode set default operand size to 64 (d64 note in Table A-x)
    // In 64bit mode set operand size to 64 (f64 note in Table A-x)
    // Broadcast/RC/SAE Context (this is NOT a rexB extension)
    // Extension of VEX.index
    // rexR extension
    // rexB extension (when no SIB present)
    // Zeroing/Merging
    TFlag = ( flagRex , flagSib , flagModRM , rexB , rexX , rexR , rexW , pre66 , preAdr , preLock , preF2 , preF3 , oprDefault64 , oprForce64 , flagVex , flagEvex , evexB , evexV , evexR , evexX , evexZ )
    TFlags = set of TFlag

    // Keep 8,16,32,64 together
    TOperandSize = ( os0 , os8 , os16 , os32 , os64 , os48 , os80 , os128 , os256 , os512 , os4096 )
    TAddressSize = ( as16 , as32 , as64 )
    {upper half of general register}
    TRegisterType = ( regNone , regGeneral , regGeneralH , regMm , regXmm , regSegment , regControl , regDebug , regX87 , regFlags , regBounds , regInvalid )
    TModRMType = ( modReg , modMem )
    TModRMTypes = set of TModRMType
    TSimdOpcode = ( soInvalid , soNone , so66 , soF2 , soF3 )
    TSimdOpcodes = set of TSimdOpcode

    TInstructionFlag = ( ifOnly32 , ifOnly64 , ifOnlyVex , ifPrefixLock , ifPrefixRep , ifPrefixRepE , ifPrefixRepNe )

    TOpCode = ( OPX_InternalUnknown , OPX_Invalid , OPX_InvalidX87 , OPX_ReservedX87 , OPX_Not87 , OPX_InvalidVex , OPX_3dnow , OPX_Group1a , OPX_Group4 , OPX_Group5 , OPX_Group6 , OPX_Group7 , OPX_Group8 , OPX_Group9 , OPX_Group11 , OPX_Group12 , OPX_Group13 , OPX_Group14 , OPX_Group15 , OPX_Group16 , OPX_GroupP , OPaaa , OPaad , OPaam , OPaas , OPadc , OPadcx , OPadd , OPaddsub , OPadox , OPaesdec , OPaesdec128kl , OPaesdec256kl , OPaesdeclast , OPaesdecwide128kl , OPaesdecwide256kl , OPaesenc , OPaesenc128kl , OPaesenc256kl , OPaesenclast , OPaesencwide128kl , OPaesencwide256kl , OPaesimc , OPaeskeygenassist , OPand , OPandn , OParpl , OPbextr , OPblend , OPblendv , OPblsi , OPblsmsk , OPblsr , OPbndcl , OPbndcn , OPbndcu , OPbndldx , OPbndmk , OPbndmov , OPbndstx , OPbound , OPbsf , OPbsr , OPbswap , OPbt , OPbtc , OPbtr , OPbts , OPbzhi , OPcall , OPcbw , OPcdq , OPcdqe , OPclac , OPclc , OPcld , OPcldemote , OPclflush , OPclflushopt , OPclgi , OPcli , OPclrssbsy , OPclts , OPclwb , OPcmc , OPcmov__ , OPcmp , OPcmps , OPcmpxchg , OPcomi , OPcpuid , OPcqo , OPcrc32 , OPcvtdq2 , OPcvtpd2 , OPcvtpi2 , OPcvtps2 , OPcvtsd2 , OPcvtsi2 , OPcvtss2 , OPcvttpd2 , OPcvttps2 , OPcvttsd2 , OPcvttss2 , OPcwd , OPcwde , OPdaa , OPdas , OPdec , OPdiv , OPdp , OPemms , OPencls , OPenclu , OPencodekey128 , OPencodekey256 , OPendbr32 , OPendbr64 , OPenter , OPextract , OPf2xm1 , OPfabs , OPfadd , OPfbld , OPfbstp , OPfchs , OPfclex , OPfcmov__ , OPfcom , OPfcos , OPfdecstp , OPfdiv , OPfdivr , OPfemms , OPffree , OPfiadd , OPficom , OPfidiv , OPfidivr , OPfild , OPfimul , OPfincstp , OPfinit , OPfist , OPfisttp , OPfisub , OPfisubr , OPfld , OPfld1 , OPfldcw , OPfldenv , OPfldl2e , OPfldl2t , OPfldlg2 , OPfldln2 , OPfldpi , OPfldz , OPfmul , OPfnclex , OPfninit , OPfnop , OPfnsave , OPfnstcw , OPfnstenv , OPfnstsw , OPfpatan , OPfprem , OPfprem1 , OPfptan , OPfrndint , OPfrstor , OPfsave , OPfscale , OPfsin , OPfsincos , OPfsqrt , OPfst , OPfstcw , OPfstenv , OPfstsw , OPfsub , OPfsubr , OPftst , OPfucom , OPfwait , OPfxam , OPfxch , OPfxrstor , OPfxsave , OPfxtract , OPfyl2x , OPfyl2xp1 , OPgf2p8affineinvqb , OPgf2p8affineqb , OPgf2p8mulb , OPgetbv , OPgetsec , OPhadd , OPhlt , OPhreset , OPhsub , OPidiv , OPimul , OPin , OPinc , OPincss , OPins , OPinsert , OPint , OPint1 , OPint3 , OPinto , OPinvd , OPinvept , OPinvlpg , OPinvlpga , OPinvpcid , OPinvvpid , OPiret , OPj__ , OPjcxz , OPjecxz , OPjmp , OPjmpe , OPjrcxz , OPkadd , OPkand , OPkandn , OPkmov , OPknot , OPkor , OPkortest , OPkshiftl , OPkshiftr , OPktest , OPkunpckbw , OPkunpckdq , OPkunpckwd , OPkxnor , OPkxor , OPlahf , OPlar , OPlddqu , OPldmxcsr , OPlds , OPlea , OPleave , OPles , OPlfence , OPlfs , OPlgdt , OPlgs , OPlidt , OPlldt , OPlmsw , OPloadiwkey , OPlock , OPlods , OPloop , OPlsl , OPlss , OPltr , OPlzcnt , OPmaskmov , OPmax , OPmcommit , OPmfence , OPmin , OPmonitor , OPmov , OPmova , OPmovbe , OPmovddup , OPmovdir64b , OPmovdiri , OPmovdq2q , OPmovh , OPmovhlps , OPmovl , OPmovlh , OPmovmsk , OPmovnt , OPmovq2dq , OPmovs , OPmovshdup , OPmovsldup , OPmovsx , OPmovu , OPmovzx , OPmpsadbw , OPmul , OPmwait , OPneg , OPnop , OPnot , OPor , OPout , OPouts , OPextrq , OPpabs , OPpackssdw , OPpacksswb , OPpackusdw , OPpackuswb , OPpadd , OPpadds , OPpaddus , OPpalignr , OPpand , OPpandn , OPpause , OPpavg , OPpavgusb , OPpblendvb , OPpblend , OPpclmulqdq , OPpcmpeq , OPpcmpestri , OPpcmpestrm , OPpcmpgt , OPpcmpistri , OPpcmpistrm , OPpconfig , OPpdep , OPpext , OPpextr , OPpf2id , OPpf2iw , OPpfacc , OPpfadd , OPpfcmpeq , OPpfcmpge , OPpfcmpgt , OPpfmax , OPpfmin , OPpfmul , OPpfnacc , OPpfpnacc , OPpfrcp , OPpfrcpit1 , OPpfrcpit2 , OPpfrsqit1 , OPpfrsqrt , OPpfsub , OPpfsubr , OPphadd , OPphaddsw , OPphminposuw , OPphsub , OPphsubsw , OPpi2fd , OPpi2fw , OPpinsr , OPpmaddubsw , OPpmaddwd , OPpmaxs , OPpmaxu , OPpmins , OPpminu , OPpmovmskb , OPpmovsx , OPpmovzx , OPpmuldq , OPpmulhrsw , OPpmulhrw , OPpmulhuw , OPpmulhw , OPpmull , OPpmuludq , OPpop , OPpopa , OPpopad , OPpopcnt , OPpopf , OPpor , OPprefetch , OPpsadbw , OPpshuf , OPpsign , OPpsll , OPpsmash , OPpsra , OPpsrl , OPpsub , OPpsubs , OPpsubus , OPpswapd , OPptest , OPptwrite , OPpunpckhbw , OPpunpckhdq , OPpunpckhqdq , OPpunpckhwd , OPpunpcklbw , OPpunpckldq , OPpunpcklqdq , OPpunpcklwd , OPpush , OPpusha , OPpushf , OPpvalidate , OPpxor , OPrcl , OPrcp , OPrcr , OPrdfsbase , OPrdgsbase , OPrdmsr , OPrdpid , OPrdpkru , OPrdpmc , OPrdpru , OPrdrand , OPrdseed , OPrdss , OPrdtsc , OPrep , OPret , OPretf , OPrmpadjust , OPrmpupdate , OProl , OPror , OProrx , OPround , OPrsm , OPrsqrt , OPrstorssp , OPsahf , OPsal , OPsalc , OPsar , OPsaveprevssp , OPsbb , OPscas , OPserialize , OPset__ , OPsetbv , OPsetssbsy , OPsfence , OPsgdt , OPsha1msg1 , OPsha1msg2 , OPsha1nexte , OPsha1rnds4 , OPsha256msg1 , OPsha256msg2 , OPsha256rnds2 , OPshl , OPshr , OPshuf , OPsidt , OPskinit , OPsldt , OPsmsw , OPsqrt , OPstac , OPstc , OPstd , OPstgi , OPsti , OPstmxcsr , OPstos , OPstr , OPsub , OPswapgs , OPsyscall , OPsysenter , OPsysexit , OPsysret , OPtest , OPtpause , OPtzcnt , OPucomi , OPud0 , OPud1 , OPud2 , OPumonitor , OPumwait , OPunpckh , OPunpckl , OPvalign , OPvblendm , OPvbroadcast , OPvcompress , OPvcvtne2ps2bf16 , OPvcvtneps2bf16 , OPvcvtph2ps , OPvcvtqq2 , OPvcvtsd2usi , OPvcvtss2usi , OPvcvttpd2 , OPvcvttps2 , OPvcvttsd2usi , OPvcvttss2usi , OPvcvtudq2 , OPvcvtuqq2 , OPvcvtusi2 , OPvdbpsadbw , OPvdpbf16ps , OPverr , OPverw , OPvexpand , OPvfixupimm , OPvfmadd132 , OPvfmadd213 , OPvfmadd231 , OPvfmaddsub132 , OPvfmaddsub213 , OPvfmaddsub231 , OPvfmsub132 , OPvfmsub213 , OPvfmsub231 , OPvfmsubadd132 , OPvfmsubadd213 , OPvfmsubadd231 , OPvfnmadd132 , OPvfnmadd213 , OPvfnmadd231 , OPvfnmsub132 , OPvfnmsub213 , OPvfnmsub231 , OPvfpclass , OPvgatherd , OPvgatherq , OPvgetexp , OPvgetmant , OPvmaskmov , OPvmcall , OPvmclear , OPvmfunc , OPvmgexit , OPvmlaunch , OPvmload , OPvmmcall , OPvmptrld , OPvmptrst , OPvmread , OPvmresume , OPvmrun , OPvmsave , OPvmwrite , OPvmxoff , OPvmxon , OPvp2intersect , OPvpblendm , OPvpbroadcast , OPvpbroadcastm , OPvpcmp , OPvpcmpu , OPvpcompress , OPvpconflict , OPvpdpbusd , OPvpdpbusds , OPvpdpwssd , OPvpdpwssds , OPvperm , OPvperm2 , OPvpermi2 , OPvpermil , OPvpermt2 , OPvpexpand , OPvpgather , OPvplzcnt , OPvpmadd52huq , OPvpmadd52luq , OPvpmaskmov , OPvpmovb2m , OPvpmovd , OPvpmovd2m , OPvpmovm2 , OPvpmovq , OPvpmovq2m , OPvpmovs , OPvpmovus , OPvpmovw2m , OPvpmovwb , OPvpmultishiftqb , OPvpopcnt , OPvprol , OPvprolv , OPvpror , OPvprorv , OPvpscatter , OPvpshld , OPvpshldv , OPvpshrd , OPvpshrdv , OPvpshufbitqmb , OPvpsllv , OPvpsrav , OPvpsrlv , OPvpternlog , OPvptestm , OPvptestnm , OPvrange , OPvrcp14 , OPvreduce , OPvrndscale , OPvrsqrt14 , OPvscalef , OPvscatterd , OPvscatterq , OPvshuf , OPvtest , OPvzeroall , OPvzeroupper , OPwbinvd , OPwbnoinvd , OPwrfsbase , OPwrgsbase , OPwrmsr , OPwrpkru , OPwrss , OPwruss , OPxabort , OPxacquire , OPxadd , OPxbegin , OPxchg , OPxend , OPxgetbv , OPxlat , OPxor , OPxrelease , OPxrstor , OPxrstors , OPxsave , OPxsavec , OPxsaveopt , OPxsaves , OPxsetbv , OPxtest )

    // Condition
    // Prefetch
    // Generic size
    // Conversion
    TOpCodeSuffix = ( OPSnone , OPSc_o , OPSc_no , OPSc_b , OPSc_nb , OPSc_z , OPSc_nz , OPSc_be , OPSc_nbe , OPSc_s , OPSc_ns , OPSc_p , OPSc_np , OPSc_l , OPSc_nl , OPSc_le , OPSc_nle , OPSc_e , OPSc_ne , OPSc_u , OPSc_nu , OPSp_t0 , OPSp_t1 , OPSp_t2 , OPSp_nta , OPSp_w , OPSx_8b , OPSx_16b , OPSx_b , OPSx_d , OPSx_dd , OPSx_dq , OPSx_dqa , OPSx_dqa32 , OPSx_dqa64 , OPSx_dqu , OPSx_dqu8 , OPSx_dqu16 , OPSx_dqu32 , OPSx_dqu64 , OPSx_f32x4 , OPSx_f32x8 , OPSx_f64x2 , OPSx_f64x4 , OPSx_f128 , OPSx_hw , OPSx_i , OPSx_i32x4 , OPSx_i32x8 , OPSx_i64x2 , OPSx_i64x4 , OPSx_i128 , OPSx_ip , OPSx_lw , OPSx_p , OPSx_pd , OPSx_ph , OPSx_pi , OPSx_pp , OPSx_pq , OPSx_ps , OPSx_q , OPSx_qd , OPSx_qq , OPSx_sd , OPSx_si , OPSx_ss , OPSx_udq , OPSx_uqq , OPSx_w , OPSx_x , OPSv_bw , OPSv_bd , OPSv_bq , OPSv_wd , OPSv_wq , OPSv_dq )

    TOpcodePrefix = ( OPPnone , OPPv )

    TFullOpcode = record:
        Prefix : TOpcodePrefix
        Opcode : TOpcode
        Suffix : TOpcodeSuffix

    TOperandFlag = ( ofMemory )
    TOperandFlags = set of TOperandFlag

    TInstructionOperand = record:
        CodeIndex : integer
        Value : String
        Size : TOperandSize
        ByteCount : Word
        ByteCount2 : Byte
        FormatFlags : THexValueFormatFlags
        Flags : TOperandFlags

    TInstruction = record:
        OpCode : TFullOpcode
        Flags : set of TInstructionFlag
        Segment : String
        MaskIndex : Byte

        Operand : array [ 1 .. 4 ] of TInstructionOperand
        OperCnt : Integer

        ParseFlags : TFlags
    PInstruction = ^ TInstruction

    { TX86Disassembler }

    TX86Disassembler = object:
        private
        ProcessMode : TFPDMode
        Code : PByte
        CodeIdx : Byte
        OperIdx : Integer
        ModRMIdx : Byte
        Flags : TFlags
        SimdOpcode : TSimdOpcode
        ModRM : record Mode : Byte ; Index : Byte ; RM : Byte ; end
        Vex : record Index : Byte ; VectorLength : TOperandSize ; MaskIndex : Byte ; end

        //--- result ---
        Instruction : PInstruction

        //--- add operands ---
        // the the Zz as used in AddZz routines are encoded according to:
        //
        // Intel(r) 64 and IA-32 Architectures Software Developer’s Manual Volume 2:
        //  A.2 KEY TO ABBREVIATIONS
        //
        // and
        //
        // AMD64 Architecture Programmer’s Manual Volume 3:
        //  Appendix A Opcode and Operand Encodings
        //
        //---
        procedure AddAp
        procedure AddBy
        procedure AddCd
        procedure AddDd
        procedure AddEb
        procedure AddEd
        procedure AddEp
        procedure AddEv
        procedure AddEw
        procedure AddEy
        procedure AddFv
        procedure AddGb
        procedure AddGd
        procedure AddGv
        procedure AddGw
        procedure AddGy
        procedure AddGz
        procedure AddHpd
        procedure AddHps
        procedure AddHsd
        procedure AddHss
        procedure AddHx
        procedure AddHq
        procedure AddHqq
        procedure AddIb
        procedure AddIv
        procedure AddIw
        procedure AddIz
        procedure AddJb
        procedure AddJz
        procedure AddLx
        procedure AddM
        procedure AddMa
        procedure AddMb
        procedure AddMd
        procedure AddMdq
        procedure AddMp
        procedure AddMps
        procedure AddMpd
        procedure AddMq
        procedure AddMs
        procedure AddMw
        procedure AddMw_Rv
        procedure AddMx
        procedure AddMy
        procedure AddNq
        procedure AddOb
        procedure AddOv
        procedure AddPd
        procedure AddPpi
        procedure AddPq
        procedure AddPy
        procedure AddQd
        procedure AddQpi
        procedure AddQq
        procedure AddRd
        procedure AddRd_Mb
        procedure AddRd_Mw
        procedure AddRd_q
        procedure AddRy
        procedure AddRy_Mb
        procedure AddRy_Mw
        procedure AddRv
        procedure AddSw
        procedure AddUdq
        procedure AddUdq_Md
        procedure AddUpd
        procedure AddUps
        procedure AddUq
        procedure AddUx
        procedure AddUx_Md
        procedure AddUx_Mq
        procedure AddUx_Mw
        procedure AddVdq
        procedure AddVpd
        procedure AddVps
        procedure AddVq
        procedure AddVqq
        procedure AddVsd
        procedure AddVss
        procedure AddVx
        procedure AddVy
        procedure AddWd
        procedure AddWdq
        procedure AddWpd
        procedure AddWps
        procedure AddWq
        procedure AddWqq
        procedure AddWsd
        procedure AddWss
        procedure AddWx
        procedure AddWx_Mq
        {$ifdef verbose_string_instructions}
        procedure AddXb
        procedure AddXv
        procedure AddXz
        procedure AddYb
        procedure AddYv
        procedure AddYz
        {$endif}
        //---

        procedure AddReg ( AType : TRegisterType ; ASize : TOperandSize ; AIndex : Byte )
        procedure AddOpcReg ( AType : TRegisterType ; ASize : TOperandSize ; AIndex : Byte )
        procedure AddModReg ( AType : TRegisterType ; ASize : TOperandSize )
        procedure AddModRM ( AReqTypes : TModRMTypes ; ASize : TOperandSize ; AType : TRegisterType )
        procedure AddVexReg ( AType : TRegisterType ; ASize : TOperandSize )
        procedure AddOperand ( const AValue : String ; ASize : TOperandSize ; AByteCount : Word = 0 ; AFormatFlags : THexValueFormatFlags = [ ] ; AFlags : TOperandFlags = [ ] ; AByteCount2 : Byte = 0 )
        procedure AddOperand ( const AValue : String ; AByteCount : Word = 0 ; AFormatFlags : THexValueFormatFlags = [ ] ; AFlags : TOperandFlags = [ ] )
        procedure AddStdOperands ( AIndex : Byte )

        procedure Check32
        procedure Check64
        procedure CheckVex
        procedure CheckLock
        procedure CheckRepeat
        procedure CheckRepeatX

        procedure ClearSIMDPrefix
        procedure DecodeSIMD ( AValidClear : TSimdOpcodes = [ soNone , so66 , soF2 , soF3 ] ; ASizeOK : Boolean = False )
        procedure DecodeModRM

        procedure Do2ByteOpcode
        procedure Do3ByteOpcode38
        procedure Do3ByteOpcode3A
        procedure Do3DNow
        procedure DoDisassemble
        procedure DoGroup1
        procedure DoGroup2
        procedure DoGroup3
        procedure DoGroup4
        procedure DoGroup5
        procedure DoGroup6
        procedure DoGroup7
        procedure DoGroup8
        procedure DoGroup9
        procedure DoGroup10
        procedure DoGroup11
        procedure DoGroup12
        procedure DoGroup13
        procedure DoGroup14
        procedure DoGroup15
        procedure DoGroup16
        procedure DoGroup17
        procedure DoGroupP
        procedure DoX87
        procedure DoVex ( ASize : Byte )

        function AddressSize : TAddressSize
        function HasOpcode : Boolean
        procedure SetOpcode ( AOpcode : TOpcode ; ASuffix : TOpCodeSuffix = OPSnone ; APrefixV : Boolean = False )
        procedure Default64
        procedure Force64
        function Ignore64 ( s : String ) : String
        function OperandSize : TOperandSize
        function StdCond ( AIndex : Byte ) : TOpCodeSuffix
        function RegName ( AType : TRegisterType ; ASize : TOperandSize ; AIndex : Byte ) : String
        function VectorSize : TOperandSize

        function OPS_Wxx ( AWIG , AW0 , AW1 : TOpCodeSuffix ) : TOpCodeSuffix
        function OPS_d_q : TOpCodeSuffix
        function OPS_ps_d : TOpCodeSuffix
        function OPS_ss_d : TOpCodeSuffix
        public
        procedure Disassemble ( AMode : TFPDMode ; var AAddress : Pointer ; out AnInstruction : TInstruction )

    TX86AsmDecoder = class

    { TX86AsmInstruction }

    TX86AsmInstruction = class ( TDbgAsmInstruction ):
        const INSTR_CODEBIN_LEN = 16
        private
        FProcess : TDbgProcess
        FAddress : TDBGPtr
        FCodeBin : array [ 0 .. INSTR_CODEBIN_LEN - 1 ] of byte
        FInstruction : TInstruction
        FInstrLen : Integer
        FFlags : set of ( diCodeRead , diCodeReadError , diDisAss )
        function GetCodeMem : Pointer
        protected
        procedure ReadCode; inline;
        procedure Disassemble; inline;
        public
        constructor Create ( AProcess : TDbgProcess )
        procedure SetAddress ( AnAddress : TDBGPtr )
        function IsCallInstruction : boolean; override;
        function IsReturnInstruction : boolean; override;
        //function ModifiesBasePointer: boolean; override;
        function IsLeaveStackFrame : boolean; override;
        function ModifiesStackPointer : boolean; override;
        function IsJumpInstruction ( IncludeConditional : Boolean = True ; IncludeUncoditional : Boolean = True ) : boolean; override;
        function InstructionLength : Integer; override;
        function X86OpCode : TOpCode
        property X86Instruction : TInstruction read FInstruction
        // only valid after call to X86OpCode
        property CodeMem : Pointer read GetCodeMem

    { TX86AsmDecoder }

    TX86AsmDecoder = class ( TDbgAsmDecoder ):
        private
        const MAX_CODEBIN_LEN = 50
        //FMaxInstructionSize = 16;
        //FMinInstructionSize = 1;
        private
        FProcess : TDbgProcess
        FLastErrWasMem : Boolean
        FCodeBin : array [ 0 .. MAX_CODEBIN_LEN - 1 ] of byte
        FLastInstr : TX86AsmInstruction
        protected
        function GetLastErrorWasMemReadErr : Boolean; override;
        function GetMaxInstrSize : integer; override;
        function GetMinInstrSize : integer; override;
        function GetCanReverseDisassemble : boolean; override;
        function ReadCodeAt ( AnAddress : TDBGPtr ; var ALen : Cardinal ) : Boolean; inline;
        public
        constructor Create ( AProcess : TDbgProcess ); override;
        destructor Destroy; override;
        procedure Disassemble ( var AAddress : Pointer ; out ACodeBytes : String ; out ACode : String ; out AnInfo : TDbgInstInfo ); override;
        procedure Disassemble ( var AAddress : Pointer ; out ACodeBytes : String ; out ACode : String ); override;
        function GetInstructionInfo ( AnAddress : TDBGPtr ) : TDbgAsmInstruction; override;
        function GetFrameBoundaryInfo ( AnAddress : TDBGPtr ; out AFrameBoundaryInfo : TDbgFrameBoundaryInfo ; ARoutineStartAddr : TDBGPtr = 0 ) : TDbgFrameBoundaryKind; override;
        function GetFunctionFrameInfo ( AnAddress : TDBGPtr ; out AnIsOutsideFrame : Boolean ) : Boolean; override;
        // Only Modify the values if result is true
        function IsAfterCallInstruction ( AnAddress : TDBGPtr ) : boolean; override;
        function UnwindFrame ( var AnAddress , AStackPtr , AFramePtr : TDBGPtr ; AQuick : boolean ; ARegisterValueList : TDbgRegisterValueList ) : boolean; override;

    { TDbgStackUnwinderIntelDisAssembler }

    TDbgStackUnwinderIntelDisAssembler = class ( TDbgStackUnwinderX86Base ):
        private
        //FCodeReadErrCnt: integer;
        public
        //procedure InitForThread(AThread: TDbgThread); override;
        function Unwind ( AFrameIndex : integer ; var CodePointer , StackPointer , FrameBasePointer : TDBGPtr ; ACurrentFrame : TDbgCallstackEntry ; out ANewFrame : TDbgCallstackEntry ) : TTDbgStackUnwindResult; override;

implementation

var
    DBG_WARNINGS : PLazLoggerLogGroup

const
    ADDRESS_BYTES : array [ TAddressSize ] of Byte = ( 2 , 4 , 8 )
    OPERAND_BYTES : array [ TOperandSize ] of Word = ( 0 , 1 , 2 , 4 , 8 , 6 , 10 , 16 , 32 , 64 , 512 )
    OPERAND_BITS : array [ TOperandSize ] of Word = ( 0 , 8 , 16 , 32 , 64 , 48 , 80 , 128 , 256 , 512 , 4096 )
    ADDRESS_SIZE : array [ TAddressSize ] of TOperandSize = ( os16 , os32 , os64 )
    REXOFFSET : array [ Boolean ] of Byte = ( 0 , 8 )
    VEXOFFSET : array [ Boolean ] of Byte = ( 0 , 16 )
    MODE_SIZE : array [ TFPDMode ] of TOperandSize = ( os32 , os64 )

    REG_A = 0
    REG_C = 1
    REG_D = 2
    REG_B = 3
    REG_SP = 4
    REG_BP = 5
    REG_SI = 6
    REG_DI = 7

    REG_ES = 0
    REG_CS = 1
    REG_SS = 2
    REG_DS = 3
    REG_FS = 4
    REG_GS = 5

    // OPX_InternalUnknown
    OPCODE_NAME : array [ TOpCode ] of String = ( '???' , '???' , '**x87**' , '-x87-' , '!x87!' , '**vex**' , '-3dnow-' , '**group1a**' , '**group4**' , '**group5**' , '**group6**' , '**group7**' , '**group8**' , '**group9**' , '**group11**' , '**group12**' , '**group13**' , '**group14**' , '**group15**' , '**group16**' , '**groupp**' , 'aaa' , 'aad' , 'aam' , 'aas' , 'adc' , 'adcx' , 'add' , 'addsub' , 'adox' , 'aesdec' , 'aesdec128kl' , 'aesdec256kl' , 'aesdeclast' , 'aesdecwide128kl' , 'aesdecwide256kl' , 'aesenc' , 'aesenc128kl' , 'aesenc256kl' , 'aesenclast' , 'aesencwide128kl' , 'aesencwide256kl' , 'aesimc' , 'aeskeygenassist' , 'and' , 'andn' , 'arpl' , 'bextr' , 'blend' , 'blendv' , 'blsi' , 'blsmsk' , 'blsr' , 'bndcl' , 'bndcn' , 'bndcu' , 'bndldx' , 'bndmk' , 'bndmov' , 'bndstx' , 'bound' , 'bsf' , 'bsr' , 'bswap' , 'bt' , 'btc' , 'btr' , 'bts' , 'bzhi' , 'call' , 'cbw' , 'cdq' , 'cdqe' , 'clac' , 'clc' , 'cld' , 'cldemote' , 'clflush' , 'clflushopt' , 'clgi' , 'cli' , 'clrssbsy' , 'clts' , 'clwb' , 'cmc' , 'cmov' , 'cmp' , 'cmps' , 'cmpxchg' , 'comi' , 'cpuid' , 'cqo' , 'crc32' , 'cvtdq2' , 'cvtpd2' , 'cvtpi2' , 'cvtps2' , 'cvtsd2' , 'cvtsi2' , 'cvtss2' , 'cvttpd2' , 'cvttps2' , 'cvttsd2' , 'cvttss2' , 'cwd' , 'cwde' , 'daa' , 'das' , 'dec' , 'div' , 'dp' , 'emms' , 'encls' , 'enclu' , 'encodekey128' , 'encodekey256' , 'endbr32' , 'endbr64' , 'enter' , 'extract' , 'f2xm1' , 'fabs' , 'fadd' , 'fbld' , 'fbstp' , 'fchs' , 'fclex' , 'fcmov' , 'fcom' , 'fcos' , 'fdecstp' , 'fdiv' , 'fdivr' , 'femms' , 'ffree' , 'fiadd' , 'ficom' , 'fidiv' , 'fidivr' , 'fild' , 'fimul' , 'fincstp' , 'finit' , 'fist' , 'fisttp' , 'fisub' , 'fisubr' , 'fld' , 'fld1' , 'fldcw' , 'fldenv' , 'fldl2e' , 'fldl2t' , 'fldlg2' , 'fldln2' , 'fldpi' , 'fldz' , 'fmul' , 'fnclex' , 'fninit' , 'fnop' , 'fnsave' , 'fnstcw' , 'fnstenv' , 'fnstsw' , 'fpatan' , 'fprem' , 'fprem1' , 'fptan' , 'frndint' , 'frstor' , 'fsave' , 'fscale' , 'fsin' , 'fsincos' , 'fsqrt' , 'fst' , 'fstcw' , 'fstenv' , 'fstsw' , 'fsub' , 'fsubr' , 'ftst' , 'fucom' , 'fwait' , 'fxam' , 'fxch' , 'fxrstor' , 'fxsave' , 'fxtract' , 'fyl2x' , 'fyl2xp1' , 'gf2p8affineinvqb' , 'gf2p8affineqb' , 'gf2p8mulb' , 'getbv' , 'getsec' , 'hadd' , 'hlt' , 'hreset' , 'hsub' , 'idiv' , 'imul' , 'in' , 'inc' , 'incss' , 'ins' , 'insert' , 'int' , 'int1' , 'int3' , 'into' , 'invd' , 'invept' , 'invlpg' , 'invlpga' , 'invpcid' , 'invvpid' , 'iret' , 'j' , 'jcxz' , 'jecxz' , 'jmp' , 'jmpe' , 'jrcxz' , 'kadd' , 'kand' , 'kandn' , 'kmov' , 'knot' , 'kor' , 'kortest' , 'kshiftl' , 'kshiftr' , 'ktest' , 'kunpckbw' , 'kunpckdq' , 'kunpckwd' , 'kxnor' , 'kxor' , 'lahf' , 'lar' , 'lddqu' , 'ldmxcsr' , 'lds' , 'lea' , 'leave' , 'les' , 'lfence' , 'lfs' , 'lgdt' , 'lgs' , 'lidt' , 'lldt' , 'lmsw' , 'loadiwkey' , 'lock' , 'lods' , 'loop' , 'lsl' , 'lss' , 'ltr' , 'lzcnt' , 'maskmov' , 'max' , 'mcommit' , 'mfence' , 'min' , 'monitor' , 'mov' , 'mova' , 'movbe' , 'movddup' , 'movdir64b' , 'movdiri' , 'movdq2q' , 'movh' , 'movhlps' , 'movl' , 'movlh' , 'movmsk' , 'movnt' , 'movq2dq' , 'movs' , 'movshdup' , 'movsldup' , 'movsx' , 'movu' , 'movzx' , 'mpsadbw' , 'mul' , 'mwait' , 'neg' , 'nop' , 'not' , 'or' , 'out' , 'outs' , 'extrq' , 'pabs' , 'packssdw' , 'packsswb' , 'packusdw' , 'packuswb' , 'padd' , 'padds' , 'paddus' , 'palignr' , 'pand' , 'pandn' , 'pause' , 'pavg' , 'pavgusb' , 'pblendvb' , 'pblend' , 'pclmulqdq' , 'pcmpeq' , 'pcmpestri' , 'pcmpestrm' , 'pcmpgt' , 'pcmpistri' , 'pcmpistrm' , 'pconfig' , 'pdep' , 'pext' , 'pextr' , 'pf2id' , 'pf2iw' , 'pfacc' , 'pfadd' , 'pfcmpeq' , 'pfcmpge' , 'pfcmpgt' , 'pfmax' , 'pfmin' , 'pfmul' , 'pfnacc' , 'pfpnacc' , 'pfrcp' , 'pfrcpit1' , 'pfrcpit2' , 'pfrsqit1' , 'pfrsqrt' , 'pfsub' , 'pfsubr' , 'phadd' , 'phaddsw' , 'phminposuw' , 'phsub' , 'phsubsw' , 'pi2fd' , 'pi2fw' , 'pinsr' , 'pmaddubsw' , 'pmaddwd' , 'pmaxs' , 'pmaxu' , 'pmins' , 'pminu' , 'pmovmskb' , 'pmovsx' , 'pmovzx' , 'pmuldq' , 'pmulhrsw' , 'pmulhrw' , 'pmulhuw' , 'pmulhw' , 'pmull' , 'pmuludq' , 'pop' , 'popa' , 'popad' , 'popcnt' , 'popf' , 'por' , 'prefetch' , 'psadbw' , 'pshuf' , 'psign' , 'psll' , 'psmash' , 'psra' , 'psrl' , 'psub' , 'psubs' , 'psubus' , 'pswapd' , 'ptest' , 'ptwrite' , 'punpckhbw' , 'punpckhdq' , 'punpckhqdq' , 'punpckhwd' , 'punpcklbw' , 'punpckldq' , 'punpcklqdq' , 'punpcklwd' , 'push' , 'pusha' , 'pushf' , 'pvalidate' , 'pxor' , 'rcl' , 'rcp' , 'rcr' , 'rdfsbase' , 'rdgsbase' , 'rdmsr' , 'rdpid' , 'rdpkru' , 'rdpmc' , 'rdpru' , 'rdrand' , 'rdseed' , 'rdss' , 'rdtsc' , 'rep' , 'ret' , 'retf' , 'rmpadjust' , 'rmpupdate' , 'rol' , 'ror' , 'rorx' , 'round' , 'rsm' , 'rsqrt' , 'rstorssp' , 'sahf' , 'sal' , 'salc' , 'sar' , 'saveprevssp' , 'sbb' , 'scas' , 'serialize' , 'set' , 'setbv' , 'setssbsy' , 'sfence' , 'sgdt' , 'sha1msg1' , 'sha1msg2' , 'sha1nexte' , 'sha1rnds4' , 'sha256msg1' , 'sha256msg2' , 'sha256rnds2' , 'shl' , 'shr' , 'shuf' , 'sidt' , 'skinit' , 'sldt' , 'smsw' , 'sqrt' , 'stac' , 'stc' , 'std' , 'stgi' , 'sti' , 'stmxcsr' , 'stos' , 'str' , 'sub' , 'swapgs' , 'syscall' , 'sysenter' , 'sysexit' , 'sysret' , 'test' , 'tpause' , 'tzcnt' , 'ucomi' , 'ud0' , 'ud1' , 'ud2' , 'umonitor' , 'umwait' , 'unpckh' , 'unpckl' , 'valign' , 'vblendm' , 'vbroadcast' , 'vcompress' , 'vcvtne2ps2bf16' , 'vcvtneps2bf16' , 'vcvtph2ps' , 'vcvtqq2' , 'vcvtsd2usi' , 'vcvtss2usi' , 'vcvttpd2' , 'vcvttps2' , 'vcvttsd2usi' , 'vcvttss2usi' , 'vcvtudq2' , 'vcvtuqq2' , 'vcvtusi2' , 'vdbpsadbw' , 'vdpbf16ps' , 'verr' , 'verw' , 'vexpand' , 'vfixupimm' , 'vfmadd132' , 'vfmadd213' , 'vfmadd231' , 'vfmaddsub132' , 'vfmaddsub213' , 'vfmaddsub231' , 'vfmsub132' , 'vfmsub213' , 'vfmsub231' , 'vfmsubadd132' , 'vfmsubadd213' , 'vfmsubadd231' , 'vfnmadd132' , 'vfnmadd213' , 'vfnmadd231' , 'vfnmsub132' , 'vfnmsub213' , 'vfnmsub231' , 'vfpclass' , 'vgatherd' , 'vgatherq' , 'vgetexp' , 'vgetmant' , 'vmaskmov' , 'vmcall' , 'vmclear' , 'vmfunc' , 'vmgexit' , 'vmlaunch' , 'vmload' , 'vmmcall' , 'vmptrld' , 'vmptrst' , 'vmread' , 'vmresume' , 'vmrun' , 'vmsave' , 'vmwrite' , 'vmxoff' , 'vmxon' , 'vp2intersect' , 'vpblendm' , 'vpbroadcast' , 'vpbroadcastm' , 'vpcmp' , 'vpcmpu' , 'vpcompress' , 'vpconflict' , 'vpdpbusd' , 'vpdpbusds' , 'vpdpwssd' , 'vpdpwssds' , 'vperm' , 'vperm2' , 'vpermi2' , 'vpermil' , 'vpermt2' , 'vpexpand' , 'vpgather' , 'vplzcnt' , 'vpmadd52huq' , 'vpmadd52luq' , 'vpmaskmov' , 'vpmovb2m' , 'vpmovd' , 'vpmovd2m' , 'vpmovm2' , 'vpmovq' , 'vpmovq2m' , 'vpmovs' , 'vpmovus' , 'vpmovw2m' , 'vpmovwb' , 'vpmultishiftqb' , 'vpopcnt' , 'vprol' , 'vprolv' , 'vpror' , 'vprorv' , 'vpscatter' , 'vpshld' , 'vpshldv' , 'vpshrd' , 'vpshrdv' , 'vpshufbitqmb' , 'vpsllv' , 'vpsrav' , 'vpsrlv' , 'vpternlog' , 'vptestm' , 'vptestnm' , 'vrange' , 'vrcp14' , 'vreduce' , 'vrndscale' , 'vrsqrt14' , 'vscalef' , 'vscatterd' , 'vscatterq' , 'vshuf' , 'vtest' , 'vzeroall' , 'vzeroupper' , 'wbinvd' , 'wbnoinvd' , 'wrfsbase' , 'wrgsbase' , 'wrmsr' , 'wrpkru' , 'wrss' , 'wruss' , 'xabort' , 'xacquire' , 'xadd' , 'xbegin' , 'xchg' , 'xend' , 'xgetbv' , 'xlat' , 'xor' , 'xrelease' , 'xrstor' , 'xrstors' , 'xsave' , 'xsavec' , 'xsaveopt' , 'xsaves' , 'xsetbv' , 'xtest' )
    //
    //
    OPCODE_SUFFIX : array [ TOpCodeSuffix ] of String = ( '' , 'o' , 'no' , 'b' , 'nb' , 'z' , 'nz' , 'be' , 'nbe' , 's' , 'ns' , 'p' , 'np' , 'l' , 'nl' , 'le' , 'nle' , 'e' , 'ne' , 'u' , 'nu' , 't0' , 't1' , 't2' , 'nta' , 'w' , '8b' , '16b' , 'b' , 'd' , 'dd' , 'dq' , 'dqa' , 'dqa32' , 'dqa64' , 'dqu' , 'dqu8' , 'dqu16' , 'dqu32' , 'dqu64' , 'f32x4' , 'f32x8' , 'f64x2' , 'f64x4' , 'f128' , 'hw' , 'i' , 'i32x4' , 'i32x8' , 'i64x2' , 'i64x4' , 'i128' , 'ip' , 'lw' , 'p' , 'pd' , 'ph' , 'pi' , 'pp' , 'pq' , 'ps' , 'q' , 'qd' , 'qq' , 'sd' , 'si' , 'ss' , 'udq' , 'uqq' , 'w' , 'x' , 'bw' , 'bd' , 'bq' , 'wd' , 'wq' , 'dq' )
    OPCODE_PREFIX : array [ TOpCodePrefix ] of String = ( '' , 'v' )

operator = ( Left , Right : TFullOpcode ) : Boolean:
    Result := ( Left . Opcode = Right . Opcode ) and ( Left . Suffix = Right . Suffix )

{ TX86Disassembler }

procedure TX86Disassembler . Check32:
    // only valid in 32-bit ProcessMode
    if ( ProcessMode = dm64 ) then:
        Include ( Instruction ^ . Flags , ifOnly32 )

procedure TX86Disassembler . Check64:
    // only valid in 64-bit ProcessMode
    if ( ProcessMode = dm32 ) then:
        Include ( Instruction ^ . Flags , ifOnly64 )

procedure TX86Disassembler . CheckVex:
    if not ( flagVex in Flags ) then:
        Include ( Instruction ^ . Flags , ifOnlyVex )

function TX86Disassembler . Ignore64 ( s : String ) : String:
    // ignored in 64-bit ProcessMode
    if ( ProcessMode = dm64 ) then:
        Result := '(' + s + ')'
    else:
        Result := s

procedure TX86Disassembler . Default64:
    if ProcessMode = dm64 then:
        Include ( Flags , oprDefault64 )

procedure TX86Disassembler . Force64:
    if ProcessMode = dm64 then:
        Include ( Flags , oprForce64 )

procedure TX86Disassembler . CheckLock:
    function CheckMem : boolean:
        var
            n : Byte
        Result := True
        for n := 1 to OperIdx do:
            if ofMemory in Instruction ^ . Operand [ n ] . Flags then:
                Exit
        Result := False
    if ( preLock in Flags ) and CheckMem then:
        Exclude ( Flags , preLock )
        Include ( Instruction ^ . Flags , ifPrefixLock )

procedure TX86Disassembler . CheckRepeat:
    if preF3 in Flags then:
        Exclude ( Flags , preF3 )
        Include ( Instruction ^ . Flags , ifPrefixRep )

procedure TX86Disassembler . CheckRepeatX:
    if preF3 in Flags then:
        Exclude ( Flags , preF3 )
        Include ( Instruction ^ . Flags , ifPrefixRepE )
        Exit
    if preF2 in Flags then:
        Exclude ( Flags , preF2 )
        Include ( Instruction ^ . Flags , ifPrefixRepNe )
        Exit

procedure TX86Disassembler . DecodeSIMD ( AValidClear : TSimdOpcodes ; ASizeOK : Boolean ):
    var
        check : TFlags
    if flagVex in Flags then:
        Exit
    // simd is part of the (e)vex prefix

    check := Flags * [ pre66 , preF3 , preF2 ]
    // size prefix is allowed
    if ASizeOK and ( check <> [ pre66 ] ) then:
        check := check - [ pre66 ]

    if check = [ ] then:
        SimdOpcode := soNone
    else if check - [ preF3 ] = [ ] then:
        SimdOpcode := soF3
    else if check - [ preF2 ] = [ ] then:
        SimdOpcode := soF2
    else if check - [ pre66 ] = [ ] then:
        SimdOpcode := so66
    else:
        SimdOpcode := soInvalid

    if SimdOpcode in AValidClear then:
        Flags := Flags - check

procedure TX86Disassembler . DecodeModRM:
    Include ( Flags , flagModRM )
    ModRM . Mode := ( Code [ ModRMIdx ] shr 6 ) and 3
    ModRM . Index := ( Code [ ModRMIdx ] shr 3 ) and 7
    ModRM . RM := ( Code [ ModRMIdx ] ) and 7

procedure TX86Disassembler . ClearSIMDPrefix:
    Flags := Flags - [ pre66 , preF2 , preF3 ]

procedure TX86Disassembler . SetOpcode ( AOpcode : TOpcode ; ASuffix : TOpCodeSuffix ; APrefixV : Boolean ):
    if ( flagVex in Flags ) and APrefixV then:
        Instruction ^ . OpCode . Prefix := OPPv
    else:
        Instruction ^ . OpCode . Prefix := OPPnone
    Instruction ^ . OpCode . Opcode := AOpcode
    Instruction ^ . OpCode . Suffix := ASuffix

function TX86Disassembler . AddressSize : TAddressSize:
    // effective address size for default 32 AnInstruction.operand size
    if ( ProcessMode = dm64 ) then:
        if preAdr in Flags then:
            Result := as32
        else:
            Result := as64
    else:
        if preAdr in Flags then:
            Result := as16
        else:
            Result := as32

function TX86Disassembler . HasOpcode : Boolean:
    Result := Instruction ^ . OpCode . Opcode <> OPX_InternalUnknown

function TX86Disassembler . OperandSize : TOperandSize:
    // effective AnInstruction.operand size

    // Intel(r) 64 and IA-32 Architectures Software Developer’s Manual Volume 1:
    // 3.6 OPERAND-SIZE AND ADDRESS-SIZE ATTRIBUTES
    //
    // Table 3-3 D-flag = 1 for 32 bit processes ->
    // default 32, prefix 16
    //
    // Table 3-4
    // REX.W 64, default 32, prefix 16 (REX.W overrules prefix)
    //
    // So for both dm32 and dm64 the default size is 32 unless overridden by flags

    // A.3 ONE, TWO, AND THREE-BYTE Instruction^.Opcode MAPS
    // Some instructions default or force to 64bit in dm64

    if [ oprForce64 , rexW ] * Flags <> [ ] then:
        Result := os64
    else:
        if pre66 in Flags then:
            Result := os16
        else if oprDefault64 in Flags then:
            Result := os64
        else:
            Result := os32

function TX86Disassembler . VectorSize : TOperandSize:
    if flagVex in Flags then:
        Result := Vex . VectorLength
    else:
        Result := os128

procedure TX86Disassembler . AddOperand ( const AValue : String ; ASize : TOperandSize ; AByteCount : Word = 0 ; AFormatFlags : THexValueFormatFlags = [ ] ; AFlags : TOperandFlags = [ ] ; AByteCount2 : Byte = 0 ):
    var
        idx : Byte
    Inc ( OperIdx )
    if OperIdx > High ( Instruction ^ . Operand ) then:
        Debugln ( DBG_WARNINGS , 'AddOperand: Only %d operands supported, got %d' , [ High ( Instruction ^ . Operand ) , OperIdx ] )
        Exit

    idx := CodeIdx
    if flagModRM in Flags then:
        Inc ( idx )
    if flagSib in Flags then:
        Inc ( idx )

    Instruction ^ . Operand [ OperIdx ] . CodeIndex := idx
    Instruction ^ . Operand [ OperIdx ] . Size := ASize
    Instruction ^ . Operand [ OperIdx ] . ByteCount := AByteCount
    Instruction ^ . Operand [ OperIdx ] . ByteCount2 := AByteCount2
    Instruction ^ . Operand [ OperIdx ] . FormatFlags := AFormatFlags
    Instruction ^ . Operand [ OperIdx ] . Value := AValue
    Instruction ^ . Operand [ OperIdx ] . Flags := AFlags

procedure TX86Disassembler . AddOperand ( const AValue : String ; AByteCount : Word = 0 ; AFormatFlags : THexValueFormatFlags = [ ] ; AFlags : TOperandFlags = [ ] ):
    AddOperand ( AValue , OperandSize , AByteCount , AFormatFlags , AFlags )

function TX86Disassembler . StdCond ( AIndex : Byte ) : TOpCodeSuffix:
    const
        COND : array [ 0 .. $F ] of TOpCodeSuffix = ( OPSc_o , OPSc_no , OPSc_b , OPSc_nb , OPSc_z , OPSc_nz , OPSc_be , OPSc_nbe , OPSc_s , OPSc_ns , OPSc_p , OPSc_np , OPSc_l , OPSc_nl , OPSc_le , OPSc_nle )
    Result := COND [ AIndex and $F ]

function TX86Disassembler . RegName ( AType : TRegisterType ; ASize : TOperandSize ; AIndex : Byte ) : String:
    const
        REGS : array [ 0 .. 7 ] of string = ( 'ax' , 'cx' , 'dx' , 'bx' , 'sp' , 'bp' , 'si' , 'di' )
        REG8 : array [ 0 .. 7 ] of String = ( 'a' , 'c' , 'd' , 'b' , 'sp' , 'bp' , 'si' , 'di' )
        SREG : array [ 0 .. 5 ] of String = ( 'es' , 'cs' , 'ss' , 'ds' , 'fs' , 'gs' )
    case AType of:
        regNone:
            Result := ''
        regGeneral:
            case ASize of:
                os8:
                    if AIndex <= High ( REG8 ) then:
                        Result := REG8 [ AIndex ] + 'l'
                    else:
                        Result := Format ( 'r%ub' , [ AIndex ] )
                os16:
                    if AIndex <= High ( REG8 ) then:
                        Result := REGS [ AIndex ]
                    else:
                        Result := Format ( 'r%uw' , [ AIndex ] )
                os32:
                    if AIndex <= High ( REG8 ) then:
                        Result := 'e' + REGS [ AIndex ]
                    else:
                        Result := Format ( 'r%ud' , [ AIndex ] )
                os64:
                    if AIndex <= High ( REG8 ) then:
                        Result := 'r' + REGS [ AIndex ]
                    else:
                        Result := Format ( 'r%u' , [ AIndex ] )
                else:
                    Result := Format ( '*r%u.%u' , [ AIndex , OPERAND_BITS [ ASize ] ] )
        regGeneralH:
            case ASize of:
                os8:
                    if AIndex <= 3 then:
                        Result := REG8 [ AIndex ] + 'h'
                    else:
                        Result := Format ( '*r%uh' , [ AIndex ] )
                else:
                    Result := Format ( '*r%uh.%u' , [ AIndex , OPERAND_BITS [ ASize ] ] )
        regMm:
            Result := Format ( 'mm%u' , [ AIndex ] )
        regXmm:
            case ASize of:
                os32 , os64 , os128:
                    Result := Format ( 'xmm%u' , [ AIndex ] )
                os256:
                    Result := Format ( 'ymm%u' , [ AIndex ] )
                os512:
                    Result := Format ( 'zmm%u' , [ AIndex ] )
                else:
                    Result := Format ( '*mm%u.%u' , [ AIndex , OPERAND_BITS [ ASize ] ] )
        regSegment:
            if AIndex <= High ( SREG ) then:
                Result := SREG [ AIndex ]
            else:
                Result := Format ( '*s%u' , [ AIndex ] )
        regControl:
            Result := Format ( 'cr%u' , [ AIndex ] )
        regDebug:
            Result := Format ( 'dr%u' , [ AIndex ] )
        regX87:
            Result := Format ( 'st(%u)' , [ AIndex ] )
        regFlags:
            case ASize of:
                os16:
                    Result := 'flags'
                os32:
                    Result := 'eflags'
                os64:
                    Result := 'rflags'
                else:
                    Result := Format ( '*flags.%u' , [ OPERAND_BITS [ ASize ] ] )
        regBounds:
            Result := Format ( 'bnd%u' , [ AIndex ] )
        else:
            Result := Format ( '**%u' , [ AIndex ] )

function TX86Disassembler . OPS_Wxx ( AWIG , AW0 , AW1 : TOpCodeSuffix ) : TOpCodeSuffix:
    if flagEvex in Flags then:
        if rexW in Flags then:
            Result := AW1
        else:
            Result := AW0
    else:
        Result := AWIG

function TX86Disassembler . OPS_d_q : TOpCodeSuffix:
    const
        MAP : array [ Boolean ] of TOpCodeSuffix = ( OPSx_d , OPSx_q )
    Result := MAP [ rexW in Flags ]

function TX86Disassembler . OPS_ps_d : TOpCodeSuffix:
    const
        MAP : array [ Boolean ] of TOpCodeSuffix = ( OPSx_ps , OPSx_d )
    Result := MAP [ rexW in Flags ]

function TX86Disassembler . OPS_ss_d : TOpCodeSuffix:
    const
        MAP : array [ Boolean ] of TOpCodeSuffix = ( OPSx_ss , OPSx_d )
    Result := MAP [ rexW in Flags ]

procedure TX86Disassembler . AddReg ( AType : TRegisterType ; ASize : TOperandSize ; AIndex : Byte ):
    if not ( flagRex in Flags ) and ( AType = regGeneral ) and ( ASize = os8 ) and ( AIndex >= 4 ) then:
        // in 'legacy' mode the 8 bit registers are encoded as
        //  AL, CL, DL, BL, AH, CH, DH, BH
        // in 'extended' mode the 8 bit registers are encoded as
        //  AL, CL, DL, BL, SP, BP, SI, DI
        //
        // The 8 bit general purpose 8 bit default to the 'extended' registers
        // So for 'legacy' mode we change the type and adjust the offset
        AddOperand ( RegName ( regGeneralH , ASize , AIndex - 4 ) , ASize )
    else:
        AddOperand ( RegName ( AType , ASize , AIndex ) , ASize )

procedure TX86Disassembler . AddOpcReg ( AType : TRegisterType ; ASize : TOperandSize ; AIndex : Byte ):
    AddReg ( AType , ASize , AIndex + REXOFFSET [ rexB in Flags ] + VEXOFFSET [ evexX in Flags ] )

procedure TX86Disassembler . AddModReg ( AType : TRegisterType ; ASize : TOperandSize ):
    DecodeModRM
    AddReg ( AType , ASize , ModRM . Index + REXOFFSET [ rexR in Flags ] + VEXOFFSET [ evexR in Flags ] )

procedure TX86Disassembler . AddModRM ( AReqTypes : TModRMTypes ; ASize : TOperandSize ; AType : TRegisterType ):
    procedure Mem16:
        const
            REGS16 : array [ 0 .. 7 ] of string = ( 'bx+si' , 'bx+di' , 'bp+si' , 'bp+di' , 'si' , 'di' , 'bp' , 'bx' )
        case ModRM . Mode of:
            0:
                // disp16 -> exception to the regs
                if ModRM . RM = 6 then:
                    AddOperand ( '%s' , ASize , 2 , [ hvfSigned , hvfIncludeHexchar ] , [ ofMemory ] )
                else:
                    AddOperand ( REGS16 [ ModRM . RM ] , ASize , 0 , [ ] , [ ofMemory ] )
            1:
                AddOperand ( REGS16 [ ModRM . RM ] + '%s' , ASize , 1 , [ hvfSigned , hvfPrefixPositive , hvfIncludeHexchar ] , [ ofMemory ] )
            2:
                AddOperand ( REGS16 [ ModRM . RM ] + '%s' , ASize , 2 , [ hvfSigned , hvfPrefixPositive , hvfIncludeHexchar ] , [ ofMemory ] )

    var
        AddrSize : TAddressSize
        Sib : record Scale , Index , Base : Byte ; end
        Oper : record Size : Byte ; Flags : THexValueFormatFlags ; Value : String ; end
    DecodeModRM

    // Check for reg (ProcessMode = 3) first;
    if ModRM . Mode = 3 then:
        if modReg in AReqTypes then:
            AddReg ( AType , ASize , ModRM . RM + REXOFFSET [ rexB in Flags ] + VEXOFFSET [ evexX in Flags ] )
        else:
            AddReg ( regInvalid , ASize , ModRM . RM + REXOFFSET [ rexB in Flags ] + VEXOFFSET [ evexX in Flags ] )
        Exit

    // Check if mem is allowed
    if not ( modMem in AReqTypes ) then:
        AddOperand ( RegName ( regInvalid , ASize , 0 ) , OPERAND_BYTES [ ASize ] , [ ] , [ ofMemory ] )
        Exit

    Oper . Size := 0
    Oper . Flags := [ ]
    Oper . Value := ''

    // Here only mem access
    AddrSize := AddressSize
    if AddrSize = as16 then:
        Mem16
        Exit

    if ModRM . RM = 4 then:
        // sib folows
        Include ( Flags , flagSib )
        sib . Scale := Code [ ModRMIdx + 1 ] shr 6
        sib . Index := ( Code [ ModRMIdx + 1 ] shr 3 ) and $7
        sib . Base := Code [ ModRMIdx + 1 ] and $7

        // base
        if ( ModRM . Mode = 0 ) and ( sib . Base = 5 ) then:
            // disp32
            Oper . Value := '%s'
            Oper . Size := 4
            if ( sib . Index <> 4 ) or ( rexX in Flags ) then:
                Oper . Flags := [ hvfSigned , hvfPrefixPositive , hvfIncludeHexchar ]
            // [reg + base]
            else:
                Oper . Flags := [ hvfSigned , hvfIncludeHexchar ]
            // [base]
        else:
            Oper . Value := RegName ( regGeneral , ADDRESS_SIZE [ AddrSize ] , sib . Base + REXOFFSET [ rexB in Flags ] )
            if ( sib . Index <> 4 ) or ( rexX in Flags ) then:
                Oper . Value := '+' + Oper . Value
            // [reg + base]

        // reg
        if ( rexX in Flags ) or ( sib . Index <> 4 ) then:
            if sib . Scale > 0 then:
                Oper . Value := Format ( '*%u' , [ 1 shl sib . Scale ] ) + Oper . Value

            // get index
            Oper . Value := RegName ( regGeneral , ADDRESS_SIZE [ AddrSize ] , sib . Index + REXOFFSET [ rexX in Flags ] ) + Oper . Value
    else:
        // no sib
        Oper . Value := RegName ( regGeneral , ADDRESS_SIZE [ AddrSize ] , ModRM . RM + REXOFFSET [ rexB in Flags ] )

    case ModRM . Mode of:
        0:
            // exceptions to std encoding
            if ModRM . RM = 5 then:
                // disp32
                if AddrSize = as64 then:
                    Oper . Value := 'rip%s'
                    Oper . Flags := [ hvfSigned , hvfPrefixPositive , hvfIncludeHexchar ]
                else:
                    Oper . Value := '%s'
                    Oper . Flags := [ hvfSigned , hvfIncludeHexchar ]
                Oper . Size := 4
        1:
            Oper . Value := Oper . Value + '%s'
            Oper . Size := 1
            Oper . Flags := [ hvfSigned , hvfPrefixPositive , hvfIncludeHexchar ]
        2:
            Oper . Value := Oper . Value + '%s'
            Oper . Size := 4
            Oper . Flags := [ hvfSigned , hvfPrefixPositive , hvfIncludeHexchar ]
    AddOperand ( Oper . Value , ASize , Oper . Size , Oper . Flags , [ ofMemory ] )

procedure TX86Disassembler . AddVexReg ( AType : TRegisterType ; ASize : TOperandSize ):
    if flagVex in Flags then:
        AddOperand ( RegName ( AType , ASize , Vex . Index + VEXOFFSET [ evexV in Flags ] ) , ASize )
    else:
        AddOperand ( RegName ( regInvalid , ASize , 0 ) , ASize )

procedure TX86Disassembler . AddAp:
    //XXXX:XXXX
    if OperandSize = os16 then:
        AddOperand ( '$%1:s:%0:s' , os32 , 2 , [ ] , [ ] , 2 )
    else:
        AddOperand ( '$%1:s:%0:s' , os48 , 4 , [ ] , [ ] , 2 )

procedure TX86Disassembler . AddBy:
    if OperandSize = os64 then:
        AddVexReg ( regGeneral , os64 )
    else:
        AddVexReg ( regGeneral , os32 )

procedure TX86Disassembler . AddCd:
    AddModReg ( regControl , MODE_SIZE [ ProcessMode ] )

procedure TX86Disassembler . AddDd:
    AddModReg ( regDebug , MODE_SIZE [ ProcessMode ] )

procedure TX86Disassembler . AddEb:
    AddModRM ( [ modReg , modMem ] , os8 , regGeneral )

procedure TX86Disassembler . AddEd:
    AddModRM ( [ modReg , modMem ] , os32 , regGeneral )

procedure TX86Disassembler . AddEp:
    case OperandSize of:
        os16:
            AddModRM ( [ modReg , modMem ] , os32 , regGeneral )
        os32:
            AddModRM ( [ modReg , modMem ] , os48 , regGeneral )
        os64:
            AddModRM ( [ modReg , modMem ] , os80 , regGeneral )

procedure TX86Disassembler . AddEv:
    AddModRM ( [ modReg , modMem ] , OperandSize , regGeneral )

procedure TX86Disassembler . AddEw:
    AddModRM ( [ modReg , modMem ] , os16 , regGeneral )

procedure TX86Disassembler . AddEy:
    if OperandSize = os64 then:
        AddModRM ( [ modReg , modMem ] , os64 , regGeneral )
    else:
        AddModRM ( [ modReg , modMem ] , os32 , regGeneral )

procedure TX86Disassembler . AddFv:
    AddReg ( regFlags , OperandSize , 0 )

procedure TX86Disassembler . AddGb:
    AddModReg ( regGeneral , os8 )

procedure TX86Disassembler . AddGd:
    AddModReg ( regGeneral , os32 )

procedure TX86Disassembler . AddGv:
    AddModReg ( regGeneral , OperandSize )

procedure TX86Disassembler . AddGw:
    AddModReg ( regGeneral , os16 )

procedure TX86Disassembler . AddGy:
    if OperandSize = os64 then:
        AddModReg ( regGeneral , os64 )
    else:
        AddModReg ( regGeneral , os32 )

procedure TX86Disassembler . AddGz:
    if OperandSize = os16 then:
        AddModReg ( regGeneral , os16 )
    else:
        AddModReg ( regGeneral , os32 )

procedure TX86Disassembler . AddHpd:
    if flagVex in Flags then:
        if Vex . VectorLength = os128 then:
            AddVexReg ( regXmm , os128 )
        else:
            AddVexReg ( regXmm , os256 )

procedure TX86Disassembler . AddHps:
    if flagVex in Flags then:
        if Vex . VectorLength = os128 then:
            AddVexReg ( regXmm , os128 )
        else:
            AddVexReg ( regXmm , os256 )

procedure TX86Disassembler . AddHsd:
    if flagVex in Flags then:
        AddVexReg ( regXmm , os64 )

procedure TX86Disassembler . AddHss:
    if flagVex in Flags then:
        AddVexReg ( regXmm , os32 )

procedure TX86Disassembler . AddHx:
    if flagVex in Flags then:
        AddVexReg ( regXmm , Vex . VectorLength )

procedure TX86Disassembler . AddHq:
    if flagVex in Flags then:
        AddVexReg ( regXmm , os64 )

procedure TX86Disassembler . AddHqq:
    if flagVex in Flags then:
        if Vex . VectorLength = os512 then:
            AddVexReg ( regXmm , os512 )
        else:
            AddVexReg ( regXmm , os256 )

procedure TX86Disassembler . AddIb:
    AddOperand ( '%s' , os8 , 1 , [ hvfIncludeHexchar ] )

procedure TX86Disassembler . AddIv:
    AddOperand ( '%s' , OPERAND_BYTES [ OperandSize ] , [ hvfIncludeHexchar ] )

procedure TX86Disassembler . AddIw:
    AddOperand ( '%s' , os16 , 2 , [ hvfIncludeHexchar ] )

procedure TX86Disassembler . AddIz:
    if OperandSize = os16 then:
        AddOperand ( '%s' , os16 , 2 , [ hvfIncludeHexchar ] )
    else:
        AddOperand ( '%s' , os32 , 4 , [ hvfIncludeHexchar ] )

procedure TX86Disassembler . AddJb:
    AddOperand ( '%s' , os8 , 1 , [ hvfSigned , hvfPrefixPositive , hvfIncludeHexchar ] )

procedure TX86Disassembler . AddJz:
    if OperandSize = os16 then:
        AddOperand ( '%s' , os16 , 2 , [ hvfSigned , hvfPrefixPositive , hvfIncludeHexchar ] )
    else:
        AddOperand ( '%s' , os32 , 4 , [ hvfSigned , hvfPrefixPositive , hvfIncludeHexchar ] )

procedure TX86Disassembler . AddLx:
    var
        idx : Byte
        n : Integer
    // calc index of imm_opcode
    idx := 0
    if flagModRM in Flags then:
        Inc ( idx )
    if flagSib in Flags then:
        Inc ( idx )
    for n := 1 to OperIdx do:
        Inc ( idx , Instruction ^ . Operand [ n ] . ByteCount )
        Inc ( idx , Instruction ^ . Operand [ n ] . ByteCount2 )

    //@@@ todo: check, Instruction^.Operand[OperIdx].CodeIndex + ByteCount(2) should be the same as CodeIdx + idx;
    idx := Code [ CodeIdx + idx + 1 ] shr 4
    // bit 7..4 -> reg
    if ProcessMode = dm32 then:
        idx := idx and $07

    AddOperand ( RegName ( regXmm , Vex . VectorLength , idx ) , Vex . VectorLength , 1 )

procedure TX86Disassembler . AddM:
    AddModRM ( [ modMem ] , OperandSize , regNone )

procedure TX86Disassembler . AddMa:
    AddModRM ( [ modMem ] , OperandSize , regNone )

procedure TX86Disassembler . AddMb:
    AddModRM ( [ modMem ] , os8 , regNone )

procedure TX86Disassembler . AddMd:
    AddModRM ( [ modMem ] , os32 , regNone )

procedure TX86Disassembler . AddMdq:
    AddModRM ( [ modMem ] , VectorSize , regNone )

procedure TX86Disassembler . AddMp:
    //XXXX:XXXX
    if OperandSize = os16 then:
        AddModRM ( [ modMem ] , os32 , regNone )
    else:
        AddModRM ( [ modMem ] , os48 , regNone )

procedure TX86Disassembler . AddMps:
    AddModRM ( [ modMem ] , VectorSize , regNone )

procedure TX86Disassembler . AddMpd:
    AddModRM ( [ modMem ] , VectorSize , regNone )

procedure TX86Disassembler . AddMq:
    AddModRM ( [ modMem ] , os64 , regNone )

procedure TX86Disassembler . AddMs:
    if ( ProcessMode = dm64 ) then:
        AddModRM ( [ modMem ] , os80 , regNone )
    else:
        AddModRM ( [ modMem ] , os48 , regNone )

procedure TX86Disassembler . AddMw:
    AddModRM ( [ modMem ] , os16 , regNone )

procedure TX86Disassembler . AddMw_Rv:
    DecodeModRM

    // reg
    if ModRM . Mode = 3 then:
        AddModRM ( [ modReg ] , OperandSize , regGeneral )
    else:
        AddModRM ( [ modMem ] , os16 , regNone )

procedure TX86Disassembler . AddMx:
    if flagVex in Flags then:
        AddModRM ( [ modMem ] , Vex . VectorLength , regXmm )
    else:
        AddModRM ( [ modMem ] , os128 , regXmm )

procedure TX86Disassembler . AddMy:
    if OperandSize = os64 then:
        AddModRM ( [ modMem ] , os64 , regNone )
    else:
        AddModRM ( [ modMem ] , os32 , regNone )

procedure TX86Disassembler . AddNq:
    AddModRM ( [ modReg ] , os64 , regMm )

procedure TX86Disassembler . AddOb:
    AddOperand ( '%s' , os8 , ADDRESS_BYTES [ AddressSize ] , [ hvfIncludeHexchar ] , [ ofMemory ] )

procedure TX86Disassembler . AddOv:
    AddOperand ( '%s' , ADDRESS_BYTES [ AddressSize ] , [ hvfIncludeHexchar ] , [ ofMemory ] )

procedure TX86Disassembler . AddPd:
    AddModReg ( regMm , os32 )

procedure TX86Disassembler . AddPpi:
    AddModReg ( regMm , os64 )

procedure TX86Disassembler . AddPy:
    if OperandSize = os64 then:
        AddModReg ( regMm , os64 )
    else:
        AddModReg ( regMm , os32 )

procedure TX86Disassembler . AddPq:
    AddModReg ( regMm , os64 )

procedure TX86Disassembler . AddQd:
    AddModRM ( [ modReg , modMem ] , os32 , regMm )

procedure TX86Disassembler . AddQpi:
    AddModRM ( [ modReg , modMem ] , os64 , regMm )

procedure TX86Disassembler . AddQq:
    AddModRM ( [ modReg , modMem ] , os64 , regMm )

procedure TX86Disassembler . AddRd:
    AddModRM ( [ modReg ] , MODE_SIZE [ ProcessMode ] , regGeneral )

procedure TX86Disassembler . AddRd_Mb:
    DecodeModRM

    // reg
    if ModRM . Mode = 3 then:
        AddModRM ( [ modReg ] , os32 , regGeneral )
    else:
        AddModRM ( [ modMem ] , os8 , regNone )

procedure TX86Disassembler . AddRd_Mw:
    DecodeModRM

    // reg
    if ModRM . Mode = 3 then:
        AddModRM ( [ modReg ] , os32 , regGeneral )
    else:
        AddModRM ( [ modMem ] , os16 , regNone )

procedure TX86Disassembler . AddRd_q:
    AddModRM ( [ modReg ] , MODE_SIZE [ ProcessMode ] , regGeneral )

procedure TX86Disassembler . AddRy:
    if OperandSize = os64 then:
        AddModRM ( [ modReg ] , os64 , regGeneral )
    else:
        AddModRM ( [ modReg ] , os32 , regGeneral )

procedure TX86Disassembler . AddRy_Mb:
    // reg
    if ModRM . Mode = 3 then:
        AddModRM ( [ modReg ] , OperandSize , regGeneral )
    else:
        AddModRM ( [ modMem ] , os8 , regNone )

procedure TX86Disassembler . AddRy_Mw:
    // reg
    if ModRM . Mode = 3 then:
        AddModRM ( [ modReg ] , OperandSize , regGeneral )
    else:
        AddModRM ( [ modMem ] , os16 , regNone )

procedure TX86Disassembler . AddRv:
    AddModRM ( [ modReg ] , OperandSize , regGeneral )

procedure TX86Disassembler . AddSw:
    AddModReg ( regSegment , os16 )

procedure TX86Disassembler . AddUdq:
    AddModRM ( [ modReg ] , os128 , regXmm )

procedure TX86Disassembler . AddUdq_Md:
    // reg
    if ModRM . Mode = 3 then:
        AddModRM ( [ modReg ] , os128 , regXmm )
    else:
        AddModRM ( [ modMem ] , os32 , regNone )

procedure TX86Disassembler . AddUpd:
    AddModRM ( [ modReg ] , VectorSize , regXmm )

procedure TX86Disassembler . AddUps:
    AddModRM ( [ modReg ] , VectorSize , regXmm )

procedure TX86Disassembler . AddUq:
    AddModRM ( [ modReg ] , os64 , regXmm )

procedure TX86Disassembler . AddUx:
    if flagVex in Flags then:
        AddModRM ( [ modReg ] , Vex . VectorLength , regXmm )
    else:
        AddModRM ( [ modReg ] , os128 , regXmm )

procedure TX86Disassembler . AddUx_Md:
    var
        Size : TOperandSize
    // reg
    if ModRM . Mode = 3 then:
        case Vex . VectorLength of:
            os512:
                Size := os256
            else:
                Size := os128

        AddModRM ( [ modReg ] , Size , regXmm )
    else:
        case Vex . VectorLength of:
            os128:
                Size := os32
            os256:
                Size := os64
            os512:
                Size := os128
            else:
                Size := os32

        AddModRM ( [ modMem ] , Size , regNone )

procedure TX86Disassembler . AddUx_Mq:
    var
        Size : TOperandSize
    // reg
    if ModRM . Mode = 3 then:
        case Vex . VectorLength of:
            os512:
                Size := os256
            else:
                Size := os128

        AddModRM ( [ modReg ] , Size , regXmm )
    else:
        case Vex . VectorLength of:
            os128:
                Size := os64
            os256:
                Size := os128
            os512:
                Size := os256
            else:
                Size := os64

        AddModRM ( [ modMem ] , Size , regNone )

procedure TX86Disassembler . AddUx_Mw:
    var
        Size : TOperandSize
    // reg
    if ModRM . Mode = 3 then:
        case Vex . VectorLength of:
            os512:
                Size := os256
            else:
                Size := os128

        AddModRM ( [ modReg ] , Size , regXmm )
    else:
        case Vex . VectorLength of:
            os128:
                Size := os16
            os256:
                Size := os32
            os512:
                Size := os64
            else:
                Size := os16

        AddModRM ( [ modMem ] , Size , regNone )

procedure TX86Disassembler . AddVdq:
    AddModReg ( regXmm , VectorSize )

procedure TX86Disassembler . AddVpd:
    AddModReg ( regXmm , VectorSize )

procedure TX86Disassembler . AddVps:
    AddModReg ( regXmm , VectorSize )

procedure TX86Disassembler . AddVq:
    AddModReg ( regXmm , os128 )

procedure TX86Disassembler . AddVqq:
    if Vex . VectorLength = os512 then:
        AddModReg ( regXmm , os512 )
    else:
        AddModReg ( regXmm , os256 )

procedure TX86Disassembler . AddVsd:
    AddModReg ( regXmm , os64 )

procedure TX86Disassembler . AddVss:
    AddModReg ( regXmm , os32 )

procedure TX86Disassembler . AddVx:
    if flagVex in Flags then:
        AddModReg ( regXmm , Vex . VectorLength )
    else:
        AddModReg ( regXmm , os128 )

procedure TX86Disassembler . AddVy:
    if OperandSize = os64 then:
        AddModReg ( regXmm , os64 )
    else:
        AddModReg ( regXmm , os32 )

procedure TX86Disassembler . AddWd:
    AddModRM ( [ modReg , modMem ] , os32 , regXmm )

procedure TX86Disassembler . AddWdq:
    AddModRM ( [ modReg , modMem ] , VectorSize , regXmm )

procedure TX86Disassembler . AddWpd:
    AddModRM ( [ modReg , modMem ] , VectorSize , regXmm )

procedure TX86Disassembler . AddWps:
    AddModRM ( [ modReg , modMem ] , VectorSize , regXmm )

procedure TX86Disassembler . AddWq:
    AddModRM ( [ modReg , modMem ] , os64 , regXmm )

procedure TX86Disassembler . AddWqq:
    if Vex . VectorLength = os512 then:
        AddModRM ( [ modReg , modMem ] , os512 , regXmm )
    else:
        AddModRM ( [ modReg , modMem ] , os256 , regXmm )

procedure TX86Disassembler . AddWsd:
    AddModRM ( [ modReg , modMem ] , os64 , regXmm )

procedure TX86Disassembler . AddWss:
    AddModRM ( [ modReg , modMem ] , os32 , regXmm )

procedure TX86Disassembler . AddWx:
    AddModRM ( [ modReg , modMem ] , VectorSize , regXmm )

procedure TX86Disassembler . AddWx_Mq:
    DecodeModRM
    AddUx_Mq

{$ifdef verbose_string_instructions}
procedure TX86Disassembler . AddXb:
    AddOperand ( 'Xb' )

procedure TX86Disassembler . AddXv:
    AddOperand ( 'Xv' )

procedure TX86Disassembler . AddXz:
    AddOperand ( 'Xz' )

procedure TX86Disassembler . AddYb:
    AddOperand ( 'Yb' )

procedure TX86Disassembler . AddYv:
    AddOperand ( 'Yv' )

procedure TX86Disassembler . AddYz:
    AddOperand ( 'Yz' )
{$endif}

procedure TX86Disassembler . AddStdOperands ( AIndex : Byte ):
    case AIndex and $7 of:
        0:
            AddEb
            AddGb
        1:
            AddEv
            AddGv
        2:
            AddGb
            AddEb
        3:
            AddGv
            AddEv
        4:
            AddReg ( regGeneral , os8 , REG_A )
            AddIb
        5:
            AddReg ( regGeneral , OperandSize , REG_A )
            AddIz
        else:
            AddOperand ( '!!' )

procedure TX86Disassembler . DoX87:
    procedure AddMem14_28Env:
        AddModRM ( [ modMem ] , OperandSize , regNone )

    procedure AddMem98_108Env:
        AddModRM ( [ modMem ] , OperandSize , regNone )

    procedure AddMem16:
        AddModRM ( [ modMem ] , os16 , regNone )

    procedure AddMem32:
        AddModRM ( [ modMem ] , os32 , regNone )

    procedure AddMem64:
        AddModRM ( [ modMem ] , os64 , regNone )

    procedure AddMem80:
        AddModRM ( [ modMem ] , os80 , regNone )

    procedure AddReg0:
        AddReg ( regX87 , os80 , 0 )

    procedure AddRegN:
        AddReg ( regX87 , os80 , ModRM . RM )

    procedure DoD8:
        const
            OPC : array [ 0 .. 7 ] of TOpCode = ( OPfadd , OPfmul , OPfcom , OPfcom , OPfsub , OPfsubr , OPfdiv , OPfdivr )
            OPS : array [ 0 .. 7 ] of TOpCodeSuffix = ( OPSnone , OPSnone , OPSnone , OPSx_p , OPSnone , OPSnone , OPSnone , OPSnone )
        SetOpcode ( OPC [ ModRM . Index ] , OPS [ ModRM . Index ] )
        case Code [ ModRMIdx ] of:
            $00 .. $BF:
                AddMem32
            else:
                AddReg0
                AddRegN

    procedure DoD9:
        const
            OPC : array [ 0 .. 7 ] of TOpCode = ( OPfld , OPfxch , OPfst , OPfst , OPfldenv , OPfldcw , OPfnstenv , OPfnstcw )
            OPS : array [ 0 .. 7 ] of TOpCodeSuffix = ( OPSnone , OPSnone , OPSnone , OPSx_p , OPSnone , OPSnone , OPSnone , OPSnone )
            OPCx : array [ 0 .. $1F ] of TOpCode = ( OPfchs , OPfabs , OPX_InvalidX87 , OPX_InvalidX87 , OPftst , OPfxam , OPX_InvalidX87 , OPX_InvalidX87 , OPfld1 , OPfldl2t , OPfldl2e , OPfldpi , OPfldlg2 , OPfldln2 , OPfldz , OPX_InvalidX87 , OPf2xm1 , OPfyl2x , OPfptan , OPfpatan , OPfxtract , OPfprem1 , OPfdecstp , OPfincstp , OPfprem , OPfyl2xp1 , OPfsqrt , OPfsincos , OPfrndint , OPfscale , OPfsin , OPfcos )
        case Code [ ModRMIdx ] of:
            $00 .. $BF:
                SetOpcode ( OPC [ ModRM . Index ] , OPS [ ModRM . Index ] )
                case ModRM . Index of:
                    0 , 2 , 3:
                        AddMem32
                    1:
                        SetOpcode ( OPX_InvalidX87 )
                    4 , 6:
                        AddMem14_28Env
                    5 , 7:
                        AddMem16
            $C0 .. $CF:
                SetOpcode ( OPC [ ModRM . Index ] )
                AddReg0
                AddRegN
            $D0:
                SetOpcode ( OPnop )
            $D8 .. $DF:
                SetOpcode ( OPX_ReservedX87 )
            $E0 .. $FF:
                SetOpcode ( OPCx [ Code [ ModRMIdx ] and $1F ] )
            else:
                SetOpcode ( OPX_InvalidX87 )

    procedure DoDA:
        const
            OPC : array [ 0 .. 7 ] of TOpCode = ( OPfiadd , OPfimul , OPficom , OPficom , OPfisub , OPfisubr , OPfidiv , OPfidivr )
            OPS : array [ 0 .. 7 ] of TOpCodeSuffix = ( OPSnone , OPSnone , OPSnone , OPSx_p , OPSnone , OPSnone , OPSnone , OPSnone )
        case Code [ ModRMIdx ] of:
            $00 .. $BF:
                SetOpcode ( OPC [ ModRM . Index ] , OPS [ ModRM . Index ] )
                AddMem32
            $C0 .. $C7:
                SetOpcode ( OPfcmov__ , OPSc_b )
                AddReg0
                AddRegN
            $C8 .. $CF:
                SetOpcode ( OPfcmov__ , OPSc_e )
                AddReg0
                AddRegN
            $D0 .. $D7:
                SetOpcode ( OPfcmov__ , OPSc_be )
                AddReg0
                AddRegN
            $D8 .. $DF:
                SetOpcode ( OPfcmov__ , OPSc_u )
                AddReg0
                AddRegN
            $E9:
                SetOpcode ( OPfucom , OPSx_p )
            else:
                SetOpcode ( OPX_InvalidX87 )

    procedure DoDB:
        const
            OPC : array [ 0 .. 7 ] of TOpCode = ( OPfild , OPfisttp , OPfist , OPfist , OPX_InvalidX87 , OPfld , OPX_InvalidX87 , OPfst )
            OPS : array [ 0 .. 7 ] of TOpCodeSuffix = ( OPSnone , OPSnone , OPSnone , OPSx_p , OPSnone , OPSnone , OPSnone , OPSx_p )
        case Code [ ModRMIdx ] of:
            $00 .. $BF:
                SetOpcode ( OPC [ ModRM . Index ] , OPS [ ModRM . Index ] )
                case ModRM . Index of:
                    0 .. 3:
                        AddMem32
                    5 , 7:
                        AddMem80
            $C0 .. $DF , $E8 .. $F7:
                case ModRM . Index of:
                    0:
                        SetOpcode ( OPfcmov__ , OPSc_nb )
                    1:
                        SetOpcode ( OPfcmov__ , OPSc_ne )
                    2:
                        SetOpcode ( OPfcmov__ , OPSc_nbe )
                    3:
                        SetOpcode ( OPfcmov__ , OPSc_nu )
                    5:
                        SetOpcode ( OPfucom , OPSx_i )
                    6:
                        SetOpcode ( OPfcom , OPSx_i )
                    else:
                        SetOpcode ( OPX_InvalidX87 )
                AddReg0
                AddRegN
            $E0 .. $E1:
                SetOpcode ( OPX_ReservedX87 )
            $E2:
                SetOpcode ( OPfnclex )
            $E3:
                SetOpcode ( OPfninit )
            $E4:
                SetOpcode ( OPX_ReservedX87 )
            else:
                SetOpcode ( OPX_InvalidX87 )

    procedure DoDC:
        const
            OPC : array [ 0 .. 7 ] of TOpCode = ( OPfadd , OPfmul , OPfcom , OPfcom , OPfsub , OPfsubr , OPfdiv , OPfdivr )
            OPS : array [ 0 .. 7 ] of TOpCodeSuffix = ( OPSnone , OPSnone , OPSnone , OPSx_p , OPSnone , OPSnone , OPSnone , OPSnone )
            OPCx : array [ 0 .. 7 ] of TOpCode = ( OPfadd , OPfmul , OPX_InvalidX87 , OPX_InvalidX87 , OPfsubr , OPfsub , OPfdivr , OPfdiv )
        case Code [ ModRMIdx ] of:
            $00 .. $BF:
                SetOpcode ( OPC [ ModRM . Index ] , OPS [ ModRM . Index ] )
                AddMem64
            $C0 .. $CF , $E0 .. $FF:
                SetOpcode ( OPCx [ ModRM . Index ] )
                AddRegN
                AddReg0
            else:
                SetOpcode ( OPX_ReservedX87 )

    procedure DoDD:
        const
            OPC : array [ 0 .. 7 ] of TOpCode = ( OPfld , OPfisttp , OPfst , OPfst , OPfrstor , OPX_InvalidX87 , OPfnsave , OPfnstsw )
            OPS : array [ 0 .. 7 ] of TOpCodeSuffix = ( OPSnone , OPSnone , OPSnone , OPSx_p , OPSnone , OPSnone , OPSnone , OPSnone )
            OPCx : array [ 0 .. 7 ] of TOpCode = ( OPffree , OPX_InvalidX87 , OPfst , OPfst , OPX_InvalidX87 , OPfucom , OPX_InvalidX87 , OPX_InvalidX87 )
            OPSx : array [ 0 .. 7 ] of TOpCodeSuffix = ( OPSnone , OPSnone , OPSnone , OPSx_p , OPSnone , OPSx_p , OPSnone , OPSnone )
        case Code [ ModRMIdx ] of:
            $00 .. $BF:
                SetOpcode ( OPC [ ModRM . Index ] , OPS [ ModRM . Index ] )
                case ModRM . Index of:
                    0 .. 3:
                        AddMem64
                    4 , 6:
                        AddMem98_108Env
                    7:
                        AddMem16
            $C0 .. $C7 , $D0 .. $DF , $E8 .. $EF:
                SetOpcode ( OPCx [ ModRM . Index ] , OPSx [ ModRM . Index ] )
                AddRegN
            $E0 .. $E7:
                SetOpcode ( OPCx [ ModRM . Index ] , OPSx [ ModRM . Index ] )
                AddRegN
                AddReg0
            $C8 .. $CF:
                SetOpcode ( OPX_ReservedX87 )
            else:
                SetOpcode ( OPX_InvalidX87 )

    procedure DoDE:
        const
            OPC : array [ 0 .. 7 ] of TOpCode = ( OPfiadd , OPfimul , OPficom , OPficom , OPfisub , OPfisubr , OPfidiv , OPfidivr )
            OPS : array [ 0 .. 7 ] of TOpCodeSuffix = ( OPSnone , OPSnone , OPSnone , OPSx_p , OPSnone , OPSnone , OPSnone , OPSnone )
            OPCx : array [ 0 .. 7 ] of TOpCode = ( OPfadd , OPfmul , OPX_InvalidX87 , OPX_InvalidX87 , OPfsubr , OPfsub , OPfdivr , OPfdiv )
            OPSx : array [ 0 .. 7 ] of TOpCodeSuffix = ( OPSx_p , OPSx_p , OPSnone , OPSnone , OPSx_p , OPSx_p , OPSx_p , OPSx_p )
        case Code [ ModRMIdx ] of:
            $00 .. $BF:
                SetOpcode ( OPC [ ModRM . Index ] , OPS [ ModRM . Index ] )
                AddMem16
            $C0 .. $CF , $E0 .. $FF:
                SetOpcode ( OPCx [ ModRM . Index ] , OPSx [ ModRM . Index ] )
                AddRegN
                AddReg0
            $D9:
                SetOpcode ( OPfcom , OPSx_pp )
            $D0 .. $D7:
                SetOpcode ( OPX_ReservedX87 )
            else:
                SetOpcode ( OPX_InvalidX87 )

    procedure DoDF:
        const
            OPC : array [ 0 .. 7 ] of TOpCode = ( OPfild , OPfisttp , OPfist , OPfist , OPfbld , OPfild , OPfbstp , OPfist )
            OPS : array [ 0 .. 7 ] of TOpCodeSuffix = ( OPSnone , OPSnone , OPSnone , OPSx_p , OPSnone , OPSnone , OPSnone , OPSx_p )
        case Code [ ModRMIdx ] of:
            $00 .. $BF:
                SetOpcode ( OPC [ ModRM . Index ] , OPS [ ModRM . Index ] )
                case ModRM . Index of:
                    0 .. 3:
                        AddMem16
                    4 , 6:
                        AddMem80
                    5 , 7:
                        AddMem64
            $E0:
                SetOpcode ( OPfnstsw )
                AddOperand ( 'ax' , os16 )
            $E8 .. $EF:
                SetOpcode ( OPfucom , OPSx_ip )
                AddReg0
                AddRegN
            $F0 .. $F7:
                SetOpcode ( OPfcom , OPSx_ip )
                AddReg0
                AddRegN
            $C0 .. $DF:
                SetOpcode ( OPX_ReservedX87 )
            else:
                SetOpcode ( OPX_InvalidX87 )

    DecodeModRM
    case Code [ CodeIdx ] of:
        $D8:
            DoD8
        $D9:
            DoD9
        $DA:
            DoDA
        $DB:
            DoDB
        $DC:
            DoDC
        $DD:
            DoDD
        $DE:
            DoDE
        $DF:
            DoDF
        else:
            SetOpcode ( OPX_Not87 )

procedure TX86Disassembler . Do3DNow:
    var
        n , idx : Byte
    // 0Fh 0Fh [ModRM] [SIB] [displacement] imm8_opcode
    // sigh, we need to get the operands first, luckely they are all te same.
    AddPq
    AddQq
    // to adjust the instruction length, add an empty AnInstruction.operand for the Instruction^.Opcode
    AddOperand ( '' , 1 )
    // calc index of imm_opcode
    idx := 0
    if flagModRM in Flags then:
        Inc ( idx )
    if flagSib in Flags then:
        Inc ( idx )
    for n := 1 to OperIdx do:
        Inc ( idx , Instruction ^ . Operand [ n ] . ByteCount )
        Inc ( idx , Instruction ^ . Operand [ n ] . ByteCount2 )
    // now we can lookup the Instruction^.Opcode
    case Code [ CodeIdx + idx ] of:
        $0C:
            SetOpcode ( OPpi2fw )
        $0D:
            SetOpcode ( OPpi2fd )
        $1C:
            SetOpcode ( OPpf2iw )
        $1D:
            SetOpcode ( OPpf2id )
        $8A:
            SetOpcode ( OPpfnacc )
        $8E:
            SetOpcode ( OPpfpnacc )
        $90:
            SetOpcode ( OPpfcmpge )
        $94:
            SetOpcode ( OPpfmin )
        $96:
            SetOpcode ( OPpfrcp )
        $97:
            SetOpcode ( OPpfrsqrt )
        $9A:
            SetOpcode ( OPpfsub )
        $9E:
            SetOpcode ( OPpfadd )
        $A0:
            SetOpcode ( OPpfcmpgt )
        $A4:
            SetOpcode ( OPpfmax )
        $A6:
            SetOpcode ( OPpfrcpit1 )
        $A7:
            SetOpcode ( OPpfrsqit1 )
        $AA:
            SetOpcode ( OPpfsubr )
        $AE:
            SetOpcode ( OPpfacc )
        $B0:
            SetOpcode ( OPpfcmpeq )
        $B4:
            SetOpcode ( OPpfmul )
        $B6:
            SetOpcode ( OPpfrcpit2 )
        $B7:
            SetOpcode ( OPpmulhrw )
        $BB:
            SetOpcode ( OPpswapd )
        $BF:
            SetOpcode ( OPpavgusb )
        else:
            SetOpcode ( OPX_3dnow )

procedure TX86Disassembler . DoGroup1:
    const
        OPC : array [ 0 .. 7 ] of TOpCode = ( OPadd , OPor , OPadc , OPsbb , OPand , OPsub , OPxor , OPcmp )
    Assert ( Code [ CodeIdx ] in [ $80 .. $83 , $8F ] , 'Not group 1' )

    DecodeModRM

    // group 1a
    if Code [ CodeIdx ] = $8F then:
        Default64
        if ModRM . Index = 0 then:
            SetOpcode ( OPpop )
            AddEv
        else:
            SetOpcode ( OPX_group1a )
        Exit

    // Group 1
    SetOpcode ( OPC [ ModRM . Index ] )
    case Code [ CodeIdx ] of:
        $80:
            AddEb
            AddIb
        $81:
            AddEv
            AddIz
        $82:
            AddEb
            AddIb
            Check32
        $83:
            AddEv
            AddIb
        else:
            Exit
    if ( ModRM . Index <> 7 ) then:
        CheckLock

procedure TX86Disassembler . DoGroup2:
    const
        OPC : array [ 0 .. 7 ] of TOpCode = ( OProl , OPror , OPrcl , OPrcr , OPshl , OPshr , OPsal , OPsar )
    Assert ( Code [ CodeIdx ] in [ $C0 , $C1 , $D0 .. $D3 ] , 'Not group 2' )

    DecodeModRM

    SetOpcode ( OPC [ ModRM . Index ] )
    case Code [ CodeIdx ] of:
        $C0:
            AddEb
            AddIb
        $C1:
            AddEv
            AddIb
        $D0:
            AddEb
            AddOperand ( '1' , os8 )
        $D1:
            AddEv
            AddOperand ( '1' , os8 )
        $D2:
            AddEb
            AddReg ( regGeneral , os8 , REG_C )
        $D3:
            AddEv
            AddReg ( regGeneral , os8 , REG_C )
        else:
            Exit

procedure TX86Disassembler . DoGroup3:
    const
        OPC : array [ 0 .. 7 ] of TOpCode = ( OPtest , OPtest , OPnot , OPneg , OPmul , OPimul , OPdiv , OPidiv )
    Assert ( Code [ CodeIdx ] in [ $F6 , $F7 ] , 'Not group 3' )

    DecodeModRM

    SetOpcode ( OPC [ ModRM . Index ] )
    case Code [ CodeIdx ] of:
        $F6:
            if ModRM . Index in [ 0 , 1 ] then:
                AddEb
                AddIb
            else:
                AddEb
        $F7:
            if ModRM . Index in [ 0 , 1 ] then:
                AddEv
                AddIz
            else:
                AddEv
    if ModRM . Index in [ 2 , 3 ] then:
        CheckLock

procedure TX86Disassembler . DoGroup4:
    Assert ( Code [ CodeIdx ] = $FE , 'Not group 4' )

    DecodeModRM

    case ModRM . Index of:
        0:
            SetOpcode ( OPinc )
        1:
            SetOpcode ( OPdec )
        else:
            SetOpcode ( OPX_Group4 )
            Exit
    AddEb
    CheckLock

procedure TX86Disassembler . DoGroup5:
    Assert ( Code [ CodeIdx ] = $FF , 'Not group 5' )

    DecodeModRM

    case ModRM . Index of:
        0:
            SetOpcode ( OPinc )
            AddEv
            CheckLock
        1:
            SetOpcode ( OPdec )
            AddEv
            CheckLock
        2:
            Force64
            SetOpcode ( OPcall )
            AddEv
        3:
            SetOpcode ( OPcall )
            AddEp
        4:
            Force64
            SetOpcode ( OPjmp )
            AddEv
        5:
            SetOpcode ( OPjmp )
            AddMp
        6:
            Default64
            SetOpcode ( OPpush )
            AddEv
        else:
            SetOpcode ( OPX_Group5 )

procedure TX86Disassembler . DoGroup6:
    Assert ( Code [ CodeIdx ] = $00 , 'Not group 6' )

    DecodeModRM

    case ModRM . Index of:
        0:
            SetOpcode ( OPsldt )
            AddMw_Rv
        1:
            SetOpcode ( OPstr )
            AddMw_Rv
        2:
            SetOpcode ( OPlldt )
            AddEw
        3:
            SetOpcode ( OPltr )
            AddEw
        4:
            SetOpcode ( OPverr )
            AddEw
        5:
            SetOpcode ( OPverw )
            AddEw
        else:
            SetOpcode ( OPX_Group6 )

procedure TX86Disassembler . DoGroup7:

    {
  Intel and AMD have their own (nonoverlapping) instructions in this group.
  Decoding is based on:

  Intel(r) 64 and IA-32 Architectures Software Developer’s Manual Volume 2:
  Table A-6. Opcode Extensions for One- and Two-byte Opcodes by Group Number

  AMD64 Architecture Programmer’s Manual Volume 3:
  Table A-7. ModRM.reg Extensions for the Secondary Opcode Map
  and
  Table A-8. Opcode 01h ModRM Extensions
}

    const
        RM0 : array [ 0 .. 7 ] of TOpCode = ( OPX_Group7 , OPvmcall , OPvmlaunch , OPvmresume , OPvmxoff , OPX_Group7 , OPX_Group7 , OPX_Group7 )
        RM1 : array [ 0 .. 7 ] of TOpCode = ( OPmonitor , OPmwait , OPclac , OPstac , OPX_Group7 , OPX_Group7 , OPX_Group7 , OPencls )
        RM2 : array [ 0 .. 7 ] of TOpCode = ( OPgetbv , OPsetbv , OPX_Group7 , OPX_Group7 , OPvmfunc , OPxend , OPxtest , OPenclu )
        RM3 : array [ 0 .. 7 ] of TOpCode = ( OPvmrun , OPvmmcall , OPvmload , OPvmsave , OPstgi , OPclgi , OPskinit , OPinvlpga )
    Assert ( Code [ CodeIdx ] = $01 , 'Not group 7' )

    DecodeModRM

    SetOpcode ( OPX_Group7 )

    if ModRM . Mode = 3 then:
        case ModRM . Index of:
            0:
                SetOpcode ( RM0 [ ModRM . RM ] )
            1:
                SetOpcode ( RM1 [ ModRM . RM ] )
            2:
                SetOpcode ( RM2 [ ModRM . RM ] )
            3:
                SetOpcode ( RM3 [ ModRM . RM ] )
            4:
                SetOpcode ( OPsmsw )
                AddMw_Rv
            5:
                if preF3 in Flags then:
                    Exclude ( Flags , preF3 )
                    case ModRM . RM of:
                        0:
                            SetOpcode ( OPsetssbsy )
                        2:
                            SetOpcode ( OPsaveprevssp )
                else if not ( preF2 in Flags ) then:
                    case ModRM . RM of:
                        6:
                            SetOpcode ( OPrdpkru )
                        7:
                            SetOpcode ( OPwrpkru )
            6:
                SetOpcode ( OPlmsw )
                AddEw
            7:
                case ModRM . RM of:
                    0:
                        Check64
                        SetOpcode ( OPswapgs )
                    1:
                        SetOpcode ( OPrdtsc , OPSx_p )
                    2:
                        if preF3 in Flags then:
                            Exclude ( Flags , preF3 )
                            SetOpcode ( OPmonitor , OPSx_x )
                        else if not ( preF2 in Flags ) then:
                            SetOpcode ( OPmcommit )
                    3:
                        if [ preF2 , preF3 ] * Flags = [ ] then:
                            SetOpcode ( OPmwait , OPSx_x )
                    5:
                        if [ preF2 , preF3 ] * Flags = [ ] then:
                            SetOpcode ( OPrdpru )
                    6:
                        if [ preF2 , preF3 ] * Flags = [ preF3 ] then:
                            Exclude ( Flags , preF3 )
                            SetOpcode ( OPrmpadjust )
                        else if [ preF2 , preF3 ] * Flags = [ preF2 ] then:
                            Exclude ( Flags , preF2 )
                            SetOpcode ( OPrmpupdate )
                    7:
                        if [ preF2 , preF3 ] * Flags = [ preF3 ] then:
                            Exclude ( Flags , preF3 )
                            SetOpcode ( OPpsmash )
                        else if [ preF2 , preF3 ] * Flags = [ preF2 ] then:
                            Exclude ( Flags , preF2 )
                            SetOpcode ( OPpvalidate )
    else:
        case ModRM . Index of:
            0:
                SetOpcode ( OPsgdt )
                AddMs
            1:
                SetOpcode ( OPsidt )
                AddMs
            2:
                SetOpcode ( OPlgdt )
                AddMs
            3:
                SetOpcode ( OPlidt )
                AddMs
            4:
                SetOpcode ( OPsmsw )
                AddMw_Rv
            //5 : invalid
            6:
                SetOpcode ( OPlmsw )
                AddEw
            7:
                SetOpcode ( OPinvlpg )
                AddMb

procedure TX86Disassembler . DoGroup8:
    const
        RM8 : array [ 0 .. 7 ] of TOpCode = ( OPX_Group8 , OPX_Group8 , OPX_Group8 , OPX_Group8 , OPbt , OPbts , OPbtr , OPbtc )
    Assert ( Code [ CodeIdx ] = $BA , 'Not group 8' )

    DecodeModRM

    if ModRM . Index < 4 then:
        SetOpcode ( OPX_Group8 )
    else:
        SetOpcode ( RM8 [ ModRM . Index ] )
    AddEv
    AddIb

    if ModRM . Index in [ 5 .. 7 ] then:
        CheckLock

procedure TX86Disassembler . DoGroup9:
    Assert ( Code [ CodeIdx ] = $C7 , 'Not group 9' )

    DecodeModRM

    SetOpcode ( OPX_Group9 )
    case ModRM . Index of:
        1:
            DecodeSIMD ( [ soNone ] )
            if SimdOpcode = soNone then:
                if OperandSize = os64 then:
                    SetOpcode ( OPcmpxchg , OPSx_16b )
                    AddMdq
                else:
                    SetOpcode ( OPcmpxchg , OPSx_8b )
                    AddMq
                CheckLock
        6:
            if ModRM . Mode = 3 then:
                DecodeSIMD ( [ soNone ] )
                case SimdOpcode of:
                    soNone:
                        SetOpcode ( OPrdrand )
                        AddRv
                    so66:
                        SetOpcode ( OPrdrand )
                        AddRv
            else:
                DecodeSIMD ( [ soNone , so66 , soF3 ] )
                case SimdOpcode of:
                    soNone:
                        SetOpcode ( OPvmptrld )
                        AddMq
                    so66:
                        SetOpcode ( OPvmclear )
                        AddMq
                    soF3:
                        SetOpcode ( OPvmxon )
                        AddMq
        7:
            if ModRM . Mode = 3 then:
                DecodeSIMD ( [ soNone , soF3 ] )
                case SimdOpcode of:
                    soNone:
                        SetOpcode ( OPrdseed )
                        AddRv
                    so66:
                        SetOpcode ( OPrdseed )
                        AddRv
                    soF3:
                        SetOpcode ( OPrdpid )
                        AddRd_q
            else:
                DecodeSIMD ( [ soNone ] )
                case SimdOpcode of:
                    soNone:
                        SetOpcode ( OPvmptrst )
                        AddMq

procedure TX86Disassembler . DoGroup10:
    Assert ( Code [ CodeIdx ] = $B9 , 'Not group 10' )

    DecodeModRM

    SetOpcode ( OPud1 )
    AddGv
    AddEv

procedure TX86Disassembler . DoGroup11:
    Assert ( Code [ CodeIdx ] in [ $C6 , $C7 ] , 'Not group 11' )

    DecodeModRM

    SetOpcode ( OPX_Group11 )

    case ModRM . Index of:
        0:
            case Code [ CodeIdx ] of:
                $C6:
                    SetOpcode ( OPmov )
                    AddEb
                    AddIb
                $C7:
                    SetOpcode ( OPmov )
                    AddEv
                    AddIz
        7:
            if ( ModRm . Mode = 3 ) and ( ModRM . RM = 0 ) then:
                case Code [ CodeIdx ] of:
                    $C6:
                        SetOpcode ( OPxabort )
                        AddIb
                    $C7:
                        SetOpcode ( OPxbegin )
                        AddJz

procedure TX86Disassembler . DoGroup12:
    const
        OPC : array [ 0 .. 7 ] of TOpCode = ( OPX_Invalid , OPX_Invalid , OPpsrl , OPX_Invalid , OPpsra , OPX_Invalid , OPpsll , OPX_Invalid )
    Assert ( Code [ CodeIdx ] = $71 , 'Not group 12' )

    DecodeModRM

    DecodeSIMD ( [ soNone , so66 ] )
    if ( SimdOpcode in [ soNone , so66 ] ) and ( OPC [ ModRM . Index ] <> OPX_Invalid ) then:
        case SimdOpcode of:
            soNone:
                SetOpcode ( OPC [ ModRM . Index ] , OPSx_w )
                AddNq
                AddIb
            so66:
                SetOpcode ( OPC [ ModRM . Index ] , OPSx_w , True )
                AddHx
                AddUx
                AddIb
    else:
        SetOpcode ( OPX_Group12 )

procedure TX86Disassembler . DoGroup13:
    const
        OPC : array [ 0 .. 7 ] of TOpCode = ( OPX_Invalid , OPX_Invalid , OPpsrl , OPX_Invalid , OPpsra , OPX_Invalid , OPpsll , OPX_Invalid )
    Assert ( Code [ CodeIdx ] = $72 , 'Not group 13' )

    DecodeModRM

    DecodeSIMD ( [ soNone , so66 ] )
    if ( SimdOpcode in [ soNone , so66 ] ) and ( OPC [ ModRM . Index ] <> OPX_Invalid ) then:
        case SimdOpcode of:
            soNone:
                SetOpcode ( OPC [ ModRM . Index ] , OPSx_d )
                AddNq
                AddIb
            so66:
                SetOpcode ( OPC [ ModRM . Index ] , OPSx_d , True )
                AddHx
                AddUx
                AddIb
    else:
        SetOpcode ( OPX_Group12 )

procedure TX86Disassembler . DoGroup14:
    const
        OPC : array [ 0 .. 7 ] of TOpCode = ( OPX_Invalid , OPX_Invalid , OPpsrl , OPpsrl , OPX_Invalid , OPX_Invalid , OPpsll , OPpsll )
        OPS : array [ 0 .. 7 ] of TOpCodeSuffix = ( OPSnone , OPSnone , OPSx_q , OPSx_dq , OPSnone , OPSnone , OPSx_q , OPSx_dq )
    Assert ( Code [ CodeIdx ] = $73 , 'Not group 14' )

    DecodeModRM
    SetOpcode ( OPX_Group14 )

    if OPC [ ModRM . Index ] <> OPX_Invalid then:
        DecodeSIMD ( [ soNone , so66 ] )

        SetOpcode ( OPC [ ModRM . Index ] , OPS [ ModRM . Index ] )

        case SimdOpcode of:
            soNone:
                if ModRM . Index in [ 2 , 6 ] then:
                    SetOpcode ( OPC [ ModRM . Index ] , OPS [ ModRM . Index ] )
                    AddNq
                    AddIb
            so66:
                SetOpcode ( OPC [ ModRM . Index ] , OPS [ ModRM . Index ] , True )
                AddHx
                AddUx
                AddIb

procedure TX86Disassembler . DoGroup15:
    Assert ( Code [ CodeIdx ] = $AE , 'Not group 15' )

    DecodeModRM
    DecodeSIMD ( [ soNone , soF3 ] )

    SetOpcode ( OPX_Group15 )

    case SimdOpcode of:
        soNone:
            if ModRM . Mode = 3 then:
                case ModRM . Index of:
                    5:
                        SetOpcode ( OPlfence )
                    6:
                        SetOpcode ( OPmfence )
                    7:
                        SetOpcode ( OPsfence )
            else:
                //@@@ check rex -> xsave64
                case ModRM . Index of:
                    0:
                        SetOpcode ( OPfxsave )
                        AddModRM ( [ modMem ] , os4096 , regNone )
                    1:
                        SetOpcode ( OPfxrstor )
                        AddModRM ( [ modMem ] , os4096 , regNone )
                    2:
                        SetOpcode ( OPldmxcsr , OPSnone , True )
                        AddMd
                    3:
                        SetOpcode ( OPstmxcsr , OPSnone , True )
                        AddMd
                    4:
                        SetOpcode ( OPxsave )
                        AddModRM ( [ modMem ] , os4096 , regNone )
                    // the data is variable in size.
                    5:
                        SetOpcode ( OPxrstor )
                        AddModRM ( [ modMem ] , os4096 , regNone )
                    // the first 512 bytes are the same as fxsave
                    6:
                        SetOpcode ( OPxsaveopt )
                        AddModRM ( [ modMem ] , os4096 , regNone )
                    //
                    7:
                        SetOpcode ( OPclflush )
                        AddMb
        soF3:
            if ModRM . Mode = 3 then:
                case ModRM . Index of:
                    0:
                        SetOpcode ( OPrdfsbase )
                        AddRy
                    1:
                        SetOpcode ( OPrdgsbase )
                        AddRy
                    2:
                        SetOpcode ( OPwrfsbase )
                        AddRy
                    3:
                        SetOpcode ( OPwrgsbase )
                        AddRy

procedure TX86Disassembler . DoGroup16:
    const
        OPS : array [ 0 .. 3 ] of TOpCodeSuffix = ( OPSp_nta , OPSp_t0 , OPSp_t1 , OPSp_t2 )
    Assert ( Code [ CodeIdx ] = $18 , 'Not group 16' )

    DecodeModRM

    if ( ModRM . Mode <> 3 ) and ( ModRM . Index < 4 ) then:
        SetOpcode ( OPprefetch , OPS [ ModRM . Index ] )
        AddMb
    else:
        SetOpcode ( OPnop )

procedure TX86Disassembler . DoGroup17:
    Assert ( Code [ CodeIdx ] = $F3 , 'Not group 17' )

    DecodeModRM

    case ModRM . Index of:
        1:
            SetOpcode ( OPblsr )
        2:
            SetOpcode ( OPblsmsk )
        3:
            SetOpcode ( OPblsi )
        else:
            Exit
    CheckVex
    AddBy
    AddEy

procedure TX86Disassembler . DoGroupP:
    Assert ( Code [ CodeIdx ] = $0D , 'Not group P' )

    DecodeModRM

    if ( ModRM . Mode <> 3 ) and ( ModRM . Index < 2 ) then:
        if ModRM . Index = 0 then:
            SetOpcode ( OPprefetch )
        else:
            SetOpcode ( OPprefetch , OPSp_w )
        AddMb

procedure TX86Disassembler . Do2ByteOpcode:
    const
        OPC_5x : array [ 0 .. $F ] of TOpcode = ( OPX_Invalid , OPsqrt , OPrsqrt , OPrcp , OPand , OPandn , OPor , OPxor , OPadd , OPmul , OPX_Invalid , OPX_Invalid , OPsub , OPmin , OPdiv , OPmax )
        OPC_6x : array [ 0 .. $F ] of TOpCode = ( OPpunpcklbw , OPpunpcklwd , OPpunpckldq , OPpacksswb , OPpcmpgt , OPpcmpgt , OPpcmpgt , OPpackuswb , OPpunpckhbw , OPpunpckhwd , OPpunpckhdq , OPpackssdw , OPpunpcklqdq , OPpunpckhqdq , OPX_Invalid , OPX_Invalid )
        OPS_6x : array [ 0 .. $F ] of TOpCodeSuffix = ( OPSnone , OPSnone , OPSnone , OPSnone , OPSx_b , OPSx_w , OPSx_d , OPSnone , OPSnone , OPSnone , OPSnone , OPSnone , OPSnone , OPSnone , OPSnone , OPSnone )
        OPC_Dx : array [ 0 .. $F ] of TOpCode = ( OPX_Invalid , OPpsrl , OPpsrl , OPpsrl , OPpadd , OPpmull , OPX_Invalid , OPX_Invalid , OPpsubus , OPpsubus , OPpminu , OPpand , OPpaddus , OPpaddus , OPpmaxu , OPpandn )
        OPS_Dx : array [ 0 .. $F ] of TOpCodeSuffix = ( OPSnone , OPSx_w , OPSx_d , OPSx_q , OPSx_q , OPSx_w , OPSnone , OPSnone , OPSx_b , OPSx_w , OPSx_b , OPSnone , OPSx_b , OPSx_w , OPSx_b , OPSnone )
        OPC_Ex : array [ 0 .. $F ] of TOpCode = ( OPpavg , OPpsra , OPpsra , OPpavg , OPpmulhuw , OPpmulhw , OPX_Invalid , OPX_Invalid , OPpsubs , OPpsubs , OPpmins , OPpor , OPpadds , OPpadds , OPpmaxs , OPpxor )
        OPS_Ex : array [ 0 .. $F ] of TOpCodeSuffix = ( OPSx_b , OPSx_w , OPSx_d , OPSx_w , OPSnone , OPSnone , OPSnone , OPSnone , OPSx_b , OPSx_w , OPSx_w , OPSnone , OPSx_b , OPSx_w , OPSx_w , OPSnone )
        OPC_Fx : array [ 0 .. $F ] of TOpCode = ( OPX_Invalid , OPpsll , OPpsll , OPpsll , OPpmuludq , OPpmaddwd , OPpsadbw , OPX_Invalid , OPpsub , OPpsub , OPpsub , OPpsub , OPpadd , OPpadd , OPpadd , OPX_Invalid )
        OPS_Fx : array [ 0 .. $F ] of TOpCodeSuffix = ( OPSnone , OPSx_w , OPSx_d , OPSx_q , OPSnone , OPSnone , OPSnone , OPSnone , OPSx_b , OPSx_w , OPSx_d , OPSx_q , OPSx_b , OPSx_w , OPSx_d , OPSnone )
    var
        idx : Integer
        ValidSimd : TSimdOpcodes
    case Code [ CodeIdx ] of:
        $00:
            DoGroup6
        $01:
            DoGroup7
        $02:
            SetOpcode ( OPlar )
            AddGv
            AddEw
        $03:
            SetOpcode ( OPlsl )
            AddGv
            AddEw
        // $04: invalid
        $05:
            Check64
            SetOpcode ( OPsyscall )
        $06:
            SetOpcode ( OPclts )
        $07:
            Check64
            SetOpcode ( OPsysret )
        $08:
            SetOpcode ( OPinvd )
        $09:
            SetOpcode ( OPwbinvd )
        // $0A: invalid
        $0B:
            SetOpcode ( OPud2 )
        // $0C: invalid
        $0D:
            DoGroupP
        $0E:
            // AMD
            SetOpcode ( OPfemms )
        $0F:
            // AMD
            Do3DNow
        //---
        $10:
            DecodeSIMD
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPmovu , OPSx_ps , True )
                    AddVps
                    AddWps
                so66:
                    SetOpcode ( OPmovu , OPSx_pd , True )
                    AddVpd
                    AddWpd
                soF2:
                    DecodeModRM
                    if ModRM . Mode = 3 then:
                        SetOpcode ( OPmov , OPSx_sd , True )
                        AddVx
                        AddHx
                        AddWsd
                    else:
                        SetOpcode ( OPmov , OPSx_sd , True )
                        AddVx
                        AddWsd
                soF3:
                    DecodeModRM
                    if ModRM . Mode = 3 then:
                        SetOpcode ( OPmov , OPSx_ss , True )
                        AddVx
                        AddHx
                        AddWss
                    else:
                        SetOpcode ( OPmov , OPSx_ss , True )
                        AddVx
                        AddWss
        $11:
            DecodeSIMD
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPmovu , OPSx_ps , True )
                    AddWps
                    AddVps
                so66:
                    SetOpcode ( OPmovu , OPSx_pd , True )
                    AddWpd
                    AddVpd
                soF2:
                    DecodeModRM
                    if ModRM . Mode = 3 then:
                        SetOpcode ( OPmov , OPSx_sd , True )
                        AddWsd
                        AddHx
                        AddVsd
                    else:
                        SetOpcode ( OPmov , OPSx_sd , True )
                        AddWsd
                        AddVsd
                soF3:
                    DecodeModRM
                    if ModRM . Mode = 3 then:
                        SetOpcode ( OPmov , OPSx_ss , True )
                        AddWss
                        AddHx
                        AddVss
                    else:
                        SetOpcode ( OPmov , OPSx_ss , True )
                        AddWss
                        AddVss
        $12:
            DecodeSIMD
            case SimdOpcode of:
                soNone:
                    DecodeModRM
                    if ModRM . Mode = 3 then:
                        SetOpcode ( OPmovhlps , OPSnone , True )
                        AddVq
                        AddHq
                        AddUq
                    else:
                        SetOpcode ( OPmovl , OPSx_ps , True )
                        AddVq
                        AddHq
                        AddMq
                so66:
                    SetOpcode ( OPmovl , OPSx_pd , True )
                    AddVq
                    AddHq
                    AddMq
                soF2:
                    SetOpcode ( OPmovddup , OPSnone , True )
                    AddVx
                    AddWx
                soF3:
                    SetOpcode ( OPmovsldup , OPSnone , True )
                    AddVx
                    AddWx
        $13:
            DecodeSIMD ( [ soNone , so66 ] )
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPmovl , OPSx_ps , True )
                    AddMq
                    AddVps
                so66:
                    SetOpcode ( OPmovl , OPSx_pd , True )
                    AddMq
                    AddVsd
        $14:
            DecodeSIMD ( [ soNone , so66 ] )
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPunpckl , OPSx_ps , True )
                    AddVx
                    AddHx
                    AddWx
                so66:
                    SetOpcode ( OPunpckl , OPSx_pd , True )
                    AddVx
                    AddHx
                    AddWx
        $15:
            DecodeSIMD ( [ soNone , so66 ] )
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPunpckh , OPSx_ps , True )
                    AddVx
                    AddHx
                    AddWx
                so66:
                    SetOpcode ( OPunpckh , OPSx_pd , True )
                    AddVx
                    AddHx
                    AddWx
        $16:
            DecodeSIMD ( [ soNone , so66 , soF3 ] )
            case SimdOpcode of:
                soNone:
                    DecodeModRM
                    if ModRM . Mode = 3 then:
                        SetOpcode ( OPmovlh , OPSx_ps , True )
                        AddVdq
                        AddHq
                        AddUq
                    else:
                        SetOpcode ( OPmovh , OPSx_ps , True )
                        AddVdq
                        AddHq
                        AddMq
                so66:
                    SetOpcode ( OPmovh , OPSx_pd , True )
                    AddVdq
                    AddHq
                    AddMq
                soF3:
                    SetOpcode ( OPmovshdup , OPSnone , True )
                    AddVx
                    AddWx
        $17:
            DecodeSIMD ( [ soNone , so66 ] )
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPmovh , OPSx_ps , True )
                    AddMq
                    AddVq
                so66:
                    SetOpcode ( OPmovh , OPSx_pd , True )
                    AddMq
                    AddVq
        $18:
            DoGroup16
        $19:
            SetOpcode ( OPnop )
            AddEv
        $1A:
            DecodeSIMD
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPbndldx )
                    AddModReg ( regBounds , os128 )
                    AddModRM ( [ modMem ] , os128 , regBounds )
                so66:
                    SetOpcode ( OPbndmov )
                    AddModReg ( regBounds , os128 )
                    AddModRM ( [ modReg , modMem ] , os128 , regBounds )
                soF2:
                    SetOpcode ( OPbndcu )
                    AddModReg ( regBounds , os128 )
                    AddModRM ( [ modReg , modMem ] , os128 , regBounds )
                soF3:
                    SetOpcode ( OPbndcl )
                    AddModReg ( regBounds , os128 )
                    AddModRM ( [ modReg , modMem ] , os128 , regBounds )
        $1B:
            DecodeSIMD
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPbndstx )
                    AddModRM ( [ modMem ] , os128 , regBounds )
                    AddModReg ( regBounds , os128 )
                so66:
                    SetOpcode ( OPbndmov )
                    AddModRM ( [ modReg , modMem ] , os128 , regBounds )
                    AddModReg ( regBounds , os128 )
                soF2:
                    SetOpcode ( OPbndmk )
                    AddModReg ( regBounds , os128 )
                    AddModRM ( [ modMem ] , os128 , regBounds )
                soF3:
                    SetOpcode ( OPbndcn )
                    AddModReg ( regBounds , os128 )
                    AddModRM ( [ modReg , modMem ] , os128 , regBounds )
        $1C .. $1D:
            SetOpcode ( OPnop )
            AddEv
        $1E:
            DecodeSIMD ( [ soNone , soF3 ] )
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPNop )
                    AddEv
                soF3:
                    SetOpcode ( OPrdss , OPSx_p )
                    AddRy
        $1F:
            SetOpcode ( OPnop )
            AddEv
        //---
        $20:
            SetOpcode ( OPmov )
            AddRd
            AddCd
        $21:
            SetOpcode ( OPmov )
            AddRd
            AddDd
        $22:
            SetOpcode ( OPmov )
            AddCd
            AddRd
        $23:
            SetOpcode ( OPmov )
            AddDd
            AddRd
        // $24..$27: OPX_Invalid
        $28:
            DecodeSIMD ( [ soNone , so66 ] )
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPmova , OPSx_ps , True )
                    AddVps
                    AddWps
                so66:
                    SetOpcode ( OPmova , OPSx_pd , True )
                    AddVpd
                    AddWpd
        $29:
            DecodeSIMD ( [ soNone , so66 ] )
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPmova , OPSx_ps , True )
                    AddWps
                    AddVps
                so66:
                    SetOpcode ( OPmova , OPSx_pd , True )
                    AddWpd
                    AddVpd
        $2A:
            DecodeSIMD
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPcvtpi2 , OPSx_ps )
                    AddVps
                    AddQpi
                so66:
                    SetOpcode ( OPcvtpi2 , OPSx_pd )
                    AddVpd
                    AddQpi
                soF2:
                    SetOpcode ( OPcvtsi2 , OPSx_sd , True )
                    AddVsd
                    AddHsd
                    AddEy
                soF3:
                    SetOpcode ( OPcvtsi2 , OPSx_ss , True )
                    AddVss
                    AddHss
                    AddEy
        $2B:
            DecodeSIMD ( [ soNone , so66 , soF2 , soF3 ] )
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPmovnt , OPSx_ps , True )
                    AddMps
                    AddVps
                so66:
                    SetOpcode ( OPmovnt , OPSx_pd , True )
                    AddMpd
                    AddVpd
                soF2:
                    SetOpcode ( OPmovnt , OPSx_sd , True )
                    AddMpd
                    AddVpd
                soF3:
                    SetOpcode ( OPmovnt , OPSx_ss , True )
                    AddMpd
                    AddVpd
        $2C:
            DecodeSIMD
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPcvttps2 , OPSx_pi )
                    AddPpi
                    AddWps
                so66:
                    SetOpcode ( OPcvttpd2 , OPSx_pi )
                    AddPpi
                    AddWpd
                soF2:
                    SetOpcode ( OPcvttsd2 , OPSx_si , True )
                    AddGy
                    AddWsd
                soF3:
                    SetOpcode ( OPcvttss2 , OPSx_si , True )
                    AddGy
                    AddWss
        $2D:
            DecodeSIMD
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPcvtps2 , OPSx_pi )
                    AddPpi
                    AddWps
                so66:
                    SetOpcode ( OPcvtpd2 , OPSx_pi )
                    AddPpi
                    AddWpd
                soF2:
                    SetOpcode ( OPcvtsd2 , OPSx_si , True )
                    AddGy
                    AddWsd
                soF3:
                    SetOpcode ( OPcvtss2 , OPSx_si , True )
                    AddGy
                    AddWss
        $2E:
            DecodeSIMD ( [ soNone , so66 ] )
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPucomi , OPSx_ss , True )
                    AddVss
                    AddWss
                so66:
                    SetOpcode ( OPucomi , OPSx_sd , True )
                    AddVsd
                    AddWsd
        $2F:
            DecodeSIMD ( [ soNone , so66 ] )
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPcomi , OPSx_ss , True )
                    AddVss
                    AddWss
                so66:
                    SetOpcode ( OPcomi , OPSx_sd , True )
                    AddVsd
                    AddWsd
        //---
        $30:
            SetOpcode ( OPwrmsr )
        $31:
            SetOpcode ( OPrdtsc )
        $32:
            SetOpcode ( OPrdmsr )
        $33:
            SetOpcode ( OPrdpmc )
        $34:
            SetOpcode ( OPsysenter )
        $35:
            SetOpcode ( OPsysexit )
        // $36: OPX_Invalid
        $37:
            SetOpcode ( OPgetsec )
        $38:
            Inc ( CodeIdx )
            Inc ( ModRMIdx )
            Do3ByteOpcode38
        // $39: OPX_Invalid
        $3A:
            Inc ( CodeIdx )
            Inc ( ModRMIdx )
            Do3ByteOpcode3A
        // $3B..$3F: OPX_Invalid
        //---
        $40 .. $4F:
            SetOpcode ( OPcmov__ , StdCond ( Code [ CodeIdx ] ) )
            AddGv
            AddEv
        //---
        $50:
            DecodeSIMD ( [ soNone , so66 ] )
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPmovmsk , OPSx_ps , True )
                    AddGy
                    AddUps
                so66:
                    SetOpcode ( OPmovmsk , OPSx_pd , True )
                    AddGy
                    AddUpd
        $51 .. $53:
            case Code [ CodeIdx ] of:
                $52:
                    ValidSimd := [ soNone , soF3 ]
                $53:
                    ValidSimd := [ soNone , soF3 ]
                else:
                    ValidSimd := [ soNone , so66 , soF2 , soF3 ]
            DecodeSIMD ( ValidSimd )

            if SimdOpcode in ValidSimd then:
                case SimdOpcode of:
                    soNone:
                        SetOpcode ( OPC_5x [ Code [ CodeIdx ] and $F ] , OPSx_ps , True )
                        AddVps
                        AddWps
                    so66:
                        SetOpcode ( OPC_5x [ Code [ CodeIdx ] and $F ] , OPSx_pd , True )
                        AddVpd
                        AddWpd
                    soF2:
                        SetOpcode ( OPC_5x [ Code [ CodeIdx ] and $F ] , OPSx_sd , True )
                        AddVsd
                        AddHsd
                        AddWsd
                    soF3:
                        SetOpcode ( OPC_5x [ Code [ CodeIdx ] and $F ] , OPSx_ss , True )
                        AddVss
                        AddHss
                        AddWss
        $54 .. $59 , $5C .. $5F:
            case Code [ CodeIdx ] of:
                $54:
                    ValidSimd := [ soNone , so66 ]
                $55:
                    ValidSimd := [ soNone , so66 ]
                $56:
                    ValidSimd := [ soNone , so66 ]
                $57:
                    ValidSimd := [ soNone , so66 ]
                else:
                    ValidSimd := [ soNone , so66 , soF2 , soF3 ]
            DecodeSIMD ( ValidSimd )

            if SimdOpcode in ValidSimd then:
                case SimdOpcode of:
                    soNone:
                        SetOpcode ( OPC_5x [ Code [ CodeIdx ] and $F ] , OPSx_ps , True )
                        AddVps
                        AddHps
                        AddWps
                    so66:
                        SetOpcode ( OPC_5x [ Code [ CodeIdx ] and $F ] , OPSx_pd , True )
                        AddVpd
                        AddHpd
                        AddWpd
                    soF2:
                        SetOpcode ( OPC_5x [ Code [ CodeIdx ] and $F ] , OPSx_sd , True )
                        AddVsd
                        AddHsd
                        AddWsd
                    soF3:
                        SetOpcode ( OPC_5x [ Code [ CodeIdx ] and $F ] , OPSx_ss , True )
                        AddVss
                        AddHss
                        AddWss
        $5A:
            DecodeSIMD
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPcvtps2 , OPSx_pd , True )
                    AddVpd
                    AddWps
                so66:
                    SetOpcode ( OPcvtpd2 , OPSx_ps , True )
                    AddVps
                    AddWpd
                soF2:
                    SetOpcode ( OPcvtsd2 , OPSx_ss , True )
                    AddVss
                    AddHx
                    AddWsd
                soF3:
                    SetOpcode ( OPcvtss2 , OPSx_sd , True )
                    AddVsd
                    AddHx
                    AddWss
        $5B:
            DecodeSIMD ( [ soNone , so66 , soF3 ] )
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPcvtdq2 , OPSx_ps , True )
                    AddVps
                    AddWdq
                so66:
                    SetOpcode ( OPcvtps2 , OPSx_dq , True )
                    AddVdq
                    AddWps
                soF3:
                    SetOpcode ( OPcvttps2 , OPSx_dq , True )
                    AddVdq
                    AddWps
        // $5C..$5F: see $54
        //---
        $60 .. $6B:
            idx := Code [ CodeIdx ] and $F
            DecodeSIMD ( [ soNone , so66 ] )
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPC_6x [ idx ] , OPS_6x [ idx ] )
                    AddPq
                    AddQd
                so66:
                    SetOpcode ( OPC_6x [ idx ] , OPS_6x [ idx ] , True )
                    AddVx
                    AddHx
                    AddWx
        $6C .. $6D:
            idx := Code [ CodeIdx ] and $F
            DecodeSIMD ( [ so66 ] )
            if SimdOpcode = so66 then:
                SetOpcode ( OPC_6x [ idx ] , OPS_6x [ idx ] , True )
                AddVx
                AddHx
                AddWx
        $6E:
            DecodeSIMD ( [ soNone , so66 ] )
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPmov , OPS_d_q )
                    AddPd
                    AddEy
                so66:
                    SetOpcode ( OPmov , OPS_d_q , True )
                    AddVy
                    AddEy
        $6F:
            DecodeSIMD
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPmov , OPSx_q )
                    AddPq
                    AddQq
                so66:
                    SetOpcode ( OPmov , OPS_Wxx ( OPSx_dqa , OPSx_dqa32 , OPSx_dqa64 ) , True )
                    AddVx
                    AddWx
                soF2:
                    SetOpcode ( OPmov , OPS_Wxx ( OPSx_dqu , OPSx_dqu8 , OPSx_dqu16 ) , True )
                    AddVx
                    AddWx
                soF3:
                    SetOpcode ( OPmov , OPS_Wxx ( OPSx_dqu , OPSx_dqu32 , OPSx_dqu64 ) , True )
                    AddVx
                    AddWx
        //---
        $70:
            DecodeSIMD
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPpshuf , OPSx_w )
                    AddPq
                    AddQq
                    AddIb
                so66:
                    SetOpcode ( OPpshuf , OPSx_d , True )
                    AddVx
                    AddWx
                    AddIb
                soF2:
                    SetOpcode ( OPpshuf , OPSx_lw , True )
                    AddVx
                    AddWx
                    AddIb
                soF3:
                    SetOpcode ( OPpshuf , OPSx_hw , True )
                    AddVx
                    AddWx
                    AddIb
        $71:
            DoGroup12
        $72:
            DoGroup13
        $73:
            DoGroup14
        $74:
            DecodeSIMD ( [ soNone , so66 ] )
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPpcmpeq , OPSx_b )
                    AddPq
                    AddQq
                so66:
                    SetOpcode ( OPpcmpeq , OPSx_b , True )
                    AddVx
                    AddHx
                    AddWx
        $75:
            DecodeSIMD ( [ soNone , so66 ] )
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPpcmpeq , OPSx_w )
                    AddPq
                    AddQq
                so66:
                    SetOpcode ( OPpcmpeq , OPSx_w , True )
                    AddVx
                    AddHx
                    AddWx
        $76:
            DecodeSIMD ( [ soNone , so66 ] )
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPpcmpeq , OPSx_d )
                    AddPq
                    AddQq
                so66:
                    SetOpcode ( OPpcmpeq , OPSx_d , True )
                    AddVx
                    AddHx
                    AddWx
        $77:
            DecodeSIMD ( [ soNone ] )
            if SimdOpcode = soNone then:
                if flagVex in Flags then:
                    Exclude ( Flags , flagModRM )
                    if Vex . VectorLength = os128 then:
                        SetOpcode ( OPvzeroupper )
                    else:
                        SetOpcode ( OPvzeroall )
                else:
                    SetOpcode ( OPemms )
        $78:
            DecodeSIMD ( [ soNone , so66 , soF2 ] )
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPvmread )
                    AddEy
                    AddGy
                so66:
                    DecodeModRM
                    if ModRM . Index = 0 then:
                        SetOpcode ( OPextrq )
                        AddUdq
                        AddIb
                        AddIb
                soF2:
                    SetOpcode ( OPinsert , OPSx_q )
                    AddVq
                    AddUdq
                    AddIb
                    AddIb
        $79:
            DecodeSIMD ( [ soNone , so66 , soF2 ] )
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPvmwrite )
                    AddGy
                    AddEy
                so66:
                    SetOpcode ( OPextrq )
                    AddVq
                    AddUdq
                soF2:
                    SetOpcode ( OPinsert , OPSx_q )
                    AddVq
                    AddUdq
        // $7A..$7B: OPX_Invalid
        $7C:
            DecodeSIMD ( [ so66 , soF2 ] )
            case SimdOpcode of:
                so66:
                    SetOpcode ( OPhadd , OPSx_pd , True )
                    AddVpd
                    AddHpd
                    AddWpd
                soF2:
                    SetOpcode ( OPhadd , OPSx_ps , True )
                    AddVps
                    AddHps
                    AddWps
        $7D:
            DecodeSIMD ( [ so66 , soF2 ] )
            case SimdOpcode of:
                so66:
                    SetOpcode ( OPsub , OPSx_pd , True )
                    AddVpd
                    AddHpd
                    AddWpd
                soF2:
                    SetOpcode ( OPsub , OPSx_ps , True )
                    AddVps
                    AddHps
                    AddWps
        $7E:
            DecodeSIMD ( [ soNone , so66 , soF3 ] )
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPmov , OPS_d_q )
                    AddEy
                    AddPy
                so66:
                    SetOpcode ( OPmov , OPS_d_q , True )
                    AddEy
                    AddVy
                soF3:
                    SetOpcode ( OPmov , OPSx_q , True )
                    AddVq
                    AddWq
        $7F:
            DecodeSIMD
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPmov , OPSx_q )
                    AddQq
                    AddPq
                so66:
                    SetOpcode ( OPmov , OPS_Wxx ( OPSx_dqa , OPSx_dqa32 , OPSx_dqa64 ) , True )
                    AddWx
                    AddVx
                soF2:
                    SetOpcode ( OPmov , OPS_Wxx ( OPSx_dqu , OPSx_dqu8 , OPSx_dqu16 ) , True )
                    AddWx
                    AddVx
                soF3:
                    SetOpcode ( OPmov , OPS_Wxx ( OPSx_dqu , OPSx_dqu32 , OPSx_dqu64 ) , True )
                    AddWx
                    AddVx
        //---
        $80 .. $8F:
            Force64
            SetOpcode ( OPj__ , StdCond ( Code [ CodeIdx ] ) )
            AddJz
        //---
        $90 .. $9F:
            SetOpcode ( OPset__ , StdCond ( Code [ CodeIdx ] ) )
            AddEb
        //---
        $A0:
            Default64
            SetOpcode ( OPpush )
            AddReg ( regSegment , MODE_SIZE [ ProcessMode ] , REG_FS )
        $A1:
            Default64
            SetOpcode ( OPpop )
            AddReg ( regSegment , MODE_SIZE [ ProcessMode ] , REG_FS )
        $A2:
            SetOpcode ( OPcpuid )
        $A3:
            SetOpcode ( OPbt )
            AddEv
            AddGv
        $A4:
            SetOpcode ( OPshl , OPSx_d )
            AddEv
            AddGv
            AddIb
        $A5:
            SetOpcode ( OPshl , OPSx_d )
            AddEv
            AddGv
            AddReg ( regGeneral , os8 , REG_C )
        // $A6..$A7: OPX_Invalid
        $A8:
            Default64
            SetOpcode ( OPpush )
            AddReg ( regSegment , MODE_SIZE [ ProcessMode ] , REG_GS )
        $A9:
            Default64
            SetOpcode ( OPpop )
            AddReg ( regSegment , MODE_SIZE [ ProcessMode ] , REG_GS )
        $AA:
            SetOpcode ( OPrsm )
        $AB:
            SetOpcode ( OPbts )
            AddEv
            AddGv
        $AC:
            SetOpcode ( OPshr , OPSx_d )
            AddEv
            AddGv
            AddIb
        $AD:
            SetOpcode ( OPshl , OPSx_d )
            AddEv
            AddGv
            AddReg ( regGeneral , os8 , REG_C )
        $AE:
            DoGroup15
        $AF:
            SetOpcode ( OPimul )
            AddGv
            AddEv
        //---
        $B0:
            SetOpcode ( OPcmpxchg )
            AddEb
            AddGb
            CheckLock
        $B1:
            SetOpcode ( OPcmpxchg )
            AddEv
            AddGv
            CheckLock
        $B2:
            SetOpcode ( OPlss )
            AddGv
            AddMp
        $B3:
            SetOpcode ( OPbtr )
            AddEv
            AddGv
        $B4:
            SetOpcode ( OPlfs )
            AddGv
            AddMp
        $B5:
            SetOpcode ( OPlgs )
            AddGv
            AddMp
        $B6:
            SetOpcode ( OPmovzx )
            AddGv
            AddEb
        $B7:
            SetOpcode ( Opmovzx )
            AddGv
            AddEw
        $B8:
            DecodeSIMD ( [ soNone , soF3 ] , True )
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPjmpe )
                    AddIz
                // Itanium SDM, volume 4, page 256.
                soF3:
                    SetOpcode ( OPpopcnt )
                    AddGv
                    AddEv
        $B9:
            DoGroup10
        $BA:
            DoGroup8
        $BB:
            SetOpcode ( OPbtc )
            AddEv
            AddGv
        $BC:
            DecodeSIMD ( [ soNone , soF3 ] , True )
            case SimdOpcode of:
                soNone , so66:
                    SetOpcode ( OPbsf )
                    AddGv
                    AddEv
                soF3:
                    SetOpcode ( OPtzcnt )
                    AddGv
                    AddEv
        $BD:
            DecodeSIMD ( [ soNone , soF3 ] , True )
            case SimdOpcode of:
                soNone , so66:
                    SetOpcode ( OPbsr )
                    AddGv
                    AddEv
                soF3:
                    SetOpcode ( OPlzcnt )
                    AddGv
                    AddEv
        $BE:
            SetOpcode ( OPmovsx )
            AddGv
            AddEb
        $BF:
            SetOpcode ( OPmovsx )
            AddGv
            AddEw
        //---
        $C0:
            DecodeSIMD ( [ soNone ] )
            if SimdOpcode = soNone then:
                SetOpcode ( OPxadd )
                AddEb
                AddGb
                CheckLock
        $C1:
            DecodeSIMD ( [ soNone ] )
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPxadd )
                    AddEv
                    AddGv
                    CheckLock
                so66:
                    SetOpcode ( OPxadd )
                    AddEw
                    AddGw
                    CheckLock
        $C2:
            DecodeSIMD
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPcmp , OPSx_ps , True )
                    AddVps
                    AddHps
                    AddWps
                    AddIb
                so66:
                    SetOpcode ( OPcmp , OPSx_pd , True )
                    AddVpd
                    AddHpd
                    AddWpd
                    AddIb
                soF2:
                    SetOpcode ( OPcmp , OPSx_sd , True )
                    AddVsd
                    AddHsd
                    AddWsd
                    AddIb
                soF3:
                    SetOpcode ( OPcmp , OPSx_ss , True )
                    AddVss
                    AddHss
                    AddWss
                    AddIb
        $C3:
            DecodeSIMD ( [ soNone ] )
            if SimdOpcode = soNone then:
                SetOpcode ( OPmovnt , OPSx_i )
                AddMy
                AddGy
        $C4:
            DecodeSIMD ( [ soNone , so66 ] )
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPpinsr , OPSx_w )
                    AddPq
                    AddRy_Mw
                    AddIb
                so66:
                    SetOpcode ( OPpinsr , OPSx_w , True )
                    AddVdq
                    AddHx
                    AddRy_Mw
                    AddIb
        $C5:
            DecodeSIMD ( [ soNone , so66 ] )
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPpextr , OPSx_w )
                    AddGd
                    AddNq
                    AddIb
                so66:
                    SetOpcode ( OPpextr , OPSx_w , True )
                    AddGd
                    AddUdq
                    AddIb
        $C6:
            DecodeSIMD ( [ soNone , so66 ] )
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPshuf , OPSx_ps , True )
                    AddVps
                    AddHps
                    AddWps
                    AddIb
                so66:
                    SetOpcode ( OPshuf , OPSx_pd , True )
                    AddVpd
                    AddHpd
                    AddWpd
                    AddIb
        $C7:
            DoGroup9
        $C8 .. $CF:
            SetOpcode ( OPbswap )
            AddOpcReg ( regGeneral , OperandSize , Code [ CodeIdx ] and $07 )
        //---
        $D0:
            DecodeSIMD ( [ so66 , soF2 ] )
            case SimdOpcode of:
                so66:
                    SetOpcode ( OPaddsub , OPSx_pd , True )
                    AddVpd
                    AddHpd
                    AddWpd
                soF2:
                    SetOpcode ( OPaddsub , OPSx_ps , True )
                    AddVps
                    AddHps
                    AddWps
        $D1 .. $D5 , $D8 .. $DF:
            idx := Code [ CodeIdx ] and $F
            DecodeSIMD ( [ soNone , so66 ] )
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPC_Dx [ idx ] , OPS_Dx [ idx ] )
                    AddPq
                    AddQq
                so66:
                    SetOpcode ( OPC_Dx [ idx ] , OPS_Dx [ idx ] , True )
                    AddVx
                    AddHx
                    AddWx
        $D6:
            DecodeSIMD ( [ so66 , soF2 , soF3 ] )
            case SimdOpcode of:
                so66:
                    SetOpcode ( OPmov , OPSx_q , True )
                    AddWq
                    AddVq
                soF2:
                    SetOpcode ( OPmovdq2q )
                    AddPq
                    AddUq
                soF3:
                    SetOpcode ( OPmovq2dq )
                    AddVdq
                    AddNq
        $D7:
            DecodeSIMD ( [ soNone , so66 ] )
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPpmovmskb )
                    AddGd
                    AddNq
                so66:
                    SetOpcode ( OPpmovmskb , OPSnone , True )
                    AddGd
                    AddUx
        // $D8..$DF: see $D1
        //---
        $E0 .. $E5 , $E8 .. $EF:
            idx := Code [ CodeIdx ] and $F
            DecodeSIMD ( [ soNone , so66 ] )
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPC_Ex [ idx ] , OPS_Ex [ idx ] )
                    AddPq
                    AddQq
                so66:
                    SetOpcode ( OPC_Ex [ idx ] , OPS_Ex [ idx ] , True )
                    AddVx
                    AddHx
                    AddWx
        $E6:
            DecodeSIMD ( [ so66 , soF2 , soF3 ] )
            case SimdOpcode of:
                so66:
                    SetOpcode ( OPcvttpd2 , OPSx_dq , True )
                    AddVx
                    AddWpd
                soF2:
                    SetOpcode ( OPcvtpd2 , OPSx_dq , True )
                    AddVx
                    AddWpd
                soF3:
                    SetOpcode ( OPcvtdq2 , OPSx_pd , True )
                    AddVx
                    AddWpd
        $E7:
            DecodeSIMD ( [ soNone , so66 ] )
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPmovnt , OPSx_q )
                    AddMq
                    AddPq
                so66:
                    SetOpcode ( OPmovnt , OPSx_dq , True )
                    AddMx
                    AddVx
        // $E8..$EF: see $E0
        $F0:
            DecodeSIMD ( [ soF2 ] )
            if SimdOpcode = soF2 then:
                SetOpcode ( OPlddqu , OPSnone , True )
                AddVx
                AddMx
        $F1 .. $F6 , $F8 .. $FE:
            idx := Code [ CodeIdx ] and $F
            DecodeSIMD ( [ soNone , so66 ] )
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPC_Fx [ idx ] , OPS_Fx [ idx ] )
                    AddPq
                    AddQq
                so66:
                    SetOpcode ( OPC_Fx [ idx ] , OPS_Fx [ idx ] , True )
                    AddVx
                    AddHx
                    AddWx
        $F7:
            DecodeSIMD ( [ soNone , so66 ] )
            case SimdOpcode of:
                soNone:
                    SetOpcode ( OPmaskmov , OPSx_q )
                    AddPq
                    AddNq
                so66:
                    SetOpcode ( OPmaskmov , OPSx_dqu , True )
                    AddVdq
                    AddUdq
        // $F8..$FE: see $F1
        $FF:
            SetOpcode ( OPud1 )

    if not HasOpcode then:
        SetOpcode ( OPX_Invalid )

procedure TX86Disassembler . Do3ByteOpcode38:
    if Code [ CodeIdx ] = $F3 then:
        DoGroup17
        Exit

    DecodeSIMD ( [ ] , Code [ CodeIdx ] in [ $F0 , $F1 ] )
    case SimdOpcode of:
        soNone:
            case Code [ CodeIdx ] of:
                $00:
                    SetOpcode ( OPpshuf , OPSx_b )
                    AddPq
                    AddQq
                $01:
                    SetOpcode ( OPphadd , OPSx_w )
                    AddPq
                    AddQq
                $02:
                    SetOpcode ( OPphadd , OPSx_d )
                    AddPq
                    AddQq
                $03:
                    SetOpcode ( OPphaddsw )
                    AddPq
                    AddQq
                $04:
                    SetOpcode ( OPpmaddubsw )
                    AddPq
                    AddQq
                $05:
                    SetOpcode ( OPphsub , OPSx_w )
                    AddPq
                    AddQq
                $06:
                    SetOpcode ( OPphsub , OPSx_d )
                    AddPq
                    AddQq
                $07:
                    SetOpcode ( OPphsubsw )
                    AddPq
                    AddQq
                $08:
                    SetOpcode ( OPpsign , OPSx_b )
                    AddPq
                    AddQq
                $09:
                    SetOpcode ( OPpsign , OPSx_w )
                    AddPq
                    AddQq
                $0A:
                    SetOpcode ( OPpsign , OPSx_d )
                    AddPq
                    AddQq
                $0B:
                    SetOpcode ( OPpmulhrsw )
                    AddPq
                    AddQq
                $1C:
                    SetOpcode ( OPpabs , OPSx_b )
                    AddPq
                    AddQq
                $1D:
                    SetOpcode ( OPpabs , OPSx_w )
                    AddPq
                    AddQq
                $1E:
                    SetOpcode ( OPpabs , OPSx_d )
                    AddPq
                    AddQq
                $C8:
                    SetOpcode ( OPsha1nexte )
                    AddVdq
                    AddWdq
                $C9:
                    SetOpcode ( OPsha1msg1 )
                    AddVdq
                    AddWdq
                $CA:
                    SetOpcode ( OPsha1msg2 )
                    AddVdq
                    AddWdq
                $CB:
                    SetOpcode ( OPsha256rnds2 )
                    AddVdq
                    AddWdq
                $CC:
                    SetOpcode ( OPsha256msg1 )
                    AddVdq
                    AddWdq
                $CD:
                    SetOpcode ( OPsha256msg2 )
                    AddVdq
                    AddWdq
                $F0:
                    SetOpcode ( OPmov , OPSc_be )
                    AddGy
                    AddMy
                $F1:
                    SetOpcode ( OPmov , OPSc_be )
                    AddMy
                    AddGy
                $F2:
                    SetOpcode ( OPandn )
                    AddGy
                    AddBy
                    AddEy
                    CheckVex
                $F5:
                    SetOpcode ( OPbzhi )
                    AddGy
                    AddEy
                    AddBy
                    CheckVex
                $F7:
                    SetOpcode ( OPbextr )
                    AddGy
                    AddEy
                    AddBy
                    CheckVex
        so66:
            case Code [ CodeIdx ] of:
                $00:
                    SetOpcode ( OPpshuf , OPSx_b , True )
                    AddVx
                    AddHx
                    AddWx
                $01:
                    SetOpcode ( OPphadd , OPSx_w , True )
                    AddVx
                    AddHx
                    AddWx
                $02:
                    SetOpcode ( OPphadd , OPSx_d , True )
                    AddVx
                    AddHx
                    AddWx
                $03:
                    SetOpcode ( OPphaddsw , OPSnone , True )
                    AddVx
                    AddHx
                    AddWx
                $04:
                    SetOpcode ( OPpmaddubsw , OPSnone , True )
                    AddVx
                    AddHx
                    AddWx
                $05:
                    SetOpcode ( OPphsub , OPSx_w , True )
                    AddVx
                    AddHx
                    AddWx
                $06:
                    SetOpcode ( OPphsub , OPSx_d , True )
                    AddVx
                    AddHx
                    AddWx
                $07:
                    SetOpcode ( OPphsubsw , OPSnone , True )
                    AddVx
                    AddHx
                    AddWx
                $08:
                    SetOpcode ( OPpsign , OPSx_b , True )
                    AddVx
                    AddHx
                    AddWx
                $09:
                    SetOpcode ( OPpsign , OPSx_w , True )
                    AddVx
                    AddHx
                    AddWx
                $0A:
                    SetOpcode ( OPpsign , OPSx_d , True )
                    AddVx
                    AddHx
                    AddWx
                $0B:
                    SetOpcode ( OPpmulhrsw , OPSnone , True )
                    AddVx
                    AddHx
                    AddWx
                $0C:
                    SetOpcode ( OPvpermil , OPSx_ps )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $0D:
                    SetOpcode ( OPvpermil , OPSx_pd )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $0E:
                    SetOpcode ( OPvtest , OPSx_ps )
                    AddVx
                    AddWx
                    CheckVex
                $0F:
                    SetOpcode ( OPvtest , OPSx_pd )
                    AddVx
                    AddWx
                    CheckVex
                $10:
                    SetOpcode ( OPpblendvb )
                    AddVdq
                    AddWdq
                $13:
                    SetOpcode ( OPvcvtph2ps )
                    AddVx
                    AddUx_Mq
                    CheckVex
                $14:
                    SetOpcode ( OPblendv , OPSx_ps )
                    AddVdq
                    AddWdq
                    AddReg ( regXmm , os128 , 0 )
                $15:
                    SetOpcode ( OPblendv , OPSx_pd )
                    AddVdq
                    AddWdq
                    AddReg ( regXmm , os128 , 0 )
                $16:
                    SetOpcode ( OPvperm , OPSx_ps )
                    AddVqq
                    AddHqq
                    AddWqq
                    CheckVex
                $17:
                    SetOpcode ( OPptest , OPSnone , True )
                    AddVx
                    AddWx
                $18:
                    SetOpcode ( OPvbroadcast , OPSx_ss )
                    AddVx
                    AddWd
                    CheckVex
                $19:
                    SetOpcode ( OPvbroadcast , OPSx_sd )
                    AddVqq
                    AddWq
                    CheckVex
                $1A:
                    SetOpcode ( OPvbroadcast , OPSx_f128 )
                    AddVqq
                    AddMdq
                    CheckVex
                $1C:
                    SetOpcode ( OPpabs , OPSx_b , True )
                    AddVx
                    AddWx
                $1D:
                    SetOpcode ( OPpabs , OPSx_w , True )
                    AddVx
                    AddWx
                $1E:
                    SetOpcode ( OPpabs , OPSx_d , True )
                    AddVx
                    AddWx
                $20:
                    SetOpcode ( OPpmovsx , OPSv_bw , True )
                    AddVx
                    AddUx_Mq
                $21:
                    SetOpcode ( OPpmovsx , OPSv_bd , True )
                    AddVx
                    AddUx_Md
                $22:
                    SetOpcode ( OPpmovsx , OPSv_bq , True )
                    AddVx
                    AddUx_Mw
                $23:
                    SetOpcode ( OPpmovsx , OPSv_wd , True )
                    AddVx
                    AddUx_Mq
                $24:
                    SetOpcode ( OPpmovsx , OPSv_wq , True )
                    AddVx
                    AddUx_Md
                $25:
                    SetOpcode ( OPpmovsx , OPSv_dq , True )
                    AddVx
                    AddUx_Mq
                $28:
                    SetOpcode ( OPpmuldq , OPSnone , True )
                    AddVx
                    AddHx
                    AddWx
                $29:
                    SetOpcode ( OPpcmpeq , OPSx_q , True )
                    AddVx
                    AddHx
                    AddWx
                $2A:
                    SetOpcode ( OPmovnt , OPSx_dqa , True )
                    AddVx
                    AddMx
                $2B:
                    SetOpcode ( OPpackusdw , OPSnone , True )
                    AddVx
                    AddHx
                    AddWx
                $2C:
                    SetOpcode ( OPmaskmov , OPSx_ps , True )
                    AddVx
                    AddHx
                    AddMx
                    CheckVex
                $2D:
                    SetOpcode ( OPmaskmov , OPSx_pd , True )
                    AddVx
                    AddHx
                    AddMx
                    CheckVex
                $2E:
                    SetOpcode ( OPmaskmov , OPSx_ps , True )
                    AddMx
                    AddHx
                    AddVx
                    CheckVex
                $2F:
                    SetOpcode ( OPmaskmov , OPSx_pd , True )
                    AddMx
                    AddHx
                    AddVx
                    CheckVex
                $30:
                    SetOpcode ( OPpmovzx , OPSv_bw , True )
                    AddVx
                    AddUx_Mq
                $31:
                    SetOpcode ( OPpmovzx , OPSv_bd , True )
                    AddVx
                    AddUx_Md
                $32:
                    SetOpcode ( OPpmovzx , OPSv_bq , True )
                    AddVx
                    AddUx_Mw
                $33:
                    SetOpcode ( OPpmovzx , OPSv_wd , True )
                    AddVx
                    AddUx_Mq
                $34:
                    SetOpcode ( OPpmovzx , OPSv_wq , True )
                    AddVx
                    AddUx_Md
                $35:
                    SetOpcode ( OPpmovzx , OPSv_dq , True )
                    AddVx
                    AddUx_Mq
                $36:
                    SetOpcode ( OPvperm , OPSx_d )
                    AddVqq
                    AddHqq
                    AddWqq
                    CheckVex
                $37:
                    SetOpcode ( OPpcmpgt , OPSx_q , True )
                    AddVx
                    AddHx
                    AddWx
                $38:
                    SetOpcode ( OPpmins , OPSx_b , True )
                    AddVx
                    AddHx
                    AddWx
                $39:
                    SetOpcode ( OPpmins , OPSx_d , True )
                    AddVx
                    AddHx
                    AddWx
                $3A:
                    SetOpcode ( OPpminu , OPSx_w , True )
                    AddVx
                    AddHx
                    AddWx
                $3B:
                    SetOpcode ( OPpminu , OPSx_d , True )
                    AddVx
                    AddHx
                    AddWx
                $3C:
                    SetOpcode ( OPpmaxs , OPSx_b , True )
                    AddVx
                    AddHx
                    AddWx
                $3D:
                    SetOpcode ( OPpmaxs , OPSx_d , True )
                    AddVx
                    AddHx
                    AddWx
                $3E:
                    SetOpcode ( OPpmaxu , OPSx_w , True )
                    AddVx
                    AddHx
                    AddWx
                $3F:
                    SetOpcode ( OPpmaxu , OPSx_d , True )
                    AddVx
                    AddHx
                    AddWx
                $40:
                    SetOpcode ( OPpmull , OPSx_d , True )
                    AddVx
                    AddHx
                    AddWx
                $41:
                    SetOpcode ( OPphminposuw , OPSnone , True )
                    AddVdq
                    AddWdq
                $45:
                    SetOpcode ( OPvpsrlv , OPS_d_q )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $46:
                    SetOpcode ( OPvpsrav , OPSx_d )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $47:
                    SetOpcode ( OPvpsllv , OPS_d_q )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $58:
                    SetOpcode ( OPvpbroadcast , OPSx_d )
                    AddVx
                    AddWx
                    CheckVex
                $59:
                    SetOpcode ( OPvpbroadcast , OPSx_q )
                    AddVx
                    AddWx
                    CheckVex
                $5A:
                    SetOpcode ( OPvpbroadcast , OPSx_i128 )
                    AddVqq
                    AddMdq
                    CheckVex
                $78:
                    SetOpcode ( OPvpbroadcast , OPSx_b )
                    AddVx
                    AddWx
                    CheckVex
                $79:
                    SetOpcode ( OPvpbroadcast , OPSx_w )
                    AddVx
                    AddWx
                    CheckVex
                $80:
                    SetOpcode ( OPinvept )
                    AddGy
                    AddMdq
                $81:
                    SetOpcode ( OPinvvpid )
                    AddGy
                    AddMdq
                $82:
                    SetOpcode ( OPinvpcid )
                    AddGy
                    AddMdq
                $8C:
                    SetOpcode ( OPvpmaskmov , OPS_d_q )
                    AddVx
                    AddHx
                    AddMx
                    CheckVex
                $8E:
                    SetOpcode ( OPvpmaskmov , OPS_d_q )
                    AddMx
                    AddHx
                    AddVx
                    CheckVex
                $90:
                    SetOpcode ( OPvgatherd , OPS_d_q )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $91:
                    SetOpcode ( OPvgatherq , OPS_d_q )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $92:
                    SetOpcode ( OPvgatherd , OPS_ps_d )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $93:
                    SetOpcode ( OPvgatherq , OPS_ps_d )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $96:
                    SetOpcode ( OPvfmaddsub132 , OPS_ps_d )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $97:
                    SetOpcode ( OPvfmsubadd132 , OPS_ps_d )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $98:
                    SetOpcode ( OPvfmadd132 , OPS_ps_d )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $99:
                    SetOpcode ( OPvfmadd132 , OPS_ss_d )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $9A:
                    SetOpcode ( OPvfmsub132 , OPS_ps_d )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $9B:
                    SetOpcode ( OPvfmsub132 , OPS_ss_d )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $9C:
                    SetOpcode ( OPvfnmadd132 , OPS_ps_d )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $9D:
                    SetOpcode ( OPvfnmadd132 , OPS_ss_d )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $9E:
                    SetOpcode ( OPvfnmsub132 , OPS_ps_d )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $9F:
                    SetOpcode ( OPvfnmsub132 , OPS_ss_d )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $A6:
                    SetOpcode ( OPvfmaddsub213 , OPS_ps_d )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $A7:
                    SetOpcode ( OPvfmsubadd213 , OPS_ps_d )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $A8:
                    SetOpcode ( OPvfmadd213 , OPS_ps_d )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $A9:
                    SetOpcode ( OPvfmadd213 , OPS_ss_d )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $AA:
                    SetOpcode ( OPvfmsub213 , OPS_ps_d )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $AB:
                    SetOpcode ( OPvfmsub213 , OPS_ss_d )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $AC:
                    SetOpcode ( OPvfnmadd213 , OPS_ps_d )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $AD:
                    SetOpcode ( OPvfnmadd213 , OPS_ss_d )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $AE:
                    SetOpcode ( OPvfnmsub213 , OPS_ps_d )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $AF:
                    SetOpcode ( OPvfnmsub213 , OPS_ss_d )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $B6:
                    SetOpcode ( OPvfmaddsub231 , OPS_ps_d )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $B7:
                    SetOpcode ( OPvfmsubadd231 , OPS_ps_d )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $B8:
                    SetOpcode ( OPvfmadd231 , OPS_ps_d )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $B9:
                    SetOpcode ( OPvfmadd231 , OPS_ss_d )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $BA:
                    SetOpcode ( OPvfmsub231 , OPS_ps_d )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $BB:
                    SetOpcode ( OPvfmsub231 , OPS_ss_d )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $BC:
                    SetOpcode ( OPvfnmadd231 , OPS_ps_d )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $BD:
                    SetOpcode ( OPvfnmadd231 , OPS_ss_d )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $BE:
                    SetOpcode ( OPvfnmsub231 , OPS_ps_d )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $BF:
                    SetOpcode ( OPvfnmsub231 , OPS_ss_d )
                    AddVx
                    AddHx
                    AddWx
                    CheckVex
                $DB:
                    SetOpcode ( OPaesimc , OPSnone , True )
                    AddVdq
                    AddWdq
                $DC:
                    SetOpcode ( OPaesenc , OPSnone , True )
                    AddVdq
                    AddHx
                    AddWdq
                $DD:
                    SetOpcode ( OPaesenclast , OPSnone , True )
                    AddVdq
                    AddHx
                    AddWdq
                $DE:
                    SetOpcode ( OPaesdec , OPSnone , True )
                    AddVdq
                    AddHx
                    AddWdq
                $DF:
                    SetOpcode ( OPaesdeclast , OPSnone , True )
                    AddVdq
                    AddHx
                    AddWdq
                $F0:
                    SetOpcode ( OPmov , OPSc_be )
                    AddGw
                    AddMw
                $F1:
                    SetOpcode ( OPmov , OPSc_be )
                    AddMw
                    AddGw
                $F6:
                    SetOpcode ( OPadcx )
                    AddGy
                    AddEy
                $F7:
                    SetOpcode ( OPshl , OPSx_x )
                    AddGy
                    AddEy
                    AddBy
                    CheckVex
        soF2:
            case Code [ CodeIdx ] of:
                $F0:
                    SetOpcode ( OPcrc32 )
                    AddGd
                    AddEb
                $F1:
                    SetOpcode ( OPcrc32 )
                    AddGd
                    if pre66 in Flags then:
                        AddEw
                    else:
                        AddEy
                    Flags := Flags - [ pre66 ]
                $F5:
                    SetOpcode ( OPpdep )
                    AddGy
                    AddBy
                    AddEy
                    CheckVex
                $F6:
                    SetOpcode ( OPmul , OPSx_x )
                    AddBy
                    AddGy
                    AddReg ( regGeneral , MODE_SIZE [ ProcessMode ] , REG_D )
                    AddEy
                    CheckVex
                $F7:
                    SetOpcode ( OPshr , OPSx_x )
                    AddGy
                    AddEy
                    AddBy
                    CheckVex
        soF3:
            case Code [ CodeIdx ] of:
                $F5:
                    SetOpcode ( OPpext )
                    AddGy
                    AddBy
                    AddEy
                    CheckVex
                $F6:
                    SetOpcode ( OPadox )
                    AddGy
                    AddEy
                $F7:
                    SetOpcode ( OPsar , OPSx_x )
                    AddGy
                    AddEy
                    AddBy
                    CheckVex
    if HasOpcode then:
        ClearSIMDPrefix

procedure TX86Disassembler . Do3ByteOpcode3A:
    DecodeSIMD ( [ ] , Code [ CodeIdx ] in [ $F0 , $F1 ] )
    case SimdOpcode of:
        soNone:
            case Code [ CodeIdx ] of:
                $0F:
                    SetOpcode ( OPpalignr , OPSnone )
                    AddPq
                    AddQq
                    AddIb
                $CC:
                    SetOpcode ( OPsha1rnds4 , OPSnone )
                    AddVdq
                    AddWdq
                    AddIb
        so66:
            case Code [ CodeIdx ] of:
                $00:
                    SetOpcode ( OPvperm , OPSx_q )
                    AddVqq
                    AddWqq
                    AddIb
                    CheckVex
                $01:
                    SetOpcode ( OPvperm , OPSx_pd )
                    AddVqq
                    AddWqq
                    AddIb
                    CheckVex
                $02:
                    SetOpcode ( OPpblend , OPSx_d , True )
                    AddVx
                    AddHx
                    AddWx
                    AddIb
                    CheckVex
                $03:
                    SetOpcode ( OPvalign , OPS_d_q )
                    AddVqq
                    AddWqq
                    AddIb
                    CheckVex
                $04:
                    SetOpcode ( OPvpermil , OPSx_ps )
                    AddVx
                    AddWx
                    AddIb
                    CheckVex
                $05:
                    SetOpcode ( OPvpermil , OPSx_pd )
                    AddVx
                    AddWx
                    AddIb
                    CheckVex
                $06:
                    SetOpcode ( OPvperm2 , OPSx_f128 )
                    AddVqq
                    AddHqq
                    AddWqq
                    AddIb
                    CheckVex
                $08:
                    SetOpcode ( OPround , OPSx_ps , True )
                    AddVx
                    AddWx
                    AddIb
                $09:
                    SetOpcode ( OPround , OPSx_pd , True )
                    AddVx
                    AddWx
                    AddIb
                $0A:
                    SetOpcode ( OPround , OPSx_ss , True )
                    AddVss
                    AddHx
                    AddWss
                    AddIb
                $0B:
                    SetOpcode ( OPround , OPSx_sd , True )
                    AddVsd
                    AddHx
                    AddWsd
                    AddIb
                $0C:
                    SetOpcode ( OPblend , OPSx_ps , True )
                    AddVx
                    AddHx
                    AddWx
                    AddIb
                $0D:
                    SetOpcode ( OPblend , OPSx_pd , True )
                    AddVx
                    AddHx
                    AddWx
                    AddIb
                $0E:
                    SetOpcode ( OPpblend , OPSx_w , True )
                    AddVx
                    AddHx
                    AddWx
                    AddIb
                $0F:
                    SetOpcode ( OPpalignr , OPSnone , True )
                    AddVx
                    AddHx
                    AddWx
                    AddIb
                $14:
                    SetOpcode ( OPpextr , OPSx_b , True )
                    AddRd_Mb
                    AddVq
                    AddIb
                $15:
                    SetOpcode ( OPpextr , OPSx_w , True )
                    AddRd_Mw
                    AddVq
                    AddIb
                $16:
                    SetOpcode ( OPpextr , OPS_d_q , True )
                    AddEy
                    AddVq
                    AddIb
                $17:
                    SetOpcode ( OPextract , OPSx_ps , True )
                    AddEd
                    AddVdq
                    AddIb
                $18:
                    SetOpcode ( OPinsert , OPSx_f128 , True )
                    AddVqq
                    AddHqq
                    AddWqq
                    AddIb
                    CheckVex
                $19:
                    SetOpcode ( OPextract , OPSx_f128 , True )
                    AddWdq
                    AddVqq
                    AddIb
                    CheckVex
                $1D:
                    SetOpcode ( OPcvtps2 , OPSx_ph , True )
                    AddWx_Mq
                    AddVx
                    AddIb
                    CheckVex
                $20:
                    SetOpcode ( OPpinsr , OPSx_b , True )
                    AddVdq
                    AddHx
                    AddRd_Mb
                    AddIb
                $21:
                    SetOpcode ( OPinsert , OPSx_ps , True )
                    AddVdq
                    AddHx
                    AddUdq_Md
                    AddIb
                $22:
                    SetOpcode ( OPpinsr , OPS_d_q , True )
                    AddVdq
                    AddHx
                    AddEy
                    AddIb
                $38:
                    SetOpcode ( OPinsert , OPSx_i128 , True )
                    AddVqq
                    AddHqq
                    AddWqq
                    AddIb
                    CheckVex
                $39:
                    SetOpcode ( OPextract , OPSx_i128 , True )
                    AddWdq
                    AddVqq
                    AddIb
                    CheckVex
                $40:
                    SetOpcode ( OPdp , OPSx_ps , True )
                    AddVx
                    AddHx
                    AddWx
                    AddIb
                $41:
                    SetOpcode ( OPdp , OPSx_pd , True )
                    AddVdq
                    AddHx
                    AddWdq
                    AddIb
                $42:
                    SetOpcode ( OPmpsadbw , OPSnone , True )
                    AddVx
                    AddHx
                    AddWx
                    AddIb
                $44:
                    SetOpcode ( OPpclmulqdq , OPSnone , True )
                    AddVdq
                    AddHx
                    AddWdq
                    AddIb
                $46:
                    SetOpcode ( OPvperm2 , OPSx_i128 )
                    AddVqq
                    AddHqq
                    AddWqq
                    AddIb
                    CheckVex
                $4A:
                    SetOpcode ( OPblendv , OPSx_ps , True )
                    AddVx
                    AddHx
                    AddWx
                    AddLx
                    CheckVex
                $4B:
                    SetOpcode ( OPblendv , OPSx_pd , True )
                    AddVx
                    AddHx
                    AddWx
                    AddLx
                    CheckVex
                $4C:
                    SetOpcode ( OPpblendvb , OPSnone , True )
                    AddVx
                    AddHx
                    AddWx
                    AddLx
                    CheckVex
                $60:
                    SetOpcode ( OPpcmpestrm , OPSnone , True )
                    AddVdq
                    AddWdq
                    AddIb
                $61:
                    SetOpcode ( OPpcmpestri , OPSnone , True )
                    AddVdq
                    AddWdq
                    AddIb
                $62:
                    SetOpcode ( OPpcmpistrm , OPSnone , True )
                    AddVdq
                    AddWdq
                    AddIb
                $63:
                    SetOpcode ( OPpcmpistri , OPSnone , True )
                    AddVdq
                    AddWdq
                    AddIb
                $DF:
                    SetOpcode ( OPaeskeygenassist , OPSnone , True )
                    AddVdq
                    AddWdq
                    AddIb
        soF2:
            case Code [ CodeIdx ] of:
                $F0:
                    SetOpcode ( OProrx )
                    AddGy
                    AddEy
                    AddIb
                    CheckVex

procedure TX86Disassembler . DoVex ( ASize : Byte ):
    const
        SIMDMAP : array [ 0 .. 3 ] of TSimdOpcode = ( soNone , so66 , soF3 , soF2 )
        LENMAP : array [ 0 .. 3 ] of TOperandSize = ( os128 , os256 , os512 , os0 )
    var
        idx , mm : Byte
    Assert ( ASize in [ 2 .. 4 ] , Format ( 'Invalid VEX size: %u' , [ ASize ] ) )

    // remove rexRXBW flags, they are illegal. the presence of flagRex wil signal this
    Flags := Flags - [ rexR , rexX , rexB , rexW ]

    idx := CodeIdx + 1
    case ASize of:
        2:
            // VEX 2
            // Rvvv vLpp
            if Code [ idx ] and $80 = 0 then:
                Include ( Flags , rexR )
            Vex . Index := ( ( Code [ idx ] shr 3 ) and $0F ) xor $0F
            Vex . VectorLength := LENMAP [ ( Code [ idx ] shr 2 ) and $01 ]
            SimdOpcode := SIMDMAP [ Code [ idx ] and $03 ]
            mm := 1
        3:
            // VEX 3
            // RXBm mmmm | Wvvv vLpp
            if Code [ idx ] and $80 = 0 then:
                Include ( Flags , rexR )
            if Code [ idx ] and $40 = 0 then:
                Include ( Flags , rexX )
            if Code [ idx ] and $20 = 0 then:
                Include ( Flags , rexB )
            mm := Code [ idx ] and $1F

            Inc ( idx )
            if Code [ idx ] and $80 <> 0 then:
                Include ( Flags , rexW )
            Vex . Index := ( ( Code [ idx ] shr 3 ) and $0F ) xor $0F
            Vex . VectorLength := LENMAP [ ( Code [ idx ] shr 2 ) and $01 ]
            SimdOpcode := SIMDMAP [ Code [ idx ] and $03 ]
        4:
            // EVEX
            // RXBR' 00mm | Wvvv v1pp | zL'Lb V'aaa
            //  the RXB fields are mapped to the rex RXB flags
            if Code [ idx ] and $80 = 0 then:
                Include ( Flags , rexR )
            // Intel(r) 64 and IA-32 Architectures Software Developer’s Manual Volume 2:
            // Table 2-30. EVEX Prefix Bit Field Functional Grouping seems to indicate
            // that rexX is inverted and evexX not, but they appear to be the same
            if Code [ idx ] and $40 = 0 then:
                Flags := Flags + [ rexX , evexX ]
            if Code [ idx ] and $20 = 0 then:
                Include ( Flags , rexB )
            if Code [ idx ] and $10 = 0 then:
                Include ( Flags , evexR )
            mm := Code [ idx ] and $03

            Inc ( idx )
            if Code [ idx ] and $80 <> 0 then:
                Include ( Flags , rexW )
            Vex . Index := ( ( Code [ idx ] shr 3 ) and $0F ) xor $0F
            SimdOpcode := SIMDMAP [ Code [ idx ] and $03 ]

            Inc ( idx )
            if Code [ idx ] and $80 <> 0 then:
                Include ( Flags , evexZ )
            Vex . VectorLength := LENMAP [ ( Code [ idx ] shr 5 ) and $03 ]
            if Code [ idx ] and $10 <> 0 then:
                Include ( Flags , evexB )
            if Code [ idx ] and $08 = 0 then:
                Include ( Flags , evexV )
            Vex . MaskIndex := Code [ idx ] and $07

            Include ( Flags , flagEvex )
        else:
            Exit

    Include ( Flags , flagVex )
    Inc ( CodeIdx , ASize )
    Inc ( ModRMIdx , ASize )

    case mm of:
        1:
            Do2ByteOpcode
        2:
            Do3ByteOpcode38
        3:
            Do3ByteOpcode3A
        else:
            SetOpcode ( OPX_InvalidVex )

    if not HasOpcode then:
        SetOpcode ( OPX_InvalidVex )

procedure TX86Disassembler . DoDisassemble:
    SetOpcode ( OPX_InternalUnknown )
    repeat:
        ModRMIdx := CodeIdx + 1
        case Code [ CodeIdx ] of:
            $00 .. $05:
                SetOpcode ( OPadd )
                AddStdOperands ( Code [ CodeIdx ] )
                CheckLock
            $06:
                SetOpcode ( OPpush )
                Check32
                AddReg ( regSegment , MODE_SIZE [ ProcessMode ] , REG_ES )
            $07:
                SetOpcode ( OPpop )
                Check32
                AddReg ( regSegment , MODE_SIZE [ ProcessMode ] , REG_ES )
            $08 .. $0D:
                SetOpcode ( OPor )
                AddStdOperands ( Code [ CodeIdx ] )
                CheckLock
            $0E:
                SetOpcode ( OPpush )
                Check32
                AddReg ( regSegment , MODE_SIZE [ ProcessMode ] , REG_CS )
            $0F:
                Inc ( CodeIdx )
                Inc ( ModRMIdx )
                Do2ByteOpcode
            //---
            $10 .. $15:
                SetOpcode ( OPadc )
                AddStdOperands ( Code [ CodeIdx ] )
                CheckLock
            $16:
                SetOpcode ( OPpush )
                Check32
                AddReg ( regSegment , MODE_SIZE [ ProcessMode ] , REG_SS )
            $17:
                SetOpcode ( OPpop )
                Check32
                AddReg ( regSegment , MODE_SIZE [ ProcessMode ] , REG_SS )
            $18 .. $1D:
                SetOpcode ( OPsbb )
                AddStdOperands ( Code [ CodeIdx ] )
                CheckLock
            $1E:
                SetOpcode ( OPpush )
                Check32
                AddReg ( regSegment , MODE_SIZE [ ProcessMode ] , REG_DS )
            $1F:
                SetOpcode ( OPpop )
                Check32
                AddReg ( regSegment , MODE_SIZE [ ProcessMode ] , REG_DS )
            //---
            $20 .. $25:
                SetOpcode ( OPand )
                AddStdOperands ( Code [ CodeIdx ] )
                CheckLock
            $26:
                Instruction ^ . Segment := Instruction ^ . Segment + Ignore64 ( 'es:' )
            $27:
                SetOpcode ( OPdaa )
                Check32
            $28 .. $2D:
                SetOpcode ( OPsub )
                AddStdOperands ( Code [ CodeIdx ] )
                CheckLock
            $2E:
                Instruction ^ . Segment := Instruction ^ . Segment + Ignore64 ( 'cs:' )
            $2F:
                SetOpcode ( OPdas )
                Check32
            //---
            $30 .. $35:
                SetOpcode ( OPxor )
                AddStdOperands ( Code [ CodeIdx ] )
                CheckLock
            $36:
                Instruction ^ . Segment := Instruction ^ . Segment + Ignore64 ( 'ss:' )
            $37:
                SetOpcode ( OPaaa )
                Check32
            $38 .. $3D:
                SetOpcode ( OPcmp )
                AddStdOperands ( Code [ CodeIdx ] )
            $3E:
                Instruction ^ . Segment := Instruction ^ . Segment + Ignore64 ( 'ds:' )
            $3F:
                SetOpcode ( OPaas )
                Check32
            //---
            $40 .. $4F:
                if ( ProcessMode = dm64 ) then:
                    if ( Code [ CodeIdx ] and 1 ) <> 0 then:
                        Include ( Flags , rexB )
                    if ( Code [ CodeIdx ] and 2 ) <> 0 then:
                        Include ( Flags , rexX )
                    if ( Code [ CodeIdx ] and 4 ) <> 0 then:
                        Include ( Flags , rexR )
                    if ( Code [ CodeIdx ] and 8 ) <> 0 then:
                        Include ( Flags , rexW )
                    Include ( Flags , flagRex )
                else:
                    if Code [ CodeIdx ] <= $47 then:
                        SetOpcode ( OPinc )
                    else:
                        SetOpcode ( OPdec )
                    AddOpcReg ( regGeneral , OperandSize , Code [ CodeIdx ] and $07 )
                    CheckLock
            //---
            $50 .. $57:
                Default64
                SetOpcode ( OPpush )
                AddOpcReg ( regGeneral , OperandSize , Code [ CodeIdx ] and $07 )
            $58 .. $5F:
                Default64
                SetOpcode ( OPpop )
                AddOpcReg ( regGeneral , OperandSize , Code [ CodeIdx ] and $07 )
            //---
            $60:
                if OperandSize = os16 then:
                    SetOpcode ( OPpusha )
                else:
                    SetOpcode ( OPpusha , OPSx_d )
                Check32
            $61:
                if OperandSize = os16 then:
                    SetOpcode ( OPpopa )
                else:
                    SetOpcode ( OPpopa , OPSx_d )
                Check32
            $62:
                DecodeModRM
                if ( ProcessMode = dm32 ) and ( ModRm . Mode <> 3 ) then:
                    SetOpcode ( OPbound )
                    AddGv
                    AddMa
                else:
                    DoVex ( 4 )
            $63:
                if ProcessMode = dm64 then:
                    SetOpcode ( OPmovsx , OPSx_d )
                    AddGv
                    AddEd
                else:
                    SetOpcode ( OParpl )
                    AddEw
                    AddGw
            $64:
                Instruction ^ . Segment := Instruction ^ . Segment + 'fs:'
            $65:
                Instruction ^ . Segment := Instruction ^ . Segment + 'gs:'
            $66:
                Include ( FLags , pre66 )
            $67:
                Include ( FLags , preAdr )
            $68:
                Default64
                SetOpcode ( OPpush )
                AddIz
            $69:
                SetOpcode ( OPimul )
                AddGv
                AddEv
                AddIz
            $6A:
                Default64
                SetOpcode ( OPpush )
                AddIb
            $6B:
                SetOpcode ( OPimul )
                AddGv
                AddEv
                AddIb
            $6C:
                SetOpcode ( OPins , OPSx_b )
                CheckRepeat
                {$ifdef verbose_string_instructions}
                AddYb
                AddReg ( regGeneral , os16 , REG_D )
                {$endif}
            $6D:
                if OperandSize = os16 then:
                    SetOpcode ( OPins , OPSx_w )
                else:
                    SetOpcode ( OPins , OPSx_d )
                CheckRepeat
                {$ifdef verbose_string_instructions}
                AddYz
                AddReg ( regGeneral , os16 , REG_D )
                {$endif}
            $6E:
                SetOpcode ( OPouts , OPSx_b )
                CheckRepeat
                {$ifdef verbose_string_instructions}
                AddReg ( regGeneral , os16 , REG_D ) ; AddXb
                {$endif}
            $6F:
                if OperandSize = os16 then:
                    SetOpcode ( OPouts , OPSx_w )
                else:
                    SetOpcode ( OPouts , OPSx_d )
                CheckRepeat
                {$ifdef verbose_string_instructions}
                AddReg ( regGeneral , os16 , REG_D ) ; AddXz
                {$endif}
            $70 .. $7F:
                Force64
                SetOpcode ( OPj__ , StdCond ( Code [ CodeIdx ] ) )
                AddJb
            //---
            $80 .. $83:
                DoGroup1
            $84:
                SetOpcode ( OPtest )
                AddEb
                AddGb
            $85:
                SetOpcode ( OPtest )
                AddEv
                AddGv
            $86:
                SetOpcode ( OPxchg )
                AddEb
                AddGb
                CheckLock
            $87:
                SetOpcode ( OPxchg )
                AddEv
                AddGv
                CheckLock
            $88 .. $8B:
                SetOpcode ( OPmov )
                AddStdOperands ( Code [ CodeIdx ] )
            $8C:
                SetOpcode ( OPmov )
                AddEv
                AddSw
            $8D:
                SetOpcode ( OPlea )
                AddGv
                AddM
            $8E:
                SetOpcode ( OPmov )
                AddSw
                AddEw
            $8F:
                DoGroup1
            //---
            $90:
                if preF3 in Flags then:
                    SetOpcode ( OPpause )
                    Exclude ( Flags , preF3 )
                else if rexB in Flags then:
                    SetOpcode ( OPxchg )
                    AddReg ( regGeneral , OperandSize , 8 )
                    AddReg ( regGeneral , OperandSize , REG_A )
                else:
                    SetOpcode ( OPnop )
            $91 .. $97:
                SetOpcode ( OPxchg )
                AddOpcReg ( regGeneral , OperandSize , Code [ CodeIdx ] and $07 )
                AddReg ( regGeneral , OperandSize , REG_A )
            $98:
                case OperandSize of:
                    os64:
                        SetOpcode ( OPcdqe )
                    os32:
                        SetOpcode ( OPcwde )
                    else:
                        SetOpcode ( OPcbw )
            $99:
                case OperandSize of:
                    os64:
                        SetOpcode ( OPcqo )
                    os32:
                        SetOpcode ( OPcdq )
                    else:
                        SetOpcode ( OPcwd )
            $9A:
                SetOpcode ( OPcall )
                Check32
                AddAp
            $9B:
                SetOpcode ( OPfwait )
            $9C:
                Default64
                case OperandSize of:
                    os64:
                        SetOpcode ( OPpushf , OPSx_q )
                    os32:
                        SetOpcode ( OPpushf , OPSx_d )
                    else:
                        SetOpcode ( OPpushf )
                AddFv
            $9D:
                Default64
                case OperandSize of:
                    os64:
                        SetOpcode ( OPpopf , OPSx_q )
                    os32:
                        SetOpcode ( OPpopf , OPSx_d )
                    else:
                        SetOpcode ( OPpopf )
                AddFv
            $9E:
                SetOpcode ( OPsahf )
            $9F:
                SetOpcode ( OPlahf )
            //---
            $A0:
                SetOpcode ( OPmov )
                AddReg ( regGeneral , os8 , REG_A )
                AddOb
            $A1:
                SetOpcode ( OPmov )
                AddReg ( regGeneral , OperandSize , REG_A )
                AddOv
            $A2:
                SetOpcode ( OPmov )
                AddOb
                AddReg ( regGeneral , os8 , REG_A )
            $A3:
                SetOpcode ( OPmov )
                AddOv
                AddReg ( regGeneral , OperandSize , REG_A )
            $A4:
                SetOpcode ( OPmovs , OPSx_b )
                CheckRepeat
                {$ifdef verbose_string_instructions}
                AddYb ; AddXb
                {$endif}
            $A5:
                case OperandSize of:
                    os64:
                        SetOpcode ( OPmovs , OPSx_q )
                    os32:
                        SetOpcode ( OPmovs , OPSx_d )
                    else:
                        SetOpcode ( OPmovs , OPSx_w )
                CheckRepeat
                {$ifdef verbose_string_instructions}
                AddYv ; AddXv
                {$endif}
            $A6:
                SetOpcode ( OPcmps , OPSx_b )
                CheckRepeatX
                {$ifdef verbose_string_instructions}
                AddXb ; AddYb
                {$endif}
            $A7:
                case OperandSize of:
                    os64:
                        SetOpcode ( OPcmps , OPSx_q )
                    os32:
                        SetOpcode ( OPcmps , OPSx_d )
                    else:
                        SetOpcode ( OPcmps , OPSx_w )
                CheckRepeatX
                {$ifdef verbose_string_instructions}
                AddXv ; AddYYv
                {$endif}
            $A8:
                SetOpcode ( OPtest )
                AddReg ( regGeneral , os8 , REG_A )
                AddIb
            $A9:
                SetOpcode ( OPtest )
                AddReg ( regGeneral , OperandSize , REG_A )
                AddIz
            $AA:
                SetOpcode ( OPstos , OPSx_b )
                CheckRepeat
                {$ifdef verbose_string_instructions}
                AddYb
                AddReg ( regGeneral , os8 , REG_A )
                {$endif}
            $AB:
                case OperandSize of:
                    os64:
                        SetOpcode ( OPstos , OPSx_q )
                    os32:
                        SetOpcode ( OPstos , OPSx_d )
                    else:
                        SetOpcode ( OPstos , OPSx_w )
                CheckRepeat
                {$ifdef verbose_string_instructions}
                AddYv
                AddReg ( regGeneral , OperandSize , REG_A )
                {$endif}
            $AC:
                SetOpcode ( OPlods , OPSx_b )
                CheckRepeat
                {$ifdef verbose_string_instructions}
                AddReg ( regGeneral , os8 , REG_A ) AddXb
                {$endif}
            $AD:
                case OperandSize of:
                    os64:
                        SetOpcode ( OPlods , OPSx_q )
                    os32:
                        SetOpcode ( OPlods , OPSx_d )
                    else:
                        SetOpcode ( OPlods , OPSx_w )
                CheckRepeat
                {$ifdef verbose_string_instructions}
                AddReg ( regGeneral , OperandSize , REG_A ) ; AddXv
                {$endif}
            $AE:
                SetOpcode ( OPscas , OPSx_b )
                CheckRepeatX
                {$ifdef verbose_string_instructions}
                AddReg ( regGeneral , os8 , REG_A ) ; AddYb
                {$endif}
            $AF:
                case OperandSize of:
                    os64:
                        SetOpcode ( OPscas , OPSx_q )
                    os32:
                        SetOpcode ( OPscas , OPSx_d )
                    else:
                        SetOpcode ( OPscas , OPSx_w )
                CheckRepeatX
                {$ifdef verbose_string_instructions}
                AddReg ( regGeneral , OperandSize , REG_A ) ; AddYv
                {$endif}
            //---
            $B0 .. $B7:
                SetOpcode ( OPmov )
                AddOpcReg ( regGeneral , os8 , Code [ CodeIdx ] and $07 )
                AddIb
            $B8 .. $BF:
                SetOpcode ( OPmov )
                AddOpcReg ( regGeneral , OperandSize , Code [ CodeIdx ] and $07 )
                AddIv
            //---
            $C0 .. $C1:
                DoGroup2
            $C2:
                Force64
                SetOpcode ( OPret )
                AddIw
            $C3:
                Force64
                SetOpcode ( OPret )
                CheckRepeat
            $C4:
                DecodeModRM
                if ( ProcessMode = dm32 ) and ( ModRm . Mode <> 3 ) then:
                    SetOpcode ( OPles )
                    AddGz
                    AddMp
                else:
                    DoVex ( 3 )
            $C5:
                DecodeModRM
                if ( ProcessMode = dm32 ) and ( ModRm . Mode <> 3 ) then:
                    SetOpcode ( OPlds )
                    AddGz
                    AddMp
                else:
                    DoVex ( 2 )
            $C6 .. $C7:
                DoGroup11
            $C8:
                SetOpcode ( OPenter )
                AddIw
                AddIb
            $C9:
                Default64
                SetOpcode ( OPleave )
            $CA:
                SetOpcode ( OPretf )
                AddIw
            $CB:
                SetOpcode ( OPretf )
            $CC:
                SetOpcode ( OPint3 )
            $CD:
                SetOpcode ( OPint )
                AddIb
            $CE:
                SetOpcode ( OPinto )
                Check32
            $CF:
                case OperandSize of:
                    os64:
                        SetOpcode ( OPiret , OPSx_q )
                    os32:
                        SetOpcode ( OPiret , OPSx_d )
                    else:
                        SetOpcode ( OPiret )
            //---
            $D0 .. $D3:
                DoGroup2
            $D4:
                SetOpcode ( OPaam )
                Check32
            $D5:
                SetOpcode ( OPaad )
                Check32
            $D6:
                // AMD (old)
                SetOpcode ( OPsalc )
                Check32
            $D7:
                SetOpcode ( OPxlat )
            $D8 .. $DF:
                DoX87
            //---
            $E0:
                Force64
                SetOpcode ( OPloop , OPSc_ne )
                AddJb
            $E1:
                Force64
                SetOpcode ( OPloop , OPSc_e )
                AddJb
            $E2:
                Force64
                SetOpcode ( OPloop )
                AddJb
            $E3:
                case AddressSize of:
                    as16:
                        Check32
                        SetOpcode ( OPjcxz )
                    as32:
                        SetOpcode ( OPjecxz )
                    as64:
                        Check64
                        SetOpcode ( OPjrcxz )
                AddJb
            $E4:
                SetOpcode ( OPin )
                AddReg ( regGeneral , os8 , REG_A )
                AddIb
            $E5:
                SetOpcode ( OPin )
                AddReg ( regGeneral , OperandSize , REG_A )
                AddIb
            $E6:
                SetOpcode ( OPout )
                AddIb
                AddReg ( regGeneral , os8 , REG_A )
            $E7:
                SetOpcode ( OPout )
                AddIb
                AddReg ( regGeneral , OperandSize , REG_A )
            $E8:
                Force64
                SetOpcode ( OPcall )
                AddJz
            $E9:
                Force64
                SetOpcode ( OPjmp )
                AddJz
            $EA:
                SetOpcode ( OPjmp )
                Check32
                AddAp
            $EB:
                Force64
                SetOpcode ( OPjmp )
                AddJb
            $EC:
                SetOpcode ( OPin )
                AddReg ( regGeneral , os8 , REG_A )
                AddReg ( regGeneral , os16 , REG_D )
            $ED:
                SetOpcode ( OPin )
                AddReg ( regGeneral , OperandSize , REG_A )
                AddReg ( regGeneral , os16 , REG_D )
            $EE:
                SetOpcode ( OPout )
                AddReg ( regGeneral , os16 , REG_D )
                AddReg ( regGeneral , os8 , REG_A )
            $EF:
                SetOpcode ( OPout )
                AddReg ( regGeneral , os16 , REG_D )
                AddReg ( regGeneral , OperandSize , REG_A )
            $F0:
                Include ( Flags , preLock )
            $F1:
                SetOpcode ( OPint1 )
            $F2:
                Include ( Flags , preF2 )
            $F3:
                Include ( Flags , preF3 )
            $F4:
                SetOpcode ( OPhlt )
            $F5:
                SetOpcode ( OPcmc )
            $F6 .. $F7:
                DoGroup3
            $F8:
                SetOpcode ( OPclc )
            $F9:
                SetOpcode ( OPstc )
            $FA:
                SetOpcode ( OPcli )
            $FB:
                SetOpcode ( OPsti )
            $FC:
                SetOpcode ( OPcld )
            $FD:
                SetOpcode ( OPstd )
            $FE:
                DoGroup4
            $FF:
                DoGroup5
            else:
                SetOpcode ( OPX_Invalid )

        Inc ( CodeIdx )
        // max instruction length
        if CodeIdx > 16 then:
            Debugln ( DBG_WARNINGS , 'Disassemble: instruction longer than 16 bytes' )
            Exit
    until Instruction ^ . Opcode . Opcode <> OPX_InternalUnknown

procedure TX86Disassembler . Disassemble ( AMode : TFPDMode ; var AAddress : Pointer ; out AnInstruction : TInstruction ):
    var
        n : Integer
    ProcessMode := AMode
    Code := AAddress
    Instruction := @ AnInstruction
    SetOpcode ( OPX_Invalid )
    Instruction ^ . Flags := [ ]
    Instruction ^ . Segment := ''

    Flags := [ ]
    CodeIdx := 0
    OperIdx := 0
    SimdOpcode := soInvalid
    Vex . MaskIndex := 0

    DoDisassemble

    Instruction ^ . OperCnt := OperIdx
    Instruction ^ . ParseFlags := Flags
    Instruction ^ . MaskIndex := Vex . MaskIndex

    if flagModRM in Flags then:
        Inc ( CodeIdx )
    if flagSib in Flags then:
        Inc ( CodeIdx )

    for n := 1 to OperIdx do:
        AnInstruction . Operand [ n ] . CodeIndex := CodeIdx
        Inc ( CodeIdx , AnInstruction . Operand [ n ] . ByteCount )
        Inc ( CodeIdx , AnInstruction . Operand [ n ] . ByteCount2 )
    Inc ( AAddress , CodeIdx )

{ TX86AsmInstruction }

function TX86AsmInstruction . GetCodeMem : Pointer:
    Result := @ FCodeBin [ 0 ]

procedure TX86AsmInstruction . ReadCode:
    if not ( diCodeRead in FFlags ) then:
        if not FProcess . ReadData ( FAddress , INSTR_CODEBIN_LEN , FCodeBin ) then:
            Include ( FFlags , diCodeReadError )
        Include ( FFlags , diCodeRead )

procedure TX86AsmInstruction . Disassemble:
    var
        a : PByte
        Disassembler : TX86Disassembler
    if not ( diDisAss in FFlags ) then:
        ReadCode
        if diCodeReadError in FFlags then:
            exit
        a := @ FCodeBin [ 0 ]
        Disassembler . Disassemble ( FProcess . Mode , a , FInstruction )
        FInstrLen := a - @ FCodeBin [ 0 ]
        Include ( FFlags , diDisAss )

constructor TX86AsmInstruction . Create ( AProcess : TDbgProcess ):
    FProcess := AProcess
    inherited Create
    AddReference

procedure TX86AsmInstruction . SetAddress ( AnAddress : TDBGPtr ):
    FAddress := AnAddress
    FFlags := [ ]

function TX86AsmInstruction . IsCallInstruction : boolean:
    var
        a : PByte
    Result := False
    ReadCode
    if diCodeReadError in FFlags then:
        exit
    a := @ FCodeBin [ 0 ]

    if ( FProcess . Mode = dm64 ) then:
        while ( a < @ FCodeBin [ 0 ] + INSTR_CODEBIN_LEN ) and ( a ^ in [ $40 .. $4F , $64 .. $67 ] ) do:
            inc ( a )
        if not ( a ^ in [ $E8 , $FF ] ) then:
            exit
    else:
        while ( a < @ FCodeBin [ 0 ] + INSTR_CODEBIN_LEN ) and ( a ^ in [ $26 , $2E , $36 , $3E , $64 .. $67 ] ) do:
            inc ( a )
        if not ( a ^ in [ $9A , $E8 , $FF ] ) then:
            exit

    Disassemble
    Result := FInstruction . OpCode . Opcode = OPcall

function TX86AsmInstruction . IsReturnInstruction : boolean:
    var
        a : PByte
    ReadCode
    if diCodeReadError in FFlags then:
        exit ( False )
    a := @ FCodeBin [ 0 ]

    // CF: IRET
    Result := ( a ^ in [ $C2 , $C3 , $CA , $CB , $CF ] )

function TX86AsmInstruction . IsLeaveStackFrame : boolean:
    var
        a : PByte
    ReadCode
    if diCodeReadError in FFlags then:
        exit ( False )
    a := @ FCodeBin [ 0 ]
    // C9: leave
    Result := ( a ^ = $C9 )
    if Result then:
        exit
    if ( FProcess . Mode = dm64 ) then:
        // 48 8D 65 00 / 5D: lea rsp,[rbp+$00] / pop ebp
        // 48 89 ec / 5D: mov esp,ebp / pop ebp
        Result := ( ( a ^ = $48 ) and ( a [ 1 ] = $8D ) and ( a [ 2 ] = $65 ) and ( a [ 3 ] = $00 ) and ( a [ 4 ] = $5D ) ) or ( ( a ^ = $48 ) and ( a [ 1 ] = $89 ) and ( a [ 2 ] = $EC ) and ( a [ 3 ] = $5D ) )
    else:
        // 8D 65 00 / 5D: lea rsp,[rbp+$00] / pop ebp
        // 89 ec / 5D: mov esp,ebp / pop ebp
        Result := ( ( a [ 0 ] = $8D ) and ( a [ 1 ] = $65 ) and ( a [ 2 ] = $00 ) and ( a [ 3 ] = $5D ) ) or ( ( a [ 0 ] = $89 ) and ( a [ 1 ] = $EC ) and ( a [ 2 ] = $5D ) )

function TX86AsmInstruction . ModifiesStackPointer : boolean:
    var
        a : PByte
    (* Enter, Leave
     mov sp, ...
     lea sp, ...
     pop / push

     BUT NOT ret
  *)
    Result := False
    ReadCode
    if diCodeReadError in FFlags then:
        exit
    a := @ FCodeBin [ 0 ]

    if ( FProcess . Mode = dm64 ) then:
        while ( a < @ FCodeBin [ 0 ] + INSTR_CODEBIN_LEN ) and ( a ^ in [ $40 .. $4F , $64 .. $67 ] ) do:
            inc ( a )

        // Pop/Push
        if ( a ^ in [ $50 .. $61 , $68 , $8F , $9C , $9d ] ) then:
            exit ( True )
    else:
        while ( a < @ FCodeBin [ 0 ] + INSTR_CODEBIN_LEN ) and ( a ^ in [ $26 , $2E , $36 , $3E , $64 .. $67 ] ) do:
            inc ( a )

        // Pop/Push
        if ( a ^ in [ $06 , $07 , $0E , $16 , $17 , $1E , $1F , $50 .. $61 , $68 , $6A , $8F , $9C , $9d ] ) then:
            exit ( True )

    // Pop/Push
    if ( a ^ in [ $FF ] ) then:
        Disassemble
        exit ( FInstruction . OpCode . Opcode = OPpush )

    if ( a ^ = $0F ) and ( a [ 1 ] in [ $A0 , $A1 , $A8 , $A9 ] ) then:
        exit ( True )

    // Enter/Leave
    if ( a ^ in [ $C8 , $C9 ] ) then:
        exit ( True )

    // Mov/Lea
    // SP is involved
    if ( a ^ in [ $89 , $8B , $8D ] ) and ( ( ( a [ 1 ] and $38 ) = $20 ) or ( ( a [ 1 ] and $03 ) = $04 ) ) then:
        //Disassemble;
        exit ( True )
        // does report some "false positives"

function TX86AsmInstruction . IsJumpInstruction ( IncludeConditional : Boolean ; IncludeUncoditional : Boolean ) : boolean:
    var
        a : PByte
    (* Excluding
     E1, E2  loop
     E3   JCXZ   Jump short if eCX register is 0
  *)
    Result := False
    ReadCode
    if diCodeReadError in FFlags then:
        exit
    a := @ FCodeBin [ 0 ]

    if IncludeConditional and ( a ^ in [ $70 .. $7F ] ) then:
        exit ( True )
    if IncludeConditional and ( a ^ = $0F ) and ( a [ 1 ] in [ $80 .. $8F ] ) then:
        exit ( True )

    if IncludeUncoditional and ( a ^ in [ $E9 .. $EB ] ) then:
        exit ( True )

    if IncludeUncoditional and ( a ^ in [ $FF ] ) then:
        Disassemble
        exit ( FInstruction . OpCode . Opcode = OPjmp )

function TX86AsmInstruction . InstructionLength : Integer:
    Disassemble
    if diCodeReadError in FFlags then:
        exit ( 0 )
    Result := FInstrLen

function TX86AsmInstruction . X86OpCode : TOpCode:
    Disassemble
    if diCodeReadError in FFlags then:
        exit ( OPX_Invalid )
    Result := FInstruction . OpCode . Opcode

procedure TX86AsmDecoder . Disassemble ( var AAddress : Pointer ; out ACodeBytes : String ; out ACode : String ; out AnInfo : TDbgInstInfo ):
    const
        { os0    }
        { os8    }
        { os16   }
        { os32   }
        { os64   }
        { os48   }
        { os80   }
        { os128  }
        { os256  }
        { os512  }
        { os4096 }
        MEMPTR : array [ TOperandSize ] of string = ( '' , 'byte ptr ' , 'word ptr ' , 'dword ptr ' , 'qword ptr ' , '' , 'tbyte ptr ' , 'xmmword ptr ' , 'ymmword ptr ' , 'zmmword ptr ' , '' )
        {$ifdef debug_OperandSize}
        OSTEXT : array [ TOperandSize ] of string = ( 'os8' , 'os16' , 'os32' , 'os64' , 'os48' , 'os80' , 'os128' )
        {$endif}
    var
        Disassembler : TX86Disassembler
        Instr : TInstruction
        S , Soper : String
        n , i : Integer
        TargetAddrOffs : Int64
        HasMem : Boolean
        OpcodeName : String
        Code : PByte
    AnInfo := default ( TDbgInstInfo )
    Code := AAddress
    Disassembler . Disassemble ( FProcess . Mode , AAddress , Instr )

    Soper := ''
    HasMem := False
    for n := 1 to Instr . OperCnt do:
        if Instr . Operand [ n ] . ByteCount = 0 then:
            S := Instr . Operand [ n ] . Value
        else:
            i := Instr . Operand [ n ] . CodeIndex
            if Instr . Operand [ n ] . ByteCount2 = 0 then:
                S := Format ( Instr . Operand [ n ] . Value , [ HexValue ( Code [ i ] , Instr . Operand [ n ] . ByteCount , Instr . Operand [ n ] . FormatFlags ) ] )
            else:
                S := Format ( Instr . Operand [ n ] . Value , [ HexValue ( Code [ i ] , Instr . Operand [ n ] . ByteCount , Instr . Operand [ n ] . FormatFlags ) , HexValue ( Code [ i + Instr . Operand [ n ] . ByteCount ] , Instr . Operand [ n ] . ByteCount2 , Instr . Operand [ n ] . FormatFlags ) ] )
        if S = '' then:
            Continue
        // 3DNow adds a dummy operand to adjust the size

        if Soper <> '' then:
            Soper := Soper + ','
        if ofMemory in Instr . Operand [ n ] . Flags then:
            S := Instr . Segment + '[' + S + ']'
            //      or (Instr.Operand[n].Size <> os32)
            if ( Instr . OperCnt = 1 ) or ( Instr . Operand [ 1 ] . Size <> Instr . Operand [ 2 ] . Size ) then:
                S := MEMPTR [ Instr . Operand [ n ] . Size ] + S
            HasMem := True

        if Soper = '' then:
            Soper := Soper + S
            if Instr . MaskIndex > 0 then:
                Soper := Soper + Format ( '{k%u}' , [ Instr . MaskIndex ] )
            if evexZ in Instr . ParseFlags then:
                Soper := Soper + '{z}'
        else:
            Soper := Soper + S
    {$ifdef debug_OperandSize}
    Soper := Soper + ' | '
    for n := 1 to OperIdx do:
        Soper := Soper + ' ' + OSTEXT [ Instr . Operand [ n ] . Size ]
    {$endif}

    // no register
    if ( Instr . OpCode . Opcode in [ OPcall , OPj__ , OPjcxz , OPjecxz , OPjmp , OPjmpe , OPjrcxz ] ) and ( Instr . OperCnt = 1 ) and ( hvfSigned in Instr . Operand [ 1 ] . FormatFlags ) and ( Instr . Operand [ 1 ] . Value = '%s' ) then:
        TargetAddrOffs := 1
        case Instr . Operand [ 1 ] . ByteCount of:
            1:
                TargetAddrOffs := shortint ( PByte ( @ Code [ Instr . Operand [ 1 ] . CodeIndex ] ) ^ )
            2:
                TargetAddrOffs := smallint ( PWord ( @ Code [ Instr . Operand [ 1 ] . CodeIndex ] ) ^ )
            4:
                TargetAddrOffs := Integer ( PDWord ( @ Code [ Instr . Operand [ 1 ] . CodeIndex ] ) ^ )
            8:
                TargetAddrOffs := Int64 ( PQWord ( @ Code [ Instr . Operand [ 1 ] . CodeIndex ] ) ^ )
        if TargetAddrOffs <> 1 then:
            AnInfo . InstrType := itJump
            {$PUSH}
            {$R-}
            {$Q-}
            AnInfo . InstrTargetOffs := Int64 ( TDbgPtr ( AAddress ) - TDbgPtr ( Code ) ) + TargetAddrOffs
            {$POP}
    else if ( Instr . OperCnt = 2 ) and ( ofMemory in Instr . Operand [ n ] . Flags ) and ( Instr . Segment = '' ) and ( ( Instr . Operand [ 2 ] . Value = 'rip%s' ) or ( Instr . Operand [ 2 ] . Value = 'eip%s' ) ) then:
        TargetAddrOffs := 1
        case Instr . Operand [ 2 ] . ByteCount of:
            1:
                TargetAddrOffs := shortint ( PByte ( @ Code [ Instr . Operand [ 2 ] . CodeIndex ] ) ^ )
            2:
                TargetAddrOffs := smallint ( PWord ( @ Code [ Instr . Operand [ 2 ] . CodeIndex ] ) ^ )
            4:
                TargetAddrOffs := Integer ( PDWord ( @ Code [ Instr . Operand [ 2 ] . CodeIndex ] ) ^ )
            8:
                TargetAddrOffs := Int64 ( PQWord ( @ Code [ Instr . Operand [ 2 ] . CodeIndex ] ) ^ )
        if TargetAddrOffs <> 1 then:
            AnInfo . InstrType := itAny
            {$PUSH}
            {$R-}
            {$Q-}
            AnInfo . InstrTargetOffs := Int64 ( TDbgPtr ( AAddress ) - TDbgPtr ( Code ) ) + TargetAddrOffs
            {$POP}

    OpcodeName := OPCODE_PREFIX [ Instr . OpCode . Prefix ]
    OpcodeName := OpcodeName + OPCODE_NAME [ Instr . OpCode . Opcode ]
    OpcodeName := OpcodeName + OPCODE_SUFFIX [ Instr . OpCode . Suffix ]
    if Instr . Flags * [ ifOnly32 , ifOnly64 , ifOnlyVex ] <> [ ] then:
        OpcodeName := '**' + OpcodeName + '**'
    if ifPrefixRep in Instr . Flags then:
        OpcodeName := 'rep ' + OpcodeName
    if ifPrefixRepE in Instr . Flags then:
        OpcodeName := 'repe ' + OpcodeName
    if ifPrefixRepNe in Instr . Flags then:
        OpcodeName := 'repne ' + OpcodeName
    if ifPrefixLock in Instr . Flags then:
        OpcodeName := 'lock ' + OpcodeName

    S := ''
    if preLock in Instr . ParseFlags then:
        S := S + '**lock**'
    if preF3 in Instr . ParseFlags then:
        S := S + '?rep?'
    if preF2 in Instr . ParseFlags then:
        S := S + '?repne?'
    S := S + OpcodeName
    if not HasMem and ( Instr . Segment <> '' ) then:
        S := S + ' ?' + Instr . Segment + '?'
    ACode := S + ' ' + Soper

    // memory
    S := ''
    while Code < AAddress do:
        S := S + HexStr ( Code ^ , 2 )
        inc ( Code )
    ACodeBytes := S

procedure TX86AsmDecoder . Disassemble ( var AAddress : Pointer ; out ACodeBytes : String ; out ACode : String ):
    var
        AnInfo : TDbgInstInfo
    Disassemble ( AAddress , ACodeBytes , ACode , AnInfo )

function TX86AsmDecoder . GetInstructionInfo ( AnAddress : TDBGPtr ) : TDbgAsmInstruction:
    if ( FLastInstr = nil ) or ( FLastInstr . RefCount > 1 ) then:
        ReleaseRefAndNil ( FLastInstr )
        FLastInstr := TX86AsmInstruction . Create ( FProcess )

    FLastInstr . SetAddress ( AnAddress )
    Result := FLastInstr

function TX86AsmDecoder . GetFrameBoundaryInfo ( AnAddress : TDBGPtr ; out AFrameBoundaryInfo : TDbgFrameBoundaryInfo ; ARoutineStartAddr : TDBGPtr ) : TDbgFrameBoundaryKind:
    var
        ADataLen : Cardinal
        AData : PByte
        AEof : Boolean

    procedure ReadData ( a : TDBGPtr ):
        ADataLen := 0
        if AEof then:
            exit
        ADataLen := MAX_CODEBIN_LEN
        if not ReadCodeAt ( AnAddress , ADataLen ) then:
            // TODO: partial read
            exit
        AData := @ FCodeBin [ 0 ]
        AEof := ADataLen < MAX_CODEBIN_LEN

    function MatchData ( const d : array of byte ) : boolean:
        var
            i : Integer
        Result := False
        if ADataLen < length ( d ) then:
            AnAddress := AnAddress + AData - @ FCodeBin [ 0 ]
            ReadData ( AnAddress )
            if ADataLen < length ( d ) then:
                exit

        if AData ^ <> d [ 0 ] then:
            exit
        for i := 1 to length ( d ) - 1 do:
            if AData [ i ] <> d [ i ] then:
                exit
        Result := True

    var
        bin : array [ 0 .. 20 ] of byte
    function MatchBefore ( const d : array of byte ; AnExtra : Integer = 0 ) : boolean:
        var
            rLen : Cardinal
            i : Integer
        Result := False
        if not FProcess . ReadData ( AnAddress + AData - @ FCodeBin [ 0 ] - Length ( d ) - AnExtra , Length ( d ) , bin [ 0 ] , rLen ) then:
            exit
        if rLen < length ( d ) then:
            exit

        if bin [ 0 ] <> d [ 0 ] then:
            exit
        for i := 1 to length ( d ) - 1 do:
            if bin [ i ] <> d [ i ] then:
                exit
        Result := True

    var
        PushCnt : integer

    Result := inherited GetFrameBoundaryInfo ( AnAddress , AFrameBoundaryInfo , ARoutineStartAddr )

    AEof := False
    ReadData ( AnAddress )

    // TODO: jump pad at start

    // skip NOP
    while ( ADataLen > 0 ) and ( AData ^ = $90 ) do:
        // nop
        inc ( AData )
        dec ( ADataLen )
    if ADataLen < 1 then:
        exit

    Result := bkInBody

    (*
 *** 64 bit Prologue
55                       push rbp
4889E5                   mov rbp,rsp
488D6424B0               lea rsp,[rsp-$50]
48895DD8                 mov [rbp-$28],rbx
48897DE0                 mov [rbp-$20],rdi


48895C2420               mov [rsp+$20],rbx
4C89442418               mov [rsp+$18],r8
55                       push rbp
56                       push rsi
4154                     push r12
488BEC                   mov rbp,rsp
4883EC60                 sub rsp,$60

 *** 32 bit Prologue

55                       push ebp
89E5                     mov ebp,esp
8D6424F4                 lea esp,[esp-$0C]  // 83 EC 20 or sub esp, N
8945F4                   mov [ebp-$0C],eax
8955FC                   mov [ebp-$04],edx

8BFF                     mov edi,edi
55                       push ebp
8BEC                     mov ebp,esp
51                       push ecx

55                       push ebp
8BEC                     mov ebp,esp
56                       push esi  // TODO: push after move ebp
57                       push edi
53                       push ebx
8BF4                     mov esi,esp
*)

    // TODO: skip 48895C2420               mov [rsp+$20],rbx

    // 55                       push rbp
    // 55                       push ebp
    if AData ^ = $55 then:
        Result := bkBeforePrologue
        // all values should be "caller valid"
        //AFrameBoundaryInfo.ReturnAddressLocation.MType := mlfStackOffset;
        //AFrameBoundaryInfo.ReturnAddressLocation.MType := 0;
        exit

    PushCnt := 0

    if ( FProcess . Mode = dm64 ) then:
        while ( ( ADataLen > 1 ) and ( AData ^ in [ $50 .. $54 , $56 .. $57 ] ) ) or ( ( ADataLen > 2 ) and ( AData ^ = $41 ) and ( AData ^ in [ $50 .. $57 ] ) ) do:
            if ( ADataLen > 2 ) and ( AData ^ = $41 ) then:
                inc ( AData )
            inc ( AData )
            dec ( ADataLen )
            inc ( PushCnt )

        // 4889E5                   mov rbp,rsp
        if MatchData ( [ $48 , $89 , $E5 ] ) then:
            if ( PushCnt > 0 ) or ( ( AData = @ FCodeBin [ 0 ] ) and MatchBefore ( [ $55 ] ) ) then:
                Result := bkInPrologue
                AFrameBoundaryInfo . ReturnAddressLocation . MType := mlfStackOffset
                AFrameBoundaryInfo . ReturnAddressLocation . Address := 8 + 8 * PushCnt
                AFrameBoundaryInfo . BasePointerValue := ConstDerefLoc ( 0 + 8 * PushCnt )
                AFrameBoundaryInfo . StackPointerValue := ConstDerefLoc ( 8 + 8 * PushCnt )
            else:
                Result := bkMaybeInPrologue
            exit

        //488D6424B0               lea rsp,[rsp-$50]
        //48 8D A4 24 50FBFFFF         lea rsp,[rsp-$000004B0]
        //but NOT  48 8D A4 24 B040000         lea rsp,[rsp+$000004B0]
        //4883EC60                 sub rsp,$60
        // TODO: decode in case of other byte sequences
        {, $B0}
        {, $B0}
        {, $60}
        if ( MatchData ( [ $48 , $8D , $64 , $24 ] ) and ( ( AData [ 4 ] and $80 ) <> 0 ) ) or ( MatchData ( [ $48 , $8D , $A4 , $24 ] ) and ( ( AData [ 7 ] and $80 ) <> 0 ) ) or MatchData ( [ $48 , $83 , $EC ] ) then:
            if ( PushCnt > 0 ) or ( ( AData = @ FCodeBin [ 0 ] ) and MatchBefore ( [ $55 , $48 , $89 , $E5 ] ) ) then:
                Result := bkInPrologue
                AFrameBoundaryInfo . ReturnAddressLocation . MType := mlfStackOffset
                AFrameBoundaryInfo . ReturnAddressLocation . Address := 8 + 8 * PushCnt
                AFrameBoundaryInfo . BasePointerValue . MType := mlfStackOffset
                AFrameBoundaryInfo . BasePointerValue . Address := 0 + 8 * PushCnt
                AFrameBoundaryInfo . StackPointerValue := ConstDerefLoc ( 8 + 8 * PushCnt )
            else:
                Result := bkMaybeInPrologue
            exit

    if ( FProcess . Mode = dm32 ) then:
        while ( ADataLen > 1 ) and ( AData ^ in [ $50 .. $54 , $56 .. $57 ] ) do:
            inc ( AData )
            dec ( ADataLen )
            inc ( PushCnt )

        //89E5                     mov ebp,esp
        if MatchData ( [ $48 , $89 , $E5 ] ) then:
            if ( PushCnt > 0 ) or ( ( AData = @ FCodeBin [ 0 ] ) and MatchBefore ( [ $55 ] ) ) then:
                Result := bkInPrologue
                AFrameBoundaryInfo . ReturnAddressLocation . MType := mlfStackOffset
                AFrameBoundaryInfo . ReturnAddressLocation . Address := 4 + 4 * PushCnt
                AFrameBoundaryInfo . BasePointerValue := ConstDerefLoc ( 0 + 4 * PushCnt )
                AFrameBoundaryInfo . StackPointerValue := ConstDerefLoc ( 4 + 4 * PushCnt )
            else:
                Result := bkMaybeInPrologue
            exit

        //8D6424F4                 lea esp,[esp-$0C]  // 83 EC 20 or sub esp, N
        //83EC20 or sub esp, N
        {, $F4}
        {, $20}
        if ( MatchData ( [ $8D , $64 , $24 ] ) and ( ( AData [ 3 ] and $80 ) <> 0 ) ) or MatchData ( [ $83 , $EC ] ) then:
            if ( PushCnt > 0 ) or ( ( AData = @ FCodeBin [ 0 ] ) and MatchBefore ( [ $55 , $48 , $89 , $E5 ] ) ) then:
                Result := bkInPrologue
                AFrameBoundaryInfo . ReturnAddressLocation . MType := mlfStackOffset
                AFrameBoundaryInfo . ReturnAddressLocation . Address := 4 + 4 * PushCnt
                AFrameBoundaryInfo . BasePointerValue . MType := mlfStackOffset
                AFrameBoundaryInfo . BasePointerValue . Address := 0 + 4 * PushCnt
                AFrameBoundaryInfo . StackPointerValue := ConstDerefLoc ( 4 + 4 * PushCnt )
            else:
                Result := bkMaybeInPrologue
            exit

        // TODO: more push?

    (*
*** 64 bit Epilogue
90                       nop
488D6500                 lea rsp,[rbp+$00]
5D                       pop rbp
C3                       ret

4883C460                 add rsp,$60
415C                     pop r12
5F                       pop rdi
5E                       pop rsi
5D                       pop rbp
C3                       ret

488B5C2430               mov rbx,[rsp+$30]
488B6C2438               mov rbp,[rsp+$38]
4883C420                 add rsp,$20
415E                     pop r14
C3                       ret

90                       nop
4883C428                 add rsp,$28
C3                       ret

48 89 EC       mov rsp, rbp
5D             pop rbp
C3             ret

 *** 32 bit Epilogue
89EC                     mov esp,ebp
5D                       pop ebp
C3                       ret

83C410                   add esp,$10
83C408                   add esp,$08
5B                       pop ebx
5F                       pop edi
5E                       pop esi
5D                       pop ebp
C21400                   ret $0014  // add $20 to stack, AFTER doing ret

8BE6                     mov esp,esi
5B                       pop ebx
5F                       pop edi
5E                       pop esi
5D                       pop ebp
C22400                   ret $0024

*)

    if ( FProcess . Mode = dm64 ) then:
        if AData ^ in [ $C2 , $C3 ] then:
            // ret
            if MatchBefore ( [ $48 , $8D , $65 ] , 1 ) or MatchBefore ( [ $48 , $83 , $C4 ] , 1 ) or MatchBefore ( [ $48 ] ) or ( bin [ 0 ] in [ $58 .. $5F ] ) then:
                Result := bkAfterEpiloge
            else:
                Result := bkInBody
            exit

        //    // 488D6500                 lea rsp,[rbp+$00]
        //    // 4883C460                 add rsp,$60
        //    if MatchData([$48, $8D, $65]) or
        //       MatchData([$48, $83, $C4])
        //    then
        //      inc(AData, 4);

        while ( ( ADataLen > 1 ) and ( AData ^ in [ $58 .. $5C , $5E .. $5F ] ) ) or ( ( ADataLen > 2 ) and ( AData ^ = $41 ) and ( AData ^ in [ $58 .. $5F ] ) ) do:
            if ( ADataLen > 2 ) and ( AData ^ = $41 ) then:
                inc ( AData )
            inc ( AData )
            dec ( ADataLen )
            //inc(PushCnt);

        if ( ADataLen > 1 ) and ( AData ^ in [ $5D , $c2 , $C3 ] ) then:
            Result := bkInEpilogue

    if ( FProcess . Mode = dm32 ) then:
        if AData ^ in [ $C2 , $C3 ] then:
            // ret
            if MatchBefore ( [ $89 , $EC ] , 1 ) or MatchBefore ( [ $8B , $E6 ] , 1 ) or MatchBefore ( [ $48 ] ) or ( bin [ 0 ] in [ $58 .. $5F ] ) then:
                Result := bkAfterEpiloge
            else:
                Result := bkInBody
            exit

        //89EC                     mov esp,ebp
        //8BE6                     mov esp,esi
        //83C408                   add esp,$08

        //    if MatchData([$89, $EC]) or
        //       MatchData([$8B, $E6])
        //    then
        //      inc(AData, 2)
        //    else
        //    if MatchData([$83, $C4 {, $65}]) then
        //      inc(AData, 3);

        while ( ( ADataLen > 1 ) and ( AData ^ in [ $58 .. $5C , $5E .. $5F ] ) ) do:
            inc ( AData )
            dec ( ADataLen )
            //inc(PushCnt);

        if ( ADataLen > 1 ) and ( AData ^ in [ $5D , $c2 , $C3 ] ) then:
            Result := bkInEpilogue

{ TX86AsmDecoder }

function TX86AsmDecoder . GetLastErrorWasMemReadErr : Boolean:
    Result := FLastErrWasMem

function TX86AsmDecoder . GetMaxInstrSize : integer:
    Result := 16

function TX86AsmDecoder . GetMinInstrSize : integer:
    Result := 1

function TX86AsmDecoder . GetCanReverseDisassemble : boolean:
    {$IFDEF FPDEBUG_WITH_REVERSE_DISASM}
    Result := true
    {$ELSE}
    Result := False
    {$ENDIF}

function TX86AsmDecoder . ReadCodeAt ( AnAddress : TDBGPtr ; var ALen : Cardinal ) : Boolean:
    Result := FProcess . ReadData ( AnAddress , ALen , FCodeBin [ 0 ] , ALen )
    FLastErrWasMem := not Result

constructor TX86AsmDecoder . Create ( AProcess : TDbgProcess ):
    FProcess := AProcess

destructor TX86AsmDecoder . Destroy:
    ReleaseRefAndNil ( FLastInstr )
    inherited Destroy

function TX86AsmDecoder . GetFunctionFrameInfo ( AnAddress : TDBGPtr ; out AnIsOutsideFrame : Boolean ) : Boolean:
    var
        ADataLen : Cardinal
        AData : PByte
    ADataLen := MAX_CODEBIN_LEN
    Result := False
    if not ReadCodeAt ( AnAddress , ADataLen ) then:
        exit
    AData := @ FCodeBin [ 0 ]

    while ( ADataLen > 0 ) and ( AData ^ = $90 ) do:
        // nop
        inc ( AData )
        dec ( ADataLen )
    Result := ADataLen > 0
    if not Result then:
        exit

    AnIsOutsideFrame := False
    if AData ^ = $55 then:
        // push ebp
        AnIsOutsideFrame := True
        exit

    if AData ^ = $C3 then:
        // ret
        AnIsOutsideFrame := True
        exit

    if AData ^ in [ $50 .. $54 , $56 .. $57 ] then:
        // push
        while ( ADataLen > 1 ) and ( AData ^ in [ $50 .. $57 ] ) do:
            inc ( AData )
            dec ( ADataLen )
        if AData ^ = $55 then:
            // push ebp
            AnIsOutsideFrame := True
            exit
        //48 8D A4 24 50FBFFFF         lea rsp,[rsp-$000004B0]
        //48 8D 64 24 C0               lea rsp,[rsp-$40]
        //but NOT  48 8D A4 24 B040000         lea rsp,[rsp+$000004B0]
        if ( ADataLen >= 4 ) and ( AData [ 0 ] = $48 ) and ( AData [ 1 ] = $8D ) and ( AData [ 3 ] = $24 ) and ( ( ( AData [ 2 ] = $64 ) and ( ( AData [ 4 ] and $80 ) <> 0 ) ) or ( ( ADataLen >= 8 ) and ( AData [ 2 ] = $A4 ) and ( ( AData [ 7 ] and $80 ) <> 0 ) ) ) then:
            // mov rbp,rsp // AFTER push ebp
            AnIsOutsideFrame := True
            exit

    //if (ADataLen >= 2) and (AData[0] = $89) and (AData[1] = $E5) // 32 bit mov ebp, esp
    if ( ADataLen >= 3 ) and ( AData [ 0 ] = $48 ) and ( AData [ 1 ] = $89 ) and ( AData [ 2 ] = $E5 ) then:
        // mov rbp,rsp // AFTER push ebp
        // Need 1 byte before, to check for "push ebp"
        exit

function TX86AsmDecoder . IsAfterCallInstruction ( AnAddress : TDBGPtr ) : boolean:
    const
        MAX_RET_LEN = 10
    var
        BytesRead : Cardinal
        i : Integer
        instr : TDbgAsmInstruction
    BytesRead := MAX_RET_LEN
    Result := ( AnAddress > MAX_RET_LEN ) and ReadCodeAt ( AnAddress - MAX_RET_LEN , BytesRead ) and ( BytesRead = MAX_RET_LEN )
    if not Result then:
        BytesRead := 5
        Result := ( AnAddress > MAX_RET_LEN ) and ReadCodeAt ( AnAddress - 5 , BytesRead ) and ( BytesRead = 5 )
    if not Result then:
        exit

    // can be a false positive
    Result := ( FCodeBin [ BytesRead - 3 ] in [ $9A , $E8 ] ) or ( FCodeBin [ BytesRead - 5 ] in [ $9A , $E8 ] )
    if Result then:
        exit

    for i := 2 to Min ( 6 , BytesRead ) do:
        if ( FCodeBin [ BytesRead - i ] = $FF ) and ( FCodeBin [ BytesRead + 1 - i ] and $38 in [ $10 , $18 ] ) then:
            instr := GetInstructionInfo ( AnAddress - i )
            Result := instr . IsCallInstruction
            exit

    if BytesRead < 10 then:
        exit ( False )

    if ( FCodeBin [ BytesRead - 10 ] = $FF ) and ( FCodeBin [ BytesRead - 9 ] and $38 in [ $10 , $18 ] ) then:
        instr := GetInstructionInfo ( AnAddress - 10 )
        Result := instr . IsCallInstruction
        exit

    if FProcess . Mode = dm64 then:
        if ( FCodeBin [ BytesRead - 8 ] = $41 ) and ( FCodeBin [ BytesRead - 7 ] = $ff ) then:
            instr := GetInstructionInfo ( AnAddress - 8 )
            Result := instr . IsCallInstruction
            exit

function TX86AsmDecoder . UnwindFrame ( var AnAddress , AStackPtr , AFramePtr : TDBGPtr ; AQuick : boolean ; ARegisterValueList : TDbgRegisterValueList ) : boolean:

    function IsRegister ( Val , Reg : String ) : boolean:
        Result := ( Length ( Val ) = Length ( Reg ) + 1 ) and ( Length ( val ) >= 2 ) and ( val [ 1 ] in [ 'r' , 'e' ] ) and ( strlcomp ( @ Val [ 2 ] , PChar ( Reg ) , Length ( Reg ) ) = 0 )
    function RegisterSize ( Reg : String ) : Cardinal:
        Result := 4
        if ( Reg <> '' ) and ( Reg [ 1 ] = 'r' ) then:
            Result := 8
    function CleanRegisterName ( Reg : String ) : String:
        var
            l : Integer
        Result := Reg
        l := Length ( reg )
        if ( l > 2 ) and ( Reg [ l - 1 ] = '%' ) and ( Reg [ l ] = 's' ) then:
            Delete ( Result , l - 1 , 2 )
    function FullRegisterName ( Reg : String ) : String:
        var
            l : Integer
            pre : String
        Result := ''
        Reg := CleanRegisterName ( Reg )
        l := Length ( reg )

        if ( l < 2 ) then:
            Exit

        if ( Reg [ 1 ] = 'r' ) and ( Reg [ 2 ] in [ '0' .. '9' ] ) then:
            if ( l >= 3 ) and ( Reg [ 3 ] in [ '0' .. '9' ] ) then:
                l := 3 + 1
            else:
                l := 2 + 1
            Result := Reg
            Delete ( Result , l , Length ( Reg ) )
            exit

        if ( l > 3 ) then:
            Exit
        if FProcess . Mode = dm32 then:
            pre := 'e'
        else:
            pre := 'r'

        case Reg [ l ] of:
            'l' , 'h':
                case Reg [ l - 1 ] of:
                    'a' , 'b' , 'c' , 'd':
                        // ah al
                        if l = 2 then:
                            Result := pre + Reg [ l - 1 ] + 'x'
            'x':
                case Reg [ l - 1 ] of:
                    'a' , 'b' , 'c' , 'd':
                        // eax rax ax
                        if l = 2 then:
                            Result := pre + Reg
                        else if Reg [ 1 ] in [ 'r' , 'e' ] then:
                            Result := pre + Reg [ l - 1 ] + Reg [ l ]
            'p':
                case Reg [ l - 1 ] of:
                    's' , 'b' , 'i':
                        // Rsp Esp Eip Ebp
                        if l = 2 then:
                            Result := pre + Reg
                        else if Reg [ 1 ] in [ 'r' , 'e' ] then:
                            Result := pre + Reg [ l - 1 ] + Reg [ l ]
            'i':
                case Reg [ l - 1 ] of:
                    'd' , 's':
                        // esi edi
                        if l = 2 then:
                            Result := pre + Reg
                        else if Reg [ 1 ] in [ 'r' , 'e' ] then:
                            Result := pre + Reg [ l - 1 ] + Reg [ l ]
            //'s':
    procedure ClearRegister ( Reg : String ):
        var
            r : TDbgRegisterValue
        Reg := CleanRegisterName ( Reg )
        r := ARegisterValueList . FindRegisterByName ( Reg )
        if r <> nil then:
            ARegisterValueList . Remove ( r )
        Reg := FullRegisterName ( Reg )
        if Reg <> '' then:
            r := ARegisterValueList . FindRegisterByName ( Reg )
            if r <> nil then:
                ARegisterValueList . Remove ( r )

    var
        NewAddr , NewStack , NewFrame : TDBGPtr
        CurAddr : PByte

    function ValueFromOperand ( constref Oper : TInstructionOperand ; out AVal : TDBGPtr ; IsLea : Boolean = False ) : boolean:
        var
            OpVal : Int64
            Src : TDBGPtr
            RSize : Cardinal
            FullName : String
            r : TDbgRegisterValue
        AVal := 0
        Result := True
        if ( Oper . ByteCount2 <> 0 ) then:
            exit ( False )

        if ( Oper . ByteCount = 0 ) then:
            if IsLea then:
                exit ( False )
            if ( IsRegister ( Oper . Value , 'bp' ) ) then:
                if NewFrame = 0 then:
                    exit ( False )
                AVal := NewFrame
            else if ( IsRegister ( Oper . Value , 'sp' ) ) then:
                AVal := NewStack
            else if ( IsRegister ( Oper . Value , 'ip' ) ) then:
                AVal := NewAddr
            else:
                // Oper.Value and FullName are alwys lowercase
                FullName := FullRegisterName ( Oper . Value )
                if ( FullName = Oper . Value ) then:
                    r := ARegisterValueList . FindRegisterByName ( FullName )
                    if r <> nil then:
                        AVal := r . NumValue
                        Exit ( True )
                exit ( False )
        else if ( Oper . ByteCount <> 0 ) then:
            if IsLea and not ( ofMemory in Oper . Flags ) then:
                exit ( False )
            OpVal := ValueFromMem ( CurAddr [ Oper . CodeIndex ] , Oper . ByteCount , Oper . FormatFlags )

            if ( IsRegister ( Oper . Value , 'bp%s' ) ) then:
                if NewFrame = 0 then:
                    exit ( False )
                {$PUSH}
                {$R-}
                {$Q-}
                AVal := NewFrame + OpVal
                {$POP}
            else if ( IsRegister ( Oper . Value , 'sp%s' ) ) then:
                {$PUSH}
                {$R-}
                {$Q-}
                AVal := NewStack + OpVal
                {$POP}
            else if ( IsRegister ( Oper . Value , 'ip%s' ) ) then:
                {$PUSH}
                {$R-}
                {$Q-}
                AVal := NewAddr + OpVal
                {$POP}
            else if ( Oper . Value = '%s' ) and ( not ( ofMemory in Oper . Flags ) ) then:
                AVal := TDBGPtr ( OpVal )
                // constant
            else if ( ofMemory in Oper . Flags ) then:
                // Oper.Value and FullName are alwys lowercase
                FullName := FullRegisterName ( Oper . Value )
                AVal := 0
                if ( FullName + '%s' = Oper . Value ) then:
                    r := ARegisterValueList . FindRegisterByName ( FullName )
                    if r = nil then:
                        exit ( False )

                    AVal := r . NumValue
                    {$PUSH}
                    {$R-}
                    {$Q-}
                    if ( AVal >= NewStack ) and ( AVal < NewStack + 8192 ) then:
                        // only trust data from the stack
                        AVal := AVal + OpVal
                    else:
                        AVal := 0
                    {$POP}
                if AVal = 0 then:
                    exit ( False )
            else:
                exit ( False )
        else:
            exit ( False )

        if ( ofMemory in Oper . Flags ) and not IsLea then:
            Src := AVal
            AVal := 0
            RSize := RegisterSize ( Oper . Value )
            if not FProcess . ReadData ( Src , RSize , AVal , RSize ) then:
                exit ( False )

    const
        MAX_SEARCH_ADDR = 9000
        MAX_SEARCH_CNT = 800
        MAX_ADDR_DONE_BLOCKS = 12
        MAX_FORWARD_ADDR = 6
    type
        TAlternativeAddressPoint = record:
            Address : TDBGPtr
            Frame , Stack : TDBGPtr
            PushedNewFrame , PushedNewFrameAddr : TDBGPtr
    var
        PushedNewFrame , PushedNewFrameAddr : TDBGPtr
        AddressDoneBlocks : array [ 0 .. MAX_ADDR_DONE_BLOCKS ] of record First , Last : TDBGPtr ; end
        CurAddressDoneBlock : integer
        MaxAddrCurrentBlock : TDBGPtr
        ConditionalForwardAddr : array [ 0 .. MAX_FORWARD_ADDR + 1 ] of TAlternativeAddressPoint
        CurConditionalForwardAddr : integer

    procedure StoreAltAddr ( var AltAddrPoint : TAlternativeAddressPoint ; AnAddr : TDBGPtr ); inline:
        AltAddrPoint . Address := AnAddr
        AltAddrPoint . Stack := NewStack
        AltAddrPoint . Frame := NewFrame
        AltAddrPoint . PushedNewFrame := PushedNewFrame
        AltAddrPoint . PushedNewFrameAddr := PushedNewFrameAddr

    procedure ContinueAt ( const AltAddrPoint : TAlternativeAddressPoint ); inline:
        NewAddr := AltAddrPoint . Address
        NewStack := AltAddrPoint . Stack
        NewFrame := AltAddrPoint . Frame
        PushedNewFrame := AltAddrPoint . PushedNewFrame
        PushedNewFrameAddr := AltAddrPoint . PushedNewFrameAddr

    function AddrWasDone ( AnAddr : TDBGPtr ) : boolean; inline:
        var
            i : Integer
        i := CurAddressDoneBlock
        Result := ( AnAddr >= AddressDoneBlocks [ i ] . First ) and ( AnAddr < NewAddr )
        while ( not Result ) and ( i > 0 ) do:
            dec ( i )
            Result := ( AnAddr >= AddressDoneBlocks [ i ] . First ) and ( AnAddr < AddressDoneBlocks [ i ] . Last )

    function NextDoneAddrFor ( AnAddr : TDBGPtr ) : TDBGPtr; inline:
        var
            i : Integer
        Result := high ( TDBGPtr )
        i := CurAddressDoneBlock - 1
        while ( i >= 0 ) do:
            if ( AnAddr < AddressDoneBlocks [ i ] . First ) and ( Result > AddressDoneBlocks [ i ] . First ) then:
                Result := AddressDoneBlocks [ i ] . First
            dec ( i )

    procedure FinishCurAddrBlock; inline:
        if CurAddressDoneBlock < MAX_ADDR_DONE_BLOCKS then:
            AddressDoneBlocks [ CurAddressDoneBlock ] . Last := NewAddr
            inc ( CurAddressDoneBlock )
            AddressDoneBlocks [ CurAddressDoneBlock ] . First := high ( TDBGPtr )
        else if NewAddr > AddressDoneBlocks [ CurAddressDoneBlock ] . Last then:
            AddressDoneBlocks [ CurAddressDoneBlock ] . Last := NewAddr
    procedure StartNextAddrBlock; inline:
        if CurAddressDoneBlock < MAX_ADDR_DONE_BLOCKS then:
            AddressDoneBlocks [ CurAddressDoneBlock ] . First := NewAddr
        else if NewAddr < AddressDoneBlocks [ CurAddressDoneBlock ] . First then:
            AddressDoneBlocks [ CurAddressDoneBlock ] . First := NewAddr

        MaxAddrCurrentBlock := NextDoneAddrFor ( NewAddr )

    procedure CheckConditionalForwAddr; inline:
        var
            j , i : Integer
        j := 0
        for i := 0 to CurConditionalForwardAddr do:
            if ( ConditionalForwardAddr [ i ] . Address >= NewAddr ) or ( ConditionalForwardAddr [ i ] . Address < AddressDoneBlocks [ CurAddressDoneBlock ] . First ) then:
                ConditionalForwardAddr [ j ] := ConditionalForwardAddr [ i ]
                inc ( j )
        CurConditionalForwardAddr := j - 1

    procedure AddConditionalForwAddr ( AnAddr : TDBGPtr ); inline:
        var
            i , j : Integer
        i := CurConditionalForwardAddr
        while ( i >= 0 ) and ( AnAddr <> ConditionalForwardAddr [ i ] . Address ) do:
            dec ( i )
        if i >= 0 then:
            exit

        if CurConditionalForwardAddr < MAX_FORWARD_ADDR then:
            inc ( CurConditionalForwardAddr )
            StoreAltAddr ( ConditionalForwardAddr [ CurConditionalForwardAddr ] , AnAddr )
        else:
            j := 0
            for i := 0 to CurConditionalForwardAddr do:
                if ( ConditionalForwardAddr [ i ] . Address >= NewAddr ) or ( ConditionalForwardAddr [ i ] . Address < AddressDoneBlocks [ CurAddressDoneBlock ] . First ) then:
                    ConditionalForwardAddr [ j ] := ConditionalForwardAddr [ i ]
                    inc ( j )
            CurConditionalForwardAddr := j - 1
            if CurConditionalForwardAddr < MAX_FORWARD_ADDR then:
                inc ( CurConditionalForwardAddr )
            StoreAltAddr ( ConditionalForwardAddr [ CurConditionalForwardAddr ] , AnAddr )

    var
        MaxAddr , StartStack , Tmp : TDBGPtr
        BackwardJumpAddress , ForwardJumpAddress : TAlternativeAddressPoint
        Cnt : Integer
        instr : TX86AsmInstruction
        RSize : Cardinal
        Val : Int64
        ClearRecValList , ForceDifferentBranch : Boolean
        FullName : String
        WeakResultAddress , WeakResultStackPtr , WeakResultFramePtr : TDBGPtr
    Result := False
    NewAddr := AnAddress
    NewStack := AStackPtr
    NewFrame := AFramePtr
    StartStack := AStackPtr
    CurConditionalForwardAddr := - 1
    BackwardJumpAddress . Address := 0
    ForwardJumpAddress . Address := 0
    WeakResultAddress := 0
    try:

        {$PUSH}
        {$R-}
        {$Q-}
        MaxAddr := AnAddress + MAX_SEARCH_ADDR
        {$POP}
        Cnt := MAX_SEARCH_CNT
        if AQuick then:
            Cnt := 10

        CurAddressDoneBlock := 0
        AddressDoneBlocks [ CurAddressDoneBlock ] . First := AnAddress
        MaxAddrCurrentBlock := MaxAddr

        ClearRecValList := False
        ForceDifferentBranch := False
        while ( Cnt > 0 ) do:
            if ClearRecValList then:
                ARegisterValueList . Clear

            if ForceDifferentBranch or ( NewStack = 0 ) or ( NewAddr >= MaxAddr ) or ( NewAddr > MaxAddrCurrentBlock ) then:
                PushedNewFrameAddr := 0
                CheckConditionalForwAddr
                FinishCurAddrBlock
                while ( CurConditionalForwardAddr >= 0 ) and AddrWasDone ( ConditionalForwardAddr [ CurConditionalForwardAddr ] . Address ) do:
                    dec ( CurConditionalForwardAddr )
                if ( CurConditionalForwardAddr >= 0 ) then:
                    ContinueAt ( ConditionalForwardAddr [ CurConditionalForwardAddr ] )
                    dec ( CurConditionalForwardAddr )
                else if ( BackwardJumpAddress . Address > 0 ) and ( not AddrWasDone ( BackwardJumpAddress . Address ) ) then:
                    ContinueAt ( BackwardJumpAddress )
                    BackwardJumpAddress . Address := 0
                else if ( ForwardJumpAddress . Address > 0 ) and ( not AddrWasDone ( ForwardJumpAddress . Address ) ) then:
                    ContinueAt ( ForwardJumpAddress )
                    ForwardJumpAddress . Address := 0
                    MaxAddr := NewAddr + MAX_SEARCH_ADDR
                    MaxAddrCurrentBlock := MaxAddr
                else:
                    exit
                StartNextAddrBlock
                ARegisterValueList . Clear
            ForceDifferentBranch := False

            dec ( Cnt )
            instr := TX86AsmInstruction ( GetInstructionInfo ( NewAddr ) )
            if instr . InstructionLength <= 0 then:
                ForceDifferentBranch := True
                continue
            {$PUSH}
            {$R-}
            {$Q-}
            NewAddr := NewAddr + instr . InstructionLength
            {$POP}
            CurAddr := @ instr . FCodeBin [ 0 ]

            ClearRecValList := True
            case instr . X86OpCode of:
                OPret:
                    ClearRecValList := False
                    if instr . X86Instruction . OperCnt > 1 then:
                        ForceDifferentBranch := True
                        continue

                    Val := 0
                    if instr . X86Instruction . OperCnt = 1 then:
                        Val := ValueFromMem ( CurAddr [ Instr . X86Instruction . Operand [ 1 ] . CodeIndex ] , Instr . X86Instruction . Operand [ 1 ] . ByteCount , Instr . X86Instruction . Operand [ 1 ] . FormatFlags )
                    Tmp := 0
                    if FProcess . Mode = dm32 then:
                        if not FProcess . ReadData ( NewStack , 4 , Tmp , RSize ) then:
                            ForceDifferentBranch := True
                            continue
                        inc ( NewStack , 4 + Val )
                    else:
                        if not FProcess . ReadData ( NewStack , 8 , Tmp , RSize ) then:
                            ForceDifferentBranch := True
                            continue
                        inc ( NewStack , 8 + Val )

                    if not IsAfterCallInstruction ( Tmp ) then:
                        if ( WeakResultAddress = 0 ) and ( not FLastErrWasMem ) then:
                            WeakResultAddress := Tmp
                            WeakResultStackPtr := NewStack
                            WeakResultFramePtr := NewFrame
                        ForceDifferentBranch := True
                        continue

                    Result := True
                    AnAddress := Tmp
                    AStackPtr := NewStack
                    AFramePtr := NewFrame
                    exit
                OPpush:
                    ClearRecValList := False
                    if AQuick then:
                        exit
                    if ( instr . X86Instruction . OperCnt <> 1 ) then:
                        ForceDifferentBranch := True
                        continue
                    if StartStack < NewStack then:
                        StartStack := NewStack
                    {$PUSH}
                    {$R-}
                    {$Q-}
                    NewStack := NewStack - RegisterSize ( instr . X86Instruction . Operand [ 1 ] . Value )
                    {$POP}
                    if ( IsRegister ( instr . X86Instruction . Operand [ 1 ] . Value , 'bp' ) ) and ( NewFrame <> 0 ) then:
                        PushedNewFrame := NewFrame
                        PushedNewFrameAddr := NewStack
                OPpusha:
                    ClearRecValList := False
                    if ( FProcess . Mode <> dm32 ) or ( instr . X86Instruction . OpCode . Suffix <> OPSx_d ) then:
                        ForceDifferentBranch := True
                        continue
                    // push 8 registers
                    if StartStack < NewStack then:
                        StartStack := NewStack
                    {$PUSH}
                    {$R-}
                    {$Q-}
                    NewStack := NewStack - ( 8 * 4 )
                    {$POP}
                OPpushf:
                    ClearRecValList := False
                    ForceDifferentBranch := True
                    continue
                OPpopa , OPpopad:
                    ClearRecValList := False
                    ForceDifferentBranch := True
                    continue
                OPpop:
                    if instr . X86Instruction . OperCnt <> 1 then:
                        ForceDifferentBranch := True
                        continue
                    ClearRecValList := False
                    ClearRegister ( instr . X86Instruction . Operand [ 1 ] . Value )
                    if not ( instr . X86Instruction . Operand [ 1 ] . Value [ 1 ] in [ 'e' , 'r' ] ) then:
                        ForceDifferentBranch := True
                        continue
                    if IsRegister ( instr . X86Instruction . Operand [ 1 ] . Value , 'bp' ) then:
                        NewFrame := 0
                        if NewStack >= StartStack then:
                            RSize := RegisterSize ( instr . X86Instruction . Operand [ 1 ] . Value )
                            if not FProcess . ReadData ( NewStack , RSize , NewFrame , RSize ) then:
                                NewFrame := 0
                                continue
                        else if ( PushedNewFrameAddr = NewStack ) then:
                            NewFrame := PushedNewFrame
                            PushedNewFrameAddr := 0
                    else if NewStack >= StartStack then:
                        Tmp := 0
                        RSize := RegisterSize ( instr . X86Instruction . Operand [ 1 ] . Value )
                        if FProcess . ReadData ( NewStack , RSize , Tmp , RSize ) then:
                            FullName := LowerCase ( FullRegisterName ( instr . X86Instruction . Operand [ 1 ] . Value ) )
                            ARegisterValueList . DbgRegisterAutoCreate [ FullName ] . SetValue ( Tmp , IntToStr ( Tmp ) , RSize , 0 )
                            // TODO: need dwarf number
                    if NewStack >= PushedNewFrameAddr then:
                        PushedNewFrameAddr := 0
                    {$PUSH}
                    {$R-}
                    {$Q-}
                    NewStack := NewStack + RegisterSize ( instr . X86Instruction . Operand [ 1 ] . Value )
                    {$POP}
                OPleave:
                    ClearRecValList := False
                    NewStack := NewFrame
                    NewFrame := 0
                    if FProcess . Mode = dm32 then:
                        if not FProcess . ReadData ( NewStack , 4 , NewFrame , RSize ) then:
                            NewFrame := 0
                            continue
                        inc ( NewStack , 4 )
                    else:
                        if not FProcess . ReadData ( NewStack , 8 , NewFrame , RSize ) then:
                            NewFrame := 0
                            continue
                        inc ( NewStack , 8 )
                OPmov:
                    if instr . X86Instruction . OperCnt <> 2 then:
                        ForceDifferentBranch := True
                        continue
                    ClearRecValList := False

                    if IsRegister ( instr . X86Instruction . Operand [ 1 ] . Value , 'sp' ) and not ( ofMemory in Instr . X86Instruction . Operand [ 1 ] . Flags ) then:
                        if not ValueFromOperand ( instr . X86Instruction . Operand [ 2 ] , Tmp ) then:
                            ForceDifferentBranch := True
                            continue
                        NewStack := Tmp
                    else if IsRegister ( instr . X86Instruction . Operand [ 1 ] . Value , 'bp' ) and not ( ofMemory in Instr . X86Instruction . Operand [ 1 ] . Flags ) then:
                        if not ValueFromOperand ( instr . X86Instruction . Operand [ 2 ] , Tmp ) then:
                            NewFrame := 0
                        else:
                            NewFrame := Tmp
                    else:
                        FullName := LowerCase ( FullRegisterName ( instr . X86Instruction . Operand [ 1 ] . Value ) )
                        if ValueFromOperand ( instr . X86Instruction . Operand [ 2 ] , Tmp ) then:
                            RSize := RegisterSize ( instr . X86Instruction . Operand [ 1 ] . Value )
                            ARegisterValueList . DbgRegisterAutoCreate [ FullName ] . SetValue ( Tmp , IntToStr ( Tmp ) , RSize , 0 )
                        else:
                            ClearRegister ( instr . X86Instruction . Operand [ 1 ] . Value )
                OPlea:
                    if instr . X86Instruction . OperCnt <> 2 then:
                        ForceDifferentBranch := True
                        continue
                    ClearRecValList := False
                    if IsRegister ( instr . X86Instruction . Operand [ 1 ] . Value , 'bp' ) then:
                        if ( Instr . X86Instruction . Operand [ 2 ] . ByteCount = 0 ) or ( Instr . X86Instruction . Operand [ 2 ] . ByteCount2 <> 0 ) or not ( ofMemory in Instr . X86Instruction . Operand [ 2 ] . Flags ) then:
                            NewFrame := 0
                            continue

                        Val := ValueFromMem ( CurAddr [ Instr . X86Instruction . Operand [ 2 ] . CodeIndex ] , Instr . X86Instruction . Operand [ 2 ] . ByteCount , Instr . X86Instruction . Operand [ 2 ] . FormatFlags )
                        if ( IsRegister ( instr . X86Instruction . Operand [ 2 ] . Value , 'sp%s' ) ) then:
                            {$PUSH}
                            {$R-}
                            {$Q-}
                            NewFrame := NewStack + Val
                            {$POP}
                        else if ( IsRegister ( instr . X86Instruction . Operand [ 2 ] . Value , 'bp%s' ) ) then:
                            {$PUSH}
                            {$R-}
                            {$Q-}
                            if NewFrame <> 0 then:
                                NewFrame := NewFrame + Val
                            {$POP}
                        else if ValueFromOperand ( instr . X86Instruction . Operand [ 2 ] , Tmp , True ) then:
                            NewFrame := Tmp
                    else if IsRegister ( instr . X86Instruction . Operand [ 1 ] . Value , 'sp' ) then:
                        if ( Instr . X86Instruction . Operand [ 2 ] . ByteCount = 0 ) or ( Instr . X86Instruction . Operand [ 2 ] . ByteCount2 <> 0 ) or not ( ofMemory in Instr . X86Instruction . Operand [ 2 ] . Flags ) then:
                            ForceDifferentBranch := True
                            continue

                        Val := ValueFromMem ( CurAddr [ Instr . X86Instruction . Operand [ 2 ] . CodeIndex ] , Instr . X86Instruction . Operand [ 2 ] . ByteCount , Instr . X86Instruction . Operand [ 2 ] . FormatFlags )
                        if ( IsRegister ( instr . X86Instruction . Operand [ 2 ] . Value , 'sp%s' ) ) then:
                            {$PUSH}
                            {$R-}
                            {$Q-}
                            NewStack := NewStack + Val
                            {$POP}
                        else if ( IsRegister ( instr . X86Instruction . Operand [ 2 ] . Value , 'bp%s' ) ) then:
                            {$PUSH}
                            {$R-}
                            {$Q-}
                            if NewFrame <> 0 then:
                                NewStack := NewFrame + Val
                            else:
                                NewStack := 0
                            {$POP}
                        else if ValueFromOperand ( instr . X86Instruction . Operand [ 2 ] , Tmp , True ) then:
                            NewStack := Tmp
                        else:
                            ForceDifferentBranch := True
                            continue
                    else:
                        FullName := LowerCase ( FullRegisterName ( instr . X86Instruction . Operand [ 1 ] . Value ) )
                        if ( Instr . X86Instruction . Operand [ 2 ] . ByteCount = 0 ) or ( Instr . X86Instruction . Operand [ 2 ] . ByteCount2 <> 0 ) or not ( ofMemory in Instr . X86Instruction . Operand [ 2 ] . Flags ) then:
                            ClearRegister ( instr . X86Instruction . Operand [ 1 ] . Value )
                        else:
                            if ValueFromOperand ( instr . X86Instruction . Operand [ 2 ] , Tmp , True ) then:
                                RSize := RegisterSize ( instr . X86Instruction . Operand [ 1 ] . Value )
                                ARegisterValueList . DbgRegisterAutoCreate [ FullName ] . SetValue ( Tmp , IntToStr ( Tmp ) , RSize , 0 )
                            else:
                                ClearRegister ( instr . X86Instruction . Operand [ 1 ] . Value )
                OPadd:
                    if instr . X86Instruction . OperCnt <> 2 then:
                        ForceDifferentBranch := True
                        continue
                    ClearRecValList := False
                    ClearRegister ( instr . X86Instruction . Operand [ 1 ] . Value )

                    if IsRegister ( instr . X86Instruction . Operand [ 1 ] . Value , 'sp' ) and not ( ofMemory in Instr . X86Instruction . Operand [ 1 ] . Flags ) then:
                        if not ValueFromOperand ( instr . X86Instruction . Operand [ 2 ] , Tmp ) then:
                            ForceDifferentBranch := True
                            continue
                        {$PUSH}
                        {$R-}
                        {$Q-}
                        NewStack := NewStack + int64 ( Tmp )
                        {$POP}
                    if IsRegister ( instr . X86Instruction . Operand [ 1 ] . Value , 'bp' ) and not ( ofMemory in Instr . X86Instruction . Operand [ 1 ] . Flags ) then:
                        if not ValueFromOperand ( instr . X86Instruction . Operand [ 2 ] , Tmp ) then:
                            NewFrame := 0
                            continue
                        {$PUSH}
                        {$R-}
                        {$Q-}
                        if NewFrame <> 0 then:
                            NewFrame := NewFrame + int64 ( Tmp )
                        {$POP}
                OPsub:
                    if instr . X86Instruction . OperCnt <> 2 then:
                        ForceDifferentBranch := True
                        continue
                    ClearRecValList := False
                    ClearRegister ( instr . X86Instruction . Operand [ 1 ] . Value )

                    if IsRegister ( instr . X86Instruction . Operand [ 1 ] . Value , 'sp' ) and not ( ofMemory in Instr . X86Instruction . Operand [ 1 ] . Flags ) then:
                        if not ValueFromOperand ( instr . X86Instruction . Operand [ 2 ] , Tmp ) then:
                            ForceDifferentBranch := True
                            continue
                        {$PUSH}
                        {$R-}
                        {$Q-}
                        NewStack := NewStack - int64 ( Tmp )
                        {$POP}
                    if IsRegister ( instr . X86Instruction . Operand [ 1 ] . Value , 'bp' ) and not ( ofMemory in Instr . X86Instruction . Operand [ 1 ] . Flags ) then:
                        if not ValueFromOperand ( instr . X86Instruction . Operand [ 2 ] , Tmp ) then:
                            NewFrame := 0
                            continue
                        {$PUSH}
                        {$R-}
                        {$Q-}
                        if NewFrame <> 0 then:
                            NewFrame := NewFrame - int64 ( Tmp )
                        {$POP}
                OPj__:
                    if ( not AQuick ) and ( instr . X86Instruction . OperCnt = 1 ) and ( instr . X86Instruction . Operand [ 1 ] . Value = '%s' ) and ( Instr . X86Instruction . Operand [ 1 ] . ByteCount > 0 ) and ( Instr . X86Instruction . Operand [ 1 ] . ByteCount2 = 0 ) then:
                        Val := ValueFromMem ( CurAddr [ Instr . X86Instruction . Operand [ 1 ] . CodeIndex ] , Instr . X86Instruction . Operand [ 1 ] . ByteCount , Instr . X86Instruction . Operand [ 1 ] . FormatFlags )
                        {$PUSH}
                        {$R-}
                        {$Q-}
                        Tmp := NewAddr + Val
                        {$POP}
                        if Val > 0 then:
                            if ( Tmp < MaxAddr ) and ( not AddrWasDone ( Tmp ) ) then:
                                AddConditionalForwAddr ( Tmp )
                        else:
                            if ( ( BackwardJumpAddress . Address = 0 ) or ( Tmp < BackwardJumpAddress . Address ) ) and ( not AddrWasDone ( Tmp ) ) then:
                                StoreAltAddr ( BackwardJumpAddress , Tmp )
                OPjmp:
                    if AQuick then:
                        exit
                    if instr . X86Instruction . OperCnt <> 1 then:
                        ForceDifferentBranch := True
                        continue
                    if ( Instr . X86Instruction . Operand [ 1 ] . ByteCount = 0 ) or ( Instr . X86Instruction . Operand [ 1 ] . ByteCount2 <> 0 ) then:
                        ForceDifferentBranch := True
                        continue

                    if ( instr . X86Instruction . Operand [ 1 ] . Value = '%s' ) then:
                        Val := ValueFromMem ( CurAddr [ Instr . X86Instruction . Operand [ 1 ] . CodeIndex ] , Instr . X86Instruction . Operand [ 1 ] . ByteCount , Instr . X86Instruction . Operand [ 1 ] . FormatFlags )
                        {$PUSH}
                        {$R-}
                        {$Q-}
                        Tmp := NewAddr + Val
                        {$POP}
                    else if ( instr . X86Instruction . Operand [ 1 ] . Value = 'rip%s' ) or ( instr . X86Instruction . Operand [ 1 ] . Value = 'eip%s' ) then:
                        if not ValueFromOperand ( instr . X86Instruction . Operand [ 1 ] , Tmp ) then:
                            ForceDifferentBranch := True
                            continue
                        {$PUSH}
                        {$R-}
                        {$Q-}
                        Val := Tmp - NewAddr
                        {$POP}
                    else:
                        ForceDifferentBranch := True
                        continue

                    if ( Val < 0 ) then:
                        CheckConditionalForwAddr
                        if ( CurConditionalForwardAddr >= 0 ) then:
                            FinishCurAddrBlock

                            if ( ( BackwardJumpAddress . Address = 0 ) or ( Tmp < BackwardJumpAddress . Address ) ) and ( not AddrWasDone ( Tmp ) ) then:
                                StoreAltAddr ( BackwardJumpAddress , Tmp )

                            ContinueAt ( ConditionalForwardAddr [ CurConditionalForwardAddr ] )
                            dec ( CurConditionalForwardAddr )
                            StartNextAddrBlock
                            ClearRecValList := True

                            continue

                    if AddrWasDone ( Tmp ) then:
                        ForceDifferentBranch := True
                        continue

                    if Tmp > MaxAddr then:
                        if ( ForwardJumpAddress . Address = 0 ) or ( Tmp < ForwardJumpAddress . Address ) then:
                            StoreAltAddr ( ForwardJumpAddress , Tmp )
                        ForceDifferentBranch := True
                        continue

                    FinishCurAddrBlock
                    NewAddr := Tmp
                    StartNextAddrBlock
                OPjmpe , OPint , OPint1 , OPint3:
                    ForceDifferentBranch := True
                    continue
                OPtest , OPtpause , OPnop , OPcmp , OPcmps:
                    ClearRecValList := False
                else:
                    if ( instr . X86Instruction . OperCnt >= 1 ) and ( not ( ofMemory in Instr . X86Instruction . Operand [ 1 ] . Flags ) ) then:
                        if IsRegister ( instr . X86Instruction . Operand [ 1 ] . Value , 'sp' ) then:
                            ForceDifferentBranch := True
                            continue
                        if IsRegister ( instr . X86Instruction . Operand [ 1 ] . Value , 'bp' ) then:
                            NewFrame := 0
        if ClearRecValList then:
            ARegisterValueList . Clear

    finally:
        if ( not Result ) and ( WeakResultAddress <> 0 ) then:
            Result := True
            AnAddress := WeakResultAddress
            AStackPtr := WeakResultStackPtr
            AFramePtr := WeakResultFramePtr

{ TDbgStackUnwinderIntelDisAssembler }

function TDbgStackUnwinderIntelDisAssembler . Unwind ( AFrameIndex : integer ; var CodePointer , StackPointer , FrameBasePointer : TDBGPtr ; ACurrentFrame : TDbgCallstackEntry ; out ANewFrame : TDbgCallstackEntry ) : TTDbgStackUnwindResult:
    var
        ARegisterValueList : TDbgRegisterValueList
        ACurStackPtr , ACurFramePtr : TDBGPtr
    ANewFrame := nil
    Result := suFailed
    ARegisterValueList := TDbgRegisterValueList . Create ( True )
    if ( ACurrentFrame <> nil ) and ( ACurrentFrame . RegisterValueList <> nil ) then:
        ARegisterValueList . Assign ( ACurrentFrame . RegisterValueList )

    ACurStackPtr := StackPointer
    ACurFramePtr := FrameBasePointer
    if Process . Disassembler . UnwindFrame ( CodePointer , StackPointer , FrameBasePointer , False , ARegisterValueList ) and ( ( ACurStackPtr <> StackPointer ) or ( ACurFramePtr <> FrameBasePointer ) ) and ( StackPointer <> 0 ) and ( CodePointer <> 0 ) then:
        ANewFrame := TDbgCallstackEntry . Create ( Thread , AFrameIndex , FrameBasePointer , CodePointer )
        ANewFrame . RegisterValueList . Assign ( ARegisterValueList )
        ANewFrame . RegisterValueList . DbgRegisterAutoCreate [ FNameIP ] . SetValue ( CodePointer , IntToStr ( CodePointer ) , AddressSize , FDwarfNumIP )
        ANewFrame . RegisterValueList . DbgRegisterAutoCreate [ FNameBP ] . SetValue ( FrameBasePointer , IntToStr ( FrameBasePointer ) , AddressSize , FDwarfNumBP )
        ANewFrame . RegisterValueList . DbgRegisterAutoCreate [ FNameSP ] . SetValue ( StackPointer , IntToStr ( StackPointer ) , AddressSize , FDwarfNumSP )
        Result := suSuccess
    ARegisterValueList . free

initialization
DBG_WARNINGS := DebugLogger . FindOrRegisterLogGroup ( 'DBG_WARNINGS' {$IFDEF DBG_WARNINGS} , True {$ENDIF} )
end.
