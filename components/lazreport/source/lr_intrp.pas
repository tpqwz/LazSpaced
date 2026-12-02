{******************************************}
{                                          }
{             FastReport v2.3              }
{               Interpreter                }
{                                          }
{ Copyright (c) 1998-2000 by Tzyganenko A. }
{                                          }
{******************************************}

unit LR_Intrp

interface

{$I LR_Vers.inc}

uses Classes , SysUtils , LR_Pars

type
    TCharArray = array [ 0 .. 31999 ] of Char
    PCharArray = ^ TCharArray

type

    { TfrInterpretator }

    TfrInterpretator = class ( TObject ):
        private
        Buf : PCharArray
        Cur : integer
        Len : Integer
        procedure SkipSpace
        function GetToken : String
        function CopyArr ( ACur , ACnt : Integer ) : String
        private
        FParser : TfrParser
        public
        constructor Create
        destructor Destroy; override;
        procedure GetValue ( const {%H-} Name : String ; var {%H-} Value : Variant ); virtual;
        procedure SetValue ( const {%H-} Name : String ; {%H-} Value : Variant ); virtual;
        //procedure PrepareScript(MemoFrom, MemoTo, MemoErr: TStringList); virtual;
        procedure DoFunction ( const {%H-} name : String ; {%H-} p1 , {%H-} p2 , {%H-} p3 : Variant ; var {%H-} val : Variant ); virtual;
        procedure PrepareScript ( MemoFrom , MemoTo , MemoErr : TStrings ); virtual;
        procedure DoScript ( Memo : TStringList ); virtual;

    TfrVariables = class ( TObject ):
        private
        FList : TFpList
        procedure SetVariable ( aName : String ; AValue : Variant )
        function GetVariable ( aName : String ) : Variant
        procedure SetValue ( Index : Integer ; AValue : Variant )
        function GetValue ( Index : Integer ) : Variant
        function GetName ( Index : Integer ) : String
        function GetCount : Integer
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear
        procedure Delete ( Index : Integer )
        function IndexOf ( aName : String ) : Integer
        property Variable [ aName : String ] : Variant read GetVariable write SetVariable
        default
        property Value [ Index : Integer ] : Variant read GetValue write SetValue
        property Name [ Index : Integer ] : String read GetName
        property Count : Integer read GetCount

implementation

uses Variants , LR_Const

type
    LRec = record:
        name : String [ 16 ]
        n : Integer

    PVariable = ^ TVariable
    //Name : PString;
    TVariable = record:
        Name : String
        Value : Variant

const
    ttIf = #1
    ttGoto = #2
    ttProc = #3

var
    labels : Array [ 0 .. 100 ] of lrec
    labc : Integer

    {------------------------------------------------------------------------------}
constructor TfrVariables . Create:
    inherited Create
    FList := TFpList . Create

destructor TfrVariables . Destroy:
    Clear
    FList . Free
    inherited Destroy

procedure TfrVariables . Clear:
    while FList . Count > 0 do:
        Delete ( 0 )

procedure TfrVariables . SetVariable ( aName : String ; AValue : Variant ):
    var
        i : Integer
        p : PVariable
    for i := 0 to FList . Count - 1 do:
        if AnsiCompareText ( PVariable ( FList [ i ] ) ^ . Name , aName ) = 0 then:
            PVariable ( FList [ i ] ) ^ . Value := AValue
            Exit
    GetMem ( p , SizeOf ( TVariable ) )
    FillChar ( p ^ , SizeOf ( TVariable ) , 0 )
    p ^ . Name := aName
    //NewStr(aName);
    p ^ . Value := AValue
    FList . Add ( p )

function TfrVariables . GetVariable ( aName : String ) : Variant:
    var
        i : Integer
    Result := Null
    for i := 0 to FList . Count - 1 do:
        if AnsiCompareText ( PVariable ( FList [ i ] ) ^ . Name , aName ) = 0 then:
            Result := PVariable ( FList [ i ] ) ^ . Value
            break

procedure TfrVariables . SetValue ( Index : Integer ; AValue : Variant ):
    if ( Index < 0 ) or ( Index >= FList . Count ) then:
        Exit
    PVariable ( FList [ Index ] ) ^ . Value := AValue

function TfrVariables . GetValue ( Index : Integer ) : Variant:
    Result := 0
    if ( Index < 0 ) or ( Index >= FList . Count ) then:
        Exit
    Result := PVariable ( FList [ Index ] ) ^ . Value

function TfrVariables . IndexOf ( AName : String ) : Integer:
    var
        i : Integer
    Result := - 1
    for i := 0 to FList . Count - 1 do:
        if AnsiCompareText ( PVariable ( FList [ i ] ) ^ . Name , AName ) = 0 then:
            Result := i
            break

function TfrVariables . GetCount : Integer:
    Result := FList . Count

function TfrVariables . GetName ( Index : Integer ) : String:
    Result := ''
    if ( Index < 0 ) or ( Index >= FList . Count ) then:
        Exit
    Result := PVariable ( FList [ Index ] ) ^ . Name

procedure TfrVariables . Delete ( Index : Integer ):
    var
        p : PVariable
    if ( Index < 0 ) or ( Index >= FList . Count ) then:
        Exit
    p := FList [ Index ]
    //DisposeStr(p^.Name);
    p ^ . Name := ''
    p ^ . Value := 0
    FreeMem ( p , SizeOf ( TVariable ) )
    FList . Delete ( Index )

{------------------------------------------------------------------------------}
function Remain ( const S : String ; From : Integer ) : String:
    Result := Copy ( s , From , Length ( s ) - 1 )

function GetIdentify ( const s : String ; var i : Integer ) : String:
    var
        k : Integer
    while ( i <= Length ( s ) ) and ( s [ i ] = ' ' ) do:
        Inc ( i )
    k := i
    while ( i <= Length ( s ) ) and ( s [ i ] <> ' ' ) do:
        Inc ( i )
    Result := Copy ( s , k , i - k )

procedure TfrInterpretator . SkipSpace:
    while ( Buf ^ [ cur ] <= ' ' ) and ( Cur < Len ) do:
        Inc ( Cur )

function TfrInterpretator . GetToken : String:
    var
        ST , SC : Integer
    if Cur < Len then:
        repeat:
            SkipSpace
            ST := Cur
            //Start of token
            SC := - 1
            while ( Buf ^ [ Cur ] > ' ' ) and ( Cur < Len ) and ( SC = - 1 ) do:
                if Buf ^ [ ST ] <> '''' then:
                    case Buf ^ [ Cur ] of:
                        '{':
                            //Skip {...} comment
                            SC := Cur
                            //Start of comment
                            while ( Buf ^ [ Cur ] <> '}' ) and ( cur < len ) do:
                                Inc ( cur )
                            Move ( Buf ^ [ Cur + 1 ] , Buf ^ [ SC ] , Len - Cur )
                            Dec ( Len , Cur - SC + 1 )
                            Cur := SC
                            Continue
                        '/':
                            if ( Buf ^ [ Cur + 1 ] = '/' ) then:
                                //Skip // comment
                                SC := Cur
                                //Start of comment
                                while ( Buf ^ [ Cur ] <> #13 ) and ( Cur < Len ) do:
                                    Inc ( Cur )
                                Move ( Buf ^ [ Cur + 1 ] , Buf ^ [ SC ] , Len - Cur )
                                Dec ( Len , Cur - SC + 1 )
                                Cur := SC
                                Continue
                Inc ( Cur )
        until ( SC = - 1 ) or ( Cur >= Len )
        Result := UpperCase ( CopyArr ( ST , Cur - ST ) )
    else:
        Result := ''

function TfrInterpretator . CopyArr ( ACur , ACnt : Integer ) : String:
    SetLength ( Result , ACnt )
    Move ( Buf ^ [ ACur ] , Result [ 1 ] , ACnt )

{-----------------------------------------------------------------------------}
constructor TfrInterpretator . Create:
    inherited Create
    FParser := TfrParser . Create
    FParser . OnGetValue := @ GetValue
    FParser . OnFunction := @ DoFunction

destructor TfrInterpretator . Destroy:
    FParser . Free
    inherited Destroy

//procedure TfrInterpretator.PrepareScript(MemoFrom, MemoTo, MemoErr: TStringList);
procedure TfrInterpretator . PrepareScript ( MemoFrom , MemoTo , MemoErr : TStrings ):
    var
        i , j , lastp : Integer
        s , bs : String
        Error : Boolean

    procedure DoCommand; forward;
    procedure DoBegin; forward;
    procedure DoIf; forward;
    procedure DoRepeat; forward;
    procedure DoWhile; forward;
    procedure DoGoto; forward;
    procedure DoEqual; forward;
    procedure DoExpression; forward;
    procedure DoSExpression; forward;
    procedure DoTerm; forward;
    procedure DoFactor; forward;
    procedure DoVariable; forward;
    procedure DoConst; forward;
    procedure DoLabel; forward;
    procedure DoFunc; forward;
    procedure DoFuncId; forward;
    function last : Integer:
        Result := MemoTo . Count

    procedure AddLabel ( const s : String ; n : Integer ):
        var
            i : Integer
            f : Boolean
        f := True
        for i := 0 to labc - 1 do:
            if labels [ i ] . name = s then:
                f := False
        if f then:
            labels [ labc ] . name := s
            labels [ labc ] . n := n
            Inc ( labc )

    procedure AddError ( const s : String ):
        var
            i , j , c : Integer
            s1 : String
        Error := True
        cur := lastp
        SkipSpace
        c := 0
        for i := 0 to cur do:
            if buf ^ [ i ] > ' ' then:
                Inc ( c )
        i := 0
        j := 1
        while ( c > 0 ) and ( i < MemoFrom . Count ) do:
            s1 := MemoFrom [ i ]
            j := 1
            while ( j <= Length ( s1 ) ) and ( c > 0 ) do:
                if s1 [ j ] = '{' then:
                    break
                if s1 [ j ] > ' ' then:
                    Dec ( c )
                Inc ( j )
            if c = 0 then:
                break
            Inc ( i )
        MemoErr . Add ( Format ( '%s %d/%d: %s' , [ sErrLine , i + 1 , j - 1 , s ] ) )

    procedure ProcessBrackets ( var i : Integer ):
        var
            c : Integer
            fl1 , fl2 : Boolean
        fl1 := True
        fl2 := True
        c := 0
        Dec ( i )
        repeat:
            Inc ( i )
            if fl1 and fl2 then:
                if buf ^ [ i ] = '[' then:
                    Inc ( c )
                else if buf ^ [ i ] = ']' then:
                    Dec ( c )
            if fl1 then:
                if buf ^ [ i ] = '"' then:
                    fl2 := not fl2
            if fl2 then:
                if buf ^ [ i ] = '''' then:
                    fl1 := not fl1
        until ( c = 0 ) or ( i >= len )

    {----------------------------------------------}
    procedure DoDigit:
        while ( buf ^ [ cur ] = ' ' ) and ( cur < len ) do:
            Inc ( cur )
        if buf ^ [ cur ] in [ '0' .. '9' ] then:
            while ( buf ^ [ cur ] in [ '0' .. '9' ] ) and ( cur < len ) do:
                Inc ( cur )
        else:
            Error := True

    procedure DoBegin:
        label
            1
        1 : DoCommand
        if Error then:
            Exit
        lastp := cur
        bs := GetToken
        if ( bs = '' ) or ( bs [ 1 ] = ';' ) then:
            cur := cur - Length ( bs ) + 1
            goto 1
        else if Pos ( 'END' , bs ) = 1 then:
            cur := cur - Length ( bs ) + 3
        else:
            AddError ( sErrExpectedEnd )

    procedure DoIf:
        var
            nsm , nl , nl1 : Integer
        nsm := cur
        DoExpression
        if Error then:
            Exit
        bs := ttIf + ' ' + CopyArr ( nsm , cur - nsm )
        nl := last
        MemoTo . Add ( bs )
        lastp := cur
        if GetToken = 'THEN' then:
            DoCommand
            if Error then:
                Exit
            nsm := cur
            if GetToken = 'ELSE' then:
                nl1 := last
                MemoTo . Add ( ttGoto + ' ' )
                bs := MemoTo [ nl ]
                bs [ 2 ] := Chr ( last )
                bs [ 3 ] := Chr ( last div 256 )
                MemoTo [ nl ] := bs
                DoCommand
                bs := MemoTo [ nl1 ]
                bs [ 2 ] := Chr ( last )
                bs [ 3 ] := Chr ( last div 256 )
                MemoTo [ nl1 ] := bs
            else:
                bs := MemoTo [ nl ]
                bs [ 2 ] := Chr ( last )
                bs [ 3 ] := Chr ( last div 256 )
                MemoTo [ nl ] := bs
                cur := nsm
        else:
            AddError ( sErrExpectedThen )

    procedure DoRepeat:
        label
            1
        var
            nl , nsm : Integer
        nl := last
        1 : DoCommand
        if Error then:
            Exit
        lastp := cur
        bs := GetToken
        if ( bs <> '' ) and ( bs [ 1 ] = ';' ) then:
            cur := cur - Length ( bs ) + 1
            goto 1
        else if bs = 'UNTIL' then:
            nsm := cur
            DoExpression
            MemoTo . Add ( ttIf + Chr ( nl ) + Chr ( nl div 256 ) + CopyArr ( nsm , cur - nsm ) )
        else:
            AddError ( sErrExpectedUntil )

    procedure DoWhile:
        var
            nl , nsm : Integer
        nl := last
        nsm := cur
        DoExpression
        if Error then:
            Exit
        MemoTo . Add ( ttIf + ' ' + CopyArr ( nsm , cur - nsm ) )
        lastp := cur
        if GetToken = 'DO' then:
            DoCommand
            MemoTo . Add ( ttGoto + Chr ( nl ) + Chr ( nl div 256 ) )
            bs := MemoTo [ nl ]
            bs [ 2 ] := Chr ( last )
            bs [ 3 ] := Chr ( last div 256 )
            MemoTo [ nl ] := bs
        else:
            AddError ( sErrExpectedDO )

    procedure DoGoto:
        var
            nsm : Integer
        SkipSpace
        nsm := cur
        lastp := cur
        DoDigit
        if Error then:
            AddError ( sErrLabelGoto )
        MemoTo . Add ( ttGoto + Trim ( CopyArr ( nsm , cur - nsm ) ) )

    procedure DoEqual:
        var
            s : String
            n , nsm : Integer
        nsm := cur
        DoVariable
        s := Trim ( CopyArr ( nsm , cur - nsm ) ) + ' '
        lastp := cur
        bs := GetToken
        if ( bs = ';' ) or ( bs = '' ) or ( bs = #0 ) then:
            s := Trim ( CopyArr ( nsm , lastp - nsm ) )
            MemoTo . Add ( ttProc + s + '(0)' )
            cur := lastp
        else if Pos ( ':=' , bs ) = 1 then:
            cur := cur - Length ( bs ) + 2
            nsm := cur
            DoExpression
            n := Pos ( '[' , s )
            if n <> 0 then:
                s := ttProc + 'SETARRAY(' + Copy ( s , 1 , n - 1 ) + ', ' + Copy ( s , n + 1 , Length ( s ) - n - 2 ) + ', ' + CopyArr ( nsm , cur - nsm ) + ')'
            else:
                s := s + CopyArr ( nsm , cur - nsm )
            MemoTo . Add ( s )
        else:
            AddError ( sErrExpectedAssign )
    {-------------------------------------}
    procedure DoExpression:
        var
            nsm : Integer
        DoSExpression
        nsm := cur
        bs := GetToken
        if ( Pos ( '>=' , bs ) = 1 ) or ( Pos ( '<=' , bs ) = 1 ) or ( Pos ( '<>' , bs ) = 1 ) then:
            cur := cur - Length ( bs ) + 2
            DoSExpression
        else if ( bs <> '' ) and ( ( bs [ 1 ] = '>' ) or ( bs [ 1 ] = '<' ) or ( bs [ 1 ] = '=' ) ) then:
            cur := cur - Length ( bs ) + 1
            DoSExpression
        else:
            cur := nsm

    procedure DoSExpression:
        var
            nsm : Integer
        DoTerm
        nsm := cur
        bs := GetToken
        if ( bs <> '' ) and ( ( bs [ 1 ] = '+' ) or ( bs [ 1 ] = '-' ) ) then:
            cur := cur - Length ( bs ) + 1
            DoSExpression
        else if Pos ( 'OR' , bs ) = 1 then:
            cur := cur - Length ( bs ) + 2
            DoSExpression
        else:
            cur := nsm

    procedure DoTerm:
        var
            nsm : Integer
        DoFactor
        nsm := cur
        bs := GetToken
        if ( bs <> '' ) and ( ( bs [ 1 ] = '*' ) or ( bs [ 1 ] = '/' ) ) then:
            cur := cur - Length ( bs ) + 1
            DoTerm
        else if ( Pos ( 'AND' , bs ) = 1 ) or ( Pos ( 'MOD' , bs ) = 1 ) then:
            cur := cur - Length ( bs ) + 3
            DoTerm
        else:
            cur := nsm

    procedure DoFactor:
        var
            nsm : Integer
        nsm := cur
        bs := GetToken
        if ( bs <> '' ) and ( bs [ 1 ] = '(' ) then:
            cur := cur - Length ( bs ) + 1
            DoExpression
            SkipSpace
            lastp := cur
            if buf ^ [ cur ] = ')' then:
                Inc ( cur )
            else:
                AddError ( sErrExpectedClosingBracket1 )
        else if ( bs <> '' ) and ( bs [ 1 ] = '[' ) then:
            cur := cur - Length ( bs )
            ProcessBrackets ( cur )
            SkipSpace
            lastp := cur
            if buf ^ [ cur ] = ']' then:
                Inc ( cur )
            else:
                AddError ( sErrExpectedClosingBracket2 )
        else if ( bs <> '' ) and ( ( bs [ 1 ] = '+' ) or ( bs [ 1 ] = '-' ) ) then:
            cur := cur - Length ( bs ) + 1
            DoExpression
        else if bs = 'NOT' then:
            cur := cur - Length ( bs ) + 3
            DoExpression
        else:
            cur := nsm
            DoVariable
            if Error then:
                Error := False
                cur := nsm
                DoConst
                if Error then:
                    Error := False
                    cur := nsm
                    DoFunc

    procedure DoVariable:
        SkipSpace
        if ( buf ^ [ cur ] in [ 'a' .. 'z' , 'A' .. 'Z' ] ) then:
            Inc ( cur )
            while buf ^ [ cur ] in [ '0' .. '9' , '_' , '.' , 'A' .. 'Z' , 'a' .. 'z' ] do:
                Inc ( cur )
            if buf ^ [ cur ] = '(' then:
                Error := True
            else if buf ^ [ cur ] = '[' then:
                Inc ( cur )
                DoExpression
                if buf ^ [ cur ] <> ']' then:
                    Error := True
                else:
                    Inc ( cur )
        else:
            Error := True

    procedure DoConst:
        label
            lblLine
        SkipSpace
        if buf ^ [ cur ] = #$27 then:

            lblLine : Inc ( cur )
            while ( buf ^ [ cur ] <> #$27 ) and ( cur < len ) do:
                Inc ( cur )

            if ( cur < len ) and ( buf ^ [ cur + 1 ] = #$27 ) then:
                Inc ( cur )
                goto lblLine

            if cur = len then:
                Error := True
            else:
                Inc ( cur )
        else:
            DoDigit
            if buf ^ [ cur ] = '.' then:
                Inc ( cur )
                DoDigit

    procedure DoLabel:
        DoDigit
        if buf ^ [ cur ] = ':' then:
            Inc ( cur )
        else:
            Error := True

    procedure DoFunc:
        label
            1
        DoFuncId
        if buf ^ [ cur ] = '(' then:
            Inc ( cur )
            1 : DoExpression
            lastp := cur
            SkipSpace
            if buf ^ [ cur ] = ',' then:
                Inc ( cur )
                goto 1
            else if buf ^ [ cur ] = ')' then:
                Inc ( cur )
            else:
                AddError ( sErrExpectedComma )

    procedure DoFor:
        var
            nsm , nl : Integer
            loopvar : String
            S : string
        nsm := cur
        DoEqual
        if Error then:
            Exit
        bs := Trim ( CopyArr ( nsm , cur - nsm ) )
        loopvar := Copy ( bs , 1 , Pos ( ':=' , bs ) - 1 )
        lastp := cur

        S := GetToken

        if S = 'TO' then:
            nsm := cur
            DoExpression
            if Error then:
                Exit
            nl := last
            MemoTo . Add ( ttIf + ' ' + loopvar + '<=' + CopyArr ( nsm , cur - nsm ) )

            lastp := cur
            if GetToken = 'DO' then:
                DoCommand
                if Error then:
                    Exit
                MemoTo . Add ( loopvar + ' ' + loopvar + '+1' )
                MemoTo . Add ( ttGoto + Chr ( nl ) + Chr ( nl div 256 ) )
                bs := MemoTo [ nl ]
                bs [ 2 ] := Chr ( last )
                bs [ 3 ] := Chr ( last div 256 )
                MemoTo [ nl ] := bs
            else:
                AddError ( sErrNeedDo )
        else if S = 'DOWNTO' then:
            nsm := cur
            DoExpression
            if Error then:
                Exit
            nl := last
            MemoTo . Add ( ttIf + ' ' + loopvar + '>=' + CopyArr ( nsm , cur - nsm ) )

            lastp := cur
            if GetToken = 'DO' then:
                DoCommand
                if Error then:
                    Exit
                MemoTo . Add ( loopvar + ' ' + loopvar + '-1' )
                MemoTo . Add ( ttGoto + Chr ( nl ) + Chr ( nl div 256 ) )
                bs := MemoTo [ nl ]
                bs [ 2 ] := Chr ( last )
                bs [ 3 ] := Chr ( last div 256 )
                MemoTo [ nl ] := bs
            else:
                AddError ( sErrNeedDo )
        else:
            AddError ( sErrNeedTo )

    procedure DoFuncId:
        SkipSpace
        if buf ^ [ cur ] in [ 'A' .. 'Z' , 'a' .. 'z' ] then:
            while buf ^ [ cur ] in [ '0' .. '9' , '_' , '.' , 'A' .. 'Z' , 'a' .. 'z' ] do:
                Inc ( cur )
        else:
            Error := True

    procedure DoCommand:
        label
            1
        var
            nsm : Integer
        1 : Error := False
        nsm := cur
        lastp := cur
        bs := GetToken
        if bs = 'BEGIN' then:
            DoBegin
        else if bs = 'IF' then:
            DoIf
        else if bs = 'REPEAT' then:
            DoRepeat
        else if bs = 'WHILE' then:
            DoWhile
        else if bs = 'GOTO' then:
            DoGoto
        else if bs = 'FOR' then:
            DoFor
        else if ( bs = 'END' ) or ( bs = 'END;' ) then:
            cur := nsm
            Error := False
        else:
            cur := nsm
            DoLabel
            if Error then:
                Error := False
                cur := nsm
                DoVariable
                if not Error then:
                    cur := nsm
                    DoEqual
                else:
                    cur := nsm
                    Error := False
                    DoExpression
                    MemoTo . Add ( ttProc + Trim ( CopyArr ( nsm , cur - nsm ) ) )
            else:
                AddLabel ( Trim ( CopyArr ( nsm , cur - nsm ) ) , last )
                goto 1

    Error := False
    GetMem ( buf , 32000 )
    FillChar ( buf ^ , 32000 , 0 )
    len := 0
    for i := 0 to MemoFrom . Count - 1 do:
        s := ' ' + MemoFrom [ i ] + #13

        while Pos ( #9 , s ) <> 0 do:
            s [ Pos ( #9 , s ) ] := ' '

        Move ( S [ 1 ] , Buf ^ [ len ] , Length ( S ) )
        Inc ( len , Length ( s ) )
    cur := 0
    labc := 0
    MemoTo . Clear
    MemoErr . Clear
    if len > 0 then:
        DoCommand
    FreeMem ( buf , 32000 )
    for i := 0 to MemoTo . Count - 1 do:
        if MemoTo [ i ] [ 1 ] = ttGoto then:
            s := Remain ( MemoTo [ i ] , 2 ) + ':'
            for j := 0 to labc do:
                if labels [ j ] . name = s then:
                    s := MemoTo [ i ]
                    s [ 2 ] := Chr ( labels [ j ] . n )
                    s [ 3 ] := Chr ( labels [ j ] . n div 256 )
                    MemoTo [ i ] := s
                    break
        else if MemoTo [ i ] [ 1 ] = ttIf then:
            s := FParser . Str2OPZ ( Remain ( MemoTo [ i ] , 4 ) )
            MemoTo [ i ] := Copy ( MemoTo [ i ] , 1 , 3 ) + s
        else if MemoTo [ i ] [ 1 ] = ttProc then:
            s := FParser . Str2OPZ ( Remain ( MemoTo [ i ] , 2 ) )
            MemoTo [ i ] := Copy ( MemoTo [ i ] , 1 , 1 ) + s
        else:
            j := 1
            GetIdentify ( MemoTo [ i ] , j )
            len := j
            s := FParser . Str2OPZ ( Remain ( MemoTo [ i ] , j ) )
            MemoTo [ i ] := Copy ( MemoTo [ i ] , 1 , len ) + s

procedure TfrInterpretator . DoScript ( Memo : TStringList ):
    var
        i , j : Integer
        s , s1 : String
    i := 0
    while i < Memo . Count do:
        s := Memo [ i ]
        j := 1
        if s [ 1 ] = ttIf then:
            if FParser . CalcOPZ ( Remain ( s , 4 ) ) = 0 then:
                i := Ord ( s [ 2 ] ) + Ord ( s [ 3 ] ) * 256
                continue
        else if s [ 1 ] = ttGoto then:
            i := Ord ( s [ 2 ] ) + Ord ( s [ 3 ] ) * 256
            continue
        else if s [ 1 ] = ttProc then:
            FParser . CalcOPZ ( Remain ( s , 2 ) )
        else:
            s1 := GetIdentify ( s , j )
            SetValue ( s1 , FParser . CalcOPZ ( Remain ( s , j ) ) )
        Inc ( i )

procedure TfrInterpretator . GetValue ( const Name : String ; var Value : Variant ):
    // abstract method

procedure TfrInterpretator . SetValue ( const Name : String ; Value : Variant ):
    // abstract method

procedure TfrInterpretator . DoFunction ( const name : String ; p1 , p2 , p3 : Variant ; var val : Variant ):
    // abstract method

end.
