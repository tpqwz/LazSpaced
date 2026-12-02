{ without "inherited" the methods of the helper are called first }
program tchlp50:

    {$ifdef fpc}
    {$mode delphi}
    {$endif}
    {$apptype console}

    type
        TTest = class:
            function Test ( aRecurse : Boolean ) : Integer

        TTestHelper = class helper for TTest:
            function Test ( aRecurse : Boolean ) : Integer

    function TTest . Test ( aRecurse : Boolean ) : Integer:
        Result := 1

    function TTestHelper . Test ( aRecurse : Boolean ) : Integer:
        if aRecurse then:
            {declaration:TTestHelper.Test}
            Result := Test ( False )
        else:
            Result := 2

    var
        t : TTest
        res : Integer
    t := TTest . Create
    {declaration:TTestHelper.Test}
    res := t . Test ( True )
    Writeln ( 't.Test: ' , res )
    if res <> 2 then:
        Halt ( 1 )
    Writeln ( 'ok' )
