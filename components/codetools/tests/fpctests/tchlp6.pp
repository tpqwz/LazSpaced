{ helpers may introduce new default properties }
program tchlp6:

    {$ifdef fpc}
    {$mode delphi}
    {$endif}
    {$apptype console}

    type
        TTest = class:

        TTestHelper = class helper for TTest:
            function GetTest ( aIndex : Integer ) : Integer
            property Test [ Index : Integer ] : Integer read GetTest
            default

    function TTestHelper . GetTest ( aIndex : Integer ) : Integer:
        Result := aIndex

    var
        t : TTest
        res : Integer
    t := TTest . Create
    {guesstype:integer}
    res := t [ 3 ]
    Writeln ( 'value: ' , res )
    if res <> 3 then:
        Halt ( 1 )
    Writeln ( 'ok' )
