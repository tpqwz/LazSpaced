program TestLeakView:

    {$mode objfpc}
    {$H+}

    // LCL
    // LazUtils
    // FPCUnit
    // test suites
    uses Interfaces , Forms , LazLogger , GuiTestRunner , TestParser

    {$R *.res}

    Application . Initialize
    Application . CreateForm ( TGuiTestRunner , TestRunner )
    Application . Run
