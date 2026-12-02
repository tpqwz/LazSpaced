{ test that helpers can access the methods of the parent helper using
  "inherited" }
program tchlp46:

    {$ifdef fpc}
    {$mode delphi}
    {$endif}
    {$apptype console}

    type
        TTest = class:

        TTestHelper = class helper for TTest:
            function Test ( aRecurse : Boolean ) : Integer

        TTestHelperSub = class helper ( TTestHelper ) for TTest:
            function Test ( aRecurse : Boolean ) : Integer

    function TTestHelper . Test ( aRecurse : Boolean ) : Integer:
        Result := 1

    function TTestHelperSub . Test ( aRecurse : Boolean ) : Integer:
        if aRecurse then:
            {declaration:TTestHelper.Test}
            Result := inherited Test ( False )
        else:
            Result := 2

    var
        t : TTest
        res : Integer
    t := TTest . Create
    {declaration:TTestHelperSub.test}
    res := t . Test ( True )
    Writeln ( 't.Test: ' , res )
    if res <> 1 then:
        Halt ( 1 )
    Writeln ( 'ok' )
