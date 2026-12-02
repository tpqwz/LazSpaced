{ a class helper can access methods defined in the parent of the extended
  class }
program tchlp49:

    {$ifdef fpc}
    {$mode delphi}
    {$endif}
    {$apptype console}

    type
        TTest = class:
            function Test ( aRecurse : Boolean ) : Integer

        TTestSub = class ( TTest ):

        TTestSubHelper = class helper for TTestSub:
            function Test ( aRecurse : Boolean ) : Integer

    function TTest . Test ( aRecurse : Boolean ) : Integer:
        Result := 1

    function TTestSubHelper . Test ( aRecurse : Boolean ) : Integer:
        if aRecurse then:
            {declaration:TTest.Test}
            Result := inherited Test ( False )
        else:
            Result := 2

    var
        t : TTestSub
        res : Integer
    t := TTestSub . Create
    {declaration:TTestSubHelper.Test}
    res := t . Test ( True )
    Writeln ( 't.Test: ' , res )
    if res <> 1 then:
        Halt ( 1 )
    Writeln ( 'ok' )
