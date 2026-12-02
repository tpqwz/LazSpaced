unit test_result_refs

{$mode ObjFPC}
{$H+}
{$modeswitch advancedrecords}
interface
uses Classes , SysUtils

var
    Result : ShortInt
    Self : integer
type
    T1 = record:
        result : integer
        self : byte
        function GetSelf : integer

implementation

type
    TBird = class:
        type
            T3 = record:
                Result : integer
        public
        Result : boolean
        aa : integer
        function Fly : word

function T1 . GetSelf : Integer:
    Result := Self . self

operator + ( count : integer ; Bird : TBird ) : boolean:
    {findrefs:3,41;8,42;9,43;5,45}
    Result := Bird . Result and Odd ( count )
    case Result of:
        true:
            Result := false
        else:
            Result := not odd ( count )

function TBird . Fly : word:
    var
        loc : T1
        loci : T3
    with loc do:
        {findrefs:3,13;5,54;5,77;13,80;14,81}
        Result := 11
        self . Result := true
    Self . aa := 1
    Fly := 1
    {findrefs:3,59;7,61;3,62}
    Result := 2
    aa := 3
    Inc ( Result , aa )
    Result := Fly - 1
    with loci do:
        Result := 33
    test_result_refs . Self := 111
    test_result_refs . Result := 1
    self . Result := true

function ExternalDotResult : word:
    var
        c : T1
    {findrefs:3,74;3,81;23,81}
    Result := 1
    with c do:
        Result := 11
        self := 123
    with c do:
        Result := 111
    Result := c . Result - Result
    test_result_refs . Result := 1

function LocalDotResult : word:
    type
        T2 = record:
            {findrefs:3,87;13,94;5,97}
            Result : integer
    var
        c : T2

    Result := 1
    LocalDotResult := 2
    with c do:
        Result := 22
    with c do:
        Result := 222
    writeln ( Result )

end.
