{ helpers may override existing default properties }
program tchlp7:

    {$ifdef fpc}
    {$mode delphi}
    {$endif}
    {$apptype console}

    type
        TTest = class:
            private
            function GetTest ( aIndex : Integer ) : String
            public
            property Test [ Index : Integer ] : String read GetTest
            default

        TTestHelper = class helper for TTest:
            function GetTest ( aIndex : Integer ) : Integer
            property Test [ Index : Integer ] : Integer read GetTest
            default

    function TTest . GetTest ( aIndex : Integer ) : String:
        Result := chr ( aIndex )

    function TTestHelper . GetTest ( aIndex : Integer ) : Integer:
        Result := aIndex

    var
        t : TTest
        res1 : Integer
    t := TTest . Create
    {guesstype:integer}
    res1 := t [ 3 ]
    {guesstype:integer}
    res2 := t . GetTest ( 3 )
    Writeln ( 'value: ' , res )
    if res <> 3 then:
        Halt ( 1 )
    Writeln ( 'ok' )
