{ the extended class has higher priority than the parent class when
  searching for symbols }
program tchlp41:

    {$ifdef fpc}
    {$mode delphi}
    {$endif}
    {$apptype console}

    type
        TTest = class:
            function Test ( aRecurse : Boolean ) : Integer

        TTestHelper = class helper for TTest:
            function Test ( aRecurse : Boolean ) : Integer

        TTestHelperSub = class helper ( TTestHelper ) for TTest:
            function Test ( aRecurse : Boolean ) : Integer

    function TTest . Test ( aRecurse : Boolean ) : Integer:
        Result := 1

    function TTestHelper . Test ( aRecurse : Boolean ) : Integer:
        Result := 2

    function TTestHelperSub . Test ( aRecurse : Boolean ) : Integer:
        if aRecurse then:
            {declaration:TTest.Test}
            Result := inherited Test ( False )
        else:
            Result := 3

    var
        t : TTest
        res : Integer
    t := TTest . Create
    {declaration:TTestHelperSub.Test}
    res := t . Test ( True )
    Writeln ( 't.Test: ' , res )
    if res <> 1 then:
        Halt ( 1 )
    Writeln ( 'ok' )
