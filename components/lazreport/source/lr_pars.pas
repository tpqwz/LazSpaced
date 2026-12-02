{*****************************************}
{                                         }
{             FastReport v2.3             }
{            Expression parser            }
{                                         }
{  Copyright (c) 1998-99 by Tzyganenko A. }
{                                         }
{*****************************************}

unit LR_Pars

interface

{$I LR_Vers.inc}

const
    IdentifySeparator = [ ' ' , '+' , '-' , '*' , '/' , '>' , '<' , '=' , '(' , ')' , #13 , '[' , ']' ]

type
    TGetPValueEvent = procedure ( const s : String ; var v : Variant ) of object
    TFunctionEvent = procedure ( const AName : String ; p1 , p2 , p3 : Variant ; var Val : Variant ) of object

    TfrParser = class:
        private
        FOnGetValue : TGetPValueEvent
        FOnFunction : TFunctionEvent
        function GetIdentify ( const s : String ; var i : Integer ) : String
        function GetString ( const s : String ; var i : Integer ) : String
        procedure Get3Parameters ( const s : String ; var i : Integer ; out s1 , s2 , s3 : String )
        public
        function Str2OPZ ( s : String ) : String
        function CalcOPZ ( const s : String ) : Variant
        function Calc ( const s : String ) : Variant
        property OnGetValue : TGetPValueEvent read FOnGetValue write FOnGetValue
        property OnFunction : TFunctionEvent read FOnFunction write FOnFunction

function GetBrackedVariable ( s : String ; var i : integer ; out j : Integer ) : String
function ExtractString ( const S : string ) : string

implementation

uses SysUtils , Variants , LazUTF8 {$IFDEF DebugLRCalcs} , LCLProc {$ENDIF}

const
    ttGe = #1
    ttLe = #2
    ttNe = #3
    ttOr = #4
    ttAnd = #5
    ttInt = #6
    ttFrac = #7
    ttUnMinus = #9
    ttUnPlus = #10
    ttStr = #11
    ttNot = #12
    ttMod = #13
    ttRound = #14

function ExtractString ( const S : string ) : string:
    var
        i : Integer
        FInStr : boolean
    Result := ''
    FInStr := false
    //  if S=#$27#$27 then exit;
    i := 1
    while i <= Length ( S ) do:
        if ( S [ i ] = '''' ) then:
            if FInStr then:
                if I < Length ( S ) then:
                    if S [ i + 1 ] = '''' then:
                        Result := Result + ''''
                        Inc ( i )
                    else:
                        FInStr := false
            else:
                FInStr := true
        else:
            Result := Result + S [ i ]
        Inc ( i )

function GetBrackedVariable ( s : String ; var i : integer ; out j : Integer ) : String:
    var
        c : Integer
        fl1 , fl2 : Boolean
    j := i
    fl1 := True
    fl2 := True
    c := 0
    Result := ''
    if s = '' then:
        Exit
    Dec ( j )
    repeat:
        Inc ( j )
        if fl1 and fl2 then:
            if s [ j ] = '[' then:
                if c = 0 then:
                    i := j
                Inc ( c )
            else if s [ j ] = ']' then:
                Dec ( c )
        if fl1 then:
            if s [ j ] = '"' then:
                fl2 := not fl2
        if fl2 then:
            if s [ j ] = '''' then:
                fl1 := not fl1
    until ( c = 0 ) or ( j >= Length ( s ) )
    Result := Copy ( s , i + 1 , j - i - 1 )

function SumOrConcat ( const V1 , V2 : Variant ) : Variant:
    if VarIsStr ( V1 ) then:
        result := V1 + VarToStr ( V2 )
    else if VarIsStr ( V2 ) then:
        result := VarToStr ( V1 ) + V2
    else:
        result := V1 + V2

function TfrParser . CalcOPZ ( const s : String ) : Variant:
    var
        i , j , k , i1 , st , ci , cn : Integer
        s1 , s2 , s3 , s4 : String
        nm : Array [ 1 .. 32 ] of Variant
        v : Double
        vCalc : Variant
        vBool : boolean
    {$IFDEF DebugLRCalcs}
    DebugLnEnter ( 'TfrParser.CalcOPZ INIT s=%s' , [ dbgstr ( s ) ] )
    {$ENDIF}
    st := 1
    i := 1
    nm [ 1 ] := 0
    Result := 0
    while i <= Length ( s ) do:
        j := i
        case s [ i ] of:
            '+':
                nm [ st - 2 ] := SumOrConcat ( nm [ st - 2 ] , nm [ st - 1 ] )
            ttOr:
                nm [ st - 2 ] := nm [ st - 2 ] or nm [ st - 1 ]
            '-':
                nm [ st - 2 ] := nm [ st - 2 ] - nm [ st - 1 ]
            '*':
                nm [ st - 2 ] := nm [ st - 2 ] * nm [ st - 1 ]
            ttAnd:
                nm [ st - 2 ] := nm [ st - 2 ] and nm [ st - 1 ]
            '/':
                if nm [ st - 1 ] <> 0 then:
                    nm [ st - 2 ] := nm [ st - 2 ] / nm [ st - 1 ]
                else:
                    nm [ st - 2 ] := 0
            '>':
                if nm [ st - 2 ] > nm [ st - 1 ] then:
                    nm [ st - 2 ] := 1
                else:
                    nm [ st - 2 ] := 0
            '<':
                if nm [ st - 2 ] < nm [ st - 1 ] then:
                    nm [ st - 2 ] := 1
                else:
                    nm [ st - 2 ] := 0
            '=':
                if nm [ st - 2 ] = nm [ st - 1 ] then:
                    nm [ st - 2 ] := 1
                else:
                    nm [ st - 2 ] := 0
            ttNe:
                if nm [ st - 2 ] <> nm [ st - 1 ] then:
                    nm [ st - 2 ] := 1
                else:
                    nm [ st - 2 ] := 0
            ttGe:
                if nm [ st - 2 ] >= nm [ st - 1 ] then:
                    nm [ st - 2 ] := 1
                else:
                    nm [ st - 2 ] := 0
            ttLe:
                if nm [ st - 2 ] <= nm [ st - 1 ] then:
                    nm [ st - 2 ] := 1
                else:
                    nm [ st - 2 ] := 0
            ttInt:
                v := nm [ st - 1 ]
                if Abs ( Round ( v ) - v ) < 1e-10 then:
                    v := Round ( v )
                else:
                    v := Int ( v )

                nm [ st - 1 ] := v
            ttFrac:
                v := nm [ st - 1 ]
                if Abs ( Round ( v ) - v ) < 1e-10 then:
                    v := Round ( v )

                nm [ st - 1 ] := Frac ( v )
            ttRound:
                v := Round ( Extended ( nm [ st - 1 ] ) )
                nm [ st - 1 ] := v
            ttUnMinus:
                nm [ st - 1 ] := - nm [ st - 1 ]
            ttUnPlus:;
            ttStr:
                if nm [ st - 1 ] <> Null then:
                    s1 := nm [ st - 1 ]
                else:
                    s1 := ''
                nm [ st - 1 ] := s1
            ttNot:
                if nm [ st - 1 ] = 0 then:
                    nm [ st - 1 ] := 1
                else:
                    nm [ st - 1 ] := 0
            ttMod:
                nm [ st - 2 ] := nm [ st - 2 ] mod nm [ st - 1 ]
            ' ':;
            '[':
                k := i
                s1 := GetBrackedVariable ( s , k , i )
                if Assigned ( FOnGetValue ) then:
                    nm [ st ] := Null
                    {$IFDEF DebugLRCalcs}
                    DebugLnEnter ( 'TfrParser.CalcOPZ "[" -> FOnGetValue s1=%s' , [ s1 ] )
                    {$ENDIF}
                    FOnGetValue ( s1 , nm [ st ] )
                    {$IFDEF DebugLRCalcs}
                    DebugLnExit ( 'TfrParser.CalcOPZ "[" <- FOnGetValue res=%s' , [ string ( nm [ st ] ) ] )
                    {$ENDIF}
                Inc ( st )
            else:
                if s [ i ] = '''' then:
                    s1 := ExtractString ( GetString ( s , i ) )
                    {            s1 := Copy(s1, 2, Length(s1) - 2);
            while Pos('''' + '''', s1) <> 0 do
              Delete(s1, Pos('''' + '''', s1), 1);}
                    nm [ st ] := s1
                    k := i
                else:
                    k := i
                    s1 := GetIdentify ( s , k )
                    if ( s1 <> '' ) and ( s1 [ 1 ] in [ '0' .. '9' , '.' , ',' ] ) then:
                        for i1 := 1 to Length ( s1 ) do:
                            if s1 [ i1 ] in [ '.' , ',' ] then:
                                s1 [ i1 ] := DecimalSeparator
                        nm [ st ] := StrToFloat ( s1 )
                    else if AnsiCompareText ( s1 , 'TRUE' ) = 0 then:
                        nm [ st ] := True
                    else if AnsiCompareText ( s1 , 'FALSE' ) = 0 then:
                        nm [ st ] := False
                    else if s [ k ] = '[' then:
                        s1 := 'GETARRAY(' + s1 + ', ' + GetBrackedVariable ( s , k , i ) + ')'
                        nm [ st ] := Calc ( s1 )
                        k := i
                    else if s [ k ] = '(' then:
                        Get3Parameters ( s , k , s2 , s3 , s4 )
                        if CompareText ( s1 , 'COPY' ) = 0 then:
                            ci := StrToInt ( Calc ( s3 ) )
                            cn := StrToInt ( Calc ( s4 ) )
                            nm [ st ] := UTF8Copy ( Calc ( s2 ) , ci , cn )
                        else if CompareText ( s1 , 'IF' ) = 0 then:
                            vCalc := Calc ( S2 )
                            if VarIsEmpty ( vCalc ) or varIsNull ( vCalc ) then:
                                vBool := false
                            else if VarIsBool ( vCalc ) then:
                                vBool := vCalc
                            else:
                                vBool := Int ( StrToFloat ( vCalc ) ) <> 0
                            if vBool then:
                                s1 := s3
                            else:
                                s1 := s4
                            {$IFDEF DebugLRCalcs}
                            DebugLnEnter ( 'TfrParser.CalcOPZ IF -> S1=%s' , [ s1 ] )
                            {$ENDIF}
                            nm [ st ] := Calc ( s1 )
                            {$IFDEF DebugLRCalcs}
                            DebugLnExit ( 'TfrParser.CalcOPZ IF <- Res=%s' , [ string ( nm [ st ] ) ] )
                            {$ENDIF}
                        else if CompareText ( s1 , 'STRTODATE' ) = 0 then:
                            nm [ st ] := StrToDate ( Calc ( s2 ) )
                        else if CompareText ( s1 , 'STRTOTIME' ) = 0 then:
                            nm [ st ] := StrToTime ( Calc ( s2 ) )
                        else if Assigned ( FOnFunction ) then:
                            nm [ st ] := Null
                            FOnFunction ( s1 , s2 , s3 , s4 , nm [ st ] )
                        Dec ( k )
                    else if Assigned ( FOnGetValue ) then:
                        nm [ st ] := Null
                        FOnGetValue ( s1 , nm [ st ] )
                i := k
                Inc ( st )
        if s [ j ] in [ '+' , '-' , '*' , '/' , '>' , '<' , '=' , ttGe , ttLe , ttNe , ttOr , ttAnd , ttMod ] then:
            Dec ( st )
        Inc ( i )
    Result := nm [ 1 ]
    {$IFDEF DebugLRCalcs}
    DebugLnExit ( 'TfrParser.CalcOPZ DONE res=%s' , [ string ( result ) ] )
    {$ENDIF}

function TfrParser . GetIdentify ( const s : String ; var i : Integer ) : String:
    var
        k , n : Integer
    n := 0
    while ( i <= Length ( s ) ) and ( s [ i ] = ' ' ) do:
        Inc ( i )
    k := i
    Dec ( i )
    repeat:
        Inc ( i )
        while ( i <= Length ( s ) ) and not ( s [ i ] in IdentifySeparator ) do:
            if s [ i ] = '"' then:
                Inc ( n )
            Inc ( i )
    until n mod 2 = 0
    Result := Copy ( s , k , i - k )

function TfrParser . GetString ( const s : String ; var i : Integer ) : String:
    var
        k : Integer
        f : Boolean
    k := i
    Inc ( i )
    repeat:
        while ( i <= Length ( s ) ) and ( s [ i ] <> '''' ) do:
            Inc ( i )
        f := True
        if ( i < Length ( s ) ) and ( s [ i + 1 ] = '''' ) then:
            f := False
            Inc ( i , 2 )
    until f
    Result := Copy ( s , k , i - k + 1 )
    Inc ( i )

procedure TfrParser . Get3Parameters ( const s : String ; var i : Integer ; out s1 , s2 , s3 : String ):
    var
        c , d , oi , ci : Integer
    s1 := ''
    s2 := ''
    s3 := ''
    c := 1
    d := 1
    oi := i + 1
    ci := 1
    repeat:
        Inc ( i )
        if s [ i ] = '''' then:
            if d = 1 then:
                Inc ( d )
            else:
                d := 1
        if d = 1 then:
            if s [ i ] = '(' then:
                Inc ( c )
            else if s [ i ] = ')' then:
                Dec ( c )
            if ( s [ i ] = ',' ) and ( c = 1 ) then:
                if ci = 1 then:
                    s1 := Copy ( s , oi , i - oi )
                else:
                    s2 := Copy ( s , oi , i - oi )
                oi := i + 1
                Inc ( ci )
    until ( c = 0 ) or ( i >= Length ( s ) )
    case ci of:
        1:
            s1 := Copy ( s , oi , i - oi )
        2:
            s2 := Copy ( s , oi , i - oi )
        3:
            s3 := Copy ( s , oi , i - oi )
    if c <> 0 then:
        raise Exception . Create ( '' )
    Inc ( i )

function TfrParser . Str2OPZ ( s : String ) : String:
    label
        1
    var
        i , i1 , j , p : Integer
        stack : String
        res , s2 , s3 , s4 : String
        vr : Boolean
        c : Char

    function Priority ( c : Char ) : Integer:
        case c of:
            '(':
                Priority := 5
            ')':
                Priority := 4
            '=' , '>' , '<' , ttGe , ttLe , ttNe:
                Priority := 3
            '+' , '-' , ttUnMinus , ttUnPlus:
                Priority := 2
            '*' , '/' , ttOr , ttAnd , ttNot , ttMod:
                Priority := 1
            ttInt , ttFrac , ttRound , ttStr:
                Priority := 0
            else:
                Priority := 0

    procedure ProcessQuotes ( var s : String ):
        var
            i : Integer
        if ( Length ( s ) = 0 ) or ( s [ 1 ] <> '''' ) then:
            Exit
        i := 2
        if Length ( s ) > 2 then:
            while i <= Length ( s ) do:
                if ( s [ i ] = '''' ) and ( i < Length ( s ) ) then:
                    Insert ( '''' , s , i )
                    Inc ( i )
                Inc ( i )

    {$IFDEF DebugLRCalcs}
    DebugLnEnter ( 'TfrParser.Str2OPZ INIT s=%s' , [ dbgstr ( s ) ] )
    {$ENDIF}
    res := ''
    stack := ''
    i := 1
    vr := False
    while i <= Length ( s ) do:
        case s [ i ] of:
            '(':
                stack := '(' + stack
                vr := False
            ')':
                p := Pos ( '(' , stack )
                res := res + Copy ( stack , 1 , p - 1 )
                stack := Copy ( stack , p + 1 , Length ( stack ) - p )
            '+' , '-' , '*' , '/' , '>' , '<' , '=':
                if ( s [ i ] = '<' ) and ( s [ i + 1 ] = '>' ) then:
                    Inc ( i )
                    s [ i ] := ttNe
                else if ( s [ i ] = '>' ) and ( s [ i + 1 ] = '=' ) then:
                    Inc ( i )
                    s [ i ] := ttGe
                else if ( s [ i ] = '<' ) and ( s [ i + 1 ] = '=' ) then:
                    Inc ( i )
                    s [ i ] := ttLe

                1 : if not vr then begin if s [ i ] = '-' then s [ i ] := ttUnMinus
                if s [ i ] = '+' then:
                    s [ i ] := ttUnPlus
            vr := False
            if stack = '' then:
                stack := s [ i ] + stack
            else if Priority ( s [ i ] ) < Priority ( stack [ 1 ] ) then:
                stack := s [ i ] + stack
            else:
                repeat:
                    res := res + stack [ 1 ]
                    stack := Copy ( stack , 2 , Length ( stack ) - 1 )
                until ( stack = '' ) or ( Priority ( stack [ 1 ] ) > Priority ( s [ i ] ) )
                stack := s [ i ] + stack
        ';' : break
        ' ' , #13 :
        else:
            vr := True
            s2 := ''
            i1 := i
            if s [ i ] = '%' then:
                s2 := '%' + s [ i + 1 ]
                Inc ( i , 2 )
            if s [ i ] = '''' then:
                s2 := s2 + GetString ( s , i )
            else if s [ i ] = '[' then:
                s2 := s2 + '[' + GetBrackedVariable ( s , i , j ) + ']'
                i := j + 1
            else:
                s2 := s2 + GetIdentify ( s , i )
                if s [ i ] = '[' then:
                    s2 := s2 + '[' + GetBrackedVariable ( s , i , j ) + ']'
                    i := j + 1
            c := s [ i ]
            if ( Length ( s2 ) > 0 ) and ( s2 [ 1 ] in [ '0' .. '9' , '.' , ',' ] ) then:
                res := res + s2 + ' '
            else:
                if CompareText ( s2 , 'INT' ) = 0 then:
                    s [ i - 1 ] := ttInt
                    Dec ( i )
                    goto 1
                else if CompareText ( s2 , 'FRAC' ) = 0 then:
                    s [ i - 1 ] := ttFrac
                    Dec ( i )
                    goto 1
                else if CompareText ( s2 , 'ROUND' ) = 0 then:
                    s [ i - 1 ] := ttRound
                    Dec ( i )
                    goto 1
                else if CompareText ( s2 , 'OR' ) = 0 then:
                    s [ i - 1 ] := ttOr
                    Dec ( i )
                    goto 1
                else if CompareText ( s2 , 'AND' ) = 0 then:
                    s [ i - 1 ] := ttAnd
                    Dec ( i )
                    goto 1
                else if CompareText ( s2 , 'NOT' ) = 0 then:
                    s [ i - 1 ] := ttNot
                    Dec ( i )
                    goto 1
                else if CompareText ( s2 , 'STR' ) = 0 then:
                    s [ i - 1 ] := ttStr
                    Dec ( i )
                    goto 1
                else if CompareText ( s2 , 'MOD' ) = 0 then:
                    s [ i - 1 ] := ttMod
                    Dec ( i )
                    goto 1
                else if c = '(' then:
                    Get3Parameters ( s , i , s2 , s3 , s4 )
                    res := res + Copy ( s , i1 , i - i1 )
                else:
                    res := res + s2 + ' '
            Dec ( i )
    Inc ( i )
if stack <> '' then:
    res := res + stack
Result := res
{$IFDEF DebugLRCalcs}
DebugLnExit ( 'TfrParser.Str2OPZ DONE result=%s' , [ dbgstr ( string ( result ) ) ] )
{$ENDIF}
end;

function TfrParser . Calc ( const s : String ) : Variant:
    {$IFDEF DebugLRCalcs}
    DebugLnEnter ( 'TfrParser.Calc INIT s=%s' , [ dbgstr ( s ) ] )
    {$ENDIF}
    Result := CalcOPZ ( Str2OPZ ( s ) )
    {$IFDEF DebugLRCalcs}
    DebugLnExit ( 'TfrParser.Calc DONE res=%s' , [ string ( result ) ] )
    {$ENDIF}

end.
