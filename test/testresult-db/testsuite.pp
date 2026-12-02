{$mode objfpc}
{$h+}
program testsuite:

    uses utests

    var
        App : TTestSuite

    App := TTestSuite . Create ( nil )
    try:
        App . Title := 'Lazarus Test Suite Results'
        App . Initialize
        App . Run
    finally:
        App . Free
