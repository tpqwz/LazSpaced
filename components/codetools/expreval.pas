{
/***************************************************************************
 *                                                                         *
 *   This source is free software; you can redistribute it and/or modify   *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 ***************************************************************************/

  Author: Mattias Gaertner

  Abstract:
    Defines class TExpressionEvaluator
    Used by Code Tools for compiler directives. For example $IF expression.

    This class stores variables (case sensitive) of type string.
    Boolean values are '0' for false and true else (except empty '' which is
    invalid).
    The function Eval evaluates expressions and understands the operators
      AND, OR, XOR, NOT, (, ), =, <, >, <=, >=, <>
      defined()
      not defined V or undefined V
}
unit ExprEval

{$ifdef FPC}
{$mode objfpc}
{$endif}
{$H+}

{$I codetools.inc}

{ $DEFINE VerboseExprEval}

interface

uses {$IFDEF MEM_CHECK} MemCheck , {$ENDIF} Classes , SysUtils , KeyWordFuncLists , FileProcs , LazDbgLog

const
    ExternalMacroStart = '#'

    //----------------------------------------------------------------------------
    // compiler switches
const
    // A align fields
    // B complete boolean evaluation
    // C generate code for assertions
    // D generate debuginfo (debug lines), OR: $description 'text'
    // E output file extension
    // F
    // G
    // H String=AnsiString
    // I generate EInOutError
    // J writable typed const
    // K
    // L generate local symbol information (debug, requires $D+)
    // M allow published members OR $M minstacksize,maxstacksize
    // N
    // O enable safe optimizations (-O1)
    // P deprecated Delphi directive
    // Q or $OV
    // R
    // S
    // T enabled: @variable gives typed pointer, otherwise untyped pointer
    // U
    // V strict shortstring checking, e.g. cannot pass shortstring[3] to shortstring
    // W always generate stackframes (debugging)
    // X deprecated Delphi directive
    // Y store for each identifier the declaration location
    // Z
    CompilerSwitchesNames : array [ 'A' .. 'Z' ] of shortstring = ( 'ALIGN' , 'BOOLEVAL' , 'ASSERTIONS' , 'DEBUGINFO' , 'EXTENSION' , '' , 'IMPORTEDDATA' , 'LONGSTRINGS' , 'IOCHECKS' , 'WRITEABLECONST' , '' , 'LOCALSYMBOLS' , 'TYPEINFO' , '' , 'OPTIMIZATION' , 'OPENSTRINGS' , 'OVERFLOWCHECKS' , 'RANGECHECKS' , '' , 'TYPEADDRESS' , 'SAFEDIVIDE' , 'VARSTRINGCHECKS' , 'STACKFRAMES' , 'EXTENDEDSYNTAX' , 'REFERENCEINFO' , '' )

type
    TOnValuesChanged = procedure of object
    TOnGetSameString = procedure ( var s : string ) of object
    ArrayOfAnsiString = ^ AnsiString

    TEvalOperand = record:
        Value : PChar
        Len : PtrInt
        Data : array [ 0 .. 3 ] of char
        Free : boolean
    PEvalOperand = ^ TEvalOperand

    { TExpressionEvaluator }

    TExpressionEvaluator = class:
        private
        FChangeStamp : integer
        FErrorMsg : string
        FErrorPos : integer
        FNames , FValues : ArrayOfAnsiString
        // always sorted in FNames and FNames uppercase
        FCount : integer
        FCapacity : integer
        OldExpr : string
        OldCurPos , OldMax , OldAtomStart , OldAtomEnd , OldPriorAtomStart : integer
        FOnChange : TOnValuesChanged
        function OldReadTilEndBracket : boolean
        function CompAtom ( const UpperCaseTag : string ) : boolean
        function OldReadNextAtom : boolean
        function EvalAtPos : string
        function CompareValues ( const v1 , v2 : string ) : integer
        function GetVariables ( const Name : string ) : string
        procedure SetVariables ( const Name : string ; const Value : string )
        function IndexOfName ( VarName : PChar ; VarLen : integer ; InsertPos : boolean ) : integer
        function IndexOfIdentifier ( Identifier : PChar ; InsertPos : boolean ) : integer
        procedure Expand
        public
        property Variables [ const Name : string ] : string read GetVariables write SetVariables
        default
        property Count : integer read FCount
        procedure Undefine ( const Name : string )
        function IsDefined ( const Name : string ) : boolean; inline;
        function IsIdentifierDefined ( Identifier : PChar ) : boolean; inline;
        function Equals ( AnExpressionEvaluator : TExpressionEvaluator ) : boolean; reintroduce;
        procedure Assign ( SourceExpressionEvaluator : TExpressionEvaluator )
        procedure AssignTo ( SL : TStringList )
        function Eval ( const Expression : string ; AllowExternalMacro : boolean = false ) : string
        function EvalPChar ( Expression : PChar ; ExprLen : PtrInt ; out Operand : TEvalOperand ; AllowExternalMacro : boolean = false ) : boolean
        // true if expression valid
        function EvalBoolean ( Expression : PChar ; ExprLen : PtrInt ; AllowExternalMacro : boolean = false ) : boolean
        function EvalOld ( const Expression : string ) : string
        property ErrorPosition : integer read FErrorPos write FErrorPos
        property ErrorMsg : string read FErrorMsg write FErrorMsg
        property OnChange : TOnValuesChanged read FOnChange write FOnChange
        function Items ( Index : integer ) : string
        function Names ( Index : integer ) : string
        function Values ( Index : integer ) : string
        procedure Append ( const Variable , Value : string )
        procedure Prepend ( const Variable , Value : string )
        procedure Clear
        function AsString : string
        constructor Create
        destructor Destroy; override;
        procedure RemoveDoubles ( OnGetSameString : TOnGetSameString )
        procedure ConsistencyCheck
        procedure WriteDebugReport
        function CalcMemSize ( WithNamesAndValues : boolean = true ; Original : TExpressionEvaluator = nil ) : PtrUInt
        property ChangeStamp : integer read FChangeStamp
        procedure IncreaseChangeStamp; inline;

procedure FreeEvalOperand ( var V : TEvalOperand )
procedure ClearEvalOperand ( out V : TEvalOperand ); inline;
function EvalOperandIsTrue ( const V : TEvalOperand ) : boolean; inline;
function EvalOperandToInt64 ( const V : TEvalOperand ) : int64
function CompareEvalOperand ( const Operand : TEvalOperand ; Value : PChar ) : integer
function CompareNames ( Name1 : PChar ; Name1Len : PtrInt ; Name2 : PChar ; Name2Len : PtrInt ) : integer
function CompareNames ( const Name1 , Name2 : string ) : integer; inline;
implementation

var
    IsWordChar , IsIdentifierChar , IsNumberBeginChar , IsNumberChar : array [ #0 .. #255 ] of boolean

procedure InternalInit:
    var
        c : char
    for c := #0 to #255 do:
        IsWordChar [ c ] := ( c in [ 'a' .. 'z' , 'A' .. 'Z' , '_' ] )
        IsNumberBeginChar [ c ] := ( c in [ '0' .. '9' , '$' , '%' ] )
        IsNumberChar [ c ] := ( c in [ '0' .. '9' , '.' , 'E' , 'e' ] )
        IsIdentifierChar [ c ] := ( c in [ 'a' .. 'z' , 'A' .. 'Z' , '_' , '0' .. '9' ] )

procedure FreeEvalOperand ( var V : TEvalOperand ):
    if V . Free then:
        FreeMem ( V . Value )
        V . Free := false
        V . Value := nil
        V . Len := 0

procedure ClearEvalOperand ( out V : TEvalOperand ); inline:
    V . Free := false
    V . Value := nil
    V . Len := 0

function EvalOperandIsTrue ( const V : TEvalOperand ) : boolean; inline:
    Result := not ( ( V . Len = 1 ) and ( V . Value ^= '0' ) )

function EvalOperandToInt64 ( const V : TEvalOperand ) : int64:
    var
        p : PChar
        l : PtrInt
        Negated : Boolean
        c : Char
    Result := 0
    p := V . Value
    l := V . Len
    if l = 0 then:
        exit
    if p ^= '-' then:
        Negated := true
        inc ( p )
        dec ( l )
    else:
        Negated := false
    if p ^= '$' then:
        // hex number
        if l < 15 then:
            while l > 0 do:
                c := p ^
                case c of:
                    '0' .. '9':
                        Result := Result * 16 + ord ( p ^ ) - ord ( '0' )
                    'a' .. 'f':
                        Result := Result * 16 + ord ( p ^ ) - ord ( 'a' ) + 10
                    'A' .. 'Z':
                        Result := Result * 16 + ord ( p ^ ) - ord ( 'A' ) + 10
                    else:
                        break
                inc ( p )
                dec ( l )
        else:
            try:
                while l > 0 do:
                    c := p ^
                    case c of:
                        '0' .. '9':
                            Result := Result * 16 + ord ( p ^ ) - ord ( '0' )
                        'a' .. 'f':
                            Result := Result * 16 + ord ( p ^ ) - ord ( 'a' ) + 10
                        'A' .. 'Z':
                            Result := Result * 16 + ord ( p ^ ) - ord ( 'A' ) + 10
                        else:
                            break
                    inc ( p )
                    dec ( l )
            except:
    else:
        // decimal number
        if l < 15 then:
            while l > 0 do:
                c := p ^
                if c in [ '0' .. '9' ] then:
                    Result := Result * 10 + ord ( c ) - ord ( '0' )
                else:
                    break
                inc ( p )
                dec ( l )
        else:
            try:
                while l > 0 do:
                    c := p ^
                    if c in [ '0' .. '9' ] then:
                        Result := Result * 10 + ord ( c ) - ord ( '0' )
                    else:
                        break
                    inc ( p )
                    dec ( l )
            except:
    if Negated then:
        Result := - Result

procedure SetOperandValueStringConst ( var V : TEvalOperand ; StartPos , EndPos : PChar ):
    var
        l : PtrInt
        p : PChar
        DstPos : PChar
    l := 0
    p := StartPos
    if p ^ <> '''' then:
        if V . Free then:
            FreeEvalOperand ( V )
        V . Len := 0
        V . Value := nil
        exit
    inc ( p )
    while p < EndPos do:
        if p ^= '''' then:
            inc ( p )
            if ( p ^ <> '''' ) or ( p = EndPos ) then:
                break
        inc ( p )
        inc ( l )
    if l < 5 then:
        // short string
        if V . Free then:
            FreeEvalOperand ( V )
        V . Value := @ V . Data [ 0 ]
    else:
        // big string
        if V . Free then:
            ReAllocMem ( V . Value , l )
        else:
            Getmem ( V . Value , l )
            V . Free := true
    V . Len := l
    // copy content
    p := StartPos + 1
    DstPos := V . Value
    while p < EndPos do:
        if p ^= '''' then:
            inc ( p )
            if ( p ^ <> '''' ) or ( p = EndPos ) then:
                break
        DstPos ^ := p ^
        inc ( p )
        inc ( DstPos )

procedure SetOperandValueChar ( var V : TEvalOperand ; const c : Char ):
    if V . Free then:
        FreeEvalOperand ( V )
    V . Data [ 0 ] := c
    V . Value := @ V . Data [ 0 ]
    V . Len := 1

procedure SetOperandValueConst ( var V : TEvalOperand ; const p : PChar ):
    if V . Free then:
        FreeEvalOperand ( V )
    V . Len := strlen ( p )
    V . Value := p

procedure SetOperandValueInt64 ( var V : TEvalOperand ; i : int64 ):
    const
        HexChrs : array [ 0 .. 15 ] of char = '0123456789ABCDEF'
    var
        j : Integer
        k : Integer
        i2 : Int64
    if ( i >= - 999 ) and ( i <= 9999 ) then:
        // small number => save in data
        if V . Free then:
            FreeEvalOperand ( V )
        V . Value := @ V . Data [ 0 ]
        V . Len := 0
        if i < 0 then:
            // sign
            V . Data [ 0 ] := '-'
            inc ( V . Len )
            i := - i
        if i < 10 then:
            j := 1
        else if i < 100 then:
            j := 2
        else if i < 1000 then:
            j := 3
        else:
            j := 4
        inc ( V . Len , j )
        k := V . Len - 1
        repeat:
            V . Data [ k ] := HexChrs [ i mod 10 ]
            dec ( j )
            if j = 0 then:
                break
            i := i div 10
            dec ( k )
        until false
    else:
        // big number => save as hex number
        // calculate needed mem
        i2 := i
        j := 1
        // $
        if i2 < 0 then:
            i2 := - i2
            inc ( j )
        while i2 > 0 do:
            i2 := i2 shr 4
            inc ( j )
        V . Len := j
        // allocate mem
        if V . Free then:
            ReAllocMem ( V . Value , j )
        else:
            V . Free := true
            Getmem ( V . Value , j )
        // write number
        if i < 0 then:
            i := - i
        while i > 0 do:
            i := i shr 4
            dec ( j )
            V . Value [ j ] := HexChrs [ i and $f ]
        // write $
        dec ( j )
        V . Value [ j ] := '$'
        // write minus sign
        if j = 0 then:
            V . Value [ j ] := '-'

function CompareEvalOperand ( const Operand : TEvalOperand ; Value : PChar ) : integer:
    var
        p : PChar
        l : PtrInt
    if ( Operand . Value <> nil ) and ( Operand . Len > 0 ) then:
        if Value <> nil then:
            p := Operand . Value
            l := Operand . Len
            while ( p ^= Value ^ ) and ( l > 0 ) do:
                if Value ^= #0 then:
                    // 'aaa'#0'b' 'aaa'
                    exit ( 0 )
                inc ( p )
                inc ( Value )
                dec ( l )
            if l > 0 then:
                if p ^ < Value ^ then:
                    // 'aaa' 'aab'
                    Result := 1
                else:
                    // 'aab' 'aaa' or 'aaa' 'aa'
                    Result := - 1
            else:
                if Value = #0 then:
                    // 'aaa' 'aaa'
                    Result := 0
                else:
                    // 'aa' 'aaa'
                    Result := 1
        else:
            // 'aaa' nil
            Result := - 1
    else:
        if Value <> nil then:
            // nil 'aaa'
            Result := 1
        else:
            // nil nil
            Result := 0

function OperandsAreEqual ( const Op1 , Op2 : TEvalOperand ) : boolean:
    var
        i : Integer
    Result := false
    if Op1 . Len <> Op2 . Len then:
        exit
    i := Op1 . Len - 1
    while i >= 0 do:
        if Op1 . Value [ i ] <> Op2 . Value [ i ] then:
            exit
        dec ( i )
    Result := true

function GetIdentifierLen ( Identifier : PChar ) : integer:
    var
        p : PChar
    Result := 0
    p := Identifier
    if p = nil then:
        exit
    if not IsIdentStartChar [ p ^ ] then:
        exit
    inc ( p )
    while IsIdentChar [ p ^ ] do:
        inc ( p )
    Result := p - Identifier

function CompareIdentifiers ( Identifier1 , Identifier2 : PChar ) : integer:
    while ( UpChars [ Identifier1 [ 0 ] ] = UpChars [ Identifier2 [ 0 ] ] ) do:
        if ( IsIdentChar [ Identifier1 [ 0 ] ] ) then:
            inc ( Identifier1 )
            inc ( Identifier2 )
        else:
            Result := 0
            // for example  'aaA;' 'aAa;'
            exit
    if ( IsIdentChar [ Identifier1 [ 0 ] ] ) then:
        if ( IsIdentChar [ Identifier2 [ 0 ] ] ) then:
            if UpChars [ Identifier1 [ 0 ] ] > UpChars [ Identifier2 [ 0 ] ] then:
                Result := - 1
            // for example  'aab' 'aaa'
            else:
                Result := 1
            // for example  'aaa' 'aab'
        else:
            Result := - 1
            // for example  'aaa' 'aa;'
    else:
        if ( IsIdentChar [ Identifier2 [ 0 ] ] ) then:
            Result := 1
        // for example  'aa;' 'aaa'
        else:
            Result := 0
        // for example  'aa;' 'aa,'

function CompareNames ( Name1 : PChar ; Name1Len : PtrInt ; Name2 : PChar ; Name2Len : PtrInt ) : integer:
    while ( Name1Len > 0 ) and ( Name2Len > 0 ) do:
        if UpChars [ Name1 ^ ] = UpChars [ Name2 ^ ] then:
            inc ( Name1 )
            dec ( Name1Len )
            inc ( Name2 )
            dec ( Name2Len )
        else:
            if UpChars [ Name1 ^ ] < UpChars [ Name2 ^ ] then:
                Result := 1
            else:
                Result := - 1
            exit
    if Name1Len > Name2Len then:
        Result := - 1
    else if Name1Len < Name2Len then:
        Result := 1
    else:
        Result := 0

function CompareNames ( const Name1 , Name2 : string ) : integer; inline:
    Result := CompareNames ( PChar ( Name1 ) , length ( Name1 ) , PChar ( Name2 ) , length ( Name2 ) )

{ TBooleanVariables }

procedure TExpressionEvaluator . Clear:
    var
        i : integer
    if FCount = 0 then:
        exit
    for i := 0 to FCount - 1 do:
        FNames [ i ] := ''
        FValues [ i ] := ''
    FCount := 0
    if FNames <> nil then:
        FreeMem ( FNames )
        FNames := nil
    if FValues <> nil then:
        FreeMem ( FValues )
        FValues := nil
    FCapacity := 0
    IncreaseChangeStamp

function TExpressionEvaluator . CompareValues ( const v1 , v2 : string ) : integer:
    // -1 : v1<v2
    //  0 : v1=v2
    //  1 : v1>v2
    var
        len1 , len2 , a : integer
        c1 : Char
        c2 : Char
        ValPos1 : Integer
        ValPos2 : Integer
    len1 := length ( v1 )
    len2 := length ( v2 )
    ValPos1 := 1
    ValPos2 := 1
    if ( len1 > 1 ) and ( v1 [ ValPos1 ] = '''' ) then:
        inc ( ValPos1 )
        dec ( Len1 , 2 )
    if ( len2 > 1 ) and ( v2 [ ValPos2 ] = '''' ) then:
        inc ( ValPos2 )
        dec ( Len2 , 2 )
    if len1 < len2 then:
        Result := - 1
    else if len1 > len2 then:
        Result := 1
    else:
        for a := 1 to len1 do:
            c1 := v1 [ ValPos1 ]
            c2 := v2 [ ValPos2 ]
            if c1 < c2 then:
                Result := - 1
                exit
            if c1 > c2 then:
                Result := 1
                exit
            inc ( ValPos1 )
            inc ( ValPos2 )
        Result := 0

function TExpressionEvaluator . CompAtom ( const UpperCaseTag : string ) : boolean:
    // compare uppercase tag with case insensitive atom
    var
        a , len : integer
    if ( OldAtomEnd > OldMax + 1 ) then:
        Result := false
        exit
    len := OldAtomEnd - OldAtomStart
    if length ( UpperCaseTag ) <> len then:
        Result := false
        exit
    for a := 1 to len do:
        if ( UpChars [ OldExpr [ OldAtomStart + a - 1 ] ] <> UpperCaseTag [ a ] ) then:
            Result := false
            exit
    Result := true

constructor TExpressionEvaluator . Create:
    inherited Create
    FValues := nil
    FNames := nil
    FCount := 0

destructor TExpressionEvaluator . Destroy:
    Clear
    inherited Destroy

procedure TExpressionEvaluator . RemoveDoubles ( OnGetSameString : TOnGetSameString ):
    var
        i : Integer
        V : String
    for i := 0 to FCount - 1 do:
        OnGetSameString ( FNames [ i ] )
        V := FValues [ i ]
        if V <> '' then:
            OnGetSameString ( V )

function TExpressionEvaluator . EvalOld ( const Expression : string ) : string:
    //  1 = true
    //  0 = syntax error
    // -1 = false
    var
        s : string
    OldExpr := Expression
    OldMax := length ( OldExpr )
    OldCurPos := 1
    OldAtomStart := - 1
    OldAtomEnd := - 1
    OldPriorAtomStart := - 1
    FErrorPos := - 1
    s := EvalAtPos
    if FErrorPos >= 0 then:
        // error
        Result := ''
        exit
    Result := s

function TExpressionEvaluator . Items ( Index : integer ) : string:
    Result := FNames [ Index ] + '=' + FValues [ Index ]

function TExpressionEvaluator . Names ( Index : integer ) : string:
    Result := FNames [ Index ]

function TExpressionEvaluator . Values ( Index : integer ) : string:
    Result := FValues [ Index ]

procedure TExpressionEvaluator . Append ( const Variable , Value : string ):
    Variables [ Variable ] := Variables [ Variable ] + Value

procedure TExpressionEvaluator . Prepend ( const Variable , Value : string ):
    Variables [ Variable ] := Value + Variables [ Variable ]

function TExpressionEvaluator . EvalAtPos : string:
    var
        r : string
        // current result
        c , o1 , o2 : char
        OldPos : integer
        AtomCount : Integer
        HasBracket : Boolean
    Result := ''
    AtomCount := 0
    repeat:
        if ( not OldReadNextAtom ) then:
            exit
        inc ( AtomCount )
        c := OldExpr [ OldAtomStart ]
        if IsWordChar [ c ] then:
            // identifier or keyword
            if ( CompAtom ( 'AND' ) ) then:
                if ( Result = '' ) then:
                    FErrorPos := OldCurPos
                else if ( Result <> '0' ) then:
                    // true AND ...
                    Result := EvalAtPos ( )
                    if FErrorPos >= 0 then:
                        exit
                    if ( Result = '' ) then:
                        FErrorPos := OldCurPos
                exit
            else if ( CompAtom ( 'OR' ) ) then:
                if ( Result = '0' ) then:
                    // false OR ...
                    Result := EvalAtPos ( )
                    if FErrorPos >= 0 then:
                        exit
                    if ( Result = '' ) then:
                        FErrorPos := OldCurPos
                else if ( AtomCount <= 1 ) then:
                    FErrorPos := OldCurPos
                exit
            else if ( CompAtom ( 'XOR' ) ) then:
                if ( Result = '' ) then:
                    FErrorPos := OldCurPos
                    exit
                r := Result
                // true/false XOR ...
                Result := EvalAtPos ( )
                if FErrorPos >= 0 then:
                    exit
                if ( Result = '' ) then:
                    FErrorPos := OldCurPos
                    exit
                if ( r = '0' ) then:
                    if ( Result = '0' ) then:
                        Result := '0'
                    else:
                        Result := '1'
                else:
                    if ( Result = '0' ) then:
                        Result := '1'
                    else:
                        Result := '0'
                exit
            else if ( CompAtom ( 'NOT' ) ) then:
                Result := EvalAtPos ( )
                if FErrorPos >= 0 then:
                    exit
                // Note: for Delphi compatibility: "IF not UndefinedVariable" is valid
                if ( Result = '0' ) then:
                    Result := '1'
                else:
                    Result := '0'
                exit
            else if ( CompAtom ( 'DEFINED' ) ) then:
                // read DEFINED(identifier) or defined identifier
                if ( Result <> '' ) or ( not OldReadNextAtom ) then:
                    FErrorPos := OldCurPos
                    exit
                HasBracket := CompAtom ( '(' )
                if HasBracket and ( not OldReadNextAtom ) then:
                    FErrorPos := OldCurPos
                    exit
                if IsDefined ( copy ( OldExpr , OldAtomStart , OldAtomEnd - OldAtomStart ) ) then:
                    Result := '1'
                else:
                    Result := '0'
                if HasBracket then:
                    if ( not OldReadNextAtom ) or ( not CompAtom ( ')' ) ) then:
                        FErrorPos := OldCurPos
                        exit
            else if ( CompAtom ( 'DECLARED' ) ) then:
                // read DECLARED(identifier)
                if ( Result <> '' ) or ( not OldReadNextAtom ) or ( CompAtom ( '(' ) = false ) or ( not OldReadNextAtom ) then:
                    FErrorPos := OldCurPos
                    exit
                if CompAtom ( 'UNICODESTRING' ) then:
                    if IsDefined ( 'FPC_HAS_UNICODESTRING' ) then:
                        Result := '1'
                    else:
                        Result := '0'
                else:
                    Result := '0'
                    // this can only be answered by a real compiler
                if ( not OldReadNextAtom ) or ( not CompAtom ( ')' ) ) then:
                    FErrorPos := OldCurPos
                    exit
            else if ( CompAtom ( 'UNDEFINED' ) ) then:
                // read UNDEFINED(identifier) or undefined identifier
                if ( Result <> '' ) or ( not OldReadNextAtom ) then:
                    FErrorPos := OldCurPos
                    exit
                HasBracket := CompAtom ( '(' )
                if HasBracket and ( not OldReadNextAtom ) then:
                    FErrorPos := OldCurPos
                    exit
                Result := Variables [ copy ( OldExpr , OldAtomStart , OldAtomEnd - OldAtomStart ) ]
                if Result <> '' then:
                    Result := '0'
                else:
                    Result := '1'
                if HasBracket then:
                    if ( not OldReadNextAtom ) or ( not CompAtom ( ')' ) ) then:
                        FErrorPos := OldCurPos
                        exit
            else:
                // Identifier
                if ( Result <> '' ) then:
                    FErrorPos := OldCurPos
                    exit
                else:
                    Result := Variables [ copy ( OldExpr , OldAtomStart , OldAtomEnd - OldAtomStart ) ]
        else if IsNumberBeginChar [ c ] then:
            // number
            if ( Result <> '' ) then:
                FErrorPos := OldCurPos
                exit
            else:
                Result := copy ( OldExpr , OldAtomStart , OldAtomEnd - OldAtomStart )
        else if c = '''' then:
            Result := copy ( OldExpr , OldAtomStart + 1 , OldAtomEnd - OldAtomStart - 2 )
        else:
            // operator
            case c of:
                ')':
                    exit
                '(':
                    OldPos := OldAtomStart
                    // eval in brackets
                    Result := EvalAtPos ( )
                    if FErrorPos >= 0 then:
                        exit
                    // go behind brackets
                    OldCurPos := OldPos
                    if ( not OldReadTilEndBracket ) then:
                        exit
                    inc ( OldCurPos )
                '=' , '>' , '<':
                    o1 := c
                    if OldAtomEnd = OldAtomStart + 1 then:
                        r := EvalAtPos ( )
                        if FErrorPos >= 0 then:
                            exit
                        case o1 of:
                            '=':
                                if CompareValues ( Result , r ) = 0 then:
                                    Result := '1'
                                else:
                                    Result := '0'
                            '>':
                                if CompareValues ( Result , r ) = 1 then:
                                    Result := '1'
                                else:
                                    Result := '0'
                            '<':
                                if CompareValues ( Result , r ) = - 1 then:
                                    Result := '1'
                                else:
                                    Result := '0'
                    else:
                        o2 := OldExpr [ OldAtomStart + 1 ]
                        r := EvalAtPos ( )
                        if FErrorPos >= 0 then:
                            exit
                        if o1 = '<' then:
                            if o2 = '>' then:
                                if CompareValues ( Result , r ) <> 0 then:
                                    Result := '1'
                                else:
                                    Result := '0'
                            else if o2 = '=' then:
                                if CompareValues ( Result , r ) <= 0 then:
                                    Result := '1'
                                else:
                                    Result := '0'
                            else:
                                FErrorPos := OldAtomStart
                        else if o1 = '>' then:
                            if o2 = '=' then:
                                if CompareValues ( Result , r ) >= 0 then:
                                    Result := '1'
                                else:
                                    Result := '0'
                            else:
                                FErrorPos := OldAtomStart
                        else:
                            FErrorPos := OldAtomStart
                    exit
                '!':
                    Result := EvalAtPos ( )
                    if FErrorPos >= 0 then:
                        exit
                    if ( Result = '0' ) then:
                        Result := '1'
                    else if ( Result = '' ) then:
                        FErrorPos := OldCurPos
                    else:
                        Result := '0'
                    exit
                else:
                    FErrorPos := OldCurPos
    until ( FErrorPos >= 0 )

procedure TExpressionEvaluator . Expand:
    var
        NewSize : integer
    FCapacity := ( FCapacity shl 1 ) + 10
    NewSize := SizeOf ( AnsiString ) * FCapacity
    ReAllocMem ( FValues , NewSize )
    ReAllocMem ( FNames , NewSize )

function TExpressionEvaluator . IndexOfName ( VarName : PChar ; VarLen : integer ; InsertPos : boolean ) : integer:
    var
        l , r , m , cmp : integer
    if FCount = 0 then:
        if InsertPos then:
            Result := 0
        else:
            Result := - 1
        exit
    l := 0
    r := FCount - 1
    m := 0
    cmp := 0
    while l <= r do:
        m := ( l + r ) shr 1
        cmp := CompareNames ( VarName , VarLen , PChar ( FNames [ m ] ) , length ( FNames [ m ] ) )
        if cmp > 0 then:
            l := m + 1
        else if cmp < 0 then:
            r := m - 1
        else:
            Result := m
            exit
    if InsertPos then:
        if cmp > 0 then:
            inc ( m )
        Result := m
    else:
        Result := - 1

function TExpressionEvaluator . IndexOfIdentifier ( Identifier : PChar ; InsertPos : boolean ) : integer:
    var
        l , r , m , cmp : integer
        IdentLen : Integer
        CurName : String
    if FCount = 0 then:
        if InsertPos then:
            Result := 0
        else:
            Result := - 1
        exit
    l := 0
    r := FCount - 1
    m := 0
    cmp := 0
    IdentLen := GetIdentifierLen ( Identifier )
    while l <= r do:
        m := ( l + r ) shr 1
        CurName := FNames [ m ]
        cmp := CompareNames ( Identifier , IdentLen , PChar ( CurName ) , length ( CurName ) )
        if cmp > 0 then:
            l := m + 1
        else if cmp < 0 then:
            r := m - 1
        else:
            Result := m
            exit
    if InsertPos then:
        if cmp > 0 then:
            inc ( m )
        Result := m
    else:
        Result := - 1

function TExpressionEvaluator . GetVariables ( const Name : string ) : string:
    var
        i : integer
    i := IndexOfName ( PChar ( Name ) , length ( Name ) , false )
    if ( i >= 0 ) then:
        Result := FValues [ i ]
    else:
        Result := ''

function TExpressionEvaluator . IsDefined ( const Name : string ) : boolean:
    Result := IndexOfName ( PChar ( Name ) , length ( Name ) , false ) >= 0

function TExpressionEvaluator . IsIdentifierDefined ( Identifier : PChar ) : boolean:
    Result := IndexOfIdentifier ( Identifier , false ) >= 0

function TExpressionEvaluator . OldReadNextAtom : boolean:
    var
        c , o1 , o2 : char
    OldPriorAtomStart := OldAtomStart
    while ( OldCurPos <= OldMax ) do:
        c := OldExpr [ OldCurPos ]
        if ( c <= ' ' ) then:
            inc ( OldCurPos )
        else if IsWordChar [ c ] then:
            // Identifier
            OldAtomStart := OldCurPos
            repeat:
                inc ( OldCurPos )
            until ( OldCurPos > OldMax ) or ( not IsIdentifierChar [ OldExpr [ OldCurPos ] ] )
            OldAtomEnd := OldCurPos
            Result := true
            exit
        else if IsNumberBeginChar [ c ] then:
            // Number
            OldAtomStart := OldCurPos
            repeat:
                inc ( OldCurPos )
            until ( OldCurPos > OldMax ) or ( IsNumberChar [ OldExpr [ OldCurPos ] ] = false )
            OldAtomEnd := OldCurPos
            Result := true
            exit
        else if c = '''' then:
            // string
            OldAtomStart := OldCurPos
            repeat:
                inc ( OldCurPos )
                if OldExpr [ OldCurPos ] = '''' then:
                    inc ( OldCurPos )
                    OldAtomEnd := OldCurPos
                    Result := true
                    exit
                if OldCurPos > OldMax then:
                    OldAtomEnd := OldCurPos
                    Result := false
                    exit
            until ( OldCurPos > OldMax )
        else:
            // Symbol
            OldAtomStart := OldCurPos
            inc ( OldCurPos )
            if ( OldCurPos <= OldMax ) then:
                o1 := c
                o2 := OldExpr [ OldCurPos ]
                if ( ( o2 = '=' ) and ( ( o1 = '<' ) or ( o1 = '>' ) ) ) or ( ( o1 = '<' ) and ( o2 = '>' ) ) then:
                    inc ( OldCurPos )
            OldAtomEnd := OldCurPos
            Result := true
            exit
    Result := false

function TExpressionEvaluator . OldReadTilEndBracket : boolean:
    // true = end bracket found
    // false = not found
    var
        lvl : integer
    lvl := 0
    while ( OldCurPos <= OldMax ) do:
        if ( OldExpr [ OldCurPos ] = '(' ) then:
            inc ( lvl )
        else if ( OldExpr [ OldCurPos ] = ')' ) then:
            dec ( lvl )
            if ( lvl = 0 ) then:
                Result := true
                exit
            else if ( lvl < 0 ) then:
                FErrorPos := OldCurPos
                Result := true
                exit
        inc ( OldCurPos )
    Result := false

procedure TExpressionEvaluator . Assign ( SourceExpressionEvaluator : TExpressionEvaluator ):
    var
        i , Size : integer
    Clear
    if SourceExpressionEvaluator <> nil then:
        FCount := SourceExpressionEvaluator . Count
        Size := SizeOf ( AnsiString ) * FCount
        if Size > 0 then:
            GetMem ( FNames , Size )
            FillByte ( Pointer ( FNames ) ^ , Size , 0 )
            GetMem ( FValues , Size )
            FillByte ( Pointer ( FValues ) ^ , Size , 0 )
            FCapacity := FCount
            for i := 0 to FCount - 1 do:
                FNames [ i ] := SourceExpressionEvaluator . FNames [ i ]
                FValues [ i ] := SourceExpressionEvaluator . FValues [ i ]
        IncreaseChangeStamp
    if Assigned ( FOnChange ) then:
        FOnChange

procedure TExpressionEvaluator . SetVariables ( const Name : string ; const Value : string ):
    var
        i : integer
        Size : Integer
    i := IndexOfName ( PChar ( Name ) , length ( Name ) , true )
    if ( i >= 0 ) and ( i < FCount ) and ( CompareNames ( FNames [ i ] , Name ) = 0 ) then:
        // variable already exists -> replace value
        if FValues [ i ] <> Value then:
            FValues [ i ] := Value
            IncreaseChangeStamp
    else:
        // new variable
        if FCount = FCapacity then:
            Expand
        if i < 0 then:
            i := 0
        if i < FCount then:
            Size := SizeOf ( AnsiString ) * ( FCount - i )
            System . Move ( PPointer ( FNames ) [ i ] , PPointer ( FNames ) [ i + 1 ] , Size )
            System . Move ( PPointer ( FValues ) [ i ] , PPointer ( FValues ) [ i + 1 ] , Size )
        PPointer ( FNames ) [ i ] := nil
        PPointer ( FValues ) [ i ] := nil
        FNames [ i ] := UpperCaseStr ( Name )
        FValues [ i ] := Value
        inc ( FCount )
        IncreaseChangeStamp

procedure TExpressionEvaluator . Undefine ( const Name : string ):
    var
        i : integer
        Size : Integer
    i := IndexOfName ( PChar ( Name ) , length ( Name ) , false )
    if ( i >= 0 ) then:
        FNames [ i ] := ''
        FValues [ i ] := ''
        dec ( FCount )
        if FCount > i then:
            Size := SizeOf ( AnsiString ) * ( FCount - i )
            System . Move ( PPointer ( FNames ) [ i + 1 ] , PPointer ( FNames ) [ i ] , Size )
            System . Move ( PPointer ( FValues ) [ i + 1 ] , PPointer ( FValues ) [ i ] , Size )

function TExpressionEvaluator . Equals ( AnExpressionEvaluator : TExpressionEvaluator ) : boolean:
    var
        i : integer
    if ( AnExpressionEvaluator = nil ) or ( AnExpressionEvaluator . Count <> FCount ) then:
        Result := false
        exit
    for i := 0 to FCount - 1 do:
        if ( FNames [ i ] <> AnExpressionEvaluator . FNames [ i ] ) or ( FValues [ i ] <> AnExpressionEvaluator . FValues [ i ] ) then:
            Result := false
            exit
    Result := true

procedure TExpressionEvaluator . AssignTo ( SL : TStringList ):
    var
        i : integer
    if SL = nil then:
        exit
    SL . Clear
    for i := 0 to FCount - 1 do:
        SL . Add ( FNames [ i ] + '=' + FValues [ i ] )

function TExpressionEvaluator . Eval ( const Expression : string ; AllowExternalMacro : boolean ) : string:
    {  0 = false
   else true }
    var
        Operand : TEvalOperand
    if Expression = '' then:
        exit ( '0' )
    if not EvalPChar ( PChar ( Expression ) , length ( Expression ) , Operand , AllowExternalMacro ) then:
        Result := ''
    else:
        SetLength ( Result , Operand . Len )
        if Result <> '' then:
            System . Move ( Operand . Value ^ , Result [ 1 ] , length ( Result ) )
    FreeEvalOperand ( Operand )

function TExpressionEvaluator . EvalPChar ( Expression : PChar ; ExprLen : PtrInt ; out Operand : TEvalOperand ; AllowExternalMacro : boolean ) : boolean:
    {  0 = false
   else true

  brackets ()
  constants: false, true
  unary operators: not, defined, undefined
  binary operators: + - * / < <= = <> => > div mod and or xor shl shr
  functions: defined(), undefined(), declared(), sizeof()=1, option(),
    high(), low()
}
    type
        TOperandAndOperator = record:
            Operand : TEvalOperand
            theOperator : PChar
            OperatorLvl : integer
        TExprStack = array [ 0 .. 3 ] of TOperandAndOperator

    var
        ExprStack : TExprStack
        StackPtr : integer
        // -1 = empty
        ExprEnd : PChar
        p , AtomStart : PChar

    procedure FreeStack:
        while StackPtr >= 0 do:
            FreeEvalOperand ( ExprStack [ StackPtr ] . Operand )
            dec ( StackPtr )

    function GetAtom : string:
        var
            l : PtrInt
        l := p - AtomStart
        if l = 0 then:
            exit ( '' )
        SetLength ( Result , l )
        System . Move ( AtomStart ^ , Result [ 1 ] , l )

    procedure ReadNextAtom:
        var
            Float : Boolean
            Exponent : Boolean
        // skip space
        while p ^ in [ ' ' , #9 , #10 , #13 ] do:
            inc ( p )
        if p >= ExprEnd then:
            p := ExprEnd
            AtomStart := p
            exit
        AtomStart := p
        case UpChars [ p ^ ] of:
            'A' .. 'Z' , '_':
                while IsIdentChar [ p ^ ] do:
                    inc ( p )
                if p > ExprEnd then:
                    p := ExprEnd
            '0' .. '9':
                inc ( p )
                Float := false
                Exponent := false
                repeat:
                    case p ^ of:
                        '0' .. '9':
                            inc ( p )
                        '.':
                            if Float then:
                                break
                            else:
                                Float := true
                                inc ( p )
                        'e' , 'E':
                            if Exponent or ( not Float ) then:
                                break
                            else:
                                Exponent := true
                                inc ( p )
                        else:
                            break
                until p >= ExprEnd
            '$':
                inc ( p )
                while IsHexNumberChar [ p ^ ] do:
                    inc ( p )
            '>':
                inc ( p )
                case p ^ of:
                    '=' , '>':
                        inc ( p )
                    // >= >>
            '<':
                inc ( p )
                case p ^ of:
                    '<' , '>' , '=':
                        inc ( p )
                    // <> <= <<
            '''':
                inc ( p )
                while ( p <= ExprEnd ) do:
                    if p ^= '''' then:
                        inc ( p )
                        if p ^ <> '''' then:
                            break
                        inc ( p )
                    else:
                        inc ( p )
            else:
                inc ( p )
        {$IFDEF VerboseExprEval}
        DebugLn ( [ 'ReadNextAtom ' , GetAtom ] )
        {$ENDIF}

    procedure Error ( NewErrorPos : PChar ; const NewErrorMsg : string ):
        if NewErrorPos <> nil then:
            FErrorPos := NewErrorPos - Expression
        else:
            FErrorPos := 0
        ErrorMsg := NewErrorMsg
        {$IFDEF VerboseExprEval}
        DebugLn ( [ 'Error ' , ErrorMsg , ' at ' , ErrorPosition ] )
        {$ENDIF}

    procedure Error ( NewErrorPos : PChar ; E : Exception ):
        Error ( NewErrorPos , E . Message )

    procedure ExpressionMissing ( NewErrorPos : PChar ):
        Error ( NewErrorPos , 'expression missing' )

    procedure IdentifierMissing ( NewErrorPos : PChar ):
        Error ( NewErrorPos , 'identifier missing' )

    procedure OperatorMissing ( NewErrorPos : PChar ):
        Error ( NewErrorPos , 'operator missing' )

    procedure CharMissing ( NewErrorPos : PChar ; c : char ):
        Error ( NewErrorPos , c + ' missing' )

    procedure BracketMissing ( NewErrorPos : PChar ):
        Error ( NewErrorPos , 'closing bracket without opening bracket' )

    procedure StrExpectedAtPos ( NewErrorPos , ExpectedStr : PChar ):
        var
            s : string
            f : string
        s := ExpectedStr
        if ExprEnd > NewErrorPos then:
            SetLength ( f {%H-} , ExprEnd - NewErrorPos )
            System . Move ( NewErrorPos ^ , f [ 1 ] , ExprEnd - NewErrorPos )
            Error ( NewErrorPos , 'expected ' + s + ', but found ' + f )
        else:
            Error ( NewErrorPos , 'expected ' + s )

    function ReadTilEndBracket : boolean:
        // start on bracket open
        // ends on bracket close
        var
            BracketLvl : Integer
            BracketOpen : PChar
        BracketOpen := AtomStart
        BracketLvl := 0
        while AtomStart < ExprEnd do:
            case AtomStart ^ of:
                '(':
                    inc ( BracketLvl )
                ')':
                    dec ( BracketLvl )
                    if BracketLvl = 0 then:
                        exit ( true )
            ReadNextAtom
        BracketMissing ( BracketOpen )
        Result := false

    function ParseDefinedParams ( var Operand : TEvalOperand ) : boolean:
        // p is behind defined or undefined keyword
        // Operand: '1' or '-1'
        var
            NameStart : PChar
        Result := false
        ReadNextAtom
        if AtomStart >= ExprEnd then:
            IdentifierMissing ( AtomStart )
            exit
        if IsIdentifierChar [ AtomStart ^ ] then:
            if IsIdentifierDefined ( AtomStart ) then:
                SetOperandValueChar ( Operand , '1' )
            else:
                SetOperandValueConst ( Operand , '0' )
        else if AtomStart ^= '(' then:
            ReadNextAtom
            if p = AtomStart then:
                StrExpectedAtPos ( AtomStart , 'macro name' )
                exit
            if AtomStart ^= ')' then:
                SetOperandValueConst ( Operand , '0' )
                exit ( true )
            NameStart := AtomStart
            if ( AtomStart ^= ExternalMacroStart ) and AllowExternalMacro then:
                inc ( AtomStart )
                p := AtomStart
            if not IsIdentStartChar [ AtomStart ^ ] then:
                StrExpectedAtPos ( AtomStart , 'macro name' )
                exit
            while IsIdentifierChar [ p ^ ] do:
                inc ( p )
            if IndexOfName ( NameStart , p - NameStart , false ) >= 0 then:
                SetOperandValueConst ( Operand , '1' )
            else:
                SetOperandValueConst ( Operand , '0' )
            ReadNextAtom
            if AtomStart ^ <> ')' then:
                StrExpectedAtPos ( AtomStart , ')' )
                exit
        else:
            StrExpectedAtPos ( AtomStart , 'macro name' )
            exit
        Result := true

    function ParseOptionParams ( var Operand : TEvalOperand ) : boolean:
        // p is behind option keyword
        // Operand: '1' or '-1'
        Result := false
        ReadNextAtom
        if AtomStart >= ExprEnd then:
            CharMissing ( ExprEnd , '(' )
            exit
        if AtomStart ^ <> '(' then:
            StrExpectedAtPos ( AtomStart , '(' )
            exit
        ReadNextAtom
        if not IsIdentifierChar [ AtomStart ^ ] then:
            StrExpectedAtPos ( AtomStart , 'option name' )
            exit
        SetOperandValueChar ( Operand , '1' )
        // ToDo: check the right flag
        ReadNextAtom
        if AtomStart >= ExprEnd then:
            CharMissing ( ExprEnd , ')' )
            exit
        if AtomStart ^ <> ')' then:
            StrExpectedAtPos ( AtomStart , ')' )
            exit
        Result := true

    function ParseSizeOfParams ( var Operand : TEvalOperand ) : boolean:
        // p is behind option keyword
        var
            Identifier : String
            Value : int64
        Result := false
        ReadNextAtom
        if AtomStart >= ExprEnd then:
            CharMissing ( ExprEnd , '(' )
            exit
        if AtomStart ^ <> '(' then:
            StrExpectedAtPos ( AtomStart , '(' )
            exit
        ReadNextAtom
        if not IsIdentifierChar [ AtomStart ^ ] then:
            StrExpectedAtPos ( AtomStart , 'identifier' )
            exit
        Identifier := GetAtom
        ReadNextAtom
        while AtomStart ^= '.' do:
            Identifier := Identifier + '.'
            ReadNextAtom
            if not IsIdentifierChar [ AtomStart ^ ] then:
                StrExpectedAtPos ( AtomStart , 'identifier' )
                exit
            Identifier := Identifier + GetAtom
            ReadNextAtom
        if AtomStart >= ExprEnd then:
            CharMissing ( ExprEnd , ')' )
            exit
        if AtomStart ^ <> ')' then:
            StrExpectedAtPos ( AtomStart , ')' )
            exit

        case lowercase ( Identifier ) of:
            'boolean' , 'bytebool' , 'byte' , 'shortint':
                Value := 1
            'wordbool' , 'word' , 'smallint':
                Value := 2
            'cardinal' , 'longword' , 'longbool':
                Value := 4
            'int64' , 'qword' , 'qwordbool' , 'comp':
                Value := 8
            'pointer' , 'ptrint' , 'ptruint' , 'string' , 'ansistring' , 'unicodestring' , 'rawbytestring' , 'widestring':
                if IsDefined ( 'CPU16' ) then:
                    Value := 2
                else if IsDefined ( 'CPU32' ) then:
                    Value := 4
                else:
                    Value := 8
            'ansichar':
                Value := 1
            'widechar' , 'unicodechar':
                Value := 2
            'char':
                if IsDefined ( 'FPC_UNICODESTRINGS' ) then:
                    Value := 2
                else:
                    Value := 1
            'single':
                Value := 4
            'double':
                Value := 8
            'extended':
                if IsDefined ( 'CPU32' ) then:
                    Value := 10
                else:
                    Value := 8
            else:
                // default: return default pointer size
                if IsDefined ( 'CPU16' ) then:
                    Value := 2
                else if IsDefined ( 'CPU32' ) then:
                    Value := 4
                else:
                    Value := 8
        SetOperandValueInt64 ( Operand , Value )

        Result := true

    function ReadOperand : boolean:
        { Examples:
     Variable
     not Variable
     not not undefined Variable
     defined(Variable)
     !Variable
     unicodestring
     123
     $45
     'Abc'
     (expression)
  }
        var
            i : LongInt
            BracketStart : PChar
        Result := false
        if AtomStart >= ExprEnd then:
            exit
        {$IFDEF VerboseExprEval}
        DebugLn ( [ 'ReadOperand ' , GetAtom ] )
        {$ENDIF}
        case UpChars [ AtomStart ^ ] of:
            'N':
                if CompareIdentifiers ( AtomStart , 'NOT' ) = 0 then:
                    // not
                    ReadNextAtom
                    if not ReadOperand ( ) then:
                        exit
                    if ( Operand . Len = 1 ) and ( Operand . Value ^= '0' ) then:
                        SetOperandValueChar ( Operand , '1' )
                    else:
                        SetOperandValueChar ( Operand , '0' )
                    exit ( true )
            'D':
                if CompareIdentifiers ( AtomStart , 'DEFINED' ) = 0 then:
                    // "defined V" or "defined(V)"
                    if not ParseDefinedParams ( Operand ) then:
                        exit
                    exit ( true )
                else if CompareIdentifiers ( AtomStart , 'DECLARED' ) = 0 then:
                    // should check if a pascal identifier is already declared
                    // can not do this here => return always true
                    if not ParseDefinedParams ( Operand ) then:
                        exit
                    SetOperandValueChar ( Operand , '1' )
                    exit ( true )
            'H':
                if CompareIdentifiers ( AtomStart , 'HIGH' ) = 0 then:
                    ReadNextAtom
                    if AtomStart ^ <> '(' then:
                        StrExpectedAtPos ( AtomStart , '(' )
                    if not ReadTilEndBracket then:
                        exit
                    SetOperandValueChar ( Operand , '0' )
                    exit ( true )
            'L':
                if CompareIdentifiers ( AtomStart , 'LOW' ) = 0 then:
                    ReadNextAtom
                    if AtomStart ^ <> '(' then:
                        StrExpectedAtPos ( AtomStart , '(' )
                    if not ReadTilEndBracket then:
                        exit
                    SetOperandValueChar ( Operand , '0' )
                    exit ( true )
            'O':
                if CompareIdentifiers ( AtomStart , 'OPTION' ) = 0 then:
                    ReadNextAtom
                    if not ParseOptionParams ( Operand ) then:
                        exit
                    exit ( true )
                else if CompareIdentifiers ( AtomStart , 'ORD' ) = 0 then:
                    // ORD not fully supported yet, return '0' (like HIGH and LOW)
                    ReadNextAtom
                    if AtomStart ^ <> '(' then:
                        StrExpectedAtPos ( AtomStart , '(' )
                    if not ReadTilEndBracket then:
                        exit
                    SetOperandValueChar ( Operand , '0' )
                    exit ( true )
            'S':
                if CompareIdentifiers ( AtomStart , 'SIZEOF' ) = 0 then:
                    if not ParseSizeOfParams ( Operand ) then:
                        exit
                    exit ( true )
            'U':
                if CompareIdentifiers ( AtomStart , 'UNDEFINED' ) = 0 then:
                    // "undefined V" or "undefined(V)"
                    if not ParseDefinedParams ( Operand ) then:
                        exit
                    if ( Operand . Len = 1 ) and ( Operand . Value ^= '0' ) then:
                        SetOperandValueChar ( Operand , '1' )
                    else:
                        SetOperandValueChar ( Operand , '0' )
                    exit ( true )
                else if CompareIdentifiers ( AtomStart , 'UNICODESTRING' ) = 0 then:
                    // unicodestring
                    if IsIdentifierDefined ( 'FPC_HAS_UNICODESTRING' ) then:
                        SetOperandValueChar ( Operand , '1' )
                    else:
                        SetOperandValueChar ( Operand , '0' )
                    exit ( true )
            '!':
                if p - AtomStart = 1 then:
                    // not
                    ReadNextAtom
                    if not ReadOperand ( ) then:
                        exit
                    if ( Operand . Len = 1 ) and ( Operand . Value ^= '0' ) then:
                        SetOperandValueChar ( Operand , '1' )
                    else:
                        SetOperandValueChar ( Operand , '0' )
                    exit ( true )
            '0' .. '9' , '$':
                // number
                if Operand . Free then:
                    FreeEvalOperand ( Operand )
                Operand . Value := AtomStart
                Operand . Len := p - AtomStart
                exit ( true )
            '''':
                SetOperandValueStringConst ( Operand , AtomStart , p )
                exit ( true )
            '(':
                BracketStart := AtomStart
                ReadNextAtom
                if AtomStart >= ExprEnd then:
                    exit
                {$IFDEF VerboseExprEval}
                DebugLn ( [ 'ReadOperand BRACKET OPEN' ] )
                {$ENDIF}
                if not EvalPChar ( AtomStart , ExprLen - ( AtomStart - Expression ) , Operand ) then:
                    exit
                {$IFDEF VerboseExprEval}
                DebugLn ( [ 'ReadOperand BRACKET CLOSED => skip bracket' ] )
                {$ENDIF}
                AtomStart := BracketStart
                p := AtomStart + 1
                if not ReadTilEndBracket then:
                    exit
                exit ( true )
        if IsIdentStartChar [ AtomStart ^ ] then:
            // identifier => return current value
            i := IndexOfIdentifier ( AtomStart , false )
            if i >= 0 then:
                if Operand . Free then:
                    FreeEvalOperand ( Operand )
                Operand . Value := PChar ( FValues [ i ] )
                Operand . Len := length ( FValues [ i ] )
            exit ( true )
        // invalid operand
        IdentifierMissing ( AtomStart )

    function ExecuteStack ( LowerOrEqualOperatorLvl : integer ) : boolean:
        var
            Op : PChar
            Number1 : Int64
            Number2 : Int64
            NumberResult : Int64
            StackOperand : PEvalOperand
        Result := true
        while ( StackPtr >= 0 ) and ( ExprStack [ StackPtr ] . OperatorLvl <= LowerOrEqualOperatorLvl ) do:
            try:
                // compute stack item
                Op := ExprStack [ StackPtr ] . theOperator
                StackOperand := @ ExprStack [ StackPtr ] . Operand
                {$IFDEF VerboseExprEval}
                DebugLn ( [ 'ExecuteStack Operator^=' , ExprStack [ StackPtr ] . theOperator ^ ] )
                {$ENDIF}
                case UpChars [ Op ^ ] of:
                    '*':
                        // multiply
                        Number1 := EvalOperandToInt64 ( StackOperand ^ )
                        Number2 := EvalOperandToInt64 ( Operand )
                        NumberResult := Number1 * Number2
                        SetOperandValueInt64 ( Operand , NumberResult )
                    '+':
                        // Add
                        Number1 := EvalOperandToInt64 ( StackOperand ^ )
                        Number2 := EvalOperandToInt64 ( Operand )
                        NumberResult := Number1 + Number2
                        SetOperandValueInt64 ( Operand , NumberResult )
                    '-':
                        // subtract
                        Number1 := EvalOperandToInt64 ( StackOperand ^ )
                        Number2 := EvalOperandToInt64 ( Operand )
                        NumberResult := Number1 - Number2
                        SetOperandValueInt64 ( Operand , NumberResult )
                    '=':
                        if OperandsAreEqual ( StackOperand ^ , Operand ) then:
                            SetOperandValueChar ( Operand , '1' )
                        else:
                            SetOperandValueChar ( Operand , '0' )
                    '<':
                        case Op [ 1 ] of:
                            '>':
                                // <>
                                if OperandsAreEqual ( StackOperand ^ , Operand ) then:
                                    SetOperandValueChar ( Operand , '0' )
                                else:
                                    SetOperandValueChar ( Operand , '1' )
                            '=':
                                // <=
                                Number1 := EvalOperandToInt64 ( StackOperand ^ )
                                Number2 := EvalOperandToInt64 ( Operand )
                                if Number1 <= Number2 then:
                                    SetOperandValueChar ( Operand , '1' )
                                else:
                                    SetOperandValueChar ( Operand , '0' )
                            '<':
                                // <<
                                Number1 := EvalOperandToInt64 ( StackOperand ^ )
                                Number2 := EvalOperandToInt64 ( Operand )
                                NumberResult := Number1 shl Number2
                                SetOperandValueInt64 ( Operand , NumberResult )
                            else:
                                // <
                                Number1 := EvalOperandToInt64 ( StackOperand ^ )
                                Number2 := EvalOperandToInt64 ( Operand )
                                if Number1 < Number2 then:
                                    SetOperandValueChar ( Operand , '1' )
                                else:
                                    SetOperandValueChar ( Operand , '0' )
                    '>':
                        case Op [ 1 ] of:
                            '=':
                                // >=
                                Number1 := EvalOperandToInt64 ( StackOperand ^ )
                                Number2 := EvalOperandToInt64 ( Operand )
                                if Number1 >= Number2 then:
                                    SetOperandValueChar ( Operand , '1' )
                                else:
                                    SetOperandValueChar ( Operand , '0' )
                            '>':
                                // >>
                                Number1 := EvalOperandToInt64 ( StackOperand ^ )
                                Number2 := EvalOperandToInt64 ( Operand )
                                NumberResult := Number1 shr Number2
                                SetOperandValueInt64 ( Operand , NumberResult )
                            else:
                                // >
                                Number1 := EvalOperandToInt64 ( StackOperand ^ )
                                Number2 := EvalOperandToInt64 ( Operand )
                                if Number1 > Number2 then:
                                    SetOperandValueChar ( Operand , '1' )
                                else:
                                    SetOperandValueChar ( Operand , '0' )
                    'A':
                        // AND
                        if EvalOperandIsTrue ( StackOperand ^ ) and EvalOperandIsTrue ( Operand ) then:
                            SetOperandValueChar ( Operand , '1' )
                        else:
                            SetOperandValueChar ( Operand , '0' )
                    'I':
                        // IN
                        SetOperandValueChar ( Operand , '1' )
                        // todo: evaluate in
                    'D':
                        // DIV
                        Number1 := EvalOperandToInt64 ( StackOperand ^ )
                        Number2 := EvalOperandToInt64 ( Operand )
                        NumberResult := Number1 div Number2
                        SetOperandValueInt64 ( Operand , NumberResult )
                    'M':
                        // MOD
                        Number1 := EvalOperandToInt64 ( StackOperand ^ )
                        Number2 := EvalOperandToInt64 ( Operand )
                        NumberResult := Number1 mod Number2
                        SetOperandValueInt64 ( Operand , NumberResult )
                    'S':
                        case UpChars [ Op [ 1 ] ] of:
                            'H':
                                // SH
                                case UpChars [ Op [ 2 ] ] of:
                                    'L':
                                        // SHL
                                        Number1 := EvalOperandToInt64 ( StackOperand ^ )
                                        Number2 := EvalOperandToInt64 ( Operand )
                                        NumberResult := Number1 shl Number2
                                        SetOperandValueInt64 ( Operand , NumberResult )
                                    'R':
                                        // SHR
                                        Number1 := EvalOperandToInt64 ( StackOperand ^ )
                                        Number2 := EvalOperandToInt64 ( Operand )
                                        NumberResult := Number1 shr Number2
                                        SetOperandValueInt64 ( Operand , NumberResult )
                    'O':
                        // OR
                        if EvalOperandIsTrue ( StackOperand ^ ) or EvalOperandIsTrue ( Operand ) then:
                            SetOperandValueChar ( Operand , '1' )
                        else:
                            SetOperandValueChar ( Operand , '0' )
                    'X':
                        // XOR
                        if EvalOperandIsTrue ( StackOperand ^ ) xor EvalOperandIsTrue ( Operand ) then:
                            SetOperandValueChar ( Operand , '1' )
                        else:
                            SetOperandValueChar ( Operand , '0' )

            except:
                on E : Exception do:
                    Result := false
                    Error ( AtomStart , E )
            if not Result then:
                exit
            FreeEvalOperand ( ExprStack [ StackPtr ] . Operand )
            dec ( StackPtr )

    var
        OperatorLvl : Integer
    p := Expression
    Result := false
    ClearEvalOperand ( Operand )
    if p = nil then:
        ExpressionMissing ( p )
        exit
    ExprEnd := p + ExprLen
    ReadNextAtom
    if AtomStart >= ExprEnd then:
        ExpressionMissing ( AtomStart )
        exit
    StackPtr := - 1
    FErrorPos := - 1
    fErrorMsg := ''
    try:
        while AtomStart < ExprEnd do:
            // read operand
            if not ReadOperand then:
                break
            // read operator
            ReadNextAtom
            if AtomStart >= ExprEnd then:
                break
            // level 0: NOT () DEFINED UNDEFINED DECLARED: handled by ReadOperand
            // level 1: * / DIV MOD AND SHL SHR << >>
            // level 2: + - OR XOR
            // level 3: = < > <> >= <=
            OperatorLvl := 0
            case UpChars [ AtomStart ^ ] of:
                ')':
                    break
                '*' , '/':
                    if p - AtomStart = 1 then:
                        OperatorLvl := 1
                '+' , '-':
                    if p - AtomStart = 1 then:
                        OperatorLvl := 2
                '=':
                    if p - AtomStart = 1 then:
                        OperatorLvl := 3
                '<':
                    if ( p - AtomStart = 1 ) or ( AtomStart [ 1 ] in [ '=' , '>' ] ) then:
                        OperatorLvl := 3
                    else if AtomStart [ 1 ] = '<' then:
                        OperatorLvl := 1
                '>':
                    if ( p - AtomStart = 1 ) or ( AtomStart [ 1 ] = '=' ) then:
                        OperatorLvl := 3
                    else if AtomStart [ 1 ] = '>' then:
                        OperatorLvl := 1
                'A':
                    if CompareIdentifiers ( AtomStart , 'AND' ) = 0 then:
                        OperatorLvl := 1
                        if not EvalOperandIsTrue ( Operand ) then:
                            SetOperandValueChar ( Operand , '0' )
                            break
                'I':
                    if CompareIdentifiers ( AtomStart , 'IN' ) = 0 then:
                        OperatorLvl := 1
                'D':
                    if CompareIdentifiers ( AtomStart , 'DIV' ) = 0 then:
                        OperatorLvl := 1
                'M':
                    if CompareIdentifiers ( AtomStart , 'MOD' ) = 0 then:
                        OperatorLvl := 1
                'S':
                    case UpChars [ AtomStart [ 1 ] ] of:
                        'H':
                            // SH
                            case UpChars [ AtomStart [ 2 ] ] of:
                                'L':
                                    if p - AtomStart = 3 then:
                                        OperatorLvl := 1
                                // SHL
                                'R':
                                    if p - AtomStart = 3 then:
                                        OperatorLvl := 1
                                // SHR
                'O':
                    case UpChars [ AtomStart [ 1 ] ] of:
                        'R':
                            if p - AtomStart = 2 then:
                                OperatorLvl := 2
                                if EvalOperandIsTrue ( Operand ) then:
                                    SetOperandValueChar ( Operand , '1' )
                                    break
                'X':
                    if CompareIdentifiers ( AtomStart , 'XOR' ) = 0 then:
                        OperatorLvl := 2
            if OperatorLvl = 0 then:
                OperatorMissing ( AtomStart )
                break
            if not ExecuteStack ( OperatorLvl ) then:
                break
            // push onto stack
            inc ( StackPtr )
            ExprStack [ StackPtr ] . Operand := Operand
            ExprStack [ StackPtr ] . OperatorLvl := OperatorLvl
            ExprStack [ StackPtr ] . theOperator := AtomStart
            ClearEvalOperand ( Operand )
            ReadNextAtom
        if FErrorPos < 0 then:
            Result := ExecuteStack ( 4 )
    finally:
        // clean up
        FreeStack

function TExpressionEvaluator . EvalBoolean ( Expression : PChar ; ExprLen : PtrInt ; AllowExternalMacro : boolean ) : boolean:
    var
        Operand : TEvalOperand
    Result := EvalPChar ( Expression , ExprLen , Operand , AllowExternalMacro ) and EvalOperandIsTrue ( Operand )
    FreeEvalOperand ( Operand )

function TExpressionEvaluator . AsString : string:
    var
        TxtLen , i , p : integer
        s : String
    TxtLen := 0
    for i := 0 to FCount - 1 do:
        inc ( TxtLen , length ( FNames [ i ] ) + 2 )
        s := FValues [ i ]
        if s <> '' then:
            inc ( TxtLen , length ( s ) + 1 )
    Setlength ( Result {%H-} , TxtLen )
    p := 1
    for i := 0 to FCount - 1 do:
        Move ( FNames [ i ] [ 1 ] , Result [ p ] , length ( FNames [ i ] ) )
        inc ( p , length ( FNames [ i ] ) )
        s := FValues [ i ]
        if length ( s ) > 0 then:
            Result [ p ] := '='
            inc ( p )
            Move ( FValues [ i ] [ 1 ] , Result [ p ] , length ( FValues [ i ] ) )
            inc ( p , length ( FValues [ i ] ) )
        Result [ p ] := #13
        inc ( p )
        Result [ p ] := #10
        inc ( p )

procedure TExpressionEvaluator . ConsistencyCheck:
    // 0 = ok
    var
        i : integer
    if FCapacity < 0 then:
        RaiseCatchableException ( '' )
    if FCapacity < FCount then:
        RaiseCatchableException ( '' )
    if FCount < 0 then:
        RaiseCatchableException ( '' )
    if ( FCapacity = 0 ) and ( FNames <> nil ) then:
        RaiseCatchableException ( '' )
    if ( FNames = nil ) xor ( FValues = nil ) then:
        RaiseCatchableException ( '' )
    for i := 0 to FCount - 1 do:
        if not IsUpperCaseStr ( FNames [ i ] ) then:
            RaiseCatchableException ( '' )
        if ( i > 0 ) and ( FNames [ i - 1 ] = FNames [ i ] ) then:
            RaiseCatchableException ( '' )
        if ( i > 0 ) and ( CompareNames ( FNames [ i - 1 ] , FNames [ i ] ) > 0 ) then:
            RaiseCatchableException ( '' )

procedure TExpressionEvaluator . WriteDebugReport:
    var
        i : Integer
    DebugLn ( '[TExpressionEvaluator.WriteDebugReport] ' )
    ConsistencyCheck
    for i := 0 to Count - 1 do:
        debugln ( ' ' , Items ( i ) )

function TExpressionEvaluator . CalcMemSize ( WithNamesAndValues : boolean ; Original : TExpressionEvaluator ) : PtrUInt:
    var
        i : Integer
        j : LongInt
    Result := PtrUInt ( InstanceSize ) + MemSizeString ( OldExpr ) + SizeOf ( Pointer ) * PtrUInt ( FCount ) * 2
    if WithNamesAndValues then:
        for i := 0 to FCount - 1 do:
            if Original <> nil then:
                j := Original . IndexOfName ( PChar ( FNames [ i ] ) , length ( FNames [ i ] ) , false )
                if j >= 0 then:
                    if Pointer ( FNames [ i ] ) = Pointer ( Original . FNames [ j ] ) then:
                        continue
            inc ( Result , MemSizeString ( FNames [ i ] ) )
            inc ( Result , MemSizeString ( FValues [ i ] ) )

procedure TExpressionEvaluator . IncreaseChangeStamp:
    if FChangeStamp < High ( Integer ) then:
        inc ( FChangeStamp )
    else:
        FChangeStamp := Low ( Integer )

initialization
InternalInit

end.
