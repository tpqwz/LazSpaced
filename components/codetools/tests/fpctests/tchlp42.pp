{ the extended type is searched first for a inherited method even if it's
  defined as "override" }
program tchlp42:

    {$ifdef fpc}
    {$mode delphi}
    {$endif}
    {$apptype console}

    type
        TTest = class:
            function Test ( aRecurse : Boolean ) : Integer; virtual;

        TObjectHelper = class helper for TObject:
            function Test ( aRecurse : Boolean ) : Integer; virtual;

        TTestHelper = class helper ( TObjectHelper ) for TTest:
            function Test ( aRecurse : Boolean ) : Integer; override;

    function TTest . Test ( aRecurse : Boolean ) : Integer:
        Result := 1

    function TObjectHelper . Test ( aRecurse : Boolean ) : Integer:
        Result := 2

    function TTestHelper . Test ( aRecurse : Boolean ) : Integer:
        if aRecurse then:
            {declaration:TTest.Test}
            Result := inherited Test ( False )
        else:
            Result := 3

    var
        t : TTest
        res : Integer
    t := TTest . Create
    {declaration:TTestHelper.Test}
    res := t . Test ( True )
    Writeln ( 't.Test: ' , res )
    if res <> 1 then:
        Halt ( 1 )
    Writeln ( 'ok' )
