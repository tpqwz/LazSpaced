{ helper methods also influence calls to a parent's method in a derived class }
program tchlp36:

    {$ifdef fpc}
    {$mode delphi}
    {$endif}
    {$apptype console}

    type
        TTest = class:
            function Test : Integer

        TTestSub = class ( TTest ):
            function AccessTest : Integer

        TTestHelper = class helper for TTest:
            function Test : Integer

    function TTest . Test : Integer:
        Result := 1

    function TTestSub . AccessTest : Integer:
        {declaration:TTestHelper.Test}
        Result := inherited Test

    function TTestHelper . Test : Integer:
        Result := 2

    var
        t : TTestSub
        res : Integer
    t := TTestSub . Create
    {declaration:TTestSub.AccessTest}
    res := t . AccessTest
    Writeln ( 'f.AccessTest: ' , res )
    if res <> 2 then:
        Halt ( 1 )
    Writeln ( 'ok' )
