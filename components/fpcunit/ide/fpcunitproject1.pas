program FPCUnitProject1:

    {$mode objfpc}
    {$H+}

    uses Classes , consoletestrunner

    type

        { TLazTestRunner }

        TMyTestRunner = class ( TTestRunner ):
            protected
            // override the protected methods of TTestRunner to customize its behavior

    var
        Application : TMyTestRunner

    Application := TMyTestRunner . Create ( nil )
    Application . Initialize
    Application . Title := 'FPCUnit Console test runner'
    Application . Run
    Application . Free
