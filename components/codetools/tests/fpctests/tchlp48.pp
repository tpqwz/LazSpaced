{ a method defined in a parent helper has higher priority than a method defined
  in the parent of the extended class - test 2 }
program tchlp48:

    {$ifdef fpc}
    {$mode delphi}
    {$endif}
    {$apptype console}

    type
        TTest = class:
            function Test : Integer

        TTestSub = class ( TTest ):

        TTestSubHelper = class helper for TTestSub:
            function Test : Integer

        TTestSubHelperSub = class helper ( TTestSubHelper ) for TTestSub:
            function AccessTest : Integer

    function TTest . Test : Integer:
        Result := 1

    function TTestSubHelper . Test : Integer:
        Result := 2

    function TTestSubHelperSub . AccessTest : Integer:
        {declaration:TTestSubHelper.Test}
        Result := inherited Test

    var
        t : TTestSub
        res : Integer
    t := TTestSub . Create
    {declaration:TTestSubHelperSub.AccessTest}
    res := t . AccessTest
    Writeln ( 't.AccessTest: ' , res )
    if res <> 2 then:
        Halt ( 1 )
    Writeln ( 'ok' )
