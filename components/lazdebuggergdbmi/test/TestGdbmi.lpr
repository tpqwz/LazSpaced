program TestGdbmi:

    {$mode objfpc}
    {$H+}

    // use first
    uses TestDbgControlForm , Interfaces , Forms , GuiTestRunner , TestGdbType , TestInstructionQueue , TestDisAss , TestException , Testwatches , TestBreakPoint , TestEnvironment , TestArgV , LazLogger

    Application . Title := ''
    Application . Initialize
    Application . CreateForm ( TGuiTestRunner , TestRunner )
    Application . Run
