(*******************************************************************
 *
 *  TTInterp.pas                                              2.1
 *
 *  TrueType bytecode intepreter.
 *
 *  Copyright 1996 David Turner, Robert Wilhelm and Werner Lemberg
 *
 *  This file is part of the FreeType project, and may only be used
 *  modified and distributed under the terms of the FreeType project
 *  license, LICENSE.TXT. By continuing to use, modify or distribute
 *  this file you indicate that you have read the license and
 *  understand and accept it fully.
 *
 *  Changes between 2.1 and 2.0 :
 *
 *  - Moved into TInterpreter class
 *  - Multithreading should be possible
 *  - Error log
 *  - Dynamic stack size
 *
 *  Changes between 2.0 and 1.2 :
 *
 *  - Lots, lots, of changes : This version is not re-entrant,
 *    but much faster.
 *
 *
 ******************************************************************)

unit TTInterp

interface

{$R-}
// TODO: Fix out-of-bounds accesses.
{$mode Delphi}

uses SysUtils , Classes , TTCalc , TTTypes , TTMemory , TTObjs

function Run_Ins ( exec : PExec_Context ; AErrorLog : boolean = false ) : TError
(* Run the interpreter with the current code range and IP *)

implementation

const
    maxStackSizeAllowed = 16000

const
    TT_Round_Off = 5
    TT_Round_To_Half_Grid = 0
    TT_Round_To_Grid = 1
    TT_Round_To_Double_Grid = 2
    TT_Round_Up_To_Grid = 4
    TT_Round_Down_To_Grid = 3
    TT_Round_Super = 6
    TT_ROund_Super_45 = 7

    TT_Flag_Touched_X = $02
    (* X touched flag *)
    TT_Flag_Touched_Y = $04
    (* Y touched flag *)

    TT_Flag_Touched_Both = TT_Flag_Touched_X or TT_FLag_Touched_Y

type
    TInstruction_Function = procedure ( args : PStorage ) of object

const
    Null_Vector : TT_Vector = ( x : 0 ; y : 0 )

type

    { TInterpreter }

    TInterpreter = class:
        private
        pEC : PExec_Context
        opcode : Byte
        (* current opcode              *)
        oplength : Int
        (* length of current opcode    *)
        opargs : Int
        (* number of arguments in opcode *)

        top : Int
        (* top of instance stack  *)
        new_top : Int
        (* new stack top after opc. exec *)
        callTop : Int
        (* top of call stack  *)

        enableLog : boolean
        instructionLog : TStringList

        Instruct_Dispatch : array [ 0 .. 255 ] of record name : string ; func : TInstruction_Function ; end
        function GetLastInstruction : string
        public
        constructor Create ( AContext : PExec_Context ; AEnableLog : boolean )
        destructor Destroy; override;
        function Run : TError
        property Context : PExec_Context read pEC
        property LastInstruction : string read GetLastInstruction

        private
        function NeedStackSize ( AValue : integer ) : TError; overload;
        function NeedStackSize ( AValue : integer ; var APointerInStack : PStorage ) : TError; overload;
        function Calc_Length : boolean
        procedure Compute_Funcs
        function Compute_Point_Displacement ( out x : TT_F26dot6 ; out y : TT_F26dot6 ; out zone : PGlyph_Zone ; out refp : Int ) : TError
        procedure Compute_Round ( round_mode : Byte )
        procedure Direct_Move ( zone : PGlyph_Zone ; point : Int ; distance : TT_F26dot6 )
        procedure Direct_Move_X ( zone : PGlyph_Zone ; point : Int ; distance : TT_F26dot6 )
        procedure Direct_Move_Y ( zone : PGlyph_Zone ; point : Int ; distance : TT_F26dot6 )
        function Dual_Project ( var P1 , P2 : TT_Vector ) : TT_F26dot6
        function Free_Project ( var P1 , P2 : TT_Vector ) : TT_F26dot6
        function GetShort : Short
        function Get_Current_Ratio : Long
        function Get_Ppem : Long
        function Goto_CodeRange ( aRange , aIP : Int ) : boolean
        procedure Ins_AA ( {%H-} args : PStorage )
        procedure Ins_ABS ( args : PStorage )
        procedure Ins_ADD ( args : PStorage )
        procedure Ins_ALIGNPTS ( args : PStorage )
        procedure Ins_ALIGNRP ( {%H-} args : PStorage )
        procedure Ins_AND ( args : PStorage )
        procedure Ins_CALL ( args : PStorage )
        procedure Ins_CEILING ( args : PStorage )
        procedure Ins_CINDEX ( args : PStorage )
        procedure Ins_CLEAR ( {%H-} args : PStorage )
        procedure Ins_DEBUG ( {%H-} args : PStorage )
        procedure Ins_DELTAC ( args : PStorage )
        procedure Ins_DELTAP ( args : PStorage )
        procedure Ins_DEPTH ( args : PStorage )
        procedure Ins_DIV ( args : PStorage )
        procedure Ins_DUP ( args : PStorage )
        procedure Ins_EIF ( {%H-} args : PStorage )
        procedure Ins_ELSE ( {%H-} args : PStorage )
        procedure Ins_ENDF ( {%H-} args : PStorage )
        procedure Ins_EQ ( args : PStorage )
        procedure Ins_EVEN ( args : PStorage )
        procedure Ins_FDEF ( args : PStorage )
        procedure Ins_FLIPOFF ( {%H-} args : PStorage )
        procedure Ins_FLIPON ( {%H-} args : PStorage )
        procedure Ins_FLIPPT ( {%H-} args : PStorage )
        procedure Ins_FLIPRGOFF ( args : PStorage )
        procedure Ins_FLIPRGON ( args : PStorage )
        procedure Ins_FLOOR ( args : PStorage )
        procedure Ins_GC ( args : PStorage )
        procedure Ins_GETINFO ( args : PStorage )
        procedure Ins_GFV ( args : PStorage )
        procedure Ins_GPV ( args : PStorage )
        procedure Ins_GT ( args : PStorage )
        procedure Ins_GTEQ ( args : PStorage )
        procedure Ins_IDEF ( args : PStorage )
        procedure Ins_IF ( args : PStorage )
        procedure Ins_INSTCTRL ( args : PStorage )
        procedure Ins_IP ( {%H-} args : PStorage )
        procedure Ins_ISECT ( args : PStorage )
        procedure Ins_IUP ( {%H-} args : PStorage )
        procedure Ins_JMPR ( args : PStorage )
        procedure Ins_JROF ( args : PStorage )
        procedure Ins_JROT ( args : PStorage )
        procedure Ins_LOOPCALL ( args : PStorage )
        procedure Ins_LT ( args : PStorage )
        procedure Ins_LTEQ ( args : PStorage )
        procedure Ins_MAX ( args : PStorage )
        procedure Ins_MD ( args : PStorage )
        procedure Ins_MDAP ( args : PStorage )
        procedure Ins_MDRP ( args : PStorage )
        procedure Ins_MIAP ( args : PStorage )
        procedure Ins_MIN ( args : PStorage )
        procedure Ins_MINDEX ( args : PStorage )
        procedure Ins_MIRP ( args : PStorage )
        procedure Ins_MPPEM ( args : PStorage )
        procedure Ins_MPS ( args : PStorage )
        procedure Ins_MSIRP ( args : PStorage )
        procedure Ins_MUL ( args : PStorage )
        procedure Ins_NEG ( args : PStorage )
        procedure Ins_NEQ ( args : PStorage )
        procedure Ins_NOT ( args : PStorage )
        procedure Ins_NPUSHB ( args : PStorage )
        procedure Ins_NPUSHW ( args : PStorage )
        procedure Ins_NROUND ( args : PStorage )
        procedure Ins_ODD ( args : PStorage )
        procedure Ins_OR ( args : PStorage )
        procedure Ins_POP ( {%H-} args : PStorage )
        procedure Ins_PUSHB ( args : PStorage )
        procedure Ins_PUSHW ( args : PStorage )
        procedure Ins_RCVT ( args : PStorage )
        procedure Ins_RDTG ( {%H-} args : PStorage )
        procedure Ins_ROFF ( {%H-} args : PStorage )
        procedure Ins_ROLL ( args : PStorage )
        procedure Ins_ROUND ( args : PStorage )
        procedure Ins_RS ( args : PStorage )
        procedure Ins_RTDG ( {%H-} args : PStorage )
        procedure Ins_RTG ( {%H-} args : PStorage )
        procedure Ins_RTHG ( {%H-} args : PStorage )
        procedure Ins_RUTG ( {%H-} args : PStorage )
        procedure Ins_S45ROUND ( args : PStorage )
        procedure Ins_SANGW ( {%H-} args : PStorage )
        procedure Ins_SCANCTRL ( args : PStorage )
        procedure Ins_SCANTYPE ( args : PStorage )
        procedure Ins_SCFS ( args : PStorage )
        procedure Ins_SCVTCI ( args : PStorage )
        procedure Ins_SDB ( args : PStorage )
        procedure Ins_SDPVTL ( args : PStorage )
        procedure Ins_SDS ( args : PStorage )
        procedure Ins_SFVFS ( args : PStorage )
        procedure Ins_SFVTCA ( {%H-} args : PStorage )
        procedure Ins_SFVTL ( args : PStorage )
        procedure Ins_SFVTPV ( {%H-} args : PStorage )
        procedure Ins_SHC ( args : PStorage )
        procedure Ins_SHP ( {%H-} args : PStorage )
        procedure Ins_SHPIX ( args : PStorage )
        procedure Ins_SHZ ( args : PStorage )
        procedure Ins_SLOOP ( args : PStorage )
        procedure Ins_SMD ( args : PStorage )
        procedure Ins_SPVFS ( args : PStorage )
        procedure Ins_SPVTCA ( {%H-} args : PStorage )
        procedure Ins_SPVTL ( args : PStorage )
        procedure Ins_SROUND ( args : PStorage )
        procedure Ins_SRP0 ( args : PStorage )
        procedure Ins_SRP1 ( args : PStorage )
        procedure Ins_SRP2 ( args : PStorage )
        procedure Ins_SSW ( args : PStorage )
        procedure Ins_SSWCI ( args : PStorage )
        procedure Ins_SUB ( args : PStorage )
        procedure Ins_SVTCA ( {%H-} args : PStorage )
        procedure Ins_SWAP ( args : PStorage )
        function Ins_SxVTL ( aIdx1 : Int ; aIdx2 : Int ; aOpc : Int ; var Vec : TT_UnitVector ) : boolean
        procedure Ins_SZP0 ( args : PStorage )
        procedure Ins_SZP1 ( args : PStorage )
        procedure Ins_SZP2 ( args : PStorage )
        procedure Ins_SZPS ( args : PStorage )
        procedure Ins_UNKNOWN ( {%H-} args : PStorage )
        procedure Ins_UTP ( args : PStorage )
        procedure Ins_WCVTF ( args : PStorage )
        procedure Ins_WCVTP ( args : PStorage )
        procedure Ins_WS ( args : PStorage )
        procedure Move_CVT ( index : Int ; value : TT_F26Dot6 )
        procedure Move_CVT_Stretched ( index : Int ; value : TT_F26dot6 )
        procedure Move_Zp2_Point ( point : Int ; dx : TT_F26dot6 ; dy : TT_F26dot6 )
        function Norm ( X , Y : TT_F26dot6 ) : TT_F26dot6
        function Normalize ( U , V : TT_F26dot6 ; var R : TT_UnitVector ) : boolean
        function Project ( var P1 , P2 : TT_Vector ) : TT_F26dot6
        function Project_x ( var P1 , P2 : TT_Vector ) : TT_F26dot6
        function Project_y ( var P1 , P2 : TT_Vector ) : TT_F26dot6
        function Read_CVT ( index : Int ) : TT_F26Dot6
        function Read_CVT_Stretched ( index : Int ) : TT_F26Dot6
        function Round_Down_To_Grid ( distance : TT_F26dot6 ; compensation : TT_F26dot6 ) : TT_F26dot6
        function Round_None ( distance : TT_F26dot6 ; compensation : TT_F26dot6 ) : TT_F26dot6
        function Round_Super ( distance : TT_F26dot6 ; compensation : TT_F26dot6 ) : TT_F26dot6
        function Round_Super_45 ( distance : TT_F26dot6 ; compensation : TT_F26dot6 ) : TT_F26dot6
        function Round_To_Double_Grid ( distance : TT_F26dot6 ; compensation : TT_F26dot6 ) : TT_F26dot6
        function Round_To_Grid ( distance : TT_F26dot6 ; compensation : TT_F26dot6 ) : TT_F26dot6
        function Round_To_Half_Grid ( distance : TT_F26dot6 ; compensation : TT_F26dot6 ) : TT_F26dot6
        function Round_Up_To_Grid ( distance : TT_F26dot6 ; compensation : TT_F26dot6 ) : TT_F26dot6
        function Scale_Pixels ( value : long ) : TT_F26Dot6
        procedure SetSuperRound ( GridPeriod : TT_F26dot6 ; selector : Long )
        function SkipCode : boolean
        procedure Write_CVT ( index : Int ; value : TT_F26Dot6 )
        procedure Write_CVT_Stretched ( index : Int ; value : TT_F26Dot6 )

const

    (*********************************************************************)
    (*                                                                   *)
    (*  Before an opcode is executed, the interpreter verifies that      *)
    (*  there are enough arguments on the stack, with the help of        *)
    (*  the Pop_Push_Count table.                                        *)
    (*                                                                   *)
    (*  Note that for opcodes with a varying numbre of parameters,       *)
    (*  either 0 or 1 arg is verified before execution, depending        *)
    (*  on the nature of the instruction :                               *)
    (*                                                                   *)
    (*   - if the number of arguments is given by the bytecode           *)
    (*     stream or the loop variable, 0 is chosen.                     *)
    (*                                                                   *)
    (*   - if the first argument is a count n that is followed           *)
    (*     by arguments a1..an, then 1 is chosen.                        *)
    (*                                                                   *)
    (*********************************************************************)

    (* SVTCA  y *)
    (* SVTCA  x *)
    (* SPvTCA y *)
    (* SPvTCA x *)
    (* SFvTCA y *)
    (* SFvTCA x *)
    (* SPvTL // *)
    (* SPvTL +  *)
    (* SFvTL // *)
    (* SFvTL +  *)
    (* SPvFS    *)
    (* SFvFS    *)
    (* GPV      *)
    (* GFV      *)
    (* SFvTPv   *)
    (* ISECT    *)
    (* SRP0     *)
    (* SRP1     *)
    (* SRP2     *)
    (* SZP0     *)
    (* SZP1     *)
    (* SZP2     *)
    (* SZPS     *)
    (* SLOOP    *)
    (* RTG      *)
    (* RTHG     *)
    (* SMD      *)
    (* ELSE     *)
    (* JMPR     *)
    (* SCvTCi   *)
    (* SSwCi    *)
    (* SSW      *)
    (* DUP      *)
    (* POP      *)
    (* CLEAR    *)
    (* SWAP     *)
    (* DEPTH    *)
    (* CINDEX   *)
    (* MINDEX   *)
    (* first arg *)
    (* AlignPTS *)
    (* INS_$28  *)
    (* UTP      *)
    (* LOOPCALL *)
    (* CALL     *)
    (* FDEF     *)
    (* ENDF     *)
    (* MDAP[0]  *)
    (* MDAP[1]  *)
    (* IUP[0]   *)
    (* IUP[1]   *)
    (* SHP[0]   *)
    (* no args *)
    (* SHP[1]   *)
    (* no args *)
    (* SHC[0]   *)
    (* SHC[1]   *)
    (* SHZ[0]   *)
    (* SHZ[1]   *)
    (* SHPIX    *)
    (* first arg *)
    (* IP       *)
    (* no args   *)
    (* MSIRP[0] *)
    (* MSIRP[1] *)
    (* AlignRP  *)
    (* no args *)
    (* RTDG     *)
    (* MIAP[0]  *)
    (* MIAP[1]  *)
    (* NPushB   *)
    (* NPushW   *)
    (* WS       *)
    (* RS       *)
    (* WCvtP    *)
    (* RCvt     *)
    (* GC[0]    *)
    (* GC[1]    *)
    (* SCFS     *)
    (* MD[0]    *)
    (* MD[1]    *)
    (* MPPEM    *)
    (* MPS      *)
    (* FlipON   *)
    (* FlipOFF  *)
    (* DEBUG    *)
    (* LT       *)
    (* LTEQ     *)
    (* GT       *)
    (* GTEQ     *)
    (* EQ       *)
    (* NEQ      *)
    (* ODD      *)
    (* EVEN     *)
    (* IF       *)
    (* EIF      *)
    (* AND      *)
    (* OR       *)
    (* NOT      *)
    (* DeltaP1  *)
    (* first arg *)
    (* SDB      *)
    (* SDS      *)
    (* ADD      *)
    (* SUB      *)
    (* DIV      *)
    (* MUL      *)
    (* ABS      *)
    (* NEG      *)
    (* FLOOR    *)
    (* CEILING  *)
    (* ROUND[0] *)
    (* ROUND[1] *)
    (* ROUND[2] *)
    (* ROUND[3] *)
    (* NROUND[0]*)
    (* NROUND[1]*)
    (* NROUND[2]*)
    (* NROUND[3]*)
    (* WCvtF    *)
    (* DeltaP2  *)
    (* first arg *)
    (* DeltaP3  *)
    (* first arg *)
    (* DeltaCn[0]*)
    (* first arg *)
    (* DeltaCn[1]*)
    (* first arg *)
    (* DeltaCn[2]*)
    (* first arg *)
    (* SROUND   *)
    (* S45Round *)
    (* JROT     *)
    (* JROF     *)
    (* ROFF     *)
    (* INS_$7B  *)
    (* RUTG     *)
    (* RDTG     *)
    (* SANGW    *)
    (* AA       *)
    (* FlipPT   *)
    (* no args *)
    (* FlipRgON *)
    (* FlipRgOFF*)
    (* INS_$83  *)
    (* INS_$84  *)
    (* ScanCTRL *)
    (* SDVPTL[0]*)
    (* SDVPTL[1]*)
    (* GetINFO  *)
    (* IDEF     *)
    (* ROLL     *)
    (* pops 3 args/push 3 args *)
    (* MAX      *)
    (* MIN      *)
    (* ScanTYPE *)
    (* InstCTRL *)
    (* INS_$8F  *)
    (* INS_$90 *)
    (* INS_$91 *)
    (* INS_$92 *)
    (* INS_$93 *)
    (* INS_$94 *)
    (* INS_$95 *)
    (* INS_$96 *)
    (* INS_$97 *)
    (* INS_$98 *)
    (* INS_$99 *)
    (* INS_$9A *)
    (* INS_$9B *)
    (* INS_$9C *)
    (* INS_$9D *)
    (* INS_$9E *)
    (* INS_$9F *)
    (* INS_$A0 *)
    (* INS_$A1 *)
    (* INS_$A2 *)
    (* INS_$A3 *)
    (* INS_$A4 *)
    (* INS_$A5 *)
    (* INS_$A6 *)
    (* INS_$A7 *)
    (* INS_$A8 *)
    (* INS_$A9 *)
    (* INS_$AA *)
    (* INS_$AB *)
    (* INS_$AC *)
    (* INS_$AD *)
    (* INS_$AE *)
    (* INS_$AF *)
    (* PushB[0] *)
    (* PushB[1] *)
    (* PushB[2] *)
    (* PushB[3] *)
    (* PushB[4] *)
    (* PushB[5] *)
    (* PushB[6] *)
    (* PushB[7] *)
    (* PushW[0] *)
    (* PushW[1] *)
    (* PushW[2] *)
    (* PushW[3] *)
    (* PushW[4] *)
    (* PushW[5] *)
    (* PushW[6] *)
    (* PushW[7] *)
    (* MDRP[00] *)
    (* MDRP[01] *)
    (* MDRP[02] *)
    (* MDRP[03] *)
    (* MDRP[04] *)
    (* MDRP[05] *)
    (* MDRP[06] *)
    (* MDRP[07] *)
    (* MDRP[08] *)
    (* MDRP[09] *)
    (* MDRP[10] *)
    (* MDRP[11] *)
    (* MDRP[12] *)
    (* MDRP[13] *)
    (* MDRP[14] *)
    (* MDRP[15] *)
    (* MDRP[16] *)
    (* MDRP[17] *)
    (* MDRP[18] *)
    (* MDRP[19] *)
    (* MDRP[20] *)
    (* MDRP[21] *)
    (* MDRP[22] *)
    (* MDRP[23] *)
    (* MDRP[24] *)
    (* MDRP[25] *)
    (* MDRP[26] *)
    (* MDRP[27] *)
    (* MDRP[28] *)
    (* MDRP[29] *)
    (* MDRP[30] *)
    (* MDRP[31] *)
    (* MIRP[00] *)
    (* MIRP[01] *)
    (* MIRP[02] *)
    (* MIRP[03] *)
    (* MIRP[04] *)
    (* MIRP[05] *)
    (* MIRP[06] *)
    (* MIRP[07] *)
    (* MIRP[08] *)
    (* MIRP[09] *)
    (* MIRP[10] *)
    (* MIRP[11] *)
    (* MIRP[12] *)
    (* MIRP[13] *)
    (* MIRP[14] *)
    (* MIRP[15] *)
    (* MIRP[16] *)
    (* MIRP[17] *)
    (* MIRP[18] *)
    (* MIRP[19] *)
    (* MIRP[20] *)
    (* MIRP[21] *)
    (* MIRP[22] *)
    (* MIRP[23] *)
    (* MIRP[24] *)
    (* MIRP[25] *)
    (* MIRP[26] *)
    (* MIRP[27] *)
    (* MIRP[28] *)
    (* MIRP[29] *)
    (* MIRP[30] *)
    (* MIRP[31] *)
    Pop_Push_Count : array [ 0 .. 511 ] of byte = ( 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 2 , 0 , 2 , 0 , 2 , 0 , 2 , 0 , 2 , 0 , 2 , 0 , 0 , 2 , 0 , 2 , 0 , 0 , 5 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 0 , 0 , 0 , 0 , 1 , 0 , 0 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 2 , 1 , 0 , 0 , 0 , 2 , 2 , 0 , 1 , 1 , 1 , 1 , 0 , 2 , 0 , 0 , 0 , 1 , 0 , 2 , 0 , 1 , 0 , 1 , 0 , 0 , 0 , 1 , 0 , 1 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 0 , 0 , 2 , 0 , 2 , 0 , 0 , 0 , 0 , 0 , 2 , 0 , 2 , 0 , 0 , 0 , 0 , 0 , 2 , 0 , 1 , 1 , 2 , 0 , 1 , 1 , 1 , 1 , 1 , 1 , 2 , 0 , 2 , 1 , 2 , 1 , 0 , 1 , 0 , 1 , 0 , 0 , 0 , 0 , 1 , 0 , 2 , 1 , 2 , 1 , 2 , 1 , 2 , 1 , 2 , 1 , 2 , 1 , 1 , 1 , 1 , 1 , 1 , 0 , 0 , 0 , 2 , 1 , 2 , 1 , 1 , 1 , 1 , 0 , 1 , 0 , 1 , 0 , 2 , 1 , 2 , 1 , 2 , 1 , 2 , 1 , 1 , 1 , 1 , 1 , 1 , 1 , 1 , 1 , 1 , 1 , 1 , 1 , 1 , 1 , 1 , 1 , 1 , 1 , 1 , 1 , 1 , 1 , 1 , 1 , 2 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 2 , 0 , 2 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 1 , 0 , 1 , 0 , 0 , 0 , 2 , 0 , 2 , 0 , 0 , 0 , 0 , 0 , 1 , 0 , 2 , 0 , 2 , 0 , 1 , 1 , 1 , 0 , 3 , 3 , 2 , 1 , 2 , 1 , 1 , 0 , 2 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 1 , 0 , 2 , 0 , 3 , 0 , 4 , 0 , 5 , 0 , 6 , 0 , 7 , 0 , 8 , 0 , 1 , 0 , 2 , 0 , 3 , 0 , 4 , 0 , 5 , 0 , 6 , 0 , 7 , 0 , 8 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 0 , 2 , 0 , 2 , 0 , 2 , 0 , 2 , 0 , 2 , 0 , 2 , 0 , 2 , 0 , 2 , 0 , 2 , 0 , 2 , 0 , 2 , 0 , 2 , 0 , 2 , 0 , 2 , 0 , 2 , 0 , 2 , 0 , 2 , 0 , 2 , 0 , 2 , 0 , 2 , 0 , 2 , 0 , 2 , 0 , 2 , 0 , 2 , 0 , 2 , 0 , 2 , 0 , 2 , 0 , 2 , 0 , 2 , 0 , 2 , 0 , 2 , 0 , 2 , 0 )

    (*******************************************************************
 *
 *  Function    :  Norm
 *
 *  Description :  returns the norm (length) of a vector
 *
 *  Input  :  X, Y   vector
 *
 *  Output :  returns length in F26dot6
 *
 *****************************************************************)

function TInterpreter . Norm ( X , Y : TT_F26dot6 ) : TT_F26dot6:
    result := sqrt64 ( int64 ( X ) * int64 ( X ) + int64 ( Y ) * int64 ( Y ) )

(*******************************************************************
 *
 *  Function    :  Scale_Pixels
 *
 *  Description :  Converts from FUnits to Fractional pixels
 *                 coordinates.
 *
 *****************************************************************)

function TInterpreter . Scale_Pixels ( value : long ) : TT_F26Dot6; {$IFDEF INLINE} inline; {$ENDIF}:
    Scale_Pixels := MulDiv_Round ( value , pEC ^ . metrics . scale1 , pEC ^ . metrics . scale2 )

function TInterpreter . Get_Current_Ratio : Long:
    var
        x , y : Long
    if pEC ^ . metrics . ratio <> 0 then:
        Get_Current_Ratio := pEC ^ . metrics . ratio
    else:
        if pEC ^ . GS . projVector . y = 0 then:
            pEC ^ . metrics . ratio := pEC ^ . metrics . x_ratio
        else if pEC ^ . GS . projVector . x = 0 then:
            pEC ^ . metrics . ratio := pEC ^ . metrics . y_ratio
        else:
            x := MulDiv_Round ( pEC ^ . GS . projVector . x , pEC ^ . metrics . x_ratio , $4000 )

            y := MulDiv_Round ( pEC ^ . GS . projVector . y , pEC ^ . metrics . y_ratio , $4000 )

            pEC ^ . metrics . ratio := Norm ( x , y )

        Get_Current_Ratio := pEC ^ . metrics . ratio

function TInterpreter . Get_Ppem : Long; {$IFDEF INLINE} inline; {$ENDIF}:
    Get_Ppem := MulDiv_Round ( pEC ^ . metrics . ppem , Get_Current_Ratio , $10000 )

function TInterpreter . Read_CVT ( index : Int ) : TT_F26Dot6:
    Read_CVT := pEC ^ . cvt ^ [ index ]

function TInterpreter . Read_CVT_Stretched ( index : Int ) : TT_F26Dot6:
    Read_CVT_Stretched := MulDiv_Round ( pEC ^ . cvt ^ [ index ] , Get_Current_Ratio , $10000 )

procedure TInterpreter . Write_CVT ( index : Int ; value : TT_F26Dot6 ):
    pEC ^ . cvt ^ [ index ] := value

procedure TInterpreter . Write_CVT_Stretched ( index : Int ; value : TT_F26Dot6 ):
    pEC ^ . cvt ^ [ index ] := MulDiv_Round ( value , $10000 , Get_Current_Ratio )

procedure TInterpreter . Move_CVT ( index : Int ; value : TT_F26Dot6 ):
    inc ( pEC ^ . cvt ^ [ index ] , value )

procedure TInterpreter . Move_CVT_Stretched ( index : Int ; value : TT_F26dot6 ):
    inc ( pEC ^ . cvt ^ [ index ] , MulDiv_Round ( value , $10000 , Get_Current_Ratio ) )

(*******************************************************************
 *
 *  Function    :  Calc_Length
 *
 *  Description :  Computes the length in bytes of current opcode
 *
 *****************************************************************)

function TInterpreter . Calc_Length : boolean:
    Calc_Length := false

    opcode := pEC ^ . Code ^ [ pEC ^ . IP ]

    case opcode of:

        $40:
            if pEC ^ . IP + 1 >= pEC ^ . codeSize then:
                exit
            else:
                oplength := pEC ^ . code ^ [ pEC ^ . IP + 1 ] + 2

        $41:
            if pEC ^ . IP + 1 >= pEC ^ . codeSize then:
                exit
            else:
                oplength := pEC ^ . code ^ [ pEC ^ . IP + 1 ] * 2 + 2

        $B0 .. $B7:
            oplength := opcode - $B0 + 2
        $B8 .. $BF:
            oplength := ( opcode - $B8 ) * 2 + 3
        else:
            oplength := 1

    Calc_Length := pEC ^ . IP + oplength <= pEC ^ . codeSize

(*******************************************************************
 *
 *  Function    :  Get_Short
 *
 *  Description :  Return a short integer taken from the instruction
 *                 stream at address IP.
 *
 *  Input  :  None
 *
 *  Output :  Short read at Code^[IP..IP+1]
 *
 *  Notes  :  This one could become a Macro in the C version
 *
 *****************************************************************)

function TInterpreter . GetShort : Short:
    var
        L1 , L0 : Byte
    L1 := pEC ^ . code ^ [ pEC ^ . IP ]
    inc ( pEC ^ . IP )
    L0 := pEC ^ . code ^ [ pEC ^ . IP ]
    inc ( pEC ^ . IP )
    if L1 >= 128 then:
        result := Short ( - 32768 ) + ( Short ( L1 and 127 ) shl 8 ) + L0
    else:
        result := ( L1 shl 8 ) + L0

function TInterpreter . Goto_CodeRange ( aRange , aIP : Int ) : boolean:

    Goto_CodeRange := False

    with pEC ^ do:
        if ( aRange < 1 ) or ( aRange > 3 ) then:
            pEC ^ . error := TT_Err_Bad_Argument
            exit

        with CodeRangeTable [ ARange ] do:

            if Base = nil then:
                (* invalid coderange *)
                error := TT_Err_Invalid_Coderange
                exit

            (* NOTE : Because the last instruction of a program may be a CALL *)
            (*        which will return to the first byte *after* the code    *)
            (*        range, we test for AIP <= Size, instead of AIP < Size   *)

            if AIP > Size then:
                error := TT_Err_Code_Overflow
                Goto_CodeRange := False
                exit

            Code := PByte ( Base )
            CodeSize := Size
            IP := AIP

        curRange := ARange

    Goto_CodeRange := True

(*******************************************************************
 *
 *  Function    :  Direct_Move
 *
 *  Description :  Moves a point by a given distance along the
 *                 freedom vector.
 *
 *  Input  : Vx, Vy      point coordinates to move
 *           touch       touch flag to modify
 *           distance
 *
 *  Output :  None
 *
 *****************************************************************)

procedure TInterpreter . Direct_Move ( zone : PGlyph_Zone ; point : Int ; distance : TT_F26dot6 ):
    var
        v : TT_F26dot6
    v := pEC ^ . GS . freeVector . x
    if v <> 0 then:
        inc ( zone ^ . cur ^ [ point ] . x , MulDiv_Round ( distance , Long ( v ) * $10000 , pEC ^ . F_dot_P ) )

        zone ^ . flags ^ [ point ] := zone ^ . flags ^ [ point ] or TT_Flag_Touched_X

    v := pEC ^ . GS . freeVector . y
    if v <> 0 then:
        inc ( zone ^ . cur ^ [ point ] . y , MulDiv_Round ( distance , Long ( v ) * $10000 , pEC ^ . F_dot_P ) )

        zone ^ . flags ^ [ point ] := zone ^ . flags ^ [ point ] or TT_Flag_Touched_Y

(* The following versions are used whenever both vectors are both *)
(* along one of the coordinate unit vectors, i.e. in 90% cases    *)

procedure TInterpreter . Direct_Move_X ( zone : PGlyph_Zone ; point : Int ; distance : TT_F26dot6 ):
    inc ( zone ^ . cur ^ [ point ] . x , distance )
    zone ^ . flags ^ [ point ] := zone ^ . flags ^ [ point ] or TT_Flag_Touched_X

procedure TInterpreter . Direct_Move_Y ( zone : PGlyph_Zone ; point : Int ; distance : TT_F26dot6 ):
    inc ( zone ^ . cur ^ [ point ] . y , distance )
    zone ^ . flags ^ [ point ] := zone ^ . flags ^ [ point ] or TT_Flag_Touched_Y

(*******************************************************************
 *
 *  Function    :  Round_None
 *
 *  Description :  Do not round, but add engine compensation
 *
 *  Input  :  distance      : distance to round
 *            compensation  : engine compensation
 *
 *  Output :  rounded distance
 *
 *  NOTE : The spec says very few about the relationship between
 *         rounding and engine compensation. However, it seems
 *         from the description of super round that we should
 *         should add the compensation before rounding
 *
 *****************************************************************)

function TInterpreter . Round_None ( distance : TT_F26dot6 ; compensation : TT_F26dot6 ) : TT_F26dot6:
    var
        val : TT_F26dot6
    if distance >= 0 then:
        val := distance + compensation
        if val < 0 then:
            val := 0
    else:
        val := distance - compensation
        if val > 0 then:
            val := 0

    Round_None := val

(*******************************************************************
 *
 *  Function    :  Round_To_Grid
 *
 *  Description :  round value to grid after adding engine
 *                 compensation
 *
 *  Input  :  distance      : distance to round
 *            compensation  : engine compensation
 *
 *  Output :  rounded distance
 *
 *****************************************************************)

function TInterpreter . Round_To_Grid ( distance : TT_F26dot6 ; compensation : TT_F26dot6 ) : TT_F26dot6:
    var
        val : TT_F26dot6
    if distance >= 0 then:
        val := ( distance + 32 + compensation ) and - 64
        if val < 0 then:
            val := 0
    else:
        val := - ( ( compensation - distance + 32 ) and - 64 )
        if val > 0 then:
            val := 0

    Round_To_Grid := val

(*******************************************************************
 *
 *  Function    :  Round_To_Half_Grid
 *
 *  Description :  round value to half grid after adding engine
 *                 compensation
 *
 *  Input  :  distance      : distance to round
 *            compensation  : engine compensation
 *
 *  Output :  rounded distance
 *
 *****************************************************************)

function TInterpreter . Round_To_Half_Grid ( distance : TT_F26dot6 ; compensation : TT_F26dot6 ) : TT_F26dot6:
    var
        val : TT_F26dot6
    if distance >= 0 then:
        val := ( distance + compensation ) and - 64 + 32
        if val < 0 then:
            val := 0
    else:
        val := - ( ( - distance + compensation ) and - 64 + 32 )
        if val > 0 then:
            val := 0

    Round_To_Half_Grid := val

(*******************************************************************
 *
 *  Function    :  Round_Down_To_Grid
 *
 *  Description :  round value down to grid after adding engine
 *                 compensation
 *
 *  Input  :  distance      : distance to round
 *            compensation  : engine compensation
 *
 *  Output :  rounded distance
 *
 *****************************************************************)

function TInterpreter . Round_Down_To_Grid ( distance : TT_F26dot6 ; compensation : TT_F26dot6 ) : TT_F26dot6:
    var
        val : TT_F26dot6
    if distance >= 0 then:
        val := ( distance + compensation ) and - 64
        if val < 0 then:
            val := 0
    else:
        val := - ( ( - distance + compensation ) and - 64 )
        if val > 0 then:
            val := 0

    Round_Down_To_Grid := val

(*******************************************************************
 *
 *  Function    :  Round_Up_To_Grid
 *
 *  Description :  round value up to grid after adding engine
 *                 compensation
 *
 *  Input  :  distance      : distance to round
 *            compensation  : engine compensation
 *
 *  Output :  rounded distance
 *
 *****************************************************************)

function TInterpreter . Round_Up_To_Grid ( distance : TT_F26dot6 ; compensation : TT_F26dot6 ) : TT_F26dot6:
    var
        val : TT_F26dot6
    if distance >= 0 then:
        val := ( distance + 63 + compensation ) and - 64
        if val < 0 then:
            val := 0
    else:
        val := - ( ( - distance + 63 + compensation ) and - 64 )
        if val > 0 then:
            val := 0

    Round_Up_To_Grid := val

(*******************************************************************
 *
 *  Function    :  Round_To_Double_Grid
 *
 *  Description :  round value to double grid after adding engine
 *                 compensation
 *
 *  Input  :  distance      : distance to round
 *            compensation  : engine compensation
 *
 *  Output :  rounded distance
 *
 *****************************************************************)

function TInterpreter . Round_To_Double_Grid ( distance : TT_F26dot6 ; compensation : TT_F26dot6 ) : TT_F26dot6:
    var
        val : TT_F26dot6
    if distance >= 0 then:
        val := ( distance + 16 + compensation ) and - 32
        if val < 0 then:
            val := 0
    else:
        val := - ( ( - distance + 16 + compensation ) and - 32 )
        if val > 0 then:
            val := 0

    Round_To_Double_Grid := val

(*******************************************************************
 *
 *  Function    :  Round_Super
 *
 *  Description :  super round value to grid after adding engine
 *                 compensation
 *
 *  Input  :  distance      : distance to round
 *            compensation  : engine compensation
 *
 *  Output :  rounded distance
 *
 *  NOTE : The spec says very few about the relationship between
 *         rounding and engine compensation. However, it seems
 *         from the description of super round that we should
 *         should add the compensation before rounding
 *
 *****************************************************************)

function TInterpreter . Round_Super ( distance : TT_F26dot6 ; compensation : TT_F26dot6 ) : TT_F26dot6:
    var
        val : TT_F26dot6
    with pEC ^ do:

        if distance >= 0 then:
            val := ( distance - phase + threshold + compensation ) and - period
            if val < 0 then:
                val := 0
            val := val + phase
        else:
            val := - ( ( - distance - phase + threshold + compensation ) and - period )
            if val > 0 then:
                val := 0
            val := val - phase

    Round_Super := val

(*******************************************************************
 *
 *  Function    :  Round_Super_45
 *
 *  Description :  super round value to grid after adding engine
 *                 compensation
 *
 *  Input  :  distance      : distance to round
 *            compensation  : engine compensation
 *
 *  Output :  rounded distance
 *
 *  NOTE : There is a separate function for Round_Super_45 as we
 *         may need a greater precision.
 *
 *****************************************************************)

function TInterpreter . Round_Super_45 ( distance : TT_F26dot6 ; compensation : TT_F26dot6 ) : TT_F26dot6:
    var
        val : TT_F26dot6
    with pEC ^ do:

        if distance >= 0 then:
            val := ( ( distance - phase + threshold + compensation ) div period ) * period
            if val < 0 then:
                val := 0
            val := val + phase
        else:
            val := - ( ( - distance - phase + threshold + compensation ) div period * period )
            if val > 0 then:
                val := 0
            val := val - phase

    Round_Super_45 := val

procedure TInterpreter . Compute_Round ( round_mode : Byte ):
    case Round_Mode of:

        TT_Round_Off:
            pEC ^ . func_round := Round_None
        TT_Round_To_Grid:
            pEC ^ . func_round := Round_To_Grid
        TT_Round_Up_To_Grid:
            pEC ^ . func_round := Round_Up_To_Grid
        TT_Round_Down_To_Grid:
            pEC ^ . func_round := Round_Down_To_Grid
        TT_Round_To_Half_Grid:
            pEC ^ . func_round := Round_To_Half_Grid
        TT_Round_To_Double_Grid:
            pEC ^ . func_round := Round_To_Double_Grid
        TT_Round_Super:
            pEC ^ . func_round := Round_Super
        TT_Round_Super_45:
            pEC ^ . func_round := Round_Super_45

(*******************************************************************
 *
 *  Function    :  SetSuperRound
 *
 *  Description :  Set Super Round parameters
 *
 *  Input  :  GridPeriod   Grid period
 *            OpCode       SROUND opcode
 *
 *  Output :  None
 *
 *  Notes  :
 *
 *****************************************************************)

procedure TInterpreter . SetSuperRound ( GridPeriod : TT_F26dot6 ; selector : Long ):

    with pEC ^ do:

        Case selector and $C0 of:

            $00:
                period := GridPeriod div 2
            $40:
                period := GridPeriod
            $80:
                period := GridPeriod * 2

            (* This opcode is reserved, but ... *)

            $C0:
                period := GridPeriod

        Case selector and $30 of:

            $00:
                phase := 0
            $10:
                phase := period div 4
            $20:
                phase := period div 2
            $30:
                phase := gridPeriod * 3 div 4

        if selector and $F = 0 then:

            Threshold := Period - 1
        else:
            Threshold := ( Integer ( selector and $F ) - 4 ) * period div 8

        period := period div 256
        phase := phase div 256
        threshold := threshold div 256

(*******************************************************************
 *
 *  Function    :  Project
 *
 *  Description :  Computes the projection of (Vx,Vy) along the
 *                 current projection vector
 *
 *  Input  :  Vx, Vy    input vector
 *
 *  Output :  return distance in F26dot6
 *
 *****************************************************************)

function TInterpreter . Project ( var P1 , P2 : TT_Vector ) : TT_F26dot6:
    var
        T1 , T2 : Int64
    with pEC ^ . GS . projVector do:
        MulTo64 ( P1 . x - P2 . x , x , T1 )
        MulTo64 ( P1 . y - P2 . y , y , T2 )

    Project := Div64by32 ( T1 + T2 , $4000 )

function TInterpreter . Dual_Project ( var P1 , P2 : TT_Vector ) : TT_F26dot6:
    var
        T1 , T2 : Int64
    with pEC ^ . GS . dualVector do:
        MulTo64 ( P1 . x - P2 . x , x , T1 )
        MulTo64 ( P1 . y - P2 . y , y , T2 )

    Dual_Project := Div64by32 ( T1 + T2 , $4000 )

function TInterpreter . Free_Project ( var P1 , P2 : TT_Vector ) : TT_F26dot6:
    var
        T1 , T2 : Int64
    with pEC ^ . GS . freeVector do:
        MulTo64 ( P1 . x - P2 . x , x , T1 )
        MulTo64 ( P1 . y - P2 . y , y , T2 )

    Free_Project := Div64by32 ( T1 + T2 , $4000 )

function TInterpreter . Project_x ( var P1 , P2 : TT_Vector ) : TT_F26dot6:
    Project_x := P1 . x - P2 . x

function TInterpreter . Project_y ( var P1 , P2 : TT_Vector ) : TT_F26dot6:
    Project_y := P1 . y - P2 . y

(*******************************************************************
 *
 *  Function    :  Compute_Funcs
 *
 *  Description :  Computes the projections and movement function
 *                 pointers according to the current graphics state
 *
 *  Input  :  None
 *
 *****************************************************************)

procedure TInterpreter . Compute_Funcs:
    with pEC ^ , GS do:

        if ( freeVector . x = $4000 ) then:
            func_freeProj := Project_x
            F_dot_P := Long ( projVector . x ) * $10000
        else if ( freeVector . y = $4000 ) then:
            func_freeProj := Project_y
            F_dot_P := Long ( projVector . y ) * $10000
        else:
            func_move := Direct_Move
            func_freeProj := Free_Project
            F_dot_P := Long ( projVector . x ) * freeVector . x * 4 + Long ( projVector . y ) * freeVector . y * 4

        if ( projVector . x = $4000 ) then:
            func_Project := Project_x
        else if ( projVector . y = $4000 ) then:
            func_Project := Project_y
        else:
            func_Project := Project

        if ( dualVector . x = $4000 ) then:
            func_dualproj := Project_x
        else if ( dualVector . y = $4000 ) then:
            func_dualproj := Project_y
        else:
            func_dualproj := Dual_Project

        func_move := Direct_Move

        if F_dot_P = $40000000 then:

            if freeVector . x = $4000 then:
                func_move := Direct_Move_x
            else if freeVector . y = $4000 then:
                func_move := Direct_Move_y

        (* at small sizes, F_dot_P can become too small, resulting *)
        (* in overflows and 'spikes' in a number of glyfs like 'w' *)

        if abs ( F_dot_P ) < $4000000 then:
            F_dot_P := $40000000

        (* set aspect ratio to 0 to force recomputation by Get_Current_Ratio *)
        metrics . ratio := 0

(**************************************************)
(*                                                *)
(* Normalize :  Normer un vecteur ( U, V )        *)
(*              r‚sultat dans     ( X, Y )        *)
(*              False si vecteur paramŠtre nul    *)
(*                                                *)
(**************************************************)

function TInterpreter . Normalize ( U , V : TT_F26dot6 ; var R : TT_UnitVector ) : boolean:
    var
        W : TT_F26dot6
        S1 , S2 : Boolean

    if ( Abs ( U ) < $10000 ) and ( Abs ( V ) < $10000 ) then:
        U := U * $100
        V := V * $100

        W := Norm ( U , V )
        if W = 0 then:
            (* XXX : Undocumented. Apparently, it is possible to try *)
            (*       to normalize the vector (0,0). Return success   *)
            (*       in this case                                    *)
            Normalize := SUCCESS
            exit

        R . x := MulDiv ( U , $4000 , W )
        R . y := MulDiv ( V , $4000 , W )

    else:

        W := Norm ( U , V )

        if W > 0 then:
            U := MulDiv ( U , $4000 , W )
            V := MulDiv ( V , $4000 , W )

            W := U * U + V * V

            (* Now, we want that Sqrt( W ) = $4000 *)
            (* Or $1000000 <= W < $1004000         *)

            if U < 0 then:
                U := - U
                S1 := True
            else:
                S1 := False
            if V < 0 then:
                V := - V
                S2 := True
            else:
                S2 := False

            while W < $1000000 do:
                (* We need to increase W, by a minimal amount *)
                if U < V then:
                    inc ( U )
                else:
                    inc ( V )
                W := U * U + V * V

            while W >= $1004000 do:
                (* We need to decrease W, by a minimal amount *)
                if U < V then:
                    dec ( U )
                else:
                    dec ( V )
                W := U * U + V * V

            (* Note that in various cases, we can only *)
            (* compute a Sqrt(W) of $3FFF, eg. U=V     *)

            if S1 then:
                U := - U
            if S2 then:
                V := - V

            R . x := U
            (* Type conversion *)
            R . y := V
            (* Type conversion *)

        else:
            Normalize := False
            pEC ^ . error := TT_Err_Divide_By_Zero

    Normalize := True

(****************************************************************)
(*                                                              *)
(* MANAGING THE STACK                                           *)
(*                                                              *)
(*  Instructions appear in the specs' order                     *)
(*                                                              *)
(****************************************************************)

(*******************************************)
(* DUP[]     : Duplicate top stack element *)
(* CodeRange : $20                         *)

procedure TInterpreter . Ins_DUP ( args : PStorage ):
    args ^ [ 1 ] := args ^ [ 0 ]

(*******************************************)
(* POP[]     : POPs the stack's top elt.   *)
(* CodeRange : $21                         *)

procedure TInterpreter . Ins_POP ( args : PStorage ):
    (* nothing to do *)

(*******************************************)
(* CLEAR[]   : Clear the entire stack      *)
(* CodeRange : $22                         *)

procedure TInterpreter . Ins_CLEAR ( args : PStorage ):
    new_top := 0

(*******************************************)
(* SWAP[]    : Swap the top two elements   *)
(* CodeRange : $23                         *)

procedure TInterpreter . Ins_SWAP ( args : PStorage ):
    var
        L : Long
    L := args ^ [ 0 ]
    args ^ [ 0 ] := args ^ [ 1 ]
    args ^ [ 1 ] := L

(*******************************************)
(* DEPTH[]   : return the stack depth      *)
(* CodeRange : $24                         *)

procedure TInterpreter . Ins_DEPTH ( args : PStorage ):
    args ^ [ 0 ] := top

(*******************************************)
(* CINDEX[]  : copy indexed element        *)
(* CodeRange : $25                         *)

procedure TInterpreter . Ins_CINDEX ( args : PStorage ):
    var
        L : Long
    L := args ^ [ 0 ]
    if ( L <= 0 ) or ( L > opargs ) then:
        pEC ^ . error := TT_Err_Invalid_Reference
    else:
        args ^ [ 0 ] := pEC ^ . stack ^ [ opargs - l ]

(*******************************************)
(* MINDEX[]  : move indexed element        *)
(* CodeRange : $26                         *)

procedure TInterpreter . Ins_MINDEX ( args : PStorage ):
    var
        L , K : Long
    L := args ^ [ 0 ]
    if ( L <= 0 ) or ( L > opargs ) then:
        pEC ^ . Error := TT_Err_Invalid_Reference
    else:
        K := pEC ^ . stack ^ [ opargs - L ]

        move ( pEC ^ . stack ^ [ opargs - L + 1 ] , pEC ^ . stack ^ [ opargs - L ] , ( L - 1 ) * sizeof ( Long ) )

        pEC ^ . stack ^ [ opargs - 1 ] := K

(*******************************************)
(* ROLL[]    : roll top three elements     *)
(* CodeRange : $8A                         *)

procedure TInterpreter . Ins_ROLL ( args : PStorage ):
    var
        A , B , C : Long
    A := args ^ [ 2 ]
    B := args ^ [ 1 ]
    C := args ^ [ 0 ]

    args ^ [ 2 ] := C
    args ^ [ 1 ] := A
    args ^ [ 0 ] := B

(****************************************************************)
(*                                                              *)
(* MANAGING THE FLOW OF CONTROL                                 *)
(*                                                              *)
(*  Instructions appear in the specs' order                     *)
(*                                                              *)
(****************************************************************)

function TInterpreter . SkipCode : boolean:
    var
        b : Boolean
    b := False

    inc ( pEC ^ . IP , oplength )

    b := pEC ^ . IP < pEC ^ . codeSize

    if b then:
        b := Calc_Length

    if not b then:
        pEC ^ . error := TT_Err_Code_Overflow

    SkipCode := b

(*******************************************)
(* IF[]      : IF test                     *)
(* CodeRange : $58                         *)

procedure TInterpreter . Ins_IF ( args : PStorage ):
    var
        nIfs : Int
        Out : Boolean
    if args ^ [ 0 ] <> 0 then:
        exit

    nIfs := 1
    Out := False

    repeat:

        if not SkipCode then:
            exit

        Case opcode of:

            (* IF *)
            $58:
                inc ( nIfs )

            (* ELSE *)
            $1B:
                out := nIfs = 1

            (* EIF *)
            $59:
                dec ( nIfs )
                out := nIfs = 0

    until Out

(*******************************************)
(* ELSE[]    : ELSE                        *)
(* CodeRange : $1B                         *)

procedure TInterpreter . Ins_ELSE ( args : PStorage ):
    var
        nIfs : Int
    nIfs := 1

    repeat:

        if not SkipCode then:
            exit

        case opcode of:

            (* IF *)
            $58:
                inc ( nIfs )

            (* EIF *)
            $59:
                dec ( nIfs )

    until nIfs = 0

(*******************************************)
(* EIF[]     : End IF                      *)
(* CodeRange : $59                         *)

procedure TInterpreter . Ins_EIF ( args : PStorage ):
    (* nothing to do *)

(*******************************************)
(* JROT[]    : Jump Relative On True       *)
(* CodeRange : $78                         *)

procedure TInterpreter . Ins_JROT ( args : PStorage ):
    if args ^ [ 1 ] <> 0 then:
        inc ( pEC ^ . IP , args ^ [ 0 ] )
        pEC ^ . step_ins := false

(*******************************************)
(* JMPR[]    : JuMP Relative               *)
(* CodeRange : $1C                         *)

procedure TInterpreter . Ins_JMPR ( args : PStorage ):
    inc ( pEC ^ . IP , args ^ [ 0 ] )
    pEC ^ . step_ins := false

(*******************************************)
(* JROF[]    : Jump Relative On False      *)
(* CodeRange : $79                         *)

procedure TInterpreter . Ins_JROF ( args : PStorage ):
    if args ^ [ 1 ] = 0 then:
        inc ( pEC ^ . IP , args ^ [ 0 ] )
        pEC ^ . step_ins := false

(****************************************************************)
(*                                                              *)
(* LOGICAL FUNCTIONS                                            *)
(*                                                              *)
(*  Instructions appear in the specs' order                     *)
(*                                                              *)
(****************************************************************)

(*******************************************)
(* LT[]      : Less Than                   *)
(* CodeRange : $50                         *)

procedure TInterpreter . Ins_LT ( args : PStorage ):
    if args ^ [ 0 ] < args ^ [ 1 ] then:
        args ^ [ 0 ] := 1
    else:
        args ^ [ 0 ] := 0

(*******************************************)
(* LTEQ[]    : Less Than or EQual          *)
(* CodeRange : $51                         *)

procedure TInterpreter . Ins_LTEQ ( args : PStorage ):
    if args ^ [ 0 ] <= args ^ [ 1 ] then:
        args ^ [ 0 ] := 1
    else:
        args ^ [ 0 ] := 0

(*******************************************)
(* GT[]      : Greater Than                *)
(* CodeRange : $52                         *)

procedure TInterpreter . Ins_GT ( args : PStorage ):
    if args ^ [ 0 ] > args ^ [ 1 ] then:
        args ^ [ 0 ] := 1
    else:
        args ^ [ 0 ] := 0

(*******************************************)
(* GTEQ[]    : Greater Than or EQual       *)
(* CodeRange : $53                         *)

procedure TInterpreter . Ins_GTEQ ( args : PStorage ):
    if args ^ [ 0 ] >= args ^ [ 1 ] then:
        args ^ [ 0 ] := 1
    else:
        args ^ [ 0 ] := 0

(*******************************************)
(* EQ[]      : EQual                       *)
(* CodeRange : $54                         *)

procedure TInterpreter . Ins_EQ ( args : PStorage ):
    if args ^ [ 0 ] = args ^ [ 1 ] then:
        args ^ [ 0 ] := 1
    else:
        args ^ [ 0 ] := 0

(*******************************************)
(* NEQ[]     : Not EQual                   *)
(* CodeRange : $55                         *)

procedure TInterpreter . Ins_NEQ ( args : PStorage ):
    if args ^ [ 0 ] <> args ^ [ 1 ] then:
        args ^ [ 0 ] := 1
    else:
        args ^ [ 0 ] := 0

(*******************************************)
(* ODD[]     : Odd                         *)
(* CodeRange : $56                         *)

procedure TInterpreter . Ins_ODD ( args : PStorage ):
    if pEC ^ . func_round ( args ^ [ 0 ] , 0 ) and 127 = 64 then:
        args ^ [ 0 ] := 1
    else:
        args ^ [ 0 ] := 0

(*******************************************)
(* EVEN[]    : Even                        *)
(* CodeRange : $57                         *)

procedure TInterpreter . Ins_EVEN ( args : PStorage ):
    if pEC ^ . func_round ( args ^ [ 0 ] , 0 ) and 127 = 0 then:
        args ^ [ 0 ] := 1
    else:
        args ^ [ 0 ] := 0

(*******************************************)
(* AND[]     : logical AND                 *)
(* CodeRange : $5A                         *)

procedure TInterpreter . Ins_AND ( args : PStorage ):
    if ( args ^ [ 0 ] <> 0 ) and ( args ^ [ 1 ] <> 0 ) then:
        args ^ [ 0 ] := 1
    else:
        args ^ [ 0 ] := 0

(*******************************************)
(* OR[]      : logical OR                  *)
(* CodeRange : $5B                         *)

procedure TInterpreter . Ins_OR ( args : PStorage ):
    if ( args ^ [ 0 ] <> 0 ) or ( args ^ [ 1 ] <> 0 ) then:
        args ^ [ 0 ] := 1
    else:
        args ^ [ 0 ] := 0

(*******************************************)
(* NOT[]     : logical NOT                 *)
(* CodeRange : $5C                         *)

procedure TInterpreter . Ins_NOT ( args : PStorage ):
    if args ^ [ 0 ] <> 0 then:
        args ^ [ 0 ] := 0
    else:
        args ^ [ 0 ] := 1

(****************************************************************)
(*                                                              *)
(* ARITHMETIC AND MATH INSTRUCTIONS                             *)
(*                                                              *)
(*  Instructions appear in the specs' order                     *)
(*                                                              *)
(****************************************************************)

(*******************************************)
(* ADD[]     : ADD                         *)
(* CodeRange : $60                         *)

procedure TInterpreter . Ins_ADD ( args : PStorage ):
    inc ( args ^ [ 0 ] , args ^ [ 1 ] )

(*******************************************)
(* SUB[]     : SUBstract                   *)
(* CodeRange : $61                         *)

procedure TInterpreter . Ins_SUB ( args : PStorage ):
    dec ( args ^ [ 0 ] , args ^ [ 1 ] )

(*******************************************)
(* DIV[]     : DIVide                      *)
(* CodeRange : $62                         *)

procedure TInterpreter . Ins_DIV ( args : PStorage ):
    if args ^ [ 1 ] = 0 then:
        pEC ^ . error := TT_Err_Divide_By_Zero
        exit

    args ^ [ 0 ] := MulDiv_Round ( args ^ [ 0 ] , 64 , args ^ [ 1 ] )

(*******************************************)
(* MUL[]     : MULtiply                    *)
(* CodeRange : $63                         *)

procedure TInterpreter . Ins_MUL ( args : PStorage ):
    args ^ [ 0 ] := MulDiv_Round ( args ^ [ 0 ] , args ^ [ 1 ] , 64 )

(*******************************************)
(* ABS[]     : ABSolute value              *)
(* CodeRange : $64                         *)

procedure TInterpreter . Ins_ABS ( args : PStorage ):
    args ^ [ 0 ] := abs ( args ^ [ 0 ] )

(*******************************************)
(* NEG[]     : NEGate                      *)
(* CodeRange : $65                         *)

procedure TInterpreter . Ins_NEG ( args : PStorage ):
    args ^ [ 0 ] := - args ^ [ 0 ]

(*******************************************)
(* FLOOR[]   : FLOOR                       *)
(* CodeRange : $66                         *)

procedure TInterpreter . Ins_FLOOR ( args : PStorage ):
    args ^ [ 0 ] := args ^ [ 0 ] and - 64

(*******************************************)
(* CEILING[] : CEILING                     *)
(* CodeRange : $67                         *)

procedure TInterpreter . Ins_CEILING ( args : PStorage ):
    args ^ [ 0 ] := ( args ^ [ 0 ] + 63 ) and - 64

(*******************************************)
(* MAX[]     : MAXimum                     *)
(* CodeRange : $68                         *)

procedure TInterpreter . Ins_MAX ( args : PStorage ):
    if args ^ [ 1 ] > args ^ [ 0 ] then:
        args ^ [ 0 ] := args ^ [ 1 ]

(*******************************************)
(* MIN[]     : MINimum                     *)
(* CodeRange : $69                         *)

procedure TInterpreter . Ins_MIN ( args : PStorage ):
    if args ^ [ 1 ] < args ^ [ 0 ] then:
        args ^ [ 0 ] := args ^ [ 1 ]

(****************************************************************)
(*                                                              *)
(* COMPENSATING FOR THE ENGINE CHARACTERISTICS                  *)
(*                                                              *)
(*  Instructions appear in the specs' order                     *)
(*                                                              *)
(****************************************************************)

(*******************************************)
(* ROUND[ab] : ROUND value                 *)
(* CodeRange : $68-$6B                     *)

procedure TInterpreter . Ins_ROUND ( args : PStorage ):
    args ^ [ 0 ] := pEC ^ . func_round ( args ^ [ 0 ] , pEC ^ . metrics . compensations [ opcode - $68 ] )

(*******************************************)
(* NROUND[ab]: No ROUNDing of value        *)
(* CodeRange : $6C-$6F                     *)

procedure TInterpreter . Ins_NROUND ( args : PStorage ):
    args ^ [ 0 ] := Round_None ( args ^ [ 0 ] , pEC ^ . metrics . compensations [ opcode - $6C ] )

(****************************************************************)
(*                                                              *)
(* DEFINING AND USING FUNCTIONS AND INSTRUCTIONS                *)
(*                                                              *)
(*  Instructions appear in the specs' order                     *)
(*                                                              *)
(****************************************************************)

(*******************************************)
(* FDEF[]    : Function DEFinition         *)
(* CodeRange : $2C                         *)

procedure TInterpreter . Ins_FDEF ( args : PStorage ):
    var
        func : int

    (* check space *)
    if pEC ^ . numFDefs >= pEC ^ . maxFDefs then:
        pEC ^ . error := TT_Err_Too_Many_FuncDefs
        exit

    func := Int ( args ^ [ 0 ] )
    with pEC ^ . FDefs ^ [ pEC ^ . numFDefs ] do:
        Range := pEC ^ . curRange
        Opc := func
        Start := pEC ^ . IP + 1
        Active := True

    if func > pEC ^ . maxFunc then:
        pEC ^ . maxFunc := func

    inc ( pEC ^ . numFDefs )

    (* now skip the whole function definition *)
    (* we don't allow nested IDEFS & FDEFs    *)

    while SkipCode do:

        case opcode of:

            (* IDEF *)
            $89 , $2C:
                (* FDEF *)
                pEC ^ . error := TT_Err_Nested_Defs
                exit

            $2D:
                (* ENDF *)
                exit

(*******************************************)
(* ENDF[]    : END Function definition     *)
(* CodeRange : $2D                         *)

procedure TInterpreter . Ins_ENDF ( args : PStorage ):

    if callTop <= 0 then:
        (* We encountered an ENDF without a call *)
        pEC ^ . error := TT_Err_ENDF_in_Exec_Stream
        exit

    dec ( callTop )

    with pEC ^ . Callstack ^ [ callTop ] do:
        dec ( Cur_Count )

        pEC ^ . step_ins := false

        if Cur_Count > 0 then:

            (* Loop the current function *)
            inc ( callTop )
            pEC ^ . IP := Cur_Restart
        else:

            (* exit the current call frame                      *)
            (* NOTE : When the last intruction of a program     *)
            (*        is a CALL or LOOPCALL, the return address *)
            (*        is always out of the code range. This is  *)
            (*        valid address, and  is why we do not test *)
            (*        the result of Goto_CodeRange here !!      *)

            Goto_CodeRange ( Caller_Range , Caller_IP )

(*******************************************)
(* CALL[]    : CALL function               *)
(* CodeRange : $2B                         *)

procedure TInterpreter . Ins_CALL ( args : PStorage ):
    var
        ii , nn : Int
        def : PDefRecord
    label
        Fail

    (* First of all, check index *)
    if ( args ^ [ 0 ] < 0 ) or ( args ^ [ 0 ] > pEC ^ . maxFunc ) then:
        goto Fail

    (* Except for some old Apple fonts, all functions in a TrueType *)
    (* fonts are defined in increasing order, starting from 0.      *)
    (*                                                              *)
    (* This mean that, normally, we have :                          *)
    (*                                                              *)
    (*    pEC^.maxFunc+1 = pEC^.numFDefs                              *)
    (*    pEC^.FDefs[n].opc = n for n in 0..pEC^.maxFunc              *)
    (*                                                              *)

    nn := Int ( args ^ [ 0 ] )
    def := @ pEC ^ . FDefs ^ [ nn ]

    if ( pEC ^ . maxFunc + 1 <> pEC ^ . numFDefs ) or ( def ^ . opc <> nn ) then:
        (* lookup the FDefs table *)
        ii := 0
        def := @ pEC ^ . FDefs ^ [ 0 ]
        while ( ii < pEC ^ . numFDefs ) and ( def ^ . opc <> nn ) do:
            inc ( ii )
            inc ( def )

        (* Fail if the function isn't listed *)
        if ii >= pEC ^ . numFDefs then:
            goto Fail

    (* check that the function is active *)
    if not def ^ . active then:
        goto Fail

    (* check call stack *)
    if callTop >= pEC ^ . callSize then:
        pEC ^ . error := TT_Err_Stack_Overflow
        exit

    with pEC ^ . callstack ^ [ callTop ] do:
        Caller_Range := pEC ^ . curRange
        Caller_IP := pEC ^ . IP + 1
        Cur_Count := 1
        Cur_Restart := def ^ . Start

    inc ( callTop )

    with def ^ do:
        Goto_CodeRange ( Range , Start )

    pEC ^ . step_ins := false
    exit

    Fail : pEC ^ . error := TT_Err_Invalid_Reference
    exit

(*******************************************)
(* LOOPCALL[]: LOOP and CALL function      *)
(* CodeRange : $2A                         *)

procedure TInterpreter . Ins_LOOPCALL ( args : PStorage ):

    if ( args ^ [ 1 ] < 0 ) or ( args ^ [ 1 ] >= pEC ^ . numFDefs ) or ( not pEC ^ . FDefs ^ [ args ^ [ 1 ] ] . Active ) then:
        pEC ^ . error := TT_Err_Invalid_Reference
        exit

    if callTop >= pEC ^ . callSize then:
        pEC ^ . error := TT_Err_Stack_Overflow
        exit

    if args ^ [ 0 ] > 0 then:
        with pEC ^ . callstack ^ [ callTop ] do:
            Caller_Range := pEC ^ . curRange
            Caller_IP := pEC ^ . IP + 1
            Cur_Count := args ^ [ 0 ]
            Cur_Restart := pEC ^ . FDefs ^ [ args ^ [ 1 ] ] . Start

        inc ( callTop )

        with pEC ^ . FDefs ^ [ args ^ [ 1 ] ] do:
            Goto_CodeRange ( Range , Start )

        pEC ^ . step_ins := false

(*******************************************)
(* IDEF[]    : Instruction DEFinition      *)
(* CodeRange : $89                         *)

procedure TInterpreter . Ins_IDEF ( args : PStorage ):
    var
        A : Int

    A := 0

    while ( A < pEC ^ . numIDefs ) do:
        with pEC ^ . IDefs ^ [ A ] do:

            if not Active then:
                Opc := args ^ [ 0 ]
                Start := pEC ^ . IP + 1
                Range := pEC ^ . curRange
                Active := True

                A := pEC ^ . numIDefs

                (* now skip the whole function definition *)
                (* we don't allow nested IDEFS & FDEFs    *)

                while SkipCode do:
                    case opcode of:

                        (* IDEF *)
                        $89 , $2C:
                            (* FDEF *)
                            pEC ^ . error := TT_Err_Nested_Defs
                            exit

                        $2D:
                            (* ENDF *)
                            exit
            else:
                inc ( A )

(****************************************************************)
(*                                                              *)
(* PUSHING DATA ONTO THE INTERPRETER STACK                      *)
(*                                                              *)
(*  Instructions appear in the specs' order                     *)
(*                                                              *)
(****************************************************************)

(*******************************************)
(* NPUSHB[]  : PUSH N Bytes                *)
(* CodeRange : $40                         *)

procedure TInterpreter . Ins_NPUSHB ( args : PStorage ):
    var
        L , K : Long
    L := pEC ^ . code ^ [ pEC ^ . IP + 1 ]

    if NeedStackSize ( top + L , args ) then:
        exit

    for K := 1 to L do:
        args ^ [ k - 1 ] := pEC ^ . code ^ [ pEC ^ . IP + 1 + k ]

    inc ( new_top , L )

(*******************************************)
(* NPUSHW[]  : PUSH N Words                *)
(* CodeRange : $41                         *)

procedure TInterpreter . Ins_NPUSHW ( args : PStorage ):
    var
        L , K : Long
    L := pEC ^ . code ^ [ pEC ^ . IP + 1 ]

    if NeedStackSize ( top + L , args ) then:
        exit

    inc ( pEC ^ . IP , 2 )

    for K := 1 to L do:
        args ^ [ k - 1 ] := GetShort

    pEC ^ . step_ins := false

    inc ( new_top , L )

(*******************************************)
(* PUSHB[abc]: PUSH Bytes                  *)
(* CodeRange : $B0-$B7                     *)

procedure TInterpreter . Ins_PUSHB ( args : PStorage ):
    var
        L , K : Long
    L := opcode - $B0 + 1

    if NeedStackSize ( top + L + 1 , args ) then:
        exit

    for k := 1 to L do:
        args ^ [ k - 1 ] := pEC ^ . code ^ [ pEC ^ . ip + k ]

(*******************************************)
(* PUSHW[abc]: PUSH Words                  *)
(* CodeRange : $B8-$BF                     *)

procedure TInterpreter . Ins_PUSHW ( args : PStorage ):
    var
        L , K : Long
    L := opcode - $B8 + 1

    if NeedStackSize ( top + L + 1 , args ) then:
        exit

    inc ( pEC ^ . IP )

    for k := 1 to L do:
        args ^ [ k - 1 ] := GetShort

    pEC ^ . step_ins := false

(****************************************************************)
(*                                                              *)
(* MANAGING THE STORAGE AREA                                    *)
(*                                                              *)
(*  Instructions appear in the specs' order                     *)
(*                                                              *)
(****************************************************************)

(*******************************************)
(* RS[]      : Read Store                  *)
(* CodeRange : $43                         *)

procedure TInterpreter . Ins_RS ( args : PStorage ):
    if ( args ^ [ 0 ] < 0 ) or ( args ^ [ 0 ] >= pEC ^ . storeSize ) then:
        pEC ^ . error := TT_Err_Invalid_Reference
        exit

    args ^ [ 0 ] := pEC ^ . storage ^ [ args ^ [ 0 ] ]

(*******************************************)
(* WS[]      : Write Store                 *)
(* CodeRange : $42                         *)

procedure TInterpreter . Ins_WS ( args : PStorage ):
    if ( args ^ [ 0 ] < 0 ) or ( args ^ [ 0 ] >= pEC ^ . storeSize ) then:
        pEC ^ . error := TT_Err_Invalid_Reference
        exit

    pEC ^ . storage ^ [ args ^ [ 0 ] ] := args ^ [ 1 ]

(*******************************************)
(* WCVTP[]   : Write CVT in Pixel units    *)
(* CodeRange : $44                         *)

procedure TInterpreter . Ins_WCVTP ( args : PStorage ):
    if ( args ^ [ 0 ] < 0 ) or ( args ^ [ 0 ] >= pEC ^ . cvtSize ) then:
        pEC ^ . error := TT_Err_Invalid_Reference
        exit

    pEC ^ . func_write_cvt ( args ^ [ 0 ] , args ^ [ 1 ] )

(*******************************************)
(* WCVTF[]   : Write CVT in FUnits         *)
(* CodeRange : $70                         *)

procedure TInterpreter . Ins_WCVTF ( args : PStorage ):
    if ( args ^ [ 0 ] < 0 ) or ( args ^ [ 0 ] >= pEC ^ . cvtSize ) then:
        pEC ^ . error := TT_Err_Invalid_Reference
        exit

    pEC ^ . cvt ^ [ args ^ [ 0 ] ] := Scale_Pixels ( args ^ [ 1 ] )

(*******************************************)
(* RCVT[]    : Read CVT                    *)
(* CodeRange : $45                         *)

procedure TInterpreter . Ins_RCVT ( args : PStorage ):
    if ( args ^ [ 0 ] < 0 ) or ( args ^ [ 0 ] >= pEC ^ . cvtSize ) then:
        pEC ^ . error := TT_Err_Invalid_Reference
        exit

    args ^ [ 0 ] := pEC ^ . func_read_cvt ( args ^ [ 0 ] )

(****************************************************************)
(*                                                              *)
(* MANAGING THE GRAPHICS STATE                                  *)
(*                                                              *)
(*  Instructions appear in the specs' order                     *)
(*                                                              *)
(****************************************************************)

(*******************************************)
(* SVTCA[a]  : Set F and P vectors to axis *)
(* CodeRange : $00-$01                     *)

procedure TInterpreter . Ins_SVTCA ( args : PStorage ):
    var
        A , B : Short
    case ( opcode and 1 ) of:
        0:
            A := $0000
        1:
            A := $4000
    B := A xor $4000

    pEC ^ . GS . freeVector . x := A
    pEC ^ . GS . projVector . x := A
    pEC ^ . GS . dualVector . x := A

    pEC ^ . GS . freeVector . y := B
    pEC ^ . GS . projVector . y := B
    pEC ^ . GS . dualVector . y := B

    Compute_Funcs

(*******************************************)
(* SPVTCA[a] : Set PVector to Axis         *)
(* CodeRange : $02-$03                     *)

procedure TInterpreter . Ins_SPVTCA ( args : PStorage ):
    var
        A , B : Short
    case ( opcode and 1 ) of:
        0:
            A := $0000
        1:
            A := $4000
    B := A xor $4000

    pEC ^ . GS . projVector . x := A
    pEC ^ . GS . dualVector . x := A

    pEC ^ . GS . projVector . y := B
    pEC ^ . GS . dualVector . y := B

    Compute_Funcs

(*******************************************)
(* SFVTCA[a] : Set FVector to Axis         *)
(* CodeRange : $04-$05                     *)

procedure TInterpreter . Ins_SFVTCA ( args : PStorage ):
    var
        A , B : Short
    case ( opcode and 1 ) of:
        0:
            A := $0000
        1:
            A := $4000
    B := A xor $4000

    pEC ^ . GS . freeVector . x := A
    pEC ^ . GS . freeVector . y := B

    Compute_Funcs

function TInterpreter . Ins_SxVTL ( aIdx1 : Int ; aIdx2 : Int ; aOpc : Int ; var Vec : TT_UnitVector ) : boolean:
    var
        A , B , C : Long
    Ins_SxVTL := False

    with pEC ^ do:

        if ( aIdx2 >= zp1 . n_points ) or ( aIdx1 >= zp2 . n_points ) then:
            Error := TT_Err_Invalid_Reference
            exit

        with zp1 . Cur ^ [ aIdx2 ] do:
            A := x
            B := y

        with zp2 . Cur ^ [ aIdx1 ] do:
            dec ( A , x )
            dec ( B , y )

        if aOpc and 1 <> 0 then:
            C := B
            (* CounterClockwise rotation *)
            B := A
            A := - C

        if not Normalize ( A , B , Vec ) then:
            pEC ^ . error := TT_Err_Ok
            Vec . x := $4000
            Vec . y := $0000

        Ins_SxVTL := True

(*******************************************)
(* SPVTL[a]  : Set PVector to Line         *)
(* CodeRange : $06-$07                     *)

procedure TInterpreter . Ins_SPVTL ( args : PStorage ):
    if not INS_SxVTL ( args ^ [ 1 ] , args ^ [ 0 ] , opcode , pEC ^ . GS . projVector ) then:
        exit

    pEC ^ . GS . dualVector := pEC ^ . GS . projVector
    Compute_Funcs

(*******************************************)
(* SFVTL[a]  : Set FVector to Line         *)
(* CodeRange : $08-$09                     *)

procedure TInterpreter . Ins_SFVTL ( args : PStorage ):
    if not INS_SxVTL ( args ^ [ 1 ] , args ^ [ 0 ] , opcode , pEC ^ . GS . freeVector ) then:
        exit

    Compute_Funcs

(*******************************************)
(* SFVTPV[]  : Set FVector to PVector      *)
(* CodeRange : $0E                         *)

procedure TInterpreter . Ins_SFVTPV ( args : PStorage ):
    pEC ^ . GS . freeVector := pEC ^ . GS . projVector
    Compute_Funcs

(*******************************************)
(* SDPVTL[a] : Set Dual PVector to Line    *)
(* CodeRange : $86-$87                     *)

procedure TInterpreter . Ins_SDPVTL ( args : PStorage ):
    var
        A , B , C : Long
        p1 , p2 : Int

    p1 := args ^ [ 1 ]
    p2 := args ^ [ 0 ]

    if ( args ^ [ 0 ] < 0 ) or ( args ^ [ 0 ] >= pEC ^ . zp1 . n_points ) or ( args ^ [ 1 ] < 0 ) or ( args ^ [ 1 ] >= pEC ^ . zp2 . n_points ) then:
        pEC ^ . error := TT_Err_Invalid_Reference
        exit

    A := pEC ^ . zp1 . org ^ [ p2 ] . x - pEC ^ . zp2 . org ^ [ p1 ] . x
    B := pEC ^ . zp1 . org ^ [ p2 ] . y - pEC ^ . zp2 . org ^ [ p1 ] . y

    if opcode and 1 <> 0 then:
        C := B
        (* CounterClockwise rotation *)
        B := A
        A := - C

    Normalize ( A , B , pEC ^ . GS . dualVector )

    A := pEC ^ . zp1 . cur ^ [ p2 ] . x - pEC ^ . zp2 . cur ^ [ p1 ] . x
    B := pEC ^ . zp1 . cur ^ [ p2 ] . y - pEC ^ . zp2 . cur ^ [ p1 ] . y

    if opcode and 1 <> 0 then:
        C := B
        (* CounterClockwise rotation *)
        B := A
        A := - C

    Normalize ( A , B , pEC ^ . GS . projVector )

    Compute_Funcs
    pEC ^ . error := TT_Err_Ok

(*******************************************)
(* SPVFS[]   : Set PVector From Stack      *)
(* CodeRange : $0A                         *)

procedure TInterpreter . Ins_SPVFS ( args : PStorage ):
    var
        S : Short
        X , Y : Long
    S := args ^ [ 1 ]
    Y := S
    (* type conversion; extends sign *)
    S := args ^ [ 0 ]
    X := S
    (* type conversion; extends sign *)

    if not Normalize ( X , Y , pEC ^ . GS . projVector ) then:
        exit

    pEC ^ . GS . dualVector := pEC ^ . GS . projVector

    Compute_Funcs

(*******************************************)
(* SFVFS[]   : Set FVector From Stack      *)
(* CodeRange : $0B                         *)

procedure TInterpreter . Ins_SFVFS ( args : PStorage ):
    var
        S : Short
        X , Y : Long
    S := args ^ [ 1 ]
    Y := S
    (* type conversion; extends sign *)
    S := args ^ [ 0 ]
    X := S
    (* type conversion; extends sign *)

    if not Normalize ( X , Y , pEC ^ . GS . freeVector ) then:
        exit

    Compute_Funcs

(*******************************************)
(* GPV[]     : Get Projection Vector       *)
(* CodeRange : $0C                         *)

procedure TInterpreter . Ins_GPV ( args : PStorage ):
    args ^ [ 0 ] := pEC ^ . GS . projVector . x
    args ^ [ 1 ] := pEC ^ . GS . projVector . y

(*******************************************)
(* GFV[]     : Get Freedom Vector          *)
(* CodeRange : $0D                         *)

procedure TInterpreter . Ins_GFV ( args : PStorage ):
    args ^ [ 0 ] := pEC ^ . GS . freeVector . x
    args ^ [ 1 ] := pEC ^ . GS . freeVector . y

(*******************************************)
(* SRP0[]    : Set Reference Point 0       *)
(* CodeRange : $10                         *)

procedure TInterpreter . Ins_SRP0 ( args : PStorage ):
    pEC ^ . GS . rp0 := args ^ [ 0 ]

(*******************************************)
(* SRP1[]    : Set Reference Point 1       *)
(* CodeRange : $11                         *)

procedure TInterpreter . Ins_SRP1 ( args : PStorage ):
    pEC ^ . GS . rp1 := args ^ [ 0 ]

(*******************************************)
(* SRP2[]    : Set Reference Point 2       *)
(* CodeRange : $12                         *)

procedure TInterpreter . Ins_SRP2 ( args : PStorage ):
    pEC ^ . GS . rp2 := args ^ [ 0 ]

(*******************************************)
(* SZP0[]    : Set Zone Pointer 0          *)
(* CodeRange : $13                         *)

procedure TInterpreter . Ins_SZP0 ( args : PStorage ):
    case args ^ [ 0 ] of:

        0:
            pEC ^ . zp0 := pEC ^ . Twilight
        1:
            pEC ^ . zp0 := pEC ^ . Pts
        else:
            pEC ^ . error := TT_Err_Invalid_Reference
            exit

    pEC ^ . GS . gep0 := args ^ [ 0 ]

(*******************************************)
(* SZP1[]    : Set Zone Pointer 1          *)
(* CodeRange : $14                         *)

procedure TInterpreter . Ins_SZP1 ( args : PStorage ):
    case args ^ [ 0 ] of:

        0:
            pEC ^ . zp1 := pEC ^ . Twilight
        1:
            pEC ^ . zp1 := pEC ^ . Pts
        else:
            pEC ^ . error := TT_Err_Invalid_Reference
            exit

    pEC ^ . GS . gep1 := args ^ [ 0 ]

(*******************************************)
(* SZP2[]    : Set Zone Pointer 2          *)
(* CodeRange : $15                         *)

procedure TInterpreter . Ins_SZP2 ( args : PStorage ):
    case args ^ [ 0 ] of:

        0:
            pEC ^ . zp2 := pEC ^ . Twilight
        1:
            pEC ^ . zp2 := pEC ^ . Pts
        else:
            pEC ^ . error := TT_Err_Invalid_Reference
            exit

    pEC ^ . GS . gep2 := args ^ [ 0 ]

(*******************************************)
(* SZPS[]    : Set Zone Pointers           *)
(* CodeRange : $16                         *)

procedure TInterpreter . Ins_SZPS ( args : PStorage ):
    case args ^ [ 0 ] of:

        0:
            pEC ^ . zp0 := pEC ^ . Twilight
        1:
            pEC ^ . zp0 := pEC ^ . Pts
        else:
            pEC ^ . error := TT_Err_Invalid_Reference
            exit

    pEC ^ . zp1 := pEC ^ . zp0
    pEC ^ . zp2 := pEC ^ . zp0

    pEC ^ . GS . gep0 := args ^ [ 0 ]
    pEC ^ . GS . gep1 := args ^ [ 0 ]
    pEC ^ . GS . gep2 := args ^ [ 0 ]

(*******************************************)
(* RTHG[]    : Round To Half Grid          *)
(* CodeRange : $19                         *)

procedure TInterpreter . Ins_RTHG ( args : PStorage ):
    pEC ^ . GS . round_state := TT_Round_To_Half_Grid
    pEC ^ . func_round := Round_To_Half_Grid

(*******************************************)
(* RTG[]     : Round To Grid               *)
(* CodeRange : $18                         *)

procedure TInterpreter . Ins_RTG ( args : PStorage ):
    pEC ^ . GS . round_state := TT_Round_To_Grid
    pEC ^ . func_round := Round_To_Grid

(*******************************************)
(* RTDG[]    : Round To Double Grid        *)
(* CodeRange : $3D                         *)

procedure TInterpreter . Ins_RTDG ( args : PStorage ):
    pEC ^ . GS . round_state := TT_Round_To_Double_Grid
    pEC ^ . func_round := Round_To_Double_Grid

(*******************************************)
(* RUTG[]    : Round Up To Grid            *)
(* CodeRange : $7C                         *)

procedure TInterpreter . Ins_RUTG ( args : PStorage ):
    pEC ^ . GS . round_state := TT_Round_Up_To_Grid
    pEC ^ . func_round := Round_Up_To_Grid

(*******************************************)
(* RDTG[]    : Round Down To Grid          *)
(* CodeRange : $7D                         *)

procedure TInterpreter . Ins_RDTG ( args : PStorage ):
    pEC ^ . GS . round_state := TT_Round_Down_To_Grid
    pEC ^ . func_round := Round_Down_To_Grid

(*******************************************)
(* ROFF[]    : Round OFF                   *)
(* CodeRange : $7A                         *)

procedure TInterpreter . Ins_ROFF ( args : PStorage ):
    pEC ^ . GS . round_state := TT_Round_Off
    pEC ^ . func_round := Round_None

(*******************************************)
(* SROUND[]  : Super ROUND                 *)
(* CodeRange : $76                         *)

procedure TInterpreter . Ins_SROUND ( args : PStorage ):
    SetSuperRound ( $4000 , args ^ [ 0 ] )
    pEC ^ . GS . round_state := TT_Round_Super
    pEC ^ . func_round := Round_Super

(*******************************************)
(* S45ROUND[]: Super ROUND 45 degrees      *)
(* CodeRange : $77                         *)

procedure TInterpreter . Ins_S45ROUND ( args : PStorage ):
    SetSuperRound ( $2D41 , args ^ [ 0 ] )
    pEC ^ . GS . round_state := TT_Round_Super_45
    pEC ^ . func_round := Round_Super_45

(*******************************************)
(* SLOOP[]   : Set LOOP variable           *)
(* CodeRange : $17                         *)

procedure TInterpreter . Ins_SLOOP ( args : PStorage ):
    pEC ^ . GS . Loop := args ^ [ 0 ]

(*******************************************)
(* SMD[]     : Set Minimum Distance        *)
(* CodeRange : $1A                         *)

procedure TInterpreter . Ins_SMD ( args : PStorage ):
    pEC ^ . GS . minimum_distance := args ^ [ 0 ]

(*******************************************)
(* INSTCTRL[]: INSTruction ConTRol         *)
(* CodeRange : $8e                         *)

procedure TInterpreter . Ins_INSTCTRL ( args : PStorage ):
    var
        K , L : Int
    K := args ^ [ 1 ]
    L := args ^ [ 0 ]

    if ( K < 1 ) or ( K > 2 ) then:
        pEC ^ . error := TT_Err_Invalid_Reference
        exit

    if L <> 0 then:
        L := K

    pEC ^ . GS . instruct_control := ( pEC ^ . GS . instruct_control and not K ) or L

(*******************************************)
(* SCANCTRL[]: SCAN ConTRol                *)
(* CodeRange : $85                         *)

procedure TInterpreter . Ins_SCANCTRL ( args : PStorage ):
    var
        A : Int

    (* Get Threshold *)
    A := args ^ [ 0 ] and $FF

    if A = $FF then:
        pEC ^ . GS . scan_Control := True
    else if A = 0 then:
        pEC ^ . GS . scan_Control := False
    else:

        A := A * 64

        (* XXX TODO : Add rotation and stretch cases *)

        if ( args ^ [ 0 ] and $100 <> 0 ) and ( pEC ^ . metrics . pointSize <= A ) then:
            pEC ^ . GS . scan_Control := True

        //if ( args^[0] and $200 <> 0 ) and
        //   ( false ) then pEC^.GS.scan_Control := True;

        //if ( args^[0] and $400 <> 0 ) and
        //   ( false ) then pEC^.GS.scan_Control := True;

        if ( args ^ [ 0 ] and $800 <> 0 ) and ( pEC ^ . metrics . pointSize > A ) then:
            pEC ^ . GS . scan_Control := False

        if ( args ^ [ 0 ] and $1000 <> 0 ) and ( not False ) then:
            pEC ^ . GS . scan_Control := False

        if ( args ^ [ 0 ] and $2000 <> 0 ) and ( not False ) then:
            pEC ^ . GS . scan_Control := False

(*******************************************)
(* SCANTYPE[]: SCAN TYPE                   *)
(* CodeRange : $8D                         *)

procedure TInterpreter . Ins_SCANTYPE ( args : PStorage ):
    (* For compatibility with future enhancements, *)
    (* we must ignore new modes                    *)

    if ( args ^ [ 0 ] >= 0 ) and ( args ^ [ 0 ] <= 5 ) then:
        if args ^ [ 0 ] = 3 then:
            args ^ [ 0 ] := 2

        pEC ^ . GS . scan_type := args ^ [ 0 ]

(**********************************************)
(* SCVTCI[]  : Set Control Value Table Cut In *)
(* CodeRange : $1D                            *)

procedure TInterpreter . Ins_SCVTCI ( args : PStorage ):
    pEC ^ . GS . control_value_cutin := args ^ [ 0 ]

(**********************************************)
(* SSWCI[]   : Set Single Width Cut In        *)
(* CodeRange : $1E                            *)

procedure TInterpreter . Ins_SSWCI ( args : PStorage ):
    pEC ^ . GS . single_width_cutin := args ^ [ 0 ]

(**********************************************)
(* SSW[]     : Set Single Width               *)
(* CodeRange : $1F                            *)

procedure TInterpreter . Ins_SSW ( args : PStorage ):
    pEC ^ . GS . single_width_value := args ^ [ 0 ] div $400

(**********************************************)
(* FLIPON[]  : Set Auto_flip to On            *)
(* CodeRange : $4D                            *)

procedure TInterpreter . Ins_FLIPON ( args : PStorage ):
    pEC ^ . GS . auto_flip := True

(**********************************************)
(* FLIPOFF[] : Set Auto_flip to Off           *)
(* CodeRange : $4E                            *)

procedure TInterpreter . Ins_FLIPOFF ( args : PStorage ):
    pEC ^ . GS . auto_flip := False

(**********************************************)
(* SANGW[]   : Set Angle Weigth               *)
(* CodeRange : $7E                            *)

procedure TInterpreter . Ins_SANGW ( args : PStorage ):
    (* instruction not supported anymore *)

(**********************************************)
(* SDB[]     : Set Delta Base                 *)
(* CodeRange : $5E                            *)

procedure TInterpreter . Ins_SDB ( args : PStorage ):
    pEC ^ . GS . delta_base := args ^ [ 0 ]

(**********************************************)
(* SDS[]     : Set Delta Shift                *)
(* CodeRange : $5F                            *)

procedure TInterpreter . Ins_SDS ( args : PStorage ):
    pEC ^ . GS . delta_shift := args ^ [ 0 ]

(**********************************************)
(* GC[a]     : Get Coordinate projected onto  *)
(* CodeRange : $46-$47                        *)

(* BULLSHIT : Measures from the original glyph must to be taken *)
(*            along the dual projection vector !!               *)

procedure TInterpreter . Ins_GC ( args : PStorage ):
    var
        L : Int
    L := args ^ [ 0 ]

    if ( L < 0 ) or ( L >= pEC ^ . zp2 . n_points ) then:
        pEC ^ . error := TT_Err_Invalid_Reference
        exit

    case opcode and 1 of:

        0:
            L := pEC ^ . func_project ( pEC ^ . zp2 . cur ^ [ L ] , Null_Vector )
        1:
            L := pEC ^ . func_dualProj ( pEC ^ . zp2 . org ^ [ L ] , Null_Vector )

    args ^ [ 0 ] := L

(**********************************************)
(* SCFS[]    : Set Coordinate From Stack      *)
(* CodeRange : $48                            *)
(*                                            *)
(* Formule :                                  *)
(*                                            *)
(*   OA := OA + ( value - OA.p )/( f.p ) x f  *)
(*                                            *)

procedure TInterpreter . Ins_SCFS ( args : PStorage ):
    var
        K , L : Int
    L := args ^ [ 0 ]

    if ( args ^ [ 0 ] < 0 ) or ( args ^ [ 0 ] >= pEC ^ . zp2 . n_points ) then:
        pEC ^ . error := TT_Err_Invalid_Reference
        exit

    K := pEC ^ . func_project ( pEC ^ . zp2 . cur ^ [ L ] , Null_Vector )

    pEC ^ . func_move ( @ pEC ^ . zp2 , L , args ^ [ 1 ] - K )

    (* not part of the specs, but here for safety *)

    if pEC ^ . GS . gep2 = 0 then:
        pEC ^ . zp2 . org ^ [ L ] := pEC ^ . zp2 . cur ^ [ L ]

(**********************************************)
(* MD[a]     : Measure Distance               *)
(* CodeRange : $49-$4A                        *)

(* BULLSHIT : Measure taken in the original glyph must be along *)
(*            the dual projection vector                        *)

(* Second BULLSHIT : Flag attributions are inverted !!            *)
(*                   0 => measure distance in original outline    *)
(*                   1 => measure distance in grid-fitted outline *)

procedure TInterpreter . Ins_MD ( args : PStorage ):
    var
        K , L : Int
        D : TT_F26dot6
    K := args ^ [ 1 ]
    L := args ^ [ 0 ]

    if ( args ^ [ 0 ] < 0 ) or ( args ^ [ 0 ] >= pEC ^ . zp0 . n_points ) or ( args ^ [ 1 ] < 0 ) or ( args ^ [ 1 ] >= pEC ^ . zp1 . n_points ) then:
        pEC ^ . error := TT_Err_Invalid_Reference
        exit

    case opcode and 1 of:

        0:
            D := pEC ^ . func_dualProj ( pEC ^ . zp0 . org ^ [ L ] , pEC ^ . zp1 . org ^ [ K ] )
        1:
            D := pEC ^ . func_project ( pEC ^ . zp0 . cur ^ [ L ] , pEC ^ . zp1 . cur ^ [ K ] )

    args ^ [ 0 ] := D

(**********************************************)
(* MPPEM[]   : Measure Pixel Per EM           *)
(* CodeRange : $4B                            *)

procedure TInterpreter . Ins_MPPEM ( args : PStorage ):
    args ^ [ 0 ] := Get_Ppem

(**********************************************)
(* MPS[]     : Measure PointSize              *)
(* CodeRange : $4C                            *)

procedure TInterpreter . Ins_MPS ( args : PStorage ):
    args ^ [ 0 ] := pEC ^ . metrics . pointSize

(****************************************************************)
(*                                                              *)
(* MANAGING OUTLINES                                            *)
(*                                                              *)
(*  Instructions appear in the specs' order                     *)
(*                                                              *)
(****************************************************************)

(**********************************************)
(* FLIPPT[]  : FLIP PoinT                     *)
(* CodeRange : $80                            *)

procedure TInterpreter . Ins_FLIPPT ( args : PStorage ):
    var
        point : Int
    if top < pEC ^ . GS . loop then:
        pEC ^ . error := TT_Err_Too_Few_Arguments
        exit

    while pEC ^ . GS . loop > 0 do:
        dec ( opargs )

        point := pEC ^ . stack ^ [ opargs ]

        if ( point < 0 ) or ( point >= pEC ^ . pts . n_points ) then:
            pEC ^ . error := TT_Err_Invalid_Reference
            exit

        pEC ^ . pts . flags ^ [ point ] := pEC ^ . pts . flags ^ [ point ] xor TT_Flag_On_Curve

        dec ( pEC ^ . GS . loop )

    pEC ^ . GS . loop := 1
    new_top := opargs

(**********************************************)
(* FLIPRGON[]: FLIP RanGe ON                  *)
(* CodeRange : $81                            *)

procedure TInterpreter . Ins_FLIPRGON ( args : PStorage ):
    var
        I , K , L : Int
    K := args ^ [ 1 ]
    L := args ^ [ 0 ]

    if ( K < 0 ) or ( K >= pEC ^ . pts . n_points ) or ( L < 0 ) or ( L >= pEC ^ . pts . n_points ) then:
        pEC ^ . error := TT_Err_Invalid_Reference
        exit

    for I := L to K do:
        pEC ^ . pts . flags ^ [ I ] := pEC ^ . pts . flags ^ [ I ] or TT_Flag_On_Curve

(**********************************************)
(* FLIPRGOFF : FLIP RanGe OFF                 *)
(* CodeRange : $82                            *)

procedure TInterpreter . Ins_FLIPRGOFF ( args : PStorage ):
    var
        I , K , L : Int
    K := args ^ [ 1 ]
    L := args ^ [ 0 ]

    if ( K < 0 ) or ( K >= pEC ^ . pts . n_points ) or ( L < 0 ) or ( L >= pEC ^ . pts . n_points ) then:
        pEC ^ . error := TT_Err_Invalid_Reference
        exit

    for I := L to K do:
        pEC ^ . pts . flags ^ [ I ] := pEC ^ . pts . flags ^ [ I ] and not TT_Flag_On_Curve

function TInterpreter . Compute_Point_Displacement ( out x : TT_F26dot6 ; out y : TT_F26dot6 ; out zone : PGlyph_Zone ; out refp : Int ) : TError:
    var
        zp : PGlyph_Zone
        p : Int
        d : TT_F26dot6

    Compute_Point_Displacement := Success

    case opcode and 1 of:
        0:
            zp := @ pEC ^ . zp1
            p := pEC ^ . GS . rp2
        1:
            zp := @ pEC ^ . zp0
            p := pEC ^ . GS . rp1

    if ( p < 0 ) or ( p >= zp ^ . n_points ) then:
        pEC ^ . error := TT_Err_Invalid_Displacement
        Compute_Point_Displacement := Failure
        exit

    zone := zp
    refp := p

    d := pEC ^ . func_project ( zp ^ . cur ^ [ p ] , zp ^ . org ^ [ p ] )

    x := MulDiv_Round ( d , Long ( pEC ^ . GS . freeVector . x ) * $10000 , pEC ^ . F_dot_P )
    y := MulDiv_Round ( d , Long ( pEC ^ . GS . freeVector . y ) * $10000 , pEC ^ . F_dot_P )

procedure TInterpreter . Move_Zp2_Point ( point : Int ; dx : TT_F26dot6 ; dy : TT_F26dot6 ):
    if pEC ^ . GS . freeVector . x <> 0 then:
        inc ( pEC ^ . zp2 . cur ^ [ point ] . x , dx )
        pEC ^ . zp2 . flags ^ [ point ] := pEC ^ . zp2 . flags ^ [ point ] or TT_Flag_Touched_X

    if pEC ^ . GS . freeVector . y <> 0 then:
        inc ( pEC ^ . zp2 . cur ^ [ point ] . y , dy )
        pEC ^ . zp2 . flags ^ [ point ] := pEC ^ . zp2 . flags ^ [ point ] or TT_Flag_Touched_Y

(**********************************************)
(* SHP[a]    : SHift Point by the last point  *)
(* CodeRange : $32-33                         *)

procedure TInterpreter . Ins_SHP ( args : PStorage ):
    var
        zp : PGlyph_Zone
        refp : Int

        dx : TT_F26dot6
        dy : TT_F26dot6
        point : Int

    if Compute_Point_Displacement ( dx , dy , zp , refp ) then:
        exit

    if top < pEC ^ . GS . loop then:
        pEC ^ . error := TT_Err_Invalid_Reference
        exit

    while pEC ^ . GS . loop > 0 do:

        dec ( opargs )

        point := pEC ^ . stack ^ [ opargs ]

        if ( point < 0 ) or ( point >= pEC ^ . zp2 . n_points ) then:
            pEC ^ . error := TT_Err_Invalid_Reference
            exit

        Move_Zp2_Point ( point , dx , dy )

        dec ( pEC ^ . GS . loop )

    pEC ^ . GS . loop := 1
    new_top := opargs

(**********************************************)
(* SHC[a]    : SHift Contour                  *)
(* CodeRange : $34-35                         *)

procedure TInterpreter . Ins_SHC ( args : PStorage ):
    var
        zp : PGlyph_Zone
        refp : Int
        dx : TT_F26dot6
        dy : TT_F26dot6

        contour , i : Int

        first_point , last_point : Int

    contour := args ^ [ 0 ]

    if ( args ^ [ 0 ] < 0 ) or ( args ^ [ 0 ] >= pEC ^ . pts . n_contours ) then:
        pEC ^ . error := TT_Err_Invalid_Reference
        exit

    if Compute_Point_Displacement ( dx , dy , zp , refp ) then:
        exit

    if contour = 0 then:
        first_point := 0
    else:
        first_point := pEC ^ . pts . conEnds ^ [ contour - 1 ] + 1

    last_point := pEC ^ . pts . conEnds ^ [ contour ]

    for i := first_point to last_point do:
        if ( zp ^ . cur <> pEC ^ . zp2 . cur ) or ( refp <> i ) then:

            Move_Zp2_Point ( i , dx , dy )

(**********************************************)
(* SHZ[a]    : SHift Zone                     *)
(* CodeRange : $36-37                         *)

procedure TInterpreter . Ins_SHZ ( args : PStorage ):
    var
        zp : PGlyph_Zone
        refp : Int
        dx : TT_F26dot6
        dy : TT_F26dot6

        i : Int

        last_point : Int

    //zone := args^[0];

    if ( args ^ [ 0 ] < 0 ) or ( args ^ [ 0 ] > 1 ) then:
        pEC ^ . error := TT_Err_Invalid_Reference
        exit

    if Compute_Point_Displacement ( dx , dy , zp , refp ) then:
        exit

    last_point := zp ^ . n_points - 1

    for i := 0 to last_point do:
        if ( zp ^ . cur <> pEC ^ . zp2 . cur ) or ( refp <> i ) then:

            Move_Zp2_Point ( i , dx , dy )

(**********************************************)
(* SHPIX[]   : SHift points by a PIXel amount *)
(* CodeRange : $38                            *)

procedure TInterpreter . Ins_SHPIX ( args : PStorage ):
    var
        dx : TT_F26dot6
        dy : TT_F26dot6
        point : Int

    if top < pEC ^ . GS . loop then:
        pEC ^ . error := TT_Err_Invalid_Reference
        exit

    dx := MulDiv_Round ( args ^ [ 0 ] , pEC ^ . GS . freeVector . x , $4000 )

    dy := MulDiv_Round ( args ^ [ 0 ] , pEC ^ . GS . freeVector . y , $4000 )

    while pEC ^ . GS . loop > 0 do:

        dec ( opargs )

        point := pEC ^ . stack ^ [ opargs ]

        if ( point < 0 ) or ( point >= pEC ^ . zp2 . n_points ) then:
            pEC ^ . error := TT_Err_Invalid_Reference
            exit

        Move_Zp2_Point ( point , dx , dy )

        dec ( pEC ^ . GS . loop )

    pEC ^ . GS . loop := 1
    new_top := opargs

(**********************************************)
(* MSIRP[a]  : Move Stack Indirect Relative   *)
(* CodeRange : $3A-$3B                        *)

procedure TInterpreter . Ins_MSIRP ( args : PStorage ):
    var
        point : Int
        distance : TT_F26dot6

    point := args ^ [ 0 ]

    if ( args ^ [ 0 ] < 0 ) or ( args ^ [ 0 ] >= pEC ^ . zp1 . n_points ) then:
        pEC ^ . error := TT_Err_Invalid_Reference
        exit

    (* XXX : UNDOCUMENTED - Twilight Zone *)

    (* Again, one stupid undocumented feature found in the *)
    (* twilight zone. What did these guys had in mind when *)
    (* they wrote the spec ? There _must_ be another       *)
    (* specification than the published one !! #@%$& !!    *)

    if pEC ^ . GS . gep0 = 0 then:
        (* if in twilight zone *)
        pEC ^ . zp1 . org ^ [ point ] := pEC ^ . zp0 . org ^ [ pEC ^ . GS . rp0 ]
        pEC ^ . zp1 . cur ^ [ point ] := pEC ^ . zp1 . org ^ [ point ]

    distance := pEC ^ . func_project ( pEC ^ . zp1 . cur ^ [ point ] , pEC ^ . zp0 . cur ^ [ pEC ^ . GS . rp0 ] )

    pEC ^ . func_move ( @ pEC ^ . zp1 , point , args ^ [ 1 ] - distance )

    pEC ^ . GS . rp1 := pEC ^ . GS . rp0
    pEC ^ . GS . rp2 := point

    if opcode and 1 <> 0 then:
        pEC ^ . GS . rp0 := point

(**********************************************)
(* MDAP[a]   : Move Direct Absolute Point     *)
(* CodeRange : $2E-$2F                        *)

procedure TInterpreter . Ins_MDAP ( args : PStorage ):
    var
        point : Int
        cur_dist : TT_F26dot6
        distance : TT_F26dot6
    point := args ^ [ 0 ]

    if ( args ^ [ 0 ] < 0 ) or ( args ^ [ 0 ] >= pEC ^ . zp0 . n_points ) then:
        pEC ^ . error := TT_Err_Invalid_Reference
        exit

    (* XXXX Is there some undocumented feature while in the *)
    (*      twilight zone ??                                *)

    if opcode and 1 <> 0 then:

        cur_dist := pEC ^ . func_project ( pEC ^ . zp0 . cur ^ [ point ] , Null_Vector )

        distance := pEC ^ . func_round ( cur_dist , pEC ^ . metrics . compensations [ 0 ] ) - cur_dist
    else:
        distance := 0

    pEC ^ . func_move ( @ pEC ^ . zp0 , point , distance )

    pEC ^ . GS . rp0 := point
    pEC ^ . GS . rp1 := point

(**********************************************)
(* MIAP[a]   : Move Indirect Absolute Point   *)
(* CodeRange : $3E-$3F                        *)

procedure TInterpreter . Ins_MIAP ( args : PStorage ):
    var
        cvtEntry : Int
        point : Int
        distance : TT_F26dot6
        org_dist : TT_F26dot6
    cvtEntry := args ^ [ 1 ]
    point := args ^ [ 0 ]

    if ( args ^ [ 0 ] < 0 ) or ( args ^ [ 0 ] >= pEC ^ . zp0 . n_points ) or ( args ^ [ 1 ] < 0 ) or ( args ^ [ 1 ] >= pEC ^ . cvtSize ) then:
        pEC ^ . error := TT_Err_Invalid_Reference
        exit

    (* Undocumented :                                    *)
    (*                                                   *)
    (* The behaviour of an MIAP instruction is quite     *)
    (* different when used in the twilight zone^.        *)
    (*                                                   *)
    (* First, no control value cutin test is performed   *)
    (* as it would fail anyway. Second, the original     *)
    (* point, i.e. (org_x,org_y) of zp0.point, is set   *)
    (* to the absolute, unrounded, distance found in     *)
    (* the CVT.                                          *)
    (*                                                   *)
    (* This is used in the CVT programs of the Microsoft *)
    (* fonts Arial, Times, etc.., in order to re-adjust  *)
    (* some key font heights. It allows the use of the   *)
    (* IP instruction in the twilight zone, which        *)
    (* otherwise would be "illegal" per se the specs :)  *)
    (*                                                   *)
    (* We implement it with a special sequence for the   *)
    (* twilight zone. This is a bad hack, but it seems   *)
    (* to work..                                         *)
    (*                                         - David   *)

    distance := pEC ^ . func_read_cvt ( cvtEntry )

    if pEC ^ . GS . gep0 = 0 then:
        (* If in twilight zone *)
        pEC ^ . zp0 . org ^ [ point ] . y := MulDiv_Round ( pEC ^ . GS . freeVector . x , distance , $4000 )

        pEC ^ . zp0 . org ^ [ point ] . y := MulDiv_Round ( pEC ^ . GS . freeVector . y , distance , $4000 )

        pEC ^ . zp0 . cur ^ [ point ] := pEC ^ . zp0 . org ^ [ point ]

    org_dist := pEC ^ . func_project ( pEC ^ . zp0 . cur ^ [ point ] , Null_Vector )

    if opcode and 1 <> 0 then:
        (* rounding and control cutin flag *)

        if abs ( distance - org_dist ) > pEC ^ . GS . control_value_cutin then:
            distance := org_dist

        distance := pEC ^ . func_round ( distance , pEC ^ . metrics . compensations [ 0 ] )

    pEC ^ . func_move ( @ pEC ^ . zp0 , point , distance - org_dist )

    pEC ^ . GS . rp0 := point
    pEC ^ . GS . rp1 := point

(**********************************************)
(* MDRP[abcde] : Move Direct Relative Point   *)
(* CodeRange   : $C0-$DF                      *)

procedure TInterpreter . Ins_MDRP ( args : PStorage ):
    var
        point : Int
        distance : TT_F26dot6
        org_dist : TT_F26dot6
    point := args ^ [ 0 ]

    if ( args ^ [ 0 ] < 0 ) or ( args ^ [ 0 ] >= pEC ^ . zp1 . n_points ) then:
        pEC ^ . error := TT_Err_Invalid_Reference
        exit

    (* XXXX Is there some undocumented feature while in the *)
    (*      twilight zone ??                                *)

    org_dist := pEC ^ . func_dualProj ( pEC ^ . zp1 . org ^ [ point ] , pEC ^ . zp0 . org ^ [ pEC ^ . GS . rp0 ] )
    (* single width cutin test *)

    if abs ( org_dist ) < pEC ^ . GS . single_width_cutin then:

        if org_dist >= 0 then:
            org_dist := pEC ^ . GS . single_width_value
        else:
            org_dist := - pEC ^ . GS . single_width_value

    (* round flag *)

    if opcode and 4 <> 0 then:

        distance := pEC ^ . func_round ( org_dist , pEC ^ . metrics . compensations [ opcode and 3 ] )
    else:
        distance := Round_None ( org_dist , pEC ^ . metrics . compensations [ opcode and 3 ] )

    (* minimum distance flag *)

    if opcode and 8 <> 0 then:

        if org_dist >= 0 then:

            if distance < pEC ^ . GS . minimum_distance then:
                distance := pEC ^ . GS . minimum_distance
            else:
        else if distance > - pEC ^ . GS . minimum_distance then:
            distance := - pEC ^ . GS . minimum_distance

    (* now move the point *)

    org_dist := pEC ^ . func_project ( pEC ^ . zp1 . cur ^ [ point ] , pEC ^ . zp0 . cur ^ [ pEC ^ . GS . rp0 ] )

    pEC ^ . func_move ( @ pEC ^ . zp1 , point , distance - org_dist )

    pEC ^ . GS . rp1 := pEC ^ . GS . rp0
    pEC ^ . GS . rp2 := point

    if opcode and 16 <> 0 then:
        pEC ^ . GS . rp0 := point

(**********************************************)
(* MIRP[abcde] : Move Indirect Relative Point *)
(* CodeRange   : $E0-$FF                      *)

procedure TInterpreter . Ins_MIRP ( args : PStorage ):
    var
        point : Int
        cvtEntry : Int
        cvt_dist : TT_F26dot6
        distance : TT_F26dot6
        cur_dist : TT_F26dot6
        org_dist : TT_F26dot6

    point := args ^ [ 0 ]
    cvtEntry := args ^ [ 1 ]

    (* XXX : UNDOCUMENTED => cvt[-1] = 0 ???? *)

    if ( args ^ [ 0 ] < 0 ) or ( args ^ [ 0 ] >= pEC ^ . zp1 . n_points ) or ( args ^ [ 1 ] < - 1 ) or ( args ^ [ 1 ] >= pEC ^ . cvtSize ) then:
        pEC ^ . error := TT_Err_Invalid_Reference
        exit

    if cvtEntry < 0 then:
        cvt_dist := 0
    else:
        cvt_dist := pEC ^ . func_read_cvt ( cvtEntry )

    (* single width test *)

    if abs ( cvt_dist ) < pEC ^ . GS . single_width_cutin then:

        if cvt_dist >= 0 then:
            cvt_dist := pEC ^ . GS . single_width_value
        else:
            cvt_dist := - pEC ^ . GS . single_width_value

    (* XXX : Undocumented - twilight zone *)

    if pEC ^ . GS . gep1 = 0 then:
        (* if in twilight zone *)
        pEC ^ . zp1 . org ^ [ point ] . x := pEC ^ . zp0 . org ^ [ pEC ^ . GS . rp0 ] . x + MulDiv_Round ( cvt_dist , pEC ^ . GS . freeVector . x , $4000 )

        pEC ^ . zp1 . org ^ [ point ] . x := pEC ^ . zp0 . org ^ [ pEC ^ . GS . rp0 ] . y + MulDiv_Round ( cvt_dist , pEC ^ . GS . freeVector . y , $4000 )

        pEC ^ . zp1 . cur ^ [ point ] := pEC ^ . zp1 . org ^ [ point ]

    org_dist := pEC ^ . func_dualProj ( pEC ^ . zp1 . org ^ [ point ] , pEC ^ . zp0 . org ^ [ pEC ^ . GS . rp0 ] )

    cur_dist := pEC ^ . func_Project ( pEC ^ . zp1 . cur ^ [ point ] , pEC ^ . zp0 . cur ^ [ pEC ^ . GS . rp0 ] )

    (* auto-flip test *)

    if pEC ^ . GS . auto_flip then:
        if ( org_dist xor cvt_dist < 0 ) then:
            cvt_dist := - cvt_dist

    (* control value cutin and round *)

    if opcode and 4 <> 0 then:
        (* XXX : UNDOCUMENTED : only perform cut-in test when both *)
        (*       zone pointers refer to the points zone            *)

        if pEC ^ . GS . gep0 = pEC ^ . GS . gep1 then:
            if abs ( cvt_dist - org_dist ) >= pEC ^ . GS . control_value_cutin then:
                cvt_dist := org_dist

        distance := pEC ^ . func_round ( cvt_dist , pEC ^ . metrics . compensations [ opcode and 3 ] )
    else:
        distance := Round_None ( cvt_dist , pEC ^ . metrics . compensations [ opcode and 3 ] )

    (* minimum distance test *)

    if opcode and 8 <> 0 then:
        if org_dist >= 0 then:

            if distance < pEC ^ . GS . minimum_distance then:
                distance := pEC ^ . GS . minimum_distance
            else:
        else if distance > - pEC ^ . GS . minimum_distance then:
            distance := - pEC ^ . GS . minimum_distance

    pEC ^ . func_move ( @ pEC ^ . zp1 , point , distance - cur_dist )

    pEC ^ . GS . rp1 := pEC ^ . GS . rp0

    if opcode and 16 <> 0 then:
        pEC ^ . GS . rp0 := point

    (* UNDOCUMENTED !! *)

    pEC ^ . GS . rp2 := point

(**********************************************)
(* ALIGNRP[]   : ALIGN Relative Point         *)
(* CodeRange   : $3C                          *)

procedure TInterpreter . Ins_ALIGNRP ( args : PStorage ):
    var
        point : Int
        distance : TT_F26dot6
    if top < pEC ^ . GS . loop then:
        pEC ^ . error := TT_Err_Invalid_Reference
        exit

    while pEC ^ . GS . loop > 0 do:

        dec ( opargs )

        point := pEC ^ . stack ^ [ opargs ]

        if ( point < 0 ) or ( point >= pEC ^ . zp1 . n_points ) then:
            pEC ^ . error := TT_Err_Invalid_Reference
            exit

        distance := pEC ^ . func_project ( pEC ^ . zp1 . cur ^ [ point ] , pEC ^ . zp0 . cur ^ [ pEC ^ . GS . rp0 ] )

        pEC ^ . func_move ( @ pEC ^ . zp1 , point , - distance )

        dec ( pEC ^ . GS . loop )

    pEC ^ . GS . loop := 1
    new_top := opargs

(**********************************************)
(* AA[]        : Adjust Angle                 *)
(* CodeRange   : $7F                          *)

procedure TInterpreter . Ins_AA ( args : PStorage ):
    (* Intentional - no longer supported *)

(**********************************************)
(* ISECT[]     : moves point to InterSECTion  *)
(* CodeRange   : $0F                          *)

procedure TInterpreter . Ins_ISECT ( args : PStorage ):
    var
        point : Int
        a0 , a1 : Int
        b0 , b1 : Int

        discriminant : TT_F26dot6
        dx , dy , dax , day , dbx , dby : TT_F26dot6

        val : TT_F26dot6

        R : TT_Vector

    point := args ^ [ 0 ]
    a0 := args ^ [ 1 ]
    a1 := args ^ [ 2 ]
    b0 := args ^ [ 3 ]
    b1 := args ^ [ 4 ]

    if ( b0 >= pEC ^ . zp0 . n_points ) or ( b1 >= pEC ^ . zp0 . n_points ) or ( a0 >= pEC ^ . zp1 . n_points ) or ( a1 >= pEC ^ . zp1 . n_points ) or ( point >= pEC ^ . zp0 . n_points ) then:
        pEC ^ . error := TT_Err_Invalid_Reference
        exit
    (*
     if   Normalize( pEC^.zp1.cur_x^[a1] - pEC^.zp1.cur_x^[a0],
                     pEC^.zp1.cur_y^[a1] - pEC^.zp1.cur_y^[a0],
                     U )
        and
          Normalize( - pEC^.zp0.cur_x^[b1] - pEC^.zp0.cur_x^[b0],
                       pEC^.zp0.cur_y^[b1] - pEC^.zp0.cur_y^[b0],
                       V )
       then
         begin

           dx := MulDiv_Round( pEC^.zp0.cur_x^[b0] -
                               pEC^.zp1.cur_x^[a0],
                               V.x,
                               $4000 ) +

                 MulDiv_Round( pEC^.zp0.cur_y^[b0] -
                               pEC^.zp1.cur_y^[a0],
                               V.y,
                               $4000 );

           dy := MulDiv_Round( U.x, V.x, $4000 ) +
                 MulDiv_Round( U.y, V.y, $4000 );

           if dy <> 0 then
           begin
             dx := MulDiv_Round( dx, $4000, dy );

             pEC^.zp2.flags^[point] := pEC^.zp2.flags^[point] or
                                      TT_Flag_Touched_Both;

             pEC^.zp2.cur_x^[point] := pEC^.zp1.cur_x^[a0] +

                      MulDiv_Round( dx, U.x, $4000 );

             pEC^.zp2.cur_y^[point] := pEC^.zp1.cur_y^[a0] +

                      MulDiv_Round( dx, U.y, $4000 );

             exit;
           end;
        end;
 *)
    dbx := pEC ^ . zp0 . cur ^ [ b1 ] . x - pEC ^ . zp0 . cur ^ [ b0 ] . x
    dby := pEC ^ . zp0 . cur ^ [ b1 ] . y - pEC ^ . zp0 . cur ^ [ b0 ] . y

    dax := pEC ^ . zp1 . cur ^ [ a1 ] . x - pEC ^ . zp1 . cur ^ [ a0 ] . x
    day := pEC ^ . zp1 . cur ^ [ a1 ] . y - pEC ^ . zp1 . cur ^ [ a0 ] . y

    dx := pEC ^ . zp0 . cur ^ [ b0 ] . x - pEC ^ . zp1 . cur ^ [ a0 ] . x
    dy := pEC ^ . zp0 . cur ^ [ b0 ] . y - pEC ^ . zp1 . cur ^ [ a0 ] . y

    pEC ^ . zp2 . flags ^ [ point ] := pEC ^ . zp2 . flags ^ [ point ] or TT_Flag_Touched_Both

    discriminant := MulDiv ( dax , - dby , $40 ) + MulDiv ( day , dbx , $40 )

    if abs ( discriminant ) >= $40 then:

        val := MulDiv ( dx , - dby , $40 ) + MulDiv ( dy , dbx , $40 )

        R . x := MulDiv ( val , dax , discriminant )
        R . y := MulDiv ( val , day , discriminant )

        pEC ^ . zp2 . cur ^ [ point ] . x := pEC ^ . zp1 . cur ^ [ a0 ] . x + R . x
        pEC ^ . zp2 . cur ^ [ point ] . y := pEC ^ . zp1 . cur ^ [ a0 ] . y + R . y
    else:

        (* else, take the middle of the middles of A and B *)

        pEC ^ . zp2 . cur ^ [ point ] . x := ( pEC ^ . zp1 . cur ^ [ a0 ] . x + pEC ^ . zp1 . cur ^ [ a1 ] . x + pEC ^ . zp0 . cur ^ [ b0 ] . x + pEC ^ . zp0 . cur ^ [ b1 ] . x ) div 4

        pEC ^ . zp2 . cur ^ [ point ] . y := ( pEC ^ . zp1 . cur ^ [ a0 ] . y + pEC ^ . zp1 . cur ^ [ a1 ] . y + pEC ^ . zp0 . cur ^ [ b0 ] . y + pEC ^ . zp0 . cur ^ [ b1 ] . y ) div 4

(**********************************************)
(* ALIGNPTS[]  : ALIGN PoinTS                 *)
(* CodeRange   : $27                          *)

procedure TInterpreter . Ins_ALIGNPTS ( args : PStorage ):
    var
        p1 , p2 : Int
        distance : TT_F26dot6
    p1 := args ^ [ 0 ]
    p2 := args ^ [ 1 ]

    if ( args ^ [ 0 ] < 0 ) or ( args ^ [ 0 ] >= pEC ^ . zp1 . n_points ) or ( args ^ [ 1 ] < 0 ) or ( args ^ [ 1 ] >= pEC ^ . zp0 . n_points ) then:
        pEC ^ . error := TT_Err_Invalid_Reference
        exit

    distance := pEC ^ . func_project ( pEC ^ . zp0 . cur ^ [ p2 ] , pEC ^ . zp1 . cur ^ [ p1 ] ) div 2

    pEC ^ . func_move ( @ pEC ^ . zp1 , p1 , distance )
    pEC ^ . func_move ( @ pEC ^ . zp0 , p2 , - distance )

(**********************************************)
(* IP[]        : Interpolate Point            *)
(* CodeRange   : $39                          *)

procedure TInterpreter . Ins_IP ( args : PStorage ):
    var
        org_a : TT_F26dot6
        org_b : TT_F26dot6
        org_x : TT_F26dot6
        cur_a : TT_F26dot6
        cur_b : TT_F26dot6
        cur_x : TT_F26dot6

        distance : TT_F26dot6

        point : Int

    if top < pEC ^ . GS . loop then:
        pEC ^ . error := TT_Err_Invalid_Reference
        exit

    org_a := pEC ^ . func_dualProj ( pEC ^ . zp0 . org ^ [ pEC ^ . GS . rp1 ] , Null_Vector )

    org_b := pEC ^ . func_dualProj ( pEC ^ . zp1 . org ^ [ pEC ^ . GS . rp2 ] , Null_Vector )

    cur_a := pEC ^ . func_project ( pEC ^ . zp0 . cur ^ [ pEC ^ . GS . rp1 ] , Null_Vector )

    cur_b := pEC ^ . func_project ( pEC ^ . zp1 . cur ^ [ pEC ^ . GS . rp2 ] , Null_Vector )

    while pEC ^ . GS . loop > 0 do:

        dec ( opargs )

        point := pEC ^ . stack ^ [ opargs ]

        org_x := pEC ^ . func_dualProj ( pEC ^ . zp2 . org ^ [ point ] , Null_Vector )

        cur_x := pEC ^ . func_project ( pEC ^ . zp2 . cur ^ [ point ] , Null_Vector )

        if ( ( org_a <= org_b ) and ( org_x <= org_a ) ) or ( ( org_a > org_b ) and ( org_x >= org_a ) ) then:
            distance := ( cur_a - org_a ) + ( org_x - cur_x )
        else if ( ( org_a <= org_b ) and ( org_x >= org_b ) ) or ( ( org_a > org_b ) and ( org_x < org_b ) ) then:
            distance := ( cur_b - org_b ) + ( org_x - cur_x )
        else:
            (* note : it seems that rounding this value isn't a good *)
            (*        idea ( width of capital 'S' in Times           *)

            distance := MulDiv ( cur_b - cur_a , org_x - org_a , org_b - org_a ) + ( cur_a - cur_x )

        pEC ^ . func_move ( @ pEC ^ . zp2 , point , distance )

        dec ( pEC ^ . GS . loop )

    pEC ^ . GS . loop := 1
    new_top := opargs

(**********************************************)
(* UTP[a]      : UnTouch Point                *)
(* CodeRange   : $29                          *)

procedure TInterpreter . Ins_UTP ( args : PStorage ):
    var
        mask : Byte
    if ( args ^ [ 0 ] < 0 ) or ( args ^ [ 0 ] >= pEC ^ . zp0 . n_points ) then:
        pEC ^ . error := TT_Err_Invalid_Reference
        exit

    mask := $FF

    if pEC ^ . GS . freeVector . x <> 0 then:
        mask := mask and not TT_Flag_Touched_X
    if pEC ^ . GS . freeVector . y <> 0 then:
        mask := mask and not TT_Flag_Touched_Y

    pEC ^ . zp0 . flags ^ [ args ^ [ 0 ] ] := pEC ^ . zp0 . flags ^ [ args ^ [ 0 ] ] and mask

(**********************************************)
(* IUP[a]      : Interpolate Untouched Points *)
(* CodeRange   : $30-$31                      *)

procedure TInterpreter . Ins_IUP ( args : PStorage ):
    var
        mask : byte

        (* first point of contour        *)
        (* end point (last+1) of contour *)
        (* first touched point in contour   *)
        (* current touched point in contour *)
        (* current point   *)
        first_point , end_point , first_touched , cur_touched , point , contour : Int
        (* current contour *)

        (* original and current coordinate *)
        orgs , curs : TT_Points
        (* arrays                          *)

    procedure Shift_X ( p1 , p2 , p : Int ):
        var
            i : Int
            x : TT_F26dot6
        x := curs ^ [ p ] . x - orgs ^ [ p ] . x

        for i := p1 to p - 1 do:
            inc ( curs ^ [ i ] . x , x )
        for i := p + 1 to p2 do:
            inc ( curs ^ [ i ] . x , x )

    procedure Shift_Y ( p1 , p2 , p : Int ):
        var
            i : Int
            y : TT_F26dot6
        y := curs ^ [ p ] . y - orgs ^ [ p ] . y

        for i := p1 to p - 1 do:
            inc ( curs ^ [ i ] . y , y )
        for i := p + 1 to p2 do:
            inc ( curs ^ [ i ] . y , y )

    procedure Interp_X ( p1 , p2 , ref1 , ref2 : Int ):
        var
            i : Int
            x , x1 , x2 , d1 , d2 : TT_F26dot6

        if p1 > p2 then:
            exit

        x1 := orgs ^ [ ref1 ] . x
        d1 := curs ^ [ ref1 ] . x - orgs ^ [ ref1 ] . x
        x2 := orgs ^ [ ref2 ] . x
        d2 := curs ^ [ ref2 ] . x - orgs ^ [ ref2 ] . x

        if x1 = x2 then:
            for i := p1 to p2 do:
                x := orgs ^ [ i ] . x
                if x <= x1 then:
                    x := x + d1
                else:
                    x := x + d2

                curs ^ [ i ] . x := x

        else if x1 < x2 then:

            for i := p1 to p2 do:
                x := orgs ^ [ i ] . x

                if ( x <= x1 ) then:
                    x := x + d1
                else if ( x >= x2 ) then:
                    x := x + d2
                else:
                    x := curs ^ [ ref1 ] . x + MulDiv ( x - x1 , curs ^ [ ref2 ] . x - curs ^ [ ref1 ] . x , x2 - x1 )

                curs ^ [ i ] . x := x
        else:

            (* x2 < x1 *)

            for i := p1 to p2 do:
                x := orgs ^ [ i ] . x

                if ( x <= x2 ) then:
                    x := x + d2
                else if ( x >= x1 ) then:
                    x := x + d1
                else:
                    x := curs ^ [ ref1 ] . x + MulDiv ( x - x1 , curs ^ [ ref2 ] . x - curs ^ [ ref1 ] . x , x2 - x1 )

                curs ^ [ i ] . x := x

    procedure Interp_Y ( p1 , p2 , ref1 , ref2 : Int ):
        var
            i : Int
            y , y1 , y2 , d1 , d2 : TT_F26dot6

        if p1 > p2 then:
            exit

        y1 := orgs ^ [ ref1 ] . y
        d1 := curs ^ [ ref1 ] . y - orgs ^ [ ref1 ] . y
        y2 := orgs ^ [ ref2 ] . y
        d2 := curs ^ [ ref2 ] . y - orgs ^ [ ref2 ] . y

        if y1 = y2 then:
            for i := p1 to p2 do:
                y := orgs ^ [ i ] . y
                if y <= y1 then:
                    y := y + d1
                else:
                    y := y + d2

                curs ^ [ i ] . y := y

        else if y1 < y2 then:

            for i := p1 to p2 do:
                y := orgs ^ [ i ] . y

                if ( y <= y1 ) then:
                    y := y + d1
                else if ( y >= y2 ) then:
                    y := y + d2
                else:
                    y := curs ^ [ ref1 ] . y + MulDiv ( y - y1 , curs ^ [ ref2 ] . y - curs ^ [ ref1 ] . y , y2 - y1 )

                curs ^ [ i ] . y := y
        else:

            (* y2 < y1 *)

            for i := p1 to p2 do:
                y := orgs ^ [ i ] . y

                if ( y <= y2 ) then:
                    y := y + d2
                else if ( y >= y1 ) then:
                    y := y + d1
                else:
                    y := curs ^ [ ref1 ] . y + MulDiv ( y - y1 , curs ^ [ ref2 ] . y - curs ^ [ ref1 ] . y , y2 - y1 )

                curs ^ [ i ] . y := y

    orgs := pEC ^ . pts . org
    curs := pEC ^ . pts . cur

    case opcode and 1 of:
        0:
            mask := TT_Flag_Touched_Y
        1:
            mask := TT_Flag_Touched_X

    with pEC ^ do:

        contour := 0
        point := 0

        repeat:

            end_point := pts . conEnds ^ [ contour ]
            first_point := point

            while ( point <= end_point ) and ( pts . flags ^ [ point ] and mask = 0 ) do:
                inc ( point )

            if point <= end_point then:

                first_touched := point
                cur_touched := point

                inc ( point )

                while ( point <= end_point ) do:
                    if pts . flags ^ [ point ] and mask <> 0 then:
                        if opcode and 1 <> 0 then:
                            Interp_X ( cur_touched + 1 , point - 1 , cur_touched , point )
                        else:
                            Interp_Y ( cur_touched + 1 , point - 1 , cur_touched , point )

                        cur_touched := point

                    inc ( point )

                if cur_touched = first_touched then:
                    if opcode and 1 <> 0 then:
                        Shift_X ( first_point , end_point , cur_touched )
                    else:
                        Shift_Y ( first_point , end_point , cur_touched )
                else:
                    if opcode and 1 <> 0 then:
                        interp_x ( cur_touched + 1 , end_point , cur_touched , first_touched )
                        interp_x ( first_point , first_touched - 1 , cur_touched , first_touched )
                    else:
                        interp_y ( cur_touched + 1 , end_point , cur_touched , first_touched )
                        interp_y ( first_point , first_touched - 1 , cur_touched , first_touched )

            inc ( contour )

        until contour >= pts . n_contours

(**********************************************)
(* DELTAPn[]   : DELTA Exceptions P1, P2, P3  *)
(* CodeRange   : $5D,$71,$72                  *)

procedure TInterpreter . Ins_DELTAP ( args : PStorage ):
    var
        nump : Int
        k : Int
        A , B , C : Int

    nump := args ^ [ 0 ]

    for K := 1 to nump do:
        if opargs < 2 then:
            pEC ^ . error := TT_Err_Too_Few_Arguments
            exit

        dec ( opargs , 2 )

        A := pEC ^ . stack ^ [ opargs + 1 ]
        B := pEC ^ . stack ^ [ opargs ]

        (* XXX :                                              *)
        (* some commonly fonts have broke programs where the  *)
        (* the point reference has an invalid value. Here, we *)
        (* simply ignore them, because a DeltaP won't change  *)
        (* a glyph shape dramatically..                       *)
        (*                                                    *)

        if A < pEC ^ . zp0 . n_points then:
            C := ( B and $F0 ) shr 4

            Case opcode of:
                $5D:;
                $71:
                    C := C + 16
                $72:
                    C := C + 32

            C := C + pEC ^ . GS . delta_Base

            if GET_Ppem = C then:
                B := ( B and $F ) - 8
                if B >= 0 then:
                    B := B + 1
                B := ( B * 64 ) div ( 1 shl pEC ^ . GS . delta_Shift )

                pEC ^ . func_move ( @ pEC ^ . zp0 , A , B )

    new_top := opargs

(**********************************************)
(* DELTACn[]   : DELTA Exceptions C1, C2, C3  *)
(* CodeRange   : $73,$74,$75                  *)

procedure TInterpreter . Ins_DELTAC ( args : PStorage ):
    var
        nump : Int
        k : Int
        A , B , C : Int

    nump := args ^ [ 0 ]

    for K := 1 to nump do:
        if opargs < 2 then:
            pEC ^ . error := TT_Err_Too_Few_Arguments
            exit

        dec ( opargs , 2 )

        A := pEC ^ . stack ^ [ opargs + 1 ]
        B := pEC ^ . stack ^ [ opargs ]

        if A >= pEC ^ . cvtSize then:
            pEC ^ . error := TT_Err_Invalid_Reference
            exit

        C := ( B and $F0 ) shr 4

        Case opcode of:
            $73:;
            $74:
                C := C + 16
            $75:
                C := C + 32

        C := C + pEC ^ . GS . delta_Base

        if GET_Ppem = C then:
            B := ( B and $F ) - 8
            if B >= 0 then:
                B := B + 1
            B := ( B * 64 ) div ( 1 shl pEC ^ . GS . delta_Shift )

            pEC ^ . func_move_cvt ( A , B )

    new_top := opargs

(****************************************************************)
(*                                                              *)
(* MISC. INSTRUCTIONS                                           *)
(*                                                              *)
(****************************************************************)

(***********************************************************)
(* DEBUG[]     : DEBUG. Unsupported                        *)
(* CodeRange   : $4F                                       *)

(* NOTE : The original instruction pops a value from the stack *)

procedure TInterpreter . Ins_DEBUG ( args : PStorage ):
    pEC ^ . error := TT_Err_Debug_Opcode

(**********************************************)
(* GETINFO[]   : GET INFOrmation              *)
(* CodeRange   : $88                          *)

procedure TInterpreter . Ins_GETINFO ( args : PStorage ):
    var
        K : Int
    K := 0

    if args ^ [ 0 ] and 1 <> 0 then:
        K := 3
    (* We return then Windows 3.1 version number *)
    (* for the font scaler                       *)

    if false then:
        {%H-}
        K := K or $80
    (* Has the glyph been rotated ? *)
    (* XXXX TO DO *)

    if false then:
        {%H-}
        K := K or $100
    (* Has the glyph been stretched ? *)
    (* XXXX TO DO *)

    args ^ [ 0 ] := K

procedure TInterpreter . Ins_UNKNOWN ( args : PStorage ):
    pEC ^ . error := TT_Err_Invalid_Opcode

function TInterpreter . GetLastInstruction : string:
    result := Instruct_Dispatch [ opcode ] . name

constructor TInterpreter . Create ( AContext : PExec_Context ; AEnableLog : boolean ):
    var
        numIns : integer
    procedure addIns ( AName : string ; AFunc : TInstruction_Function ):
        if numIns < high ( Instruct_Dispatch ) + 1 then:
            with Instruct_Dispatch [ numIns ] do:
                name := AName
                func := AFunc
            inc ( numIns )
        else:
            raise exception . Create ( 'Too much instructions' )

    pEC := AContext

    enableLog := AEnableLog
    if enableLog then:
        instructionLog := TStringList . Create

    numIns := low ( Instruct_Dispatch )
    addIns ( 'SVTCA y' , Ins_SVTCA )
    addIns ( 'SVTCA x' , Ins_SVTCA )
    addIns ( 'SPvTCA y' , Ins_SPVTCA )
    addIns ( 'SPvTCA x' , Ins_SPVTCA )
    addIns ( 'SFvTCA y' , Ins_SFVTCA )
    addIns ( 'SFvTCA x' , Ins_SFVTCA )
    addIns ( 'SPvTL //' , Ins_SPVTL )
    addIns ( 'SPvTL +' , Ins_SPVTL )
    addIns ( 'SFvTL //' , Ins_SFVTL )
    addIns ( 'SFvTL +' , Ins_SFVTL )
    addIns ( 'SPvFS' , Ins_SPVFS )
    addIns ( 'SFvFS' , Ins_SFVFS )
    addIns ( 'GPV' , Ins_GPV )
    addIns ( 'GFV' , Ins_GFV )
    addIns ( 'SFvTPv' , Ins_SFVTPV )
    addIns ( 'ISECT' , Ins_ISECT )

    addIns ( 'SRP0' , Ins_SRP0 )
    addIns ( 'SRP1' , Ins_SRP1 )
    addIns ( 'SRP2' , Ins_SRP2 )
    addIns ( 'SZP0' , Ins_SZP0 )
    addIns ( 'SZP1' , Ins_SZP1 )
    addIns ( 'SZP2' , Ins_SZP2 )
    addIns ( 'SZPS' , Ins_SZPS )
    addIns ( 'SLOOP' , Ins_SLOOP )
    addIns ( 'RTG' , Ins_RTG )
    addIns ( 'RTHG' , Ins_RTHG )
    addIns ( 'SMD' , Ins_SMD )
    addIns ( 'ELSE' , Ins_ELSE )
    addIns ( 'JMPR' , Ins_JMPR )
    addIns ( 'SCvTCi' , Ins_SCVTCI )
    addIns ( 'SSwCi' , Ins_SSWCI )
    addIns ( 'SSW' , Ins_SSW )

    addIns ( 'DUP' , Ins_DUP )
    addIns ( 'POP' , Ins_POP )
    addIns ( 'CLEAR' , Ins_CLEAR )
    addIns ( 'SWAP' , Ins_SWAP )
    addIns ( 'DEPTH' , Ins_DEPTH )
    addIns ( 'CINDEX' , Ins_CINDEX )
    addIns ( 'MINDEX' , Ins_MINDEX )
    addIns ( 'AlignPTS' , Ins_ALIGNPTS )
    addIns ( 'INS_$28' , Ins_UNKNOWN )
    addIns ( 'UTP' , Ins_UTP )
    addIns ( 'LOOPCALL' , Ins_LOOPCALL )
    addIns ( 'CALL' , Ins_CALL )
    addIns ( 'FDEF' , Ins_FDEF )
    addIns ( 'ENDF' , Ins_ENDF )
    addIns ( 'MDAP[0]' , Ins_MDAP )
    addIns ( 'MDAP[1]' , Ins_MDAP )

    addIns ( 'IUP[0]' , Ins_IUP )
    addIns ( 'IUP[1]' , Ins_IUP )
    addIns ( 'SHP[0]' , Ins_SHP )
    addIns ( 'SHP[1]' , Ins_SHP )
    addIns ( 'SHC[0]' , Ins_SHC )
    addIns ( 'SHC[1]' , Ins_SHC )
    addIns ( 'SHZ[0]' , Ins_SHZ )
    addIns ( 'SHZ[1]' , Ins_SHZ )
    addIns ( 'SHPIX' , Ins_SHPIX )
    addIns ( 'IP' , Ins_IP )
    addIns ( 'MSIRP[0]' , Ins_MSIRP )
    addIns ( 'MSIRP[1]' , Ins_MSIRP )
    addIns ( 'AlignRP' , Ins_ALIGNRP )
    addIns ( 'RTDG' , Ins_RTDG )
    addIns ( 'MIAP[0]' , Ins_MIAP )
    addIns ( 'MIAP[1]' , Ins_MIAP )

    addIns ( 'NPushB' , Ins_NPUSHB )
    addIns ( 'NPushW' , Ins_NPUSHW )
    addIns ( 'WS' , Ins_WS )
    addIns ( 'RS' , Ins_RS )
    addIns ( 'WCvtP' , Ins_WCVTP )
    addIns ( 'RCvt' , Ins_RCVT )
    addIns ( 'GC[0]' , Ins_GC )
    addIns ( 'GC[1]' , Ins_GC )
    addIns ( 'SCFS' , Ins_SCFS )
    addIns ( 'MD[0]' , Ins_MD )
    addIns ( 'MD[1]' , Ins_MD )
    addIns ( 'MPPEM' , Ins_MPPEM )
    addIns ( 'MPS' , Ins_MPS )
    addIns ( 'FlipON' , Ins_FLIPON )
    addIns ( 'FlipOFF' , Ins_FLIPOFF )
    addIns ( 'DEBUG' , Ins_DEBUG )

    addIns ( 'LT' , Ins_LT )
    addIns ( 'LTEQ' , Ins_LTEQ )
    addIns ( 'GT' , Ins_GT )
    addIns ( 'GTEQ' , Ins_GTEQ )
    addIns ( 'EQ' , Ins_EQ )
    addIns ( 'NEQ' , Ins_NEQ )
    addIns ( 'ODD' , Ins_ODD )
    addIns ( 'EVEN' , Ins_EVEN )
    addIns ( 'IF' , Ins_IF )
    addIns ( 'EIF' , Ins_EIF )
    addIns ( 'AND' , Ins_AND )
    addIns ( 'OR' , Ins_OR )
    addIns ( 'NOT' , Ins_NOT )
    addIns ( 'DeltaP1' , Ins_DELTAP )
    addIns ( 'SDB' , Ins_SDB )
    addIns ( 'SDS' , Ins_SDS )

    addIns ( 'ADD' , Ins_ADD )
    addIns ( 'SUB' , Ins_SUB )
    addIns ( 'DIV' , Ins_DIV )
    addIns ( 'MUL' , Ins_MUL )
    addIns ( 'ABS' , Ins_ABS )
    addIns ( 'NEG' , Ins_NEG )
    addIns ( 'FLOOR' , Ins_FLOOR )
    addIns ( 'CEILING' , Ins_CEILING )
    addIns ( 'ROUND[0]' , Ins_ROUND )
    addIns ( 'ROUND[1]' , Ins_ROUND )
    addIns ( 'ROUND[2]' , Ins_ROUND )
    addIns ( 'ROUND[3]' , Ins_ROUND )
    addIns ( 'NROUND[0]' , Ins_ROUND )
    addIns ( 'NROUND[1]' , Ins_ROUND )
    addIns ( 'NROUND[2]' , Ins_ROUND )
    addIns ( 'NROUND[3]' , Ins_ROUND )

    addIns ( 'WCvtF' , Ins_WCVTF )
    addIns ( 'DeltaP2' , Ins_DELTAP )
    addIns ( 'DeltaP3' , Ins_DELTAP )
    addIns ( 'DeltaCn[0]' , Ins_DELTAC )
    addIns ( 'DeltaCn[1]' , Ins_DELTAC )
    addIns ( 'DeltaCn[2]' , Ins_DELTAC )
    addIns ( 'SROUND' , Ins_SROUND )
    addIns ( 'S45Round' , Ins_S45ROUND )
    addIns ( 'JROT' , Ins_JROT )
    addIns ( 'JROF' , Ins_JROF )
    addIns ( 'ROFF' , Ins_ROFF )
    addIns ( 'INS_$7B' , Ins_UNKNOWN )
    addIns ( 'RUTG' , Ins_RUTG )
    addIns ( 'RDTG' , Ins_RDTG )
    addIns ( 'SANGW' , Ins_SANGW )
    addIns ( 'AA' , Ins_AA )

    addIns ( 'FlipPT' , Ins_FLIPPT )
    addIns ( 'FlipRgON' , Ins_FLIPRGON )
    addIns ( 'FlipRgOFF' , Ins_FLIPRGOFF )
    addIns ( 'INS_$83' , Ins_UNKNOWN )
    addIns ( 'INS_$84' , Ins_UNKNOWN )
    addIns ( 'ScanCTRL' , Ins_SCANCTRL )
    addIns ( 'SDPVTL[0]' , Ins_SDPVTL )
    addIns ( 'SDPVTL[1]' , Ins_SDPVTL )
    addIns ( 'GetINFO' , Ins_GETINFO )
    addIns ( 'IDEF' , Ins_IDEF )
    addIns ( 'ROLL' , Ins_ROLL )
    addIns ( 'MAX' , Ins_MAX )
    addIns ( 'MIN' , Ins_MIN )
    addIns ( 'ScanTYPE' , Ins_SCANTYPE )
    addIns ( 'InstCTRL' , Ins_INSTCTRL )
    addIns ( 'INS_$8F' , Ins_UNKNOWN )

    addIns ( 'INS_$90' , Ins_UNKNOWN )
    addIns ( 'INS_$91' , Ins_UNKNOWN )
    addIns ( 'INS_$92' , Ins_UNKNOWN )
    addIns ( 'INS_$93' , Ins_UNKNOWN )
    addIns ( 'INS_$94' , Ins_UNKNOWN )
    addIns ( 'INS_$95' , Ins_UNKNOWN )
    addIns ( 'INS_$96' , Ins_UNKNOWN )
    addIns ( 'INS_$97' , Ins_UNKNOWN )
    addIns ( 'INS_$98' , Ins_UNKNOWN )
    addIns ( 'INS_$99' , Ins_UNKNOWN )
    addIns ( 'INS_$9A' , Ins_UNKNOWN )
    addIns ( 'INS_$9B' , Ins_UNKNOWN )
    addIns ( 'INS_$9C' , Ins_UNKNOWN )
    addIns ( 'INS_$9D' , Ins_UNKNOWN )
    addIns ( 'INS_$9E' , Ins_UNKNOWN )
    addIns ( 'INS_$9F' , Ins_UNKNOWN )

    addIns ( 'INS_$A0' , Ins_UNKNOWN )
    addIns ( 'INS_$A1' , Ins_UNKNOWN )
    addIns ( 'INS_$A2' , Ins_UNKNOWN )
    addIns ( 'INS_$A3' , Ins_UNKNOWN )
    addIns ( 'INS_$A4' , Ins_UNKNOWN )
    addIns ( 'INS_$A5' , Ins_UNKNOWN )
    addIns ( 'INS_$A6' , Ins_UNKNOWN )
    addIns ( 'INS_$A7' , Ins_UNKNOWN )
    addIns ( 'INS_$A8' , Ins_UNKNOWN )
    addIns ( 'INS_$A9' , Ins_UNKNOWN )
    addIns ( 'INS_$AA' , Ins_UNKNOWN )
    addIns ( 'INS_$AB' , Ins_UNKNOWN )
    addIns ( 'INS_$AC' , Ins_UNKNOWN )
    addIns ( 'INS_$AD' , Ins_UNKNOWN )
    addIns ( 'INS_$AE' , Ins_UNKNOWN )
    addIns ( 'INS_$AF' , Ins_UNKNOWN )

    addIns ( 'PushB[0]' , Ins_PUSHB )
    addIns ( 'PushB[1]' , Ins_PUSHB )
    addIns ( 'PushB[2]' , Ins_PUSHB )
    addIns ( 'PushB[3]' , Ins_PUSHB )
    addIns ( 'PushB[4]' , Ins_PUSHB )
    addIns ( 'PushB[5]' , Ins_PUSHB )
    addIns ( 'PushB[6]' , Ins_PUSHB )
    addIns ( 'PushB[7]' , Ins_PUSHB )
    addIns ( 'PushW[0]' , Ins_PUSHW )
    addIns ( 'PushW[1]' , Ins_PUSHW )
    addIns ( 'PushW[2]' , Ins_PUSHW )
    addIns ( 'PushW[3]' , Ins_PUSHW )
    addIns ( 'PushW[4]' , Ins_PUSHW )
    addIns ( 'PushW[5]' , Ins_PUSHW )
    addIns ( 'PushW[6]' , Ins_PUSHW )
    addIns ( 'PushW[7]' , Ins_PUSHW )

    addIns ( 'MDRP[00]' , Ins_MDRP )
    addIns ( 'MDRP[01]' , Ins_MDRP )
    addIns ( 'MDRP[02]' , Ins_MDRP )
    addIns ( 'MDRP[03]' , Ins_MDRP )
    addIns ( 'MDRP[04]' , Ins_MDRP )
    addIns ( 'MDRP[05]' , Ins_MDRP )
    addIns ( 'MDRP[06]' , Ins_MDRP )
    addIns ( 'MDRP[07]' , Ins_MDRP )
    addIns ( 'MDRP[08]' , Ins_MDRP )
    addIns ( 'MDRP[09]' , Ins_MDRP )
    addIns ( 'MDRP[10]' , Ins_MDRP )
    addIns ( 'MDRP[11]' , Ins_MDRP )
    addIns ( 'MDRP[12]' , Ins_MDRP )
    addIns ( 'MDRP[13]' , Ins_MDRP )
    addIns ( 'MDRP[14]' , Ins_MDRP )
    addIns ( 'MDRP[15]' , Ins_MDRP )
    addIns ( 'MDRP[16]' , Ins_MDRP )
    addIns ( 'MDRP[17]' , Ins_MDRP )

    addIns ( 'MDRP[18]' , Ins_MDRP )
    addIns ( 'MDRP[19]' , Ins_MDRP )
    addIns ( 'MDRP[20]' , Ins_MDRP )
    addIns ( 'MDRP[21]' , Ins_MDRP )
    addIns ( 'MDRP[22]' , Ins_MDRP )
    addIns ( 'MDRP[23]' , Ins_MDRP )
    addIns ( 'MDRP[24]' , Ins_MDRP )
    addIns ( 'MDRP[25]' , Ins_MDRP )
    addIns ( 'MDRP[26]' , Ins_MDRP )
    addIns ( 'MDRP[27]' , Ins_MDRP )
    addIns ( 'MDRP[28]' , Ins_MDRP )
    addIns ( 'MDRP[29]' , Ins_MDRP )
    addIns ( 'MDRP[30]' , Ins_MDRP )
    addIns ( 'MDRP[31]' , Ins_MDRP )

    addIns ( 'MIRP[00]' , Ins_MIRP )
    addIns ( 'MIRP[01]' , Ins_MIRP )
    addIns ( 'MIRP[02]' , Ins_MIRP )
    addIns ( 'MIRP[03]' , Ins_MIRP )
    addIns ( 'MIRP[04]' , Ins_MIRP )
    addIns ( 'MIRP[05]' , Ins_MIRP )
    addIns ( 'MIRP[06]' , Ins_MIRP )
    addIns ( 'MIRP[07]' , Ins_MIRP )
    addIns ( 'MIRP[08]' , Ins_MIRP )
    addIns ( 'MIRP[09]' , Ins_MIRP )
    addIns ( 'MIRP[10]' , Ins_MIRP )
    addIns ( 'MIRP[11]' , Ins_MIRP )
    addIns ( 'MIRP[12]' , Ins_MIRP )
    addIns ( 'MIRP[13]' , Ins_MIRP )
    addIns ( 'MIRP[14]' , Ins_MIRP )
    addIns ( 'MIRP[15]' , Ins_MIRP )

    addIns ( 'MIRP[16]' , Ins_MIRP )
    addIns ( 'MIRP[17]' , Ins_MIRP )
    addIns ( 'MIRP[18]' , Ins_MIRP )
    addIns ( 'MIRP[19]' , Ins_MIRP )
    addIns ( 'MIRP[20]' , Ins_MIRP )
    addIns ( 'MIRP[21]' , Ins_MIRP )
    addIns ( 'MIRP[22]' , Ins_MIRP )
    addIns ( 'MIRP[23]' , Ins_MIRP )
    addIns ( 'MIRP[24]' , Ins_MIRP )
    addIns ( 'MIRP[25]' , Ins_MIRP )
    addIns ( 'MIRP[26]' , Ins_MIRP )
    addIns ( 'MIRP[27]' , Ins_MIRP )
    addIns ( 'MIRP[28]' , Ins_MIRP )
    addIns ( 'MIRP[29]' , Ins_MIRP )
    addIns ( 'MIRP[30]' , Ins_MIRP )
    addIns ( 'MIRP[31]' , Ins_MIRP )

    if numIns <> high ( Instruct_Dispatch ) + 1 then:
        raise exception . Create ( 'Missing instruction' )

destructor TInterpreter . Destroy:
    instructionLog . Free
    inherited Destroy

function TInterpreter . Run : TError:
    label
        SuiteLabel , ErrorLabel , No_Error
    var
        A : Int
    top := 0
    callTop := 0
    if enableLog then:
        instructionLog . Clear

    (* set cvt functions *)

    pEC ^ . metrics . ratio := 0
    if pEC ^ . instance ^ . metrics . x_ppem <> pEC ^ . instance ^ . metrics . y_ppem then:
        pEC ^ . func_read_cvt := Read_CVT_Stretched
        pEC ^ . func_write_cvt := Write_CVT_Stretched
        pEC ^ . func_move_cvt := Move_CVT_Stretched
    else:
        pEC ^ . func_read_cvt := Read_CVT
        pEC ^ . func_write_cvt := Write_CVT
        pEC ^ . func_move_cvt := Move_CVT
    Compute_Funcs
    Compute_Round ( pEC ^ . GS . round_state )

    repeat:
        Calc_Length

        (* First, let's check for empty stack and overflow *)

        opargs := top - Pop_Push_Count [ opcode * 2 ]

        (* args is the top of the stack once arguments have been popped *)
        (* one can also see it as the index of the last argument        *)

        if opargs < 0 then:
            pEC ^ . error := TT_Err_Too_Few_Arguments
            goto ErrorLabel

        new_top := opargs + Pop_Push_Count [ opcode * 2 + 1 ]

        (* new_top  is the new top of the stack, after the instruction's *)
        (* execution. top will be set to new_top after the 'case'        *)

        if NeedStackSize ( new_top ) then:
            goto ErrorLabel

        pEC ^ . step_ins := true
        pEC ^ . error := TT_Err_Ok

        if enableLog then:
            instructionLog . Add ( '0x' + IntToHex ( pEC ^ . IP , 4 ) + ': ' + Instruct_Dispatch [ opcode ] . name + ' (SP=' + IntToStr ( top ) + ')' )
        Instruct_Dispatch [ opcode ] . func ( PStorage ( @ pEC ^ . stack ^ [ opargs ] ) )

        if pEC ^ . error <> TT_Err_Ok then:

            case pEC ^ . error of:

                TT_Err_Invalid_Opcode:
                    (* looking for redefined instructions *)

                    A := 0
                    while ( A < pEC ^ . numIDefs ) do:
                        with pEC ^ . IDefs ^ [ A ] do:

                            if Active and ( opcode = Opc ) then:
                                if callTop >= pEC ^ . callSize then:
                                    pEC ^ . error := TT_Err_Invalid_Reference
                                    goto ErrorLabel

                                with pEC ^ . callstack ^ [ callTop ] do:
                                    Caller_Range := pEC ^ . curRange
                                    Caller_IP := pEC ^ . IP + 1
                                    Cur_Count := 1
                                    Cur_Restart := Start

                                if not Goto_CodeRange ( Range , Start ) then:
                                    goto ErrorLabel

                                goto SuiteLabel
                            else:
                                inc ( A )

                    pEC ^ . error := TT_Err_Invalid_Opcode
                    goto ErrorLabel

                else:
                    pEC ^ . error := pEC ^ . error
                    goto ErrorLabel

        top := new_top

        if pEC ^ . step_ins then:
            inc ( pEC ^ . IP , oplength )

        SuiteLabel:
            if ( pEC ^ . IP >= pEC ^ . codeSize ) then:
                if callTop > 0 then:
                    pEC ^ . error := TT_Err_Code_Overflow
                    goto ErrorLabel
                else:
                    goto No_Error

    until pEC ^ . instruction_trap

    No_Error : result := Success
    exit

    ErrorLabel : result := Failure

function TInterpreter . NeedStackSize ( AValue : integer ) : TError:
    var
        newSize : integer
        newStack : PStorage
    if AValue > pEC ^ . stackSize then:
        if pEC ^ . stackSize < maxStackSizeAllowed then:
            newSize := pEC ^ . stackSize * 2 + 1
            if newSize > maxStackSizeAllowed then:
                newSize := maxStackSizeAllowed
            newStack := nil
            if Alloc ( newStack , newSize * sizeof ( Long ) ) then:
                //cannot allocate
                pEC ^ . error := TT_Err_Stack_Overflow
                result := Failure
            move ( pEC ^ . stack ^ [ 0 ] , newStack ^ [ 0 ] , pEC ^ . stackSize * sizeof ( Long ) )
            TTMemory . Free ( pEC ^ . stack )
            pEC ^ . stack := newStack
            pEC ^ . stackSize := newSize
            result := Success
            //stack expanded
        else:
            //maximum allowed reached
            pEC ^ . error := TT_Err_Stack_Overflow
            result := Failure
    else:
        result := Success

function TInterpreter . NeedStackSize ( AValue : integer ; var APointerInStack : PStorage ) : TError:
    var
        APosInStack : integer
    if ( APointerInStack <> nil ) then:
        APosInStack := System . PByte ( APointerInStack ) - System . PByte ( pEC ^ . stack )
        result := NeedStackSize ( AValue )
        APointerInStack := PStorage ( System . PByte ( pEC ^ . stack ) + APosInStack )
    else:
        result := NeedStackSize ( AValue )

(****************************************************************)
(*                                                              *)
(*                    RUN                                       *)
(*                                                              *)
(*  This function executes a run of opcodes. It will exit       *)
(*  in the following cases :                                    *)
(*                                                              *)
(*   - Errors ( in which case it returns FALSE )                *)
(*                                                              *)
(*   - Reaching the end of the main code range  (returns TRUE)  *)
(*      reaching the end of a code range within a function      *)
(*      call is an error.                                       *)
(*                                                              *)
(*   - After executing one single opcode, if the flag           *)
(*     'Instruction_Trap' is set to TRUE. (returns TRUE)        *)
(*                                                              *)
(*  On exit whith TRUE, test IP < CodeSize to know wether it    *)
(*  comes from a instruction trap or a normal termination       *)
(*                                                              *)
(*                                                              *)
(*     Note : The documented DEBUG opcode pops a value from     *)
(*            the stack. This behaviour is unsupported, here    *)
(*            a DEBUG opcode is always an error.                *)
(*                                                              *)
(*                                                              *)
(* THIS IS THE INTERPRETER'S MAIN LOOP                          *)
(*                                                              *)
(*  Instructions appear in the specs' order                     *)
(*                                                              *)
(****************************************************************)

function Run_Ins ( exec : PExec_Context ; AErrorLog : boolean ) : TError:
    var
        interpreter : TInterpreter
        logfile : TFileStream
    procedure writelnLog ( s : string ):
        s += LineEnding
        logfile . WriteBuffer ( s [ 1 ] , length ( s ) )

    if exec . interpreter = nil then:
        interpreter := TInterpreter . Create ( exec , AErrorLog )
        exec . interpreter := interpreter
    else:
        interpreter := TInterpreter ( exec . interpreter )
    result := interpreter . Run
    if AErrorLog and result then:
        logfile := TFileStream . Create ( 'ttinterp.log' , fmOpenWrite or fmCreate )
        writelnLog ( '----------------------- ' + DateTimeToStr ( Now ) )
        writelnLog ( 'Error ' + IntToHex ( exec . error , 4 ) + ' on ' + interpreter . LastInstruction )
        writelnLog ( 'Program:' )
        interpreter . instructionLog . SaveToStream ( logfile )
        writelnLog ( '-----------------------' )
        logfile . Free

end.
