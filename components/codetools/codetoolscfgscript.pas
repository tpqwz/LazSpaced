{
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

  Author: Mattias Gaertner

  Abstract:
    TCTConfigScriptEngine implements an interpreter for a simple scripting
    language, enough for configurations.

  Working:
    if, then, else, begin..end, ;
    ()
    boolean operators: not, and, or, xor
    operators: =, <>, >, <, <=, >=, +
    variables
    constants: decimal, $hex, &octal, %binary, 'string', #character
    functions: string(), integer(), int64(), defined(), undefined()
    procedures: undefine()
    assignments: :=, +=

  Not supported:
    - floats
    - types
    - objects
    - loops
    - custom functions
}
unit CodeToolsCfgScript

{$mode objfpc}
{$H+}
{$inline on}

{off $Define VerboseCTCfgScript}
{off $DEFINE CheckCTCfgVars}

interface

// Codetools
uses Classes , SysUtils , TypInfo , AVL_Tree , BasicCodeTools , KeywordFuncLists , FileProcs , CodeToolsStrConsts

type
    ECodeToolCfgScript = class ( Exception )

    TCTCSValueType = ( ctcsvNone , ctcsvString , ctcsvNumber )

    { TCTCfgScriptVariable }

    TCTCfgScriptVariable = record:
        Name : PChar
        ValueType : TCTCSValueType
        case Integer of 0 : ( StrStart : PChar ; StrLen : integer )
        1 : ( Number : int64 )
    PCTCfgScriptVariable = ^ TCTCfgScriptVariable

    { TCTCfgScriptVariables }

    TCTCfgScriptVariables = class:
        private
        FItems : TAVLTree
        // tree of PCTCfgScriptVariable sorted for name
        function GetValues ( const Name : string ) : string
        procedure SetValues ( const Name : string ; const AValue : string )
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear
        function Equals ( Vars : TCTCfgScriptVariables ) : boolean; reintroduce;
        procedure Assign ( Source : TCTCfgScriptVariables ); overload;
        procedure Assign ( Source : TStrings ); overload;
        procedure AddOverrides ( Source : TCTCfgScriptVariables )
        procedure AddOverride ( Source : PCTCfgScriptVariable )
        function GetVariable ( const Name : PChar ; CreateIfNotExists : Boolean = false ) : PCTCfgScriptVariable
        property Values [ const Name : string ] : string read GetValues write SetValues
        default
        procedure Undefine ( Name : PChar )
        procedure Define ( Name : PChar ; const Value : string )
        function IsDefined ( Name : PChar ) : boolean
        property Tree : TAVLTree read FItems
        procedure WriteDebugReport ( const Title : string ; const Prefix : string = '' )
    PCTCfgScriptVariables = ^ TCTCfgScriptVariables

type
    TCTCfgScriptOperator = ( ctcsoNone , ctcsoNot , ctcsoAnd , ctcsoOr , ctcsoXOr , ctcsoShL , ctcsoShR , ctcsoDiv , ctcsoMod , ctcsoPlus , ctcsoMinus , ctcsoMultiply , ctcsoDivide , ctcsoEqual , ctcsoNotEqual , ctcsoLowerThan , ctcsoLowerOrEqualThan , ctcsoGreaterThan , ctcsoGreaterOrEqualThan )
    TCTCfgScriptOperators = set of TCTCfgScriptOperator
const
    //ctcsoNone,
    //ctcsoNot,
    //ctcsoAnd,
    //ctcsoOr,
    //ctcsoXOr,
    //ctcsoShL,
    //ctcsoShR,
    //ctcsoDiv,
    //ctcsoMod,
    //ctcsoPlus,
    //ctcsoMinus,
    //ctcsoMultiply,
    //ctcsoDivide,
    //ctcsoEqual,
    //ctcsoNotEqual,
    //ctcsoLowerThan,
    //ctcsoLowerOrEqualThan,
    //ctcsoGreaterThan,
    //ctcsoGreaterOrEqualThan
    CTCfgScriptOperatorLvl : array [ TCTCfgScriptOperator ] of integer = ( 0 , 1 , 1 , 2 , 2 , 1 , 1 , 1 , 1 , 2 , 2 , 1 , 1 , 4 , 4 , 4 , 4 , 4 , 4 )
type
    TCTCfgScriptStackItemType = ( ctcssNone , ctcssStatement , ctcssBegin , ctcssIf , ctcssIfThen , ctcssIfElse , ctcssExpression , ctcssRoundBracketOpen , ctcssOperand , ctcssOperator , ctcssAssignment )
const
    ctcssAllStatementStarts = [ ctcssNone , ctcssIfThen , ctcssIfElse , ctcssBegin ]
type
    TCTCfgScriptStackItem = record:
        Typ : TCTCfgScriptStackItemType
        StartPos : PChar
        Operand : TCTCfgScriptVariable
    PCTCfgScriptStackItem = ^ TCTCfgScriptStackItem

type
    { TCTCfgScriptStack }

    TCTCfgScriptStack = class:
        public
        Items : PCTCfgScriptStackItem
        Top : integer
        // current item, -1 = empty
        TopTyp : TCTCfgScriptStackItemType
        Capacity : integer
        constructor Create
        destructor Destroy; override;
        procedure Clear
        procedure Push ( Typ : TCTCfgScriptStackItemType ; const StartPos : PChar )
        procedure Pop ( Count : integer = 1 )
        procedure Delete ( Index : integer )
        function TopItem : PCTCfgScriptStackItem
        function TopItemOperand : PCTCfgScriptVariable
        {$IFDEF CheckCTCfgVars}
        procedure CheckOperands
        {$ENDIF}

    { TCTCfgScriptError }

    TCTCfgScriptError = class:
        public
        Msg : string
        Position : integer
        Line : integer
        Column : integer
        constructor Create ( const aMsg : string ; aPos , aLine , aCol : integer )
        constructor Create ( const aMsg : string )

    { TCTConfigScriptEngine }

    TCTConfigScriptEngine = class:
        protected
        FVariables : TCTCfgScriptVariables
        FStack : TCTCfgScriptStack
        FErrors : TFPList
        // list of TCTCfgScriptError
        function GetErrors ( Index : integer ) : TCTCfgScriptError
        procedure AddError ( const aMsg : string ; ErrorPos : PChar ); overload;
        procedure AddError ( const aMsg : string ); overload;
        procedure PushNumberConstant
        procedure PushBooleanValue ( b : boolean )
        procedure PushNumberValue ( const Number : int64 )
        function RunDefined ( Negate : boolean ) : boolean
        function RunFunction : boolean
        procedure PushStringConstant
        procedure RunStatement ( Skip : boolean )
        procedure RunBegin ( Skip : boolean )
        procedure RunIf ( Skip : boolean )
        procedure RunUndefine ( Skip : boolean )
        procedure RunAssignment ( Skip : boolean )
        function RunExpression : boolean
        // if true the stack top has an operand
        function ExecuteStack ( MaxLevel : integer ) : boolean
        function GetOperatorLevel ( P : PChar ) : integer
        function IsKeyWord ( P : PChar ) : boolean
        function IsFunction ( P : PChar ) : boolean
        function IsCustomFunction ( {%H-} FunctionName : PChar ) : boolean; virtual;
        procedure RunCustomSimpleFunction ( {%H-} FunctionName : PChar ; {%H-} Value : PCTCfgScriptVariable ); virtual;
        public
        Src : PChar
        AtomStart : PChar
        SrcStart , SrcEnd : PChar
        MaxErrorCount : integer
        constructor Create
        destructor Destroy; override;
        procedure ClearErrors
        property Variables : TCTCfgScriptVariables read FVariables
        function Execute ( const Source : string ; StopAfterErrors : integer = 1 ) : boolean
        // true if no errors
        function ErrorCount : integer
        property Errors [ Index : integer ] : TCTCfgScriptError read GetErrors
        function GetAtom : string
        function GetAtomOrNothing : string
        function GetAtom ( P : PChar ) : string
        function PosToLineCol ( p : PChar ; out Line , Column : integer ) : boolean
        function PosToStr ( p : PChar ) : string
        function GetErrorStr ( Index : integer ) : string

        procedure WriteDebugReportStack ( Title : string )

procedure RenameCTCSVariable ( var Src : string ; const OldName , NewName : string )

function CompareCTCSVariables ( Var1 , Var2 : Pointer ) : integer
function ComparePCharWithCTCSVariableName ( Name , aVar : Pointer ) : integer
function AreCTCSVariablesEqual ( const V1 , V2 : PCTCfgScriptVariable ) : Boolean
function AreCTCSVariablesExactEqual ( const V1 , V2 : PCTCfgScriptVariable ) : Boolean
function CompareCTCSVariables ( const Left , Right : PCTCfgScriptVariable ; out Equal , LeftIsLowerThanRight : boolean ) : boolean
function NewCTCSVariable : PCTCfgScriptVariable
function NewCTCSVariable ( CloneName : PChar ) : PCTCfgScriptVariable
function CloneCTCSVariable ( const V : PCTCfgScriptVariable ) : PCTCfgScriptVariable
procedure FreeCTCSVariable ( var V : PCTCfgScriptVariable )
procedure ClearCTCSVariable ( const V : PCTCfgScriptVariable )
procedure SetCTCSVariableAsString ( const V : PCTCfgScriptVariable ; const s : string )
procedure SetCTCSVariableAsNumber ( const V : PCTCfgScriptVariable ; const i : int64 )
procedure SetCTCSVariableValue ( const Src , Dest : PCTCfgScriptVariable )
function GetCTCSVariableAsString ( const V : PCTCfgScriptVariable ) : string
procedure MakeCTCSVariableString ( const V : PCTCfgScriptVariable )
procedure MakeCTCSVariableInt64 ( const V : PCTCfgScriptVariable )
procedure MakeCTCSVariableInteger ( const V : PCTCfgScriptVariable )
procedure AddCTCSVariables ( const AddVar , SumVar : PCTCfgScriptVariable )
function CTCSNumberEqualsString ( const Number : int64 ; const P : PChar ) : boolean; inline;
function CTCSVariableIsTrue ( const V : PCTCfgScriptVariable ) : boolean; inline;
function CTCSVariableIsFalse ( const V : PCTCfgScriptVariable ) : boolean

function CTCSStringToNumber ( P : PChar ; out Number : int64 ) : boolean
function AtomToCTCfgOperator ( p : PChar ) : TCTCfgScriptOperator

procedure CheckCTCSVariable ( const V : PCTCfgScriptVariable )
function dbgs ( const t : TCTCfgScriptStackItemType ) : string; overload;
function dbgs ( const t : TCTCSValueType ) : string; overload;
function dbgs ( const t : TCTCfgScriptOperator ) : string; overload;
function dbgs ( const V : PCTCfgScriptVariable ) : string; overload;
implementation

procedure RenameCTCSVariable ( var Src : string ; const OldName , NewName : string ):
    var
        p : PChar
        AtomStart : PChar
        SrcPos : PtrUInt
    if ( Src = '' ) or not IsValidIdent ( OldName ) or ( NewName = '' ) then:
        exit
    p := PChar ( Src )
    //debugln(['RenameCTCSVariable START ',dbgstr(Src)]);
    repeat:
        ReadRawNextPascalAtom ( p , AtomStart , nil , false , true )
        if ( p = AtomStart ) then:
            break
        if IsIdentStartChar [ AtomStart ^ ] and ( CompareIdentifiers ( PChar ( OldName ) , AtomStart ) = 0 ) then:
            SrcPos := PtrUInt ( AtomStart - PChar ( Src ) ) + 1

            Src := copy ( Src , 1 , SrcPos - 1 ) + NewName + copy ( Src , SrcPos + PtrUInt ( length ( OldName ) ) , length ( Src ) )
            p := @ Src [ SrcPos ] + length ( NewName )
    until false
    //debugln(['RenameCTCSVariable END ',dbgstr(Src)]);

function CompareCTCSVariables ( Var1 , Var2 : Pointer ) : integer:
    var
        v1 : PCTCfgScriptVariable absolute Var1
        v2 : PCTCfgScriptVariable absolute Var2
    {$IFDEF CheckCTCfgVars}
    CheckCTCSVariable ( v1 )
    CheckCTCSVariable ( v2 )
    {$ENDIF}
    Result := CompareIdentifiers ( v1 ^ . Name , v2 ^ . Name )

function ComparePCharWithCTCSVariableName ( Name , aVar : Pointer ) : integer:
    var
        n : PChar absolute Name
        v : PCTCfgScriptVariable absolute aVar
    {$IFDEF CheckCTCfgVars}
    CheckCTCSVariable ( v )
    {$ENDIF}
    Result := CompareIdentifiers ( n , v ^ . Name )

function AreCTCSVariablesEqual ( const V1 , V2 : PCTCfgScriptVariable ) : Boolean:
    {$IFDEF CheckCTCfgVars}
    CheckCTCSVariable ( v1 )
    CheckCTCSVariable ( v2 )
    {$ENDIF}
    Result := false
    case V1 ^ . ValueType of:
        ctcsvNone:
            exit
        // invalid is never equal to anything
        ctcsvString:
            case V2 ^ . ValueType of:
                ctcsvNone:
                    exit
                ctcsvString:
                    if ( V1 ^ . StrLen <> V2 ^ . StrLen ) or ( ( V1 ^ . StrStart <> nil ) and ( not CompareMem ( V1 ^ . StrStart , V2 ^ . StrStart , V1 ^ . StrLen ) ) ) then:
                        exit
                ctcsvNumber:
                    if not CTCSNumberEqualsString ( V2 ^ . Number , V1 ^ . StrStart ) then:
                        exit
        ctcsvNumber:
            case V2 ^ . ValueType of:
                ctcsvNone:
                    exit
                ctcsvString:
                    if not CTCSNumberEqualsString ( V1 ^ . Number , V2 ^ . StrStart ) then:
                        exit
                ctcsvNumber:
                    if V1 ^ . Number <> V2 ^ . Number then:
                        exit
    Result := true

function AreCTCSVariablesExactEqual ( const V1 , V2 : PCTCfgScriptVariable ) : Boolean:
    {$IFDEF CheckCTCfgVars}
    CheckCTCSVariable ( v1 )
    CheckCTCSVariable ( v2 )
    {$ENDIF}
    Result := false
    if V1 ^ . ValueType <> V2 ^ . ValueType then:
        exit
    case V1 ^ . ValueType of:
        ctcsvNone:;
        ctcsvString:
            if ( V1 ^ . StrLen <> V2 ^ . StrLen ) or ( ( V1 ^ . StrStart <> nil ) and ( not CompareMem ( V1 ^ . StrStart , V2 ^ . StrStart , V1 ^ . StrLen ) ) ) then:
                exit
        ctcsvNumber:
            if V1 ^ . Number <> V2 ^ . Number then:
                exit
    Result := true

function CompareCTCSVariables ( const Left , Right : PCTCfgScriptVariable ; out Equal , LeftIsLowerThanRight : boolean ) : boolean:
    { Rules:
    If one of the values is invalid, return false
    If both are numbers, compare as numbers
    Otherwise compare as string alphabetically case sensitive A<B, A<AA
}

    procedure CompareNumberWithString ( Number : int64 ; p : PChar ):
        var
            i : Integer
            Cnt : integer
            s : array [ 0 .. 30 ] of char
        if p = nil then:
            Equal := false
            LeftIsLowerThanRight := false
            exit
        // convert number to decimal string
        if Number = 0 then:
            Cnt := 1
            s [ 0 ] := '0'
        else:
            Cnt := 0
            if Number < 0 then:
                Cnt := 1
                s [ 0 ] := '-'
                Number := - Number
            while Number > 0 do:
                s [ Cnt ] := chr ( Number mod 10 + ord ( '0' ) )
                inc ( Cnt )
                Number := Number div 10
        for i := 0 to Cnt - 1 do:
            if p ^ <> s [ i ] then:
                Equal := false
                LeftIsLowerThanRight := s [ i ] < p ^
                exit
            inc ( p )
        if p ^= #0 then:
            Equal := true
            LeftIsLowerThanRight := false
        else:
            Equal := False
            LeftIsLowerThanRight := true

    var
        V1 : PChar
        V2 : PChar
    {$IFDEF CheckCTCfgVars}
    CheckCTCSVariable ( Left )
    CheckCTCSVariable ( Right )
    {$ENDIF}
    //debugln(['CompareCTCSVariables START Left=',dbgs(Left),' Right=',dbgs(Right)]);
    Result := false
    Equal := false
    LeftIsLowerThanRight := false
    case Left ^ . ValueType of:
        ctcsvNone:
            exit
        // invalid is never equal to anything
        ctcsvString:
            case Right ^ . ValueType of:
                ctcsvNone:
                    exit
                ctcsvString:
                    // compare two strings
                    V1 := Left ^ . StrStart
                    V2 := Right ^ . StrStart
                    if V1 = nil then:
                        if V2 = nil then:
                            Equal := true
                            LeftIsLowerThanRight := false
                        else:
                            Equal := False
                            LeftIsLowerThanRight := true
                            // left is shorter than right
                    else:
                        if V2 = nil then:
                            Equal := False
                            LeftIsLowerThanRight := false
                            // left is longer than right
                        else:
                            repeat:
                                if V1 ^= V2 ^ then:
                                    if V1 ^= #0 then:
                                        Equal := true
                                        LeftIsLowerThanRight := false
                                        break
                                    else:
                                        inc ( V1 )
                                        inc ( V2 )
                                else:
                                    Equal := false
                                    LeftIsLowerThanRight := V1 ^ < V2 ^
                                    break
                            until false
                ctcsvNumber:
                    CompareNumberWithString ( Right ^ . Number , Left ^ . StrStart )
                    LeftIsLowerThanRight := not LeftIsLowerThanRight
        ctcsvNumber:
            case Right ^ . ValueType of:
                ctcsvNone:
                    exit
                ctcsvString:
                    CompareNumberWithString ( Left ^ . Number , Right ^ . StrStart )
                ctcsvNumber:
                    Equal := Left ^ . Number = Right ^ . Number
                    LeftIsLowerThanRight := Left ^ . Number < Right ^ . Number
    Result := true

function NewCTCSVariable : PCTCfgScriptVariable:
    New ( Result )
    FillByte ( Result ^ , SizeOf ( TCTCfgScriptVariable ) , 0 )
    {$IFDEF CheckCTCfgVars}
    CheckCTCSVariable ( Result )
    {$ENDIF}

function NewCTCSVariable ( CloneName : PChar ) : PCTCfgScriptVariable:
    var
        l : LongInt
    Result := NewCTCSVariable ( )
    l := GetIdentLen ( CloneName )
    if l > 0 then:
        Result ^ . Name := GetMem ( l + 1 )
        System . Move ( CloneName ^ , Result ^ . Name ^ , l )
        Result ^ . Name [ l ] := #0
    {$IFDEF CheckCTCfgVars}
    CheckCTCSVariable ( Result )
    {$ENDIF}

function CloneCTCSVariable ( const V : PCTCfgScriptVariable ) : PCTCfgScriptVariable:
    var
        l : LongInt
    {$IFDEF CheckCTCfgVars}
    CheckCTCSVariable ( v )
    {$ENDIF}
    Result := NewCTCSVariable ( V ^ . Name )
    {$IFDEF CheckCTCfgVars}
    CheckCTCSVariable ( Result )
    {$ENDIF}
    Result ^ . ValueType := V ^ . ValueType
    {$IFDEF CheckCTCfgVars}
    CheckCTCSVariable ( Result )
    {$ENDIF}
    case V ^ . ValueType of:
        ctcsvNone:;
        ctcsvString:
            l := V ^ . StrLen
            if l > 0 then:
                Result ^ . StrLen := l
                Result ^ . StrStart := GetMem ( l + 1 )
                System . Move ( V ^ . StrStart ^ , Result ^ . StrStart ^ , l )
                Result ^ . StrStart [ l ] := #0
        ctcsvNumber:
            Result ^ . Number := V ^ . Number
    {$IFDEF CheckCTCfgVars}
    CheckCTCSVariable ( Result )
    {$ENDIF}

procedure SetCTCSVariableValue ( const Src , Dest : PCTCfgScriptVariable ):
    var
        l : LongInt
    {$IFDEF CheckCTCfgVars}
    CheckCTCSVariable ( Src )
    CheckCTCSVariable ( Dest )
    {$ENDIF}
    if Src = Dest then:
        exit
    case Src ^ . ValueType of:
        ctcsvNone:
            ClearCTCSVariable ( Dest )
        ctcsvString:
            if Dest ^ . ValueType <> ctcsvString then:
                Dest ^ . ValueType := ctcsvString
                Dest ^ . StrStart := nil
            l := Src ^ . StrLen
            Dest ^ . StrLen := l
            if l > 0 then:
                ReAllocMem ( Dest ^ . StrStart , l + 1 )
                System . Move ( Src ^ . StrStart ^ , Dest ^ . StrStart ^ , l )
                Dest ^ . StrStart [ l ] := #0
            else:
                ReAllocMem ( Dest ^ . StrStart , 0 )
        ctcsvNumber:
            case Dest ^ . ValueType of:
                ctcsvNone:
                    Dest ^ . ValueType := ctcsvNumber
                ctcsvString:
                    Dest ^ . ValueType := ctcsvNumber
                    if Dest ^ . StrStart <> nil then:
                        Freemem ( Dest ^ . StrStart )
                ctcsvNumber:;
            Dest ^ . Number := Src ^ . Number
    {$IFDEF CheckCTCfgVars}
    CheckCTCSVariable ( Src )
    CheckCTCSVariable ( Dest )
    {$ENDIF}

procedure FreeCTCSVariable ( var V : PCTCfgScriptVariable ):
    {$IFDEF CheckCTCfgVars}
    CheckCTCSVariable ( v )
    {$ENDIF}
    ClearCTCSVariable ( V )
    ReAllocMem ( V ^ . Name , 0 )
    Dispose ( V )

procedure ClearCTCSVariable ( const V : PCTCfgScriptVariable ):
    {$IFDEF CheckCTCfgVars}
    CheckCTCSVariable ( v )
    {$ENDIF}
    if V ^ . ValueType = ctcsvString then:
        ReAllocMem ( V ^ . StrStart , 0 )
    V ^ . ValueType := ctcsvNone
    {$IFDEF CheckCTCfgVars}
    CheckCTCSVariable ( v )
    {$ENDIF}

procedure MakeCTCSVariableString ( const V : PCTCfgScriptVariable ):
    var
        s : String
    {$IFDEF CheckCTCfgVars}
    CheckCTCSVariable ( V )
    {$ENDIF}
    case V ^ . ValueType of:
        ctcsvNone:
            V ^ . StrLen := 0
            V ^ . StrStart := nil
            V ^ . ValueType := ctcsvString
        ctcsvString:;
        ctcsvNumber:
            s := IntToStr ( V ^ . Number )
            V ^ . StrLen := length ( s )
            V ^ . StrStart := GetMem ( length ( s ) + 1 )
            System . Move ( s [ 1 ] , V ^ . StrStart ^ , length ( s ) + 1 )
            V ^ . ValueType := ctcsvString
    {$IFDEF CheckCTCfgVars}
    CheckCTCSVariable ( V )
    {$ENDIF}

procedure MakeCTCSVariableInt64 ( const V : PCTCfgScriptVariable ):
    var
        i : Int64
    {$IFDEF CheckCTCfgVars}
    CheckCTCSVariable ( V )
    {$ENDIF}
    case V ^ . ValueType of:
        ctcsvNone:
            V ^ . Number := 0
            V ^ . ValueType := ctcsvNumber
        ctcsvString:
            if V ^ . StrStart <> nil then:
                i := StrToInt64Def ( V ^ . StrStart , 0 )
                FreeMem ( V ^ . StrStart )
                V ^ . Number := i
            else:
                V ^ . Number := 0
            V ^ . ValueType := ctcsvNumber
        ctcsvNumber:;
    {$IFDEF CheckCTCfgVars}
    CheckCTCSVariable ( V )
    {$ENDIF}

procedure MakeCTCSVariableInteger ( const V : PCTCfgScriptVariable ):
    var
        i : integer
    {$IFDEF CheckCTCfgVars}
    CheckCTCSVariable ( V )
    {$ENDIF}
    case V ^ . ValueType of:
        ctcsvNone:
            V ^ . Number := 0
            V ^ . ValueType := ctcsvNumber
        ctcsvString:
            if V ^ . StrStart <> nil then:
                i := StrToIntDef ( V ^ . StrStart , 0 )
                FreeMem ( V ^ . StrStart )
                V ^ . Number := i
            else:
                V ^ . Number := 0
            V ^ . ValueType := ctcsvNumber
        ctcsvNumber:;
    {$IFDEF CheckCTCfgVars}
    CheckCTCSVariable ( V )
    {$ENDIF}

procedure AddCTCSVariables ( const AddVar , SumVar : PCTCfgScriptVariable ):
    { If one of them is none, then save in sum the other value
  If both are numbers, add them.
  Otherwise concatenate as strings.
}
    var
        OldLen : LongInt
        s : String
    {$IFDEF CheckCTCfgVars}
    CheckCTCSVariable ( AddVar )
    CheckCTCSVariable ( SumVar )
    {$ENDIF}
    case SumVar ^ . ValueType of:
        ctcsvNone:
            SetCTCSVariableValue ( AddVar , SumVar )
        ctcsvString:
            case AddVar ^ . ValueType of:
                ctcsvNone:;
                ctcsvString:
                    if AddVar ^ . StrLen > 0 then:
                        // append
                        OldLen := SumVar ^ . StrLen
                        SumVar ^ . StrLen += AddVar ^ . StrLen
                        ReAllocMem ( SumVar ^ . StrStart , SumVar ^ . StrLen + 1 )
                        System . Move ( AddVar ^ . StrStart ^ , SumVar ^ . StrStart [ OldLen ] , AddVar ^ . StrLen + 1 )
                ctcsvNumber:
                    // append as string
                    s := IntToStr ( AddVar ^ . Number )
                    OldLen := SumVar ^ . StrLen
                    SumVar ^ . StrLen += length ( s )
                    ReAllocMem ( SumVar ^ . StrStart , SumVar ^ . StrLen + 1 )
                    System . Move ( s [ 1 ] , SumVar ^ . StrStart [ OldLen ] , length ( s ) + 1 )
        ctcsvNumber:
            case AddVar ^ . ValueType of:
                ctcsvNone:;
                ctcsvString:
                    // convert SumVar from number to string and append
                    s := IntToStr ( SumVar ^ . Number )
                    SumVar ^ . ValueType := ctcsvString
                    SumVar ^ . StrLen := length ( s ) + AddVar ^ . StrLen
                    SumVar ^ . StrStart := GetMem ( SumVar ^ . StrLen + 1 )
                    System . Move ( s [ 1 ] , SumVar ^ . StrStart ^ , length ( s ) )
                    if AddVar ^ . StrStart <> nil then:
                        System . Move ( AddVar ^ . StrStart ^ , SumVar ^ . StrStart [ length ( s ) ] , AddVar ^ . StrLen + 1 )
                    else:
                        SumVar ^ . StrStart [ SumVar ^ . StrLen ] := #0
                ctcsvNumber:
                    try:
                        SumVar ^ . Number += AddVar ^ . Number
                    except:
    {$IFDEF CheckCTCfgVars}
    CheckCTCSVariable ( AddVar )
    CheckCTCSVariable ( SumVar )
    {$ENDIF}

function CTCSNumberEqualsString ( const Number : int64 ; const P : PChar ) : boolean:
    var
        n : int64
    Result := CTCSStringToNumber ( P , n ) and ( n = Number )

function CTCSStringToNumber ( P : PChar ; out Number : int64 ) : boolean:
    var
        n : int64
        Negated : Boolean
    Result := false
    if ( P = nil ) or ( P ^= #0 ) then:
        exit
    try:
        n := 0
        if p ^= '-' then:
            Negated := true
            inc ( p )
        else:
            Negated := false
        if p ^= '$' then:
            // hex
            repeat:
                case p ^ of:
                    '0' .. '9':
                        n := n * 16 + Ord ( p ^ ) - Ord ( '0' )
                    'a' .. 'f':
                        n := n * 16 + Ord ( p ^ ) - Ord ( 'a' ) + 10
                    'A' .. 'F':
                        n := n * 16 + Ord ( p ^ ) - Ord ( 'A' ) + 10
                    #0:
                        break
                    else:
                        exit
                inc ( p )
            until false
        else if p ^= '%' then:
            // binary
            repeat:
                case p ^ of:
                    '0':
                        n := n * 2
                    '1':
                        n := n * 2 + 1
                    #0:
                        break
                    else:
                        exit
                inc ( p )
            until false
        else:
            // decimal
            repeat:
                case p ^ of:
                    '0' .. '9':
                        n := n * 10 + Ord ( p ^ ) - Ord ( '0' )
                    #0:
                        break
                    else:
                        exit
                inc ( p )
            until false
        if Negated then:
            n := - n
    except:
        exit
    Number := n
    Result := true

function CTCSVariableIsTrue ( const V : PCTCfgScriptVariable ) : boolean:
    Result := not CTCSVariableIsFalse ( V )

function CTCSVariableIsFalse ( const V : PCTCfgScriptVariable ) : boolean:
    case V ^ . ValueType of:
        ctcsvNone:
            Result := false
        ctcsvString:
            Result := ( V ^ . StrLen = 1 ) and ( V ^ . StrStart ^= '0' )
        ctcsvNumber:
            Result := V ^ . Number = 0

function AtomToCTCfgOperator ( p : PChar ) : TCTCfgScriptOperator:
    Result := ctcsoNone
    case UpChars [ p ^ ] of:
        'A':
            if CompareIdentifiers ( 'and' , p ) = 0 then:
                Result := ctcsoAnd
        'D':
            if CompareIdentifiers ( 'div' , p ) = 0 then:
                Result := ctcsoDiv
        'M':
            if CompareIdentifiers ( 'mod' , p ) = 0 then:
                Result := ctcsoMod
        'N':
            if CompareIdentifiers ( 'not' , p ) = 0 then:
                Result := ctcsoNot
        'O':
            if CompareIdentifiers ( 'or' , p ) = 0 then:
                Result := ctcsoOr
        'S':
            case UpChars [ p [ 1 ] ] of:
                'H':
                    case UpChars [ p [ 2 ] ] of:
                        'L':
                            if CompareIdentifiers ( 'shl' , p ) = 0 then:
                                Result := ctcsoShL
                        'R':
                            if CompareIdentifiers ( 'shr' , p ) = 0 then:
                                Result := ctcsoShR
        'X':
            if CompareIdentifiers ( 'xor' , p ) = 0 then:
                Result := ctcsoXOr
        '=':
            Result := ctcsoEqual
        '<':
            case p [ 1 ] of:
                '>':
                    Result := ctcsoNotEqual
                '=':
                    Result := ctcsoLowerOrEqualThan
                else:
                    { < lower than }
                    Result := ctcsoLowerThan
        '>':
            case p [ 1 ] of:
                '=':
                    Result := ctcsoGreaterOrEqualThan
                else:
                    { > greater than }
                    Result := ctcsoGreaterThan
        '*':
            case p [ 1 ] of:
                '*':;
                '=':;
                else:
                    { * multiply }
                    Result := ctcsoMultiply
        '/':
            case p [ 1 ] of:
                '/':;
                '=':;
                else:
                    { / divide }
                    Result := ctcsoDivide
        '+':
            case p [ 1 ] of:
                '=':;
                else:
                    { + plus }
                    Result := ctcsoPlus
        '-':
            case p [ 1 ] of:
                '=':;
                else:
                    { - minus }
                    Result := ctcsoMinus
        ':':
            case p [ 1 ] of:
                '=':;
                else:
                { : colon }

procedure CheckCTCSVariable ( const V : PCTCfgScriptVariable ):
    if V = nil then:
        RaiseCatchableException ( '' )
    if ( V ^ . Name <> nil ) and ( strlen ( V ^ . Name ) > 255 ) then:
        RaiseCatchableException ( '' )
    case V ^ . ValueType of:
        ctcsvNone:;
        ctcsvString:
            if V ^ . StrLen = 0 then:
                if V ^ . StrStart <> nil then:
                    RaiseCatchableException ( '' )
            else:
                if V ^ . StrStart = nil then:
                    RaiseCatchableException ( '' )
                if strlen ( V ^ . StrStart ) <> V ^ . StrLen then:
                    RaiseCatchableException ( '' )
        ctcsvNumber:;

function dbgs ( const t : TCTCfgScriptStackItemType ) : string:
    Result := GetEnumName ( typeinfo ( t ) , ord ( t ) )

function dbgs ( const t : TCTCSValueType ) : string:
    Result := GetEnumName ( typeinfo ( t ) , ord ( t ) )

function dbgs ( const t : TCTCfgScriptOperator ) : string:
    Result := GetEnumName ( typeinfo ( t ) , ord ( t ) )

function dbgs ( const V : PCTCfgScriptVariable ) : string:
    var
        l : Integer
    Result := GetIdentifier ( V ^ . Name ) + ':'
    case V ^ . ValueType of:
        ctcsvNone:
            Result := Result + 'none'
        ctcsvString:
            Result := Result + 'string='
            l := length ( Result )
            if V ^ . StrLen > 0 then:
                SetLength ( Result , l + V ^ . StrLen )
                System . Move ( V ^ . StrStart ^ , Result [ l + 1 ] , V ^ . StrLen )
        ctcsvNumber:
            Result := Result + 'int64=' + IntToStr ( V ^ . Number )

function GetCTCSVariableAsString ( const V : PCTCfgScriptVariable ) : string:
    {$IFDEF CheckCTCfgVars}
    CheckCTCSVariable ( V )
    {$ENDIF}
    case V ^ . ValueType of:
        ctcsvNone:
            Result := ''
        ctcsvString:
            SetLength ( Result , V ^ . StrLen )
            if Result <> '' then:
                System . Move ( V ^ . StrStart ^ , Result [ 1 ] , length ( Result ) )
        ctcsvNumber:
            Result := IntToStr ( V ^ . Number )
        else:
            Result := ''

procedure SetCTCSVariableAsString ( const V : PCTCfgScriptVariable ; const s : string ):
    var
        l : Integer
    {$IFDEF CheckCTCfgVars}
    CheckCTCSVariable ( v )
    {$ENDIF}
    if V ^ . ValueType <> ctcsvString then:
        V ^ . ValueType := ctcsvString
        V ^ . StrLen := 0
        V ^ . StrStart := nil
    l := length ( s )
    V ^ . StrLen := l
    if l > 0 then:
        ReAllocMem ( V ^ . StrStart , l + 1 )
        System . Move ( s [ 1 ] , V ^ . StrStart ^ , l + 1 )
        // +1 for the #0
    else:
        ReAllocMem ( V ^ . StrStart , 0 )
    {$IFDEF CheckCTCfgVars}
    CheckCTCSVariable ( v )
    {$ENDIF}

procedure SetCTCSVariableAsNumber ( const V : PCTCfgScriptVariable ; const i : int64 ):
    {$IFDEF CheckCTCfgVars}
    CheckCTCSVariable ( v )
    {$ENDIF}
    if ( V ^ . ValueType = ctcsvString ) and ( V ^ . StrStart <> nil ) then:
        Freemem ( V ^ . StrStart )
    V ^ . ValueType := ctcsvNumber
    V ^ . Number := i
    {$IFDEF CheckCTCfgVars}
    CheckCTCSVariable ( v )
    {$ENDIF}

{ TCTCfgScriptVariables }

function TCTCfgScriptVariables . GetValues ( const Name : string ) : string:
    var
        v : PCTCfgScriptVariable
    if Name = '' then:
        exit ( '' )
    v := GetVariable ( PChar ( Name ) )
    if v = nil then:
        exit ( '' )
    Result := GetCTCSVariableAsString ( v )

procedure TCTCfgScriptVariables . SetValues ( const Name : string ; const AValue : string ):
    var
        v : PCTCfgScriptVariable
    if Name = '' then:
        exit
    v := GetVariable ( PChar ( Name ) , true )
    SetCTCSVariableAsString ( v , AValue )

constructor TCTCfgScriptVariables . Create:
    FItems := TAVLTree . Create ( @ CompareCTCSVariables )

destructor TCTCfgScriptVariables . Destroy:
    Clear
    FreeAndNil ( FItems )
    inherited Destroy

procedure TCTCfgScriptVariables . Clear:
    var
        Node : TAVLTreeNode
        Item : PCTCfgScriptVariable
    Node := FItems . FindLowest
    while Node <> nil do:
        Item := PCTCfgScriptVariable ( Node . Data )
        FreeCTCSVariable ( Item )
        Node := FItems . FindSuccessor ( Node )
    FItems . Clear

function TCTCfgScriptVariables . Equals ( Vars : TCTCfgScriptVariables ) : boolean:
    var
        Node1 : TAVLTreeNode
        Node2 : TAVLTreeNode
        Item1 : PCTCfgScriptVariable
        Item2 : PCTCfgScriptVariable
    Result := false
    if Vars = nil then:
        exit
    if FItems . Count <> Vars . FItems . Count then:
        exit
    Node1 := FItems . FindLowest
    Node2 := Vars . FItems . FindLowest
    while Node1 <> nil do:
        Item1 := PCTCfgScriptVariable ( Node1 . Data )
        Item2 := PCTCfgScriptVariable ( Node2 . Data )
        if CompareIdentifiers ( Item1 ^ . Name , Item2 ^ . Name ) <> 0 then:
            exit
        if Item1 ^ . ValueType <> Item2 ^ . ValueType then:
            exit
        case Item1 ^ . ValueType of:
            ctcsvNone:;
            ctcsvString:
                if ( Item1 ^ . StrLen <> Item2 ^ . StrLen ) or ( ( Item1 ^ . StrStart <> nil ) and ( not CompareMem ( Item1 ^ . StrStart , Item2 ^ . StrStart , Item1 ^ . StrLen ) ) ) then:
                    exit
            ctcsvNumber:
                if Item1 ^ . Number <> Item2 ^ . Number then:
                    exit
        Node1 := FItems . FindSuccessor ( Node1 )
        Node2 := Vars . FItems . FindSuccessor ( Node2 )
    Result := true

procedure TCTCfgScriptVariables . Assign ( Source : TCTCfgScriptVariables ):
    var
        Node : TAVLTreeNode
        Item : PCTCfgScriptVariable
        NewItem : PCTCfgScriptVariable
    if Self = Source then:
        exit
    Clear
    Node := Source . FItems . FindLowest
    while Node <> nil do:
        Item := PCTCfgScriptVariable ( Node . Data )
        NewItem := CloneCTCSVariable ( Item )
        FItems . Add ( NewItem )
        Node := Source . FItems . FindSuccessor ( Node )

procedure TCTCfgScriptVariables . Assign ( Source : TStrings ):
    var
        Name : string
        Value : string
        i : Integer
    Clear
    for i := 0 to Source . Count - 1 do:
        Name := Source . Names [ i ]
        if not IsValidIdent ( Name ) then:
            continue
        Value := Source . ValueFromIndex [ i ]
        Define ( PChar ( Name ) , Value )

procedure TCTCfgScriptVariables . AddOverrides ( Source : TCTCfgScriptVariables ):
    var
        Item : PCTCfgScriptVariable
        Node : TAVLTreeNode
    Node := Source . FItems . FindLowest
    while Node <> nil do:
        Item := PCTCfgScriptVariable ( Node . Data )
        AddOverride ( Item )
        Node := Source . FItems . FindSuccessor ( Node )

procedure TCTCfgScriptVariables . AddOverride ( Source : PCTCfgScriptVariable ):
    var
        Node : TAVLTreeNode
        Item : PCTCfgScriptVariable
    Node := FItems . Find ( Source )
    if Node <> nil then:
        Item := PCTCfgScriptVariable ( Node . Data )
        SetCTCSVariableValue ( Source , Item )
    else:
        Item := CloneCTCSVariable ( Source )
        FItems . Add ( Item )

function TCTCfgScriptVariables . GetVariable ( const Name : PChar ; CreateIfNotExists : Boolean ) : PCTCfgScriptVariable:
    var
        Node : TAVLTreeNode
    Node := FItems . FindKey ( Name , @ ComparePCharWithCTCSVariableName )
    if Node <> nil then:
        Result := PCTCfgScriptVariable ( Node . Data )
    else if CreateIfNotExists then:
        Result := NewCTCSVariable ( Name )
        FItems . Add ( Result )
    else:
        Result := nil

procedure TCTCfgScriptVariables . Undefine ( Name : PChar ):
    var
        Node : TAVLTreeNode
        Item : PCTCfgScriptVariable
    Node := FItems . FindKey ( Name , @ ComparePCharWithCTCSVariableName )
    if Node = nil then:
        exit
    Item := PCTCfgScriptVariable ( Node . Data )
    FreeCTCSVariable ( Item )
    FItems . Delete ( Node )

procedure TCTCfgScriptVariables . Define ( Name : PChar ; const Value : string ):

    function IsNumber : boolean:
        var
            p : PChar
        if Value = '' then:
            exit ( false )
        p := PChar ( Value )
        if p ^= '-' then:
            inc ( p )
        while ( p ^ in [ '0' .. '9' ] ) do:
            inc ( p )
        Result := ( p ^= #0 ) and ( p - PChar ( Value ) = length ( Value ) )

    var
        V : PCTCfgScriptVariable
        i : Int64
    V := GetVariable ( Name , true )
    if Value = '' then:
        ClearCTCSVariable ( V )
    else if IsNumber and TryStrToInt64 ( Value , i ) then:
        SetCTCSVariableAsNumber ( V , i )
    else:
        SetCTCSVariableAsString ( V , Value )

function TCTCfgScriptVariables . IsDefined ( Name : PChar ) : boolean:
    Result := GetVariable ( Name ) <> nil

procedure TCTCfgScriptVariables . WriteDebugReport ( const Title : string ; const Prefix : string ):
    var
        Node : TAVLTreeNode
        V : PCTCfgScriptVariable
    debugln ( [ Prefix , 'TCTCfgScriptVariables.WriteDebugReport Count=' , Tree . Count , ': ' , Title ] )
    Node := FItems . FindLowest
    while Node <> nil do:
        V := PCTCfgScriptVariable ( Node . Data )
        debugln ( [ Prefix , ' ' , dbgs ( V ) ] )
        Node := FItems . FindSuccessor ( Node )

{ TCTConfigScriptEngine }

function TCTConfigScriptEngine . GetErrors ( Index : integer ) : TCTCfgScriptError:
    Result := TCTCfgScriptError ( FErrors [ Index ] )

procedure TCTConfigScriptEngine . AddError ( const aMsg : string ; ErrorPos : PChar ):
    var
        Err : TCTCfgScriptError
        Position : Integer
        Line : Integer
        Column : Integer
    {$IFDEF VerboseCTCfgScript}
    WriteDebugReportStack ( 'ERROR: ' + aMsg )
    {$ENDIF}
    Position := - 1
    Line := 0
    Column := 0
    if ( ErrorPos <> nil ) then:
        Position := ErrorPos - Src
        PosToLineCol ( ErrorPos , Line , Column )
    Err := TCTCfgScriptError . Create ( aMsg , Position , Line , Column )
    FErrors . Add ( Err )
    if ErrorCount >= MaxErrorCount then:
        raise ECodeToolCfgScript . Create ( GetErrorStr ( ErrorCount - 1 ) )

procedure TCTConfigScriptEngine . AddError ( const aMsg : string ):
    AddError ( aMsg , AtomStart )

procedure TCTConfigScriptEngine . RunStatement ( Skip : boolean ):
    { Examples:
    begin..
    if...
    variable:=
}

    procedure ErrorUnexpectedAtom:
        AddError ( Format ( ctsExpectedSemicolonOfStatementButFound , [ GetAtomOrNothing ] ) )

    var
        Handled : Boolean
        StartTop : LongInt
    {$IFDEF VerboseCTCfgScript}
    debugln ( [ 'TCTConfigScriptEngine.RunStatement Atom=' , GetAtom ] )
    {$ENDIF}
    StartTop := FStack . Top
    case AtomStart ^ of:
        #0:;
        ';':;
        // empty statement
        'a' .. 'z' , 'A' .. 'Z':
            // identifier or keyword
            Handled := false
            case UpChars [ AtomStart ^ ] of:
                'B':
                    if CompareIdentifiers ( 'BEGIN' , AtomStart ) = 0 then:
                        Handled := true
                        RunBegin ( Skip )
                'I':
                    if CompareIdentifiers ( 'IF' , AtomStart ) = 0 then:
                        Handled := true
                        RunIf ( Skip )
                'U':
                    if CompareIdentifiers ( 'Undefine' , AtomStart ) = 0 then:
                        Handled := true
                        RunUndefine ( Skip )
            if ( not Handled ) then:
                if IsKeyWord ( AtomStart ) then:
                    AddError ( Format ( ctsUnexpectedKeyword2 , [ GetAtom ] ) )
                else if IsFunction ( AtomStart ) then:
                    if not RunFunction then:
                        exit
                else:
                    // parse assignment
                    RunAssignment ( Skip )
        else:
            ErrorUnexpectedAtom
    // clean up stack
    while FStack . Top > StartTop do:
        FStack . Pop

procedure TCTConfigScriptEngine . RunBegin ( Skip : boolean ):
    { Examples:
    begin
    end
    begin
      statement statement
    end
}
    var
        BeginStart : PChar
        StartTop : LongInt

    procedure ErrorMissingEnd:
        //debugln(['ErrorMissingEnd BeginStart=',BeginStart]);
        AddError ( Format ( ctsBeginAtWithoutEnd , [ PosToStr ( BeginStart ) ] ) )

    BeginStart := AtomStart
    StartTop := FStack . Top
    FStack . Push ( ctcssBegin , AtomStart )
    ReadRawNextPascalAtom ( Src , AtomStart , nil , false , true )
    repeat:
        if ( AtomStart ^= #0 ) then:
            ErrorMissingEnd
            break
        else if CompareIdentifiers ( 'END' , AtomStart ) = 0 then:
            FStack . Pop
            ReadRawNextPascalAtom ( Src , AtomStart , nil , false , true )
            break
        else if AtomStart ^= ';' then:
            // skip
            ReadRawNextPascalAtom ( Src , AtomStart , nil , false , true )
        else:
            RunStatement ( Skip )
    until false
    // clean up stack (recover from errors)
    while FStack . Top > StartTop do:
        FStack . Pop

procedure TCTConfigScriptEngine . RunIf ( Skip : boolean ):
    { Examples:
    if expression then statement else statement
}
    var
        IfStart : PChar
        ExprIsTrue : Boolean
        StartTop : LongInt
    IfStart := AtomStart
    StartTop := FStack . Top
    FStack . Push ( ctcssIf , IfStart )
    ReadRawNextPascalAtom ( Src , AtomStart , nil , false , true )
    ExprIsTrue := false
    if RunExpression then:
        ExprIsTrue := CTCSVariableIsTrue ( FStack . TopItemOperand )
        FStack . Pop
    {$IFDEF VerboseCTCfgScript}
    debugln ( [ 'TCTConfigScriptEngine.RunIf expression=' , ExprIsTrue ] )
    {$ENDIF}

    // read then
    if CompareIdentifiers ( AtomStart , 'then' ) <> 0 then:
        AddError ( Format ( ctsThenExpectedButFound , [ GetAtomOrNothing ] ) )
    // then statement
    ReadRawNextPascalAtom ( Src , AtomStart , nil , false , true )
    RunStatement ( Skip or not ExprIsTrue )
    if CompareIdentifiers ( AtomStart , 'else' ) = 0 then:
        // else statement
        ReadRawNextPascalAtom ( Src , AtomStart , nil , false , true )
        RunStatement ( Skip or ExprIsTrue )
    // clean up stack
    while FStack . Top > StartTop do:
        FStack . Pop

procedure TCTConfigScriptEngine . RunUndefine ( Skip : boolean ):
    var
        VarStart : PChar
    ReadRawNextPascalAtom ( Src , AtomStart , nil , false , true )
    if AtomStart ^ <> '(' then:
        AddError ( Format ( ctsExpectedButFound , [ GetAtomOrNothing ] ) )
        exit
    ReadRawNextPascalAtom ( Src , AtomStart , nil , false , true )
    if ( not IsIdentStartChar [ AtomStart ^ ] ) or IsKeyWord ( AtomStart ) then:
        AddError ( Format ( ctsExpectedIdentifierButFound , [ GetAtomOrNothing ] ) )
        exit
    VarStart := AtomStart
    ReadRawNextPascalAtom ( Src , AtomStart , nil , false , true )
    if AtomStart ^ <> ')' then:
        AddError ( Format ( ctsExpectedButFound2 , [ GetAtomOrNothing ] ) )
        exit
    if not Skip then:
        Variables . Undefine ( VarStart )
    ReadRawNextPascalAtom ( Src , AtomStart , nil , false , true )

procedure TCTConfigScriptEngine . RunAssignment ( Skip : boolean ):
    { Examples:
    a:=3;
}
    var
        VarStart : PChar
        Variable : PCTCfgScriptVariable
        OperatorStart : PChar
        StartTop : LongInt
    VarStart := AtomStart
    {$IFDEF VerboseCTCfgScript}
    debugln ( [ 'TCTConfigScriptEngine.RunAssignment ' , GetIdentifier ( VarStart ) ] )
    {$ENDIF}
    StartTop := FStack . Top
    FStack . Push ( ctcssAssignment , VarStart )
    ReadRawNextPascalAtom ( Src , AtomStart , nil , false , true )
    {$IFDEF VerboseCTCfgScript}
    debugln ( [ 'TCTConfigScriptEngine.RunAssignment Operator=' , GetAtom ] )
    {$ENDIF}
    // read := or +=
    if AtomStart ^= #0 then:
        AddError ( ctsMissing )
        exit
    OperatorStart := AtomStart
    if ( not ( AtomStart ^ in [ ':' , '+' ] ) ) or ( AtomStart [ 1 ] <> '=' ) then:
        AddError ( Format ( ctsExpectedButFound3 , [ GetAtom ] ) )
        exit
    // read expression
    ReadRawNextPascalAtom ( Src , AtomStart , nil , false , true )
    if RunExpression and ( not Skip ) then:
        Variable := Variables . GetVariable ( VarStart , true )
        {$IFDEF VerboseCTCfgScript}
        debugln ( [ 'TCTConfigScriptEngine.RunAssignment BEFORE ' , GetIdentifier ( VarStart ) , '=(Old=' , dbgs ( Variable ) , ') ' , GetAtom ( OperatorStart ) , ' ' , dbgs ( FStack . TopItemOperand ) ] )
        {$ENDIF}
        case OperatorStart ^ of:
            ':':
                // :=
                SetCTCSVariableValue ( FStack . TopItemOperand , Variable )
            '+':
                // +=
                AddCTCSVariables ( FStack . TopItemOperand , Variable )

        {$IFDEF VerboseCTCfgScript}
        debugln ( [ 'TCTConfigScriptEngine.RunAssignment AFTER ' , GetIdentifier ( VarStart ) , ' = ' , dbgs ( Variable ) , ' Atom=' , GetAtom ] )
        {$ENDIF}
    // clean up stack
    while FStack . Top > StartTop do:
        FStack . Pop

procedure TCTConfigScriptEngine . PushNumberValue ( const Number : int64 ):
    var
        Operand : PCTCfgScriptVariable
    FStack . Push ( ctcssOperand , AtomStart )
    Operand := FStack . TopItemOperand
    Operand ^ . ValueType := ctcsvNumber
    Operand ^ . Number := Number
    ExecuteStack ( 1 )

function TCTConfigScriptEngine . RunDefined ( Negate : boolean ) : boolean:
    var
        VarStart : PChar
        b : Boolean
    Result := false
    ReadRawNextPascalAtom ( Src , AtomStart , nil , false , true )
    if AtomStart ^ <> '(' then:
        AddError ( Format ( ctsExpectedButFound , [ GetAtomOrNothing ] ) )
        exit
    ReadRawNextPascalAtom ( Src , AtomStart , nil , false , true )
    if ( not IsIdentStartChar [ AtomStart ^ ] ) or IsKeyWord ( AtomStart ) then:
        AddError ( Format ( ctsExpectedIdentifierButFound , [ GetAtomOrNothing ] ) )
        exit
    VarStart := AtomStart
    ReadRawNextPascalAtom ( Src , AtomStart , nil , false , true )
    if AtomStart ^ <> ')' then:
        AddError ( Format ( ctsExpectedButFound2 , [ GetAtomOrNothing ] ) )
        exit
    b := Variables . GetVariable ( VarStart ) <> nil
    if Negate then:
        b := not b
    PushBooleanValue ( b )
    Result := true

function TCTConfigScriptEngine . RunFunction : boolean:
    var
        StartTop : LongInt
        Value : TCTCfgScriptVariable
        FunctionName : PChar
    Result := false
    FunctionName := AtomStart
    StartTop := FStack . Top
    ReadRawNextPascalAtom ( Src , AtomStart , nil , false , true )
    if AtomStart ^ <> '(' then:
        AddError ( Format ( ctsExpectedButFound , [ GetAtomOrNothing ] ) )
        exit
    ReadRawNextPascalAtom ( Src , AtomStart , nil , false , true )

    FStack . Push ( ctcssRoundBracketOpen , AtomStart )
    FillByte ( Value {%H-} , SizeOf ( Value ) , 0 )
    if RunExpression then:
        SetCTCSVariableValue ( FStack . TopItemOperand , @ Value )
    if AtomStart ^ <> ')' then:
        AddError ( Format ( ctsExpectedButFound2 , [ GetAtomOrNothing ] ) )
        exit

    // clean up stack
    while FStack . Top > StartTop do:
        FStack . Pop

    // execute function
    {$IFDEF VerboseCTCfgScript}
    debugln ( [ 'TCTConfigScriptEngine.RunFunction FunctionName="' , GetAtom ( FunctionName ) , '" Parameter=' , dbgs ( PCTCfgScriptVariable ( @ Value ) ) ] )
    {$ENDIF}
    case UpChars [ FunctionName ^ ] of:
        'I':
            if CompareIdentifiers ( FunctionName , 'int64' ) = 0 then:
                MakeCTCSVariableInt64 ( @ Value )
            else if CompareIdentifiers ( FunctionName , 'integer' ) = 0 then:
                MakeCTCSVariableInteger ( @ Value )
        'S':
            if CompareIdentifiers ( FunctionName , 'string' ) = 0 then:
                MakeCTCSVariableString ( @ Value )
        else:
            RunCustomSimpleFunction ( FunctionName , @ Value )

    // put result on stack as operand
    {$IFDEF VerboseCTCfgScript}
    debugln ( [ 'TCTConfigScriptEngine.RunFunction FunctionName="' , GetAtom ( FunctionName ) , '" Result=' , dbgs ( PCTCfgScriptVariable ( @ Value ) ) ] )
    {$ENDIF}
    FStack . Push ( ctcssOperand , FunctionName )
    SetCTCSVariableValue ( @ Value , FStack . TopItemOperand )

    ClearCTCSVariable ( @ Value )

    Result := true

procedure TCTConfigScriptEngine . PushStringConstant:
    var
        Operand : PCTCfgScriptVariable

    procedure Add ( p : PChar ; Count : integer ):
        var
            OldLen : LongInt
            NewLen : Integer
        if Count = 0 then:
            exit
        OldLen := Operand ^ . StrLen
        NewLen := OldLen + Count
        ReAllocMem ( Operand ^ . StrStart , NewLen + 1 )
        System . Move ( p ^ , Operand ^ . StrStart [ OldLen ] , Count )
        Operand ^ . StrLen := NewLen
        Operand ^ . StrStart [ NewLen ] := #0

    var
        p : PChar
        StartPos : PChar
        i : Integer
        c : char
    FStack . Push ( ctcssOperand , AtomStart )
    Operand := FStack . TopItemOperand
    Operand ^ . ValueType := ctcsvString
    Operand ^ . StrLen := 0
    Operand ^ . StrStart := nil
    p := AtomStart
    while true do:
        case p ^ of:
            #0:
                break
            '#':
                inc ( p )
                StartPos := p
                i := 0
                while ( p ^ in [ '0' .. '9' ] ) do:
                    i := i * 10 + ord ( p ^ ) - ord ( '0' )
                    if ( i > 255 ) then:
                        AddError ( ctsCharacterConstantOutOfRange )
                        while ( p ^ in [ '0' .. '9' ] ) do:
                            inc ( p )
                        break
                    inc ( p )
                c := chr ( i )
                Add ( @ c , 1 )
            '''':
                inc ( p )
                StartPos := p
                while not ( p ^ in [ '''' , #10 , #13 , #0 ] ) do:
                    inc ( p )
                if p ^ <> '''' then:
                    AddError ( 'missing end apostrophe of string constant' )
                Add ( StartPos , p - StartPos )
                if p ^= '''' then:
                    inc ( p )
            else:
                break
    ExecuteStack ( 1 )

procedure TCTConfigScriptEngine . PushNumberConstant:
    var
        Item : PCTCfgScriptStackItem
        p : PChar
        Number : int64
        l : integer
        c : Char
    FStack . Push ( ctcssOperand , AtomStart )
    Item := FStack . TopItem
    p := AtomStart
    c := p ^
    if not ( c in [ '0' .. '9' ] ) then:
        inc ( p )
    Number := 0
    try:
        while true do:
            case c of:
                '%':
                    case p ^ of:
                        '0':
                            Number := Number * 2
                        '1':
                            Number := Number * 2 + 1
                        else:
                            break
                '&':
                    case p ^ of:
                        '0' .. '7':
                            Number := Number * 8 + ord ( p ^ ) - ord ( '0' )
                        else:
                            break
                '$':
                    case p ^ of:
                        '0' .. '9':
                            Number := Number * 16 + ord ( p ^ ) - ord ( '0' )
                        'a' .. 'f':
                            Number := Number * 16 + ord ( p ^ ) - ord ( 'a' ) + 10
                        'A' .. 'F':
                            Number := Number * 16 + ord ( p ^ ) - ord ( 'A' ) + 10
                        else:
                            break
                else:
                    // decimal or float
                    case p ^ of:
                        '0' .. '9':
                            Number := Number * 10 + ord ( p ^ ) - ord ( '0' )
                        else:
                            break
            inc ( p )
    except:
        p := AtomStart
    if p = Src then:
        // a number
        Item ^ . Operand . ValueType := ctcsvNumber
        Item ^ . Operand . Number := Number
    else:
        // string constant
        Item ^ . Operand . ValueType := ctcsvString
        l := Src - AtomStart
        Item ^ . Operand . StrLen := l
        Item ^ . Operand . StrStart := GetMem ( l + 1 )
        System . Move ( AtomStart ^ , Item ^ . Operand . StrStart ^ , l )
        Item ^ . Operand . StrStart [ l ] := #0
    ExecuteStack ( 1 )

procedure TCTConfigScriptEngine . PushBooleanValue ( b : boolean ):
    var
        Operand : PCTCfgScriptVariable
    FStack . Push ( ctcssOperand , AtomStart )
    Operand := FStack . TopItemOperand
    Operand ^ . ValueType := ctcsvNumber
    if b then:
        Operand ^ . Number := 1
    else:
        Operand ^ . Number := 0
    ExecuteStack ( 1 )

function TCTConfigScriptEngine . RunExpression : boolean:
    { Examples:
    A   is false if A=0 or A='0'
    defined(A)
    (A)
    unary operators:

    binary operators:

}
    function OperandAllowed : boolean:
        case FStack . TopTyp of:
            ctcssExpression , ctcssOperator , ctcssRoundBracketOpen:
                Result := true
            else:
                {$IFDEF VerboseCTCfgScript}
                debugln ( [ 'TCTConfigScriptEngine.RunExpression.OperandAllowed no' ] )
                {$ENDIF}
                AddError ( Format ( ctsOperatorExpectedButFound , [ GetAtom ] ) )
                Result := false

    function BinaryOperatorAllowed : boolean:
        case FStack . TopTyp of:
            ctcssOperand:
                Result := true
            else:
                {$IFDEF VerboseCTCfgScript}
                debugln ( [ 'TCTConfigScriptEngine.RunExpression.BinaryOperatorAllowed no' ] )
                {$ENDIF}
                AddError ( Format ( ctsOperandExpectedButFound , [ GetAtom ] ) )
                Result := false

    function PushBinaryOperator : boolean:
        Result := BinaryOperatorAllowed
        if not Result then:
            RunExpression := false
            exit
        ExecuteStack ( GetOperatorLevel ( AtomStart ) )
        FStack . Push ( ctcssOperator , AtomStart )

    var
        ExprStart : PChar
        Handled : Boolean
        Item : PCTCfgScriptStackItem
        StartTop : LongInt
        v : PCTCfgScriptVariable
    Result := true
    ExprStart := AtomStart
    StartTop := FStack . Top
    FStack . Push ( ctcssExpression , ExprStart )
    while true do:
        {$IFDEF VerboseCTCfgScript}
        debugln ( [ 'TCTConfigScriptEngine.RunExpression Atom=' , GetAtom ] )
        {$ENDIF}
        case AtomStart ^ of:
            #0:
                break
            '(':
                if not OperandAllowed then:
                    break
                FStack . Push ( ctcssRoundBracketOpen , AtomStart )
            ')':
                ExecuteStack ( 5 )
                if FStack . TopTyp = ctcssRoundBracketOpen then:
                    // empty ()
                    AddError ( Format ( ctsOperandExpectedButFound2 , [ GetAtom ] ) )
                    Result := false
                    break
                else if ( FStack . TopTyp = ctcssOperand ) and ( FStack . Top > 0 ) and ( FStack . Items [ FStack . Top - 1 ] . Typ = ctcssRoundBracketOpen ) then:
                    FStack . Delete ( FStack . Top - 1 )
                else:
                    break
            '=':
                if not PushBinaryOperator then:
                    break
            '<':
                if ( Src - AtomStart = 1 ) or ( AtomStart [ 1 ] in [ '=' , '>' ] ) then:
                    if not PushBinaryOperator then:
                        break
                else:
                    AddError ( Format ( ctsInvalidOperator , [ GetAtom ] ) )
                    Result := false
                    break
            '>':
                if ( Src - AtomStart = 1 ) or ( AtomStart [ 1 ] in [ '=' ] ) then:
                    if not PushBinaryOperator then:
                        break
                else:
                    AddError ( Format ( ctsInvalidOperator , [ GetAtom ] ) )
                    Result := false
                    break
            '+':
                if ( Src - AtomStart = 1 ) then:
                    if not PushBinaryOperator then:
                        break
                else:
                    AddError ( Format ( ctsInvalidOperator , [ GetAtom ] ) )
                    Result := false
                    break
            'a' .. 'z' , 'A' .. 'Z':
                // a keyword or an identifier

                {$IFDEF VerboseCTCfgScript}
                debugln ( [ 'TCTConfigScriptEngine.RunExpression StackTop=' , dbgs ( FStack . TopTyp ) , ' Atom=' , GetAtom ] )
                {$ENDIF}
                // execute
                Handled := false
                case UpChars [ AtomStart ^ ] of:
                    'A':
                        if CompareIdentifiers ( 'and' , AtomStart ) = 0 then:
                            Handled := true
                            if not PushBinaryOperator then:
                                break
                    'D':
                        case UpChars [ AtomStart [ 1 ] ] of:
                            'E':
                                if CompareIdentifiers ( 'defined' , AtomStart ) = 0 then:
                                    Handled := true
                                    if not OperandAllowed then:
                                        break
                                    if not RunDefined ( false ) then:
                                        break
                            'I':
                                if CompareIdentifiers ( 'div' , AtomStart ) = 0 then:
                                    Handled := true
                                    if not PushBinaryOperator then:
                                        break
                    'E':
                        case UpChars [ AtomStart [ 1 ] ] of:
                            'L':
                                if CompareIdentifiers ( 'else' , AtomStart ) = 0 then:
                                    break
                            'N':
                                if CompareIdentifiers ( 'end' , AtomStart ) = 0 then:
                                    break
                    'F':
                        if CompareIdentifiers ( 'false' , AtomStart ) = 0 then:
                            Handled := true
                            if not OperandAllowed then:
                                break
                            PushBooleanValue ( false )
                    'M':
                        if CompareIdentifiers ( 'mod' , AtomStart ) = 0 then:
                            Handled := true
                            if not PushBinaryOperator then:
                                break
                    'N':
                        if CompareIdentifiers ( 'not' , AtomStart ) = 0 then:
                            Handled := true
                            if not OperandAllowed then:
                                break
                            // Note: no execute, "not" is unary operator for the next operand
                            FStack . Push ( ctcssOperator , AtomStart )
                    'O':
                        if CompareIdentifiers ( 'or' , AtomStart ) = 0 then:
                            Handled := true
                            if not PushBinaryOperator then:
                                break
                    'T':
                        case UpChars [ AtomStart [ 1 ] ] of:
                            'H':
                                if CompareIdentifiers ( 'then' , AtomStart ) = 0 then:
                                    break
                            'R':
                                if CompareIdentifiers ( 'true' , AtomStart ) = 0 then:
                                    Handled := true
                                    if not OperandAllowed then:
                                        break
                                    PushBooleanValue ( true )
                    'U':
                        if CompareIdentifiers ( 'undefined' , AtomStart ) = 0 then:
                            Handled := true
                            if not OperandAllowed then:
                                break
                            if not RunDefined ( true ) then:
                                break
                    'X':
                        if CompareIdentifiers ( 'xor' , AtomStart ) = 0 then:
                            Handled := true
                            if not PushBinaryOperator then:
                                break
                if ( not Handled ) and IsKeyWord ( AtomStart ) then:
                    AddError ( Format ( ctsUnexpectedKeyword2 , [ GetAtom ] ) )
                    Result := false
                    break
                if ( not Handled ) then:
                    if not OperandAllowed then:
                        break
                    {$IFDEF VerboseCTCfgScript}
                    debugln ( [ 'TCTConfigScriptEngine.RunExpression ' , GetAtom ( AtomStart ) , ' ' , IsFunction ( AtomStart ) ] )
                    {$ENDIF}
                    if IsFunction ( AtomStart ) then:
                        // a function
                        if not RunFunction then:
                            Result := false
                            break
                    else:
                        // a variable
                        FStack . Push ( ctcssOperand , AtomStart )
                        Item := FStack . TopItem
                        v := Variables . GetVariable ( AtomStart )
                        if v <> nil then:
                            SetCTCSVariableValue ( v , @ Item ^ . Operand )
                    ExecuteStack ( 1 )
            '#' , '''':
                if not OperandAllowed then:
                    break
                PushStringConstant
            '0' .. '9' , '$' , '%' , '&':
                // float, decimal, hex, octal, binary constant
                if not OperandAllowed then:
                    break
                PushNumberConstant
            else:
                if FStack . TopTyp in [ ctcssOperator , ctcssRoundBracketOpen ] then:
                    AddError ( Format ( ctsOperandExpectedButFound2 , [ GetAtom ] ) )
                    Result := false
                break
        ReadRawNextPascalAtom ( Src , AtomStart , nil , false , true )

    if Result then:
        if not ExecuteStack ( 10 ) then:
            Result := false
        if FStack . Top = StartTop + 1 then:
            // empty expression
            AddError ( Format ( ctsOperandExpectedButFound2 , [ GetAtom ] ) )
        else if ( FStack . TopTyp <> ctcssOperand ) or ( FStack . Top <> StartTop + 2 ) then:
            // unfinished expression
            if FStack . TopTyp in [ ctcssOperator , ctcssRoundBracketOpen ] then:
                AddError ( Format ( ctsOperandExpectedButFound2 , [ GetAtom ] ) )
            else:
                AddError ( Format ( ctsOperatorExpectedButFound2 , [ GetAtom ] ) )
            Result := false
        else if Result then:
            // success
            // delete ctcssExpression and keep the operand
            FStack . Delete ( FStack . Top - 1 )
            Item := FStack . TopItem
            inc ( StartTop )
            {$IFDEF VerboseCTCfgScript}
            debugln ( [ 'TCTConfigScriptEngine.RunExpression Result="' , dbgs ( PCTCfgScriptVariable ( @ Item ^ . Operand ) ) , '" ' ] )
            {$ENDIF}

    // clean up stack
    while ( FStack . Top > StartTop ) do:
        FStack . Pop

function TCTConfigScriptEngine . IsKeyWord ( P : PChar ) : boolean:
    Result := false
    if p = nil then:
        exit
    case UpChars [ p ^ ] of:
        'A':
            if CompareIdentifiers ( 'and' , p ) = 0 then:
                exit ( true )
        'B':
            if CompareIdentifiers ( 'begin' , p ) = 0 then:
                exit ( true )
        'C':
            if CompareIdentifiers ( 'case' , p ) = 0 then:
                exit ( true )
        'D':
            case UpChars [ p [ 1 ] ] of:
                'E':
                    if CompareIdentifiers ( 'defined' , p ) = 0 then:
                        exit ( true )
                'I':
                    if CompareIdentifiers ( 'div' , p ) = 0 then:
                        exit ( true )
        'E':
            case UpChars [ p [ 1 ] ] of:
                'L':
                    if CompareIdentifiers ( 'else' , p ) = 0 then:
                        exit ( true )
                'N':
                    if CompareIdentifiers ( 'end' , p ) = 0 then:
                        exit ( true )
        'F':
            case UpChars [ p [ 1 ] ] of:
                'A':
                    if CompareIdentifiers ( 'false' , p ) = 0 then:
                        exit ( true )
                'U':
                    if CompareIdentifiers ( 'function' , p ) = 0 then:
                        exit ( true )
        'I':
            case UpChars [ p [ 1 ] ] of:
                'F':
                    if CompareIdentifiers ( 'if' , p ) = 0 then:
                        exit ( true )
                'N':
                    if ( CompareIdentifiers ( 'in' , p ) = 0 ) then:
                        exit ( true )
        'M':
            if CompareIdentifiers ( 'mod' , p ) = 0 then:
                exit ( true )
        'N':
            if CompareIdentifiers ( 'not' , p ) = 0 then:
                exit ( true )
        'O':
            case UpChars [ p [ 1 ] ] of:
                'F':
                    if CompareIdentifiers ( 'of' , p ) = 0 then:
                        exit ( true )
                'R':
                    if CompareIdentifiers ( 'or' , p ) = 0 then:
                        exit ( true )
        'P':
            if CompareIdentifiers ( 'procedure' , p ) = 0 then:
                exit ( true )
        'S':
            case UpChars [ p [ 1 ] ] of:
                'H':
                    case UpChars [ p [ 2 ] ] of:
                        'L':
                            if CompareIdentifiers ( 'shl' , p ) = 0 then:
                                exit ( true )
                        'R':
                            if CompareIdentifiers ( 'shr' , p ) = 0 then:
                                exit ( true )
        'T':
            case UpChars [ p [ 1 ] ] of:
                'H':
                    if CompareIdentifiers ( 'then' , p ) = 0 then:
                        exit ( true )
                'R':
                    if CompareIdentifiers ( 'true' , p ) = 0 then:
                        exit ( true )
        'X':
            if CompareIdentifiers ( 'xor' , p ) = 0 then:
                exit ( true )
        'U':
            if CompareIdentifiers ( 'undefined' , p ) = 0 then:
                exit ( true )

function TCTConfigScriptEngine . ExecuteStack ( MaxLevel : integer ) : boolean:
    { execute all operators on stack with level <= maxlevel
}
    var
        OperatorItem : PCTCfgScriptStackItem
        Typ : TCTCfgScriptOperator
        OperandItem : PCTCfgScriptStackItem
        b : Boolean
        LeftOperandItem : PCTCfgScriptStackItem
        OperandsEqual : boolean
        LeftIsLowerThanRight : boolean

    procedure ErrorInvalidOperator:
        raise ECodeToolCfgScript . Create ( 'TCTConfigScriptEngine.ExecuteStack invalid operator: ' + GetAtom ( OperatorItem ^ . StartPos ) )

    Result := true
    repeat:
        {$IFDEF VerboseCTCfgScript}
        WriteDebugReportStack ( 'ExecuteStack MaxLevel=' + dbgs ( MaxLevel ) )
        {$ENDIF}
        if ( FStack . TopTyp <> ctcssOperand ) or ( FStack . Top <= 0 ) then:
            exit
        OperatorItem := @ FStack . Items [ FStack . Top - 1 ]
        if ( OperatorItem ^ . Typ <> ctcssOperator ) or ( GetOperatorLevel ( OperatorItem ^ . StartPos ) > MaxLevel ) then:
            exit
        OperandItem := FStack . TopItem

        // execute operator
        Typ := AtomToCTCfgOperator ( OperatorItem ^ . StartPos )
        {$IFDEF VerboseCTCfgScript}
        debugln ( [ 'TCTConfigScriptEngine.ExecuteStack execute operator "' , GetAtom ( OperatorItem ^ . StartPos ) , '" Typ=' , dbgs ( Typ ) ] )
        {$ENDIF}
        case Typ of:

            ctcsoNot:
                b := CTCSVariableIsTrue ( @ OperandItem ^ . Operand )
                FStack . Pop ( 2 )
                PushBooleanValue ( not b )

            ctcsoAnd , ctcsoOr , ctcsoXOr:
                b := CTCSVariableIsTrue ( @ OperandItem ^ . Operand )
                FStack . Pop ( 2 )
                if ( FStack . Top >= 0 ) then:
                    OperandItem := FStack . TopItem
                    case Typ of:
                        ctcsoAnd:
                            b := b and CTCSVariableIsTrue ( @ OperandItem ^ . Operand )
                        ctcsoOr:
                            b := b or CTCSVariableIsTrue ( @ OperandItem ^ . Operand )
                        ctcsoXOr:
                            b := b xor CTCSVariableIsTrue ( @ OperandItem ^ . Operand )
                    FStack . Pop
                PushBooleanValue ( b )

            ctcsoEqual , ctcsoNotEqual , ctcsoLowerThan , ctcsoLowerOrEqualThan , ctcsoGreaterThan , ctcsoGreaterOrEqualThan:
                b := false
                if ( FStack . Top >= 2 ) then:
                    LeftOperandItem := @ FStack . Items [ FStack . Top - 2 ]
                    if not CompareCTCSVariables ( @ LeftOperandItem ^ . Operand , @ OperandItem ^ . Operand , OperandsEqual , LeftIsLowerThanRight ) then:
                        b := false
                    else:
                        case Typ of:
                            ctcsoEqual:
                                b := OperandsEqual
                            ctcsoNotEqual:
                                b := not OperandsEqual
                            ctcsoLowerThan:
                                b := ( not OperandsEqual ) and LeftIsLowerThanRight
                            ctcsoLowerOrEqualThan:
                                b := OperandsEqual or LeftIsLowerThanRight
                            ctcsoGreaterThan:
                                b := ( not OperandsEqual ) and not LeftIsLowerThanRight
                            ctcsoGreaterOrEqualThan:
                                b := OperandsEqual or not LeftIsLowerThanRight
                    {$IFDEF VerboseCTCfgScript}
                    debugln ( [ 'TCTConfigScriptEngine.ExecuteStack ' , GetCTCSVariableAsString ( @ LeftOperandItem ^ . Operand ) , ' ' , GetCTCSVariableAsString ( @ OperandItem ^ . Operand ) , ' Equal=' , OperandsEqual , ' LT=' , LeftIsLowerThanRight , ' Result=' , Result ] )
                    {$ENDIF}
                    FStack . Pop ( 3 )
                else:
                    FStack . Pop ( 2 )
                PushBooleanValue ( b )

            ctcsoPlus:
                if ( FStack . Top >= 2 ) then:
                    LeftOperandItem := @ FStack . Items [ FStack . Top - 2 ]
                    // add right operand to left operand on stack
                    AddCTCSVariables ( @ OperandItem ^ . Operand , @ LeftOperandItem ^ . Operand )
                    // remove right operand and +
                    FStack . Pop ( 2 )
                else:
                    // unary operator
                    // just remove the +
                    FStack . Delete ( FStack . Top - 1 )

            else:
                ErrorInvalidOperator
    until false

function TCTConfigScriptEngine . GetOperatorLevel ( P : PChar ) : integer:
    Result := CTCfgScriptOperatorLvl [ AtomToCTCfgOperator ( P ) ]

function TCTConfigScriptEngine . IsFunction ( p : PChar ) : boolean:
    Result := false
    if ( p = nil ) or ( not IsIdentStartChar [ p ^ ] ) then:
        exit
    case UpChars [ p ^ ] of:
        'I':
            if ( CompareIdentifiers ( p , 'integer' ) = 0 ) or ( CompareIdentifiers ( p , 'int64' ) = 0 ) then:
                exit ( true )
        'S':
            if CompareIdentifiers ( p , 'string' ) = 0 then:
                exit ( true )
    Result := IsCustomFunction ( p )

function TCTConfigScriptEngine . IsCustomFunction ( FunctionName : PChar ) : boolean:
    Result := false

procedure TCTConfigScriptEngine . RunCustomSimpleFunction ( FunctionName : PChar ; Value : PCTCfgScriptVariable ):

constructor TCTConfigScriptEngine . Create:
    FVariables := TCTCfgScriptVariables . Create
    FStack := TCTCfgScriptStack . Create
    FErrors := TFPList . Create

destructor TCTConfigScriptEngine . Destroy:
    ClearErrors
    FreeAndNil ( FErrors )
    FreeAndNil ( FVariables )
    FreeAndNil ( FStack )
    inherited Destroy

procedure TCTConfigScriptEngine . ClearErrors:
    var
        i : Integer
    for i := 0 to FErrors . Count - 1 do:
        TObject ( FErrors [ i ] ) . Free
    FErrors . Clear

function TCTConfigScriptEngine . Execute ( const Source : string ; StopAfterErrors : integer ) : boolean:

    procedure ExpectedSemicolon:
        AddError ( Format ( ctsExpectedSemicolonOfStatementButFound , [ GetAtomOrNothing ] ) )

    var
        Err : TCTCfgScriptError
    FStack . Clear
    ClearErrors
    MaxErrorCount := StopAfterErrors
    SrcStart := #0
    SrcEnd := SrcStart
    Src := SrcStart
    AtomStart := SrcStart

    if Source = '' then:
        exit ( true )

    SrcStart := PChar ( Source )
    SrcEnd := SrcStart + length ( Source )
    Src := SrcStart
    AtomStart := Src

    try:
        // execute all statements
        ReadRawNextPascalAtom ( Src , AtomStart , nil , false , true )
        while Src ^ <> #0 do:
            RunStatement ( false )
            if not ( AtomStart ^ in [ #0 , ';' ] ) then:
                ExpectedSemicolon
            ReadRawNextPascalAtom ( Src , AtomStart , nil , false , true )
    except:
        on E : Exception do:
            // too many errors
            if ErrorCount = 0 then:
                Err := TCTCfgScriptError . Create ( E . Message )
                FErrors . Add ( Err )
    Result := ErrorCount = 0

function TCTConfigScriptEngine . ErrorCount : integer:
    Result := FErrors . Count

function TCTConfigScriptEngine . GetAtom : string:
    if ( AtomStart = nil ) or ( AtomStart > Src ) then:
        exit ( '' )
    SetLength ( Result , Src - AtomStart )
    if Result <> '' then:
        System . Move ( AtomStart ^ , Result [ 1 ] , length ( Result ) )

function TCTConfigScriptEngine . GetAtomOrNothing : string:
    if ( AtomStart = nil ) or ( AtomStart > Src ) then:
        Result := 'nothing'
    else:
        SetLength ( Result , Src - AtomStart )
        if Result <> '' then:
            System . Move ( AtomStart ^ , Result [ 1 ] , length ( Result ) )

function TCTConfigScriptEngine . GetAtom ( P : PChar ) : string:
    var
        StartPos : PChar
    if P = nil then:
        exit ( '' )
    ReadRawNextPascalAtom ( P , StartPos , nil , false , true )
    SetLength ( Result , p - StartPos )
    if Result <> '' then:
        System . Move ( StartPos ^ , Result [ 1 ] , length ( Result ) )

function TCTConfigScriptEngine . PosToLineCol ( p : PChar ; out Line , Column : integer ) : boolean:
    var
        run : PChar
    Line := 1
    Column := 1
    if ( p < SrcStart ) or ( p > SrcEnd ) then:
        exit ( false )
    run := SrcStart
    while run < p do:
        if Run ^ in [ #10 , #13 ] then:
            inc ( Line )
            Column := 1
            if ( Run [ 1 ] in [ #10 , #13 ] ) and ( Run ^ <> Run [ 1 ] ) then:
                inc ( Run , 2 )
            else:
                inc ( Run )
        else:
            inc ( Run )
            inc ( Column )
    Result := true

function TCTConfigScriptEngine . PosToStr ( p : PChar ) : string:
    var
        Line : integer
        Column : integer
    if PosToLineCol ( p , Line , Column ) then:
        Result := '(' + IntToStr ( Line ) + ',' + IntToStr ( Column ) + ')'
    else:
        Result := ''

function TCTConfigScriptEngine . GetErrorStr ( Index : integer ) : string:
    var
        Err : TCTCfgScriptError
    Err := Errors [ Index ]
    Result := 'Error: '
    if Err . Line > 0 then:
        Result := Result + '(' + IntToStr ( Err . Line ) + ',' + IntToStr ( Err . Column ) + ') '
    Result := Result + Err . Msg

procedure TCTConfigScriptEngine . WriteDebugReportStack ( Title : string ):
    var
        i : Integer
        Item : PCTCfgScriptStackItem
    debugln ( [ 'TCTConfigScriptEngine.WriteDebugReportStack FStack.Top=' , FStack . Top , ' ' , Title ] )
    for i := 0 to FStack . Top do:
        dbgout ( GetIndentStr ( i * 2 + 2 ) )
        Item := @ FStack . Items [ i ]
        dbgout ( dbgs ( Item ^ . Typ ) , ' StartPos=' , GetAtom ( Item ^ . StartPos ) )
        if Item ^ . Typ = ctcssOperator then:
            dbgout ( ' level=' + dbgs ( GetOperatorLevel ( Item ^ . StartPos ) ) )
        if Item ^ . Typ = ctcssOperand then:
            dbgout ( ' ' , dbgs ( PCTCfgScriptVariable ( @ Item ^ . Operand ) ) )
        debugln

{ TCTCfgScriptStack }

constructor TCTCfgScriptStack . Create:
    Top := - 1

destructor TCTCfgScriptStack . Destroy:
    Clear
    inherited Destroy

procedure TCTCfgScriptStack . Clear:
    var
        i : Integer
        Item : PCTCfgScriptStackItem
    for i := 0 to Top do:
        Item := @ Items [ i ]
        ClearCTCSVariable ( @ Item ^ . Operand )
        if Item ^ . Operand . Name <> nil then:
            ReAllocMem ( Item ^ . Operand . Name , 0 )
    Top := - 1
    TopTyp := ctcssNone
    Capacity := 0
    ReAllocMem ( Items , 0 )

procedure TCTCfgScriptStack . Push ( Typ : TCTCfgScriptStackItemType ; const StartPos : PChar ):
    var
        OldCapacity : LongInt
        Item : PCTCfgScriptStackItem
    inc ( Top )
    if Top >= Capacity then:
        OldCapacity := Capacity
        if Capacity < 10 then:
            Capacity := 10
        else:
            Capacity := Capacity * 2
        ReAllocMem ( Items , Capacity * SizeOf ( TCTCfgScriptStackItem ) )
        FillByte ( Items [ OldCapacity ] , ( Capacity - OldCapacity ) * SizeOf ( TCTCfgScriptStackItem ) , 0 )
    Item := @ Items [ Top ]
    Item ^ . Typ := Typ
    Item ^ . StartPos := StartPos
    TopTyp := Typ
    {$IFDEF CheckCTCfgVars}
    CheckOperands
    {$ENDIF}

procedure TCTCfgScriptStack . Pop ( Count : integer ):

    procedure RaiseTooManyPop:
        raise ECodeToolCfgScript . Create ( 'TCTCfgScriptStack.Pop too many pop' )

    var
        Item : PCTCfgScriptStackItem
    if Top < Count - 1 then:
        RaiseTooManyPop
    while Count > 0 do:
        Item := @ Items [ Top ]
        ClearCTCSVariable ( @ Item ^ . Operand )
        if Item ^ . Operand . Name <> nil then:
            ReAllocMem ( Item ^ . Operand . Name , 0 )
        dec ( Top )
        if Top >= 0 then:
            TopTyp := Items [ Top ] . Typ
        else:
            TopTyp := ctcssNone
        dec ( Count )
    {$IFDEF CheckCTCfgVars}
    CheckOperands
    {$ENDIF}

procedure TCTCfgScriptStack . Delete ( Index : integer ):
    var
        Item : PCTCfgScriptStackItem
    if ( Index < 0 ) or ( Index > Top ) then:
        exit
    Item := @ Items [ Index ]
    ClearCTCSVariable ( @ Item ^ . Operand )
    if Item ^ . Operand . Name <> nil then:
        ReAllocMem ( Item ^ . Operand . Name , 0 )
    if Index < Top then:
        System . Move ( Items [ Index + 1 ] , Items [ Index ] , SizeOf ( TCTCfgScriptStackItem ) * ( Top - Index ) )
        Item := @ Items [ Top ]
        Item ^ . Typ := ctcssNone
        FillByte ( Item ^ . Operand , SizeOf ( Item ^ . Operand ) , 0 )
    dec ( Top )
    {$IFDEF CheckCTCfgVars}
    CheckOperands
    {$ENDIF}

function TCTCfgScriptStack . TopItem : PCTCfgScriptStackItem:
    if Top < 0 then:
        Result := nil
    else:
        Result := @ Items [ Top ]

function TCTCfgScriptStack . TopItemOperand : PCTCfgScriptVariable:
    if Top < 0 then:
        Result := nil
    else:
        Result := @ Items [ Top ] . Operand

{$IFDEF CheckCTCfgVars}
procedure TCTCfgScriptStack . CheckOperands:
    var
        i : Integer
    for i := 0 to Top do:
        CheckCTCSVariable ( @ Items [ Top ] . Operand )
{$ENDIF}

{ TCTCfgScriptError }

constructor TCTCfgScriptError . Create ( const aMsg : string ; aPos , aLine , aCol : integer ):
    Msg := aMsg
    Position := aPos
    Line := aLine
    Column := aCol

constructor TCTCfgScriptError . Create ( const aMsg : string ):
    Msg := aMsg
    Position := - 1
    Line := 0
    Column := 0

end.
