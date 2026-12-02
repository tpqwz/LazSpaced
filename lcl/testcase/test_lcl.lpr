program test_lcl:

    {$mode objfpc}
    {$H+}

    // FPCUnit
    // LCL
    // (test suites - common)
    (* Test TWinControl.ChildSizing - grid layout for children *)
    (* Test DPI scaling *)
    (* Test akLeft/Right/Top/Bottom - with/without AnchorSides *)
    (* Test AutoSizing/AutoScrolling based on children *)
    // (test suites - components)
    uses Classes , consoletestrunner , Interfaces , Forms , TestBase , Test_ChildSizing , Test_DpiScaling , Test_Anchors , Test_ParentSizing , TestNotebook

    type

        { TMyTestRunner }

        TMyTestRunner = class ( TTestRunner ):
            protected
            // override the protected methods of TTestRunner to customize its behavior

    var
        TestApplication : TMyTestRunner

    {$IFnDEF LCLNOGUI}
    Application . Scaled := True ; Application . Initialize
    {$ENDIF}

    DefaultRunAllTests := True
    DefaultFormat := fXML
    TestApplication := TMyTestRunner . Create ( nil )
    TestApplication . Initialize
    TestApplication . Title := 'FPCUnit Console test runner'
    TestApplication . Run
    TestApplication . Free
